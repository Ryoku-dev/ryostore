import QtQuick
import "../common"
import "../services"

// What GitHub's drawer lists on each of its pages, as rows for WidgetRow, and
// what is done with one: for its own card and for the banner's.
QtObject {
    id: root

    property string page: ""
    readonly property string blank: GitHub.error !== "" && !GitHub.ready ? I18n.t("ghOffline") : I18n.t("ghNone_" + (root.page || "projects"))
    readonly property var pages: [
        {
            key: "go",
            icon: "bolt",
            label: I18n.t("gh_go")
        },
        {
            key: "you",
            icon: "eye",
            label: I18n.t("gh_you"),
            count: GitHub.yours.length,
            mark: GitHub.yours.some(i => i.why !== "given")
        },
        {
            key: "projects",
            icon: "folder",
            label: I18n.t("gh_projects")
        },
        {
            key: "asks",
            icon: "pull",
            label: I18n.t("gh_asks"),
            count: GitHub.askCount
        },
        {
            key: "issues",
            icon: "issue",
            label: I18n.t("gh_issues"),
            count: GitHub.issueCount
        },
        {
            key: "news",
            icon: "bell",
            label: I18n.t("gh_news"),
            count: GitHub.news.length,
            most: 30
        }
    ].filter(t => GitHub.way === "gh" || t.key !== "you" && t.key !== "news")
    readonly property var icons: ({
            pull: "pull",
            review: "eye",
            issue: "issue",
            release: "star",
            check: "check",
            note: "bell"
        })
    readonly property var whys: ({
            review: "ghWaitsYou",
            back: "ghBack",
            failed: "ghFailedChecks",
            ready: "ghReady",
            broken: "ghBroken",
            given: "ghGiven"
        })
    readonly property var rows: root.page === "" ? [] : root.page === "go" ? GitHub.doors.map(d => ({
                icon: d.icon,
                title: d.label,
                sub: d.url.replace(/^https:\/\//, ""),
                url: d.url
            })) : root.page === "projects" ? GitHub.repos.map(r => ({
                icon: r.hidden ? "lock" : "folder",
                title: r.name,
                sub: [r.tongue, r.about].filter(s => s !== "").join("  "),
                tint: r.tint,
                state: r.checks ?? "",
                meta: [r.stars > 0 ? "★ " + root.brief(r.stars) : "", GitHub.ago(r.when)].filter(s => s !== "").join("   "),
                url: r.url,
                deeds: r.url === "" ? [] : [root.deed("issue", "gh_issues", r.url + "/issues", r.issues), root.deed("pull", "gh_asks", r.url + "/pulls", r.asks), root.deed("play", "ghActions", r.url + "/actions", 0, r.checks === "bad"), {
                        icon: "copy",
                        label: I18n.t("ghClone"),
                        copy: r.url + ".git"
                    }]
            })) : (root.page === "you" ? GitHub.yours : root.page === "asks" ? GitHub.asks : root.page === "issues" ? GitHub.issues : root.page === "news" ? GitHub.news : []).map(i => ({
                icon: i.kind === "check" && i.why === "broken" ? "warning" : root.icons[i.kind] ?? "bell",
                title: i.title,
                sub: root.page === "you" ? [I18n.t(root.whys[i.why]), i.place].filter(s => s !== "").join("  ") : (i.number > 0 ? "#" + i.number + "  " : "") + i.place + (i.kind === "review" ? "  " + I18n.t("ghWaitsYou") : i.draft ? "  " + I18n.t("ghDraft") : i.good ? "  " + I18n.t("ghGood") : ""),
                mark: i.kind === "review" || i.good || root.page === "you" && i.why !== "given",
                state: root.page === "asks" ? i.checks ?? "" : "",
                meta: GitHub.ago(i.when),
                url: i.url,
                deeds: root.page === "news" ? i.thread ? [{
                        icon: "check",
                        label: I18n.t("ghRead"),
                        read: i
                    }] : [] : i.url === "" || i.kind !== "pull" && i.kind !== "review" ? [] : [root.deed("news", "ghFiles", i.url + "/files", 0), root.deed("check", "ghChecks", i.url + "/checks", 0, i.checks === "bad")]
            }))
    function deed(icon, label, url, count, alert) {
        return {
            icon: icon,
            label: I18n.t(label),
            url: url,
            count: count ?? 0,
            alert: alert ?? false
        };
    }
    // 1.204, 12k, 1.3M: in few letters.
    function brief(n) {
        return n < 10000 ? n.toLocaleString(I18n.locale, "f", 0) : n < 999500 ? Math.round(n / 1000) + "k" : (n / 1000000).toLocaleString(I18n.locale, "f", n < 9950000 ? 1 : 0) + "M";
    }
    function pick(row) {
        GitHub.open(row.url);
    }
    function done(deed) {
        if (deed.read)
            GitHub.read(deed.read);
        else if (deed.copy)
            GitHub.copy(deed.copy);
        else
            GitHub.open(deed.url);
    }
}
