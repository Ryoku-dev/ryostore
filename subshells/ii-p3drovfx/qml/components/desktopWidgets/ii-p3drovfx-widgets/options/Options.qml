pragma ComponentBehavior: Bound
import QtQuick
import "../../../../modules/common"
import "../../../../modules/ii/background/widgets"

// The shared options page for every ii face (docs/shells.md, Desktop widgets):
// the face's own upstream Settings page, resolved through WidgetsRegistry's
// `configPage`, rendered headerless at its full height so Ryoku's inspector
// owns the scrolling. Every control writes the item's Config, the store the
// face reads. The set-wide colour scheme and see-through switches live on the
// same upstream pages, so this page adds no controls of its own.
Column {
    id: opts

    property string widget: ""
    property string faceId: ""
    property var config: null

    // Open on the face's own settings, and leave its row controls room.
    readonly property bool openFirst: opts.pageUrl.toString().length > 0
    readonly property int preferredWidth: 520

    readonly property var metadata: opts.faceId.length > 0 ? WidgetsRegistry.getWidgetMetadata(opts.faceId) : null
    readonly property string configPage: String(opts.metadata?.configPage ?? "")
    readonly property url pageUrl: opts.configPage.length > 0
        ? Qt.resolvedUrl("../../../../modules/settings/configs/" + opts.configPage) : ""

    width: parent ? parent.width : 0

    // One section header named after the face, so the inspector shows one tab.
    Item {
        readonly property bool ryoSection: true
        readonly property string label: String(opts.metadata?.name ?? "")
        readonly property string gloss: ""
        width: opts.width
        height: 0
        visible: opts.pageUrl.toString().length > 0
    }

    Loader {
        id: pageLoader
        width: opts.width
        active: Config.ready && opts.pageUrl.toString().length > 0
        source: opts.pageUrl
        height: item && item.flickable ? Math.max(64, item.flickable.contentHeight) : 0
        onLoaded: {
            if (item.hasOwnProperty("headerVisible"))
                item.headerVisible = false;
            if (item.hasOwnProperty("bottomContentPadding"))
                item.bottomContentPadding = 8;
        }
    }

    Binding {
        target: pageLoader.item
        property: "widgetId"
        value: opts.faceId
        when: pageLoader.item !== null && pageLoader.item.hasOwnProperty("widgetId")
    }
}
