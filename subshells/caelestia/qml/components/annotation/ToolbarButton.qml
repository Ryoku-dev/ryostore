import "../../config"
import "../../port/core/Scheme"
import "../controls"

IconButton {
    shapeMorph: true
    isRound: true
    inactiveColour: Colours.palette.primaryContainer
    inactiveOnColour: Colours.palette.onPrimaryContainer
    implicitWidth: implicitHeight + Tokens.padding.small * 2
    padding: Tokens.padding.small
}
