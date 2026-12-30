import QtQuick
import Ryoku.Ui.Singletons

Column {
    id: opts
    property string widget: ""
    property var config: null
    width: parent ? parent.width : 0
    Toggle { widget: opts.widget; config: opts.config; key: "monday"; label: I18n.tr("Week starts on Monday"); fallback: Qt.locale().firstDayOfWeek === 1 }
}
