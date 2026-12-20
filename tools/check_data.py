#!/usr/bin/env python3
"""Проверка свежести данных путеводителя (Data_*.lua).
Дата обновления у каждой специализации записана строкой updated = "ДД.ММ.ГГГГ".
Если самая старая запись старше порога (по умолчанию 45 дней), скрипт завершается с ошибкой,
и GitHub присылает письмо о проваленном запуске."""
import re, sys
from datetime import datetime, timedelta
from pathlib import Path

root = Path(__file__).resolve().parent.parent
limit = int(sys.argv[1]) if len(sys.argv) > 1 else 45
now = datetime.now()
stale, newest = [], None
for p in sorted(root.glob("Data_*.lua")):
    for d in re.findall(r'updated\s*=\s*"(\d{2})\.(\d{2})\.(\d{4})"', p.read_text(encoding="utf-8")):
        dt = datetime(int(d[2]), int(d[1]), int(d[0]))
        newest = max(newest, dt) if newest else dt
        if now - dt > timedelta(days=limit):
            stale.append((p.name, dt.strftime("%d.%m.%Y")))
print("Самая свежая запись:", newest.strftime("%d.%m.%Y") if newest else "нет")
if stale:
    seen = sorted(set(stale))
    print(f"Данные старше {limit} дней ({len(seen)}):")
    for n, d in seen[:40]: print(f"  {n}: {d}")
    sys.exit(1)
print("Данные свежие")
