# 11: The frame starts on boot

Date: 2026-12-19 (CST)

## Where things stand

After a restart and the PIN, the tablet now opens Glass Slipper Gallery by itself.

## What was done

- Decided to keep the PIN, so that Developer mode can stay on for adding photos.
- Added a systemd user service (`scripts/glass-slipper-gallery-autostart.service`) that waits for the Lomiri shell, pauses 20 seconds and opens the app.
- Installed it on the tablet with `adb push` and `systemctl --user enable`, and confirmed it works.

## Challenges

- **`adb shell` isn't inside the desktop session.** Session commands only work after setting `XDG_RUNTIME_DIR` (and, for some, the D-Bus address).
- **PowerShell quoting.** It dropped double quotes inside a single-quoted `adb shell` command, so the commands were written without them.
- **The app ID includes the version.** The service looks it up at start, so it shouldn't need editing after an update.

## Next steps

1. Set the PIN that will be handed over with the gift.
2. Add the real photos.
3. Check the case for battery swelling, and leave the frame running overnight.
