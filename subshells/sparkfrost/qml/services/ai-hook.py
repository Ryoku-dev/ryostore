#!/usr/bin/env python3
"""Carries what Claude Code or Codex says of its work to SparkFrost.

    ai-hook.py claude|codex      (the program hands over JSON on stdin)

A question for leave waits for your answer in the shell; the program goes on
showing its own, and the first answer counts. With no shell there, or none
that answers, this says nothing and the program asks as it always does. It
talks only to a socket in your own runtime folder, never to the network, and
writes nothing down.
"""

import json
import os
import re
import socket
import stat
import sys

KEEP = ("command", "description", "file_path", "notebook_path", "path", "pattern", "glob", "url", "query", "dangerouslyDisableSandbox")
MOST = 6000


def lines(folder):
    try:
        info = os.lstat(folder)
        if not stat.S_ISDIR(info.st_mode) or info.st_uid != os.getuid():
            return []
        found = [os.path.join(folder, n) for n in os.listdir(folder) if n.endswith(".sock")]
        return sorted(found, key=lambda p: -os.lstat(p).st_mtime)
    except OSError:
        return []


def reach(folder):
    for path in lines(folder):
        line = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
        line.settimeout(2)
        try:
            line.connect(path)
            return line
        except ConnectionRefusedError:
            # Left behind by a shell that is gone.
            try:
                os.unlink(path)
            except OSError:
                pass
        except OSError:
            pass
        line.close()
    return None


def files(cwd):
    home = os.environ.get("CLAUDE_CONFIG_DIR") or os.path.expanduser("~/.claude")
    yield os.path.join(home, "settings.json")
    yield "/etc/claude-code/managed-settings.json"
    for folder in {os.environ.get("CLAUDE_PROJECT_DIR") or cwd, cwd}:
        if folder:
            yield os.path.join(folder, ".claude", "settings.json")
            yield os.path.join(folder, ".claude", "settings.local.json")


def ruled(tool, given, cwd):
    """Whether a rule of yours in Claude Code ("ask") may be why it asks.
    Rather once too often: only its plain words are looked for."""
    command = re.sub(r"""['"\\]""", "", str(given.get("command") or ""))
    for path in files(cwd):
        try:
            with open(path, encoding="utf-8") as text:
                rules = json.load(text)["permissions"]["ask"]
            rules = [str(r) for r in rules]
        except (OSError, ValueError, KeyError, TypeError):
            continue
        for rule in rules:
            name, _, rest = rule.partition("(")
            if tool == "Bash":
                words = re.findall(r"[\w@%+-][\w.@%+-]*", rest)
                if name == "Bash" and all(w in command for w in words):
                    return True
                if name in ("Read", "Edit", "Write") and (not words or any(w in command for w in words)):
                    return True
            elif name == tool or (name == "Edit" and tool in ("Write", "MultiEdit", "NotebookEdit")) or (name == "Read" and tool in ("Glob", "Grep", "NotebookRead", "LS")):
                return True
    return False


def main():
    who = sys.argv[1] if len(sys.argv) > 1 else ""
    said = json.load(sys.stdin)
    event = str(said.get("hook_event_name") or "")
    line = reach(os.path.join(os.environ.get("XDG_RUNTIME_DIR") or f"/run/user/{os.getuid()}", "sparkfrost-ai"))
    if line is None:
        return
    given = said.get("tool_input")
    given = given if isinstance(given, dict) else {}
    given = {k: " ".join(map(str, v)) if isinstance(v, list) else v for k, v in given.items()}
    cut = any(len(str(given[k])) > MOST for k in KEEP if k in given)
    word = {
        "from": who,
        "event": event,
        "session": str(said.get("session_id") or "")[:100],
        "cwd": str(said.get("cwd") or "")[:1000],
        "tool": str(said.get("tool_name") or "")[:200],
        "input": {k: str(given[k])[:MOST] for k in KEEP if given.get(k) is not None},
        "cut": cut,
        # A helper of the session asks for itself.
        "agent": str(said.get("agent_id") or "")[:100],
        "ruled": who == "claude" and event == "PermissionRequest" and ruled(str(said.get("tool_name") or ""), given, str(said.get("cwd") or "")),
    }
    line.sendall((json.dumps(word) + "\n").encode())
    if event != "PermissionRequest":
        # Until the shell has read it and hangs up.
        line.recv(1)
        return
    # As long as the program itself lets it (ai-link.py).
    line.settimeout(590 if who == "codex" else 86000)
    got = b""
    while b"\n" not in got and len(got) < 4096:
        part = line.recv(1024)
        if not part:
            break
        got += part
    answer = json.loads(got.split(b"\n")[0] or b"{}").get("answer")
    if answer not in ("allow", "deny"):
        return
    decision = {"behavior": answer}
    if answer == "deny":
        decision["message"] = "The user said no in SparkFrost."
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "PermissionRequest", "decision": decision}}))


if __name__ == "__main__":
    try:
        main()
    except Exception:
        # Never in the way: no answer means the program asks by itself.
        pass
    sys.exit(0)
