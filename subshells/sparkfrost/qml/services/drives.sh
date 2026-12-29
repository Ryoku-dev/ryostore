#!/bin/sh
# What each drive says of itself, for Storage.qml. No root, and a disk that
# sleeps is not woken: the kernel's sensor files for the drives without
# platters, and for the rest what UDisks last noted (it looks every ten
# minutes and leaves sleeping disks alone).
#   hw <drive> <millidegrees> <limit in millidegrees, or 0>
# then the lines of `udisksctl dump` that matter.
export LC_ALL=C
# (SPARKFROST_SYS stands in for /sys in tests.)
for d in "${SPARKFROST_SYS:-/sys}"/block/*; do
    n=${d##*/}
    case $n in loop* | ram* | zram* | sr* | dm-* | md*) continue ;; esac
    [ "$(cat "$d/queue/rotational" 2>/dev/null)" = 1 ] && continue
    for h in "$d"/device/hwmon*/ "$d"/device/hwmon/hwmon*/ "$d"/device/nvme*/hwmon*/ "$d"/device/nvme*/hwmon/hwmon*/; do
        [ -r "${h}temp1_input" ] || continue
        t=$(cat "${h}temp1_input" 2>/dev/null) || continue
        c=$(cat "${h}temp1_crit" 2>/dev/null)
        echo "hw $n $t ${c:-0}"
        break
    done
done
command -v udisksctl >/dev/null 2>&1 || exit 0
if command -v timeout >/dev/null 2>&1; then
    timeout 5 udisksctl dump 2>/dev/null
else
    udisksctl dump 2>/dev/null
fi | awk '/^\/org\/freedesktop\/UDisks2\//{on = /\/drives\//; if (on) print "drive"; next} on && /^ +(Serial|SmartTemperature|SmartUpdated|SmartFailing|SmartPowerOnSeconds|SmartPowerOnHours|SmartCriticalWarning):/{sub(/^ +/, ""); print}'
exit 0
