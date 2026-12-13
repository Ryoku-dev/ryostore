# Glasspane

A familiar Windows 11-inspired taskbar and Start menu for Ryoku Hyperion.
Glasspane is a subshell, not a desktop environment or window manager.

Development version 0.5.0 is unlisted. The bar and launcher use native Ryoku
application, window, workspace, tray, notification, audio and power services.
Pins and recent applications are stored in Glasspane's own settings file.
No proprietary Microsoft assets are included.

See tests/HANDOFF.md for development status and testing.


## Using Glasspane

The taskbar's left edge shows the active desktop and number of occupied/active
workspaces on the monitor. The gear opens Glasspane Settings, where appearance,
accent, taskbar sizing and alignment, icon visibility, pin lists and animation
preferences can be changed. Quick settings also has a dark mode toggle.

Start opens the pinned grid; Search opens a separate search view. The keyboard
button reads the current Ryoku shortcut inventory on demand. Window previews
use one-shot compositor captures only while hovering, with an app icon fallback.
The tray displays real SNI items and their published menus.

Glasspane's own settings do not change the compositor or the global Ryoku theme.
The optional notification contribution can be selected separately in Ryoku
Settings. The original app icon is used when the platform has one; apps with
no registered icon use a neutral, original application illustration.

Local development install uses source glasspane-development and the bar,
launcher/glasspane-start, notification/glasspane-toast and
settings/glasspane-settings parts. This candidate is not listed or published.


## Learn and personalise

Open the taskbar gear to find eight settings and learning pages. The search
field matches settings pages and educational topics. Learn Ryoku, Terminal
basics, Installing applications and FAQ use a shared local content index.
Package guidance detects the distribution from /etc/os-release and prioritises
matching guidance. Example commands are copied, never executed by the guide.

The taskbar's frosted appearance uses a neutral, lightly tinted material approximation
with a single edge separator. It does not capture the desktop or supply a
native blur hook on this Niri session. Transparency and tint are configurable.
Reset and restore are scoped to Glasspane's own preferences, with confirmation
and a previous-preferences backup in the same settings file.


Package help is separated into five guides (NixOS, Arch, Fedora, Void and
Flatpak). The detected distribution is selected by default. The other
distribution guides are explicitly labelled, including in search.

Native control regression: run qmltestrunner against tests/tst_slider.qml
with the Qt Quick Controls import path from the installed runtime and
QT_QPA_PLATFORM=offscreen. It exercises click, drag and keyboard changes
at all three settings ranges.


## Taskbar

Uniform 44 × 40 application slots at the default 48px bar height, a 188px
Search field, neutral nearly opaque material and a centred group independent
of the side clusters. Right-click the blank taskbar for Taskbar settings.
Drag pinned applications horizontally to reorder them. Right-click a hidden
tray icon to show it on the taskbar (up to six visible), or right-click a
visible icon to return it to the overflow. Task View uses native workspace
IDs and window snapshots where the compositor supplies frames; an application
icon is shown otherwise. No simulated desktop minimisation or global window
manager changes.

System icons adapted from Microsoft Fluent UI System Icons, MIT licensed.
The bundled qml/shared/icons/FLUENT-LICENSE.txt and FLUENT-SOURCES.txt retain
the licence and exact upstream revision. The Start mark is drawn in QML.

The taskbar floats by default with 8px side and bottom gaps. Disable Floating taskbar under Taskbar settings for the original edge-to-edge layout. Both layouts reserve their full vertical extent and reposition flyouts accordingly. Floating mode also reserves 8px above the bar so tiled windows clear its frame.


## Desktop widgets

Install the optional `desktopWidgets/glasspane-widgets` part and add individual
widgets using Ryoku's native Edit widgets menu. Weather, Media, Quick Actions
and System each offer medium and compact sizes, native positioning and scaling,
and follow Glasspane's appearance and accent. No widgets are enabled automatically.
Weather uses the existing Ryoku location and units; Media uses native MPRIS
and cached artwork; Quick Actions uses the system services; System uses the
shared monitor only while the widget is visible. Unsupported controls are
disabled. No separate weather fetcher, audio service or monitoring daemon.
