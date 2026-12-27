#!/usr/bin/env bash

source "$(dirname "${BASH_SOURCE[0]}")/../scripts/caching.sh" || exit 1
qs_ensure_cache "music"

STATE_FILE="$QS_RUN_MUSIC/eq_state.json"
PRESET_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/easyeffects/output"
PRESET_NAME="live_eq"
PRESET_FILE="$PRESET_DIR/${PRESET_NAME}.json"
TEST_FILE="$QS_RUN_MUSIC/channel_test.wav"
TEST_PID_FILE="$QS_RUN_MUSIC/channel_test.pid"

mkdir -p "$PRESET_DIR"

declare -A PRESETS=(
    [Flat]="0 0 0 0 0 0 0 0 0 0"
    [Bass]="5 7 5 2 1 0 0 0 1 2"
    [Treble]="-2 -1 0 1 2 3 4 5 6 6"
    [Vocal]="-2 -1 1 3 5 5 4 2 1 0"
    [Pop]="2 4 2 0 1 2 4 2 1 2"
    [Rock]="5 4 2 -1 -2 -1 2 4 5 6"
    [Jazz]="3 3 1 1 1 1 2 1 2 3"
    [Classic]="0 1 2 2 2 2 1 2 3 4"
)

if [ ! -s "$STATE_FILE" ]; then
    echo '{"b1": 0, "b2": 0, "b3": 0, "b4": 0, "b5": 0, "b6": 0, "b7": 0, "b8": 0, "b9": 0, "b10": 0, "preset": "Flat", "pending": false, "balance": 0, "mono": false, "swap": false, "dynamics": "off", "dyneq": false}' > "$STATE_FILE"
elif ! jq -e 'has("balance") and has("mono") and has("swap") and has("dynamics") and has("dyneq")' "$STATE_FILE" >/dev/null 2>&1; then
    updated=$(jq -c '.balance //= 0 | .mono //= false | .swap //= false | .dynamics //= "off" | .dyneq //= false' "$STATE_FILE") &&
        echo "$updated" > "$STATE_FILE"
fi

ensure_easyeffects() {
    if pgrep -x easyeffects >/dev/null 2>&1; then
        return 0
    fi

    if command -v ryoku-host >/dev/null 2>&1 &&
       ryoku-host svc --user start ee-eq.service >/dev/null 2>&1; then
        sleep 0.5
        return 0
    fi

    easyeffects -w -l "$PRESET_NAME" >/dev/null 2>&1 &
    sleep 0.5
}

apply_eq() {
    vals=$(cat "$STATE_FILE")

    python3 -c "
import sys, json

try:
    data = json.loads(sys.argv[1])

    slider_map = {
        0: 0,
        1: 3,
        2: 6,
        3: 9,
        4: 12,
        5: 15,
        6: 18,
        7: 21,
        8: 24,
        9: 27
    }

    freqs = [
        32, 40, 50, 63, 80, 100, 125, 160,
        200, 250, 315, 400, 500, 630, 800,
        1000, 1250, 1600, 2000, 2500, 3150,
        4000, 5000, 6300, 8000, 10000, 12500,
        16000, 20000, 22000, 24000, 24000
    ]

    gains = [
        float(data['b1']),
        float(data['b2']),
        float(data['b3']),
        float(data['b4']),
        float(data['b5']),
        float(data['b6']),
        float(data['b7']),
        float(data['b8']),
        float(data['b9']),
        float(data['b10'])
    ]

    mono = bool(data.get('mono', False))
    swap = bool(data.get('swap', False))
    balance = max(-1.0, min(1.0, float(data.get('balance', 0.0))))
    plugin_balance = 0.0 if mono else (-balance if swap else balance) * 100.0
    dynamics = str(data.get('dynamics', 'off'))
    if dynamics not in ('off', 'balanced', 'night'):
        dynamics = 'off'
    # Dynamic EQ: the manual bands step aside and EasyEffects' loudness
    # compensation shapes the curve to the listening level instead.
    dyneq = bool(data.get('dyneq', False))
    if dyneq:
        gains = [0.0] * 10

    bands = {}

    for i in range(32):
        freq = freqs[i] if i < len(freqs) else 20000.0
        gain = 0.0

        for s_idx, b_idx in slider_map.items():
            if i == b_idx:
                gain = gains[s_idx]
                break

        bands[f'band{i}'] = {
            'frequency': freq,
            'gain': gain,
            'mode': 'Bell',
            'mute': False,
            'q': 1.0,
            'solo': False,
            'width': 1.0,
            'slope': 'x1'
        }

    output = {
        'blocklist': [],
        'plugins_order': ['equalizer'],
        'equalizer': {
                'balance': plugin_balance,
                'bypass': False,
                'input-gain': 0.0,
                'output-gain': 0.0,
                'left': bands,
                'right': bands,
                'mode': 'IIR',
                'num-bands': 32,
                'split-channels': False
        }
    }

    if dyneq:
        output['plugins_order'].append('loudness')
        output['loudness'] = {
            'bypass': False,
            'clipping': False,
            'clipping-range': 6.0,
            'fft': '4096',
            'input-gain': 0.0,
            'output-gain': 0.0,
            'std': 'ISO 226-2003',
            'volume': -6.0
        }

    if mono or swap:
        output['plugins_order'].append('stereo_tools')
        output['stereo_tools'] = {
            'balance-in': 0.0,
            'balance-out': 0.0,
            'bypass': False,
            'delay': 0.0,
            'dry': -100.0,
            'input-gain': 0.0,
            'middle-level': 0.0,
            'middle-panorama': 0.0,
            'mode': ('LR > L+R (Mono Sum L+R)' if mono
                     else 'LR > RL (Stereo Flip Channels)'),
            'mutel': False,
            'muter': False,
            'output-gain': -6.0 if mono else 0.0,
            'phasel': False,
            'phaser': False,
            'sc-level': 1.0,
            'side-balance': 0.0,
            'side-level': 0.0,
            'softclip': False,
            'stereo-base': 0.0,
            'stereo-phase': 0.0,
            'wet': 0.0
        }

    if dynamics != 'off':
        night = dynamics == 'night'
        output['plugins_order'].extend(['compressor', 'limiter'])
        output['compressor'] = {
            'attack': 6.0 if night else 14.0,
            'boost-amount': 6.0,
            'boost-threshold': -72.0,
            'bypass': False,
            'dry': -100.0,
            'hpf-frequency': 10.0,
            'hpf-mode': 'off',
            'input-gain': 0.0,
            'knee': -14.0 if night else -10.0,
            'lpf-frequency': 20000.0,
            'lpf-mode': 'off',
            'makeup': 0.0,
            'mode': 'Downward',
            'output-gain': 0.0,
            'ratio': 6.0 if night else 2.8,
            'release': 320.0 if night else 200.0,
            'release-threshold': -100.0,
            'sidechain': {'lookahead': 0.0, 'mode': 'RMS', 'preamp': 0.0, 'reactivity': 10.0, 'source': 'Middle', 'stereo-split-source': 'Left/Right', 'type': 'Feed-forward'},
            'stereo-split': False,
            'input-to-sidechain': 0.0,
            'input-to-link': 0.0,
            'sidechain-to-input': 0.0,
            'sidechain-to-link': 0.0,
            'link-to-input': 0.0,
            'link-to-sidechain': 0.0,
            'threshold': -36.0 if night else -26.0,
            'wet': 0.0
        }
        output['limiter'] = {
            'alr': False,
            'alr-attack': 5.0,
            'alr-knee': 0.0,
            'alr-knee-smooth': 0.0,
            'alr-release': 50.0,
            'attack': 5.0,
            'bypass': False,
            'dithering': 'None',
            'external-sidechain': False,
            'gain-boost': False,
            'input-gain': 0.0,
            'lookahead': 5.0,
            'mode': 'Herm Thin',
            'output-gain': 0.0,
            'oversampling': 'None',
            'release': 50.0,
            'sidechain-preamp': 0.0,
            'sidechain-type': 'Feed-forward',
            'stereo-link': 100.0,
            'input-to-sidechain': 0.0,
            'input-to-link': 0.0,
            'sidechain-to-input': 0.0,
            'sidechain-to-link': 0.0,
            'link-to-input': 0.0,
            'link-to-sidechain': 0.0,
            'threshold': -1.0
        }

    preset = {'output': output}

    print(json.dumps(preset, indent=4))

except Exception:
    sys.exit(1)
" "$vals" > "$PRESET_FILE.tmp.$$" &&
    mv -f "$PRESET_FILE.tmp.$$" "$PRESET_FILE" ||
    rm -f "$PRESET_FILE.tmp.$$"

    ensure_easyeffects
    easyeffects -l "$PRESET_NAME" >/dev/null 2>&1 &
}

mutate_only() {
    local filter="$1"
    shift
    jq -c "$@" "$JQ_DEFAULTS | $filter" "$STATE_FILE" > "$STATE_FILE.tmp.$$" 2>/dev/null && mv -f "$STATE_FILE.tmp.$$" "$STATE_FILE"
}

proc_start_time() {
    local stat fields
    read -r stat 2>/dev/null < "/proc/$1/stat" || return 1
    read -ra fields <<< "${stat##*) }"
    printf '%s\n' "${fields[19]}"
}

stop_test() {
    if [ -f "$TEST_PID_FILE" ]; then
        local pid="" start=""
        read -r pid start 2>/dev/null < "$TEST_PID_FILE" || true
        if [[ "$pid" =~ ^[0-9]+$ ]] && [ -n "$start" ] &&
           [ "$(proc_start_time "$pid")" = "$start" ]; then
            kill "$pid" >/dev/null 2>&1 || true
        fi
        rm -f "$TEST_PID_FILE"
    fi
}

play_test() {
    stop_test

    if [ ! -s "$TEST_FILE" ]; then
        python3 - "$TEST_FILE" <<'PY'
import array, math, sys, wave

path = sys.argv[1]
rate = 48000
fade_len = rate * 0.015
two_pi_over_rate = 2.0 * math.pi / rate
segments = [(0.75, 660, 0), (0.18, 0, 0), (0.75, 0, 880),
            (0.18, 0, 0), (1.0, 770, 770)]
buf = array.array('h')
for duration, left_hz, right_hz in segments:
    n = int(duration * rate)
    l_step = two_pi_over_rate * left_hz
    r_step = two_pi_over_rate * right_hz
    for i in range(n):
        fade = min(1.0, i / fade_len, (n - i) / fade_len)
        amp = 9000.0 * fade
        buf.append(int(amp * math.sin(l_step * i)) if left_hz else 0)
        buf.append(int(amp * math.sin(r_step * i)) if right_hz else 0)
with wave.open(path, 'wb') as out:
    out.setnchannels(2)
    out.setsampwidth(2)
    out.setframerate(rate)
    out.writeframesraw(buf.tobytes())
PY
    fi

    ensure_easyeffects
    target=()
    if command -v pw-dump >/dev/null 2>&1 &&
       pw-dump 2>/dev/null | jq -e 'any(.[]; .info.props["node.name"] == "easyeffects_sink")' >/dev/null 2>&1; then
        target=(--target=easyeffects_sink)
    fi

    (
        player_pid=""
        cleanup_test() {
            [ -n "$player_pid" ] && kill "$player_pid" >/dev/null 2>&1 || true
            local cur_pid=""
            read -r cur_pid _ 2>/dev/null < "$TEST_PID_FILE" || true
            if [ "$cur_pid" = "$BASHPID" ]; then
                rm -f "$TEST_PID_FILE"
            fi
        }
        trap cleanup_test EXIT TERM INT
        pw-play "${target[@]}" \
            -P '{"application.id":"serpantinum-audio-test","application.name":"Serpantinum audio test","media.role":"music"}' \
            "$TEST_FILE" >/dev/null 2>&1 &
        player_pid=$!
        wait "$player_pid"
        player_pid=""
    ) &
    printf '%s %s\n' "$!" "$(proc_start_time "$!")" > "$TEST_PID_FILE"
}

cmd=$1
arg1=$2
arg2=$3

case $cmd in
    "get")
        raw="$(<"$STATE_FILE")"
        if [[ "$raw" != *'"balance"'* || "$raw" != *'"dyneq"'* ]]; then
            mutate_only '.'
            raw="$(<"$STATE_FILE")"
        fi
        printf '%s\n' "$raw"
        ;;

    "set_band")
        [[ "$arg1" =~ ^([1-9]|10)$ ]] || exit 1
        mutate_only ".b$arg1 = \$val | .preset = \"Custom\" | .pending = true" --arg val "$arg2"
        ;;

    "set_bands")
        [ "$#" -ge 11 ] || exit 1
        mutate_and_apply \
            '.b1 = $b1 | .b2 = $b2 | .b3 = $b3 | .b4 = $b4 | .b5 = $b5 | .b6 = $b6 | .b7 = $b7 | .b8 = $b8 | .b9 = $b9 | .b10 = $b10 | .preset = "Custom" | .pending = false' \
            --arg b1 "$2" --arg b2 "$3" --arg b3 "$4" --arg b4 "$5" --arg b5 "$6" \
            --arg b6 "$7" --arg b7 "$8" --arg b8 "$9" --arg b9 "${10}" --arg b10 "${11}"
        ;;

    "apply")
        mutate_and_apply '.pending = false'
        ;;

    "set_balance")
        [[ "$arg1" =~ ^-?([0-9]+([.][0-9]*)?|[.][0-9]+)$ ]] || exit 1
        mutate_and_apply '.balance = (if $val < -1 then -1 elif $val > 1 then 1 else $val end)' --argjson val "$arg1"
        ;;

    "set_dyneq")
        [ "$arg1" = "true" ] || [ "$arg1" = "false" ] || exit 1
        mutate_and_apply '.dyneq = $val' --argjson val "$arg1"
        ;;

    "set_mono"|"set_swap")
        [ "$arg1" = "true" ] || [ "$arg1" = "false" ] || exit 1
        key=${cmd#set_}
        mutate_and_apply '.[$key] = $val' --arg key "$key" --argjson val "$arg1"
        ;;

    "set_dynamics")
        case "$arg1" in off|balanced|night) ;; *) exit 1 ;; esac
        mutate_and_apply '.dynamics = $val' --arg val "$arg1"
        ;;

    "reset_audio")
        stop_test
        mutate_and_apply '.balance = 0 | .mono = false | .swap = false | .dynamics = "off"'
        ;;

    "test")
        play_test
        ;;

    "stop_test")
        stop_test
        ;;

    "preset")
        [ -n "${PRESETS[$arg1]:-}" ] || exit 1
        read -r b1 b2 b3 b4 b5 b6 b7 b8 b9 b10 <<< "${PRESETS[$arg1]}"
        mutate_and_apply \
            '.b1 = $b1 | .b2 = $b2 | .b3 = $b3 | .b4 = $b4 | .b5 = $b5 | .b6 = $b6 | .b7 = $b7 | .b8 = $b8 | .b9 = $b9 | .b10 = $b10 | .preset = $p | .pending = false' \
            --arg b1 "$b1" --arg b2 "$b2" --arg b3 "$b3" --arg b4 "$b4" --arg b5 "$b5" \
            --arg b6 "$b6" --arg b7 "$b7" --arg b8 "$b8" --arg b9 "$b9" --arg b10 "$b10" --arg p "$arg1"
        ;;
esac
