.pragma library

// The AI programs the shell knows, how to find them and what each can be
// asked for. kind: "app" has a window, "cli" runs in a terminal, "local" runs
// models on this computer. bins: its commands; ids: its desktop entry (part
// of the id, lower case). doors: [word, icon, arguments or address].
// limits: whose figures Ryoku's collectors write ("claude" and so on).
const KNOWN = [
    { id: "ryoni", name: "Ryoni", kind: "app", bins: ["ryoni"], ids: ["ryoku-ryoni", "ryoni"], icon: "ryoni", procs: [], doors: [["aiNewChat", "plus", ["ryoni://view/new-chat"]], ["aiInbox", "tray", ["ryoni://view/inbox"]], ["aiBots", "user", ["ryoni://view/bots"]], ["aiVision", "eye", ["ryoni://vision"]]] },
    { id: "oni", name: "Oni Helper", kind: "app", bins: ["oni-helper"], ids: ["dev.ryoku.onihelper"], icon: "dev.ryoku.OniHelper", run: ["summon"], procs: [], doors: [["aiSelection", "search", ["open"]], ["settings", "gear", ["settings"]]] },
    { id: "claude", name: "Claude", kind: "app", mark: "claude", bins: ["claude-desktop"], ids: ["com.anthropic.claude", "claude-desktop"], limits: "claude", procs: ["claude-desktop"], doors: [["aiNewChat", "plus", ["claude://claude.ai/new?surface=chat"]], ["aiNewWork", "terminal", ["claude://code/new"]], ["aiGoOn", "play", ["claude://code/continue?session=last"]]] },
    { id: "claudecode", name: "Claude Code", kind: "cli", mark: "claudecode", bins: ["claude"], limits: "claude", link: "claude", doors: [["aiResume", "play", ["--resume"]]] },
    { id: "chatgpt", name: "ChatGPT", kind: "app", mark: "openai", bins: ["chatgpt", "chatgpt-desktop"], ids: ["com.openai.chatgpt", "chatgpt"], limits: "codex" },
    { id: "codex", name: "Codex", kind: "cli", mark: "codex", bins: ["codex"], limits: "codex", link: "codex", doors: [["aiResume", "play", ["resume"]]] },
    { id: "opencode", name: "OpenCode", kind: "cli", mark: "opencode", bins: ["opencode"], limits: "opencode", doors: [["aiGoOn", "play", ["--continue"]]] },
    { id: "hermes", name: "Hermes", kind: "cli", mark: "hermesagent", bins: ["hermes"], doors: [["aiGoOn", "play", ["--continue"]]] },
    { id: "gemini", name: "Gemini CLI", kind: "cli", mark: "geminicli", bins: ["gemini"] },
    { id: "antigravity", name: "Antigravity", kind: "app", mark: "antigravity", bins: ["antigravity"], ids: ["antigravity"] },
    { id: "copilot", name: "Copilot CLI", kind: "cli", mark: "githubcopilot", bins: ["copilot"], doors: [["aiGoOn", "play", ["--continue"]]] },
    { id: "grok", name: "Grok", kind: "cli", mark: "grok", bins: ["grok"], limits: "grok" },
    { id: "cursor", name: "Cursor", kind: "app", mark: "cursor", bins: ["cursor"], ids: ["cursor"] },
    { id: "cursoragent", name: "Cursor Agent", kind: "cli", mark: "cursor", bins: ["cursor-agent"] },
    { id: "windsurf", name: "Windsurf", kind: "app", mark: "windsurf", bins: ["windsurf"], ids: ["windsurf"] },
    { id: "kiro", name: "Kiro", kind: "app", mark: "kiro", bins: ["kiro"], ids: ["kiro"] },
    { id: "trae", name: "Trae", kind: "app", mark: "trae", bins: ["trae"], ids: ["trae"] },
    { id: "amp", name: "Amp", kind: "cli", mark: "amp", bins: ["amp"] },
    { id: "qwen", name: "Qwen Code", kind: "cli", mark: "qwen", bins: ["qwen"] },
    { id: "kimi", name: "Kimi", kind: "cli", mark: "kimi", bins: ["kimi"] },
    { id: "vibe", name: "Mistral Vibe", kind: "cli", mark: "mistral", bins: ["vibe"] },
    { id: "junie", name: "Junie", kind: "cli", mark: "junie", bins: ["junie"] },
    { id: "kilo", name: "Kilo Code", kind: "cli", mark: "kilocode", bins: ["kilo", "kilocode"] },
    { id: "cline", name: "Cline", kind: "cli", mark: "cline", bins: ["cline"] },
    { id: "openhands", name: "OpenHands", kind: "cli", mark: "openhands", bins: ["openhands"] },
    { id: "droid", name: "Droid", kind: "cli", bins: ["droid"] },
    { id: "crush", name: "Crush", kind: "cli", bins: ["crush"] },
    { id: "aider", name: "Aider", kind: "cli", bins: ["aider"] },
    { id: "pi", name: "Pi", kind: "cli", bins: ["pi-coding-agent", "omp"] },
    // Written in Rust, or with a Rust heart.
    { id: "goose", name: "Goose", kind: "app", mark: "goose", bins: ["goose-desktop"], ids: ["goose", "block.goose"] },
    { id: "goosecli", name: "Goose", kind: "cli", mark: "goose", bins: ["goose"], run: ["session"], doors: [["aiResume", "play", ["session", "--resume"]]] },
    { id: "zed", name: "Zed", kind: "app", bins: ["zed", "zeditor"], ids: ["dev.zed.zed"], icon: "zed" },
    { id: "warp", name: "Warp", kind: "app", bins: ["warp-terminal"], ids: ["dev.warp.warp"], icon: "dev.warp.Warp" },
    { id: "aichat", name: "AIChat", kind: "cli", bins: ["aichat"] },
    { id: "forge", name: "Forge", kind: "cli", bins: ["forgecode"] },
    { id: "moly", name: "Moly", kind: "app", bins: ["moly", "moly-ai"], ids: ["moly"] },
    { id: "aqbot", name: "AQBot", kind: "app", bins: ["aqbot"], ids: ["aqbot"] },
    { id: "jan", name: "Jan", kind: "local", bins: ["jan"], ids: ["ai.jan.jan", "jan.ai"], icon: "ai.jan.Jan" },
    { id: "lmstudio", name: "LM Studio", kind: "local", mark: "lmstudio", bins: ["lm-studio", "lmstudio"], ids: ["lm-studio", "lmstudio"] },
    { id: "ollama", name: "Ollama", kind: "localcli", mark: "ollama", bins: ["ollama"] },
    { id: "cherry", name: "Cherry Studio", kind: "app", mark: "cherrystudio", bins: ["cherry-studio"], ids: ["cherrystudio", "cherry-studio"] },
    { id: "lobehub", name: "LobeHub", kind: "app", mark: "lobehub", bins: ["lobehub"], ids: ["lobehub"] },
    { id: "alpaca", name: "Alpaca", kind: "local", bins: ["alpaca"], ids: ["com.jeffser.alpaca"], icon: "com.jeffser.Alpaca" },
    { id: "gpt4all", name: "GPT4All", kind: "local", bins: ["gpt4all"], ids: ["gpt4all"], icon: "io.gpt4all.gpt4all" },
    { id: "perplexity", name: "Perplexity", kind: "app", mark: "perplexity", bins: ["perplexity"], ids: ["perplexity"] }
];

// Where programs of this kind are put, beside $PATH: the shell is started
// before a terminal has added them.
const PROBE = 'PATH="$PATH:$HOME/.local/bin:$HOME/.cargo/bin:$HOME/.opencode/bin:$HOME/.bun/bin:$HOME/.npm-global/bin:$HOME/go/bin:$HOME/.grok/bin:$HOME/.lmstudio/bin"; for b in "$@"; do p=$(command -v -- "$b" 2>/dev/null) && case $p in /*) printf "%s\\t%s\\n" "$b" "$p";; esac; done; :';
function bins(own) {
    return [].concat(...KNOWN.map(k => k.bins)).concat((own || []).filter(o => o.cmd).map(o => o.cmd.split(" ")[0])).filter((b, i, all) => all.indexOf(b) === i);
}
function readProbe(text) {
    const out = {};
    for (const line of String(text || "").split("\n")) {
        const at = line.indexOf("\t");
        if (at > 0)
            out[line.slice(0, at)] = line.slice(at + 1);
    }
    return out;
}

// Which of the commands run now. Only the name of each is read out of the
// list of processes, never what it was started with.
const RUNNING = 'ps -eo comm=,args= 2>/dev/null | awk -v want="$1" \'BEGIN { n = split(want, w, " "); for (i = 1; i <= n; i++) ok[w[i]] = 1 } { c = ""; for (i = 2; i <= 3; i++) { b = $i; sub(/.*\\//, "", b); sub(/\\.(js|mjs|cjs|py)$/, "", b); if (b in ok) { c = b; break } if (i == 2 && b !~ /^(node|bun|deno|python[0-9.]*|sh|bash)$/) break } if (c == "" && ($1 in ok)) c = $1; if (c != "" && $3 !~ /^(serve|mcp|mcp-server|app-server|daemon)$/) seen[c] = 1 } END { for (c in seen) print c }\'';

// A desktop entry of a known one: its id is exactly one of ours, or ends so.
function entryOf(known, entries) {
    for (const want of known.ids || []) {
        const e = entries.find(e => {
            const id = String(e.id || "").toLowerCase().replace(/\.desktop$/, "");
            return id === want || id.endsWith("." + want);
        });
        if (e)
            return e;
    }
    return null;
}
// Might be one too: what it says of itself.
function looksLike(entry) {
    const text = [entry.name, entry.genericName, entry.comment].concat(Array.from(entry.keywords || [])).join(" ");
    return /\b(AI|LLM|GPT|ChatGPT|Claude|Gemini|Copilot|Ollama|DeepSeek|Mistral|AI-powered|artificial intelligence)\b/.test(text);
}

// ── Limits: Ryoku's collectors write one file for each (~/.cache/<id>-usage.json)
function share(v) {
    const n = parseFloat(v);
    return isFinite(n) ? Math.max(0, Math.min(100, n * 100)) : -1;
}
function readLimits(id, text, now) {
    let d = null;
    try {
        d = JSON.parse(text);
    } catch (e) {
        return null;
    }
    if (!d || typeof d !== "object")
        return null;
    const list = [];
    const add = (mins, pct, reset) => {
        // One whose time has come has begun anew.
        if (pct >= 0 && mins > 0)
            list.push({
                mins: mins,
                pct: reset > 0 && reset <= now ? 0 : Math.round(pct),
                reset: reset > now ? reset : 0
            });
    };
    if (Array.isArray(d.windows) && d.windows.length > 0) {
        for (const w of d.windows)
            add(parseInt(w.minutes) || 0, share(w.utilization), parseInt(w.reset) || 0);
    } else if (id !== "opencode") {
        // OpenCode has no limit of its own; the share in its file is of a
        // made-up one.
        for (const k of [["5h", 300], ["7d", 10080]])
            if (String(d[k[0] + "-utilization"] ?? "") !== "")
                add(k[1], share(d[k[0] + "-utilization"]), parseInt(d[k[0] + "-reset"]) || 0);
    }
    const plan = String(d._plan || "");
    const out = {
        id: id,
        list: list.sort((a, b) => a.mins - b.mins),
        plan: plan === "local messages" ? "" : plan,
        today: Math.max(0, parseInt(d._today_tokens) || 0),
        cost: Math.max(0, Number(d._cost_today) || 0),
        stale: d._source === "stale",
        full: d.status === "rejected" || String(d._limit_reached_type || "") !== ""
    };
    return out.list.length > 0 || out.today > 0 ? out : null;
}
// When a window would be used up at the pace so far; 0 when it will not be.
function spentAt(w, now) {
    if (!w || w.reset <= now || w.pct <= 0 || w.pct >= 100)
        return 0;
    const all = w.mins * 60, gone = all - (w.reset - now);
    if (gone < all * 0.05)
        return 0;
    const at = now + (100 - w.pct) / w.pct * gone;
    return at < w.reset ? Math.round(at) : 0;
}
function tokens(n) {
    return n >= 1e9 ? (n / 1e9).toFixed(1) + " B" : n >= 1e6 ? (n / 1e6).toFixed(1) + " M" : n >= 1000 ? Math.round(n / 1000) + " k" : String(n);
}
