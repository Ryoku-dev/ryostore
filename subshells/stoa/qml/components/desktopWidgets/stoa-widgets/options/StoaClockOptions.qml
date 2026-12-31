import QtQuick
import Ryoku.Ui.Singletons

Column {
    id: opts
    property string widget: ""
    property var config: null
    width: parent ? parent.width : 0
    Toggle { widget: opts.widget; config: opts.config; key: "date"; label: I18n.tr("Date"); fallback: true }
    Toggle { widget: opts.widget; config: opts.config; key: "paper"; label: I18n.tr("Sheet behind it"); fallback: true }
}
