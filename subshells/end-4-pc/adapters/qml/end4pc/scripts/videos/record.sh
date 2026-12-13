#!/usr/bin/env bash
# Upstream's scripts/videos/record.sh command line on Ryoku's recorder. Ryoku keeps
# the capture (GPU Screen Recorder behind `ryoku-shell record`) and its state; the
# shell mirrors that state into Persistent.states.record.enable, which the bar's
# record button and dynamic island read. Nothing here starts a recorder itself or
# reads Ryoku's status file.
#
#   record.sh                           stop a running capture, else record a region
#   record.sh --fullscreen [--sound] [--mic]
#   record.sh --region 'X,Y WxH' [--sound] [--mic]
#   record.sh --toggle-mic              (upstream re-routes wf-recorder's audio; Ryoku
#                                        keeps a capture's audio for its whole length)
set -u

state=$(ryoku-shell record status 2>/dev/null)
if [[ $state == recording || $state == paused ]]; then
    exec ryoku-shell record stop
fi

fullscreen=false region="" sound=false mic=false
args=("$@")
for ((i = 0; i < ${#args[@]}; i++)); do
    case ${args[i]} in
    --fullscreen) fullscreen=true ;;
    --region)
        if ((i + 1 < ${#args[@]})); then
            region=${args[i + 1]}
            i=$((i + 1))
        fi
        ;;
    --sound) sound=true ;;
    --mic) mic=true ;;
    --toggle-mic) exit 0 ;;
    esac
done

start=(ryoku-shell record start)
if [[ $fullscreen == true ]]; then
    start+=(--fullscreen)
else
    # Ryoku draws its own selection when no box is given; slurp's "X,Y WxH" becomes WxH+X+Y
    start+=(--region)
    if [[ $region =~ ^(-?[0-9]+),(-?[0-9]+)\ ([0-9]+)x([0-9]+)$ ]]; then
        start+=(--geometry "${BASH_REMATCH[3]}x${BASH_REMATCH[4]}+${BASH_REMATCH[1]}+${BASH_REMATCH[2]}")
    fi
fi
[[ $sound == true ]] && start+=(--with-desktop-audio)
[[ $mic == true ]] && start+=(--with-microphone-audio)
exec "${start[@]}"
