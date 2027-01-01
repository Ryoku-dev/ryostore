// SPDX-License-Identifier: GPL-3.0-only
// Bitmap font (3x5), palette indices, Bayer matrix, and pixel-art sprite tables
// for PixelCity. Round 2: bold 11-13 art px tall people with unmistakable
// silhouettes (coat, hood, hat, cap, bag, umbrella) and crisp props.
.pragma library

// Palette indices matching Pyro.qml order:
//  0:ink   1:char0 2:char1 3:char2 4:char3 5:smoke 6:ash   7:bone
//  8:bone2 9:coal  10:blood 11:ember 12:flame 13:core 14:hot
var P = {
    INK: 0, CHAR0: 1, CHAR1: 2, CHAR2: 3, CHAR3: 4,
    SMOKE: 5, ASH: 6, BONE: 7, BONE2: 8,
    COAL: 9, BLOOD: 10, EMBER: 11, FLAME: 12, CORE: 13, HOT: 14
};

var CHAR_TO_IDX = {
    "K": 0, "0": 1, "1": 2, "2": 3, "3": 4,
    "S": 5, "A": 6, "B": 7, "b": 8,
    "c": 9, "r": 10, "e": 11, "f": 12, "y": 13, "h": 14
};

// 4x4 ordered Bayer matrix (values 0..15)
var BAYER4 = [
     0,  8,  2, 10,
    12,  4, 14,  6,
     3, 11,  1,  9,
    15,  7, 13,  5
];

// 3x5 bitmap font (each row is 3 bits wide, '#' = on)
var FONT_3X5 = {
    "A": [".#.", "#.#", "###", "#.#", "#.#"],
    "B": ["##.", "#.#", "##.", "#.#", "##."],
    "C": [".##", "#..", "#..", "#..", ".##"],
    "D": ["##.", "#.#", "#.#", "#.#", "##."],
    "E": ["###", "#..", "##.", "#..", "###"],
    "F": ["###", "#..", "##.", "#..", "#.."],
    "G": [".##", "#..", "#.#", "#.#", ".##"],
    "H": ["#.#", "#.#", "###", "#.#", "#.#"],
    "I": ["###", ".#.", ".#.", ".#.", "###"],
    "J": ["..#", "..#", "..#", "#.#", ".#."],
    "K": ["#.#", "#.#", "##.", "#.#", "#.#"],
    "L": ["#..", "#..", "#..", "#..", "###"],
    "M": ["#.#", "###", "###", "#.#", "#.#"],
    "N": ["###", "#.#", "#.#", "#.#", "#.#"],
    "O": [".#.", "#.#", "#.#", "#.#", ".#."],
    "P": ["##.", "#.#", "##.", "#..", "#.."],
    "Q": [".#.", "#.#", "#.#", "###", "..#"],
    "R": ["##.", "#.#", "##.", "#.#", "#.#"],
    "S": [".##", "#..", ".#.", "..#", "##."],
    "T": ["###", ".#.", ".#.", ".#.", ".#."],
    "U": ["#.#", "#.#", "#.#", "#.#", "###"],
    "V": ["#.#", "#.#", "#.#", "#.#", ".#."],
    "W": ["#.#", "#.#", "###", "###", "#.#"],
    "X": ["#.#", "#.#", ".#.", "#.#", "#.#"],
    "Y": ["#.#", "#.#", ".#.", ".#.", ".#."],
    "Z": ["###", "..#", ".#.", "#..", "###"],
    "0": ["###", "#.#", "#.#", "#.#", "###"],
    "1": [".#.", "##.", ".#.", ".#.", "###"],
    "2": ["###", "..#", "###", "#..", "###"],
    "3": ["###", "..#", ".##", "..#", "###"],
    "4": ["#.#", "#.#", "###", "..#", "..#"],
    "5": ["###", "#..", "###", "..#", "###"],
    "6": ["###", "#..", "###", "#.#", "###"],
    "7": ["###", "..#", "..#", ".#.", ".#."],
    "8": ["###", "#.#", "###", "#.#", "###"],
    "9": ["###", "#.#", "###", "..#", "###"],
    "-": ["...", "...", "###", "...", "..."],
    ":": ["...", ".#.", "...", ".#.", "..."],
    ".": ["...", "...", "...", "...", ".#."],
    " ": ["...", "...", "...", "...", "..."]
};

// ── Pedestrian sprites (facing right; flipX for left) ──────────────────
// Chunky 11-13 art px solid body height with distinct silhouettes + ink outline.
var PED_TYPES = [
    // 0: fedora trenchcoat tall (13px tall, bone2 face + wide brim + coat flair)
    {
        h: 13, w: 7,
        idle: [
            "..AAA..",
            ".KKKKK.",
            ".KbbbK.",
            ".KbKbK.",
            "..KbK..",
            ".KbbSK.",
            "KAAAASK",
            "KAAAAAK",
            "KA333AK",
            "KAAAAAK",
            ".K2.2K.",
            ".K2.2K.",
            ".KK.KK."
        ],
        walk: [
            [
                "..AAA..",
                ".KKKKK.",
                ".KbbbK.",
                ".KbKbK.",
                "..KbK..",
                ".KbbSK.",
                "KAAAASK",
                "KAAAAAK",
                "KA333AK",
                "KAAAAAK",
                "K2...2K",
                "K2...2K",
                "KK...KK"
            ],
            [
                "..AAA..",
                ".KKKKK.",
                ".KbbbK.",
                ".KbKbK.",
                "..KbK..",
                ".KbbSK.",
                ".KAAAK.",
                ".KAAAK.",
                ".K333K.",
                ".KAAAK.",
                "..K2K..",
                "..K2K..",
                "..KKK.."
            ],
            [
                "..AAA..",
                ".KKKKK.",
                ".KbbbK.",
                ".KbKbK.",
                "..KbK..",
                ".KbbSK.",
                "KAAAAKK",
                "KAAAAAK",
                "KA333AK",
                "KAAAAAK",
                ".K2..2K",
                ".K2..2K",
                ".KK..KK"
            ],
            [
                "..AAA..",
                ".KKKKK.",
                ".KbbbK.",
                ".KbKbK.",
                "..KbK..",
                ".KbbSK.",
                ".KAAAK.",
                ".KAAAK.",
                ".K333K.",
                ".KAAAK.",
                "..K2K..",
                "..K2K..",
                "..KKK.."
            ]
        ]
    },
    // 1: ember hoodie slumped + backpack (12px)
    {
        h: 12, w: 7,
        idle: [
            ".KeeeK.",
            "KeefeeK",
            "KeKbbK.",
            ".KeebK.",
            "KKeeeKK",
            "KrrerK.",
            "KrerrK.",
            "KrrrrK.",
            ".KSSK..",
            ".KS.SK.",
            ".KS.SK.",
            ".KK.KK."
        ],
        walk: [
            [
                ".KeeeK.",
                "KeefeeK",
                "KeKbbK.",
                ".KeebK.",
                "KKeeeKK",
                "KrrerK.",
                "KrerrK.",
                "KrrrrK.",
                "KS..SK.",
                "KS...SK",
                "K2...2K",
                "KK...KK"
            ],
            [
                ".KeeeK.",
                "KeefeeK",
                "KeKbbK.",
                ".KeebK.",
                "KKeeeKK",
                "KrrerK.",
                "KrerrK.",
                "KrrrrK.",
                ".KSSK..",
                "..KSK..",
                "..K2K..",
                "..KKK.."
            ],
            [
                ".KeeeK.",
                "KeefeeK",
                "KeKbbK.",
                ".KeebK.",
                "KKeeeKK",
                "KrrerKK",
                "KrerrK.",
                "KrrrrK.",
                ".KS.SK.",
                ".KS..SK",
                ".K2..2K",
                ".KK..KK"
            ],
            [
                ".KeeeK.",
                "KeefeeK",
                "KeKbbK.",
                ".KeebK.",
                "KKeeeKK",
                "KrrerK.",
                "KrerrK.",
                "KrrrrK.",
                ".KSSK..",
                "..KSK..",
                "..K2K..",
                "..KKK.."
            ]
        ]
    },
    // 2: bob hair + bright bone parka + tote bag (12px)
    {
        h: 12, w: 8,
        idle: [
            "..KKKK..",
            ".KBBBBK.",
            ".KBBBBK.",
            "..KbbK..",
            ".KBBBBK.",
            "KBBBBBK.",
            "KBBbBBKe",
            "KBBBBKKe",
            ".KrrKKr.",
            "..Kb.bK.",
            "..Kb.bK.",
            "..KK.KK."
        ],
        walk: [
            [
                "..KKKK..",
                ".KBBBBK.",
                ".KBBBBK.",
                "..KbbK..",
                ".KBBBBK.",
                "KBBBBBK.",
                "KBBbBBKe",
                "KBBBBKKe",
                ".KrrKKr.",
                ".Kb..bK.",
                "Kb...bK.",
                "KK...KK."
            ],
            [
                "..KKKK..",
                ".KBBBBK.",
                ".KBBBBK.",
                "..KbbK..",
                ".KBBBBK.",
                ".KBBBK..",
                ".KBBbKKe",
                ".KBBBKre",
                ".KrrKK..",
                "..KbbK..",
                "..KbbK..",
                "..KKKK.."
            ],
            [
                "..KKKK..",
                ".KBBBBK.",
                ".KBBBBK.",
                "..KbbK..",
                ".KBBBBK.",
                "KBBBBBBK",
                "KBBbBBKe",
                "KBBBBKKe",
                ".KrrKKr.",
                ".Kb..bK.",
                ".Kb...bK",
                ".KK...KK"
            ],
            [
                "..KKKK..",
                ".KBBBBK.",
                ".KBBBBK.",
                "..KbbK..",
                ".KBBBBK.",
                ".KBBBK..",
                ".KBBbKKe",
                ".KBBBKre",
                ".KrrKK..",
                "..KbbK..",
                "..KbbK..",
                "..KKKK.."
            ]
        ]
    },
    // 3: night worker with flame vest & peaked cap (12px)
    {
        h: 12, w: 7,
        idle: [
            ".KfffK.",
            ".KeeeeK",
            ".KbbbK.",
            "..KbK..",
            ".KSSSK.",
            "KSfffSK",
            "KSfefSK",
            "KSfffSK",
            ".K333K.",
            ".KA.AK.",
            ".KA.AK.",
            ".KK.KK."
        ],
        walk: [
            [
                ".KfffK.",
                ".KeeeeK",
                ".KbbbK.",
                "..KbK..",
                ".KSSSK.",
                "KSfffSK",
                "KSfefSK",
                "KSfffSK",
                ".K333K.",
                "KA...AK",
                "KA...AK",
                "KK...KK"
            ],
            [
                ".KfffK.",
                ".KeeeeK",
                ".KbbbK.",
                "..KbK..",
                ".KSSSK.",
                ".KfffK.",
                ".KfefK.",
                ".KfffK.",
                ".K333K.",
                "..KAK..",
                "..KAK..",
                "..KKK.."
            ],
            [
                ".KfffK.",
                ".KeeeeK",
                ".KbbbK.",
                "..KbK..",
                ".KSSSK.",
                "KSfffSK",
                "KSfefSK",
                "KSfffSK",
                ".K333K.",
                ".KA..AK",
                ".KA..AK",
                ".KK..KK"
            ],
            [
                ".KfffK.",
                ".KeeeeK",
                ".KbbbK.",
                "..KbK..",
                ".KSSSK.",
                ".KfffK.",
                ".KfefK.",
                ".KfffK.",
                ".K333K.",
                "..KAK..",
                "..KAK..",
                "..KKK.."
            ]
        ]
    },
    // 4: heavy bomber jacket & beanie (11px, wide shoulders)
    {
        h: 11, w: 8,
        idle: [
            "..KrrK..",
            "..KbbK..",
            "..KbbK..",
            ".KbBBbK.",
            "KbbbbbbK",
            "KbAbbAbK",
            "KbbbbbbK",
            ".K3333K.",
            ".KAA.AK.",
            ".KSS.SK.",
            ".KKK.KK."
        ],
        walk: [
            [
                "..KrrK..",
                "..KbbK..",
                "..KbbK..",
                ".KbBBbK.",
                "KbbbbbbK",
                "KbAbbAbK",
                "KbbbbbbK",
                ".K3333K.",
                "KAA..AAK",
                "KSS..SSK",
                "KKK..KKK"
            ],
            [
                "..KrrK..",
                "..KbbK..",
                "..KbbK..",
                ".KbBBbK.",
                ".KbbbbK.",
                ".KbAAbK.",
                ".KbbbbK.",
                ".K3333K.",
                "..KAAK..",
                "..KSSK..",
                "..KKKK.."
            ],
            [
                "..KrrK..",
                "..KbbK..",
                "..KbbK..",
                ".KbBBbK.",
                "KbbbbbbK",
                "KbAbbAbK",
                "KbbbbbbK",
                ".K3333K.",
                ".KAA.AAK",
                ".KSS..SK",
                ".KKK..KK"
            ],
            [
                "..KrrK..",
                "..KbbK..",
                "..KbbK..",
                ".KbBBbK.",
                ".KbbbbK.",
                ".KbAAbK.",
                ".KbbbbK.",
                ".K3333K.",
                "..KAAK..",
                "..KSSK..",
                "..KKKK.."
            ]
        ]
    }
];

// ── Animals ────────────────────────────────────────────────────────────
var CAT_SIT = [
    "K...K..",
    "Kb.bK..",
    "KbybK..",
    "KbbbK..",
    "KSSSKK.",
    "KSSSSSK",
    "K.S.S.K"
];
var CAT_SIT_TAIL = [
    "K...K..",
    "Kb.bK..",
    "KbybK..",
    "KbbbK..",
    "KSSSK..",
    "KSSSSSK",
    "K.S.SSK"
];
var CAT_LEAP = [
    ".....K.K",
    "K...KbyK",
    ".KKKSSSS",
    "..S...S."
];
var CAT_WALK = [
    [
        "K...K.K",
        ".KKKbyK",
        ".SSSSSK",
        "..S..S."
    ],
    [
        "K...K.K",
        ".KKKbyK",
        ".SSSSSK",
        "...SS.."
    ]
];

var DOG_FRAMES = [
    [
        ".....KK.",
        "....KbbK",
        "K...bbbK",
        ".KKbSSK.",
        ".KbAAbK.",
        "..K..K.."
    ],
    [
        ".....KK.",
        "....KbbK",
        "K...bbbK",
        ".KKbSSK.",
        ".KbAAbK.",
        "...KK..."
    ]
];

var PIGEON_IDLE = [
    ".AA.",
    "ASbK",
    ".SS.",
    ".K.K"
];
var PIGEON_PECK = [
    "....",
    ".AA.",
    "ASbK",
    ".K.K"
];
var PIGEON_FLY = [
    [
        "K..K",
        "AASA",
        ".SS."
    ],
    [
        ".SS.",
        "AASA",
        "K..K"
    ]
];

// ── Vehicles (facing right; flipX for left) ────────────────────────────
var CAR_SEDAN = [
    ".....KKKKKKKKKK.....",
    "....KAA111K111AK....",
    "...KA11111K1111AK...",
    ".KKKKKKKKKKKKKKKKKK.",
    "rK3333333333333333Kf",
    "eKAA222222222222AAKh",
    ".K22KbbK2222KbbK22K.",
    "....K11K....K11K....",
    ".....KK......KK....."
];

var CAR_TAXI = [
    "........KffK........",
    ".....KKKKKKKKKK.....",
    "....Kff111K111fK....",
    "...Kf11111K1111fK...",
    ".KKKKKKKKKKKKKKKKKK.",
    "rKfffffKfKfKffffffKf",
    "eKeeeeeKfKfKeeeeeeKh",
    ".K22KbbK2222KbbK22K.",
    "....K11K....K11K....",
    ".....KK......KK....."
];

var CITY_BUS = [
    ".KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK.",
    "KbbAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAbK",
    "KbKf11fKAAKf11fKKf11fKKf11fKKf11fKK11KKf",
    "KbKf11fKAAKf11fKKf11fKKf11fKKf11fKK11KKf",
    "KbKeeeeKAAKeeeeKKeeeeKKeeeeKKeeeeKK11KKh",
    "KBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBK",
    "rKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK",
    "rK333333333333333333333333333333333333Kf",
    "rK2222KbbK2222222222222222222KbbK22222Kh",
    ".KKKKK.11.KKKKKKKKKKKKKKKKKKK.11.KKKKKK.",
    ".......KK.....................KK........"
];

var AMBULANCE = [
    "........KeKhK...........",
    ".KKKKKKKKKKKKKKKKKKKKK..",
    "KBBBBBBBBBBBBKAAK111bK..",
    "KBBBrrrBBBBBBK111111bK..",
    "KBBrrrrrBBBBBKeeee11bKK.",
    "KBBBrrrBBBBBBKBBBBBBBBKf",
    "rKeeeeeeeeeeeeeeeeeeeeKh",
    "rKBBBBBBBBBBBBBBBBBBBBKf",
    ".K11KbbK11111111KbbK11K.",
    "....K22K........K22K....",
    ".....KK..........KK....."
];

var GARBAGE_TRUCK = [
    "...................KKKKKK..",
    ".KKKKKKKKKKKKKKKKKKK111bK..",
    "K333333333333333333K111bK..",
    "K232323232323232323Kee1bKK.",
    "K323232323232323232K33333Kf",
    "rK22222222222222222K22222Kh",
    ".K11KbbK1111KbbK111KbbK11K.",
    "....K22K....K22K...K22K....",
    ".....KK......KK.....KK....."
];

var STREET_SWEEPER = [
    ".........KKfK...",
    "...KKKKKKKKKKK..",
    "..K333333K111AK.",
    "..K222222K1111AK",
    ".rKeeeeeeKeeeeeK",
    ".rK333333K3333Kf",
    "..K2KbbK2KbbK2Kh",
    ".AA.K11K.K11K...",
    "A..A.KK...KK...."
];

var PIZZA_SCOOTER = [
    "......KbbK..",
    ".Keee.KrrK..",
    ".KeefKKrrK..",
    ".KeeeK222KK.",
    "..KKKK.222Kf",
    ".KbbK..KbbKh",
    "..KK....KK.."
];

// ── Props (Round 2: bolder & cleaner!) ─────────────────────────────────
var COUCH_PROP = [
    ".KKKKKKKKKKKKKKKK.",
    "KrrrrrrrrrrrrrrrrK",
    "KrrffrrrrrrrrffrrK",
    "KeeeeeeeeeeeeeeeeK",
    "KerrrrKrrrrKrrrreK",
    "KerrrrKrrrrKrrrreK",
    "KccccccccccccccccK",
    ".KK............KK."
];

var KITE_PROP = [
    "....K....",
    "...KeK...",
    "..KefeK..",
    ".KefyfeK.",
    "KefyhyfeK",
    ".KefyfeK.",
    "..KefeK..",
    "...KeK...",
    "....K...."
];

var UMBRELLA = [
    "...KKKKKKK...",
    ".KKbbbbbbbKK.",
    "Kb333b3b333bK",
    "K33333333333K",
    "......K......",
    "......K......"
];

var FIRE_NOTE = [
    ".ff",
    ".fy",
    "ff."
];

var FLOWER_POT = [
    "SS.S.",
    ".SSS.",
    "eeeee",
    ".rrr.",
    ".KKK."
];
