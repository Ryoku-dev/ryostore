# Hyperion v2 appearance audit

Candidate: **Imi 2.1.1**, recorded 2026-11-29. Downloads remain paused for
version-matched resource measurements and owner acceptance. Older measurements
were neither relabelled nor used as results for this version.

Common and dock appearance adapters forward the same shared roles/cuts. Private palette editing pages and an unused swatch picker are removed. The ResourceUsage compatibility adapter forwards the platform sampler and demand. Shape masks, media art, clocks and device hue/temperature inputs keep their data geometry.

`appearance_check.py` passed 96 live file-driven appearances and native cleanup.
The runtime suite covers 17 modes:
`bar, bar-routing, bar-settings, notification-icons, extras, extras-panels, full, switch-bar, dock, dock-menu, multi-dock, dock-settings, dock-clock, platform-dock, timer-alert, timer-draft, core-settings`. It checks native surfaces, independent roles, supplied extras/full
entries, mixed selections, routing, menu lifetime and unload. Python additionally
has a five-tab native Settings content/opacity regression check. Window-manager
state is a fixture; multi-dock cases use native output hosts.

`install_check.py` copies this item into a private scratch catalogue and calls
`tools.ryostore_tools.catalogue.build`. It exercises the real backend's paused
install guard, manifest verification, inactive packing, independent preparation,
full preset, mixed choices and removal. Only that private registry is unpaused.
Final private results live under the retained scratch path below; no central
manifest/registry is written by this test.

Imi retains the Python forest fixture already used for its previews. Captures run on a native headless output; Settings is floated at 1400x900. The notification and dock menu are actual native interactions.

All 10 showcase images are current native scenes, inspected individually.
Their original output times, scene hashes and exact final paths are in
[the capture record](../screenshots/capture.json). The record includes SHA-256
for Theme.qml, StyleRect.qml, StylePalette.qml, Tokens.qml and Lithic.qml, and
the aggregate of the item's QML/JS sources. Source snapshots and logs remain in
`/home/nero/.cache/ryoku-hyperion-catalogue/retained/`.

Final capture roots:

- `subshell`: `/home/nero/.cache/ryoku-hyperion-catalogue/retained/imi-desktop-kx7ievcm`
- `bar`: `/home/nero/.cache/ryoku-hyperion-catalogue/retained/imi-desktop-wwcqqmcm`
- `dock`: `/home/nero/.cache/ryoku-hyperion-catalogue/retained/imi-desktop-234s4c1w`

Imi retains its declared Hyprland requirement and the documented missing optional settings/media-font assets. Hardware controls, real audio/network/account integrations, physical
multi-display changes and resource use need lab/owner testing. The private
hardware/system buses are disconnected. Empty/off readings are actual fixture
state. Installed Quickshell 0.3.2 has a Qt 6.12.0/6.12.1 mismatch; Gokko/Python
X11 captures use the existing separate matching-Qt build, without installing or
modifying system packages. Source lifecycle tests use the installed executable; final packed retries use the matching-Qt build where recorded.

The obsolete central Imi `ResourceUsage.qml:cpuRamTimer` exception was removed
by the parent integrator. No new central behaviour exception is required.
