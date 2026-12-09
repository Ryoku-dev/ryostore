pragma Singleton
import QtQuick

// Quickshell-free I18n loader for qylock themes (compatible with both the
// in-session Quickshell lock and the SDDM greeter). Reads Ryoku's shipped
// locale catalog from /usr/share/ryoku/i18n and augments macOS-lock labels
// with clean built-in translations so every prompt reads naturally.
QtObject {
    id: i18n

    property string catalogDir: "/usr/share/ryoku/i18n"

    function _read(path) {
        var xhr = new XMLHttpRequest();
        try {
            xhr.open("GET", "file://" + path, false);
            xhr.send();
            if (xhr.status === 200 || xhr.status === 0)
                return xhr.responseText;
        } catch (e) {}
        return "";
    }

    readonly property var langs: {
        try {
            var t = i18n._read(i18n.catalogDir + "/langs.json");
            return t ? ((JSON.parse(t) || {}).languages || []) : [];
        } catch (e) {
            return [];
        }
    }

    readonly property var names: {
        var m = {};
        for (var i = 0; i < i18n.langs.length; i++) {
            var l = i18n.langs[i];
            m[l.code] = l.code;
            m[l.name] = l.code;
            m[l.native] = l.code;
        }
        return m;
    }

    readonly property string lang: {
        var n = Qt.locale().name;
        if (i18n.names[n])
            return i18n.names[n];
        var base = n.split("_")[0];
        return i18n.names[base] || "en";
    }

    readonly property bool rtl: {
        for (var i = 0; i < i18n.langs.length; i++)
            if (i18n.langs[i].code === i18n.lang)
                return i18n.langs[i].dir === "rtl";
        return false;
    }
    readonly property int dir: i18n.rtl ? Qt.RightToLeft : Qt.LeftToRight

    readonly property var localFallbacks: ({
        "pt_BR": {
            "Enter Password": "Digite a senha",
            "Touch Sensor or Enter Password": "Toque no sensor ou digite a senha",
            "Touch Key or Enter Password": "Toque na chave ou digite a senha",
            "Security Key PIN": "PIN da chave de segurança",
            "Touch your security key": "Toque na sua chave de segurança",
            "Use Password": "Usar senha",
            "Use Security Key": "Usar chave de segurança",
            "Incorrect password": "Senha incorreta",
            "Caps Lock is on": "Caps Lock ativado",
            "Shut Down": "Desligar",
            "Restart": "Reiniciar",
            "Sleep": "Suspender",
            "Confirm?": "Confirmar?",
            "Layout": "Layout",
            "Session": "Sessão",
            "Press Enter to unlock": "Pressione Enter para desbloquear"
        },
        "pt": {
            "Enter Password": "Introduzir palavra-passe",
            "Touch Sensor or Enter Password": "Toque no sensor ou introduza a palavra-passe",
            "Touch Key or Enter Password": "Toque na chave ou introduza a palavra-passe",
            "Security Key PIN": "PIN da chave de segurança",
            "Touch your security key": "Toque na sua chave de segurança",
            "Use Password": "Usar palavra-passe",
            "Use Security Key": "Usar chave de segurança",
            "Incorrect password": "Palavra-passe incorreta",
            "Caps Lock is on": "Caps Lock ativado",
            "Shut Down": "Desligar",
            "Restart": "Reiniciar",
            "Sleep": "Suspender",
            "Confirm?": "Confirmar?",
            "Layout": "Teclado",
            "Session": "Sessão",
            "Press Enter to unlock": "Prima Enter para desbloquear"
        },
        "es": {
            "Enter Password": "Introduce la contraseña",
            "Touch Sensor or Enter Password": "Toca el sensor o introduce la contraseña",
            "Touch Key or Enter Password": "Toca la llave o introduce la contraseña",
            "Security Key PIN": "PIN de la llave de seguridad",
            "Touch your security key": "Toca tu llave de seguridad",
            "Use Password": "Usar contraseña",
            "Use Security Key": "Usar llave de seguridad",
            "Incorrect password": "Contraseña incorrecta",
            "Caps Lock is on": "Bloq Mayús activado",
            "Shut Down": "Apagar",
            "Restart": "Reiniciar",
            "Sleep": "Suspender",
            "Confirm?": "¿Confirmar?",
            "Layout": "Distribución",
            "Session": "Sesión",
            "Press Enter to unlock": "Pulsa Intro para desbloquear"
        }
    })

    readonly property var map: {
        if (i18n.lang === "en")
            return ({});
        try {
            var t = i18n._read(i18n.catalogDir + "/" + i18n.lang + ".json");
            return t ? (JSON.parse(t) || {}) : ({});
        } catch (e) {
            return ({});
        }
    }

    function tr(s) {
        if (s === undefined || s === null || s === "")
            return s;
        var key = "" + s;
        var loc = i18n.localFallbacks[i18n.lang] || i18n.localFallbacks[i18n.lang.split("_")[0]];
        if (loc && loc[key] !== undefined)
            return loc[key];
        var v = i18n.map[key];
        return v === undefined ? key : v;
    }
}
