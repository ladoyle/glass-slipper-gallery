#!/usr/bin/env python3
"""Draw the pixel art for the full-screen clock into app/assets/clock/.

Needs ImageMagick (convert). Run from anywhere: python3 scripts/make-clock-art.py
The art is drawn on a 320x200 grid and saved at 4x (the tablet is 1280x800).
"""
import random
import subprocess
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "app" / "assets" / "clock"

NAVY, BLUE, LAV, GOLD, WHITE = (15, 27, 61), (142, 201, 240), (155, 143, 217), (245, 208, 111), (255, 255, 255)
STONE, STONE2, GROUND, ROAD = (58, 66, 128), (76, 85, 154), (30, 38, 80), (52, 56, 104)
PUMP, PUMP2, STEM = (242, 154, 74), (200, 108, 52), (96, 150, 96)
BROWN, PINK = (150, 100, 62), (232, 150, 160)

HORSE = [
    "..........##....",
    ".........####...",
    ".........##.##..",
    "........###.....",
    "p.#########.....",
    "pp########......",
    ".p########......",
]
LEGS = [["..#..#..#..#....", ".#...#..#...#...", "#....#..#....#.."],
        ["...#.#...#.#....", "...##.....##....", "...#.#....#.#..."]]

COACH = [
    "...........g..........",
    "..........ggg.........",
    "........oOooOoo.......",
    "......ooOooooOooo.....",
    ".....oOooooooooOoo....",
    "....oOoowwwwoooooOo...",
    "....oOoowwwwoooooOo...",
    "....oOoowwwwoooooOo...",
    "....oOooooooooooOoo...",
    ".....oOooooooooOoo....",
    "......ooOooooOooo.....",
    ".......gggggggggg.....",
]

MOUSE = [
    "........ee....",
    ".......bbbb...",
    "..bbbbbbbbkb..",
    ".bbbbbbbbbbbbn",
    "tbbbbbbbbbbb..",
    "t..n..n..n.n..",
]


class Canvas:
    def __init__(self, w, h, fill=None):
        self.w, self.h = w, h
        self.px = [[fill] * w for _ in range(h)]

    def put(self, x, y, colour, w=1, h=1):
        for yy in range(max(0, y), min(self.h, y + h)):
            for xx in range(max(0, x), min(self.w, x + w)):
                self.px[yy][xx] = colour

    def sprite(self, x, y, rows, colours):
        for r, row in enumerate(rows):
            for i, v in enumerate(row):
                if v in colours:
                    self.put(x + i, y + r, colours[v])

    def save(self, name, scale):
        data = bytearray()
        for row in self.px:
            line = b"".join(bytes(c + (255,) if c else (0, 0, 0, 0)) * scale for c in row)
            data += line * scale
        size = "%dx%d" % (self.w * scale, self.h * scale)
        subprocess.run(["convert", "-size", size, "-depth", "8", "rgba:-", str(OUT / name)],
                       input=bytes(data), check=True)


# ---------- Still background: moon, castle, ground, road ----------

def tower(c, x, top, w, base, colour):
    c.put(x, top, colour, w, base - top)
    half = w // 2 + 2
    for r in range(half * 2):                       # pointed roof
        span = r // 2 + 1
        c.put(x + w // 2 - span, top - half * 2 + r, LAV, 2 * span, 1)
    c.put(x + w // 2, top - half * 2 - 4, GOLD, 1, 4)
    c.put(x + w // 2 + 1, top - half * 2 - 4, BLUE, 3, 2)


WINDOWS = [(123, 153), (195, 153), (138, 148), (180, 148), (159, 139), (159, 150),
           (130, 161), (142, 161), (175, 161), (187, 161)]


def background():
    c = Canvas(320, 200, NAVY)
    for dx in range(-13, 14):                       # crescent moon
        for dy in range(-13, 14):
            if dx * dx + dy * dy <= 169 and (dx - 7) ** 2 + (dy + 4) ** 2 > 130:
                c.put(22 + dx, 26 + dy, GOLD)
    c.put(0, 172, GROUND, 320, 28)
    base = 172
    for x, top, w, colour in [(120, 148, 8, STONE), (192, 148, 8, STONE),
                              (134, 142, 10, STONE2), (176, 142, 10, STONE2), (154, 134, 12, STONE2)]:
        tower(c, x, top, w, base, colour)
    c.put(124, 156, STONE, 72, base - 156)
    for x in range(124, 196, 8):
        c.put(x, 153, STONE, 4, 3)
    for r in range(9):                              # arched door
        half = min(6, r + 2)
        c.put(160 - half, base - 9 + r, NAVY, 2 * half, 1)
    for x, y in WINDOWS:
        c.put(x, y, GOLD, 2, 4)
    c.put(0, 190, ROAD, 320, 10)
    for x in range(0, 320, 16):
        c.put(x, 195, STONE2, 7, 1)
    c.save("background.png", 4)


# ---------- Moving sprites ----------
# All sprites share one 64x24 frame (8 screen pixels per art pixel), so the
# app can stack them at the same position. The coach's top row is y = 1.

def coach(step):
    c = Canvas(64, 24)
    bob = step % 2
    c.sprite(0, 1 + bob, COACH, {"o": WHITE, "O": LAV, "w": GOLD, "g": WHITE})
    for cx in (8, 17):                              # wheels
        cy = 17
        for dx in range(-5, 6):
            for dy in range(-5, 6):
                if 14 <= dx * dx + dy * dy <= 27:
                    c.put(cx + dx, cy + dy, WHITE)
        for d in range(-3, 4):
            if step % 2:
                c.put(cx + d, cy, WHITE)
                c.put(cx, cy + d, WHITE)
            else:
                c.put(cx + d, cy + d, WHITE)
                c.put(cx + d, cy - d, WHITE)
    c.save("coach%d.png" % step, 8)


def horses(step):
    c = Canvas(64, 24)
    c.put(20, 11, WHITE, 24, 1)                     # harness
    for n, x in enumerate((28, 42)):
        c.sprite(x, 12, HORSE + LEGS[(step + n) % 2], {"#": WHITE, "p": LAV})
    c.save("horses%d.png" % step, 8)


def pumpkin():
    c = Canvas(64, 24)
    for dx in range(-11, 12):
        for dy in range(-10, 11):
            if (dx / 11.5) ** 2 + (dy / 10.5) ** 2 <= 1:
                c.put(11 + dx, 13 + dy, PUMP2 if abs(dx) in (4, 9) else PUMP)
    c.put(10, 0, STEM, 3, 4)
    c.save("pumpkin.png", 8)


def mice():
    c = Canvas(64, 24)
    for x in (29, 44):
        c.sprite(x, 16, MOUSE, {"b": BROWN, "e": PINK, "n": PINK, "t": PINK, "k": NAVY})
    c.save("mice.png", 8)


def stars():
    """Positions of the twinkling stars, to paste into ClockScene.qml."""
    rnd = random.Random(7)
    return [[rnd.randrange(320), rnd.randrange(140)] for _ in range(70)]


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    background()
    for s in (0, 1):
        coach(s)
        horses(s)
    pumpkin()
    mice()
    print(stars())
