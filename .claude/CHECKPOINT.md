# Checkpoint: Glass Slipper Gallery

Saved 2026-12-15 23:33 CST, at the end of the tools and first-build session.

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
- [x] Logs: milestones 01 to 03 and `timing.md` are up to date.

## Next steps

1. **Tablet steps 1 to 3 from the plan** (the user does these, Claude guides): back up, record the Android version, build number and screen resolution, unlock the bootloader, install Ubuntu Touch. Windows tools needed: UBports Installer, Android platform-tools, `usbipd` (optional).
2. **On the tablet:** confirm the framework (`ls /usr/share/click/frameworks/`) and that the app can read `/home/phablet/Pictures/Frame` with `picture_files_read` once sideloaded. Fix the manifest if needed. Install the app and push photos.
3. Optional before then: preview the QML on the desktop with `qmlscene` (check the QML modules for quick, window and folderlistmodel).
4. **Start on boot** (deferred until the app runs on the tablet).
5. Add a log milestone and update `logs/timing.md` after each step.

## Open questions

- Framework `ubuntu-touch-24.04-1.x` isn't confirmed on a real device.
- The tablet's Android version, build number and screen resolution aren't recorded yet.
- Whether a sideloaded app gets `picture_files_read` without store vetting is untested.
