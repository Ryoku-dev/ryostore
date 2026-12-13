#!/usr/bin/env bash
# Upstream's scripts/eq/equalizer.sh command line on Ryoku's equalizer. Ryoku keeps
# the audio graph and the curve in force (`ryoku-eq`, the filter its own
# now-playing card drives); this keeps what upstream's popup adds on top of it, in
# the item's state folder: the edit being previewed, the curve last saved, the
# named curves (custom presets) and the background dim. Nothing here touches
# PipeWire, EasyEffects or Ryoku's files itself.
#
#   equalizer.sh <state_dir> get                       curve, preset, pending, dim as JSON
#   equalizer.sh <state_dir> set_band <1-10> <dB>      edit one band (heard on preview)
#   equalizer.sh <state_dir> preview                   play the edit through Ryoku's equalizer
#   equalizer.sh <state_dir> save                      keep the edit
#   equalizer.sh <state_dir> revert_preview            drop the edit, play the saved curve again
#   equalizer.sh <state_dir> preset <name>             a built-in curve, else a custom preset
#   equalizer.sh <state_dir> apply                     make Ryoku's graph match its saved state
#   equalizer.sh <state_dir> get_custom
#   equalizer.sh <state_dir> save_custom <name> <b1> .. <b10>
#   equalizer.sh <state_dir> delete_custom <name>
#   equalizer.sh <state_dir> set_dim <0-0.85>
#
# Upstream's EasyEffects plumbing has no counterpart: Ryoku's equalizer is a filter
# of its own in front of the default sink, not a block merged into an EasyEffects
# preset, so an edit never drops another effect (get_needs_save is always false)
# and there is no effect-chain preset to pick (get_active_preset and list_presets
# are empty). Auto EQ's Last.fm genre lookup is not ported, so no key is kept and
# Auto stays off; Ryoku's filter has no output gain, so neither is the preamp.
set -u

die() {
    printf 'equalizer.sh: %s\n' "$*" >&2
    exit 1
}

state_dir=${1:?state dir}
shift
cmd=${1:-}
mkdir -p "$state_dir"
state_file=$state_dir/eq_state.json
custom_file=$state_dir/custom_presets.json
# Taken before waiting on the lock: a drag queues one band write per step and they
# win the lock in no particular order, so each carries the moment it was asked for
# and an older value never lands over a newer one.
now=${EPOCHREALTIME/[.,]/}

exec 9>"$state_dir/.lock"
flock 9

readonly DEFAULT='{"b":[0,0,0,0,0,0,0,0,0,0],"t":[0,0,0,0,0,0,0,0,0,0],"preset":"Flat","pending":false,"saved":{"b":[0,0,0,0,0,0,0,0,0,0],"preset":"Flat"},"dim":0.3}'
readonly BANDS='[.b1,.b2,.b3,.b4,.b5,.b6,.b7,.b8,.b9,.b10]'

# Ryoku's equalizer, without the lock (a filter it starts must not hold it).
eq() { ryoku-eq "$@" 9>&-; }

read_state() {
    if [[ -s $state_file ]] && jq -e 'type == "object"' "$state_file" >/dev/null 2>&1; then
        jq -c -n --argjson d "$DEFAULT" --slurpfile f "$state_file" '$d * $f[0]'
    else
        printf '%s\n' "$DEFAULT"
    fi
}

write_state() {
    printf '%s\n' "$1" >"$state_file.tmp"
    mv -f "$state_file.tmp" "$state_file"
}

read_custom() {
    if [[ -s $custom_file ]] && jq -e 'type == "object"' "$custom_file" >/dev/null 2>&1; then
        jq -c . "$custom_file"
    else
        printf '{}\n'
    fi
}

# Every band of the state follows a curve that was just put in force.
settle() {
    jq -c --argjson c "$1" --arg p "$2" --argjson t "$now" \
        '.b = $c | .t = [range(10) | $t] | .preset = $p | .pending = false | .saved = {b: $c, preset: $p}' <<<"$3"
}

# Make Ryoku's equalizer play a curve (a JSON array of ten gains).
play() {
    local curve=$1 s on i changed=false
    local -a want have
    s=$(eq get) || return 1
    on=$(jq -r '.on' <<<"$s")
    if jq -e 'all(. == 0)' <<<"$curve" >/dev/null; then
        # Flat is Ryoku's bypass: the filter leaves the graph instead of running a
        # curve that does nothing.
        if [[ $on == true ]]; then eq preset Flat; fi
        return
    fi
    read -r -a want <<<"$(jq -r '@tsv' <<<"$curve")"
    read -r -a have <<<"$(jq -r "$BANDS | @tsv" <<<"$s")"
    for i in "${!want[@]}"; do
        if [[ ${have[i]} != "${want[i]}" ]]; then
            eq set-band "$((i + 1))" "${want[i]}" || return 1
            changed=true
        fi
    done
    # The curve was already stored but switched off; a band write would have armed it.
    if [[ $changed == false && $on != true ]]; then eq on; fi
}

# A named curve: Ryoku's own preset when the name is one, else band by band.
play_named() {
    if [[ $1 != Custom ]] && eq preset "$1" 2>/dev/null; then
        return 0
    fi
    play "$2"
}

case $cmd in
get)
    st=$(read_state)
    # Outside an edit, Ryoku's equalizer is the truth: its card, a keybind or
    # `ryoku-eq` may have moved the curve since the popup was last open.
    if [[ $(jq -r '.pending' <<<"$st") != true ]] && s=$(eq get); then
        st=$(jq -c --argjson s "$s" "
            (if \$s.on then (\$s | $BANDS) else [range(10) | 0] end) as \$b
            | (if (\$s.on | not) then \"Flat\"
               elif \$s.preset != \"Custom\" then \$s.preset
               elif .saved.b == \$b then .saved.preset
               else \"Custom\" end) as \$p
            | .b = \$b | .preset = \$p | .saved = {b: \$b, preset: \$p}" <<<"$st")
        write_state "$st"
    fi
    jq -c '{b1: .b[0], b2: .b[1], b3: .b[2], b4: .b[3], b5: .b[4], b6: .b[5], b7: .b[6], b8: .b[7], b9: .b[8], b10: .b[9],
            preset, pending, preamp: 0, dim}' <<<"$st"
    ;;

set_band)
    idx=${2:-} db=${3:-}
    [[ $idx =~ ^([1-9]|10)$ ]] || die "band index must be 1-10"
    [[ $db =~ ^-?[0-9]+$ ]] || die "gain must be a whole number of dB"
    ((db > 12)) && db=12
    ((db < -12)) && db=-12
    st=$(jq -c --argjson i "$((idx - 1))" --argjson v "$db" --argjson t "$now" \
        'if .t[$i] < $t then .b[$i] = $v | .t[$i] = $t | .preset = "Custom" | .pending = true else . end' \
        <<<"$(read_state)")
    write_state "$st"
    ;;

preview)
    play "$(jq -c '.b' <<<"$(read_state)")"
    ;;

save)
    st=$(jq -c '.saved = {b: .b, preset: .preset} | .pending = false' <<<"$(read_state)")
    write_state "$st"
    play "$(jq -c '.b' <<<"$st")"
    ;;

revert_preview)
    st=$(read_state)
    curve=$(jq -c '.saved.b' <<<"$st")
    name=$(jq -r '.saved.preset' <<<"$st")
    play_named "$name" "$curve"
    write_state "$(settle "$curve" "$name" "$st")"
    ;;

preset)
    name=${2:-}
    [[ -n $name ]] || die "preset name missing"
    # Built-in curves first, as upstream's script does, then the custom presets.
    if eq preset "$name" 2>/dev/null; then
        curve=$(eq get | jq -c "if .on then $BANDS else [range(10) | 0] end") || exit 1
    elif curve=$(jq -ce --arg n "$name" ".[\$n] | select(. != null) | $BANDS | map(tonumber)" <<<"$(read_custom)"); then
        play "$curve" || exit 1
    else
        die "unknown preset: $name"
    fi
    write_state "$(settle "$curve" "$name" "$(read_state)")"
    ;;

apply)
    eq apply
    ;;

get_custom)
    read_custom
    ;;

save_custom)
    name=${2:-}
    [[ -n $name ]] || die "preset name missing"
    shift 2
    (($# == 10)) || die "save_custom needs ten band gains"
    for v in "$@"; do
        [[ $v =~ ^-?[0-9]+$ ]] || die "gain must be a whole number of dB"
    done
    curve=$(printf '%s\n' "$@" | jq -cs 'map(if . > 12 then 12 elif . < -12 then -12 else . end)')
    custom=$(jq -c --arg n "$name" --argjson c "$curve" \
        '.[$n] = {b1: $c[0], b2: $c[1], b3: $c[2], b4: $c[3], b5: $c[4], b6: $c[5], b7: $c[6], b8: $c[7], b9: $c[8], b10: $c[9]}' \
        <<<"$(read_custom)")
    printf '%s\n' "$custom" >"$custom_file.tmp"
    mv -f "$custom_file.tmp" "$custom_file"
    play "$curve" || exit 1
    write_state "$(settle "$curve" "$name" "$(read_state)")"
    ;;

delete_custom)
    name=${2:-}
    [[ -n $name ]] || die "preset name missing"
    custom=$(jq -c --arg n "$name" 'del(.[$n])' <<<"$(read_custom)")
    printf '%s\n' "$custom" >"$custom_file.tmp"
    mv -f "$custom_file.tmp" "$custom_file"
    write_state "$(jq -c --arg n "$name" \
        '(if .preset == $n then .preset = "Custom" else . end) | (if .saved.preset == $n then .saved.preset = "Custom" else . end)' \
        <<<"$(read_state)")"
    ;;

set_dim)
    v=${2:-}
    [[ $v =~ ^[0-9]*\.?[0-9]+$ ]] || die "dim must be a number"
    write_state "$(jq -c --argjson v "$v" '.dim = ([[$v, 0] | max, 0.85] | min)' <<<"$(read_state)")"
    ;;

get_needs_save | get_auto)
    printf 'false\n'
    ;;

get_lastfm_key | get_active_preset) ;;

list_presets)
    printf '[]\n'
    ;;

*)
    die "${cmd:-<none>} is not part of the Ryoku port"
    ;;
esac
