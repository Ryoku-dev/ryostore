"""Shima's helper verbs, in one package.

Two entry points share it: ``inir`` answers the verbs upstream directed at its Go
program and ``inir-accel`` the verbs it directed at its Rust program. A Store item
ships no compiled program, so both are Python. Every verb imports only the module
that owns it, because the shell calls them from bar clicks and keybinds.
"""
