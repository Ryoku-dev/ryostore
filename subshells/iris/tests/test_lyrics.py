#!/usr/bin/env python3
"""The song an upload's name stands for, and what is refused. No network: the service's answers are written here."""
import contextlib
import importlib.util
import io
import json
import unittest
import urllib.parse
from pathlib import Path
from unittest import mock

SCRIPT = Path(__file__).resolve().parents[1] / 'qml/inir/scripts/lyrics/lyrics.py'
spec = importlib.util.spec_from_file_location('shima_lyrics', SCRIPT)
lyrics = importlib.util.module_from_spec(spec)
spec.loader.exec_module(lyrics)

SONGS = [('Creep', 'Radiohead', 238), ('Creep', 'Postmodern Jukebox', 238), ('Creep (Live)', 'Radiohead', 239),
         ('One - Two', 'Artist', 200), ('Song', 'Artist', 180), ('Song (Live)', 'Artist', 180), ('Two', 'One', 200),
         ('Everything - Live', 'Radiohead', 250), ('Molasses (slowed)', 'Treacle', 180)]


class Lyrics(unittest.TestCase):
    def ask(self, title, artist, length, album=''):
        self.asked = []

        def answer(url):
            query = {k: v[0] for k, v in urllib.parse.parse_qs(urllib.parse.urlsplit(url).query).items()}
            self.asked.append(query)
            words = set(lyrics.normalize(' '.join(v for k, v in query.items() if k not in ('duration', 'album_name'))).split())
            # as loose as the real search: any shared word is an answer
            return [{'trackName': t, 'artistName': a, 'duration': d, 'syncedLyrics': f'[00:01.00]{t} by {a}'}
                    for t, a, d in SONGS if words & set(lyrics.normalize(f'{t} {a}').split())]

        out = io.StringIO()
        with mock.patch.object(lyrics, 'get_json', answer), mock.patch.object(lyrics.time, 'sleep'), \
                mock.patch.object(lyrics.sys, 'argv', ['lyrics', title, artist, album, str(length), '7']), \
                contextlib.redirect_stdout(out):
            lyrics.main()
        reply = json.loads(out.getvalue())
        return reply['lines'][0]['text'] if reply['status'] == 'ok' else reply['status']

    def test_an_upload_finds_its_song(self):
        for title, channel in (('Radiohead - Creep (Lyrics)', 'LyricsZone'), ('Radiohead - Creep [Official Video] | HD', 'SongVault'),
                               ('Radiohead – Creep (Official Audio)', 'RadioheadVEVO'), ('Creep (Official Video)', 'Radiohead - Topic')):
            with self.subTest(title):
                self.assertEqual(self.ask(title, channel, 239), 'Creep by Radiohead')

    def test_the_name_as_given_goes_first_and_alone_when_it_is_found(self):
        self.assertEqual(self.ask('Creep', 'Radiohead', 238), 'Creep by Radiohead')
        self.assertEqual(self.asked, [{'track_name': 'Creep', 'artist_name': 'Radiohead'}])

    def test_a_dash_or_brackets_of_the_song_stay(self):
        for given, wanted in ((('Song (Live)', 'Artist', ''), ('Song (Live)', 'Artist')),
                              (('Song (Live Video)', 'Artist', ''), ('Song (Live Video)', 'Artist')),
                              (('Artist - One - Two', 'Artist', ''), ('One - Two', 'Artist')),
                              (('Artist - One - Two', 'somebody', ''), ('One - Two', 'Artist')),
                              (('One - Two', 'Artist', 'Album'), ('One - Two', 'Artist')),
                              (('One - Two', 'Artist - Topic', ''), ('One - Two', 'Artist')),
                              (('Video Games', 'Lana Del Rey', ''), ('Video Games', 'Lana Del Rey')),
                              (('Lana Del Rey - Video Games', 'LanaDelReyVEVO', ''), ('Video Games', 'Lana Del Rey')),
                              (('The Buggles - Video Killed The Radio Star (Official Music Video)', 'MusicWorld', ''),
                               ('Video Killed The Radio Star', 'The Buggles')),
                              (('Radiohead - Creep - Official Music Video', 'SongVault', ''), ('Creep', 'Radiohead')),
                              (('Song (feat. Other)', 'Artist', ''), ('Song', 'Artist'))):
            with self.subTest(given):
                self.assertEqual(lyrics.upload_name(*given), wanted)
        self.assertEqual(self.ask('Artist - One - Two', 'somebody', 200), 'One - Two by Artist')

    def test_another_speed_gets_no_times(self):
        for title in ('Radiohead - Creep (slowed + reverb)', 'Creep (Slowed)', 'Creep sped up', 'Nightcore - Creep'):
            for channel in ('Radiohead', 'LyricsZone'):
                with self.subTest(title, channel=channel):
                    self.assertEqual(self.ask(title, channel, 238), 'not_found')

        self.assertEqual(self.ask('Molasses', 'Treacle', 180), 'not_found')
        self.assertEqual(self.ask('Molasses (slowed)', 'Treacle', 180), 'Molasses (slowed) by Treacle')

    def test_a_wrong_artist_or_length_is_refused(self):
        self.assertEqual(self.ask('Somebody Else - Creep (Lyrics)', 'LyricsZone', 238), 'not_found')
        self.assertEqual(self.ask('Radiohead - Creep (Lyrics)', 'LyricsZone', 300), 'not_found')


if __name__ == '__main__':
    unittest.main()
