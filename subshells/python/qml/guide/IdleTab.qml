import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../"
import "../reusables"
import "../reusables/guide"

// Ryoku: upstream's idle settings drove its own idle daemon (idle/Idle.qml).
// On Ryoku the idle policy is Ryoku's: power.json, run by ryoku-idle for every
// compositor. This tab reads it once when it opens with `ryoku-hub cpu caps`
// (the Hub Power page's own read) and writes each change with
// `ryoku-hub cpu set idle <key> <value>` (the Power page's writer), so a row
// here and the row in Settings › Power & battery are the same setting.
// Ryoku keeps one set of idle times on battery and one when plugged in, in
// whole minutes; 0 turns a step off.
GuideTab {
    id: idleTabRoot
    deferredStages: 6

    property var expandedActionMap: ({})

    function toggleActionExpanded(id) {
        let map = Object.assign({}, idleTabRoot.expandedActionMap);
        map[id] = !map[id];
        idleTabRoot.expandedActionMap = map;
    }

    // Ryoku: upstream's defaults in seconds (120/300/360/600) as Ryoku's minutes;
    // a step turned back on starts from its last time or from these.
    readonly property var defaultMinutes: ({ "dim": 2, "lock": 5, "dpms": 6, "suspend": 10 })
    // Ryoku: upstream's actions onto Ryoku's idle steps.
    readonly property var stageKeys: ({ "dim": "dimSec", "lock": "lockSec", "dpms": "screenOffSec", "suspend": "suspendSec" })

    // Ryoku: the idle and lid knobs as `ryoku-hub cpu caps` reports them.
    property var powerTunables: []
    property bool powerReady: false
    property string powerError: ""
    property var lastMinutes: ({})

    function tunable(id) {
        for (let i = 0; i < powerTunables.length; i++) {
            if (powerTunables[i] && powerTunables[i].gpu === "idle" && powerTunables[i].id === id) return powerTunables[i];
        }
        return null;
    }

    function idleToggle(id, fallback) {
        let t = tunable(id);
        return t ? t.value === "on" : fallback;
    }

    function idleMinutes(id) {
        let t = tunable(id);
        return t ? Math.max(0, Math.round(Number(t.current || 0))) : 0;
    }

    function readPower() {
        if (!capsProc.running) capsProc.running = true;
    }

    function applyCaps(list) {
        let knobs = list.filter(t => t && (t.gpu === "idle" || t.gpu === "lid"));
        let last = Object.assign({}, idleTabRoot.lastMinutes);
        for (let i = 0; i < knobs.length; i++) {
            if (knobs[i].kind === "stepper" && Number(knobs[i].current) > 0) last[knobs[i].id] = Math.round(Number(knobs[i].current));
        }
        idleTabRoot.lastMinutes = last;
        idleTabRoot.powerTunables = knobs;
        idleTabRoot.powerError = "";
        idleTabRoot.powerReady = true;
    }

    Process {
        id: capsProc
        command: ["ryoku-hub", "cpu", "caps"]
        stdout: StdioCollector {
            onStreamFinished: {
                let list = null;
                try { list = JSON.parse(this.text); } catch (e) { list = null; }
                if (Array.isArray(list)) {
                    idleTabRoot.applyCaps(list);
                } else {
                    idleTabRoot.powerError = I18n.t("guide.idle.ryoku.unavailable", "Ryoku's power service did not answer");
                    idleTabRoot.powerReady = true;
                }
            }
        }
    }

    // A change shows at once; the tab reads the policy back once the queue is
    // written, so a refused write puts the real value back.
    property var writeQueue: []

    function patchLocal(id, raw) {
        idleTabRoot.powerTunables = idleTabRoot.powerTunables.map(function(t) {
            if (!t || t.gpu !== "idle" || t.id !== id) return t;
            let n = Object.assign({}, t);
            if (t.kind === "toggle") n.value = raw;
            else n.current = Number(raw);
            return n;
        });
    }

    function writeIdle(id, raw) {
        if (!tunable(id)) return;
        raw = String(raw);
        idleTabRoot.patchLocal(id, raw);
        if (tunable(id).kind === "stepper" && Number(raw) > 0) {
            let last = Object.assign({}, idleTabRoot.lastMinutes);
            last[id] = Number(raw);
            idleTabRoot.lastMinutes = last;
        }
        let q = idleTabRoot.writeQueue.filter(j => j.id !== id);
        q.push({ "id": id, "raw": raw });
        idleTabRoot.writeQueue = q;
        writeRest.restart();
    }

    function pumpWrites() {
        if (writeProc.running) return;
        if (idleTabRoot.writeQueue.length === 0) {
            idleTabRoot.readPower();
            return;
        }
        let job = idleTabRoot.writeQueue[0];
        idleTabRoot.writeQueue = idleTabRoot.writeQueue.slice(1);
        writeProc.command = ["ryoku-hub", "cpu", "set", "idle", job.id, job.raw];
        writeProc.running = true;
    }

    Timer {
        id: writeRest
        interval: 300
        onTriggered: idleTabRoot.pumpWrites()
    }

    Process {
        id: writeProc
        onExited: idleTabRoot.pumpWrites()
    }

    function openRyoku(target) {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", target]);
    }

    // Ryoku: which of Ryoku's two sets the cards edit. Without a battery only
    // the plugged-in set applies.
    readonly property bool hasBattery: Ryoku.Battery.present
    property string chosenSet: ""
    readonly property string activeSet: !hasBattery ? "ac" : (chosenSet !== "" ? chosenSet : (Ryoku.Battery.onAcRaw ? "ac" : "battery"))
    readonly property var setCodes: ["battery", "ac"]

    function stageId(actId) {
        return idleTabRoot.activeSet + "." + idleTabRoot.stageKeys[actId];
    }

    readonly property bool idleEnabled: idleToggle("enabled", false)
    readonly property bool manualInhibit: Ryoku.Flags.keepAwake

    readonly property var actionIdsList: ["dim", "lock", "dpms", "suspend"]

    function getActionData(actId) {
        if (!actId || !idleTabRoot.stageKeys[actId]) return null;
        let id = idleTabRoot.stageId(actId);
        let t = idleTabRoot.tunable(id);
        let minutes = idleTabRoot.idleMinutes(id);
        let restore = Number(idleTabRoot.lastMinutes[id]) || idleTabRoot.defaultMinutes[actId];
        return {
            "id": actId,
            "known": t !== null,
            "enabled": minutes > 0,
            "timeout": minutes > 0 ? minutes : restore,
            "max": t && t.max ? Number(t.max) : 240
        };
    }

    function getActionTimeout(act) {
        if (!act || !act.timeout || isNaN(act.timeout) || act.timeout <= 0) {
            return act && idleTabRoot.defaultMinutes[act.id] ? idleTabRoot.defaultMinutes[act.id] : 5;
        }
        return Math.max(1, Math.round(Number(act.timeout)));
    }

    function isActionPipelineValid(actionObj) {
        if (!actionObj) return true;
        let id = (actionObj.id || "").toLowerCase();
        let builtInOrder = ["dim", "lock", "dpms", "suspend"];
        let idx = builtInOrder.indexOf(id);
        if (idx === -1) return true;

        let myTimeout = idleTabRoot.getActionTimeout(actionObj);

        for (let j = idx + 1; j < builtInOrder.length; j++) {
            let nextAct = idleTabRoot.getActionData(builtInOrder[j]);
            if (nextAct && nextAct.enabled) {
                let nextTimeout = idleTabRoot.getActionTimeout(nextAct);
                if (myTimeout >= nextTimeout) return false;
            }
        }
        return true;
    }

    function getActionTitle(act, actId) {
        let id = actId || (act ? act.id : "");
        if (id === "dim") return I18n.t("guide.idle.dim.title", "Dim Screen");
        if (id === "lock") return I18n.t("guide.idle.lock.title", "Lock Session");
        if (id === "dpms") return I18n.t("guide.idle.dpms.title", "Display Off (DPMS)");
        if (id === "suspend") return I18n.t("guide.idle.suspend.title", "System Suspend");
        return I18n.t("guide.idle.custom_action_fallback", "Custom Action");
    }

    function getActionDescription(act, actId) {
        let id = actId || (act ? act.id : "");
        if (id === "dim") return I18n.t("guide.idle.dim.desc", "Reduce screen brightness before locking");
        if (id === "lock") return I18n.t("guide.idle.lock.desc", "Lock the session after a period of inactivity");
        if (id === "dpms") return I18n.t("guide.idle.dpms.desc", "Turn off monitor display signal");
        if (id === "suspend") return I18n.t("guide.idle.suspend.desc", "Suspend the system to sleep mode");
        return I18n.t("guide.idle.custom_action_desc", "Custom timeout action and command");
    }

    // Ryoku: upstream's custom actions and its per-action commands have no
    // place in Ryoku's idle policy; their rows open Settings › Power & battery.
    function updateActionProps(actionId, props) {
        if (!props) return;
        let id = idleTabRoot.stageId(actionId);
        if (props.enabled !== undefined) {
            let act = idleTabRoot.getActionData(actionId);
            idleTabRoot.writeIdle(id, props.enabled ? Math.min(act.max, idleTabRoot.getActionTimeout(act)) : 0);
        }
        if (props.timeout !== undefined && !isNaN(props.timeout) && props.timeout > 0) {
            idleTabRoot.writeIdle(id, Math.round(props.timeout));
        }
    }

    function updateActionProp(actionId, propKey, value) {
        let props = {};
        props[propKey] = value;
        updateActionProps(actionId, props);
    }

    Component.onCompleted: idleTabRoot.readPower()

    onVisibleChanged: {
        if (!visible) {
            if (setDropdownLoader.item && setDropdownLoader.item.isOpen) setDropdownLoader.item.closePopup();
        } else {
            idleTabRoot.readPower();
        }
    }

    // Ryoku: what Ryoku does in place of an upstream control.
    component RyokuNote: Rectangle {
        property var rootObj
        property string text: ""
        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
        implicitWidth: noteText.implicitWidth + rootObj.s(16)
        implicitHeight: rootObj.s(24)
        radius: rootObj.s(6)
        color: Qt.alpha(ThemeBackend.surface1, 0.6)

        Text {
            id: noteText
            anchors.centerIn: parent
            text: parent.text
            font.family: ThemeBackend.fontFamily
            font.pixelSize: parent.rootObj.s(10)
            font.bold: true
            color: ThemeBackend.subtext0
        }
    }

    // Ryoku: opens the matching page or row of Ryoku's Settings.
    component RyokuOpen: IconButton {
        property var rootObj
        property string target: "power"
        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
        size: rootObj.s(28)
        Layout.preferredWidth: rootObj.s(28)
        Layout.preferredHeight: rootObj.s(28)
        cornerRadius: rootObj.s(8)
        buttonIcon: "󰏌"
        iconFontSize: rootObj.s(14)
        accentColor: ThemeBackend.surface0
        textColor: isHoveredOrHighlighted ? ThemeBackend.text : ThemeBackend.overlay2
        onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", target])
    }

    Component {
        id: actionCardDelegate
        SettingsRow {
            id: actionCard
            required property var modelData
            required property int index

            rootObj: idleTabRoot.rootObj
            Layout.fillWidth: true

            property string actId: typeof modelData === "string" ? modelData : (modelData ? (modelData.id || "") : "")
            property var actData: idleTabRoot.getActionData(actId)

            property bool isExpanded: !!idleTabRoot.expandedActionMap[actId]
            property int holdOpenCount: 0
            readonly property bool isCardOpen: isExpanded || holdOpenCount > 0
            readonly property bool isOpen: isCardOpen

            function holdOpen() {
                holdOpenCount++;
            }
            function releaseOpen() {
                if (holdOpenCount > 0) holdOpenCount--;
            }

            property bool actEnabled: actData ? actData.enabled : false
            property int actTimeout: idleTabRoot.getActionTimeout(actData)
            property int actMax: actData ? actData.max : 240
            property string actTitle: idleTabRoot.getActionTitle(actData, actId)
            property string actDesc: idleTabRoot.getActionDescription(actData, actId)
            property bool isPipelineValid: idleTabRoot.isActionPipelineValid(actData)

            readonly property string actIcon: {
                if (actId === "dim") return "󰃛";
                if (actId === "lock") return "󰌾";
                if (actId === "dpms") return "󰍹";
                if (actId === "suspend") return "󰒲";
                return "󰆍";
            }

            settingId: "idle_action_" + actId
            searchKeywords: actId + " idle timeout power action"
            title: actTitle
            description: actDesc
            icon: actIcon
            showIcon: true
            iconSize: 32
            iconFontSize: 16
            iconAccentColor: ThemeBackend.surface0
            iconTextColor: "#ffffff"

            baseColor: Qt.alpha(ThemeBackend.surface0, 0.4)
            borderColor: isPipelineValid ? Qt.alpha(ThemeBackend.surface1, 0.4) : Qt.alpha(ThemeBackend.red, 0.6)
            borderWidth: 1
            horizontalPadding: rootObj.s(12)
            verticalPadding: rootObj.s(10)
            spacing: rootObj.s(12)
            innerSpacing: actionCard.isCardOpen ? rootObj.s(12) : 0
            Behavior on innerSpacing { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
            bottomSpacing: 0

            titleBadge: Component {
                Rectangle {
                    visible: !actionCard.isPipelineValid && actionCard.actEnabled
                    implicitWidth: invalidBadgeText.implicitWidth + rootObj.s(8)
                    implicitHeight: rootObj.s(18)
                    radius: rootObj.s(4)
                    color: Qt.alpha(ThemeBackend.red, 0.15)

                    Text {
                        id: invalidBadgeText
                        anchors.centerIn: parent
                        // Ryoku: Ryoku runs a step out of order instead of dropping it.
                        text: I18n.t("guide.idle.ryoku.order", "Out of order")
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: rootObj.s(10)
                        font.bold: true
                        color: ThemeBackend.red
                    }
                }
            }

            property var pendingProps: ({})

            Timer {
                id: cardDebounceTimer
                interval: 250
                repeat: false
                onTriggered: actionCard.flushPendingProps()
            }

            function queuePropUpdate(propKey, value) {
                let next = Object.assign({}, actionCard.pendingProps);
                next[propKey] = value;
                actionCard.pendingProps = next;
                cardDebounceTimer.restart();
            }

            function flushPendingProps() {
                cardDebounceTimer.stop();
                let props = actionCard.pendingProps;
                if (!props || Object.keys(props).length === 0) return;
                actionCard.pendingProps = ({});
                idleTabRoot.updateActionProps(actionCard.actId, props);
            }

            Component.onDestruction: actionCard.flushPendingProps()

            // Ryoku: Ryoku's idle times are whole minutes, up to the step's limit.
            NumberSelector {
                Layout.alignment: Qt.AlignVCenter
                enabled: actionCard.actData !== null && actionCard.actData.known && actionCard.actEnabled
                implicitWidth: rootObj.s(115)
                implicitHeight: rootObj.s(32)
                from: 1
                to: actionCard.actMax
                stepSize: 1
                decimals: 0
                suffix: " min"
                value: actionCard.actTimeout
                baseColor: ThemeBackend.surface0
                accentColor: ThemeBackend.mauve
                buttonColor: ThemeBackend.surface1
                buttonTextColor: ThemeBackend.text
                textColor: ThemeBackend.text
                borderColor: Qt.alpha(ThemeBackend.surface2, 0.6)
                cornerRadius: ThemeBackend.borderRadius
                fontFamily: ThemeBackend.fontFamily
                fontPixelSize: rootObj.s(11)
                onValueChanged: function(val) {
                    let num = (typeof val === "number" && !isNaN(val)) ? val : value;
                    let rounded = Math.round(num);
                    if (!isNaN(rounded) && rounded >= 1 && rounded <= actionCard.actMax && actionCard.actTimeout !== rounded && actionCard.actEnabled) {
                        actionCard.queuePropUpdate("timeout", rounded);
                    }
                }
            }

            Toggle {
                Layout.alignment: Qt.AlignVCenter
                enabled: actionCard.actData !== null && actionCard.actData.known
                checked: actionCard.actEnabled
                accentColor: ThemeBackend.mauve
                baseColor: ThemeBackend.surface1
                handleColor: ThemeBackend.crust
                handleOffColor: ThemeBackend.text
                onToggled: function(c) {
                    idleTabRoot.updateActionProp(actionCard.actId, "enabled", c);
                }
            }

            FlipIcon {
                Layout.alignment: Qt.AlignVCenter
                size: rootObj.s(28)
                cornerRadius: rootObj.s(8)
                accentColor: ThemeBackend.surface0
                iconColor: isHoveredOrHighlighted ? ThemeBackend.text : ThemeBackend.overlay2
                autoToggle: false
                flipped: actionCard.isCardOpen
                onClicked: {
                    idleTabRoot.toggleActionExpanded(actionCard.actId);
                }
            }

            bottomContent: Item {
                id: expandableSettingsWrapper
                Layout.fillWidth: true
                readonly property bool isGroupSubWrapper: true
                readonly property var ownerGroup: actionCard
                clip: true
                visible: actionCard.isCardOpen || implicitHeight > 0
                opacity: actionCard.isCardOpen ? 1.0 : 0.0
                property real openProgress: actionCard.isCardOpen ? 1 : 0
                implicitHeight: (expandedInnerLoader.item ? expandedInnerLoader.item.implicitHeight : 0) * openProgress

                Behavior on opacity { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                Behavior on openProgress { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }

                Loader {
                    id: expandedInnerLoader
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    active: !idleTabRoot.deferredBuilding || idleTabRoot.deferredStage > actionCard.index
                    sourceComponent: ColumnLayout {
                        spacing: rootObj.s(6)

                        // Ryoku: Ryoku's idle daemon always honours apps that keep
                        // the screen awake; App rules keep any app awake.
                        SettingsRow {
                            rootObj: idleTabRoot.rootObj
                            settingId: "idle_" + actionCard.actId + "_respect_inhibitors"
                            searchKeywords: "respect inhibitors lock " + actionCard.actId
                            baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
                            icon: "󰌿"
                            iconSize: 28
                            iconFontSize: 14
                            title: I18n.t("guide.idle.respect_inhibitors.title", "Respect App Inhibitors")
                            description: I18n.t("guide.idle.respect_inhibitors.desc", "Honor Wayland idle inhibitor locks from applications")
                            titlePixelSize: 12
                            descriptionPixelSize: 10
                            verticalPadding: rootObj.s(10)

                            RyokuNote { rootObj: idleTabRoot.rootObj; text: I18n.t("guide.idle.ryoku.always", "Always") }
                            RyokuOpen { rootObj: idleTabRoot.rootObj; target: "app-rules" }
                        }

                        SettingsRow {
                            rootObj: idleTabRoot.rootObj
                            settingId: "idle_" + actionCard.actId + "_mpris_inhibit"
                            searchKeywords: "mpris media audio video inhibit " + actionCard.actId
                            baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
                            icon: "󰝚"
                            iconSize: 28
                            iconFontSize: 14
                            title: I18n.t("guide.idle.mpris_inhibit.title", "Inhibit on Media")
                            description: I18n.t("guide.idle.ryoku.media_desc", "Players that ask to keep the screen awake are honoured; App rules keep any player awake")
                            titlePixelSize: 12
                            descriptionPixelSize: 10
                            verticalPadding: rootObj.s(10)

                            RyokuNote { rootObj: idleTabRoot.rootObj; text: I18n.t("guide.idle.ryoku.always", "Always") }
                            RyokuOpen { rootObj: idleTabRoot.rootObj; target: "app-rules" }
                        }

                        // Ryoku: Ryoku's idle steps run no extra commands.
                        SettingsRow {
                            rootObj: idleTabRoot.rootObj
                            settingId: "idle_" + actionCard.actId + "_warning_command"
                            searchKeywords: "warning command offset notify " + actionCard.actId
                            baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
                            icon: "󰀪"
                            iconSize: 28
                            iconFontSize: 14
                            title: I18n.t("guide.idle.warning_command.title", "Warning Command")
                            description: I18n.t("guide.idle.warning_command.desc", "Offset and command to execute before action")
                            titlePixelSize: 12
                            descriptionPixelSize: 10
                            verticalPadding: rootObj.s(10)
                            controlSpacing: rootObj.s(6)

                            RyokuNote { rootObj: idleTabRoot.rootObj; text: I18n.t("guide.ryoku.not_offered", "Not offered by Ryoku") }
                            RyokuOpen { rootObj: idleTabRoot.rootObj; target: "power/idle-on" }
                        }

                        SettingsRow {
                            visible: actionCard.actId !== "suspend"
                            rootObj: idleTabRoot.rootObj
                            settingId: "idle_" + actionCard.actId + "_before_command"
                            searchKeywords: "before command trigger " + actionCard.actId
                            baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
                            icon: "󰆍"
                            iconSize: 28
                            iconFontSize: 14
                            title: I18n.t("guide.idle.before_command.title", "Before Command")
                            description: I18n.t("guide.idle.before_command.desc", "Executed right before the action triggers")
                            titlePixelSize: 12
                            descriptionPixelSize: 10
                            verticalPadding: rootObj.s(10)

                            RyokuNote { rootObj: idleTabRoot.rootObj; text: I18n.t("guide.ryoku.not_offered", "Not offered by Ryoku") }
                            RyokuOpen { rootObj: idleTabRoot.rootObj; target: "power/idle-on" }
                        }

                        SettingsRow {
                            visible: actionCard.actId !== "suspend"
                            rootObj: idleTabRoot.rootObj
                            settingId: "idle_" + actionCard.actId + "_resume_command"
                            searchKeywords: "resume command wake activity " + actionCard.actId
                            baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
                            icon: "󰑐"
                            iconSize: 28
                            iconFontSize: 14
                            title: I18n.t("guide.idle.resume_command.title", "Resume Command")
                            description: I18n.t("guide.idle.resume_command.desc", "Executed when user activity resumes")
                            titlePixelSize: 12
                            descriptionPixelSize: 10
                            verticalPadding: rootObj.s(10)

                            RyokuNote { rootObj: idleTabRoot.rootObj; text: I18n.t("guide.ryoku.not_offered", "Not offered by Ryoku") }
                            RyokuOpen { rootObj: idleTabRoot.rootObj; target: "power/idle-on" }
                        }
                    }
                }
            }
        }
    }

    GuideScrollView {
        rootObj: idleTabRoot.rootObj

            SettingsBlob {
                SettingsRow {
                    rootObj: idleTabRoot.rootObj
                    settingId: "idle_enabled"
                    searchKeywords: "idle enable system power sleep timeout"
                    icon: "󰒲"
                    title: I18n.t("guide.idle.enabled.title", "Enable Idle System")
                    description: idleTabRoot.powerError !== "" ? idleTabRoot.powerError : I18n.t("guide.idle.enabled.desc", "Activate power management and lock timeouts")

                    // Ryoku: reads Ryoku's power service again after it failed.
                    IconButton {
                        visible: idleTabRoot.powerError !== ""
                        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                        size: rootObj.s(28)
                        Layout.preferredWidth: rootObj.s(28)
                        Layout.preferredHeight: rootObj.s(28)
                        cornerRadius: rootObj.s(8)
                        buttonIcon: "󰑐"
                        iconFontSize: rootObj.s(14)
                        accentColor: ThemeBackend.surface0
                        textColor: isHoveredOrHighlighted ? ThemeBackend.text : ThemeBackend.overlay2
                        onClicked: idleTabRoot.readPower()
                    }

                    Toggle {
                        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                        enabled: idleTabRoot.tunable("enabled") !== null
                        checked: idleTabRoot.idleEnabled
                        accentColor: ThemeBackend.mauve
                        baseColor: ThemeBackend.surface1
                        handleColor: ThemeBackend.crust
                        handleOffColor: ThemeBackend.text
                        onToggled: function(c) { idleTabRoot.writeIdle("enabled", c ? "on" : "off"); }
                    }
                }

                // Ryoku: Ryoku runs its idle times on laptops unless this is on.
                SettingsRow {
                    rootObj: idleTabRoot.rootObj
                    settingId: "idle_on_desktops"
                    searchKeywords: "idle desktop computer tower pc without battery"
                    visible: !idleTabRoot.hasBattery && idleTabRoot.tunable("onDesktops") !== null
                    icon: "󰍹"
                    title: I18n.t("guide.idle.ryoku.desktops.title", "Use on a computer without a battery")
                    description: I18n.t("guide.idle.ryoku.desktops.desc", "Without this, the idle times only apply to laptops")

                    Toggle {
                        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                        checked: idleTabRoot.idleToggle("onDesktops", false)
                        accentColor: ThemeBackend.mauve
                        baseColor: ThemeBackend.surface1
                        handleColor: ThemeBackend.crust
                        handleOffColor: ThemeBackend.text
                        onToggled: function(c) { idleTabRoot.writeIdle("onDesktops", c ? "on" : "off"); }
                    }
                }

                // Ryoku: Ryoku's shell always locks before the system sleeps
                // (its fail-closed sleep guard); the lid's policy is in Power.
                SettingsRow {
                    rootObj: idleTabRoot.rootObj
                    settingId: "idle_lock_on_sleep"
                    searchKeywords: "lock sleep suspend lid close hibernate"
                    icon: "󰌾"
                    title: I18n.t("guide.idle.lock_on_sleep.title", "Lock before sleep")
                    description: I18n.t("guide.idle.lock_on_sleep.desc", "Lock the session before the system suspends, such as when closing the lid")

                    RyokuNote { rootObj: idleTabRoot.rootObj; text: I18n.t("guide.idle.ryoku.always", "Always") }
                    RyokuOpen { rootObj: idleTabRoot.rootObj; target: "power/lid-keep-running" }
                }

                // Ryoku: Keep awake is Ryoku's own flag, shared with Quick settings.
                SettingsRow {
                    rootObj: idleTabRoot.rootObj
                    settingId: "idle_manual_inhibit"
                    searchKeywords: "do not disturb keep awake inhibit idle sleep"
                    visible: idleTabRoot.idleEnabled
                    icon: "󰅶"
                    title: I18n.t("guide.idle.manual_inhibit.title", "Do Not Disturb (Keep Awake)")
                    description: I18n.t("guide.idle.manual_inhibit.desc", "Manually prevent the system from idling")

                    Toggle {
                        Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                        checked: idleTabRoot.manualInhibit
                        accentColor: ThemeBackend.mauve
                        baseColor: ThemeBackend.surface1
                        handleColor: ThemeBackend.crust
                        handleOffColor: ThemeBackend.text
                        onToggled: function(c) { Ryoku.Flags.keepAwake = c; }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: actionsBoxCol.implicitHeight + rootObj.s(24)
                radius: ThemeBackend.borderRadius
                color: gf1.active ? "transparent" : Qt.alpha(ThemeBackend.surface0, 0.4)

                GlassFill {
                    id: gf1
                    anchors.fill: parent
                    radius: parent.radius
                    tintColor: Qt.alpha(ThemeBackend.surface0, 0.4)
                    tintAmount: 0.25
                }
                visible: idleTabRoot.idleEnabled

                ColumnLayout {
                    id: actionsBoxCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: rootObj.s(12)
                    spacing: rootObj.s(10)

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: rootObj.s(12)

                        IconButton {
                            enabled: false
                            size: rootObj.s(32)
                            Layout.preferredWidth: rootObj.s(32)
                            Layout.preferredHeight: rootObj.s(32)
                            Layout.alignment: Qt.AlignVCenter
                            cornerRadius: ThemeBackend.borderRadius
                            buttonIcon: "󰔛"
                            iconFontSize: rootObj.s(16)
                            accentColor: ThemeBackend.surface0
                            textColor: "#ffffff"
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.alignment: Qt.AlignVCenter
                            spacing: rootObj.s(2)

                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("guide.idle.actions_header.title", "Idle Timeout Objects")
                                font.family: ThemeBackend.fontFamily
                                font.pixelSize: rootObj.s(14)
                                color: ThemeBackend.text
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                text: I18n.t("guide.idle.actions_header.desc", "Configure timeouts, built-in triggers, and custom commands")
                                font.family: ThemeBackend.fontFamily
                                font.pixelSize: rootObj.s(11)
                                color: ThemeBackend.subtext0
                                elide: Text.ElideRight
                            }
                        }

                        // Ryoku: Ryoku has no custom idle actions; the add button
                        // opens Ryoku's idle settings.
                        IconButton {
                            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                            size: rootObj.s(32)
                            Layout.preferredWidth: rootObj.s(32)
                            Layout.preferredHeight: rootObj.s(32)
                            cornerRadius: rootObj.s(8)
                            buttonIcon: "󰐕"
                            iconFontSize: rootObj.s(14)
                            accentColor: ThemeBackend.surface0
                            textColor: isHoveredOrHighlighted ? ThemeBackend.text : ThemeBackend.overlay2
                            onClicked: idleTabRoot.openRyoku("power/idle-on")
                        }
                    }

                    // Ryoku: the cards edit one of Ryoku's two sets of idle times.
                    Loader {
                        id: setDropdownLoader
                        Layout.fillWidth: true
                        active: idleTabRoot.hasBattery
                        visible: active
                        sourceComponent: SettingsRow {
                            rootObj: idleTabRoot.rootObj
                            settingId: "idle_power_source"
                            searchKeywords: "idle battery plugged in ac charger power source"
                            baseColor: Qt.alpha(ThemeBackend.surface1, 0.35)
                            icon: "󰁹"
                            iconSize: 28
                            iconFontSize: 14
                            title: I18n.t("guide.idle.ryoku.set.title", "Idle times for")
                            description: I18n.t("guide.idle.ryoku.set.desc", "Ryoku keeps one set of idle times on battery and one when plugged in")
                            titlePixelSize: 12
                            descriptionPixelSize: 10
                            verticalPadding: rootObj.s(10)

                            property alias isOpen: setDropdown.isOpen
                            function closePopup() { setDropdown.closePopup(); }

                            Dropdown {
                                id: setDropdown
                                implicitWidth: rootObj.s(160)
                                implicitHeight: rootObj.s(30)
                                options: [
                                    I18n.t("guide.idle.ryoku.set.battery", "On battery"),
                                    I18n.t("guide.idle.ryoku.set.ac", "Plugged in")
                                ]
                                currentIndex: Math.max(0, idleTabRoot.setCodes.indexOf(idleTabRoot.activeSet))
                                accentColor: ThemeBackend.mauve
                                baseColor: ThemeBackend.surface0
                                hoverColor: ThemeBackend.surface1
                                dropdownColor: ThemeBackend.surface0
                                borderColor: Qt.alpha(ThemeBackend.surface2, 0.6)
                                textColor: ThemeBackend.text
                                activeTextColor: ThemeBackend.crust
                                cornerRadius: ThemeBackend.borderRadius
                                fontPixelSize: rootObj.s(11)
                                onValueChanged: function(index, value) {
                                    idleTabRoot.chosenSet = idleTabRoot.setCodes[index] || "";
                                }
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: rootObj.s(8)

                        Repeater {
                            model: idleTabRoot.actionIdsList
                            delegate: actionCardDelegate
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.topMargin: rootObj.s(2)
                        wrapMode: Text.WordWrap
                        horizontalAlignment: Text.AlignHCenter
                        // Ryoku: ryoku-idle runs each step at its own time.
                        text: I18n.t("guide.idle.ryoku.pipeline_notice", "Usual order: dim, lock, display off, suspend. Ryoku runs each step at its own time, even out of this order.")
                        font.family: ThemeBackend.fontFamily
                        font.pixelSize: rootObj.s(10)
                        color: Qt.alpha(ThemeBackend.subtext0, 0.6)
                    }
                }
            }
        }
    }
