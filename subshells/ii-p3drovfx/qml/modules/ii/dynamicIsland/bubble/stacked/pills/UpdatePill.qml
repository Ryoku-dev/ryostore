import QtQuick
import "../../../../../../services"
import "../../../../../common/widgets"
import "../../../../../../services/shellUpdates"

/** A shell update waiting: how many commits of it, when that is known. */
MarkerPill {
    readonly property int behind: ShellUpdates.commitsBehind
    symbol: "deployed_code_update"
    shape: MaterialShape.Shape.Cookie6Sided
    text: behind > 1 ? Translation.tr("%1 commits").arg(behind) : behind === 1 ? Translation.tr("1 commit") : Translation.tr("Update")
}
