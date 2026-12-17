# 05: Bootloader unlocked

Date: 2026-12-16 (CST)

## Where things stand

The bootloader is unlocked and the tablet has been wiped and restarted into stock Android. Ubuntu Touch is next.

## What was done

- Rebooted into the bootloader with `adb reboot bootloader` and ran `fastboot flashing unlock_critical` from Windows.
- Confirmed the unlock on the tablet screen. The tablet reported the unlock afterwards, and `fastboot` returned OKAY.
- Rebooted into Android, which went through the slow first start after a data wipe.

## Challenges

- **`fastboot devices` printed nothing.** The tablet showed FASTBOOT mode, but Windows had no driver for fastboot mode: Device Manager listed an "Android" device with a yellow triangle. Installing it by hand with Update driver > Let me pick > Android Device > Android Bootloader Interface fixed it.
- **The unlock command wasn't documented.** The Ubuntu Touch device page only links to a third-party guide, and that link is dead. A forum post from someone who installed on the same stock build (`TB-X306F_S230940_240402_BMP`) used `unlock_critical`, so I followed that. A second post used plain `fastboot flashing unlock`.
- **The tablet stalled at a boot mode menu** after the unlock. `fastboot reboot` from the PC got it moving.

## Next steps

1. In Android: skip setup, join Wi-Fi, turn Developer options and USB debugging back on (the wipe reset them).
2. Install Ubuntu Touch 24.04 Stable with the UBports Installer, with "Erase user data" ticked.
3. Sideload the app and check it can read the photo folder.
