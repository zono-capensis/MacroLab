#!/usr/bin/env python3
"""
ICBF TCAC (Tabla de Composición de Alimentos Colombianos, 2018) Extractor & Normalizer.

Why `pdfplumber.extract_tables()` returns 0 rows on `./tcac_web.pdf`:
  The official ICBF `tcac_web.pdf` (147 pages, PDF 1.6, Producer: Adobe Acrobat
  19.8 Image Conversion Plug-in) stores pages 2–147 as rasterized 831x831 JPEG
  page images with zero embedded PDF text/font streams. Nutritional composition
  tables span PDF pages 43–108 (book pages 42–107), arranged as 33 paired
  two-page spreads:
    - Odd PDF pages  (43, 45, ..., 107): Proximate Analysis
      [Código, Nombre del Alimento, Parte Analizada, Humedad, Energía (Kcal),
       Energía (kJ), Proteína, Lípidos, Carbohidratos Totales,
       Carbohidratos Disponibles, Fibra Dietaria, Cenizas]
    - Even PDF pages (44, 46, ..., 108): Minerals, Vitamins, Fatty Acids & Cholesterol
      [Calcio, Hierro, Sodio, Fósforo, Yodo, Zinc, Magnesio, Potasio,
       Tiamina, Riboflavina, Niacina, Folatos, Vitamina B12, Vitamina C,
       Vitamina A, (optional: Grasa Saturada, Mono, Poli, Colesterol),
       Parte Comestible (%), Código]

Usage:
  1. Normalize & validate verified raw pipe-delimited extraction chunks into
     `assets/data/icbf_tcac.json`:
       python3 scripts/parse_icbf_tcac.py \\
         --input-tsv path/to/tcac_chunks*.tsv \\
         --output assets/data/icbf_tcac.json

  2. Reproducible direct OCR extraction from `./tcac_web.pdf` (requires
     `pdftoppm` and `tesseract` on PATH):
       python3 scripts/parse_icbf_tcac.py \\
         --pdf tcac_web.pdf \\
         --output assets/data/icbf_tcac.json

  3. Validate an existing `assets/data/icbf_tcac.json`:
       python3 scripts/parse_icbf_tcac.py --validate assets/data/icbf_tcac.json
"""

from __future__ import annotations

import argparse
import csv
import glob
import io
import json
import math
import os
import re
import subprocess
import sys
import tempfile
import unicodedata
from pathlib import Path
from typing import Any

# Left-page column X-boundaries in 300-DPI rendered coordinates (2646x2598 px)
# derived from native 831x831 table geometry (34 px per numeric column).
LEFT_COL_X_RATIO: list[tuple[str, float, float]] = [
    ("code", 0.068, 0.114),
    ("name", 0.114, 0.455),
    ("part", 0.455, 0.564),
    ("moisture", 0.564, 0.605),
    ("kcal", 0.605, 0.646),
    ("kj", 0.646, 0.687),
    ("protein", 0.687, 0.728),
    ("fat", 0.728, 0.769),
    ("carbs_tot", 0.769, 0.810),
    ("carbs_avail", 0.810, 0.851),
    ("fiber", 0.851, 0.892),
    ("ash", 0.892, 0.935),
]

TSV_COLUMNS: list[str] = [
    "code",
    "group",
    "name",
    "moisture",
    "kcal",
    "kj",
    "protein",
    "fat",
    "carbs_tot",
    "carbs_avail",
    "fiber",
    "ash",
    "calcium",
    "iron",
    "sodium",
    "zinc",
    "magnesium",
    "potassium",
    "vit_b12",
    "sat_fat",
    "cholesterol",
]

CODE_PATTERN = re.compile(r"^[A-Z]\d{3}$")


def strip_accents(text: str) -> str:
    return "".join(
        ch
        for ch in unicodedata.normalize("NFD", text)
        if unicodedata.category(ch) != "Mn"
    )


def parse_nutrient_value(raw: str | None) -> float | None:
    """Normalizes a single TCAC numeric cell:
    - blank / '-' / '—' / 'ND' / 'N/D' -> None (JSON null)
    - 'Tr' / 'tr' / 'trazas'           -> 0.0
    - decimal comma ','                -> '.'
    """
    if raw is None:
        return None
    cleaned = raw.strip()
    if not cleaned:
        return None
    lower = cleaned.lower()
    if lower in {"-", "—", "–", "nd", "n/d", "n.d.", "null", "na", "n/a"}:
        return None
    if lower in {"tr", "tr.", "traza", "trazas"}:
        return 0.0
    normalized = cleaned.replace(",", ".").replace(" ", "")
    try:
        value = float(normalized)
    except ValueError as exc:
        raise ValueError(f"Unparseable numeric cell: {raw!r}") from exc
    if math.isnan(value) or math.isinf(value) or value < 0:
        raise ValueError(f"Invalid negative/non-finite numeric cell: {raw!r}")
    return round(value, 3)


def infer_preparation(name_es: str) -> str | None:
    """Infers a canonical preparation tag while preserving full Spanish text in nameEs."""
    norm = strip_accents(name_es).lower()
    if any(tok in norm for tok in ("frito", "frita", "dorado", "dorada")):
        return "fried"
    if any(tok in norm for tok in ("horneado", "horneada", "horneados", "horneadas")):
        return "baked"
    if any(tok in norm for tok in ("asado", "asada")):
        return "grilled"
    if any(tok in norm for tok in ("tostado", "tostada", "salteado", "salteada")):
        return "roasted"
    if any(tok in norm for tok in ("precocido", "precocida", "enlatado", "enlatada", "enlatadas", "en conserva", "encurtida")):
        return "processed"
    if any(tok in norm for tok in ("cocido", "cocida", "cocidos", "cocidas", "hervido", "hervida", "escaldada", "escaldado")):
        return "cooked"
    if any(tok in norm for tok in ("deshidratado", "deshidratada", "liofilizado", "en polvo", ", seco", ", seca")):
        return "dried"
    if any(tok in norm for tok in ("crudo", "cruda", "crudos", "crudas", "fresco", "fresca")):
        return "raw"
    return None


def infer_category(
    group: str,
    name_es: str,
    protein: float,
    fat: float,
    carbs: float,
) -> str:
    """Maps ICBF TCAC food group (A–T) + macro profile to MacroLab's 6 categories."""
    g = group.strip().upper()
    norm = strip_accents(name_es).lower()

    if g == "A":
        return "carb"
    if g == "B":
        if any(
            kw in norm
            for kw in (
                "papa",
                "platano",
                "yuca",
                "arracacha",
                "batata",
                "harina",
                "almidon",
            )
        ):
            return "carb"
        return "veggie_fruit"
    if g == "C":
        if any(
            kw in norm
            for kw in (
                "aguacate",
                "almendra",
                "coco",
                "macadamia",
                "maranon",
                "nuez",
                "pistacho",
            )
        ) and fat >= 10.0:
            return "fat"
        return "veggie_fruit"
    if g == "D":
        return "fat"
    if g in {"E", "F", "J"}:
        return "protein"
    if g == "G":
        return "protein" if protein >= 12.0 else "dairy_other"
    if g in {"H", "L"}:
        return "dairy_other"
    if g == "K":
        return "carb"
    if g == "N":
        if protein >= 12.0:
            return "protein"
        if fat >= 25.0:
            return "fat"
        return "dairy_other"
    if g == "P":
        if fat >= 20.0:
            return "fat"
        if protein >= 15.0:
            return "protein"
        if carbs >= 20.0:
            return "carb"
        return "veggie_fruit"
    if g == "R":
        return "protein" if protein >= 15.0 else "carb"
    if g == "S":
        return "complete_meal"
    if g == "T":
        if fat >= 35.0:
            return "fat"
        return "protein"
    return "dairy_other"


def infer_raw_to_cooked_ratio(group: str, name_es: str, prep: str | None) -> float:
    """Conservative default raw-to-cooked yield ratios for common raw staples."""
    if prep != "raw":
        return 1.0
    norm = strip_accents(name_es).lower()
    if group == "A":
        if "arroz" in norm:
            return 2.5
        if "pasta" in norm:
            return 2.2
        if "quinua" in norm or "cebada" in norm:
            return 2.5
    if group == "T":
        if any(k in norm for k in ("frijol", "lenteja", "garbanzo", "arveja seca", "haba seca")):
            return 2.4
    if group in {"E", "F"}:
        if any(k in norm for k in ("pechuga", "lomo", "carne", "filete", "pierna", "cadera")):
            return 0.75
    return 1.0


def build_normalized_record(row: dict[str, str]) -> tuple[dict[str, Any], list[str]]:
    """Converts a raw TCAC row dict into a MacroLab-ready normalized record + warnings."""
    code = row["code"].strip().upper()
    if not CODE_PATTERN.match(code):
        raise ValueError(f"Invalid ICBF food code: {code!r}")

    group = (row.get("group") or code[0]).strip().upper()
    name_es = re.sub(r"\s+", " ", row["name"].strip())
    if not name_es:
        raise ValueError(f"Empty food name for code {code}")

    moisture = parse_nutrient_value(row.get("moisture"))
    kcal = parse_nutrient_value(row.get("kcal"))
    kj = parse_nutrient_value(row.get("kj"))
    protein = parse_nutrient_value(row.get("protein"))
    fat = parse_nutrient_value(row.get("fat"))
    carbs_tot = parse_nutrient_value(row.get("carbs_tot"))
    carbs_avail = parse_nutrient_value(row.get("carbs_avail"))
    fiber = parse_nutrient_value(row.get("fiber"))
    ash = parse_nutrient_value(row.get("ash"))

    calcium = parse_nutrient_value(row.get("calcium"))
    iron = parse_nutrient_value(row.get("iron"))
    sodium = parse_nutrient_value(row.get("sodium"))
    zinc = parse_nutrient_value(row.get("zinc"))
    magnesium = parse_nutrient_value(row.get("magnesium"))
    potassium = parse_nutrient_value(row.get("potassium"))
    vit_b12 = parse_nutrient_value(row.get("vit_b12"))
    sat_fat = parse_nutrient_value(row.get("sat_fat"))
    cholesterol = parse_nutrient_value(row.get("cholesterol"))

    if kcal is None:
        raise ValueError(f"Missing calories (kcal) for {code} ({name_es})")

    protein_val = protein if protein is not None else 0.0
    fat_val = fat if fat is not None else 0.0
    carbs_val = carbs_tot if carbs_tot is not None else (carbs_avail or 0.0)

    warnings: list[str] = []

    # Physical invariant 1: Proximate mass balance (water + P + F + C + ash ≈ 100 g)
    # Alcoholic beverages (group H) contain ethanol which makes sum < 100 g.
    if moisture is not None and ash is not None:
        prox_sum = moisture + protein_val + fat_val + carbs_val + ash
        is_alcoholic = group == "H" and "alcohol" in strip_accents(name_es).lower()
        if not is_alcoholic and not (94.0 <= prox_sum <= 106.0):
            warnings.append(
                f"{code} ({name_es}): proximate sum={prox_sum:.1f}g "
                f"(H2O={moisture}, P={protein_val}, F={fat_val}, C={carbs_val}, ash={ash})"
            )

    # Physical invariant 2: kJ / Kcal ratio ≈ 4.184
    if kj is not None and kcal >= 25:
        ratio = kj / kcal
        if not (3.9 <= ratio <= 4.5):
            warnings.append(
                f"{code} ({name_es}): kJ/kcal ratio={ratio:.2f} (kcal={kcal}, kj={kj})"
            )

    # Physical invariant 3: Available carbs + fiber ≈ Total carbs
    if carbs_tot is not None and carbs_avail is not None and fiber is not None:
        diff = abs((carbs_avail + fiber) - carbs_tot)
        # Exclude known ICBF special cases like N001 where carbs_avail is reported 0.0
        if diff > 2.5 and not (carbs_avail == 0.0 and fiber == 0.0):
            warnings.append(
                f"{code} ({name_es}): carbs_tot={carbs_tot} vs avail({carbs_avail})+fiber({fiber})={carbs_avail + fiber:.1f}"
            )

    # Physical invariant 4: Rough Atwater consistency
    est_kcal = (
        protein_val * 4.0
        + fat_val * 9.0
        + (carbs_avail if carbs_avail is not None else carbs_val) * 4.0
        + (fiber or 0.0) * 2.0
    )
    is_alcoholic = group == "H" and "alcohol" in strip_accents(name_es).lower()
    if not is_alcoholic and kcal >= 40 and abs(est_kcal - kcal) > max(45.0, kcal * 0.25):
        warnings.append(
            f"{code} ({name_es}): kcal={kcal} vs Atwater~{est_kcal:.0f} "
            f"(P={protein_val}, F={fat_val}, C={carbs_val}, Fib={fiber})"
        )

    prep = infer_preparation(name_es)
    category = infer_category(group, name_es, protein_val, fat_val, carbs_val)
    raw_to_cooked = infer_raw_to_cooked_ratio(group, name_es, prep)

    record: dict[str, Any] = {
        "code": code,
        "icbfGroup": group,
        "nameEs": name_es,
        "nameEn": name_es,
        "preparation": prep,
        "category": category,
        "source": "icbf_official",
        "caloriesPer100g": kcal,
        "proteinPer100g": protein_val,
        "carbsPer100g": carbs_val,
        "availableCarbsPer100g": carbs_avail,
        "fatsPer100g": fat_val,
        "fiberPer100g": fiber,
        "sodiumMgPer100g": sodium,
        "saturatedFatPer100g": sat_fat,
        "cholesterolMg": cholesterol,
        "calciumMg": calcium,
        "ironMg": iron,
        "potassiumMg": potassium,
        "vitaminB12Mcg": vit_b12,
        "magnesiumMg": magnesium,
        "zincMg": zinc,
        "rawToCookedRatio": raw_to_cooked,
    }
    return record, warnings


def parse_tsv_files(paths: list[str]) -> tuple[list[dict[str, Any]], list[str]]:
    records_by_code: dict[str, dict[str, Any]] = {}
    all_warnings: list[str] = []

    for path in sorted(paths):
        with open(path, "r", encoding="utf-8") as fh:
            for line_no, raw_line in enumerate(fh, start=1):
                line = raw_line.strip()
                if not line or line.startswith("#") or line.startswith("code|"):
                    continue
                parts = line.split("|")
                if len(parts) != len(TSV_COLUMNS):
                    raise ValueError(
                        f"{path}:{line_no}: expected {len(TSV_COLUMNS)} columns, got {len(parts)}: {line[:100]}"
                    )
                row = dict(zip(TSV_COLUMNS, parts))
                record, warnings = build_normalized_record(row)
                code = record["code"]
                if code in records_by_code:
                    all_warnings.append(f"Duplicate code {code} encountered in {path}:{line_no}")
                records_by_code[code] = record
                all_warnings.extend(warnings)

    ordered = [records_by_code[k] for k in sorted(records_by_code.keys())]
    return ordered, all_warnings


def extract_from_pdf_ocr(
    pdf_path: Path,
    start_page: int = 43,
    end_page: int = 108,
    dpi: int = 300,
) -> tuple[list[dict[str, Any]], list[str]]:
    """Reproducible fallback OCR extractor for rasterized `tcac_web.pdf` pages.

    Renders odd (proximate analysis) pages with `pdftoppm` and extracts text
    with coordinates via `tesseract --psm 6 tsv`, mapping words into the fixed
    TCAC column X-ratios.
    """
    records: list[dict[str, Any]] = []
    warnings: list[str] = []

    with tempfile.TemporaryDirectory(prefix="icbf_tcac_") as tmpdir:
        for page in range(start_page, end_page + 1, 2):
            prefix = os.path.join(tmpdir, f"page_{page}")
            subprocess.run(
                [
                    "pdftoppm",
                    "-png",
                    "-r",
                    str(dpi),
                    "-f",
                    str(page),
                    "-l",
                    str(page),
                    str(pdf_path),
                    prefix,
                ],
                check=True,
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
            )
            png_files = glob.glob(f"{prefix}*.png")
            if not png_files:
                warnings.append(f"Page {page}: no rendered image found")
                continue
            img_path = png_files[0]

            # Read image dimensions via ImageMagick or fallback to standard 300 DPI width.
            img_w = 2646
            try:
                dims = subprocess.check_output(
                    ["magick", img_path, "-format", "%w", "info:"],
                    stderr=subprocess.DEVNULL,
                ).decode().strip()
                img_w = int(dims)
            except Exception:
                pass

            tsv_out = subprocess.check_output(
                ["tesseract", img_path, "stdout", "--psm", "6", "-l", "eng", "tsv"],
                stderr=subprocess.DEVNULL,
            ).decode("utf-8", errors="replace")

            lines: dict[tuple[str, str, str], list[tuple[float, str]]] = {}
            for rec in csv.DictReader(io.StringIO(tsv_out), delimiter="\t"):
                txt = (rec.get("text") or "").strip()
                if not txt:
                    continue
                key = (rec["block_num"], rec["par_num"], rec["line_num"])
                x_center = (int(rec["left"]) + int(rec["width"]) / 2.0) / float(img_w)
                lines.setdefault(key, []).append((x_center, txt))

            for words in lines.values():
                words.sort()
                buckets: dict[str, list[str]] = {col: [] for col, _, _ in LEFT_COL_X_RATIO}
                for x_ratio, token in words:
                    for col, x0, x1 in LEFT_COL_X_RATIO:
                        if x0 <= x_ratio < x1:
                            buckets[col].append(token)
                            break
                raw_code = "".join(buckets["code"]).upper()
                # Common OCR confusion on 7px digits: D/O -> 0
                if len(raw_code) == 4 and raw_code[0].isalpha():
                    raw_code = raw_code[0] + raw_code[1:].replace("D", "0").replace("O", "0")
                if not CODE_PATTERN.match(raw_code):
                    continue
                row = {col: "" for col in TSV_COLUMNS}
                row["code"] = raw_code
                row["group"] = raw_code[0]
                row["name"] = " ".join(buckets["name"])
                for col in ("moisture", "kcal", "kj", "protein", "fat", "carbs_tot", "carbs_avail", "fiber", "ash"):
                    row[col] = "".join(buckets[col])
                try:
                    rec_obj, rec_warns = build_normalized_record(row)
                    records.append(rec_obj)
                    warnings.extend(rec_warns)
                except ValueError as err:
                    warnings.append(f"Page {page} {raw_code}: {err}")

    return records, warnings


def validate_output_json(json_path: Path) -> int:
    with open(json_path, "r", encoding="utf-8") as fh:
        data = json.load(fh)
    if not isinstance(data, list) or len(data) == 0:
        print(f"ERROR: {json_path} is not a non-empty JSON array.", file=sys.stderr)
        return 1

    seen_codes: set[str] = set()
    errors: list[str] = []
    groups: dict[str, int] = {}

    for idx, item in enumerate(data):
        code = item.get("code", "")
        if not CODE_PATTERN.match(str(code)):
            errors.append(f"Index {idx}: invalid code {code!r}")
        elif code in seen_codes:
            errors.append(f"Index {idx}: duplicate code {code}")
        seen_codes.add(code)

        grp = item.get("icbfGroup", "?")
        groups[grp] = groups.get(grp, 0) + 1

        if not str(item.get("nameEs", "")).strip():
            errors.append(f"{code}: empty nameEs")
        if item.get("source") != "icbf_official":
            errors.append(f"{code}: expected source='icbf_official', got {item.get('source')!r}")

        for req_num in ("caloriesPer100g", "proteinPer100g", "carbsPer100g", "fatsPer100g"):
            val = item.get(req_num)
            if not isinstance(val, (int, float)) or val < 0:
                errors.append(f"{code}: invalid {req_num}={val!r}")

        if item["caloriesPer100g"] > 950:
            errors.append(f"{code}: suspicious caloriesPer100g={item['caloriesPer100g']}")

    print(f"Validated {len(data)} ICBF TCAC foods across {len(groups)} groups: {dict(sorted(groups.items()))}")
    if errors:
        print(f"Found {len(errors)} validation errors:", file=sys.stderr)
        for err in errors[:30]:
            print(f"  - {err}", file=sys.stderr)
        return 1
    print("All records passed schema and range validation cleanly.")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Extract, normalize, and validate ICBF TCAC 2018 foods into MacroLab JSON."
    )
    parser.add_argument(
        "--input-tsv",
        nargs="+",
        help="One or more pipe-delimited raw TCAC extraction files (supports globs).",
    )
    parser.add_argument(
        "--pdf",
        type=Path,
        help="Path to tcac_web.pdf for direct OCR extraction via pdftoppm + tesseract.",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=Path("assets/data/icbf_tcac.json"),
        help="Output JSON file path (default: assets/data/icbf_tcac.json).",
    )
    parser.add_argument(
        "--validate",
        type=Path,
        help="Validate an existing icbf_tcac.json file and exit.",
    )
    args = parser.parse_args()

    if args.validate:
        return validate_output_json(args.validate)

    if args.input_tsv:
        expanded: list[str] = []
        for pattern in args.input_tsv:
            matches = glob.glob(pattern)
            expanded.extend(matches if matches else [pattern])
        records, warnings = parse_tsv_files(expanded)
    elif args.pdf:
        if not args.pdf.exists():
            print(f"ERROR: PDF not found: {args.pdf}", file=sys.stderr)
            return 1
        records, warnings = extract_from_pdf_ocr(args.pdf)
    else:
        parser.error("Provide --input-tsv, --pdf, or --validate.")
        return 2

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with open(args.output, "w", encoding="utf-8") as fh:
        json.dump(records, fh, ensure_ascii=False, indent=2)
        fh.write("\n")

    print(f"Wrote {len(records)} normalized ICBF TCAC records to {args.output}")
    if warnings:
        print(f"Physical-check notes/warnings ({len(warnings)}):")
        for w in warnings:
            print(f"  [WARN] {w}")
    return validate_output_json(args.output)


if __name__ == "__main__":
    raise SystemExit(main())
