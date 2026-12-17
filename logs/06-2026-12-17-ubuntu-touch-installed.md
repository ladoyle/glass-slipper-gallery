# 06: Ubuntu Touch installed

Date: 2026-12-17 (CST)

## Where things stand

Ubuntu Touch 24.04 (stable) is installed on the tablet and it has finished its first-boot updates. The app hasn't been installed on it yet.

## What was done

- Re-enabled USB debugging after the wipe and got `adb` to see the tablet again.
- Installed the UBports Installer for Windows and ran it with 24.04 Stable and "Erase user data".
- The installer rebooted the tablet into fastboot, flashed it, pushed the system files from a recovery screen, and rebooted. The tablet then applied its first-boot updates.

## Challenges

- **`adb devices` was empty again after the wipe.** The wipe reset the USB mode to charging-only. Switching to PTP fixed it, as before.
- **The installer lost the connection and the reconnect button did nothing.** On the recovery screen the tablet shows a menu with a Reboot option, and pressing it while the installer was still pushing files probably dropped the connection. Closing and reopening the installer got it moving. The second time, nothing was pressed on the tablet and it finished.
- **A stuck "waiting for the device, ADB is scanning" message** in the installer came first. The installer's own `adb` may conflict with one already running, so stopping the PowerShell one is worth trying.

## Things learned for the app

- Most of the photos are from iPhones, which save HEIC. The app only accepts JPEG, PNG, WebP, BMP and GIF, so photos will need converting to JPEG first.
- The original design adds photos with `adb push` over USB, which means someone has to be at the PC.
- Ideas for later: an in-app settings screen and custom clock animations, both possible in QML.

## Next steps

1. Finish setup on the tablet (Wi-Fi, time zone) and turn on Developer mode.
2. Check the framework folder and install the app.
3. Convert and push photos, then check the frame cycles correctly.
4. Start on boot.
