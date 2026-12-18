# Checkpoint: Glass Slipper Gallery

Saved 2026-12-18 11:40 CST, day 3: photo upload script and skill added. App install next.

## Done

- [x] Plan reviewed (`tablet-photo-frame-plan.txt`). Route: Ubuntu Touch 24.04 on a Lenovo Tab M10 HD (TB-X306F).
- [x] App written in `app/` (pure QML, clickable): rounds of 12 shuffled photos, 10 s each, 1.5 s cross-fade, corner clock, full-screen clock for 60 s between rounds. Reads `/home/phablet/Pictures/Frame`, keeps the screen on.
- [x] Named **Glass Slipper Gallery**, package id `glass-slipper-gallery.technoise`. Logo at `app/assets/logo.svg`.
- [x] Project folder renamed to `glass-slipper-gallery`.
- [x] Tools: `adb`, `fastboot`, `pipx`, `clickable` 8.10.0, `qmlscene`, Docker Desktop (WSL integration) all work.
  - `clickable setup` isn't needed with Docker Desktop (it looks for `docker.service`). `CLICKABLE_SKIP_DOCKER_CHECKS=1` is in `~/.bashrc`.
- [x] `clickable build` in `app/` succeeds and makes `build/all/app/glass-slipper-gallery.technoise_1.0.0_all.click`.
  - AppArmor `policy_version` is `2404.1` (not `24.04`).
  - `skip_review: true` in `clickable.yaml`, because `picture_files_read` is a reserved group. `clickable review` shows it as the only error. That's expected for sideloading.
- [x] `.vscode` and `.idea` are in `.gitignore`.
- [x] Tablet step 1 done: backed up, Developer options, USB debugging and OEM unlocking on. `adb devices` works from Windows PowerShell (platform-tools), with USB mode set to PTP. WSL can't see the tablet without `usbipd`.
- [x] Tablet recorded: Android 11, build `TB-X306F_S230940_240402_BMP`, 1280x800. Battery about 53-57% of the 5,000 mAh design, health good (estimates, see log 04). Check for case swelling before gifting.
- [x] Bootloader unlocked with `fastboot flashing unlock_critical` (run from Windows), confirmed on the tablet. The tablet was wiped and booted to Android's setup screen.
- [x] **Ubuntu Touch 24.04 stable installed** with the UBports Installer (Windows). The tablet finished its first-boot updates. Wi-Fi and time zone setup on the tablet may still be pending; check.
  - Gotchas: don't touch the Touch recovery menu while the installer pushes files (pressing Reboot dropped the connection; closing and reopening the installer fixed it). On the Android side, USB mode must be PTP for `adb devices` to list the tablet.
- [x] **Photo upload script** `scripts/push-photos.sh` (WSL): HEIC/other formats to JPEG, auto-rotate, longest side 1280 px, `adb push` to `/home/phablet/Pictures/Frame`, skips names already there. Prefers Windows `adb.exe` via WSL interop (no usbipd), falls back to Linux `adb`; `--connect IP` for Wi-Fi, `--dry-run`, `--out DIR`. Tested here with a fake adb only.
  - WSL needs `sudo apt install imagemagick libheif-plugin-libde265` (HEVC decoder for HEIC). Not installed on the user's PC yet.
- [x] **Claude skill** `.claude/skills/push-photos/SKILL.md` runs the script (dry run first).
- [x] Logs: milestones 01 to 07 and `timing.md` are up to date.

## Next steps

1. **On the tablet:** finish setup if needed (Wi-Fi, time zone). Turn on Developer mode (Settings > About) so `adb` works, and check `adb devices` from Windows PowerShell. Skip a PIN (unsupported on this device).
2. **Check the framework:** `adb shell ls /usr/share/click/frameworks/`. Fix the manifest if `ubuntu-touch-24.04-1.x` isn't there.
3. **Sideload the app** (`clickable install` or push the `.click` file; the tablet isn't visible from WSL without `usbipd`, so the Windows route may be easier). Check it can read `/home/phablet/Pictures/Frame` with `picture_files_read`.
4. **Photos:** run `./scripts/push-photos.sh <folder>` (or the push-photos skill). Check real iPhone HEICs come out upright and that adb over Wi-Fi works on Ubuntu Touch (both untested).
5. Optional: preview the QML with `qmlscene` first.
6. **Start on boot** (deferred until the app runs on the tablet).
7. **Check the tablet case for battery swelling** before gifting.
8. Add a log milestone and update `logs/timing.md` after each step.

## Future ideas (not started)

- In-app settings screen (timings, clock style, folder) using `Qt.labs.settings` or `QtQuick.LocalStorage`.
- Custom clock animations, tested for performance on the tablet's chip.
- Easier photo adding without the PC: MTP, `scp` over Wi-Fi, or an in-app option. (The upload script covers the PC route.)

## Open questions

- Framework `ubuntu-touch-24.04-1.x` isn't confirmed on a real device.
- Whether `adb` works on Ubuntu Touch from Windows, and what the tablet looks like after first boot, are unchecked.
- Whether a sideloaded app gets `picture_files_read` without store vetting is untested.
