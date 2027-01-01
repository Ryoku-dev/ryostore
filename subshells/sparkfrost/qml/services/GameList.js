.pragma library

// Games SparkFrost knows by sight, with the kind of game each is, so the
// equalizer can say which preset suits it. A game is recognised by its Steam
// app id (the window class steam_app_<id>, or SteamAppId in the process's
// environment) or by words in its executable, window class or title.
// Genres are preset keys (see EqPresets.js).
const games = [
    // Shooters, all one kind for the equalizer: footsteps and positions
    // first. Competitive ones.
    { appid: 730, name: "Counter-Strike 2", genre: "shooter", words: ["cs2", "counter-strike"] },
    { appid: 359550, name: "Rainbow Six Siege", genre: "shooter", words: ["rainbowsix", "rainbow six"] },
    { appid: 2073850, name: "THE FINALS", genre: "shooter", words: ["the finals"] },
    { appid: 0, name: "VALORANT", genre: "shooter", words: ["valorant"] },
    { appid: 2507950, name: "Delta Force", genre: "shooter", words: ["deltaforce", "delta force"] },
    // Battle royale.
    { appid: 1172470, name: "Apex Legends", genre: "shooter", words: ["r5apex", "apex legends"] },
    { appid: 578080, name: "PUBG: BATTLEGROUNDS", genre: "shooter", words: ["tslgame", "pubg"] },
    { appid: 0, name: "Fortnite", genre: "shooter", words: ["fortniteclient", "fortnite"] },
    { appid: 0, name: "Call of Duty: Warzone", genre: "shooter", words: ["warzone", "cod.exe"] },
    // Tactical and milsim.
    { appid: 0, name: "Escape from Tarkov", genre: "shooter", words: ["escapefromtarkov", "tarkov"] },
    { appid: 594650, name: "Hunt: Showdown 1896", genre: "shooter", words: ["huntgame", "hunt: showdown", "hunt showdown"] },
    { appid: 393380, name: "Squad", genre: "shooter", words: ["squadgame"] },
    { appid: 107410, name: "Arma 3", genre: "shooter", words: ["arma3", "arma 3"] },
    { appid: 1874880, name: "Arma Reforger", genre: "shooter", words: ["armareforger", "arma reforger"] },
    { appid: 1144200, name: "Ready or Not", genre: "shooter", words: ["readyornot", "ready or not"] },
    { appid: 581320, name: "Insurgency: Sandstorm", genre: "shooter", words: ["insurgencyclient", "insurgency"] },
    { appid: 686810, name: "Hell Let Loose", genre: "shooter", words: ["hll-win64", "hell let loose"] },
    { appid: 1517290, name: "Battlefield 2042", genre: "shooter", words: ["bf2042", "battlefield"] },
    // Hero shooters.
    { appid: 2357570, name: "Overwatch 2", genre: "shooter", words: ["overwatch"] },
    { appid: 2767030, name: "Marvel Rivals", genre: "shooter", words: ["marvel-win64", "marvel rivals"] },
    { appid: 440, name: "Team Fortress 2", genre: "shooter", words: ["tf_linux64", "tf_win64", "team fortress"] },
    { appid: 553850, name: "HELLDIVERS 2", genre: "shooter", words: ["helldivers"] },
    // MOBA.
    { appid: 570, name: "Dota 2", genre: "moba", words: ["dota2", "dota 2"] },
    { appid: 1422450, name: "Deadlock", genre: "moba", words: ["deadlock", "project8"] },
    { appid: 0, name: "League of Legends", genre: "moba", words: ["league of legends", "leagueclient"] },
    { appid: 386360, name: "SMITE", genre: "moba", words: ["smite"] },
    // Action RPG and open worlds: immersion.
    { appid: 3513350, name: "Wuthering Waves", genre: "rpg", words: ["wuthering", "client-win64-shipping"] },
    { appid: 0, name: "Genshin Impact", genre: "rpg", words: ["genshinimpact", "yuanshen", "genshin"] },
    { appid: 0, name: "Honkai: Star Rail", genre: "rpg", words: ["starrail", "star rail"] },
    { appid: 0, name: "Zenless Zone Zero", genre: "rpg", words: ["zenlesszonezero", "zenless"] },
    { appid: 1245620, name: "ELDEN RING", genre: "rpg", words: ["eldenring", "elden ring"] },
    { appid: 2622380, name: "ELDEN RING NIGHTREIGN", genre: "rpg", words: ["nightreign"] },
    { appid: 1091500, name: "Cyberpunk 2077", genre: "rpg", words: ["cyberpunk2077", "cyberpunk"] },
    { appid: 1086940, name: "Baldur's Gate 3", genre: "rpg", words: ["bg3", "baldur"] },
    { appid: 292030, name: "The Witcher 3", genre: "rpg", words: ["witcher3", "witcher"] },
    { appid: 2246340, name: "Monster Hunter Wilds", genre: "rpg", words: ["monsterhunterwilds", "monster hunter"] },
    { appid: 2694490, name: "Path of Exile 2", genre: "rpg", words: ["pathofexile", "path of exile"] },
    { appid: 2344520, name: "Diablo IV", genre: "rpg", words: ["diablo iv", "diablo4"] },
    { appid: 230410, name: "Warframe", genre: "rpg", words: ["warframe"] },
    { appid: 1716740, name: "Starfield", genre: "rpg", words: ["starfield"] },
    // Racing and sim racing: the engine and the road.
    { appid: 1551360, name: "Forza Horizon 5", genre: "racing", words: ["forzahorizon5", "forza horizon"] },
    { appid: 244210, name: "Assetto Corsa", genre: "racing", words: ["acs.exe", "assetto corsa"] },
    { appid: 805550, name: "Assetto Corsa Competizione", genre: "racing", words: ["ac2-win64", "competizione"] },
    { appid: 266410, name: "iRacing", genre: "racing", words: ["iracingsim", "iracing"] },
    { appid: 284160, name: "BeamNG.drive", genre: "racing", words: ["beamng"] },
    { appid: 2488620, name: "F1 24", genre: "racing", words: ["f1_24", "f1 24"] },
    { appid: 252950, name: "Rocket League", genre: "racing", words: ["rocketleague", "rocket league"] },
    // Horror: tension, creaks and what moves in the dark.
    { appid: 739630, name: "Phasmophobia", genre: "horror", words: ["phasmophobia"] },
    { appid: 1966720, name: "Lethal Company", genre: "horror", words: ["lethal company"] },
    { appid: 381210, name: "Dead by Daylight", genre: "horror", words: ["deadbydaylight", "dead by daylight"] },
    { appid: 2050650, name: "Resident Evil 4", genre: "horror", words: ["re4.exe", "resident evil 4"] },
    { appid: 1196590, name: "Resident Evil Village", genre: "horror", words: ["re8.exe", "resident evil village"] },
    { appid: 1944430, name: "Amnesia: The Bunker", genre: "horror", words: ["amnesia"] },
    // Fighting: impacts and timing cues.
    { appid: 1364780, name: "Street Fighter 6", genre: "fighting", words: ["streetfighter6", "street fighter 6"] },
    { appid: 1778820, name: "TEKKEN 8", genre: "fighting", words: ["polaris-win64", "tekken"] },
    { appid: 1971870, name: "Mortal Kombat 1", genre: "fighting", words: ["mk12", "mortal kombat"] },
    { appid: 1384160, name: "GUILTY GEAR -STRIVE-", genre: "fighting", words: ["ggst", "guilty gear"] },
    { appid: 291550, name: "Brawlhalla", genre: "fighting", words: ["brawlhalla"] },
    // Rhythm: keep it neutral, timing comes first.
    { appid: 620980, name: "Beat Saber", genre: "rhythm", words: ["beat saber"] },
    { appid: 774171, name: "Muse Dash", genre: "rhythm", words: ["musedash", "muse dash"] },
    { appid: 0, name: "osu!", genre: "rhythm", words: ["osu!", "osu.exe"] },
    // MMO: long sessions, voices and effects.
    { appid: 39210, name: "FINAL FANTASY XIV", genre: "mmo", words: ["ffxiv", "final fantasy xiv"] },
    { appid: 1599340, name: "Lost Ark", genre: "mmo", words: ["lostark", "lost ark"] },
    { appid: 306130, name: "The Elder Scrolls Online", genre: "mmo", words: ["eso64", "elder scrolls online"] },
    { appid: 2429640, name: "THRONE AND LIBERTY", genre: "mmo", words: ["throne and liberty", "tl.exe"] },
    { appid: 1284210, name: "Guild Wars 2", genre: "mmo", words: ["gw2-64", "guild wars"] },
    { appid: 1063730, name: "New World: Aeternum", genre: "mmo", words: ["newworld", "new world"] },
    { appid: 0, name: "World of Warcraft", genre: "mmo", words: ["wow.exe", "world of warcraft"] },
    // Strategy: callouts and clarity over boom.
    { appid: 813780, name: "Age of Empires II: DE", genre: "strategy", words: ["aoe2de", "age of empires ii"] },
    { appid: 1466860, name: "Age of Empires IV", genre: "strategy", words: ["relicardinal", "age of empires iv"] },
    { appid: 289070, name: "Civilization VI", genre: "strategy", words: ["civilizationvi", "civilization vi"] },
    { appid: 1295660, name: "Civilization VII", genre: "strategy", words: ["civ7", "civilization vii"] },
    { appid: 281990, name: "Stellaris", genre: "strategy", words: ["stellaris"] },
    { appid: 1158310, name: "Crusader Kings III", genre: "strategy", words: ["ck3", "crusader kings"] },
    { appid: 1142710, name: "Total War: WARHAMMER III", genre: "strategy", words: ["warhammer3", "total war"] },
    { appid: 0, name: "StarCraft II", genre: "strategy", words: ["sc2_x64", "starcraft"] },
    // Survival and sandbox: footsteps and ambience.
    { appid: 221100, name: "DayZ", genre: "survival", words: ["dayz"] },
    { appid: 252490, name: "Rust", genre: "survival", words: ["rustclient"] },
    { appid: 892970, name: "Valheim", genre: "survival", words: ["valheim"] },
    { appid: 105600, name: "Terraria", genre: "survival", words: ["terraria"] },
    { appid: 1623730, name: "Palworld", genre: "survival", words: ["palworld"] },
    { appid: 264710, name: "Subnautica", genre: "survival", words: ["subnautica"] },
    { appid: 251570, name: "7 Days to Die", genre: "survival", words: ["7daystodie", "7 days to die"] },
    { appid: 0, name: "Minecraft", genre: "survival", words: ["minecraft"] }
];

// The game with this Steam app id, or null.
function byAppId(appid) {
    const id = Number(appid);
    if (!(id > 0))
        return null;
    return games.find(g => g.appid === id) ?? null;
}

// The first game whose words appear in any of these names (an executable,
// a window class, a window title), or null.
// "civilization vi" is not "civilization vii": a number goes to its end.
function holds(text, word) {
    const at = text.indexOf(word);
    // A launcher is not its game; Unreal's own ending is the name of many.
    if (at < 0 || /launcher(\.exe)?\s*$/.test(text))
        return false;
    if (word === "client-win64-shipping" && /[^\s\/\\]/.test(text[at - 1] ?? " "))
        return false;
    const next = text[at + word.length] ?? "";
    return !(/\d$/.test(word) && /\d/.test(next) || /[ivx]$/.test(word) && /[ivx]/.test(next));
}
function byWords(names) {
    const hay = names.filter(n => n).map(n => String(n).toLowerCase());
    if (hay.length === 0)
        return null;
    for (const g of games) {
        for (const w of g.words) {
            if (hay.some(h => holds(h, w)))
                return g;
        }
    }
    return null;
}

// steam_app_1245620 → 1245620; anything else → -1.
function appIdFromClass(cls) {
    const m = String(cls ?? "").match(/^steam_app_(\d+)$/);
    return m ? Number(m[1]) : -1;
}
