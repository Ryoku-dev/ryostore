pragma ComponentBehavior: Bound

import inir.modules.common
import inir.modules.common.widgets
import inir.services
import QtQuick
import QtQuick.Layouts

Item {
    id: root
    readonly property bool nativeBlurActive: !Appearance.gameModeMinimal && !Appearance.zzzEverywhere
        && !Appearance.regaliaEverywhere && Appearance.useCompositorBlur("panels", Appearance.blurTopology.roundedRectangle)
    property alias blurSurface: card

    implicitWidth: Appearance.sizes.osdWidth + 2 * Appearance.sizes.elevationMargin
    implicitHeight: card.implicitHeight + 2 * Appearance.sizes.elevationMargin
    clip: true

    StyledRectangularShadow { target: card }

    Rectangle {
        id: card
        anchors {
            fill: parent
            margins: Appearance.sizes.elevationMargin
        }
        radius: Appearance.editorialEverywhere ? Appearance.editorial.radius : Appearance.rounding.full
        color: root.nativeBlurActive ? Appearance.glassTint(Appearance.colors.colLayer0, true)
             : Appearance.angelEverywhere ? Appearance.angel.colGlassPopup
             : Appearance.inirEverywhere ? Appearance.inir.colLayer1
             : Appearance.auroraEverywhere ? Appearance.aurora.colPopupSurface
             : Appearance.colors.colLayer0
        border.width: Appearance.angelEverywhere ? Appearance.angel.cardBorderWidth
            : Appearance.auroraEverywhere || Appearance.inirEverywhere || root.nativeBlurActive ? 1 : 0
        border.color: Appearance.angelEverywhere ? Appearance.angel.colCardBorder
            : Appearance.inirEverywhere ? Appearance.inir.colBorder
            : Appearance.auroraEverywhere ? Appearance.aurora.colTooltipBorder
            : Appearance.glassBorder("transparent", root.nativeBlurActive)
        implicitHeight: contentRow.implicitHeight + contentRow.anchors.topMargin + contentRow.anchors.bottomMargin

        RowLayout {
            id: contentRow
            anchors {
                fill: parent
                leftMargin: 14
                rightMargin: 20
                topMargin: 9
                bottomMargin: 9
            }
            spacing: 12

            Item {
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30

                CookieFace {
                    anchors.fill: parent
                    visible: Appearance.cookieEverywhere
                    role: "badge"
                    selected: KeyboardIndicators.popupActive
                    color: Appearance.colors.colPrimaryContainer
                }

                MaterialSymbol {
                    anchors.centerIn: parent
                    text: KeyboardIndicators.popupMaterialIcon
                    iconSize: Appearance.font.pixelSize.hugeass
                    fill: 1
                    color: Appearance.cookieEverywhere
                        ? Appearance.colors.colOnPrimaryContainer
                        : KeyboardIndicators.popupActive
                            ? Appearance.colors.colPrimary : Appearance.colors.colOnLayer0
                }
            }

            StyledText {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: KeyboardIndicators.popupText
                font.pixelSize: Appearance.font.pixelSize.normal
                color: Appearance.angelEverywhere ? Appearance.angel.colText
                     : Appearance.inirEverywhere ? Appearance.inir.colText
                     : Appearance.colors.colOnLayer0
                elide: Text.ElideRight
                maximumLineCount: 1
            }
        }
    }
}
