---
name: push-photos
description: Move photos onto the Glass Slipper Gallery tablet. Use when asked to add, upload, send, copy or push photos (including iPhone HEIC photos) to the photo frame or tablet.
---

# Push photos to the photo frame tablet

The tablet is a Lenovo Tab M10 HD running Ubuntu Touch. The frame app shows every photo in `/home/phablet/Pictures/Frame` on the tablet. `scripts/push-photos.sh` (run from the repo root) does the whole job: it converts HEIC/PNG/etc. to JPEG, turns photos the right way up, shrinks them to 1280 px on the longest side, and copies them over adb. Duplicates are skipped by how the picture looks, not by file name (also across formats and sizes), so re-running on the same folder is safe. A different photo with a taken name gets `-2`, `-3` and so on.

It runs in WSL on the user's Windows PC. It prefers the Windows `adb.exe` (Windows sees the tablet over USB, WSL doesn't without usbipd) and falls back to Linux `adb`. This only works where the tablet is reachable: not from a cloud session.

## Steps

1. **Find the photos.** Ask which folder or files if the user didn't say. Windows paths become WSL paths: `C:\Users\Name\Pictures\Xmas` is `/mnt/c/Users/Name/Pictures/Xmas`. Quote paths with spaces.
2. **Check the tablet is connected.** Run `adb.exe devices` (or `adb devices`). If nothing is listed, ask the user to plug in the tablet, unlock it, and check Developer mode is on (Settings > About on Ubuntu Touch). Over Wi-Fi, use `--connect <tablet IP>` instead.
3. **Dry run first** and show the user what would be added and which would be skipped as duplicates:
   `./scripts/push-photos.sh --dry-run "<folder>"`
4. **Push:** `./scripts/push-photos.sh "<folder>"`
5. **Report** what the summary line says: pushed, skipped, failed, and the total now on the tablet. New photos join the shuffle once the frame has shown its current round of photos.

## Options

| Option | Use |
|---|---|
| `-n`, `--dry-run` | Show what would happen, change nothing |
| `-c`, `--connect IP[:PORT]` | Wi-Fi via `adb connect` (port 5555 by default) |
| `-s`, `--serial SERIAL` | Pick a device when more than one is connected |
| `-o`, `--out DIR` | Only convert into DIR, no tablet needed |
| `-m`, `--max-side N` | Longest side in px (default 1280) |
| `-f`, `--force` | Push even if a photo looks like a duplicate |
| `ADB=/path/adb.exe` | Use a specific adb |

## Problems

- **"can't read HEIC" or a decoder error:** WSL needs `sudo apt install imagemagick libheif-plugin-libde265`. Ask the user before installing anything.
- **"no adb found":** install Android platform-tools on Windows and add its folder to the Windows PATH, or pass `ADB=/mnt/c/path/to/platform-tools/adb.exe`.
- **"no tablet found" / unauthorized:** on Ubuntu Touch, Developer mode must be on and the screen unlocked; on Android the USB mode had to be PTP. Try `adb.exe kill-server` if the UBports Installer was open.
- **Removing photos:** not done by the script. `adb.exe shell ls /home/phablet/Pictures/Frame` lists them, and `adb.exe shell rm "/home/phablet/Pictures/Frame/NAME.jpg"` deletes one. Confirm with the user before deleting.
