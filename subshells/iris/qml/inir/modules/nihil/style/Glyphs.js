.pragma library

// NiHiL's own glyphs, drawn on a 24 grid out of lines, circles and dots. Segments are split by "|": "M..." a stroked
// path, "*M..." a filled one, "o x y r" a ring, "O x y r" a disc. A name with "_off" or "_disabled" is its glyph struck.
var set = {
    expand: "M3 12h18|M7 8l-4 4 4 4|M17 8l4 4-4 4",
    music_note: "M9.5 18V6l10-2v12|o 7 18 2.5|o 17 16 2.5",
    notifications: "M6 16.5V11a6 6 0 0 1 12 0v5.5l1.5 2h-15z|M10 21h4",
    battery_full: "M9.5 3.5h5|*M8 5.5h8a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1v-13a1 1 0 0 1 1-1z",
    battery_charging_full: "M9.5 3.5h5|M8 5.5h8a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1v-13a1 1 0 0 1 1-1z|*M12.8 8 9.6 13.2h2.2L11.2 18l3.2-5.2h-2.2z",
    battery_0_bar: "M9.5 3.5h5|M8 5.5h8a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1v-13a1 1 0 0 1 1-1z|*M9 17.65h6V18.5H9z",
    battery_1_bar: "M9.5 3.5h5|M8 5.5h8a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1v-13a1 1 0 0 1 1-1z|*M9 15.80h6V18.5H9z",
    battery_2_bar: "M9.5 3.5h5|M8 5.5h8a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1v-13a1 1 0 0 1 1-1z|*M9 13.95h6V18.5H9z",
    battery_3_bar: "M9.5 3.5h5|M8 5.5h8a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1v-13a1 1 0 0 1 1-1z|*M9 12.10h6V18.5H9z",
    battery_4_bar: "M9.5 3.5h5|M8 5.5h8a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1v-13a1 1 0 0 1 1-1z|*M9 10.25h6V18.5H9z",
    battery_5_bar: "M9.5 3.5h5|M8 5.5h8a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1v-13a1 1 0 0 1 1-1z|*M9 8.40h6V18.5H9z",
    battery_6_bar: "M9.5 3.5h5|M8 5.5h8a1 1 0 0 1 1 1v13a1 1 0 0 1-1 1H8a1 1 0 0 1-1-1v-13a1 1 0 0 1 1-1z|*M9 6.55h6V18.5H9z",
    search: "o 10.5 10.5 6.5|M15.5 15.5 20.5 20.5",
    close: "M6 6 18 18|M18 6 6 18",
    check: "M4.5 12.5 10 18 19.5 7",
    add: "M12 5v14|M5 12h14",
    remove: "M5 12h14",
    chevron_right: "M9.5 5.5 16 12l-6.5 6.5",
    chevron_left: "M14.5 5.5 8 12l6.5 6.5",
    expand_less: "M5.5 15 12 8.5l6.5 6.5",
    expand_more: "M5.5 9 12 15.5 18.5 9",
    arrow_back: "M20 12H4.5|M10.5 6l-6 6 6 6",
    arrow_forward: "M4 12h15.5|M13.5 6l6 6-6 6",
    more: "O 5 12 1.9|O 12 12 1.9|O 19 12 1.9",
    apps: "O 5 5 1.8|O 12 5 1.8|O 19 5 1.8|O 5 12 1.8|O 12 12 1.8|O 19 12 1.8|O 5 19 1.8|O 12 19 1.8|O 19 19 1.8",
    widgets: "M3.5 3.5h7v7h-7z|M13.5 3.5h7v7h-7z|M3.5 13.5h7v7h-7z|*M13.5 13.5h7v7h-7z",
    home: "M4 11.5 12 4.5l8 7|M6.5 10v9.5h11V10",
    gear: "M9 3.5h6l.6 2.4 2 .9 2.2-.9 2 3.5-1.7 1.8v2.1l1.7 1.8-2 3.5-2.2-.9-2 .9-.6 2.4H9l-.6-2.4-2-.9-2.2.9-2-3.5 1.7-1.8v-2.1L2.2 9.4l2-3.5 2.2.9 2-.9z|o 12 12 3",
    tune: "M3 7h8|M17 7h4|o 14 7 2.7|M3 17h4|M13 17h8|o 10 17 2.7",
    power: "M12 3v8|M7 6a8 8 0 1 0 10 0",
    restart: "M5 12a7 7 0 1 0 2.4-5.3L4.5 9.5|M4.5 4.5v5h5",
    logout: "M10 4.5H5v15h5|M14 8l4 4-4 4|M18 12H9.5",
    lock: "M5.5 11h13v10h-13z|M8.5 11V7a3.5 3.5 0 0 1 7 0v4|M12 15v2",
    moon: "*M20 14.5A8.5 8.5 0 0 1 9.5 4a8.5 8.5 0 1 0 10.5 10.5z",
    sun: "O 12 12 4|M12 2.5v2|M12 19.5v2|M2.5 12h2|M19.5 12h2|M5.3 5.3l1.4 1.4|M17.3 17.3l1.4 1.4|M5.3 18.7l1.4-1.4|M17.3 6.7l1.4-1.4",
    wifi: "M3 8.5Q12 1.5 21 8.5|M6 12.5Q12 7.5 18 12.5|M9 16Q12 13.5 15 16|O 12 20 1.5",
    shield: "M12 3l7.5 2.8v5.4c0 4.6-3 8-7.5 9.8-4.5-1.8-7.5-5.2-7.5-9.8V5.8z",
    shield_check: "M12 3l7.5 2.8v5.4c0 4.6-3 8-7.5 9.8-4.5-1.8-7.5-5.2-7.5-9.8V5.8z|M8.7 11.8l2.4 2.4 4.3-4.4",
    vpn_key: "o 7.5 12 4|M11.5 12H21|M20 12v4|M16.5 12v3",
    hub: "O 12 12 2.3|o 12 4.5 1.9|o 5 17 1.9|o 19 17 1.9|M12 6.4V9.7|M6.6 16 10 13.4|M17.4 16 14 13.4",
    lan: "M9 3h6v5H9z|M12 8v5|M5 13h14|M5 13v3|M19 13v3|M2 16h6v5H2z|M16 16h6v5h-6z",
    bluetooth: "M6.5 6.5l11 11-5.5 4V2.5l5.5 4-11 11",
    bluetooth_connected: "M8 6l9 10-5 4V4l5 4-9 10|O 3.5 12 1.25|O 20.5 12 1.25",
    flight: "M12 3v7l8 5v2l-8-2.5V19l2.5 2h-5L12 19v-4.5L4 17v-2l8-5z",
    volume_up: "*M3 9h4l5-4v14l-5-4H3z|M15 8.5q4 3.5 0 7|M18 5.5q7 6.5 0 13",
    volume_down: "*M3 9h4l5-4v14l-5-4H3z|M16 8.5q4 3.5 0 7",
    volume_mute: "*M3 9h4l5-4v14l-5-4H3z|M16 9.5l5 5|M21 9.5l-5 5",
    mic: "M9 5.5a3 3 0 0 1 6 0v6a3 3 0 0 1-6 0z|M5.5 11.5a6.5 6.5 0 0 0 13 0|M12 18v3",
    bell: "M6 17v-6a6 6 0 0 1 12 0v6l1.5 1.5h-15z|M10 21h4",
    music: "M9 17.5v-12l10-2v12|o 6.5 17.5 2.5|o 16.5 15.5 2.5",
    play: "*M7 4.5 19.5 12 7 19.5z",
    pause: "*M7 5h3.5v14H7z|*M13.5 5H17v14h-3.5z",
    next: "*M5.5 5 15 12l-9.5 7z|M18.5 5v14",
    previous: "*M18.5 5 9 12l9.5 7z|M5.5 5v14",
    shuffle: "M3.5 7h3c5 0 5 10 10 10h4|M3.5 17h3c1.7 0 2.9-1 4-2.5|M13.5 9.5C14.6 8 15.5 7 17 7h3.5|M18 4.5 20.5 7 18 9.5|M18 14.5l2.5 2.5-2.5 2.5",
    image: "M4 5h16v14H4z|O 8.5 9.5 1.6|M4 16l5-4.5 3.5 3 3-2.5 4.5 3.5",
    image_add: "M13 5H4v14h16v-8|O 8.5 9.5 1.6|M4 16l5-4.5 3.5 3 3-2.5 4.5 3.5|M19 2.5v6|M16 5.5h6",
    palette: "o 12 12 8.5|O 8 10 1.3|O 12 7.5 1.3|O 16 10 1.3|O 14.5 15 1.7",
    developer_board: "M4 4h16v16H4z|M7 7h7v7H7z|M17 7v7|M7 17h10",
    thermostat: "M10 5a2 2 0 0 1 4 0v9a4 4 0 1 1-4 0z|M12 8v9|O 12 17 1.8",
    memory: "M6.5 6.5h11v11h-11z|M9.5 3v3.5|M14.5 3v3.5|M9.5 17.5V21|M14.5 17.5V21|M3 9.5h3.5|M3 14.5h3.5|M17.5 9.5H21|M17.5 14.5H21",
    storage: "M4 5h16v6H4z|M4 13h16v6H4z|O 8 8 1.1|O 8 16 1.1",
    mouse: "M6 9a6 6 0 0 1 12 0v6a6 6 0 0 1-12 0z|M12 3v6",
    keyboard: "M2.5 6h19v12h-19z|M6 10h1|M11.5 10h1|M17 10h1|M7 14.5h10",
    globe: "o 12 12 8.5|M3.5 12h17|M12 3.5c3.2 3 3.2 14 0 17|M12 3.5c-3.2 3-3.2 14 0 17",
    region: "M4 9V4h5|M15 4h5v5|M20 15v5h-5|M9 20H4v-5|O 12 12 1.8",
    toggle: "M2.5 12a6 6 0 0 1 6-6h7a6 6 0 0 1 0 12h-7a6 6 0 0 1-6-6z|O 15.5 12 3",
    page: "M6 3.5h8.5l4 4v13H6z|M14 4v4h4|M9 12.5h6|M9 16.5h6",
    download: "M12 4v11|M7.5 11l4.5 4.5 4.5-4.5|M5 20h14",
    trash: "M5 7h14|M9.5 7V4.5h5V7|M7 7l1 13h8l1-13",
    undo: "M8.5 5 4 9.5 8.5 14|M4 9.5h10a5.5 5.5 0 0 1 0 11H9",
    favorite: "*M12 19.5 5 13a4.2 4.2 0 0 1 7-4.6 4.2 4.2 0 0 1 7 4.6z",
    redo: "M15.5 5 20 9.5 15.5 14|M20 9.5H10a5.5 5.5 0 0 0 0 11h5",
    grid: "M3.5 3.5h7v7h-7z|M13.5 3.5h7v7h-7z|M3.5 13.5h7v7h-7z|M13.5 13.5h7v7h-7z",
    lock_open: "M6 11h12v9H6z|M8.5 11V8a3.5 3.5 0 0 1 6.8-1.2|O 12 15.5 1.4",
    heart: "M12 19.5 5 13a4.2 4.2 0 0 1 7-4.6 4.2 4.2 0 0 1 7 4.6z",
    pin: "M9 3.5h6l-.8 6 3.3 3.5v2h-11v-2l3.3-3.5z|M12 15v6",
    desktop: "M3.5 5h17v11h-17z|M12 16v4|M8 20h8",
    bar: "M3 4.5h18v15H3z|M3 15h18|M8 17.25h8",
    ring: "O 12 4.5 1.5|O 17.3 6.7 1.5|O 19.5 12 1.5|O 17.3 17.3 1.5|O 12 19.5 1.5|O 6.7 17.3 1.5|O 4.5 12 1.5|O 6.7 6.7 1.5|O 12 12 2.6",
    bolt: "*M13.5 2.5 5.5 13.5h5l-1 8 9-12H13z",
    leaf: "M6 18c-1-8 4-13 14-13 0 10-5 15-13 14|M4 21c2-5 5-8 10-10",
    password: "O 6 11 1.9|O 12 11 1.9|O 18 11 1.9|M4 18h16",
    eye: "M2.5 12s3.5-6.5 9.5-6.5 9.5 6.5 9.5 6.5-3.5 6.5-9.5 6.5-9.5-6.5-9.5-6.5z|O 12 12 2.6",
    contrast: "o 12 12 8.5|*M12 3.5a8.5 8.5 0 0 1 0 17z",
    video: "M3.5 7h12v10h-12z|M15.5 11l5-3v8l-5-3z",
    timer: "o 12 13.5 7.5|M12 9v4.5l2.5 2|M9.5 2.5h5",
    calculator: "M5.5 3h13a1 1 0 0 1 1 1v16a1 1 0 0 1-1 1h-13a1 1 0 0 1-1-1V4a1 1 0 0 1 1-1z|M8 7.5h8|O 8.5 12 1.2|O 12 12 1.2|O 15.5 12 1.2|O 8.5 16.5 1.2|O 12 16.5 1.2|O 15.5 16.5 1.2",
    calendar: "M3.5 6h17v15h-17z|M3.5 10.5h17|M8 3v5|M16 3v5|O 8.5 15.5 1.2|O 15.5 15.5 1.2",
    clipboard: "M7 5H5v15.5h14V5h-2|M8.5 3.5h7v4h-7z",
    person: "o 12 8 4|M4.5 20.5a7.5 7.5 0 0 1 15 0",
    speaker: "M7 3.5h10v17H7z|o 12 15 3|O 12 7.5 1.1",
    headphones: "M4 14v-2a8 8 0 0 1 16 0v2|M4 14h3v6H4z|M17 14h3v6h-3z",
    edit: "M4 20h4L19.5 8.5l-4-4L4 16z",
    info: "o 12 12 8.5|M12 11v5.5|O 12 7.8 1.2",
    warning: "M12 3.5 21.5 20h-19z|M12 10v4.5|O 12 17.3 1.1",
    folder: "M3.5 6h6l2 2.5h9v11h-17z",
    copy: "M8.5 8.5h11v12h-11z|M15.5 8.5v-5h-11v12h4",
    open: "M10 5H5v14h14v-5|M14 4h6v6|M20 4l-9 9",
    layers: "M12 4.5 20 9l-8 4.5L4 9z|M4 13l8 4.5 8-4.5",
    maximize: "M5.5 5.5h13v13h-13z",
    restore: "M8.5 8.5h10v10h-10z|M5.5 15.5v-10h10",
    star: "M12 4l2.5 5.2 5.7.8-4.1 4 1 5.7L12 17l-5.1 2.7 1-5.7-4.1-4 5.7-.8z",
    battery: "M3.5 8h15v8h-15z|M21 10.5v3",
    windows: "M3.5 5h7.5v14H3.5z|M14 5h6.5v6H14z|M14 14h6.5v5H14z",
    dot: "O 12 12 3.5",
    clock: "o 12 12 8.5|M12 6.5v5.5l3.5 2",
    cloud: "M7 18a4 4 0 0 1-.5-8 5.5 5.5 0 0 1 10.5-1 4.5 4.5 0 0 1 0 9z",
    rain: "M7 15a4 4 0 0 1-.5-8 5.5 5.5 0 0 1 10.5-1 4.5 4.5 0 0 1 0 9z|M8 18l-1 2|M12 18l-1 2|M16 18l-1 2",
    snow: "M12 3v18|M4.2 7.5l15.6 9|M4.2 16.5l15.6-9|M9 5l3 3 3-3|M9 19l3-3 3 3",
    partly_cloudy: "M5 10a4 4 0 1 1 7.5-2|M5 3v1|M2 6l1 1|M9 2v1|M7 20a4 4 0 0 1-.5-8 5.5 5.5 0 0 1 10.5-1 4.5 4.5 0 0 1 0 9z",
    partly_cloudy_night: "M10.5 3.5a5.5 5.5 0 1 0-6 7.5a5.5 5.5 0 0 1 6-7.5z|M7 20a4 4 0 0 1-.5-8 5.5 5.5 0 0 1 10.5-1 4.5 4.5 0 0 1 0 9z",
    fog: "M7 13a3.5 3.5 0 0 1-.5-7 5.5 5.5 0 0 1 10.5-1 4 4 0 0 1 0 8|M4 16h16|M6 19h12|M9 22h6",
    storm: "M7 14a4 4 0 0 1-.5-8 5.5 5.5 0 0 1 10.5-1 4.5 4.5 0 0 1 0 9h-2|M12.5 12l-4 6h4l-2 4.5 6-6.5h-4z",
    sleet: "M7 14a4 4 0 0 1-.5-8 5.5 5.5 0 0 1 10.5-1 4.5 4.5 0 0 1 0 9z|M8 17l-1 2|M16 17l-1 2|M12 17v5|M9.8 18.2l4.4 2.6|M9.8 20.8l4.4-2.6",
    hail: "M7 14a4 4 0 0 1-.5-8 5.5 5.5 0 0 1 10.5-1 4.5 4.5 0 0 1 0 9z|O 7.5 18 1.1|O 12 21 1.1|O 16.5 18 1.1",
    album: "o 12 12 8.5|o 12 12 2.5|M12 6a6 6 0 0 1 6 6",
    checklist: "M4 6.5l1.5 1.5 3-3|M11 7h9|M4 12l1.5 1.5 3-3|M11 12.5h9|M4 18l1.5 1.5 3-3|M11 18.5h9",
    news: "M4 4h13v16H6a2 2 0 0 1-2-2z|M17 8h3v10a2 2 0 0 1-2 2h-1|M7 7h7v4H7z|M7 14h7|M7 17h7",
    note: "M5 4h14v10l-6 6H5z|M13 20v-6h6|M8 8h8|M8 11h5",
    hourglass: "M6 4h12|M6 20h12|M7 4v3l5 5-5 5v3|M17 4v3l-5 5 5 5v3",
    category: "o 7 7 3|M13 4h7v6h-7z|M7 14l4 6H3z|o 17 17 3",
    transform: "M6 3v15h15|M3 6h15v15|M10 14l4-4|M11 10h3v3",
    translate: "M3 5h10|M8 3v2|M5 5c0 5 3 8 8 10|M11 5c0 5-3 8-8 10|M13 20l4-10 4 10|M15 16h4",
    type: "M4 5h16|M12 5v15|M8 20h8|M4 5v3|M20 5v3",
    lyrics: "M4 5h16v12H9l-5 4z|M8 9h8|M8 13h5",
    pets: "O 6 8 2|O 10 5 2|O 14 5 2|O 18 8 2|*M6 17c0-3 4-7 6-7s6 4 6 7c0 4-4 2-6 2s-6 2-6-2z",
    pulse: "M3 12h4l2-5 3 10 3-7 2 2h4",
    select: "M4 9V4h5|M15 4h5v5|M20 15v5h-5|M9 20H4v-5",
    photo_library: "M7 4h13v13H7z|M4 7v13h13|O 10 8 1.3|M7 14l4-3 3 3 2-2 4 3",
    arrow_upward: "M12 20V4|M6 10l6-6 6 6",
    arrow_downward: "M12 4v16|M6 14l6 6 6-6",
    text_cursor: "M8 4h8|M12 4v16|M8 20h8",
    gamepad: "M7 7.5h10a4.5 4.5 0 0 1 4.5 4.5v1a3.5 3.5 0 0 1-6.2 2.2l-.8-1h-5l-.8 1A3.5 3.5 0 0 1 2.5 13v-1A4.5 4.5 0 0 1 7 7.5z|M7.5 10.5v3|M6 12h3|O 15.5 11 0.9|O 17.5 13 0.9",
    layout: "M3.5 4.5h17v15h-17z|M3.5 9h17|M9.5 9v10.5",
    overview: "M7 4.5h10v15H7z|M3.5 7.5v9|M20.5 7.5v9",
    extension: "M4 8h4.5a2.25 2.25 0 1 1 3 0H16v4.5a2.25 2.25 0 1 1 0 3V20H4z"
}

// The shell's service glyph names, said in NiHiL's words.
var alias = {
    schedule: "clock", access_time: "clock", timelapse: "clock", routine: "clock", avg_pace: "pulse",
    text_fields: "type", monitor_heart: "pulse", sticky_note_2: "note", newspaper: "news", hourglass_bottom: "hourglass",
    event_available: "calendar", event_note: "calendar", calendar_today: "calendar", alarm: "timer", cloud_queue: "cloud",
    cloudy: "cloud", rainy: "rain", weather_snowy: "snow", partly_cloudy_day: "partly_cloudy",
    clear_day: "sun", foggy: "fog", thunderstorm: "storm", cloudy_snowing: "sleet", weather_hail: "hail",
    photo_library: "photo_library", collections: "photo_library", select_all: "select", crop_free: "select",
    volume_off: "volume_mute", volume_mute: "volume_mute", headphones: "headphones", mic_none: "mic",
    settings: "gear", settings_applications: "gear", page_info: "tune",
    power_settings_new: "power", restart_alt: "restart", refresh: "restart", autorenew: "restart", sync: "restart",
    sports_esports: "gamepad", videogame_asset: "gamepad",
    bedtime: "moon", dark_mode: "moon", nightlight: "moon", nightlight_round: "moon", mode_night: "moon",
    light_mode: "sun", brightness_empty: "sun", brightness_high: "sun", brightness_medium: "sun", brightness_low: "sun",
    keyboard_arrow_up: "expand_less", keyboard_arrow_down: "expand_more", keyboard_arrow_right: "chevron_right",
    keyboard_arrow_left: "chevron_left", more_horiz: "more", more_vert: "more", menu: "apps", grid_view: "apps",
    dashboard_customize: "widgets", dashboard: "widgets", notifications: "bell", notifications_active: "bell",
    notifications_paused: "bell_off", do_not_disturb_on: "bell_off", music_note: "music", play_arrow: "play",
    skip_next: "next", skip_previous: "previous", wallpaper: "image", photo: "image", add_photo_alternate: "image_add",
    hide_image: "image_off", language: "globe", travel_explore: "globe", public: "globe", screenshot_region: "region",
    screenshot: "region", toggle_on: "toggle", description: "page", menu_book: "page", article: "page",
    delete_sweep: "trash", delete: "trash", push_pin: "pin", keep: "pin", desktop_windows: "desktop", monitor: "desktop",
    dock_to_bottom: "bar", toolbar: "bar", blur_circular: "ring", energy_savings_leaf: "leaf", eco: "leaf",
    battery_saver: "leaf", speed: "bolt", coffee: "eye", local_cafe: "eye", visibility: "eye", videocam: "video", movie: "video",
    calendar_month: "calendar", event: "calendar", today: "calendar", content_paste: "clipboard",
    account_circle: "person", edit_note: "edit", error: "warning", content_copy: "copy", open_in_new: "open",
    settings_ethernet: "lan", cable: "lan", volume_mute: "volume_mute", volume_off: "volume_mute",
    speaker_group: "speaker", graphic_eq: "music", airplanemode_active: "flight", airplanemode_inactive: "flight_off",
    bluetooth_searching: "bluetooth", search_off: "search_off"
}

function resolve(name) {
    var key = String(name)
    if (key.indexOf("signal_wifi_off") === 0 || key === "signal_wifi_0_bar" || key === "wifi_off") return { glyph: "wifi", struck: true }
    if (key.indexOf("wifi") === 0 || key.indexOf("signal_wifi") === 0 || key.indexOf("network_wifi") === 0) return { glyph: "wifi", struck: false }
    if (key.indexOf("battery") === 0 && key !== "battery_saver" && !set[key]) return { glyph: "battery", struck: false }
    key = alias[key] || key
    if (set[key]) return { glyph: key, struck: false }
    var struck = key.replace(/_(off|disabled)$/, "")
    if (struck !== key) {
        struck = alias[struck] || struck
        if (set[struck]) return { glyph: struck, struck: true }
    }
    return { glyph: "dot", struck: false, missing: true }
}

function paths(name) {
    var found = resolve(name)
    var parts = set[found.glyph].split("|")
    if (found.struck) parts.push("M4 4l16 16")
    var outline = [], filled = []
    for (var i = 0; i < parts.length; ++i) {
        var part = parts[i], head = part.charAt(0)
        if (head === "o" || head === "O") {
            var c = part.slice(2).split(" ").map(Number)
            var a = c[0] - c[2], b = c[0] + c[2], y = c[1], r = c[2]
            var ring = "M" + a + " " + y + "A" + r + " " + r + " 0 1 0 " + b + " " + y
                + "A" + r + " " + r + " 0 1 0 " + a + " " + y + "Z"
            if (head === "O") filled.push(ring)
            else outline.push(ring)
        } else if (head === "*") filled.push(part.slice(1))
        else outline.push(part)
    }
    return { outline: outline.join(" "), filled: filled.join(" ") }
}
