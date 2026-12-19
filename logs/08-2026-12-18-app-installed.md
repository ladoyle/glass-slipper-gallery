# 08: The app is on the tablet

Date: 2026-12-18 (CST)

## Where things stand

Glass Slipper Gallery is installed on the tablet and shows up in the app drawer. Running it, and adding photos, come next.

## What was done

- Finished tablet setup: Wi-Fi, time zone and Developer mode.
- Updated Ubuntu Touch to 24.04-2.3 from the tablet's System Settings.
- Moved the Android platform-tools (`adb`, `fastboot`) from a local folder to a proper install in `C:\Program Files\platform-tools`, added to the Windows PATH.
- Confirmed `adb` works from Windows against Ubuntu Touch.
- Checked the app frameworks on the device. `ubuntu-touch-24.04-1.x`, which the app asks for, is there alongside `2.x`.
- Copied the `.click` package to the tablet and installed it.

## Challenges

- **Developer mode needs a PIN.** The plan was to skip one, but Developer mode required it.
- **`pkcon` isn't there on 24.04.** The usual older install command failed. The one that worked, which `clickable` itself uses, asks the click service over D-Bus:

  ```
  adb shell gdbus call --system --dest com.lomiri.click --object-path /com/lomiri/click --method com.lomiri.click.Install /home/phablet/Downloads/gsg.click
  ```

## Next steps

1. Open the app and check how it looks.
2. Push photos with `scripts/push-photos.sh`, and check the app can read them.
3. Start on boot.
