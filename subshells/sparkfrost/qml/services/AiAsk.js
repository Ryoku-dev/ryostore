.pragma library

// What an AI asks leave for, in plain words, and whether it may be granted
// without you. Nothing here can know every command: what is not surely
// harmless is asked, and what touches keys, other folders, the system or the
// network is asked always.

const READS = ["Read", "Glob", "Grep", "LS", "NotebookRead", "TodoWrite", "TaskList", "TaskGet", "ToolSearch"];
// Its own lists; no file is read.
const QUIET = ["TodoWrite", "TaskList", "TaskGet", "ToolSearch"];
// As much of a command as is shown.
const MOST = 600;
const EDITS = ["Edit", "Write", "MultiEdit", "NotebookEdit", "apply_patch"];
// It asks you something, not for leave: only you can answer, and there.
const TALKS = ["AskUserQuestion", "ExitPlanMode"];

// Keys, passwords and what speaks for you.
const SECRET = /(^|[\/\s"'=~.])(\.ssh|\.gnupg|\.pki|\.aws|\.kube|\.docker|\.netrc|\.npmrc|\.pypirc|\.git-credentials|\.password-store|\.mozilla|\.env(\.[\w-]+)?|id_(rsa|ed25519|ecdsa)[\w.]*|keyrings?|wallets?)([\/\s"':]|$)|credential|secret|passw(or)?d|\btoken|cookies?\b|\.(pem|key|p12|pfx|kdbx|keystore)\b|\/etc\/shadow|\bprintenv\b|(^|[;&|]\s*)(env|set|export)\s*($|[|;&>])/i;
// Files that run by themselves, or decide what an AI may do.
const ROOTS = /(^|\/)(\.(bash|zsh|profile|zprofile|zshenv|xinitrc|bash_profile|bash_login)(rc|_profile|env|_login)?|\.claude|\.codex|\.git\/(hooks|config)|\.config\/(autostart|systemd|hypr|niri|sway|fish|environment\.d)|\.local\/(bin|share\/applications)|CLAUDE\.md|AGENTS\.md)(\/|$)/i;
const RISKY = [
    [/(^|[;&|({!\s\/])(sudo|doas|pkexec|su|run0)(\s|$)/, "root"],
    [/(^|[;&|({!\s\/])(rm|rmdir|shred|unlink|truncate|trash|xargs|parallel)(\s|$)|\s-delete\b|\bgit\s+(\S+\s+)*(clean|reset|restore|stash|branch\s+-[dD]|checkout\s+(--|\.))|\bdocker\s+\S*\s*(rm|prune|down)|\bdrop\s+(table|database)\b/i, "gone"],
    [/(^|[;&|({!\s\/])(mkfs\S*|dd|fdisk|parted|wipefs|cryptsetup|mount|umount|systemctl|loginctl|shutdown|reboot|poweroff|kill|pkill|killall|crontab|chown|chmod|chattr|visudo|usermod|passwd|iptables|nft|ufw|modprobe|sysctl)\b/, "system"],
    [/(^|[;&|({!\s\/])(pacman|paru|yay|apt|apt-get|dnf|zypper|xbps-\w+|nix-env|flatpak|snap|brew)\s/, "install"],
    [/\b(git\s+(\S+\s+)*(push|remote|config|rebase)|gh\s|npm\s+(\S+\s+)*publish|cargo\s+publish|twine|docker\s+push|kubectl|terraform|aws\s|gcloud\s|fly\s|vercel)\b/, "out"],
    [/(^|[;&|({!\s\/])(curl|wget|ssh|scp|sftp|rsync|nc|ncat|netcat|socat|telnet|ftp)\b/, "net"],
    [/(^|[;&|({!\s\/])(eval|exec|source|base64|xxd|nohup|setsid|at|batch)\s|\b(python\d?|node|perl|ruby|php|bun|deno|sh|bash|zsh|fish|lua|osascript)\s+(-\w*[ce]\b|--eval|-\s*$|-\s*<)|\|\s*(sudo\s+)?(ba|z|da|fi)?sh\b|<\(|\$\(|`|(^|[;&|({]\s*)\$|\$'|\{\w+,/, "hidden"]
];

// ── Commands
// Only what is made of plain words goes on without you. The words are cut the
// way a shell does it; whatever it would work out by itself (variables, other
// commands inside, braces, a name it has to guess) is asked about.
const CODE = /^([\w-]+\/)*[\w-]*\*\.(js|mjs|cjs|ts|jsx|tsx|css|scss|html|vue|svelte|qml|py|rs|go|c|h|cc|cpp|hpp|java|kt|lua|rb|php|md)$/;
const UNSEEN = /[\u0000-\u0008\u000b-\u001f\u007f-\u00a0\u00ad\u200b-\u200f\u2028-\u202f\u2066-\u2069\ufeff]/;
// [{ argv, out: written files, from: read ones }], or null.
function parts(cmd) {
    if (UNSEEN.test(cmd))
        return null;
    const s = cmd.replace(/(^|\s)2>\s*(\/dev\/null|&1)(?=$|[\s;|&])/g, "$1"), list = [];
    let now = { argv: [], out: [], from: [] }, w = null, wild = false, way = "", i = 0;
    // A word is over; false when it is one the shell would work out.
    const word = () => {
        if (w === null)
            return true;
        if (wild && (way !== "" || now.argv.length === 0 || !CODE.test(w)))
            return false;
        now[way || "argv"].push(w);
        w = null;
        wild = false;
        way = "";
        return true;
    };
    const end = () => {
        if (!word() || way !== "" || (now.argv.length === 0 && now.out.length + now.from.length > 0))
            return false;
        if (now.argv.length > 0)
            list.push(now);
        now = { argv: [], out: [], from: [] };
        return true;
    };
    while (i < s.length) {
        const c = s[i], next = s[i + 1] ?? "";
        if (c === "'" || c === "\"") {
            const e = s.indexOf(c, i + 1);
            if (e < 0 || (c === "\"" && /[\\$`]/.test(s.slice(i, e))))
                return null;
            w = (w ?? "") + s.slice(i + 1, e);
            i = e + 1;
        } else if (c === " " || c === "\t") {
            if (!word())
                return null;
            i++;
        } else if (c === ";" || c === "\n" || c === "|" || c === "&") {
            if ((c === "&" && next !== "&") || (c === "|" && next === "&") || !end())
                return null;
            i += (c === "|" || c === "&") && next === c ? 2 : 1;
        } else if (c === ">" || c === "<") {
            if (way !== "" || (w !== null && /^\d+$/.test(w)) || !word())
                return null;
            i += c === ">" && next === ">" ? 2 : 1;
            if (/[<>&|(]/.test(s[i] ?? ""))
                return null;
            way = c === ">" ? "out" : "from";
        } else if (/[\w.,:\/=@%+^~*-]/.test(c) || c.charCodeAt(0) > 160) {
            w = (w ?? "") + c;
            wild = wild || c === "*";
            i++;
        } else {
            return null;
        }
    }
    return end() ? list : null;
}
const flags = re => a => a.every(w => !w.startsWith("-") || re.test(w));
const any = () => true;
const file = a => /^[^-]/.test(a[0] ?? "");
// Programs that only look, with what they may be told to do.
const LOOKS = { ls: any, cat: any, head: any, tail: any, wc: any, grep: any, egrep: any, fgrep: any, pwd: any, echo: any, printf: any, which: any, type: any, stat: any, du: any, df: any, cut: any, tr: any, nl: any, basename: any, dirname: any, realpath: any, readlink: any, date: flags(/^-(u|I\w*|R|-(utc|iso-8601)(=\w+)?)$/), uname: any, whoami: any, "true": any, diff: any, cmp: any, column: any, comm: any, sha256sum: any, md5sum: any, free: any, uptime: any, nproc: any, test: any,
    file: flags(/^-[bikLhN]+$/),
    // It can print what the environment holds.
    jq: a => !a.some(w => /\$|\benv\b/i.test(w)),
    sed: a => a[0] === "-n" && /^\d+(,(\d+|\$))?p$/.test(a[1] ?? "") && a.slice(2).every(w => !w.startsWith("-")),
    find: flags(/^-(name|iname|path|ipath|type|maxdepth|mindepth|size|mtime|mmin|newer|not|o|a|print|print0|prune|empty|\d+)$/),
    fd: flags(/^-([HIialpuet0]+|d\d*)$|^--(hidden|no-ignore|type|extension|glob)(=\w*)?$/),
    rg: flags(/^-[A-Za-y0-9]+$|^--(files|hidden|glob|type|json|count|line-number|ignore-case|no-heading|multiline|files-with-matches)(=.*)?$/),
    sort: flags(/^-[bdfghinMRrVuk0-9,.t]+$/),
    uniq: a => flags(/^-[cdui]+$/)(a) && a.filter(w => !w.startsWith("-")).length < 2,
    tree: flags(/^-([adfLpshDIPC]+|-noreport|-dirsfirst)$/),
    git: a => ["status", "log", "diff", "show", "blame", "shortlog", "describe", "rev-parse", "ls-files", "ls-tree", "cat-file", "rev-list", "merge-base"].indexOf(a[0]) >= 0 && !a.some(w => /^(-o|--o(?!neline$)|--ex(?!it-code$)|--te|--filters)/.test(w)) };
// Programs that work on the project, or run what it has of its own.
const WORKS = { mkdir: flags(/^-[pv]+$/), touch: flags(/^-[acm]+$/), cp: flags(/^-[aRrpfvuni]+$/), mv: flags(/^-[fnvui]+$/), tee: flags(/^-a$/),
    make: a => flags(/^-(j\d*|k|s|B|C)$/)(a) && !a.some(w => w.indexOf("=") >= 0),
    ninja: flags(/^-(j\d*|C|v)$/), cmake: a => ["-B", "-S", "--build"].indexOf(a[0]) >= 0,
    tsc: any, eslint: any, pytest: any,
    npm: node, pnpm: node, yarn: node, bun: a => ["test", "run"].indexOf(a[0]) >= 0 || node(a),
    cargo: a => ["build", "test", "check", "clippy", "fmt", "run", "doc", "bench"].indexOf(a[0]) >= 0,
    go: a => ["build", "test", "vet", "fmt", "run"].indexOf(a[0]) >= 0,
    python: python, python3: python, node: file, sh: file, bash: file,
    sort: flags(/^-[bdfghinMRrVuk0-9,.]*o?$/),
    git: a => (a[0] === "add" && a.slice(1).every(w => !w.startsWith("-") || /^(-A|-u|--all|--update|--)$/.test(w))) || (a[0] === "commit" && a.slice(1).every((w, n) => !w.startsWith("-") || /^-a?m$/.test(a[n]) || /^(-m|-am|-a|--all|-q|-s|--message=.*)$/.test(w))) || (a[0] === "switch" && a[1] === "-c" && a.length === 3) || (a[0] === "checkout" && a[1] === "-b" && a.length === 3) };
function python(a) {
    return file(a) || (a[0] === "-m" && ["pytest", "unittest"].indexOf(a[1]) >= 0);
}
// Packages the project already names; a new one is asked about.
function node(a) {
    return ["test", "run", "build", "lint"].indexOf(a[0]) >= 0 || (["install", "ci"].indexOf(a[0]) >= 0 && a.slice(1).every(w => /^--(no-audit|no-fund|silent|frozen-lockfile)$/.test(w)));
}
// Every place a word may lead to: itself, what follows = : , in it, and what
// is stuck to a flag.
function places(w) {
    const all = [w].concat(w.split(/[=:,]/).slice(1));
    if (/^-[^-]/.test(w)) {
        all.push(w.slice(2), w.replace(/^-\w+/, ""));
        const far = w.match(/^-\w+?((?:[\/~]|\.\.).*)$/);
        if (far && w[2] !== ".")
            all.push(far[1]);
    }
    return all;
}
// { why, look }
function judge(cmd, root) {
    const list = parts(cmd);
    if (!list || list.length === 0)
        return { why: "unknown", look: false };
    // A cd may fail, or stay inside its own pipe: what follows must be right
    // from every folder it may be in.
    const at = [root];
    let look = true, roots = false;
    for (const one of list) {
        const p = one.argv[0], a = one.argv.slice(1);
        // The project's own program, called by its path.
        const own = p.indexOf("/") > 0 && !/(^|\/)(s?bin|\.\.)\//.test(p) && !/\/(python|node|perl|ruby|php|lua|(ba|z|da|fi)?sh|bun|deno|env|busybox)[\d.]*$/.test(p);
        for (const w of a.concat(one.out, one.from, own ? [p] : [])) {
            if (w === "/dev/null")
                continue;
            for (const s of places(w)) {
                if (s.startsWith("~"))
                    return { why: "outside", look: false };
                if (SECRET.test(s))
                    return { why: "secret", look: false };
                for (const from of at) {
                    const full = plainPath(s === "" ? "." : s, from);
                    if (!within(full, root))
                        return { why: "outside", look: false };
                    if (SECRET.test(full.slice(root.length)))
                        return { why: "secret", look: false };
                    if (/\/\.git(\/|$)/.test(full))
                        return { why: "roots", look: false };
                    roots = roots || ROOTS.test(full);
                }
            }
        }
        if (one.out.some(w => w !== "/dev/null"))
            look = false;
        if (p === "cd") {
            if (a.length !== 1 || a[0] === "" || a[0].startsWith("-") || at.length > 8)
                return { why: "outside", look: false };
            at.slice().forEach(from => at.push(plainPath(a[0], from)));
            continue;
        }
        if (Object.prototype.hasOwnProperty.call(LOOKS, p) && LOOKS[p](a))
            continue;
        look = false;
        if (!own && !(Object.prototype.hasOwnProperty.call(WORKS, p) && WORKS[p](a)))
            return { why: "unknown", look: false };
    }
    return { why: roots && !look ? "roots" : "", look: look };
}

function text(v, most) {
    const s = String(v ?? "").replace(/[\u0000-\u0008\u000b-\u001f\u007f\u200b-\u200f\u202a-\u202e\u2066-\u2069\ufeff]/g, " ").trim();
    return s.length > most ? s.slice(0, most - 1) + "…" : s;
}
// A path with its dots worked out, or "" when it cannot be told.
function plainPath(path, cwd) {
    const p = String(path || "");
    if (p === "" || p.startsWith("~"))
        return "";
    const out = [];
    for (const part of (p.startsWith("/") ? p : cwd + "/" + p).split("/")) {
        if (part === "..")
            out.pop();
        else if (part !== "" && part !== ".")
            out.push(part);
    }
    return "/" + out.join("/");
}

// { kind: "talk" | "look" | "edit" | "run" | "web" | "tool", what, why }
// why: what makes it one to ask about ("" when nothing does).
function read(m) {
    const it = weigh(m);
    // Your own rule in the program says to ask you.
    if (m.ruled && it.why === "")
        it.why = "ruled";
    return it;
}
function weigh(m) {
    const tool = String(m.tool || ""), i = m.input && typeof m.input === "object" ? m.input : {};
    const cwd = ground(String(m.cwd || ""), String(m.home || ""));
    if (TALKS.indexOf(tool) >= 0)
        return { kind: "talk", what: "", why: "talk" };
    if (tool === "apply_patch") {
        const patch = String(i.command ?? ""), heads = patch.split("\n").filter(l => /^\s*\*\*\*/.test(l) && !/^\*\*\* (Begin Patch|End Patch|End of File)\s*$/.test(l));
        const files = heads.filter(l => /^\*\*\* (Add|Update|Delete) File: \S/.test(l)).map(l => l.replace(/^\*\*\* \w+ File: /, "").trim());
        return { kind: "edit", what: text(files.join("\n") || patch, 600), why: files.length === 0 || files.length !== heads.length || m.cut ? "unknown" : /^\*\*\* Delete File/m.test(patch) ? "gone" : files.map(f => fileWhy(f, cwd)).find(w => w !== "") || "" };
    }
    if (tool === "Bash" || tool === "Monitor") {
        const cmd = String(i.command ?? "");
        // Quoted or split, rm is still rm.
        const bare = cmd.replace(/\\\n/g, "").replace(/['"\\]/g, "");
        let why = cmd.trim() === "" || m.cut ? "unknown" : SECRET.test(cmd) || SECRET.test(bare) ? "secret" : "";
        if (why === "") {
            const hit = RISKY.find(r => r[0].test(cmd) || r[0].test(bare));
            why = hit ? hit[1] : /^true$/i.test(String(i.dangerouslyDisableSandbox ?? "")) ? "system" : "";
        }
        const j = why !== "" ? { why: why, look: false } : cwd === "" ? { why: "outside", look: false } : judge(cmd, cwd);
        // What you could not read whole does not go by itself.
        if (j.why === "" && cmd.length > MOST)
            j.why = "long";
        return { kind: j.why === "" && j.look ? "look" : "run", what: text(cmd, MOST), note: text(i.description, 200), why: j.why };
    }
    if (READS.indexOf(tool) >= 0) {
        if (QUIET.indexOf(tool) >= 0)
            return { kind: "look", what: "", why: "" };
        const at = [i.file_path, i.notebook_path, i.path].filter(p => p !== undefined && p !== null && p !== "").map(String), names = [i.pattern, i.glob].filter(p => p !== undefined && p !== null).map(String);
        const far = cwd === "" || at.some(p => !within(p, cwd)) || (tool === "Glob" && names.some(n => /^[\/~]|\.\.|\{[^}]*[\/~]/.test(n)));
        return { kind: "look", what: text(names.concat(at).join("\n"), 400), why: at.concat(names).some(p => SECRET.test(p)) ? "secret" : far ? "outside" : "" };
    }
    if (EDITS.indexOf(tool) >= 0) {
        const at = String(i.file_path ?? i.notebook_path ?? "");
        return { kind: "edit", what: text(at, 400), why: fileWhy(at, cwd) };
    }
    if (tool === "WebFetch" || tool === "WebSearch")
        return { kind: "web", what: text(i.url ?? i.query ?? "", 400), why: "net" };
    return { kind: "tool", what: text(tool.replace(/^mcp__/, "").replace(/__/g, " › "), 120), why: "unknown" };
}
function fileWhy(path, cwd) {
    const p = plainPath(path, cwd);
    if (p === "" || cwd === "")
        return "outside";
    if (SECRET.test(p))
        return "secret";
    if (ROOTS.test(p) || /\/\.git(\/|$)/.test(p))
        return "roots";
    return within(p, cwd) ? "" : "outside";
}
// The folder it works in, or "" for one that is nobody's project: the home
// folder itself and what is above it.
function ground(cwd, home) {
    const at = cwd.startsWith("/") ? plainPath(cwd, "") : "";
    return at === "" || at === "/" || at === home || (home !== "" && home.startsWith(at + "/")) || /^(\/var)?\/(home|Users)(\/[^\/]+)?$|^\/root$/.test(at) ? "" : at;
}
function within(path, cwd) {
    const p = plainPath(path, cwd);
    return p !== "" && cwd !== "" && (p === cwd || p.startsWith(cwd + "/"));
}
// how: "ask" me each time, grant what only "look"s, or "most" but the risky.
function granted(it, how) {
    if (it.why !== "" || it.kind === "talk")
        return false;
    return how === "most" ? true : how === "look" ? it.kind === "look" : false;
}
