import QtQuick 2.12
import QtQuick.Window 2.12
import Qt.labs.folderlistmodel 2.12

// Glass Slipper Gallery: a photo frame for Ubuntu Touch (Lenovo Tab M10 HD, TB-X306F).
// Shows a round of shuffled photos with a small clock overlay,
// then a full-screen clock, then the next round.

Window {
    id: root

    // ===================== SETTINGS =====================
    property string photoFolder: "/home/phablet/Pictures/Frame"
    property int photosPerRound: 12      // photos per round
    property int photoSeconds: 10        // seconds per photo
    property int clockSeconds: 60        // seconds the full-screen clock shows
    property int fadeMs: 1500            // cross-fade length in milliseconds
    // ====================================================

    visible: true
    visibility: Window.FullScreen
    width: 1280                         // only used when run in a window (desktop testing)
    height: 800
    color: "black"
    title: "Glass Slipper Gallery"

    property date now: new Date()
    property string mode: "photos"       // "photos" or "clock"
    property var queue: []               // shuffled photo URLs still to show
    property int shownInRound: 0
    property int failuresInARow: 0
    property bool frontIsA: true         // which image layer is in front
    property bool roundStarted: false    // first photo of this round has loaded
    property bool running: false
    property bool booting: true          // start-up title animation is playing

    // ---------- Photo list ----------
    FolderListModel {
        id: files
        folder: "file://" + root.photoFolder
        showDirs: false
        showDotAndDotDot: false
        showHidden: false
        caseSensitive: false
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.bmp", "*.gif"]
        onCountChanged: root.filesChanged()
    }

    function filesChanged() {
        if (booting)
            return
        // Start, or start again if every photo had failed and the folder has changed.
        if (files.count > 0 && (!running || (failuresInARow > 0 && mode === "photos" && !slideTimer.running))) {
            running = true
            failuresInARow = 0
            startRound()
        } else if (files.count === 0 && running) {
            running = false
            slideTimer.stop()
            clockTimer.stop()
            queue = []
            imgA.source = ""
            imgB.source = ""
            mode = "photos"
            roundStarted = false
        }
    }

    function currentUrl() {
        return String((frontIsA ? imgA : imgB).source)
    }

    // Fill the queue with every photo in random order (Fisher-Yates).
    function refill() {
        var list = []
        for (var i = 0; i < files.count; i++)
            list.push(String(files.get(i, "fileUrl")))
        for (var j = list.length - 1; j > 0; j--) {
            var k = Math.floor(Math.random() * (j + 1))
            var t = list[j]; list[j] = list[k]; list[k] = t
        }
        // Don't show the photo that's already on screen again straight away.
        if (list.length > 1 && list[0] === currentUrl())
            list.push(list.shift())
        queue = list
    }

    // ---------- Sequence ----------
    function startRound() {
        mode = "photos"
        shownInRound = 0
        roundStarted = false
        nextPhoto()
    }

    function nextPhoto() {
        if (files.count === 0)
            return
        if (shownInRound >= Math.min(photosPerRound, files.count)) {
            showClock()
            return
        }
        if (queue.length === 0)
            refill()
        var q = queue
        var url = q.shift()
        queue = q
        shownInRound++

        var back = frontIsA ? imgB : imgA
        back.source = ""          // force a reload even if it's the same file
        back.source = url
        slideTimer.restart()
    }

    function showClock() {
        slideTimer.stop()
        mode = "clock"
        clockTimer.restart()
    }

    function photoReady(img) {
        var back = frontIsA ? imgB : imgA
        if (img !== back)
            return
        failuresInARow = 0
        frontIsA = !frontIsA      // cross-fade: the back layer comes to the front
        roundStarted = true
    }

    function photoFailed(img) {
        var back = frontIsA ? imgB : imgA
        if (img !== back)
            return
        console.warn("Glass Slipper Gallery: could not load " + img.source)
        failuresInARow++
        shownInRound--
        if (failuresInARow >= files.count) {
            slideTimer.stop()
            return                // every photo failed; the message below shows
        }
        Qt.callLater(nextPhoto)
    }

    Timer {
        id: slideTimer
        interval: root.photoSeconds * 1000
        onTriggered: root.nextPhoto()
    }

    Timer {
        id: clockTimer
        interval: root.clockSeconds * 1000
        onTriggered: root.startRound()
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    // ---------- Photo layers ----------
    Image {
        id: imgA
        anchors.fill: parent
        fillMode: Image.PreserveAspectFit
        autoTransform: true                  // respect EXIF rotation
        asynchronous: true
        cache: false
        smooth: true
        sourceSize.width: Math.max(Screen.width, Screen.height)
        sourceSize.height: Math.max(Screen.width, Screen.height)
        opacity: (root.mode === "photos" && root.roundStarted && root.frontIsA) ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: root.fadeMs; easing.type: Easing.InOutQuad } }
        onStatusChanged: {
            if (status === Image.Ready) root.photoReady(imgA)
            else if (status === Image.Error) root.photoFailed(imgA)
        }
    }

    Image {
        id: imgB
        anchors.fill: parent
        fillMode: Image.PreserveAspectFit
        autoTransform: true
        asynchronous: true
        cache: false
        smooth: true
        sourceSize.width: Math.max(Screen.width, Screen.height)
        sourceSize.height: Math.max(Screen.width, Screen.height)
        opacity: (root.mode === "photos" && root.roundStarted && !root.frontIsA) ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: root.fadeMs; easing.type: Easing.InOutQuad } }
        onStatusChanged: {
            if (status === Image.Ready) root.photoReady(imgB)
            else if (status === Image.Error) root.photoFailed(imgB)
        }
    }

    // ---------- Small time overlay on photos ----------
    Rectangle {
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: Math.round(root.height * 0.03)
        width: overlayText.implicitWidth + overlayText.font.pixelSize * 1.2
        height: overlayText.implicitHeight + overlayText.font.pixelSize * 0.5
        radius: height / 2
        color: "#66000000"
        opacity: (root.mode === "photos" && root.roundStarted) ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: root.fadeMs } }

        Text {
            id: overlayText
            anchors.centerIn: parent
            text: Qt.formatTime(root.now, "h:mm AP")
            color: "#e6ffffff"
            font.pixelSize: Math.round(root.height * 0.04)
        }
    }

    // ---------- Full-screen clock ----------
    // Also covers the gap while the first photo of a round loads.
    Item {
        anchors.fill: parent
        opacity: (files.count > 0 && (root.mode === "clock" || !root.roundStarted)) ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: root.fadeMs } }

        Column {
            anchors.centerIn: parent
            spacing: root.height * 0.02

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: root.height * 0.02
                Text {
                    text: Qt.formatTime(root.now, "h:mm")
                    color: "white"
                    font.pixelSize: Math.round(root.height * 0.30)
                    font.weight: Font.Light
                }
                Text {
                    anchors.baseline: parent.children[0].baseline
                    text: Qt.formatTime(root.now, "AP")
                    color: "#b3ffffff"
                    font.pixelSize: Math.round(root.height * 0.08)
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Qt.formatDate(root.now, "dddd, MMMM d, yyyy")
                color: "#ccffffff"
                font.pixelSize: Math.round(root.height * 0.06)
            }
        }
    }

    // ---------- Title screen ----------
    // At start-up, with no photos, or when none of them will open.
    TitleScreen {
        id: titleScreen
        anchors.fill: parent
        readonly property bool allFailed: files.count > 0 && root.failuresInARow >= files.count
        opacity: (root.booting || files.count === 0 || allFailed) ? 1 : 0
        visible: opacity > 0
        message: root.booting ? "" : files.count === 0 ? "empty" : allFailed ? "failed" : ""
        Behavior on opacity { NumberAnimation { duration: root.fadeMs } }
    }

    Timer {
        interval: 5000                   // length of the start-up animation
        running: true
        onTriggered: {
            root.booting = false
            root.filesChanged()
        }
    }

    // Escape quits (handy when testing on a desktop).
    Item {
        focus: true
        Keys.onEscapePressed: Qt.quit()
    }

    // Keep the screen on while the frame is showing (Ubuntu Touch).
    // Done this way so the app still runs on a desktop without QtSystemInfo.
    Component.onCompleted: {
        titleScreen.play()
        try {
            Qt.createQmlObject('import QtSystemInfo 5.0; ScreenSaver { screenSaverEnabled: false }',
                               root, "keepAwake")
        } catch (e) {
            console.warn("Glass Slipper Gallery: could not disable the screen saver: " + e)
        }
    }
}
