.pragma library

// Every row of the settings, page by page, with its tags and a few more
// words people search by (plain letters). `extra` is a section with a part of its own,
// such as the frame workshop: the section's name finds that part.
// tools/lint.sh checks that nothing in SettingsCard.qml is missing here.
var tags = ["visual", "color", "motion", "sky", "sound", "info", "spaces", "profile", "game", "text", "perf", "system"];
var icons = { visual: "appearance", color: "droplet", motion: "star", sky: "cloudSun", sound: "wave", info: "gauge", spaces: "layout", profile: "user", game: "gamepad", text: "language", perf: "bolt", system: "terminal" };
var pages = [
    { page: "appearance", sections: [
        { key: "secEdition", tags: "visual color", words: "ryoku tema theme skin", extra: true, rows: [
        ] },
        { key: "secThemes", tags: "visual color", words: "tema teme theme preset look aspect salveaza", extra: true, rows: [
            ["themeKeep", "visual color", "pastreaza culorile keep colours wallpaper tema"],
            ["themeSave", "visual color", "salveaza save tema theme nume"],
            ["themeFetch", "visual color", "importa import tema theme fisier file share"],
        ] },
        { key: "secColor", tags: "color", words: "", extra: false, rows: [
            ["lookDay", "color visual", "al meu custom personalizat inchis deschis light dark mine"],
            ["lookBright", "color visual", "luminozitate alb negru white black brightness"],
            ["lookWarm", "color visual", "cald rece warm cold temperature"],
            ["lookContrast", "color visual", "contrast text citibil readable"],
            ["lightMode", "color visual", "luminos intunecat light dark mode day night zi noapte alb"],
            ["accent", "color", "culoare color tema theme"],
            ["myMain", "color", "culoarea ta custom gheata ice soare ryoku own"],
            ["myMetal", "color", "auriu gold os bone custom"],
            ["myPlate", "color visual", "panouri panels fundal custom"],
            ["myReset", "color", "reset inapoi"],
            ["wallPick", "color visual", "pipeta eyedropper dropper picker culoare wallpaper"],
            ["paletteFollow", "color visual", "automat automatic link wallpaper"],
            ["accentCustom", "color", "hex"],
            ["wallpaper", "color visual", "fundal background"],
        ] },
        { key: "secSurface", tags: "visual", words: "", extra: false, rows: [
            ["transparency", "visual", "sticla glass opac"],
            ["solidPanels", "visual text", "opac plin solid citire"],
            ["blur", "visual perf", "sticla glass"],
            ["blur", "visual perf", "sticla glass"],
            ["frost", "visual", "gheata ice sticla"],
            ["hyprBlur", "visual perf", ""],
            ["lightSweep", "visual motion", "raza luciu"],
        ] },
        { key: "secType", tags: "text", words: "", extra: false, rows: [
            ["uiScale", "text visual", "marime zoom 4k mare mic scale size hidpi"],
            ["highContrast", "text visual", "accesibilitate vedere accessibility"],
            ["font", "text", "scris litere"],
        ] },
        { key: "secBackdrop", tags: "visual", words: "", extra: false, rows: [
            ["wallMotion", "visual motion perf", ""],
            ["wallMotionPath", "visual", ""],
            ["panelArt", "visual", ""],
            ["panelArtOpacity", "visual", ""],
        ] },
    ] },
    { page: "bar", sections: [
        { key: "secForm", tags: "sky visual", words: "stil style linie banda cioburi gravura line band shards engraved", extra: true, rows: [
            ["sky", "sky visual", ""],
            ["skyShow", "sky visual motion", ""],
            ["skySeason", "sky visual", "zapada flori frunze snow leaves"],
            ["skyBranch", "sky visual color", "creanga crengi copac tree berries"],
            ["yearShow", "sky visual motion", ""],
            ["skySize", "sky visual", "mai mare bigger creanga munte"],
            ["skyScene", "sky visual", "munte mountain poarta gate"],
            ["skyFill", "sky visual", ""],
            ["barJoin", "sky visual", "leaga uneste imbina peisaj gheata merge connect"],
            ["skyWeather", "sky visual motion", "ploaie nori ninsoare vant rain clouds snow wind"],
            ["skyMoon", "sky visual", "luna faza plina secera moon phase"],
            ["skyMist", "sky visual motion", "ceata abur dimineata fog morning"],
            ["skyDays", "sky visual motion", "artificii craciun anul nou halloween sarbatori fireworks christmas holidays"],
            ["skyBirthday", "sky", "ziua mea nastere aniversare birthday"],
            ["skyDayTry", "sky visual motion", "artificii craciun halloween fireworks"],
            ["skyTry", "sky visual motion", "ploaie ninsoare furtuna"],
        ] },
        { key: "secMiddle", tags: "visual sound", words: "mijloc unda unde bare de sunet egalizator visualizer vizualizator", extra: false, rows: [
            ["middle", "visual sound motion sky", "stele stars gheata ice wuthering waves munte peisaj reactie muzica reaction"],
            ["starMode", "visual sound motion", "stele constelatie"],
            ["waveLook", "visual sound motion color", "wuthering waves tacet rezonanta"],
            ["waveColor", "color sound visual", "culoare"],
            ["waveSize", "visual sound", "mai mare mai mic inalt"],
            ["iceCold", "visual sky", "gheata turturi temperatura frig"],
            ["barScene", "visual sound sky", "munte fuji peisaj"],
            ["barTitle", "info text", "nume fereastra text program app"],
        ] },
        { key: "secFigures", tags: "info", words: "tava tray cifre", extra: false, rows: [
            ["statSize", "info visual", "citiri cpu ram gpu mai mic smaller"],
            ["statusSize", "info visual", "icoane icons mai mic"],
            ["statDials", "info visual", ""],
            ["inBar", "info", "ai cpu ram gpu temperatura disc retea"],
            ["barDrives", "info system", "ssd hdd nvme"],
            ["tempSensor", "info system", "grade cpu"],
            ["trayButton", "system", ""],
            ["trayPassive", "system", ""],
        ] },
        { key: "secClock", tags: "info", words: "", extra: false, rows: [
            ["clockFormat", "info text", "24 12 ora"],
            ["seconds", "info", ""],
            ["barSky", "info visual sky", ""],
            ["barIce", "visual", "gheata turturi zapada ice icicles off"],
            ["barIceParts", "visual", "gheata turturi cristale icicles crystals sheet"],
            ["barEnds", "visual motion", "gheata margini capete ice frost edges"],
            ["clockFlourish", "info visual motion", ""],
        ] },
        { key: "secStar", tags: "visual motion", words: "steaua star logo buton", extra: true, rows: [
            ["lively", "visual motion", ""],
            ["starLook", "visual motion", ""],
            ["starSize", "visual motion", ""],
            ["starRings", "visual motion", ""],
            ["starDisc", "visual motion", ""],
            ["starTails", "visual motion", ""],
            ["starMotes", "visual motion perf", ""],
            ["starGlow", "visual motion", ""],
            ["starSpeed", "visual motion", ""],
            ["starGlint", "visual motion", ""],
            ["starMusic", "visual motion sound", ""],
        ] },
        { key: "secSpaces", tags: "spaces visual", words: "", extra: false, rows: [
            ["wsLook", "spaces visual", ""],
            ["wsMin", "spaces visual", ""],
            ["wsNumerals", "spaces visual text", "kanji japoneza cifre numere"],
            ["wsWindows", "spaces visual", ""],
            ["wsApps", "spaces visual", "iconite pictograme"],
            ["wsTrail", "spaces visual motion", ""],
            ["wsFlow", "spaces visual motion", ""],
            ["wsTwinkle", "spaces visual motion", ""],
            ["wsMusic", "spaces visual sound motion", ""],
        ] },
    ] },
    { page: "desk", sections: [
        { key: "secDesk", tags: "visual info", words: "widget widgets ecran desktop ceas clock github noutati stiri news", extra: true, rows: [
            ["wgClockShape", "visual", "ceas forma cadran placa ziua aurora clock shape dial plate day"],
            ["wgSize", "visual", "marime mare mic size big small"],
            ["wgHome", "visual", "loc pozitie muta position place reset"],
        ] },
        { key: "secMe", tags: "profile visual info", words: "banner poza portret notite note stiri site-uri sertar widget notes drawer", extra: false, rows: [
            ["meBanner", "profile visual", "imagine poza gif picture"],
            ["meBannerY", "profile visual", "aranjeaza sus jos pozitie position"],
            ["meFirst", "info", "notite stiri github site prima pagina first page"],
            ["meFrame", "profile visual", "rama contur frame border"],
        ] },
        { key: "secGit", tags: "info profile", words: "github contributii patratele repo proiecte projects cereri pull requests", extra: false, rows: [
            ["ghName", "info profile", "cont nume user login account conectare link leaga"],
            ["ghPic", "profile visual", "poza imagine avatar portret picture photo"],
            ["ghFrame", "profile visual", "rama contur aur gheata frame border"],
        ] },
        { key: "secNews", tags: "info", words: "noutati stiri rss atom feed", extra: false, rows: [
            ["newsFrom", "info", "surse sources ryoku arch phoronix"],
            ["newsOwn", "info", "rss atom adresa address"],
            ["newsWords", "info", "cuvinte speciale special important keywords"],
            ["newsPics", "info visual", "poze imagini pictures images"],
        ] },
        { key: "secHeed", tags: "info system", words: "notificari alerte anunturi github stiri site-uri notifications alerts bell clopotel", extra: false, rows: [
            ["ntOn", "info system", "notificari alerte github stiri pornit on"],
            ["ntWhen", "system", "ore zile program cand hours days schedule"],
            ["ntSound", "sound", "sunet mp3 ton sound tone"],
            ["ntVolume", "sound", "volum"],
            ["ntEvery", "system", "minute des interval often"],
        ] },
        { key: "secPlayer", tags: "sound game", words: "player muzica music spotify overlay joc fullscreen", extra: false, rows: [
            ["mpOn", "sound game", "muzica peste joc overlay fullscreen"],
            ["mpButtons", "sound", "butoane volum amesteca repeta"],
            ["mpSide", "visual", "stanga dreapta left right"],
            ["mpStay", "motion", "secunde ascunde timp hide"],
            ["mpSong", "sound", "melodie noua track"],
            ["mpLink", "app sound", "browser extensie youtube shorts urmatorul coperta helium chrome extension cover next"],
            ["mpKeys", "game system", "taste scurtaturi shortcut keybind volum skip"],
        ] },
    ] },
    { page: "ai", sections: [
        { key: "secAiHave", tags: "system", words: "claude chatgpt codex gemini ryoni oni ollama lansator launcher program", extra: true, rows: [
            ["barAi", "info", "buton bara button bar"],
            ["barAiPct", "info", "procent limita saptamana usage limit week percent"],
            ["aiAdd", "system", "adauga manual comanda custom rust add command"],
        ] },
        { key: "secAiAsk", tags: "system", words: "notificari accept aproba permisiune permission approve hook", extra: false, rows: [
            ["aiTie", "system", "leaga claude code codex hooks link"],
            ["aiAuto", "system", "auto accept automat continua singur allow"],
            ["aiTell", "system", "notificari anunturi sunet notify sound"],
        ] },
    ] },
    { page: "dock", sections: [
        { key: "secDock", tags: "visual system", words: "dock taskbar bara aplicatii apps pinned fixate", extra: false, rows: [
            ["dock", "visual system", "taskbar bara aplicatii programe pinned"],
            ["dockEdge", "visual", "jos stanga dreapta sus bottom left right top pozitie position"],
            ["dockSize", "visual", "marime mare mic size big small icons"],
            ["dockHide", "visual", "ascunde autohide auto hide"],
            ["dockMagnify", "visual motion", "marire zoom hover"],
        ] },
        { key: "secWindows", tags: "system visual", words: "ferestre windows overview expose super tab alt", extra: true, rows: [
            ["winEffect", "motion", "gheata cerneala animatie"],
            ["winShots", "visual", "poze imagini preview"],
            ["winLive", "motion perf", "live"],
            ["winDim", "visual", "intuneric fundal"],
        ] },
    ] },
    { page: "launcher", sections: [
        { key: "secLnOpen", tags: "system", words: "launcher lansator super space", extra: false, rows: [
            ["lnKey", "system", "super space launcher lansator tasta key shortcut ryoku"],
            ["launcherPlace", "visual", "launcher lansator pozitie position"],
            ["launcherOpening", "visual motion", "launcher lansator cerneala ink gheata ice animatie"],
            ["launcherOpenSpeed", "motion", "launcher lansator viteza speed"],
            ["launcherDim", "visual", "launcher lansator intuneric dark"],
        ] },
        { key: "secLnLook", tags: "visual", words: "launcher lansator", extra: false, rows: [
            ["launcherStyle", "visual motion", "launcher lansator simplu simple plin full"],
            ["launcherSky", "visual", "launcher lansator anotimp season weather vreme"],
            ["launcherFall", "visual motion", "launcher lansator petale frunze zapada ploaie leaves snow"],
            ["launcherHome", "visual", "launcher lansator lista list icons"],
            ["launcherShelf", "visual game", "launcher lansator jocuri games"],
            ["launcherSize", "visual", "launcher lansator mare mic"],
            ["launcherIcons", "visual", "launcher lansator medalion rama icons"],
            ["launcherLead", "visual info", "launcher lansator detalii preview"],
        ] },
        { key: "secLnFind", tags: "system", words: "launcher lansator search cautare", extra: false, rows: [
            ["launcherGames", "game", "launcher lansator steam heroic lutris epic gog jocuri"],
            ["hikari", "game system", "hikari hikarid launcher jocuri games ryoku epic gog steam"],
            ["launcherWeb", "system", "launcher lansator google duckduckgo brave internet"],
            ["launcherWays", "system", "launcher lansator administrator root sandbox offline gamemode mangohud"],
            ["clipKeep", "system", "launcher lansator clipboard copiere copiate istoric history lipire paste"],
            ["launcherHideTitles", "system", "launcher lansator titluri titles ferestre windows ascunde hide privacy streaming screenshot poza"],
            ["launcherLearn", "system", "launcher lansator istoric history favorite privacy"],
        ] },
    ] },
    { page: "identity", sections: [
        { key: "secProfile", tags: "profile", words: "", extra: false, rows: [
            ["ryokuCard", "profile visual", "carte card 3d binder studio share sabie sword"],
            ["profileName", "profile text", ""],
            ["avatar", "profile", "poza profil gif"],
            ["banner", "profile", "gif poza"],
            ["avatarSize", "profile", ""],
            ["weFolder", "profile visual", "wallpaper engine steam ryogami gif video banner folder lively screenplay komorebi hidamari waypaper variety"],
            ["bannerFx", "profile visual motion", ""],
            ["bannerFxAmount", "profile visual", ""],
            ["bannerShade", "profile visual", ""],
            ["profileId", "profile", ""],
        ] },
        { key: "secFrame", tags: "profile visual", words: "rama contur aur gold", extra: true, rows: [
        ] },
        { key: "secTags", tags: "profile visual", words: "eticheta etichete titlu tag peisaj torii aurora stele frunze petale efecte ryoku galaxie luna rama frame culoare culori wallpaper gheata sfoara aur neon creanga", extra: true, rows: [
            ["titleTag", "profile visual text color", ""],
            ["tagCentre", "profile visual", "control centre center panou eticheta"],
            ["tagLock", "profile visual", "lock screen blocare eticheta"],
            ["ribbon", "profile visual", ""],
            ["tagFile", "profile visual", "salveaza incarca fisier export import save load file eticheta tag"],
        ] },
        { key: "secAbout", tags: "profile text", words: "descriere bio", extra: true, rows: [
            ["bio", "profile text", ""],
        ] },
        { key: "shortcuts", tags: "profile", words: "scurtaturi aplicatii apps", extra: true, rows: [
        ] },
    ] },
    { page: "sound", sections: [
        { key: "secReaction", tags: "sound motion", words: "", extra: false, rows: [
            ["ambience", "sound motion visual", ""],
            ["sensitivity", "sound motion", ""],
            ["smoothing", "sound motion", ""],
        ] },
        { key: "secEq", tags: "sound", words: "", extra: false, rows: [
            ["equalizer", "sound", ""],
            ["eqGameAuto", "sound", ""],
            ["peakMeters", "sound visual info", ""],
            ["artEdge", "sound visual game", "equalizer egalizator picture poza joc margine rama gheata ice frame ryoku edge unda wave sound sunet mare gravata engraved sea soare sun aurora jar ember astral"],
        ] },
        { key: "secVolume", tags: "sound", words: "volum melodie poze mixer", extra: false, rows: [
            ["osd", "sound visual", "volum volume luminozitate brightness indicator taste keys"],
            ["osdPlace", "sound visual", ""],
            ["mixer", "sound", ""],
            ["programArt", "sound", ""],
            ["webCovers", "sound visual", "youtube soundcloud browser imagini coperta poza istoric"],
            ["mediaHideTitles", "sound system", "titluri titles melodie song artist coperta cover ascunde hide privacy streaming screenshot poza"],
        ] },
        { key: "secOutput", tags: "sound", words: "volum mic low volume iesire casti boxe", extra: false, rows: [
            ["eqLayer", "sound", ""],
            ["eqNovaFix", "sound", ""],
            ["eqDeskDip", "sound", ""],
            ["eqLoudness", "sound", ""],
            ["eqLoudRef", "sound", ""],
        ] },
        { key: "secHearing", tags: "sound", words: "", extra: false, rows: [
            ["hearOn", "sound", ""],
            ["hearDose", "sound", ""],
            ["hearMode", "sound", ""],
            ["hearMaxSpl", "sound", ""],
            ["volCap", "sound", ""],
            ["volUnlock", "sound", ""],
        ] },
        { key: "secLyrics", tags: "sound", words: "versuri lyrics karaoke cantec", extra: false, rows: [
            ["lyrics", "sound", "versuri karaoke text lrc"],
            ["lyricsWeb", "sound", "versuri youtube browser"],
            ["lyricsRead", "sound", "versuri youtube clip ocr tesseract citeste"],
            ["lyricsLine", "sound visual", "versuri karaoke desktop ecran"],
            ["lyricsSize", "visual", "versuri litere font"],
            ["lyricsShift", "sound", "versuri intarziere bluetooth offset sync"],
        ] },
    ] },
    { page: "game", sections: [
        { key: "secGameWhen", tags: "game", words: "opreste stops", extra: false, rows: [
            ["gameNow", "game", "jocuri gaming"],
            ["gameAuto", "game", ""],
            ["gameShell", "game", ""],
            ["gameHyprFx", "game perf motion", ""],
            ["gameDnd", "game system", ""],
            ["gameSky", "game sky motion", ""],
            ["gameHideBar", "game visual", ""],
            ["gameStats", "game info perf", "consum fps"],
        ] },
        { key: "secGameLog", tags: "game info", words: "ore timp jucat hours time played jurnal", extra: true, rows: [
            ["gameLog", "game info", "ore timp jucat hours playtime jurnal istoric"],
            ["gameCost", "game perf", ""],
        ] },
    ] },
    { page: "motion", sections: [
        { key: "secMotion", tags: "motion", words: "", extra: false, rows: [
            ["speed", "motion perf", "viteza repede incet"],
            ["openingStar", "motion visual", ""],
            ["animations", "motion perf", ""],
        ] },
        { key: "secSmooth", tags: "motion perf", words: "", extra: false, rows: [
            ["ambientFps", "motion perf", "cadre fps fluid smooth 60"],
            ["easeOff", "motion perf", "fps consum busy battery"],
            ["idleRest", "motion perf", "fps consum"],
        ] },
        { key: "secPlates", tags: "visual motion", words: "", extra: false, rows: [
            ["scenes", "visual motion", ""],
            ["sceneStars", "visual motion perf", ""],
            ["sceneOrbits", "visual motion", ""],
            ["sceneHaze", "visual motion", ""],
            ["plateFlare", "visual motion", ""],
            ["plateGrow", "visual motion", ""],
            ["plateRunners", "visual motion", ""],
            ["plateOpenSpeed", "visual motion", ""],
            ["lightSweep", "visual motion", "raza luciu"],
            ["sweepEvery", "visual motion", "raza luciu"],
            ["sweepStrength", "visual motion", ""],
            ["sweepColor", "visual motion color", ""],
            ["plateRim", "visual motion color", ""],
        ] },
    ] },
    { page: "region", sections: [
        { key: "tab_language", tags: "text", words: "", extra: false, rows: [
            ["interfaceLanguage", "text", "limba romana engleza japoneza"],
        ] },
        { key: "secPlace", tags: "sky", words: "", extra: false, rows: [
            ["city", "sky", "oras locatie meteo"],
            ["units", "sky info", ""],
        ] },
    ] },
    { page: "system", sections: [
        { key: "secNotifs", tags: "system", words: "", extra: false, rows: [
            ["notifDaemon", "system", "notificari"],
            ["dnd", "system", ""],
            ["popSide", "system visual", "notificari colt pozitie popup"],
            ["popStay", "system", "notificari secunde durata"],
            ["popEffect", "system motion", "notificari gheata cerneala animatie"],
        ] },
        { key: "secAlarms", tags: "system sound", words: "alarma cronometru timer ceas desteptator", extra: true, rows: [
            ["alarmSound", "sound", "sonerie ringtone melodie mp3"],
            ["alarmVolume", "sound", "volum"],
            ["alarmRise", "sound", "treptat incet crescator gradual fade"],
            ["alarmSnooze", "system", "amana snooze minute"],
            ["alarmLength", "system", "cat suna durata minute"],
        ] },
        { key: "secPrivacy", tags: "system", words: "", extra: false, rows: [
            ["streaming", "system visual", "obs discord twitch ip privacy ascunde hide screenshot poza adresa parola"],
            ["streamAuto", "system", "obs discord share ecran automat"],
        ] },
        { key: "secUpdates", tags: "system", words: "update actualizare versiune noua upgrade version", extra: false, rows: [
            ["updates", "system", "automat auto anunta"],
            ["upRow", "system", "verifica acum"],
            ["healthRow", "system", ""],
            ["crashRow", "system", ""],
        ] },
        { key: "secPower", tags: "system visual", words: "blocare lock oprire inchide shutdown power reboot", extra: false, rows: [
            ["lockOwn", "system visual", "blocare blocat lock screen parola password ecran"],
            ["lockBreak", "system visual motion", "blocare deblocare spargere gheata valuri katana taieturi unlock shatter lock screen"],
            ["lockName", "system visual profile", "nume logo intrare bun venit welcome name lock screen"],
            ["powerTry", "system", "oprire repornire deconectare adormire shutdown reboot logout sleep"],
            ["powerEffect", "motion", "gheata cerneala animatie"],
            ["powerAsk", "system", "confirmare sigur confirm"],
            ["powerSkip", "system", "butoane ascunde"],
            ["powerDim", "visual", "intuneric fundal"],
        ] },
        { key: "secPresets", tags: "system", words: "", extra: false, rows: [
            ["guide", "system", "ghid inceput tutorial first run welcome start"],
            ["bkSave", "system", "salveaza backup save restore copie rezerva restaurare inapoi undo"],
            ["exportPreset", "system", "salveaza export share calculator nou"],
            ["importPreset", "system", "incarca load"],
            ["resetAll", "system", "implicit default sterge"],
        ] },
    ] },
];

// Seldom changed: these rows wait behind "More" at the foot of their section. The search finds them all the same.
var fine = {
    appearance: "themeKeep themeFetch paletteFollow accentCustom wallpaper solidPanels frost hyprBlur lightSweep highContrast",
    bar: "skyShow skyBranch yearShow skyScene skyFill barJoin skyMoon skyMist skyDays skyBirthday skyDayTry skyTry waveLook waveColor waveSize iceCold barScene statusSize statDials barDrives tempSensor barSky barIce barIceParts barEnds clockFlourish starRings starDisc starTails starMotes starGlow starSpeed starGlint starMusic wsMin wsWindows wsTrail wsFlow wsTwinkle wsMusic",
    desk: "newsPics ntVolume ntEvery mpSong mpStay",
    dock: "winLive winDim",
    launcher: "launcherOpenSpeed launcherDim launcherSky launcherFall launcherHome launcherShelf launcherIcons launcherLead launcherWays launcherHideTitles launcherLearn",
    identity: "avatarSize weFolder bannerFxAmount bannerShade profileId tagCentre tagLock ribbon tagFile",
    sound: "smoothing peakMeters artEdge webCovers osdPlace mediaHideTitles programArt hearMode hearMaxSpl volCap lyricsRead lyricsLine lyricsSize lyricsShift",
    game: "gameHyprFx gameSky gameStats",
    motion: "sceneStars sceneOrbits sceneHaze plateFlare plateRunners sweepEvery sweepStrength sweepColor plateRim",
    system: "popStay popEffect alarmRise alarmSnooze alarmLength lockBreak streamAuto powerSkip powerDim exportPreset importPreset"
};
function has(list, key) {
    return (" " + list + " ").indexOf(" " + key + " ") >= 0;
}
function isFine(page, key) {
    return has(fine[page] || "", key);
}

function plain(s) {
    return String(s).toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
}
// All that a key says, in every language: a Romanian word finds the row in
// the English interface too.
function said(strings, key) {
    const out = [];
    for (const k of [key, key + "Desc"]) {
        const e = strings[k];
        if (e)
            out.push(e.ro, e.en, e.ja);
    }
    return out.join(" ");
}
var texts = null;
function build(strings) {
    if (texts)
        return;
    texts = {};
    for (const p of pages)
        for (const s of p.sections) {
            const place = said(strings, s.key) + " " + s.words + " " + said(strings, "tab_" + p.page);
            const named = t => t.split(" ").map(x => said(strings, "tag_" + x)).join(" ");
            texts[p.page + "/" + s.key] = plain(place + " " + named(s.tags));
            for (const r of s.rows)
                texts[p.page + "/" + r[0]] = plain(said(strings, r[0]) + " " + r[2] + " " + place + " " + named(r[1]));
        }
}
// { page: { key: true } } for what holds every word asked, at the start of a
// word of its own, and the tag; null when nothing is asked.
function find(strings, asked, tag) {
    const words = plain(asked).split(/[\s,]+/).filter(w => w !== "");
    if (words.length === 0 && !tag)
        return null;
    build(strings);
    const fits = (id, tags) => {
        if (tag && tags.split(" ").indexOf(tag) < 0)
            return false;
        const text = texts[id];
        // Japanese has no spaces: anywhere will do.
        return words.every(w => /[^\x00-\x7f]/.test(w) ? text.indexOf(w) >= 0 : (" " + text.replace(/[^\x00-\x7f]|[^a-z0-9]/g, " ")).indexOf(" " + w) >= 0);
    };
    const out = {};
    for (const p of pages)
        for (const s of p.sections) {
            const hits = s.rows.filter(r => fits(p.page + "/" + r[0], r[1])).map(r => r[0]);
            if (s.extra && fits(p.page + "/" + s.key, s.tags))
                hits.push(s.key);
            for (const k of hits)
                (out[p.page] = out[p.page] || {})[k] = true;
        }
    return out;
}
function tagsOf(page, key) {
    for (const p of pages)
        if (p.page === page)
            for (const s of p.sections)
                for (const r of s.rows)
                    if (r[0] === key)
                        return r[1].split(" ");
    return [];
}
