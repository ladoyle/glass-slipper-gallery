#!/usr/bin/env python3
"""PreToolUse hook that keeps each subagent inside the files it owns.

Usage (from an agent's frontmatter): ownership_guard.py developer|art
Reads the hook JSON on stdin. Exit 2 blocks the tool call and shows stderr
to the agent. The ownership map is described in CLAUDE.md; keep the two in step.
"""
import fnmatch
import json
import os
import re
import sys

USER_OWNED = ["app/assets/logo.svg"]

ART = [
    "app/assets/*",
    "app/qml/TitleScreen.qml",
    "app/qml/ClockScene.qml",
    "app/qml/art/*",
    "scripts/make-clock-art.py",
    "scripts/art/*",
    "screenshots/*",
]

DEVELOPER = [
    "app/*",
    "scripts/*",
    "server/*",
    ".claude/skills/push-photos/*",
]


def owner(rel):
    """Return 'user', 'art', 'developer' or 'main' for a repo-relative path.

    Order matters: the most specific lists are checked first. Art paths inside
    app/ and scripts/ match ART before the broad DEVELOPER patterns are tried,
    so they belong to art, and the developer is blocked from them.
    """
    if any(fnmatch.fnmatch(rel, p) for p in USER_OWNED):
        return "user"
    if any(fnmatch.fnmatch(rel, p) for p in ART):
        return "art"
    if any(fnmatch.fnmatch(rel, p) for p in DEVELOPER):
        return "developer"
    return "main"


WHO = {
    "user": "the user (their own asset; never change it)",
    "art": "the art agent",
    "developer": "the developer agent",
    "main": "the main session (shared docs, logs and Claude config)",
}


def block(msg):
    print("Blocked by ownership guard: " + msg, file=sys.stderr)
    sys.exit(2)


def main():
    role = sys.argv[1] if len(sys.argv) > 1 else ""
    if role not in ("developer", "art"):
        block("hook called without a role (developer or art).")
    try:
        data = json.load(sys.stdin)
    except Exception:
        block("could not read the hook input.")

    tool = data.get("tool_name", "")
    tin = data.get("tool_input") or {}
    root = os.path.realpath(os.environ.get("CLAUDE_PROJECT_DIR") or data.get("cwd") or os.getcwd())

    if tool == "Bash":
        cmd = tin.get("command", "")
        if re.search(r"\bgit\s+(commit|push|add|reset|checkout|restore|rebase|merge|stash)\b", cmd):
            block("subagents don't stage, commit or rewrite git history. "
                  "List the files you changed in your report; the main session commits them.")
        sys.exit(0)

    path = tin.get("file_path") or tin.get("notebook_path")
    if not path:
        sys.exit(0)
    full = os.path.realpath(path if os.path.isabs(path) else os.path.join(data.get("cwd") or root, path))
    if full != root and not full.startswith(root + os.sep):
        sys.exit(0)  # scratch files outside the repo are fine
    rel = os.path.relpath(full, root).replace(os.sep, "/")
    who = owner(rel)
    if who != role:
        block(f"{rel} belongs to {WHO[who]}, not the {role} agent. "
              "Don't edit it; describe the change you need under 'Handoff' in your report.")
    sys.exit(0)


if __name__ == "__main__":
    main()
