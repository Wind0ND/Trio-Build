#!/usr/bin/env python3
"""Deterministic Kotlin -> Swift translator for the recovered vendor cores.

The sources (SibionicsExactV115GClip.kt, SibionicsExactV115GCore.kt,
v116a/SibionicsExactV116A.kt) are the recovered vendor pipeline: the first two are
mechanically generated/decompiler-shaped, the third is a hand-written managed port.
They use a bounded subset of Kotlin, and this script translates exactly that subset.
It is not a general Kotlin transpiler: any construct outside the subset is a hard
error that names the source line, so a silent mistranslation cannot ship.

Usage (from the JugglucoNG checkout root):

    python3 Scripts/port-vendor-cores.py \
        Common/src/main/java/tk/glucodata/drivers/sibionics/SibionicsExactV115GCore.kt \
        --output SibionicsCore/Sources/SibionicsCore/Pipeline/Vendor/SibionicsExactV115GCore.swift \
        --commit "$(git rev-parse HEAD)" \
        --source-label Common/src/main/java/tk/glucodata/drivers/sibionics/SibionicsExactV115GCore.kt

    # verify the committed output is byte-identical to a fresh run
    python3 Scripts/port-vendor-cores.py <source> --output <file> --commit <sha> --check

A generated file carries the source path, source commit and source SHA-256 in its
header. Output is a pure function of (source bytes, --source-label, --commit,
translator version); nothing else is consulted.

Numeric contract (docs/superpowers/specs/2026-11-28-sibionicskit-design.md):
  Kotlin Int            -> Swift Int32, wrapping arithmetic (&+ &- &*)
  Kotlin Long           -> Swift Int64, wrapping arithmetic
  Kotlin Double / Float -> Swift Double / Float, no silent promotion; when a Kotlin
                           operator mixes numeric types the narrower operand is
                           explicitly converted to the promoted type
  Kotlin f32(x)         -> Double(Float(x))           the truncation is the algorithm
  Int.toLong()          -> Int64(x)                   sign-extending
  Long.toInt()          -> Int32(truncatingIfNeeded:) truncating
  Double/Float.toInt()  -> clampToInt32(...)          Kotlin clamps, Swift traps
  Double/Float.toLong() -> clampToInt64(...)
  Integer.compareUnsigned -> compareUnsigned(...) (UInt32 bit-pattern compare)
  kotlin.math.exp/abs/max/min -> Foundation.exp / Swift abs / Swift.max / Swift.min
  kotlin.math.pow(x, y) / x.pow(y) -> Foundation.pow(...) (Float stays Float)
  Kotlin shifts mask the count to the operand width (`shl`/`shr`/`ushr` use
  `& 31` for Int and `& 63` for Long); the emitted Swift masks the same way,
  because Swift's fixed-width shift is not JVM-masked on overshift.
  Kotlin source parens are preserved verbatim, because grouping decides the result
  of the wrapping integer arithmetic and the Float truncations.
  ByteArray             -> ByteBuffer (heap buffer, reference semantics: the
                           recovered code aliases the same bytes through more than
                           one Ptr, which Swift arrays cannot express)
  Ptr.bytes             -> Ptr.buffer (ByteBuffer member rename)
  ByteArray.size        -> ByteBuffer.count
  companion-object members are hoisted to file scope (same file, same names)
  function parameters are unlabeled (`_`) because every Kotlin call site ends up
  positional; a Kotlin *named* argument is validated against the declaration order
  before its label is dropped (Swift data-class structs keep their labels)

The hand-written cores use constructs the generated clip does not:

  * `import` lines are dropped; imports are library/same-package type names the
    translator maps itself (java.io streams, kotlin.math, the two shared value types).
  * nested classes and nested `data class` declarations become nested Swift types.
  * Kotlin `val`/`var` constructor parameters become stored properties; a plain
    constructor parameter is an init-only value. When a property initializer reads
    another property, the initializers are evaluated into locals in source order
    first, because Swift forbids reading `self` before all stored properties are set.
  * `DataInputStream`/`DataOutputStream`/`ByteArrayInputStream`/
    `ByteArrayOutputStream` keep their Kotlin shape; the runtime implements them
    over `ByteBuffer` with java.io's big-endian encoding so snapshots persist across
    the reference implementation and this port.
  * `use { }`, `runCatching { }` and `getOrDefault` are inlined as statements. Kotlin's
    inline lambdas allow non-local `return`; Swift closures do not, so the block is
    flattened into the enclosing function and its `return`s keep their meaning.
    An explicit `error`/`require`/`check` inside `runCatching` is rejected: Kotlin
    would catch it and produce the `getOrDefault` sentinel, but a flattened Swift
    block has no exception to catch. Keep such throws outside transparent blocks.
    The `DataInputStream` readers are total: reading past the end sets an internal
    underflow flag and makes `available()` return a negative sentinel, so the
    generated `available() != 0` guard returns the restore default instead of
    trapping. Other exception sources inside a `runCatching` block are not caught.
  * value-position `if`/`when`/`?: return` are lowered to `if`/`switch` statements
    with a declared target; a subject-less `when` becomes an `if` chain.
  * `FloatArray` becomes `[Float]` via the runtime `floatArray(...)` constructors,
    `System.arraycopy` a self-copy `arraycopy(...)`, and `until`/`step` a `stride`.
  * `?:`, `?.`, `!in`, `++`/`--`, compound assignments, local functions, callable
    references (`f::m`), `and`/`or`/`xor`/`shl`/`shr`/`ushr` are translated.
    `?.` itself is rejected: it is only valid after a null check in Kotlin, and
    lowering it to a plain member call would silently turn a nil result into a
    force-unwrap. Restructure the source with an explicit null check instead.

Declarations named in RUNTIME_SKIP are the shared helper preamble. They are skipped
by name and provided by VendorRuntime.swift, which this script also emits next to
the output; the runtime mirrors the Kotlin preamble line for line. Skipping is not
by name alone: each skipped declaration's token stream must match the recorded
preamble digest and its signature must match RUNTIME_FUNCS, so a core with a
different `f32`, `b`, `sBorrow4` or reader aborts instead of silently borrowing
V115G's helpers. The runtime header records that preamble digest.

File-specific rules:
  * RENAMES gives the recovered top-level production types a Sibionics prefix:
    ExactV115GClip -> SibionicsExactV115GClip, ExactV115GClipResult ->
    SibionicsExactV115GClipResult.
  * EXTERNAL_CLASSES records the shape of types declared in other files
    (`ExactV115GClip`, the two shared pipeline value types) so member access in the
    hand-written cores can be typed. It emits nothing and is overwritten by a class
    of the same name in the translated file.
  * `kotlin.math.*`, `Integer.*`, `Math.pow` and `System.arraycopy` are the only
    Kotlin/Java library calls; they map to Foundation/stdlib/runtime equivalents.
"""

from __future__ import annotations

import argparse
import difflib
import hashlib
import re
import sys
import tempfile
from pathlib import Path

TRANSLATOR_VERSION = "v0.3"
RUNTIME_FILENAME = "VendorRuntime.swift"

# ---------------------------------------------------------------------------
# Names provided by the shared runtime and skipped in the input
# ---------------------------------------------------------------------------

RUNTIME_SKIP = {
    "Ptr",
    "b",
    "C_DONE",
    "f32",
    "uLt",
    "uLe",
    "uGt",
    "uGe",
    "u64ToDouble",
    "sBorrow4",
    "readI32",
    "writeI32",
    "readI64",
    "writeI64",
    "readF32",
    "writeF32",
    "readF64",
    "writeF64",
}

RENAMES = {
    "ExactV115GClip": "SibionicsExactV115GClip",
    "ExactV115GClipResult": "SibionicsExactV115GClipResult",
}

KOTLIN_TO_SWIFT_TYPE = {
    "Int": "Int32",
    "Long": "Int64",
    "Double": "Double",
    "Float": "Float",
    "Boolean": "Bool",
    "ByteArray": "ByteBuffer",
    "Ptr": "Ptr",
    "String": "String",
    "Unit": "Void",
    "Nothing": "Never",
}

# I/O streams used by the hand-written snapshot methods. The translator emits
# calls to these exactly as written; the runtime supplies Java-compatible
# (big-endian) implementations over ByteBuffer.
STREAM_TYPES = {
    "DataInputStream",
    "DataOutputStream",
    "ByteArrayInputStream",
    "ByteArrayOutputStream",
}

RUNTIME_TYPES = {"ByteBuffer", "Ptr", "FloatArray"}

# Types declared outside the translated file but used by it. The values mirror
# the real Swift declarations (the generated clip core and the two shared
# pipeline value types); the translator needs their shape to type member access.
# They are not emitted, and a core that declares the same name wins.
EXTERNAL_CLASSES = {
    "ExactV115GClip": {
        "kind": "class",
        "params": [],
        "fields": {
            "initialSensitivity": "Float",
            "activeSensitivity": "Float",
            "compensationSize": "Float",
            "calibrationBaseline": "Float",
        },
        "methods": {
            "update": ([], ("user", "ExactV115GClipResult")),
            "snapshot": ([], "ByteBuffer"),
            "restore": (["ByteBuffer"], "Bool"),
            "floatAt": (["Int32"], "Float"),
            "intAt": (["Int32"], "Int32"),
            "state": ([], ("user", "ExactV115GClipResult")),
        },
        "method_params": {
            "update": [
                "adjusted", "filter1", "filter2", "filter3", "filter4", "filter5",
                "tempRunningM20", "tempUpAverage", "tempDownAverage", "base", "stageCount",
            ],
        },
    },
    "ExactV115GClipResult": {
        "kind": "data",
        "params": ["initialSensitivity", "activeSensitivity", "compensationSize", "calibrationBaseline"],
        "fields": {
            "initialSensitivity": "Float",
            "activeSensitivity": "Float",
            "compensationSize": "Float",
            "calibrationBaseline": "Float",
        },
        "methods": {},
    },
    "SibionicsChemicalSignal": {
        "kind": "data",
        "params": ["mmol", "qualityFlags"],
        "fields": {"mmol": "Float", "qualityFlags": "Int32"},
        "methods": {},
    },
    "SibionicsSensorObservation": {
        "kind": "data",
        "params": [
            "calibratedMmol", "chemicalMmol", "sensorStateCompensationMmol", "qualityFlags",
            "factorySensitivity", "activeSensitivity", "sensorAgeMinutes", "family",
        ],
        "fields": {
            "calibratedMmol": "Float",
            "chemicalMmol": "Float",
            "sensorStateCompensationMmol": "Float",
            "qualityFlags": "Int32",
            "factorySensitivity": "Float",
            "activeSensitivity": "Float",
            "sensorAgeMinutes": "Int32",
            "family": "Int32",
        },
        "methods": {},
    },
}


# Names that appear as expression receivers because Kotlin allows calling
# static-like members on them (`Float.NaN`, `Integer.compareUnsigned`,
# `System.arraycopy`). They are not variables; the emitter maps their members.
STATIC_NAMES = {
    "Float": "Float",
    "Double": "Double",
    "Int": "Int32",
    "Long": "Int64",
    "Math": "Math",
    "java.lang.Math": "Math",
    "System": "System",
    "Integer": "Integer",
    "String": "String",
    "kotlin.math": "kotlin.math",
    "java.lang.Long": "java.lang.Long",
}


RUNTIME_CONSTANTS = {"C_DONE": "Int32"}

INT_TYPES = {"Int32", "Int64"}
FLOAT_TYPES = {"Double", "Float"}

# Free functions provided by the shared runtime: name -> (parameter types, return type)
RUNTIME_FUNCS = {
    "b": (["Bool"], "Int32"),
    "f32": (["Double"], "Double"),
    "uLt": (["Int32", "Int32"], "Bool"),
    "uLe": (["Int32", "Int32"], "Bool"),
    "uGt": (["Int32", "Int32"], "Bool"),
    "uGe": (["Int32", "Int32"], "Bool"),
    "sBorrow4": (["Int32", "Int32"], "Bool"),
    "u64ToDouble": (["Int64"], "Double"),
    "compareUnsigned": (["Int32", "Int32"], "Int32"),
    "readI32": (["Ptr"], "Int32"),
    "readI64": (["Ptr"], "Int64"),
    "readF32": (["Ptr"], "Double"),
    "readF64": (["Ptr"], "Double"),
    "writeI32": (["Ptr", "Int32"], "Void"),
    "writeI64": (["Ptr", "Int64"], "Void"),
    "writeF32": (["Ptr", "Double"], "Void"),
    "writeF64": (["Ptr", "Double"], "Void"),
}

MODIFIERS = {"private", "internal", "public", "protected", "const", "final", "open", "override"}
DECL_START = MODIFIERS | {"fun", "class", "data", "object", "val", "var", "init", "companion"}

# The digest below is over the token stream of the whole skipped set (names
# sorted), so a body change in any helper aborts. Both V115G and V116A declare
# exactly this preamble; a new core with different helpers must update
# VendorRuntime.swift and this digest together, on purpose.
RUNTIME_PREAMBLE_SHA256 = "05077db062898bbdad4fe43af1ff54886bad8e95b4c6a6940341e44b4c019408"

# Kotlin precedence, loosest first: disjunction, conjunction, equality,
# comparison, named checks (`in`), elvis, infix functions, range, additive,
# multiplicative. Infix functions (`and`, `or`, `xor`, `shl`, `shr`, `ushr`,
# `until`, `downTo`, `step`) bind looser than range and tighter than `?:`.
PRECEDENCE = {
    "||": 1,
    "&&": 2,
    "==": 3,
    "!=": 3,
    "<": 4,
    "<=": 4,
    ">": 4,
    ">=": 4,
    "in": 5,
    "!in": 5,
    "?:": 6,
    "and": 7,
    "or": 7,
    "xor": 7,
    "shl": 7,
    "shr": 7,
    "ushr": 7,
    "until": 7,
    "downTo": 7,
    "step": 7,
    "..": 8,
    "..<": 8,
    "+": 9,
    "-": 9,
    "*": 10,
    "/": 10,
    "%": 10,
}

COMPARISONS = {"==", "!=", "<", "<=", ">", ">="}
ARITHMETIC = {"+", "-", "*", "/", "%"}
# Swift has no masking division/remainder operators, so `/` and `%` stay as they
# are. Kotlin only diverges from Swift for Int.MIN_VALUE / -1 (Kotlin wraps, Swift
# traps); the integer divisions in these cores are the non-negative `pc / 32`
# dispatch, so the divergence is not reachable. Double/Float keep plain operators.
WRAPPING_OP = {"+": "&+", "-": "&-", "*": "&*", "/": "/", "%": "%"}


class TranslationError(Exception):
    pass


# ---------------------------------------------------------------------------
# Lexer
# ---------------------------------------------------------------------------

TOKEN_RE = re.compile(
    r"""
      (?P<ws>\s+)
    | (?P<line_comment>//[^\n]*)
    | (?P<block_comment>/\*.*?\*/)
    | (?P<string>"(?:[^"\\]|\\.)*")
    | (?P<number>0[xX][0-9a-fA-F_]+[Ll]?|\d[\d_]*\.\d[\d_]*(?:[eE][+-]?\d+)?[Ff]?|\d[\d_]*[eE][+-]?\d+[Ff]?|\d[\d_]*[LlFf]?)
    | (?P<ident>[A-Za-z_][A-Za-z0-9_]*)
    | (?P<op>\?:|->|\.\.<|\.\.|!in\b|!=|==|<=|>=|&&|\|\||\+=|-=|\*=|/=|\+\+|--|::|[-+*/%<>=!(){}\[\],.:;@?])
    """,
    re.VERBOSE | re.S,
)


class Token:
    __slots__ = ("kind", "text", "line")

    def __init__(self, kind: str, text: str, line: int) -> None:
        self.kind = kind
        self.text = text
        self.line = line

    def __repr__(self) -> str:  # pragma: no cover - debugging aid
        return f"Token({self.kind},{self.text!r},line {self.line})"


class Comment:
    __slots__ = ("text", "line", "block")

    def __init__(self, text: str, line: int, block: bool) -> None:
        self.text = text
        self.line = line
        self.block = block


def tokenize(source: str):
    tokens: list[Token] = []
    comments: list[Comment] = []
    pos = 0
    line = 1
    length = len(source)
    while pos < length:
        match = TOKEN_RE.match(source, pos)
        if match is None:
            raise TranslationError(f"line {line}: cannot tokenize {source[pos:pos + 40]!r}")
        text = match.group(0)
        kind = match.lastgroup
        pos = match.end()
        if kind == "ws":
            line += text.count("\n")
            continue
        if kind in ("line_comment", "block_comment"):
            comments.append(Comment(text, line, kind == "block_comment"))
            line += text.count("\n")
            continue
        tokens.append(Token(kind, text, line))
        line += text.count("\n")
    tokens.append(Token("eof", "", line))
    return tokens, comments


def parse_number(tok: Token):
    text = tok.text
    if text.startswith(("0x", "0X")):
        digits = text[2:].replace("_", "")
        if digits.endswith(("L", "l")):
            return ("lit", "0x" + digits[:-1], "Int64")
        value = int(digits, 16)
        if value > 0x7FFFFFFF:
            raise TranslationError(f"line {tok.line}: hex literal {text} does not fit Kotlin Int")
        return ("lit", "0x" + digits, "Int32")
    if text.endswith(("L", "l")):
        return ("lit", text[:-1].replace("_", ""), "Int64")
    if text.endswith(("F", "f")):
        return ("lit", text[:-1].replace("_", ""), "Float")
    if "." in text or "e" in text or "E" in text:
        return ("lit", text.replace("_", ""), "Double")
    return ("lit", text.replace("_", ""), "Int32")


# ---------------------------------------------------------------------------
# AST
#
# Expressions:
#   ('lit', text, type) ('bool', value) ('var', name) ('paren', expr)
#   ('bin', op, a, b) ('un', op, expr) ('member', recv, name)
#   ('index', recv, index) ('call', callee, args) ('run', block)
#   args items: expr | ('named', name, expr) | ('lambda', block)
#
# Statements:
#   ('expr', e) ('assign', lhs, op, rhs) ('assign_when', lhs, switch)
#   ('local', mutable, name, type, e) ('return', e|None)
#   ('if', cond, then, else|None) ('while', cond, body) ('for', name, iterable, body)
#   ('block', stmts) ('switch', subject, branches, has_else) ('comment', Comment)
#
# Declarations (every one ends with its comments list):
#   ('fun', name, params, ret, body, mods, comments)
#   ('class', name, kind, ctor_params, members, mods, comments)
#   ('prop', name, type, expr, mods, mutable, comments)
#   ('getter', name, type, expr, mods, comments)
#   ('init', body, comments)
#   ('companion', members, comments)
#   ('comment_decl', Comment)
# ---------------------------------------------------------------------------


class Parser:
    def __init__(self, tokens: list[Token], comments: list[Comment]) -> None:
        self.toks = tokens
        self.i = 0
        self.comments = comments
        self.comment_index = 0
        self.skipped = []

    # -- token helpers ------------------------------------------------------
    def peek(self, k: int = 0) -> Token:
        return self.toks[min(self.i + k, len(self.toks) - 1)]

    def next(self) -> Token:
        tok = self.toks[self.i]
        self.i += 1
        return tok

    def at(self, text: str) -> bool:
        tok = self.peek()
        return tok.text == text and tok.kind in ("op", "ident")

    def accept(self, text: str) -> bool:
        if self.at(text):
            self.i += 1
            return True
        return False

    def expect(self, text: str) -> Token:
        if not self.at(text):
            tok = self.peek()
            raise TranslationError(f"line {tok.line}: expected {text!r}, found {tok.text!r}")
        return self.next()

    def expect_ident(self) -> str:
        tok = self.peek()
        if tok.kind != "ident":
            raise TranslationError(f"line {tok.line}: expected identifier, found {tok.text!r}")
        self.i += 1
        return tok.text

    # -- comments -----------------------------------------------------------
    def take_leading(self, line: int):
        """Comments that start before `line` (source order: caller asks in order)."""
        taken = []
        while self.comment_index < len(self.comments) and self.comments[self.comment_index].line < line:
            taken.append(self.comments[self.comment_index])
            self.comment_index += 1
        return taken

    def take_on_line(self, line: int):
        """Trailing comments that sit on `line` itself."""
        taken = []
        while self.comment_index < len(self.comments) and self.comments[self.comment_index].line <= line:
            comment = self.comments[self.comment_index]
            if comment.line != line:
                raise TranslationError(f"line {comment.line}: comment out of order")
            taken.append(comment)
            self.comment_index += 1
        return taken

    # -- file ---------------------------------------------------------------
    def parse_file(self):
        decls = []
        while self.peek().kind != "eof":
            if self.accept(";"):
                continue
            decls.extend(self.parse_declaration())
        return decls

    def declaration_name(self):
        save = self.i
        while self.peek().kind == "ident" and self.peek().text in MODIFIERS:
            self.next()
        tok = self.peek()
        name = None
        if tok.text in ("fun", "class", "val", "var", "object"):
            name = self.peek(1).text
        elif tok.text == "data":
            name = self.peek(2).text
        self.i = save
        return name

    def skip_declaration(self) -> None:
        """Skip a declaration provided by the shared runtime (RUNTIME_SKIP)."""
        depth = 0
        last_line = self.peek().line
        while True:
            tok = self.peek()
            if tok.kind == "eof":
                return
            starts_decl = tok.line > last_line and tok.kind == "ident" and tok.text in DECL_START
            if depth == 0 and starts_decl:
                return
            self.next()
            last_line = tok.line
            if tok.text == "{":
                depth += 1
            elif tok.text == "}":
                depth -= 1
                if depth < 0:
                    raise TranslationError(f"line {tok.line}: unbalanced braces while skipping")

    def parse_declaration(self):
        line = self.peek().line
        leading = self.take_leading(line)
        name = self.declaration_name()
        if name in RUNTIME_SKIP:
            start = self.i
            self.skip_declaration()
            self.skipped.append((name, self.toks[start:self.i]))
            return [("comment_decl", comment) for comment in leading]
        mods = set()
        while self.peek().kind == "ident" and self.peek().text in MODIFIERS:
            mods.add(self.next().text)
        tok = self.peek()
        if tok.kind != "ident":
            raise TranslationError(f"line {tok.line}: unsupported top-level token {tok.text!r}")
        if tok.text == "fun":
            decl = self.parse_fun(mods, line)
        elif tok.text in ("class", "data"):
            decl = self.parse_class(mods, line)
        elif tok.text in ("val", "var"):
            decl = self.parse_property(mods, line)
        else:
            raise TranslationError(f"line {tok.line}: unsupported top-level declaration {tok.text!r}")
        trailing = self.take_on_line(line)
        comments_out = [("comment_decl", comment) for comment in leading]
        if trailing and decl[0] == "prop":
            decl = decl[:6] + (trailing, decl[7])
        else:
            comments_out.extend(("comment_decl", comment) for comment in trailing)
        return comments_out + [decl]

    def parse_property(self, mods, start_line):
        mutable = self.next().text == "var"
        name = self.expect_ident()
        type_ = None
        if self.accept(":"):
            type_ = self.parse_type()
        if self.at("get"):
            self.expect("get")
            self.expect("(")
            self.expect(")")
            self.expect("=")
            expr = self.parse_expr()
            return ("getter", name, type_, expr, mods, [])
        self.expect("=")
        expr = self.parse_expr()
        private_set = False
        if self.at("private") and self.peek(1).text == "set":
            self.next()
            self.next()
            private_set = True
        self.accept(";")
        return ("prop", name, type_, expr, mods, mutable, [], private_set)

    def parse_fun(self, mods, start_line):
        self.expect("fun")
        name = self.expect_ident()
        params = self.parse_params()
        ret = None
        if self.accept(":"):
            ret = self.parse_type()
        if self.accept("="):
            body = ("expr_body", self.parse_expr())
        else:
            body = self.parse_block_statement()
        return ("fun", name, params, ret, body, mods, [])

    def parse_params(self):
        self.expect("(")
        params = []
        while not self.at(")"):
            mutable = False
            mods = set()
            while self.peek().kind == "ident" and self.peek().text in MODIFIERS:
                mods.add(self.next().text)
            if self.peek().text in ("val", "var"):
                declared = self.next().text
                mutable = declared == "var"
                if declared == "val":
                    mods.add("val")
            name = self.expect_ident()
            self.expect(":")
            type_ = self.parse_type()
            default = None
            if self.accept("="):
                default = self.parse_expr()
            params.append((mutable, name, type_, default, mods))
            if not self.accept(","):
                break
        self.expect(")")
        return params

    def parse_type(self) -> str:
        name = self.expect_ident()
        if self.accept("<"):
            inner = self.parse_type()
            self.expect(">")
            name = f"Array<{inner}>"
        if self.accept("?"):
            name += "?"
        return name

    def parse_class(self, mods, start_line):
        if self.at("data"):
            self.next()
            kind = "data"
            self.expect("class")
        elif self.at("object"):
            self.next()
            kind = "object"
            self.expect("object")
        else:
            kind = "class"
            self.expect("class")
        name = self.expect_ident()
        ctor_params = []
        if self.at("("):
            ctor_params = self.parse_params()
        members = []
        if self.accept("{"):
            while not self.at("}"):
                if self.accept(";"):
                    continue
                members.extend(self.parse_member())
            self.expect("}")
        return ("class", name, kind, ctor_params, members, mods, [])

    def parse_member(self):
        line = self.peek().line
        leading = self.take_leading(line)
        mods = set()
        while self.peek().kind == "ident" and self.peek().text in MODIFIERS:
            mods.add(self.next().text)
        tok = self.peek()
        if tok.kind != "ident":
            raise TranslationError(f"line {tok.line}: unsupported class member token {tok.text!r}")
        if tok.text == "init":
            self.next()
            decl = ("init", self.parse_block_statement(), [])
        elif tok.text == "companion":
            self.next()
            self.expect("object")
            inner = []
            self.expect("{")
            while not self.at("}"):
                if self.accept(";"):
                    continue
                inner.extend(self.parse_member())
            self.expect("}")
            decl = ("companion", inner, [])
        elif tok.text == "fun":
            decl = self.parse_fun(mods, line)
        elif tok.text in ("val", "var"):
            decl = self.parse_property(mods, line)
        elif tok.text in ("class", "data"):
            decl = self.parse_class(mods, line)
        else:
            raise TranslationError(f"line {tok.line}: unsupported class member {tok.text!r}")
        trailing = self.take_on_line(line)
        comments_out = [("comment_decl", comment) for comment in leading]
        if trailing and decl[0] == "prop":
            decl = decl[:6] + (trailing, decl[7])
        else:
            comments_out.extend(("comment_decl", comment) for comment in trailing)
        return comments_out + [decl]

    # -- statements ---------------------------------------------------------
    def parse_block_statement(self):
        self.expect("{")
        stmts = []
        while not self.at("}"):
            if self.accept(";"):
                continue
            stmts.extend(self.parse_statement())
        self.expect("}")
        return ("block", stmts)

    def parse_statement(self):
        """Returns a list of statements: a statement can carry leading comments."""
        line = self.peek().line
        leading = self.take_leading(line)
        stmt = self.parse_statement_inner()
        trailing = self.take_on_line(line)
        return [("comment", comment) for comment in leading + trailing] + [stmt]

    def parse_statement_inner(self):
        tok = self.peek()
        if tok.kind == "ident":
            word = tok.text
            if word == "if":
                self.next()
                self.expect("(")
                cond = self.parse_expr()
                self.expect(")")
                then = self.parse_single_statement()
                other = None
                if self.at("else"):
                    self.next()
                    other = self.parse_single_statement()
                return ("if", cond, then, other)
            if word == "while":
                self.next()
                self.expect("(")
                cond = self.parse_expr()
                self.expect(")")
                return ("while", cond, self.parse_single_statement())
            if word == "for":
                self.next()
                self.expect("(")
                name = self.expect_ident()
                self.expect("in")
                iterable = self.parse_expr()
                self.expect(")")
                return ("for", name, iterable, self.parse_single_statement())
            if word == "return":
                ret_tok = self.next()
                if self.at("}") or self.peek().kind == "eof" or self.peek().line != ret_tok.line:
                    return ("return", None)
                if self.at("when"):
                    return self.parse_when_statement()
                return ("return", self.parse_expr())
            if word == "when":
                return self.parse_when_statement()
            if word in ("val", "var"):
                mutable = self.next().text == "var"
                name = self.expect_ident()
                type_ = None
                if self.accept(":"):
                    type_ = self.parse_type()
                self.expect("=")
                expr = self.parse_expr()
                return ("local", mutable, name, type_, expr)
            if word == "fun":
                self.next()
                name = self.expect_ident()
                params = self.parse_params()
                ret = None
                if self.accept(":"):
                    ret = self.parse_type()
                if self.accept("="):
                    body = ("expr_body", self.parse_expr())
                else:
                    body = self.parse_block_statement()
                return ("localfun", name, params, ret, body)
        if tok.text == "{":
            return self.parse_block_statement()
        expr = self.parse_expr()
        if self.peek().text in ("++", "--"):
            op = self.next().text
            return ("assign", expr, op, None)
        if self.peek().text in ("=", "+=", "-=", "*=", "/="):
            op = self.next().text
            if self.at("when"):
                return ("assign_when", expr, self.parse_when_statement())
            rhs = self.parse_expr()
            return ("assign", expr, op, rhs)
        if self.accept(";"):
            pass
        return ("expr", expr)

    def parse_single_statement(self):
        stmts = self.parse_statement()
        if len(stmts) != 1:
            raise TranslationError(f"line {self.peek().line}: statement unexpectedly carries comments")
        return stmts[0]

    def parse_when_statement(self):
        self.expect("when")
        subject = None
        if self.accept("("):
            subject = self.parse_expr()
            self.expect(")")
        self.expect("{")
        branches = []
        has_else = False
        while not self.at("}"):
            labels = []
            if self.at("else"):
                self.next()
                has_else = True
            else:
                while True:
                    labels.append(self.parse_expr())
                    if not self.accept(","):
                        break
            self.expect("->")
            if self.at("{"):
                body = self.parse_block_statement()
            else:
                body = self.parse_single_statement()
            branches.append((labels, body))
        self.expect("}")
        if subject is None:
            return ("ifchain", branches, has_else)
        return ("switch", subject, branches, has_else)

    # -- expressions --------------------------------------------------------
    def parse_expr(self, min_prec: int = 0):
        left = self.parse_unary()
        while True:
            tok = self.peek()
            op = tok.text
            if tok.kind not in ("op", "ident") or op not in PRECEDENCE:
                break
            prec = PRECEDENCE[op]
            if prec < min_prec:
                break
            self.next()
            if op == "?:" and self.at("return"):
                self.next()
                rhs = None if self.at("}") else self.parse_expr()
                left = ("elvis_return", left, ("return", rhs))
                continue
            right = self.parse_expr(prec + 1)
            left = ("bin", op, left, right)
        return left

    def parse_unary(self):
        tok = self.peek()
        if tok.kind == "op" and tok.text in ("-", "+", "!"):
            self.next()
            return ("un", tok.text, self.parse_unary())
        return self.parse_postfix()

    def parse_postfix(self):
        expr = self.parse_primary()
        while True:
            if self.at("."):
                self.next()
                name = self.expect_ident()
                if self.at("("):
                    args = self.parse_arguments()
                    if self.at("{"):
                        args = args + [self.parse_lambda()]
                    expr = ("call", ("member", expr, name), args)
                elif self.at("{"):
                    expr = ("call", ("member", expr, name), [self.parse_lambda()])
                else:
                    expr = ("member", expr, name)
            elif self.at("?") and self.peek(1).text == ".":
                raise TranslationError(
                    "Kotlin safe call (`?.`) is not supported: it must be restructured "
                    "with an explicit null check, because Swift would trap on the "
                    "force-unwrapped receiver instead of yielding nil"
                )
            elif self.at("::"):
                self.next()
                name = self.expect_ident()
                expr = ("ref", expr, name)
            elif self.at("(") and self.same_line_as_previous():
                args = self.parse_arguments()
                if self.at("{"):
                    args = args + [self.parse_lambda()]
                expr = ("call", expr, args)
            elif self.at("[") and self.same_line_as_previous():
                self.next()
                index = self.parse_expr()
                self.expect("]")
                expr = ("index", expr, index)
            elif self.at("{") and expr[0] in ("var", "member") and self.same_line_as_previous():
                expr = ("call", expr, [self.parse_lambda()])
            else:
                break
        return expr

    def same_line_as_previous(self) -> bool:
        """Kotlin ends a statement at a newline once the expression is complete."""
        return self.toks[self.i - 1].line == self.peek().line

    def parse_lambda(self):
        self.expect("{")
        params = []
        if self.peek().kind == "ident":
            j = self.i
            names = []
            while self.toks[j].kind == "ident":
                names.append(self.toks[j].text)
                j += 1
                if self.toks[j].text == ",":
                    j += 1
                    continue
                break
            if self.toks[j].text == "->":
                params = names
                self.i = j + 1
        stmts = []
        while not self.at("}"):
            if self.accept(";"):
                continue
            stmts.extend(self.parse_statement())
        self.expect("}")
        return ("lambda", params, ("block", stmts))

    def parse_arguments(self):
        self.expect("(")
        args = []
        while not self.at(")"):
            if self.peek().kind == "ident" and self.peek(1).text == "=" and self.peek(2).text != "=":
                name = self.next().text
                self.expect("=")
                args.append(("named", name, self.parse_expr()))
            else:
                args.append(self.parse_expr())
            if not self.accept(","):
                break
        self.expect(")")
        return args

    def parse_primary(self):
        tok = self.peek()
        if tok.kind == "number":
            self.next()
            return parse_number(tok)
        if tok.kind == "string":
            self.next()
            return ("lit", string_literal(tok.text), "String")
        if tok.kind == "ident":
            if tok.text == "when":
                return self.parse_when_statement()
            self.next()
            if tok.text == "true":
                return ("bool", True)
            if tok.text == "false":
                return ("bool", False)
            if tok.text == "null":
                return ("null",)
            if tok.text == "run":
                if not self.at("{"):
                    raise TranslationError(f"line {tok.line}: 'run' without a block")
                return ("run", self.parse_block_statement())
            if tok.text == "if":
                self.expect("(")
                cond = self.parse_expr()
                self.expect(")")
                then = self.parse_single_statement()
                self.expect("else")
                other = self.parse_single_statement()
                return ("ifexpr", cond, then, other)
            return ("var", tok.text)
        if tok.text == "(":
            self.next()
            expr = self.parse_expr()
            self.expect(")")
            return ("paren", expr)
        raise TranslationError(f"line {tok.line}: unsupported expression start {tok.text!r}")


def string_literal(kotlin_text: str) -> str:
    """Convert Kotlin string interpolation to Swift interpolation."""
    body = kotlin_text[1:-1]
    body = re.sub(r"\$([A-Za-z_][A-Za-z0-9_]*)", r"\\(\1)", body)
    return '"' + body + '"'


# ---------------------------------------------------------------------------
# Symbol tables and type inference
# ---------------------------------------------------------------------------


class Tables:
    def __init__(self) -> None:
        self.funcs: dict[str, tuple[list, object]] = {}
        self.func_params: dict[str, list[str]] = {}
        self.class_params: dict[str, list[str]] = {}
        self.method_params: dict[tuple[str, str], list[str]] = {}
        self.classes: dict[str, dict] = {name: dict(info) for name, info in EXTERNAL_CLASSES.items()}
        for name, info in EXTERNAL_CLASSES.items():
            self.class_params[name] = list(info.get("params", []))
            for _method, _shape in info.get("methods", {}).items():
                self.method_params[(name, _method)] = list(info.get("method_params", {}).get(_method, []))
        self.globals: dict[str, object] = {}
        self.class_stack: list[str] = []

    def add_decls(self, decls) -> None:
        for decl in decls:
            kind = decl[0]
            if kind in ("comment_decl", "comment"):
                continue
            if kind == "fun":
                _, name, params, ret, _body, _mods, _comments = decl
                self.funcs[name] = ([map_type(p[2]) for p in params], map_type(ret) if ret else "Void")
                self.func_params[name] = [p[1] for p in params]
            elif kind == "class":
                self.add_class(decl)
            elif kind == "prop":
                _, name, type_, expr, _mods, _mutable, _comments, _private_set = decl
                self.globals[name] = map_type(type_) if type_ else infer(expr, {}, self)
            else:
                raise TranslationError(f"unsupported top-level declaration kind {kind}")

    def add_class(self, decl) -> None:
        _, name, kind, ctor_params, members, _mods, _comments = decl
        fields: dict[str, object] = {}
        methods: dict[str, tuple[list, object]] = {}
        scope: dict[str, object] = {}
        self.class_params[name] = [p[1] for p in ctor_params]
        for _mutable, pname, ptype, _default, _pmods in ctor_params:
            fields[pname] = map_type(ptype)
            scope[pname] = map_type(ptype)
        # Companion members are file-scope declarations and are visible while
        # the class' own property initializers are being typed.
        for member in members:
            if member[0] != "companion":
                continue
            for inner in member[1]:
                if inner[0] == "prop":
                    _, pname, ptype, expr, _mods, _mutable, _comments, _ps = inner
                    self.globals[pname] = map_type(ptype) if ptype else infer(expr, {}, self)
                elif inner[0] == "fun":
                    _, fname, params, ret, _body, _mods, _comments = inner
                    self.funcs[fname] = ([map_type(p[2]) for p in params], map_type(ret) if ret else "Void")
                    self.func_params[fname] = [p[1] for p in params]
                elif inner[0] == "comment_decl":
                    continue
                else:
                    raise TranslationError(f"unsupported companion member {inner[0]}")
        for member in members:
            mkind = member[0]
            if mkind == "prop":
                _, pname, ptype, expr, _mods, _mutable, _comments, _ps = member
                t = map_type(ptype) if ptype else infer(expr, scope, self)
                fields[pname] = t
                scope[pname] = t
            elif mkind == "getter":
                _, pname, ptype, _expr, _mods, _comments = member
                t = map_type(ptype)
                fields[pname] = t
                scope[pname] = t
            elif mkind == "fun":
                _, fname, params, ret, _body, _mods, _comments = member
                methods[fname] = ([map_type(p[2]) for p in params], map_type(ret) if ret else "Void")
                self.method_params[(name, fname)] = [p[1] for p in params]
            elif mkind == "class":
                self.add_class(member)
                continue
            elif mkind in ("companion", "init", "comment_decl"):
                continue
            else:
                raise TranslationError(f"unsupported class member kind {mkind}")
        self.classes[name] = {"kind": kind, "fields": fields, "methods": methods}


def map_type(name):
    if name is None:
        return None
    if name.endswith("?"):
        return ("optional", map_type(name[:-1]))
    if name.startswith("Array<"):
        return ("array", map_type(name[6:-1]))
    if name in KOTLIN_TO_SWIFT_TYPE:
        return KOTLIN_TO_SWIFT_TYPE[name]
    if name == "FloatArray":
        return ("array", "Float")
    if name == "IntArray":
        return ("array", "Int32")
    if name in STREAM_TYPES:
        return name
    # Anything else is a class declared in this file; the class table is complete
    # before emission starts, so an unknown name still fails loudly when used.
    return ("user", name)


def promote(a, b):
    if a == "Double" or b == "Double":
        return "Double"
    if a == "Float" or b == "Float":
        return "Float"
    if a == "Int64" or b == "Int64":
        return "Int64"
    if a == "Int32" and b == "Int32":
        return "Int32"
    raise TranslationError(f"cannot promote {a!r} and {b!r}")


NUMERIC_RANK = {"Int32": 0, "Int64": 1, "Float": 2, "Double": 3}


def is_numeric(t) -> bool:
    return t in NUMERIC_RANK


def common_numeric(a, b):
    """Kotlin binary-numeric promotion; None when either side is not numeric."""
    if not (is_numeric(a) and is_numeric(b)):
        return None
    return a if NUMERIC_RANK[a] >= NUMERIC_RANK[b] else b


def optional_inner(t):
    if isinstance(t, tuple) and t[0] == "optional":
        return t[1]
    return t


def dotted_name(expr):
    if expr[0] == "var":
        return expr[1]
    if expr[0] == "member":
        base = dotted_name(expr[1])
        if base is None:
            return None
        return f"{base}.{expr[2]}"
    return None


def infer(expr, scope: dict, tables: Tables):
    kind = expr[0]
    if kind == "lit":
        return expr[2]
    if kind == "bool":
        return "Bool"
    if kind == "null":
        return ("optional", "Never")
    if kind == "paren":
        return infer(expr[1], scope, tables)
    if kind == "ref":
        return "Ref"
    if kind == "lambda":
        return "Closure"
    if kind == "var":
        name = expr[1]
        if name == "this":
            if not tables.class_stack:
                raise TranslationError("'this' outside a class")
            return ("user", tables.class_stack[-1])
        if name in scope:
            return scope[name]
        if name in tables.globals:
            return tables.globals[name]
        if name in RUNTIME_FUNCS:
            return RUNTIME_FUNCS[name][1]
        if name in RUNTIME_CONSTANTS:
            return RUNTIME_CONSTANTS[name]
        if name in STATIC_NAMES:
            return STATIC_NAMES[name]
        raise TranslationError(f"unknown identifier {name!r}")
    if kind == "bin":
        op = expr[1]
        if op in COMPARISONS or op in ("&&", "||", "in", "!in"):
            return "Bool"
        if op in ("..", "..<", "until", "downTo", "step"):
            return "Range"
        if op == "?:":
            return optional_inner(infer(expr[2], scope, tables))
        left = infer(expr[2], scope, tables)
        right = infer(expr[3], scope, tables)
        common = common_numeric(left, right)
        if common is not None:
            return common
        return promote(left, right)
    if kind == "un":
        if expr[1] == "!":
            return "Bool"
        return infer(expr[2], scope, tables)
    if kind == "ifexpr":
        then = infer_statement_value(expr[2], scope, tables)
        other = infer_statement_value(expr[3], scope, tables)
        common = common_numeric(then, other)
        return common if common is not None else then
    if kind == "ifchain":
        types = [infer_statement_value(body, scope, tables) for _labels, body in expr[1]]
        result = types[0]
        for t in types[1:]:
            common = common_numeric(result, t)
            result = common if common is not None else result
        return result
    if kind == "elvis_return":
        return optional_inner(infer(expr[1], scope, tables))
    if kind == "switch":
        types = [infer_statement_value(body, scope, tables) for _labels, body in expr[2]]
        types = [t for t in types if t != "Never"]
        if not types:
            return "Never"
        result = types[0]
        for t in types[1:]:
            common = common_numeric(result, t)
            result = common if common is not None else result
        return result
    if kind == "member":
        recv = infer(expr[1], scope, tables)
        if isinstance(recv, tuple) and recv[0] == "optional":
            recv = recv[1]
        name = expr[2]
        if recv == "Ptr" and name == "bytes":
            return "ByteBuffer"
        if recv == "Ptr" and name == "off":
            return "Int32"
        if recv == "ByteBuffer" and name in ("count", "size"):
            return "Int32"
        if recv == "ByteBuffer" and name == "bytes":
            return ("array", "UInt8")
        if recv == "ByteBuffer" and name == "isEmpty":
            return "Bool"
        if recv in FLOAT_TYPES and name in ("isNaN", "isFinite", "isInfinite"):
            return "Bool"
        if recv in FLOAT_TYPES and name in ("NaN", "POSITIVE_INFINITY", "NEGATIVE_INFINITY"):
            return recv
        if recv == "String" and name == "length":
            return "Int32"
        if isinstance(recv, tuple) and recv[0] == "array":
            if name in ("size", "lastIndex", "count"):
                return "Int32"
            if name == "indices":
                return ("array", "Int32")
        if isinstance(recv, tuple) and recv[0] == "user":
            fields = tables.classes[recv[1]]["fields"]
            if name in fields:
                return fields[name]
        if isinstance(recv, tuple) and recv[0] == "optional":
            inner = recv[1]
            if isinstance(inner, tuple) and inner[0] == "user":
                fields = tables.classes[inner[1]]["fields"]
                if name in fields:
                    return fields[name]
        raise TranslationError(f"cannot type member {name!r} of {recv!r}")
    if kind == "index":
        recv = infer(expr[1], scope, tables)
        if isinstance(recv, tuple) and recv[0] == "array":
            return recv[1]
        if recv == "ByteBuffer":
            return "UInt8"
        raise TranslationError(f"cannot index {recv!r}")
    if kind == "run":
        return infer_block_value(expr[1][1], scope, tables)
    if kind == "call":
        callee = expr[1]
        args = expr[2]
        qualified = dotted_name(callee)
        if qualified in ("kotlin.math.abs", "kotlin.math.max", "kotlin.math.min", "abs", "max", "min"):
            return infer(args[0], scope, tables)
        if qualified in ("maxOf", "minOf"):
            result = infer(args[0], scope, tables)
            for arg in args[1:]:
                common = common_numeric(result, infer(arg, scope, tables))
                if common is not None:
                    result = common
            return result
        if qualified in ("kotlin.math.exp", "exp"):
            return "Double"
        if qualified in ("kotlin.math.pow", "Math.pow", "java.lang.Math.pow"):
            return "Float" if any(infer(a, scope, tables) == "Float" for a in args) else "Double"
        if qualified == "Integer.compareUnsigned":
            return "Int32"
        if qualified == "System.arraycopy":
            return "Void"
        if callee[0] == "member":
            recv = infer(callee[1], scope, tables)
            name = callee[2]
            if name == "pow":
                if recv not in FLOAT_TYPES:
                    raise TranslationError(f"cannot type pow() on {recv!r}")
                return recv
            if name == "toInt":
                return "Int32"
            if name == "toLong":
                return "Int64"
            if name == "toDouble":
                return "Double"
            if name == "toFloat":
                return "Float"
            if name == "toByte":
                return "UInt8"
            if name == "isNaN" or name == "isFinite" or name == "isInfinite":
                return "Bool"
            if name == "plus":
                return recv
            if name in ("copyInto", "fill"):
                return "Void"
            if name in ("xor", "and", "or", "shl", "shr", "ushr"):
                return recv
            if name == "inv":
                return recv
            if name == "toRawBits":
                return "Int32" if recv == "Float" else "Int64"
            if name in ("fromBits",):
                return recv
            if name in ("toByteArray", "copyOfRange"):
                return "ByteBuffer"
            if name == "substring":
                return "String"
            if name == "format":
                return "String"
            if name == "takeIf":
                return ("optional", recv)
            if name in ("coerceAtLeast", "coerceAtMost"):
                return recv
            if name == "getOrDefault":
                return optional_inner(recv)
            if name == "isEmpty":
                return "Bool"
            if name == "sum" and isinstance(recv, tuple) and recv[0] == "array":
                return recv[1]
            if name == "forEach":
                return "Void"
            if name == "use":
                return infer_statement_value(args[-1][2][1][-1], scope, tables) if args and args[-1][0] == "lambda" else "Void"
            if name == "readInt":
                return "Int32"
            if name == "readFloat":
                return "Float"
            if name == "readBoolean":
                return "Bool"
            if name == "available":
                return "Int32"
            if name == "readFully":
                return "Void"
            if name in ("writeInt", "writeFloat", "writeBoolean", "write"):
                return "Void"
            if isinstance(recv, tuple) and recv[0] == "user":
                methods = tables.classes[recv[1]]["methods"]
                if name in methods:
                    return methods[name][1]
            raise TranslationError(f"cannot type method call {name!r} on {recv!r}")
        name = dotted_name(callee)
        if name is None:
            raise TranslationError(f"cannot type call to {callee!r}")
        if name in tables.funcs:
            return tables.funcs[name][1]
        local_funcs = scope.get("__funcs__")
        if local_funcs and name in local_funcs:
            return local_funcs[name][1]
        if tables.class_stack:
            methods = tables.classes[tables.class_stack[-1]]["methods"]
            if name in methods:
                return methods[name][1]
        if name in RUNTIME_FUNCS:
            return RUNTIME_FUNCS[name][1]
        if name in ("error", "fatalError"):
            return "Never"
        if name in ("require", "check", "precondition"):
            return "Void"
        if name == "ByteArray":
            return "ByteBuffer"
        if name == "Ptr":
            return "Ptr"
        if name == "doubleArrayOf":
            return ("array", "Double")
        if name == "intArrayOf":
            return ("array", "Int32")
        if name == "floatArrayOf":
            return ("array", "Float")
        if name == "FloatArray":
            return ("array", "Float")
        if name == "Float":
            return "Float"
        if name == "arrayOf":
            return ("array", infer(args[0], scope, tables))
        if name in STREAM_TYPES:
            return name
        if name in tables.classes:
            return ("user", name)
        raise TranslationError(f"cannot type call to {name!r}")
    raise TranslationError(f"cannot type expression kind {kind}")


def infer_block_value(stmts, scope, tables):
    if not stmts:
        raise TranslationError("block used as a value is empty")
    local_scope = dict(scope)
    for stmt in stmts[:-1]:
        if stmt[0] == "local":
            _, _mutable, name, type_, expr = stmt
            local_scope[name] = map_type(type_) if type_ else infer(expr, local_scope, tables)
    return infer_statement_value(stmts[-1], local_scope, tables)


def infer_statement_value(stmt, scope, tables):
    if stmt[0] == "expr":
        return infer(stmt[1], scope, tables)
    if stmt[0] == "return":
        return "Never" if stmt[1] is None else infer(stmt[1], scope, tables)
    if stmt[0] == "if":
        return infer_statement_value(stmt[2], scope, tables)
    if stmt[0] == "block":
        return infer_block_value(stmt[1], scope, tables)
    if stmt[0] == "ifchain":
        return infer(("ifchain", stmt[1], stmt[2]), scope, tables)
    if stmt[0] == "switch":
        return infer(("ifchain", [(labels, body) for labels, body in stmt[2]], stmt[3]), scope, tables)
    if stmt[0] == "local":
        return infer(stmt[4], scope, tables)
    raise TranslationError(f"unsupported value statement {stmt[0]}")


# ---------------------------------------------------------------------------
# Emitter
# ---------------------------------------------------------------------------


class Emitter:
    def __init__(self, header: str) -> None:
        self.lines: list[str] = []
        self.tables = Tables()
        self.scope_stack: list[dict] = []
        self.rename_stack: list[dict] = []
        self.transparent_stack: list[str] = []
        self.header = header
        self.temp_index = 0

    # -- output helpers -----------------------------------------------------
    def write(self, indent: int, text: str) -> None:
        self.lines.append("    " * indent + text if text else "")

    def fresh_temp(self, stem: str = "tmp") -> str:
        self.temp_index += 1
        return f"__{stem}{self.temp_index}"

    # -- entry --------------------------------------------------------------
    def emit_file(self, decls) -> str:
        self.tables.add_decls(decls)
        body: list[str] = []
        previous = None
        for decl in decls:
            self.lines = []
            self.emit_decl(decl, 0)
            chunk = self.lines
            if not chunk:
                continue
            if body and not (previous == "prop" and decl[0] == "prop"):
                body.append("")
            body.extend(chunk)
            previous = decl[0]
        return self.header + "\n".join(body) + "\n"

    def emit_decl(self, decl, indent: int) -> None:
        kind = decl[0]
        if kind == "comment_decl":
            self.emit_comment(decl[1], indent)
            return
        if kind == "prop":
            _, name, type_, expr, mods, mutable, comments, _private_set = decl
            t = map_type(type_) if type_ else infer(expr, {}, self.tables)
            keyword = "var" if mutable and not isinstance(t, tuple) else "let"
            line = f"{self.modifier(mods)}{keyword} {name}: {self.type_text(t)} = {self.expr(expr)}"
            self.write(indent, line)
            self.append_trailing(comments)
            return
        if kind == "fun":
            self.emit_fun(decl, indent)
            return
        if kind == "class":
            self.emit_class(decl, indent)
            return
        raise TranslationError(f"unsupported top-level declaration {kind}")

    def append_trailing(self, comments) -> None:
        if not comments:
            return
        parts = []
        for comment in comments:
            if comment.block:
                raise TranslationError("block comment in trailing position is not supported")
            parts.append(comment.text.strip())
        self.lines[-1] = self.lines[-1] + " " + " ".join(parts)

    def emit_comment(self, comment: Comment, indent: int) -> None:
        text = comment.text.strip()
        if comment.block:
            lines = text.splitlines()
            if len(lines) > 1:
                body = [line for line in lines[1:] if line.strip()]
                margin = min(len(line) - len(line.lstrip()) for line in body) if body else 0
                lines = [lines[0]] + [line[margin:] if line.strip() else "" for line in lines[1:]]
            for line in lines:
                self.write(indent, line.rstrip())
        else:
            self.write(indent, text)

    def modifier(self, mods) -> str:
        if "public" in mods:
            return "public "
        if "private" in mods or "protected" in mods:
            return "private "
        return ""

    # -- classes ------------------------------------------------------------
    def emit_class(self, decl, indent: int) -> None:
        _, name, kind, ctor_params, members, mods, _comments = decl
        swift_name = RENAMES.get(name, name)
        if kind == "object":
            raise TranslationError(f"standalone object {name} is not supported")

        if kind == "data":
            self.write(indent, f"{self.modifier(mods)}struct {swift_name} {{")
            for mutable, pname, ptype, _default, _pmods in ctor_params:
                keyword = "var" if mutable else "let"
                self.write(indent + 1, f"{keyword} {pname}: {self.type_text(map_type(ptype))}")
            self.write(indent, "}")
            return

        # Kotlin companion-object members become file-scope declarations: the
        # class' stored-property initializers have to be able to read them.
        companions = [m for m in members if m[0] == "companion"]
        for companion in companions:
            for inner in companion[1]:
                self.emit_decl(inner, indent)
        if companions:
            members = [m for m in members if m[0] != "companion"]
            self.lines.append("")

        self.write(indent, f"{self.modifier(mods)}final class {swift_name} {{")
        inner_scope: dict = {}
        self.scope_stack.append(inner_scope)
        self.tables.class_stack.append(name)

        plain_params = [p for p in ctor_params if not p[0] and "val" not in p[4]]
        property_params = [p for p in ctor_params if p[0] or "val" in p[4]]
        for _mutable, pname, ptype, _default, _pmods in ctor_params:
            inner_scope[pname] = map_type(ptype)

        for _mutable, pname, ptype, _default, pmods in property_params:
            t = map_type(ptype)
            visibility = "private " if "private" in pmods else ""
            keyword = "var" if _mutable or self.is_array_type(t) else "let"
            self.write(indent + 1, f"{visibility}{keyword} {pname}: {self.type_text(t)}")

        # When the Kotlin constructor takes a plain (non-val/var) parameter, a
        # member property may initialize from it. Swift forbids reading an init
        # parameter in a stored-property default, so move every member
        # initializer into the init body in source order.
        deferred = bool(plain_params)
        property_initializers = []
        pending_comments = []
        consumed_comments: set[int] = set()
        for index, member in enumerate(members):
            if member[0] == "comment_decl":
                pending_comments.append((index, member))
                continue
            if member[0] in ("prop", "getter"):
                for comment_index, comment_member in pending_comments:
                    self.emit_comment(comment_member[1], indent + 1)
                    consumed_comments.add(comment_index)
            pending_comments = []
            if member[0] == "prop":
                _, pname, ptype, expr, mmods, mutable, _comments, private_set = member
                t = map_type(ptype) if ptype else infer(expr, inner_scope, self.tables)
                inner_scope[pname] = t
                keyword = "var" if (mutable or self.is_array_type(t)) else "let"
                setter = "private(set) " if private_set else ""
                if deferred:
                    self.write(indent + 1, f"{self.modifier(mmods)}{setter}{keyword} {pname}: {self.type_text(t)}")
                    property_initializers.append((pname, t, expr))
                else:
                    self.write(
                        indent + 1,
                        f"{self.modifier(mmods)}{setter}{keyword} {pname}: {self.type_text(t)} = {self.expr(expr)}",
                    )
            elif member[0] == "getter":
                _, pname, ptype, expr, _mmods, _comments = member
                t = map_type(ptype)
                inner_scope[pname] = t
                self.write(indent + 1, f"var {pname}: {self.type_text(t)} {{")
                self.write(indent + 2, f"return {self.expr(expr)}")
                self.write(indent + 1, "}")

        if ctor_params:
            params = ", ".join(
                self.param_text(pname, ptype, default)
                for _m, pname, ptype, default, _pmods in ctor_params
            )
            self.write(indent + 1, f"init({params}) {{")
            for _m, pname, _ptype, _d, _pmods in property_params:
                self.write(indent + 2, f"self.{pname} = {pname}")
            self.emit_deferred_initializers(property_initializers, indent + 2)
            self.write(indent + 1, "}")
        elif property_initializers:
            self.write(indent + 1, "init() {")
            self.emit_deferred_initializers(property_initializers, indent + 2)
            self.write(indent + 1, "}")

        for index, member in enumerate(members):
            if member[0] == "init":
                self.write(indent + 1, "init() {")
                self.emit_block(member[1][1], indent + 2, allow_tail=False)
                self.write(indent + 1, "}")
            elif member[0] == "fun":
                self.emit_fun(member, indent + 1)
            elif member[0] == "class":
                self.emit_class(member, indent + 1)
            elif member[0] == "comment_decl":
                if index in consumed_comments:
                    continue
                self.emit_comment(member[1], indent + 1)
            elif member[0] in ("prop", "getter"):
                continue
            else:
                raise TranslationError(f"unsupported class member {member[0]}")
        self.tables.class_stack.pop()
        self.scope_stack.pop()
        self.write(indent, "}")

    def emit_deferred_initializers(self, specs, indent: int) -> None:
        # Evaluate each property initializer into a local first. Swift forbids
        # reading `self` before every stored property is initialized, and these
        # Kotlin initializers read earlier properties (`sensitivity` feeds
        # `correction`). Referencing the local keeps that order explicit.
        renames: dict = {}
        for pname, t, expr in specs:
            local = f"__v_{pname}"
            self.write(indent, f"let {local}: {self.type_text(t)}")
            self.rename_stack.append(dict(renames))
            if self.is_transparent(expr) or self.needs_lowering(expr):
                self.emit_value(expr, local, indent)
            else:
                self.write(indent, f"{local} = {self.expr(expr)}")
            self.rename_stack.pop()
            renames[pname] = local
        for pname, _t, _expr in specs:
            self.write(indent, f"self.{pname} = __v_{pname}")

    def is_array_type(self, t) -> bool:
        return isinstance(t, tuple) and t[0] in ("array", "optional") and (
            t[0] == "array" or self.is_array_type(t[1])
        )

    def param_text(self, name, type_, default) -> str:
        text = f"_ {name}: {self.type_text(map_type(type_))}"
        if default is not None:
            text += f" = {self.expr(default)}"
        return text

    # -- functions ----------------------------------------------------------
    def emit_fun(self, decl, indent: int, local: bool = False) -> None:
        _, name, params, ret, body, mods, _comments = decl
        # A method sees its class' fields; a local copy keeps locals out of it.
        scope: dict = dict(self.cur_scope())
        for _mutable, pname, ptype, _default, _pmods in params:
            scope[pname] = map_type(ptype)
        self.scope_stack.append(scope)
        params_text = ", ".join(self.param_text(pname, ptype, default) for _m, pname, ptype, default, _p in params)
        ret_text = f" -> {self.type_text(map_type(ret))}" if ret is not None else ""
        self.write(indent, f"{self.modifier(mods)}func {name}({params_text}){ret_text} {{")
        if body[0] == "expr_body":
            expr = body[1]
            if self.needs_lowering(expr):
                self.emit_return_value(expr, indent + 1)
            else:
                self.write(indent + 1, f"return {self.expr(expr)}")
        else:
            self.emit_block(body[1], indent + 1, allow_tail=ret is not None)
        self.write(indent, "}")
        self.scope_stack.pop()

    def type_text(self, t) -> str:
        if isinstance(t, tuple):
            if t[0] == "array":
                return f"[{self.type_text(t[1])}]"
            if t[0] == "user":
                return RENAMES.get(t[1], t[1])
            if t[0] == "optional":
                return f"{self.type_text(t[1])}?"
            raise TranslationError(f"unknown type {t!r}")
        return t

    # -- statements ---------------------------------------------------------
    def emit_block(self, stmts, indent: int, allow_tail: bool) -> None:
        if not stmts:
            return
        for stmt in stmts[:-1]:
            self.emit_stmt(stmt, indent)
        last = stmts[-1]
        if allow_tail and last[0] in ("expr", "if", "ifchain", "switch"):
            self.emit_tail(last, indent)
        else:
            self.emit_stmt(last, indent)

    def emit_stmt(self, stmt, indent: int) -> None:
        kind = stmt[0]
        if kind == "comment":
            self.emit_comment(stmt[1], indent)
            return
        if kind == "expr":
            expr = stmt[1]
            if self.is_system_arraycopy(expr):
                self.emit_system_arraycopy(expr, indent)
            elif self.is_transparent(expr):
                self.emit_transparent(expr, indent, "discard")
            elif expr[0] == "ifchain":
                self.emit_ifchain_stmt(expr, indent)
            else:
                self.write(indent, self.discarded(expr))
            return
        if kind == "assign":
            _, lhs, op, rhs = stmt
            if op == "=":
                if rhs is not None and (self.is_transparent(rhs) or self.needs_lowering(rhs)):
                    self.emit_value(rhs, self.expr_lvalue(lhs), indent)
                else:
                    self.write(indent, f"{self.expr_lvalue(lhs)} = {self.expr(rhs)}")
                return
            if rhs is None:
                delta = "1"
            else:
                delta = self.expr(rhs)
            lhs_text = self.expr_lvalue(lhs)
            lhs_type = infer(lhs, self.cur_scope(), self.tables)
            if op in ("++", "--"):
                if lhs_type in INT_TYPES:
                    op = "&+=" if op == "++" else "&-="
                else:
                    op = "+=" if op == "++" else "-="
                self.write(indent, f"{lhs_text} {op} {delta}")
                return
            if lhs_type in INT_TYPES and op in ("+=", "-=", "*="):
                op = {"+=": "&+=", "-=": "&-=", "*=": "&*="}[op]
            self.write(indent, f"{lhs_text} {op} {delta}")
            return
        if kind == "assign_when":
            _, lhs, switch = stmt
            if switch[0] == "ifchain":
                self.emit_ifchain_assign(switch, self.expr_lvalue(lhs), indent)
            else:
                self.emit_switch(switch, indent, target=self.expr_lvalue(lhs))
            return
        if kind == "local":
            _, mutable, name, type_, expr = stmt
            t = map_type(type_) if type_ else infer(expr, self.cur_scope(), self.tables)
            keyword = "var" if mutable else "let"
            if self.is_transparent(expr) or self.needs_lowering(expr):
                self.write(indent, f"{keyword} {name}: {self.type_text(t)}")
                self.cur_scope()[name] = t
                self.emit_value(expr, name, indent)
            else:
                self.write(indent, f"{keyword} {name}: {self.type_text(t)} = {self.expr(expr)}")
                self.cur_scope()[name] = t
            return
        if kind == "return":
            if stmt[1] is None:
                self.write(indent, "return")
            elif self.is_transparent(stmt[1]) or self.needs_lowering(stmt[1]):
                self.emit_return_value(stmt[1], indent)
            else:
                self.write(indent, f"return {self.expr(stmt[1])}")
            return
        if kind == "if":
            self.emit_if_stmt(stmt, indent)
            return
        if kind == "while":
            _, cond, body = stmt
            self.write(indent, f"while ({self.expr(cond)}) {{")
            self.emit_nested_stmt(body, indent + 1)
            self.write(indent, "}")
            return
        if kind == "for":
            _, name, iterable, body = stmt
            elem = infer(iterable, self.cur_scope(), self.tables)
            elem_type = elem[1] if isinstance(elem, tuple) else "Int32"
            self.write(indent, f"for {name} in {self.iterable_text(iterable)} {{")
            self.cur_scope()[name] = elem_type
            self.emit_nested_stmt(body, indent + 1)
            self.write(indent, "}")
            return
        if kind == "block":
            self.emit_block(stmt[1], indent, allow_tail=False)
            return
        if kind == "switch":
            self.emit_switch(stmt, indent, target=None)
            return
        if kind == "ifchain":
            self.emit_ifchain_stmt(stmt, indent)
            return
        if kind == "localfun":
            _, name, params, ret, body = stmt
            funcs = self.cur_scope().setdefault("__funcs__", {})
            funcs[name] = (
                [map_type(p[2]) for p in params],
                map_type(ret) if ret else "Void",
                [p[1] for p in params],
            )
            self.emit_fun(("fun", name, params, ret, body, set(), []), indent, local=True)
            return
        raise TranslationError(f"unsupported statement {kind}")

    def emit_nested_stmt(self, stmt, indent: int) -> None:
        if stmt[0] == "block":
            self.emit_block(stmt[1], indent, allow_tail=False)
        else:
            self.emit_stmt(stmt, indent)

    def iterable_text(self, iterable) -> str:
        if iterable[0] == "bin" and iterable[1] == "step":
            inner, step = iterable[2], iterable[3]
            if inner[0] == "bin" and inner[1] == "..":
                return (
                    f"stride(from: Int32({self.expr(inner[2])}), through: Int32({self.expr(inner[3])}), "
                    f"by: Int({self.expr(step)}))"
                )
            if inner[0] == "bin" and inner[1] == "until":
                return (
                    f"stride(from: Int32({self.expr(inner[2])}), to: Int32({self.expr(inner[3])}), "
                    f"by: Int({self.expr(step)}))"
                )
            raise TranslationError("step() on a non-range iterable is not supported")
        if iterable[0] == "bin" and iterable[1] in ("..", "..<", "until"):
            spread = "..." if iterable[1] == ".." else "..<"
            return f"(Int32({self.expr(iterable[2])}) {spread} Int32({self.expr(iterable[3])}))"
        return self.expr(iterable)

    def emit_if_stmt(self, stmt, indent: int) -> None:
        _, cond, then, other = stmt
        inline_then = self.inline_stmt(then)
        inline_else = self.inline_stmt(other)
        if inline_then is not None and (other is None or inline_else is not None):
            if other is None:
                self.write(indent, f"if ({self.expr(cond)}) {{ {inline_then} }}")
            else:
                self.write(indent, f"if ({self.expr(cond)}) {{ {inline_then} }} else {{ {inline_else} }}")
            return
        self.write(indent, f"if ({self.expr(cond)}) {{")
        self.emit_nested_stmt(then, indent + 1)
        if other is not None:
            self.write(indent, "} else {")
            self.emit_nested_stmt(other, indent + 1)
        self.write(indent, "}")

    def inline_stmt(self, stmt) -> str | None:
        if stmt is None:
            return None
        if stmt[0] == "expr":
            if self.is_transparent(stmt[1]) or stmt[1][0] == "ifchain" or self.is_system_arraycopy(stmt[1]):
                return None
            return self.discarded(stmt[1])
        if stmt[0] == "return":
            if stmt[1] is None:
                return "return"
            if self.is_transparent(stmt[1]) or self.needs_lowering(stmt[1]):
                return None
            return f"return {self.expr(stmt[1])}"
        if stmt[0] == "assign":
            _, lhs, op, rhs = stmt
            if rhs is None:
                delta = "1"
            else:
                delta = self.expr(rhs)
            if op == "=":
                return f"{self.expr_lvalue(lhs)} = {delta}"
            if op in ("++", "--"):
                lhs_type = infer(lhs, self.cur_scope(), self.tables)
                if lhs_type in INT_TYPES:
                    op = "&+=" if op == "++" else "&-="
                else:
                    op = "+=" if op == "++" else "-="
                return f"{self.expr_lvalue(lhs)} {op} {delta}"
            lhs_type = infer(lhs, self.cur_scope(), self.tables)
            if lhs_type in INT_TYPES and op in ("+=", "-=", "*="):
                op = {"+=": "&+=", "-=": "&-=", "*=": "&*="}[op]
            return f"{self.expr_lvalue(lhs)} {op} {delta}"
        if stmt[0] == "block":
            if any(s[0] not in ("expr", "return", "assign", "block", "if") for s in stmt[1]):
                return None
            parts = []
            for inner in stmt[1]:
                part = self.inline_stmt(inner)
                if part is None:
                    return None
                parts.append(part)
            return "; ".join(parts)
        if stmt[0] == "if":
            if stmt[3] is None:
                return None
            then = self.inline_stmt(stmt[2])
            other = self.inline_stmt(stmt[3])
            if then is not None and other is not None:
                return f"if ({self.expr(stmt[1])}) {{ {then} }} else {{ {other} }}"
        return None

    # -- tail (value-producing) statements ----------------------------------
    def emit_tail(self, stmt, indent: int) -> None:
        kind = stmt[0]
        if kind == "expr":
            if self.is_transparent(stmt[1]) or self.needs_lowering(stmt[1]):
                self.emit_return_value(stmt[1], indent)
                return
            value = self.expr(stmt[1])
            if infer(stmt[1], self.cur_scope(), self.tables) == "Never":
                self.write(indent, value)
            else:
                self.write(indent, f"return {value}")
            return
        if kind == "return":
            self.emit_stmt(stmt, indent)
            return
        if kind == "block":
            self.emit_block(stmt[1], indent, allow_tail=True)
            return
        if kind == "if":
            if stmt[3] is None:
                raise TranslationError("value-position 'if' without else")
            self.emit_tail_if(stmt, indent)
            return
        if kind == "switch":
            self.emit_switch(stmt, indent, target="__return__")
            return
        if kind == "ifchain":
            self.emit_ifchain_tail(stmt, indent)
            return
        raise TranslationError(f"unsupported value statement {kind}")

    def emit_tail_if(self, stmt, indent: int) -> None:
        _, cond, then, other = stmt
        inline = self.tail_inline(stmt)
        if inline is not None:
            self.write(indent, inline)
            return
        self.write(indent, f"if ({self.expr(cond)}) {{")
        self.emit_tail(then, indent + 1)
        self.write(indent, "} else {")
        self.emit_tail(other, indent + 1)
        self.write(indent, "}")

    def tail_inline(self, stmt) -> str | None:
        if stmt is None:
            return None
        if stmt[0] == "expr":
            if self.is_transparent(stmt[1]) or stmt[1][0] == "ifchain":
                return None
            value = self.expr(stmt[1])
            if infer(stmt[1], self.cur_scope(), self.tables) == "Never":
                return value
            return f"return {value}"
        if stmt[0] == "block":
            if not stmt[1]:
                return None
            if any(s[0] not in ("expr", "return", "assign", "block", "if") for s in stmt[1][:-1]):
                return None
            parts = []
            for inner in stmt[1][:-1]:
                part = self.inline_stmt(inner)
                if part is None:
                    return None
                parts.append(part)
            tail = self.tail_inline(stmt[1][-1])
            if tail is None:
                return None
            parts.append(tail)
            return "; ".join(parts)
        if stmt[0] == "if" and stmt[3] is not None:
            then = self.tail_inline(stmt[2])
            other = self.tail_inline(stmt[3])
            if then is not None and other is not None:
                return f"if ({self.expr(stmt[1])}) {{ {then} }} else {{ {other} }}"
        return None

    def emit_ifchain_stmt(self, expr, indent: int) -> None:
        branches, has_else = expr[1], expr[2]
        for index, (labels, body) in enumerate(branches):
            if not labels:
                self.write(indent, "} else {")
            elif index == 0:
                self.write(indent, f"if ({self.expr(labels[0])}) {{")
            else:
                self.write(indent, f"}} else if ({self.expr(labels[0])}) {{")
            if body[0] == "block":
                self.emit_block(body[1], indent + 1, allow_tail=False)
            else:
                self.emit_stmt(body, indent + 1)
        if branches:
            self.write(indent, "}")

    def emit_ifchain_tail(self, expr, indent: int) -> None:
        branches, has_else = expr[1], expr[2]
        for index, (labels, body) in enumerate(branches):
            if not labels:
                self.write(indent, "} else {")
            elif index == 0:
                self.write(indent, f"if ({self.expr(labels[0])}) {{")
            else:
                self.write(indent, f"}} else if ({self.expr(labels[0])}) {{")
            self.emit_value_stmt_return(body, indent + 1)
        if branches:
            self.write(indent, "}")

    def emit_ifchain_assign(self, expr, target: str, indent: int) -> None:
        branches, has_else = expr[1], expr[2]
        for index, (labels, body) in enumerate(branches):
            if not labels:
                self.write(indent, "} else {")
            elif index == 0:
                self.write(indent, f"if ({self.expr(labels[0])}) {{")
            else:
                self.write(indent, f"}} else if ({self.expr(labels[0])}) {{")
            self.emit_value_stmt(body, target, indent + 1)
        if branches:
            self.write(indent, "}")

    # -- lowering for value-position control flow ---------------------------
    def needs_lowering(self, expr) -> bool:
        if expr[0] in ("ifexpr", "ifchain", "switch", "elvis_return"):
            return True
        if self.is_transparent(expr):
            return True
        return False

    def emit_return_value(self, expr, indent: int) -> None:
        if self.is_transparent(expr):
            self.emit_transparent(expr, indent, "__return__")
            return
        kind = expr[0]
        if kind == "ifexpr":
            self.write(indent, f"if ({self.expr(expr[1])}) {{")
            self.emit_value_stmt_return(expr[2], indent + 1)
            self.write(indent, "} else {")
            self.emit_value_stmt_return(expr[3], indent + 1)
            self.write(indent, "}")
            return
        if kind == "ifchain":
            self.emit_ifchain_tail(expr, indent)
            return
        if kind == "switch":
            self.emit_switch(expr, indent, target="__return__")
            return
        if kind == "elvis_return":
            temp = self.fresh_temp("elvis")
            self.write(indent, f"let {temp} = {self.expr(expr[1])}")
            self.write(indent, f"if {temp} == nil {{")
            self.emit_stmt(expr[2], indent + 1)
            self.write(indent, "}")
            self.write(indent, f"return {temp}!")
            return
        self.write(indent, f"return {self.expr(expr)}")

    def emit_value(self, expr, target: str, indent: int) -> None:
        if self.is_transparent(expr):
            self.emit_transparent(expr, indent, target)
            return
        kind = expr[0]
        if kind == "ifexpr":
            self.write(indent, f"if ({self.expr(expr[1])}) {{")
            self.emit_value_stmt(expr[2], target, indent + 1)
            self.write(indent, "} else {")
            self.emit_value_stmt(expr[3], target, indent + 1)
            self.write(indent, "}")
            return
        if kind == "ifchain":
            self.emit_ifchain_assign(expr, target, indent)
            return
        if kind == "switch":
            self.emit_switch(expr, indent, target=target)
            return
        if kind == "elvis_return":
            temp = self.fresh_temp("elvis")
            self.write(indent, f"let {temp} = {self.expr(expr[1])}")
            self.write(indent, f"if {temp} == nil {{")
            self.emit_stmt(expr[2], indent + 1)
            self.write(indent, "}")
            self.write(indent, f"{target} = {temp}!")
            return
        if infer(expr, self.cur_scope(), self.tables) == "Never":
            self.write(indent, self.expr(expr))
            return
        rendered = self.expr(expr)
        if expr[0] == "var" and rendered == target:
            return
        self.write(indent, f"{target} = {rendered}")

    def emit_value_stmt(self, stmt, target: str, indent: int) -> None:
        if stmt[0] == "block":
            stmts = stmt[1]
            if not stmts:
                raise TranslationError("empty block in value position")
            for inner in stmts[:-1]:
                self.emit_stmt(inner, indent)
            self.emit_value_stmt(stmts[-1], target, indent)
            return
        if stmt[0] == "expr":
            self.emit_value(stmt[1], target, indent)
            return
        if stmt[0] == "return":
            self.emit_stmt(stmt, indent)
            return
        if stmt[0] == "if":
            if stmt[3] is None:
                raise TranslationError("value-position 'if' without else")
            self.write(indent, f"if ({self.expr(stmt[1])}) {{")
            self.emit_value_stmt(stmt[2], target, indent + 1)
            self.write(indent, "} else {")
            self.emit_value_stmt(stmt[3], target, indent + 1)
            self.write(indent, "}")
            return
        if stmt[0] == "ifchain":
            self.emit_ifchain_assign(stmt, target, indent)
            return
        if stmt[0] == "switch":
            self.emit_switch(stmt, indent, target=target)
            return
        raise TranslationError(f"unsupported value statement {stmt[0]}")

    def emit_value_stmt_return(self, stmt, indent: int) -> None:
        if stmt[0] == "block":
            stmts = stmt[1]
            if not stmts:
                raise TranslationError("empty block in value position")
            for inner in stmts[:-1]:
                self.emit_stmt(inner, indent)
            self.emit_value_stmt_return(stmts[-1], indent)
            return
        if stmt[0] == "expr":
            if infer(stmt[1], self.cur_scope(), self.tables) == "Never":
                self.write(indent, self.expr(stmt[1]))
            else:
                self.emit_return_value(stmt[1], indent)
            return
        if stmt[0] == "return":
            self.emit_stmt(stmt, indent)
            return
        if stmt[0] == "if":
            if stmt[3] is None:
                raise TranslationError("value-position 'if' without else")
            self.write(indent, f"if ({self.expr(stmt[1])}) {{")
            self.emit_value_stmt_return(stmt[2], indent + 1)
            self.write(indent, "} else {")
            self.emit_value_stmt_return(stmt[3], indent + 1)
            self.write(indent, "}")
            return
        if stmt[0] == "ifchain":
            self.emit_ifchain_tail(stmt, indent)
            return
        if stmt[0] == "switch":
            self.emit_switch(stmt, indent, target="__return__")
            return
        if stmt[0] == "local":
            self.emit_stmt(stmt, indent)
            return
        raise TranslationError(f"unsupported return-value statement {stmt[0]}")

    # -- transparent inline scopes (use / runCatching / getOrDefault) -------
    def is_transparent(self, expr) -> bool:
        if expr[0] != "call":
            return False
        name = dotted_name(expr[1])
        if name in ("runCatching", "kotlin.runCatching"):
            return True
        if expr[1][0] == "member" and expr[1][2] == "use":
            return True
        if expr[1][0] == "member" and expr[1][2] == "getOrDefault":
            return self.is_transparent(expr[1][1])
        return False

    def emit_transparent(self, expr, indent: int, target: str) -> None:
        if expr[0] != "call":
            raise TranslationError("transparent expression is not a call")
        callee = expr[1]
        args = expr[2]
        if callee[0] == "member" and callee[2] == "getOrDefault":
            inner = callee[1]
            if not self.is_transparent(inner):
                raise TranslationError("getOrDefault without a transparent receiver")
            self.emit_transparent(inner, indent, target)
            return
        if callee[0] == "member" and callee[2] == "use":
            receiver = callee[1]
            lam = args[-1]
            if lam[0] != "lambda":
                raise TranslationError(f"{callee[2]} without a lambda")
            recv_type = infer(receiver, self.cur_scope(), self.tables)
            binding = lam[1][0] if lam[1] else "it"
            self.write(indent, f"let {binding} = {self.expr(receiver)}")
            scope = dict(self.cur_scope())
            scope[binding] = recv_type
            self.scope_stack.append(scope)
            self.emit_value_block(lam[2][1], target, indent)
            self.scope_stack.pop()
            return
        name = dotted_name(callee)
        if name in ("runCatching", "kotlin.runCatching"):
            lam = args[-1]
            if lam[0] != "lambda":
                raise TranslationError("runCatching without a lambda")
            self.transparent_stack.append(name)
            try:
                self.emit_value_block(lam[2][1], target, indent)
            finally:
                self.transparent_stack.pop()
            return
        raise TranslationError(f"unsupported transparent call {name!r}")

    def emit_value_block(self, stmts, target: str, indent: int) -> None:
        if not stmts:
            raise TranslationError("transparent block is empty")
        for inner in stmts[:-1]:
            self.emit_stmt(inner, indent)
        last = stmts[-1]
        if target == "discard":
            if last[0] == "expr" and (self.is_transparent(last[1]) or last[1][0] == "ifchain"):
                self.emit_transparent_or_ifchain(last[1], indent, "discard")
            else:
                self.emit_stmt(last, indent)
            return
        if target == "__return__":
            self.emit_value_stmt_return(last, indent)
            return
        self.emit_value_stmt(last, target, indent)

    def emit_transparent_or_ifchain(self, expr, indent: int, target: str) -> None:
        if self.is_transparent(expr):
            self.emit_transparent(expr, indent, target)
            return
        if target == "__return__":
            self.emit_return_value(expr, indent)
        else:
            self.emit_value(expr, target, indent)

    # -- System.arraycopy ---------------------------------------------------
    def is_system_arraycopy(self, expr) -> bool:
        return expr[0] == "call" and dotted_name(expr[1]) in ("System.arraycopy",)

    def emit_system_arraycopy(self, expr, indent: int) -> None:
        args = expr[2]
        if len(args) != 5:
            raise TranslationError("System.arraycopy takes exactly five arguments")
        src, dst = self.expr(args[0]), self.expr(args[2])
        if src != dst:
            raise TranslationError(
                "System.arraycopy with distinct source and destination is not supported "
                "(the recovered cores only copy a buffer onto itself)"
            )
        self.write(
            indent,
            f"{dst} = arraycopy({src}, {self.expr(args[1])}, {self.expr(args[3])}, {self.expr(args[4])})",
        )

    # -- switch (Kotlin when) ----------------------------------------------
    def emit_switch(self, stmt, indent: int, target: str | None) -> None:
        _, subject, branches, has_else = stmt
        if not has_else:
            raise TranslationError("'when' without 'else' is not supported")
        mode = "return" if target == "__return__" else ("assign" if target else "statement")
        self.write(indent, f"switch {self.expr(subject)} {{")
        for labels, body in branches:
            label_text = "default" if not labels else "case " + ", ".join(self.expr(label) for label in labels)
            if mode == "return":
                inline = self.tail_inline(body)
                if inline is not None:
                    self.write(indent + 1, f"{label_text}: {inline}")
                else:
                    self.write(indent + 1, f"{label_text}:")
                    self.emit_tail(body, indent + 2)
            elif mode == "assign":
                chunk = body
                if chunk[0] == "block" and len(chunk[1]) == 1:
                    chunk = chunk[1][0]
                if chunk[0] == "expr":
                    if infer(chunk[1], self.cur_scope(), self.tables) == "Never":
                        self.write(indent + 1, f"{label_text}: {self.expr(chunk[1])}")
                    else:
                        self.write(indent + 1, f"{label_text}: {target} = {self.expr(chunk[1])}")
                else:
                    self.write(indent + 1, f"{label_text}:")
                    self.emit_value_stmt(body, target, indent + 2)
            else:
                self.write(indent + 1, f"{label_text}:")
                self.emit_nested_stmt(body, indent + 2)
        self.write(indent, "}")

    # -- expressions --------------------------------------------------------
    def cur_scope(self) -> dict:
        return self.scope_stack[-1] if self.scope_stack else {}

    def expr(self, e, unwrap: bool = True) -> str:
        kind = e[0]
        if kind == "lit":
            return e[1]
        if kind == "bool":
            return "true" if e[1] else "false"
        if kind == "null":
            return "nil"
        if kind == "var":
            if e[1] == "this":
                return "self"
            name = e[1]
            if self.rename_stack and name in self.rename_stack[-1]:
                name = self.rename_stack[-1][name]
            if unwrap and name not in STATIC_NAMES:
                t = infer(e, self.cur_scope(), self.tables)
                if isinstance(t, tuple) and t[0] == "optional":
                    return f"{name}!"
            return name
        if kind == "paren":
            return f"({self.expr(e[1], unwrap=unwrap)})"
        if kind == "bin":
            return self.binary(e)
        if kind == "un":
            return self.unary(e)
        if kind == "member":
            return self.member(e, unwrap=unwrap)
        if kind == "index":
            idx_type = infer(e[2], self.cur_scope(), self.tables)
            idx = self.expr(e[2])
            if idx_type in INT_TYPES:
                idx = f"Int({idx})"
            return f"{self.expr(e[1])}[{idx}]"
        if kind == "call":
            return self.call(e)
        if kind == "run":
            return self.run_block(e[1])
        if kind == "ref":
            return f"{self.expr(e[1])}.{e[2]}"
        if kind == "ifexpr":
            return self.ternary(e)
        if kind == "ifchain":
            return self.ifchain_ternary(e)
        if kind == "elvis_return":
            raise TranslationError("elvis-with-return in a nested expression is not supported")
        raise TranslationError(f"unsupported expression {kind}")

    def expr_lvalue(self, e) -> str:
        if e[0] in ("var", "member", "index"):
            return self.expr(e, unwrap=False)
        raise TranslationError(f"unsupported assignment target {e[0]}")

    def ternary(self, e) -> str:
        _, cond, then, other = e
        return f"({self.expr(cond)} ? {self.branch_expr(then)} : {self.branch_expr(other)})"

    def ifchain_ternary(self, e) -> str:
        branches, has_else = e[1], e[2]
        if not has_else:
            raise TranslationError("'when' without 'else' is not supported")
        result = self.branch_expr(branches[-1][1])
        for labels, body in reversed(branches[:-1]):
            if not labels:
                raise TranslationError("subject-less 'when' branch lost its condition")
            result = f"({self.expr(labels[0])} ? {self.branch_expr(body)} : {result})"
        return result

    def branch_expr(self, stmt) -> str:
        if stmt[0] == "block":
            if len(stmt[1]) != 1:
                raise TranslationError("multi-statement branch in expression position")
            return self.branch_expr(stmt[1][0])
        if stmt[0] == "expr":
            return self.expr(stmt[1])
        if stmt[0] == "if":
            if stmt[3] is None:
                raise TranslationError("value-position 'if' without else")
            return self.ternary(("ifexpr", stmt[1], stmt[2], stmt[3]))
        raise TranslationError(f"unsupported expression branch {stmt[0]}")

    def binary(self, e) -> str:
        _, op, a, b = e
        if op in ("..", "..<"):
            spread = "..." if op == ".." else "..<"
            return f"({self.expr(a)} {spread} {self.expr(b)})"
        if op == "until":
            return f"({self.expr(a)} ..< {self.expr(b)})"
        if op == "in":
            return f"({self.expr(b)}).contains({self.expr(a)})"
        if op == "!in":
            return f"!({self.expr(b)}).contains({self.expr(a)})"
        if op == "?:":
            return f"({self.expr(a)} ?? {self.expr(b)})"
        if op in ("and", "or", "xor"):
            operator = {"and": "&", "or": "|", "xor": "^"}[op]
            left = self.coerce_numeric(self.expr(a), infer(a, self.cur_scope(), self.tables), infer(e, self.cur_scope(), self.tables))
            right = self.coerce_numeric(self.expr(b), infer(b, self.cur_scope(), self.tables), infer(e, self.cur_scope(), self.tables))
            return f"({left} {operator} {right})"
        if op in ("shl", "shr"):
            shift_type = infer(a, self.cur_scope(), self.tables)
            if shift_type not in INT_TYPES:
                raise TranslationError(f"cannot type shift operand {shift_type!r}")
            operator = "<<" if op == "shl" else ">>"
            return f"({self.expr(a)} {operator} {self.masked_shift(self.expr(b), shift_type)})"
        if op == "ushr":
            shift_type = infer(a, self.cur_scope(), self.tables)
            if shift_type not in INT_TYPES:
                raise TranslationError(f"cannot type shift operand {shift_type!r}")
            count = self.masked_shift(self.expr(b), shift_type)
            if shift_type == "Int64":
                return (
                    f"(Int64(bitPattern: UInt64(bitPattern: {self.expr(a)}) >> "
                    f"UInt64({count})))"
                )
            return (
                f"(Int32(bitPattern: UInt32(bitPattern: {self.expr(a)}) >> "
                f"UInt32({count})))"
            )
        t = infer(e, self.cur_scope(), self.tables)
        left_type = infer(a, self.cur_scope(), self.tables)
        right_type = infer(b, self.cur_scope(), self.tables)
        if op in COMPARISONS and (a[0] == "null" or b[0] == "null"):
            left = self.expr(a, unwrap=False)
            right = self.expr(b, unwrap=False)
            return f"{left} {op} {right}"
        common = common_numeric(left_type, right_type)
        left = self.coerce_numeric(self.expr(a), left_type, common or t)
        right = self.coerce_numeric(self.expr(b), right_type, common or t)
        if t in INT_TYPES and op in ARITHMETIC:
            op = WRAPPING_OP[op]
        if op in COMPARISONS:
            # Swift comparison operators are non-associative, so a comparison
            # nested in a comparison plane needs its own parentheses.
            if left_type == "Bool":
                left = f"({left})"
            if right_type == "Bool":
                right = f"({right})"
        return f"{left} {op} {right}"

    def masked_shift(self, count: str, type_) -> str:
        """JVM shift counts are masked to 5 bits for Int and 6 for Long."""
        mask = 63 if type_ == "Int64" else 31
        return f"({count} & {mask})"

    def coerce_numeric(self, value: str, from_type, to_type) -> str:
        if not (is_numeric(from_type) and is_numeric(to_type)):
            return value
        if from_type == to_type:
            return value
        if NUMERIC_RANK[to_type] > NUMERIC_RANK[from_type]:
            return f"{to_type}({value})"
        return value

    def unary(self, e) -> str:
        _, op, operand = e
        t = infer(operand, self.cur_scope(), self.tables)
        inner = self.expr(operand)
        if op == "-":
            if t in INT_TYPES:
                return f"(0 &- {inner})"
            return f"-{inner}"
        if op == "+":
            return inner
        return f"!{inner}"

    def member(self, e, unwrap: bool = True) -> str:
        _, recv, name = e
        recv_type = optional_inner(infer(recv, self.cur_scope(), self.tables))
        if name == "bytes" and recv_type == "Ptr":
            return f"{self.expr(recv)}.buffer"
        if name == "size" and recv_type == "ByteBuffer":
            return f"{self.expr(recv)}.count"
        if name == "isEmpty" and recv_type == "ByteBuffer":
            return f"{self.expr(recv)}.isEmpty"
        if name in ("size", "count") and recv_type == "ByteBuffer":
            return f"{self.expr(recv)}.count"
        if recv_type in FLOAT_TYPES and name in ("isNaN", "isFinite", "isInfinite"):
            return f"({self.expr(recv)}).{name}"
        if recv_type in FLOAT_TYPES and name in ("NaN", "POSITIVE_INFINITY", "NEGATIVE_INFINITY"):
            swift = {"NaN": ".nan", "POSITIVE_INFINITY": ".infinity", "NEGATIVE_INFINITY": ".-infinity"}[name]
            if swift.startswith(".-"):
                return f"(-{recv_type}.infinity)"
            return f"{recv_type}{swift}"
        if recv_type == "String" and name == "length":
            return f"Int32({self.expr(recv)}.count)"
        if isinstance(recv_type, tuple) and recv_type[0] == "array" and name in ("size", "lastIndex", "count"):
            if name == "lastIndex":
                return f"(Int32({self.expr(recv)}.count) &- 1)"
            return f"Int32({self.expr(recv)}.count)"
        if isinstance(recv_type, tuple) and recv_type[0] == "array" and name == "indices":
            return f"(0 ..< Int32({self.expr(recv)}.count))"
        rendered = f"{self.expr(recv)}.{name}"
        if unwrap:
            t = infer(e, self.cur_scope(), self.tables)
            if isinstance(t, tuple) and t[0] == "optional":
                return f"{rendered}!"
        return rendered

    def run_block(self, block) -> str:
        stmts = block[1]
        tail_type = infer_block_value(stmts, self.cur_scope(), self.tables)
        parts = [self.expr_stmt_inline(stmt) for stmt in stmts[:-1]]
        tail = self.tail_inline(stmts[-1])
        if tail is None:
            raise TranslationError("run block tail is not a simple statement")
        parts.append(tail)
        joined = "; ".join(parts)
        return f"({{ () -> {self.type_text(tail_type)} in {joined} }})()"

    def discarded(self, e) -> str:
        """A statement-position expression: discard a non-Void result explicitly."""
        if infer(e, self.cur_scope(), self.tables) in ("Void", "Never"):
            return self.expr(e)
        return f"_ = {self.expr(e)}"

    def expr_stmt_inline(self, stmt) -> str:
        if stmt[0] == "expr":
            return self.discarded(stmt[1])
        if stmt[0] == "assign":
            _, lhs, op, rhs = stmt
            if op == "=":
                return f"{self.expr_lvalue(lhs)} = {self.expr(rhs)}"
            delta = "1" if rhs is None else self.expr(rhs)
            lhs_type = infer(lhs, self.cur_scope(), self.tables)
            if lhs_type in INT_TYPES and op in ("+=", "-=", "*=", "++", "--"):
                op = {
                    "+=": "&+=",
                    "-=": "&-=",
                    "*=": "&*=",
                    "++": "&+=",
                    "--": "&-=",
                }[op]
            elif op == "++":
                op = "+="
            elif op == "--":
                op = "-="
            return f"{self.expr_lvalue(lhs)} {op} {delta}"
        raise TranslationError(f"unsupported statement inside run block: {stmt[0]}")

    def call(self, e) -> str:
        _, callee, args = e
        name = dotted_name(callee)
        if name in ("kotlin.math.abs", "abs", "kotlin.math.max", "max", "kotlin.math.min", "min", "maxOf", "minOf"):
            function = {
                "kotlin.math.abs": "abs",
                "abs": "abs",
                "kotlin.math.max": "Swift.max",
                "max": "Swift.max",
                "maxOf": "Swift.max",
                "kotlin.math.min": "Swift.min",
                "min": "Swift.min",
                "minOf": "Swift.min",
            }[name]
            return f"{function}({', '.join(self.arg(a) for a in args)})"
        if name in ("kotlin.math.exp", "exp"):
            return f"Foundation.exp({self.arg(args[0])})"
        if name in ("kotlin.math.pow", "Math.pow", "java.lang.Math.pow"):
            return self.pow(args, None)
        if name == "Integer.compareUnsigned":
            if len(args) != 2:
                raise TranslationError("Integer.compareUnsigned takes exactly two arguments")
            return f"compareUnsigned({self.arg(args[0])}, {self.arg(args[1])})"
        if callee[0] == "member" and callee[1][0] == "var" and callee[1][1] in ("Float", "Double"):
            if callee[2] == "fromBits":
                width = "UInt64" if callee[1][1] == "Double" else "UInt32"
                return f"{callee[1][1]}(bitPattern: {width}(bitPattern: {self.arg(args[0])}))"
            raise TranslationError(f"unsupported static {callee[1][1]}.{callee[2]}")
        if callee[0] == "member":
            return self.method_call(callee[1], callee[2], args)
        if name is None:
            raise TranslationError("unsupported callee")
        if name in ("error", "fatalError", "require", "check", "precondition") and self.transparent_stack:
            raise TranslationError(
                f"{name}() inside {self.transparent_stack[-1]} {{ }} is not supported: "
                "Kotlin catches the throw and yields the getOrDefault sentinel, but the "
                "flattened Swift block has no exception to catch"
            )
        if name == "error":
            rendered = ", ".join(self.arg(a) for a in args if a[0] != "lambda")
            return f"fatalError({rendered})"
        if name in ("require", "check"):
            parts = [self.arg(a) for a in args if a[0] != "lambda"]
            for a in args:
                if a[0] == "lambda":
                    parts.append(self.lambda_message(a))
            return f"precondition({', '.join(parts)})"
        if name == "ByteArray":
            if len(args) == 2 and args[1][0] == "lambda":
                return f"ByteBuffer(count: {self.arg(args[0])}) {self.lambda_text(args[1], 'Int32', value=True)}"
            return f"ByteBuffer(count: {self.arg(args[0])})"
        if name == "Ptr":
            return f"Ptr({', '.join(self.arg(a) for a in args)})"
        if name in ("doubleArrayOf", "intArrayOf", "floatArrayOf"):
            elems = ", ".join(self.arg(a) for a in args)
            elem_type = {"doubleArrayOf": "Double", "intArrayOf": "Int32", "floatArrayOf": "Float"}[name]
            return f"([{elems}] as [{elem_type}])"
        if name == "arrayOf":
            return f"[{', '.join(self.arg(a) for a in args)}]"
        if name == "FloatArray":
            if len(args) == 2 and args[1][0] == "lambda":
                return f"floatArray({self.arg(args[0])}) {self.lambda_text(args[1], 'Int32', value=True)}"
            return f"floatArray({self.arg(args[0])})"
        if name in STREAM_TYPES:
            return f"{name}({', '.join(self.arg(a) for a in args)})"
        local_funcs = self.cur_scope().get("__funcs__", {})
        if name in local_funcs:
            return f"{name}({self.args_text(args, local_funcs[name][2], False)})"
        if name in self.tables.funcs or name in RUNTIME_FUNCS:
            expected = self.tables.func_params.get(name, [])
            return f"{name}({self.args_text(args, expected, False)})"
        if self.tables.class_stack:
            klass = self.tables.class_stack[-1]
            methods = self.tables.classes[klass]["methods"]
            if name in methods:
                expected = self.tables.method_params.get((klass, name), [])
                return f"{name}({self.args_text(args, expected, False)})"
        if name in self.tables.classes:
            data = self.tables.classes[name]["kind"] == "data"
            expected = self.tables.class_params.get(name, [])
            return f"{RENAMES.get(name, name)}({self.args_text(args, expected, data)})"
        raise TranslationError(f"unsupported call to {name!r}")

    def lambda_message(self, lam) -> str:
        stmts = lam[2][1]
        if len(stmts) != 1 or stmts[0][0] != "expr":
            raise TranslationError("unsupported trailing lambda")
        return self.expr(stmts[0][1])

    def args_text(self, args, expected, labels: bool) -> str:
        parts = []
        for index, a in enumerate(args):
            if a[0] == "named":
                if index >= len(expected) or a[1] != expected[index]:
                    raise TranslationError(
                        f"named argument {a[1]!r} does not match declaration position {index} "
                        f"({expected[index] if index < len(expected) else '<none>'})"
                    )
                parts.append(f"{a[1]}: {self.expr(a[2])}" if labels else self.expr(a[2]))
            elif a[0] == "lambda":
                raise TranslationError("unexpected lambda argument")
            else:
                parts.append(self.expr(a))
        return ", ".join(parts)

    def arg(self, a, label: bool = False) -> str:
        if a[0] == "named":
            if not label:
                raise TranslationError("named argument where a label is not allowed")
            return f"{a[1]}: {self.expr(a[2])}"
        if a[0] == "lambda":
            raise TranslationError("unexpected lambda argument")
        return self.expr(a)

    def lambda_text(self, lam, param_type, value: bool = False) -> str:
        params, block = lam[1], lam[2]
        name = params[0] if params else "it"
        scope = dict(self.cur_scope())
        scope[name] = param_type
        self.scope_stack.append(scope)
        try:
            body = self.inline_block(block[1], value=value)
        finally:
            self.scope_stack.pop()
        return f"{{ {name} in {body} }}"

    def inline_block(self, stmts, value: bool = False) -> str:
        if not stmts:
            raise TranslationError("empty lambda body")
        parts = []
        for stmt in stmts[:-1]:
            text = self.inline_stmt_block(stmt)
            if text is None:
                raise TranslationError(f"unsupported lambda statement {stmt[0]}")
            parts.append(text)
        last = stmts[-1]
        if value:
            if last[0] != "expr":
                raise TranslationError(f"value lambda tail is not an expression: {last[0]}")
            parts.append(self.expr(last[1]))
        else:
            text = self.inline_stmt_block(last)
            if text is None:
                raise TranslationError(f"unsupported lambda statement {last[0]}")
            parts.append(text)
        return "; ".join(parts)

    def inline_stmt_block(self, stmt) -> str | None:
        if stmt[0] == "local":
            _, mutable, name, type_, expr = stmt
            t = map_type(type_) if type_ else infer(expr, self.cur_scope(), self.tables)
            self.cur_scope()[name] = t
            keyword = "var" if mutable else "let"
            return f"{keyword} {name}: {self.type_text(t)} = {self.expr(expr)}"
        if stmt[0] == "expr":
            return self.discarded(stmt[1])
        if stmt[0] == "if":
            inline_then = self.inline_stmt(stmt[2])
            inline_else = self.inline_stmt(stmt[3])
            if inline_then is None or (stmt[3] is not None and inline_else is None):
                return None
            if stmt[3] is None:
                return f"if ({self.expr(stmt[1])}) {{ {inline_then} }}"
            return f"if ({self.expr(stmt[1])}) {{ {inline_then} }} else {{ {inline_else} }}"
        return self.inline_stmt(stmt)

    def method_call(self, recv, name, args) -> str:
        recv_type = infer(recv, self.cur_scope(), self.tables)
        if name in ("toInt", "toLong", "toDouble", "toFloat", "toByte"):
            if name == "toInt" and recv_type == "String":
                return f"Int32({self.expr(recv)}, radix: {self.arg(args[0])})!"
            return self.conversion(recv_type, name, recv)
        if name in ("isNaN", "isFinite", "isInfinite"):
            return f"({self.expr(recv)}).{name}"
        if name == "pow":
            return self.pow(args, recv)
        if name == "toRawBits":
            if recv_type == "Double":
                return f"Int64(bitPattern: ({self.expr(recv)}).bitPattern)"
            return f"Int32(bitPattern: ({self.expr(recv)}).bitPattern)"
        if name == "plus":
            return f"{self.expr(recv)}.plus({self.arg(args[0])})"
        if name in ("copyInto", "fill", "copyOfRange", "toByteArray"):
            return f"{self.expr(recv)}.{name}({', '.join(self.arg(a) for a in args)})"
        if name in ("readInt", "readFloat", "readBoolean", "available", "readFully",
                    "writeInt", "writeFloat", "writeBoolean", "write"):
            return f"{self.expr(recv)}.{name}({', '.join(self.arg(a) for a in args)})"
        if name == "isEmpty":
            return f"{self.expr(recv)}.isEmpty"
        if name == "substring":
            return f"substring({self.expr(recv)}, {', '.join(self.arg(a) for a in args)})"
        if name == "format":
            # Java prints a Long with `%x` as 16 hex digits; Swift's `%x` reads a
            # 32-bit word, so a 64-bit integer argument needs the `ll` length
            # modifier. Only applied to a literal single-conversion format.
            format_text = self.expr(recv)
            if len(args) == 1 and infer(args[0], self.cur_scope(), self.tables) == "Int64":
                match = re.fullmatch(r'"%([0-9]*)([xXdo])"', format_text)
                if match is not None:
                    format_text = f'"%{match.group(1)}ll{match.group(2)}"'
            return f"String(format: {format_text}, {', '.join(self.arg(a) for a in args)})"
        if name == "sum":
            return f"{self.expr(recv)}.reduce(0, +)"
        if name == "takeIf":
            return f"takeIf({self.expr(recv)}) {self.lambda_text(args[-1], recv_type, value=True)}"
        if name in ("coerceAtLeast", "coerceAtMost"):
            function = "Swift.max" if name == "coerceAtLeast" else "Swift.min"
            return f"{function}({self.expr(recv)}, {self.arg(args[0])})"
        if name == "getOrDefault":
            return f"({self.expr(recv)} ?? {self.arg(args[0])})"
        if name in ("xor", "and", "or", "shl", "shr"):
            if name in ("shl", "shr"):
                if recv_type not in INT_TYPES:
                    raise TranslationError(f"cannot type shift operand {recv_type!r}")
                operator = "<<" if name == "shl" else ">>"
                count = self.masked_shift(self.arg(args[0]), recv_type)
                return f"({self.expr(recv)} {operator} {count})"
            operator = {"xor": "^", "and": "&", "or": "|"}[name]
            return f"({self.expr(recv)} {operator} {self.arg(args[0])})"
        if name == "ushr":
            if recv_type not in INT_TYPES:
                raise TranslationError(f"cannot type shift operand {recv_type!r}")
            value = self.expr(recv)
            count = self.masked_shift(self.arg(args[0]), recv_type)
            if recv_type == "Int64":
                return f"Int64(bitPattern: UInt64(bitPattern: {value}) >> UInt64({count}))"
            return f"Int32(bitPattern: UInt32(bitPattern: {value}) >> UInt32({count}))"
        if name == "inv":
            return f"(~{self.expr(recv)})"
        if name == "use":
            raise TranslationError("use() outside a transparent statement position")
        if isinstance(recv_type, tuple) and recv_type[0] == "user":
            methods = self.tables.classes[recv_type[1]]["methods"]
            if name in methods:
                expected = self.tables.method_params.get((recv_type[1], name), [])
                return f"{self.expr(recv)}.{name}({self.args_text(args, expected, False)})"
        element = None
        if isinstance(recv_type, tuple) and recv_type[0] == "array":
            element = recv_type[1]
        elif recv_type == "ByteBuffer":
            element = "UInt8"
        if name == "forEach":
            arg = args[-1]
            receiver = self.expr(recv)
            if recv_type == "ByteBuffer":
                receiver = f"{receiver}.bytes"
            if arg[0] == "ref":
                return f"{receiver}.forEach {{ it in {self.expr(arg[1])}.{arg[2]}(it) }}"
            return f"{receiver}.forEach {self.lambda_text(arg, element or recv_type)}"
        raise TranslationError(f"unsupported method call {name!r} on {recv_type!r}")

    def pow(self, args, recv=None) -> str:
        if recv is not None:
            if len(args) != 1:
                raise TranslationError(f"method pow() takes one argument, got {len(args)}")
            recv_type = infer(recv, self.cur_scope(), self.tables)
            if recv_type not in FLOAT_TYPES:
                raise TranslationError(f"cannot type pow() on {recv_type!r}")
            call = f"Foundation.pow({self._to_double(recv)}, {self._to_double(args[0])})"
            return f"Float({call})" if recv_type == "Float" else call
        if len(args) != 2:
            raise TranslationError(f"kotlin.math.pow() takes two arguments, got {len(args)}")
        call = f"Foundation.pow({self._to_double(args[0])}, {self._to_double(args[1])})"
        if any(infer(a, self.cur_scope(), self.tables) == "Float" for a in args):
            return f"Float({call})"
        return call

    def _to_double(self, arg) -> str:
        rendered = self.arg(arg)
        if infer(arg, self.cur_scope(), self.tables) == "Float":
            return f"Double({rendered})"
        return rendered

    def conversion(self, recv_type, name, recv) -> str:
        value = self.expr(recv)
        if name == "toInt":
            if recv_type == "Int32":
                return value
            if recv_type == "Int64":
                return f"Int32(truncatingIfNeeded: {value})"
            if recv_type == "UInt8":
                return f"Int32({value})"
            if recv_type in FLOAT_TYPES:
                return f"clampToInt32({value})"
            if recv_type == "String":
                return f"clampToInt32(Double({value})!)"
        elif name == "toLong":
            if recv_type == "Int64":
                return value
            if recv_type == "Int32":
                return f"Int64({value})"
            if recv_type == "UInt8":
                return f"Int64({value})"
            if recv_type in FLOAT_TYPES:
                return f"clampToInt64({value})"
        elif name == "toDouble":
            if recv_type == "Double":
                return value
            if recv_type in ("Int32", "Int64", "Float", "UInt8"):
                return f"Double({value})"
        elif name == "toFloat":
            if recv_type == "Float":
                return value
            if recv_type in ("Double", "Int32", "Int64", "UInt8"):
                return f"Float({value})"
        elif name == "toByte":
            return f"UInt8(truncatingIfNeeded: {value})"
        raise TranslationError(f"unsupported conversion {name} from {recv_type!r}")


# ---------------------------------------------------------------------------
# Shared runtime (mirrors the Kotlin preamble)
# ---------------------------------------------------------------------------

RUNTIME_SOURCE = """\
{header}\
// Shared runtime for the generated vendor cores. Mirrors the Kotlin preamble
// (Ptr, b, C_DONE, f32, uLt/uLe/uGt/uGe, sBorrow4, the little-endian readers and
// writers) and adds the value-type conversions the numeric contract requires.
// It also provides the small helpers the hand-written cores rely on: FloatArray
// constructors, self-copy arraycopy, takeIf, substring, and java.io-compatible
// (big-endian) data streams over ByteBuffer.

import Foundation

/// Kotlin `ByteArray` with reference semantics: the recovered cores alias the same
/// bytes through more than one `Ptr`, so Swift arrays (value semantics) would drop
/// writes that cross a `Ptr` boundary.
final class ByteBuffer {{
    var bytes: [UInt8]

    init(_ bytes: [UInt8]) {{
        self.bytes = bytes
    }}

    init(count: Int32) {{
        self.bytes = [UInt8](repeating: 0, count: Int(count))
    }}

    var count: Int32 {{ Int32(bytes.count) }}

    var isEmpty: Bool {{ bytes.isEmpty }}

    func fill(_ value: UInt8) {{
        for index in bytes.indices {{
            bytes[index] = value
        }}
    }}

    /// Kotlin `ByteArray.copyInto(destination, destinationOffset, startIndex, endIndex)`.
    func copyInto(_ destination: ByteBuffer, _ destinationOffset: Int32 = 0, _ startIndex: Int32 = 0, _ endIndex: Int32? = nil) {{
        let start = Int(startIndex)
        let end = endIndex.map {{ Int($0) }} ?? bytes.count
        let slice = bytes[start..<end]
        let base = Int(destinationOffset)
        destination.bytes.replaceSubrange(base..<(base + slice.count), with: slice)
    }}
}}

struct Ptr {{
    let buffer: ByteBuffer
    let off: Int32

    init(_ buffer: ByteBuffer, _ off: Int32 = 0) {{
        self.buffer = buffer
        self.off = off
    }}

    private init(buffer: ByteBuffer, off: Int32) {{
        self.buffer = buffer
        self.off = off
    }}

    func plus(_ delta: Int32) -> Ptr {{
        Ptr(buffer: buffer, off: off &+ delta)
    }}
}}

let C_DONE: Int32 = -1

func b(_ value: Bool) -> Int32 {{ value ? 1 : 0 }}

func f32(_ value: Double) -> Double {{ Double(Float(value)) }}

func uLt(_ a: Int32, _ b: Int32) -> Bool {{ UInt32(bitPattern: a) < UInt32(bitPattern: b) }}

func uLe(_ a: Int32, _ b: Int32) -> Bool {{ UInt32(bitPattern: a) <= UInt32(bitPattern: b) }}

func uGt(_ a: Int32, _ b: Int32) -> Bool {{ UInt32(bitPattern: a) > UInt32(bitPattern: b) }}

func uGe(_ a: Int32, _ b: Int32) -> Bool {{ UInt32(bitPattern: a) >= UInt32(bitPattern: b) }}

/// Kotlin `Integer.compareUnsigned(a, b)`: -1, 0 or 1 from the UInt32 bit patterns.
func compareUnsigned(_ a: Int32, _ b: Int32) -> Int32 {{
    let left = UInt32(bitPattern: a)
    let right = UInt32(bitPattern: b)
    if left < right {{ return -1 }}
    if left > right {{ return 1 }}
    return 0
}}

func sBorrow4(_ a: Int32, _ b: Int32) -> Bool {{
    let r = a &- b
    return ((a ^ b) & (a ^ r)) < 0
}}

func u64ToDouble(_ value: Int64) -> Double {{ Double(UInt64(bitPattern: value)) }}

func readI32(_ p: Ptr) -> Int32 {{
    let base = Int(p.off)
    let bytes = p.buffer.bytes
    let value = UInt32(bytes[base])
        | (UInt32(bytes[base + 1]) << 8)
        | (UInt32(bytes[base + 2]) << 16)
        | (UInt32(bytes[base + 3]) << 24)
    return Int32(bitPattern: value)
}}

func writeI32(_ p: Ptr, _ value: Int32) {{
    let base = Int(p.off)
    let bits = UInt32(bitPattern: value)
    p.buffer.bytes[base] = UInt8(truncatingIfNeeded: bits)
    p.buffer.bytes[base + 1] = UInt8(truncatingIfNeeded: bits >> 8)
    p.buffer.bytes[base + 2] = UInt8(truncatingIfNeeded: bits >> 16)
    p.buffer.bytes[base + 3] = UInt8(truncatingIfNeeded: bits >> 24)
}}

func readI64(_ p: Ptr) -> Int64 {{
    let base = Int(p.off)
    let bytes = p.buffer.bytes
    var value: UInt64 = 0
    for index in 0..<8 {{
        value |= UInt64(bytes[base + index]) << (8 * UInt64(index))
    }}
    return Int64(bitPattern: value)
}}

func writeI64(_ p: Ptr, _ value: Int64) {{
    let base = Int(p.off)
    let bits = UInt64(bitPattern: value)
    for index in 0..<8 {{
        p.buffer.bytes[base + index] = UInt8(truncatingIfNeeded: bits >> (8 * UInt64(index)))
    }}
}}

func readF32(_ p: Ptr) -> Double {{ Double(Float(bitPattern: UInt32(bitPattern: readI32(p)))) }}

func writeF32(_ p: Ptr, _ value: Double) {{ writeI32(p, Int32(bitPattern: Float(value).bitPattern)) }}

func readF64(_ p: Ptr) -> Double {{ Double(bitPattern: UInt64(bitPattern: readI64(p))) }}

func writeF64(_ p: Ptr, _ value: Double) {{ writeI64(p, Int64(bitPattern: value.bitPattern)) }}

/// Kotlin `Double.toInt()`: truncates toward zero and clamps; NaN becomes 0.
func clampToInt32(_ value: Double) -> Int32 {{
    if value.isNaN {{ return 0 }}
    if value <= Double(Int32.min) {{ return Int32.min }}
    if value >= Double(Int32.max) {{ return Int32.max }}
    return Int32(value)
}}

func clampToInt32(_ value: Float) -> Int32 {{
    if value.isNaN {{ return 0 }}
    if value <= Float(Int32.min) {{ return Int32.min }}
    if value >= Float(Int32.max) {{ return Int32.max }}
    return Int32(value)
}}

/// Kotlin `Double.toLong()`: truncates toward zero and clamps; NaN becomes 0.
func clampToInt64(_ value: Double) -> Int64 {{
    if value.isNaN {{ return 0 }}
    if value <= Double(Int64.min) {{ return Int64.min }}
    if value >= Double(Int64.max) {{ return Int64.max }}
    return Int64(value)
}}

func clampToInt64(_ value: Float) -> Int64 {{
    if value.isNaN {{ return 0 }}
    if value <= Float(Int64.min) {{ return Int64.min }}
    if value >= Float(Int64.max) {{ return Int64.max }}
    return Int64(value)
}}

extension ByteBuffer {{
    /// Kotlin `ByteArray(size) {{ index -> ... }}` initializer.
    convenience init(count: Int32, _ body: (Int32) -> UInt8) {{
        self.init(count: count)
        for index in 0..<Int(count) {{
            bytes[index] = body(Int32(index))
        }}
    }}

    /// Kotlin `ByteArray.copyOfRange(fromIndex, toIndex)`.
    func copyOfRange(_ fromIndex: Int32, _ toIndex: Int32) -> ByteBuffer {{
        ByteBuffer(Array(bytes[Int(fromIndex)..<Int(toIndex)]))
    }}
}}

/// Kotlin `FloatArray(size)`; a Swift array keeps indices native.
func floatArray(_ count: Int32) -> [Float] {{
    [Float](repeating: 0, count: Int(count))
}}

func floatArray(_ count: Int32, _ body: (Int32) -> Float) -> [Float] {{
    (0..<Int(count)).map {{ body(Int32($0)) }}
}}

/// Kotlin's self-copy `System.arraycopy(buffer, srcPos, buffer, dstPos, length)`.
/// Swift arrays are values, so the copy returns a new array for the caller to
/// assign back; the translator rejects a distinct source and destination.
func arraycopy<T>(_ array: [T], _ srcPos: Int32, _ dstPos: Int32, _ length: Int32) -> [T] {{
    var result = array
    let source = Int(srcPos)
    let destination = Int(dstPos)
    for index in 0..<Int(length) {{
        result[destination + index] = array[source + index]
    }}
    return result
}}

func takeIf<T>(_ value: T, _ predicate: (T) -> Bool) -> T? {{
    predicate(value) ? value : nil
}}

func substring(_ text: String, _ start: Int32, _ end: Int32) -> String {{
    let lower = text.index(text.startIndex, offsetBy: Int(start))
    let upper = text.index(text.startIndex, offsetBy: Int(end))
    return String(text[lower..<upper])
}}

/// Kotlin `ByteArrayOutputStream` (java.io).
final class ByteArrayOutputStream {{
    var bytes: [UInt8] = []

    func toByteArray() -> ByteBuffer {{
        ByteBuffer(bytes)
    }}
}}

/// Kotlin `DataOutputStream` (java.io, big-endian), used by the hand-written
/// snapshot methods. Big-endian matters: the Kotlin snapshots persist across
/// the reference implementation and this port.
final class DataOutputStream {{
    private let stream: ByteArrayOutputStream

    init(_ stream: ByteArrayOutputStream) {{
        self.stream = stream
    }}

    func writeInt(_ value: Int32) {{
        let bits = UInt32(bitPattern: value)
        stream.bytes.append(UInt8(truncatingIfNeeded: bits >> 24))
        stream.bytes.append(UInt8(truncatingIfNeeded: bits >> 16))
        stream.bytes.append(UInt8(truncatingIfNeeded: bits >> 8))
        stream.bytes.append(UInt8(truncatingIfNeeded: bits))
    }}

    func writeFloat(_ value: Float) {{
        writeInt(Int32(bitPattern: value.bitPattern))
    }}

    func writeBoolean(_ value: Bool) {{
        stream.bytes.append(value ? 1 : 0)
    }}

    func write(_ value: ByteBuffer) {{
        stream.bytes.append(contentsOf: value.bytes)
    }}
}}

/// Kotlin `ByteArrayInputStream` (java.io).
final class ByteArrayInputStream {{
    let bytes: [UInt8]

    init(_ buffer: ByteBuffer) {{
        bytes = buffer.bytes
    }}
}}

/// Kotlin `DataInputStream` (java.io, big-endian). Reads are total: reading past
/// the end sets an underflow flag and yields zero/false instead of trapping, and
/// `available()` then returns a negative sentinel. The generated `runCatching`
/// restore checks `available() != 0` before accepting a snapshot, so a truncated
/// body returns its `getOrDefault(false)` value instead of crashing.
final class DataInputStream {{
    private let bytes: [UInt8]
    private var position: Int32 = 0
    private var underflow = false

    init(_ stream: ByteArrayInputStream) {{
        bytes = stream.bytes
    }}

    private func remaining() -> Int32 {{
        Int32(bytes.count) &- position
    }}

    private func canRead(_ count: Int32) -> Bool {{
        count >= 0 && remaining() >= count
    }}

    func readInt() -> Int32 {{
        guard canRead(4) else {{
            underflow = true
            return 0
        }}
        let value = (UInt32(bytes[Int(position)]) << 24)
            | (UInt32(bytes[Int(position) + 1]) << 16)
            | (UInt32(bytes[Int(position) + 2]) << 8)
            | UInt32(bytes[Int(position) + 3])
        position &+= 4
        return Int32(bitPattern: value)
    }}

    func readFloat() -> Float {{
        Float(bitPattern: UInt32(bitPattern: readInt()))
    }}

    func readBoolean() -> Bool {{
        guard canRead(1) else {{
            underflow = true
            return false
        }}
        let value = bytes[Int(position)]
        position &+= 1
        return value != 0
    }}

    func readFully(_ destination: ByteBuffer) {{
        guard canRead(destination.count) else {{
            underflow = true
            var index = 0
            while index < Int(destination.count) && position < Int32(bytes.count) {{
                destination.bytes[index] = bytes[Int(position)]
                position &+= 1
                index += 1
            }}
            return
        }}
        for index in 0..<Int(destination.count) {{
            destination.bytes[index] = bytes[Int(position) + index]
        }}
        position &+= destination.count
    }}

    func available() -> Int32 {{
        if underflow {{ return -1 }}
        return remaining()
    }}
}}
"""


def _runtime_decl_signature(name: str, tokens) -> None:
    """Reject a skipped declaration whose shape disagrees with the runtime."""
    texts = [token.text for token in tokens]
    index = 0
    while index < len(texts) and texts[index] in MODIFIERS:
        index += 1
    if name == "Ptr":
        if texts[index] == "data":
            index += 1
        if texts[index] != "class":
            raise TranslationError(
                f"shared preamble mismatch: runtime type {name!r} is not a class"
            )
        return
    if name == "C_DONE":
        if texts[index] != "val" or texts[index + 1] != name:
            raise TranslationError(
                f"shared preamble mismatch: runtime constant {name!r} is not a val"
            )
        if texts[index + 2] == ":":
            actual = KOTLIN_TO_SWIFT_TYPE.get(texts[index + 3], texts[index + 3])
        else:
            actual = RUNTIME_CONSTANTS[name]
        if actual != RUNTIME_CONSTANTS[name]:
            raise TranslationError(
                f"shared preamble mismatch: {name}: {actual}, runtime has "
                f"{RUNTIME_CONSTANTS[name]}"
            )
        return
    if texts[index] != "fun" or texts[index + 1] != name or texts[index + 2] != "(":
        raise TranslationError(
            f"shared preamble mismatch: runtime helper {name!r} is not a fun"
        )
    index += 3
    params = []
    while index < len(texts) and texts[index] != ")":
        if texts[index] in ("val", "var"):
            index += 1
        index += 1  # parameter name
        if index >= len(texts) or texts[index] != ":":
            raise TranslationError(
                f"shared preamble mismatch: {name}: malformed parameter list"
            )
        index += 1
        type_name = texts[index]
        index += 1
        params.append(KOTLIN_TO_SWIFT_TYPE.get(type_name, type_name))
        if index < len(texts) and texts[index] == "=":
            depth = 0
            while index < len(texts):
                token = texts[index]
                if token in ("(", "[", "{"):
                    depth += 1
                elif token in (")", "]", "}"):
                    if depth == 0:
                        break
                    depth -= 1
                elif token == "," and depth == 0:
                    break
                index += 1
        if index < len(texts) and texts[index] == ",":
            index += 1
    if index >= len(texts) or texts[index] != ")":
        raise TranslationError(
            f"shared preamble mismatch: {name}: unterminated parameter list"
        )
    index += 1
    returns = "Void"
    if index < len(texts) and texts[index] == ":":
        returns = KOTLIN_TO_SWIFT_TYPE.get(texts[index + 1], texts[index + 1])
    expected = RUNTIME_FUNCS[name]
    if (params, returns) != expected:
        raise TranslationError(
            f"shared preamble mismatch: {name}({', '.join(params)}) -> {returns}, "
            f"runtime has ({', '.join(expected[0])}) -> {expected[1]}"
        )


def validate_runtime_preamble(skipped) -> str | None:
    """Fail when the input's shared helpers are not the ones the runtime provides."""
    if not skipped:
        return None
    names = [name for name, _tokens in skipped]
    if len(names) != len(set(names)):
        raise TranslationError("shared preamble mismatch: a runtime helper is declared twice")
    missing = RUNTIME_SKIP - set(names)
    if missing:
        raise TranslationError(
            "shared preamble mismatch: missing runtime helper(s): "
            + ", ".join(sorted(missing))
        )
    signatures = {}
    for name, tokens in skipped:
        _runtime_decl_signature(name, tokens)
        signatures[name] = " ".join(token.text for token in tokens)
    payload = "\n".join(f"{name} {signatures[name]}" for name in sorted(signatures))
    digest = hashlib.sha256(payload.encode("utf-8")).hexdigest()
    if digest != RUNTIME_PREAMBLE_SHA256:
        raise TranslationError(
            f"shared preamble mismatch: sha256 {digest}, expected "
            f"{RUNTIME_PREAMBLE_SHA256}; VendorRuntime.swift no longer matches this "
            "source (update both together if the preamble changed on purpose)"
        )
    return digest


def runtime_source(version: str, preamble_digest: str | None = None) -> str:
    if preamble_digest is None:
        source = "// Source: shared Kotlin preamble, sha256 unavailable\n"
    else:
        source = (
            "// Source: shared Kotlin preamble declared by the generated cores, "
            f"sha256 {preamble_digest}\n"
        )
    header = (
        "// GENERATED — do not edit.\n"
        f"{source}"
        f"// Translator: Scripts/port-vendor-cores.py {version}\n"
        "\n"
    )
    return RUNTIME_SOURCE.format(header=header)


# ---------------------------------------------------------------------------
# Driver
# ---------------------------------------------------------------------------


def strip_prologue(source: str) -> str:
    """Drop the file annotation, package line and imports; the header replaces them.

    Imports are only type names for Java/Kotlin library classes the translator
    maps itself (java.io streams, kotlin.math) or same-package types that keep
    their Kotlin name in Swift. Keeping the lines would produce Swift `import`
    statements that do not exist.
    """
    kept = []
    for line in source.splitlines():
        stripped = line.strip()
        if stripped.startswith("@file:") or stripped.startswith("package ") or stripped.startswith("import "):
            continue
        kept.append(line)
    return "\n".join(kept) + "\n"


def header_for(source_label: str, commit: str, digest: str, version: str) -> str:
    return (
        "// GENERATED — do not edit.\n"
        f"// Source: {source_label} @ {commit}, sha256 {digest}\n"
        f"// Translator: Scripts/port-vendor-cores.py {version}\n"
        "\n"
        "import Foundation\n"
        "\n"
    )


def translate(source_text: str, source_label: str, commit: str, version: str):
    digest = hashlib.sha256(source_text.encode("utf-8")).hexdigest()
    tokens, comments = tokenize(strip_prologue(source_text))
    parser = Parser(tokens, comments)
    decls = parser.parse_file()
    preamble_digest = validate_runtime_preamble(parser.skipped)
    emitter = Emitter(header_for(source_label, commit, digest, version))
    output = emitter.emit_file(decls)
    stats = {
        "sha256": digest,
        "preamble_sha256": preamble_digest,
        "declarations": len(decls),
        "lines": output.count("\n"),
        "functions": sum(1 for d in decls if d[0] == "fun"),
        "classes": sum(1 for d in decls if d[0] == "class"),
    }
    return output, stats


def check_file(text: str, path: Path) -> bool:
    if not path.exists():
        print(f"missing generated file: {path}", file=sys.stderr)
        return False
    existing = path.read_text(encoding="utf-8")
    if existing == text:
        return True
    diff = difflib.unified_diff(
        existing.splitlines(keepends=True),
        text.splitlines(keepends=True),
        fromfile=str(path),
        tofile="<regenerated>",
    )
    sys.stderr.writelines(diff)
    return False


def main(argv) -> int:
    parser = argparse.ArgumentParser(
        description="Translate a generated vendor core from Kotlin to Swift.",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument("source", help="Kotlin source file")
    parser.add_argument("--output", required=True, help="Swift output path")
    parser.add_argument("--commit", required=True, help="source repository commit")
    parser.add_argument("--source-label", default=None, help="path recorded in the header (default: source as given)")
    parser.add_argument("--check", action="store_true", help="regenerate and diff instead of writing")
    args = parser.parse_args(argv)

    source_text = Path(args.source).read_text(encoding="utf-8")
    output, stats = translate(
        source_text, args.source_label or args.source, args.commit, TRANSLATOR_VERSION
    )
    # A core without its own copy of the shared preamble (the hand-written one)
    # still links against the same pinned runtime; stamp the pin, not "unavailable".
    preamble_digest = stats["preamble_sha256"] or RUNTIME_PREAMBLE_SHA256
    runtime = runtime_source(TRANSLATOR_VERSION, preamble_digest)

    out_path = Path(args.output)
    runtime_path = out_path.with_name(RUNTIME_FILENAME)

    if args.check:
        with tempfile.TemporaryDirectory() as scratch:
            fresh = Path(scratch)
            pairs = [
                (fresh / out_path.name, out_path, output),
                (fresh / runtime_path.name, runtime_path, runtime),
            ]
            for temp_path, _committed, text in pairs:
                temp_path.write_text(text, encoding="utf-8")
            drifted = False
            for temp_path, committed, _text in pairs:
                if not check_file(temp_path.read_text(encoding="utf-8"), committed):
                    drifted = True
            if drifted:
                print("drift detected: regenerate with the command in the script docstring", file=sys.stderr)
                return 1
            print(f"unchanged: {out_path} (+{RUNTIME_FILENAME})")
            return 0

    for needle, violation in (("print(", "print()"), ("Trio", '"Trio"'), ("UIKit", "UIKit")):
        if needle in output:
            raise TranslationError(f"generated output violates the plan constraints: {violation}")

    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(output, encoding="utf-8")
    runtime_path.write_text(runtime, encoding="utf-8")
    print(
        f"wrote {out_path} ({stats['lines']} lines, {stats['functions']} functions, "
        f"{stats['classes']} types) and {runtime_path.name}; source sha256 {stats['sha256']}"
    )
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1:]))
    except TranslationError as error:
        print(f"error: {error}", file=sys.stderr)
        sys.exit(2)
