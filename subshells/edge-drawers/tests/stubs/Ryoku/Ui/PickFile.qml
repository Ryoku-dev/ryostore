import QtQuick
Item { property string title; property string home; property url startFolder; property int opened; signal picked(string path); signal canceled(); function open() { opened++; } }
