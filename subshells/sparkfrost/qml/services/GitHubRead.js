.pragma library

// Reads what GitHub answers into plain lists (GitHub.qml). Everything in an
// answer is text by other people: only its words are taken, and addresses
// only when they lead to github.com itself.

function own(url) {
    const s = String(url ?? "");
    return /^https:\/\/(?:gist\.)?github\.com\/[^\s"'<>\\]*$/.test(s) ? s : "";
}
function line(text, most) {
    return String(text ?? "").replace(/[\u0000-\u001f\u007f\u200b-\u200f\u202a-\u202e\u2066-\u2069]+/g, " ").trim().slice(0, most ?? 160);
}
function name(text) {
    const s = String(text ?? "").trim().replace(/^https?:\/\/(www\.)?github\.com\//, "").replace(/^@/, "").replace(/\/.*$/, "");
    return /^[A-Za-z0-9](?:[A-Za-z0-9-]{0,38})$/.test(s) ? s : "";
}
function colour(c) {
    return /^#[0-9a-fA-F]{6}$/.test(String(c ?? "")) ? c : "";
}

// A company's accounts have an underscore, which no name of one's own has.
function login(text) {
    const s = String(text ?? "").trim();
    return /^[A-Za-z0-9][A-Za-z0-9_-]{0,79}$/.test(s) ? s : "";
}

// The question asked through the gh program, in one go.
var QUERY = "query{viewer{login name bio avatarUrl(size:230) followers{totalCount} following{totalCount} starredRepositories{totalCount} contributionsCollection{contributionCalendar{totalContributions weeks{contributionDays{date contributionCount contributionLevel}}}}"
    + " repositories(first:24,ownerAffiliations:OWNER,isFork:false,orderBy:{field:PUSHED_AT,direction:DESC}){totalCount nodes{name description url isPrivate stargazerCount pushedAt primaryLanguage{name color} defaultBranchRef{target{... on Commit{statusCheckRollup{state}}}} pullRequests(states:OPEN){totalCount} issues(states:OPEN){totalCount}}}"
    + " pullRequests(first:20,states:OPEN,orderBy:{field:UPDATED_AT,direction:DESC}){totalCount nodes{title url number isDraft updatedAt repository{nameWithOwner isPrivate} reviewDecision commits(last:1){nodes{commit{statusCheckRollup{state}}}}}}"
    + " issues(first:20,states:OPEN,orderBy:{field:UPDATED_AT,direction:DESC}){totalCount nodes{title url number updatedAt repository{nameWithOwner isPrivate}}}}"
    + " wanted:search(query:\"is:open is:pr review-requested:@me archived:false\",type:ISSUE,first:10){issueCount nodes{... on PullRequest{title url number updatedAt repository{nameWithOwner isPrivate}}}}"
    + " given:search(query:\"is:open is:issue assignee:@me archived:false\",type:ISSUE,first:10){nodes{... on Issue{title url number updatedAt repository{nameWithOwner isPrivate}}}}}";

var LEVELS = { NONE: 0, FIRST_QUARTILE: 1, SECOND_QUARTILE: 2, THIRD_QUARTILE: 3, FOURTH_QUARTILE: 4 };

// "good" | "bad" | "" (none, or still going): how the checks ended.
function checks(commit) {
    const s = String(commit?.statusCheckRollup?.state ?? "");
    return s === "SUCCESS" ? "good" : s === "FAILURE" || s === "ERROR" ? "bad" : "";
}
// A portrait only from where GitHub keeps them.
function face(url) {
    const s = String(url ?? "");
    return /^https:\/\/avatars\.githubusercontent\.com\/[A-Za-z0-9_\/?=&.-]+$/.test(s) ? s : "";
}
// What waits for you, the soonest to do first: somebody's request to look at,
// your own that were sent back, failed or can go in, a project whose checks
// fail, what was given to you.
function yours(asks, repos, given) {
    const as = (list, why) => list.map(i => Object.assign({}, i, { why: why }));
    const own = asks.filter(i => i.kind === "pull" && !i.draft), left = own.filter(i => !i.back), whole = left.filter(i => i.checks !== "bad");
    return as(asks.filter(i => i.kind === "review"), "review")
        .concat(as(own.filter(i => i.back), "back"), as(left.filter(i => i.checks === "bad"), "failed"), as(whole.filter(i => i.good), "ready"))
        .concat(repos.filter(r => r.checks === "bad").map(r => ({ kind: "check", title: r.name, place: "", hidden: r.hidden, number: 0, when: r.when, url: r.url + "/actions", why: "broken" })))
        .concat(as(given, "given"));
}

function item(n, kind) {
    return {
        kind: kind,
        title: line(n?.title),
        place: line(n?.repository?.nameWithOwner, 100),
        hidden: !!n?.repository?.isPrivate,
        number: Number(n?.number) || 0,
        draft: !!n?.isDraft,
        good: n?.reviewDecision === "APPROVED",
        back: n?.reviewDecision === "CHANGES_REQUESTED",
        checks: checks(n?.commits?.nodes?.[0]?.commit),
        when: String(n?.updatedAt ?? ""),
        url: own(n?.url)
    };
}
function answer(text) {
    let d = null;
    try {
        // Part of an answer (a closed organization) comes with an error: the
        // rest of it still counts.
        d = JSON.parse(String(text).replace(/\s*offline\s*$/, ""))?.data;
    } catch (e) {
        return null;
    }
    const v = d?.viewer;
    if (!v || !login(v.login))
        return null;
    const cal = v.contributionsCollection?.contributionCalendar;
    const days = [];
    for (const w of cal?.weeks ?? [])
        for (const c of w.contributionDays ?? [])
            days.push({ date: String(c.date).slice(0, 10), count: Number(c.contributionCount) || 0, level: LEVELS[c.contributionLevel] ?? 0 });
    return {
        login: login(v.login),
        face: face(v.avatarUrl),
        name: line(v.name, 80),
        bio: line(v.bio, 200),
        followers: Number(v.followers?.totalCount) || 0,
        following: Number(v.following?.totalCount) || 0,
        starred: Number(v.starredRepositories?.totalCount) || 0,
        given: (d.given?.nodes ?? []).filter(n => n?.title).map(n => item(n, "issue")),
        total: Number(cal?.totalContributions) || 0,
        days: days,
        repos: (v.repositories?.nodes ?? []).filter(n => n).map(n => ({
            name: line(n.name, 100),
            about: line(n.description),
            url: own(n.url),
            hidden: !!n.isPrivate,
            stars: Number(n.stargazerCount) || 0,
            when: String(n.pushedAt ?? ""),
            tongue: line(n.primaryLanguage?.name, 30),
            tint: colour(n.primaryLanguage?.color),
            checks: checks(n.defaultBranchRef?.target),
            asks: Number(n.pullRequests?.totalCount) || 0,
            issues: Number(n.issues?.totalCount) || 0
        })),
        repoCount: Number(v.repositories?.totalCount) || 0,
        // Those waiting for you come first.
        asks: (d.wanted?.nodes ?? []).filter(n => n?.title).map(n => item(n, "review")).concat((v.pullRequests?.nodes ?? []).filter(n => n).map(n => item(n, "pull"))),
        askCount: (Number(d.wanted?.issueCount) || 0) + (Number(v.pullRequests?.totalCount) || 0),
        issues: (v.issues?.nodes ?? []).filter(n => n).map(n => item(n, "issue")),
        issueCount: Number(v.issues?.totalCount) || 0
    };
}

// A notification's own address is the API's; the page is made from it.
function news(text) {
    let list = null;
    try {
        list = JSON.parse(text);
    } catch (e) {
        return null;
    }
    if (!Array.isArray(list))
        return null;
    return list.slice(0, 30).map(n => {
        const place = line(n?.repository?.full_name, 100), type = String(n?.subject?.type ?? "");
        const home = own("https://github.com/" + place);
        const number = (String(n?.subject?.url ?? "").match(/\/(\d+)$/) ?? [])[1] ?? "";
        const page = type === "PullRequest" && number ? "/pull/" + number : type === "Issue" && number ? "/issues/" + number : type === "Release" ? "/releases" : type === "Discussion" ? "/discussions" : type === "CheckSuite" ? "/actions" : "";
        return {
            thread: /^\d{1,20}$/.test(String(n?.id ?? "")) ? String(n.id) : "",
            kind: ({ PullRequest: "pull", Issue: "issue", Release: "release", CheckSuite: "check" })[type] ?? "note",
            title: line(n?.subject?.title),
            place: place,
            hidden: !!n?.repository?.private,
            number: page.match(/\d+$/) ? Number(number) : 0,
            draft: false,
            good: false,
            why: line(n?.reason, 40),
            when: String(n?.updated_at ?? ""),
            url: home === "" ? "" : home + page
        };
    });
}

// ── Without the gh program: what anybody can see of a name.
// Every match in turn (the shell's engine has no matchAll).
function every(s, re) {
    const out = [];
    let m;
    while ((m = re.exec(s)) !== null)
        out.push(m);
    return out;
}
function squares(html) {
    const days = [], tips = {};
    for (const m of every(String(html), /<tool-tip[^>]*\bfor="([^"]+)"[^>]*>\s*([\d,.]+|No)\s/g))
        tips[m[1]] = m[2] === "No" ? 0 : Number(m[2].replace(/[,.]/g, "")) || 0;
    for (const m of every(String(html), /<td\b([^>]*\bdata-date="[^>]*)>/g)) {
        const date = (m[1].match(/data-date="(\d{4}-\d\d-\d\d)"/) ?? [])[1], level = (m[1].match(/data-level="(\d)"/) ?? [])[1], id = (m[1].match(/\bid="([^"]+)"/) ?? [])[1];
        if (date)
            days.push({ date: date, count: tips[id] ?? -1, level: Math.min(4, Number(level) || 0) });
    }
    days.sort((a, b) => a.date < b.date ? -1 : a.date > b.date ? 1 : 0);
    return { days: days, total: days.reduce((n, d) => n + Math.max(0, d.count), 0) };
}
function repos(text) {
    let list = null;
    try {
        list = JSON.parse(text);
    } catch (e) {
        return null;
    }
    return !Array.isArray(list) ? null : list.filter(r => r && !r.fork).map(r => ({
        name: line(r.name, 100), about: line(r.description), url: own(r.html_url), hidden: false,
        stars: Number(r.stargazers_count) || 0, when: String(r.pushed_at ?? ""), tongue: line(r.language, 30), tint: "",
        asks: 0, issues: Number(r.open_issues_count) || 0
    }));
}
function found(text) {
    let list = null;
    try {
        list = JSON.parse(text)?.items;
    } catch (e) {
        return null;
    }
    return !Array.isArray(list) ? null : list.map(r => ({
        kind: r?.pull_request ? "pull" : "issue", title: line(r?.title), place: line(String(r?.repository_url ?? "").replace(/^.*\/repos\//, ""), 100),
        hidden: false, number: Number(r?.number) || 0, draft: !!r?.draft, good: false, when: String(r?.updated_at ?? ""), url: own(r?.html_url)
    }));
}

// Who a name is, as anybody can see it.
function person(text) {
    let p = null;
    try {
        p = JSON.parse(text);
    } catch (e) {
        return null;
    }
    return !p || !login(p.login) ? null : { name: line(p.name, 80), bio: line(p.bio, 200), followers: Number(p.followers) || 0, following: Number(p.following) || 0 };
}
// What was typed in the search: a project by its full name, a person, or
// words to look for.
function sought(text) {
    const s = line(text, 200);
    if (s === "")
        return "";
    const whole = own(s);
    if (whole !== "")
        return whole;
    if (/^[A-Za-z0-9][A-Za-z0-9-]{0,38}\/[\w.-]{1,100}$/.test(s))
        return "https://github.com/" + s;
    return /^@[A-Za-z0-9][A-Za-z0-9-]{0,38}$/.test(s) ? "https://github.com/" + s.slice(1) : "https://github.com/search?type=repositories&q=" + encodeURIComponent(s).replace(/'/g, "%27");
}

// The code gh prints while an account is being linked.
function code(text) {
    return (String(text).match(/one-time code:?\s*(?:\u001b\[[\d;]*m)*([A-Z0-9]{4}-[A-Z0-9]{4})\b/) ?? [])[1] ?? "";
}

// Days in a row with something done, up to today (or yesterday: today is not
// over yet).
function streak(days) {
    let i = days.length - 1, n = 0;
    if (i >= 0 && days[i].level === 0)
        i--;
    while (i >= 0 && days[i].level > 0) {
        n++;
        i--;
    }
    return n;
}
