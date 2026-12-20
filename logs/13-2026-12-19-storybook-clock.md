# 13: A storybook clock

Date: 2026-12-19 (CST)

## Where things stand

Version 1.2.0 is on the tablet. The plain full-screen clock is now an 8-bit night scene, and it looks great on the device.

## What was done

- Large pixel digits, AM/PM and date under a moon and twinkling stars, with a small castle.
- A white carriage and two horses cross twice during each one-minute clock turn.
- From 11:59:30 PM to 12:01 AM the clock takes over: the carriage turns into a pumpkin and the horses into brown mice.
- The still art and sprites are drawn by `scripts/make-clock-art.py`; `app/qml/ClockScene.qml` animates them.
- Tested off-screen with a faked time, then built and installed on the tablet.

## Challenges

- **Tuning by eye.** The digit size, shadow offset, castle size and carriage colour each changed after seeing a mockup.
- **Testing midnight.** Waiting for the real thing wasn't practical, so test copies of the app were started with a fake time just before midnight.
- **Previewing the real thing.** The final previews were captured from the app itself, so they matched what would be installed.

## Next steps

1. Watch the midnight change on the tablet.
2. Set the PIN that will be handed over with the gift.
3. Check the case for battery swelling, and leave the frame running overnight.
