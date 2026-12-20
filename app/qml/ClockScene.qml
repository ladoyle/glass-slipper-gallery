import QtQuick 2.12

// Full-screen pixel-art clock: castle, carriage and horses under a night sky.
// Laid out on a 1280x800 frame and scaled to the screen. The still art comes
// from scripts/make-clock-art.py.
Rectangle {
    id: scene
    color: "#0F1B3D"

    property date now: new Date()
    property bool active: false          // the clock is the current screen
    property bool midnight: false        // 11:59:30 PM to 12:01 AM

    // ---------- Carriage state ----------
    property real coachX: -128           // on the 320-wide art grid
    property int step: 0                 // walking frame
    property bool arrived: false
    property bool pumpkinOn: false
    property bool miceOn: false
    readonly property bool struck: midnight && now.getHours() === 0
    property int tick: 0                 // drives the twinkling

    onActiveChanged: Qt.callLater(restart)
    onMidnightChanged: Qt.callLater(restart)
    onStruckChanged: maybeTransform()
    onArrivedChanged: maybeTransform()

    function restart() {
        rides.stop()
        midnightRide.stop()
        transform.stop()
        if (!active)
            return                       // leave the picture as it is while it fades
        arrived = false
        pumpkinOn = false
        miceOn = false
        coachX = -128
        if (midnight)
            midnightRide.start()
        else
            rides.start()
    }

    function maybeTransform() {
        if (active && struck && arrived && !pumpkinOn)
            transform.start()
    }

    // Cross twice while the clock shows.
    SequentialAnimation {
        id: rides
        PauseAnimation { duration: 3000 }
        NumberAnimation { target: scene; property: "coachX"; from: -128; to: 320; duration: 8000 }
        PauseAnimation { duration: 34000 }
        NumberAnimation { target: scene; property: "coachX"; from: -128; to: 320; duration: 8000 }
    }

    // At midnight, roll in and stop.
    SequentialAnimation {
        id: midnightRide
        NumberAnimation { target: scene; property: "coachX"; from: -128; to: 93; duration: 8000 }
        PropertyAction { target: scene; property: "arrived"; value: true }
    }

    // Blink from carriage to pumpkin, then from horses to mice.
    SequentialAnimation {
        id: transform
        SequentialAnimation {
            loops: 3
            PropertyAction { target: scene; property: "pumpkinOn"; value: true }
            PauseAnimation { duration: 250 }
            PropertyAction { target: scene; property: "pumpkinOn"; value: false }
            PauseAnimation { duration: 250 }
        }
        PropertyAction { target: scene; property: "pumpkinOn"; value: true }
        PauseAnimation { duration: 800 }
        SequentialAnimation {
            loops: 3
            PropertyAction { target: scene; property: "miceOn"; value: true }
            PauseAnimation { duration: 250 }
            PropertyAction { target: scene; property: "miceOn"; value: false }
            PauseAnimation { duration: 250 }
        }
        PropertyAction { target: scene; property: "miceOn"; value: true }
    }

    Timer {
        interval: 140
        running: rides.running && scene.coachX > -128 && scene.coachX < 320 || midnightRide.running
        repeat: true
        onTriggered: scene.step = 1 - scene.step
    }

    Timer {
        interval: 400
        running: scene.visible && scene.opacity > 0
        repeat: true
        onTriggered: scene.tick++
    }

    // ---------- Picture ----------
    Item {
        width: 1280
        height: 800
        anchors.centerIn: parent
        scale: Math.min(scene.width / 1280, scene.height / 800)

        Image {
            source: "../assets/clock/background.png"
            smooth: false
        }

        // Twinkling stars (positions printed by make-clock-art.py).
        Repeater {
            model: [[165,38],[202,12],[37,137],[48,93],[298,14],[259,54],[19,22],[222,107],[35,61],[46,108],[30,31],[114,15],[295,101],[25,56],[23,34],[148,107],[73,138],[60,78],[286,46],[52,48],[190,24],[280,16],[288,15],[316,52],[254,136],[218,80],[238,116],[185,76],[127,46],[124,20],[294,76],[268,126],[175,114],[147,18],[60,131],[214,42],[175,38],[250,107],[20,19],[285,80],[174,89],[304,127],[296,116],[35,23],[138,121],[33,15],[158,114],[145,98],[177,5],[236,90],[86,29],[252,15],[111,73],[66,63],[203,100],[254,20],[85,114],[205,71],[70,110],[281,71],[212,91],[194,59],[77,21],[90,38],[118,59],[6,124],[301,46],[134,72],[2,37],[214,136]]
            Rectangle {
                x: modelData[0] * 4
                y: modelData[1] * 4
                width: 4
                height: 4
                color: index % 4 ? "#8EC9F0" : "#FFFFFF"
                visible: (index + scene.tick) % 9 !== 0
            }
        }

        // Gold sparkles.
        Repeater {
            model: [[30, 80, 4], [298, 22, 5], [290, 112, 3], [48, 130, 3]]
            Item {
                readonly property int arm: (scene.tick + index) % 4 ? modelData[2] : 1
                x: modelData[0] * 4
                y: modelData[1] * 4
                Rectangle { x: -arm * 4; width: (2 * arm + 1) * 4; height: 4; color: "#F5D06F" }
                Rectangle { y: -arm * 4; width: 4; height: (2 * arm + 1) * 4; color: "#F5D06F" }
            }
        }

        // Two castle windows flicker.
        Repeater {
            model: [Math.floor(scene.tick / 3) % 10, (Math.floor(scene.tick / 4) + 5) % 10]
            Rectangle {
                readonly property var spot: [[123,153],[195,153],[138,148],[180,148],[159,139],
                                             [159,150],[130,161],[142,161],[175,161],[187,161]][modelData]
                x: spot[0] * 4
                y: spot[1] * 4
                width: 8
                height: 16
                color: "#C86C34"
            }
        }

        // ---------- Time and date ----------
        Canvas {
            id: lettering
            width: 1280
            height: 420

            readonly property string time: Qt.formatTime(scene.now, "h:mm AP").split(" ")[0]
            readonly property string ampm: scene.now.getHours() < 12 ? "AM" : "PM"
            // Fixed English names, so every letter is in the pixel font below.
            readonly property string day:
                ["Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"][scene.now.getDay()]
                + ", " +
                ["January", "February", "March", "April", "May", "June", "July", "August",
                 "September", "October", "November", "December"][scene.now.getMonth()]
                + " " + scene.now.getDate()

            onTimeChanged: requestPaint()
            onAmpmChanged: requestPaint()
            onDayChanged: requestPaint()

            readonly property var font: ({
                "0": ".###./#...#/#..##/#.#.#/##..#/#...#/.###.",
                "1": "..#../.##../..#../..#../..#../..#../.###.",
                "2": ".###./#...#/....#/...#./..#../.#.../#####",
                "3": "####./....#/....#/.###./....#/....#/####.",
                "4": "...#./..##./.#.#./#..#./#####/...#./...#.",
                "5": "#####/#..../####./....#/....#/#...#/.###.",
                "6": ".###./#..../#..../####./#...#/#...#/.###.",
                "7": "#####/....#/...#./..#../.#.../.#.../.#...",
                "8": ".###./#...#/#...#/.###./#...#/#...#/.###.",
                "9": ".###./#...#/#...#/.####/....#/....#/.###.",
                ":": "./#/#/./#/#/.",
                ",": "../../../../../.#/#.",
                " ": ".../.../.../.../.../.../...",
                "A": ".###./#...#/#...#/#####/#...#/#...#/#...#",
                "D": "####./#...#/#...#/#...#/#...#/#...#/####.",
                "F": "#####/#..../#..../####./#..../#..../#....",
                "J": "..###/...#./...#./...#./...#./#..#./.##..",
                "M": "#...#/##.##/#.#.#/#.#.#/#...#/#...#/#...#",
                "N": "#...#/##..#/#.#.#/#..##/#...#/#...#/#...#",
                "O": ".###./#...#/#...#/#...#/#...#/#...#/.###.",
                "P": "####./#...#/#...#/####./#..../#..../#....",
                "S": ".####/#..../#..../.###./....#/....#/####.",
                "T": "#####/..#../..#../..#../..#../..#../..#..",
                "W": "#...#/#...#/#...#/#.#.#/#.#.#/##.##/#...#",
                "a": "...../...../.###./....#/.####/#...#/.####",
                "b": "#..../#..../#.##./##..#/#...#/#...#/####.",
                "c": "...../...../.####/#..../#..../#..../.####",
                "d": "....#/....#/.##.#/#..##/#...#/#...#/.####",
                "e": "...../...../.###./#...#/#####/#..../.###.",
                "h": "#..../#..../#.##./##..#/#...#/#...#/#...#",
                "i": ".#./.../##./.#./.#./.#./###",
                "l": "##/.#/.#/.#/.#/.#/.#",
                "m": "...../...../##.#./#.#.#/#.#.#/#.#.#/#.#.#",
                "n": "...../...../#.##./##..#/#...#/#...#/#...#",
                "o": "...../...../.###./#...#/#...#/#...#/.###.",
                "p": "...../...../####./#...#/####./#..../#....",
                "r": "...../...../#.##./##..#/#..../#..../#....",
                "s": "...../...../.####/#..../.###./....#/####.",
                "t": ".#./.#./###/.#./.#./.#./..#",
                "u": "...../...../#...#/#...#/#...#/#..##/.##.#",
                "v": "...../...../#...#/#...#/#...#/.#.#./..#..",
                "y": "...../...../#...#/#...#/.####/....#/.###."
            })

            // Width of the lit pixels, without the gap after the last letter.
            function widthOf(s, size) {
                var w = -1
                for (var i = 0; i < s.length; i++)
                    w += font[s[i]].indexOf("/") + 1
                return w * size
            }

            function write(ctx, s, x, y, size, colour) {
                ctx.fillStyle = colour
                for (var i = 0; i < s.length; i++) {
                    var rows = font[s[i]].split("/")
                    for (var r = 0; r < rows.length; r++)
                        for (var c = 0; c < rows[r].length; c++)
                            if (rows[r][c] === "#")
                                ctx.fillRect(x + c * size, y + r * size, size, size)
                    x += (rows[0].length + 1) * size
                }
            }

            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                // Time and AM/PM are centred together, 32 px apart.
                var timeW = widthOf(time, 30)
                var x = Math.round((1280 - (timeW + 32 + widthOf(ampm, 12))) / 2)
                var ampmX = x + timeW + 32
                write(ctx, time, x + 8, 52 + 8, 30, "#9B8FD9")
                write(ctx, time, x, 52, 30, "#8EC9F0")
                write(ctx, ampm, ampmX + 8, 178 + 8, 12, "#9B8FD9")
                write(ctx, ampm, ampmX, 178, 12, "#8EC9F0")
                write(ctx, day, Math.round((1280 - widthOf(day, 8)) / 2), 328, 8, "#FFFFFF")
            }
        }

        // ---------- Carriage and horses ----------
        Item {
            x: Math.round(scene.coachX) * 4
            y: 592
            width: 512
            height: 192

            Image { source: "../assets/clock/coach0.png"; smooth: false; visible: !scene.pumpkinOn && scene.step === 0 }
            Image { source: "../assets/clock/coach1.png"; smooth: false; visible: !scene.pumpkinOn && scene.step === 1 }
            Image { source: "../assets/clock/horses0.png"; smooth: false; visible: !scene.miceOn && scene.step === 0 }
            Image { source: "../assets/clock/horses1.png"; smooth: false; visible: !scene.miceOn && scene.step === 1 }
            Image { source: "../assets/clock/pumpkin.png"; smooth: false; visible: scene.pumpkinOn }
            Image { source: "../assets/clock/mice.png"; smooth: false; visible: scene.miceOn }
        }
    }
}
