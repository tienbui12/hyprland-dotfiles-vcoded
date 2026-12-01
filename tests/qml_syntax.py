#!/usr/bin/env python3
"""Lightweight static checks for QML files (no qmllint in the offline sandbox).

Checks, per .qml file under shell/:
- balanced (), {}, [] outside strings/comments
- `pragma Singleton` files are declared in shell/qmldir
- relative `import "..."` paths resolve to existing files/dirs
- root element is present (a non-import top-level type)
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHELL = os.path.join(ROOT, "shell")


def strip(src):
    out = []
    i = 0
    n = len(src)
    while i < n:
        ch = src[i]
        if src[i:i + 2] == "//":
            j = src.find("\n", i)
            i = n if j == -1 else j
        elif src[i:i + 2] == "/*":
            j = src.find("*/", i + 2)
            i = n if j == -1 else j + 2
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


def check_file(path, errors):
    src = open(path, encoding="utf-8").read()
    s = strip(src)
    pairs = {')': '(', ']': '[', '}': '{'}
    stack = []
    for idx, ch in enumerate(s):
        if ch in "([{":
            stack.append((ch, idx))
        elif ch in ")]}":
            if not stack or stack[-1][0] != pairs[ch]:
                errors.append(f"{path}: unbalanced '{ch}' at char {idx}")
                return
            stack.pop()
    if stack:
        errors.append(f"{path}: unclosed '{stack[-1][0]}' at char {stack[-1][1]}")

    # relative imports resolve
    for m in re.finditer(r'import\s+"([^"]+)"', src):
        rel = m.group(1)
        target = os.path.normpath(os.path.join(os.path.dirname(path), rel))
        if not os.path.exists(target):
            errors.append(f"{path}: unresolved import '{rel}'")

    # root element exists (some non-import, non-pragma token followed by '{')
    body = re.sub(r'^(pragma|import)\b[^\n]*\n', '', s, flags=re.M)
    if not re.search(r'\b[A-Z][A-Za-z0-9_]*\s*\{', body):
        errors.append(f"{path}: no root QML element found")


def check_qmldir(errors):
    qmldir = os.path.join(SHELL, "qmldir")
    if not os.path.exists(qmldir):
        errors.append("shell/qmldir missing")
        return
    declared = set()
    for line in open(qmldir):
        parts = line.split()
        if len(parts) >= 3 and parts[0] == "singleton":
            declared.add(parts[1])
    for dirpath, _, files in os.walk(SHELL):
        for f in files:
            if f.endswith(".qml"):
                src = open(os.path.join(dirpath, f)).read()
                if "pragma Singleton" in src:
                    name = f[:-4]
                    if name not in declared:
                        errors.append(f"{f}: 'pragma Singleton' but not declared in qmldir")


def main():
    errors = []
    qml_files = []
    for dirpath, _, files in os.walk(SHELL):
        for f in files:
            if f.endswith(".qml"):
                qml_files.append(os.path.join(dirpath, f))
    for f in sorted(qml_files):
        check_file(f, errors)
    check_qmldir(errors)
    if errors:
        print("QML CHECK FAILURES:")
        for e in errors:
            print("  " + e)
        return 1
    print(f"qml static checks OK ({len(qml_files)} files)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
