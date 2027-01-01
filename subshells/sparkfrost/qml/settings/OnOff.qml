import QtQuick
import "../common"

// On or off, in words.
Seg {
    label: ""
    options: [
        {
            label: I18n.t("on"),
            value: true
        },
        {
            label: I18n.t("off"),
            value: false
        }
    ]
}
