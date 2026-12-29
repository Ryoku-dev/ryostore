#!/usr/bin/env python3
"""The chat request the AI sidebar streams, and the provider model catalogue.

A key never sits in an argument: it comes from the caller's environment and is
only ever placed in a header or a query the helper itself builds. Nothing here
prints a URL that carries a key.
"""
from __future__ import annotations

import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

from . import core

GEMINI_HOST = "generativelanguage.googleapis.com"
UPLOAD_START = f"https://{GEMINI_HOST}/upload/v1beta/files"
LOCALE = re.compile(r"^[A-Za-z0-9_-]+$")
INSTRUCTION = (
    "You are to translate the user interface of a **desktop shell** into {locale}. "
    "Return a JSON object mapping each original English key to its translation. "
    "Keep placeholders like %1 and {{var}} exactly, keep the same keys, and do not "
    "add or drop any."
)


def _no_redirect():
    class Stop(urllib.request.HTTPRedirectHandler):
        def redirect_request(self, req, fp, code, msg, headers, newurl):
            return None

    return urllib.request.build_opener(Stop())


def _authorize(request, scheme: str, key: str) -> str:
    if scheme in ("", "none"):
        return ""
    if not key:
        return "missing API credential"
    if scheme == "bearer":
        request.add_header("Authorization", "Bearer " + key)
    elif scheme == "anthropic":
        request.add_header("x-api-key", key)
        request.add_header("anthropic-version", "2023-06-01")
    elif scheme == "gemini-header":
        request.add_header("x-goog-api-key", key)
    elif scheme == "gemini-query":
        parts = urllib.parse.urlsplit(request.full_url)
        query = dict(urllib.parse.parse_qsl(parts.query))
        query["key"] = key
        request.full_url = urllib.parse.urlunsplit(
            (parts.scheme, parts.netloc, parts.path, urllib.parse.urlencode(query), ""))
    else:
        return "unsupported authentication scheme"
    return ""


def _endpoint(raw: str):
    parts = urllib.parse.urlsplit(raw or "")
    if parts.scheme not in ("http", "https") or not parts.netloc or "@" in parts.netloc:
        return None
    return parts


def _upload(opener, key: str, path: str):
    """Gemini's resumable Files API. Returns (uri, mime) or an error string."""
    try:
        info = os.stat(path)
        if not os.path.isfile(path):
            return None, "attachment is not a regular file"
        with open(path, "rb") as handle:
            head = handle.read(512)
    except OSError:
        return None, "cannot open attachment"
    mime = _guess_mime(path, head)
    start = urllib.request.Request(UPLOAD_START, data=b'{"file":{"display_name":"Image"}}',
                                   method="POST")
    start.add_header("x-goog-api-key", key)
    start.add_header("Content-Type", "application/json")
    start.add_header("X-Goog-Upload-Protocol", "resumable")
    start.add_header("X-Goog-Upload-Command", "start")
    start.add_header("X-Goog-Upload-Header-Content-Length", str(info.st_size))
    start.add_header("X-Goog-Upload-Header-Content-Type", mime)
    try:
        with opener.open(start, timeout=60) as done:
            location = done.headers.get("X-Goog-Upload-URL", "")
    except (urllib.error.HTTPError, OSError, ValueError):
        return None, "attachment upload could not start"
    target = _endpoint(location)
    if target is None or target.scheme != "https" or target.netloc != GEMINI_HOST:
        return None, "invalid attachment upload URL"
    with open(path, "rb") as handle:
        body = handle.read()
    upload = urllib.request.Request(location, data=body, method="POST")
    upload.add_header("x-goog-api-key", key)
    upload.add_header("Content-Type", mime)
    upload.add_header("X-Goog-Upload-Offset", "0")
    upload.add_header("X-Goog-Upload-Command", "upload, finalize")
    try:
        with opener.open(upload, timeout=120) as done:
            reply = json.loads(done.read(1 << 20) or b"{}")
    except (urllib.error.HTTPError, OSError, ValueError):
        return None, "attachment upload failed"
    file = reply.get("file") if isinstance(reply, dict) else None
    if not isinstance(file, dict) or not file.get("uri"):
        return None, "invalid attachment upload response"
    return (file["uri"], file.get("mimeType") or mime), ""


def _guess_mime(path: str, head: bytes) -> str:
    if head[:3] == b"\xff\xd8\xff":
        return "image/jpeg"
    if head[:8] == b"\x89PNG\r\n\x1a\n":
        return "image/png"
    if head[:4] == b"RIFF" and head[8:12] == b"WEBP":
        return "image/webp"
    if head[:6] in (b"GIF87a", b"GIF89a"):
        return "image/gif"
    return {".jpg": "image/jpeg", ".jpeg": "image/jpeg", ".webp": "image/webp",
            ".gif": "image/gif"}.get(os.path.splitext(path)[1].lower(), "application/octet-stream")


def _attach(payload: dict, uri: str, mime: str):
    """Fill the placeholder the caller put in the last message, never other text."""
    contents = payload.get("contents")
    if not isinstance(contents, list) or not contents:
        return None
    last = contents[-1]
    parts = last.get("parts") if isinstance(last, dict) else None
    if not isinstance(parts, list):
        return None
    for part in parts:
        data = part.get("file_data") if isinstance(part, dict) else None
        if (isinstance(data, dict) and data.get("file_uri") == "{{ fileUriVarName }}"
                and data.get("mime_type") == "{{ fileMimeTypeVarName }}"):
            part["file_data"] = {"file_uri": uri, "mime_type": mime}
            return payload
    return None


def request(args):
    """__ai-request: one POST, the body streamed out, then the status marker."""
    if args:
        return core.fail("usage: shima __ai-request < request.json", 2)
    try:
        body = sys.stdin.read(64 << 20)
        call = json.loads(body)
    except (OSError, ValueError):
        return core.fail("shima AI: invalid request", 1)
    if not isinstance(call, dict):
        return core.fail("shima AI: invalid request", 1)
    target = _endpoint(str(call.get("endpoint", "")))
    if target is None:
        return core.fail("shima AI: invalid HTTP endpoint", 1)
    payload = call.get("payload")
    if not isinstance(payload, (dict, list, str, int, float, bool)) and payload is not None:
        return core.fail("shima AI: invalid request payload", 1)
    try:
        encoded = json.dumps(payload).encode()
    except (TypeError, ValueError):
        return core.fail("shima AI: invalid request payload", 1)
    key = os.environ.get("API_KEY", "")
    scheme = str(call.get("auth", ""))
    opener = _no_redirect()
    attachment = str(call.get("attachment", ""))
    if attachment:
        if (target.scheme != "https" or target.netloc != GEMINI_HOST or not key
                or scheme not in ("gemini-query", "gemini-header")):
            return core.fail("shima AI: attachments require the official Gemini endpoint", 1)
        file, error = _upload(opener, key, attachment)
        if file is None:
            return core.fail(f"shima AI: {error}", 1)
        filled = _attach(payload, file[0], file[1]) if isinstance(payload, dict) else None
        if filled is None:
            return core.fail("shima AI: missing attachment placeholder", 1)
        encoded = json.dumps(filled).encode()
        core.dump({"uploadedFile": {"uri": file[0], "mimeType": file[1]}})
        sys.stdout.write(",\n")
        sys.stdout.flush()
    headers = {str(k): str(v) for k, v in (call.get("headers") or {}).items() if str(v)}
    body = urllib.request.Request(urllib.parse.urlunsplit(target), data=encoded, method="POST")
    for name, value in headers.items():
        body.add_header(name, value)
    if not any(name.lower() == "content-type" for name in headers):
        body.add_header("Content-Type", "application/json")
    error = _authorize(body, scheme, key)
    if error:
        return core.fail(f"shima AI: {error}", 1)
    try:
        answer = opener.open(body, timeout=150)
    except urllib.error.HTTPError as refused:
        answer = refused
    except Exception:
        # A URL may carry a query key, so the real reason never leaves here.
        return core.fail("shima AI: AI endpoint connection failed", 1)
    try:
        # The sidebar renders the reply as it arrives.
        with answer:
            while chunk := answer.read1(65536):
                sys.stdout.buffer.write(chunk)
                sys.stdout.buffer.flush()
    except Exception:
        return core.fail("shima AI: AI response stream interrupted", 1)
    finally:
        sys.stdout.buffer.write(f"\n__INIR_HTTP_STATUS__:{answer.status}\n".encode())
        sys.stdout.buffer.flush()
    return 0


def gemini_translate(args):
    """__gemini-translate: needs the gemini CLI, which Ryoku does not ship."""
    if len(args) < 2 or not LOCALE.match(args[1] or ""):
        return core.fail("usage: shima __gemini-translate SHELL_ROOT LOCALE [MODEL]", 2)
    return core.fail("shima: automatic translation needs the gemini command line, which is"
                     " not on this desktop; edit the translation files in Settings instead", 127)


def _truthy(value) -> bool:
    if value is None or value is False:
        return False
    if isinstance(value, (int, float)):
        return value != 0
    if isinstance(value, str):
        return bool(value)
    return bool(value)


def _text(row, key: str, fallback: str = "") -> str:
    value = row.get(key) if isinstance(row, dict) else None
    if not _truthy(value):
        return fallback
    return value if isinstance(value, str) else json.dumps(value)


def _int(row, key: str) -> int:
    value = row.get(key) if isinstance(row, dict) else None
    if isinstance(value, bool):
        return int(value)
    if isinstance(value, (int, float)):
        return int(value)
    try:
        return int(str(value).strip())
    except (TypeError, ValueError):
        return 0


def _caps(**overrides) -> dict:
    found = {"chat": "supported", "vision": "unknown", "audioInput": "unknown",
             "toolCalling": "unknown", "webSearch": "unknown",
             "structuredOutput": "unknown", "reasoning": "unknown"}
    found.update({k: v for k, v in overrides.items() if v is not None})
    return found


def _on(flag: bool, otherwise: str = "unknown") -> str:
    return "supported" if flag else otherwise


def _modalities(raw) -> list:
    out = []
    for item in raw if isinstance(raw, list) else []:
        value = (item if isinstance(item, str) else json.dumps(item)).strip().lower()
        value = {"image_url": "image", "images": "image", "audio_url": "audio"}.get(value, value)
        if value and value not in out:
            out.append(value)
    return out


def _base(ctx: dict, remote_id: str, display: str, description: str) -> dict:
    return {"providerId": ctx["provider-id"], "remoteId": remote_id,
            "displayName": display or remote_id, "description": description,
            "endpoint": ctx["chat-endpoint"], "apiFormat": ctx["api-format"],
            "authScheme": "strategy", "requiresKey": ctx["requires-key"],
            "keyId": ctx["key-id"], "local": ctx["local"], "free": ctx["local"],
            "inputModalities": ["text"], "outputModalities": ["text"],
            "capabilities": _caps(), "contextTokens": 0, "maxOutputTokens": 0,
            "pricing": {}, "expiresAt": "", "status": "available", "source": "live"}


def _discover_openrouter(payload, ctx):
    models = []
    for row in payload.get("data") or []:
        if not isinstance(row, dict):
            continue
        remote_id = _text(row, "id").strip()
        if not remote_id:
            continue
        item = _base(ctx, remote_id, _text(row, "name", remote_id), _text(row, "description"))
        arch = row.get("architecture") or {}
        input_raw = arch.get("input_modalities")
        if _truthy(input_raw):
            input_list = _modalities(input_raw)
        else:
            modality = str(arch.get("modality") or "").split("->")[0]
            input_list = _modalities([modality])
        output_list = _modalities(arch.get("output_modalities"))
        if input_list:
            item["inputModalities"] = input_list
        if output_list:
            item["outputModalities"] = output_list
        takes = lambda kind: kind in (item["inputModalities"] or [])
        params = {str(v).lower() for v in (row.get("supported_parameters") or [])}
        item["capabilities"] = _caps(
            vision=_on(takes("image"), "unsupported"),
            audioInput=_on(takes("audio"), "unsupported"),
            toolCalling=_on(bool({"tools", "tool_choice"} & params)),
            webSearch=_on(bool({"web_search", "web_search_options"} & params)),
            structuredOutput=_on(bool({"response_format", "structured_outputs"} & params)),
            reasoning=_on(bool({"reasoning", "include_reasoning"} & params)))
        item["contextTokens"] = _int(row, "context_length")
        item["maxOutputTokens"] = _int(row.get("top_provider") or {}, "max_completion_tokens")
        pricing = row.get("pricing") if _truthy(row.get("pricing")) else {}
        item["free"] = (str(pricing.get("prompt", "")).strip() == "0"
                        and str(pricing.get("completion", "")).strip() == "0")
        item["pricing"] = pricing
        item["expiresAt"] = _text(row, "expiration_date")
        models.append(item)
    return models


def _discover_ollama(payload, ctx):
    models = []
    for row in payload.get("models") or []:
        if not isinstance(row, dict):
            continue
        remote_id = _text(row, "model", _text(row, "name")).strip()
        if not remote_id:
            continue
        details = row.get("details") or {}
        size, quant = _text(details, "parameter_size"), _text(details, "quantization_level")
        item = _base(ctx, remote_id, remote_id, " · ".join(v for v in (size, quant) if v))
        lowered = remote_id.lower()
        item["capabilities"] = _caps(
            vision=_on(any(t in lowered for t in ("vision", "-vl", ":vl"))),
            reasoning=_on(any(t in lowered for t in ("reason", "thinking", "deepseek-r1"))))
        item["free"] = True
        item["sizeBytes"] = _int(row, "size")
        item["parameterSize"] = size
        item["quantization"] = quant
        models.append(item)
    return models


def _discover_gemini(payload, ctx):
    models = []
    for row in payload.get("models") or []:
        if not isinstance(row, dict):
            continue
        full = _text(row, "name")
        remote_id = full[7:] if full.startswith("models/") else full
        remote_id = remote_id.strip()
        methods = row.get("supportedGenerationMethods") or []
        if not remote_id or not ({"generateContent", "streamGenerateContent"} & set(methods)):
            continue
        item = _base(ctx, remote_id, _text(row, "displayName", remote_id),
                     _text(row, "description"))
        item["endpoint"] = ctx["chat-endpoint"].replace("{model}", remote_id)
        item["contextTokens"] = _int(row, "inputTokenLimit")
        item["maxOutputTokens"] = _int(row, "outputTokenLimit")
        item["capabilities"] = _caps(
            toolCalling="supported", webSearch="supported", structuredOutput="supported",
            reasoning=_on(any(t in remote_id.lower() for t in ("2.5", "3", "thinking"))))
        models.append(item)
    return models


def _friendly(remote_id: str) -> str:
    acronyms = ("gpt", "glm", "kimi", "qwen", "mimo", "hy", "ai")
    words = []
    for word in remote_id.replace("/", " ").replace("-", " ").split():
        words.append(word.upper() if word.lower() in acronyms else word.capitalize())
    return " ".join(words)


def _discover_opencode(payload, ctx):
    is_go = ctx["provider-id"] == "opencode-go"
    base = "https://opencode.ai/zen/go/v1" if is_go else "https://opencode.ai/zen/v1"
    models = []
    for row in payload.get("data") or []:
        if isinstance(row, dict):
            remote_id = _text(row, "id").strip()
        elif _truthy(row):
            remote_id = (row if isinstance(row, str) else json.dumps(row)).strip()
        else:
            continue
        if not remote_id:
            continue
        lowered = remote_id.lower()
        if is_go:
            if lowered.startswith(("minimax-", "qwen")):
                endpoint, api_format = f"{base}/messages", "anthropic"
            else:
                endpoint, api_format = f"{base}/chat/completions", "openai"
        elif lowered.startswith("gpt-"):
            endpoint, api_format = f"{base}/responses", "openai-response"
        elif lowered.startswith(("claude-", "qwen")):
            endpoint, api_format = f"{base}/messages", "anthropic"
        elif lowered.startswith("gemini-"):
            endpoint = f"{base}/models/{remote_id}:streamGenerateContent"
            api_format = "gemini"
        else:
            endpoint, api_format = f"{base}/chat/completions", "openai"
        item = _base(ctx, remote_id, _friendly(remote_id), "")
        item["endpoint"] = endpoint
        item["apiFormat"] = api_format
        item["authScheme"] = {"anthropic": "anthropic",
                              "gemini": "gemini-header"}.get(api_format, "bearer")
        item["free"] = not is_go and lowered.endswith("-free")
        item["capabilities"] = _caps(
            toolCalling="supported",
            reasoning=_on(any(t in lowered for t in
                              ("gpt-5", "claude-", "deepseek", "glm-5", "kimi-"))),
            structuredOutput=_on(api_format in ("openai", "openai-response")))
        models.append(item)
    return models


def _discover_generic(payload, ctx):
    rows = []
    if isinstance(payload, dict):
        for key in ("data", "models"):
            if _truthy(payload.get(key)):
                rows = payload[key]
                break
    elif isinstance(payload, list):
        rows = payload
    models = []
    for row in rows if isinstance(rows, list) else []:
        if isinstance(row, str):
            remote_id, display, description = row, row, ""
        elif isinstance(row, dict):
            remote_id = _text(row, "id", _text(row, "name", _text(row, "model")))
            display = _text(row, "display_name", _text(row, "name", remote_id))
            description = _text(row, "description")
        else:
            continue
        remote_id = remote_id.strip()
        if not remote_id:
            continue
        item = _base(ctx, remote_id, display, description)
        if isinstance(row, dict):
            item["contextTokens"] = _int(row, "context_length") or _int(row,
                                                                        "max_context_length")
            cap = row.get("capabilities")
            if isinstance(cap, dict):
                item["capabilities"] = _caps(
                    vision=_on(_truthy(cap.get("vision"))),
                    toolCalling=_on(_truthy(cap.get("function_calling"))),
                    structuredOutput=_on(_truthy(cap.get("json_schema"))))
        models.append(item)
    return models


def _headers(kind: str, key: str) -> dict:
    found = {"Accept": "application/json", "User-Agent": "Shima/AI-Catalog"}
    if not key:
        return found
    if kind == "anthropic":
        found.update({"x-api-key": key, "anthropic-version": "2023-06-01"})
    elif kind == "gemini":
        found["x-goog-api-key"] = key
    else:
        found["Authorization"] = f"Bearer {key}"
    return found


def provider_models(args):
    """discover-provider-models: the models behind one endpoint, as the catalog wants."""
    flags = set()
    values = {}
    index = 0
    known = ("provider-id", "kind", "models-url", "chat-endpoint", "api-format", "key-id",
             "auth-scheme", "timeout")
    while index < len(args):
        arg = args[index]
        if arg in ("--requires-key", "--public-catalog", "--local"):
            flags.add(arg[2:])
        elif arg.startswith("--"):
            name = arg[2:]
            if name not in known or index + 1 >= len(args):
                if name not in known:
                    return core.fail(f"discover-provider-models: unrecognized argument {arg}", 2)
                return core.fail(f"discover-provider-models: --{name} expects a value", 2)
            values[name] = args[index + 1]
            index += 1
        else:
            return core.fail(f"discover-provider-models: unrecognized argument {arg}", 2)
        index += 1
    for name in ("provider-id", "kind", "models-url", "chat-endpoint"):
        if name not in values:
            return core.fail(f"discover-provider-models: --{name} is required", 2)
    ctx = {"provider-id": values["provider-id"], "kind": values["kind"],
           "chat-endpoint": values["chat-endpoint"],
           "api-format": values.get("api-format", "openai"),
           "requires-key": "requires-key" in flags, "key-id": values.get("key-id", ""),
           "local": "local" in flags}
    result = {"providerId": ctx["provider-id"], "ok": False, "models": [], "error": "",
              "fetchedAt": int(time.time())}
    key = os.environ.get("INIR_AI_PROVIDER_KEY", "")
    if ctx["requires-key"] and not key and "public-catalog" not in flags:
        result["error"] = "missing-key"
        core.dump(result)
        return 0
    url = values["models-url"]
    if ctx["kind"] == "gemini" and key and "key=" not in url:
        joiner = "&" if "?" in url else "?"
        url = f"{url}{joiner}key={urllib.parse.quote(key, safe='/')}"
    try:
        seconds = float(values.get("timeout", "8.0"))
    except ValueError:
        seconds = 8.0
    request = urllib.request.Request(url, headers=_headers(ctx["kind"], key), method="GET")
    try:
        with _no_redirect().open(request, timeout=seconds) as answer:
            status, raw = answer.status, answer.read(16 << 20)
    except urllib.error.HTTPError as answer:
        result["error"] = f"http-{answer.code}"
        core.dump(result)
        return 0
    except Exception as error:
        result["error"] = f"network-{type(error).__name__.lower()}"
        core.dump(result)
        return 0
    try:
        payload = json.loads(raw)
    except ValueError as error:
        result["error"] = f"invalid-response-{error}"
        core.dump(result)
        return 0
    found = {"openrouter": _discover_openrouter, "ollama": _discover_ollama,
             "gemini": _discover_gemini}.get(ctx["kind"])
    if found is None and ctx["kind"] in ("opencode-zen", "opencode-go"):
        found = _discover_opencode
    models = found(payload, ctx) if found else _discover_generic(payload, ctx)
    scheme = values.get("auth-scheme", "strategy")
    for model in models:
        if model.get("authScheme") in ("", "strategy"):
            model["authScheme"] = scheme
    result["ok"] = True
    result["models"] = models
    core.dump(result)
    return 0
