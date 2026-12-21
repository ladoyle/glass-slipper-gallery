# Glass Slipper Gallery

An old Android tablet (a Lenovo Tab M10 HD, TB-X306F) given a second life as a dedicated photo frame running **Ubuntu Touch**, made as a gift.

**Status: complete (version 1.2.0), ready to gift.** Ideas for later fine-tuning are in [`docs/NEXT-STEPS.md`](docs/NEXT-STEPS.md).

- Shuffled photos, 12 per round, 10 seconds each, with soft cross-fades
- A small 12-hour clock in the corner of the photos
- A full-screen 8-bit storybook clock with the date for one minute between rounds, with a midnight surprise
- Works fully offline, with photos stored on the tablet

## Layout

| Path | What it is |
|---|---|
| `app/` | The Ubuntu Touch app: pure QML, packaged with [clickable](https://clickable-ut.dev) |
| `app/qml/Main.qml` | The slideshow. Timings are settings at the top of the file. |
| `app/qml/TitleScreen.qml`, `app/qml/ClockScene.qml` | The pixel title screen and the storybook clock |
| `scripts/make-clock-art.py` | Draws the clock art in `app/assets/clock/` |
| `scripts/glass-slipper-gallery-autostart.service` | Opens the app after the tablet starts |
| `scripts/push-photos.sh` | Converts photos (HEIC too), fixes rotation, shrinks them and pushes them to the tablet |
| `.claude/skills/push-photos/` | Claude Code skill for moving photos to the tablet |
| `.claude/agents/` | Claude Code subagents: `developer` (app and service code) and `art` (art, animation, screenshots); ownership is in `CLAUDE.md` |
| `docs/NEXT-STEPS.md` | Developer notes for later work: settings screen, holiday themes, phone uploads |
| `logs/` | The build log: milestone snapshots and a timing report |
| `tablet-photo-frame-plan.txt` | The original plan and tablet specs |

## Build and install

From `app/`, with the tablet connected over adb:

```
clickable build
clickable install
```

## Adding photos

From the repo root in WSL, with the tablet plugged in (or `--connect <tablet IP>` for Wi-Fi):

```
./scripts/push-photos.sh --dry-run /mnt/c/Users/me/Pictures/Frame-photos   # see what it would do
./scripts/push-photos.sh /mnt/c/Users/me/Pictures/Frame-photos
```

It turns iPhone HEIC photos and other formats into JPEGs, rotates them upright, shrinks them to 1280 px, and copies them to `/home/phablet/Pictures/Frame`, skipping duplicates, including the same picture saved in another format or size. It uses Windows `adb.exe` from Android platform-tools when it can, so WSL needs no USB setup. One-time WSL setup: `sudo apt install imagemagick libheif-plugin-libde265`. See `--help` for options.
