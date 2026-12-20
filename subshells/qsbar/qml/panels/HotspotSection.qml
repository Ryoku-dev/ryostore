import QtQuick
import Quickshell
import Quickshell.Io
import "../modules"
import Ryoku.Ui.Singletons

// Wi-Fi hotspot: shares the wired connection through the Wi-Fi card with a
// NetworkManager profile named "Hotspot" in AP mode with ipv4.method shared
// (NetworkManager provides NAT and DHCP). User values travel as arguments,
// never inside the script text.
Column {
    id: hs

    required property var theme
    required property real buttonRadius
    property bool panelOpen: false

    spacing: 6

    readonly property string conName: "Hotspot"

    // ── state read from NetworkManager ──
    property bool loaded: false
    property string wdev: ""
    property bool exists: false
    property bool active: false
    property bool activating: false
    property string ssid: ""
    property string psk: ""
    property string band: ""          // "bg" | "a" | "" (auto)
    property string uplink: ""        // connected wired interface
    property string apAddr: ""
    property var clients: []          // [{mac, ip}]

    // ── UI state ──
    property bool busy: false
    property string errorText: ""
    property bool showPsk: false
    property bool editing: false
    property bool showQr: false
    property string editSsid: ""
    property string editPsk: ""
    property string editBand: ""
    property string qrPath: ""

    readonly property bool editValid: editSsid.length > 0 && editSsid.length <= 32
        && editPsk.length >= 8 && editPsk.length <= 63

    function bandLabel(b) {
        return b === "a" ? "5 GHz" : (b === "bg" ? "2.4 GHz" : "Auto")
    }

    function refresh() {
        if (!probe.running)
            probe.running = true
    }

    function run(args) {
        if (busy)
            return
        errorText = ""
        busy = true
        action.command = ["bash", "-c", actionScript, "hotspot"].concat(args)
        action.running = true
    }

    function toggle() {
        if (active || activating)
            run(["down"])
        else
            run(["up", ssid, psk, band])   // empty values: the script uses <hostname>-hotspot and a random key
    }

    function startEdit() {
        editSsid = ssid
        editPsk = psk
        editBand = band
        errorText = ""
        editing = true
        Qt.callLater(function() { ssidInput.forceActiveFocus() })
    }

    function saveEdit() {
        if (!editValid || busy)
            return
        run(["save", editSsid, editPsk, editBand])
    }

    onPanelOpenChanged: {
        if (panelOpen) {
            refresh()
        } else {
            editing = false
            showPsk = false
            showQr = false
        }
    }
    Component.onCompleted: refresh()

    // Poll while the panel is open: live state and clients.
    Timer {
        interval: 3000
        repeat: true
        running: hs.panelOpen
        onTriggered: hs.refresh()
    }

    readonly property string probeScript:
        "CON='" + conName + "'\n" +
        "WDEV=$(nmcli -t -f DEVICE,TYPE device 2>/dev/null | awk -F: '$2==\"wifi\"{print $1; exit}')\n" +
        "printf 'WDEV\\t%s\\n' \"$WDEV\"\n" +
        "UP=$(nmcli -t -f DEVICE,TYPE,STATE device 2>/dev/null | awk -F: '$2==\"ethernet\" && $3==\"connected\"{print $1; exit}')\n" +
        "printf 'UPLINK\\t%s\\n' \"$UP\"\n" +
        "nmcli -t -f NAME connection show 2>/dev/null | grep -qxF \"$CON\" || { echo 'EXISTS\t0'; exit 0; }\n" +
        "echo 'EXISTS\t1'\n" +
        "mapfile -t D < <(nmcli -s --escape no -g 802-11-wireless.ssid,802-11-wireless.band,802-11-wireless-security.psk connection show \"$CON\" 2>/dev/null)\n" +
        "printf 'SSID\\t%s\\nBAND\\t%s\\nPSK\\t%s\\n' \"${D[0]-}\" \"${D[1]-}\" \"${D[2]-}\"\n" +
        "ST=$(nmcli -t -f NAME,STATE connection show --active 2>/dev/null | awk -F: -v c=\"$CON\" '$1==c{print $2; exit}')\n" +
        "printf 'STATE\\t%s\\n' \"$ST\"\n" +
        "[ \"$ST\" = activated ] && [ -n \"$WDEV\" ] || exit 0\n" +
        "printf 'ADDR\\t%s\\n' \"$(ip -o -4 addr show dev \"$WDEV\" | awk '{split($4,a,\"/\"); print a[1]; exit}')\"\n" +
        "iw dev \"$WDEV\" station dump 2>/dev/null | awk '/^Station/{print $2}' | while read -r mac; do\n" +
        "  ipaddr=$(ip neigh show dev \"$WDEV\" 2>/dev/null | awk -v m=\"$mac\" 'tolower($3)==tolower(m) && $1 ~ /\\./ {print $1; exit}')\n" +
        "  printf 'CLIENT\\t%s\\t%s\\n' \"$mac\" \"$ipaddr\"\n" +
        "done\n"

    Process {
        id: probe
        command: ["bash", "-c", hs.probeScript]
        stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
                var lines = text.split("\n")
                var st = "", clients = [], exists = false
                var vals = { SSID: "", BAND: "", PSK: "", ADDR: "", WDEV: "", UPLINK: "" }
                for (var i = 0; i < lines.length; i++) {
                    var f = lines[i].split("\t")
                    if (f[0] === "EXISTS") exists = f[1] === "1"
                    else if (f[0] === "STATE") st = f[1] || ""
                    else if (f[0] === "CLIENT") clients.push({ mac: f[1] || "", ip: f[2] || "" })
                    else if (vals.hasOwnProperty(f[0])) vals[f[0]] = f.slice(1).join("\t")
                }
                hs.wdev = vals.WDEV
                hs.uplink = vals.UPLINK
                hs.exists = exists
                hs.ssid = vals.SSID
                hs.band = vals.BAND
                hs.psk = vals.PSK
                hs.active = st === "activated"
                hs.activating = st === "activating"
                hs.apAddr = hs.active ? vals.ADDR : ""
                hs.clients = hs.active ? clients : []
                hs.loaded = true
            }
        }
    }

    // up <ssid> <psk> <band> | down | save <ssid> <psk> <band>
    readonly property string actionScript:
        "CON='" + conName + "'\n" +
        "WDEV=$(nmcli -t -f DEVICE,TYPE device | awk -F: '$2==\"wifi\"{print $1; exit}')\n" +
        "[ -n \"$WDEV\" ] || { echo 'No Wi-Fi card' >&2; exit 1; }\n" +
        "op=$1; ssid=$2; psk=$3; band=$4\n" +
        "if [ \"$op\" = down ]; then nmcli --wait 15 connection down \"$CON\"; exit $?; fi\n" +
        "[ -n \"$ssid\" ] || ssid=\"$(cat /etc/hostname 2>/dev/null || echo ryoku)-hotspot\"\n" +
        "[ -n \"$psk\" ] || psk=$(LC_ALL=C tr -dc 'A-HJ-NP-Za-km-z2-9' </dev/urandom | head -c 12)\n" +
        "case \"$band\" in a) chan=149 ;; bg) chan=6 ;; *) band=''; chan=0 ;; esac\n" +
        "if nmcli -t -f NAME connection show | grep -qxF \"$CON\"; then\n" +
        "  if [ \"$op\" = save ]; then\n" +
        "    nmcli connection modify \"$CON\" connection.interface-name \"$WDEV\" 802-11-wireless.ssid \"$ssid\" \\\n" +
        "      802-11-wireless.band \"$band\" 802-11-wireless.channel \"$chan\" wifi-sec.psk \"$psk\" || exit 1\n" +
        "  fi\n" +
        "else\n" +
        "  nmcli connection add type wifi ifname \"$WDEV\" con-name \"$CON\" autoconnect no ssid \"$ssid\" \\\n" +
        "    802-11-wireless.mode ap 802-11-wireless.band \"$band\" 802-11-wireless.channel \"$chan\" \\\n" +
        "    ipv4.method shared ipv6.method ignore \\\n" +
        "    wifi-sec.key-mgmt wpa-psk wifi-sec.proto rsn wifi-sec.pairwise ccmp wifi-sec.group ccmp \\\n" +
        "    wifi-sec.psk \"$psk\" >/dev/null || exit 1\n" +
        "fi\n" +
        "active=$(nmcli -t -f NAME connection show --active | grep -cxF \"$CON\")\n" +
        "if [ \"$op\" = up ] || [ \"$active\" -gt 0 ]; then\n" +
        // an AP does not start with the radio off: turn it on and wait for the card
        "  nmcli radio wifi on\n" +
        "  for i in $(seq 20); do\n" +
        "    st=$(nmcli -t -f DEVICE,STATE device | awk -F: -v d=\"$WDEV\" '$1==d{print $2}')\n" +
        "    [ \"$st\" != unavailable ] && break; sleep 0.5\n" +
        "  done\n" +
        "  nmcli --wait 30 connection up \"$CON\" ifname \"$WDEV\" >/dev/null || exit 1\n" +
        "fi\n"

    Process {
        id: action
        stderr: StdioCollector { id: actionErr; waitForEnd: true }
        onExited: function(exitCode) {
            hs.busy = false
            if (exitCode !== 0) {
                var msg = actionErr.text.trim().split("\n")
                var last = msg[msg.length - 1] || ""
                hs.errorText = last !== "" ? last.replace(/^Error: /, "") : I18n.tr("Could not change the hotspot")
            } else {
                hs.editing = false
            }
            hs.refresh()
            settle.restart()
        }
    }
    // NetworkManager takes a moment to go from "activating" to "activated".
    Timer { id: settle; interval: 1500; onTriggered: hs.refresh() }

    // ── QR code to join from a phone ──
    function wifiQrEscape(s) {
        return s.replace(/([\\;,:"])/g, "\\$1")
    }
    function makeQr() {
        if (ssid === "" || psk === "")
            return
        var payload = "WIFI:T:WPA;S:" + wifiQrEscape(ssid) + ";P:" + wifiQrEscape(psk) + ";;"
        var out = (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/ryoku-hotspot-qr.png"
        qrProc.target = out
        qrProc.command = ["qrencode", "-s", "6", "-m", "2", "-o", out, "--", payload]
        qrProc.running = true
    }
    Process {
        id: qrProc
        property string target: ""
        onExited: function(exitCode) {
            if (exitCode === 0) {
                hs.qrPath = ""
                hs.qrPath = "file://" + target + "?" + Date.now()
                hs.showQr = true
            } else {
                hs.errorText = I18n.tr("Could not make the QR code (is qrencode installed?)")
            }
        }
    }

    // ════════════════════ UI ════════════════════

    Item {
        width: parent.width
        height: 24
        UiText {
            anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter
            text: I18n.tr("HOTSPOT")
            color: hs.theme.sumiHi; font.family: hs.theme.mono; font.pixelSize: 10; font.letterSpacing: 1
        }
        Rectangle {
            anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
            width: 50; height: 22; radius: 11
            readonly property bool on: hs.active || hs.activating
            color: on ? hs.theme.fillActive : toggleMa.containsMouse ? hs.theme.fillHover : hs.theme.fillIdle
            border.color: (toggleMa.containsMouse || on) ? hs.theme.seal : hs.theme.sep
            border.width: 1
            opacity: toggleMa.enabled ? 1 : 0.5
            Behavior on color { ColorAnimation { duration: 120 } }
            UiText {
                anchors.centerIn: parent
                text: hs.busy ? "…" : (parent.on ? I18n.tr("ON") : I18n.tr("OFF"))
                color: parent.on ? hs.theme.seal : hs.theme.sumi
                font.family: hs.theme.mono; font.pixelSize: 10; font.weight: Font.Medium
            }
            MouseArea {
                id: toggleMa
                anchors.fill: parent; hoverEnabled: true
                enabled: !hs.busy && hs.wdev !== ""
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: hs.toggle()
            }
        }
    }

    // status line
    UiText {
        width: parent.width
        wrapMode: Text.Wrap
        font.family: hs.theme.mono; font.pixelSize: 10
        color: hs.active ? hs.theme.seal : hs.theme.sumiHi
        text: {
            if (!hs.loaded) return "…"
            if (hs.wdev === "") return I18n.tr("No Wi-Fi card")
            if (hs.activating) return I18n.tr("Starting…")
            if (hs.active) {
                var n = hs.clients.length
                return I18n.tr("Sharing %1 · %2").arg(hs.uplink !== "" ? hs.uplink : I18n.tr("the connection"))
                    .arg((n === 1 ? I18n.tr("%1 device") : I18n.tr("%1 devices")).arg(n))
            }
            if (hs.uplink === "") return I18n.tr("No cable connected: devices will have no internet")
            return I18n.tr("Shares %1 over Wi-Fi (%2 leaves its current network)").arg(hs.uplink).arg(hs.wdev)
        }
    }

    // network details
    Column {
        width: parent.width
        spacing: 4
        visible: hs.exists && !hs.editing

        Row {
            width: parent.width
            UiText { text: I18n.tr("Network"); color: hs.theme.sumiHi; font.family: hs.theme.mono; font.pixelSize: 11; width: parent.width * 0.5 }
            UiText { text: hs.ssid; color: hs.theme.ink; font.family: hs.theme.mono; font.pixelSize: 11; width: parent.width * 0.5; elide: Text.ElideRight }
        }
        Item {
            width: parent.width; height: 16
            UiText { id: pskLbl; anchors.verticalCenter: parent.verticalCenter; text: I18n.tr("Password"); color: hs.theme.sumiHi; font.family: hs.theme.mono; font.pixelSize: 11; width: parent.width * 0.5 }
            UiText {
                anchors.left: pskLbl.right; anchors.right: eye.left; anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                text: hs.showPsk ? hs.psk : "••••••••"
                color: hs.theme.ink; font.family: hs.theme.mono; font.pixelSize: 11; elide: Text.ElideRight
            }
            UiText {
                id: eye
                anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter
                text: hs.showPsk ? I18n.tr("hide") : I18n.tr("show")
                color: eyeMa.containsMouse ? hs.theme.fillPrimaryHover : hs.theme.seal
                font.family: hs.theme.mono; font.pixelSize: 10
                MouseArea { id: eyeMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: hs.showPsk = !hs.showPsk }
            }
        }
        Row {
            width: parent.width
            UiText { text: I18n.tr("Band"); color: hs.theme.sumiHi; font.family: hs.theme.mono; font.pixelSize: 11; width: parent.width * 0.5 }
            UiText { text: hs.bandLabel(hs.band); color: hs.theme.ink; font.family: hs.theme.mono; font.pixelSize: 11 }
        }
        Row {
            width: parent.width
            visible: hs.apAddr !== ""
            UiText { text: I18n.tr("Gateway"); color: hs.theme.sumiHi; font.family: hs.theme.mono; font.pixelSize: 11; width: parent.width * 0.5 }
            UiText { text: hs.apAddr; color: hs.theme.ink; font.family: hs.theme.mono; font.pixelSize: 11 }
        }
    }

    // connected devices
    Column {
        width: parent.width
        spacing: 2
        visible: hs.active && hs.clients.length > 0 && !hs.editing
        Repeater {
            model: hs.clients
            delegate: Row {
                required property var modelData
                width: parent.width
                UiText { text: modelData.ip !== "" ? modelData.ip : I18n.tr("(no IP yet)"); color: hs.theme.ink; font.family: hs.theme.mono; font.pixelSize: 10; width: parent.width * 0.5 }
                UiText { text: modelData.mac; color: hs.theme.sumiHi; font.family: hs.theme.mono; font.pixelSize: 10 }
            }
        }
    }

    // QR
    Item {
        width: parent.width
        height: hs.showQr && !hs.editing ? 168 : 0
        visible: height > 0
        Rectangle {
            anchors.centerIn: parent
            width: 160; height: 160; radius: hs.buttonRadius
            color: "white"
            Image {
                anchors.fill: parent; anchors.margins: 4
                source: hs.qrPath
                smooth: false
                fillMode: Image.PreserveAspectFit
                cache: false
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: hs.showQr = false }
        }
    }

    // actions
    Row {
        width: parent.width
        height: 24
        spacing: 6
        visible: !hs.editing && hs.wdev !== ""
        readonly property bool withQr: hs.exists && hs.psk !== ""
        Rectangle {
            width: parent.withQr ? (parent.width - 6) / 2 : parent.width
            height: parent.height; radius: hs.buttonRadius
            color: cfgMa.containsMouse ? hs.theme.fillHover : hs.theme.fillIdle
            border.color: cfgMa.containsMouse ? hs.theme.seal : hs.theme.sep; border.width: 1
            UiText { anchors.centerIn: parent; text: hs.exists ? I18n.tr("configure") : I18n.tr("set up network"); color: hs.theme.ink; font.family: hs.theme.mono; font.pixelSize: 10 }
            MouseArea { id: cfgMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: hs.startEdit() }
        }
        Rectangle {
            visible: parent.withQr
            width: (parent.width - 6) / 2
            height: parent.height; radius: hs.buttonRadius
            color: qrMa.containsMouse ? hs.theme.fillHover : hs.theme.fillIdle
            border.color: qrMa.containsMouse || hs.showQr ? hs.theme.seal : hs.theme.sep; border.width: 1
            UiText { anchors.centerIn: parent; text: hs.showQr ? I18n.tr("hide QR") : I18n.tr("QR for phone"); color: hs.theme.ink; font.family: hs.theme.mono; font.pixelSize: 10 }
            MouseArea {
                id: qrMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                onClicked: hs.showQr ? (hs.showQr = false) : hs.makeQr()
            }
        }
    }

    // editor
    Rectangle {
        width: parent.width
        height: hs.editing ? editCol.implicitHeight + 16 : 0
        visible: hs.editing
        radius: hs.buttonRadius
        color: hs.theme.fillIdle
        border.color: hs.theme.seal; border.width: 1
        clip: true

        Column {
            id: editCol
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
            spacing: 6

            UiText { text: I18n.tr("Network name"); color: hs.theme.sumiHi; font.family: hs.theme.mono; font.pixelSize: 10 }
            Rectangle {
                width: parent.width; height: 24; radius: hs.buttonRadius
                color: hs.theme.bg
                border.color: ssidInput.activeFocus ? hs.theme.seal : hs.theme.sep; border.width: 1
                TextInput {
                    id: ssidInput
                    anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                    verticalAlignment: TextInput.AlignVCenter
                    text: hs.editSsid
                    maximumLength: 32
                    onTextChanged: hs.editSsid = text
                    color: hs.theme.ink; selectionColor: hs.theme.seal; selectedTextColor: hs.theme.paper
                    font.family: hs.theme.mono; font.pixelSize: 11; clip: true
                    KeyNavigation.tab: pskInput
                    Keys.onPressed: function(e) { if (e.key === Qt.Key_Escape) { hs.editing = false; e.accepted = true } }
                }
            }

            UiText {
                text: I18n.tr("Password (8–63)") + (hs.editPsk.length > 0 && hs.editPsk.length < 8 ? " · " + I18n.tr("too short") : "")
                color: hs.editPsk.length > 0 && hs.editPsk.length < 8 ? hs.theme.seal : hs.theme.sumiHi
                font.family: hs.theme.mono; font.pixelSize: 10
            }
            Rectangle {
                width: parent.width; height: 24; radius: hs.buttonRadius
                color: hs.theme.bg
                border.color: pskInput.activeFocus ? hs.theme.seal : hs.theme.sep; border.width: 1
                TextInput {
                    id: pskInput
                    anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                    verticalAlignment: TextInput.AlignVCenter
                    text: hs.editPsk
                    maximumLength: 63
                    onTextChanged: hs.editPsk = text
                    color: hs.theme.ink; selectionColor: hs.theme.seal; selectedTextColor: hs.theme.paper
                    font.family: hs.theme.mono; font.pixelSize: 11; clip: true
                    Keys.onPressed: function(e) {
                        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { hs.saveEdit(); e.accepted = true }
                        else if (e.key === Qt.Key_Escape) { hs.editing = false; e.accepted = true }
                    }
                }
            }

            UiText { text: I18n.tr("Band"); color: hs.theme.sumiHi; font.family: hs.theme.mono; font.pixelSize: 10 }
            Row {
                width: parent.width; height: 24; spacing: 6
                Repeater {
                    model: [ { v: "", l: "Auto" }, { v: "bg", l: "2.4 GHz" }, { v: "a", l: "5 GHz" } ]
                    delegate: Rectangle {
                        required property var modelData
                        width: (parent.width - 12) / 3; height: parent.height; radius: hs.buttonRadius
                        readonly property bool sel: hs.editBand === modelData.v
                        color: sel ? hs.theme.fillActive : bandMa.containsMouse ? hs.theme.fillHover : hs.theme.bg
                        border.color: sel || bandMa.containsMouse ? hs.theme.seal : hs.theme.sep; border.width: 1
                        UiText { anchors.centerIn: parent; text: modelData.l; color: parent.sel ? hs.theme.seal : hs.theme.ink; font.family: hs.theme.mono; font.pixelSize: 10 }
                        MouseArea { id: bandMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: hs.editBand = modelData.v }
                    }
                }
            }
            UiText {
                width: parent.width; wrapMode: Text.Wrap
                visible: hs.editBand === "a"
                text: I18n.tr("5 GHz uses channel 149; if your phone cannot see it, switch back to 2.4 GHz.")
                color: hs.theme.sumiHi; font.family: hs.theme.mono; font.pixelSize: 9
            }

            Row {
                width: parent.width; height: 22; spacing: 6
                Rectangle {
                    width: (parent.width - 6) / 2; height: parent.height; radius: hs.buttonRadius
                    color: saveMa.enabled ? (saveMa.containsMouse ? hs.theme.fillPrimaryHover : hs.theme.seal) : hs.theme.fillIdle
                    border.color: saveMa.enabled ? hs.theme.seal : hs.theme.sep; border.width: 1
                    UiText { anchors.centerIn: parent; text: hs.busy ? I18n.tr("saving…") : I18n.tr("save"); color: saveMa.enabled ? hs.theme.paper : hs.theme.sumi; font.family: hs.theme.mono; font.pixelSize: 10 }
                    MouseArea { id: saveMa; anchors.fill: parent; enabled: hs.editValid && !hs.busy; hoverEnabled: true; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: hs.saveEdit() }
                }
                Rectangle {
                    width: (parent.width - 6) / 2; height: parent.height; radius: hs.buttonRadius
                    color: cancelMa.containsMouse ? hs.theme.fillHover : hs.theme.fillIdle
                    border.color: cancelMa.containsMouse ? hs.theme.seal : hs.theme.sep; border.width: 1
                    UiText { anchors.centerIn: parent; text: I18n.tr("cancel"); color: cancelMa.containsMouse ? hs.theme.seal : hs.theme.sumi; font.family: hs.theme.mono; font.pixelSize: 10 }
                    MouseArea { id: cancelMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: hs.editing = false }
                }
            }
        }
    }

    UiText {
        width: parent.width
        visible: hs.errorText !== ""
        text: hs.errorText
        wrapMode: Text.Wrap
        color: hs.theme.seal
        font.family: hs.theme.mono; font.pixelSize: 10
    }
}
