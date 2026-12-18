# 07: A one-command photo upload script

Date: 2026-12-18 (CST)

## Where things stand

Ubuntu Touch is on the tablet, and the app is built but not yet installed. Getting photos onto the tablet is now one command, `scripts/push-photos.sh`, and there's a Claude Code skill that runs it.

## What was done

- Wrote `scripts/push-photos.sh`, which runs in WSL on the Windows PC. Point it at a folder (or files) and it:
  - converts iPhone HEIC photos, PNGs and other formats to JPEG,
  - turns each photo the right way up, baking in the rotation the phone recorded,
  - shrinks them so the longest side is 1280 px, the tablet's screen width (a 3 MB iPhone photo becomes a few hundred KB),
  - copies them to `/home/phablet/Pictures/Frame` with adb, skipping any already there.
- Added options for a dry run, Wi-Fi (`--connect IP`), picking a device, convert-only, size and quality.
- Added a Claude Code skill in `.claude/skills/push-photos/` so "put these photos on the tablet" runs the script with a dry run first.
- Tested it with sample photos (sideways JPEGs, HEIC, PNG, duplicate names across folders) against a stand-in for adb, including the Windows `adb.exe` path handling.

## Challenges

- **Where to convert HEIC.** Converting on the tablet would need a HEIC decoder on Ubuntu Touch, which is probably missing. The PC already has the tools, so conversion happens before upload.
- **WSL can't see the tablet over USB** without `usbipd`. Instead of adding that, the script calls the Windows `adb.exe` through WSL's ability to run Windows programs. Windows programs want Windows paths, so the converted photos are staged in the Windows temp folder and passed as `C:\...` paths.
- **Double rotation.** iPhone HEIC files record their rotation twice (in the HEIC container and in the EXIF data). The HEIC decoder already applies it, so the script resets the EXIF tag rather than rotating again.
- **Same file names.** Photos from different folders can share a name like `IMG_0001`. The script adds `-2`, `-3` to keep both.

## Next steps

1. One-time setup in WSL: `sudo apt install imagemagick libheif-plugin-libde265`.
2. Finish tablet setup, install the app, and run the script on real photos. Check real iPhone HEICs come out upright.
3. Try adb over Wi-Fi on Ubuntu Touch (untested).
4. Start on boot.
