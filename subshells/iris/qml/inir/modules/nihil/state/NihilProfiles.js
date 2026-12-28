.pragma library

// Everything a profile holds: the desktop's structure, never its look.
var keys = [
    "panel.position", "panel.style", "panel.visibility", "panel.overviewStyle",
    "dashboard.presentation", "dashboard.sidebar", "dashboard.alignment",
    "overview.hotCorner", "overview.hotCornerAction", "overview.superKey", "overview.superKeyDouble",
    "dash.position", "dash.iconSize", "dash.showApps", "dash.isolateWorkspace", "dash.click", "dash.scroll",
    "modules.dock", "modules.thumbnails", "dock.position", "dock.visibility", "dock.style",
    "search.showEntry", "switcher.popup", "switcher.horizontal", "switcher.vertical"
]

// Four whole desktop layouts to start from.
var list = [
    {
        id: "vertical",
        name: "Vertical",
        description: "Bar and dash on the left, the workspace list on the right",
        values: {
            "dash.position": "left", "panel.position": "left", "modules.thumbnails": true, "dock.visibility": "desktop",
            "panel.visibility": "always", "overview.hotCorner": "topLeft",
            "search.showEntry": true, "switcher.vertical": 0.95, "switcher.horizontal": 0.5
        }
    },
    {
        id: "horizontal",
        name: "Horizontal",
        description: "Bar along the top, dash along the bottom",
        values: {
            "dash.position": "bottom", "panel.position": "top", "modules.thumbnails": true, "dock.visibility": "desktop",
            "panel.visibility": "always", "overview.hotCorner": "bottomEdge",
            "search.showEntry": true, "switcher.vertical": 0.5, "switcher.horizontal": 0.5
        }
    },
    {
        id: "corner",
        name: "Hot corner",
        description: "The bar only in the overview: the top-left corner opens it",
        values: {
            "dash.position": "left", "panel.position": "left", "modules.thumbnails": false, "dock.visibility": "hover",
            "panel.visibility": "overview", "overview.hotCorner": "topLeft",
            "search.showEntry": false, "switcher.vertical": 0.95, "switcher.horizontal": 0.5
        }
    },
    {
        id: "dock",
        name: "Dock",
        description: "A dock always at the bottom, the bar on the left",
        values: {
            "dash.position": "bottom", "panel.position": "left", "modules.thumbnails": true, "modules.dock": true,
            "dock.position": "bottom", "dock.visibility": "always", "dock.style": "float",
            "panel.visibility": "always", "overview.hotCorner": "none",
            "search.showEntry": true, "switcher.vertical": 0.95, "switcher.horizontal": 0.5
        }
    }
]
