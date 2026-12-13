#!/usr/bin/env python3
"""Claude Code の権限ルールの静的検査。

settings.json は複数のセッションやアプリが書き換える。確認や拒否のルールが
気づかないうちに消えると、送信やまとめてステージが確認なしで通るようになる。
決めたルールが残っていることを確かめる。ルールが実際に効くことは
docs/claude-code-settings.md の「確かめた挙動」に記録している。
"""
import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).parents[1]
USER_SETTINGS = ROOT / "stow/claude/.claude/settings.json"
PROJECT_SETTINGS = ROOT / ".claude/settings.json"

# 他人に届く操作。送る前に文面と宛先を確認する（グローバルの CLAUDE.md「コミットと対外発信」）。
OUTBOUND_ASK = {
    "Bash(gh pr comment *)",
    "Bash(gh issue comment *)",
    "Bash(gh pr review *)",
    "mcp__claude_ai_Slack__slack_send_message",
    "mcp__claude_ai_Slack__slack_schedule_message",
    "mcp__claude_ai_Gmail__send_message",
    "mcp__claude_ai_Gmail__reply",
    "mcp__claude_ai_Gmail__forward",
}

# まとめてステージ。~/.claude がこのリポジトリへのリンクで、他のセッションやアプリの
# 変更が作業ツリーに混ざるため、このリポジトリのセッションでは拒否する。
SWEEP_DENY = {
    "Bash(git add -A*)",
    "Bash(git add --all*)",
    "Bash(git add -u*)",
    "Bash(git add --update*)",
    "Bash(git add .)",
    "Bash(git commit -a*)",
    "Bash(git commit --all*)",
    "Bash(git -C * add -A*)",
    "Bash(git -C * add --all*)",
    "Bash(git -C * add -u*)",
}

# push 前の検査（公開してよい内容かの確認）を飛ばす push。黙って飛ばせないよう確認する。
PUSH_HOOK_SKIP_ASK = {
    "Bash(git push --no-verify*)",
    "Bash(git push * --no-verify*)",
}

MCP_RULE = re.compile(r"^mcp__[A-Za-z0-9_-]+?__[A-Za-z0-9_-]+$")


def permissions(path):
    return json.loads(path.read_text(encoding="utf-8")).get("permissions", {})


class UserSettingsTest(unittest.TestCase):
    def test_outbound_operations_ask_first(self):
        missing = OUTBOUND_ASK - set(permissions(USER_SETTINGS).get("ask", []))
        self.assertEqual(missing, set(), "他人に届く操作の確認ルールが消えている")

    def test_push_hook_skip_asks_first(self):
        missing = PUSH_HOOK_SKIP_ASK - set(permissions(USER_SETTINGS).get("ask", []))
        self.assertEqual(missing, set(), "push 前の検査を飛ばす push の確認ルールが消えている")

    def test_mcp_rules_name_a_server_and_a_tool(self):
        rules = [rule for rule in permissions(USER_SETTINGS).get("ask", []) if rule.startswith("mcp__")]
        self.assertEqual([rule for rule in rules if not MCP_RULE.match(rule)], [])


class ProjectSettingsTest(unittest.TestCase):
    def test_sweeping_stage_is_denied_in_this_repo(self):
        missing = SWEEP_DENY - set(permissions(PROJECT_SETTINGS).get("deny", []))
        self.assertEqual(missing, set(), "まとめてステージの拒否ルールが消えている")

    def test_project_settings_only_restrict(self):
        # 公開リポジトリのプロジェクト設定は、clone して Claude Code で開いた人にも適用される。
        # 許可やフックを足さず、制限だけを書く。
        settings = json.loads(PROJECT_SETTINGS.read_text(encoding="utf-8"))
        self.assertEqual(set(settings) - {"$schema", "permissions"}, set())
        self.assertEqual(set(settings["permissions"]) - {"deny", "ask"}, set())


if __name__ == "__main__":
    unittest.main()
