import QtQuick
import shell.barkit as Platform

// Click-away for upstream popups: Ryoku's neutral focus grab, which uses the
// compositor's focus-grab protocol where Wm reports one and stays inert elsewhere.
Platform.FocusGrab {}
