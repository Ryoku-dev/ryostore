pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// What you are told of, kind by kind: no, a card, or a card with a sound.
Column {
    id: root

    spacing: 4
    topPadding: 10
    bottomPadding: 10

    readonly property var groups: [
        {
            name: "GitHub",
            icon: "pull",
            note: GitHub.way === "gh" ? "" : I18n.t("ntNeedsLink"),
            list: Alerts.gitKinds.map(k => ({
                        key: k,
                        label: I18n.t("nt_" + k)
                    }))
        },
        {
            name: I18n.t("me_news"),
            icon: "news",
            note: "",
            list: [
                {
                    key: "special",
                    label: I18n.t("nt_special")
                }
            ].concat(News.feeds.filter(f => f.url !== "" && Settings.o.newsFrom.includes(f.id)).map(f => ({
                        key: "feed:" + f.id,
                        label: I18n.t("nt_all").replace("%1", f.name)
                    })))
        },
        {
            name: I18n.t("me_sites"),
            icon: "globe",
            note: News.sites.length === 0 ? I18n.t("ntNoSites") : "",
            list: News.sites.map(s => ({
                        key: "site:" + s.url,
                        label: s.name
                    }))
        }
    ]
    Repeater {
        model: root.groups
        delegate: Column {
            id: group
            required property var modelData
            required property int index
            width: root.width
            topPadding: group.index > 0 ? 12 : 0
            Row {
                spacing: 8
                height: 28
                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: group.modelData.icon
                    size: 16
                    color: Theme.gold
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: group.modelData.name
                    weight: Font.DemiBold
                    color: Theme.gold
                }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: group.modelData.note
                    font.pixelSize: 13
                    color: Theme.text3
                }
            }
            Repeater {
                model: group.modelData.list
                delegate: Item {
                    id: kind
                    required property var modelData
                    width: root.width
                    height: 40
                    Txt {
                        x: 24
                        width: parent.width - 24 - how.width - 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: kind.modelData.label
                        color: Alerts.mode(kind.modelData.key) > 0 ? Theme.text1 : Theme.text2
                    }
                    Seg {
                        id: how
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        label: kind.modelData.label
                        options: ["ntNo", "ntCard", "ntLoud"].map((k, i) => ({
                                    label: I18n.t(k),
                                    value: i
                                }))
                        current: Alerts.mode(kind.modelData.key)
                        onPicked: v => Alerts.set(kind.modelData.key, v)
                    }
                }
            }
        }
    }
}
