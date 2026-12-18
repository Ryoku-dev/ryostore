pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Ryoku.Ui.Singletons as RyokuUi

QtObject {
    id: root

    readonly property string languageCode: RyokuUi.I18n.lang
    readonly property var allAvailableLanguages: RyokuUi.I18n.langs.map(language => language.code)
    readonly property var locale: {
        const language = RyokuUi.I18n.langs.find(entry => entry.code === root.languageCode)
        const localeName = String(language?.locale ?? root.languageCode).split(".")[0]
        return Qt.locale(localeName)
    }

    // Ryoku's catalogue can change after the language code has already switched.
    readonly property var catalogue: {
        RyokuUi.I18n.tr("")
        return ({})
    }

    function languageDisplayName(code: string): string {
        const language = RyokuUi.I18n.langs.find(entry => entry.code === code)
        return language?.native || language?.name || code
    }

    function tr(text) {
        return RyokuUi.I18n.tr(text)
    }
}
