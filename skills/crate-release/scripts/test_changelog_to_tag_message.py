"""Focused rendering and CLI tests; no Git or release side effects."""

import importlib.util
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).with_name("changelog-to-tag-message.py")
SPEC = importlib.util.spec_from_file_location("tag_message", SCRIPT)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)
render = MODULE.render


class RenderTests(unittest.TestCase):
    def test_extracts_only_requested_section_and_renders_headings(self):
        source = """# Changelog
## [Unreleased]
- Future work.
## [1.2.0] - 2026-01-02

### Added
- `crate::Thing`

### Changed
- Migration.
## [1.1.0] - 2025-12-01
- Old work.
"""
        title = "[1.2.0] - 2026-01-02"
        self.assertEqual(
            render("crate", "1.2.0", source),
            f"crate release version 1.2.0\n\n{title}\n{'=' * len(title)}\n\n"
            "Added\n-----\n- `crate::Thing`\n\nChanged\n-------\n- Migration.\n",
        )

    def test_optional_date_and_yanked_suffix(self):
        for suffix in ("", " [YANKED]", " - 2026-01-02", " - 2026-01-02 [YANKED]"):
            with self.subTest(suffix=suffix):
                title = f"[0.2.0-rc.1]{suffix}"
                self.assertEqual(
                    render("a-crate", "0.2.0-rc.1", f"## {title}\n- Entry.\n"),
                    f"a-crate release version 0.2.0-rc.1\n\n{title}\n"
                    f"{'=' * len(title)}\n- Entry.\n",
                )

    def test_missing_version_fails(self):
        with self.assertRaisesRegex(ValueError, "found 0"):
            render("crate", "1.0.0", "## [1.0.1]\n- Other.\n")

    def test_duplicate_version_fails(self):
        with self.assertRaisesRegex(ValueError, "found 2"):
            render("crate", "1.0.0", "## [1.0.0]\n## [1.0.0] - 2026-01-02\n")

    def test_version_is_literal_not_a_regex(self):
        with self.assertRaisesRegex(ValueError, "found 0"):
            render("crate", "1.0.0", "## [1x0x0]\n- Wrong.\n")

    def test_combined_or_unsupported_headings_fail(self):
        for title in ("[1.0.0, 2.0.0]", "[1.0.0] notes", "[1.0.0] - tomorrow"):
            with self.subTest(title=title), self.assertRaises(ValueError):
                render("crate", "1.0.0", f"## {title}\n")

    def test_stops_at_next_heading_even_with_tabs(self):
        for heading in ("##\t[0.9.0]", "# Appendix"):
            with self.subTest(heading=heading):
                result = render("crate", "1.0.0", f"## [1.0.0]\n- Entry.\n{heading}\nOther.\n")
                self.assertTrue(result.endswith("- Entry.\n"))
                self.assertNotIn("Other.", result)

    def test_collapses_blank_runs_and_preserves_bullets(self):
        result = render("crate", "1.0.0", "## [1.0.0]\n\n\n### Fixed\n\n- Éntry.  \n  - Nested.\n\n\n")
        self.assertNotIn("\n\n\n", result)
        self.assertTrue(result.endswith("- Éntry.\n  - Nested.\n"))

    def test_cli_success_and_failure(self):
        with tempfile.TemporaryDirectory() as directory:
            changelog = Path(directory) / "CHANGELOG.md"
            changelog.write_text("## [1.0.0]\n- Entry.\n", encoding="utf-8")
            for version, expected_code in (("1.0.0", 0), ("2.0.0", 1)):
                with self.subTest(version=version):
                    result = subprocess.run(
                        [sys.executable, str(SCRIPT), "crate", version, str(changelog)],
                        capture_output=True, text=True, check=False,
                    )
                    self.assertEqual(result.returncode, expected_code)
                    if expected_code:
                        self.assertEqual(result.stdout, "")
                        self.assertIn("found 0", result.stderr)
                    else:
                        self.assertEqual(result.stdout, render("crate", version, changelog.read_text()))


if __name__ == "__main__":
    unittest.main()
