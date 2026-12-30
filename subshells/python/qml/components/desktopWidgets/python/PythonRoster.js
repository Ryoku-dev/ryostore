.pragma library

var faces = [
    { id: "visualizer", prefix: "pythonVisualizer", label: "Python Visualizer", icon: "graphic_eq",         gloss: "音波", sizes: ["bars", "continuous"] },
    { id: "snake",      prefix: "pythonSnake",      label: "Python Snake",      icon: "gesture",            gloss: "大蛇", sizes: ["default"] },
    { id: "time",       prefix: "pythonTime",       label: "Python Clock",      icon: "schedule",           gloss: "時計", sizes: ["digital", "analog", "minimal", "material", "materialAnalog", "lumen", "stretched"] },
    { id: "music",      prefix: "pythonMusic",      label: "Python Music",      icon: "music_note",         gloss: "音楽", sizes: ["full", "round", "lyrics", "simpleLyrics", "cover"] },
    { id: "notes",      prefix: "pythonNotes",      label: "Python Notes",      icon: "notes",              gloss: "付箋", sizes: ["default"] },
    { id: "text",       prefix: "pythonText",       label: "Python Text",       icon: "title",              gloss: "文字", sizes: ["default"] },
    { id: "timer",      prefix: "pythonTimer",      label: "Python Timer",      icon: "timer",              gloss: "計時", sizes: ["timer", "stopwatch", "pomodoro"] },
    { id: "weather",    prefix: "pythonWeather",    label: "Python Weather",    icon: "partly_cloudy_day",  gloss: "天気", sizes: ["compact", "full", "round", "material"] },
    { id: "image",      prefix: "pythonImage",      label: "Python Image",      icon: "image",              gloss: "画像", sizes: ["rect", "rounded", "round"] },
    { id: "user",       prefix: "pythonUser",       label: "Python User",       icon: "account_circle",     gloss: "人物", sizes: ["default", "material"] },
    { id: "cpu",        prefix: "pythonCpu",        label: "Python CPU",        icon: "developer_board",    gloss: "演算", sizes: ["default", "circle", "graph"] },
    { id: "ram",        prefix: "pythonRam",        label: "Python RAM",        icon: "memory",             gloss: "主存", sizes: ["default", "circle", "graph"] },
    { id: "temp",       prefix: "pythonTemp",       label: "Python Temperature",icon: "device_thermostat",  gloss: "温度", sizes: ["default", "circle", "graph"] },
    { id: "disk",       prefix: "pythonDisk",       label: "Python Disk",       icon: "hard_drive",         gloss: "磁盤", sizes: ["default", "circle"] },
    { id: "battery",    prefix: "pythonBattery",    label: "Python Battery",    icon: "battery_full",       gloss: "電池", sizes: ["default", "circle"] },
    { id: "github",     prefix: "pythonGithub",     label: "Python GitHub",     icon: "code",               gloss: "貢献", sizes: ["default", "compact"] },
    { id: "video",      prefix: "pythonVideo",      label: "Python Video",      icon: "movie",              gloss: "映像", sizes: ["rect", "rounded", "round"] },
    { id: "uptime",     prefix: "pythonUptime",     label: "Python Uptime",     icon: "avg_pace",           gloss: "稼働", sizes: ["default"] },
    { id: "wellbeing",  prefix: "pythonWellbeing",  label: "Python Wellbeing",  icon: "hourglass_top",      gloss: "時間", sizes: ["default", "compact", "circle", "week"] },
    { id: "calendar",   prefix: "pythonCalendar",   label: "Python Calendar",   icon: "calendar_month",     gloss: "暦", sizes: ["default", "month"] }
];

function byPrefix(prefix) {
    for (var i = 0; i < faces.length; i++)
        if (faces[i].prefix === prefix)
            return faces[i];
    return null;
}

function isPython(prefix) {
    return byPrefix(prefix) !== null;
}
