#!/usr/bin/env python3
"""Fetch synchronized lyrics from LRCLIB."""

from __future__ import annotations

import json
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

API = "https://lrclib.net/api"
TIMEOUT = 12
REQUEST_DELAY = 0.25
USER_AGENT = "iNiR/2.32.0 (https://github.com/snowarch/inir)"

# An upload dresses the song up: "Artist - Song (Official Video)" on somebody's channel. An altered speed
# never follows the original's times, and a live take or a cover is another recording.
SPEED = re.compile(r"\b(slowed|reverb(ed)?|nightcore|daycore|8d|spedup|(sped|speed) up)\b")
DRESS = re.compile(r"\b(official|video|audio|lyrics?|visuali[sz]er|m ?v|hd|hq|4k|remaster(ed)?|explicit|letra|coded)\b"
                   r"|^(feat|ft|featuring|prod)\b")
# After a plain dash only a tail of nothing else goes: "Video Games" is a song.
TAIL = re.compile(r"(official|music|original|video|audio|lyrics?|visuali[sz]er|mv|m v|hd|hq|4k|remaster(ed)?|\d{4}|explicit"
                  r"|letra| )+")
OTHER = re.compile(r"\b(live|remix|cover|acoustic|karaoke|instrumental)\b")
BRACKETS = re.compile(r"\([^()]*\)|\[[^\[\]]*\]|【[^【】]*】")
DASH = re.compile(r" [-–—] ")
UPLOAD_SLACK = 10  # seconds

STAMP = re.compile(r"\[(\d{1,3}):(\d{2}(?:[.:]\d{1,3})?)\]")


def emit(payload: dict, request_id: str = "") -> None:
    if request_id:
        payload["requestId"] = request_id
    sys.stdout.write(json.dumps(payload, ensure_ascii=False) + "\n")
    sys.stdout.flush()


def get_json(url: str):
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    try:
        response = urllib.request.urlopen(request, timeout=TIMEOUT)
    except urllib.error.HTTPError as exc:
        if exc.code != 429:
            raise
        retry_after = float(exc.headers.get("Retry-After", "1"))
        time.sleep(max(0, retry_after))
        response = urllib.request.urlopen(request, timeout=TIMEOUT)
    with response:
        return json.loads(response.read().decode("utf-8", "replace"))


def parse_lrc(lrc: str) -> list:
    out = []
    for raw in lrc.splitlines():
        stamps = list(STAMP.finditer(raw))
        if not stamps:
            continue
        text = raw[stamps[-1].end():].strip()
        for stamp in stamps:
            minutes = int(stamp.group(1))
            seconds = float(stamp.group(2).replace(":", "."))
            out.append({"t": round(minutes * 60 + seconds, 3), "text": text})
    out.sort(key=lambda line: line["t"])
    return out


def normalize(value: str) -> str:
    return re.sub(r"[^\w\s]", " ", (value or "").lower()).strip()


def looks_like(candidate: dict, title: str, artist: str) -> bool:
    if not candidate.get("syncedLyrics"):
        return False
    if bool(SPEED.search(normalize(title))) != bool(SPEED.search(normalize(candidate.get("trackName", "")))):
        return False

    def overlaps(wanted: str, got: str) -> bool:
        wanted, got = normalize(wanted), normalize(got)
        if not wanted or not got:
            return False
        if wanted in got or got in wanted:
            return True
        wanted_words = {w for w in wanted.split() if len(w) > 3}
        return bool(wanted_words & set(got.split()))

    return (overlaps(title, candidate.get("trackName", ""))
            and overlaps(artist, candidate.get("artistName", "")))


def squash(value: str) -> str:
    return re.sub(r"[\W_]", "", (value or "").lower())


def undress(title: str) -> str:
    def dress(text: str) -> bool:
        text = normalize(text)
        return bool(DRESS.search(text)) and not OTHER.search(text)

    title = BRACKETS.sub(lambda part: " " if dress(part.group()) else part.group(), title)
    title = " ".join(title.split())
    while True:
        head, mark, tail = re.match(r"(?:(.*)( [-–—|] | // ))?(.*)", title).groups()
        if not head or not (dress(tail) if mark in (" |", " // ") else TAIL.fullmatch(normalize(tail))):
            break
        title = head.strip()
    return re.split(r" (?:feat|ft|featuring)\.? ", title, maxsplit=1, flags=re.I)[0]


def upload_name(title: str, artist: str, album: str) -> tuple:
    """The song and the artist an upload's name and channel stand for."""
    channel = re.sub(r"( - topic|vevo)$", "", artist, flags=re.I).strip() or artist
    title = undress(title) or title
    parts = DASH.split(title, maxsplit=1)
    if len(parts) == 2 and all(part.strip() for part in parts):
        theirs = squash(parts[0]) == squash(channel)
        # A song from a catalogue has an album, and a Topic channel is the artist's own: their dash is the song's.
        if theirs or not (album or artist.lower().endswith(" - topic")):
            return parts[1].strip(), parts[0].strip()
    return title, channel


def find_lyrics(title: str, artist: str, album: str, duration, upload: bool = False) -> list:
    q = urllib.parse.quote

    attempts = []
    if album and duration:
        attempts.append(
            "%s/get?track_name=%s&artist_name=%s&album_name=%s&duration=%d"
            % (API, q(title), q(artist), q(album), int(duration))
        )
    attempts.extend([
        "%s/search?track_name=%s&artist_name=%s" % (API, q(title), q(artist)),
        "%s/search?q=%s" % (API, q("%s %s" % (title, artist))),
    ])

    had_response = False
    last_error = None
    for index, url in enumerate(attempts):
        if index > 0:
            time.sleep(REQUEST_DELAY)
        try:
            payload = get_json(url)
            had_response = True
        except (urllib.error.URLError, ValueError, OSError) as exc:
            last_error = exc
            continue

        candidates = payload if isinstance(payload, list) else [payload]
        if upload:
            # A guessed name takes only the same song at the same length, the closest first.
            wanted = float(duration or 0)

            def off(candidate) -> float:
                return abs(float(candidate.get("duration") or 0) - wanted) if wanted else 0

            candidates = sorted((c for c in candidates if isinstance(c, dict) and off(c) <= UPLOAD_SLACK
                                 and squash(undress(c.get("trackName") or "")) == squash(title)), key=off)
        for candidate in candidates:
            if not isinstance(candidate, dict):
                continue
            if not looks_like(candidate, title, artist):
                continue
            lines = parse_lrc(candidate.get("syncedLyrics") or "")
            if lines:
                return lines

    if not had_response and last_error is not None:
        raise last_error
    return []


def main() -> None:
    args = sys.argv[1:]
    title = args[0].strip() if len(args) > 0 else ""
    artist = args[1].strip() if len(args) > 1 else ""
    album = args[2].strip() if len(args) > 2 else ""
    request_id = args[4].strip() if len(args) > 4 else ""

    if not title or not artist:
        emit({"status": "no_info"}, request_id)
        return

    try:
        duration = float(args[3]) if len(args) > 3 and args[3] else None
    except ValueError:
        duration = None

    try:
        lines = find_lyrics(title, artist, album, duration)
        name = upload_name(title, artist, album)
        if not lines and name != (title, artist) and not SPEED.search(normalize(title)):
            time.sleep(REQUEST_DELAY)
            lines = find_lyrics(*name, album, duration, upload=True)
    except Exception as exc:
        emit({"status": "error", "message": str(exc)}, request_id)
        return

    emit({"status": "ok", "lines": lines} if lines else {"status": "not_found"}, request_id)


if __name__ == "__main__":
    main()
