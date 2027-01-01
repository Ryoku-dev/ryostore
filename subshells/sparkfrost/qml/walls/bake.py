#!/usr/bin/env python3
"""The wallpapers page's pictures, made ahead (Library.qml).

    bake.py CACHE SCENEPIC [--move] [KEY]

Asks Ryogami which wallpapers there are (its local socket) and makes two small
files of each, once: NAME.jpg, the real picture at the size the page shows it,
and NAME.ink.jpg, the same picture as a woodblock print in ink. A video gives a frame, a scene
of Wallpaper Engine the picture inside it (scenepic.py), a web page of its the
picture it is made of. Only KEY when given; else all of them, and what belongs
to wallpapers that are gone is deleted. Prints "key<TAB>NAME" as each is ready.
With --move, one more file for those that move: NAME.mkv, a few seconds that go
round, of a video or of a scene as the wallpaper engine draws it; "moves" is
printed after the name of each that has one. Needs ffmpeg.
"""
import base64
import concurrent.futures
import functools
import hashlib
import importlib.util
import json
import os
import re
import shutil
import signal
import socket
import struct
import subprocess
import sys
import tempfile
import threading
import time

W, H = 1920, 1080
STILL = (".jpg", ".jpeg", ".png", ".webp", ".avif", ".bmp")
MOVING = (".mp4", ".webm", ".mkv", ".mov", ".avi", ".m4v", ".gif")
# Shown whole where it can be: it fills 16:9 and keeps its middle.
FIT = "scale=%d:%d:force_original_aspect_ratio=increase:flags=lanczos,crop=%d:%d" % (W, H, W, H)
said = threading.Lock()


def step(at, width, low):
    """One block of the print: `low` where the picture is darker than `at`."""
    return r"lutyuv=y='255*(%.3f+%.3f*clip((val-%.1f)/%.1f\,0\,1))',format=gray" % (low, 1 - low, at - width / 2, width)


def drawing(path):
    """The filter that prints a picture the way a woodblock is printed: a key
    block of brushed lines, then three flat inks (black, grey, pale), each over
    its own share of the sheet, so a dark picture leaves as much paper as a
    light one."""
    raw = ffmpeg("-i", path, "-frames:v", "1", "-vf", "scale=64:36:flags=area,format=gray", "-f", "rawvideo", "-") or b"\x80"
    s, n = sorted(raw), len(raw)
    lo = s[n // 100]
    hi = max(lo + 24, s[-(n // 100) - 1])
    tone = [255 * max(0, min(1, (x - lo) / (hi - lo))) for x in s]
    black = min(tone[int(n * 0.10)], 70) + 3
    mid = min(max(tone[int(n * 0.30)], black + 11), 150)
    pale = min(max(tone[int(n * 0.52)], mid + 16), 205)
    # A ground that is all dark would be a black sheet: it is printed grey.
    deep = 0.05 if sum(t <= black for t in tone) < 0.30 * n else 0.74
    line = r"blend=all_expr='clip(255*(1+%s*(A-B)/(B+1))\,0\,255)',gblur=%s,lutyuv=y='255*clip((val-150)/%d\,0\,1)',format=gray"
    up = "scale=1280:720:flags=bicubic"
    return ";".join((
        "scale=1280:720:flags=area,format=gray,lutyuv=y='255*clip((val-%d)/%d\\,0\\,1)',format=gray,split=3[f0][f1][f2]" % (lo, hi - lo),
        # The lines, fine and broad. Lifted first, so the dark stays quiet.
        "[f0]bilateral=sigmaS=3:sigmaR=0.08,lutyuv=y='46+val*0.82',format=gray,split=4[a][b][c][d]",
        "[a]gblur=1[a1]", "[b]gblur=2.6[b1]", "[a1][b1]" + line % ("3.2", "0.9", 70) + "[fine]",
        "[c]gblur=2.2[c1]", "[d]gblur=7[d1]", "[c1][d1]" + line % ("2.4", "1.6", 46) + "[broad]",
        # The inks, their shapes cut with a knife, and a contour round them.
        "[f1]scale=640:360:flags=area,bilateral=sigmaS=7:sigmaR=0.13,median=4,gblur=1.2," + up + ",gblur=1.6,split=4[t1][t2][t3][t4]",
        "[t1]" + step(black, 7, deep) + "[k1]", "[t2]" + step(mid, 8, 0.66) + "[k2]", "[t3]" + step(pale, 10, 0.86) + "[k3]",
        r"[t4]sobel,gblur=0.9,lutyuv=y='255*(1-clip((val-24)/16\,0\,1))',format=gray[rim]",
        # Wiped thinner to one side, as the printer does.
        r"[f2]scale=160:90:flags=area,gblur=5," + up + r",lutyuv=y='204+51*clip(val/150\,0\,1)',format=gray[soft]",
        "[k1][k2]blend=all_mode=multiply[x]", "[x][k3]blend=all_mode=multiply[y]", "[y][soft]blend=all_mode=multiply[z]",
        "[fine][broad]blend=all_mode=multiply[l0]", "[l0][rim]blend=all_mode=multiply[ln]", "[z][ln]blend=all_mode=multiply,format=yuvj420p"))


def ask(method):
    s = socket.socket(socket.AF_UNIX)
    s.settimeout(10)
    s.connect(os.path.join(os.environ.get("XDG_RUNTIME_DIR") or "/tmp", "ryogami.sock"))
    s.sendall((json.dumps({"id": 1, "method": method, "params": {}}) + "\n").encode())
    got = bytearray()
    while not got.endswith(b"\n"):
        part = s.recv(1 << 20)
        if not part:
            break
        got += part
    s.close()
    return json.loads(got).get("result") or {}


def ffmpeg(*args, **more):
    return subprocess.run(["nice", "-n", "15", "ffmpeg", "-nostdin", "-v", "error", "-y", "-threads", "2", *args],
                          stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=90, **more).stdout


def small(path):
    """A handful of colours of a picture, their mean taken off; to compare by.
    Of its middle, for covers are square."""
    raw = ffmpeg("-i", path, "-frames:v", "1", "-vf", "crop='min(iw,ih)':'min(iw,ih)',scale=18:18:flags=area,format=rgb24", "-f", "rawvideo", "-")
    if len(raw) != 18 * 18 * 3:
        return None
    mean = sum(raw) / len(raw)
    v = [x - mean for x in raw]
    n = sum(x * x for x in v) ** 0.5
    return [x / n for x in v] if n > 1 else None


def kind(path):
    """(width, height, whether it has see-through parts)"""
    got = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height,pix_fmt", "-of", "csv=p=0", path],
                         stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=20).stdout.decode().strip().split(",")
    return (int(got[0]), int(got[1]), bool(re.match(r"rgba|bgra|argb|abgr|ya|gbrap", got[2]))) if len(got) > 2 and got[0].isdigit() else (0, 0, False)


def moments(path):
    got = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path],
                         stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=20).stdout.decode().strip()
    try:
        long = float(got)
    except ValueError:
        long = 0.0
    return ["%.2f" % (long * k) for k in (0.08, 0.3, 0.6)] if long > 3 else ["0"]


def shoot(path, out, at="", how=""):
    ffmpeg(*(("-ss", at) if at else ()), "-i", path, "-frames:v", "1", "-vf", how + FIT + (",unsharp=7:7:0.9" if how else ""), "-q:v", "2", out)
    return os.path.getsize(out) if os.path.isfile(out) else 0


def begin(path, out):
    """Where in a video to begin: near its start, or later when there is much
    more to see (some start from nothing). Leaves that frame in `out`."""
    best, where = 0, "0"
    for at in moments(path):
        size = shoot(path, out + ".jpg", at)
        if size > best * 1.6:
            os.replace(out + ".jpg", out)
            best, where = size, at
    return where


def web(folder, cover, tmp):
    """The picture a web wallpaper is made of: the one most like its cover; or
    the ground it stands on, with the figure its page names on top."""
    found, page = [], ""
    for at, dirs, names in os.walk(folder):
        dirs[:] = [d for d in dirs if d != "node_modules"][:60]
        for n in names:
            p, low = os.path.join(at, n), n.lower()
            size = os.path.getsize(p) if os.path.isfile(p) and not os.path.islink(p) else 0
            if low.endswith(STILL + MOVING) and size > 60000 and os.path.abspath(p) != os.path.abspath(cover):
                found.append((size, p))
            elif low.endswith((".html", ".js", ".css")) and (low == "index.html" or size > 60000) and size < 40 << 20:
                with open(p, encoding="utf-8", errors="ignore") as f:
                    text = f.read()
                if low == "index.html":
                    page = text[:1 << 20]
                for i, m in enumerate(re.finditer(r"data:image/(?:png|jpeg|jpg|webp);base64,([A-Za-z0-9+/=]{60000,})", text)):
                    if i > 20:
                        break
                    q = os.path.join(tmp, "in%d" % len(found))
                    with open(q, "wb") as f:
                        f.write(base64.b64decode(m[1] + "==="))
                    found.append((len(m[1]), q))
    like, best, score = small(cover), None, 0.0
    for size, p in sorted(found, reverse=True)[:24]:
        v = small(p)
        s = sum(a * b for a, b in zip(like, v)) if like and v else 0.0
        if os.environ.get("BAKE_WHY"):
            print("  %.2f %s" % (s, p), file=sys.stderr)
        if s > score:
            best, score = p, s
    ground = figure = None
    if score > 0.5:
        ground = best
    for size, p in sorted(found, reverse=True)[:40]:
        w, h, clear = kind(p)
        name = os.path.basename(p)
        if clear and not figure and min(w, h) >= 400 and name in page:
            figure = p
        elif score <= 0.5 and not clear and w >= 1000 and w > h and re.search(r"back|\bbg|wallpaper|default", name, re.I) and (not ground or name < os.path.basename(ground)):
            ground = p
    if not ground or not figure:
        return ground
    out = os.path.join(tmp, "both.png")
    ffmpeg("-i", ground, "-i", figure, "-frames:v", "1", "-filter_complex",
           "[0]" + FIT + "[a];[1]scale=-2:%d:flags=lanczos[b];[a][b]overlay=(W-w)/2:H-h" % round(H * 0.96), out)
    both = small(out) if os.path.isfile(out) else None
    closer = sum(a * b for a, b in zip(like, both)) > score if like and both else score <= 0.5
    return out if both and closer else ground


def origin(e):
    """The file to look at for changes: the picture, the video, the scene."""
    if e["type"] != "we":
        return e.get("video_file") or e.get("path") if e["type"] == "video" else e.get("path")
    d = e.get("path") or ""
    for n in ("scene.pkg", "project.json"):
        if os.path.isfile(os.path.join(d, n)):
            return os.path.join(d, n)
    return ""


def named(src):
    st = os.stat(src)
    return hashlib.md5(("8 %s %d %d" % (src, st.st_size, st.st_mtime)).encode()).hexdigest()[:20]


def bake(e, cache, scenepic):
    src = origin(e)
    if not src or not os.path.isfile(src):
        return None
    name = named(src)
    out = os.path.join(cache, name)
    if os.path.exists(out + ".jpg") and os.path.exists(out + ".ink.jpg"):
        return name
    tmp = tempfile.mkdtemp(prefix="sparkfrost-")
    try:
        real, soft = src, ""
        if e["type"] == "we":
            cover = e.get("preview") or e.get("thumb") or ""
            if src.endswith("scene.pkg"):
                real = subprocess.run(["nice", "-n", "15", sys.executable, "-I", scenepic, src, os.path.join(tmp, "scene")],
                                      stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=120).stdout.decode() or drawn(src, scenepic, tmp)
            else:
                with open(src, encoding="utf-8", errors="ignore") as f:
                    doc = json.load(f)
                file = os.path.join(e["path"], os.path.basename(str(doc.get("file") or "")))
                real = file if file.lower().endswith(MOVING) else web(e["path"], cover, tmp)
            if not real or not os.path.isfile(real):
                # Only the cover: smoothed, so it reads as painted and not as squares.
                real, soft = cover, "hqdn3d=6:6,scale=iw*2:-2:flags=lanczos,bilateral=sigmaS=3:sigmaR=0.08,"
        if not real:
            return None
        a, b = os.path.join(tmp, "a.jpg"), os.path.join(tmp, "b.jpg")
        if real.lower().endswith(MOVING):
            begin(real, a)
        else:
            shoot(real, a, "", soft)
        if not os.path.isfile(a):
            return None
        ffmpeg("-i", a, "-frames:v", "1", "-filter_complex", drawing(a), "-q:v", "3", b)
        if not os.path.isfile(b):
            return None
        for made, end in ((b, ".ink.jpg"), (a, ".jpg")):
            shutil.copyfile(made, out + "." + str(os.getpid()))
            os.replace(out + "." + str(os.getpid()), out + end)
        return name
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


# ── Moving
SECONDS = 8
MOVIE = ["-an", "-sn", "-pix_fmt", "yuv420p", "-g", "90"]
# Kinds that no graphics card decodes, and that is why: Qt sets the card's
# decoder up anew for every film it could take, and all stands still for a
# tenth of a second. The processor needs a few hundredths of one core.
CODECS = (["libtheora", "-q:v", "7"], ["msmpeg4", "-q:v", "5"])
SMALL = "scale=1600:900:force_original_aspect_ratio=increase:flags=bicubic,crop=1600:900,setsar=1"


def loop(rate, long):
    """`long` seconds and one more before them, into which the end melts."""
    return ("fps=%s,%s,format=yuv420p,split[a][b];[a]trim=1:%d,setpts=PTS-STARTPTS[a1];[b]trim=0:1,setpts=PTS-STARTPTS[b1];"
            "[a1][b1]xfade=transition=fade:duration=1:offset=%d" % (rate, SMALL, long + 1, long - 1))


class Stopped(Exception):
    """Ended from outside, as when the computer shuts down: it says nothing
    about the wallpaper."""


def ended(go, limit):
    code = go.wait(timeout=limit)
    if code == 255 or -code in (signal.SIGTERM, signal.SIGINT, signal.SIGHUP, signal.SIGKILL):
        raise Stopped
    return code == 0


@functools.lru_cache
def codec():
    have = ffmpeg("-hide_banner", "-encoders").decode()
    return next((c for c in CODECS if " %s " % c[0] in have), CODECS[-1])


def encode(out, before, how, feed=None):
    go = subprocess.Popen(["nice", "-n", "15", "ffmpeg", "-nostdin", "-v", "error", "-y", "-threads", "3", *before, "-filter_complex", how, "-c:v", *codec(), *MOVIE, out],
                          stdin=subprocess.PIPE if feed else subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        if feed:
            try:
                feed(go.stdin)
                go.stdin.close()
            except BrokenPipeError:
                pass
        return ended(go, 180) and os.path.getsize(out) > 20000
    except (subprocess.TimeoutExpired, OSError):
        return False
    finally:
        if go.poll() is None:
            go.kill()
            go.wait()


def film(path, out, tmp):
    """A short piece of a video that goes round without a seam."""
    got = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=avg_frame_rate:format=duration", "-of", "json", path],
                         stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=20).stdout
    doc = json.loads(got or b"{}")
    up, down = ((doc.get("streams") or [{}])[0].get("avg_frame_rate") or "30/1").split("/")
    rate = max(12, min(60, round(int(up) / max(1, int(down)), 3)))
    long = float((doc.get("format") or {}).get("duration") or 0)
    if long <= 0.2:
        return False
    if long <= 14:   # it is a loop already
        return encode(out, ["-i", path], "fps=%s,%s" % (rate, SMALL))
    at = max(0.0, min(float(begin(path, os.path.join(tmp, "at.jpg"))) - 1, long - 13))
    return encode(out, ["-ss", "%.2f" % at, "-t", "13", "-i", path], loop(rate, 11))


def quiet(src, folder, helper):
    """A copy of a scene without what is written on it: a clock filmed once
    would show the wrong time for ever."""
    pack = helper.Pack(src)
    scene = pack.json("scene.json")
    size = (scene.get("general") or {}).get("orthogonalprojection") or {}
    if not size.get("width"):
        return False
    gone = 0
    for o in scene.get("objects", []):
        if "text" in o or helper.NOTES.search(str(o.get("name"))) or "sound" in o:
            o["visible"] = False
            o.pop("text", None) if isinstance(o.get("text"), dict) else None
            if "sound" in o:
                o["sound"] = []
            gone += 1
    new = json.dumps(scene, ensure_ascii=False).encode()
    os.makedirs(folder)
    here = os.path.dirname(src)
    for n in os.listdir(here):
        if n != "scene.pkg":
            os.symlink(os.path.join(here, n), os.path.join(folder, n))
    to = os.path.join(folder, "scene.pkg")
    shutil.copyfile(src, to)
    # The pack lists where each file in it lies: the new one goes to its end.
    with open(to, "r+b") as f:
        f.seek(0, 2)
        off = f.tell() - pack.base
        f.write(new)
        f.seek(0)
        jump = lambda: f.seek(struct.unpack("<i", f.read(4))[0], 1)
        jump()
        for _ in range(struct.unpack("<i", f.read(4))[0]):
            name = f.read(struct.unpack("<i", f.read(4))[0]).decode("utf-8", "replace")
            if name == "scene.json":
                f.write(struct.pack("<ii", off, len(new)))
                break
            f.seek(8, 1)
    return True


def draw(folder, frames, size, total):
    engine = shutil.which("skwd-wall-vk")
    if not engine:
        return None
    os.makedirs(frames)
    return subprocess.Popen(["nice", "-n", "15", engine, "scene-dump", folder, "--out", frames, "--size", size, "--warmup", "90", "--frames", str(total)],
                            stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def reader(scenepic):
    spec = importlib.util.spec_from_file_location("scenepic", scenepic)
    helper = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(helper)
    return helper


def drawn(src, scenepic, tmp):
    """One picture of a scene as the engine draws it, or nothing: some it
    cannot, and some come out black."""
    folder, frames = os.path.join(tmp, "one"), os.path.join(tmp, "still")
    go = None
    try:
        if quiet(src, folder, reader(scenepic)):
            go = draw(folder, frames, "1920x1080", 1)
        shot = os.path.join(frames, "frame_0000.png")
        return shot if go and ended(go, 40) and small(shot) else ""
    except Stopped:
        raise
    except Exception:
        return ""
    finally:
        if go and go.poll() is None:
            go.kill()
            go.wait()


def played(folder, out, tmp):
    """A scene as the wallpaper engine on this computer draws it, not on the
    screen but frame by frame into files."""
    frames, total = os.path.join(tmp, "frames"), 30 * (SECONDS + 1)
    go = draw(folder, frames, "1600x900", total)
    if not go:
        return False

    def feed(pipe):
        until = time.monotonic() + 100
        for n in range(total):
            this, after = (os.path.join(frames, "frame_%04d.png" % k) for k in (n, n + 1))
            # Whole once the next one is begun.
            while not os.path.exists(after) and go.poll() is None:
                if time.monotonic() > until:
                    return
                time.sleep(0.01)
            if not os.path.exists(this):
                return
            with open(this, "rb") as f:
                pipe.write(f.read())
            os.remove(this)
    try:
        return encode(out, ["-threads", "3", "-f", "image2pipe", "-c:v", "png", "-framerate", "30", "-i", "-"], loop(30, SECONDS), feed) and ended(go, 20)
    finally:
        if go.poll() is None:
            go.kill()
            go.wait()


def move(e, cache, scenepic):
    src = origin(e)
    if e["type"] == "static" or not src or not os.path.isfile(src):
        return None
    name = named(src)
    end, none = (os.path.join(cache, name + x) for x in (".mkv", ".still"))
    if os.path.exists(end):
        return name
    # Three tries in all: a full disk or a busy machine says nothing about it.
    if os.path.exists(none) and os.path.getsize(none) >= 3 or not os.path.exists(os.path.join(cache, name + ".jpg")):
        return None
    # On the disk, not in memory as /tmp is: a scene's frames are large.
    tmp = tempfile.mkdtemp(prefix="making-", dir=cache)
    try:
        out, real, done = os.path.join(tmp, "a.mkv"), src, False
        if e["type"] == "we" and src.endswith("scene.pkg"):
            folder = os.path.join(tmp, "scene")
            try:
                done = quiet(src, folder, reader(scenepic)) and played(folder, out, tmp)
            except Stopped:
                raise
            except Exception:
                done = False
            # Only if it looks like the wallpaper: some scenes ask for more
            # than the engine has, and come out black.
            if done:
                shot = os.path.join(tmp, "see.jpg")
                shoot(out, shot)
                one, two = small(shot), small(os.path.join(cache, name + ".jpg"))
                done = bool(one and two) and sum(x * y for x, y in zip(one, two)) > 0.45
            if not done:
                real = subprocess.run([sys.executable, "-I", scenepic, src, os.path.join(tmp, "inside")],
                                      stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, timeout=120).stdout.decode()
        elif e["type"] == "we":
            with open(src, encoding="utf-8", errors="ignore") as f:
                real = os.path.join(e["path"], os.path.basename(str(json.load(f).get("file") or "")))
        if not done and real.lower().endswith(MOVING) and os.path.isfile(real):
            done = film(real, out, tmp)
        if done:
            os.replace(out, end)
            return name
        if shutil.disk_usage(cache).free > 300e6:
            with open(none, "a") as f:
                f.write("x")
        return None
    finally:
        shutil.rmtree(tmp, ignore_errors=True)


def one(e, cache, scenepic, make=bake):
    try:
        name = make(e, cache, scenepic)
    except Exception:
        name = None
    if name:
        with said:
            print("%s\t%s%s" % (e["key"], name, "\tmoves" if os.path.exists(os.path.join(cache, name + ".mkv")) else ""), flush=True)
    return name


def main(cache, scenepic, *more):
    if not shutil.which("ffmpeg"):
        return
    os.makedirs(cache, exist_ok=True)
    make = move if "--move" in more else bake
    only = next((m for m in more if m != "--move"), "")
    every = [e for e in ask("wall.list").get("wallpapers") or [] if e.get("key") and e.get("type")]
    if only:
        for e in every:
            if e["key"] == only:
                one(e, cache, scenepic, make)
        return
    if make is move:
        for e in every:
            one(e, cache, scenepic, make)
        return
    pool = concurrent.futures.ThreadPoolExecutor(2)
    try:
        names = set(pool.map(lambda e: one(e, cache, scenepic), every))
    finally:
        # Told to stop (a game starts): what has not begun does not begin.
        pool.shutdown(wait=False, cancel_futures=True)
    if every:
        now = time.time()
        for n in os.listdir(cache):
            if re.fullmatch(r"[0-9a-f]{20}((\.ink)?\.jpg|\.mkv|\.still)", n):
                at = os.path.join(cache, n)
                # One whose wallpaper is away (a drive not plugged in) waits
                # two weeks from the last time it was seen.
                if n[:20] in names:
                    os.utime(at)
                elif now - os.path.getmtime(at) > 14 * 86400:
                    os.remove(at)
            # Left by one that was stopped half way.
            elif n.startswith("making-") and time.time() - os.path.getmtime(os.path.join(cache, n)) > 600:
                shutil.rmtree(os.path.join(cache, n), ignore_errors=True)


if __name__ == "__main__":
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(1))
    main(*sys.argv[1:5])
