import QtQuick
import QtQuick.Shapes

Item {
    id: root
    required property var colors
    Shape {
        anchors.fill: parent
        ShapePath {
            strokeColor: root.colors.rule
            strokeWidth: 2.5
            fillColor: root.colors.paper
            PathSvg {
                path: {
                    const w=root.width, h=root.height, m=w/2
                    return "M 10 40 Q 25 38 30 22 L "+(m-82)+" 22 Q "+(m-42)+" 22 "+(m-30)+" 10 Q "+m+" -5 "+(m+30)+" 10 Q "+(m+42)+" 22 "+(m+82)+" 22 L "+(w-30)+" 22 Q "+(w-25)+" 38 "+(w-10)+" 40 L "+(w-10)+" "+(h-32)+" Q "+(w-26)+" "+(h-30)+" "+(w-30)+" "+(h-16)+" L "+(m+60)+" "+(h-16)+" Q "+m+" "+(h+5)+" "+(m-60)+" "+(h-16)+" L 30 "+(h-16)+" Q 26 "+(h-30)+" 10 "+(h-32)+" Z"
                }
            }
        }
    }
    Shape {
        anchors.fill: parent
        anchors.margins: 5
        ShapePath {
            strokeColor: root.colors.rule
            strokeWidth: 1.15
            fillColor: "transparent"
            PathSvg {
                path: {
                    const w=root.width-10,h=root.height-10,m=w/2
                    return "M 10 40 Q 25 38 30 22 L "+(m-78)+" 22 Q "+(m-34)+" 22 "+(m-25)+" 10 Q "+m+" -2 "+(m+25)+" 10 Q "+(m+34)+" 22 "+(m+78)+" 22 L "+(w-30)+" 22 Q "+(w-25)+" 38 "+(w-10)+" 40 L "+(w-10)+" "+(h-32)+" Q "+(w-26)+" "+(h-30)+" "+(w-30)+" "+(h-16)+" L "+(m+56)+" "+(h-16)+" Q "+m+" "+(h+4)+" "+(m-56)+" "+(h-16)+" L 30 "+(h-16)+" Q 26 "+(h-30)+" 10 "+(h-32)+" Z"
                }
            }
        }
    }
    Image {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 7
        width: 182; height: 36
        source: "art/settings-crest.svg"
        fillMode: Image.PreserveAspectFit
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
        text: "☾  ●  ☽"
        font.pixelSize: 14
        color: root.colors.rule
    }
}
