import QtQuick 6.11
import shell.services as Ryoku
import nomarchy.Commons
import nomarchy.Ui

BarIndicator {
  id: root

  active: Ryoku.Flags.keepAwake
  // A mug without a saucer, which drew a line under the cup.
  activeText: ""
  inactiveText: ""
  activeTooltipText: I18n.t("bar.allowIdleLock")
  inactiveTooltipText: I18n.t("bar.stayAwake")

  function toggle() {
    Ryoku.Flags.keepAwake = !Ryoku.Flags.keepAwake
  }

  onPressed: function() { root.toggle() }
}
