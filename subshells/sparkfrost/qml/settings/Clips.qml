import QtQuick
import "../common"

// Videos, Wallpaper Engine and apps like it for the picture browser, all on
// this computer:
// no Steam account, no key, nothing asked from the web.
//  - look(): the wallpapers Steam has already downloaded, found where Ryogami
//    (Ryoku's wallpaper app) is set to look, else through Steam's own list of
//    libraries, or in the folder set in Settings → Identity; the same for
//    ScreenPlay (Steam too), Lively and Komorebi. Apps that only keep a
//    folder of files are places of the browser instead;
//  - thumb(): a still of a video, kept in the cache;
//  - scene(): the picture, or the video, inside a Wallpaper Engine scene
//    (scenepic.py), without the writing authors put on their covers;
//  - ready(): a video as a moving picture (its first 12 seconds, 540 lines
//    high), made once with ffmpeg and kept in ~/.cache/sparkfrost/moving.
Item {
    id: root

    // [{ app, path, title, kind: "video"|"scene"|"web"|"", preview, file }]
    property var walls: []
    readonly property var apps: [["we", "Wallpaper Engine"], ["screenplay", "ScreenPlay"], ["lively", "Lively"], ["komorebi", "Komorebi"]].map(a => ({
                id: a[0],
                name: a[1],
                count: root.walls.filter(w => w.app === a[0]).length
            })).filter(a => a.count > 0)
    property bool looked: false
    property bool looking: false
    // 0 idle, 1 a video is being prepared, 2 it could not be.
    property int preparing: 0
    // Bumped when a still is ready.
    property int thumbSerial: 0
    property var thumbs: ({})
    property var wanted: []
    property bool drawing: false

    function isClip(path) {
        return /\.(mp4|webm|mkv|mov|m4v|avi)$/i.test(String(path));
    }

    function look() {
        root.looking = true;
        lister.run(["sh", "-c", root.lookScript, "sh", Settings.o.weFolder], text => {
            const list = [];
            for (const part of String(text).split("\x1e")) {
                const i = part.indexOf("\n");
                if (i <= 0)
                    continue;
                const tab = part.indexOf("\t");
                const app = part.slice(0, tab), dir = part.slice(tab + 1, i), rest = part.slice(i + 1).replace(/^\uFEFF/, "");
                let doc = null;
                if (app === "komorebi") {
                    // Only its files' names are looked at.
                    const names = rest.split("\n");
                    const clip = names.find(n => root.isClip(n));
                    doc = {
                        type: clip ? "video" : "",
                        file: clip,
                        preview: names.find(n => /^wallpaper\.(jpe?g|png)$/i.test(n)) ?? names.find(n => /\.(jpe?g|png|webp)$/i.test(n)),
                        title: dir.split("/").pop().replace(/_/g, " ")
                    };
                } else {
                    try {
                        doc = JSON.parse(rest);
                    } catch (e) {
                        continue;
                    }
                }
                if (!doc || typeof doc !== "object")
                    continue;
                if (app === "lively")
                    doc = {
                        type: root.isClip(doc.FileName) ? "video" : (/\.html?$/i.test(String(doc.FileName)) ? "web" : ""),
                        file: doc.FileName,
                        // Its own files, or pictures it was made with elsewhere.
                        preview: [doc.Preview, doc.Thumbnail].map(p => String(p ?? "").split(/[\\/]/).pop()).find(p => p !== ""),
                        title: doc.Title
                    };
                else if (app === "screenplay")
                    doc = {
                        type: /video|gif/i.test(String(doc.type)) || root.isClip(doc.file) ? "video" : "scene",
                        file: doc.file,
                        preview: [doc.previewGIF, doc.preview, doc.previewThumbnail].find(p => typeof p === "string" && p !== ""),
                        title: doc.title
                    };
                const inside = f => typeof f === "string" && f !== "" && !f.startsWith("/") && !f.split(/[\\/]/).includes("..") ? dir + "/" + f : "";
                const preview = inside(doc?.preview);
                const kind = String(doc?.type ?? "").toLowerCase();
                const file = kind === "video" ? inside(doc.file) : "";
                if (preview === "" && !root.isClip(file))
                    continue;
                list.push({
                    app: app,
                    path: dir,
                    title: String(doc.title ?? dir.split("/").pop()).trim(),
                    kind: ["video", "scene", "web"].includes(kind) ? kind : "",
                    preview: preview,
                    pack: app === "we" && kind === "scene" ? dir + "/scene.pkg" : "",
                    file: root.isClip(file) ? file : ""
                });
            }
            root.walls = list;
            root.looked = true;
            root.looking = false;
        });
    }
    // Ryogami's own keys are read from its file; a folder may be given as
    // the wallpapers' own, a Steam library, or Steam itself.
    readonly property string lookScript: `
tab=$(printf '\\t')
conf="\${XDG_CONFIG_HOME:-$HOME/.config}/ryoku/ryogami.json"
key() { [ -r "$conf" ] && sed -n 's/.*"'"$1"'"[[:space:]]*:[[:space:]]*"\\([^"]*\\)".*/\\1/p' "$conf" | head -n1 | sed "s|^~|$HOME|"; }
steams() { printf '%s\\n' "$(key steam)" "$HOME/.local/share/Steam" "$HOME/.steam/steam" "$HOME/.steam/debian-installation" "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam" "$HOME/.var/app/com.valvesoftware.Steam/data/Steam" "$HOME/snap/steam/common/.local/share/Steam"; }
places() {
  printf '%s\\n' "$1" "$(key steamWorkshop)"
  steams | while IFS= read -r s; do
    [ -n "$s" ] && [ -d "$s" ] || continue
    printf '%s\\n' "$s"
    for v in "$s/steamapps/libraryfolders.vdf" "$s/config/libraryfolders.vdf"; do
      [ -f "$v" ] && sed -n 's/^[[:space:]]*"path"[[:space:]]*"\\(.*\\)"[[:space:]]*$/\\1/p' "$v"
    done
  done
}
places "$(printf '%s' "$1" | sed "s|^~|$HOME|")" | while IFS= read -r p; do
  [ -n "$p" ] && [ -d "$p" ] || continue
  # Lively: its library, or the folder it keeps it in.
  for d in "$p" "$p/wallpapers" "$p/Library/wallpapers" "$p/SaveData/wptmp"; do
    for j in "$d"/*/LivelyInfo.json; do [ -f "$j" ] && printf 'lively\\t%s\\n' "$(readlink -f "$d")"; break; done
  done
  for d in "$p/672870" "$p/content/672870" "$p/workshop/content/672870" "$p/steamapps/workshop/content/672870"; do
    for j in "$d"/*/project.json; do [ -f "$j" ] && printf 'screenplay\\t%s\\n' "$(readlink -f "$d")"; break; done
  done
  for d in "$p" "$p/431960" "$p/content/431960" "$p/workshop/content/431960" "$p/steamapps/workshop/content/431960" "$p/steamapps/common/wallpaper_engine/projects/myprojects"; do
    for j in "$d"/*/project.json; do [ -f "$j" ] && case "$(readlink -f "$d")" in */672870) ;; *) printf 'we\\t%s\\n' "$(readlink -f "$d")" ;; esac; break; done
  done
done | awk '!seen[$0]++' | while IFS="$tab" read -r a d; do
  case $a in lively) f=LivelyInfo.json ;; *) f=project.json ;; esac
  ls -t "$d"/*/"$f" 2>/dev/null | head -n 600 | while IFS= read -r j; do
    printf '%s\\t%s\\n' "$a" "\${j%/*}"; head -c 200000 "$j"; printf '\\036'
  done
done
for k in /System/Resources/Komorebi "$HOME/.local/share/komorebi"; do
  for d in "$k"/*/; do
    [ -f "$d/config" ] || continue
    printf 'komorebi\\t%s\\n' "\${d%/}"; ls "$d"; printf '\\036'
  done
done
`

    function thumb(path) {
        root.thumbSerial;
        const known = root.thumbs[path];
        return known ? "file://" + known.split("/").map(encodeURIComponent).join("/") : "";
    }
    // One that gave no still is tried again the next time.
    function forget() {
        for (const p of Object.keys(root.thumbs))
            if (root.thumbs[p] === "")
                delete root.thumbs[p];
    }
    function want(path) {
        if (root.thumbs[path] !== undefined || root.wanted.includes(path))
            return;
        root.wanted.push(path);
        root.draw();
    }
    function draw() {
        if (root.drawing || root.wanted.length === 0)
            return;
        const path = root.wanted.shift();
        root.drawing = true;
        drawer.run(["sh", "-c", root.keepScript + `
out="$d/$k.jpg"
if [ ! -s "$out" ]; then
  for at in 1 0; do nice ffmpeg -nostdin -v error -y -ss $at -i "$src" -frames:v 1 -vf "scale=-2:240" "$d/.$k.jpg" </dev/null 2>/dev/null; [ -s "$d/.$k.jpg" ] && { mv "$d/.$k.jpg" "$out"; break; }; done
fi
[ -s "$out" ] && printf '%s' "$out"
`, "sh", path, "thumbs"], text => {
            root.thumbs[path] = String(text).trim();
            root.thumbSerial++;
            root.drawing = false;
            Qt.callLater(root.draw);
        });
    }
    // Where this file's copy is kept: named by its path, size and age.
    readonly property string keepScript: `
src=$1; d="\${XDG_CACHE_HOME:-$HOME/.cache}/sparkfrost/$2"
[ -f "$src" ] || exit 0
command -v ffmpeg >/dev/null || exit 0
mkdir -p "$d" || exit 0
k=$(stat -L -c '%n %s %Y' "$src" | md5sum | cut -c1-20)
`
    // cb gets what is inside a scene, or "" when only its cover can be had.
    readonly property string scenePic: decodeURIComponent(String(Qt.resolvedUrl("scenepic.py")).replace(/^file:\/\//, ""))
    function scene(pack, cb) {
        root.preparing = 1;
        opener.run(["sh", "-c", root.keepScript + `
for e in mp4 jpg; do [ -s "$d/$k.$e" ] && { printf '%s' "$d/$k.$e"; exit 0; }; done
command -v python3 >/dev/null && nice python3 -I "$3" "$src" "$d/$k" 2>/dev/null
`, "sh", pack, "scene", root.scenePic], text => {
            root.preparing = 0;
            cb(String(text).trim());
        });
    }
    // cb gets the moving picture's path.
    function ready(path, cb) {
        root.preparing = 1;
        maker.run(["sh", "-c", root.keepScript + `
for e in webp gif; do [ -s "$d/$k.$e" ] && { printf '%s' "$d/$k.$e"; exit 0; }; done
if nice ffmpeg -nostdin -v error -y -t 12 -i "$src" -an -vf "fps=20,scale=-2:'min(540,ih)'" -c:v libwebp_anim -quality 80 -compression_level 2 -loop 0 -f webp "$d/.$k.webp" 2>/dev/null && [ -s "$d/.$k.webp" ]; then
  mv "$d/.$k.webp" "$d/$k.webp"; printf '%s' "$d/$k.webp"
elif nice ffmpeg -nostdin -v error -y -t 8 -i "$src" -an -vf "fps=15,scale=-2:'min(360,ih)',split[a][b];[a]palettegen[p];[b][p]paletteuse" -loop 0 -f gif "$d/.$k.gif" 2>/dev/null && [ -s "$d/.$k.gif" ]; then
  mv "$d/.$k.gif" "$d/$k.gif"; printf '%s' "$d/$k.gif"
fi
`, "sh", path, "moving"], text => {
            const made = String(text).trim();
            root.preparing = made === "" ? 2 : 0;
            if (made !== "")
                cb(made);
        });
    }

    Cmd {
        id: lister
    }
    Cmd {
        id: drawer
    }
    Cmd {
        id: opener
    }
    Cmd {
        id: maker
    }
}
