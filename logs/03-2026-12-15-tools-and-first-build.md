# Milestone 03: Tools installed and the first build

**Date:** 2026-12-15 · **Status:** The app builds into a `.click` package · **Next:** back up and unlock the tablet

## What was done

- Checked which tools were already installed in WSL. `adb`, `fastboot`, `pipx`, `clickable` 8.10.0 and `qmlscene` were there. Docker was the only gap.
- Installed Docker Desktop on Windows with WSL integration on. `docker run hello-world` worked from WSL.
- Ran the first `clickable build`. It produced `glass-slipper-gallery.technoise_1.0.0_all.click`.
- Added `.vscode` and `.idea` to `.gitignore`.

## Challenges

- **`clickable setup` failed with "Unit docker.service not found".** The setup step assumes a native Docker install and tries to start it with systemd. Docker Desktop runs the daemon on the Windows side, so WSL has no such unit. Docker already worked, so the setup step wasn't needed. Clickable's own check for the service is skipped by setting `CLICKABLE_SKIP_DOCKER_CHECKS=1`, which went into `~/.bashrc`.
- **The review step failed the first build.** Two errors:
  - *Policy version.* The AppArmor file said `20.04`, but the 24.04 framework wants a different value. A first guess of `24.04` was wrong. The reviewer's message said `24.04 != 2404.1`, and the fix was to take that literally: `"policy_version": 2404.1`.
  - *Reserved policy group.* `picture_files_read` is reserved for vetted apps. The frame needs it to read the photos folder, and it only matters for store submission, not for sideloading onto our own tablet. So the review is skipped in the build (`skip_review: true` in `clickable.yaml`). Running `clickable review` by hand now shows this as the only remaining error.

## Still unconfirmed

The framework string `ubuntu-touch-24.04-1.x` and the policy version can only be fully checked on the tablet. That comes after Ubuntu Touch is installed.

## Next milestone

Back up the tablet, record its Android version, build number and screen resolution, then unlock the bootloader and install Ubuntu Touch.
