#!/bin/sh
# What the graphics card says of itself, for services/Gpu.qml.
#   gpu.sh find              which card to show: "<vendor> <card folder>"
#   gpu.sh read <folder> [named]  one reading, a "key value" to a line (amd,
#                            intel); the name too, unless it is known
#   gpu.sh doze <folder> <s> an NVIDIA card that may sleep: a line of
#                            nvidia-smi every <s> seconds, or "asleep"
# A laptop's second card sleeps while nothing uses it, and asking wakes it:
# it is asked only when the kernel says it is up.
SYS=${SPARKFROST_SYS:-/sys}

one() { cat "$1" 2>/dev/null; }
say() { [ -n "$2" ] && echo "$1 $2"; }
asleep() { case "$(one "$1/device/power/runtime_status")" in suspended | suspending) return 0 ;; esac; return 1; }
ask() { nvidia-smi -i 0 --query-gpu=name,utilization.gpu,temperature.gpu,memory.used,memory.total,clocks.gr,power.draw,power.limit,fan.speed,pstate,driver_version --format=csv,noheader,nounits; }

find_card() {
    best= most=-1 nv= intel= cards=0
    for c in "$SYS"/class/drm/card[0-9] "$SYS"/class/drm/card[0-9][0-9]; do
        [ -e "$c/device/vendor" ] || continue
        cards=$((cards + 1))
        case "$(one "$c/device/vendor")" in
        0x10de) [ -z "$nv" ] && nv=$c ;;
        0x1002)
            # Of two, the one with more memory of its own is the real one.
            v=$(one "$c/device/mem_info_vram_total")
            v=$((${v:-0} / 1048576))
            if [ -e "$c/device/gpu_busy_percent" ] && [ "$v" -gt "$most" ]; then best=$c most=$v; fi ;;
        0x8086) intel=$c ;;
        esac
    done
    if command -v nvidia-smi >/dev/null 2>&1; then
        # Beside another card, with no screen of its own, it may sleep.
        if [ -n "$nv" ] && [ "$cards" -gt 1 ] && [ "$(one "$nv/device/power/control")" = auto ] && ! cat "$nv"/card*-*/status 2>/dev/null | grep -qx connected; then
            echo "doze $nv"
            return
        fi
        nvidia-smi -L >/dev/null 2>&1 && { echo "nvidia $nv"; return; }
    fi
    [ -n "$best" ] && { echo "amd $best"; return; }
    [ -n "$intel" ] && echo "intel $intel"
}

read_card() {
    c=$1
    asleep "$c" && { echo "asleep 1"; return; }
    [ "$2" = named ] || say name "$(lspci -s "$(basename "$(readlink -f "$c/device")")" 2>/dev/null | head -n 1 | sed 's/^[^ ]* [^:]*: //; s/ (rev [^)]*)$//; s/.*\[\([^]]*\)\]$/\1/; s/^Intel Corporation //')"
    for h in "$c"/device/hwmon/hwmon*; do
        [ -d "$h" ] || continue
        say temp "$(one "$h/temp1_input")"
        say crit "$(one "$h/temp1_crit")"
        p=$(one "$h/power1_average")
        say power "${p:-$(one "$h/power1_input")}"
        say cap "$(one "$h/power1_cap")"
        say hz "$(one "$h/freq1_input")"
        say pwm "$(one "$h/pwm1")"
        break
    done
    say busy "$(one "$c/device/gpu_busy_percent")"
    say used "$(one "$c/device/mem_info_vram_used")"
    say total "$(one "$c/device/mem_info_vram_total")"
    # Intel counts how long the card has rested; the rest of the time it worked.
    for f in "$c/gt/gt0/rc6_residency_ms" "$c/power/rc6_residency_ms" "$c/device/tile0/gt0/gtidle/idle_residency_ms"; do
        [ -r "$f" ] && { say rested "$(one "$f")"; break; }
    done
    for f in "$c/gt/gt0/rps_act_freq_mhz" "$c/gt_act_freq_mhz" "$c/device/tile0/gt0/freq0/act_freq"; do
        [ -r "$f" ] && { say mhz "$(one "$f")"; break; }
    done
    read -r up _ </proc/uptime && echo "at $up"
}

case "$1" in
find) find_card ;;
read) read_card "$2" "$3" ;;
doze)
    while :; do
        if asleep "$2"; then echo asleep; else ask || echo asleep; fi
        sleep "${3:-10}"
    done ;;
esac
