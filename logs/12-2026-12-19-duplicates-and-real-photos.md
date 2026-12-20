# 12: No more duplicates, and the real photos are on

Date: 2026-12-19 (CST)

## Where things stand

The frame holds its real set of 60 photos. Uploading now skips duplicates, even when the copies differ in file name, format or size.

## What was done

- Added duplicate detection to `scripts/push-photos.sh`. Each photo is shrunk to a tiny greyscale thumbnail and turned into a 64-bit fingerprint. Two photos match if 3 or fewer bits differ and they have the same shape.
- It compares against the photos already on the tablet and within the upload, keeping the largest copy. A different photo with a taken name gets a number added, and `--force` overrides a wrong match.
- Tested with a fake tablet and generated images, then with a dry run on the real folder.
- Uploaded the real photos: 165 files in, 54 pushed, 111 skipped, 0 failed. With the 6 already there, the frame has 60.

## Challenges

- **File names weren't enough.** Skipping by name missed renamed copies and could drop a different photo that shared a name. All 6 earlier test photos were in the new folder under other names, and each was recognised.
- **Generic names.** Nine files with the same iPhone name turned out to be three pictures with three copies each. A contact sheet confirmed it.
- **Why the script and not the app.** The app is pure QML, which isn't well suited to comparing and deleting files.

## Next steps

1. Watch a full pass on the frame for sideways or repeated photos.
2. Set the PIN that will be handed over with the gift.
3. Check the case for battery swelling, and leave the frame running overnight.
