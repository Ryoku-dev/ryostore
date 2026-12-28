pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Effects
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Services.Notifications
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.iris.components
import inir.modules.iris.style

Loader {
    id: root
    required property string kind
    property bool contentActive: true
    property bool expanded: false
    property bool bare: false
    property date initialCalendarDate: DateTime.clock.date
    signal calendarDateSelected(date value)
    property bool morphing: false
    // The card's corner; a side panel sets it concentric with its own.
    property real plateRadius: IrisStyle.radiusCard
    // The room the section keeps round its content; none where its holder already keeps it.
    property real pad: Math.round(14 * root.d)
    // Notices lie at the section's pad inside that corner (bare, the corner of the body the section fills).
    readonly property real noticeRadius: IrisStyle.concentric(root.plateRadius, root.pad, IrisStyle.radiusRow)
    readonly property real d: IrisStyle.density
    // Album's sections lie on the page: no plate, a line between one and the next.
    readonly property bool flat: IrisDesign.wears("cards")
    signal navigate()
    signal toggleRequested()
    sourceComponent: {
        switch (root.kind) {
        case "media": return mediaComponent
        case "tasks": return tasksComponent
        case "notes": return notesComponent
        case "calendar": return calendarComponent
        case "weather": return weatherComponent
        case "notifications": return notificationsComponent
        case "focus": return focusComponent
        case "mixer": return mixerComponent
        case "system": return systemComponent
        default: return null
        }
    }

    component EmptyLabel: IrisText {
        Layout.fillWidth: true
        color: IrisStyle.muted
        wrapMode: Text.WordWrap
        font.pixelSize: IrisStyle.typeMeta
    }

    component Section: Rectangle {
        id: section
        property string title
        property string detail: ""
        property string glyph: ""
        property color tint: IrisStyle.accent
        property color ink: IrisStyle.text
        property bool expandable: true
        readonly property bool open: !section.expandable || root.expanded || root.bare
        default property alias content: body.data
        property alias summary: summaryColumn.data
        property alias actions: actionRow.data
        readonly property real pad: root.pad
        readonly property real side: root.flat && !root.bare ? 0 : root.pad
        readonly property real gap: Math.round(10 * root.d)
        readonly property real innerHeight: section.open ? body.implicitHeight : summaryColumn.implicitHeight
        property real shownHeight: header.height + section.pad * 2 + (section.innerHeight > 0 ? section.gap + section.innerHeight : 0)
        property bool animate: false
        Component.onCompleted: Qt.callLater(() => section.animate = true)
        Behavior on shownHeight {
            enabled: section.animate
            NumberAnimation { id: morph; duration: IrisStyle.morphDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.morphCurve }
        }
        Binding { target: root; property: "morphing"; value: morph.running }
        implicitHeight: section.shownHeight
        radius: root.bare ? 0 : root.plateRadius
        color: root.bare || root.flat ? "transparent" : IrisStyle.surfaceHigh
        clip: true
        Rectangle { visible: root.flat && !root.bare; width: parent.width; height: 1; color: IrisStyle.hairline }

        MouseArea {
            id: header
            x: section.side
            y: section.pad
            width: section.width - section.side * 2
            height: Math.round(26 * root.d)
            enabled: section.expandable && !root.bare
            cursorShape: section.expandable && !root.bare ? Qt.PointingHandCursor : Qt.ArrowCursor
            Accessible.role: Accessible.Button
            Accessible.name: section.title
            onClicked: root.toggleRequested()
            RowLayout {
                anchors.fill: parent
                spacing: 8 * root.d
                Rectangle {
                    visible: IrisStyle.lineSections
                    implicitWidth: Math.max(3, Math.round(4 * root.d))
                    implicitHeight: Math.round(16 * root.d)
                    color: section.tint
                    antialiasing: false
                }
                Rectangle {
                    visible: section.glyph.length > 0 && !IrisStyle.lineSections && !root.flat
                    implicitWidth: Math.round(24 * root.d)
                    implicitHeight: implicitWidth
                    radius: IrisStyle.iconRadius(width)
                    // A glyph-mark Design (AIRISU) keeps the glyph in its line weight and no tinted plate.
                    color: "transparent"
                    Rectangle {
                        anchors.fill: parent
                        visible: !IrisStyle.plainMarks
                        radius: parent.radius
                        gradient: Gradient {
                            GradientStop { position: 0; color: IrisStyle.tileTop(IrisStyle.iconHue(section.tint)) }
                            GradientStop { position: 1; color: IrisStyle.iconHue(section.tint) }
                        }
                    }
                    MaterialSymbol {
                        anchors.centerIn: parent
                        text: section.glyph
                        fill: IrisStyle.iconFill(IrisStyle.lineMarks ? 0 : 1)
                        glyphWeight: IrisStyle.iconWeight
                        iconSize: Math.round((IrisStyle.plainMarks ? 18 : 15) * root.d)
                        color: !IrisStyle.plainMarks ? IrisStyle.onTint : IrisStyle.iconColour === "mono" ? IrisStyle.secondaryOf(section.ink) : IrisStyle.iconHue(section.tint)
                    }
                }
                IrisText {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: section.title
                    color: section.ink
                    // A mono-caption Design names its parts in wide capitals, the detail in mono.
                    font.family: IrisStyle.monoCaptions || IrisStyle.lineSections ? IrisStyle.fontTitle : IrisStyle.fontMain
                    font.capitalization: IrisStyle.monoCaptions ? Font.AllUppercase : Font.MixedCase
                    font.weight: IrisStyle.weight(IrisStyle.monoCaptions || IrisStyle.lineSections ? Font.ExtraBold : Font.DemiBold)
                    font.pixelSize: IrisStyle.monoCaptions ? IrisStyle.typeLabel : IrisStyle.typeBody
                    elide: Text.ElideRight
                }
                IrisText {
                    visible: text.length > 0
                    text: section.detail
                    color: IrisStyle.secondaryOf(section.ink)
                    font.family: IrisStyle.monoCaptions || IrisStyle.lineSections ? IrisStyle.fontMono : IrisStyle.fontNumbers
                    font.capitalization: IrisStyle.monoCaptions || IrisStyle.lineSections ? Font.AllUppercase : Font.MixedCase
                    font.pixelSize: IrisStyle.monoCaptions ? IrisStyle.typeFootnote : IrisStyle.typeMeta
                }
                RowLayout {
                    id: actionRow
                    spacing: 0
                    visible: section.open
                }
                MaterialSymbol {
                    visible: section.expandable && !root.bare
                    text: "keyboard_arrow_down"
                    iconSize: Math.round(18 * root.d)
                    color: IrisStyle.secondaryOf(section.ink)
                    rotation: section.open ? 180 : 0
                    Behavior on rotation { NumberAnimation { duration: IrisStyle.morphDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.morphCurve } }
                }
            }
        }
        ColumnLayout {
            id: summaryColumn
            x: section.side
            y: header.y + header.height + section.gap
            width: section.width - section.side * 2
            spacing: 6 * root.d
            opacity: section.open ? 0 : 1
            visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(section.open ? 90 : 180); easing.type: IrisStyle.feedbackEasing } }
        }
        ColumnLayout {
            id: body
            x: section.side
            y: header.y + header.height + section.gap
            width: section.width - section.side * 2
            spacing: 10 * root.d
            opacity: section.open ? 1 : 0
            visible: opacity > 0
            enabled: section.open
            Behavior on opacity { NumberAnimation { duration: IrisStyle.duration(section.open ? 200 : 90); easing.type: IrisStyle.feedbackEasing } }
        }
    }

    component NoticeCard: Rectangle {
        id: notice
        required property var notification
        property int hidden: 0
        signal unfold()
        // A Design that draws the notice its own way (IrisDesign part `noticeCard`) reads these; the card keeps the taps.
        readonly property bool skinned: noticeSkin.active
        function dismiss(): void { Notifications.discardNotification(notice.notification.notificationId) }
        function invoke(identifier: string): void { Notifications.attemptInvokeAction(notice.notification.notificationId, identifier); root.navigate() }
        function open(): void { Notifications.open(notice.notification.notificationId); root.navigate() }
        implicitHeight: notice.skinned ? (noticeSkin.item?.implicitHeight ?? 0) : noticeBody.implicitHeight + 20 * root.d
        radius: root.noticeRadius
        color: notice.skinned || root.flat ? "transparent" : IrisStyle.surfaceHighest
        Rectangle { visible: root.flat && !notice.skinned; width: parent.width; height: 1; color: IrisStyle.hairline }
        IrisSkin { id: noticeSkin; part: "noticeCard"; host: notice; z: 1 }

        TapHandler {
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
            onTapped: (eventPoint, button) => button === Qt.MiddleButton ? notice.dismiss() : notice.open()
        }
        HoverHandler { cursorShape: Qt.PointingHandCursor }

        ColumnLayout {
            id: noticeBody
            visible: !notice.skinned
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10 * root.d
            anchors.leftMargin: root.flat ? 0 : 10 * root.d
            anchors.rightMargin: root.flat ? 0 : 10 * root.d
            spacing: 3 * root.d
            RowLayout {
                Layout.fillWidth: true
                spacing: 8 * root.d
                IrisNotificationIcon {
                    size: Math.round(22 * root.d)
                    showImage: false
                    appName: String(notice.notification?.appName ?? "")
                    appIcon: String(notice.notification?.appIcon ?? "")
                    summary: String(notice.notification?.summary ?? "")
                    critical: notice.notification?.urgency === NotificationUrgency.Critical
                }
                IrisText { Layout.fillWidth: true; text: String(notice.notification?.appName ?? ""); role: IrisText.Meta; elide: Text.ElideRight }
                Rectangle {
                    visible: notice.hidden > 0
                    implicitHeight: Math.round(20 * root.d)
                    implicitWidth: Math.max(implicitHeight, moreLabel.implicitWidth + Math.round(12 * root.d))
                    radius: IrisStyle.capsule(height)
                    color: moreHover.hovered || moreTap.pressed ? IrisStyle.fillActive : IrisStyle.fillHover
                    Accessible.role: Accessible.Button
                    Accessible.name: Translation.tr("Show all")
                    Behavior on color { enabled: !Recolour.moving; ColorAnimation { duration: IrisStyle.duration(120); easing.type: IrisStyle.feedbackEasing } }
                    HoverHandler { id: moreHover; cursorShape: Qt.PointingHandCursor }
                    TapHandler { id: moreTap; gesturePolicy: TapHandler.WithinBounds; onTapped: notice.unfold() }
                    IrisText {
                        id: moreLabel
                        anchors.centerIn: parent
                        text: "+" + notice.hidden
                        font.family: IrisStyle.fontNumbers
                        font.pixelSize: IrisStyle.typeMeta
                        font.weight: IrisStyle.weight(Font.DemiBold)
                    }
                }
                IrisIconButton {
                    materialIcon: "close"
                    iconSize: Math.round(15 * root.d)
                    Accessible.name: Translation.tr("Dismiss notification")
                    onClicked: notice.dismiss()
                }
            }
            IrisText { Layout.fillWidth: true; text: String(notice.notification?.summary ?? ""); textFormat: Text.PlainText; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; font.weight: IrisStyle.weight(Font.DemiBold) }
            IrisText { Layout.fillWidth: true; visible: text.length > 0; text: String(notice.notification?.body ?? ""); textFormat: Text.PlainText; wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight; role: IrisText.Meta }
            Flow {
                Layout.fillWidth: true
                readonly property var actions: (notice.notification?.actions ?? []).filter(action => action.identifier !== "default")
                visible: actions.length > 0
                spacing: 4 * root.d
                Repeater {
                    model: parent.actions
                    IrisButton {
                        required property var modelData
                        text: modelData.text
                        implicitHeight: 30 * root.d
                        onClicked: notice.invoke(modelData.identifier)
                    }
                }
            }
        }
    }

    component NoticeStack: ColumnLayout {
        id: stack
        required property string appName
        property bool unfolded: false
        signal toggle()
        readonly property var items: (Notifications.groupsByAppName[stack.appName]?.notifications ?? []).slice().reverse()
        readonly property int count: stack.items.length
        readonly property bool folded: stack.count > 1 && !stack.unfolded
        spacing: 6 * root.d

        RowLayout {
            visible: stack.count > 1 && stack.unfolded
            Layout.fillWidth: true
            Layout.leftMargin: 4 * root.d
            spacing: 4 * root.d
            IrisText { Layout.fillWidth: true; text: stack.appName; font.weight: IrisStyle.weight(Font.DemiBold); font.pixelSize: IrisStyle.typeLabel; elide: Text.ElideRight }
            IrisButton {
                text: Translation.tr("Show less")
                quiet: true
                implicitHeight: 26 * root.d
                onClicked: stack.toggle()
            }
            IrisIconButton {
                materialIcon: "clear_all"
                iconSize: Math.round(16 * root.d)
                Accessible.name: Translation.tr("Clear %1").arg(stack.appName)
                onClicked: Notifications.discardNotificationsForApp(stack.appName)
            }
        }

        Repeater {
            model: stack.folded ? stack.items.slice(0, 1) : stack.items
            NoticeCard {
                required property var modelData
                Layout.fillWidth: true
                notification: modelData
                hidden: stack.folded ? stack.count - 1 : 0
                onUnfold: stack.toggle()
            }
        }

        // Only what shows below the card is drawn: under a translucent material a plate tucked behind
        // the card reads through it and the stack looks mixed into the card.
        Item {
            visible: stack.folded && !root.flat
            clip: true
            Layout.fillWidth: true
            Layout.topMargin: -stack.spacing
            implicitHeight: Math.round((stack.count > 2 ? 12 : 6) * root.d)
            Rectangle {
                visible: stack.count > 2
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                width: parent.width - Math.round(28 * root.d)
                height: IrisStyle.radiusRow * 2
                radius: IrisStyle.radiusRow
                color: ColorUtils.mix(IrisStyle.surfaceHighest, IrisStyle.surfaceHigh, 0.7)
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: stack.count > 2 ? Math.round(6 * root.d) : 0
                width: parent.width - Math.round(14 * root.d)
                height: IrisStyle.radiusRow * 2
                radius: IrisStyle.radiusRow
                color: ColorUtils.mix(IrisStyle.surfaceHighest, IrisStyle.surfaceHigh, 0.4)
            }
            TapHandler { onTapped: stack.toggle() }
            HoverHandler { cursorShape: Qt.PointingHandCursor }
        }
    }

    // A level as Album writes it: a thin line filling under its figure.
    component LevelLine: Rectangle {
        id: levelLine
        property real level: 0
        property color ink: IrisStyle.text
        implicitHeight: Math.round(2 * root.d)
        radius: height / 2
        color: IrisStyle.hairline
        Rectangle {
            width: Math.round(parent.width * Math.max(0, Math.min(1, levelLine.level)))
            height: parent.height
            radius: height / 2
            color: levelLine.ink
            Behavior on width { enabled: root.contentActive; NumberAnimation { duration: IrisStyle.morphDuration; easing.type: Easing.OutCubic } }
        }
    }

    component GaugeRing: Shape {
        id: gaugeRing
        property real progress: 0
        property color tint: IrisStyle.accent
        property real stroke: Math.round(5 * root.d)
        property real start: -90
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: IrisStyle.tintFill(gaugeRing.tint)
            strokeWidth: gaugeRing.stroke
            fillColor: "transparent"
            PathAngleArc { centerX: gaugeRing.width / 2; centerY: gaugeRing.height / 2; radiusX: gaugeRing.width / 2 - gaugeRing.stroke / 2; radiusY: gaugeRing.width / 2 - gaugeRing.stroke / 2; startAngle: 0; sweepAngle: 360 }
        }
        ShapePath {
            strokeColor: gaugeRing.tint
            strokeWidth: gaugeRing.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            PathAngleArc { centerX: gaugeRing.width / 2; centerY: gaugeRing.height / 2; radiusX: gaugeRing.width / 2 - gaugeRing.stroke / 2; radiusY: gaugeRing.width / 2 - gaugeRing.stroke / 2; startAngle: gaugeRing.start; sweepAngle: 360 * Math.max(0, Math.min(1, gaugeRing.progress)) }
        }
    }

    Component {
        id: mediaComponent
        Item {
            id: mediaHost
            property bool animate: false
            Component.onCompleted: Qt.callLater(() => mediaHost.animate = true)
            implicitHeight: mediaCard.implicitHeight + (root.flat ? Math.round(16 * root.d) : 0)
            Behavior on implicitHeight {
                enabled: mediaHost.animate
                NumberAnimation { id: mediaMorph; duration: IrisStyle.morphDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: IrisStyle.morphCurve }
            }
            Binding { target: root; property: "morphing"; value: mediaMorph.running }
            clip: true
            IrisMediaCard {
                id: mediaCard
                width: parent.width
                plateRadius: root.plateRadius
                active: root.contentActive
                showBackground: !root.flat
                contentPadding: root.flat ? 0 : Math.round(14 * root.d)
                bleed: root.flat ? 0 : contentPadding
                compact: !root.expanded
            }
            MouseArea {
                visible: !root.expanded
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: parent.width * 0.55
                cursorShape: Qt.PointingHandCursor
                Accessible.role: Accessible.Button
                Accessible.name: Translation.tr("Full player")
                onClicked: root.toggleRequested()
            }
            IrisIconButton {
                id: compactToggle
                visible: root.expanded
                anchors.top: parent.top
                anchors.right: parent.right
                // The glyph sits on the card's own 14·d padding, level with the artwork's top edge, not in a tighter
                // corner of its own.
                anchors.margins: Math.round(mediaCard.contentPadding - (compactToggle.height - compactToggle.iconSize) / 2)
                materialIcon: "unfold_less"
                iconSize: Math.round(16 * root.d)
                Accessible.name: root.expanded ? Translation.tr("Compact player") : Translation.tr("Full player")
                onClicked: root.toggleRequested()
            }
        }
    }

    Component {
        id: tasksComponent
        Section {
            id: tasks
            property bool showCompleted: false
            readonly property var pending: Todo.list.map((task, index) => ({ task: task, index: index })).filter(entry => !entry.task.done)
            readonly property var entries: Todo.list.map((task, index) => ({ task: task, index: index }))
                .filter(entry => tasks.showCompleted || !entry.task.done)
            title: Translation.tr("Tasks")
            glyph: "checklist"
            tint: IrisStyle.identity.orange
            detail: tasks.pending.length > 0 ? String(tasks.pending.length) : ""
            actions: IrisIconButton {
                materialIcon: "done_all"
                selected: tasks.showCompleted
                Accessible.name: Translation.tr("Show completed tasks")
                onClicked: tasks.showCompleted = !tasks.showCompleted
            }
            summary: [
                EmptyLabel { visible: tasks.pending.length === 0; text: Translation.tr("A clear list.") },
                Repeater {
                    model: tasks.pending.slice(0, 2)
                    RowLayout {
                        id: pendingRow
                        required property var modelData
                        Layout.fillWidth: true
                        spacing: 8 * root.d
                        Rectangle {
                            implicitWidth: Math.round(12 * root.d)
                            implicitHeight: implicitWidth
                            radius: IrisStyle.capsule(width)
                            color: "transparent"
                            border.width: Math.max(1, Math.round(1.5 * root.d))
                            border.color: IrisStyle.iconHue(IrisStyle.identity.orange)
                        }
                        IrisText { Layout.fillWidth: true; text: pendingRow.modelData.task.content; textFormat: Text.PlainText; elide: Text.ElideRight; font.pixelSize: IrisStyle.typeLabel }
                    }
                }
            ]
            RowLayout {
                Layout.fillWidth: true
                IrisField {
                    id: taskInput
                    Layout.fillWidth: true
                    implicitHeight: 38 * root.d
                    topPadding: 8 * root.d
                    bottomPadding: 8 * root.d
                    verticalAlignment: TextInput.AlignVCenter
                    placeholderText: Translation.tr("Add a task…")
                    font.pixelSize: IrisStyle.typeLabel
                    onAccepted: { if (text.trim()) { Todo.addTask(text.trim()); clear() } }
                }
                IrisIconButton {
                    materialIcon: "add"
                    enabled: taskInput.text.trim().length > 0
                    Accessible.name: Translation.tr("Add task")
                    onClicked: { Todo.addTask(taskInput.text.trim()); taskInput.clear(); taskInput.forceActiveFocus() }
                }
            }
            EmptyLabel { visible: tasks.entries.length === 0; text: Translation.tr("A clear list. Room for what matters next.") }
            Repeater {
                model: tasks.entries
                RowLayout {
                    id: taskRow
                    required property var modelData
                    Layout.fillWidth: true
                    spacing: 8 * root.d
                    IrisIconButton {
                        Layout.leftMargin: root.flat ? -Math.round((width - iconSize) / 2) : 0
                        materialIcon: taskRow.modelData.task.done ? "check_circle" : "radio_button_unchecked"
                        selected: taskRow.modelData.task.done
                        Accessible.name: taskRow.modelData.task.content
                        onClicked: {
                            if (taskRow.modelData.task.done) Todo.markUnfinished(taskRow.modelData.index)
                            else Todo.markDone(taskRow.modelData.index)
                        }
                    }
                    IrisText {
                        Layout.fillWidth: true
                        text: taskRow.modelData.task.content
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        font.pixelSize: IrisStyle.typeLabel
                        font.strikeout: taskRow.modelData.task.done
                        color: taskRow.modelData.task.done ? IrisStyle.muted : IrisStyle.text
                    }
                }
            }
        }
    }

    Component {
        id: notesComponent
        Section {
            id: notes
            property bool loadingTab: false
            function loadTab(): void {
                notes.loadingTab = true
                noteEditor.text = Notepad.text
                noteTitle.text = Notepad.tabs[Notepad.currentTab]?.title ?? ""
                notes.loadingTab = false
            }
            Component.onCompleted: notes.loadTab()
            Connections {
                target: Notepad
                function onCurrentTabChanged(): void { notes.loadTab() }
                function onTabsChanged(): void { if (noteEditor.text !== Notepad.text) notes.loadTab() }
            }
            readonly property real inset: root.flat ? 0 : 12 * root.d
            title: Translation.tr("Notes")
            glyph: "sticky_note_2"
            tint: IrisStyle.identity.yellow
            detail: Notepad.tabs.length > 1 ? String(Notepad.tabs.length) : ""
            actions: IrisIconButton {
                materialIcon: "add"
                Accessible.name: Translation.tr("New note")
                onClicked: { Notepad.addTab(""); noteEditor.forceActiveFocus() }
            }
            summary: [
                IrisText {
                    Layout.fillWidth: true
                    text: Notepad.tabs[Notepad.currentTab]?.title || Translation.tr("Untitled")
                    font.weight: IrisStyle.weight(Font.DemiBold)
                    font.pixelSize: IrisStyle.typeLabel
                    elide: Text.ElideRight
                },
                IrisText {
                    Layout.fillWidth: true
                    text: String(Notepad.text ?? "").trim() || Translation.tr("Write something to keep…")
                    textFormat: Text.PlainText
                    color: IrisStyle.muted
                    maximumLineCount: 2
                    wrapMode: Text.WordWrap
                    elide: Text.ElideRight
                    font.pixelSize: IrisStyle.typeMeta
                }
            ]
            Flickable {
                IrisScrollFeel {}
                Layout.fillWidth: true
                visible: Notepad.tabs.length > 1
                implicitHeight: tabs.implicitHeight
                contentWidth: tabs.implicitWidth
                clip: true
                Row {
                    id: tabs
                    spacing: 4 * root.d
                    Repeater {
                        model: Notepad.tabs
                        IrisButton {
                            required property var modelData
                            required property int index
                            text: modelData.title
                            selected: index === Notepad.currentTab
                            implicitHeight: 30 * root.d
                            onClicked: Notepad.switchTab(index)
                        }
                    }
                }
            }
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: noteSheet.implicitHeight
                radius: IrisStyle.radiusRow
                color: root.flat ? "transparent" : IrisStyle.field
                border.width: !root.flat && (noteTitle.activeFocus || noteEditor.activeFocus) ? 1 : 0
                border.color: IrisStyle.hairlineStrong
                ColumnLayout {
                    id: noteSheet
                    anchors.left: parent.left
                    anchors.right: parent.right
                    spacing: 0
                    TextInput {
                        cursorDelegate: TextCursor { accent: IrisStyle.accent }
                        id: noteTitle
                        Layout.fillWidth: true
                        Layout.topMargin: (root.flat ? 2 : 11) * root.d
                        Layout.leftMargin: notes.inset
                        Layout.rightMargin: notes.inset
                        Layout.bottomMargin: 8 * root.d
                        color: IrisStyle.text
                        selectionColor: IrisStyle.accentContainer
                        selectedTextColor: IrisStyle.inkOnAccentContainer
                        font.family: IrisStyle.fontMain
                        font.pixelSize: IrisStyle.typeBody
                        font.weight: IrisStyle.weight(Font.DemiBold)
                        clip: true
                        Accessible.name: Translation.tr("Note title")
                        onEditingFinished: if (text.trim()) Notepad.setTabTitle(Notepad.currentTab, text.trim())
                        IrisText {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: noteTitle.text.length === 0 && !noteTitle.inputMethodComposing
                            text: Translation.tr("Title")
                            color: IrisStyle.muted
                            font: noteTitle.font
                        }
                    }
                    IrisHairline {
                        Layout.fillWidth: true
                        Layout.leftMargin: notes.inset
                        tone: root.flat && (noteTitle.activeFocus || noteEditor.activeFocus) ? IrisStyle.text : IrisStyle.hairline
                    }
                    ScrollView {
                        id: noteScroll
                        Layout.fillWidth: true
                        // The sheet grows with the note up to a comfortable height; past it the lines scroll and fade at
                        // the edges, all but the one the caret is on: the line being written stays whole.
                        implicitHeight: Math.round(Math.max(110 * root.d, Math.min(240 * root.d, noteEditor.implicitHeight)))
                        layer.enabled: noteEdge.active
                        layer.effect: MultiEffect { maskEnabled: true; maskSource: noteEdge.mask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
                        IrisScrollEdge {
                            id: noteEdge
                            parent: noteScroll
                            flick: noteScroll.contentItem
                            anchors.fill: parent
                            readonly property real soft: Math.round(26 * root.d)
                            readonly property real caret: noteEditor.cursorRectangle.y - (noteScroll.contentItem?.contentY ?? 0)
                            reach: noteEditor.activeFocus && noteEdge.caret + noteEditor.cursorRectangle.height > noteScroll.height - noteEdge.soft ? 1 : noteEdge.soft
                            headReach: noteEditor.activeFocus && noteEdge.caret < noteEdge.soft ? 1 : noteEdge.soft
                            blurs: false
                        }
                        // The note wraps to the view, never widens it: its width read the view's (a loop at large sizes).
                        contentWidth: availableWidth
                        TextArea {
                            cursorDelegate: TextCursor { accent: IrisStyle.accent }
                            id: noteEditor
                            QQC.ContextMenu.menu: null
                            QQC.ContextMenu.onRequested: position => TextEditMenu.open(noteEditor, position)
                            placeholderText: Translation.tr("Write something to keep…")
                            placeholderTextColor: IrisStyle.muted
                            color: IrisStyle.text
                            selectionColor: IrisStyle.accentContainer
                            selectedTextColor: IrisStyle.inkOnAccentContainer
                            font.family: IrisStyle.fontMain
                            font.pixelSize: IrisStyle.typeLabel
                            wrapMode: TextEdit.Wrap
                            textFormat: TextEdit.PlainText
                            leftPadding: notes.inset
                            rightPadding: notes.inset
                            topPadding: 9 * root.d
                            bottomPadding: 10 * root.d
                            background: null
                            onTextChanged: if (!notes.loadingTab && activeFocus && text !== Notepad.text) Notepad.setTextValue(text)
                        }
                    }
                }
            }
        }
    }

    Component {
        id: calendarComponent
        Section {
            id: calendar
            property date selectedDate: root.initialCalendarDate
            function selectDate(value): void {
                calendar.selectedDate = value
                root.calendarDateSelected(value)
            }
            property bool composing: false
            readonly property date month: new Date(selectedDate.getFullYear(), selectedDate.getMonth(), 1)
            readonly property int weekStart: IrisStyle.weekStart
            function eventsOn(date): var {
                Events.list; CalendarSync.events
                return Events.getAllEventsForDate(date)
                    .concat(CalendarSync.enabled ? CalendarSync.getEventsForDate(date) : [])
                    .sort((a, b) => new Date(a.dateTime ?? a.startDate) - new Date(b.dateTime ?? b.startDate))
            }
            function timeOf(entry): string {
                return entry.allDay ? Translation.tr("All day") : Qt.formatTime(new Date(entry.dateTime ?? entry.startDate), "hh:mm")
            }
            readonly property var entries: calendar.eventsOn(calendar.selectedDate)
            readonly property var todayEntries: calendar.eventsOn(DateTime.clock.date)
            function moveMonth(delta: int): void {
                calendar.selectDate(new Date(calendar.month.getFullYear(), calendar.month.getMonth() + delta, 1))
            }
            onOpenChanged: if (!open) calendar.composing = false

            title: Translation.locale.toString(calendar.open ? calendar.month : DateTime.clock.date, "MMMM yyyy")
            glyph: IrisDesign.album ? "" : "calendar_month"
            tint: IrisStyle.identity.red
            detail: !calendar.open && calendar.todayEntries.length > 0 ? String(calendar.todayEntries.length) : ""
            actions: [
                IrisIconButton { materialIcon: "chevron_left"; Accessible.name: Translation.tr("Previous month"); onClicked: calendar.moveMonth(-1) },
                IrisIconButton { materialIcon: "today"; Accessible.name: Translation.tr("Today"); onClicked: calendar.selectDate(DateTime.clock.date) },
                IrisIconButton { materialIcon: "chevron_right"; Accessible.name: Translation.tr("Next month"); onClicked: calendar.moveMonth(1) }
            ]

            summary: [
                Row {
                    id: weekStrip
                    Layout.fillWidth: true
                    readonly property date start: {
                        const today = DateTime.clock.date
                        const shift = (today.getDay() - calendar.weekStart + 7) % 7
                        return new Date(today.getFullYear(), today.getMonth(), today.getDate() - shift)
                    }
                    Repeater {
                        model: 7
                        Column {
                            id: stripDay
                            required property int index
                            readonly property date date: new Date(weekStrip.start.getFullYear(), weekStrip.start.getMonth(), weekStrip.start.getDate() + stripDay.index)
                            readonly property bool today: stripDay.date.toDateString() === DateTime.clock.date.toDateString()
                            width: weekStrip.width / 7
                            spacing: 3 * root.d
                            IrisText {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Translation.locale.dayName(stripDay.date.getDay(), Locale.ShortFormat).slice(0, 2)
                                color: !stripDay.today ? IrisStyle.muted : root.flat ? IrisStyle.text : IrisStyle.iconHue(IrisStyle.identity.red)
                                font.pixelSize: IrisStyle.typeFootnote
                                font.weight: stripDay.today ? IrisStyle.weight(Font.DemiBold) : IrisStyle.weight(Font.Normal)
                            }
                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: Math.round(28 * root.d)
                                height: width
                                radius: IrisStyle.capsule(width)
                                color: !stripDay.today ? "transparent" : root.flat ? IrisTone.spark : IrisStyle.iconHue(IrisStyle.identity.red)
                                IrisText {
                                    anchors.centerIn: parent
                                    text: String(stripDay.date.getDate())
                                    color: !stripDay.today ? IrisStyle.text : root.flat ? IrisTone.solidInk : IrisStyle.onTint
                                    font.family: IrisStyle.fontNumbers
                                    font.pixelSize: IrisStyle.typeLabel
                                    font.weight: stripDay.today ? IrisStyle.weight(Font.Bold) : IrisStyle.weight(Font.Medium)
                                }
                            }
                            Rectangle {
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: Math.round(4 * root.d)
                                height: width
                                radius: IrisStyle.capsule(width)
                                color: calendar.eventsOn(stripDay.date).length > 0 ? IrisStyle.secondaryAccent : "transparent"
                            }
                        }
                    }
                },
                IrisText {
                    Layout.fillWidth: true
                    text: calendar.todayEntries.length === 0 ? Translation.tr("Nothing scheduled today")
                        : calendar.timeOf(calendar.todayEntries[0]) + "  ·  " + (calendar.todayEntries[0].title || calendar.todayEntries[0].summary || "")
                    textFormat: Text.PlainText
                    CalendarEventTip { entry: calendar.todayEntries[0] ?? null }
                    color: calendar.todayEntries.length === 0 ? IrisStyle.muted : IrisStyle.subtext
                    font.pixelSize: IrisStyle.typeMeta
                    elide: Text.ElideRight
                }
            ]

            IrisMonthGrid {
                Layout.fillWidth: true
                selectedDate: calendar.selectedDate
                onDateSelected: value => calendar.selectDate(value)
            }

            Rectangle { Layout.fillWidth: true; implicitHeight: 1; color: IrisStyle.hairline }

            RowLayout {
                Layout.fillWidth: true
                IrisText {
                    Layout.fillWidth: true
                    text: Translation.locale.toString(calendar.selectedDate, "dddd d MMMM")
                    font.weight: IrisStyle.weight(Font.DemiBold)
                    font.pixelSize: IrisStyle.typeLabel
                    elide: Text.ElideRight
                }
                IrisText {
                    visible: CalendarSync.fetching || (CalendarSync.enabled && CalendarSync.sources.length > 0 && !Network.online)
                    text: CalendarSync.fetching ? Translation.tr("Syncing…") : Translation.tr("Offline")
                    role: IrisText.Meta
                }
                IrisButton {
                    id: newEvent
                    visible: !calendar.composing
                    // A bare word ends where the row does, not a pad before it.
                    Layout.rightMargin: newEvent.bare ? -Math.round(6 * root.d) : 0
                    text: Translation.tr("New event")
                    implicitHeight: Math.round(28 * root.d)
                    buttonRadius: IrisStyle.capsule(height)
                    buttonRadiusPressed: IrisStyle.capsule(height)
                    onClicked: { calendar.composing = true; eventTitle.forceActiveFocus() }
                }
            }
            EmptyLabel { visible: calendar.entries.length === 0 && !calendar.composing; text: Translation.tr("Nothing scheduled for this day.") }
            // A departures board: the next thing today on a band in the accent with how long until it, then each
            // entry with its colour, its name and, today, how far off it is.
            Rectangle {
                id: nextBand
                readonly property var next: calendar.todayEntries.find(entry => !entry.allDay
                    && new Date(entry.dateTime ?? entry.startDate) >= DateTime.clock.date) ?? null
                readonly property int minutes: nextBand.next
                    ? Math.max(0, Math.round((new Date(nextBand.next.dateTime ?? nextBand.next.startDate) - DateTime.clock.date) / 60000)) : 0
                // Album says it in the list itself.
                visible: !root.flat && nextBand.next !== null && calendar.selectedDate.toDateString() === DateTime.clock.date.toDateString()
                Layout.fillWidth: true
                implicitHeight: Math.round(44 * root.d)
                radius: height / 2
                color: IrisStyle.accent
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16 * root.d
                    anchors.rightMargin: 16 * root.d
                    spacing: 10 * root.d
                    MaterialSymbol { text: "schedule"; fill: 1; iconSize: Math.round(18 * root.d); color: IrisStyle.onTintFor(IrisStyle.accent) }
                    IrisText {
                        Layout.fillWidth: true
                        text: nextBand.next?.title || nextBand.next?.summary || ""
                        textFormat: Text.PlainText
                        CalendarEventTip { entry: nextBand.next ?? null }
                        color: IrisStyle.onTintFor(IrisStyle.accent)
                        font.pixelSize: IrisStyle.typeBody
                        font.weight: IrisStyle.weight(Font.DemiBold)
                        elide: Text.ElideRight
                    }
                    IrisText {
                        text: nextBand.minutes < 60 ? Translation.tr("%1m").arg(nextBand.minutes)
                            : Translation.tr("%1h").arg(Math.floor(nextBand.minutes / 60)) + " " + Translation.tr("%1m").arg(nextBand.minutes % 60)
                        color: IrisStyle.onTintFor(IrisStyle.accent)
                        font.family: IrisStyle.fontNumbers
                        font.pixelSize: IrisStyle.typeBody
                        font.weight: IrisStyle.weight(Font.Bold)
                        font.features: ({ "tnum": 1 })
                    }
                }
            }
            Repeater {
                model: calendar.entries
                MouseArea {
                    id: entryRow
                    required property var modelData
                    readonly property bool local: entryRow.modelData.dateTime !== undefined && entryRow.modelData.id !== undefined
                    readonly property date at: new Date(entryRow.modelData.dateTime ?? entryRow.modelData.startDate)
                    readonly property int minutes: Math.round((entryRow.at - DateTime.clock.date) / 60000)
                    readonly property bool soon: !entryRow.modelData.allDay && entryRow.minutes >= 0 && entryRow.minutes < 600
                        && entryRow.at.toDateString() === DateTime.clock.date.toDateString()
                    readonly property color ink: entryRow.modelData.color || IrisStyle.secondaryAccent
                    Layout.fillWidth: true
                    implicitHeight: entryLine.implicitHeight + 8 * root.d
                    hoverEnabled: true
                    opacity: !entryRow.modelData.allDay && entryRow.minutes < 0 ? 0.55 : 1
                    RowLayout {
                        id: entryLine
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        spacing: 10 * root.d
                        Rectangle {
                            implicitWidth: Math.round((root.flat ? 3 : 26) * root.d)
                            implicitHeight: Math.round(26 * root.d)
                            radius: width / 2
                            color: root.flat ? entryRow.modelData.color || IrisTone.ink : IrisStyle.tintFill(entryRow.ink)
                            MaterialSymbol { visible: !root.flat; anchors.centerIn: parent; text: entryRow.modelData.allDay ? "event" : "schedule"; fill: 1; iconSize: Math.round(15 * root.d); color: entryRow.ink }
                        }
                        IrisText {
                            Layout.fillWidth: true
                            text: entryRow.modelData.title || entryRow.modelData.summary || ""
                            textFormat: Text.PlainText
                            CalendarEventTip { entry: entryRow.modelData ?? null }
                            elide: Text.ElideRight
                            font.pixelSize: IrisStyle.typeBody
                            font.weight: IrisStyle.weight(Font.Medium)
                        }
                        IrisText {
                            text: entryRow.soon ? (entryRow.minutes < 60 ? Translation.tr("%1m").arg(entryRow.minutes)
                                : Translation.tr("%1h").arg(Math.floor(entryRow.minutes / 60))
                                    + (root.flat && entryRow.minutes % 60 > 0 ? " " + Translation.tr("%1m").arg(entryRow.minutes % 60) : "")) : calendar.timeOf(entryRow.modelData)
                            color: entryRow.soon ? IrisStyle.text : IrisStyle.subtext
                            font.family: IrisStyle.fontNumbers
                            font.pixelSize: IrisStyle.typeBody
                            font.weight: IrisStyle.weight(Font.DemiBold)
                            font.features: ({ "tnum": 1 })
                        }
                        IrisIconButton {
                            visible: entryRow.local && entryRow.containsMouse
                            materialIcon: "close"
                            iconSize: Math.round(15 * root.d)
                            Accessible.name: Translation.tr("Remove event")
                            onClicked: Events.removeEvent(entryRow.modelData.id)
                        }
                    }
                }
            }

            ColumnLayout {
                id: eventSheet
                Layout.fillWidth: true
                visible: calendar.composing
                spacing: 12 * root.d
                readonly property var reminders: [
                    { label: Translation.tr("No alert"), minutes: 0 },
                    { label: "5 min", minutes: 5 },
                    { label: "15 min", minutes: 15 },
                    { label: "1 h", minutes: 60 }
                ]
                property int reminder: 15
                Connections {
                    target: calendar
                    function onComposingChanged(): void {
                        if (!calendar.composing) return
                        eventTitle.clear()
                        timePicker.hour = (DateTime.clock.date.getHours() + 1) % 24
                        timePicker.minuteIndex = 0
                        eventSheet.reminder = 15
                    }
                }
                function add(): void {
                    const title = eventTitle.text.trim()
                    if (!title) return
                    const dayDate = calendar.selectedDate
                    const when = new Date(dayDate.getFullYear(), dayDate.getMonth(), dayDate.getDate(), timePicker.hour, timePicker.minuteIndex * 5)
                    Events.addEvent(title, "", when.toISOString(), "general", "normal", eventSheet.reminder, "none")
                    calendar.composing = false
                }

                IrisField {
                    id: eventTitle
                    Layout.fillWidth: true
                    implicitHeight: Math.round(40 * root.d)
                    horizontalAlignment: TextInput.AlignHCenter
                    verticalAlignment: TextInput.AlignVCenter
                    font.pixelSize: IrisStyle.typeBody
                    onAccepted: eventSheet.add()
                    IrisText {
                        anchors.centerIn: parent
                        visible: eventTitle.text.length === 0 && !eventTitle.inputMethodComposing
                        text: Translation.tr("Event name")
                        color: IrisStyle.muted
                        font.pixelSize: IrisStyle.typeBody
                    }
                }

                IrisWheelPicker {
                    id: timePicker
                    Layout.alignment: Qt.AlignHCenter
                    columns: [{ count: 24 }, { count: 12, step: 5 }]
                    property int hour: 0
                    property int minuteIndex: 0
                    values: [timePicker.hour, timePicker.minuteIndex]
                    onMoved: (column, index) => column === 0 ? timePicker.hour = index : timePicker.minuteIndex = index
                }

                Row {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 4 * root.d
                    Repeater {
                        model: eventSheet.reminders
                        IrisButton {
                            required property var modelData
                            text: modelData.label
                            selected: eventSheet.reminder === modelData.minutes
                            quiet: !selected
                            implicitHeight: Math.round(28 * root.d)
                            buttonRadius: IrisStyle.capsule(height)
                            buttonRadiusPressed: IrisStyle.capsule(height)
                            onClicked: eventSheet.reminder = modelData.minutes
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8 * root.d
                    IrisButton {
                        Layout.fillWidth: true
                        text: Translation.tr("Cancel")
                        implicitHeight: Math.round(36 * root.d)
                        buttonRadius: IrisStyle.capsule(height)
                        buttonRadiusPressed: IrisStyle.capsule(height)
                        onClicked: calendar.composing = false
                    }
                    IrisButton {
                        Layout.fillWidth: true
                        text: Translation.tr("Add")
                        emphasized: true
                        enabled: eventTitle.text.trim().length > 0
                        implicitHeight: Math.round(36 * root.d)
                        buttonRadius: IrisStyle.capsule(height)
                        buttonRadiusPressed: IrisStyle.capsule(height)
                        onClicked: eventSheet.add()
                    }
                }
            }
        }
    }

    Component {
        id: weatherComponent
        Section {
            id: weather
            readonly property bool hasData: Weather.data.temp !== "--°C" && Weather.data.temp !== "--°F"
            readonly property bool night: Weather.isNightNow()
            readonly property string condition: weather.hasData
                ? (Icons.getWeatherIcon(Weather.data.wCode, weather.night) ?? "") : ""
            glyph: weather.condition.length > 0 ? weather.condition : weather.night ? "bedtime" : "partly_cloudy_day"
            tint: weather.condition.length > 0 ? IrisStyle.skyLight(weather.condition)
                : weather.night ? IrisStyle.identity.indigo : IrisStyle.identity.blue
            ink: IrisStyle.text
            title: Weather.showVisibleCity && Weather.visibleCity ? Weather.visibleCity : Translation.tr("Weather")
            detail: !weather.open && weather.hasData ? Weather.withRain(Weather.data.temp, true) : ""
            actions: IrisIconButton {
                materialIcon: "refresh"
                enabled: Weather.enabled && !Weather.hasRunningRequests()
                Accessible.name: Translation.tr("Refresh weather")
                onClicked: Weather.forceRefresh()
            }
            summary: IrisText {
                Layout.fillWidth: true
                text: !Weather.enabled ? Translation.tr("Weather is off")
                    : weather.hasData ? Weather.data.description + "  ·  " + Translation.tr("Feels like %1").arg(Weather.data.tempFeelsLike)
                    : Translation.tr("Fetching your forecast…")
                color: IrisStyle.strongOf(weather.ink)
                font.pixelSize: IrisStyle.typeLabel
                elide: Text.ElideRight
            }
            RowLayout {
                id: weatherHero
                readonly property var hours: Array.from(Weather.data.hourly ?? [])
                visible: Weather.enabled && weather.hasData
                Layout.fillWidth: true
                spacing: 12 * root.d
                IrisNumber {
                    Layout.alignment: Qt.AlignVCenter
                    text: Weather.data.temp
                    pixelSize: IrisStyle.typeTitleLarge * 1.8
                    weight: IrisStyle.figureWeight
                }
                Item { Layout.fillWidth: true }
                MaterialSymbol {
                    Layout.alignment: Qt.AlignVCenter
                    text: Icons.getWeatherIcon(Weather.data.wCode, Weather.isNightNow()) ?? "cloud"
                    fill: 1
                    iconSize: IrisStyle.typeTitleLarge * 1.6
                    color: weather.condition.length > 0 ? IrisStyle.skyLight(weather.condition) : IrisStyle.text
                }
            }
            ColumnLayout {
                visible: Weather.enabled && weather.hasData
                Layout.fillWidth: true
                spacing: Math.round(2 * root.d)
                IrisText {
                    Layout.fillWidth: true
                    text: Weather.withRain(Weather.data.description)
                    color: IrisStyle.text
                    font.pixelSize: IrisStyle.typeHeadline
                    font.weight: IrisStyle.weight(Font.DemiBold)
                    elide: Text.ElideRight
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: IrisStyle.spaceSmall
                    IrisText {
                        Layout.fillWidth: true
                        text: Translation.tr("Feels like %1").arg(Weather.data.tempFeelsLike)
                        color: IrisStyle.textSecondary
                        font.pixelSize: IrisStyle.typeMeta
                        elide: Text.ElideRight
                    }
                    IrisText {
                        readonly property string high: String(Weather.data.tempMax ?? "").replace(/°[CF]$/, "°")
                        readonly property string low: String(Weather.data.tempMin ?? "").replace(/°[CF]$/, "°")
                        visible: /[0-9]/.test(high) && /[0-9]/.test(low)
                        text: Translation.tr("H:%1  L:%2").arg(high).arg(low)
                        color: IrisStyle.textSecondary
                        font.pixelSize: IrisStyle.typeMeta
                        font.features: { "tnum": 1 }
                    }
                    MaterialSymbol { Layout.leftMargin: IrisStyle.spaceSmall; text: "humidity_percentage"; fill: 1; iconSize: 14 * root.d; color: IrisStyle.textTertiary }
                    IrisText { text: Weather.data.humidity; color: IrisStyle.textSecondary; font.pixelSize: IrisStyle.typeMeta }
                }
            }
            Flickable {
                id: forecast
                // Whole hours only: as many as fit, the rest a scroll away.
                readonly property int shown: Math.max(1, Math.min(weatherHero.hours.length, Math.floor(forecast.width / (48 * root.d))))
                visible: Weather.enabled && weather.hasData && weatherHero.hours.length > 0
                Layout.fillWidth: true
                implicitHeight: hours.implicitHeight
                contentWidth: hours.implicitWidth
                contentHeight: hours.implicitHeight
                flickableDirection: Flickable.HorizontalFlick
                boundsBehavior: Flickable.StopAtBounds
                clip: true
                layer.enabled: hoursEdge.active
                layer.effect: MultiEffect { maskEnabled: true; maskSource: hoursEdge.mask; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }
                Row {
                    id: hours
                    Repeater {
                        model: weatherHero.hours
                        Column {
                            id: hour
                            required property var modelData
                            required property int index
                            readonly property string glyph: Icons.getWeatherIcon(modelData.code, modelData.isNight) ?? "cloud"
                            width: forecast.width / forecast.shown
                            spacing: IrisStyle.spaceSmall
                            Accessible.name: hour.modelData.label + ", " + hour.modelData.temp
                            IrisText {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: hour.index === 0 ? Translation.tr("Now") : hour.modelData.label
                                color: hour.index === 0 ? IrisStyle.text : IrisStyle.textSecondary
                                font.pixelSize: IrisStyle.typeFootnote
                                font.weight: IrisStyle.weight(hour.index === 0 ? Font.DemiBold : Font.Normal)
                            }
                            MaterialSymbol {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: hour.glyph
                                iconSize: IrisStyle.typeTitle
                                color: IrisStyle.skyLight(hour.glyph)
                            }
                            IrisText {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Weather.probability(hour.modelData)
                                visible: text.length > 0
                                color: IrisStyle.textSecondary
                                font.pixelSize: IrisStyle.typeFootnote
                            }
                            IrisNumber {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: hour.modelData.temp
                                pixelSize: IrisStyle.typeLabel
                                weight: IrisStyle.figureWeight
                            }
                        }
                    }
                }
                IrisScrollEdge {
                    id: hoursEdge
                    parent: forecast
                    flick: forecast
                    anchors.fill: parent
                    horizontal: true
                    reach: Math.round(24 * root.d)
                    blurs: false
                }
            }
            EmptyLabel { visible: !Weather.enabled; text: Translation.tr("Enable weather in Settings to see your forecast.") }
            EmptyLabel {
                visible: Weather.enabled && !weather.hasData
                text: Weather.hasRunningRequests() ? Translation.tr("Fetching your forecast…") : Translation.tr("Weather unavailable. Try refreshing.")
            }
        }
    }

    Component {
        id: notificationsComponent
        Section {
            id: notifications
            readonly property var latest: Notifications.list.length > 0 ? Notifications.list[Notifications.list.length - 1] : null
            property var unfoldedApps: ({})
            title: Translation.tr("Notifications")
            glyph: "notifications"
            tint: IrisStyle.identity.pink
            detail: Notifications.list.length > 0 ? String(Notifications.list.length) : ""
            actions: [
                IrisIconButton {
                    materialIcon: Notifications.manualDndActive ? "notifications_off" : "notifications_active"
                    selected: Notifications.manualDndActive
                    Accessible.name: Translation.tr("Do not disturb")
                    onClicked: Notifications.toggleSilent()
                },
                IrisIconButton {
                    visible: Notifications.list.length > 0
                    materialIcon: "clear_all"
                    Accessible.name: Translation.tr("Clear all")
                    onClicked: Notifications.discardAllNotifications()
                }
            ]
            summary: [
                EmptyLabel { visible: notifications.latest === null; text: Translation.tr("You're all caught up.") },
                RowLayout {
                    Layout.fillWidth: true
                    visible: notifications.latest !== null
                    spacing: 8 * root.d
                    IrisNotificationIcon {
                        size: Math.round(22 * root.d)
                        showImage: false
                        appName: String(notifications.latest?.appName ?? "")
                        appIcon: String(notifications.latest?.appIcon ?? "")
                        summary: String(notifications.latest?.summary ?? "")
                    }
                    IrisText {
                        Layout.fillWidth: true
                        text: String(notifications.latest?.summary ?? "")
                        textFormat: Text.PlainText
                        font.weight: IrisStyle.weight(Font.Medium)
                        font.pixelSize: IrisStyle.typeLabel
                        elide: Text.ElideRight
                    }
                }
            ]
            EmptyLabel { visible: Notifications.list.length === 0; text: Translation.tr("You're all caught up.") }
            Repeater {
                model: Notifications.appNameList
                NoticeStack {
                    required property string modelData
                    Layout.fillWidth: true
                    appName: modelData
                    unfolded: notifications.unfoldedApps[modelData] === true
                    onToggle: {
                        const next = Object.assign({}, notifications.unfoldedApps)
                        next[modelData] = !next[modelData]
                        notifications.unfoldedApps = next
                    }
                }
            }
        }
    }

    Component {
        id: focusComponent
        Section {
            id: focusTimer
            readonly property bool ticking: TimerService.pomodoroRunning && !TimerService.pomodoroPaused
            readonly property int secondsLeft: TimerService.pomodoroSecondsLeft
            readonly property real progress: TimerService.pomodoroLapDuration > 0 ? 1 - focusTimer.secondsLeft / TimerService.pomodoroLapDuration : 0
            readonly property string clock: Math.floor(focusTimer.secondsLeft / 60) + ":" + String(focusTimer.secondsLeft % 60).padStart(2, "0")
            readonly property string phase: TimerService.pomodoroLongBreak ? Translation.tr("Long break")
                : TimerService.pomodoroBreak ? Translation.tr("Break") : Translation.tr("Focus")
            readonly property color phaseTint: root.flat ? IrisStyle.text : TimerService.pomodoroBreak ? IrisStyle.success : IrisStyle.secondaryAccent
            title: Translation.tr("Focus timer")
            glyph: "timer"
            tint: IrisStyle.identity.orange
            detail: TimerService.pomodoroRunning && !focusTimer.open ? focusTimer.clock : ""
            summary: RowLayout {
                Layout.fillWidth: true
                spacing: 10 * root.d
                GaugeRing {
                    visible: !root.flat
                    Layout.preferredWidth: Math.round(26 * root.d)
                    Layout.preferredHeight: Layout.preferredWidth
                    stroke: Math.round(3 * root.d)
                    tint: focusTimer.phaseTint
                    progress: focusTimer.progress
                }
                IrisText {
                    text: focusTimer.clock
                    color: focusTimer.ticking ? focusTimer.phaseTint : IrisStyle.text
                    font.family: IrisStyle.fontDot
                    font.features: ({ "tnum": 1 })
                    font.pixelSize: IrisStyle.typeTitleLarge
                    font.weight: IrisStyle.figureWeight
                }
                IrisText { Layout.fillWidth: true; text: focusTimer.phase; color: IrisStyle.textSecondary; font.pixelSize: IrisStyle.typeMeta; font.weight: IrisStyle.weight(Font.Medium) }
                IrisIconButton {
                    materialIcon: focusTimer.ticking ? "pause" : "play_arrow"
                    Accessible.name: focusTimer.ticking ? Translation.tr("Pause") : Translation.tr("Start")
                    onClicked: TimerService.togglePomodoro()
                }
            }
            Item {
                Layout.fillWidth: true
                implicitHeight: Math.round((root.flat ? 72 : 132) * root.d)
                LevelLine { visible: root.flat; anchors.bottom: parent.bottom; width: parent.width; level: focusTimer.progress }
                GaugeRing {
                    visible: !root.flat
                    anchors.centerIn: parent
                    width: Math.round(128 * root.d)
                    height: width
                    stroke: Math.round(8 * root.d)
                    tint: focusTimer.phaseTint
                    progress: focusTimer.progress
                }
                Column {
                    x: root.flat ? 0 : Math.round((parent.width - width) / 2)
                    y: root.flat ? 0 : Math.round((parent.height - height) / 2)
                    IrisText {
                        x: root.flat ? 0 : Math.round((parent.width - width) / 2)
                        text: focusTimer.clock
                        // While it runs the figure is what is read, in the phase's tint; the phase's name steps back.
                        color: focusTimer.ticking ? focusTimer.phaseTint : IrisStyle.text
                        font.family: IrisStyle.fontDot
                        font.features: ({ "tnum": 1 })
                        font.pixelSize: IrisStyle.typeDisplay
                        font.weight: IrisStyle.figureWeight
                    }
                    IrisText { x: root.flat ? 0 : Math.round((parent.width - width) / 2); text: focusTimer.phase; color: IrisStyle.textSecondary; font.pixelSize: IrisStyle.typeMeta; font.weight: IrisStyle.weight(Font.Medium) }
                }
            }
            Row {
                Layout.alignment: root.flat ? Qt.AlignLeft : Qt.AlignHCenter
                spacing: 6 * root.d
                Repeater {
                    model: TimerService.cyclesBeforeLongBreak
                    Rectangle {
                        required property int index
                        width: Math.round(6 * root.d)
                        height: width
                        radius: IrisStyle.capsule(width)
                        color: index < TimerService.pomodoroCycle % TimerService.cyclesBeforeLongBreak ? (root.flat ? IrisStyle.text : IrisStyle.secondaryAccent) : IrisStyle.fillHover
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 8 * root.d
                IrisButton {
                    Layout.fillWidth: true
                    text: Translation.tr("Reset")
                    implicitHeight: Math.round(36 * root.d)
                    buttonRadius: IrisStyle.capsule(height)
                    buttonRadiusPressed: IrisStyle.capsule(height)
                    onClicked: TimerService.resetPomodoro()
                }
                IrisButton {
                    Layout.fillWidth: true
                    emphasized: true
                    text: focusTimer.ticking ? Translation.tr("Pause") : Translation.tr("Start")
                    implicitHeight: Math.round(36 * root.d)
                    buttonRadius: IrisStyle.capsule(height)
                    buttonRadiusPressed: IrisStyle.capsule(height)
                    onClicked: TimerService.togglePomodoro()
                }
            }
        }
    }

    Component {
        id: mixerComponent
        Section {
            id: mixer
            readonly property var streams: Audio.outputAppNodes.filter(node => node?.audio)
            title: Translation.tr("Sound mixer")
            glyph: "graphic_eq"
            tint: IrisStyle.identity.indigo
            detail: mixer.streams.length > 0 ? String(mixer.streams.length) : ""
            summary: [
                EmptyLabel { visible: mixer.streams.length === 0; text: Translation.tr("No app is playing sound.") },
                Row {
                    visible: mixer.streams.length > 0
                    spacing: 6 * root.d
                    Repeater {
                        // A stream coming or going keeps the other rows: a plain array rebuilt every delegate,
                        // and the dying ones re-read their bindings with no node.
                        model: ScriptModel { values: mixer.streams.slice(0, 8) }
                        IrisImage {
                            required property var modelData
                            width: Math.round(22 * root.d)
                            height: width
                            source: modelData ? MprisController.streamIconSource(modelData, "audio-x-generic") : ""
                        }
                    }
                }
            ]
            EmptyLabel { visible: mixer.streams.length === 0; text: Translation.tr("No app is playing sound.") }
            Repeater {
                model: ScriptModel { values: mixer.streams }
                RowLayout {
                    id: stream
                    required property var modelData
                    readonly property bool muted: stream.modelData?.audio?.muted ?? false
                    Layout.fillWidth: true
                    spacing: 10 * root.d
                    IrisImage {
                        Layout.preferredWidth: Math.round(26 * root.d)
                        Layout.preferredHeight: Layout.preferredWidth
                        decodeWidth: Layout.preferredWidth
                        decodeHeight: Layout.preferredWidth
                        source: stream.modelData ? MprisController.streamIconSource(stream.modelData, "audio-x-generic") : ""
                        opacity: stream.muted ? 0.45 : 1
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4 * root.d
                        IrisText {
                            Layout.fillWidth: true
                            text: stream.modelData ? Audio.appNodeDisplayName(stream.modelData) : ""
                            font.pixelSize: IrisStyle.typeMeta
                            font.weight: IrisStyle.weight(Font.Medium)
                            elide: Text.ElideRight
                        }
                        IrisScrubber {
                            Layout.fillWidth: true
                            fillColor: stream.muted ? IrisStyle.fillStrong : IrisStyle.accent
                            value: Math.min(1, Number(stream.modelData?.audio?.volume ?? 0) || 0)
                            onMoved: next => { if (stream.modelData?.audio) stream.modelData.audio.volume = next }
                        }
                    }
                    IrisIconButton {
                        materialIcon: stream.muted ? "volume_off" : "volume_up"
                        selected: stream.muted
                        Accessible.name: Translation.tr("Mute")
                        onClicked: if (stream.modelData?.audio) stream.modelData.audio.muted = !stream.muted
                    }
                }
            }
        }
    }

    Component {
        id: systemComponent
        Section {
            id: systemCard
            expandable: false
            title: Translation.tr("System")
            glyph: "monitor_heart"
            tint: IrisStyle.identity.teal
            readonly property bool polling: root.contentActive
            property bool holding: false
            function syncPolling(): void {
                if (systemCard.polling && !systemCard.holding) { ResourceUsage.keepAlive(systemCard); systemCard.holding = true }
                else if (!systemCard.polling && systemCard.holding) { ResourceUsage.releaseKeepAlive(systemCard); systemCard.holding = false }
            }
            onPollingChanged: systemCard.syncPolling()
            Component.onCompleted: systemCard.syncPolling()
            Component.onDestruction: if (systemCard.holding) ResourceUsage.releaseKeepAlive(systemCard)
            RowLayout {
                Layout.fillWidth: true
                spacing: (root.flat ? 16 : 4) * root.d
                Repeater {
                    model: ["cpu", "memory", "heat", "disk"]
                    ColumnLayout {
                        id: gauge
                        required property string modelData
                        readonly property real rawLevel: modelData === "cpu" ? ResourceUsage.cpuUsage
                            : modelData === "memory" ? ResourceUsage.memoryUsedPercentage
                            : modelData === "heat" ? ResourceUsage.tempPercentage : ResourceUsage.diskUsedPercentage
                        readonly property real level: Math.max(0, Math.min(1, rawLevel || 0))
                        readonly property real warn: modelData === "heat" ? ResourceUsage.tempWarningThreshold / 100
                            : modelData === "disk" ? 0.9 : 0.85
                        readonly property string reading: modelData === "heat" ? ResourceUsage.maxTemp + "°" : Math.round(rawLevel * 100) + "%"
                        readonly property string label: modelData === "cpu" ? Translation.tr("CPU")
                            : modelData === "memory" ? Translation.tr("Memory") : modelData === "heat" ? Translation.tr("Heat") : Translation.tr("Disk")
                        readonly property color tint: gauge.level >= gauge.warn ? IrisStyle.danger : IrisStyle.accent
                        // Four equal columns, each ring centred in its own: a layout with no filling child stops at its implicit width.
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Layout.maximumWidth: Number.POSITIVE_INFINITY
                        spacing: 4 * root.d
                        IrisNumber {
                            visible: root.flat
                            text: gauge.reading
                            pixelSize: IrisStyle.typeTitleLarge
                            weight: Font.Bold
                            color: gauge.level >= gauge.warn ? IrisStyle.danger : IrisStyle.text
                        }
                        LevelLine {
                            visible: root.flat
                            Layout.fillWidth: true
                            level: gauge.level
                            ink: gauge.level >= gauge.warn ? IrisStyle.danger : IrisStyle.text
                        }
                        Item {
                            visible: !root.flat
                            Layout.alignment: Qt.AlignHCenter
                            implicitWidth: Math.round(52 * root.d)
                            implicitHeight: implicitWidth
                            GaugeRing {
                                anchors.fill: parent
                                tint: gauge.tint
                                progress: gauge.level
                            }
                            IrisText {
                                anchors.centerIn: parent
                                text: gauge.reading
                                font.family: IrisStyle.fontNumbers
                                font.pixelSize: IrisStyle.typeLabel
                                font.weight: IrisStyle.weight(Font.Bold)
                            }
                        }
                        IrisText { Layout.alignment: root.flat ? Qt.AlignLeft : Qt.AlignHCenter; text: gauge.label; color: IrisStyle.muted; font.pixelSize: IrisStyle.typeFootnote }
                    }
                }
            }
        }
    }
}
