import QtQuick 6.11
import shell.services as Ryoku
import nomarchy.Commons
import nomarchy.Ui

BarIndicator {
  id: root

  active: Ryoku.Nightlight.on
  activeText: "󰔎"
  inactiveText: "󰔎"
  activeTooltipText: I18n.t("bar.dayLight")
  inactiveTooltipText: I18n.t("bar.nightLight")

  function toggle() {
    Ryoku.Nightlight.toggle()
  }

  onPressed: function() { root.toggle() }
}
