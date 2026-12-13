#!/usr/bin/env python3
"""bin/check-shared-instructions の判定の検査。

CLAUDE.md と Codex の AGENTS.md に二重に持つ節について、片方だけの変更・
節の欠落・一覧もれを見つけ、空白だけの違いでは落ちないことを確かめる。
"""
import contextlib
import io
import runpy
import tempfile
import unittest
from pathlib import Path

BIN = Path(__file__).parents[1] / "bin"
check = runpy.run_path(str(BIN / "check-shared-instructions"))
compare = check["compare"]
split_sections = check["split_sections"]
main = check["main"]

SHARED = ("共通の決まり",)
CLAUDE = """# グローバル設定

## 共通の決まり

- 一つめ
- 二つめ

## Claude だけの節

- 委譲のしかた
"""
CODEX = """# Global Codex Instructions

## Language

- Default to Japanese.

## 共通の決まり

- 一つめ
- 二つめ

## Working Style

- Read the local code.
"""


class CompareTest(unittest.TestCase):
    def test_identical_shared_section_passes(self):
        self.assertEqual(compare(CLAUDE, CODEX, SHARED), [])

    def test_line_added_to_one_side_is_reported_with_the_line(self):
        claude = CLAUDE.replace("- 二つめ\n", "- 二つめ\n- 三つめ\n")
        problems = compare(claude, CODEX, SHARED)
        self.assertEqual(len(problems), 1)
        self.assertIn("「共通の決まり」の本文が食い違っている", problems[0])
        self.assertIn("-- 三つめ", problems[0])

    def test_reworded_line_is_reported(self):
        problems = compare(CLAUDE, CODEX.replace("- 一つめ", "- 一つめ（改）"), SHARED)
        self.assertEqual(len(problems), 1)
        self.assertIn("+- 一つめ（改）", problems[0])

    def test_section_missing_on_one_side_is_reported(self):
        problems = compare(CLAUDE, CODEX.replace("## 共通の決まり", "## 別の見出し"), SHARED)
        self.assertEqual(problems, ["「共通の決まり」が Codex の AGENTS.md に無い"])

    def test_section_missing_on_both_sides_names_both_files(self):
        problems = compare(CLAUDE, CODEX, ("どちらにも無い節",))
        self.assertIn("「どちらにも無い節」が CLAUDE.md・Codex の AGENTS.md に無い", problems)

    def test_undeclared_heading_on_both_sides_is_reported(self):
        both = "\n## 増えた節\n\n- 同じ\n"
        problems = compare(CLAUDE + both, CODEX + both, SHARED)
        self.assertEqual(len(problems), 1)
        self.assertIn("「増えた節」が両方にあるが共通の節の一覧に無い", problems[0])

    def test_trailing_spaces_and_extra_blank_lines_do_not_count(self):
        claude = CLAUDE.replace("- 一つめ\n", "- 一つめ  \n").replace("- 二つめ\n\n", "- 二つめ\n\n\n")
        self.assertEqual(compare(claude, CODEX, SHARED), [])

    def test_subsection_belongs_to_its_parent_section(self):
        claude = CLAUDE.replace("- 二つめ\n", "- 二つめ\n\n### 補足\n\n- 細目\n")
        problems = compare(claude, CODEX, SHARED)
        self.assertEqual(len(problems), 1)
        self.assertIn("-### 補足", problems[0])


class SplitSectionsTest(unittest.TestCase):
    def test_heading_inside_code_fence_is_not_a_section(self):
        text = "## 例\n\n```markdown\n## 共通の決まり\n```\n\n## 次\n"
        self.assertEqual([name for name, _ in split_sections(text)], ["例", "次"])

    def test_text_before_the_first_heading_is_ignored(self):
        self.assertEqual(split_sections("# 題\n\n前置き\n\n## 節\n\n本文\n"), [("節", "本文")])


def shared_doc():
    """検査対象の共通節をすべて持つ最小の文書。節が増えてもテストを直さずに済むよう一覧から作る。"""
    return "".join(f"## {name}\n\n- 本文{i}\n\n" for i, name in enumerate(check["SHARED_SECTIONS"]))


class MainTest(unittest.TestCase):
    def run_main(self, claude, codex):
        with tempfile.TemporaryDirectory() as tmp:
            claude_path, codex_path = Path(tmp) / "CLAUDE.md", Path(tmp) / "AGENTS.md"
            claude_path.write_text(claude, encoding="utf-8")
            codex_path.write_text(codex, encoding="utf-8")
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                code = main(["--claude", str(claude_path), "--codex", str(codex_path)])
        return code, out.getvalue()

    def test_mismatch_exits_1_and_prints_the_repair(self):
        changed = check["SHARED_SECTIONS"][1]
        code, out = self.run_main(shared_doc(), shared_doc().replace("- 本文1", "- 本文1（古い）"))
        self.assertEqual(code, 1)
        self.assertIn(f"✗ 「{changed}」の本文が食い違っている", out)
        self.assertIn("修復:", out)

    def test_match_exits_0(self):
        code, out = self.run_main(shared_doc(), "## Language\n\n- ja\n\n" + shared_doc())
        self.assertEqual(code, 0)
        self.assertIn("✓", out)


if __name__ == "__main__":
    unittest.main()
