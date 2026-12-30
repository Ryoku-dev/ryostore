import QtQuick
import Ryoku.Ui.Singletons

Column {
    id: opts
    property string widget: ""
    property var config: null
    width: parent ? parent.width : 0
    Toggle { widget: opts.widget; config: opts.config; key: "forecast"; label: I18n.tr("Three-day forecast"); fallback: true }
}
