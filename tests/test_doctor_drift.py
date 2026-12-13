#!/usr/bin/env python3
import json
import os
import runpy
import subprocess
import tempfile
import unittest
from datetime import datetime, timezone
from pathlib import Path

BIN = Path(__file__).parents[1] / "bin"
drift = runpy.run_path(str(BIN / "doctor-drift"))
OK, WARN, FAIL, SKIP = drift["OK"], drift["WARN"], drift["FAIL"], drift["SKIP"]
NOW = 1_800_000_000.0
DAY = drift["HOOK_WINDOW_SECONDS"]
HOME = "/home/tester"


def iso(epoch):
    return datetime.fromtimestamp(epoch, timezone.utc).isoformat().replace("+00:00", "Z")


def log_line(epoch, session="s1", kind="hook_non_blocking_error", event="Stop",
             command="broken-hook stop", stderr="Failed to connect"):
    return json.dumps({
        "type": "attachment",
        "timestamp": iso(epoch),
        "sessionId": session,
        "attachment": {"type": kind, "hookEvent": event, "command": command, "stderr": stderr},
    })


def error(session, event="Stop", command="broken-hook stop", stderr="Failed to connect"):
    return {"session": session, "event": event, "command": command, "stderr": stderr}


def completed(returncode, stdout="", stderr=""):
    return lambda *args, **kwargs: subprocess.CompletedProcess(args, returncode, stdout, stderr)


def found(_name):
    return "/usr/local/bin/tool"


def missing(_name):
    return None


def timed_out(*args, **kwargs):
    raise subprocess.TimeoutExpired(cmd="tool", timeout=1)


class HookLogTest(unittest.TestCase):
    def test_timestamp_is_parsed_as_utc(self):
        self.assertEqual(drift["parse_timestamp"]("2027-01-15T08:00:00.000Z"), NOW)
        self.assertIsNone(drift["parse_timestamp"]("yesterday"))
        self.assertIsNone(drift["parse_timestamp"](None))

    def test_only_failures_inside_the_window_are_collected(self):
        lines = [
            log_line(NOW - 10),
            log_line(NOW - 10, kind="hook_success", stderr="hook_non_blocking_error という語を含む成功"),
            log_line(NOW - DAY - 10),
            log_line(NOW - 5, kind="hook_error_during_execution", session="s2"),
            "not json hook_non_blocking_error",
            json.dumps({"type": "user", "message": "hook_non_blocking_error を調べて"}),
        ]
        errors = list(drift["hook_errors_in"](lines, NOW - DAY))
        self.assertEqual([e["session"] for e in errors], ["s1", "s2"])
        self.assertEqual(errors[0]["command"], "broken-hook stop")

    def test_session_falls_back_to_the_log_name(self):
        line = json.dumps({"type": "attachment", "timestamp": iso(NOW),
                           "attachment": {"type": "hook_non_blocking_error"}})
        errors = list(drift["hook_errors_in"]([line], NOW - DAY, "abc123"))
        self.assertEqual(errors, [{"session": "abc123", "event": "?", "command": "?", "stderr": ""}])

    def test_window_starts_at_the_last_config_change(self):
        with tempfile.TemporaryDirectory() as tmp:
            recent, old = Path(tmp, "settings.json"), Path(tmp, "old.sh")
            recent.write_text("{}")
            old.write_text("")
            os.utime(recent, (NOW - 600, NOW - 600))
            os.utime(old, (NOW - 3 * DAY, NOW - 3 * DAY))
            start = drift["hook_window_start"]
            self.assertEqual(start(NOW, [recent, old, Path(tmp, "missing")]), NOW - 600)
            self.assertEqual(start(NOW, [old]), NOW - DAY)
            self.assertEqual(start(NOW, []), NOW - DAY)


class HookSummaryTest(unittest.TestCase):
    def summarize(self, errors, since=NOW - DAY):
        return drift["summarize_hooks"](errors, since, NOW, 7, HOME)

    def test_no_failure_is_ok(self):
        level, head, details = self.summarize([])
        self.assertEqual((level, details), (OK, []))
        self.assertIn("直近24時間の失敗なし（ログ 7件を検査）", head)

    def test_failures_in_two_sessions_only_warn(self):
        level, head, _ = self.summarize([error("a"), error("a"), error("b")])
        self.assertEqual(level, WARN)
        self.assertIn("2セッションで 3回失敗", head)

    def test_failures_in_three_sessions_fail(self):
        errors = [error("a"), error("b"), error("c", stderr=f"cannot open {HOME}/.state/x.sock")]
        level, head, details = self.summarize(errors)
        self.assertEqual(level, FAIL)
        self.assertIn("3セッションで 3回失敗", head)
        self.assertEqual(details[0], "2回 Stop: broken-hook stop — Failed to connect")
        self.assertEqual(details[1], "1回 Stop: broken-hook stop — cannot open ~/.state/x.sock")

    def test_window_label_shows_the_config_change(self):
        _, head, _ = self.summarize([], since=NOW - 600)
        self.assertIn("設定変更（", head)
        self.assertNotIn("直近24時間", head)


class CheckHooksTest(unittest.TestCase):
    def make_home(self, tmp, config_age):
        home = Path(tmp)
        (home / ".claude/projects/proj").mkdir(parents=True)
        (home / ".claude/hooks").mkdir()
        for path in (home / ".claude/settings.json", home / ".claude/hooks/notify.sh"):
            path.write_text("")
            os.utime(path, (NOW - config_age, NOW - config_age))
        return home

    def write_log(self, home, name, lines):
        path = home / ".claude/projects/proj" / f"{name}.jsonl"
        path.write_text("\n".join(lines) + "\n", encoding="utf-8")
        os.utime(path, (NOW, NOW))

    def test_missing_logs_are_skipped(self):
        with tempfile.TemporaryDirectory() as tmp:
            self.assertEqual(drift["check_hooks"](tmp, NOW)[0], SKIP)

    def test_repeated_failures_across_sessions_fail(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = self.make_home(tmp, config_age=7 * DAY)
            for name in ("s1", "s2", "s3"):
                self.write_log(home, name, [log_line(NOW - 60, session=name)])
            level, head, details = drift["check_hooks"](home, NOW)
            self.assertEqual(level, FAIL)
            self.assertIn("直近24時間に 3セッションで 3回失敗", head)
            self.assertEqual(len(details), 1)

    def test_failures_before_the_last_config_change_are_ignored(self):
        with tempfile.TemporaryDirectory() as tmp:
            home = self.make_home(tmp, config_age=30)
            for name in ("s1", "s2", "s3"):
                self.write_log(home, name, [log_line(NOW - 60, session=name)])
            level, head, _ = drift["check_hooks"](home, NOW)
            self.assertEqual(level, OK)
            self.assertIn("設定変更（", head)


class BrewfileTest(unittest.TestCase):
    OUTPUT = ("brew bundle can't satisfy your Brewfile's dependencies.\n"
              "→ Cask example needs to be installed.\n"
              "→ Formula sample needs to be installed.\n"
              "Satisfy missing dependencies with `brew bundle install`.\n")

    def test_missing_entries_are_parsed(self):
        self.assertEqual(drift["parse_brew_missing"](self.OUTPUT),
                         ["Cask example needs to be installed.",
                          "Formula sample needs to be installed."])

    def test_satisfied_brewfile_is_ok(self):
        self.assertEqual(drift["check_brewfile"](completed(0, "The Brewfile's dependencies are satisfied.\n"), found)[0], OK)

    def test_missing_entries_warn(self):
        level, head, details = drift["check_brewfile"](completed(1, self.OUTPUT), found)
        self.assertEqual(level, WARN)
        self.assertIn("未導入 2件", head)
        self.assertEqual(len(details), 2)

    def test_unusable_brew_is_skipped_not_passed(self):
        self.assertEqual(drift["check_brewfile"](completed(0), missing)[0], SKIP)
        self.assertEqual(drift["check_brewfile"](timed_out, found)[0], SKIP)
        level, head, _ = drift["check_brewfile"](completed(1, "", "Error: no network\n"), found)
        self.assertEqual(level, SKIP)
        self.assertIn("Error: no network", head)


class OrcaTest(unittest.TestCase):
    PLAN = ("= same    Daily\n"
            "~ update  Weekly  (enabled)\n"
            "+ create  Monthly\n"
            "? unmanaged Draft  (取り込み: bin/orca-automations export)\n"
            "? unmanaged Draft 2  (取り込み: bin/orca-automations export)\n")

    def test_plan_lines_are_counted(self):
        self.assertEqual(dict(drift["parse_orca_plan"](self.PLAN)),
                         {"update": 1, "create": 1, "unmanaged": 2})

    def test_matching_automations_are_ok(self):
        self.assertEqual(drift["check_orca"](completed(0, "= same    Daily\n"), found)[0], OK)

    def test_differences_warn_with_a_breakdown(self):
        level, head, _ = drift["check_orca"](completed(0, self.PLAN), found)
        self.assertEqual(level, WARN)
        self.assertIn("差分 4件（未作成 1・更新待ち 1・未管理 2。", head)

    def test_unusable_orca_is_skipped_not_passed(self):
        self.assertEqual(drift["check_orca"](completed(0), missing)[0], SKIP)
        self.assertEqual(drift["check_orca"](timed_out, found)[0], SKIP)
        level, head, _ = drift["check_orca"](completed(1, "", "Traceback\nRuntimeError: orca failed\n"), found)
        self.assertEqual(level, SKIP)
        self.assertIn("RuntimeError: orca failed", head)


class ExitCodeTest(unittest.TestCase):
    def test_fail_beats_warn_and_skip_counts_as_clean(self):
        code = drift["exit_code"]
        self.assertEqual(code([(OK, "", []), (SKIP, "", [])]), 0)
        self.assertEqual(code([(OK, "", []), (WARN, "", [])]), 2)
        self.assertEqual(code([(WARN, "", []), (FAIL, "", [])]), 1)


if __name__ == "__main__":
    unittest.main()
