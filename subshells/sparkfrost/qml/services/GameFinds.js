.pragma library
.import "HikariLink.js" as Hikari

// Which game a launcher started, read from the marks launchers leave on the
// processes they start, and where each launcher keeps its pictures. The
// scripts only read files of this user; the readers below are pure
// functions, so they can be tested on their own.

// ── What runs
// Prints "env <pid>/environ:NAME=value", "cmd <pid>/cmdline:argument",
// "dir <pid>/… <path>" and "com <pid>/comm:name" lines.
const scanScript = `cd /proc || exit 0
marks='^(SteamAppId|SteamGameId|HEROIC_APP_NAME|HEROIC_APP_RUNNER|HEROIC_APP_SOURCE|HIKARI_APP_NAME|HIKARI_STORE|INST_NAME|INST_DIR)=.'
env=$(grep -azHsE "$marks" [0-9]*/environ 2>/dev/null | tr '\\n\\0' ' \\n')
cmd=$({ grep -azHsE '^-epicapp=.|^lutris-wrapper: .' [0-9]*/cmdline; grep -azHsE -A1 '(^|/)(lutris-wrapper|bottles-cli)$|^(-p|--program)$' [0-9]*/cmdline; } 2>/dev/null | tr '\\n\\0' ' \\n' | grep -aE 'epicapp=|lutris|bottles|^[0-9]+/cmdline-')
dir=$(find [0-9]*/cwd [0-9]*/exe -maxdepth 0 -lname '*/apps/*' -printf '%p %l\\n' 2>/dev/null | grep -E '/itch(io)?/')
[ -n "$env" ] && printf '%s\\n' "$env" | sed 's/^/env /'
[ -n "$cmd" ] && printf '%s\\n' "$cmd" | sed 's/^/cmd /'
[ -n "$dir" ] && printf '%s\\n' "$dir" | sed 's/^/dir /'
for p in $(printf '%s\\n%s\\n%s\\n' "$env" "$cmd" "$dir" | sed -n 's/^\\([0-9][0-9]*\\)\\/.*/\\1/p' | sort -u | head -n 200); do
  read -r c < "$p/comm" 2>/dev/null && printf 'com %s/comm:%s\\n' "$p" "$c"
done
exit 0
`;

// Programs Steam starts that are not games, and helpers that say nothing.
const notGames = ["431960", "228980", "250820", "1070560", "1391110", "1628350", "1493710", "2180100", "2805730", "3658110", "4183110", "365670", "1905180"];
const helpers = /^(steam|reaper|wine|services\.exe|winedevice|explorer\.exe|plugplay|svchost|rpcss|tabtip|conhost|start\.exe|cmd\.exe|python|sh$|bash|env$|pv-|srt-|pressure|gamescope|gamemode|mangohud|umu|proton|java-|lutris|bottles|legendary|gogdl|nile|heroic|bwrap|xalia|crash|sleep)/i;
const outsiders = /^(firefox|chrom|brave|vivaldi|opera|zen|librewolf|msedge|discord|vesktop|spotify|obs|quickshell|qs$)/i;

function markOf(m) {
    if (m.HIKARI_APP_NAME && m.HIKARI_STORE && m.HIKARI_STORE !== "steam")
        return {
            launcher: "hikari",
            store: Hikari.storeName(m.HIKARI_STORE),
            id: m.HIKARI_APP_NAME,
            key: Hikari.keyOf(m.HIKARI_STORE, m.HIKARI_APP_NAME)
        };
    if (m.HEROIC_APP_NAME) {
        const runner = m.HEROIC_APP_RUNNER || "legendary";
        return {
            launcher: "heroic",
            store: ({
                    legendary: "Epic Games",
                    gog: "GOG",
                    nile: "Amazon Games",
                    sideload: "Heroic"
                })[runner] ?? "Heroic",
            runner: runner,
            id: m.HEROIC_APP_NAME
        };
    }
    if (m.epicapp)
        return {
            launcher: "epic",
            store: "Epic Games",
            id: m.epicapp
        };
    if (m.lutris)
        return {
            launcher: "lutris",
            store: "Lutris",
            id: slug(m.lutris),
            name: m.lutris
        };
    if (m.bottles)
        return {
            launcher: "bottles",
            store: "Bottles",
            id: m.bottles,
            name: m.bottles
        };
    if (m.INST_NAME && m.INST_DIR)
        return {
            launcher: "prism",
            store: "Minecraft",
            id: m.INST_DIR,
            name: "Minecraft · " + m.INST_NAME
        };
    if (m.itch)
        return {
            launcher: "itch",
            store: "itch.io",
            id: m.itch
        };
    // A program you added to Steam yourself carries a 64-bit number whose
    // upper half names its pictures.
    const whole = String(m.SteamGameId ?? "");
    if (/^\d{13,20}$/.test(whole))
        return {
            launcher: "steam",
            store: "Steam",
            id: String(shortcutId(whole)),
            shortcut: true
        };
    const app = [m.SteamAppId, m.SteamGameId].find(x => /^\d{2,10}$/.test(x ?? "") && Number(x) > 0 && Number(x) < 2147483647);
    if (app && !notGames.includes(app))
        return {
            launcher: "steam",
            store: "Steam",
            id: app
        };
    return null;
}

// The upper 32 bits of a decimal 64-bit number (it does not fit a double).
function shortcutId(decimal) {
    let rest = 0, q = "";
    for (let round = 0, s = String(decimal); round < 2; round++) {
        q = "";
        rest = 0;
        for (const c of s) {
            const v = rest * 10 + Number(c);
            q += Math.floor(v / 65536);
            rest = v % 65536;
        }
        s = q.replace(/^0+(?=\d)/, "");
        q = s;
    }
    return Number(q);
}

function slug(name) {
    return String(name).normalize("NFKD").replace(/[\u0300-\u036f]/g, "").toLowerCase().replace(/['’]/g, "").replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
}

// The scan's text → { byPid: { pid: game }, games: [game] }, each game with
// the names of its own processes (`procs`), to know its window by.
function readScan(text) {
    const marks = {}, names = {};
    const at = pid => marks[pid] ?? (marks[pid] = {});
    for (const line of String(text).split("\n")) {
        const m = line.match(/^(env|cmd|dir|com) (\d+)\/(\w+)([:\- ])(.*)$/);
        if (!m)
            continue;
        const pid = m[2], rest = m[5];
        if (m[1] === "env") {
            const i = rest.indexOf("=");
            if (i > 0)
                at(pid)[rest.slice(0, i)] = rest.slice(i + 1);
        } else if (m[1] === "com") {
            names[pid] = rest;
        } else if (m[1] === "dir") {
            const d = rest.match(/^(.*\/apps\/[^/]+)/);
            if (d)
                at(pid).itch = d[1];
        } else {
            const e = rest.match(/^-epicapp=(.+)$/), l = rest.match(/^lutris-wrapper: (.+)$/);
            const o = at(pid);
            if (e)
                o.epicapp = e[1];
            else if (l)
                o.lutris = l[1];
            else if (m[4] === ":")
                o.waits = /lutris-wrapper$/.test(rest) ? "lutris" : (/bottles-cli$/.test(rest) ? "cli" : (o.waits === "cli" && /^(-p|--program)$/.test(rest) ? "bottles" : o.waits));
            else if (o.waits === "lutris" || o.waits === "bottles") {
                o[o.waits] = rest;
                o.waits = "";
            }
        }
    }
    const byPid = {}, games = {};
    for (const pid in marks) {
        const comm = names[pid] ?? "";
        if (outsiders.test(comm))
            continue;
        const g = markOf(marks[pid]);
        if (!g)
            continue;
        g.key = g.key ? g.key : g.launcher === "steam" ? g.id : g.launcher + ":" + (g.runner ? g.runner + ":" : "") + g.id;
        const known = games[g.key] ?? (games[g.key] = Object.assign(g, {
                procs: []
            }));
        if (comm !== "" && !helpers.test(comm) && !known.procs.includes(comm.toLowerCase()))
            known.procs.push(comm.toLowerCase());
        byPid[pid] = known;
    }
    return {
        byPid: byPid,
        games: Object.values(games)
    };
}

// The running game a window belongs to, or null: by the number in its class,
// by a process of the same name, and for a window that is plainly a game's,
// the only game running.
function gameOfWindow(cls, title, games) {
    const c = String(cls ?? "").toLowerCase();
    if (c === "" || games.length === 0)
        return null;
    const id = c.match(/^steam_app_(\d+)$/)?.[1];
    if (id && Number(id) > 0) {
        const same = games.find(g => g.launcher === "steam" && g.id === id);
        if (same)
            return same;
    }
    const bare = c.replace(/\.exe$/, "");
    const own = games.find(g => g.procs.some(p => {
                const q = p.replace(/\.exe$/, "");
                return q.length >= 3 && (bare === q || (p.length >= 15 ? bare.startsWith(q) || c.startsWith(p) : bare.startsWith(q + ".")));
            }));
    if (own)
        return own;
    // Titles can say anything (a browser tab about a game), so they count
    // only for windows that are plainly a game's.
    if (!/^steam_app_|\.exe$|^wine|gamescope|^minecraft/.test(c))
        return null;
    const t = String(title ?? "").toLowerCase();
    const named = games.find(g => g.name && t.includes(g.name.toLowerCase()));
    if (named)
        return named;
    return games.length === 1 && !(id && Number(id) > 0) ? games[0] : null;
}

// ── What it is called and what it looks like
// All print "name=", "capsule=" (tall), "hero=", "header=" (wide), "logo="
// lines; "json" lines carry a library file for the readers below.

// Steam: name from its library, your own art first (userdata/…/grid), then
// its cache, which changed layout twice (<id>_x.jpg, <id>/x.jpg, and
// <id>/<hash>/x.jpg).
const steamScript = `appid=$1; short=$2
for root in "$HOME/.local/share/Steam" "$HOME/.steam/steam" "$HOME/.steam/debian-installation" "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam" "$HOME/.var/app/com.valvesoftware.Steam/data/Steam" "$HOME/snap/steam/common/.local/share/Steam"; do
  [ -d "$root/steamapps" ] || continue
  name=
  [ "$short" = 1 ] || name=$( { printf '%s\\n' "$root/steamapps"; [ -f "$root/steamapps/libraryfolders.vdf" ] && sed -n 's/^[[:space:]]*"path"[[:space:]]*"\\(.*\\)"[[:space:]]*$/\\1\\/steamapps/p' "$root/steamapps/libraryfolders.vdf"; } | while IFS= read -r lib; do f="$lib/appmanifest_$appid.acf"; if [ -f "$f" ]; then sed -n 's/^[[:space:]]*"name"[[:space:]]*"\\(.*\\)"[[:space:]]*$/\\1/p' "$f" | head -n1; break; fi; done )
  c="$root/appcache/librarycache"
  mine() { for f in "$root"/userdata/*/config/grid/"$appid$1".*; do case "$f" in *.png|*.jpg|*.jpeg|*.webp|*.gif) [ -s "$f" ] && { printf '%s' "$f"; return; };; esac; done; return 1; }
  pick() { ext=$1; shift; for kind in "$@"; do for f in "$c/$appid"_"$kind.$ext" "$c/$appid/$kind.$ext" "$c/$appid"/*/"$kind.$ext"; do [ -s "$f" ] && { printf '%s' "$f"; return; }; done; done; }
  printf 'name=%s\\ncapsule=%s\\nhero=%s\\nheader=%s\\nlogo=%s\\n' "$name" "$(mine p || pick jpg library_600x900 library_capsule)" "$(mine _hero || pick jpg library_hero)" "$(mine '' || pick jpg header library_header)" "$(mine _logo || pick png logo)"
  exit 0
done
exit 0
`;

// Heroic: its library file, whole, for heroicFacts.
const heroicScript = `for d in "$HOME/.config/heroic" "$HOME/.var/app/com.heroicgameslauncher.hgl/config/heroic"; do
  case "$1" in sideload) f="$d/sideload_apps/library.json";; *) f="$d/store_cache/$1_library.json";; esac
  [ -s "$f" ] && { cat "$f"; exit 0; }
done
exit 0
`;
// The pictures Heroic has already kept, by the address they came from.
// Prints "kept <n> <path>".
const heroicKeptScript = `n=0
for u in "$@"; do
  h=$(printf '%s' "$u" | sha256sum | cut -d' ' -f1)
  for d in "$HOME/.config/heroic" "$HOME/.var/app/com.heroicgameslauncher.hgl/config/heroic"; do
    [ -s "$d/images-cache/$h" ] && { echo "kept $n $d/images-cache/$h"; break; }
  done
  n=$((n+1))
done
exit 0
`;
// Epic through Legendary or Rare: one file for each game.
const epicScript = `case "$1" in */*|.*) exit 0;; esac
for f in "$HOME/.config/legendary/metadata/$1.json" "$HOME/.config/heroic/legendaryConfig/legendary/metadata/$1.json" "$HOME/.var/app/com.heroicgameslauncher.hgl/config/heroic/legendaryConfig/legendary/metadata/$1.json"; do
  [ -s "$f" ] && { cat "$f"; exit 0; }
done
exit 0
`;
const lutrisScript = `case "$1" in */*|.*|'') exit 0;; esac
cover=; banner=
for d in "$HOME/.local/share/lutris" "$HOME/.cache/lutris" "$HOME/.var/app/net.lutris.Lutris/data/lutris" "$HOME/.var/app/net.lutris.Lutris/cache/lutris"; do
  for e in jpg png webp; do
    [ -z "$cover" ] && [ -s "$d/coverart/$1.$e" ] && cover="$d/coverart/$1.$e"
    [ -z "$banner" ] && [ -s "$d/banners/$1.$e" ] && banner="$d/banners/$1.$e"
  done
done
printf 'capsule=%s\\nheader=%s\\n' "$cover" "$banner"
`;
// Bottles: the picture its library shows for this program.
const bottlesScript = `for d in "$HOME/.local/share/bottles" "$HOME/.var/app/com.usebottles.bottles/data/bottles"; do
  [ -s "$d/library.yml" ] || continue
  t=$(awk -v want="$1" '/^[^ ]/{n="";t=""} /^ +name:/{v=$0;sub(/^ +name: */,"",v);gsub(/^["\\x27]|["\\x27]$/,"",v);if(!/^    /)n=v} /^ +thumbnail:/{v=$0;sub(/^ +thumbnail: */,"",v);gsub(/^["\\x27]|["\\x27]$/,"",v);t=v} n==want&&t!=""{print t;exit}' "$d/library.yml")
  t=$(basename "$(printf '%s' "$t" | sed 's/^grid://')")
  [ -n "$t" ] && for f in "$d"/bottles/*/grids/"$t"; do [ -s "$f" ] && { printf 'capsule=%s\\n' "$f"; exit 0; }; done
done
exit 0
`;
// Prism, MultiMC and PolyMC: the instance's own icon.
const prismScript = `k=$(sed -n 's/^iconKey=//p' "$1/instance.cfg" 2>/dev/null | head -n1)
case "$k" in */*|.*|'') exit 0;; esac
for e in png gif jpg jpeg webp svg; do f="$1/../../icons/$k.$e"; [ -s "$f" ] && { printf 'header=%s\\n' "$f"; exit 0; }; done
exit 0
`;
const itchScript = `f="$1/.itch/receipt.json.gz"; [ -s "$f" ] && gzip -dc "$f" 2>/dev/null; exit 0`;

const scripts = {
    steam: steamScript,
    epic: epicScript,
    heroic: heroicScript,
    lutris: lutrisScript,
    bottles: bottlesScript,
    prism: prismScript,
    itch: itchScript
};

// The command that looks a game up.
function command(game) {
    const s = scripts[game.launcher];
    if (!s)
        return [];
    const args = game.launcher === "heroic" ? [String(game.runner).replace(/[^a-z]/g, "")] : (game.launcher === "steam" ? [game.id, game.shortcut ? "1" : "0"] : [game.id]);
    return ["sh", "-c", s, "sh"].concat(args);
}

function web(u) {
    return /^https:\/\//.test(u ?? "") ? String(u) : "";
}
function parse(text) {
    try {
        return JSON.parse(text);
    } catch (e) {
        return null;
    }
}

// What the command printed → { name, capsule, hero, header, logo, kinds }.
function facts(game, text) {
    const t = String(text);
    if (game.launcher === "heroic") {
        const doc = parse(t), list = doc?.library ?? doc?.games ?? [];
        const g = list.find?.(x => x?.app_name === game.id);
        if (!g)
            return {};
        return {
            name: g.title ?? "",
            capsule: web(g.art_square),
            hero: web(g.art_background),
            header: web(g.art_cover),
            logo: web(g.art_logo),
            kinds: g.extra?.genres ?? []
        };
    }
    if (game.launcher === "epic") {
        const doc = parse(t), pics = doc?.metadata?.keyImages ?? [];
        const url = (...kinds) => web(kinds.map(k => pics.find(p => p?.type === k)?.url).find(u => u));
        return {
            name: doc?.app_title ?? doc?.metadata?.title ?? "",
            capsule: url("DieselGameBoxTall", "OfferImageTall"),
            hero: url("DieselGameBox", "OfferImageWide"),
            header: url("DieselGameBox", "Thumbnail"),
            logo: url("DieselGameBoxLogo")
        };
    }
    if (game.launcher === "itch") {
        const g = parse(t)?.game;
        return {
            name: g?.title ?? "",
            header: web(g?.coverUrl) || web(g?.stillCoverUrl)
        };
    }
    const v = {};
    for (const line of t.split("\n")) {
        const i = line.indexOf("=");
        if (i > 0)
            v[line.slice(0, i)] = line.slice(i + 1);
    }
    return v;
}

// The store's double-size cover of the one Steam keeps (which is 300x450),
// or "" when the kept one is yours or its address cannot be told.
function sharpCapsule(path) {
    const p = String(path ?? "");
    const base = "https://shared.steamstatic.com/store_item_assets/steam/apps/";
    let m = p.match(/\/librarycache\/(\d+)\/([0-9a-f]{40})\/(library_capsule|library_600x900)\.jpg$/);
    if (m)
        return base + m[1] + "/" + m[2] + "/" + m[3] + "_2x.jpg";
    m = p.match(/\/librarycache\/(\d+)[_/]library_600x900\.jpg$/);
    return m ? base + m[1] + "/library_600x900_2x.jpg" : "";
}

// A launcher's own words for the kind of game → one of the presets, or "".
function genreOf(kinds) {
    const words = (Array.isArray(kinds) ? kinds : []).join(" ").toLowerCase();
    const map = [["shooter", /shooter|fps/], ["moba", /moba/], ["racing", /racing|driving/], ["horror", /horror/], ["fighting", /fighting/], ["rhythm", /rhythm|music/], ["mmo", /mmo|massively/], ["strategy", /strategy|tactic|turn-based|rts/], ["survival", /survival|sandbox/], ["rpg", /rpg|role|adventure/]];
    return map.find(([, re]) => re.test(words))?.[0] ?? "";
}
