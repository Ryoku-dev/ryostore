import QtQuick
import Quickshell
import "../../common"
import "../looks"

WPopupToolTip {
    anchorEdges: Config.options.waffles.bar.bottom ? Edges.Top : Edges.Bottom
}
