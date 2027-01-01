.pragma library

// Finding things by name for the launcher (Apps.qml), and its small sums.
// Plain functions, no shell in them, so they can be tried on their own.

function fold(s) {
    return String(s ?? "").normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase();
}
// One folded letter for each letter, so found places fit the shown name.
function letters(s) {
    return [...String(s ?? "")].map(c => fold(c)[0] ?? " ");
}

// How well `name` answers `query` (both folded): { score 0..100, marks } or
// null. marks are the places of the letters found.
function match(query, name) {
    const q = [...query], n = letters(name);
    if (q.length === 0 || n.length === 0)
        return null;
    const text = n.join("");
    const run = (at, len) => Array.from({
            length: len
        }, (_, i) => at + i);
    const at = text.indexOf(query);
    if (at === 0)
        return {
            score: text.length === query.length ? 100 : 90 - Math.min(8, (text.length - query.length) * 0.3),
            marks: run(0, q.length)
        };
    const start = i => i === 0 || !/[a-z0-9\u3040-\u9fff]/.test(n[i - 1]);
    if (at > 0) {
        for (let i = at; i >= 0; i = text.indexOf(query, i + 1))
            if (start(i))
                return {
                    score: 78 - Math.min(8, i * 0.3),
                    marks: run(i, q.length)
                };
    }
    // The first letters of its words: "vsc" is Visual Studio Code.
    const heads = [];
    for (let i = 0; i < n.length; i++)
        if (n[i] !== " " && start(i))
            heads.push(i);
    if (q.length > 1 && heads.map(i => n[i]).join("").startsWith(query))
        return {
            score: 72,
            marks: heads.slice(0, q.length)
        };
    if (at > 0)
        return {
            score: 58 - Math.min(8, at * 0.3),
            marks: run(at, q.length)
        };
    // Its letters in order, close together: "frfx" is Firefox.
    if (q.length < 3)
        return null;
    const marks = [];
    let from = 0;
    for (const c of q) {
        const i = n.indexOf(c, from);
        if (i < 0)
            return null;
        marks.push(i);
        from = i + 1;
    }
    const spread = marks[marks.length - 1] - marks[0] + 1 - q.length;
    if (!start(marks[0]) || spread > q.length * 1.5)
        return null;
    return {
        score: 40 - spread * 2,
        marks: marks
    };
}

// The best answer among a thing's name and the other words it goes by.
function find(query, name, others) {
    const m = match(query, name);
    let best = m;
    for (const o of others ?? []) {
        const k = match(query, o);
        // Another word counts for less, and only as a whole or its start.
        if (k && k.score >= 58 && k.score * 0.6 > (best?.score ?? 0))
            best = {
                score: k.score * 0.6,
                marks: m?.marks ?? []
            };
    }
    // Several words, each found somewhere: "code visual".
    if (!best && query.includes(" ")) {
        const parts = query.split(/\s+/).filter(p => p !== "").map(p => find(p, name, others));
        if (parts.length > 1 && parts.every(p => p !== null))
            best = {
                score: Math.min(...parts.map(p => p.score)) * 0.8,
                marks: [].concat(...parts.map(p => p.marks))
            };
    }
    return best;
}

// Used often and lately, 0..1: `n` openings, the last one `days` ago.
function warmth(n, days) {
    if (!(n > 0))
        return 0;
    return (1 - Math.exp(-n / 6)) * Math.pow(0.5, Math.max(0, days) / 21);
}

// A sum with + - * / % ^ and brackets, worked out here: a number, or null
// when it is not one (or only a bare number). Never evaluated as code.
// "1,234,567" and "1,234.5" group by thousands everywhere; "1,000" only where
// the comma is not the decimal mark (`comma`).
function sum(text, comma) {
    const s = String(text).replace(/\s+/g, "").replace(/(^|[^\d.,])(\d{1,3}(?:,\d{3})+)(\.\d+)?(?![\d.,])/g, (all, before, whole, part) => part || !comma || whole.split(",").length > 2 ? before + whole.replace(/,/g, "") + (part ?? "") : all).replace(/,/g, ".").replace(/×/g, "*").replace(/÷/g, "/").replace(/−/g, "-").replace(/\*\*/g, "^").replace(/([\d.)π])(?=[(√π])/g, "$1*").replace(/([)π])(?=[\d.])/g, "$1*").replace(/π/g, "(" + Math.PI + ")");
    if (s === "" || s.length > 200 || !/^[0-9.+\-*\/%^()√]+$/.test(s) || !/\d/.test(s) || !(/[+\-*\/%^]/.test(s.slice(1)) || /[√(]/.test(s)))
        return null;
    let i = 0, depth = 0;
    const fail = () => {
        throw new Error("not a sum");
    };
    function atom() {
        if (++depth > 100)
            fail();
        let v;
        if (s[i] === "-" || s[i] === "+") {
            const neg = s[i++] === "-";
            v = power();
            v = neg ? -v : v;
        } else if (s[i] === "√") {
            i++;
            v = Math.sqrt(atom());
        } else if (s[i] === "(") {
            i++;
            v = plus();
            if (s[i++] !== ")")
                fail();
        } else {
            const m = s.slice(i).match(/^(\d+\.?\d*|\.\d+)/);
            if (!m)
                fail();
            i += m[0].length;
            v = Number(m[0]);
        }
        // 15% is 0.15, unless a number follows: then it is the remainder.
        while (s[i] === "%" && !/[\d.(]/.test(s[i + 1] ?? "")) {
            i++;
            v /= 100;
        }
        depth--;
        return v;
    }
    function power() {
        const a = atom();
        if (s[i] === "^") {
            i++;
            return Math.pow(a, power());
        }
        return a;
    }
    function times() {
        let a = power();
        while (s[i] === "*" || s[i] === "/" || s[i] === "%") {
            const op = s[i++], b = power();
            a = op === "*" ? a * b : (op === "/" ? a / b : a % b);
        }
        return a;
    }
    function plus() {
        let a = times();
        while (s[i] === "+" || s[i] === "-") {
            const op = s[i++], b = times();
            a = op === "+" ? a + b : a - b;
        }
        return a;
    }
    try {
        const v = plus();
        return i === s.length && isFinite(v) ? Number(v.toPrecision(12)) : null;
    } catch (e) {
        return null;
    }
}
// Units and money ("10 usd to eur", "5 km in mi"): for qalc, when there is one.
function isUnits(text) {
    return /^[\d.,\s(]+[a-zA-Z°€$£%\/^0-9\s.]*\s(to|in|la|în)\s+\S+/.test(String(text));
}

// The name with its found letters marked, as styled text.
function marked(name, marks, color) {
    const safe = c => c === "&" ? "&amp;" : (c === "<" ? "&lt;" : (c === ">" ? "&gt;" : c));
    const on = {};
    for (const m of marks ?? [])
        on[m] = true;
    let out = "", open = false;
    [...String(name ?? "")].forEach((c, i) => {
        if (on[i] && !open)
            out += `<font color="${color}">`;
        if (!on[i] && open)
            out += "</font>";
        open = on[i] === true;
        out += safe(c);
    });
    return out + (open ? "</font>" : "");
}

// ── Games installed on this computer
// One record for each, ended by \x1e: "steam\tid\tlast played\tname" with
// "capsule=", "hero=", "header=", "logo=" lines; or a launcher's own library
// file ("heroic\trunner\n<json>", "have\trunner\n<json>") or its database
// rows ("lutris\tslug\tlast\tname").
const libraryScript = `
seen=
for root in "$HOME/.local/share/Steam" "$HOME/.steam/steam" "$HOME/.steam/debian-installation" "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam" "$HOME/.var/app/com.valvesoftware.Steam/data/Steam" "$HOME/snap/steam/common/.local/share/Steam"; do
  [ -d "$root/steamapps" ] || continue
  real=$(readlink -f "$root"); case ":$seen:" in *":$real:"*) continue;; esac; seen="$seen:$real"
  c="$root/appcache/librarycache"
  { printf '%s\\n' "$root/steamapps"; [ -f "$root/steamapps/libraryfolders.vdf" ] && sed -n 's/^[[:space:]]*"path"[[:space:]]*"\\(.*\\)"[[:space:]]*$/\\1\\/steamapps/p' "$root/steamapps/libraryfolders.vdf"; } | while IFS= read -r lib; do readlink -f "$lib"; done | sort -u | while IFS= read -r lib; do
    for f in "$lib"/appmanifest_*.acf; do [ -f "$f" ] && printf '%s\\0' "$f"; done
  done | xargs -0 -r awk 'FNR==1{if(id!="")print id "\\t" last "\\t" name; id="";last=0;name=""} /^[ \\t]*"(appid|name|LastPlayed)"/{k=$1; gsub(/"/,"",k); v=$0; sub(/^[ \\t]*"[^"]*"[ \\t]*"/,"",v); sub(/"[ \\t\\r]*$/,"",v); if(k=="appid")id=v; else if(k=="name"&&name=="")name=v; else if(k=="LastPlayed")last=v} END{if(id!="")print id "\\t" last "\\t" name}' | sort -u -k1,1 | while IFS="$(printf '\\t')" read -r id last name; do
    case $id in ''|*[!0-9]*) continue;; esac
    printf 'steam\\t%s\\t%s\\t%s\\n' "$id" "$last" "$name"
    mine() { for g in "$root"/userdata/*/config/grid/"$id$1".*; do case "$g" in *.png|*.jpg|*.jpeg|*.webp|*.gif) [ -s "$g" ] && { printf '%s=%s\\n' "$2" "$g"; return 0; };; esac; done; return 1; }
    pick() { what=$1; e=$2; shift 2; for k in "$@"; do for g in "$c/$id"_"$k.$e" "$c/$id/$k.$e" "$c/$id"/*/"$k.$e"; do [ -s "$g" ] && { printf '%s=%s\\n' "$what" "$g"; return 0; }; done; done; }
    mine p capsule || pick capsule jpg library_600x900 library_capsule
    mine _hero hero || pick hero jpg library_hero
    mine '' header || pick header jpg header library_header
    mine _logo logo || pick logo png logo
    printf '\\036'
  done
done
for d in "$HOME/.config/heroic" "$HOME/.var/app/com.heroicgameslauncher.hgl/config/heroic"; do
  [ -d "$d" ] || continue
  for p in legendary:legendaryConfig/legendary/installed.json gog:gog_store/installed.json nile:nile_config/nile/installed.json; do
    [ -s "$d/\${p#*:}" ] && { printf 'have\\t%s\\n' "\${p%%:*}"; cat "$d/\${p#*:}"; printf '\\036'; }
  done
  for r in legendary gog nile; do
    [ -s "$d/store_cache/\${r}_library.json" ] && { printf 'heroic\\t%s\\n' "$r"; cat "$d/store_cache/\${r}_library.json"; printf '\\036'; }
  done
  [ -s "$d/sideload_apps/library.json" ] && { printf 'heroic\\tsideload\\n'; cat "$d/sideload_apps/library.json"; printf '\\036'; }
done
command -v sqlite3 >/dev/null 2>&1 && for d in "$HOME/.local/share/lutris" "$HOME/.var/app/net.lutris.Lutris/data/lutris"; do
  [ -s "$d/pga.db" ] || continue
  sqlite3 -readonly -separator "$(printf '\\t')" "$d/pga.db" "select slug, coalesce(lastplayed,0), name from games where installed=1 and slug<>''" 2>/dev/null | while IFS="$(printf '\\t')" read -r slug last name; do
    case $slug in */*|.*) continue;; esac
    printf 'lutris\\t%s\\t%s\\t%s\\n' "$slug" "$last" "$name"
    for b in "$d" "$HOME/.cache/lutris"; do for e in jpg png webp; do
      [ -s "$b/coverart/$slug.$e" ] && printf 'capsule=%s\\n' "$b/coverart/$slug.$e"; [ -s "$b/banners/$slug.$e" ] && printf 'header=%s\\n' "$b/banners/$slug.$e"
    done; done
    printf '\\036'
  done
done
exit 0
`;
// Steam's tools and runtimes, which are not played.
const steamTools = ["431960", "228980", "250820", "1070560", "1391110", "1628350", "1493710", "2180100", "2805730", "3658110", "4183110", "365670", "1905180"];

function readLibrary(text) {
    const games = [], have = {}, shelves = [];
    for (const part of String(text).split("\x1e")) {
        const nl = part.indexOf("\n");
        if (nl < 0)
            continue;
        const head = part.slice(0, nl).split("\t"), rest = part.slice(nl + 1);
        if (head[0] === "steam" || head[0] === "lutris") {
            const [kind, id, last] = head, name = head.slice(3).join(" ").trim();
            if (name === "" || (kind === "steam" && (steamTools.includes(id) || /^(Proton\b|Steam Linux Runtime|Steamworks)/i.test(name))))
                continue;
            const g = {
                key: kind === "steam" ? id : kind + ":" + id,
                launcher: kind,
                store: kind === "steam" ? "Steam" : "Lutris",
                id: id,
                name: name,
                last: Number(last) || 0
            };
            for (const line of rest.split("\n")) {
                const m = line.match(/^(capsule|hero|header|logo)=(.+)$/);
                if (m && !g[m[1]])
                    g[m[1]] = m[2];
            }
            games.push(g);
            continue;
        }
        let doc = null;
        try {
            doc = JSON.parse(rest);
        } catch (e) {
            continue;
        }
        if (head[0] === "have") {
            const list = Array.isArray(doc) ? doc : (Array.isArray(doc?.installed) ? doc.installed : Object.keys(doc ?? {}));
            // Heroic may be here twice, its own and the Flatpak.
            have[head[1]] = (have[head[1]] ?? []).concat(list.map(x => String(typeof x === "string" ? x : (x?.appName ?? x?.app_name ?? x?.id ?? ""))));
        } else if (head[0] === "heroic") {
            shelves.push([head[1], doc?.library ?? doc?.games ?? []]);
        }
    }
    const web = u => /^(https:\/\/|\/)/.test(String(u ?? "")) ? String(u) : "";
    for (const [runner, list] of shelves)
        for (const g of Array.isArray(list) ? list : []) {
            const id = String(g?.app_name ?? "");
            if (id === "" || games.some(o => o.key === "heroic:" + runner + ":" + id) || !g.title || g.install?.is_dlc || !(have[runner]?.includes(id) || (runner === "sideload" && g.is_installed !== false)))
                continue;
            games.push({
                key: "heroic:" + runner + ":" + id,
                launcher: "heroic",
                runner: runner,
                store: ({
                        legendary: "Epic",
                        gog: "GOG",
                        nile: "Amazon"
                    })[runner] ?? "Heroic",
                id: id,
                name: String(g.title),
                last: 0,
                capsule: web(g.art_square),
                hero: web(g.art_background) || web(g.art_cover),
                header: web(g.art_cover),
                logo: web(g.art_logo)
            });
        }
    return games;
}
// What starts it.
function playCommand(g) {
    if (g.launcher === "steam")
        return ["xdg-open", "steam://rungameid/" + g.id];
    if (g.launcher === "lutris")
        return ["xdg-open", "lutris:rungame/" + encodeURIComponent(g.id)];
    return ["xdg-open", "heroic://launch/" + g.runner + "/" + encodeURIComponent(g.id)];
}
