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

## Working together

- Ask before installing tools, and ask about anything unclear rather than guessing.
- The user provides their own assets, such as the logo at `app/assets/logo.svg`.
- Steps on the tablet itself (backup, bootloader unlock, Ubuntu Touch install) are done by the user, with Claude guiding.
