# Glass Slipper Gallery

An old Android tablet (a Lenovo Tab M10 HD, TB-X306F) given a second life as a dedicated photo frame running **Ubuntu Touch**, made as a gift.

- Shuffled photos, 12 per round, 10 seconds each, with soft cross-fades
- A small 12-hour clock in the corner of the photos
- A full-screen clock with the date for one minute between rounds
- Works fully offline, with photos stored on the tablet

## Layout

| Path | What it is |
|---|---|
| `app/` | The Ubuntu Touch app: pure QML, packaged with [clickable](https://clickable-ut.dev) |
| `app/qml/Main.qml` | The whole app. Timings are settings at the top of the file. |
| `logs/` | The build log: milestone snapshots and a timing report |
| `tablet-photo-frame-plan.txt` | The original plan and tablet specs |

## Build and install

From `app/`, with the tablet connected over adb:

```
clickable build
clickable install
adb push *.jpg /home/phablet/Pictures/Frame/
```
