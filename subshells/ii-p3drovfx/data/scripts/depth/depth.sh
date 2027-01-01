#!/usr/bin/env bash
# Runs depth.py inside the shell's venv (numpy, opencv and pillow live there),
# at the lowest CPU and IO priority: cutting out a wallpaper is never urgent.
unset LD_LIBRARY_PATH PYTHONHOME PYTHONPATH
export PATH="$HOME/.local/bin:$PATH"
venv="${ILLOGICAL_IMPULSE_VIRTUAL_ENV:-${XDG_STATE_HOME:-$HOME/.local/state}/quickshell/.venv}"
py="$(eval echo "$venv")/bin/python3"
if [[ ! -x $py ]]; then
    # Ryoku: the system's Python. No pip and no environment of our own, so say what is missing.
    py=python3
    need=$("$py" -E -c 'import importlib.util as u
print(*[p for m, p in (("numpy", "python-numpy"), ("cv2", "python-opencv"), ("PIL", "python-pillow"), ("onnxruntime", "python-onnxruntime")) if not u.find_spec(m)])')
    if [[ -n $need ]]; then
        printf '{"event": "missing", "packages": "%s"}\n' "$need"
        exit 0
    fi
fi
exec nice -n 19 ionice -c 3 "$py" -E "$(dirname "$(readlink -f "$0")")/depth.py" "$@"
