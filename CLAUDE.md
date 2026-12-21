# Glass Slipper Gallery

A Lenovo Tab M10 HD (TB-X306F) turned into a photo frame running Ubuntu Touch 24.04, made as a gift. The app is pure QML in `app/` (`app/qml/Main.qml`), packaged with clickable. The original plan and tablet specs are in `tablet-photo-frame-plan.txt`.

At the start of a session, read `.claude/CHECKPOINT.md` (if it exists) for progress and next steps, and update it at the end.

## Git

- The primary branch is `master`.
- Keep commit messages short and concise: about 4 sentences at most, counting the subject line.
- Stage files by name and never use `git add -A` or `git add .`. While commands run in the sandbox, empty placeholder files (`.bashrc`, `.vscode`, `.idea`, `.mcp.json`, etc.) appear in this folder. Never commit them.

## Build log (for a blog post)

- Keep `logs/` up to date. Add one self-contained snapshot per milestone (`NN-YYYY-MM-DD-title.md`) covering what was done, challenges and next steps, and add each to the index in `logs/README.md`.
- Update the timeline in `logs/timing.md` at each milestone. Times are CST; take them from `date`.
- Keep emails and other personal details out of the logs, because they may be published.

## Subagents and file ownership

Two subagents in `.claude/agents/` split the work. Delegate to them, then review their report, commit their files by name, and keep the logs and checkpoint up to date (the main session's job).

| Owner | Files |
|---|---|
| `developer` | `app/qml/Main.qml` and other app QML, `app/manifest.json`, `app/clickable.yaml`, AppArmor and `.desktop` files, `scripts/` (except art scripts), `server/`, `.claude/skills/push-photos/` |
| `art` | `app/assets/` (except `logo.svg`), `app/qml/TitleScreen.qml`, `app/qml/ClockScene.qml`, `app/qml/art/`, `scripts/make-clock-art.py`, `scripts/art/`, `screenshots/` |
| User | `app/assets/logo.svg` and any other asset the user provides |
| Main session | `CLAUDE.md`, `README.md`, `.claude/` config and checkpoint, `docs/`, `logs/`, `.gitignore`, the plan |

- `Main.qml` talks to the art scenes only through their public properties (`ClockScene { now; active; midnight }`, `TitleScreen { message; play() }`). A change to that contract goes through the main session: one agent asks for it in its report's Handoff, the main session passes it to the other.
- `.claude/hooks/ownership_guard.py` enforces the table for each subagent (file edits, and no git staging or commits). Keep its lists in step with this table.
- For a task that needs both, run the developer first for the plumbing, then the art agent for the look and screenshots (or the reverse when the art defines new properties).

## Working together

- Ask before installing tools, and ask about anything unclear rather than guessing.
- The user provides their own assets, such as the logo at `app/assets/logo.svg`.
- Steps on the tablet itself (backup, bootloader unlock, Ubuntu Touch install) are done by the user, with Claude guiding.
