.pragma library

// Ways to open a program (the launcher's "Open another way"): with more
// rights or fewer, lighter, for games, or in a place of its own. Ways add
// up; the choice for one program is a list of their names, "ws:3" for a
// workspace.

// name, icon, what it needs to be installed.
const ALL = [
    ["admin", "shield", "pkexec"],
    ["offline", "wifi", "bwrap"],
    ["private", "lock", "bwrap"],
    ["low", "moon", ""],
    ["terminal", "terminal", ""],
    ["gamemode", "gamepad", "gamemoderun"],
    ["mangohud", "sliders", "mangohud"],
    ["gamescope", "layout", "gamescope"],
    ["gpu", "app", ""],
    ["x11", "layout", ""],
    ["float", "layout", ""]
];
const PROBE = "for t in pkexec bwrap gamemoderun mangohud gamescope; do command -v \"$t\" >/dev/null 2>&1 && printf '%s ' \"$t\"; done; ls -d /sys/class/drm/card[0-9] 2>/dev/null | wc -l";

function readProbe(text) {
    const w = String(text).trim().split(/\s+/);
    return { tools: w.slice(0, -1), gpus: Number(w[w.length - 1]) || 0 };
}
function isFlatpak(argv) {
    return String(argv[0] || "").split("/").pop() === "flatpak" && argv[1] === "run";
}
// The ways there are for a program here. `places`: windows can be placed.
function offered(argv, have, places) {
    const flat = isFlatpak(argv), out = [];
    for (const [name, icon, needs] of ALL) {
        if (flat ? name === "admin" || name === "gamemode" || name === "mangohud" : needs !== "" && !have.tools.includes(needs))
            continue;
        if (flat && name === "gamescope" && !have.tools.includes(needs))
            continue;
        if (flat && (name === "x11" || name === "gpu"))
            continue;
        if (name === "gpu" && have.gpus < 2)
            continue;
        if (name === "float" && !places)
            continue;
        out.push({ name: name, icon: icon });
    }
    if (places)
        out.push({ name: "ws", icon: "grid" });
    return out;
}
// More rights and fewer do not go together.
const AGAINST = { admin: ["offline", "private", "gamescope", "gamemode"], offline: ["admin"], private: ["admin"], gamescope: ["admin"], gamemode: ["admin"] };
function toggle(list, name) {
    if (list.includes(name))
        return list.filter(w => w !== name);
    return list.filter(w => !(AGAINST[name] || []).includes(w)).concat([name]);
}
function workspace(list) {
    const w = list.find(x => x.startsWith("ws:"));
    return w ? Number(w.slice(3)) : 0;
}
// The next workspace, 1 to 9, then none.
function turnWorkspace(list, by) {
    const n = (workspace(list) + by + 10) % 10, rest = list.filter(x => !x.startsWith("ws:"));
    return n > 0 ? rest.concat(["ws:" + n]) : rest;
}

// A program that is a link in the home folder is started by what it points to:
// the link itself is hidden with the rest.
const HOMELESS = 'h=$(readlink -f -- "$1") n=$2; l=$1; shift 2; c=$(command -v -- "$1"); x=$(readlink -f -- "$c"); case $x:$c in "$h"/*|*:"$h"/*|*:"$l"/*) shift; set -- "$x" "$@";; esac; case $x in */bin/*) [ -e "${x%/bin/*}/pyvenv.cfg" ] && x=${x%/bin/*}/pyvenv.cfg;; esac; case $x in "$h"/*/*) set -- --ro-bind "${x%/*}" "${x%/*}" -- "$@";; "$h"/*) set -- --ro-bind "$x" "$x" -- "$@";; *) set -- -- "$@";; esac; [ "$n" = 1 ] && set -- --unshare-net "$@"; exec bwrap --dev-bind / / --tmpfs "$h" "$@"';

// The command that opens it these ways. env: { home, runtime, wayland,
// display, xauthority }. Returns { argv, terminal }; hold: what the
// terminal says when the program has ended.
function wrap(argv, ways, env, hold) {
    let cmd = argv.map(String);
    const on = n => ways.includes(n);
    if (isFlatpak(cmd))
        cmd = cmd.slice(0, 2).concat(on("offline") ? ["--unshare=network"] : [], on("private") ? ["--nofilesystem=home", "--nofilesystem=host"] : [], cmd.slice(2));
    else if (on("private"))
        cmd = ["sh", "-c", HOMELESS, "sh", env.home, on("offline") ? "1" : "0"].concat(cmd);
    else if (on("offline"))
        cmd = ["bwrap", "--dev-bind", "/", "/", "--unshare-net", "--"].concat(cmd);
    const vars = [];
    if (on("gpu"))
        vars.push("DRI_PRIME=1", "__NV_PRIME_RENDER_OFFLOAD=1", "__GLX_VENDOR_LIBRARY_NAME=nvidia", "__VK_LAYER_NV_optimus=NVIDIA_only");
    if (on("x11"))
        vars.push("GDK_BACKEND=x11", "QT_QPA_PLATFORM=xcb", "SDL_VIDEODRIVER=x11", "ELECTRON_OZONE_PLATFORM_HINT=x11", "MOZ_ENABLE_WAYLAND=0");
    if (on("admin")) {
        // Root has its own home; it reaches your screen by full paths, so it
        // leaves nothing of its own in your runtime folder.
        const at = String(env.wayland || "");
        if (at !== "")
            vars.push("WAYLAND_DISPLAY=" + (at.startsWith("/") ? at : env.runtime + "/" + at));
        if (env.display)
            vars.push("DISPLAY=" + env.display);
        if (env.xauthority)
            vars.push("XAUTHORITY=" + env.xauthority);
    }
    if (vars.length > 0)
        cmd = ["env"].concat(vars, cmd);
    if (on("mangohud"))
        cmd = ["mangohud"].concat(cmd);
    if (on("gamescope"))
        cmd = ["gamescope", "-f", "--"].concat(cmd);
    if (on("gamemode"))
        cmd = ["gamemoderun"].concat(cmd);
    if (on("low"))
        cmd = ["nice", "-n", "15"].concat(cmd);
    if (on("admin"))
        cmd = ["pkexec"].concat(cmd);
    if (on("terminal"))
        cmd = ["sh", "-c", 'm=$1; shift; "$@"; printf "\\n%s" "$m"; read -r _', "sh", hold].concat(cmd);
    return { argv: cmd, terminal: on("terminal") };
}
