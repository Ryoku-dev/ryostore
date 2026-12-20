.pragma library

var labels = { settings: "QS Bar Settings", hub: "Ryoku Hub", search: "Search" }

function selected(config) {
    const action = config && config.logoAction
    return action === "settings" || action === "hub" ? action : "search"
}

function open(action, bar, bus, shell) {
    if (action === "settings")
        bar.openBarSettings("")
    else if (action === "hub")
        bus.run("hub open")
    else
        shell.requestSurfaceActive("launcher", undefined)
}
