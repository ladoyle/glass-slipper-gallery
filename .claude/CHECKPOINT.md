# Checkpoint: Glass Slipper Gallery

Saved 2026-12-19 23:23 CST: storybook clock (1.2.0) confirmed on the tablet; final checks before gifting remain.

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
- [x] **Photo upload script** `scripts/push-photos.sh` (WSL): HEIC/other formats to JPEG, auto-rotate, longest side 1280 px, `adb push` to `/home/phablet/Pictures/Frame`, skips names already there. Prefers Windows `adb.exe` via WSL interop (no usbipd), falls back to Linux `adb`; `--connect IP` for Wi-Fi, `--dry-run`, `--out DIR`. Tested here with a fake adb only.
  - WSL needs `sudo apt install imagemagick libheif-plugin-libde265` (HEVC decoder for HEIC). Not installed on the user's PC yet.
- [x] **Claude skill** `.claude/skills/push-photos/SKILL.md` runs the script (dry run first).
- [x] Pixel title screen (`app/qml/TitleScreen.qml`): 5 s start animation, also shown with no photos or when all fail. Version 1.1.0 installed.
- [x] Logs: milestones 01 to 13 and `timing.md` are up to date.

- [x] Duplicate detection in `scripts/push-photos.sh` (3 of 64 bits, same shape). Real photos uploaded: 60 on the frame.

- [x] Storybook clock (`app/qml/ClockScene.qml`, art from `scripts/make-clock-art.py`), midnight pumpkin and mice. Version 1.2.0 installed; midnight not yet watched on the tablet.

## Next steps

1. ~~Check adb and framework~~ Done: `adb` works from Windows, and the tablet has `ubuntu-touch-24.04-1.x` and `2.x`, so the manifest is fine as is.
2. ~~Sideload~~ Done: installed with `adb push` + `gdbus call ... com.lomiri.click.Install` (no `pkcon` on 24.04; see log 08).
3. ~~Confirm on the tablet~~ Done: 1.0.1 installed, 6 photos show, screen stays on with the system set to sleep. (User had set idle sleep to Never as a stopgap, then shortened it to test.)
4. ~~Photos~~ `scripts/push-photos.sh` works over USB on the real tablet (6 photos, HEICs upright after conversion). Wi-Fi adb is still untested.
5. Optional: preview the QML with `qmlscene` first.
6. ~~Start on boot~~ Done: `scripts/glass-slipper-gallery-autostart.service`, enabled on the tablet. PIN kept so Developer mode stays on.
7. **Before gifting:** change the PIN, watch a full pass of the photos, check the case for battery swelling, overnight run. (Photos are added.)
8. Add a log milestone and update `logs/timing.md` after each step.

## Future ideas (not started)

- In-app settings screen (timings, clock style, folder) using `Qt.labs.settings` or `QtQuick.LocalStorage`.
- Custom clock animations, tested for performance on the tablet's chip.
- Easier photo adding without the PC: MTP, `scp` over Wi-Fi, or an in-app option. (The upload script covers the PC route.)

- User request (not needed before gifting): simplify getting photos from an iPhone to the frame, without the PC, cable and conversion script. Also wants configurable image timing and animations behind the clock screen. Open for design: same Wi-Fi or remote adding, and whether the recipient adds photos too (asked, not yet answered).

## Open questions

