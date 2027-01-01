pragma ComponentBehavior: Bound

import QtQuick
import "../common"
import "../services"

// What comes out from under the banner: a page, and on the portrait's two
// sides the buttons to the others.
Item {
    id: root

    property string page: "notes"
    property bool flipped: false
    property real face: 52
    property bool live: true
    signal picked(string page)
    signal shut
    Keys.onEscapePressed: root.shut()

    CardTabs {
        id: tabs
        x: 16
        y: root.flipped ? parent.height - height - 2 : 8
        width: parent.width - 32
        apart: 2 * root.face + 36
        open: root.page
        onPicked: key => {
            if (key === root.page)
                root.shut();
            else
                root.picked(key);
        }
        tabs: [
            {
                key: "notes",
                icon: "note",
                label: I18n.t("me_notes"),
                count: Notes.all.length
            },
            {
                key: "news",
                icon: "news",
                label: I18n.t("me_news"),
                count: News.fresh,
                mark: News.fresh > 0
            },
            {
                key: "git",
                icon: "pull",
                label: "GitHub",
                count: Privacy.on ? 0 : GitHub.yours.length,
                mark: GitHub.yours.some(i => i.why !== "given")
            },
            {
                key: "sites",
                icon: "globe",
                label: I18n.t("me_sites"),
                count: News.sites.length
            }
        ]
    }
    Loader {
        id: leaf
        x: 16
        y: root.flipped ? 14 : 70
        width: parent.width - 32
        height: parent.height - 84
        sourceComponent: root.page === "news" ? news : root.page === "git" ? git : root.page === "sites" ? sites : notes
        // The next page comes up in place.
        onLoaded: if (Theme.k > 0 && root.live)
            rise.restart()
        transform: Translate {
            id: lift
        }
        ParallelAnimation {
            id: rise
            NumberAnimation {
                target: leaf
                property: "opacity"
                from: 0
                to: 1
                duration: Math.max(1, Theme.t200)
            }
            NumberAnimation {
                target: lift
                property: "y"
                from: root.flipped ? -10 : 10
                to: 0
                duration: Math.max(1, Theme.t300)
                easing.type: Easing.OutCubic
            }
        }
    }
    Component {
        id: notes
        NotesPage {}
    }
    Component {
        id: news
        NewsPage {}
    }
    Component {
        id: sites
        NewsPage {
            mine: true
        }
    }
    Component {
        id: git
        GitPage {}
    }
}
