pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// The news in the banner's drawer: all that is read, what is special, what
// you kept for later and each place on its own, with a search at the foot; or
// (`mine`) only the sites you gave, with a field for one more: any page's
// address will do. The bell beside the chosen place says whether you are told
// of it (Alerts).
Item {
    id: root

    property bool mine: false
    property string from: ""
    property double seenBefore: 0
    Component.onCompleted: {
        root.seenBefore = News.seenAt;
        if (!root.mine)
            News.seen();
    }
    readonly property bool own: !root.mine && (root.from === "*special" || root.from === "*kept")
    readonly property bool known: root.from === "" || root.own || (root.mine ? News.sites.some(s => s.url === root.from) : News.items.some(i => i.key === root.from))
    readonly property string at: root.known ? root.from : ""
    readonly property bool wording: root.at === "*special"
    readonly property string sought: root.mine || root.wording ? "" : field.text.trim().toLowerCase()
    // What was put by from GitHub is as private as GitHub.
    readonly property var kept: News.kept.filter(i => !Privacy.on || (i.key !== "github" && !/^https:\/\/([\w-]+\.)?github\.com\//.test(i.url ?? "")))
    readonly property var items: {
        const all = root.mine ? News.ofSite(root.at) : root.at === "*special" ? News.special : root.at === "*kept" ? root.kept : News.items.filter(i => root.at === "" || i.key === root.at);
        return root.sought === "" ? all : all.filter(i => root.sought.split(/\s+/).every(w => (i.title + " " + i.about + " " + i.from).toLowerCase().includes(w)));
    }
    // The id of a ready-made feed, for its bell.
    function bellOf(key) {
        const f = News.feeds.find(f => f.url === key);
        return f ? "feed:" + f.id : News.sites.some(s => s.url === key) ? "site:" + key : "";
    }

    PageChips {
        id: chips
        visible: root.mine ? News.sites.length > 0 : News.items.length > 0 || root.kept.length > 0
        width: parent.width
        chosen: root.at
        onPicked: key => {
            root.from = key;
            list.top();
        }
        onDropped: key => News.dropSite(key)
        onRung: key => Alerts.turn(root.wording ? "special" : root.bellOf(key))
        chips: [
            {
                key: "",
                label: I18n.t("nwEvery")
            }
        ].concat(root.mine ? News.sites.map(s => ({
                    key: s.url,
                    icon: News.how(s.url) === "none" ? "warning" : News.how(s.url) === "watched" ? "eye" : "",
                    label: s.name,
                    bell: Alerts.on("site:" + s.url) ? "on" : "off",
                    drop: true
                })) : [
            {
                key: "*special",
                icon: "star",
                label: I18n.t("nwSpecial"),
                count: News.special.filter(i => i.when > root.seenBefore).length,
                mark: News.special.some(i => i.when > root.seenBefore),
                bell: Alerts.on("special") ? "on" : "off"
            },
            {
                key: "*kept",
                icon: "pin",
                label: I18n.t("nwKept"),
                count: root.kept.length
            }
        ].concat(News.items.filter((i, at, all) => all.findIndex(o => o.key === i.key) === at).map(i => ({
                    key: i.key,
                    label: i.from,
                    bell: i.key === "github" ? "" : Alerts.on(root.bellOf(i.key)) ? "on" : "off"
                }))))
    }
    // Your words: what makes something special.
    Flow {
        id: wordy
        visible: root.wording && News.words.length > 0
        y: 42
        width: parent.width
        spacing: 6
        Repeater {
            model: News.words
            delegate: Btn {
                id: word
                required property string modelData
                ends: false
                size: 26
                icon: "x"
                text: word.modelData
                onClicked: News.dropWord(word.modelData)
            }
        }
    }
    PageList {
        id: list
        y: wordy.visible ? wordy.y + wordy.height + 8 : chips.visible ? 42 : 0
        width: parent.width
        height: parent.height - y - 44
        blank: root.sought !== "" ? I18n.t("nwNotFound") : root.at === "*kept" ? I18n.t("nwKeptHint") : root.wording ? I18n.t("nwWordsHint") : root.mine ? News.sites.length === 0 ? I18n.t("meSitesHint") : root.at !== "" && News.how(root.at) === "none" ? I18n.t("meSiteNone") : root.at !== "" && News.how(root.at) === "watched" ? I18n.t("meSiteWatched") : I18n.t(News.busy ? "nwReading" : "nwNone") : I18n.t(News.asked.length === 0 && !News.withGit ? "nwNoFeeds" : News.busy ? "nwReading" : "nwNone")
        rows: root.items.map(i => ({
                    icon: i.key === "github" ? "bell" : "news",
                    pic: Settings.o.newsPics && !Privacy.on ? i.pic ?? "" : "",
                    title: i.title,
                    sub: i.about,
                    meta: i.from + (i.when > 0 ? "   " + GitHub.ago(new Date(i.when).toISOString()) : ""),
                    mark: i.when > root.seenBefore,
                    url: i.url,
                    deeds: i.url === "" ? [] : [
                        {
                            icon: "pin",
                            label: I18n.t(News.keeps(i) ? "nwUnkeep" : "nwKeep"),
                            alert: News.keeps(i),
                            later: i
                        },
                        {
                            icon: "copy",
                            label: I18n.t("meCopyLink"),
                            copy: i.url
                        },
                        {
                            icon: "note",
                            label: I18n.t("meToNotes"),
                            note: i.title + "\n" + i.url
                        }
                    ]
                }))
        onPicked: row => News.open(row.url)
        onDone: deed => {
            if (deed.later)
                News.later(deed.later);
            else if (deed.copy)
                GitHub.copy(deed.copy);
            else if (deed.note) {
                const id = Notes.add();
                if (id === "")
                    return;
                Notes.change(id, {
                    text: deed.note
                });
                Notes.tell("meNoted");
            }
        }
    }
    // A search, a word or an address, by where you are.
    Row {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 8
        Field {
            id: field
            width: add.visible ? 330 : 400
            placeholderText: I18n.t(root.mine ? "meSiteField" : root.wording ? "nwWordField" : "nwSeek")
            onAccepted: if (add.visible)
                add.clicked()
            // A drag here chooses words, and does not carry the widget away.
            HoverHandler {
                onHoveredChanged: News.under = hovered
            }
            Component.onDestruction: News.under = false
        }
        Btn {
            id: add
            visible: root.mine || root.wording
            ends: false
            enabledState: root.wording ? field.text.trim() !== "" : News.valid(field.text) && News.sites.length < News.mostSites
            text: I18n.t("add")
            onClicked: {
                if (root.wording) {
                    if (News.addWord(field.text))
                        field.text = "";
                    return;
                }
                const u = News.addSite(field.text);
                if (u === "")
                    return;
                field.text = "";
                root.from = u;
            }
        }
        GlyphBtn {
            anchors.verticalCenter: parent.verticalCenter
            icon: Settings.o.ntOn ? "bell" : "bellOff"
            alert: Settings.o.ntOn
            label: I18n.t("secHeed")
            onClicked: ShellState.openSettings("desk", "secHeed")
        }
    }
    PageSay {
        anchors.bottomMargin: 44
    }
}
