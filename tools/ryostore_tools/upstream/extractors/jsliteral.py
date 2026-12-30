"""Strict reader for the JavaScript literal subset QML registries are written in.

Objects, arrays, strings, numbers, booleans and null are read as Python values.
A few calls evaluate statically: `String.fromCodePoint(0x...)`,
`Translation.tr("...")`, `I18n.t(key[, default])`, `Qt.resolvedUrl("...")` and
the `typeof X !== "undefined" ? A : B` guard (A is taken). Any other expression
is kept as an opaque `Expr`; an extractor that needs that value fails on it.
Malformed literals (spread, shorthand keys, methods, holes, duplicate keys) fail.
"""
from __future__ import annotations

from dataclasses import dataclass
import re


class LiteralError(ValueError):
    pass


@dataclass(frozen=True)
class Expr:
    text: str


@dataclass(frozen=True)
class I18nRef:
    key: str
    default: str | None


@dataclass(frozen=True)
class ResolvedUrl:
    path: str


@dataclass(frozen=True)
class Token:
    kind: str  # str, num, ident, tmpl, punct
    text: str
    value: object
    start: int
    end: int


_IDENT = re.compile(r"[A-Za-z_$][A-Za-z0-9_$]*")
_NUMBER = re.compile(r"0[xX][0-9A-Fa-f]+|(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?")
_OPERATORS = ("===", "!==", "...", "==", "!=", "&&", "||", "??", "?.", "=>", "<=", ">=")
_ESCAPES = {"n": "\n", "t": "\t", "r": "\r", "b": "\b", "f": "\f", "v": "\v", "0": "\0"}
_DELIMITERS = {",", "}", "]", ")", ";"}


class _Lexer:
    def __init__(self, text: str, offset: int):
        self.text, self.pos = text, offset
        self.buffer: list[Token] = []

    def error(self, message: str, position: int | None = None) -> LiteralError:
        position = self.pos if position is None else position
        line = self.text.count("\n", 0, position) + 1
        return LiteralError(f"line {line}: {message}")

    def peek(self) -> Token | None:
        if not self.buffer:
            token = self._scan()
            if token is None:
                return None
            self.buffer.append(token)
        return self.buffer[0]

    def next(self) -> Token:
        token = self.peek()
        if token is None:
            raise self.error("unexpected end of file")
        self.buffer.pop(0)
        return token

    def expect(self, text: str) -> Token:
        token = self.next()
        if token.kind != "punct" or token.text != text:
            raise self.error(f"expected {text!r}, found {token.text!r}", token.start)
        return token

    def _skip(self) -> None:
        text = self.text
        while self.pos < len(text):
            if text[self.pos].isspace():
                self.pos += 1
            elif text.startswith("//", self.pos):
                end = text.find("\n", self.pos)
                self.pos = len(text) if end < 0 else end
            elif text.startswith("/*", self.pos):
                end = text.find("*/", self.pos + 2)
                if end < 0:
                    raise self.error("unterminated comment")
                self.pos = end + 2
            else:
                return

    def _scan(self) -> Token | None:
        self._skip()
        text, start = self.text, self.pos
        if start >= len(text):
            return None
        char = text[start]
        if char in "\"'":
            value, end = self._string(start, char)
            self.pos = end
            return Token("str", text[start:end], value, start, end)
        if char == "`":
            end = start + 1
            while end < len(text) and text[end] != "`":
                end += 2 if text[end] == "\\" else 1
            if end >= len(text):
                raise self.error("unterminated template literal", start)
            self.pos = end + 1
            return Token("tmpl", text[start:end + 1], None, start, end + 1)
        match = _NUMBER.match(text, start)
        if match and (char.isdigit() or match.end() > start + 1):
            self.pos = match.end()
            raw = match.group()
            value = int(raw, 16) if raw[:2].lower() == "0x" else (float(raw) if any(c in raw for c in ".eE") else int(raw))
            return Token("num", raw, value, start, self.pos)
        match = _IDENT.match(text, start)
        if match:
            self.pos = match.end()
            return Token("ident", match.group(), match.group(), start, self.pos)
        for operator in _OPERATORS:
            if text.startswith(operator, start):
                self.pos = start + len(operator)
                return Token("punct", operator, operator, start, self.pos)
        self.pos = start + 1
        return Token("punct", char, char, start, self.pos)

    def _string(self, start: int, quote: str) -> tuple[str, int]:
        text, index, out = self.text, start + 1, []
        while index < len(text):
            char = text[index]
            if char == quote:
                return "".join(out), index + 1
            if char == "\n":
                break
            if char != "\\":
                out.append(char)
                index += 1
                continue
            escape = text[index + 1:index + 2]
            if escape in _ESCAPES:
                out.append(_ESCAPES[escape])
                index += 2
            elif escape == "x":
                out.append(chr(int(text[index + 2:index + 4], 16)))
                index += 4
            elif escape == "u" and text[index + 2:index + 3] == "{":
                close = text.index("}", index)
                out.append(chr(int(text[index + 3:close], 16)))
                index = close + 1
            elif escape == "u":
                out.append(chr(int(text[index + 2:index + 6], 16)))
                index += 6
            elif escape == "\n":
                index += 2
            else:
                out.append(escape)
                index += 2
        raise self.error("unterminated string", start)


class _Parser:
    def __init__(self, text: str, offset: int):
        self.lexer = _Lexer(text, offset)
        self.text = text

    def value(self) -> object:
        token = self.lexer.peek()
        if token is None:
            raise self.lexer.error("expected a value")
        if token.kind == "punct" and token.text == "{":
            return self.object()
        if token.kind == "punct" and token.text == "[":
            return self.array()
        return self.expression()

    def object(self) -> dict:
        self.lexer.expect("{")
        result: dict = {}
        while True:
            token = self.lexer.next()
            if token.kind == "punct" and token.text == "}":
                return result
            if token.kind not in ("str", "ident", "num"):
                raise self.lexer.error(f"unsupported object member {token.text!r}", token.start)
            key = str(token.value)
            if key in result:
                raise self.lexer.error(f"duplicate key {key!r}", token.start)
            colon = self.lexer.next()
            if colon.kind != "punct" or colon.text != ":":
                raise self.lexer.error(f"unsupported member syntax after {key!r}", colon.start)
            result[key] = self.value()
            self._separator("}")

    def array(self) -> list:
        self.lexer.expect("[")
        result: list = []
        while True:
            token = self.lexer.peek()
            if token is not None and token.kind == "punct" and token.text == "]":
                self.lexer.next()
                return result
            if token is not None and token.kind == "punct" and token.text in (",", "..."):
                raise self.lexer.error(f"unsupported array element {token.text!r}", token.start)
            result.append(self.value())
            self._separator("]")

    def _separator(self, close: str) -> None:
        token = self.lexer.peek()
        if token is not None and token.kind == "punct" and token.text == ",":
            self.lexer.next()
        elif token is None or token.kind != "punct" or token.text != close:
            found = "end of file" if token is None else repr(token.text)
            raise self.lexer.error(f"expected ',' or {close!r}, found {found}", None if token is None else token.start)

    def expression(self) -> object:
        tokens: list[Token] = []
        depth = 0
        while True:
            token = self.lexer.peek()
            if token is None:
                raise self.lexer.error("unterminated expression")
            if token.kind == "punct":
                if depth == 0 and token.text in _DELIMITERS:
                    break
                if token.text in "([{":
                    depth += 1
                elif token.text in ")]}":
                    depth -= 1
            tokens.append(self.lexer.next())
        if not tokens:
            raise self.lexer.error("expected a value")
        return _interpret(tokens, self.text)


def _is(token: Token, kind: str, text: str | None = None) -> bool:
    return token.kind == kind and (text is None or token.text == text)


def _call(tokens: list[Token], owner: str, method: str) -> list[Token] | None:
    """The argument tokens of `owner.method(...)` spanning all of `tokens`."""
    if len(tokens) >= 5 and _is(tokens[0], "ident", owner) and _is(tokens[1], "punct", ".") \
            and _is(tokens[2], "ident", method) and _is(tokens[3], "punct", "(") and _is(tokens[-1], "punct", ")"):
        return tokens[4:-1]
    return None


def _interpret(tokens: list[Token], text: str) -> object:
    if len(tokens) == 1:
        token = tokens[0]
        if token.kind in ("str", "num"):
            return token.value
        if token.kind == "ident" and token.text in ("true", "false", "null"):
            return {"true": True, "false": False, "null": None}[token.text]
    if len(tokens) == 2 and _is(tokens[0], "punct", "-") and tokens[1].kind == "num":
        return -tokens[1].value
    arguments = _call(tokens, "String", "fromCodePoint")
    if arguments is not None and arguments and all(
            (t.kind == "num" and isinstance(t.value, int)) if i % 2 == 0 else _is(t, "punct", ",") for i, t in enumerate(arguments)):
        return "".join(chr(t.value) for t in arguments[::2])
    arguments = _call(tokens, "Translation", "tr")
    if arguments is not None and len(arguments) == 1 and arguments[0].kind == "str":
        return arguments[0].value
    arguments = _call(tokens, "Qt", "resolvedUrl")
    if arguments is not None and len(arguments) == 1 and arguments[0].kind == "str":
        return ResolvedUrl(arguments[0].value)
    arguments = _call(tokens, "I18n", "t")
    if arguments is not None:
        if len(arguments) == 1 and arguments[0].kind == "str":
            return I18nRef(arguments[0].value, None)
        if len(arguments) == 3 and arguments[0].kind == "str" and _is(arguments[1], "punct", ",") and arguments[2].kind == "str":
            return I18nRef(arguments[0].value, arguments[2].value)
    if len(tokens) > 5 and _is(tokens[0], "ident", "typeof") and tokens[1].kind == "ident" \
            and tokens[2].kind == "punct" and tokens[2].text in ("!==", "!=") \
            and _is(tokens[3], "str") and tokens[3].value == "undefined" and _is(tokens[4], "punct", "?"):
        rest, depth = tokens[5:], 0
        for index, token in enumerate(rest):
            if token.kind == "punct" and token.text in "([{":
                depth += 1
            elif token.kind == "punct" and token.text in ")]}":
                depth -= 1
            elif depth == 0 and _is(token, "punct", ":") and index:
                return _interpret(rest[:index], text)
    return Expr(text[tokens[0].start:tokens[-1].end])


def _read_at(text: str, offset: int, name: str) -> object:
    parser = _Parser(text, offset)
    try:
        token = parser.lexer.peek()
        if token is not None and _is(token, "punct", "("):
            parser.lexer.next()
            value = parser.value()
            parser.lexer.expect(")")
        else:
            value = parser.value()
    except LiteralError:
        raise
    except (ValueError, IndexError) as error:
        raise LiteralError(f"`{name}`: malformed escape: {error}") from error
    if not isinstance(value, (dict, list)):
        raise LiteralError(f"`{name}` is not an object or array literal")
    return value


def read_property(text: str, name: str) -> object:
    """The literal value of the QML `property var <name>`, which must appear once."""
    matches = list(re.finditer(rf"(?m)^[ \t]*(?:readonly[ \t]+)?property[ \t]+var[ \t]+{re.escape(name)}[ \t]*:", text))
    if len(matches) != 1:
        raise LiteralError(f"expected exactly one `property var {name}`, found {len(matches)}")
    return _read_at(text, matches[0].end(), name)


def read_var(text: str, name: str) -> object:
    """The literal value of a top-level JavaScript `var|let|const <name> = ...`
    (a `.pragma library` data file), which must appear once."""
    matches = list(re.finditer(rf"(?m)^(?:var|let|const)[ \t]+{re.escape(name)}[ \t]*=", text))
    if len(matches) != 1:
        raise LiteralError(f"expected exactly one top-level `var {name} =`, found {len(matches)}")
    return _read_at(text, matches[0].end(), name)


def read_palette_ternary(text: str, function: str) -> tuple[list, list] | None:
    """The two array literals of `flag ? [...] : [...]` inside `function <name>`,
    in source order; None when the file has no such function."""
    start = re.search(rf"(?m)^function[ \t]+{re.escape(function)}[ \t]*\(", text)
    if not start:
        return None
    ternary = re.compile(r"\?[ \t\r\n]*(?=\[)").search(text, start.end())
    if not ternary:
        raise LiteralError(f"`{function}`: expected `flag ? [...] : [...]`")
    parser = _Parser(text, ternary.end())
    first = parser.array()
    parser.lexer.expect(":")
    return first, parser.array()
