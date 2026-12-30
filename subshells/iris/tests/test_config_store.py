"""Config.qml on Ryoku's settings file, run in a headless qs against a fake daemon.

The store's own files are linked into a small tree with stand-ins for what they only borrow (Directories,
Translation, Undo, the host), so this checks the store alone. CONFIG_TREE=whole with CONFIG_DISPLAY
runs it in the item's full tree.
Needs qs and a Ryoku checkout (RYOKU_ROOT). Nothing is drawn and no real socket, config or tool is touched.
"""
import json
import os
from pathlib import Path
import shutil
import socket
import subprocess
import tempfile
import threading
import time
import unittest

ITEM = Path(__file__).resolve().parents[1]
CORE = Path(os.environ.get('RYOKU_ROOT', Path.home() / 'ryoku-dev/public/desktop/ryoku/unstable-dev'))

SHELL = '''import QtQuick
import Quickshell
import Quickshell.Io
import inir.modules.common

ShellRoot {
    id: shell
    property var events: ({ changed: 0, scheme: 0, ready: 0 })
    property double born: Date.now()
    property double readyAfter: -1
    Connections {
        target: Config
        function onConfigChanged() { shell.events.changed++ }
        function onReadyChanged() { if (Config.ready) shell.readyAfter = Date.now() - shell.born }
    }
    Connections {
        target: Config.options.iris?.appearance ?? null
        function onSchemeChanged() { shell.events.scheme++ }
    }
    Socket {
        id: control
        path: Quickshell.env("CONTROL")
        connected: true
        parser: SplitParser {
            onRead: line => {
                let out
                try { out = { value: eval(JSON.parse(line)) } } catch (e) { out = { error: String(e) } }
                control.write(JSON.stringify(out) + "\\n")
                control.flush()
            }
        }
    }
}
'''

HOST = '''pragma Singleton
import QtQuick
import Quickshell
Singleton {
    function shellPath(relative) { return Quickshell.env("ITEM_PAYLOAD") + "/" + relative }
    readonly property string shellDir: Quickshell.env("ITEM_PAYLOAD")
}
'''

STUBS = {
    'modules/common/Directories.qml': '''pragma Singleton
import QtQuick
import Quickshell
Singleton {
    readonly property string shellConfigPath: Quickshell.env("HOME") + "/upstream.json"
    readonly property string stateUserPath: Quickshell.env("XDG_STATE_HOME")
    readonly property string inir: "true"
}
''',
    'services/Translation.qml': 'pragma Singleton\nimport Quickshell\nSingleton { function tr(s) { return s } }\n',
    'services/Undo.qml': 'pragma Singleton\nimport Quickshell\nSingleton { function offer(s, f) {} }\n',
}
MODULES = {
    'qmldir': 'module inir\nsingleton Translation 1.0 services/Translation.qml\n',
    'services/qmldir': 'module inir.services\nsingleton Plugins 1.0 Plugins.qml\nsingleton Translation 1.0 Translation.qml\n'
                       'singleton Undo 1.0 Undo.qml\n',
    'modules/common/qmldir': 'module inir.modules.common\nsingleton Config 1.0 Config.qml\n'
                             'singleton ConfigFactory 1.0 ConfigFactory.qml\nsingleton Directories 1.0 Directories.qml\n'
                             'ConfigOptions 1.0 ConfigOptions.qml\n',
}


def small_tree(into):
    source = ITEM / 'qml/inir'
    linked = ['modules/common/' + n for n in ('Config.qml', 'ConfigOptions.qml', 'ConfigFactory.qml',
                                               'functions/ConfigMigrations.js')]
    linked += ['services/Plugins.qml', 'services/ryoku', 'defaults/config.json']
    linked += [str(p.relative_to(source)) for pattern in ('modules/*/plugin.json', 'modules/*/*ConfigSchema.qml')
               for p in source.glob(pattern)]
    for name in linked:
        (into / name).parent.mkdir(parents=True, exist_ok=True)
        (into / name).symlink_to(source / name)
    for name, text in {**STUBS, **MODULES}.items():
        (into / name).write_text(text)


RYOGAMI = '''#!/usr/bin/env python3
import json, os, sys
path = os.environ["XDG_CONFIG_HOME"] + "/ryoku/ryogami.json"
with open(os.environ["HUB_STATE"] + ".ryogami", "a") as log: log.write(" ".join(sys.argv[1:]) + "\\n")
if os.path.exists(path + ".refuse"): sys.exit(1)
data = json.load(open(path)) if os.path.exists(path) else {}
data.setdefault("paths", {})[sys.argv[3].split(".")[1]] = sys.argv[4]
json.dump(data, open(path + ".new", "w")); os.replace(path + ".new", path)
'''

HUB = '''#!/usr/bin/env python3
import json, os, sys
state = os.environ["HUB_STATE"]
data = json.load(open(state))
args = sys.argv[1:]
with open(state + ".log", "a") as log: log.write(" ".join(args) + "\\n")
if args == ["cpu", "caps"]: print(json.dumps({"idle": data["idle"]}))
elif args[:3] == ["cpu", "set", "idle"]:
    supply, name = args[3].split("."); data["idle"][supply][name] = int(args[4]) * 60
elif args == ["desktop", "icon-theme"]: print(json.dumps({"theme": data["icons"]}))
elif args[:3] == ["desktop", "icon-theme", "set"]: data["icons"] = args[3]
if "set" in args: json.dump(data, open(state + ".new", "w")); os.replace(state + ".new", state)
'''


def put(tree, path, value, drop=False):
    keys = path.split('.')
    for key in keys[:-1]:
        if drop and key not in tree:
            return
        tree = tree.setdefault(key, {})
    if drop:
        tree.pop(keys[-1], None)
    else:
        tree[keys[-1]] = value


def get(tree, path, fallback=None):
    for key in path.split('.'):
        if not isinstance(tree, dict) or key not in tree:
            return fallback
        tree = tree[key]
    return tree


class Daemon:
    """The parts of ryoku-shell's socket that Config uses; the file is the daemon's, as on Ryoku."""

    def __init__(self, path, file):
        self.path, self.file = path, file
        self.night = {'on': False, 'temperature': 4000, 'schedule': 'off', 'startAt': 1320, 'stopAt': 420}
        self.record = {'fps': 60, 'directory': ''}
        self.calls, self.subs, self.conns, self.server = [], {'settings': [], 'nightlight': []}, [], None
        self.silent, self.refuse = False, set()
        self.lock = threading.RLock()

    def tree(self):
        return json.loads(self.file.read_text())

    def start(self):
        self.server = socket.socket(socket.AF_UNIX)
        self.server.bind(str(self.path))
        self.server.listen(16)
        threading.Thread(target=self.accept, args=(self.server,), daemon=True).start()

    def stop(self):
        if not self.server:
            return
        with self.lock:
            for conn in [self.server] + self.conns:
                try:
                    conn.shutdown(socket.SHUT_RDWR)
                except OSError:
                    pass
                conn.close()
            self.conns, self.subs, self.server = [], {'settings': [], 'nightlight': []}, None
        self.path.unlink(missing_ok=True)

    def accept(self, server):
        while True:
            try:
                conn = server.accept()[0]
            except OSError:
                return
            with self.lock:
                self.conns.append(conn)
            threading.Thread(target=self.serve, args=(conn,), daemon=True).start()

    def send(self, conn, value):
        try:
            conn.sendall((json.dumps(value) + '\n').encode())
        except OSError:
            pass

    def publish(self, topic='settings'):
        with self.lock:
            frame = self.tree() if topic == 'settings' else self.night
            for conn in self.subs[topic]:
                self.send(conn, frame)

    def write(self, tree, publish=True):
        with self.lock:
            # written as the daemon does: a reader never sees half a file
            tmp = self.file.with_suffix('.tmp')
            tmp.write_text(json.dumps(tree))
            os.replace(tmp, self.file)
            if publish:
                self.publish()

    def serve(self, conn):
        try:
            for line in conn.makefile('r'):
                word, _, rest = line.strip().partition(' ')
                if word == 'subscribe':
                    with self.lock:
                        self.subs[rest].append(conn)
                        self.send(conn, self.tree() if rest == 'settings' else self.night)
                elif word == 'call':
                    self.call(conn, *rest.split(' ', 1))
        except (OSError, ValueError):
            pass

    def call(self, conn, method, raw='{}'):
        args = json.loads(raw)
        with self.lock:
            self.calls.append((method, args))
            if self.silent:
                return
            result = None
            if args.get('path') in self.refuse or method in self.refuse:
                self.send(conn, {'ok': False, 'error': 'refused'})
                return
            if method in ('settings.patch', 'settings.reset'):
                tree = self.tree()
                put(tree, args['path'], args.get('value'), drop=method == 'settings.reset')
                self.write(tree)
            elif method == 'nightlight.set':
                self.night.update(args)
                self.publish('nightlight')
            elif method == 'record.settings':
                if 'settings' in args:
                    self.record.update(args['settings'])
                else:
                    result = self.record
            self.send(conn, {'ok': True, 'result': result})

    def patches(self):
        return [(m.split('.')[1], a['path'], a.get('value')) for m, a in self.calls if m.startswith('settings.')]


@unittest.skipUnless(shutil.which('qs') and (CORE / 'ryoku/shell/quickshell').is_dir(), 'needs qs and a Ryoku checkout')
class ConfigStore(unittest.TestCase):
    START = {'general': {'clock_format_24_h': True}, 'weatherLocation': 'Oslo', 'dock': {'size': 52}}

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix='cfg-')
        root = Path(self.tmp.name)
        self.addCleanup(self.tmp.cleanup)
        for name in ('config/ryoku', 'run', 'bin', 'qml/inir/host', 'qml/Ryoku', 'harness', 'state', 'cache', 'home'):
            (root / name).mkdir(parents=True)
        (root / 'run').chmod(0o700)
        (root / 'qml/inir/host/qmldir').write_text('module inir.host\nsingleton Host 1.0 Host.qml\n')
        (root / 'qml/inir/host/Host.qml').write_text(HOST)
        (root / 'qml/Ryoku/Ui').symlink_to(CORE / 'ryoku/ui')
        (root / 'harness/shell.qml').write_text(SHELL)
        (root / 'bin/ryoku-hub').write_text(HUB)
        (root / 'bin/ryoku-hub').chmod(0o755)
        (root / 'bin/ryogami').write_text(RYOGAMI)
        (root / 'bin/ryogami').chmod(0o755)
        self.hub = root / 'hub.json'
        idle = {'lockSec': 600, 'screenOffSec': 660, 'suspendSec': 1800}
        self.hub.write_text(json.dumps({'idle': {'ac': idle, 'battery': idle}, 'icons': 'Papirus'}))
        self.file = root / 'config/ryoku/shell.json'
        self.daemon = Daemon(root / 'run/ryoku-shell.sock', self.file)
        self.addCleanup(self.daemon.stop)
        self.control = socket.socket(socket.AF_UNIX)
        self.addCleanup(self.control.close)
        self.control.bind(str(root / 'run/control'))
        self.control.listen(1)
        self.root, self.process = root, None

    def boot(self, tree=None, daemon=True):
        self.file.write_text(json.dumps(self.START if tree is None else tree))
        if daemon:
            self.daemon.start()
        root = self.root
        payload = ITEM / 'qml/inir'
        if os.environ.get('CONFIG_TREE') != 'whole':
            payload = root / 'qml/inir'
            if not (payload / 'qmldir').exists():
                small_tree(payload)
        imports = f'{payload.parent}:{root}/qml:{CORE}/ryoku/shell/quickshell'
        env = {k: v for k, v in os.environ.items() if not k.startswith(('QS_', 'RYOKU_', '__QUICKSHELL', 'QML'))}
        env.update(HOME=str(root / 'home'), XDG_CONFIG_HOME=str(root / 'config'), XDG_RUNTIME_DIR=str(root / 'run'),
                   XDG_STATE_HOME=str(root / 'state'), XDG_CACHE_HOME=str(root / 'cache'), QML_IMPORT_PATH=imports,
                   QML2_IMPORT_PATH=imports, QT_QPA_PLATFORM='offscreen', CONTROL=str(root / 'run/control'),
                   ITEM_PAYLOAD=str(payload), HUB_STATE=str(self.hub), LANG='C.UTF-8', LC_ALL='C.UTF-8',
                   PATH=f'{root}/bin:' + env['PATH'], DBUS_SESSION_BUS_ADDRESS=f'unix:path={root}/no-bus')
        if os.environ.get('CONFIG_TREE') == 'whole':
            # the whole tree has panel windows, which need a display to compile: CONFIG_DISPLAY names a private Xvfb
            env.update(QT_QPA_PLATFORM='xcb', DISPLAY=os.environ['CONFIG_DISPLAY'], WAYLAND_DISPLAY='')
        command = ['qs', '--no-color', '-p', str(root / 'harness')]
        # Directories empties upstream's folders under /tmp/quickshell at start: keep the real ones out of reach.
        if shutil.which('bwrap'):
            command = ['bwrap', '--dev-bind', '/', '/', '--tmpfs', '/tmp/quickshell', '--die-with-parent'] + command
        self.log = root / 'qs.log'
        with self.log.open('w') as log:
            self.process = subprocess.Popen(command, env=env, stdout=log, stderr=subprocess.STDOUT)
        self.addCleanup(self.halt)
        self.control.settimeout(30)
        try:
            self.conn = self.control.accept()[0]
        except socket.timeout:
            self.fail('qs did not start:\n' + self.log.read_text())
        self.conn.settimeout(30)
        self.reader = self.conn.makefile('r')
        self.addCleanup(self.conn.close)
        self.addCleanup(self.reader.close)
        self.until('Config.ready', True)

    def halt(self):
        self.process.terminate()
        self.process.wait(timeout=10)

    def js(self, expression):
        self.conn.sendall((json.dumps(expression) + '\n').encode())
        reply = json.loads(self.reader.readline())
        if 'error' in reply:
            self.fail(f'{expression}: {reply["error"]}\n{self.log.read_text()[-3000:]}')
        return reply.get('value')

    def until(self, expression, wanted, seconds=15):
        check = expression if callable(expression) else lambda: self.js(expression)
        end = time.monotonic() + seconds
        while True:
            value = check()
            if value == wanted:
                return
            if time.monotonic() > end:
                self.assertEqual(value, wanted, f'{expression}\n{self.log.read_text()[-3000:]}')
            time.sleep(.05)

    def stored(self, path):
        return get(self.daemon.tree(), 'inir.' + path)

    def settle(self):
        time.sleep(.6)

    # ---- reading ------------------------------------------------------------------------------------------------

    def test_reads_defaults_person_and_shared_and_writes_nothing(self):
        self.boot()
        self.assertEqual(self.js('Config.options.panelFamily'), 'iris')
        self.assertEqual(self.js('Config.options.apps.update'), 'ryoku-app terminal -- ryoku update')
        self.assertEqual(self.js('Config.options.reloadToasts.enable'), False)
        self.assertEqual(self.js('Config.options.time.format'), 'hh:mm')
        self.assertEqual(self.js('Config.options.weather.city'), 'Oslo')
        self.assertEqual(self.js('Config.options.iris.dock.iconSize'), 52)
        self.assertEqual(self.js('Config.options.iris.dock.autoHide'), False)
        self.until('Config.options.idle.lockTimeout', 600)
        self.until('Config.options.appearance.iconTheme', 'Papirus')
        self.settle()
        self.assertEqual(self.daemon.patches(), [])

    def test_startup_without_the_socket_reads_the_file(self):
        self.boot({'inir': {'panelFamily': 'ansi'}}, daemon=False)
        self.assertEqual(self.js('Config.options.panelFamily'), 'ansi')

    # ---- writing ------------------------------------------------------------------------------------------------

    def test_one_patch_per_changed_option_and_never_a_default(self):
        self.boot()
        self.js('Config.setNestedValue("iris.appearance.scheme", "light")')
        self.until(lambda: self.stored('iris.appearance.scheme'), 'light')
        self.js('Config.setNestedValues({"battery.full": 90, "iris.bar.height": 50})')
        self.until(lambda: self.stored('iris.bar.height'), 50)
        self.assertEqual([p[:2] for p in self.daemon.patches()], [
            ('patch', 'inir.iris.appearance.scheme'), ('patch', 'inir.battery.full'), ('patch', 'inir.iris.bar.height')])
        self.assertEqual(self.js('[Config.options.iris.bar.height, Config.getNestedValue("battery.full", 0)]'), [50, 90])

    def test_a_section_payload_patches_its_leaves(self):
        self.boot()
        self.js('Config.setNestedValue("iris.palette", {width: 700, maxResults: 9})')
        self.until(lambda: self.stored('iris.palette'), {'width': 700, 'maxResults': 9})
        self.assertEqual(sorted(p[1] for p in self.daemon.patches()),
                         ['inir.iris.palette.maxResults', 'inir.iris.palette.width'])

    def test_preview_shows_and_does_not_write(self):
        self.boot()
        revision = self.js('Config.revision')
        self.js('Config.previewNestedValue("iris.bar.height", 60)')
        self.settle()
        self.assertEqual(self.js('[Config.options.iris.bar.height, Config.revision]'), [60, revision])
        self.assertEqual(self.daemon.patches(), [])
        self.js('Config.setNestedValue("iris.bar.height", 60)')
        self.until(lambda: self.stored('iris.bar.height'), 60)

    def test_lists_stay_lists_and_maps_of_old_lists_come_back(self):
        self.boot({'inir': {'iris': {'bar': {'navItems': {'0': 'media', '1': 'tray'}}}}})
        self.assertEqual(self.js('Array.from(Config.options.iris.bar.navItems)'), ['media', 'tray'])
        self.until(lambda: self.stored('iris.bar.navItems'), ['media', 'tray'])
        self.js('Config.setNestedValue("iris.bar.navItems", Config.options.iris.bar.navItems)')
        self.js('Config.setNestedValue("familyCycle", ["iris", "ansi"])')
        self.until(lambda: self.stored('familyCycle'), ['iris', 'ansi'])

    def test_restore_to_factory_removes_the_stored_value(self):
        self.boot({'inir': {'iris': {'bar': {'height': 55}}}, 'dock': {'size': 52}})
        self.assertEqual(self.js('ConfigFactory.modified(["iris.bar.height"])'), True)
        self.assertEqual(self.js('ConfigFactory.value("iris.dock.iconSize")'), 44)
        self.js('ConfigFactory.restore(["iris.bar.height", "iris.dock.iconSize"])')
        self.until(lambda: (self.stored('iris.bar.height'), self.daemon.tree()['dock']['size']), (None, 44))
        self.assertEqual(self.js('Config.options.iris.bar.height'), 42)

    MUSIC = 'Config.options.iris.surround.music'

    def test_a_stored_wave_nobody_picked_gives_way_to_the_frame(self):
        # Shima 3 wrote its defaults out, the wave among them, and always moved the frame; so did a look up to 4.0.5.
        defaults = {'enable': True, 'music': 'widget', 'musicEdges': 'sides', 'musicStrength': 160,
                    'musicAppearance': 'etched', 'musicColour': 'pearl'}
        for kept in (defaults, {'music': 'widget'}, {'music': 'frame'}, {'enable': True}):
            with self.subTest(kept):
                self.boot({'inir': {'iris': {'surround': kept}, 'background': {'edgeWidgets': {'organic': {'enable': True}}}}})
                self.assertEqual(self.js(self.MUSIC), 'frame')
                self.until(lambda: self.stored('iris.surround.music'), None)
                self.settle()
                self.assertEqual(self.js(self.MUSIC), 'frame')
                self.assertEqual(self.stored('iris.surround.enable'), kept.get('enable'))
                self.halt()
                self.daemon.stop()

    def test_a_refused_clearing_still_moves_the_frame(self):
        self.daemon.refuse = {'inir.iris.surround.music'}
        self.boot({'inir': {'iris': {'surround': {'music': 'widget'}}}})
        self.settle()
        self.assertEqual((self.js(self.MUSIC), self.stored('iris.surround.music')), ('frame', 'widget'))

    def test_the_wave_a_person_picks_stays(self):
        self.boot()
        self.js('Config.setNestedValue("iris.surround.music", "widget")')
        self.until(lambda: self.stored('iris.surround.musicDrives'), 'widget')
        for _ in range(2):
            self.settle()
            self.assertEqual(self.js(self.MUSIC), 'widget')
            tree = self.daemon.tree()
            # what ryoku doctor up to 2.1.1 does to the file
            tree['inir']['iris']['surround'].pop('music', None)
            self.restart(tree)
            self.assertEqual(self.js(self.MUSIC), 'widget')
            self.assertEqual(self.daemon.patches(), [])
        self.js('Config.setNestedValue("iris.surround.music", "frame")')
        self.until(lambda: self.stored('iris.surround.musicDrives'), None)
        self.assertEqual(self.js(self.MUSIC), 'frame')

    def test_custom_widgets_and_mascot_instances(self):
        self.boot({'inir': {'background': {'widgets': {'custom': {'a': {'x': 1}}}}}})
        self.assertEqual(self.js('Config.customWidgetData.a.x'), 1)
        self.js('Config.setNestedValue("background.widgets.custom.a.y", 2)')
        self.until(lambda: self.stored('background.widgets.custom'), {'a': {'x': 1, 'y': 2}})
        self.js('Config.setNestedValue("background.widgets.mascotInstances.m", {enable: true})')
        self.until(lambda: self.stored('background.widgets.mascotInstances'), {'m': {'enable': True}})

    # ---- shared -------------------------------------------------------------------------------------------------

    def test_shared_options_write_ryokus_setting(self):
        self.boot()
        self.until('Config.options.idle.lockTimeout', 600)
        self.js('Config.setNestedValues({"time.format": "h:mm AP", "iris.dock.iconSize": 48, "sounds.volume": 0.25, '
                '"light.night.from": "21:30", "screenRecord.fps": 30, "idle.lockTimeout": 120})')
        self.until(lambda: (get(self.daemon.tree(), 'general.clock_format_24_h'), self.daemon.tree()['dock']['size'],
                            get(self.daemon.tree(), 'sounds.volume')), (False, 48, 25))
        self.until(lambda: (self.daemon.night['startAt'], self.daemon.record['fps']), (1290, 30))
        self.until(lambda: json.loads(self.hub.read_text())['idle']['ac']['lockSec'], 120)
        self.assertEqual(get(self.daemon.tree(), 'inir', {}), {})
        self.assertEqual(self.js('[Config.options.time.format, Config.options.iris.dock.iconSize]'), ['h:mm ap', 48])

    def test_a_change_in_ryoku_reaches_the_option(self):
        self.boot()
        tree = self.daemon.tree()
        tree['weatherLocation'] = 'Bergen'
        tree['dock']['size'] = 36
        self.daemon.write(tree)
        self.until('[Config.options.weather.city, Config.options.iris.dock.iconSize]', ['Bergen', 36])
        self.daemon.night['on'] = True
        self.daemon.publish('nightlight')
        self.until('Config.options.light.night.enabled', True)
        self.settle()
        self.assertEqual(self.daemon.patches(), [])

    def test_an_old_copy_of_a_shared_option_loses_once(self):
        self.boot(dict(self.START, inir={'time': {'format': 'h:mm ap'}, 'weather': {'city': 'Rome'}}))
        self.assertEqual(self.js('[Config.options.time.format, Config.options.weather.city]'), ['hh:mm', 'Oslo'])
        self.until(lambda: (self.stored('time.format'), self.stored('weather.city')), (None, None))
        self.daemon.publish()
        self.settle()
        resets = [p[1] for p in self.daemon.patches() if p[0] == 'reset']
        self.assertEqual(sorted(resets), ['inir.time.format', 'inir.weather.city'])
        self.assertEqual(self.daemon.tree()['weatherLocation'], 'Oslo')

    OLD = {'sounds': {'volume': .2, 'timer': True}, 'notifications': {'silent': True},
           'performance': {'lowPower': True, 'reduceAnimations': True}}

    def ryoku_holds(self):
        def read(path, key):
            path = self.root / path
            return json.loads(path.read_text() or '{}').get(key) if path.exists() else None
        tree = self.daemon.tree()
        return [get(tree, 'sounds.volume'), read('state/ryoku/flags.json', 'dnd'),
                read('config/ryoku/performance.json', 'lowPowerMode'), get(tree, 'theme.motion.reduce')]

    def copies(self):
        return [self.stored(p) for p in ('sounds.volume', 'notifications.silent', 'performance.lowPower',
                                         'performance.reduceAnimations')]

    def restart(self, tree):
        self.halt()
        self.daemon.stop()
        self.daemon.calls.clear()
        self.boot(tree)

    def test_an_update_from_3_carries_volume_quiet_low_power_and_motion_once(self):
        other = self.root / 'config/ryoku/performance.json'
        other.write_text(json.dumps({'ambientBarMotion': True}))
        self.boot(dict(self.START, inir=self.OLD))
        self.until(self.copies, [None] * 4)
        self.assertEqual(self.ryoku_holds(), [20, True, True, True])
        self.assertTrue(json.loads(other.read_text())['ambientBarMotion'])
        self.assertTrue(self.stored('sounds.timer'))
        # what the person changes afterwards stands at the next start
        tree = self.daemon.tree()
        put(tree, 'sounds.volume', 80)
        put(tree, 'theme.motion.reduce', False)
        self.halt()
        for path, key in ((self.root / 'state/ryoku/flags.json', 'dnd'), (other, 'lowPowerMode')):
            path.write_text(json.dumps(dict(json.loads(path.read_text()), **{key: False})))
        self.restart(tree)
        time.sleep(2.5)
        self.assertEqual(self.ryoku_holds(), [80, False, False, False])
        self.assertEqual(self.daemon.patches(), [])

    def test_an_update_from_3_never_gets_louder_or_switches_off(self):
        flags = self.root / 'state/ryoku/flags.json'
        flags.parent.mkdir()
        flags.write_text(json.dumps({'dnd': True}))
        (self.root / 'config/ryoku/performance.json').write_text(json.dumps({'lowPowerMode': True}))
        off = {'sounds': {'volume': .6}, 'notifications': {'silent': False},
               'performance': {'lowPower': False, 'reduceAnimations': False}}
        self.boot(dict(self.START, inir=off, sounds={'volume': 30}, theme={'motion': {'reduce': True}}))
        self.until(self.copies, [None] * 4)
        self.assertEqual(self.ryoku_holds(), [30, True, True, True])
        self.assertEqual([p for p in self.daemon.patches() if p[0] == 'patch'], [])

    def test_the_old_default_volume_counts_only_with_a_sound_switched_on(self):
        self.boot(dict(self.START, inir={'sounds': {'volume': .5, 'timer': False}}))
        self.until(lambda: self.stored('sounds.volume'), None)
        self.assertIsNone(get(self.daemon.tree(), 'sounds.volume'))
        self.restart(dict(self.START, inir={'sounds': {'volume': .5, 'timer': True}}))
        self.until(lambda: (self.stored('sounds.volume'), get(self.daemon.tree(), 'sounds.volume')), (None, 50))

    def test_a_value_ryoku_refuses_keeps_shimas_copy(self):
        self.daemon.refuse = {'sounds.volume', 'theme.motion.reduce'}
        (self.root / 'config/ryoku/performance.json').mkdir()
        (self.root / 'state/ryoku/flags.json').mkdir(parents=True)
        self.boot(dict(self.START, inir=self.OLD))
        self.until(lambda: self.log.read_text().count('could not be carried over'), 4)
        self.settle()
        self.assertEqual(self.copies(), [.2, True, True, True])
        self.assertTrue(self.js('Config.ready'))

    def test_a_refused_daemon_write_goes_back(self):
        self.boot()
        self.until('Config.options.screenRecord.fps', 60)
        self.daemon.refuse = {'nightlight.set', 'record.settings'}
        self.js('Config.setNestedValues({"light.night.from": "21:30", "screenRecord.fps": 30})')
        self.until('[Config.options.light.night.from, Config.options.screenRecord.fps]', ['22:00', 60])

    def test_do_not_disturb_is_ryokus_flag(self):
        flags = self.root / 'state/ryoku/flags.json'
        flags.parent.mkdir()
        flags.write_text(json.dumps({'dnd': False}))
        self.boot()
        read = lambda: json.loads(flags.read_text() or '{}').get('dnd')
        self.js('Config.setNestedValue("notifications.silent", true)')
        self.until(read, True)
        # A write that lands while the shell still re-watches the file it just replaced goes unseen: say it again.
        def outside():
            flags.write_text(json.dumps(dict(json.loads(flags.read_text()), dnd=False)))
            return self.js('Config.options.notifications.silent')
        self.until(outside, False)
        self.assertEqual(self.daemon.patches(), [])

    def test_the_screenshot_folder_is_ryoshots(self):
        ryoshot = self.root / 'config/ryoku/ryoshot.json'
        ryoshot.write_text(json.dumps({'saveDir': '/shots', 'other': 1}))
        self.boot()
        self.until('Config.options.regionSelector.savePath', '/shots')
        self.js('Config.setNestedValue("regionSelector.savePath", "/elsewhere")')
        self.until(lambda: json.loads(ryoshot.read_text()), {'saveDir': '/elsewhere', 'other': 1})
        ryoshot.write_text(json.dumps({'saveDir': '/outside'}))
        self.until('Config.options.regionSelector.savePath', '/outside')

    def test_the_icon_theme_goes_through_the_hub(self):
        self.boot()
        self.until('Config.options.appearance.iconTheme', 'Papirus')
        self.js('Config.setNestedValue("appearance.iconTheme", "Tela")')
        self.until(lambda: json.loads(self.hub.read_text())['icons'], 'Tela')
        self.hub.write_text(json.dumps(dict(json.loads(self.hub.read_text()), icons='Adwaita')))
        (self.root / 'config/ryoku/icon-theme').write_text('Adwaita')
        self.until('Config.options.appearance.iconTheme', 'Adwaita')

    def test_the_wallpaper_is_ryogamis(self):
        # the lock, the overview, the glyphs and every preview read these options, and Ryogami holds them
        state = self.root / 'state'
        state.joinpath('ryoku-wallpaper').write_text('/pics/a.png\n')
        (self.root / 'config/ryoku/ryogami.json').write_text(json.dumps({'paths': {'wallpaper': '~/Walls'}}))
        self.boot()
        self.until('Config.options.background.wallpaperPath', '/pics/a.png')
        self.until('Config.options.wallpapers.directory', f'{self.root}/home/Walls')
        self.assertFalse(self.js('Config.options.background.multiMonitor.enable'))
        self.assertEqual(self.daemon.patches(), [])

    FOLDER = 'Config.options.wallpapers.directory'

    def ryogami(self):
        path = self.root / 'config/ryoku/ryogami.json'
        log = Path(str(self.hub) + '.ryogami')
        return (json.loads(path.read_text())['paths'].get('wallpaper') if path.exists() else None,
                len(log.read_text().splitlines()) if log.exists() else 0)

    def test_the_wallpaper_folder_is_read_however_it_is_written(self):
        path = self.root / 'config/ryoku/ryogami.json'
        home = f'{self.root}/home'
        path.write_text(json.dumps({'paths': {'wallpaper': '~'}}))
        self.boot()
        self.until(self.FOLDER, home)
        for written, folder in (('~/Walls/', home + '/Walls'), ('file:///my%20walls/%C3%A9t%C3%A9%23', '/my walls/été#'),
                                ('/a 100% #1?', '/a 100% #1?'), ('Walls', ''), ('/', '/')):
            with self.subTest(written):
                path.write_text(json.dumps({'paths': {'wallpaper': written}}))
                self.until(self.FOLDER, folder)
        self.assertEqual(self.ryogami()[1], 0)

    def test_a_wallpaper_folder_set_here_is_ryogamis(self):
        path = self.root / 'config/ryoku/ryogami.json'
        path.write_text(json.dumps({'paths': {'wallpaper': '/old', 'cache': '/kept'}}))
        self.boot({'inir': {'wallpapers': {'directory': '/from-an-older-shima'}}})
        self.until(self.FOLDER, '/old')
        self.settle()
        # an update moves nobody's folder
        self.assertEqual(self.ryogami(), ('/old', 0))
        pick = lambda text: self.js(f'Config.setNestedValue("wallpapers.directory", {json.dumps(text)})')
        pick(' ~/Été #1/ ')
        self.until(self.FOLDER, f'{self.root}/home/Été #1')
        self.until(self.ryogami, (f'{self.root}/home/Été #1', 1))
        self.assertEqual(json.loads(path.read_text())['paths']['cache'], '/kept')
        for nothing in ('', '  ', 'Walls', '~/Été #1'):
            with self.subTest(nothing):
                pick(nothing)
                self.settle()
                self.assertEqual(self.js(self.FOLDER), f'{self.root}/home/Été #1')
                self.assertEqual(self.ryogami()[1], 1)
        Path(str(path) + '.refuse').touch()
        pick('/refused')
        self.until(self.ryogami, (f'{self.root}/home/Été #1', 2))
        self.until(self.FOLDER, f'{self.root}/home/Été #1')
        self.assertIsNone(self.stored('wallpapers.directory'))

    def test_a_screen_with_its_own_wallpaper(self):
        outputs = self.root / 'cache/ryogami/outputs.json'
        outputs.parent.mkdir()
        outputs.write_text(json.dumps({'*': {'path': '/pics/a.png'}, 'GONE-1': {'path': '/pics/c.png'}}))
        self.boot()
        self.assertFalse(self.js('Config.options.background.multiMonitor.enable'))
        screen = self.js('Quickshell.screens[0].name')
        outputs.write_text(json.dumps({'*': {'path': '/pics/a.png'}, screen: {'path': '~/b.png'}}))
        self.until('Config.options.background.multiMonitor.enable', True)
        self.assertEqual(self.js('Array.from(Config.options.background.wallpapersByMonitor)'),
                         [{'monitor': screen, 'path': f'{self.root}/home/b.png'}])

    def test_a_new_dock_has_ryokus_starter_apps(self):
        # an empty list showed a new account a dock with no app in it, in every family
        apps = self.root / 'home/.local/share/applications'
        apps.mkdir(parents=True, exist_ok=True)
        apps.joinpath('kitty.desktop').write_text('[Desktop Entry]\nType=Application\nName=kitty\nExec=kitty\n')
        self.boot()
        self.until('Array.from(Config.options.apps.pinned).includes("kitty")', True)
        self.js('Config.setNestedValue("apps.pinned", [])')
        self.until('Array.from(Config.options.apps.pinned)', [])
        self.until(lambda: {p[1]: p[2] for p in self.daemon.patches()}, {'dock.pinned': [], 'dock.pinnedConfigured': True})

    def test_low_power_is_ryokus_switch(self):
        self.boot()
        self.js('Config.setNestedValue("performance.lowPower", true)')
        switch = self.root / 'config/ryoku/performance.json'
        self.until(lambda: switch.exists() and json.loads(switch.read_text() or '{}').get('lowPowerMode'), True)
        self.until('Config.options.performance.lowPower', True)
        self.assertEqual(self.daemon.patches(), [])

    def test_the_terminal_is_ryokus_default_app(self):
        apps = self.root / 'config/ryoku/desktop.json'
        apps.write_text(json.dumps({'desktop': {'apps': {'terminal': '/usr/bin/foot --server'}}}))
        self.boot()
        self.until('Config.options.apps.terminal', 'foot')
        apps.write_text(json.dumps({'desktop': {'apps': {}}}))
        self.until('Config.options.apps.terminal', 'kitty')

    # ---- outside readers ----------------------------------------------------------------------------------------

    def test_readers_of_the_settings_file_find_it(self):
        self.boot()
        self.assertEqual(self.js('[Config.filePath, Config.shellConfigPath]'), [str(self.file)] * 2)

    def test_the_chosen_look_is_readable_by_preset_publish(self):
        self.boot()
        path = Path(self.js('Config.choicePath'))
        read = lambda: json.loads(path.read_text())['appearance'] if path.is_file() else None
        self.until(read, {'theme': 'auto', 'palette': {'type': 'auto'}})
        self.js('Config.setNestedValue("appearance.theme", "nord")')
        self.assertEqual(read(), {'theme': 'nord', 'palette': {'type': 'auto'}})

    # ---- frames -------------------------------------------------------------------------------------------------

    def test_a_foreign_change_touches_nothing(self):
        self.boot(dict(self.START, inir={'iris': {'appearance': {'scheme': 'dark'}}}))
        self.until('Config.options.idle.lockTimeout', 600)
        self.settle()
        before = self.js('[Config.revision, shell.events.changed, shell.events.scheme]')
        tree = self.daemon.tree()
        tree['theme'] = {'design': 'fluent'}
        self.daemon.write(tree)
        self.settle()
        self.assertEqual(self.js('[Config.revision, shell.events.changed, shell.events.scheme]'), before)
        tree['inir']['iris']['appearance']['scheme'] = 'light'
        self.daemon.write(tree)
        self.until('Config.options.iris.appearance.scheme', 'light')
        self.assertEqual(self.js('[shell.events.changed, shell.events.scheme]'), [before[1] + 1, before[2] + 1])

    def test_an_older_frame_does_not_undo_an_unconfirmed_change(self):
        self.boot()
        self.daemon.silent = True
        self.js('Config.setNestedValues({"iris.bar.height": 50, "iris.dock.iconSize": 48})')
        self.settle()
        self.daemon.write(dict(self.daemon.tree(), weatherLocation='Bergen'))
        self.until('Config.options.weather.city', 'Bergen')
        self.assertEqual(self.js('[Config.options.iris.bar.height, Config.options.iris.dock.iconSize]'), [50, 48])

    def test_a_refused_write_goes_back(self):
        self.boot()
        self.daemon.refuse = {'dock.size', 'inir.iris.bar.height'}
        self.js('Config.setNestedValues({"iris.dock.iconSize": 48, "iris.bar.height": 50})')
        self.until('[Config.options.iris.dock.iconSize, Config.options.iris.bar.height]', [52, 42])

    def test_a_change_taken_back_before_it_is_sent_is_sent(self):
        self.boot()
        self.daemon.silent = True
        self.js('(Config.setNestedValue("iris.bar.height", 50), Config.flushWrites())')
        self.js('(Config.setNestedValue("iris.bar.height", 42), 0)')
        self.daemon.write(dict(self.daemon.tree(), weatherLocation='Bergen'))
        self.until(lambda: [p[0] for p in self.daemon.patches()], ['patch', 'reset'])

    def test_a_widget_write_survives_a_foreign_frame(self):
        self.boot()
        self.js('Config.readWriteDelay = 1500')
        self.js('Config.setNestedValue("background.widgets.custom.a.x", 1)')
        self.daemon.write(dict(self.daemon.tree(), weatherLocation='Bergen'))
        self.until('Config.options.weather.city', 'Bergen')
        self.assertEqual(self.js('Config.customWidgetData.a?.x'), 1)
        self.until(lambda: self.stored('background.widgets.custom'), {'a': {'x': 1}})

    def test_reconnect_delivers_a_write_made_while_away(self):
        self.boot()
        self.daemon.stop()
        self.settle()
        self.js('Config.setNestedValue("iris.bar.height", 50)')
        self.settle()
        tree = self.daemon.tree()
        tree['weatherLocation'] = 'Bergen'
        self.daemon.write(tree)
        self.daemon.start()
        self.until(lambda: self.stored('iris.bar.height'), 50)
        self.until('[Config.options.weather.city, Config.options.iris.bar.height]', ['Bergen', 50])

    def test_an_outside_reset_returns_the_default(self):
        self.boot({'inir': {'iris': {'bar': {'height': 55}}}})
        self.daemon.write({'inir': {}})
        self.until('Config.options.iris.bar.height', 42)

    # ---- migrations ---------------------------------------------------------------------------------------------

    def test_an_old_full_tree_keeps_its_values_and_migrates_once(self):
        old = {'panelFamily': 'iris', 'iris': {'appearance': {'frontend': 'ryoku', 'factoryLook': 4, 'scheme': 'light'},
               'widgets': {'vibrance': 85}, 'dock': {'autoHide': False, 'reorder': False}},
               'background': {'widgets': {'clock': {'enable': False}}}}
        self.boot({'inir': old, 'dock': {'autohide': True}})
        self.assertEqual(self.js('[Config.options.iris.appearance.scheme, Config.options.iris.dock.reorder, '
                                 'Config.options.iris.appearance.intensity, Config.options.iris.dock.autoHide]'),
                         ['light', False, 85, True])
        self.until(lambda: (self.stored('iris.appearance.intensity'), self.stored('iris.widgets.vibrance'),
                            self.stored('iris.appearance.factoryLook'), self.stored('iris.dock.autoHide')), (85, None, 6, None))
        self.assertEqual(self.stored('iris.appearance.scheme'), 'light')
        self.settle()
        first = len(self.daemon.patches())
        self.halt()
        self.daemon.stop()
        self.boot(self.daemon.tree())
        self.settle()
        self.assertEqual(len(self.daemon.patches()), first, self.daemon.patches()[first:])

    def test_migrating_a_small_subtree_stores_nothing_else(self):
        self.boot({'inir': {'panelFamily': 'ansi', 'iris': {'appearance': {'scheme': 'light'}}}})
        self.settle()
        self.assertEqual(self.daemon.patches(), [])

    # ---- the daemon Ryoku ships ---------------------------------------------------------------------------------

    @unittest.skipUnless(os.environ.get('RYOKU_SHELL_BIN'), 'needs a built ryoku-shell in RYOKU_SHELL_BIN')
    def test_against_the_real_daemon(self):
        root = self.root
        self.file.write_text(json.dumps(self.START))
        (root / 'empty').mkdir()
        no_bus = f'unix:path={root}/no-bus'
        env = {'PATH': str(root / 'empty'), 'HOME': str(root / 'home'), 'XDG_CONFIG_HOME': str(root / 'config'),
               'XDG_RUNTIME_DIR': str(root / 'run'), 'XDG_STATE_HOME': str(root / 'state'),
               'XDG_CACHE_HOME': str(root / 'cache'), 'XDG_DATA_HOME': str(root / 'home/data'),
               'DBUS_SESSION_BUS_ADDRESS': no_bus, 'DBUS_SYSTEM_BUS_ADDRESS': no_bus}
        with (root / 'daemon.log').open('w') as log:
            daemon = subprocess.Popen([os.environ['RYOKU_SHELL_BIN'], 'daemon'], env=env, stdout=log,
                                      stderr=subprocess.STDOUT)
        self.addCleanup(daemon.wait, 10)
        self.addCleanup(daemon.terminate)
        self.until(lambda: (root / 'run/ryoku-shell.sock').exists(), True)
        self.boot(daemon=False)
        self.js('Config.setNestedValues({"iris.bar.height": 50, "time.format": "h:mm AP", "iris.dock.iconSize": 48, '
                '"light.night.from": "21:30", "light.night.colorTemperature": 3500, "screenRecord.fps": 30})')
        shown = ('[Config.options.iris.bar.height, Config.options.time.format, Config.options.iris.dock.iconSize, '
                 'Config.options.light.night.from, Config.options.light.night.colorTemperature, '
                 'Config.options.screenRecord.fps]')
        wanted = [50, 'h:mm ap', 48, '21:30', 3500, 30]
        self.until(lambda: (self.stored('iris.bar.height'), self.daemon.tree()['dock']['size'],
                            get(self.daemon.tree(), 'general.clock_format_24_h')), (50, 48, False))
        self.until('Config.persistencePending', False)
        self.assertEqual(self.js(shown), wanted)
        self.halt()
        # a new process has only what the daemon kept
        self.boot(self.daemon.tree(), daemon=False)
        self.until(shown, wanted)
        self.js('ConfigFactory.restore(["iris.bar.height"])')
        self.until(lambda: self.stored('iris.bar.height'), None)
        self.assertNotIn('refused', self.log.read_text())

    # ---- cost ---------------------------------------------------------------------------------------------------

    @unittest.skipUnless(os.environ.get('CONFIG_MEASURE'), 'a measurement, not a check')
    def test_measure(self):
        defaults = json.loads((ITEM / 'qml/inir/defaults/config.json').read_text())
        real = Path(os.environ['CONFIG_MEASURE'])
        tree = json.loads(real.read_text()) if real.is_file() else {}
        tree['inir'] = dict(defaults, panelFamily='iris')
        tree['inir']['iris']['appearance']['frontend'] = 'ryoku'
        self.boot(tree)
        self.settle()
        out = {'bytes': self.file.stat().st_size, 'ready_ms': self.js('shell.readyAfter'), 'patches_at_start': len(self.daemon.patches())}
        self.halt()
        self.daemon.stop()
        self.boot(self.daemon.tree())
        self.settle()
        out['ready_again_ms'] = self.js('shell.readyAfter')
        out['patches_again'] = len(self.daemon.patches()) - out['patches_at_start']
        for name in ("foreign_ms",):
            tree = self.daemon.tree()
            tree['theme'] = {'design': 'fluent'}
            out[name] = self.js('(() => { const t = %s; const a = Date.now(); for (let i = 0; i < 100; i++) '
                                'Config.storeFrame(i %% 2 ? t : t.replace("fluent", "lithic")); return (Date.now() - a) / 100 })()'
                                % json.dumps(json.dumps(tree)))
        out['drag_step_ms'] = self.js('(() => { const a = Date.now(); for (let i = 0; i < 100; i++) '
                                      'Config.previewNestedValue("iris.bar.height", 30 + i % 40); return (Date.now() - a) / 100 })()')
        out['release_ms'] = self.js('(() => { const a = Date.now(); Config.setNestedValue("iris.bar.height", 51); Config.flushWrites(); '
                                    'return Date.now() - a })()')
        print(json.dumps(out))


if __name__ == '__main__':
    unittest.main()
