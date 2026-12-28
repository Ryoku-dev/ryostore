#!/usr/bin/env python3
"""Key labels for the on-screen keyboard, straight from xkbcommon.

Upstream's scripts/osk-layout-labels.py, the last Python one before it moved into its Rust program.

Usage: inir-accel osk-layout-labels "<layout description>"   (as niri/Hyprland report it, e.g. "Arabic")

Prints JSON: {"layout": "ara", "variant": "", "iso": bool, "keys": {"<evdev keycode>": [plain, shift]},
              "letters": [keycodes that type a letter], "combine": {"<keycode>": [plain, shift combining mark]}}
The OSK types evdev keycodes and the compositor's xkb keymap turns them into text, so labelling the
keys with what this same keymap produces is exactly what gets typed, for any layout.
"""

import ctypes
import json
import os
import shutil
import sys
import unicodedata

from . import core

EVDEV_OFFSET = 8
# Printable keys of a 105-key board (evdev codes); control keys keep their own labels.
KEYCODES = list(range(2, 14)) + list(range(16, 28)) + list(range(30, 42)) + list(range(43, 54)) + [86]
# What a dead key adds to the next letter, for surfaces that type text themselves (the lock keyboard).
DEAD_COMBINING = {
    "grave": "\u0300", "acute": "\u0301", "circumflex": "\u0302", "tilde": "\u0303", "macron": "\u0304",
    "breve": "\u0306", "abovedot": "\u0307", "diaeresis": "\u0308", "abovering": "\u030a",
    "doubleacute": "\u030b", "caron": "\u030c", "cedilla": "\u0327", "ogonek": "\u0328",
    "belowdot": "\u0323", "hook": "\u0309", "horn": "\u031b",
}
DEAD_KEYS = {
    "grave": "`", "acute": "´", "circumflex": "^", "tilde": "~", "macron": "¯", "breve": "˘",
    "abovedot": "˙", "diaeresis": "¨", "abovering": "˚", "doubleacute": "˝", "caron": "ˇ",
    "cedilla": "¸", "ogonek": "˛", "iota": "ͺ", "belowdot": ".", "hook": "̉", "horn": "̛",
    "stroke": "/", "greek": "α", "currency": "¤",
}


class RuleNames(ctypes.Structure):
    _fields_ = [(n, ctypes.c_char_p) for n in ("rules", "model", "layout", "variant", "options")]


def load_xkb():
    xkb = ctypes.CDLL("libxkbcommon.so.0")  # the soname: find_library would start a compiler
    xkb.xkb_context_new.restype = ctypes.c_void_p
    xkb.xkb_context_new.argtypes = [ctypes.c_int]
    xkb.xkb_context_include_path_get.restype = ctypes.c_char_p
    xkb.xkb_context_include_path_get.argtypes = [ctypes.c_void_p, ctypes.c_uint]
    xkb.xkb_context_num_include_paths.restype = ctypes.c_uint
    xkb.xkb_context_num_include_paths.argtypes = [ctypes.c_void_p]
    xkb.xkb_keymap_new_from_names.restype = ctypes.c_void_p
    xkb.xkb_keymap_new_from_names.argtypes = [ctypes.c_void_p, ctypes.POINTER(RuleNames), ctypes.c_int]
    xkb.xkb_keymap_mod_get_index.restype = ctypes.c_uint
    xkb.xkb_keymap_mod_get_index.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    xkb.xkb_state_new.restype = ctypes.c_void_p
    xkb.xkb_state_new.argtypes = [ctypes.c_void_p]
    xkb.xkb_state_update_mask.argtypes = [ctypes.c_void_p] + [ctypes.c_uint] * 6
    xkb.xkb_state_key_get_utf8.argtypes = [ctypes.c_void_p, ctypes.c_uint, ctypes.c_char_p, ctypes.c_size_t]
    xkb.xkb_state_key_get_one_sym.restype = ctypes.c_uint
    xkb.xkb_state_key_get_one_sym.argtypes = [ctypes.c_void_p, ctypes.c_uint]
    xkb.xkb_keysym_get_name.argtypes = [ctypes.c_uint, ctypes.c_char_p, ctypes.c_size_t]
    return xkb


def resolve(xkb, ctx, description):
    """Layout description → (layout, variant), read from the rules xkbcommon itself uses."""
    for i in range(xkb.xkb_context_num_include_paths(ctx)):
        root = xkb.xkb_context_include_path_get(ctx, i).decode()
        try:
            text = open(f"{root}/rules/evdev.lst", encoding="utf-8").read()
        except OSError:
            continue
        section = ""
        for line in text.splitlines():
            if line.startswith("! "):
                section = line[2:].strip()
                continue
            parts = line.split(None, 1)
            if len(parts) < 2:
                continue
            name, desc = parts[0], parts[1].strip()
            if section == "layout" and desc == description:
                return name, ""
            if section == "variant" and ":" in desc:
                layout, vdesc = desc.split(":", 1)
                if vdesc.strip() == description:
                    return layout.strip(), name
    return None, None


def dead_name(xkb, state, keycode):
    name = ctypes.create_string_buffer(64)
    xkb.xkb_keysym_get_name(xkb.xkb_state_key_get_one_sym(state, keycode), name, 64)
    sym = name.value.decode()
    return sym[5:] if sym.startswith("dead_") else ""


def label(xkb, state, keycode):
    buf = ctypes.create_string_buffer(64)
    xkb.xkb_state_key_get_utf8(state, keycode, buf, 64)
    text = buf.value.decode("utf-8", "replace")
    if not text:
        name = ctypes.create_string_buffer(64)
        xkb.xkb_keysym_get_name(xkb.xkb_state_key_get_one_sym(state, keycode), name, 64)
        sym = name.value.decode()
        return DEAD_KEYS.get(sym[5:], "") if sym.startswith("dead_") else ""
    if not text.isprintable() or text.isspace():
        return ""
    # A lone combining mark (Arabic harakat, Hebrew points) is drawn on a dotted circle.
    if all(unicodedata.combining(c) for c in text):
        return "◌" + text
    return text


def layout_labels(args):
    """osk-layout-labels <layout description>: what each key types, as JSON."""
    if len(args) != 1 or not args[0]:
        return core.fail("usage: shima osk-layout-labels <layout>", 2)
    try:
        xkb = load_xkb()
    except OSError:
        return core.fail("shima: libxkbcommon is not installed", 1)
    ctx = xkb.xkb_context_new(0)
    layout, variant = resolve(xkb, ctx, args[0])
    if not layout:
        print(json.dumps({"error": f"unknown layout: {args[0]}"}))
        return 1
    names = RuleNames(b"evdev", b"pc105", layout.encode(), variant.encode(), b"")
    keymap = xkb.xkb_keymap_new_from_names(ctx, ctypes.byref(names), 0)
    if not keymap:
        print(json.dumps({"error": f"xkbcommon could not compile {layout}({variant})"}))
        return 1
    plain = xkb.xkb_state_new(keymap)
    shifted = xkb.xkb_state_new(keymap)
    shift_mask = 1 << xkb.xkb_keymap_mod_get_index(keymap, b"Shift")
    xkb.xkb_state_update_mask(shifted, shift_mask, 0, 0, 0, 0, 0)

    keys = {}
    combine = {}
    letters = []
    for code in KEYCODES:
        # Every printable key is listed, empty when this layout types nothing there.
        keys[str(code)] = [label(xkb, plain, code + EVDEV_OFFSET), label(xkb, shifted, code + EVDEV_OFFSET)]
        dead = [DEAD_COMBINING.get(dead_name(xkb, st, code + EVDEV_OFFSET), "") for st in (plain, shifted)]
        if any(dead):
            combine[str(code)] = dead
        if unicodedata.category(keys[str(code)][0].replace("◌", "")[:1] or " ")[0] in "LM":
            letters.append(code)
    # The ISO key (between left Shift and Z) only matters when it types something no other key does.
    elsewhere = {c for code, pair in keys.items() if code != "86" for c in pair}
    iso = any(c and c not in elsewhere for c in keys.get("86", []))
    print(json.dumps({"layout": layout, "variant": variant, "iso": iso, "keys": keys,
                      "letters": letters, "combine": combine}, ensure_ascii=False))
    return 0


# Evdev codes of the keys that are held, by wtype's name for each.
HELD = {29: "ctrl", 97: "ctrl", 42: "shift", 54: "shift", 56: "alt", 100: "altgr", 125: "logo", 126: "logo"}


def keysym(xkb, state, keycode):
    name = ctypes.create_string_buffer(64)
    xkb.xkb_keysym_get_name(xkb.xkb_state_key_get_one_sym(state, keycode + EVDEV_OFFSET), name, 64)
    return name.value.decode()


def type_keys(args):
    """osk-type <layout> <keycode:0|1>...: `ydotool key`, or wtype where Ryoku has no ydotool."""
    if len(args) < 2:
        return core.fail("usage: shima osk-type <layout> <keycode:state>...", 2)
    events = [tuple(int(part) for part in one.split(":")) for one in args[1:]]
    if shutil.which("ydotool"):
        return core.run(["ydotool", "key", "--key-delay", "0", *args[1:]])[0]
    # wtype lets go of everything when it ends, so what is held is kept here between two calls.
    record = os.path.join(core.runtime_dir(), "shima-osk-held")
    try:
        with open(record, encoding="utf-8") as handle:
            held = [int(code) for code in handle.read().split()]
    except (OSError, ValueError):
        held = []
    xkb = ctx = keymap = None
    for code, down in events:
        if code in HELD:
            held = [one for one in held if one != code] + ([code] if down else [])
            continue
        if not down:
            continue
        if keymap is None:
            xkb = load_xkb()
            ctx = xkb.xkb_context_new(0)
            layout, variant = resolve(xkb, ctx, args[0])
            names = RuleNames(b"evdev", b"pc105", (layout or "us").encode(), (variant or "").encode(), b"")
            keymap = xkb.xkb_keymap_new_from_names(ctx, ctypes.byref(names), 0)
        mods = list(dict.fromkeys(HELD[one] for one in held))
        state = xkb.xkb_state_new(keymap)
        mask = 0
        for wanted, modifier in (("shift", b"Shift"), ("altgr", b"Mod5")):
            if wanted in mods:
                mask |= 1 << xkb.xkb_keymap_mod_get_index(keymap, modifier)
        xkb.xkb_state_update_mask(state, mask, 0, 0, 0, 0, 0)
        name = keysym(xkb, state, code)
        if name == "NoSymbol":
            continue
        buf = ctypes.create_string_buffer(64)
        xkb.xkb_state_key_get_utf8(state, code + EVDEV_OFFSET, buf, 64)
        text = buf.value.decode("utf-8", "replace")
        if text.isprintable() and text and set(mods) <= {"shift", "altgr"}:
            # -k reads a key's name without its case, so a character goes as text.
            command = ["wtype", "--", text]
        else:
            command = ["wtype", *(part for mod in mods for part in ("-M", mod)), "-k", name]
        code_, _, err = core.run(command, timeout=5)
        if code_:
            sys.stderr.write(err.decode("utf-8", "replace"))
            return code_
    os.makedirs(core.runtime_dir(), exist_ok=True)
    with open(record, "w", encoding="utf-8") as handle:
        handle.write(" ".join(str(code) for code in held))
    return 0
