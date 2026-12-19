# 09: The photo frame works

Date: 2026-12-18 (CST)

## Where things stand

The frame works on the tablet: photos cross-fade and the app keeps the screen on by itself.

## What was done

- Pushed six test photos, including iPhone HEICs, with `scripts/push-photos.sh`. It was the script's first run against the real tablet, over USB, and all six show in the app.
- Added the `keep-display-on` permission to the app and released it as version 1.0.1.
- Tested with the tablet set to sleep when idle: the screen stayed on with the app open.

## Challenges

- **The screen kept turning off.** The app asked Ubuntu Touch to keep the screen on but didn't have the `keep-display-on` AppArmor permission.
- **The fix looked installed when it wasn't.** The new package had been built but not installed. The app store on the tablet still showing 1.0.0 gave it away.
- **Finding adb from WSL.** The platform-tools were in `C:\Program Files\platform-tools`, which the upload script didn't check. It does now.

## Next steps

1. Start the app when the tablet boots.
2. Try adding photos over Wi-Fi.
3. Before gifting: change the PIN and check the case for battery swelling.

## Later ideas

The project is paused here, with a working frame. For later:

- **Easier photo adding.** Today it takes phone, then PC, then a cable and the upload script. Options to explore (none tested): an upload page over Wi-Fi, or a sync service. Open questions: whether photos will be added from the same Wi-Fi as the frame or from elsewhere, and who should be able to add them.
- **Settings in the app,** such as how long each photo shows.
- **Animations behind the clock screen,** checked for smoothness on this tablet.
