import QtQuick

// Closes after its timeout, then stays until every item that locked it (its card) lets go.
QtObject {
    id: root

    enum Type {
        Info,
        Success,
        Warning,
        Error
    }

    property string title
    property string message
    property string icon
    property int type: Toast.Info
    property int timeout: 5000
    property bool closed: false
    property var locks: []

    readonly property Timer timer: Timer {
        interval: root.timeout
        running: true
        onTriggered: root.close()
    }

    signal finishedClose

    function close(): void {
        closed = true;
        // a card destroyed while its toast was open leaves a null behind
        locks = locks.filter(s => s);
        if (locks.length === 0)
            finishedClose();
    }

    function lock(sender: QtObject): void {
        if (!locks.includes(sender))
            locks = locks.concat([sender]);
    }

    function unlock(sender: QtObject): void {
        if (!locks.includes(sender))
            return;
        locks = locks.filter(s => s !== sender);
        if (closed)
            close();
    }

    Component.onCompleted: {
        if (timeout <= 0)
            timeout = [5000, 5000, 7000, 10000][type];
        if (!icon)
            icon = ["info", "check_circle_unread", "warning", "error"][type];
    }
}
