import QtQuick
import QtQuick3D
import QtQuick3D.Helpers

// One agent on stage. The moves are baked into a texture, so a frame costs the processor a handful of numbers.
Item {
    id: root

    property url dir
    property color accent: "#ff2d6f"
    property bool running: true
    property real turn: 0            // degrees, dragged by hand
    property vector2d gaze: Qt.vector2d(0, 0)   // -1..1, for those without poses of their own
    property var point: null         // the pointer, in this item's own dots
    property real flash: 0
    property color flashColor: "white"
    property real frameY: 100
    property real distance: 520
    property real fov: 22
    property alias view: view
    readonly property bool ready: !!root.info && !!root.moves_
    property var info: null
    signal finished(string clip)
    signal tick(real dt)

    // ---- playing
    property real clock: 0
    property var now: null           // the move on top, fading over the idle one
    property real nowAt: 0
    property real nowMix: 0
    property real idleRow: 0
    property real moveRow: 0

    // An agent with moves of their own holds one of several poses and turns on to the next, each with its own framing.
    readonly property int poses: root.info?.shots?.length ?? 0
    property int pose: 0
    property int due: 0              // turns still asked for
    property real fromRow: 0
    property real zoom: 1
    property real mid: width / 2     // where in this item the middle of the stage is
    property vector3d frame: Qt.vector3d(0, 0, 1)
    function next() {
        if (!root.poses) return;
        if (root.now && root.nowAt < root.turning) { root.due = 1; return }
        root.pose = (root.pose + 1) % root.poses;
        root.play("go" + root.pose);
    }
    // a move goes on after the turn: they settle, breathe and only then slip into the loop. This is where the turn itself ends.
    readonly property real turning: root.info?.turns?.[Math.max(0, root.pose)] ?? 0
    function framing(t) {
        const s = root.info.shots, b = s[Math.max(0, root.pose)], a = root.now ? s[(root.pose + root.poses - 1) % root.poses] : b;
        const x = Math.max(0, Math.min(1, (t - 0.1) / 0.75)), f = x * x * x * (x * (6 * x - 15) + 10);
        return Qt.vector3d(a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f);
    }

    function clip(name) { return root.info ? root.info.clips.find(c => c.name === name) : null }
    function play(name) {
        const c = root.clip(name);
        if (!c) return;
        root.fromRow = root.now && root.poses ? root.moveRow : root.idleRow;
        root.now = c;
        root.nowAt = 0;
    }
    function step(dt) {
        if (!root.info) return;
        root.tick(dt);
        root.yieldTo(dt);
        root.clock += dt;
        const idle = root.clip(root.poses ? "idle" + Math.max(0, root.pose) : "idle");
        root.idleRow = idle.start + ((root.clock % idle.length + idle.length) % idle.length) / idle.length * (idle.count - 1);
        if (root.poses) root.frame = root.framing(root.now ? root.nowAt : 9);
        if (root.now) {
            root.nowAt += dt * (root.due ? 1.7 : 1);
            const c = root.now;
            const t = Math.min(1, root.nowAt / c.length);
            root.moveRow = c.start + t * (c.count - 1);
            const inn = Math.min(1, root.nowAt / (root.poses ? 0.2 : 0.12)), out = Math.min(1, (c.length - root.nowAt) / (root.poses ? 0.6 : 0.35));
            root.nowMix = Math.max(0, Math.min(inn, out));
            if (root.poses) {
                // the held pose they leave fades under the turn; the loop runs beside the end of the move, at the same breath
                root.clock = root.nowAt - c.length;
                if (root.nowAt < 0.2) root.idleRow = root.fromRow;
            }
            if (root.due && root.nowAt >= root.turning) { root.due = 0; root.next(); return }
            if (root.nowAt >= c.length) { root.nowMix = 0; root.now = null; root.finished(c.name); }
        }
        root.blinkIn -= dt;
        if (root.blinkIn < 0.16) root.blink = Math.sin(Math.max(0, root.blinkIn) / 0.16 * Math.PI);
        if (root.blinkIn <= 0) { root.blink = 0; root.blinkIn = 1.8 + Math.random() * 4.2; }
        root.flash = Math.max(0, root.flash - dt * 3.2);
        const k = 1 - Math.exp(-dt * 6);
        for (const m of ["smile", "happy", "open", "wink"]) root.mood[m] = (root.mood[m] || 0) + (((root.wish[m] || 0) - (root.mood[m] || 0)) * k);
        root.faceA = Qt.vector4d(Math.max(root.blink * (1 - root.mood.happy), 0), root.mood.smile, root.mood.wink, root.mood.happy);
        root.faceB = Qt.vector4d(root.mood.open, 0, 0, 0);
        if (root.poses) { root.follow(dt); return }
        root.lookX += (root.gaze.x * 0.42 - root.lookX) * k;
        root.lookY += (root.gaze.y * 0.24 - root.lookY) * k;
        root.eyes = Qt.vector2d(root.lookX * 1.3, root.lookY * 1.25);
    }

    // ---- following the pointer: the eyes are there first, the head comes after and takes most of the way
    property real lookX: 0           // the head's own turn, radians
    property real lookY: 0
    property vector2d eyes: Qt.vector2d(0, 0)
    property real heed: 0            // 0 they look where the pose looks, 1 at the pointer
    property real rested: 99         // since the pointer last moved
    property vector2d spin_: Qt.vector2d(0, 0)
    onPointChanged: root.rested = 0
    // from their eyes to the pointer, as their skull sees it: radians to their left and up
    function bearing() {
        const row = Math.round(root.now && root.nowMix > 0.5 ? root.moveRow : root.idleRow);
        const at = (row * root.info.bones + root.info.skull) * 8, b = root.table, h = root.info.head;
        const half = root.turn * Math.PI / 360, stage = Qt.quaternion(Math.cos(half), 0, Math.sin(half), 0);
        const skull = stage.times(Qt.quaternion(b[at + 3], b[at], b[at + 1], b[at + 2]));
        const from = skull.times(Qt.vector3d(h[0], h[1] + 7, h[2] + 6)).plus(stage.times(Qt.vector3d(b[at + 4], b[at + 5], b[at + 6])));
        // the pointer hangs in the air a third of the way from them to you
        const dot = lens.dot, deep = 0.65 * (lens.position.z - from.z) / lens.clipNear;
        const to = lens.position.plus(Qt.vector3d(lens.left + root.point.x * dot, lens.top - root.point.y * dot, -lens.clipNear).times(deep));
        const d = skull.conjugated().times(to.minus(from));
        return Qt.vector2d(Math.atan2(d.x, d.z), Math.atan2(d.y, Math.hypot(d.x, d.z)));
    }
    function follow(dt) {
        const soft = (v, most) => most * Math.tanh(v / most), hold = (v, most) => Math.max(-most, Math.min(most, v));
        root.rested += dt;
        let to = Qt.vector2d(0, 0), heed = 0;
        if (root.point && root.table && root.info.skull >= 0) {
            to = root.bearing();
            // not in the middle of a turn, not over their shoulder, and a pointer left alone is soon forgotten
            if (root.rested < 7 && !(root.now && root.nowAt < root.turning)) heed = Math.max(0, Math.min(1, (2.2 - Math.abs(to.x)) / 0.75));
        }
        root.heed += (heed - root.heed) * (1 - Math.exp(-dt * 5));
        const goal = Qt.vector2d(soft(to.x * 0.7, 0.66) * root.heed, soft(to.y * 0.62, to.y < 0 ? 0.24 : 0.34) * root.heed);
        // a spring without overshoot, solved exactly, so a slow picture rate cannot shake it
        const w = 8, e = Math.exp(-w * dt), off = Qt.vector2d(root.lookX, root.lookY).minus(goal), t = root.spin_.plus(off.times(w)).times(dt);
        root.spin_ = root.spin_.minus(t.times(w)).times(e);
        root.lookX = goal.x + (off.x + t.x) * e;
        root.lookY = goal.y + (off.y + t.y) * e;
        const see = Qt.vector2d(hold((to.x - root.lookX) * 1.1, 0.55) * root.heed, hold((to.y - root.lookY) * 0.8, 0.3) * root.heed);
        if (root.heed > 0.5 && see.minus(root.eyes).length() > 0.4 && root.blinkIn > 0.3 && root.blinkIn < 4) root.blinkIn = 0.16;      // a long jump of the eyes goes with a blink
        root.eyes = root.eyes.plus(see.minus(root.eyes).times(1 - Math.exp(-dt * 20)));
    }
    readonly property quaternion lookQ: {
        const y = root.lookX, x = -root.lookY;
        const sy = Math.sin(y / 2), cy = Math.cos(y / 2), sx = Math.sin(x / 2), cx = Math.cos(x / 2);
        return Qt.quaternion(cy * cx, cy * sx, sy * cx, -sy * sx);
    }
    property vector4d faceA: Qt.vector4d(0, 0, 0, 0)
    property vector4d faceB: Qt.vector4d(0, 0, 0, 0)
    property real blink: 0
    property real blinkIn: 2

    // ---- soft flesh. Its own moves are worked out beforehand; what your hand does to them on the stage is not,
    // so each shape also is a small weight on a spring, pushed when they are turned.
    property matrix4x4 sway: Qt.matrix4x4(0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)
    property var swing: null
    property real turnedTo: 0
    property real turnedBy: 0        // rad/s
    function yieldTo(dt) {
        const f = root.info.flesh;
        if (!f || dt <= 0) return;
        const by = (root.turn - root.turnedTo) * Math.PI / 180 / dt;
        const pull = Math.max(-120, Math.min(120, (by - root.turnedBy) / dt));
        root.turnedTo = root.turn;
        root.turnedBy = by;
        if (!root.swing) root.swing = { at: Array(f.shapes).fill(0), by: Array(f.shapes).fill(0) };
        const s = root.swing, yaw = f.yaw[Math.max(0, root.pose)], n = 6, h = dt / n;
        let still = Math.abs(pull) < 0.01;
        for (let i = 0; i < f.shapes; i++) {
            const w = 2 * Math.PI * Math.min(12, f.pace[i]);
            for (let k = 0; k < n; k++) { s.by[i] = (s.by[i] + h * (yaw[i] * pull - w * w * s.at[i])) / (1 + 2 * 0.16 * w * h); s.at[i] += h * s.by[i] }
            if (Math.abs(s.at[i]) + Math.abs(s.by[i]) / w > 1e-3) still = false;
        }
        if (still && root.resting) return;
        root.resting = still;
        const v = i => still ? 0 : 0.8 * Math.tanh((s.at[i] ?? 0) / 0.8);
        // columns, as the shader counts them
        root.sway = Qt.matrix4x4(v(0), v(4), v(8), v(12), v(1), v(5), v(9), v(13), v(2), v(6), v(10), v(14), v(3), v(7), v(11), v(15));
    }
    property bool resting: true
    property Texture flesh_: null
    property var mood: ({ smile: 0, happy: 0, open: 0, wink: 0 })
    property var wish: ({})          // the face to settle into

    function load() {
        root.info = null;
        root.now = null;
        root.nowMix = 0;
        root.clock = root.idleRow = root.moveRow = 0;      // a row of the one before means nothing here
        root.pose = -1;          // the first turn brings them into their first pose
        root.due = 0;
        root.heed = 0;
        root.table = null;
        if (root.moves_) { root.moves_.destroy(); root.moves_ = null }
        if (root.flesh_) { root.flesh_.destroy(); root.flesh_ = null }
        root.swing = null;
        if (!root.dir.toString()) return;
        const from = root.dir;
        const a = new XMLHttpRequest();
        a.open("GET", root.dir + "/agent.json");
        a.onreadystatechange = () => {
            if (a.readyState !== XMLHttpRequest.DONE || !a.responseText || from !== root.dir) return;
            const info = JSON.parse(a.responseText);
            const b = new XMLHttpRequest();
            b.open("GET", root.dir + "/moves.bin");
            b.responseType = "arraybuffer";
            b.onreadystatechange = () => {
                if (b.readyState !== XMLHttpRequest.DONE || !b.response || from !== root.dir) return;
                root.moves_ = motion.createObject(root, { across: info.bones * 2, down: info.rows, bytes: b.response });
                root.table = new Float32Array(b.response);
                if (!info.flesh) { root.info = info; return }
                const c = new XMLHttpRequest();
                c.open("GET", root.dir + "/flesh.bin");
                c.responseType = "arraybuffer";
                c.onreadystatechange = () => {
                    if (c.readyState !== XMLHttpRequest.DONE || from !== root.dir) return;
                    if (c.response?.byteLength === info.flesh.wide * info.flesh.high * 8) root.flesh_ = motion.createObject(root, { across: info.flesh.wide, down: info.flesh.high, bytes: c.response, fine: false });
                    else delete info.flesh;
                    root.info = info;
                };
                c.send();
            };
            b.send();
        };
        a.send();
    }
    onDirChanged: load()

    // One per agent: a texture that changes size in place keeps its old size on the card, and the next body comes out in shards.
    property Texture moves_: null
    property var table: null         // the same numbers, for asking where the head is
    Component {
        id: motion
        Texture {
            id: tex
            property int across
            property int down
            property var bytes
            property bool fine: true
            minFilter: Texture.Nearest
            magFilter: Texture.Nearest
            mipFilter: Texture.None
            tilingModeHorizontal: Texture.ClampToEdge
            tilingModeVertical: Texture.ClampToEdge
            textureData: ProceduralTextureData { format: tex.fine ? ProceduralTextureData.RGBA32F : ProceduralTextureData.RGBA16F; hasTransparency: false; width: tex.across; height: tex.down; textureData: tex.bytes }
        }
    }

    component Tex: Texture {
        minFilter: Texture.Linear
        magFilter: Texture.Linear
        mipFilter: Texture.Linear
        generateMipmaps: true
    }

    component Skin: CustomMaterial {
        required property var mat
        property real rowA: root.idleRow
        property real rowB: root.moveRow
        property real mixB: root.nowMix
        property quaternion look: root.lookQ
        property vector2d eyes: root.eyes
        property real heed: root.heed
        property vector3d headAt: root.info ? Qt.vector3d(root.info.head[0], root.info.head[1], root.info.head[2]) : Qt.vector3d(0, 0, 0)
        property vector4d faceA: root.faceA
        property vector4d faceB: root.faceB
        property color tint: Qt.rgba(mat.color[0], mat.color[1], mat.color[2], mat.color[3])
        property color flash: Qt.rgba(root.flashColor.r, root.flashColor.g, root.flashColor.b, root.flash)
        property TextureInput moves: TextureInput { texture: moves_ }
        property TextureInput flesh: TextureInput { enabled: !!root.flesh_; texture: root.flesh_ ?? root.moves_ }
        property vector3d soft: root.info?.flesh ? Qt.vector3d(root.info.flesh.shapes, root.info.flesh.wide / root.info.flesh.shapes / 2, root.info.flesh.first) : Qt.vector3d(0, 1, 0)
        property matrix4x4 sway: root.sway
        property TextureInput skin: TextureInput { texture: Tex { source: mat.tex ? root.dir + "/" + mat.tex : "" } }
        property real cut: mat.cut
        shadingMode: CustomMaterial.Unshaded
        vertexShader: "agent.vert"
    }

    component Paint: Skin {
        property real rim: 0
        property real flatness: ["face", "line", "eye", "mouth"].includes(mat.kind) ? 1 : mat.kind === "skin" ? 0.25 : 0
        property real shine: mat.kind === "hair" ? 1 : mat.kind === "cloth" ? 0.6 * Math.min(1, leather * 2) : 0
        property real fold: 0.8 * Math.min(1, leather * 2)
        property real leather: root.info?.gloss ?? 0.5
        property vector3d sun: Qt.vector3d(-0.45, 0.62, 0.72)
        property vector3d back: Qt.vector3d(0.9, 0.35, -0.5)
        property color shadeTint: mat.kind === "skin" ? "#f0c0b8" : "#a9a3c4"
        property color glow: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.55)
        property bool hasToon: mat.toon !== ""
        property int sphereMode: mat.sphere ? mat.sphereMode : 0
        property TextureInput toon: TextureInput { enabled: mat.toon !== ""; texture: Tex { source: mat.toon ? root.dir + "/" + mat.toon : ""; tilingModeVertical: Texture.ClampToEdge } }
        property TextureInput sphere: TextureInput { enabled: mat.sphere !== ""; texture: Tex { source: mat.sphere ? root.dir + "/" + mat.sphere : "" } }
        fragmentShader: "agent.frag"
        cullMode: mat.blend ? Material.BackFaceCulling : Material.NoCulling     // else the inside of a fading lock is laid over its outside
        sourceBlend: mat.blend ? CustomMaterial.One : CustomMaterial.NoBlend
        destinationBlend: mat.blend ? CustomMaterial.OneMinusSrcAlpha : CustomMaterial.NoBlend
    }
    component Line: Skin {
        property real rim: mat.edge && !mat.blend ? 0.32 * mat.edgeSize * 2 : 0
        cut: mat.blend ? 2 : mat.cut          // what fades has no outline
        property color ink: "#120d14"
        fragmentShader: "line.frag"
        cullMode: Material.FrontFaceCulling
    }

    View3D {
        id: view
        anchors.fill: parent
        environment: SceneEnvironment {
            backgroundMode: SceneEnvironment.Transparent
            clearColor: "transparent"
            tonemapMode: SceneEnvironment.TonemapModeNone
            antialiasingMode: SceneEnvironment.MSAA
            antialiasingQuality: SceneEnvironment.High
        }
        camera: root.poses ? lens : cam
        // the lens of the picture the moves were made for, shifted so that the pose fills the stage
        FrustumCamera {
            id: lens
            readonly property real half: 0.26795 * root.zoom * root.frame.z * clipNear
            readonly property real dot: 2 * half / Math.max(1, view.height)
            position: root.info?.eye ? Qt.vector3d(...root.info.eye) : Qt.vector3d(0, 0, 0)
            clipNear: 20; clipFar: 2000
            left: root.frame.x * clipNear - root.mid * dot; right: left + view.width * dot
            bottom: root.frame.y * clipNear - half; top: bottom + 2 * half
        }
        PerspectiveCamera { id: cam; position: Qt.vector3d(0, root.frameY, root.distance); fieldOfView: root.fov; clipNear: 20; clipFar: 2000 }
        Node {
            eulerRotation.y: root.turn
            Repeater3D {
                model: root.info ? [0, 1] : []
                delegate: Model {
                    id: body
                    required property var modelData
                    source: root.dir + "/" + (root.info.mesh ?? "body.mesh")
                    castsShadows: false
                    receivesShadows: false
                    morphTargets: root.info.faces.map(() => blank.createObject(body))
                    materials: root.info.materials.map(m => (modelData === 0 ? paint : line).createObject(body, { mat: m }))
                }
            }
        }
    }
    Component { id: blank; MorphTarget { weight: 0; attributes: MorphTarget.Position } }
    Component { id: paint; Paint {} }
    Component { id: line; Line {} }

    // A move plays at the screen's own rate; at rest they may take fewer pictures, always on the screen's own beat.
    property bool lively: false
    property int fps: 60
    readonly property bool full: root.now !== null || root.lively
    property real owed: 0
    FrameAnimation {
        running: root.running && root.ready
        onTriggered: {
            root.owed += frameTime;
            if (!root.full && root.owed < 1 / root.fps - 0.004) return;
            root.step(Math.min(root.full ? 0.034 : 0.1, root.owed));
            root.owed = 0;
        }
    }
}
