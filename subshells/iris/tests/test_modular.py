"""Public modular boundaries; native behavior is exercised by native_check.py."""
from pathlib import Path
import json
import re
import tomllib
import unittest

ITEM = Path(__file__).resolve().parents[1]

class ModularContract(unittest.TestCase):
    def test_distinct_bar_and_full_entries(self):
        shell = tomllib.loads((ITEM / 'item.toml').read_text())['shell']
        self.assertTrue(shell.get('standaloneBar'))
        self.assertEqual(shell.get('barEntry'), 'qml/components/bar/iris/Main.qml')
        self.assertNotEqual(shell['entry'], shell['barEntry'])
        self.assertEqual(shell['preset'], {'dock': 'shima', 'launcher': 'spotlight'})
        self.assertIn('polkit', shell['subshellOwns'])
        self.assertNotIn('polkit', shell['owns'])

    def test_launcher_renders_only_on_its_selected_host(self):
        source = (ITEM / 'qml/components/launcher/spotlight/Main.qml').read_text()
        self.assertNotIn('barStyle', source)
        self.assertNotIn('frameHosts', source)
        self.assertIn('RyokuRuntime.acquire("launcher")', source)
        self.assertIn('RyokuRuntime.release("launcher")', source)
        self.assertRegex(source, r'Loader\s*\{\s*active: !RyokuRuntime\.barActive && [^{}]+'
                                 r'sourceComponent: SpotlightVariant\.StandaloneSurface\s*\{')
        bar = (ITEM / 'qml/inir/modules/iris/bar/IrisBar.qml').read_text()
        self.assertEqual(bar.count('sourceComponent: IrisPalette'), 1)
        self.assertRegex(bar, r'id: spotlightLoader\b[^{}]*active: \(RyokuRuntime\.ownLauncher \|\| spotlightLoader\.onScreen\) && '
                              r'[^{}]*sourceComponent: IrisPalette\s*\{')
        runtime = (ITEM / 'qml/inir/RyokuRuntime.qml').read_text()
        self.assertIn('readonly property bool ownLauncher: launcherUsers > 0', runtime)

    def test_search_requests_route_to_the_selected_launcher(self):
        bar = (ITEM / 'qml/inir/modules/iris/bar/IrisBar.qml').read_text()
        dock = (ITEM / 'qml/inir/modules/iris/dock/IrisDock.qml').read_text()
        self.assertIn('GlobalStates.searchOpen = true', bar)
        self.assertIn('GlobalStates.searchOpen = !GlobalStates.searchOpen', dock)
        states = (ITEM / 'qml/inir/GlobalStates.qml').read_text()
        self.assertRegex(states, r'onSearchOpenChanged:\s*\{\s*'
                                 r'if \(!root\.searchOpen \|\| RyokuRuntime\.ownLauncher\) return\s+'
                                 r'root\.searchOpen = false\s+'
                                 r'Ryoku\.ShellState\.requestSurfaceActive\("launcher", root\.focusedScreen')
        self.assertIn('else Ryoku.ShellState.closeSurface("launcher", "")', bar)

    def test_icons_use_platform_fallback_resolution(self):
        source = (ITEM / "qml/inir/services/AppSearch.qml").read_text()
        self.assertIn("Ryoku.Icons.path(iconNameOrPath, fallback)", source)

    def test_contribution_ids_stay_compatible(self):
        provides = tomllib.loads((ITEM / 'item.toml').read_text())['provides']
        self.assertEqual([x['id'] for x in provides['dock']], ['shima'])
        self.assertEqual([x['id'] for x in provides['launcher']], ['spotlight'])
        self.assertEqual([x['id'] for x in provides['desktopWidgets']], ['inir'])

    def test_widget_pieces_and_their_calls_exist(self):
        # Shima 3.0.0 called four widget files it never shipped, and members of these singletons that did not exist.
        qml = ITEM / 'qml'
        widgets = qml / 'inir/modules/shared/background/widgets'
        for line in (widgets / 'qmldir').read_text().splitlines()[1:]:
            if line.strip() and not line.startswith('#'):
                self.assertTrue((widgets / line.split()[-1]).is_file(), line)
        owners = {
            'DesktopWidgetOptions': widgets / 'DesktopWidgetOptions.qml',
            'DesktopWidgetLook': widgets / 'DesktopWidgetLook.qml',
            'DesktopWidgetDesign': widgets / 'DesktopWidgetDesign.qml',
            'DesktopWidgetLayout': qml / 'inir/services/DesktopWidgetLayout.qml',
            'WorldClock': qml / 'inir/services/WorldClock.qml',
            'Translation': qml / 'inir/services/Translation.qml',
            'IconThemeService': qml / 'inir/services/IconThemeService.qml',
            'MprisController': qml / 'inir/services/MprisController.qml',
        }
        declared = {name: set(re.findall(r'(?:function|signal|property\s+[\w<>.]+)\s+(\w+)', path.read_text()))
                    for name, path in owners.items()}
        pattern = re.compile(r'(?<![\w.])(' + '|'.join(owners) + r')\.([a-z_]\w*)\b(?!\.qml)')
        missing = set()
        for path in qml.rglob('*.qml'):
            for name, member in pattern.findall(path.read_text(errors='ignore')):
                if path != owners[name] and member != 'qml' and member not in declared[name] and not member.endswith('Changed'):
                    missing.add(f'{path.relative_to(ITEM)}: {name}.{member}')
        self.assertEqual(sorted(missing), [])

    def test_widget_editor_reads_members_every_widget_has(self):
        # Shima 3.0.1's widget sheet called upstream member names the ported widget base never had: empty sizes,
        # dead sliders and a Remove that did nothing.
        qml = ITEM / 'qml/inir'
        base = (qml / 'modules/shared/background/widgets/AbstractBackgroundWidget.qml').read_text()
        declared = set(re.findall(r'(?:function|signal|property\s+[\w<>.]+)\s+(\w+)', base
                                  + (qml / 'modules/common/widgets/widgetCanvas/AbstractWidget.qml').read_text()))
        declared |= {'x', 'y', 'width', 'height'}
        # ponytail: upstream outfit extras (hover ring, plate key) the port leaves off; each read is optional-chained.
        declared |= {'editHovered', 'plateOffered', 'platedNow', 'quickControlsOpen', 'setPlate'}
        placement = (qml / 'modules/shared/background/widgets/WidgetPlacement.qml').read_text()
        zones = set(re.findall(r'(?:function|property\s+[\w<>.]+)\s+(\w+)', placement))
        editors = [*(qml / 'modules/iris/widgets/sheet').glob('*.qml'), *(qml / 'modules/iris/edit').glob('*.qml'),
                   qml / 'modules/iris/widgets/IrisWidgetControls.qml']
        missing = set()
        for path in editors:
            text = path.read_text()
            for member in re.findall(r'(?<!\w)(?:widget|drawer)\??\.(\w+)', text):
                if member not in declared:
                    missing.add(f'{path.name}: {member}')
            for member in re.findall(r'widget\??\.placement\??\.(\w+)', text):
                if member not in zones:
                    missing.add(f'{path.name}: placement.{member}')
        self.assertEqual(sorted(missing), [])

    def test_island_modules_and_saved_state_exist(self):
        qml = ITEM / 'qml/inir'
        built = set(re.findall(r'^\s*(\w+):', (qml / 'services/CustomWidgets.qml').read_text(), re.M))
        module = (qml / 'modules/iris/bar/IrisCustomModule.qml').read_text()
        self.assertEqual(sorted(set(re.findall(r'root\.entry\??\.(\w+)', module)) - built), [])
        options = (qml / 'modules/iris/settings/IrisOptions.qml').read_text()
        # A bundle choice's null leaves that key alone, so it must not have to match for the choice to show as current.
        self.assertIn('value === null || String(value) === now[index]', options)
        states = set(re.findall(r'property\s+[\w<>.]+\s+(\w+)', (qml / 'modules/common/Persistent.qml').read_text()))
        missing = set()
        for path in qml.rglob('*.qml'):
            for key in re.findall(r'Persistent\.states\.(\w+)', path.read_text(errors='ignore')):
                if key not in states:
                    missing.add(f'{path.relative_to(ITEM)}: {key}')
        self.assertEqual(sorted(missing), [])

    def test_game_mode_switches_have_readers(self):
        # ryoku#1171: "Hold notifications" and "Hide reload notices" fed GameMode properties nothing read,
        # so the switches did nothing. Every gameMode switch in IrisOptions must reach a reader of its value.
        qml = ITEM / 'qml/inir'
        options = (qml / 'modules/iris/settings/IrisOptions.qml').read_text()
        keys = re.findall(r'path: "gameMode\.(\w+)"', options)
        self.assertIn('suppressNotifications', keys)
        missing = []
        for key in keys:
            read = re.compile(r'(?:gameMode|GameMode)\??\.' + key + r'\b')
            internal = re.compile(r'root\.' + key + r'\b')
            declaration = re.compile(r'property\s+bool\s+' + key + r'\s*:')
            readers = []
            for path in qml.rglob('*.qml'):
                if path.name == 'IrisOptions.qml':
                    continue
                for line in path.read_text(errors='ignore').splitlines():
                    # The declaration's own config read is not a consumer of the value.
                    if path.name == 'GameMode.qml' and declaration.search(line):
                        continue
                    if read.search(line) or (path.name == 'GameMode.qml' and internal.search(line)):
                        readers.append(path.name)
                        break
            if not readers:
                missing.append(key)
        self.assertEqual(missing, [])
        # The island must honour the hold switch and manual game mode, and always yield over
        # fullscreen to the popup: it must not read the popup's iris.notifications.fullscreen switch.
        banners = (qml / 'modules/iris/notificationPopup/IrisBanners.qml').read_text()
        hold = banners.split('fullscreenHere:')[1].split('readonly property bool present:')[0]
        self.assertIn('GameMode.suppressNotifications', hold)
        self.assertIn('GameMode.active', hold)
        self.assertNotIn('options?.fullscreen', hold)
        # The standalone popup shows banners over fullscreen, so the hold must reach it too.
        panels = (qml / 'modules/iris/ShellIrisPanelsImpl.qml').read_text()
        popup = panels.split('identifier: "irisNotificationPopup"')[1].split('component:')[0]
        self.assertIn('GameMode.suppressNotifications', popup)
        self.assertIn('GameMode.active', popup)

class RyokuLines(unittest.TestCase):
    # The few lines of Ryoku's in services that are otherwise upstream's: a merge must not lose them.
    KEPT = {
        'GlobalActions.qml': ['["ryoku-shell", "lock"]', '["ryoku-cmd-ryoshot"]', '["ryoku-cmd-color-picker"]',
                              '["ryoku-shell", "hub", "open"]'],
        'AppSearch.qml': ['["ryoku-app", "terminal", "--", ...command]'],
        'AppLauncher.qml': ['defaultCommand: "ryoku-app browser"'],
        'BluetoothStatus.qml': ['"ryoku-bluetooth-power"'],
        'GameMode.qml': ['property bool controlNiriAnimations: false', 'if (root.controlNiriAnimations && CompositorService.niriNative)'],
        'Updates.qml': ['dnf -q repoquery --upgrades'],
    }

    def test_ryoku_lines_stand(self):
        services = ITEM / 'qml/inir/services'
        for name, lines in self.KEPT.items():
            source = (services / name).read_text()
            for line in lines:
                self.assertIn(line, source, name)

    def test_no_dead_rows_and_no_upstream_name_in_notifications(self):
        services = ITEM / 'qml/inir/services'
        actions = (services / 'GlobalActions.qml').read_text()
        for dead in ('id: "accent-color"', 'id: "random-wallpaper"', 'Style: iNiR'):
            self.assertNotIn(dead, actions)
        for path in services.rglob('*.qml'):
            self.assertNotRegex(path.read_text(), r'"-a",\s*"iNiR"', path.name)

    def test_every_shortcut_command_names_a_call_that_exists(self):
        calls = {}
        for source in (ITEM / 'qml').rglob('*.qml'):
            text = source.read_text()
            for match in re.finditer(r'target:\s*"([\w-]+)"', text):
                # A file's targets share its functions: enough to catch a verb that is gone.
                calls.setdefault(match[1], set()).update(re.findall(r'function (\w+)\(', text))
        ledger = json.loads((ITEM / 'data/keybindings.json').read_text())
        for row in ledger['bindings']:
            command = row['command']
            if row['status'] == 'ported' and 'call' in command:
                words = command[command.index('call') + 1:]
                self.assertIn(words[1], calls.get(words[0], ()), command)


if __name__ == '__main__': unittest.main()
