#!/usr/bin/env python3
"""Verbs that read the session keyring: __keyring-lookup.

Secrets leave this module on stdout only: never on a command line, in a log or in
an error, because the shell keeps API keys and browser cookies here.
"""
from __future__ import annotations
import shutil

from . import core

# The attribute KeyringStorage.qml stores the shell's blob under; change both or neither.
ATTRIBUTE = ("application", "illogical-impulse")
DEFAULT_COLLECTION = "/org/freedesktop/secrets/aliases/default"
LOGIN_COLLECTION = "/org/freedesktop/secrets/collection/login"


def _locked(object_path: str) -> bool | None:
    """None when the secrets service cannot answer, else whether that collection is locked."""
    code, out, _ = core.text([
        "busctl", "--user", "get-property", "org.freedesktop.secrets",
        object_path, "org.freedesktop.Secret.Collection", "Locked",
    ])
    if code:
        return None
    value = out.strip()
    if value == "b false":
        return False
    if value == "b true":
        return True
    return None


def _unlocked() -> bool:
    for path in (DEFAULT_COLLECTION, LOGIN_COLLECTION):
        locked = _locked(path)
        if locked is not None:
            return not locked
    return False


def keyring_lookup(args):
    """__keyring-lookup: print the stored blob, or not found / locked on stdout."""
    if args:
        return core.fail("helper keyring: lookup takes no arguments", 2)
    if not shutil.which("secret-tool"):
        return core.missing("secret-tool", "libsecret-tools provides it")
    code, out, _ = core.text(["secret-tool", "lookup", *ATTRIBUTE])
    secret = out.rstrip("\n")
    if code == 0 and secret:
        core.say(secret)
        return 0
    if _unlocked():
        core.say("not found")
        return 1
    core.say("locked")
    return 2
