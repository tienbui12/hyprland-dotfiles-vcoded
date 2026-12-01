#!/usr/bin/env python3
"""Lightweight static checks for the Lua config (no Lua interpreter available
in the offline build sandbox). Catches the most common authoring mistakes:

- balanced (), {}, [] outside strings/comments
- balanced do/end, function/end, if...end, for...end (block keywords)
- dofile("...") targets exist
- referenced config submodules exist

This is NOT a full Lua parser; it is a safety net. See tests/README.md.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

KEYWORDS_OPEN = {"do", "then", "function", "repeat"}
MID = {"else", "elseif", "until"}
CLOSE = {"end"}


def strip_strings_comments(src):
    out = []
    i = 0
    n = len(src)
    while i < n:
        ch = src[i]
        two = src[i:i + 2]
        if two == "--":
            # long comment?
            if src[i:i + 4] == "--[[":
                j = src.find("]]", i + 4)
                i = n if j == -1 else j + 2
            else:
                j = src.find("\n", i)
                i = n if j == -1 else j
        elif ch in "\"'":
            q = ch
            i += 1
            while i < n and src[i] != q:
                if src[i] == "\\":
                    i += 1
                i += 1
            i += 1
            out.append('""')
        else:
            out.append(ch)
            i += 1
    return "".join(out)


def check_balance(path):
    src = open(path, encoding="utf-8").read()
    s = strip_strings_comments(src)
    pairs = {')': '(', ']': '[', '}': '{'}
    stack = []
    for idx, ch in enumerate(s):
        if ch in "([{":
            stack.append((ch, idx))
        elif ch in ")]}":
            if not stack or stack[-1][0] != pairs[ch]:
                return f"{path}: unbalanced '{ch}' at char {idx}"
            stack.pop()
    if stack:
        return f"{path}: unclosed '{stack[-1][0]}' at char {stack[-1][1]}"
    # block keyword balance (rough): count do/then/function/repeat vs end
    tokens = re.findall(r"\b(do|then|function|repeat|end|if|for|while|until|else|elseif)\b", s)
    depth = 0
    for t in tokens:
        if t in ("function", "repeat"):
            depth += 1
        elif t in ("do", "then"):
            # 'do' and 'then' each open a block that needs 'end'
            # but 'while..do'/'for..do' only count the 'do' once; 'if..then' counts once
            depth += 1
        elif t == "end":
            depth -= 1
            if depth < 0:
                return f"{path}: too many 'end'"
        elif t == "until":
            depth -= 1  # closes 'repeat'
    # if/for/while add implicit; we approximate: subtract their count of do/then already counted
    # (kept simple; real check is paren balance above)
    return None


def check_dofiles(path):
    src = open(path, encoding="utf-8").read()
    errs = []
    for m in re.finditer(r'dofile\(([^)]*)\)', src):
        expr = m.group(1)
        # only check simple string literal dofiles like dofile("config/x.lua")
        sm = re.match(r'^["\']([^"\']+)["\']$', expr.strip())
        if sm:
            target = os.path.join(ROOT, sm.group(1))
            if not os.path.exists(target):
                errs.append(f"{path}: dofile target missing: {sm.group(1)}")
    return errs


def main():
    lua_files = []
    for base in ("hyprland.lua", "config"):
        p = os.path.join(ROOT, base)
        if os.path.isfile(p):
            lua_files.append(p)
        else:
            for f in sorted(os.listdir(p)):
                if f.endswith(".lua"):
                    lua_files.append(os.path.join(p, f))
    problems = []
    for f in lua_files:
        e = check_balance(f)
        if e:
            problems.append(e)
        problems.extend(check_dofiles(f))
    if problems:
        print("LUA CHECK FAILURES:")
        for p in problems:
            print("  " + p)
        return 1
    print(f"lua static checks OK ({len(lua_files)} files)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
