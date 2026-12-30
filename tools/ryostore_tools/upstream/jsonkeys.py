"""Three-way merge of a .json file by key path. Ryoku's text is patched where upstream changed a key, so its
order and layout stay; a key both sides changed differently leaves the whole file to the line merge."""
from __future__ import annotations

import json
from json.decoder import scanstring
import re


SPACE = re.compile(r"[ \t\r\n]*")
DECODER = json.JSONDecoder()
MISSING = object()


class _Clash(ValueError):
    pass


def _once(pairs: list) -> dict:
    if len(result := dict(pairs)) != len(pairs):
        raise _Clash("a key is there twice")
    return result


def _entries(text: str) -> tuple[dict[str, tuple[str, str, str]], str]:
    """{key: (space before it, `"key": `, value text)} of the object `text` is, and the space before its `}`."""
    entries, at = {}, 1
    while True:
        start = SPACE.match(text, at).end()
        if text[start] == "}":
            return entries, text[at:start]
        key, after = scanstring(text, start + 1)
        value = SPACE.match(text, SPACE.match(text, after).end() + 1).end()
        end = DECODER.raw_decode(text, value)[1]
        entries[key] = (text[at:start], text[start:value], text[value:end])
        after = SPACE.match(text, end).end()
        if text[after] == "}":
            return entries, text[end:after]
        at = after + 1


def _same(one, other) -> bool:
    if one is MISSING or other is MISSING:
        return one is other
    return json.dumps(one, sort_keys=True) == json.dumps(other, sort_keys=True)


def _patch(base: dict, ours: str, theirs: str) -> str:
    mine, tail = _entries(ours)
    new, their_tail = _entries(theirs)
    empty = not mine
    order = list(mine)
    for at, key in enumerate(new):
        if key not in mine:
            before = [k for k in list(new)[:at] if k in order]
            order.insert(order.index(before[-1]) + 1 if before else 0, key)
    lead = next(iter(mine.values()), (None,))[0]
    rows = []
    for key in order:
        was = base.get(key, MISSING)
        old, now = (json.loads(side[key][2]) if key in side else MISSING for side in (mine, new))
        row = mine.get(key)
        if _same(now, was) or _same(old, now):
            pass
        elif isinstance(old, dict) and isinstance(now, dict) and (was is MISSING or isinstance(was, dict)):
            row = (row[0], row[1], _patch(was if was is not MISSING else {}, row[2], new[key][2]))
        elif not _same(old, was):
            raise _Clash(key)
        elif now is MISSING:
            row = None
        else:
            row = (row[0], row[1], new[key][2]) if row else (lead if lead is not None else new[key][0], new[key][1], new[key][2])
        if row:
            rows.append("".join(row))
    return "{" + ",".join(rows) + (their_tail if empty and rows else tail) + "}"


def merge(base: bytes, ours: bytes, theirs: bytes) -> bytes | None:
    """The merged file, or None when the three are not objects that merge key by key."""
    try:
        texts = [data.decode() for data in (base, ours, theirs)]
        values = [json.loads(text, object_pairs_hook=_once) for text in texts]
        if not all(isinstance(value, dict) for value in values):
            return None
        first, last = texts[1].index("{"), texts[1].rindex("}") + 1
        patched = _patch(values[0], texts[1][first:last], texts[2].strip())
        result = texts[1][:first] + patched + texts[1][last:]
        json.loads(result, object_pairs_hook=_once)
    except ValueError:
        return None
    return result.encode()
