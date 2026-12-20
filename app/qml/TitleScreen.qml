import QtQuick 2.12

// Pixel-art title shown at start-up, with no photos, or when every photo fails.
// Drawn on a 320x200 grid and scaled to the screen.
Rectangle {
    id: title
    color: "#0F1B3D"

    property string message: ""          // "", "empty" or "failed"

    // Lettering, one string per pixel row ("#" is lit).
    readonly property var glassRows: [".###..##........................####.##..#.........................", "#...#..#.......................#......#............................", "#......#..###...####..####.....#......#.##..####..####...###..#.##.", "#.###..#.....#.#.....#..........###...#..#..#...#.#...#.#...#.##..#", "#...#..#..####..###...###..........#..#..#..#...#.#...#.#####.#....", "#...#..#.#...#.....#.....#.........#..#..#..#...#.#...#.#.....#....", ".###...#..####.####..####......####...#.###.####..####...###..#....", "............................................#.....#................", "............................................#.....#................", "..................................................................."]
    readonly property var galleryRows: [".###........##.##..................", "#...#........#..#..................", "#......###...#..#..###..#.##..#...#", "#.###.....#..#..#.#...#.##..#.#...#", "#...#..####..#..#.#####.#.....#...#", "#...#.#...#..#..#.#.....#.....#...#", ".###...####..#..#..###..#......####", "..................................#", "...............................###.", "..................................."]
    readonly property var emptyRows: ["#...#.................#............#...............................#...", "##..#.................#............#...............................#...", "#.#.#..###......####..#.##...###..###..###...####.....#...#..###..###..", "#..##.#...#.....#...#.##..#.#...#..#..#...#.#.........#...#.#...#..#...", "#...#.#...#.....#...#.#...#.#...#..#..#...#..###......#...#.#####..#...", "#...#.#...#.....#...#.#...#.#...#..#..#...#.....#.....#...#.#......#...", "#...#..###......####..#...#..###....#..###..####.......####..###....#.#", "................#.........................................#............", "................#......................................###.............", "......................................................................."]
    readonly property var failedRows: ["#...#..............................##......#..#.....................#............#....................................##.....#.....#.................................................#..", "##..#.............................#........#..#.....................#............#.....................................#.....#.....#.................................................#..", "#.#.#..###..#.##...###.......###..###.....###.#.##...###......####..#.##...###..###..###...####......####..###..#...#..#..##.#.....#.##...###.......###..####...###..#.##...###...##.#..", "#..##.#...#.##..#.#...#.....#...#.#........#..##..#.#...#.....#...#.##..#.#...#..#..#...#.#.........#.....#...#.#...#..#.#..##.....##..#.#...#.....#...#.#...#.#...#.##..#.#...#.#..##..", "#...#.#...#.#...#.#####.....#...#.#........#..#...#.#####.....#...#.#...#.#...#..#..#...#..###......#.....#...#.#...#..#.#...#.....#...#.#####.....#...#.#...#.#####.#...#.#####.#...#..", "#...#.#...#.#...#.#.........#...#.#........#..#...#.#.........#...#.#...#.#...#..#..#...#.....#.....#.....#...#.#..##..#.#...#.....#...#.#.........#...#.#...#.#.....#...#.#.....#...#..", "#...#..###..#...#..###.......###..#.........#.#...#..###......####..#...#..###....#..###..####.......####..###...##.#..#..####.....####...###.......###..####...###..#...#..###...####.#", "..............................................................#..........................................................................................#..............................", "..............................................................#..........................................................................................#..............................", "........................................................................................................................................................................................"]

    readonly property real unit: Math.min(width / 320, height / 200)

    // Old console start-up: fade in by steps, then the sparkles blink. 5 seconds in all.
    function play() { intro.restart() }

    SequentialAnimation {
        id: intro
        PropertyAction { target: letters; property: "opacity"; value: 0 }
        PropertyAction { target: sparkles; property: "visible"; value: false }
        // 8 brightness steps (3.2 s)
        SequentialAnimation {
            loops: 8
            PauseAnimation { duration: 400 }
            ScriptAction { script: letters.opacity = Math.min(1, letters.opacity + 0.125) }
        }
        PauseAnimation { duration: 200 }
        // Sparkles blink (1.6 s)
        PropertyAction { target: sparkles; property: "visible"; value: true }
        PauseAnimation { duration: 300 }
        PropertyAction { target: sparkles; property: "visible"; value: false }
        PauseAnimation { duration: 250 }
        PropertyAction { target: sparkles; property: "visible"; value: true }
        PauseAnimation { duration: 300 }
        PropertyAction { target: sparkles; property: "visible"; value: false }
        PauseAnimation { duration: 250 }
        PropertyAction { target: sparkles; property: "visible"; value: true }
        PauseAnimation { duration: 500 }
    }

    Item {
        anchors.centerIn: parent
        width: 320 * title.unit
        height: 200 * title.unit

        Canvas {
            id: letters
            anchors.fill: parent
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            function draw(ctx, rows, y, size, colour, offset) {
                var x = Math.floor((320 - rows[0].length * size) / 2) + offset
                ctx.fillStyle = colour
                for (var r = 0; r < rows.length; r++)
                    for (var i = 0; i < rows[r].length; i++)
                        if (rows[r][i] === "#")
                            ctx.fillRect((x + i * size) * title.unit, (y + offset + r * size) * title.unit,
                                         size * title.unit, size * title.unit)
            }

            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                // Lavender shadows first, ice-blue letters on top.
                draw(ctx, title.glassRows, 45, 4, "#9B8FD9", 3)
                draw(ctx, title.galleryRows, 90, 4, "#9B8FD9", 3)
                draw(ctx, title.glassRows, 45, 4, "#8EC9F0", 0)
                draw(ctx, title.galleryRows, 90, 4, "#8EC9F0", 0)
                if (title.message === "empty")
                    draw(ctx, title.emptyRows, 160, 1, "#FFFFFF", 0)
                else if (title.message === "failed")
                    draw(ctx, title.failedRows, 160, 1, "#FFFFFF", 0)
            }
        }

        Item {
            id: sparkles
            anchors.fill: parent
            Repeater {
                model: [[34, 30, 6], [288, 42, 4], [58, 135, 4], [270, 128, 6], [176, 20, 3]]
                Item {
                    x: modelData[0] * title.unit
                    y: modelData[1] * title.unit
                    Rectangle {
                        y: -modelData[2] * title.unit
                        width: 2 * title.unit
                        height: (2 * modelData[2] + 1) * title.unit
                        color: "#F5D06F"
                    }
                    Rectangle {
                        x: -modelData[2] * title.unit
                        width: (2 * modelData[2] + 1) * title.unit
                        height: 2 * title.unit
                        color: "#F5D06F"
                    }
                }
            }
        }
    }

    onMessageChanged: letters.requestPaint()
}
