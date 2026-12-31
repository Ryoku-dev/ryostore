import "../../../kit"

Controller {
    id: root
    function stateDump() { return { shown: root.open, monitor: root.target?.name ?? "", query: root.face?.query ?? "", resultCount: root.face?.count ?? 0 } }
    Index { ctl: root }
}
