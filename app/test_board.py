"""Run with: python3 -m unittest"""

import html
import json
import tempfile
import unittest
from pathlib import Path

import board
import settings


class BoardTest(unittest.TestCase):
    def test_every_crew_card_is_complete(self):
        self.assertGreaterEqual(len(board.load_crew()), 1)

    def test_incomplete_card_names_the_file_and_the_gap(self):
        with tempfile.TemporaryDirectory() as folder:
            Path(folder, "bob.json").write_text(json.dumps({"name": "Bob", "role": "Cook"}))
            with self.assertRaisesRegex(ValueError, "bob.json is missing: status"):
                board.load_crew(folder)

    def test_summary_counts_people(self):
        self.assertEqual(board.crew_summary([{}]), "1 crew member aboard")
        self.assertEqual(board.crew_summary([{}, {}]), "2 crew members aboard")

    def test_page_shows_settings_and_escapes_html(self):
        page = board.render_page([{"name": "<Ada>", "role": "Navigator", "status": "Aboard"}])
        self.assertIn(html.escape(settings.MOTTO), page)
        self.assertIn("&lt;Ada&gt;", page)
        self.assertNotIn("<Ada>", page)


if __name__ == "__main__":
    unittest.main()
