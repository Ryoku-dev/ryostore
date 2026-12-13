import inir.modules.common
import inir.modules.common.widgets
import inir.services
import QtQuick
import QtQuick.Layouts

/**
 * No results message following M3 typography and color patterns.
 */
Item {
    id: root
    signal clearSearchRequested()
    
    implicitWidth: contentColumn.implicitWidth
    implicitHeight: contentColumn.implicitHeight
    
    ColumnLayout {
        id: contentColumn
        anchors.centerIn: parent
        spacing: 10
        
        MaterialSymbol {
            Layout.alignment: Qt.AlignHCenter
            // Ryoku: no mascot here (the Kira mascot is iNiR's identity), so the symbol always shows.
            text: "search_off"
            iconSize: 40
            color: Appearance.colors.colSubtext
        }
        
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Voice.miss(Translation.tr("No matches found"), "")
            font.pixelSize: Appearance.font.pixelSize.large
            color: Appearance.colors.colOnSurface
        }
        
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Translation.tr("Try a different search term")
            font.pixelSize: Appearance.font.pixelSize.smaller
            color: Appearance.colors.colSubtext
        }
        
        // M3 action button (Section 4.3)
        RippleButton {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 6
            implicitWidth: clearContent.implicitWidth + 20
            implicitHeight: 32
            buttonRadius: Appearance.editorialEverywhere ? Appearance.rounding.small : Appearance.rounding.full
            colBackground: Appearance.colors.colSurfaceContainer
            colBackgroundHover: Appearance.colors.colSurfaceContainerHigh
            colRipple: Appearance.colors.colSurfaceContainerHighest
            onClicked: root.clearSearchRequested()
            
            contentItem: Item {
                implicitWidth: clearContent.implicitWidth
                implicitHeight: clearContent.implicitHeight
                RowLayout {
                    id: clearContent
                    width: Math.min(implicitWidth, parent.width)
                    anchors.centerIn: parent
                    spacing: 4
                
                    MaterialSymbol {
                        text: "backspace"
                        iconSize: Appearance.font.pixelSize.small
                        color: Appearance.colors.colOnSurface
                    }
                
                    StyledText {
                        text: Translation.tr("Clear search")
                        font.pixelSize: Appearance.font.pixelSize.smaller
                        color: Appearance.colors.colOnSurface
                    }
                }
            }
        }
    }
}
