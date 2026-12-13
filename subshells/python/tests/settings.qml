import QtQuick
import Quickshell
import Quickshell.Io
import "../qml/guide" as Guide

FloatingWindow {
    id: test
    width: 1400
    height: 880
    visible: true
    color: "transparent"
    Guide.GuidePopup {
        id: guide
        anchors.fill: parent
        standalone: true
        visible: true
    }
    function walk(item, predicate) {
        if (!item) return [];
        let found = predicate(item) ? [item] : [];
        for (const child of item.children ?? []) found = found.concat(walk(child,predicate));
        return found;
    }
    function opacityOf(item) {
        let alpha=1;
        while(item) {
            if(item.visible===false)return 0;
            alpha*=item.opacity ?? 1;
            item=item.parent;
        }
        return alpha;
    }
    IpcHandler {
        target: "settings-test"
        function select(index: int): void { guide.currentTab = index; }
        function state(): string {
            const wrappers=test.walk(guide, o => o.singleLoader !== undefined && o.isCurrent);
            const wrapper=wrappers[0];
            const loader=wrapper?.hasSubtabs ? wrapper.subLoadersRepeater.itemAt(guide.currentSubTab) : wrapper?.singleLoader;
            return JSON.stringify({tab:guide.currentTab, ready:loader?.status === Loader.Ready && guide.introContent === 1 && (loader.item?.width ?? 0) > 0 && (loader.item?.height ?? 0) > 0,source:String(loader?.source),status:loader?.status,texts:loader?.item ? test.walk(loader.item,o => typeof o.text === "string" && test.opacityOf(o) > 0.9 && o.text.length>0).length : 0});
        }
    }
    Component.onCompleted: console.log("SETTINGS_READY")
}
