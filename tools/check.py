#!/usr/bin/env python3
"""Проверки перед выпуском GelbergGuide.

Падает (код 1), если:
  - в GelbergGuide.toc указан файл, которого нет;
  - у файла .lua синтаксическая ошибка (нужен luac, в CI ставится lua5.1);
  - для версии из .toc нет раздела в CHANGELOG.md.
Только предупреждает: строки L("...") без английского перевода в Locale.lua
(для строгой проверки добавь --strict-locale).
"""
import re, shutil, subprocess, sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent
errors, warnings = [], []

toc = (root / "GelbergGuide.toc").read_text(encoding="utf-8")
files = [l.strip() for l in toc.splitlines() if l.strip() and not l.startswith("#")]
for f in files:
    if not (root / f).exists():
        errors.append(f"toc: файл не найден: {f}")

# вызов local-функции выше её объявления: Lua видит там пустую глобальную переменную
def early_locals(p, luac):
    text = p.read_text(encoding="utf-8")
    names = set(re.findall(r"(?m)^local function (\w+)", text))
    for m in re.findall(r"(?m)^local ([\w, ]+?)\s*(?:=|$)", text):
        names.update(x.strip() for x in m.split(","))
    out = subprocess.run([luac, "-l", "-p", str(p)], capture_output=True, text=True).stdout
    used = {}
    for line, n in re.findall(r"\[(\d+)\]\s+GETGLOBAL\s.*?; (\w+)", out):
        used.setdefault(n, line)
    return [(n, used[n]) for n in sorted(names & set(used))]

# синтаксис
luac = shutil.which("luac5.1") or shutil.which("luac")
if luac:
    for f in files:
        p = root / f
        if p.exists() and p.suffix == ".lua":
            r = subprocess.run([luac, "-p", str(p)], capture_output=True, text=True)
            for n, line in early_locals(p, luac):
                if not re.search(r"(?m)^local [^\n]*\b" + n + r"\b[^\n]*=[^\n]*\b" + n + r"\b", p.read_text(encoding="utf-8")):
                    errors.append(f"{f}:{line}: {n} используется выше своего объявления")
            if r.returncode != 0:
                errors.append(f"синтаксис {f}: {r.stderr.strip()}")
else:
    warnings.append("luac не найден: проверка синтаксиса пропущена")

# версия в changelog
m = re.search(r"^## Version:\s*(\S+)", toc, re.M)
ver = m.group(1) if m else None
if not ver:
    errors.append("в toc нет строки ## Version")
else:
    log = (root / "CHANGELOG.md").read_text(encoding="utf-8") if (root / "CHANGELOG.md").exists() else ""
    if not re.search(r"^## " + re.escape(ver) + r"\s*$", log, re.M):
        errors.append(f"в CHANGELOG.md нет раздела «## {ver}»")

# локализация
loc = (root / "Locale.lua").read_text(encoding="utf-8")
have = set(re.findall(r'E\["((?:[^"\\]|\\.)*)"\]\s*=', loc))
missing = {}
for f in files:
    p = root / f
    if f == "Locale.lua" or p.suffix != ".lua" or f.startswith("Data_"):
        continue
    text = p.read_text(encoding="utf-8")
    for s in re.findall(r'\bL\("((?:[^"\\]|\\.)*)"\)', text):
        if re.search(r"[А-Яа-я]", s) and s not in have:
            missing.setdefault(f, set()).add(s)
total = sum(len(v) for v in missing.values())
if total:
    msg = f"нет английского перевода у {total} строк:\n" + "\n".join(
        f"  {f}: {s}" for f, v in sorted(missing.items()) for s in sorted(v)[:200])
    (errors if "--strict-locale" in sys.argv else warnings).append(msg)

for w in warnings: print("ПРЕДУПРЕЖДЕНИЕ:", w)
for e in errors: print("ОШИБКА:", e)
if errors:
    sys.exit(1)
print(f"Проверки пройдены: версия {ver}, файлов в toc: {len(files)}")
