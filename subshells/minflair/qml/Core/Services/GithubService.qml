import QtQuick
import Quickshell
import ".."
import "."
pragma Singleton

// Ryoku adapter for minflair's GithubService. Upstream ran two python helpers
// every ten minutes, whether or not anything showed the result. Here the same
// public GitHub endpoints are read with XMLHttpRequest, and only on demand:
// when the dashboard opens and the last read is older than ten minutes, or
// when the username or token changes while it is open. The token is
// SettingsService.githubToken, as upstream, and only travels in the
// Authorization header. The avatar loads from GitHub's own URL.
Item {
    id: githubService

    readonly property int refreshMs: 600000
    readonly property bool wanted: AppState.isWidgetOpen("dashboard") && !DisplayProfileService.gameModeActive
    property string username: SettingsService.githubUsername
    property string token: SettingsService.githubToken
    property bool hasToken: false
    property string avatarUrl: ""
    property string fullName: ""
    property string bio: ""
    property string location: ""
    property int publicRepos: 0
    property int privateRepos: 0
    property int followers: 0
    property int totalStars: 0
    property int totalForks: 0
    property string topRepoName: "..."
    property string topRepoDesc: ""
    property int topRepoStars: 0
    property int topRepoForks: 0
    property string topRepoLang: ""
    property string joinedDate: "..."
    property int totalCommits: 0
    property string topLanguage: "None"
    property bool isFetching: pending > 0
    property var contributionData: []
    property int pending: 0
    property real fetchedAt: 0
    property string fetchedFor: ""
    // Bumped on every fetch so answers to an older one are dropped.
    property int generation: 0

    function cleanUser() {
        return ("" + githubService.username).replace(/[\r\n\t\x00-\x1f\x7f-\xff\s]/g, "").trim();
    }

    function getCleanToken() {
        if (!githubService.token)
            return "";

        return ("" + githubService.token).replace(/[\r\n\t\x00-\x1f\x7f-\xff\s]/g, "").trim();
    }

    // Fetch when something shows the data and it is missing, stale or for
    // another account.
    function fetchData() {
        if (!githubService.wanted)
            return ;

        debounceTimer.restart();
    }

    function maybeFetch() {
        let key = cleanUser() + "\n" + getCleanToken();
        if (githubService.fetchedFor !== key || Date.now() - githubService.fetchedAt > githubService.refreshMs)
            fetchData();

    }

    function resetData() {
        githubService.hasToken = false;
        githubService.avatarUrl = "";
        githubService.fullName = "";
        githubService.bio = "";
        githubService.location = "";
        githubService.publicRepos = 0;
        githubService.privateRepos = 0;
        githubService.followers = 0;
        githubService.joinedDate = "...";
        githubService.totalStars = 0;
        githubService.totalForks = 0;
        githubService.topRepoName = "...";
        githubService.topRepoDesc = "";
        githubService.topRepoStars = 0;
        githubService.topRepoForks = 0;
        githubService.topRepoLang = "";
        githubService.topLanguage = "None";
        githubService.totalCommits = 0;
        githubService.contributionData = [];
    }

    function request(method, url, token, body, done) {
        let gen = githubService.generation;
        let xhr = new XMLHttpRequest();
        githubService.pending += 1;
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return ;

            githubService.pending = Math.max(0, githubService.pending - 1);
            if (gen !== githubService.generation)
                return ;

            done(xhr.status, xhr.responseText);
        };
        xhr.open(method, url);
        xhr.setRequestHeader("User-Agent", "Minflair-Shell");
        if (token)
            xhr.setRequestHeader("Authorization", "Bearer " + token);

        if (body !== null)
            xhr.setRequestHeader("Content-Type", "application/json");

        xhr.send(body);
    }

    function getJson(url, token, done) {
        request("GET", url, token, null, (status, text) => {
            let parsed = null;
            if (status >= 200 && status < 300) {
                try {
                    parsed = JSON.parse(text);
                } catch (e) {
                    console.error("Github fetch error: " + e);
                }
            }
            done(parsed);
        });
    }

    function executeFetch() {
        let user = cleanUser();
        githubService.generation += 1;
        if (user === "") {
            resetData();
            githubService.fetchedFor = "";
            return ;
        }
        let token = getCleanToken();
        githubService.fetchedAt = Date.now();
        githubService.fetchedFor = user + "\n" + token;
        let enc = encodeURIComponent(user);
        if (token) {
            getJson("https://api.github.com/user", token, (profile) => {
                if (profile && profile.login && profile.login.toLowerCase() === user.toLowerCase())
                    applyAccount(user, profile, token);
                else
                    applyPublic(user, enc);
            });
        } else {
            applyPublic(user, enc);
        }
    }

    // Upstream's fallback when no token, or a token for another account.
    function applyPublic(user, enc) {
        githubService.hasToken = false;
        githubService.privateRepos = 0;
        githubService.totalCommits = 0;
        getJson("https://api.github.com/users/" + enc, "", (profile) => {
            applyProfileData(profile, user);
        });
        getJson("https://api.github.com/users/" + enc + "/repos?per_page=100", "", (repos) => {
            applyReposData(repos || []);
        });
        fetchContributionsHtml(user);
    }

    function applyAccount(user, profile, token) {
        githubService.hasToken = true;
        applyProfileData(profile, user);
        githubService.privateRepos = profile.total_private_repos || profile.owned_private_repos || 0;
        getJson("https://api.github.com/user/repos?per_page=100&type=owner", token, (repos) => {
            applyReposData(repos || []);
        });
        getJson("https://api.github.com/search/commits?q=author:" + encodeURIComponent(user), token, (commits) => {
            githubService.totalCommits = (commits && commits.total_count !== undefined) ? commits.total_count : 0;
        });
        fetchContributionsGraphql(user, token);
    }

    function applyProfileData(profile, user) {
        if (!profile || !profile.login) {
            githubService.avatarUrl = "https://github.com/identicons/" + encodeURIComponent(user) + ".png";
            return ;
        }
        githubService.avatarUrl = profile.avatar_url || ("https://github.com/identicons/" + encodeURIComponent(user) + ".png");
        githubService.fullName = profile.name || "";
        githubService.bio = profile.bio || "";
        githubService.location = profile.location || "";
        githubService.publicRepos = profile.public_repos || 0;
        githubService.followers = profile.followers || 0;
        if (profile.created_at) {
            let date = new Date(profile.created_at);
            let months = ["Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
            githubService.joinedDate = months[date.getMonth()] + " " + date.getFullYear();
        }
    }

    function applyReposData(repos) {
        if (Array.isArray(repos)) {
            let starsSum = 0;
            let forksSum = 0;
            let maxStars = -1;
            let bestRepoName = "";
            let bestRepoDesc = "";
            let bestRepoStars = 0;
            let bestRepoForks = 0;
            let bestRepoLang = "";
            let langCounts = {
            };
            for (let i = 0; i < repos.length; i++) {
                let r = repos[i];
                if (!r)
                    continue;

                starsSum += r.stargazers_count || 0;
                forksSum += r.forks_count || 0;
                if (r.stargazers_count > maxStars) {
                    maxStars = r.stargazers_count;
                    bestRepoName = r.name;
                    bestRepoDesc = r.description || "";
                    bestRepoStars = r.stargazers_count || 0;
                    bestRepoForks = r.forks_count || 0;
                    bestRepoLang = r.language || "";
                }
                if (r.language)
                    langCounts[r.language] = (langCounts[r.language] || 0) + 1;

            }
            githubService.totalStars = starsSum;
            githubService.totalForks = forksSum;
            githubService.topRepoName = bestRepoName || "None";
            githubService.topRepoDesc = bestRepoDesc;
            githubService.topRepoStars = bestRepoStars;
            githubService.topRepoForks = bestRepoForks;
            githubService.topRepoLang = bestRepoLang;
            let mostLang = "None";
            let maxLangCount = 0;
            for (let lang in langCounts) {
                if (langCounts[lang] > maxLangCount) {
                    maxLangCount = langCounts[lang];
                    mostLang = lang;
                }
            }
            githubService.topLanguage = mostLang;
        }
    }

    // The public contribution calendar, parsed as upstream's HTMLParser did:
    // each day cell carries data-date, data-level and an id its tool-tip names.
    function fetchContributionsHtml(user) {
        request("GET", "https://github.com/users/" + encodeURIComponent(user) + "/contributions", "", null, (status, html) => {
            if (status < 200 || status >= 300 || !html)
                return ;

            let tips = {
            };
            let tipRe = /<tool-tip\b[^>]*\bfor="([^"]+)"[^>]*>([\s\S]*?)<\/tool-tip>/g;
            let m;
            while ((m = tipRe.exec(html)) !== null)
                tips[m[1]] = m[2].replace(/<[^>]*>/g, "").trim();
            let days = [];
            let tdRe = /<td\b[^>]*>/g;
            while ((m = tdRe.exec(html)) !== null) {
                let tag = m[0];
                let date = /\bdata-date="([^"]+)"/.exec(tag);
                let level = /\bdata-level="(\d+)"/.exec(tag);
                if (!date || !level)
                    continue;

                let id = /\bid="([^"]+)"/.exec(tag);
                days.push({
                    "date": date[1],
                    "level": parseInt(level[1]),
                    "tooltip": id ? (tips[id[1]] || "") : ""
                });
            }
            days.sort((a, b) => {
                return a.date < b.date ? -1 : (a.date > b.date ? 1 : 0);
            });
            if (days.length > 0)
                githubService.contributionData = days;

        });
    }

    function levelForColor(color, count) {
        let c = (color || "").toLowerCase();
        if (c === "#0e4429" || c === "#9be9a8")
            return 1;

        if (c === "#006d32" || c === "#40c463")
            return 2;

        if (c === "#26a641" || c === "#30a14e")
            return 3;

        if (c === "#39d353" || c === "#216e39")
            return 4;

        return count > 0 ? Math.max(1, Math.min(4, Math.floor(count / 3))) : 0;
    }

    function fetchContributionsGraphql(user, token) {
        let query = "query($login: String!) { user(login: $login) { contributionsCollection { contributionCalendar { weeks { contributionDays { contributionCount date color } } } } } }";
        let body = JSON.stringify({
            "query": query,
            "variables": {
                "login": user
            }
        });
        request("POST", "https://api.github.com/graphql", token, body, (status, text) => {
            let result = [];
            try {
                let weeks = JSON.parse(text).data.user.contributionsCollection.contributionCalendar.weeks;
                for (let i = 0; i < weeks.length; i++) {
                    let daysOfWeek = weeks[i].contributionDays;
                    for (let j = 0; j < daysOfWeek.length; j++) {
                        let d = daysOfWeek[j];
                        let count = d.contributionCount;
                        result.push({
                            "date": d.date,
                            "level": levelForColor(d.color, count),
                            "count": count,
                            "tooltip": count > 0 ? count + " contributions on " + d.date : "No contributions on " + d.date,
                            "color": d.color
                        });
                    }
                }
            } catch (e) {
                result = [];
            }
            result.sort((a, b) => {
                return a.date < b.date ? -1 : (a.date > b.date ? 1 : 0);
            });
            if (result.length > 0)
                githubService.contributionData = result;
            else
                fetchContributionsHtml(user);
        });
    }

    onWantedChanged: {
        if (wanted)
            maybeFetch();

    }
    onUsernameChanged: {
        if (cleanUser() === "") {
            githubService.generation += 1;
            resetData();
            githubService.fetchedFor = "";
            return ;
        }
        fetchData();
    }
    onTokenChanged: fetchData()

    Timer {
        id: debounceTimer

        interval: 200
        repeat: false
        onTriggered: githubService.executeFetch()
    }

}
