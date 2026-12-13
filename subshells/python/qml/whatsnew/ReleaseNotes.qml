import QtQuick
import "../"

Item {
    id: root

    // Ryoku: this item's own release notes for WhatsNew.release (Python 1.5.0), in place
    // of Serpantinum's notes for its 2.6.4 release.
    readonly property var notes: [
        I18n.t("whatsnew.notes.python_presets", "Save your setup as a preset (settings, desktop faces, lock screen layout and wallpaper) and apply it again from Settings › General › Presets"),
        I18n.t("whatsnew.notes.python_community", "Community presets: browse them on the website, then install one from its link or a shared file"),
        I18n.t("whatsnew.notes.python_app_theming", "Settings › Theme › App theming shows which apps follow your colours and switches each one through Ryoku"),
        I18n.t("whatsnew.notes.python_welcome", "A welcome animation plays the first time Python is applied"),
        I18n.t("whatsnew.notes.python_whats_new", "This window shows what each Python update brings, and opens again from Settings › About")
    ]

    implicitHeight: notesColumn.implicitHeight

    Column {
        id: notesColumn
        width: parent.width
        spacing: Scaler.s(10)

        Repeater {
            model: root.notes

            delegate: Row {
                required property string modelData
                width: notesColumn.width
                spacing: Scaler.s(10)
                layoutDirection: I18n.rtl ? Qt.RightToLeft : Qt.LeftToRight

                Rectangle {
                    y: Scaler.s(7)
                    width: Scaler.s(6)
                    height: Scaler.s(6)
                    radius: width / 2
                    color: ThemeBackend.mauve
                }

                Text {
                    width: parent.width - Scaler.s(16)
                    text: modelData
                    color: ThemeBackend.text
                    font.family: ThemeBackend.fontFamily
                    font.pixelSize: Scaler.s(14)
                    wrapMode: Text.WordWrap
                    horizontalAlignment: I18n.rtl ? Text.AlignRight : Text.AlignLeft
                }
            }
        }
    }
}
