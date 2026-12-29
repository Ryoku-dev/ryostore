.pragma library
// Upstream's words for a program Ryoku has a part of its own for. Each becomes a text upstream has translated, so it
// reads right in every language; the two sentences only the settings show stay English.
var words = {
    "EasyEffects": "Equalizer",
    "EasyEffects Equalizer": "Equalizer",
    "EasyEffects | Right-click to configure": "Equalizer",
    "EasyEffects output • %1": "%1",
    "Toggle EasyEffects": "Equalizer",
    "Enable or disable audio effects": "Ryoku's 10-band equalizer",
    "Enable EasyEffects": "Equalizer",
    "Disable EasyEffects": "Equalizer",
    "Load or unload the native 10-band EasyEffects equalizer integration": "Ryoku's 10-band equalizer",
    "Load the native 10-band EasyEffects equalizer and its shell integration. Disabled means the equalizer panel and IPC owner are not constructed.": "Ryoku's 10-band equalizer. Off, Material shows no button and no panel for it."
}

// Sentences Ryoku says differently, by language. A language that is missing here keeps upstream's own.
var spoken = {
    "de": {
        "Music moves an edge wave or the frame.": "Musik bewegt den Rahmen oder eine sanfte Welle auf dem Hintergrundbild.",
        "The edge wave or the frame itself.": "Der Rahmen ist über den Fenstern zu sehen. Die Welle ist ein sanftes Leuchten auf dem Hintergrundbild, hinter den Fenstern."
    },
    "es": {
        "Music moves an edge wave or the frame.": "La música mueve el marco, o una onda suave sobre el fondo de pantalla.",
        "The edge wave or the frame itself.": "El marco se ve por encima de las ventanas. La onda es un brillo suave en el fondo de pantalla, detrás de las ventanas."
    },
    "fr": {
        "Music moves an edge wave or the frame.": "La musique anime le cadre, ou une vague douce sur le fond d'écran.",
        "The edge wave or the frame itself.": "Le cadre se voit par-dessus les fenêtres. La vague est une lueur douce sur le fond d'écran, derrière les fenêtres."
    },
    "it": {
        "Music moves an edge wave or the frame.": "La musica muove la cornice, o un'onda leggera sullo sfondo.",
        "The edge wave or the frame itself.": "La cornice si vede sopra le finestre. L'onda è un bagliore tenue sullo sfondo, dietro le finestre."
    },
    "pt": {
        "Music moves an edge wave or the frame.": "A música move a moldura, ou uma onda suave no papel de parede.",
        "The edge wave or the frame itself.": "A moldura aparece sobre as janelas. A onda é um brilho suave no papel de parede, atrás das janelas."
    },
    "ru": {
        "Music moves an edge wave or the frame.": "Музыка двигает рамку или мягкую волну на обоях.",
        "The edge wave or the frame itself.": "Рамка видна поверх окон. Волна: мягкое свечение на обоях, за окнами."
    },
    "uk": {
        "Music moves an edge wave or the frame.": "Музика рухає рамку або м'яку хвилю на шпалерах.",
        "The edge wave or the frame itself.": "Рамку видно поверх вікон. Хвиля: м'яке сяйво на шпалерах, за вікнами."
    },
    "tr": {
        "Music moves an edge wave or the frame.": "Müzik çerçeveyi ya da duvar kâğıdındaki yumuşak bir dalgayı hareket ettirir.",
        "The edge wave or the frame itself.": "Çerçeve pencerelerin üstünde görünür. Dalga, duvar kâğıdında, pencerelerin arkasında yumuşak bir ışıltıdır."
    },
    "id": {
        "Music moves an edge wave or the frame.": "Musik menggerakkan bingkai, atau gelombang lembut di wallpaper.",
        "The edge wave or the frame itself.": "Bingkai terlihat di atas jendela. Gelombang adalah cahaya lembut di wallpaper, di belakang jendela."
    },
    "vi": {
        "Music moves an edge wave or the frame.": "Nhạc làm chuyển động khung, hoặc một làn sóng nhẹ trên hình nền.",
        "The edge wave or the frame itself.": "Khung hiện phía trên các cửa sổ. Sóng là ánh sáng dịu trên hình nền, phía sau các cửa sổ."
    },
    "zh": {
        "Music moves an edge wave or the frame.": "音乐驱动边框，或壁纸上的柔和波浪。",
        "The edge wave or the frame itself.": "边框显示在窗口上方。波浪是壁纸上的柔和光晕，位于窗口后面。"
    },
    "ja": {
        "Music moves an edge wave or the frame.": "音楽でフレーム、または壁紙の上のやわらかな波が動きます。",
        "The edge wave or the frame itself.": "フレームはウィンドウの手前に表示されます。波は壁紙の上のやわらかな光で、ウィンドウの後ろに隠れます。"
    },
    "ko": {
        "Music moves an edge wave or the frame.": "음악이 프레임이나 배경화면 위의 은은한 물결을 움직입니다.",
        "The edge wave or the frame itself.": "프레임은 창 위에 보입니다. 물결은 배경화면에 비치는 은은한 빛이며 창 뒤에 있습니다."
    },
    "hi": {
        "Music moves an edge wave or the frame.": "संगीत फ़्रेम को, या वॉलपेपर पर एक हल्की लहर को चलाता है।",
        "The edge wave or the frame itself.": "फ़्रेम विंडो के ऊपर दिखता है। लहर वॉलपेपर पर एक हल्की चमक है, जो विंडो के पीछे रहती है।"
    },
    "ar": {
        "Music moves an edge wave or the frame.": "تحرّك الموسيقى الإطار، أو موجة ناعمة على الخلفية.",
        "The edge wave or the frame itself.": "يظهر الإطار فوق النوافذ. أما الموجة فهي توهّج ناعم على الخلفية، خلف النوافذ."
    },
    "he": {
        "Music moves an edge wave or the frame.": "המוזיקה מניעה את המסגרת, או גל רך על הטפט.",
        "The edge wave or the frame itself.": "המסגרת נראית מעל החלונות. הגל הוא זוהר רך על הטפט, מאחורי החלונות."
    },
    "en": {
        "Music moves an edge wave or the frame.": "Music moves the frame, or a soft wave on the wallpaper.",
        "The edge wave or the frame itself.": "The frame shows over your windows. The wave is a soft glow on the wallpaper, behind them."
    }
}

function own(text, locale) {
    var said = (spoken[String(locale || "en").split(/[_.@-]/)[0]] || {})[text]
    return said || (words.hasOwnProperty(text) ? words[text] : text)
}
