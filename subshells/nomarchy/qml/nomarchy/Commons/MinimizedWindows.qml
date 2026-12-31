pragma Singleton
import QtQuick 6.11
import Quickshell

// Ryoku: the maker keeps the dock up while minimized windows have no other way
// back. Ryoku's compositors minimize nothing, so there is never one waiting.
Singleton {
  readonly property bool needDock: false
  function add(list) {}
  function remove(list) {}
}
