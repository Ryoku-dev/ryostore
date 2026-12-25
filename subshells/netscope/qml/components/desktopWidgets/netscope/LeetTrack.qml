
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import Lithic

Item {
    id: root

    property bool editing: usernameInput.activeFocus
    property string faceId: ""
    property string kind: ""
    property string prefix: ""
    property var screen: null
    property real hostX: 0
    property real hostY: 0
    property real scaleCfg: 1
    property real radiusCfg: -1
    property string sizeCfg: ""
    property string inkColorA: ""
    property bool ryokuStyle: false
    property var optionOverrides: ({})

    readonly property real s: scaleCfg > 0 ? scaleCfg : 1
    readonly property real cardRadius: radiusCfg >= 0 ? radiusCfg : 18
    readonly property bool compact: sizeCfg === "compact"
    readonly property bool showCompact: compact && hasStats

    readonly property color easyColor: "#20B8A5"
    readonly property color mediumColor: "#E8B52D"
    readonly property color hardColor: "#EF5350"

    property bool hasStats: false
    property bool usernameLoaded: false

    implicitWidth: (showCompact ? 120 : 320) * s
    implicitHeight: (showCompact ? 120 : 190) * s

    function loadSavedUsername() {
        if (usernameLoaded)
            return

        const diskUsername = String(usernameFile.text() || "").trim()
        const oldUsername = String(optionOverrides.username || "").trim()
        const savedUsername = diskUsername || oldUsername

        usernameLoaded = true

        if (savedUsername === "")
            return

        usernameInput.text = savedUsername
        api.username = savedUsername

        if (diskUsername === "")
            usernameFile.setText(savedUsername)

        api.fetchStats()
    }

    function submitUsername() {
        const entered = usernameInput.text.trim()

        if (entered === "")
            return

        usernameInput.text = entered
        api.username = entered

        usernameFile.setText(entered)
        api.fetchStats()
    }

    LeetCodeApi {
        id: api

        onStatsUpdated: {
            root.hasStats = true
            ring.requestPaint()
            compactRing.requestPaint()
        }
    }

    FileView {
        id: usernameFile

        path: (Quickshell.env("XDG_STATE_HOME")
               || (Quickshell.env("HOME") + "/.local/state"))
              + "/ryoku/leettrack-username.txt"

        blockLoading: true
        watchChanges: true
        printErrors: false
        atomicWrites: true

        onLoaded: Qt.callLater(root.loadSavedUsername)
        onLoadFailed: root.usernameLoaded = true
    }

    // Main dashboard
    Rectangle {
        id: card

        visible: !root.showCompact

        width: 320
        height: 190
        radius: root.cardRadius
        color: Ryoku.Theme.surfaceContainer
        border.width: 1
        border.color: Ryoku.Theme.outlineVariant

        scale: root.s
        transformOrigin: Item.TopLeft

        // Username setup
        Column {
            anchors.centerIn: parent
            width: 260
            spacing: 9
            visible: !root.hasStats

            Label {
                text: "LEETCODE"
                color: Ryoku.Theme.primary
                typeRole: "title"
            }

            Label {
                text: "Enter your LeetCode username"
                color: Ryoku.Theme.onSurfaceVariant
                typeRole: "label"
            }

            Rectangle {
                width: parent.width
                height: 36
                radius: 9
                color: Ryoku.Theme.surface
                border.width: 1
                border.color: Ryoku.Theme.outlineVariant

                TextInput {
                    id: usernameInput

                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10

                    color: Ryoku.Theme.onSurface
                    verticalAlignment: TextInput.AlignVCenter
                    selectByMouse: true
                    activeFocusOnTab: true

                    Keys.onReturnPressed: root.submitUsername()
                }
            }

            Rectangle {
                width: parent.width
                height: 34
                radius: 9
                color: Ryoku.Theme.primary

                Label {
                    anchors.centerIn: parent
                    text: api.loading ? "Loading..." : "Fetch stats"
                    color: Ryoku.Theme.onPrimary
                    typeRole: "label"
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: !api.loading
                    onClicked: root.submitUsername()
                }
            }

            Label {
                width: parent.width
                text: api.errorMessage
                color: Ryoku.Theme.error
                wrapMode: Text.WordWrap
                visible: api.errorMessage !== ""
            }
        }

        // Statistics dashboard
        Row {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10
            visible: root.hasStats

            // Circular progress area
            Item {
                id: ringArea

                width: 166
                height: 166

                Canvas {
                    id: ring

                    anchors.fill: parent
                    antialiasing: true

                    function drawSegment(ctx, start, end, ratio, color) {
                        const cx = width / 2
                        const cy = height / 2
                        const radius = 69

                        ctx.beginPath()
                        ctx.arc(cx, cy, radius, start, end, false)
                        ctx.strokeStyle = "#454545"
                        ctx.lineWidth = 6
                        ctx.lineCap = "round"
                        ctx.stroke()

                        const progressEnd = start + (end - start)
                                * Math.max(0, Math.min(1, ratio))

                        if (ratio <= 0)
                            return

                        ctx.beginPath()
                        ctx.arc(cx, cy, radius, start,
                                progressEnd, false)
                        ctx.strokeStyle = color
                        ctx.lineWidth = 6
                        ctx.lineCap = "round"
                        ctx.stroke()
                    }

                    onPaint: {
                        const ctx = getContext("2d")
                        ctx.clearRect(0, 0, width, height)

                        // Each segment has a gap at both ends.
                        // This prevents the red and cyan segments touching.
                        const gap = 0.055

                        const easyStart = -Math.PI * 5 / 6 + gap
                        const easyEnd = -Math.PI / 6 - gap

                        const mediumStart = -Math.PI / 6 + gap
                        const mediumEnd = Math.PI / 2 - gap

                        const hardStart = Math.PI / 2 + gap
                        const hardEnd = Math.PI * 7 / 6 - gap

                        drawSegment(
                            ctx,
                            easyStart,
                            easyEnd,
                            api.easySolved / Math.max(1, api.easyTotal),
                            root.easyColor
                        )

                        drawSegment(
                            ctx,
                            mediumStart,
                            mediumEnd,
                            api.mediumSolved / Math.max(1, api.mediumTotal),
                            root.mediumColor
                        )

                        drawSegment(
                            ctx,
                            hardStart,
                            hardEnd,
                            api.hardSolved / Math.max(1, api.hardTotal),
                            root.hardColor
                        )
                    }
                }

                                Column {
                    id: ringText

                    width: parent.width
                    anchors.centerIn: parent
                    spacing: 5

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 3

                        Text {
                            id: solvedNumber

                            text: api.totalSolved.toString()
                            color: Ryoku.Theme.onSurface
                            font.pixelSize: 29
                            font.weight: Font.Bold
                            font.family: "Sans Serif"
                        }

                        Text {
                            text: "/" + api.totalQuestions
                            color: Ryoku.Theme.onSurfaceVariant
                            font.pixelSize: 13
                            font.family: "Sans Serif"
                            anchors.baseline: solvedNumber.baseline
                        }
                    }

                    Label {
                        width: parent.width
                        text: "✓ Solved"
                        color: root.easyColor
                        typeRole: "label"
                        horizontalAlignment: Text.AlignHCenter
                    }
                }

                Label {
                    anchors.top: ringText.bottom
                    anchors.topMargin: 5
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: api.loading
                    text: "Refreshing..."
                    color: Ryoku.Theme.onSurfaceVariant
                    typeRole: "label"
                }
            }

            // Difficulty cards
            Item {
                id: difficultyArea

                width: 120
                height: 166

                Column {
                    id: difficultyColumn

                    width: parent.width
                    spacing: 5

                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: 3

                    Repeater {
                        model: [
                            {
                                name: "Easy",
                                solved: api.easySolved,
                                total: api.easyTotal,
                                accent: root.easyColor
                            },
                            {
                                name: "Med.",
                                solved: api.mediumSolved,
                                total: api.mediumTotal,
                                accent: root.mediumColor
                            },
                            {
                                name: "Hard",
                                solved: api.hardSolved,
                                total: api.hardTotal,
                                accent: root.hardColor
                            }
                        ]

                        delegate: Rectangle {
                            required property var modelData

                            width: difficultyColumn.width
                            height: 46
                            radius: 8
                            color: Ryoku.Theme.surface

                            Column {
                                anchors.centerIn: parent
                                spacing: 2

                                Label {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: modelData.name
                                    color: modelData.accent
                                    typeRole: "label"
                                }

                                Label {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: modelData.solved + "/" + modelData.total
                                    color: Ryoku.Theme.onSurface
                                    typeRole: "body"
                                    numeric: true
                                }
                            }
                        }
                    }
                }
            }
        }

        // Floating refresh button.
        // It no longer occupies space in the difficulty column.
        Rectangle {
            id: refreshButton

            width: 20
            height: 20
            radius: 10

            anchors.right: parent.right
            anchors.top: parent.top
            anchors.rightMargin: 8
            anchors.topMargin: 5

            color: refreshMouse.containsMouse
                   ? Ryoku.Theme.surface
                   : "transparent"

            visible: root.hasStats

            Label {
                anchors.centerIn: parent
                text: api.loading ? "…" : "↻"
                color: Ryoku.Theme.onSurfaceVariant
                typeRole: "label"
            }

            MouseArea {
                id: refreshMouse

                anchors.fill: parent
                hoverEnabled: true
                enabled: !api.loading
                onClicked: api.fetchStats()
            }
        }
        Rectangle {
            id: editUsernameButton

            width: 20
            height: 20
            radius: 10

            anchors.right: refreshButton.left
            anchors.rightMargin: 5
            anchors.top: parent.top
            anchors.topMargin: 5

            color: editMouse.containsMouse
                   ? Ryoku.Theme.surface
                   : "transparent"

            visible: root.hasStats

            Label {
                anchors.centerIn: parent
                text: "✎"
                color: Ryoku.Theme.onSurfaceVariant
                typeRole: "label"
            }

            MouseArea {
                id: editMouse

                anchors.fill: parent
                hoverEnabled: true

                onClicked: {
                    root.hasStats = false

                    Qt.callLater(function() {
                        usernameInput.forceActiveFocus()
                        usernameInput.selectAll()
                    })
                }
            }
        }
    }


    // Compact circular progress layout
    Rectangle {
        id: compactCard

        visible: root.showCompact

        width: 120
        height: 120
        radius: root.cardRadius
        color: Ryoku.Theme.surfaceContainer
        border.width: 1
        border.color: Ryoku.Theme.outlineVariant

        scale: root.s
        transformOrigin: Item.TopLeft

        Canvas {
            id: compactRing

            anchors.fill: parent
            antialiasing: true

            function drawSegment(ctx, start, end, ratio, color) {
                const cx = width / 2
                const cy = height / 2
                const radius = 48

                ctx.beginPath()
                ctx.arc(cx, cy, radius, start, end, false)
                ctx.strokeStyle = "#454545"
                ctx.lineWidth = 5
                ctx.lineCap = "round"
                ctx.stroke()

                if (ratio <= 0)
                    return

                const progressEnd = start + (end - start)
                        * Math.max(0, Math.min(1, ratio))

                ctx.beginPath()
                ctx.arc(cx, cy, radius, start, progressEnd, false)
                ctx.strokeStyle = color
                ctx.lineWidth = 5
                ctx.lineCap = "round"
                ctx.stroke()
            }

            onPaint: {
                const ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)

                const gap = 0.055

                drawSegment(
                    ctx,
                    -Math.PI * 5 / 6 + gap,
                    -Math.PI / 6 - gap,
                    api.easySolved / Math.max(1, api.easyTotal),
                    root.easyColor
                )

                drawSegment(
                    ctx,
                    -Math.PI / 6 + gap,
                    Math.PI / 2 - gap,
                    api.mediumSolved / Math.max(1, api.mediumTotal),
                    root.mediumColor
                )

                drawSegment(
                    ctx,
                    Math.PI / 2 + gap,
                    Math.PI * 7 / 6 - gap,
                    api.hardSolved / Math.max(1, api.hardTotal),
                    root.hardColor
                )
            }
        }

        Column {
            anchors.centerIn: parent
            width: parent.width
            spacing: 3

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 2

                Text {
                    id: compactSolved

                    text: api.totalSolved.toString()
                    color: Ryoku.Theme.onSurface
                    font.pixelSize: 23
                    font.bold: true
                    font.family: "Sans Serif"
                }

                Text {
                    text: "/" + api.totalQuestions
                    color: Ryoku.Theme.onSurfaceVariant
                    font.pixelSize: 10
                    anchors.baseline: compactSolved.baseline
                }
            }

            Label {
                width: parent.width
                text: "✓ Solved"
                color: root.easyColor
                typeRole: "label"
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    Component.onCompleted: {
        compactRing.requestPaint()
    }

}
