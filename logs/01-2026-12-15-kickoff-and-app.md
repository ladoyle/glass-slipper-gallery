# Milestone 01: Kickoff, plan and app written

*(The project was renamed Glass Slipper Gallery in milestone 02, and `photo-frame/` became `app/`.)*

**Date:** 2026-12-15 · **Status:** App code written, not built yet · **Next:** install tools

## The goal

Take an old Android tablet, a **Lenovo Tab M10 HD (TB-X306F)**, replace Android with a lightweight Linux, and make it a photo frame that runs on its own:

- 12 shuffled photos per round, 10 seconds each, with cross-fades
- a small, see-through 12-hour clock in the corner of the photos
- after each round, a full-screen clock with the date for 1 minute
- the screen stays on, with no weather and no network needed
- photos come from a folder on the tablet itself

## Decisions made

| Question | Choice | Why |
|---|---|---|
| Keep Android with a kiosk app, or replace it? | **Replace Android with Linux** | The point of the project is a lightweight, dedicated device. |
| Which Linux? | **Ubuntu Touch 24.04** | The TB-X306F has an official Ubuntu Touch port with working touch, rotation, Wi-Fi and charging. No postmarketOS port was found. |
| Where do the photos live? | **On the tablet** (`~/Pictures/Frame`) | It works offline, with nothing to host. |
| How is the app built? | **A pure-QML app** packaged with `clickable` | Ubuntu Touch's interface is QML, so there's no compiling and very little code. |

## What was done

1. Wrote the plan: back up the tablet, unlock the bootloader, install Ubuntu Touch with the UBports Installer, then install the app and copy photos over.
2. Wrote the photo frame app in `photo-frame/`:
   - `qml/Main.qml`: the whole app in about 300 lines of QML. Timings are settings at the top of the file.
   - `manifest.json`, `photo-frame.apparmor`, `photo-frame.desktop`, `clickable.yaml`: the packaging files.

### How the app works

- **Two stacked image layers** make the cross-fade. The next photo loads into the hidden layer, and only once it has fully loaded do the two layers swap opacity. You never see a half-loaded image.
- **Shuffle without repeats.** All photos are shuffled into a queue and dealt out 12 per round. When the queue runs out it's reshuffled, and the photo on screen is kept from coming up again straight away.
- **The full-screen clock doubles as a loading screen.** It stays up until the first photo of the next round is ready, so the change back to photos is clean.
- **Robustness.** Photos are turned upright using their EXIF rotation and decoded at screen size to save memory. Files that can't be opened are skipped. New photos dropped into the folder are picked up without a restart.
- **Keeps the screen awake** using Ubuntu Touch's `ScreenSaver` control. It's loaded so that the same file still runs on a desktop for testing.

## Challenges

- **Finding a Linux that supports the tablet.** Many Android tablets have no mainline Linux support at all. postmarketOS has no port for this model, so we went with the Ubuntu Touch port.
- **Ubuntu Touch 24.04 is new.** The framework name (`ubuntu-touch-24.04-1.x`) and AppArmor policy version in the packaging are our best understanding and haven't been confirmed. They'll be checked on the device once Ubuntu Touch is installed.

## Open items

- [ ] Install tools: adb/fastboot, Docker, clickable, UBports Installer, usbipd-win
- [ ] Confirm the framework and policy version on the tablet
- [ ] Add the app icon (custom SVG logo coming)
- [ ] Start the app on boot
- [ ] Record the Android version, build number and screen resolution

## Next milestone

Get the toolchain installed, and build the app on the PC to check it packages before the tablet is touched.
