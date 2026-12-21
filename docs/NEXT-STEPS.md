# Next steps: developer notes

The frame is finished and gifted at version 1.2.0. These are notes for a later round of fine-tuning. None of it is started. Each item lists the goal, where it touches the code, a suggested approach and the open questions to settle first.

Suggested order: **1** (settings screen) first, because 2 plugs into it. **3** (phone uploads) is independent and the biggest win for day-to-day use, since the recipient will be the one adding photos.

---

## 1. Settings screen for photo and clock timing

**Goal:** change how long each photo shows and how long the clock shows, on the tablet, without rebuilding the app.

**Where it lives today:** the `SETTINGS` block at the top of `app/qml/Main.qml`:

| Property | Default | Meaning |
|---|---|---|
| `photoSeconds` | 10 | seconds per photo |
| `clockSeconds` | 60 | seconds the full-screen clock shows between rounds |
| `photosPerRound` | 12 | photos before the clock comes back |
| `fadeMs` | 1500 | cross-fade length |

**Approach:**

- Add `app/qml/SettingsPanel.qml`: a full-screen overlay with large, finger-friendly controls (steppers or preset buttons such as 5 / 10 / 20 / 30 / 60 s for photos, and 15 s / 30 s / 1 min / 2 min for the clock). Big touch targets, since it will be used rarely and by someone who isn't technical.
- Open it with a gesture that won't fire by accident, for example a **long press (2 to 3 s) in a corner**, or a small gear that fades in for a few seconds after any tap and then hides. A plain on-screen button would sit on top of every photo.
- Persist values with `Qt.labs.settings` (`Settings { category: "frame"; property alias photoSeconds: ... }`). It's part of Qt 5 and needs no new AppArmor group, because it writes inside the app's own config folder. `QtQuick.LocalStorage` works too if more structured data is needed later.
- Bind the existing timers to the stored values so a change takes effect at the next photo, without restarting.
- Pause the slideshow and the clock while the panel is open, and close it automatically after about 30 s of no touches so the frame never gets stuck on it.
- Bump the version in `app/manifest.json` (1.3.0) and reinstall with `clickable build` and `clickable install` as before.

**Open questions:** which gesture opens it; whether `photosPerRound` and the fade length should be exposed too, or kept fixed.

---

## 2. Holiday animations, chosen in settings

**Goal:** seasonal versions of the clock scene (and maybe the photo overlay), switchable from the settings screen.

**Where it lives today:** `app/qml/ClockScene.qml` animates the storybook scene. The still art and sprites are drawn by `scripts/make-clock-art.py` into `app/assets/clock/` (background, coach, horses, pumpkin, mice). The midnight pumpkin change is a good model for a "variant" of the scene.

**Approach:**

- Add a `theme` setting with values such as `storybook` (today's scene), `christmas`, `halloween`, `valentines`, `spring` and **`auto`**, which picks a theme by date (for example Dec 1 to 26 → christmas, Oct 15 to 31 → halloween, Feb 7 to 14 → valentines, otherwise storybook).
- Keep each theme's art in its own folder, `app/assets/clock/<theme>/`, with the same file names, and have `make-clock-art.py` take a `--theme` argument (or draw all themes in one run). `ClockScene.qml` then loads `"../assets/clock/" + theme + "/background.png"` and so on, so the animation code stays shared.
- Theme-specific extras (falling snow, bats, floating hearts, petals) as a small particle layer in QML: a `Repeater` of pixel sprites moved by a `Timer`, in the same style as the twinkling stars, rather than `QtQuick.Particles`, to keep the 8-bit look and the CPU load low.
- Optional: a light overlay during photos too (a few snowflakes drifting over the corner clock), with its own on/off switch so it never covers faces.
- Check the cost on the tablet: watch for stutter in the cross-fades and for battery drain when it's unplugged. Keep sprite counts small.
- Preview each theme with a faked date, the same way midnight was tested for version 1.2.0 (see `logs/13-2026-12-19-storybook-clock.md`).

**Open questions:** which holidays to include first; whether `auto` should be the default; whether a theme should also change the title screen.

---

## 3. Send photos straight from a phone

**Goal:** add photos from the recipient's phone (HEIC photos if it's an iPhone) without the PC, the USB cable or `scripts/push-photos.sh`.

**What happens today:** photos go to the PC, then `push-photos.sh` in WSL converts HEIC to JPEG, rotates, shrinks to 1280 px, skips duplicates and `adb push`es them to `/home/phablet/Pictures/Frame`. That stays as the fallback.

**Decided (2026-12-21):** the recipient will be the main person adding photos, from home, on the same Wi-Fi as the frame. So build option 1, a local upload page, and design it for the recipient rather than a developer. Remote adding (options 2 and 3) isn't needed.

**Design goals for the recipient:**

- No app to install and nothing to type: scan a QR code shown on the frame (for example on the settings panel, or by a long press), which opens the upload page with its access code built in. They can then save it to the phone's home screen.
- One big "Add photos" button that opens the photo library and allows picking many photos at once, with a progress bar and a clear "Done, 12 photos added" message.
- Friendly messages for the common problems: phone not on the home Wi-Fi, a photo that was already on the frame, the frame turned off.
- A simple way to remove a photo they don't want on the frame (the "Manage photos" page below), because without the PC they'd have no other way to do it.
- Keep working if the tablet's IP address changes: reserve the address in the router (DHCP reservation), or let the QR code always show the current address.

**Options, recommended first:**

1. **A small upload page served by the tablet (chosen).** A tiny web server runs on the tablet as a user service (started like `scripts/glass-slipper-gallery-autostart.service`). On the same Wi-Fi, open `http://<tablet IP>:8080` on the phone, tap "Choose photos", pick from the photo library, upload.
   - The page can shrink and re-encode each photo **in the phone's browser** (canvas → JPEG, longest side 1280 px) before sending, so the tablet needs no ImageMagick or HEIC decoder. iPhone Safari normally hands a JPEG to a web page's file picker, but confirm this on the real phone.
   - Duplicates: send a small fingerprint (for example an 8x8 average hash, like the one in `push-photos.sh`) with each photo, and have the server skip near matches.
   - Possible server: `python3 -m http.server` isn't enough (no upload); a ~100-line Python `http.server` script, or a small Go binary, would be. Check which runtime is present on Ubuntu Touch 24.04 before choosing, and ask before installing anything.
   - Security: listen only on the home network, and require a short PIN or a secret link (a QR code shown on the frame's title screen or settings panel is a nice touch). Don't open it to the internet.
   - Make the frame show new photos without a restart. `FolderListModel` already notices new files, so check that a new photo joins the next round.
   - A "Manage photos" page (now a must, since the recipient has no PC route) on the same server to see and delete photos from the phone.
2. **Shared-folder sync (Syncthing or Nextcloud).** The phone keeps a folder in sync with the frame. Good for remote adding by family members, but the iPhone app story is weaker (Syncthing has no official iOS app) and HEIC conversion still has to happen somewhere.
3. **Pull from a shared online album.** The frame downloads new photos from a shared album or cloud folder every few hours. Best for adding photos from far away, but it depends on a third-party service and its API, needs credentials stored on the tablet, and is the most work to keep working.
4. **Wi-Fi adb from the PC** (`push-photos.sh --connect <IP>`): removes the cable but not the PC. It's already supported and still untested on the real tablet.

Options 2 to 4 are kept for reference only.

**Open questions:** which server runtime is available on the tablet; whether the recipient uses an iPhone too (the browser-side resize should handle HEIC either way, but test on their phone).

---

## Working notes

- Build and install from `app/` with `clickable build` and `clickable install`; the install route used for the gift is in `logs/08-2026-12-18-app-installed.md`.
- The AppArmor profile (`app/glass-slipper-gallery.apparmor`) only has `picture_files_read` and `keep-display-on`. Items 1 and 2 shouldn't need more. Item 3's server runs outside the app, so it doesn't change the app's profile.
- Add a new milestone in `logs/` and update `logs/timing.md` when this work starts.
