#!/usr/bin/env python3
"""Unit tests for scripts/parse_icbf_tcac.py:
- Merging odd (proximate) + even (minerals/vitamins/fatty-acids) OCR pages by code
- Preserving missing/blank/'-'/'ND' values strictly as None (JSON null, never 0.0)
- Converting 'Tr' (traces) to 0.0
- Correcting the ICBF TCAC 2018 p. 42 A011 cooked brown rice erratum
"""

from __future__ import annotations

import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import parse_icbf_tcac as parser  # noqa: E402


def _make_tsv(words: list[tuple[int, int, str]]) -> str:
    """Builds a minimal Tesseract TSV string from `(line_num, left_px, text)`."""
    header = "level\tpage_num\tblock_num\tpar_num\tline_num\tword_num\tleft\ttop\twidth\theight\tconf\ttext"
    rows = [header]
    for idx, (line_num, left, text) in enumerate(words, start=1):
        rows.append(f"5\t1\t1\t1\t{line_num}\t{idx}\t{left}\t100\t20\t20\t95\t{text}")
    return "\n".join(rows)


class ParseIcbfTcacTests(unittest.TestCase):
    def test_parse_nutrient_value_preserves_null_and_maps_traces(self) -> None:
        for missing in (None, "", "  ", "-", "—", "ND", "n/d", "N.D."):
            self.assertIsNone(parser.parse_nutrient_value(missing))

        for trace in ("Tr", "tr", "trazas"):
            self.assertEqual(parser.parse_nutrient_value(trace), 0.0)

        self.assertEqual(parser.parse_nutrient_value("12,5"), 12.5)
        self.assertEqual(parser.parse_nutrient_value("0,0"), 0.0)

    def test_build_normalized_record_never_coerces_unknown_to_zero(self) -> None:
        row = {col: "" for col in parser.TSV_COLUMNS}
        row.update(
            {
                "code": "A002",
                "group": "A",
                "name": "Almojábana, bogotana, horneada",
                "moisture": "41,3",
                "kcal": "285",
                "kj": "1196",
                "protein": "13,0",
                "fat": "12,3",
                "carbs_tot": "30,6",
                "carbs_avail": "-",
                "fiber": "ND",
                "ash": "2,8",
                "calcium": "320",
                "iron": "2,2",
                "sodium": "",
                "sat_fat": "-",
                "cholesterol": "",
            }
        )
        record, _ = parser.build_normalized_record(row)
        self.assertEqual(record["caloriesPer100g"], 285.0)
        self.assertEqual(record["calciumMg"], 320.0)
        self.assertEqual(record["ironMg"], 2.2)
        self.assertIsNone(record["availableCarbsPer100g"])
        self.assertIsNone(record["fiberPer100g"])
        self.assertIsNone(record["sodiumMgPer100g"])
        self.assertIsNone(record["saturatedFatPer100g"])
        self.assertIsNone(record["cholesterolMg"])
        self.assertIsNone(record["potassiumMg"])

        # Even if a macro cell is ND/blank, it must remain None, not 0.0.
        partial_row = {col: "" for col in parser.TSV_COLUMNS}
        partial_row.update(
            {
                "code": "L099",
                "group": "L",
                "name": "Muestra parcial",
                "kcal": "100",
                "protein": "-",
                "fat": "ND",
                "carbs_tot": "",
            }
        )
        partial_record, _ = parser.build_normalized_record(partial_row)
        self.assertIsNone(partial_record["proteinPer100g"])
        self.assertIsNone(partial_record["fatsPer100g"])
        self.assertIsNone(partial_record["carbsPer100g"])

    def test_merge_odd_and_even_ocr_pages_by_food_code(self) -> None:
        img_w = 1000
        # Odd page: A009 (Group A, 21-col spread) + T025 (Group T, 17-col spread)
        odd_tsv = _make_tsv(
            [
                (1, 80, "A009"),
                (1, 200, "Arroz"),
                (1, 260, "blanco"),
                (1, 575, "62,9"),  # moisture
                (1, 615, "161"),   # kcal
                (1, 655, "683"),   # kj
                (1, 695, "2,3"),   # protein
                (1, 735, "2,1"),   # fat
                (1, 775, "32,5"),  # carbs_tot
                (1, 815, "30,9"),  # carbs_avail
                (1, 855, "1,6"),   # fiber
                (1, 900, "0,1"),   # ash
                (2, 80, "T025"),
                (2, 200, "Lenteja"),
                (2, 260, "cocida"),
                (2, 575, "72,7"),
                (2, 615, "122"),
                (2, 655, "515"),
                (2, 695, "7,7"),
                (2, 735, "0,5"),
                (2, 775, "18,5"),
                (2, 815, "12,0"),
                (2, 855, "6,5"),
                (2, 900, "0,7"),
            ]
        )

        # Even page: right-side columns for A009 (21-col) and T025 (17-col, no sat_fat/chol)
        even_tsv = _make_tsv(
            [
                # A009 (21-col x-ratios)
                (1, 75, "10"),     # calcium
                (1, 115, "0,2"),   # iron
                (1, 155, "4"),     # sodium
                (1, 280, "0,7"),   # zinc
                (1, 320, "9"),     # magnesium
                (1, 360, "34"),    # potassium
                (1, 565, "0,00"),  # vit_b12
                (1, 690, "0,7"),   # sat_fat
                (1, 810, "0"),     # cholesterol
                (1, 900, "A009"),  # code
                # T025 (17-col x-ratios)
                (2, 80, "14"),     # calcium
                (2, 130, "1,7"),   # iron
                (2, 180, "6"),     # sodium
                (2, 335, "1,1"),   # zinc
                (2, 385, "21"),    # magnesium
                (2, 435, "204"),   # potassium
                (2, 690, "0,00"),  # vit_b12
                (2, 900, "T025"),  # code
            ]
        )

        left = parser.parse_odd_page_tsv(odd_tsv, img_w)
        right = parser.parse_even_page_tsv(even_tsv, img_w)
        merged = parser.merge_spread_rows(left, right)
        self.assertEqual(len(merged), 2)

        by_code = {}
        for row in merged:
            rec, _ = parser.build_normalized_record(row)
            by_code[rec["code"]] = rec

        a009 = by_code["A009"]
        self.assertEqual(a009["caloriesPer100g"], 161.0)
        self.assertEqual(a009["calciumMg"], 10.0)
        self.assertEqual(a009["sodiumMgPer100g"], 4.0)
        self.assertEqual(a009["saturatedFatPer100g"], 0.7)
        self.assertEqual(a009["cholesterolMg"], 0.0)

        t025 = by_code["T025"]
        self.assertEqual(t025["caloriesPer100g"], 122.0)
        self.assertEqual(t025["calciumMg"], 14.0)
        self.assertEqual(t025["ironMg"], 1.7)
        self.assertEqual(t025["potassiumMg"], 204.0)
        # 17-column page has no fatty acids/cholesterol -> must remain None!
        self.assertIsNone(t025["saturatedFatPer100g"])
        self.assertIsNone(t025["cholesterolMg"])

    def test_a011_dry_grain_erratum_is_corrected_to_cooked_calories(self) -> None:
        row = {col: "" for col in parser.TSV_COLUMNS}
        row.update(
            {
                "code": "A011",
                "group": "A",
                "name": "Arroz integral, cocido, sin sal",
                "moisture": "11,5",
                "kcal": "370",
                "kj": "1567",
                "protein": "7,5",
                "fat": "2,6",
                "carbs_tot": "77,3",
                "carbs_avail": "73,7",
                "fiber": "3,6",
                "ash": "1,1",
                "sodium": "4",
                "sat_fat": "0,5",
            }
        )
        record, notes = parser.build_normalized_record(row)
        self.assertEqual(record["caloriesPer100g"], 123.0)
        self.assertEqual(record["proteinPer100g"], 2.5)
        self.assertEqual(record["carbsPer100g"], 25.8)
        self.assertEqual(record["fatsPer100g"], 0.9)
        self.assertEqual(record["fiberPer100g"], 1.2)
        self.assertEqual(record["source"], "icbf_estimated")
        self.assertIn("sourceErratumNote", record)
        self.assertTrue(any("A011" in note for note in notes))

    def test_checked_in_icbf_json_has_fixed_a011_and_preserved_nulls(self) -> None:
        json_path = Path(__file__).resolve().parent.parent / "assets" / "data" / "icbf_tcac.json"
        data = json.loads(json_path.read_text(encoding="utf-8"))
        self.assertEqual(len(data), 773)
        by_code = {item["code"]: item for item in data}

        self.assertEqual(by_code["A011"]["caloriesPer100g"], 123.0)
        self.assertEqual(by_code["A011"]["source"], "icbf_estimated")
        self.assertIn("sourceErratumNote", by_code["A011"])
        self.assertIsNone(by_code["A002"]["fiberPer100g"])
        self.assertIsNone(by_code["A002"]["sodiumMgPer100g"])
        self.assertIsNone(by_code["A002"]["saturatedFatPer100g"])


if __name__ == "__main__":
    unittest.main()
