# 10: A pixel-art title screen

Date: 2026-12-19 (CST)

## Where things stand

Version 1.1.0 is on the tablet. The app now opens with an animated "Glass Slipper Gallery" title in 8-bit style, and it looks great on the device.

## What was done

- Designed a title screen in a Cinderella palette: midnight blue `#0F1B3D`, ice blue `#8EC9F0`, lavender shadow `#9B8FD9`, gold sparkles `#F5D06F` and white.
- Added a 5-second start-up animation like an old Sega game: the title fades in by steps, then the sparkles blink.
- The title also stays up when there are no photos, or when none of them open, with a short message underneath. A single bad photo is still skipped.
- Fixed a case found along the way: if every photo had failed, adding new ones didn't restart the slideshow.
- Built with `clickable` and installed on the tablet.

## Challenges

- **The design changed as it was seen.** It started as a pixel glass slipper and became the app's name in large pixel letters.
- **Previewing colours.** A terminal can't show images, so the design was rendered to a PNG and an animated GIF first.
- **No font file.** The lettering is stored as rows of pixels in the QML and drawn on a canvas.

## Next steps

1. Start on boot.
2. Before gifting: change the PIN, add the real photos, check the case for battery swelling.
