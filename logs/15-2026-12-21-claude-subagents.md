# 15: A developer and an artist for the next round

Date: 2026-12-21 (CST)

## Where things stand

The frame is still complete at version 1.2.0. Before the next round of fine-tuning (settings screen, holiday themes, phone uploads), the repo now has two Claude Code subagents so app work and art work stay separate.

## What was done

- Added a `developer` agent (`.claude/agents/developer.md`) for the app and service code: `Main.qml` and other app screens, packaging, AppArmor, the upload script, the autostart service and the planned phone upload server.
- Added an `art` agent (`.claude/agents/art.md`) for the pixel art, the generator script, the title screen and storybook clock scenes and their animations, holiday themes, and testing screenshots.
- Wrote down who owns which file in `CLAUDE.md`. The user's own logo belongs to neither agent, and the docs, logs and checkpoint stay with the main session.
- Added a hook (`.claude/hooks/ownership_guard.py`) that each agent runs before it edits a file. It blocks edits outside that agent's area and stops agents from committing, so the main session reviews and commits their work.

## Challenges

- **Where animation lives.** The title screen and clock scenes are QML, the same language as the app logic. They went to the art agent, and the two sides meet through a small contract: the scenes' public properties (`now`, `active`, `midnight`, `message`, `play()`). A change to that contract is passed between the agents by the main session.
- **Rules versus enforcement.** Instructions alone can be ignored, so the hook enforces the split. It can't see inside every shell command, so the agents are also told not to get around it with the shell.

## Next steps

- Try the agents on the first item in `docs/NEXT-STEPS.md`: the developer builds the settings screen, then the art agent adds the first holiday theme and screenshots it.
