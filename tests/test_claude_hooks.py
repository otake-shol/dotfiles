#!/usr/bin/env python3
"""Claude Code のフック設定の静的検査。

settings.json のフックが、イベントの対応しない型を使っていないことと、
参照するスクリプトが存在して実行できることを確かめる。
PreCompact に prompt 型を置いても Claude Code は何も実行せず、エラーも出さない。
この種の「動いていない設定」をコミット前に止めるための検査。
"""
import json
import os
import subprocess
import unittest
from pathlib import Path

ROOT = Path(__file__).parents[1]
CLAUDE_DIR = ROOT / "stow/claude/.claude"
SETTINGS = CLAUDE_DIR / "settings.json"
PRE_COMPACT = CLAUDE_DIR / "hooks/pre-compact.sh"
HOOK_PREFIX = "~/.claude/hooks/"
STDOUT_LIMIT = 10000

# 出典: https://code.claude.com/docs/en/hooks の「Prompt-based hooks」（2026-12-13 確認）。
# Claude Code の更新で対応イベントが増えたら、この一覧を公式の記述に合わせる。
ALL_TYPES_EVENTS = {
    "PermissionDenied", "PostToolBatch", "PostToolUse", "PostToolUseFailure",
    "PreToolUse", "Stop", "SubagentStop", "TaskCompleted", "TaskCreated",
    "TeammateIdle", "UserPromptExpansion", "UserPromptSubmit",
}


def supported_types(event):
    """そのイベントで動くフックの型。"""
    if event == "Setup":
        return {"command"}
    if event == "SessionStart":
        return {"command", "mcp_tool"}
    types = {"command", "http", "mcp_tool"}
    if event in ALL_TYPES_EVENTS or event == "PermissionRequest":
        types.add("prompt")
    if event in ALL_TYPES_EVENTS:
        types.add("agent")
    return types


def iter_hooks(settings):
    """(イベント, フック定義) を順に返す。"""
    for event, groups in settings.get("hooks", {}).items():
        for group in groups:
            for hook in group.get("hooks", []):
                yield event, hook


def unsupported_hooks(settings):
    """イベントが対応しない型のフックを「イベント:型」の一覧で返す。"""
    return [
        f"{event}:{hook.get('type')}"
        for event, hook in iter_hooks(settings)
        if hook.get("type") not in supported_types(event)
    ]


def load_settings():
    return json.loads(SETTINGS.read_text(encoding="utf-8"))


def run_pre_compact(stdin_text):
    return subprocess.run([str(PRE_COMPACT)], input=stdin_text, capture_output=True,
                          text=True, timeout=10, check=False)


class HookTypeTest(unittest.TestCase):
    def test_settings_use_only_supported_hook_types(self):
        self.assertEqual(unsupported_hooks(load_settings()), [])

    def test_prompt_hook_on_pre_compact_is_rejected(self):
        broken = {"hooks": {"PreCompact": [{"hooks": [{"type": "prompt", "prompt": "x"}]}]}}
        self.assertEqual(unsupported_hooks(broken), ["PreCompact:prompt"])

    def test_agent_hook_on_permission_request_is_rejected(self):
        broken = {"hooks": {"PermissionRequest": [{"hooks": [
            {"type": "prompt", "prompt": "x"}, {"type": "agent", "prompt": "x"}]}]}}
        self.assertEqual(unsupported_hooks(broken), ["PermissionRequest:agent"])

    def test_http_hook_on_session_start_is_rejected(self):
        broken = {"hooks": {"SessionStart": [{"hooks": [
            {"type": "command", "command": "true"}, {"type": "http", "url": "http://localhost"}]}]}}
        self.assertEqual(unsupported_hooks(broken), ["SessionStart:http"])


class HookScriptTest(unittest.TestCase):
    def test_referenced_scripts_exist_and_are_executable(self):
        scripts = sorted({
            hook["command"].split()[0][len(HOOK_PREFIX):]
            for _, hook in iter_hooks(load_settings())
            if hook.get("type") == "command" and hook.get("command", "").startswith(HOOK_PREFIX)
        })
        self.assertIn("pre-compact.sh", scripts)
        for name in scripts:
            path = CLAUDE_DIR / "hooks" / name
            self.assertTrue(path.is_file(), f"{name} が無い")
            self.assertTrue(os.access(path, os.X_OK), f"{name} に実行権限が無い")


class PreCompactTest(unittest.TestCase):
    def test_prints_plain_text_instructions(self):
        result = run_pre_compact(json.dumps({
            "hook_event_name": "PreCompact", "trigger": "auto", "custom_instructions": None}))
        self.assertEqual(result.returncode, 0)
        self.assertIn("STATE.md", result.stdout)
        self.assertLessEqual(len(result.stdout), STDOUT_LIMIT)
        # 「{」で始まる出力は JSON として解釈され、指示として渡らない
        self.assertFalse(result.stdout.lstrip().startswith("{"))

    def test_never_blocks_compaction(self):
        # 終了コード2はコンパクションを止める。入力が壊れていても0で終える
        for stdin_text in ("", "not json", "{"):
            self.assertEqual(run_pre_compact(stdin_text).returncode, 0, repr(stdin_text))


if __name__ == "__main__":
    unittest.main()
