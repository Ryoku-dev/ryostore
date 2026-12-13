#!/usr/bin/env bash
# The reference's (ii-p3drovfx) scripts/videos/record.sh command line on Ryoku's
# recorder. Ryoku keeps the capture (GPU Screen Recorder behind `ryoku-shell
# record`) and its state; the shell mirrors that state into this item's
# screenRecord state, which the bar's record indicator, the island and the record
# buttons read; this script asks the Recorder itself (`ryoku-shell record status`). Nothing here starts a recorder itself or reads Ryoku's status file.
#
#   record.sh                       stop a running capture, else start one
#   record.sh --pause               pause a running capture, or resume a paused one
#   record.sh [--force-record] [--fullscreen|--region [X,Y WxH]|--window] [--sound] [--mic]
#   record.sh --region --geometry WxH+X+Y [--with-desktop-audio] [--with-microphone-audio]
#                                   (Imi's region selector, in Ryoku's recorder form)
set -u
ITEM=imi
config="${XDG_CONFIG_HOME:-$HOME/.config}/ryoku/subshells/$ITEM/config.json"

setting() {
    local value=""
    [[ -r $config ]] && value=$(jq -r "$1 // empty" "$config" 2>/dev/null)
    printf '%s' "${value:-$2}"
}

# the Recorder's own state: recording, paused or idle
state=$(ryoku-shell record status 2>/dev/null)

if [[ ${1:-} == --pause ]]; then
    case $state in
    paused) exec ryoku-shell record resume ;;
    recording) exec ryoku-shell record pause ;;
    esac
    exit 0
fi

# like upstream, any call while a capture runs stops it
if [[ $state == recording || $state == paused ]]; then
    exec ryoku-shell record stop
fi

mode="" region="" geometry="" sound=$(setting .screenRecord.recordAudio false) mic=$(setting .screenRecord.recordMic false)
args=("$@")
for ((i = 0; i < ${#args[@]}; i++)); do
    case ${args[i]} in
    --fullscreen) mode=fullscreen ;;
    --window) mode=window ;;
    --region)
        mode=region
        if ((i + 1 < ${#args[@]})) && [[ ${args[i + 1]} != --* ]]; then
            region=${args[i + 1]}
            i=$((i + 1))
        fi
        ;;
    --geometry)
        mode=region
        if ((i + 1 < ${#args[@]})); then
            geometry=${args[i + 1]}
            i=$((i + 1))
        fi
        ;;
    --sound | --with-desktop-audio) sound=true ;;
    --mic | --with-microphone-audio) mic=true ;;
    esac
done
[[ -n $mode ]] || mode=$(setting .screenRecord.mode fullscreen)

start=(ryoku-shell record start)
case $mode in
region | window)
    # Ryoku draws its own selection when no box is given; slurp's "X,Y WxH" becomes WxH+X+Y
    start+=(--region)
    if [[ $geometry =~ ^[0-9]+x[0-9]+\+-?[0-9]+\+-?[0-9]+$ ]]; then
        start+=(--geometry "$geometry")
    elif [[ $region =~ ^(-?[0-9]+),(-?[0-9]+)\ ([0-9]+)x([0-9]+)$ ]]; then
        start+=(--geometry "${BASH_REMATCH[3]}x${BASH_REMATCH[4]}+${BASH_REMATCH[1]}+${BASH_REMATCH[2]}")
    fi
    ;;
*) start+=(--fullscreen) ;;
esac
[[ $sound == true ]] && start+=(--with-desktop-audio)
[[ $mic == true ]] && start+=(--with-microphone-audio)
exec "${start[@]}"
