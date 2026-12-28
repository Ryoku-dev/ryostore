import QtQuick

Item {
    id: root

    property string kind: "standard"
    property string text: ""
    property string icon: ""
    property bool checkable: false
    property bool checked: false
    property bool filledIcon: root.checked
    property string tip: ""
    property bool showTip: true
    property real iconSize: Lattice.iconSize
    property bool square: root.text.length === 0
    property int alignment: Qt.AlignHCenter
    property color tint: Lattice.accent
    property real radius: Lattice.radiusControl
    /// A row rather than a button: what is under the pointer fades along it instead of boxing it.
    property bool washed: root.kind === "subtle" && !root.lit && root.width > root.height * 4
    readonly property bool hovered: pointer.hovered
    readonly property bool held: pointer.held
    readonly property bool lit: root.kind === "accent" || (root.checkable && root.checked)
    readonly property color ink: !root.enabled ? Lattice.textDisabled
        : root.lit ? Lattice.veil(Lattice.on(root.tint), root.held ? 0.78 : 1)
        : root.held ? Lattice.textSecondary : Lattice.text
    default property alias extra: content.data
    signal clicked()
    signal contextRequested(real x, real y)

    implicitHeight: Lattice.controlHeight
    implicitWidth: root.square ? implicitHeight : Math.max(Lattice.s(80), labelMeasure.advanceWidth + (root.icon.length > 0 ? root.iconSize + Lattice.space3 : 0) + Lattice.space4 * 2)
    activeFocusOnTab: root.enabled
    Accessible.role: root.checkable ? Accessible.CheckBox : Accessible.Button
    Accessible.name: root.text.length > 0 ? root.text : root.tip
    Accessible.checked: root.checked
    Accessible.onPressAction: root.activate()

    function activate(): void {
        if (!root.enabled) return
        root.clicked()
    }

    Keys.onSpacePressed: event => { root.activate(); event.accepted = true }
    Keys.onReturnPressed: event => { root.activate(); event.accepted = true }
    Keys.onEnterPressed: event => { root.activate(); event.accepted = true }
    Keys.onMenuPressed: root.contextRequested(root.width / 2, root.height)

    TextMetrics { id: labelMeasure; text: root.text; font.family: Lattice.font; font.pixelSize: Lattice.body }

    Rectangle {
        id: plate
        anchors.fill: parent
        radius: root.radius
        color: !root.enabled ? (root.kind === "subtle" ? "transparent" : root.lit ? Lattice.track : Lattice.fillDisabled)
            : root.lit ? (root.held ? Qt.darker(root.tint, Lattice.dark ? 1.18 : 0.86) : root.hovered ? Qt.lighter(root.tint, Lattice.dark ? 0.92 : 1.1) : root.tint)
            : root.washed ? "transparent"
            : root.kind === "subtle" ? (root.held ? Lattice.subtlePressed : root.hovered ? Lattice.subtleHover : "transparent")
            : root.held ? Lattice.fillPressed : root.hovered ? Lattice.fillHover : Lattice.fill
        border.width: root.kind === "subtle" && !root.lit ? 0 : 1
        border.color: root.lit ? Lattice.veil(Lattice.on(root.tint), 0.08) : Lattice.strokeControl
        Behavior on color { ColorAnimation { duration: Lattice.quick } }

        LWash {
            anchors.fill: parent
            visible: root.washed && root.enabled
            radius: root.radius
            tone: root.held ? Lattice.subtlePressed : root.hovered ? Lattice.accentQuiet : Lattice.veil(Lattice.accentQuiet, 0)
        }
        LDepth { visible: root.lit && root.enabled; fill: root.tint; radius: plate.radius }
        Rectangle {
            visible: root.enabled && !root.held && (root.kind === "standard" || root.lit)
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: root.radius
            anchors.rightMargin: root.radius
            height: 1
            color: root.lit ? Qt.rgba(0, 0, 0, Lattice.dark ? 0.16 : 0.32) : Lattice.strokeEdge
            opacity: Lattice.dark ? 0.7 : 0.55
        }
    }

    Item {
        id: content
        anchors.fill: parent

        Row {
            id: row
            anchors.verticalCenter: parent.verticalCenter
            x: root.alignment === Qt.AlignLeft ? (root.square ? (parent.width - width) / 2 : Lattice.space4) : Math.round((parent.width - width) / 2)
            spacing: Lattice.space3

            LIcon {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.icon.length > 0
                name: root.icon
                filled: root.filledIcon
                size: root.iconSize
                color: root.ink
            }
            LText {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.text.length > 0
                width: Math.min(implicitWidth, Math.max(0, root.width - Lattice.space4 * 2 - (root.icon.length > 0 ? root.iconSize + row.spacing : 0)))
                text: root.text
                color: root.ink
            }
        }
    }

    LPointer {
        id: pointer
        anchors.fill: parent
        enabled: root.enabled
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => {
            if (event.button === Qt.RightButton) root.contextRequested(event.x, event.y)
            else root.activate()
        }
    }

    LFocusRing { round: root.radius }

    LToolTip {
        text: root.tip
        extraVisibleCondition: root.showTip && root.hovered && !root.held
    }
}
