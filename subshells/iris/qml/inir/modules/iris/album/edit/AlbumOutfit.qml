pragma ComponentBehavior: Bound

import QtQuick
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.style
import inir.modules.iris.components

// What a desktop widget wears while the desktop is arranged in iRiS (the family's part `widgetOutfit`, loaded by
// AbstractBackgroundWidget): under the pointer its name hangs under it;
// chosen, it stands off the page with a key on each top corner (off the desktop, its controls); carried, higher still.
Item {
    id: root

    property Item widget: null
    // In the card the outfit fills its widget; the edit window (AlbumDesk) draws one over the card instead, at true
    // size where nothing clips it (`overlay`, placed by its host), and the one in the card keeps only the lifted shadow.
    property bool hostedElsewhere: false
    property bool overlay: false
    // The overlay's room on screen: keys and name stay inside it.
    property rect room: Qt.rect(0, 0, 1920, 1080)
    anchors.fill: root.overlay ? undefined : parent
    // With its keys drawn over the card, what is left in it is what the widget stands on.
    readonly property bool under: root.hostedElsewhere && !root.overlay
    readonly property bool dressed: root.overlay || !root.hostedElsewhere

    readonly property bool selected: root.widget?.editSelected ?? false
    readonly property bool hovered: (root.widget?.editHovered ?? false) && !root.selected
    readonly property bool carried: root.widget?.isDragging ?? false
    readonly property bool locked: root.widget?.locked ?? false
    readonly property bool ink: IrisStyle.nothingAt("widgets")
    // The card shrinks the desktop: the outfit's type and keys keep their true size on screen.
    readonly property var card: DesktopEditStage.cardFor(root.widget?.outputName ?? "", root.widget?.scaledScreenWidth ?? 0,
        root.widget?.scaledScreenHeight ?? 0)
    readonly property real hair: root.overlay ? 1 : 1 / Math.max(0.2, root.card.s)
    readonly property real d: IrisStyle.density
    readonly property real cardRadius: Math.round((root.widget?.widgetCardRadius ?? 18) * (root.widget?.scaleFactor ?? 1)) * (root.overlay ? root.card.s : 1)
    readonly property real gap: 4 * root.hair

    readonly property string name: root.widget?.displayName ?? ""
    readonly property string sizeName: (root.widget?.sizeChoices ?? []).length > 1 ? (root.widget?.sizeLabels?.[root.widget.sizeClass] ?? "") : ""

    // ── Off the page ──
    // Under the hand it stirs, chosen or carried it stands off the page: a shadow says it, never a ring.
    property real lit: root.carried ? 1.4 : root.selected ? 1 : root.hovered ? 0.4 : 0
    Behavior on lit { NumberAnimation { duration: IrisStyle.duration(200); easing.type: Easing.OutCubic } }
    IrisBodyShadow {
        z: -1
        visible: root.under && root.lit > 0.01 && (root.widget?.platedNow ?? false)
        x: 0
        y: Math.round(9 * root.lit) * root.hair
        width: root.width
        height: root.height
        radius: root.cardRadius
        blur: Math.max(1, 34 * Math.min(1, root.lit)) * root.hair
        spread: -4 * root.hair
        color: ColorUtils.applyAlpha(IrisStyle.shadow, Math.min(0.9, IrisStyle.shadow.a * 1.8 * root.lit)) // iris-literal: the lift's own depth
    }
    // Its glass turns to paper as it lifts, so its own shadow never shows through it.
    Rectangle {
        visible: root.under && opacity > 0.01 && (root.widget?.platedNow ?? false)
        opacity: Math.min(1, root.lit)
        anchors.fill: parent
        radius: root.cardRadius
        color: IrisTone.card
    }
    // One drawn on the picture itself, with no plate to lift, gets the mount it stands on.
    Rectangle {
        z: -1
        visible: root.under && opacity > 0.01 && !(root.widget?.platedNow ?? false)
        opacity: Math.min(1, root.lit) * 0.34 // iris-literal: a mount the picture still shows through
        anchors.fill: parent
        anchors.margins: -2 * root.gap
        radius: root.cardRadius + 2 * root.gap
        color: IrisTone.glass
    }

    // ── Room round the widget, for the keys and the name ──
    // In the card: the desktop's safe area in desktop px. Over it: the screen above the shelf, in screen px.
    readonly property real topNow: root.overlay ? (root.parent?.y ?? 0) + root.y : (root.widget?.y ?? 0)
    readonly property real leftNow: root.overlay ? (root.parent?.x ?? 0) + root.x : (root.widget?.x ?? 0)
    readonly property real roomTop: root.overlay ? root.room.y : (root.widget?.placement.safeTop ?? 0)
    readonly property real roomBottom: root.overlay ? root.room.y + root.room.height : (root.widget?.placement.safeBottom ?? 1080)
    readonly property real roomLeft: root.overlay ? root.room.x : 0
    readonly property real roomRight: root.overlay ? root.room.x + root.room.width : (root.widget?.scaledScreenWidth ?? 1920)
    readonly property bool tagBelow: root.topNow + root.height + 2 * root.gap + tag.height * root.hair <= root.roomBottom
    // Slid back inside the room at either side.
    function inside(x: real, w: real): real {
        return Math.max(root.roomLeft + 2 * root.gap, Math.min(root.roomRight - 2 * root.gap - w, x))
    }
    // Its page holds both keys: while it is open they step back, never two sets on screen.
    readonly property bool sheetOpen: root.widget?.quickControlsOpen ?? false

    // ── Its name ──
    Item {
        id: tag
        readonly property real pad: 10 * root.d
        readonly property bool shown: root.dressed && root.hovered && !root.carried
        width: tagRow.implicitWidth + 2 * tag.pad
        height: Math.round(24 * root.d)
        scale: root.hair * (0.92 + 0.08 * tag.show)
        transformOrigin: root.tagBelow ? Item.Top : Item.Bottom
        x: root.inside(root.leftNow + (root.width - tag.width * root.hair) / 2, tag.width * root.hair) - root.leftNow
            + (tag.width * root.hair - tag.width) / 2
        y: root.tagBelow ? root.height + 2 * root.gap : -2 * root.gap - tag.height
        opacity: tag.show
        visible: tag.show > 0.01
        property real show: tag.shown ? 1 : 0
        Behavior on show { NumberAnimation { duration: IrisStyle.duration(160); easing.type: IrisStyle.feedbackEasing } }

        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: IrisTone.glass
        }
        Row {
            id: tagRow
            anchors.centerIn: parent
            spacing: Math.round(6 * root.d)
            MaterialSymbol {
                visible: root.locked
                anchors.verticalCenter: parent.verticalCenter
                text: "lock"
                iconSize: Math.round(12 * root.d)
                color: IrisTone.ink2
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.name
                color: IrisTone.ink
                font.family: root.ink ? IrisStyle.fontLabel : IrisStyle.fontMain
                font.pixelSize: root.ink ? Math.round(10 * root.d) : IrisStyle.typeFootnote
                font.weight: root.ink ? IrisStyle.weight(Font.Medium) : IrisStyle.weight(Font.DemiBold)
                font.capitalization: root.ink ? Font.AllUppercase : Font.MixedCase
                font.letterSpacing: root.ink ? 0.8 * root.d : 0
            }
            StyledText {
                visible: root.sizeName.length > 0 && !root.selected
                anchors.verticalCenter: parent.verticalCenter
                text: root.sizeName
                color: IrisTone.ink2
                font.family: root.ink ? IrisStyle.fontLabel : IrisStyle.fontMain
                font.pixelSize: root.ink ? Math.round(10 * root.d) : IrisStyle.typeFootnote
                font.weight: IrisStyle.weight(Font.Medium)
                font.capitalization: root.ink ? Font.AllUppercase : Font.MixedCase
                font.letterSpacing: root.ink ? 0.8 * root.d : 0
            }
        }
    }

    // ── Its two keys, on its corners ──
    // Off the desktop at one side and its page of controls at the other, as a home screen's widgets wear them; the rest is
    // in the line under the desktop (AlbumLine), where it never covers a neighbour nor moves with the widget.
    IrisSpring {
        id: emerge
        surface: "panels"
        to: root.dressed && root.selected && !root.carried && !root.sheetOpen ? 1 : 0
        intent: "auto"
        minimum: 0
    }
    readonly property real keySide: Math.round(28 * root.d)
    // Where each takes the pointer, in the edit window's pixels (its input mask), from the widget's own place: a mask made
    // from the key itself went stale, for a moved widget moves only its parent.
    readonly property rect takeRect: take.live ? Qt.rect(root.leftNow + take.x, root.topNow + take.y, take.width, take.height) : Qt.rect(0, 0, 0, 0)
    readonly property rect moreRect: more.live ? Qt.rect(root.leftNow + more.x, root.topNow + more.y, more.width, more.height) : Qt.rect(0, 0, 0, 0)

    component CornerKey: Item {
        id: key
        property string glyph: ""
        property bool danger: false
        property bool offered: true
        // The corner it stands on, in the outfit's own pixels.
        property real cornerX: 0
        readonly property real out: Math.max(0, Math.min(1, emerge.value))
        readonly property bool live: key.offered && root.selected && !root.sheetOpen && key.out > 0.5
        signal clicked()
        width: root.keySide
        height: root.keySide
        x: Math.round(root.inside(root.leftNow + key.cornerX - width / 2, width) - root.leftNow)
        y: Math.round(Math.max(root.roomTop + 2 * root.gap, root.topNow - root.gap - height / 2) - root.topNow)
        scale: root.hair * (0.6 + 0.4 * key.out)
        opacity: IrisStyle.contentAt(key.out)
        visible: key.offered && key.out > 0.01
        enabled: key.live
        IrisBodyShadow {
            anchors.fill: face
            anchors.topMargin: Math.round(2 * root.d)
            radius: width / 2
            blur: Math.round(10 * root.d)
            color: IrisTone.shadow
        }
        Rectangle {
            id: face
            anchors.fill: parent
            radius: width / 2
            color: key.danger && area.containsMouse ? IrisStyle.danger : area.containsMouse ? IrisTone.hover : IrisTone.glass
            Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(110); easing.type: IrisStyle.feedbackEasing } }
            MaterialSymbol {
                anchors.centerIn: parent
                text: key.glyph
                iconSize: Math.round(19 * root.d)
                font.weight: Font.Bold
                color: key.danger && area.containsMouse ? IrisStyle.inkOnDanger : IrisTone.ink
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: key.clicked()
        }
        Accessible.role: Accessible.Button
        Accessible.onPressAction: key.clicked()
    }
    CornerKey {
        id: take
        offered: !root.locked
        glyph: "remove"
        danger: true
        cornerX: -root.gap
        Accessible.name: Translation.tr("Put back")
        onClicked: {
            GlobalStates.clearDesktopWidgetSelection()
            root.widget.takeAway()
        }
    }
    CornerKey {
        id: more
        glyph: "more_horiz"
        cornerX: root.width + root.gap
        Accessible.name: Translation.tr("Edit")
        onClicked: root.widget.openQuickControls("widget")
    }
}
