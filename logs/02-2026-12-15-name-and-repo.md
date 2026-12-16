# Milestone 02: A name, a logo and a git repo

**Date:** 2026-12-15 · **Status:** App renamed and under version control · **Next:** install tools

## The project gets a name: Glass Slipper Gallery

The working name was `tab-photos`, which is accurate but not much fun. This frame is a gift for someone who loves cats, Cinderella and sparkly jewelry, so the shortlist leaned into that:

- Happily Ever Photo
- Midnight Sparkle (photos twinkle until the clock strikes, and the frame really does switch to a clock)
- Purrtrait Gallery
- Whiskers & Glass Slippers
- Sparkle Paws
- **Glass Slipper Gallery** ✨ (the winner)

A note for anyone naming a Cinderella-themed project they'll publish: the fairy tale itself is public domain, but Disney's versions of it, including songs and phrases like "Bibbidi-Bobbidi-Boo", are not. The shortlist stayed on the safe side.

## What changed

- The app is now **Glass Slipper Gallery** everywhere: the window title, the app drawer label and the package id (`glass-slipper-gallery.technoise`).
- The app folder moved from `photo-frame/` to `app/`, and the packaging files were renamed to match.
- **A custom logo** was added at `app/assets/logo.svg`: a framed family photo against sunset mountains. Ubuntu Touch shows it as the app icon in the app drawer and app switcher. It never appears on the frame screen itself.
- The project became a **git repository**, with a `.gitignore` for clickable's build output and Windows download metadata (`:Zone.Identifier` files).

## Challenges

- **Renaming a folder you're working inside.** The project folder itself (`~/projects/tab-photos`) has to be renamed between sessions, because the coding session runs from inside it and its saved notes are tied to that path. Everything inside the folder was renamed in place, and the folder rename comes after.
- **Is a git repo worth it for about 300 lines?** Yes. There's little code, but on-device tweaks are likely, and the commit history doubles as a dated record for this write-up.

## Next milestone

Install the toolchain (adb/fastboot, Docker, clickable, UBports Installer) and do a first test build of the app.
