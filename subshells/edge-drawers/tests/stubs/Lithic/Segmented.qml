import QtQuick
Item { property var model: []; property int currentIndex: 0; signal activated(int index); implicitHeight: 30; property string accessibleName }
