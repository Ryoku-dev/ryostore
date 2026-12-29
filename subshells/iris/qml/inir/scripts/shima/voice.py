#!/usr/bin/env python3
"""Microphone and sound: voice search recording, its transcription and song recognition."""
from __future__ import annotations

import json
import os
from pathlib import Path
import shutil
import signal
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
import uuid

from . import core

GEMINI = "https://generativelanguage.googleapis.com"
AGENT = "Shima/Voice"
PROVIDERS = ("probe", "local", "groq", "openai", "gemini")


class _Stopped(Exception):
    pass


def _stoppable() -> None:
    def stop(signum, frame):
        raise _Stopped

    signal.signal(signal.SIGTERM, stop)
    signal.signal(signal.SIGINT, stop)


def _end(child) -> None:
    """SIGTERM first: a killed recorder never finishes its file. Not through Popen: a stop that came while Popen took its
    own lock leaves that lock taken, and its wait() then never returns."""
    if child.returncode is not None:
        return
    try:
        os.kill(child.pid, signal.SIGTERM)
        deadline = time.monotonic() + 2
        while os.waitpid(child.pid, os.WNOHANG)[0] == 0:
            if time.monotonic() > deadline:
                os.kill(child.pid, signal.SIGKILL)
                os.waitpid(child.pid, 0)
                break
            time.sleep(0.02)
    except (ProcessLookupError, ChildProcessError):
        pass


def record_voice(args):
    """__record-voice [seconds]: one wav in a private directory, its path on stdout."""
    try:
        seconds = int(args[0]) if args else 8
    except ValueError:
        seconds = 0
    if len(args) > 1 or not 0 < seconds <= 86400:
        return core.fail("usage: shima __record-voice [seconds]", 2)
    if not shutil.which("pw-record"):
        return core.missing("pw-record")
    target = core.own_private_dir(Path(core.runtime_dir()) / "shima" / "voice") / "recording.wav"
    target.unlink(missing_ok=True)
    os.umask(0o077)
    _stoppable()
    child = None
    try:
        child = subprocess.Popen(["pw-record", "--format=s16", "--rate=16000", "--channels=1",
                                  str(target)], stdout=subprocess.DEVNULL,
                                 preexec_fn=core.pdeathsig)
        try:
            child.wait(timeout=seconds)
        except subprocess.TimeoutExpired:
            _end(child)
    except _Stopped:
        if child:
            _end(child)
        target.unlink(missing_ok=True)
        return 1
    if target.is_file() and target.stat().st_size:
        core.say(str(target))
        return 0
    return core.fail("error: recording failed", 1)


# --------------------------------------------------------------- transcription


class _NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None  # a redirect would carry the key to another host


def _post(url: str, headers: dict, body: bytes, timeout: float = 60):
    request = urllib.request.Request(url, data=body, method="POST",
                                     headers={"User-Agent": AGENT, **headers})
    with urllib.request.build_opener(_NoRedirect()).open(request, timeout=timeout) as reply:
        return reply.headers, reply.read(16 << 20)


def _openai(audio: Path, endpoint: str, model: str, key: str, language: str) -> str:
    if not endpoint.startswith(("https://", "http://")):
        raise ValueError("invalid transcription endpoint")
    boundary = uuid.uuid4().hex
    fields = {"model": model, "response_format": "json"}
    if language not in ("", "auto"):
        fields["language"] = language
    body = b"".join(f'--{boundary}\r\nContent-Disposition: form-data; name="{name}"\r\n\r\n'
                    f"{value}\r\n".encode() for name, value in fields.items())
    body += (f'--{boundary}\r\nContent-Disposition: form-data; name="file"; '
             f'filename="recording.wav"\r\nContent-Type: audio/x-wav\r\n\r\n').encode()
    body += audio.read_bytes() + f"\r\n--{boundary}--\r\n".encode()
    _, reply = _post(endpoint, {"Authorization": f"Bearer {key}", "Accept": "application/json",
                                "Content-Type": f"multipart/form-data; boundary={boundary}"}, body)
    return str(json.loads(reply).get("text", "")).strip()


def _gemini(audio: Path, model: str, key: str) -> str:
    data = audio.read_bytes()
    headers, _ = _post(f"{GEMINI}/upload/v1beta/files", {
        "x-goog-api-key": key, "X-Goog-Upload-Protocol": "resumable",
        "X-Goog-Upload-Command": "start", "X-Goog-Upload-Header-Content-Length": str(len(data)),
        "X-Goog-Upload-Header-Content-Type": "audio/x-wav", "Content-Type": "application/json",
    }, b'{"file": {"display_name": "Shima voice"}}', 30)
    upload = headers.get("x-goog-upload-url", "")
    if not upload.startswith(GEMINI + "/"):
        raise ValueError("Gemini did not return an upload URL")
    _, reply = _post(upload, {"x-goog-api-key": key, "X-Goog-Upload-Offset": "0",
                              "X-Goog-Upload-Command": "upload, finalize",
                              "Content-Type": "audio/x-wav"}, data)
    uri = json.loads(reply)["file"]["uri"]
    prompt = ("Transcribe this audio exactly. Output only the transcription."
              " If it is empty or unclear, output nothing.")
    payload = {"contents": [{"parts": [{"file_data": {"mime_type": "audio/x-wav", "file_uri": uri}},
                                       {"text": prompt}]}],
               "generationConfig": {"temperature": 0}}
    _, reply = _post(f"{GEMINI}/v1beta/models/{model}:generateContent",
                     {"x-goog-api-key": key, "Content-Type": "application/json"},
                     json.dumps(payload).encode())
    parts = json.loads(reply)["candidates"][0]["content"]["parts"]
    return "".join(part.get("text", "") for part in parts).strip()


def _whisper(explicit: str):
    """(whisper.cpp program, ggml model), each empty when absent."""
    program = shutil.which("whisper-cli") or shutil.which("whisper-cpp") or ""
    candidates = [os.path.expanduser(explicit)] if explicit else []
    candidates += [f"{core.data_dir()}/inir/whisper/ggml-base.bin",
                   f"{core.data_dir()}/whisper/ggml-base.bin",
                   f"{core.cache_dir()}/whisper.cpp/ggml-base.bin",
                   f"{core.cache_dir()}/whisper/ggml-base.bin"]
    return program, next((path for path in candidates if os.path.isfile(path)), "")


def _local(audio: Path, explicit: str, language: str) -> str:
    program, model = _whisper(explicit)
    if not program or not model:
        raise ValueError("whisper-cli or a local ggml model is missing")
    with tempfile.TemporaryDirectory(dir=core.private_temp("voice-")) as folder:
        base = Path(folder, "transcript")
        argv = [program, "-m", model, "-f", str(audio), "-otxt", "-of", str(base), "-nt"]
        if language not in ("", "auto"):
            argv += ["-l", language]
        code, out, err = core.text(argv, timeout=180)
        if code:
            raise ValueError(err.strip() or "whisper-cli failed")
        written = base.with_suffix(".txt")
        return (written.read_text(errors="replace") if written.is_file() else out).strip()


def transcribe(args):
    """transcribe-audio --provider probe|local|groq|openai|gemini [--audio wav] ..."""
    known = ("provider", "audio", "endpoint", "model", "language", "local-model")
    values = {}
    for name, value in zip(args[::2], args[1::2]):
        if name[2:] not in known or not name.startswith("--"):
            return core.fail(f"transcribe-audio: unrecognized argument {name}", 2)
        values[name[2:]] = value
    provider = values.get("provider", "")
    if len(args) % 2 or provider not in PROVIDERS:
        return core.fail("transcribe-audio: --provider must be probe, local, groq, openai or gemini", 2)
    if provider == "probe":
        program, model = _whisper(values.get("local-model", ""))
        core.dump({"available": bool(program and model), "executable": program, "model": model})
        return 0
    audio = Path(os.path.expanduser(values.get("audio", "")))
    if not audio.is_file() or not audio.stat().st_size:
        return core.fail("Audio file is missing or empty", 2)
    key = os.environ.get("INIR_VOICE_API_KEY", "")
    language = values.get("language", "auto")
    try:
        if provider == "local":
            text = _local(audio, values.get("local-model", ""), language)
        elif not key:
            raise ValueError("Gemini key is missing" if provider == "gemini"
                             else "Provider key is missing")
        elif provider == "gemini":
            text = _gemini(audio, values.get("model") or "gemini-2.5-flash", key)
        else:
            text = _openai(audio, values.get("endpoint", ""), values.get("model", ""), key, language)
    except urllib.error.HTTPError as error:
        return core.fail(f"HTTP Error {error.code}", 1)
    except (OSError, ValueError, KeyError, IndexError, TypeError) as error:
        return core.fail(str(getattr(error, "reason", "") or error), 1)
    finally:
        audio.unlink(missing_ok=True)
    core.say(text)
    return 0


# ----------------------------------------------------------- song recognition


def _sound_source(kind: str) -> str:
    """The sink's monitor or the default microphone, only when the server lists it."""
    device = ""
    if kind == "monitor":
        code, out, _ = core.text(["pactl", "get-default-sink"], timeout=10)
        device = f"{out.strip()}.monitor" if code == 0 and out.strip() else ""
    elif kind == "input":
        code, out, _ = core.text(["pactl", "info"], env_map={**os.environ, "LC_ALL": "C"}, timeout=10)
        device = next((line.split(":", 1)[1].strip() for line in out.splitlines()
                       if line.startswith("Default Source:")), "")
    code, out, _ = core.text(["pactl", "list", "short", "sources"], timeout=10)
    listed = {fields[1] for fields in map(str.split, out.splitlines()) if len(fields) > 1}
    return device if code == 0 and device in listed else ""


def _match(data: bytes) -> bool:
    try:
        return len(data) > 300 and isinstance(json.loads(data).get("matches"), list)
    except (ValueError, AttributeError):
        return False


def recognize_music(args):
    """__recognize-music -i <interval> -t <seconds> -s monitor|input: the match as JSON."""
    values = {"-i": "2", "-t": "30", "-s": "monitor"}
    for flag, value in zip(args[::2], args[1::2]):
        if flag not in values:
            return core.fail("usage: shima __recognize-music -i N -t N -s monitor|input", 1)
        values[flag] = value
    try:
        interval, total = int(values["-i"]), int(values["-t"])
    except ValueError:
        interval = total = 0
    if len(args) % 2 or interval <= 0 or total <= 0:
        return core.fail("usage: shima __recognize-music -i N -t N -s monitor|input", 1)
    for program in ("songrec", "parec", "ffmpeg", "pactl"):
        if not shutil.which(program):
            core.missing(program)
            return 1  # the shell reads 1 as "songrec is not set up"
    device = _sound_source(values["-s"])
    if not device:
        return core.fail("shima song recognition: source unavailable", 1)
    folder = core.private_temp("songrec-")
    raw, mp3 = folder / "recording.raw", folder / "recording.mp3"
    _stoppable()
    capture = None
    try:
        with open(raw, "wb") as sink:
            capture = subprocess.Popen(["parec", f"--device={device}", "--format=s16le",
                                        "--rate=44100", "--channels=2"], stdout=sink,
                                       preexec_fn=core.pdeathsig)
        deadline = time.monotonic() + total
        while time.monotonic() < deadline:
            try:
                capture.wait(timeout=max(0, min(interval, deadline - time.monotonic())))
                return 1
            except subprocess.TimeoutExpired:
                pass
            code = core.run(["ffmpeg", "-f", "s16le", "-ar", "44100", "-ac", "2", "-i", str(raw),
                             "-acodec", "libmp3lame", "-y", "-hide_banner", "-loglevel", "error",
                             str(mp3)], timeout=60)[0]
            if code == 0:
                data = core.run(["songrec", "recognize", "-j", str(mp3)], timeout=60)[1]
                if _match(data):
                    core.say(data.decode("utf-8", "replace").strip())
                    return 0
        return 0
    except _Stopped:
        return 0
    finally:
        if capture:
            _end(capture)
        shutil.rmtree(folder, ignore_errors=True)
