import QtQuick
import Quickshell
import "../common"

// A path field for an image (a path or a link can be typed or pasted), with
// a button that opens the picture browser right in the settings
// (PictureBrowser): pictures and GIFs from the computer as thumbnails. When
// it is used outside the settings card, it falls back to the system's file
// window (zenity or kdialog), with the settings stepping aside meanwhile.
Row {
    id: root

    property string value: ""
    property string placeholder: ""

    signal picked(string path)

    spacing: 8

    // The settings card that holds the browser, found up the parents.
    function host() {
        let p = root.parent;
        while (p && typeof p.browsePictures !== "function")
            p = p.parent;
        return p;
    }

    Field {
        id: field
        secret: true
        width: 250
        text: root.value
        placeholderText: root.placeholder
        onEditingFinished: {
            const path = field.text.trim().replace(/^~(?=\/)/, Quickshell.env("HOME") ?? "~");
            if (path !== root.value)
                root.picked(path);
        }
    }
    Btn {
        ends: false
        text: I18n.t("choose")
        icon: "image"
        onClicked: {
            const card = root.host();
            if (card) {
                card.browsePictures(path => root.picked(path));
                return;
            }
            ShellState.settingsAside = true;
            dialog.run(["sh", "-c", 'dir="$HOME/Pictures"; [ -d "$HOME/Imagini" ] && dir="$HOME/Imagini"; [ -d "$dir" ] || dir="$HOME"; ' + 'if command -v zenity >/dev/null; then zenity --file-selection --title="$1" --filename="$dir/" --file-filter="$2 | *.png *.jpg *.jpeg *.webp *.gif *.PNG *.JPG *.JPEG *.WEBP *.GIF"; ' + 'elif command -v kdialog >/dev/null; then kdialog --title "$1" --getopenfilename "$dir" "image/png image/jpeg image/webp image/gif"; fi', "sh", I18n.t("chooseImage"), I18n.t("images")], out => {
                ShellState.settingsAside = false;
                const path = String(out).trim();
                if (path !== "")
                    root.picked(path);
            });
        }
    }
    Cmd {
        id: dialog
    }
}
