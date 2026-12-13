#!/usr/bin/env bash

EDIT_MODE=false
FULL_MODE=false
SCAN_QR_MODE=false
OCR_MODE=false
COLOR_PICKER_MODE=false
COPY_COLOR=""
COLOR_HEX=""
COLOR_RGB=""
COLOR_HSL=""
QUIET_MODE=false
GEOMETRY=""
SOURCE_IMG=""
CROP_RECT=""
LOGICAL_SIZE=""
TARGET_MON=""

# Ryoku: recording is Ryoku's recorder, which the overlay starts itself
# (shell.services Recorder: GPU Screen Recorder through the daemon's record
# verbs), so --record and its audio/backend flags are gone from this script.

while [[ "$#" -gt 0 ]]; do
    case $1 in
        --edit) EDIT_MODE=true; shift ;;
        --full) FULL_MODE=true; shift ;;
        --scan-qr) SCAN_QR_MODE=true; shift ;;
        --ocr) OCR_MODE=true; shift ;;
        --color-picker) COLOR_PICKER_MODE=true; shift ;;
        --copy-color) COPY_COLOR="$2"; shift 2 ;;
        --color-hex) COLOR_HEX="$2"; shift 2 ;;
        --color-rgb) COLOR_RGB="$2"; shift 2 ;;
        --color-hsl) COLOR_HSL="$2"; shift 2 ;;
        --quiet) QUIET_MODE=true; shift ;;
        --geometry) GEOMETRY="$2"; shift 2 ;;
        --source) SOURCE_IMG="$2"; shift 2 ;;
        --crop) CROP_RECT="$2"; shift 2 ;;
        --logical-size) LOGICAL_SIZE="$2"; shift 2 ;;
        --monitor) TARGET_MON="$2"; shift 2 ;;
        *) shift ;;
    esac
done

export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
SCRIPT_DIR="$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
source "$SCRIPT_DIR/caching.sh"
source "$SCRIPT_DIR/i18n.sh"
source "$SCRIPT_DIR/config.sh"
qs_ensure_cache "screenshot"

# Ryoku: notifications go to Ryoku's notification daemon through notify-send
# instead of serpantinum-core notify; an action waits for the click and prints
# the chosen action, as serpantinum-core did.
notify() {
    local args=()
    while [[ "$#" -gt 0 ]]; do
        case $1 in
            --app) args+=(-a "$2"); shift 2 ;;
            --icon) [ -n "$2" ] && args+=(-i "$2"); shift 2 ;;
            --urgency) args+=(-u "$2"); shift 2 ;;
            --action) args+=(-A "$2"); shift 2 ;;
            --) shift; break ;;
            *) break ;;
        esac
    done
    command -v notify-send &>/dev/null || return 0
    notify-send "${args[@]}" -- "$@"
}

# Ryoku: copies go through the ryoku-shell daemon (clip-copy), which owns the
# selection and keeps the entry in Ryoku's clipboard history, instead of wl-copy.
clip_copy_file() {
    ryoku-shell clip-copy "$1" "$2" >/dev/null 2>&1
}

clip_copy_text() {
    local f rc
    f="$(mktemp "$QS_RUN_SCREENSHOT/clip_XXXXXX")" || return 1
    printf '%s' "$1" > "$f"
    clip_copy_file text/plain "$f"
    rc=$?
    rm -f "$f"
    return $rc
}

if [ -n "$COPY_COLOR" ]; then
    if ! command -v ryoku-shell &>/dev/null; then
        notif_app="$(t "screenshot.notifications.system_app_name")"
        notif_title="$(t "screenshot.notifications.missing_deps_title")"
        notif_body="$(t "screenshot.notifications.missing_deps_body" "cmds=ryoku-shell")"
        notify --urgency critical --app "$notif_app" -- "$notif_title" "$notif_body"
        exit 1
    fi
    clip_copy_text "$COPY_COLOR"
    if [ "$QUIET_MODE" = false ]; then
        SWATCH_PNG=""
        if [[ "$COLOR_HEX" =~ ^#[0-9A-Fa-f]{6}$ ]] && command -v python3 &>/dev/null; then
            rm -f "$QS_RUN_SCREENSHOT"/color_swatch_*.png
            SWATCH_PNG="$QS_RUN_SCREENSHOT/color_swatch_$$.png"
            python3 - "$COLOR_HEX" "$SWATCH_PNG" << 'EOF' 2>/dev/null
import math, struct, sys, zlib

hex_col = sys.argv[1].lstrip("#")
out_path = sys.argv[2]
r = int(hex_col[0:2], 16)
g = int(hex_col[2:4], 16)
b = int(hex_col[4:6], 16)
luma = (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0
br, bg, bb = (0, 0, 0) if luma > 0.6 else (255, 255, 255)
ba = 0.28

w = h = 64
rad = 14.0
pad = 2.0
inner_w = w / 2.0 - pad - rad
inner_h = h / 2.0 - pad - rad
cx = (w - 1) / 2.0
cy = (h - 1) / 2.0

rows = bytearray()
for y in range(h):
    rows.append(0)
    dy = abs(y - cy) - inner_h
    for x in range(w):
        dx = abs(x - cx) - inner_w
        ox = max(dx, 0.0)
        oy = max(dy, 0.0)
        dist = math.hypot(ox, oy) + min(max(dx, dy), 0.0) - rad
        cov = max(0.0, min(1.0, 0.5 - dist))
        if cov <= 0.0:
            rows.extend((0, 0, 0, 0))
        elif dist > -1.5:
            pr = int(r * (1.0 - ba) + br * ba + 0.5)
            pg = int(g * (1.0 - ba) + bg * ba + 0.5)
            pb = int(b * (1.0 - ba) + bb * ba + 0.5)
            rows.extend((pr, pg, pb, int(cov * 255 + 0.5)))
        else:
            rows.extend((r, g, b, int(cov * 255 + 0.5)))

def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

ihdr = struct.pack(">IIBBBBB", w, h, 8, 6, 0, 0, 0)
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(bytes(rows), 6)) + chunk(b"IEND", b"")
with open(out_path, "wb") as f:
    f.write(png)
EOF
            [ -s "$SWATCH_PNG" ] || SWATCH_PNG=""
        fi
        notif_app="$(t "screenshot.notifications.screenshot_app_name")"
        notif_title="$(t "screenshot.notifications.color_copied_title")"
        extras=()
        [ -n "$COLOR_HEX" ] && [ "$COLOR_HEX" != "$COPY_COLOR" ] && extras+=("$COLOR_HEX")
        [ -n "$COLOR_RGB" ] && [ "$COLOR_RGB" != "$COPY_COLOR" ] && extras+=("$COLOR_RGB")
        [ -n "$COLOR_HSL" ] && [ "$COLOR_HSL" != "$COPY_COLOR" ] && extras+=("$COLOR_HSL")
        if [ "${#extras[@]}" -gt 0 ]; then
            extra_line="${extras[0]}"
            for ((i = 1; i < ${#extras[@]}; i++)); do
                extra_line+=" · ${extras[$i]}"
            done
            notif_body="${COPY_COLOR}"$'\n'"${extra_line}"
        else
            notif_body="$COPY_COLOR"
        fi
        if [ -n "$SWATCH_PNG" ]; then
            notify --app "$notif_app" --icon "$SWATCH_PNG" -- "$notif_title" "$notif_body"
        else
            notify --app "$notif_app" -- "$notif_title" "$notif_body"
        fi
    fi
    exit 0
fi

# Ryoku: the focused output comes from Ryoku's window-manager seam (ryoku wm),
# not from each compositor's own IPC.
get_active_monitor() {
    ryoku wm state 2>/dev/null | jq -r '.focusedOutput // empty' 2>/dev/null
}

if [ "$COLOR_PICKER_MODE" = true ]; then
    MISSING_CP=()
    for cmd in ryoku-cmd-grim ryoku-shell qs; do
        if ! command -v "$cmd" &>/dev/null; then
            MISSING_CP+=("$cmd")
        fi
    done
    if [ ${#MISSING_CP[@]} -ne 0 ]; then
        notif_app="$(t "screenshot.notifications.system_app_name")"
        notif_title="$(t "screenshot.notifications.missing_deps_title")"
        notif_body="$(t "screenshot.notifications.missing_deps_body" "cmds=${MISSING_CP[*]}")"
        notify --urgency critical --app "$notif_app" -- "$notif_title" "$notif_body"
        exit 1
    fi
    if [ -z "$TARGET_MON" ]; then
        TARGET_MON=$(get_active_monitor)
    fi
    # Ryoku: the overlay lives in Ryoku's shell; its controller freezes the
    # output through Ryoku's grim wrapper before it opens the picker.
    exec qs -c shell ipc call python-screenshot colorPicker "$TARGET_MON"
fi

# Ryoku: the screenshot folder is Ryoshot's (Settings > Screen capture >
# Save screenshots to), the one folder every Ryoku capture saves to.
SAVE_DIR="$(jq -r '.saveDir // empty' "${XDG_CONFIG_HOME:-$HOME/.config}/ryoku/ryoshot.json" 2>/dev/null)"
[ -z "$SAVE_DIR" ] && SAVE_DIR="${XDG_PICTURES_DIR:-$HOME/Pictures}/Screenshots"
mkdir -p "$SAVE_DIR"

# Ryoku: Ryoku's grim wrapper and ryoku-shell stand in for grim, wl-copy and
# quickshell; annotating opens Ryoshot's editor instead of satty.
REQUIRED_CMDS=("ryoku-cmd-grim" "ryoku-shell" "qs")
[ "$EDIT_MODE" = true ] && REQUIRED_CMDS+=("ryoku-cmd-ryoshot")
[ "$SCAN_QR_MODE" = true ] && REQUIRED_CMDS+=("zbarimg" "python3")
[ "$OCR_MODE" = true ] && REQUIRED_CMDS+=("python3")
MISSING_CMDS=()
for cmd in "${REQUIRED_CMDS[@]}"; do
    if ! command -v "$cmd" &> /dev/null; then
        MISSING_CMDS+=("$cmd")
    fi
done

if [ "$OCR_MODE" = true ] && ! command -v tesseract &> /dev/null; then
    MISSING_CMDS+=("tesseract")
fi

if [ ${#MISSING_CMDS[@]} -ne 0 ]; then
    notif_app="$(t "screenshot.notifications.system_app_name")"
    notif_title="$(t "screenshot.notifications.missing_deps_title")"
    notif_body="$(t "screenshot.notifications.missing_deps_body" "cmds=${MISSING_CMDS[*]}")"
    notify --urgency critical --app "$notif_app" -- "$notif_title" "$notif_body"
    exit 1
fi

crop_source() {
    local dst="$1" magick_bin img_w img_h x y w h lw lh
    [ -s "$SOURCE_IMG" ] && [ -n "$CROP_RECT" ] && [ -n "$LOGICAL_SIZE" ] || return 1
    if command -v magick &>/dev/null; then magick_bin="magick"
    elif command -v convert &>/dev/null; then magick_bin="convert"
    else return 1; fi
    read -r img_w img_h < <($magick_bin identify -format '%w %h' "$SOURCE_IMG" 2>/dev/null)
    [ -n "$img_w" ] && [ -n "$img_h" ] || return 1
    IFS=', x' read -r x y w h <<< "$CROP_RECT"
    IFS='x' read -r lw lh <<< "$LOGICAL_SIZE"
    local rect
    rect=$(awk -v x="$x" -v y="$y" -v w="$w" -v h="$h" -v lw="$lw" -v lh="$lh" -v iw="$img_w" -v ih="$img_h" 'BEGIN {
        if (lw <= 0 || lh <= 0) exit 1
        sx = iw / lw; sy = ih / lh
        x0 = int(x * sx + 0.5); y0 = int(y * sy + 0.5)
        x1 = int((x + w) * sx + 0.5); y1 = int((y + h) * sy + 0.5)
        if (x0 < 0) x0 = 0; if (y0 < 0) y0 = 0
        if (x1 > iw) x1 = iw; if (y1 > ih) y1 = ih
        if (x1 - x0 < 1 || y1 - y0 < 1) exit 1
        printf "%dx%d+%d+%d", x1 - x0, y1 - y0, x0, y0
    }') || return 1
    $magick_bin "$SOURCE_IMG" -crop "$rect" +repage "$dst" 2>/dev/null && [ -s "$dst" ]
}

capture_region() {
    local dst="$1"
    if crop_source "$dst"; then
        return 0
    fi
    ryoku-cmd-grim -l 0 -g "$GEOMETRY" "$dst"
}

ocr_ui_language() {
    case "$(get_current_language)" in
        ar) echo "ara" ;; az) echo "aze" ;; bg) echo "bul" ;; de) echo "deu" ;; es) echo "spa" ;;
        fa) echo "fas" ;; fr) echo "fra" ;; hi) echo "hin" ;; hy) echo "hye" ;; id) echo "ind" ;;
        it) echo "ita" ;; ja) echo "jpn" ;; ko) echo "kor" ;; nl) echo "nld" ;; pl) echo "pol" ;;
        pt) echo "por" ;; ru) echo "rus" ;; tr) echo "tur" ;; ua) echo "ukr" ;; vi) echo "vie" ;;
        zh) echo "chi_sim" ;; zh_tw) echo "chi_tra" ;;
    esac
}

ocr_candidate_languages() {
    local installed lang
    local -A seen=()
    local ordered=()
    installed="$(tesseract --list-langs 2>/dev/null | tail -n +2 | grep -Ev '^(osd|equ)$|_vert$')"
    for lang in eng "$(ocr_ui_language)" rus chi_sim jpn kor ara hin fas hye ukr bul deu spa fra ita por nld pol tur aze ind vie chi_tra $installed; do
        [ -n "$lang" ] && [ -z "${seen[$lang]}" ] && grep -qx "$lang" <<< "$installed" && { seen[$lang]=1; ordered+=("$lang"); }
    done
    printf '%s\n' "${ordered[@]:0:24}"
}

ocr_score_tsv() {
    python3 -c '
import sys
total = chars = good = native = 0
for i, line in enumerate(sys.stdin):
    p = line.rstrip("\n").split("\t")
    if i == 0 or len(p) < 12 or p[0] != "5" or not p[11]:
        continue
    try:
        conf = float(p[10])
    except ValueError:
        continue
    if conf < 0:
        continue
    n = len(p[11])
    total += conf * n
    chars += n
    if conf >= 70:
        good += n
    if conf >= 85:
        native += sum(1 for ch in p[11] if ord(ch) > 0x24F)
print(sys.argv[1], int(total), chars, good, native)' "$1"
}

ocr_score_language() {
    OMP_THREAD_LIMIT=1 tesseract "$1" stdout -l "$2" -c tessedit_create_tsv=1 2>/dev/null | ocr_score_tsv "$2"
}
export -f ocr_score_tsv ocr_score_language

ocr_pick_languages() {
    awk -v order="$1" '
        BEGIN {
            split("eng deu spa fra ita por nld pol tur aze ind vie", latin, " ")
            for (i in latin) grp[latin[i]] = "lat"
            split("rus ukr bul", cyr, " ")
            for (i in cyr) grp[cyr[i]] = "cyr"
            split("chi_sim chi_tra jpn kor", cjk, " ")
            for (i in cjk) grp[cjk[i]] = "cjk"
            split("ara fas", arab, " ")
            for (i in arab) grp[arab[i]] = "ara"
            kn["lat"] = 1; kn["cyr"] = 1; kn["cjk"] = 1; kn["ara"] = 1
            m = split(order, o, " ")
            for (i = 1; i <= m; i++) pri[o[i]] = i
        }
        { lang[NR] = $1; sum[NR] = $2; chars[NR] = $3; good[NR] = $4; native[NR] = $5; if ($3 > maxchars) maxchars = $3 }
        END {
            for (i = 1; i <= NR; i++) {
                if (chars[i] <= 0) continue
                v[i] = (sum[i] / chars[i]) * sqrt(chars[i] / maxchars)
                g = (lang[i] in grp) ? grp[lang[i]] : "x_" lang[i]
                gr[i] = g
                if (!(g in gv) || v[i] > gv[g]) gv[g] = v[i]
                if (good[i] > gg[g]) gg[g] = good[i]
                if (native[i] > gn[g]) gn[g] = native[i]
                if (gg[g] > maxgood) maxgood = gg[g]
                if (v[i] > top) { top = v[i]; topg = g }
            }
            for (g in gv) {
                rep = ""
                for (i = 1; i <= NR; i++) {
                    if (gr[i] == g && v[i] >= gv[g] - 1 && (rep == "" || pri[lang[i]] < pri[rep])) rep = lang[i]
                }
                if (g == topg || (g in kn && gg[g] >= 4 && gg[g] >= 0.3 * maxgood && (g == "lat" || (gn[g] >= 3 && gn[g] >= 0.2 * maxgood)))) { sel[g] = rep }
            }
            out = ""
            for (pass = 0; pass < 2; pass++) {
                while (1) {
                    bestg = ""
                    for (g in sel) {
                        if (sel[g] == "" || (pass == 0) == (g == "lat")) continue
                        if (bestg == "" || gg[g] > gg[bestg]) bestg = g
                    }
                    if (bestg == "") break
                    out = out (out == "" ? "" : "+") sel[bestg]
                    sel[bestg] = ""
                }
            }
            print out
        }'
}

ocr_run() {
    local img="$1" base="$2" lang="$3" sum chars
    local lang_arg=()
    [ -n "$lang" ] && lang_arg=(-l "$lang")
    OCR_CONF=0
    OCR_CHARS=0
    rm -f "$base.txt" "$base.tsv"
    tesseract "$img" "$base" "${lang_arg[@]}" -c tessedit_create_txt=1 -c tessedit_create_tsv=1 2>/dev/null
    [ -s "$base.tsv" ] || return
    read -r _ sum chars _ < <(ocr_score_tsv "$lang" < "$base.tsv")
    OCR_CHARS="${chars:-0}"
    [ "$OCR_CHARS" -gt 0 ] && OCR_CONF=$((sum / chars))
    rm -f "$base.tsv"
}

ocr_recognize() {
    local img="$1" base="$2" langs=() fast scores use ui lang threshold=88
    mapfile -t langs < <(ocr_candidate_languages)
    if [ "${#langs[@]}" -le 1 ]; then
        ocr_run "$img" "$base" "${langs[0]}"
        return
    fi

    fast="eng"
    ui="$(ocr_ui_language)"
    [ -n "$ui" ] && [ "$ui" != "eng" ] && printf '%s\n' "${langs[@]}" | grep -qx "$ui" && fast="$ui+eng"
    for lang in deu spa fra ita por nld pol tur aze ind vie; do
        [ "$lang" != "$ui" ] && printf '%s\n' "${langs[@]}" | grep -qx "$lang" && threshold=95
    done
    ocr_run "$img" "$base" "$fast"
    [ "$OCR_CHARS" -ge 3 ] && [ "$OCR_CONF" -ge "$threshold" ] && return

    scores=$(printf '%s\n' "${langs[@]}" | xargs -P "$(nproc)" -I{} bash -c 'ocr_score_language "$0" "$1"' "$img" {})
    use="$(ocr_pick_languages "${langs[*]}" <<< "$scores")"
    if [ -z "$use" ]; then
        OCR_CONF=0
        OCR_CHARS=0
        rm -f "$base.txt"
        return
    fi
    if [[ "+$use+" != *"+eng+"* ]] && printf '%s\n' "${langs[@]}" | grep -qx eng; then
        use="$use+eng"
    fi
    ocr_run "$img" "$base" "$use"
}

if [ -z "$TARGET_MON" ]; then
    TARGET_MON=$(get_active_monitor)
fi

if [ "$SCAN_QR_MODE" = false ] && [ "$OCR_MODE" = false ] && [ "$FULL_MODE" = false ] && [ -z "$GEOMETRY" ]; then
    # Ryoku: the overlay's controller in Ryoku's shell reads the cached
    # geometry, mode, backend and audio preferences and freezes the output
    # itself; a request while Ryoku's recorder runs stops the recording.
    exec qs -c shell ipc call python-screenshot toggle "$EDIT_MODE" "$TARGET_MON"
fi

if [ "$SCAN_QR_MODE" = true ]; then
    RES_FILE="$QS_RUN_SCREENSHOT/qr_result"
    export DEBUG_LOG="$QS_LOG_DIR/qr_debug.log"
    rm -f "$RES_FILE" "$DEBUG_LOG"
    
    TMP_IMG="$QS_RUN_SCREENSHOT/qr_temp_$$.png"
    capture_region "$TMP_IMG"
    
    export XML_OUT=$(zbarimg --xml -q "$TMP_IMG" 2>>"$DEBUG_LOG")
    if [ -n "$XML_OUT" ]; then
        python3 << 'EOF' > "$RES_FILE"
import os, sys, logging, re
import xml.etree.ElementTree as ET
debug_log = os.environ.get("DEBUG_LOG", "/tmp/qs_qr_debug.log")
logging.basicConfig(filename=debug_log, level=logging.DEBUG, format="%(asctime)s - %(levelname)s - %(message)s")
raw_xml = os.environ.get("XML_OUT", "")
if not raw_xml.strip():
    print("0,0,0,0|||ERROR: Empty output from zbarimg. See log.")
    sys.exit(0)
try:
    xml_clean = re.sub(r'\sxmlns="[^"]+"', '', raw_xml)
    xml_clean = re.sub(r"\sxmlns='[^']+'", '', xml_clean)
    tree = ET.fromstring(xml_clean)
    found_any = False
    for elem in tree.iter():
        if elem.tag.endswith('symbol'):
            found_any = True
            data_text = ''
            min_x, min_y, max_x, max_y = float('inf'), float('inf'), -float('inf'), -float('inf')
            for child in elem:
                if child.tag.endswith('data'):
                    data_text = child.text if child.text else ''
                elif child.tag.endswith('polygon'):
                    pts_str = child.get('points', '')
                    if pts_str:
                        pt_pairs = pts_str.replace('+', '').split(' ')
                        for pair in pt_pairs:
                            if ',' in pair:
                                try:
                                    x_str, y_str = pair.split(',')
                                    x, y = int(x_str), int(y_str)
                                    min_x = min(min_x, x)
                                    max_x = max(max_x, x)
                                    min_y = min(min_y, y)
                                    max_y = max(max_y, y)
                                except ValueError:
                                    pass
            if min_x == float('inf'): min_x, min_y, max_x, max_y = 0, 0, 0, 0
            w, h = max_x - min_x, max_y - min_y
            encoded = data_text.replace('\\', '\\\\').replace('\n', '\\n').replace('\r', '')
            print(f"{int(min_x)},{int(min_y)},{int(w)},{int(h)}|||{encoded}")
    if not found_any: print("0,0,0,0|||NOT_FOUND")
except Exception as e:
    print(f"0,0,0,0|||ERROR: XML Parse failure: {e}. Check log.")
EOF
    else
        echo -e "0,0,0,0|||NOT_FOUND" > "$RES_FILE"
    fi
    rm -f "$TMP_IMG"
    exit 0
fi

if [ "$OCR_MODE" = true ]; then
    notif_app="$(t "screenshot.notifications.screenshot_app_name")"
    source "$SCRIPT_DIR/ocr_langs.sh"
    ocr_use_user_data
    if ! tesseract --list-langs 2>/dev/null | tail -n +2 | grep -qx eng; then
        ocr_install eng && ocr_use_user_data
    fi
    if ! tesseract --list-langs 2>/dev/null | tail -n +2 | grep -qvx osd; then
        notify --urgency critical --app "$notif_app" -- "$(t "screenshot.notifications.ocr_missing_title")" "$(t "screenshot.notifications.ocr_missing_body")"
        [ -n "$SOURCE_IMG" ] && rm -f "$SOURCE_IMG"
        exit 1
    fi
    TMP_IMG="$QS_RUN_SCREENSHOT/ocr_temp_$$.png"
    capture_region "$TMP_IMG"
    [ -n "$SOURCE_IMG" ] && rm -f "$SOURCE_IMG"

    OCR_BASE="$QS_RUN_SCREENSHOT/ocr_out_$$"
    ocr_recognize "$TMP_IMG" "$OCR_BASE"
    OCR_TEXT="$(cat "$OCR_BASE.txt" 2>/dev/null)"
    rm -f "$TMP_IMG" "$OCR_BASE".*

    notif_action="$(t "screenshot.notifications.ocr_open_settings")"
    notif_hint="$(t "screenshot.notifications.ocr_language_hint")"
    if [ -n "$(printf '%s' "$OCR_TEXT" | tr -d '[:space:]')" ]; then
        clip_copy_text "$OCR_TEXT"
        notif_preview=$(printf '%s' "${OCR_TEXT:0:200}" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')
        if [ "$OCR_CONF" -lt 65 ]; then
            ACTION=$(notify --app "$notif_app" --action "default=$notif_action" -- "$(t "screenshot.notifications.ocr_uncertain_title")" "$notif_hint"$'\n'"$notif_preview")
        else
            notify --app "$notif_app" -- "$(t "screenshot.notifications.ocr_copied_title")" "$notif_preview"
        fi
    else
        ACTION=$(notify --app "$notif_app" --action "default=$notif_action" -- "$(t "screenshot.notifications.ocr_empty_title")" "$(t "screenshot.notifications.ocr_empty_body") $notif_hint")
    fi
    [ "$ACTION" = "default" ] && bash "$SCRIPT_DIR/qs_manager.sh" open settings screenshot
    exit 0
fi

time=$(date +'%Y-%m-%d-%H%M%S')
FILENAME="$SAVE_DIR/Screenshot_$time.png"

if [ "$FULL_MODE" = true ] || [ -n "$GEOMETRY" ]; then
    TMP_SCREENSHOT="$QS_RUN_SCREENSHOT/instant_snap_$$.png"
    if [ -n "$GEOMETRY" ]; then
        capture_region "$TMP_SCREENSHOT"
    elif [ -n "$TARGET_MON" ]; then
        ryoku-cmd-grim -o "$TARGET_MON" -l 0 "$TMP_SCREENSHOT" 2>/dev/null || ryoku-cmd-grim -l 0 "$TMP_SCREENSHOT"
    else
        ryoku-cmd-grim -l 0 "$TMP_SCREENSHOT"
    fi
    [ -n "$SOURCE_IMG" ] && rm -f "$SOURCE_IMG"

    if [ "$EDIT_MODE" = true ]; then
        # Ryoku: annotating opens the shot in Ryoshot's editor (Ryoku's own)
        # instead of satty; Ryoshot saves and copies what you make there.
        [ -s "$TMP_SCREENSHOT" ] && RYOSHOT_OPEN="$TMP_SCREENSHOT" ryoku-cmd-ryoshot
        rm -f "$TMP_SCREENSHOT"
        exit 0
    fi
    cp "$TMP_SCREENSHOT" "$FILENAME"
    rm -f "$TMP_SCREENSHOT"

    if [ -s "$FILENAME" ]; then
        clip_copy_file image/png "$FILENAME"
        (
            notif_app="$(t "screenshot.notifications.screenshot_app_name")"
            notif_action="$(t "screenshot.notifications.open_folder")"
            notif_title="$(t "screenshot.notifications.screenshot_saved_title")"
            notif_body="$(t "screenshot.notifications.screenshot_saved_body" "file=Screenshot_$time.png" "folder=$SAVE_DIR")"
            ACTION=$(notify --app "$notif_app" --icon "$FILENAME" --action "default=$notif_action" -- "$notif_title" "$notif_body")
            if [ "$ACTION" = "default" ]; then
                if command -v ski &> /dev/null; then
                    ski "$SAVE_DIR"
                else
                    xdg-open "$SAVE_DIR"
                fi
            fi
        ) &
    fi
    exit 0
fi
