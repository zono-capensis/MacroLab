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

Missing/unknown cells (`""`, `"-"`, `"ND"`) are strictly preserved as `None`
(`null` in JSON) — never coerced to `0.0`. Only explicit trace cells (`"Tr"`)
map to `0.0`.

Usage:
  1. Normalize & validate verified raw pipe-delimited extraction chunks into
     `assets/data/icbf_tcac.json`:
       python3 scripts/parse_icbf_tcac.py \\
         --input-tsv path/to/tcac_chunks*.tsv \\
         --output assets/data/icbf_tcac.json

  2. Reproducible direct OCR extraction from `./tcac_web.pdf` (merges BOTH odd
     proximate pages AND even mineral/vitamin/fatty-acid pages by food code;
     requires `pdftoppm` and `tesseract` on PATH):
       python3 scripts/parse_icbf_tcac.py \\
         --pdf tcac_web.pdf \\
         --output assets/data/icbf_tcac.json

  3. Validate & audit an existing `assets/data/icbf_tcac.json`:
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

# Left-page (odd) column X-boundaries as fractions of page width (derived from
# native 831x831 table geometry where each numeric column is 34 px wide).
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

# Right-page (even) column X-boundaries for 21-column spreads (includes
# Ácidos Grasos y Colesterol: groups A, D, E, F, G, J, N, R, S).
RIGHT_COL_X_RATIO_21: list[tuple[str, float, float]] = [
    ("calcium", 0.065, 0.106),
    ("iron", 0.106, 0.147),
    ("sodium", 0.147, 0.188),
    ("phosphorus", 0.188, 0.229),
    ("iodine", 0.229, 0.270),
    ("zinc", 0.270, 0.311),
    ("magnesium", 0.311, 0.352),
    ("potassium", 0.352, 0.393),
    ("thiamin", 0.393, 0.434),
    ("riboflavin", 0.434, 0.475),
    ("niacin", 0.475, 0.516),
    ("folate", 0.516, 0.557),
    ("vit_b12", 0.557, 0.598),
    ("vit_c", 0.598, 0.639),
    ("vit_a", 0.639, 0.680),
    ("sat_fat", 0.680, 0.721),
    ("mono_fat", 0.721, 0.762),
    ("poly_fat", 0.762, 0.803),
    ("cholesterol", 0.803, 0.844),
    ("edible_pct", 0.844, 0.885),
    ("code", 0.885, 0.945),
]

# Right-page (even) column X-boundaries for 17-column spreads (without
# Ácidos Grasos y Colesterol: groups B, C, H, K, L, P, T).
RIGHT_COL_X_RATIO_17: list[tuple[str, float, float]] = [
    ("calcium", 0.065, 0.116),
    ("iron", 0.116, 0.167),
    ("sodium", 0.167, 0.218),
    ("phosphorus", 0.218, 0.269),
    ("iodine", 0.269, 0.320),
    ("zinc", 0.320, 0.371),
    ("magnesium", 0.371, 0.422),
    ("potassium", 0.422, 0.473),
    ("thiamin", 0.473, 0.524),
    ("riboflavin", 0.524, 0.575),
    ("niacin", 0.575, 0.626),
    ("folate", 0.626, 0.677),
    ("vit_b12", 0.677, 0.728),
    ("vit_c", 0.728, 0.779),
    ("vit_a", 0.779, 0.830),
    ("edible_pct", 0.830, 0.885),
    ("code", 0.885, 0.945),
]

RIGHT_MERGED_FIELDS: tuple[str, ...] = (
    "calcium",
    "iron",
    "sodium",
    "zinc",
    "magnesium",
    "potassium",
    "vit_b12",
    "sat_fat",
    "cholesterol",
)

# ICBF groups whose even pages include the 4 fatty-acid & cholesterol columns.
GROUPS_WITH_FATTY_ACIDS: set[str] = {"A", "D", "E", "F", "G", "J", "N", "R", "S"}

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

# Yield divisor for normalizing ICBF TCAC 2018 p. 42 erratum on A011
# ("Arroz integral, cocido, sin sal", which erroneously printed dry-grain
# 11.5% moisture / 370 kcal values). Dividing by 3.0 matches standard cooked
# brown rice hydration (~70% moisture, 123 kcal / 100 g, USDA FDC #169704).
A011_COOKED_HYDRATION_YIELD = 3.0
A011_ERRATUM_NOTE = (
    "Estimated cooked values (adjusted from ICBF TCAC 2018 p. 42 source erratum): "
    "the official table printed dry/raw brown rice composition (11.5% moisture, "
    "370 kcal/100 g) under the label 'Arroz integral, cocido, sin sal'. Values were "
    "estimated by dividing by 3 (1:3 cooked hydration yield, ~123 kcal/100 g) and "
    "are marked as icbf_estimated rather than unaltered official figures."
)


def strip_accents(text: str) -> str:
    return "".join(
        ch
        for ch in unicodedata.normalize("NFD", text)
        if unicodedata.category(ch) != "Mn"
    )


def normalize_ocr_code(raw: str) -> str:
    """Cleans common 7px OCR confusions on ICBF 4-char codes (e.g. AD01 -> A001)."""
    cleaned = re.sub(r"[^A-Za-z0-9]", "", raw).upper()
    if len(cleaned) == 4 and cleaned[0].isalpha():
        digits = (
            cleaned[1:]
            .replace("D", "0")
            .replace("O", "0")
            .replace("Q", "0")
            .replace("I", "1")
            .replace("L", "1")
            .replace("S", "5")
            .replace("B", "8")
        )
        return cleaned[0] + digits
    return cleaned


def parse_nutrient_value(raw: str | None) -> float | None:
    """Normalizes a single TCAC numeric cell:
    - blank / '-' / '—' / 'ND' / 'N/D' -> None (JSON null, never 0.0!)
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
    if any(
        tok in norm
        for tok in (
            "precocido",
            "precocida",
            "enlatado",
            "enlatada",
            "enlatadas",
            "en conserva",
            "encurtida",
        )
    ):
        return "processed"
    if any(
        tok in norm
        for tok in (
            "cocido",
            "cocida",
            "cocidos",
            "cocidas",
            "hervido",
            "hervida",
            "escaldada",
            "escaldado",
        )
    ):
        return "cooked"
    if any(
        tok in norm
        for tok in ("deshidratado", "deshidratada", "liofilizado", "en polvo", ", seco", ", seca")
    ):
        return "dried"
    if any(tok in norm for tok in ("crudo", "cruda", "crudos", "crudas", "fresco", "fresca")):
        return "raw"
    return None


def infer_category(
    group: str,
    name_es: str,
    protein: float | None,
    fat: float | None,
    carbs: float | None,
) -> str:
    """Maps ICBF TCAC food group (A–T) + macro profile to MacroLab's 6 categories."""
    g = group.strip().upper()
    norm = strip_accents(name_es).lower()
    p = protein or 0.0
    f = fat or 0.0
    c = carbs or 0.0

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
        if (
            any(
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
            )
            and f >= 10.0
        ):
            return "fat"
        return "veggie_fruit"
    if g == "D":
        return "fat"
    if g in {"E", "F", "J"}:
        return "protein"
    if g == "G":
        return "protein" if p >= 12.0 else "dairy_other"
    if g in {"H", "L"}:
        return "dairy_other"
    if g == "K":
        return "carb"
    if g == "N":
        if p >= 12.0:
            return "protein"
        if f >= 25.0:
            return "fat"
        return "dairy_other"
    if g == "P":
        if f >= 20.0:
            return "fat"
        if p >= 15.0:
            return "protein"
        if c >= 20.0:
            return "carb"
        return "veggie_fruit"
    if g == "R":
        return "protein" if p >= 15.0 else "carb"
    if g == "S":
        return "complete_meal"
    if g == "T":
        if f >= 35.0:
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


def apply_known_source_errata(
    record: dict[str, Any],
    moisture: float | None = None,
) -> tuple[dict[str, Any], list[str]]:
    """Corrects verified printing errata in the official ICBF TCAC 2018 PDF.

    Specifically:
      - `A011` (`Arroz integral, cocido, sin sal`): PDF p. 42 erroneously
        printed dry/raw brown rice composition (11.5% moisture, 370 kcal/100 g,
        77.3 g carbs). When detected, scales per-100g nutrients by `1/3.0` to
        standard cooked brown rice hydration (~123 kcal/100 g) and attaches a
        transparent `sourceErratumNote`.
    """
    notes: list[str] = []
    if record.get("code") == "A011":
        kcal = record.get("caloriesPer100g")
        is_dry_erratum = (kcal is not None and kcal >= 300.0) or (
            moisture is not None and moisture < 25.0
        )
        if is_dry_erratum:
            scalable_fields = (
                "caloriesPer100g",
                "proteinPer100g",
                "carbsPer100g",
                "availableCarbsPer100g",
                "fatsPer100g",
                "fiberPer100g",
                "sodiumMgPer100g",
                "saturatedFatPer100g",
                "cholesterolMg",
                "calciumMg",
                "ironMg",
                "potassiumMg",
                "vitaminB12Mcg",
                "magnesiumMg",
                "zincMg",
            )
            for field in scalable_fields:
                val = record.get(field)
                if val is not None:
                    digits = 0 if field == "caloriesPer100g" else 1
                    record[field] = round(val / A011_COOKED_HYDRATION_YIELD, digits)
            record["source"] = "icbf_estimated"
            record["sourceErratumNote"] = A011_ERRATUM_NOTE
            notes.append(
                "A011 (Arroz integral, cocido, sin sal): applied 1:3 cooked hydration "
                f"correction for ICBF PDF dry-grain erratum -> {record['caloriesPer100g']} kcal/100g"
            )
    return record, notes


def merge_spread_rows(
    left_rows: dict[str, dict[str, str]],
    right_rows: dict[str, dict[str, str]],
) -> list[dict[str, str]]:
    """Merges odd-page (proximate) and even-page (minerals/vitamins/fats) rows
    by normalized food `code`, preserving missing values as empty strings
    (which later normalize to `None`/`null`, never `0.0`).
    """
    merged: list[dict[str, str]] = []
    for code in sorted(left_rows.keys()):
        combined = {col: "" for col in TSV_COLUMNS}
        combined.update(left_rows[code])
        right = right_rows.get(code)
        if right:
            for field in RIGHT_MERGED_FIELDS:
                if field in right and right[field] != "":
                    combined[field] = right[field]
        combined["code"] = code
        if not combined.get("group"):
            combined["group"] = code[0]
        merged.append(combined)
    return merged


def build_normalized_record(row: dict[str, str]) -> tuple[dict[str, Any], list[str]]:
    """Converts a raw TCAC row dict into a MacroLab-ready normalized record + warnings.

    Missing/unknown cells remain `None` (`null` in JSON) across both macros and
    micronutrients — never coerced to `0.0`.
    """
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

    # Keep `None` as `None` (never fabricate `0.0`); use carbs_avail only when
    # carbs_tot is missing and carbs_avail was explicitly measured.
    resolved_carbs = carbs_tot if carbs_tot is not None else carbs_avail

    warnings: list[str] = []

    # Physical invariant 1: Proximate mass balance (water + P + F + C + ash ≈ 100 g)
    if (
        moisture is not None
        and ash is not None
        and protein is not None
        and fat is not None
        and resolved_carbs is not None
    ):
        prox_sum = moisture + protein + fat + resolved_carbs + ash
        is_alcoholic = group == "H" and "alcohol" in strip_accents(name_es).lower()
        if not is_alcoholic and not (94.0 <= prox_sum <= 106.0):
            warnings.append(
                f"{code} ({name_es}): proximate sum={prox_sum:.1f}g "
                f"(H2O={moisture}, P={protein}, F={fat}, C={resolved_carbs}, ash={ash})"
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
        if diff > 2.5 and not (carbs_avail == 0.0 and fiber == 0.0):
            warnings.append(
                f"{code} ({name_es}): carbs_tot={carbs_tot} vs "
                f"avail({carbs_avail})+fiber({fiber})={carbs_avail + fiber:.1f}"
            )

    # Physical invariant 4: Atwater 4*P + 4*C + 9*F consistency (>25% discrepancy)
    is_alcoholic = group == "H" and "alcohol" in strip_accents(name_es).lower()
    if (
        not is_alcoholic
        and kcal >= 40
        and protein is not None
        and fat is not None
        and resolved_carbs is not None
    ):
        atwater_total = protein * 4.0 + fat * 9.0 + resolved_carbs * 4.0
        if abs(atwater_total - kcal) / kcal > 0.25:
            warnings.append(
                f"{code} ({name_es}): kcal={kcal} vs 4P+4C+9F={atwater_total:.0f} "
                f"(P={protein}, F={fat}, C={resolved_carbs}, Fib={fiber})"
            )

    prep = infer_preparation(name_es)
    category = infer_category(group, name_es, protein, fat, resolved_carbs)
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
        "proteinPer100g": protein,
        "carbsPer100g": resolved_carbs,
        "availableCarbsPer100g": carbs_avail,
        "fatsPer100g": fat,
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

    record, errata_notes = apply_known_source_errata(record, moisture=moisture)
    warnings.extend(errata_notes)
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
                        f"{path}:{line_no}: expected {len(TSV_COLUMNS)} columns, "
                        f"got {len(parts)}: {line[:100]}"
                    )
                row = dict(zip(TSV_COLUMNS, parts))
                record, warnings = build_normalized_record(row)
                code = record["code"]
                if code in records_by_code:
                    all_warnings.append(
                        f"Duplicate code {code} encountered in {path}:{line_no}"
                    )
                records_by_code[code] = record
                all_warnings.extend(warnings)

    ordered = [records_by_code[k] for k in sorted(records_by_code.keys())]
    return ordered, all_warnings


def _parse_ocr_tsv_lines(tsv_text: str, img_w: int) -> list[list[tuple[float, str]]]:
    """Groups Tesseract TSV words into sorted lines of `(x_center_ratio, text)`."""
    lines: dict[tuple[str, str, str], list[tuple[float, str]]] = {}
    for rec in csv.DictReader(io.StringIO(tsv_text), delimiter="\t"):
        txt = (rec.get("text") or "").strip()
        if not txt:
            continue
        key = (rec["block_num"], rec["par_num"], rec["line_num"])
        x_center = (int(rec["left"]) + int(rec["width"]) / 2.0) / float(img_w)
        lines.setdefault(key, []).append((x_center, txt))

    grouped: list[list[tuple[float, str]]] = []
    for words in lines.values():
        words.sort()
        grouped.append(words)
    return grouped


def parse_odd_page_tsv(tsv_text: str, img_w: int) -> dict[str, dict[str, str]]:
    """Extracts proximate analysis rows keyed by `code` from an odd TCAC page TSV."""
    rows: dict[str, dict[str, str]] = {}
    for words in _parse_ocr_tsv_lines(tsv_text, img_w):
        buckets: dict[str, list[str]] = {col: [] for col, _, _ in LEFT_COL_X_RATIO}
        for x_ratio, token in words:
            for col, x0, x1 in LEFT_COL_X_RATIO:
                if x0 <= x_ratio < x1:
                    buckets[col].append(token)
                    break
        code = normalize_ocr_code("".join(buckets["code"]))
        if not CODE_PATTERN.match(code):
            continue
        row = {
            "code": code,
            "group": code[0],
            "name": " ".join(buckets["name"]).strip(),
        }
        for col in (
            "moisture",
            "kcal",
            "kj",
            "protein",
            "fat",
            "carbs_tot",
            "carbs_avail",
            "fiber",
            "ash",
        ):
            row[col] = "".join(buckets[col]).strip()
        rows[code] = row
    return rows


def parse_even_page_tsv(
    tsv_text: str,
    img_w: int,
    has_fatty_acids: bool | None = None,
) -> dict[str, dict[str, str]]:
    """Extracts minerals, vitamins, saturated fat, and cholesterol rows keyed by
    `code` from an even TCAC page TSV.

    Automatically detects 21-column vs 17-column spreads from the food group
    code on each row when [has_fatty_acids] is `None`.
    """
    rows: dict[str, dict[str, str]] = {}
    for words in _parse_ocr_tsv_lines(tsv_text, img_w):
        # Rightmost column holds the row's food code (e.g. A001, T025).
        code_tokens = [tok for x_ratio, tok in words if x_ratio >= 0.885]
        code = normalize_ocr_code("".join(code_tokens))
        if not CODE_PATTERN.match(code):
            continue

        use_21 = (
            has_fatty_acids
            if has_fatty_acids is not None
            else (code[0] in GROUPS_WITH_FATTY_ACIDS)
        )
        schema = RIGHT_COL_X_RATIO_21 if use_21 else RIGHT_COL_X_RATIO_17
        buckets: dict[str, list[str]] = {col: [] for col, _, _ in schema}
        for x_ratio, token in words:
            for col, x0, x1 in schema:
                if x0 <= x_ratio < x1:
                    buckets[col].append(token)
                    break

        extracted: dict[str, str] = {"code": code}
        for field in RIGHT_MERGED_FIELDS:
            extracted[field] = "".join(buckets.get(field, [])).strip()
        rows[code] = extracted
    return rows


def _render_and_ocr_page(pdf_path: Path, page: int, dpi: int, tmpdir: str) -> tuple[str, int]:
    """Renders a single PDF page with `pdftoppm` and runs `tesseract ... tsv`."""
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
        raise RuntimeError(f"Page {page}: no rendered PNG found")
    img_path = png_files[0]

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
    return tsv_out, img_w


def extract_from_pdf_ocr(
    pdf_path: Path,
    start_page: int = 43,
    end_page: int = 108,
    dpi: int = 300,
) -> tuple[list[dict[str, Any]], list[str]]:
    """Reproducible direct OCR extractor for rasterized `tcac_web.pdf` spreads.

    Processes BOTH every odd page (proximate analysis: calories, macros, fiber)
    AND its paired even page (minerals, vitamins, saturated fat, cholesterol)
    and merges them by food `code`.
    """
    records_by_code: dict[str, dict[str, Any]] = {}
    warnings: list[str] = []

    with tempfile.TemporaryDirectory(prefix="icbf_tcac_") as tmpdir:
        for odd_page in range(start_page, end_page + 1, 2):
            even_page = odd_page + 1
            try:
                odd_tsv, odd_w = _render_and_ocr_page(pdf_path, odd_page, dpi, tmpdir)
            except Exception as err:
                warnings.append(f"Page {odd_page}: OCR failed ({err})")
                continue

            left_rows = parse_odd_page_tsv(odd_tsv, odd_w)

            right_rows: dict[str, dict[str, str]] = {}
            if even_page <= end_page:
                try:
                    even_tsv, even_w = _render_and_ocr_page(pdf_path, even_page, dpi, tmpdir)
                    right_rows = parse_even_page_tsv(even_tsv, even_w)
                except Exception as err:
                    warnings.append(f"Page {even_page}: even-page OCR failed ({err})")

            for combined_row in merge_spread_rows(left_rows, right_rows):
                code = combined_row["code"]
                try:
                    rec_obj, rec_warns = build_normalized_record(combined_row)
                    records_by_code[code] = rec_obj
                    warnings.extend(rec_warns)
                except ValueError as err:
                    warnings.append(f"Spread {odd_page}/{even_page} {code}: {err}")

    ordered = [records_by_code[k] for k in sorted(records_by_code.keys())]
    return ordered, warnings


def validate_output_json(json_path: Path) -> int:
    with open(json_path, "r", encoding="utf-8") as fh:
        data = json.load(fh)
    if not isinstance(data, list) or len(data) == 0:
        print(f"ERROR: {json_path} is not a non-empty JSON array.", file=sys.stderr)
        return 1

    seen_codes: set[str] = set()
    errors: list[str] = []
    groups: dict[str, int] = {}

    nullable_numeric_fields = (
        "proteinPer100g",
        "carbsPer100g",
        "availableCarbsPer100g",
        "fatsPer100g",
        "fiberPer100g",
        "sodiumMgPer100g",
        "saturatedFatPer100g",
        "cholesterolMg",
        "calciumMg",
        "ironMg",
        "potassiumMg",
        "vitaminB12Mcg",
        "magnesiumMg",
        "zincMg",
    )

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
            errors.append(
                f"{code}: expected source='icbf_official', got {item.get('source')!r}"
            )

        kcal = item.get("caloriesPer100g")
        if not isinstance(kcal, (int, float)) or kcal < 0 or kcal > 950:
            errors.append(f"{code}: invalid caloriesPer100g={kcal!r}")

        for field in nullable_numeric_fields:
            val = item.get(field)
            if val is not None and (not isinstance(val, (int, float)) or val < 0):
                errors.append(f"{code}: invalid {field}={val!r}")

    print(
        f"Validated {len(data)} ICBF TCAC foods across {len(groups)} groups: "
        f"{dict(sorted(groups.items()))}"
    )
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
        help="Path to tcac_web.pdf for direct odd+even spread OCR extraction.",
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
