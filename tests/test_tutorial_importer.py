import csv
import io
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
from import_tutorial_script import import_rows


class TutorialImporterTests(unittest.TestCase):
    def apply(self, **overrides):
        fixture = dict(lesson_id="example", step_no="1", narration_text="Fixture text",
                       source_url="https://example.invalid/", approver="Fixture",
                       approval_date="2024-02-29", component_ids="known")
        fixture.update(overrides)
        stream = io.StringIO()
        writer = csv.DictWriter(stream, list(fixture))
        writer.writeheader()
        writer.writerow(fixture)
        stream.seek(0)
        return import_rows({"lessons": [{"id": "example", "steps": [{}]}]},
                           {"components": [{"id": "known"}]}, csv.DictReader(stream))

    def test_valid(self):
        self.assertEqual(self.apply()["lessons"][0]["steps"][0]["narration_text"], "Fixture text")

    def test_rejections(self):
        for field, value, message in [
            ("narration_text", "", "narration_text"),
            ("source_url", "", "source_url"),
            ("approver", "", "approver"),
            ("approval_date", "2025-02-29", "approval_date"),
            ("component_ids", "unknown", "unknown component ID"),
        ]:
            with self.subTest(field=field), self.assertRaisesRegex(ValueError, message):
                self.apply(**{field: value})
