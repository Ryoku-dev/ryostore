pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import Ryoku.PluginKit.Singletons

Item {
    id: root
    property var pluginApi
    property string density: "full"
    property real s: 1
    property real widthBudget: 340
    property bool active: false
    property string searchText: ""
    property string categoryFilter: "all"
    readonly property var service: pluginApi ? pluginApi.mainInstance : null
    readonly property string monoFont: "JetBrainsMono Nerd Font Mono"
    readonly property var categories: [
        { id: "all", label: "All", tip: "All file types" },
        { id: "docs", label: "Docs", tip: "Documents and spreadsheets" },
        { id: "images", label: "Imgs", tip: "Images" },
        { id: "media", label: "Media", tip: "Audio and video" },
        { id: "archives", label: "Arch", tip: "Archives and disk images" },
        { id: "other", label: "Other", tip: "Everything else" }
    ]

    function formatSize(bytes) {
        const n = Number(bytes || 0);
        if (n < 1024) return n + " B";
        if (n < 1024 * 1024) return (n / 1024).toFixed(0) + " KB";
        if (n < 1024 * 1024 * 1024) return (n / 1024 / 1024).toFixed(1) + " MB";
        return (n / 1024 / 1024 / 1024).toFixed(1) + " GB";
    }

    function timeAgo(epoch) {
        const minutes = Math.max(0, Math.floor(Date.now() / 1000 - Number(epoch || 0)) / 60);
        if (minutes < 1) return "just now";
        if (minutes < 60) return Math.floor(minutes) + "m ago";
        const hours = Math.floor(minutes / 60);
        if (hours < 24) return hours + "h ago";
        const days = Math.floor(hours / 24);
        return days < 7 ? days + "d ago" : new Date(Number(epoch) * 1000).toLocaleDateString();
    }

    function categoryOf(name) {
        const ext = String(name || "").split(".").pop().toLowerCase();
        if (["png", "jpg", "jpeg", "gif", "webp", "svg", "bmp", "avif", "heic", "ico"].includes(ext))
            return "images";
        if (["pdf", "txt", "md", "doc", "docx", "xls", "xlsx", "ppt", "pptx", "csv", "odt", "ods", "odp", "rtf", "epub"].includes(ext))
            return "docs";
        if (["zip", "tar", "gz", "xz", "7z", "rar", "bz2", "tgz", "zst", "iso"].includes(ext))
            return "archives";
        if (["mp4", "mkv", "webm", "mov", "avi", "mp3", "wav", "flac", "ogg", "m4a", "opus"].includes(ext))
            return "media";
        return "other";
    }

    function glyphFor(category) {
        switch (category) {
        case "images": return "\u25a3";
        case "docs": return "\u2630";
        case "media": return "\u25b6";
        case "archives": return "\u25a6";
        default: return "\u2193";
        }
    }

    function sortLabel() {
        switch (root.service ? root.service.sortBy : "newest") {
        case "oldest": return "Oldest first";
        case "name": return "Name A–Z";
        case "largest": return "Largest first";
        case "smallest": return "Smallest first";
        default: return "Newest first";
        }
    }

    function compareItems(a, b) {
        const left = a && typeof a === "object" ? a : {};
        const right = b && typeof b === "object" ? b : {};
        const byName = String(left.name || "").toLowerCase().localeCompare(
            String(right.name || "").toLowerCase()
        );
        switch (root.service ? root.service.sortBy : "newest") {
        case "oldest": return Number(left.modified || 0) - Number(right.modified || 0) || byName;
        case "name": return byName;
        case "largest": return Number(right.size || 0) - Number(left.size || 0) || byName;
        case "smallest": return Number(left.size || 0) - Number(right.size || 0) || byName;
        default: return Number(right.modified || 0) - Number(left.modified || 0) || byName;
        }
    }

    // Filtering and sorting happen in the view on data the helper already
    // bounded; no setting is ever interpolated into a command line.
    readonly property var visibleItems: {
        const source = root.service && Array.isArray(root.service.items) ? root.service.items : [];
        const needle = root.searchText.trim().toLowerCase();
        const filter = root.categoryFilter;
        const matched = source.filter(item => {
            if (!item || typeof item !== "object" || typeof item.name !== "string")
                return false;
            if (needle && item.name.toLowerCase().indexOf(needle) === -1)
                return false;
            return filter === "all" || root.categoryOf(item.name) === filter;
        });
        matched.sort((a, b) => root.compareItems(a, b));
        const limit = root.service ? root.service.limit : 10;
        return matched.slice(0, limit);
    }

    function refreshIfOpen() {
        if (root.active)
            openRefresh.restart()
    }

    onActiveChanged: refreshIfOpen()
    onServiceChanged: refreshIfOpen()
    onPluginApiChanged: refreshIfOpen()
    Component.onCompleted: refreshIfOpen()

    Timer {
        id: openRefresh
        interval: 0
        onTriggered: if (root.active && root.service) root.service.refresh()
    }

    Timer {
        interval: 5000
        repeat: true
        running: root.active && root.service !== null
        onTriggered: if (root.service) root.service.refresh()
    }

    implicitWidth: root.widthBudget
    implicitHeight: column.implicitHeight + 24 * root.s

    Column {
        id: column
        x: 14 * root.s
        y: 12 * root.s
        width: root.width - 28 * root.s
        spacing: 9 * root.s

        Row {
            width: parent.width
            spacing: 8 * root.s
            Column {
                width: parent.width - refreshButton.width - parent.spacing
                spacing: 2 * root.s
                Text {
                    text: "RECENT DOWNLOADS"
                    color: Theme.bright
                    font.family: root.monoFont
                    font.pixelSize: 14 * root.s
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    text: root.service && root.service.downloadDir ? root.service.downloadDir : "Your Downloads folder"
                    color: Theme.dim
                    font.family: root.monoFont
                    font.pixelSize: 10 * root.s
                    elide: Text.ElideMiddle
                    textFormat: Text.PlainText
                }
            }
            Rectangle {
                id: refreshButton
                width: 27 * root.s
                height: width
                radius: Theme.radius
                color: refreshArea.containsMouse ? Theme.accent : Theme.cardTop
                Text {
                    anchors.centerIn: parent
                    text: "\u21bb"
                    color: refreshArea.containsMouse ? Theme.cardBot : Theme.bright
                    font.family: root.monoFont
                    font.pixelSize: 15 * root.s
                }
                MouseArea {
                    id: refreshArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: if (root.service) root.service.refresh()
                }
                ToolTip.visible: refreshArea.containsMouse
                ToolTip.text: "Refresh"
            }
        }

        Rectangle { width: parent.width; height: 1; color: Theme.hair }

        TextField {
            id: searchField
            width: parent.width
            height: 26 * root.s
            placeholderText: "Filter by file name…"
            placeholderTextColor: Theme.dim
            color: Theme.bright
            font.family: root.monoFont
            font.pixelSize: 10 * root.s
            leftPadding: 8 * root.s
            rightPadding: 8 * root.s
            selectByMouse: true
            background: Rectangle {
                color: Theme.cardTop
                radius: Theme.radius
            }
            onTextChanged: root.searchText = text
        }

        Row {
            id: chipRow
            width: parent.width
            spacing: 4 * root.s
            Repeater {
                model: root.categories
                delegate: Rectangle {
                    required property var modelData
                    property bool selected: root.categoryFilter === modelData.id
                    width: (chipRow.width - 5 * chipRow.spacing) / 6
                    height: 22 * root.s
                    radius: Theme.radius
                    color: selected ? Theme.accent : Theme.cardTop
                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        color: parent.selected ? Theme.cardBot : Theme.dim
                        font.family: root.monoFont
                        font.pixelSize: 9 * root.s
                        textFormat: Text.PlainText
                    }
                    MouseArea {
                        id: chipArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.categoryFilter = modelData.id
                    }
                    ToolTip.visible: chipArea.containsMouse
                    ToolTip.text: modelData.tip
                }
            }
        }

        ListView {
            id: downloads
            width: parent.width
            height: Math.min(contentHeight, 6 * 42 * root.s)
            clip: true
            spacing: 2 * root.s
            model: root.visibleItems

            delegate: Rectangle {
                required property var modelData
                width: downloads.width
                height: 40 * root.s
                radius: Theme.radius
                color: rowArea.containsMouse ? Theme.cardTop : "transparent"

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 8 * root.s
                    anchors.rightMargin: 8 * root.s
                    spacing: 9 * root.s
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.glyphFor(root.categoryOf(modelData.name))
                        color: Theme.accent
                        font.family: root.monoFont
                        font.pixelSize: 14 * root.s
                        textFormat: Text.PlainText
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 38 * root.s
                        spacing: 2 * root.s
                        Text {
                            width: parent.width
                            text: typeof modelData.name === "string" ? modelData.name : "Downloaded file"
                            color: Theme.bright
                            font.family: root.monoFont
                            font.pixelSize: 11 * root.s
                            elide: Text.ElideMiddle
                            textFormat: Text.PlainText
                        }
                        Text {
                            text: root.formatSize(modelData.size) + "  ·  " + root.timeAgo(modelData.modified)
                            color: Theme.dim
                            font.family: root.monoFont
                            font.pixelSize: 9 * root.s
                        }
                    }
                }

                MouseArea {
                    id: rowArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: if (root.service) root.service.openFile(modelData.path)
                    ToolTip.visible: containsMouse
                    ToolTip.text: typeof modelData.path === "string" ? modelData.path : ""
                    ToolTip.delay: 500
                }
            }

            Text {
                anchors.centerIn: parent
                width: parent.width - 16 * root.s
                visible: downloads.count === 0
                text: root.service && root.service.error ? root.service.error
                    : (root.service && root.service.refreshing ? "Looking for recent files…"
                    : ((root.searchText.length > 0 || root.categoryFilter !== "all") ? "No matching downloads" : "No recent downloads"))
                color: Theme.dim
                font.family: root.monoFont
                font.pixelSize: 11 * root.s
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                textFormat: Text.PlainText
            }
        }

        Text {
            width: parent.width
            text: root.visibleItems.length + " of " + (root.service ? root.service.count : 0)
                + " files"
                + (root.service && root.service.truncated
                    ? "  ·  scan capped at " + root.service.scanCap : "")
                + "  ·  " + root.sortLabel()
            color: Theme.dim
            font.family: root.monoFont
            font.pixelSize: 9 * root.s
            elide: Text.ElideRight
            textFormat: Text.PlainText
        }

        Rectangle {
            width: parent.width
            height: 32 * root.s
            radius: Theme.radius
            color: folderArea.containsMouse ? Theme.accent : Theme.cardTop
            Text {
                anchors.centerIn: parent
                text: "Open Downloads folder"
                color: folderArea.containsMouse ? Theme.cardBot : Theme.bright
                font.family: root.monoFont
                font.pixelSize: 10 * root.s
            }
            MouseArea {
                id: folderArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: if (root.service) root.service.openFolder()
            }
        }
    }
}
