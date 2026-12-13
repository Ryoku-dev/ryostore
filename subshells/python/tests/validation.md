# Hyperion v2 appearance audit

Candidate: **Python 1.1.1**, recorded 2026-11-29. Downloads remain paused for
version-matched resource measurements and owner acceptance. Older measurements
were neither relabelled nor used as results for this version.

ThemeBackend and the launcher preview forward shared roles. The private palette catalogue/editor is removed. GuidePopup clips through StyleRect, and DockTab no longer redeclares inherited required properties. SysData and Cava claim shared telemetry/audio demand and release it on unload.

`appearance_check.py` passed 96 live file-driven appearances and native cleanup.
The runtime suite covers 13 modes:
`bar, bar-panels, bar-settings, dock, dock-menu, multi-dock, launcher, launcher-settings, launcher-panel, extras, full, switch-bar, mixed`. It checks native surfaces, independent roles, supplied extras/full
entries, mixed selections, routing, menu lifetime and unload. Python additionally
has a five-tab native Settings content/opacity regression check. Window-manager
state is a fixture; multi-dock cases use native output hosts.

`install_check.py` copies this item into a private scratch catalogue and calls
`tools.ryostore_tools.catalogue.build`. It exercises the real backend's paused
install guard, manifest verification, inactive packing, independent preparation,
full preset, mixed choices and removal. Only that private registry is unpaused.
Final private results live under the retained scratch path below; no central
manifest/registry is written by this test.

Python retains its existing generated forest fixture. Settings is fully framed at 1400x880; native keyboard input opens Bar > General. The Notes capture keeps the actual panel hovered while its asynchronous content loads. The independent bar shows its real populated calendar and clock; the disconnected weather service remains Unknown.

All 13 showcase images are current native scenes, inspected individually.
Their original output times, scene hashes and exact final paths are in
[the capture record](../screenshots/capture.json). The record includes SHA-256
for Theme.qml, StyleRect.qml, StylePalette.qml, Tokens.qml and Lithic.qml, and
the aggregate of the item's QML/JS sources. Source snapshots and logs remain in
`/home/nero/.cache/ryoku-hyperion-catalogue/retained/`.

Final capture roots:

- `subshell`: `/home/nero/.cache/ryoku-hyperion-catalogue/retained/python-desktop-anxr1erc`
- `bar`: `/home/nero/.cache/ryoku-hyperion-catalogue/retained/python-desktop-h_tr1wtb`
- `dock`: `/home/nero/.cache/ryoku-hyperion-catalogue/retained/python-desktop-u3lm11kz`
- `launcher`: `/home/nero/.cache/ryoku-hyperion-catalogue/retained/python-desktop-v9djd998`

Hardware controls, real audio/network/account integrations, physical
multi-display changes and resource use need lab/owner testing. The private
hardware/system buses are disconnected. Empty/off readings are actual fixture
state. Installed Quickshell 0.3.2 has a Qt 6.12.0/6.12.1 mismatch; Gokko/Python
X11 captures use the existing separate matching-Qt build, without installing or
modifying system packages. Source lifecycle tests use the installed executable; final packed retries use the matching-Qt build where recorded.

The obsolete central Imi `ResourceUsage.qml:cpuRamTimer` exception was removed
by the parent integrator. No new central behaviour exception is required.
