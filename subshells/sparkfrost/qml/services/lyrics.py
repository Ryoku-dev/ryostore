#!/usr/bin/env python3
"""The words of one song, as JSON on one line.

    lyrics.py get <cache dir> <own dir> <file or ""> <seconds>
                  <video title or ""> <channel> <title> <artist> ...
    lyrics.py read <the same>
    lyrics.py clear <cache dir>

Looks beside the song's own file, then in <own dir> ("Artist - Title.lrc"),
then in the cache, and only then asks lrclib.net, which is given the title
and the artist and nothing else. More title/artist pairs can follow; they are
tried in turn. For a video on YouTube that lrclib does not know, the video's
own captions, when yt-dlp is installed. Answers {"kind": "synced" | "plain" |
"instrumental" | "none" | "offline", "lines": [[ms, text, marks], ...], "from":
"file" | "web" | "captions" | "heard" | "seen"}; "heard" are the captions YouTube
wrote by listening, which mishear. With "more" in the answer, "read" may give
better ones: read off the pictures of the video ("seen"), or lrclib's, set in
time by them. Marks, when a line has them, say when each word
is sung: [[begins, ends, letters by then], ...], from the line's own moment.
"""

import bisect
import concurrent.futures
import difflib
import hashlib
import http.client
import json
import os
import re
import shutil
import signal
import statistics
import subprocess
import sys
import tempfile
import time
import unicodedata
import urllib.parse
import urllib.request

KEEP = 300
STAMP = re.compile(r"\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]")


def parse(text):
    """LRC text as sorted [ms, words]; words without times come out as plain."""
    timed, plain, shift = [], [], 0
    for raw in str(text or "").replace("\r", "").split("\n"):
        line = raw.strip()
        tag = re.match(r"^\[offset:\s*([+-]?\d+)\s*\]$", line, re.I)
        if tag:
            shift = int(tag.group(1))
            continue
        if re.match(r"^\[[a-z#]+:.*\]$", line, re.I):
            continue
        marks = STAMP.findall(line)
        words = re.sub(r"<\d+:\d+(?:\.\d+)?>", "", STAMP.sub("", line)).strip()[:300]
        if marks:
            for m, s, f in marks:
                timed.append([max(0, (int(m) * 60 + int(s)) * 1000 + int((f + "000")[:3] if f else 0) - shift), words])
        else:
            plain.append(words)
    if timed:
        timed.sort(key=lambda x: x[0])
        return "synced", timed[:600]
    while plain and not plain[0]:
        plain.pop(0)
    while plain and not plain[-1]:
        plain.pop()
    return ("plain", [[-1, w] for w in plain[:600]]) if plain else ("none", [])


def flat(text):
    text = unicodedata.normalize("NFKD", str(text or "")).casefold()
    return " ".join(re.sub(r"[^\w]+", " ", "".join(c for c in text if not unicodedata.combining(c))).split())


def same_song(hit, title, artist):
    a, b = flat(hit.get("trackName")), flat(title)
    if not a or not b or not (a == b or a in b or b in a):
        return False
    mine, theirs = set(flat(artist).split()), set(flat(hit.get("artistName")).split())
    # "TaylorSwiftVEVO" is one word.
    return not mine or bool(mine & theirs) or "".join(flat(artist).split()) == "".join(flat(hit.get("artistName")).split())


def choose(hits, title, artist, seconds):
    """The words that fit: timed ones only from a recording as long as this."""
    good = [h for h in hits if isinstance(h, dict) and same_song(h, title, artist)]

    def off(h):
        try:
            return abs(float(h.get("duration") or 0) - seconds) if seconds > 0 else 0
        except (TypeError, ValueError):
            return abs(seconds)

    # An exact title before one that only holds it.
    good.sort(key=lambda h: (flat(h.get("trackName")) != flat(title), off(h)))
    for h in good:
        if h.get("syncedLyrics") and off(h) <= 4:
            kind, lines = parse(h["syncedLyrics"])
            if kind == "synced":
                return {"kind": kind, "lines": lines, "off": off(h)}
    # Timed for another cut: the words are right, the times may be found.
    far = next((lines for kind, lines in (parse(h["syncedLyrics"]) for h in good if h.get("syncedLyrics")) if kind == "synced"), None)
    for h in good:
        text = h.get("plainLyrics") or STAMP.sub("", h.get("syncedLyrics") or "")
        kind, lines = parse(text)
        if lines:
            return {"kind": "plain", "lines": [[-1, w] for _, w in lines], "far": far}
    if any(h.get("instrumental") and off(h) <= 4 for h in good):
        return {"kind": "instrumental", "lines": []}
    return None


def ask(title, artist):
    query = {"track_name": title}
    if artist:
        query["artist_name"] = artist
    request = urllib.request.Request("https://lrclib.net/api/search?" + urllib.parse.urlencode(query), headers={"User-Agent": "lyrics-client/1.0"})
    with urllib.request.urlopen(request, timeout=9) as answer:
        return json.loads(answer.read(4_000_000))


def tool(*args, saves=False):
    # Never through a shell, never with your own yt-dlp settings.
    done = subprocess.run(["yt-dlp", "--ignore-config", "--no-warnings", *([] if saves else ["--skip-download"]), *args], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=60 if saves else 30, check=False)
    return done.stdout.decode("utf-8", "replace")


def the_video(title, channel, seconds):
    """The very video that plays: the same title, the same length."""
    near = []
    for line in tool("--flat-playlist", "-j", "ytsearch5:" + f"{title} {channel}"[:200]).splitlines():
        try:
            hit = json.loads(line)
        except ValueError:
            continue
        if flat(hit.get("title")) == flat(title) and abs(float(hit.get("duration") or 0) - seconds) <= 2 and re.fullmatch(r"[\w-]{11}", str(hit.get("id"))):
            near.append(hit)
    near.sort(key=lambda h: flat(h.get("channel")) != flat(channel))
    return near[0]["id"] if near else ""


def track(video):
    """Captions made by a person before those made by listening."""
    tongue = str(video.get("language") or "").split("-")[0]
    for heard, found in ((False, video.get("subtitles")), (True, video.get("automatic_captions"))):
        names = [n for n in (found or {}) if n != "live_chat"]
        if heard:
            # The rest are translations.
            names = [n for n in names if n.endswith("-orig")] or [n for n in names if tongue and n == tongue]
        elif tongue:
            names = [n for n in names if n.split("-")[0] == tongue]
        names.sort(key=lambda n: (not tongue or n.split("-")[0] != tongue, n.split("-")[0] != "en", n))
        for name in names[:1]:
            for form in found[name]:
                if form.get("ext") == "json3" and re.match(r"https://([\w-]+\.)*youtube\.com/", str(form.get("url"))):
                    return form["url"], heard
    return "", False


def heard_words(raw):
    """[start, end, word] of what YouTube heard: it times every word."""
    found = []
    for event in raw.get("events") or []:
        at, stop = int(event.get("tStartMs") or 0), int(event.get("tStartMs") or 0) + int(event.get("dDurationMs") or 0)
        for seg in event.get("segs") or []:
            # [Music], (applause) and speaker marks are not sung; [ __ ] is bleeped.
            text = re.sub(r"\[\s*__\s*\]", "…", str(seg.get("utf8") or ""))
            text = re.sub(r"\[[^\]]*\]|\([^)]*\)|[♪♫]|>>", " ", text)
            for word in text.split():
                found.append([at + int(seg.get("tOffsetMs") or 0), stop, word[:60]])
    found.sort(key=lambda w: w[0])
    for w, then in zip(found, found[1:] + [None]):
        # A caption stays on after its last word is sung.
        w[1] = max(w[0] + 80, min(w[1], w[0] + 260 + 75 * len(w[2]), then[0] if then else w[1]))
    return found[:6000]


def cut(words, most=34):
    """Words said in one breath, as lines short enough to sing from."""
    if len(" ".join(w[2] for w in words)) <= most or len(words) < 2:
        return [words]
    middle = (len(words) - 1) / 2
    # Where the voice waits the longest, but not a word alone on its line.
    best = max(range(1, len(words)), key=lambda i: min(900, words[i][0] - words[i - 1][0]) - 700 * abs(i - 0.5 - middle) / len(words) - (600 if i == 1 or i == len(words) - 1 else 0))
    return cut(words[:best], most) + cut(words[best:], most)


def line_of(words):
    """[ms, text, [[begins, ends, letters sung by then], ...]], times from ms."""
    text, marks, first = "", [], words[0][0]
    for at, end, word in words:
        text += (" " if text else "") + word
        marks.append([at - first, end - first, len(text)])
    top = text[:1].upper()
    return [first, (top if len(top) == 1 else text[:1]) + text[1:], marks]


def with_rests(lines):
    """An empty line where nobody sings for more than four seconds."""
    out = []
    for line in lines:
        if out:
            end = out[-1][0] + (out[-1][2][-1][1] if len(out[-1]) > 2 else 0)
            if line[0] - end > 4000:
                out.append([end + 400, ""])
        out.append(line)
    return out[:600]


def sung(words):
    breaths = []
    for w in words:
        if breaths and w[0] - breaths[-1][-1][1] < 650:
            breaths[-1].append(w)
        else:
            breaths.append([w])
    return with_rests([line_of(part) for b in breaths for part in cut(b)])


def written(raw):
    """Captions a person made: a line each, with its own end."""
    lines = []
    for event in raw.get("events") or []:
        text = "".join(str(s.get("utf8") or "") for s in event.get("segs") or [])
        text = " ".join(re.sub(r"\[[^\]]*\]|\([^)]*\)|[♪♫]|>>", " ", text).split())[:300]
        if text:
            lines.append([int(event.get("tStartMs") or 0), text, [[0, max(300, int(event.get("dDurationMs") or 0)), len(text)]]])
    lines.sort(key=lambda x: x[0])
    return with_rests(lines)


def bare(word):
    return flat(word).replace(" ", "")


def match(lines, words):
    """Right words from one place, their times from what was heard: both say
    nearly the same, in the same order. None when they do not."""
    mine = [(n, w, bare(w)) for n, line in enumerate(lines) for w in line.split() if bare(w)]
    if len(mine) < 12 or len(words) < 12:
        return None
    same = difflib.SequenceMatcher(None, [m[2] for m in mine], [bare(w[2]) for w in words], autojunk=False)
    at = {b.a + i: words[b.b + i] for b in same.get_matching_blocks() for i in range(b.size)}
    if len(at) < 0.5 * len(mine):
        return None
    known, timed = sorted(at), []
    for i, (n, word, _) in enumerate(mine):
        if i in at:
            timed.append((n, [at[i][0], at[i][1], word]))
            continue
        after = bisect.bisect(known, i)
        lo, hi = known[after - 1] if after else None, known[after] if after < len(known) else None
        if lo is None:
            start = at[hi][0] - 300 * (hi - i)
        elif hi is None:
            start = at[lo][1] + 300 * (i - lo - 1)
        else:
            start = at[lo][1] + (at[hi][0] - at[lo][1]) * (i - lo - 1) / (hi - lo)
        timed.append((n, [max(0, int(start)), max(0, int(start)) + 300, word]))
    rows = {}
    for n, w in timed:
        rows.setdefault(n, []).append(w)
    out, last = [], 0
    for n in sorted(rows):
        for w in rows[n]:
            w[0] = last = max(last, w[0])
            w[1] = max(w[1], w[0] + 80)
        for w, then in zip(rows[n], rows[n][1:]):
            w[1] = max(w[0], min(w[1], then[0]))
        out.append(line_of(rows[n]))
    return with_rests(out)


def moved(lines, words):
    """How far a timed text is from this video: another cut has a longer intro."""
    here = match([x[1] for x in lines], words)
    if not here:
        return None
    texts = {}
    for x in lines:
        texts.setdefault(flat(x[1]), []).append(x[0])
    off = [x[0] - texts[flat(x[1])][0] for x in here if x[1] and len(texts.get(flat(x[1]), [])) == 1]
    if len(off) < 5:
        return None
    middle = statistics.median(off)
    steady = sum(1 for o in off if abs(o - middle) < 500) >= 0.6 * len(off)
    return int(middle) if steady else None


def later(lines, shift):
    return [[max(0, x[0] + shift), x[1]] for x in lines]


def video_captions(name):
    """(raw, heard) or None."""
    url, heard = track(json.loads(tool("--no-playlist", "-J", "https://www.youtube.com/watch?v=" + name) or "{}"))
    if not url:
        return None
    with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"}), timeout=9) as answer:
        return json.loads(answer.read(4_000_000)), heard


def from_video(found, video, seconds):
    """What lrclib gave, set to this video by its captions, or these alone.
    "more" names the video when what is written on it may tell better."""
    if found and (found["kind"] == "instrumental" or found["kind"] == "synced" and found.get("off", 0) <= 1.5):
        return found
    if not video[0] or seconds <= 0 or not shutil.which("yt-dlp"):
        return found
    name = the_video(video[0], video[1], seconds)
    if not name:
        return found
    more = {"more": name} if shutil.which("tesseract") and shutil.which("ffmpeg") else {}
    raw, heard = video_captions(name) or ({}, True)
    words = heard_words(raw) if heard else []
    if found:
        timed = found["lines"] if found["kind"] == "synced" else found.get("far")
        shift = moved(timed, words) if timed else None
        if shift is not None:
            return {"kind": "synced", "lines": later(timed, shift if abs(shift) > 300 else 0), "from": "web"}
        if found["kind"] == "synced":
            return dict(found, **more)
        lines = match([x[1] for x in found["lines"] if not re.fullmatch(r"\[.*\]", x[1])], words)
        return {"kind": "synced", "lines": lines, "from": "web"} if lines else dict(found, **more)
    lines = sung(words) if heard else written(raw)
    # A handful of words in a whole song: it could not hear it.
    if sum(1 for x in lines if x[1]) < 4 or heard and len(words) < 0.3 * seconds:
        return dict({"kind": "none", "lines": []}, **more)
    return dict({"kind": "synced", "lines": lines, "from": "heard" if heard else "captions"}, **(more if heard else {}))


# ── What is written on the video. Lyric videos carry the words, set by hand;
# they are read here, on this computer, from a small copy without sound that
# is gone right after.
def look_at(picture):
    """[text, how sure] of what is written on one picture."""
    out = subprocess.run(["nice", "-n", "19", "tesseract", picture, "-", "--psm", "11", "-l", "eng", "tsv"], stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, env=dict(os.environ, OMP_THREAD_LIMIT="1"), timeout=20, check=False).stdout.decode("utf-8", "replace")
    words, sure = [], []
    for row in out.split("\n")[1:]:
        cell = row.split("\t")
        if len(cell) != 12 or not re.search(r"\w", cell[11]):
            continue
        try:
            trust = float(cell[10])
        except ValueError:
            continue
        if trust >= 60:
            words.append(cell[11].strip())
            sure.append(trust)
    return " ".join(words), sum(sure) / len(sure) if sure else 0


def pictures(name, each):
    """[ms, text, how sure], a picture every so many seconds."""
    with tempfile.TemporaryDirectory(prefix="sparkfrost-") as box:
        clip = os.path.join(box, "clip")
        tool("-q", "--no-playlist", "--no-part", "--max-filesize", "80M", "-f", "bv*[height<=480][vcodec^=avc1]/bv*[height<=480]", "-o", clip, "https://www.youtube.com/watch?v=" + name, saves=True)
        if not os.path.exists(clip):
            return []
        # Words on a video are bright; the picture behind them is not.
        subprocess.run(["nice", "-n", "19", "ffmpeg", "-nostdin", "-loglevel", "error", "-threads", "2", "-i", clip, "-vf", f"fps=1/{each},format=gray,lutyuv=y='if(gt(val,205),0,255)'", os.path.join(box, "%05d.png")], stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=90, check=False)
        shots = sorted(f for f in os.listdir(box) if f.endswith(".png"))
        with concurrent.futures.ThreadPoolExecutor(max(1, min(6, (os.cpu_count() or 2) // 2))) as pool:
            seen = pool.map(look_at, [os.path.join(box, f) for f in shots])
            return [[int((i + 0.5) * each * 1000), text, sure] for i, (text, sure) in enumerate(seen)]


def alike(a, b):
    return difflib.SequenceMatcher(None, a, b, autojunk=False).ratio()


def set_by_sight(lines, shots):
    """How far timed words are from the video that shows them. Each picture
    leaves room for a few shifts; the one most of them share is it."""
    known, spans, seen = [flat(x[1]) for x in lines], [], 0
    for ms, text, _ in shots:
        said, mine = flat(text), []
        if len(said) < 8:
            continue
        for i, line in enumerate(known):
            if len(line) >= 8 and alike(said, line) >= 0.72:
                end = lines[i + 1][0] if i + 1 < len(lines) else lines[i][0] + 4000
                mine.append((ms - min(end, lines[i][0] + 8000), ms - lines[i][0]))
        if mine:
            seen += 1
            spans.append(mine)
    if seen < 6:
        return None
    votes = {}
    for mine in spans:
        for step in {k for lo, hi in mine for k in range(lo // 100, hi // 100 + 1)}:
            votes[step] = votes.get(step, 0) + 1
    most = max(votes.values())
    best = sorted(k for k, v in votes.items() if v == most)
    if most < 6 or most < 0.6 * seen or best[-1] - best[0] > 30:
        return None
    return int(statistics.median(best) * 100)


def tidy_text(text):
    text = re.sub(r"[|\\/_~*=<>{}\[\]©®™°]+", " ", text)
    text = " ".join(w for w in text.split() if re.search(r"\w", w) or w in "&-")
    if sum(c.isupper() for c in text) > 0.6 * max(1, sum(c.isalpha() for c in text)):
        text = re.sub(r"\bi(?=\b|['’])", "I", text.lower())
    return text[:1].upper() + text[1:]


def written_on(shots, each):
    """Lines from the pictures alone: what stays the same over a few of them."""
    count = {}
    for _, text, _ in shots:
        for w in set(flat(text).split()):
            count[w] = count.get(w, 0) + 1
    # The mark of the channel is on nearly every picture.
    marks = {w for w, n in count.items() if n > 0.3 * len(shots)}
    runs = []
    for ms, text, sure in shots:
        text = " ".join(w for w in text.split() if not set(flat(w).split()) or not set(flat(w).split()) <= marks)
        said = flat(text)
        if len(said) < 6 or sure < 80:
            continue
        if runs and ms - runs[-1]["end"] <= 2100 * each and alike(said, runs[-1]["said"]) >= 0.6:
            runs[-1]["end"] = ms
            runs[-1]["all"].append((sure, text))
            runs[-1]["said"] = said
        else:
            runs.append({"at": ms, "end": ms, "said": said, "all": [(sure, text)]})
    lines = []
    for run in runs:
        if len(run["all"]) < 2:
            continue
        said = [t for _, t in run["all"]]
        # What most pictures of it agree on, then the surest.
        text = tidy_text(max(run["all"], key=lambda x: (said.count(x[1]), x[0]))[1])
        if text:
            lines.append([max(0, run["at"] - 500 * each), text, [[0, int(run["end"] - run["at"] + 1000 * each), len(text)]]])
    return lines


def read_video(found, name, seconds):
    """The better words, or None when the video has none written on it."""
    timed = found["lines"] if found["kind"] == "synced" and found.get("from") == "web" else found.get("far")
    if timed:
        shift = set_by_sight(timed, pictures(name, 2))
        return {"kind": "synced", "lines": later(timed, shift), "from": "web"} if shift is not None else None
    if found["kind"] == "plain":
        return None
    lines = written_on(pictures(name, 0.5), 0.5)
    long = sum(x[2][0][1] for x in lines) / 1000
    if len(lines) < 10 or long < 0.2 * seconds or statistics.median(len(x[1].split()) for x in lines) < 3:
        return None
    return {"kind": "synced", "lines": with_rests(lines), "from": "seen"}


def text_of(path):
    try:
        if os.path.getsize(path) > 400_000:
            return None
        with open(path, encoding="utf-8-sig", errors="replace") as f:
            kind, lines = parse(f.read())
        return {"kind": kind, "lines": lines, "from": "file"} if lines else None
    except OSError:
        return None


def own(folder, song, pairs):
    if song:
        found = text_of(os.path.splitext(song)[0] + ".lrc")
        if found:
            return found
    try:
        names = {flat(os.path.splitext(n)[0]): n for n in os.listdir(folder) if n.lower().endswith(".lrc")}
    except OSError:
        return None
    for title, artist in pairs:
        for want in (f"{artist} - {title}", title):
            if flat(want) in names:
                return text_of(os.path.join(folder, names[flat(want)]))
    return None


def tidy(cache):
    files = [os.path.join(cache, n) for n in os.listdir(cache) if re.fullmatch(r"[0-9a-f]{40}\.json", n)]
    for old in sorted(files, key=os.path.getmtime)[:-KEEP]:
        os.unlink(old)


def place(cache, seconds, video, pairs):
    # The names of the files say nothing of what you listen to.
    key = hashlib.sha256(json.dumps([[flat(t), flat(a)] for t, a in pairs] + [round(seconds / 3)] + (["captions 3"] if video[0] and shutil.which("yt-dlp") else [])).encode()).hexdigest()[:40]
    return os.path.join(cache, key + ".json")


def keep(cache, path, result):
    try:
        os.makedirs(cache, mode=0o700, exist_ok=True)
        with open(path + ".new", "w", encoding="utf-8") as f:
            json.dump(result, f, ensure_ascii=False)
        os.replace(path + ".new", path)
        tidy(cache)
    except OSError:
        pass
    return result


def get(cache, folder, song, seconds, video, pairs):
    found = own(folder, song, pairs)
    if found:
        return found
    path = place(cache, seconds, video, pairs)
    try:
        with open(path, encoding="utf-8") as f:
            kept = json.load(f)
        # "None" is asked again after a week: words get added.
        if kept.get("kind") != "none" or time.time() - os.path.getmtime(path) < 7 * 86400:
            return kept
    except (OSError, ValueError):
        pass
    result = None
    try:
        for title, artist in pairs[:5]:
            result = choose(ask(title, artist), title, artist, seconds)
            if result:
                break
        lost = False
    except (OSError, ValueError, http.client.HTTPException):
        lost = True
    try:
        result = from_video(result, video, seconds)
    except (OSError, ValueError, TypeError, AttributeError, subprocess.SubprocessError, http.client.HTTPException):
        lost = True
    if lost and (not result or result.get("kind") == "none"):
        return {"kind": "offline", "lines": []}
    result = dict({"from": "web"}, **(result or {"kind": "none", "lines": []}))
    result.pop("off", None)
    # With the service out of reach this is the second best: not for good.
    return dict(result, lost=True) if lost else keep(cache, path, result)


def read(cache, folder, song, seconds, video, pairs):
    """After a "get" that had "more": what is written on the video."""
    found = get(cache, folder, song, seconds, video, pairs)
    name, lost = found.pop("more", ""), found.get("lost", False)
    if not re.fullmatch(r"[\w-]{11}", str(name)):
        return found
    try:
        found = read_video(found, name, seconds) or found
    except (OSError, ValueError, TypeError, statistics.StatisticsError, subprocess.SubprocessError, http.client.HTTPException):
        # Cut short: it says nothing about the video, so it is tried again.
        return found
    # Looked at once: not again the next time it plays.
    found.pop("far", None)
    if found.pop("lost", False) or lost:
        return found
    return keep(cache, place(cache, seconds, video, pairs), found)


def main():
    args = sys.argv[1:]
    if args[:1] == ["clear"] and len(args) == 2:
        try:
            for name in os.listdir(args[1]):
                if re.fullmatch(r"[0-9a-f]{40}\.json(\.new)?", name):
                    os.unlink(os.path.join(args[1], name))
        except OSError:
            pass
    elif args[:1] in (["get"], ["read"]) and len(args) >= 9:
        rest = args[7:]
        pairs = [(rest[i], rest[i + 1]) for i in range(0, len(rest) - 1, 2)]
        # Stopped half way (another song), the copy of the video still goes.
        signal.signal(signal.SIGTERM, lambda *_: sys.exit(1))
        work = read if args[0] == "read" else get
        answer = work(args[1], args[2], args[3], float(args[4] or 0), (args[5], args[6]), pairs)
        print(json.dumps({k: v for k, v in answer.items() if k not in ("far", "lost")}, ensure_ascii=False))


main()
