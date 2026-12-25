import QtQuick
import "../../../../../../services"
import "../../../../../common/widgets"

/** The laptop charging: a bolt and how full it is. */
MarkerPill {
    symbol: "bolt"
    shape: MaterialShape.Shape.Cookie9Sided
    text: Battery.percent + "%"
    tabular: true
}
