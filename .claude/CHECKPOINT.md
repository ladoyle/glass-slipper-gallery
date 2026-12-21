# Checkpoint: Glass Slipper Gallery

Saved 2026-12-21 11:06 CST: **the project is complete** (version 1.2.0) and ready to gift.

## Done

- [x] Plan reviewed (`tablet-photo-frame-plan.txt`). Route: Ubuntu Touch 24.04 on a Lenovo Tab M10 HD (TB-X306F).
- [x] App written in `app/` (pure QML, clickable): rounds of 12 shuffled photos, 10 s each, 1.5 s cross-fade, corner clock, full-screen clock for 60 s between rounds. Reads `/home/phablet/Pictures/Frame`, keeps the screen on.
- [x] Named **Glass Slipper Gallery**, package id `glass-slipper-gallery.technoise`. Logo at `app/assets/logo.svg`.
- [x] Project folder renamed to `glass-slipper-gallery`.
- [x] Tools: `adb`, `fastboot`, `pipx`, `clickable` 8.10.0, `qmlscene`, Docker Desktop (WSL integration) all work.
  - Windows platform-tools (`adb`, `fastboot`) are now in `C:\Program Files\platform-tools`, on the Windows PATH (added by the user on day 3).
  - `clickable setup` isn't needed with Docker Desktop (it looks for `docker.service`). `CLICKABLE_SKIP_DOCKER_CHECKS=1` is in `~/.bashrc`.
- [x] `clickable build` in `app/` succeeds and makes `build/all/app/glass-slipper-gallery.technoise_1.0.0_all.click`.
  - AppArmor `policy_version` is `2404.1` (not `24.04`).
  - `skip_review: true` in `clickable.yaml`, because `picture_files_read` is a reserved group. `clickable review` shows it as the only error. That's expected for sideloading.
- [x] `.vscode` and `.idea` are in `.gitignore`.
- [x] Tablet step 1 done: backed up, Developer options, USB debugging and OEM unlocking on. `adb devices` works from Windows PowerShell (platform-tools), with USB mode set to PTP. WSL can't see the tablet without `usbipd`.
- [x] Tablet recorded: Android 11, build `TB-X306F_S230940_240402_BMP`, 1280x800. Battery about 53-57% of the 5,000 mAh design, health good (estimates, see log 04). Check for case swelling before gifting.
- [x] Bootloader unlocked with `fastboot flashing unlock_critical` (run from Windows), confirmed on the tablet. The tablet was wiped and booted to Android's setup screen.
- [x] **Ubuntu Touch 24.04 stable installed** with the UBports Installer (Windows). The tablet finished its first-boot updates. Wi-Fi and time zone are set, and Developer mode is on (it required setting a PIN; not recorded here). Updated on the tablet through System Settings to Ubuntu Touch 24.04-2.3.
  - Gotchas: don't touch the Touch recovery menu while the installer pushes files (pressing Reboot dropped the connection; closing and reopening the installer fixed it). On the Android side, USB mode must be PTP for `adb devices` to list the tablet.
- [x] **Photo upload script** `scripts/push-photos.sh` (WSL): HEIC/other formats to JPEG, auto-rotate, longest side 1280 px, `adb push` to `/home/phablet/Pictures/Frame`, skips look-alike duplicates. Prefers Windows `adb.exe` via WSL interop (no usbipd), falls back to Linux `adb`; `--connect IP` for Wi-Fi, `--dry-run`, `--out DIR`. Confirmed on the real tablet; run it outside the Claude sandbox, which blocks Windows `adb.exe`.
  - WSL needs `sudo apt install imagemagick libheif-plugin-libde265` (HEVC decoder for HEIC). HEIC conversion works on the user's PC.
- [x] **Claude skill** `.claude/skills/push-photos/SKILL.md` runs the script (dry run first).
- [x] Pixel title screen (`app/qml/TitleScreen.qml`): 5 s start animation, also shown with no photos or when all fail. Version 1.1.0 installed.
- [x] Logs: milestones 01 to 13 and `timing.md` are up to date.

- [x] Duplicate detection in `scripts/push-photos.sh` (3 of 64 bits, same shape). Real photos uploaded: 60 on the frame.

- [x] Storybook clock (`app/qml/ClockScene.qml`, art from `scripts/make-clock-art.py`), midnight pumpkin and mice. Version 1.2.0 installed; midnight not yet watched on the tablet.

- [x] Project marked complete (log 14, README status, timing). Later work is planned in `docs/NEXT-STEPS.md`.

- [x] Subagents (2026-12-21 12:11 CST, log 15): `.claude/agents/developer.md` and `.claude/agents/art.md`, with file ownership in `CLAUDE.md` and enforced per agent by `.claude/hooks/ownership_guard.py` (needs `python3`; hooks only run once the folder is trusted in Claude Code). Not yet tried on a real task.

## Next steps

None required. If development resumes, start from `docs/NEXT-STEPS.md`, delegating app work to the `developer` agent and art to the `art` agent:

1. Settings screen on the tablet for photo and clock timing (`Qt.labs.settings`, opened by a hidden gesture).
2. Holiday themes for the clock scene, chosen in settings or automatically by date.
3. Sending photos straight from a phone. Decided: a small upload page served by the tablet on home Wi-Fi, shrinking photos in the phone's browser. The recipient is the main uploader, from home, so design it for them (QR code, one button, manage photos).

Add a log milestone and update `logs/timing.md` when work starts again. Wi-Fi adb (`push-photos.sh --connect`) is still untested on the real tablet.
