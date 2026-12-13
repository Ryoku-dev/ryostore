pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import inir
import inir.services
import inir.modules.common
import inir.modules.common.functions
import inir.modules.common.widgets
import inir.modules.ii.overlay
import Ryoku.Ui.Singletons

// MangoHud's frame cap: the cap in large with its frame time, and the display's own rate.
// Ryoku: the cap lives in MangoHud's own config (~/.config/MangoHud/MangoHud.conf), another app's file outside the
// user's Ryoku space, and Ryoku has no seam that writes it. So the tool reads the cap and shows it, and the change
// control opens Ryoku Settings' Game bar page (the closest Ryoku page; it has no frame-cap control of its own) instead
// of iNiR's in-place editor (type, step, wheel, preset caps), which wrote the file directly. The `command -v mangohud`
// probe is gone too: no file, or no fps_limit line, reads as uncapped.
StyledOverlayWidget {
    id: root
    resizable: false

    readonly property string confPath: Directories.configPath + "/MangoHud/MangoHud.conf"
    // -1 until the file is read; 0 means no cap.
    property int limit: -1
    readonly property int shown: Math.max(0, root.limit)

    // The focused output's rate, from the window-manager seam's mode ("WxH@Hz") when it carries one.
    readonly property int refreshHz: {
        const name = String(Wm.focusedOutput ?? "")
        const out = Array.from(Wm.outputs ?? []).find(o => String(o?.name ?? "") === name)
        const m = /@([0-9.]+)/.exec(String(out?.mode ?? ""))
        return m ? Math.round(Number(m[1])) : 0
    }

    // The last uncommented fps_limit line: its values and where it sits.
    function parse(text: string): var {
        const lines = text.split("\n")
        for (let i = lines.length - 1; i >= 0; i--) {
            const m = /^\s*fps_limit\s*=\s*([0-9,\s]*)$/.exec(lines[i])
            if (!m) continue
            const values = m[1].split(",").map(v => parseInt(v.trim())).filter(v => !isNaN(v))
            return { index: i, values: values.length > 0 ? values : [0] }
        }
        return null
    }

    function openSettings(): void {
        GlobalStates.overlayOpen = false
        Spawn.run(["ryoku-shell", "hub", "open", "game-bar"])
    }

    // Read only: watched, never written.
    FileView {
        id: conf
        path: root.confPath
        watchChanges: true
        printErrors: false
        onFileChanged: conf.reload()
        onLoaded: {
            const found = root.parse(conf.text())
            root.limit = found ? found.values[0] : 0
        }
        onLoadFailed: error => root.limit = 0
    }

    contentItem: Item {
        anchors.fill: parent
        implicitWidth: Math.round(300 * root.d)
        implicitHeight: column.implicitHeight

        ColumnLayout {
            id: column
            anchors.fill: parent
            spacing: Math.round(10 * root.d)

            // The cap itself, with its frame time.
            RowLayout {
                Layout.fillWidth: true
                spacing: Math.round(6 * root.d)

                Item {
                    Layout.fillWidth: true
                    implicitHeight: figure.implicitHeight + caption.implicitHeight

                    Row {
                        id: figure
                        spacing: Math.round(6 * root.d)
                        StyledText {
                            id: value
                            visible: root.shown > 0
                            text: String(root.shown)
                            color: OverlayLook.colOnLayer1
                            font.family: OverlayLook.fontNumbers
                            font.features: ({ "tnum": 1 })
                            font.pixelSize: Math.round(OverlayLook.typeFigure * 1.3)
                            font.weight: Font.DemiBold
                            Accessible.name: Translation.tr("FPS limit")
                        }
                        StyledText {
                            anchors.baseline: value.visible ? value.baseline : undefined
                            text: root.shown > 0 ? Translation.tr("fps") : Translation.tr("Uncapped")
                            color: root.shown > 0 ? OverlayLook.colSubtext : OverlayLook.colOnLayer1
                            font.family: root.shown > 0 ? OverlayLook.fontMain : OverlayLook.fontNumbers
                            font.pixelSize: root.shown > 0 ? OverlayLook.typeLabel : Math.round(OverlayLook.typeFigure * 1.3)
                            font.weight: root.shown > 0 ? Font.Medium : Font.DemiBold
                        }
                    }
                    StyledText {
                        id: caption
                        anchors.top: figure.bottom
                        text: root.shown > 0 ? Translation.tr("%1 ms per frame").arg((1000 / root.shown).toFixed(1))
                            : Translation.tr("Games run as fast as they can")
                        color: OverlayLook.colSubtext
                        font.family: OverlayLook.fontMain
                        font.pixelSize: OverlayLook.typeMeta
                    }
                }

                OverlayButton {
                    Layout.alignment: Qt.AlignVCenter
                    filled: true
                    glyph: "tune"
                    label: Translation.tr("Change")
                    tip: Translation.tr("Open Ryoku Settings › Game bar")
                    onClicked: root.openSettings()
                }
            }

            StyledText {
                Layout.fillWidth: true
                Layout.topMargin: Math.round(2 * root.d)
                elide: Text.ElideRight
                text: root.refreshHz > 0 ? Translation.tr("Display %1 Hz · games run with MangoHud").arg(root.refreshHz)
                    : Translation.tr("Applies to games run with MangoHud")
                color: OverlayLook.colFaint
                font.family: OverlayLook.fontMain
                font.pixelSize: OverlayLook.typeFootnote
            }
        }
    }
}
