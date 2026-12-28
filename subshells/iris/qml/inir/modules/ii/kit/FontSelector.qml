import QtQuick
import QtQuick.Controls as QQC
import QtQuick.Controls
import QtQuick.Layouts
import inir.services
import inir.modules.common
import inir.modules.common.widgets

Item {
    id: root
    property string selectedFont: ""
    property string label: ""
    property string icon: "font_download"
    // The option it sets: while that differs from its factory value, a mark beside the label puts it back.
    property var setting: ""
    // Ryoku: gone where its option is Ryoku's or does nothing here.
    readonly property RyokuGate ryoku: RyokuGate { setting: root.setting; row: root }
    readonly property SettingDefault factoryState: SettingDefault {
        setting: root.setting
        describe: value => typeof value === "string" ? value : ""
    }
    signal fontChosen(string fontFamily)
    
    implicitHeight: column.implicitHeight
    implicitWidth: column.implicitWidth
    Layout.fillWidth: true

    ColumnLayout {
        id: column
        anchors.fill: parent
        spacing: 4

        RowLayout {
            spacing: 4
            MaterialSymbol {
                text: root.icon
                iconSize: Appearance.font.pixelSize.small
                color: Appearance.colors.colSubtext
            }
            StyledText {
                Layout.fillWidth: true
                text: root.label
                font.pixelSize: Appearance.font.pixelSize.small
            }
            SettingResetMark { states: [root.factoryState] }
        }

        RippleButton {
            id: fontButton
            Layout.fillWidth: true
            implicitHeight: 40
            
            colBackground: Appearance.colors.colLayer1
            colBackgroundHover: Appearance.colors.colLayer1Hover
            colRipple: Appearance.colors.colLayer1Active

            contentItem: RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 8
                spacing: 8

                StyledText {
                    Layout.fillWidth: true
                    text: root.selectedFont || "Select font..."
                    font.family: root.selectedFont || Appearance.font.family.main
                    font.pixelSize: Appearance.font.pixelSize.small
                    elide: Text.ElideRight
                }

                MaterialSymbol {
                    text: popup.visible ? "expand_less" : "expand_more"
                    iconSize: Appearance.font.pixelSize.normal
                    color: Appearance.colors.colSubtext
                }
            }

            onClicked: {
                if (popup.visible) popup.close()
                else popup.open()
            }
        }
    }

    Popup {
        id: popup
        y: fontButton.y + fontButton.height + 4
        width: fontButton.width
        height: Math.min(300, fontList.contentHeight + searchField.height + 24)
        padding: 8
        
        background: Rectangle {
            color: Appearance.inirEverywhere ? Appearance.inir.colLayer2
                 : Appearance.colors.colLayer2Base
            radius: Appearance.inirEverywhere ? Appearance.inir.roundingNormal : Appearance.rounding.normal
            border.width: 1
            border.color: Appearance.inirEverywhere ? Appearance.inir.colBorder
                        : Appearance.colors.colLayer0Border
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 8

            TextField {
                cursorDelegate: TextCursor {}
                id: searchField
                QQC.ContextMenu.menu: null
                QQC.ContextMenu.onRequested: position => TextEditMenu.open(searchField, position)
                Layout.fillWidth: true
                placeholderText: Translation.tr("Search fonts...")
                renderType: Text.NativeRendering
                font.pixelSize: Appearance.font.pixelSize.small
                background: Rectangle {
                    color: Appearance.colors.colLayer1
                    radius: Appearance.rounding.small
                }
                color: Appearance.colors.colOnSurface
                placeholderTextColor: Appearance.colors.colSubtext
            }

            ListView {
                id: fontList
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: {
                    let fonts = FontSyncService.pickableFamilies()
                    let search = searchField.text.toLowerCase()
                    if (search) {
                        return fonts.filter(f => f.toLowerCase().includes(search))
                    }
                    return fonts
                }

                delegate: RippleButton {
                    required property string modelData
                    required property int index
                    width: fontList.width
                    implicitHeight: 36
                    
                    colBackground: modelData === root.selectedFont 
                        ? Appearance.colors.colPrimaryContainer 
                        : "transparent"
                    colBackgroundHover: Appearance.colors.colLayer1Hover
                    colRipple: Appearance.colors.colLayer1Active

                    contentItem: StyledText {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        verticalAlignment: Text.AlignVCenter
                        text: modelData
                        font.family: modelData
                        font.pixelSize: Appearance.font.pixelSize.small
                        elide: Text.ElideRight
                        color: modelData === root.selectedFont
                            ? Appearance.colors.colOnPrimaryContainer
                            : Appearance.colors.colOnSurface
                    }

                    onClicked: {
                        root.selectedFont = modelData
                        root.fontChosen(modelData)
                        popup.close()
                    }
                }
            }
        }
    }
}
