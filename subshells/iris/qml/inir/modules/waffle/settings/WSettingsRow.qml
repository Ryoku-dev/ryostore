pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import inir.modules.common
import inir.modules.common.widgets
import inir.modules.waffle.looks

Item {
    id: root
    
    property string icon: ""
    property string label: ""
    // Ryoku: the option the row sets; it goes where Ryoku owns that or it does nothing here.
    property var setting: ""
    readonly property RyokuGate ryoku: RyokuGate { setting: root.setting; row: root }
    property string description: ""
    property alias control: controlLoader.sourceComponent
    property bool clickable: false
    property bool showChevron: false
    
    property bool enableSettingsSearch: true
    property var searchKeywords: []
    property int settingsSearchOptionId: -1

    readonly property color rowHover: Looks.settings.tileHover
    readonly property color rowPressed: Looks.settings.tilePressed
    readonly property color rowTile: Looks.settings.tile

    signal clicked()

    activeFocusOnTab: activeFocus || root.clickable
    Accessible.role: root.clickable ? Accessible.Button : Accessible.NoRole
    Accessible.name: root.clickable ? root.label : ""
    Accessible.onPressAction: if (root.clickable) root.clicked()
    Keys.onReturnPressed: if (root.clickable) root.clicked()
    Keys.onEnterPressed: if (root.clickable) root.clicked()
    Keys.onSpacePressed: if (root.clickable) root.clicked()
    property bool landed: false
    property bool pointerMoved: false

    WFocusVisual {
        parent: interactionBounds
        shown: root.activeFocus && root.clickable && !mouseArea.pressed && !rowHoverHandler.hovered
        radius: root._item ? Looks.settings.radiusSmall : Looks.settings.radiusLarge
        margin: 0
    }
    
    Layout.fillWidth: true
    Layout.leftMargin: 0
    Layout.rightMargin: 0
    
    Behavior on opacity {
        enabled: Looks.transition?.opacity !== undefined
        animation: NumberAnimation { duration: Looks.transition.enabled ? Looks.transition.duration.normal : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
    }

    function _findSettingsContext(): var {
        var page = null;
        var sectionTitle = "";
        var p = root.parent;
        while (p) {
            if (!page && p.hasOwnProperty("settingsPageIndex")) {
                page = p;
            }
            if (!sectionTitle && p.hasOwnProperty("title") && typeof p.title === "string") {
                sectionTitle = p.title;
            }
            p = p.parent;
        }
        return { page: page, sectionTitle: sectionTitle };
    }
    
    function focusFromSettingsSearch(): void {
        let opened = null;
        for (let e = root.parent; e; e = e.parent)
            if (e.expander === true && !e.expanded && e.header !== root) {
                e.expanded = true;
                opened = e;
            }
        if (opened) {
            opened.landAfterOpen(root);
            return;
        }
        root.land();
    }

    function land(): void {
        var flick = null;
        var p = root.parent;
        while (p) {
            if (p.hasOwnProperty("contentY") && p.hasOwnProperty("contentHeight")) {
                flick = p;
                break;
            }
            p = p.parent;
        }
        
        if (flick) {
            var y = root.mapToItem(flick.contentItem, 0, 0).y;
            var centerOffset = (flick.height - root.height) / 2;
            var maxY = Math.max(0, flick.contentHeight - flick.height);
            var target = Math.max(0, Math.min(y - centerOffset, maxY));
            
            flick.contentY = target;
        }
        
        highlightAnim.stop();
        highlightOverlay.opacity = 0;
        highlightAnim.start();
    }
    
    Component.onCompleted: root._registerForSearch()

    function _registerForSearch(): void {
        if (!enableSettingsSearch) return;
        if (typeof SettingsSearchRegistry === "undefined") return;
        if (!root.label) return;
        
        var ctx = _findSettingsContext();
        var page = ctx.page;
        var sectionTitle = ctx.sectionTitle;
        
        settingsSearchOptionId = SettingsSearchRegistry.registerOption({
            control: root,
            pageIndex: page?.settingsPageIndex ?? -1,
            pageName: page?.settingsPageName ?? "",
            section: sectionTitle,
            label: root.label,
            description: root.description,
            keywords: root.searchKeywords
        });
    }
    
    Component.onDestruction: {
        if (typeof SettingsSearchRegistry !== "undefined") {
            SettingsSearchRegistry.unregisterControl(root);
        }
    }
    
    property string cardStyle: "card"
    property bool flatBottom: false
    property real endInset: root._item ? Looks.dp(44) : Looks.settings.cardPadding
    property real itemIndent: Looks.dp(58)
    property bool hairline: false
    readonly property string settingsCardRole: "row"
    readonly property bool _item: root.cardStyle === "item"

    implicitHeight: Math.max(root._item ? Looks.settings.cardItemMinHeight
        : root.description ? Lattice.s(69) : Looks.settings.cardMinHeight,
        contentRow.implicitHeight + (root._item && !contentRow.stacked ? Lattice.space5 : Lattice.space7))

    Rectangle {
        id: background
        anchors.fill: parent
        radius: root._item ? 0 : Looks.settings.radiusLarge
        bottomLeftRadius: root.flatBottom ? 0 : radius
        bottomRightRadius: root.flatBottom ? 0 : radius
        color: {
            if (root._item)
                return "transparent"
            if (root.clickable && mouseArea.pressed)
                return Looks.settings.cardPressed
            if (root.clickable && rowHoverHandler.hovered && root.pointerMoved)
                return Looks.settings.cardHover
            return Looks.settings.card
        }
        border.width: root._item ? 0 : 1
        border.color: Looks.settings.cardStroke
        Behavior on color {
            animation: ColorAnimation { duration: Looks.transition.enabled ? 83 : 0; easing.type: Easing.BezierSpline; easing.bezierCurve: Looks.transition.easing.bezierCurve.standard }
        }
        LDivider {
            visible: root._item && root.hairline
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: root.icon !== "" ? Math.max(root.itemIndent, Looks.settings.cardPadding + Looks.settings.cardIconSize + Lattice.space4) : root.itemIndent
        }
        LWash {
            visible: root._item && root.clickable
            anchors.fill: parent
            anchors.margins: Lattice.space2
            tone: mouseArea.pressed ? Lattice.subtlePressed : Lattice.accentQuiet
            opacity: rowHoverHandler.hovered && root.pointerMoved || mouseArea.pressed ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Lattice.quick } }
        }
    }

    Rectangle {
        id: highlightOverlay
        anchors.fill: parent
        anchors.margins: root._item ? Lattice.space2 : 0
        radius: root._item ? Lattice.radiusControl : background.radius
        color: Looks.colors.accent
        opacity: 0
    }

    SequentialAnimation {
        id: highlightAnim
        ScriptAction { script: root.landed = true }
        NumberAnimation { target: highlightOverlay; property: "opacity"; to: 0.18; duration: 200; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 1400 }
        ScriptAction { script: root.landed = false }
        NumberAnimation { target: highlightOverlay; property: "opacity"; to: 0; duration: 400; easing.type: Easing.InCubic }
    }

    Item {
        id: interactionBounds
        anchors.fill: parent
        anchors.leftMargin: root._item ? Looks.dp(4) : 0
        anchors.rightMargin: anchors.leftMargin
        anchors.topMargin: root._item ? Looks.dp(2) : 0
        anchors.bottomMargin: anchors.topMargin
        HoverHandler {
            id: rowHoverHandler
            enabled: root.clickable
            onPointChanged: if (hovered) root.pointerMoved = true
            onHoveredChanged: if (!hovered) root.pointerMoved = false
            cursorShape: Qt.PointingHandCursor
        }
        MouseArea {
            id: mouseArea
            anchors.fill: parent
            enabled: root.clickable
            onClicked: root.clicked()
        }
    }

    GridLayout {
        id: contentRow
        readonly property bool stacked: controlLoader.item !== null
            && controlLoader.implicitWidth + Lattice.s(230) > width
        columns: stacked ? 1 : 2
        opacity: root.enabled ? 1 : 0.58
        anchors {
            left: parent.left
            right: parent.right
            verticalCenter: parent.verticalCenter
            leftMargin: root._item ? (root.icon !== "" ? Looks.settings.cardPadding : root.itemIndent) : Looks.settings.cardPadding
            rightMargin: root.endInset
        }
        columnSpacing: Lattice.space5
        rowSpacing: Lattice.space3

        RowLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: Lattice.space4

            Item {
                visible: root.icon !== ""
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: Looks.settings.cardIconSize
                implicitHeight: Looks.settings.cardIconSize
                FluentIcon {
                    anchors.centerIn: parent
                    icon: root.icon
                    implicitSize: Lattice.s(20)
                    color: root.clickable && rowHoverHandler.hovered && root.pointerMoved ? Lattice.accent : Lattice.textSecondary
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.alignment: Qt.AlignVCenter
                spacing: Lattice.space1

                LText {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: root.label
                    strong: false
                    wrapMode: Text.Wrap
                    elide: Text.ElideNone
                }

                LText {
                    visible: root.description !== ""
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: root.description
                    kind: "caption"
                    color: Lattice.textSecondary
                    wrapMode: Text.Wrap
                    elide: Text.ElideNone
                    lineHeight: 1
                }
            }
        }

        RowLayout {
            visible: controlLoader.item !== null || root.showChevron
            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
            Layout.fillWidth: false
            Layout.maximumWidth: Math.max(0, contentRow.width)
            spacing: Lattice.space3

            Loader {
                id: controlLoader
                Layout.alignment: Qt.AlignVCenter
                Layout.maximumWidth: Math.max(0, contentRow.width - (root.showChevron ? Lattice.s(24) : 0))
            }

            LIcon {
                visible: root.showChevron
                name: "chevron-right"
                size: Lattice.s(14)
                color: rowHoverHandler.hovered && root.pointerMoved ? Lattice.accent : Lattice.textSecondary
                transform: Translate {
                    x: rowHoverHandler.hovered && root.pointerMoved ? Lattice.space1 : 0
                    Behavior on x { NumberAnimation { duration: Lattice.brisk } }
                }
            }
        }
    }
}
