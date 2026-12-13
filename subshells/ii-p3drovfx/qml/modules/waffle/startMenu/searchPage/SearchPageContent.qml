pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import "../../../.."
import "../../../../services"
import "../../../common"
import "../../../common/functions"
import "../../looks"
import "../../../../services/launcherSearch"

BodyRectangle {
    id: root

    property alias context: searchResults.context
    property string searchText: LauncherSearch.query
    property alias currentIndex: searchResults.currentIndex

    ColumnLayout {
        anchors {
            fill: parent
            topMargin: 2
            leftMargin: 24
            rightMargin: 24
        }
        spacing: 12

        TagStrip {
            context: root.context
            Layout.fillWidth: true
            Layout.fillHeight: false
        }

        SearchResults {
            id: searchResults
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }
}
