#!/usr/bin/env python3
"""Собирает Data_Builds.lua (таланты, BiS, аксессуары и порядок характеристик по режимам) из tools/builds/*.txt.
tal.txt: ключ, код импорта ({n} = n букв A), контрольная сумма.  uq.txt: ID предметов.  bis.txt: наборы (двухбуквенные коды ID)."""
import re, sys
from pathlib import Path
R = Path(__file__).resolve().parent.parent; D = R / "tools" / "builds"
SRC, DATE, PATCH = "Icy Veins", "23.12.2026", "12.1.7"
ID = {'arcane-mage':62,'fire-mage':63,'frost-mage':64,'holy-paladin':65,'protection-paladin':66,'retribution-paladin':70,'arms-warrior':71,'fury-warrior':72,'protection-warrior':73,'balance-druid':102,'feral-druid':103,'guardian-druid':104,'restoration-druid':105,'blood-death-knight':250,'frost-death-knight':251,'unholy-death-knight':252,'beast-mastery-hunter':253,'marksmanship-hunter':254,'survival-hunter':255,'discipline-priest':256,'holy-priest':257,'shadow-priest':258,'assassination-rogue':259,'outlaw-rogue':260,'subtlety-rogue':261,'elemental-shaman':262,'enhancement-shaman':263,'restoration-shaman':264,'affliction-warlock':265,'demonology-warlock':266,'destruction-warlock':267,'brewmaster-monk':268,'windwalker-monk':269,'mistweaver-monk':270,'havoc-demon-hunter':577,'vengeance-demon-hunter':581,'devastation-evoker':1467,'preservation-evoker':1468,'augmentation-evoker':1473,'devourer-demon-hunter':1480}
# номер сборки -> (режимы, вид, герой). r рейд, m M+, d вылазки
ST, CL, AOE, STD, DEF, HI, WK, EZ = "Одна цель", "Несколько целей", "Группы врагов", "Основная", "Защитная", "Высокие ключи", "Еженедельные ключи", "Простая"
def b(*a): return a
PLAN = {
'blood-death-knight':[b('r',ST,"Сан'лейн"),b('m',STD,"Сан'лейн"),b('d',STD,"Вестник смерти"),b('rm',DEF,"Сан'лейн"),b('rm',DEF,"Вестник смерти")],
'frost-death-knight':[b('r',ST),b('m',STD),b('d',STD)],
'unholy-death-knight':[b('r',ST),b('md',STD)],
'devourer-demon-hunter':[b('r',ST,"Опалённый Бездной"),b('rm',AOE,"Аннигилятор"),b('d',STD,"Опалённый Бездной")],
'havoc-demon-hunter':[b('r',ST,"Алдрачийский разоритель"),b('rm',AOE,"Опалённый Скверной"),b('m',HI,"Алдрачийский разоритель"),b('d',STD,"Опалённый Скверной")],
'vengeance-demon-hunter':[b('r',ST),b('md',AOE)],
'balance-druid':[b('r',ST,"Избранник Элуны"),b('rm',AOE,"Избранник Элуны"),b('d',STD,"Хранитель рощи"),b('r',CL,"Хранитель рощи")],
'feral-druid':[b('r',CL,"Дикий ловчий"),b('m',STD,"Друид Когтя"),b('r',ST,"Дикий ловчий"),b('d',STD,"Друид Когтя")],
'guardian-druid':[b('r',ST,"Друид Когтя"),b('rm',AOE,"Избранник Элуны"),b('d',STD,"Избранник Элуны")],
'restoration-druid':[b('r',STD,"Дикий ловчий"),b('m',STD,"Дикий ловчий"),b('d',STD,"Дикий ловчий")],
'augmentation-evoker':[b('r',STD,"Хранитель времени"),b('md',STD,"Хранитель времени")],
'devastation-evoker':[b('rd',STD,"Командир чешуи"),b('m',STD,"Командир чешуи")],
'preservation-evoker':[b('r',STD,"Формирователь пламени"),b('md',STD,"Формирователь пламени"),b('r',STD,"Хранитель времени"),b('md',STD,"Хранитель времени")],
'beast-mastery-hunter':[b('r',ST,"Вожак стаи"),b('r',CL,"Вожак стаи"),b('m',STD,"Вожак стаи"),b('d',STD,"Вожак стаи")],
'marksmanship-hunter':[b('r',ST,"Часовой"),b('r',CL,"Часовой"),b('m',STD,"Часовой"),b('d',STD,"Часовой")],
'survival-hunter':[b('r',ST,"Часовой"),b('r',CL,"Часовой"),b('m',STD,"Часовой"),b('d',STD,"Часовой")],
'arcane-mage':[b('r',STD,"Солнечная ярость"),b('m',STD,"Солнечная ярость"),b('d',STD,"Солнечная ярость")],
'fire-mage':[b('r',STD,"Солнечная ярость"),b('m',STD,"Солнечная ярость"),b('d',STD,"Солнечная ярость")],
'frost-mage':[b('r',ST),b('r',CL),b('md',AOE)],
'brewmaster-monk':[b('r',DEF,"Мастер гармонии"),b('m',STD,"Шадо-Пан"),b('d',STD,"Мастер гармонии")],
'mistweaver-monk':[b('r',STD,"Проводник Небожителей"),b('m',STD,"Проводник Небожителей"),b('d',STD,"Проводник Небожителей")],
'windwalker-monk':[b('r',STD,"Шадо-Пан"),b('m',STD,"Проводник Небожителей"),b('d',STD,"Проводник Небожителей")],
'holy-paladin':[b('r',STD,"Вестник солнца"),b('md',STD,"Вестник солнца"),b('md',STD,"Кузнец Света")],
'protection-paladin':[b('r',ST,"Кузнец Света"),b('m',WK,"Кузнец Света"),b('m',HI,"Кузнец Света"),b('d',STD,"Храмовник")],
'retribution-paladin':[b('r',ST,"Вестник солнца"),b('rm',AOE,"Вестник солнца"),b('d',STD,"Храмовник")],
'discipline-priest':[b('r',STD,"Ткач Бездны"),b('md',STD,"Оракул")],
'holy-priest':[b('r',EZ,"Оракул"),b('r',STD,"Архонт"),b('md',STD,"Оракул")],
'shadow-priest':[b('r',STD,"Архонт"),b('rm',AOE,"Ткач Бездны"),b('d',STD,"Ткач Бездны")],
'assassination-rogue':[b('r',ST,"Связанный судьбой"),b('r',CL,"Связанный судьбой"),b('md',STD,"Связанный судьбой")],
'outlaw-rogue':[b('r',ST,"Обманщик"),b('rm',AOE,"Обманщик"),b('d',STD,"Обманщик")],
'subtlety-rogue':[b('r',ST,"Ловец смерти"),b('m',WK,"Обманщик"),b('m',HI,"Ловец смерти"),b('d',STD,"Обманщик")],
'elemental-shaman':[b('r',ST,"Провидец"),b('m',STD,"Провидец"),b('d',STD,"Провидец")],
'enhancement-shaman':[b('r',ST,"Вестник бури"),b('rm',AOE,"Вестник бури"),b('d',STD,"Тотемный")],
'restoration-shaman':[b('m',STD,"Тотемный"),b('r',STD,"Тотемный"),b('d',STD,"Провидец")],
'affliction-warlock':[b('r',ST,"Жнец душ"),b('rm',AOE,"Жнец душ"),b('d',STD,"Жнец душ")],
'demonology-warlock':[b('r',ST,"Жнец душ"),b('rm',AOE,"Демонопоклонник"),b('d',STD,"Жнец душ")],
'destruction-warlock':[b('r',ST,"Адский призыватель"),b('rm',AOE,"Демонопоклонник"),b('d',STD,"Адский призыватель")],
'arms-warrior':[b('r',ST,"Убийца"),b('r',CL,"Убийца"),b('md',STD,"Убийца")],
'fury-warrior':[b('r',ST,"Убийца"),b('r',CL,"Убийца"),b('md',STD,"Горный тан")],
'protection-warrior':[b('r',ST,"Колосс"),b('rm',AOE,"Горный тан"),b('d',STD,"Горный тан")],
}
HERO = {"Ткач Бездны": 18, "Архонт": 19, "Оракул": 20, "Друид Когтя": 21, "Дикий ловчий": 22, "Хранитель рощи": 23, "Избранник Элуны": 24, "Сан'лейн": 31, "Всадник Апокалипсиса": 32, "Вестник смерти": 33, "Опалённый Скверной": 34, "Алдрачийский разоритель": 35, "Командир чешуи": 36, "Формирователь пламени": 37, "Хранитель времени": 38, "Солнечная ярость": 39, "Заклинатель": 40, "Морозный огонь": 41, "Часовой": 42, "Вожак стаи": 43, "Тёмный следопыт": 44, "Храмовник": 48, "Кузнец Света": 49, "Вестник солнца": 50, "Обманщик": 51, "Связанный судьбой": 52, "Ловец смерти": 53, "Тотемный": 54, "Вестник бури": 55, "Провидец": 56, "Жнец душ": 57, "Адский призыватель": 58, "Демонопоклонник": 59, "Убийца": 60, "Горный тан": 61, "Колосс": 62, "Проводник Небожителей": 64, "Шадо-Пан": 65, "Мастер гармонии": 66, "Аннигилятор": 124, "Опалённый Бездной": 126}
SLOTS = "HEAD NECK SHOULDER BACK CHEST WRIST HANDS WAIST LEGS FEET FINGER1 FINGER2 TRINKET1 TRINKET2 MAINHAND OFFHAND".split()
CRAFT = "237828 237834 237837 237840 237850 239648 239649 239656 240949 244569 244572 244573 244576 244577 244581 244584 245769 251513".split()
CAT = "271454 271455 271456 271457 271459 271463 271464 271465 271466 271468 271472 271473 271474 271475 271477 271481 271482 271483 271484 271486 271490 271491 271492 271493 271495 271499 271500 271501 271502 271504 271508 271509 271510 271511 271513 271517 271518 271519 271520 271522 271526 271527 271528 271529 271531 271535 271536 271537 271538 271540 271544 271545 271547 271549 271554 271555 271556 271558 271562 271563 271564 271565 271567 281236 281238".split()
def H(s):
    h = 0
    for c in s: h = (h * 31 + ord(c)) % 65521
    return format(h, 'x')
# stats.txt: спек|режим=порядок ...|номер героя:...|dmg:...   c крит, h скорость, m искусность, v универсальность; h:22 — до 22%, h:r700 — до 700 рейтинга
stats = {}
def order(o):
    ks = re.findall(r'[chmv]', re.sub(r':r?\d+', '', o))
    if set(ks) != set('chmv') or not re.fullmatch(r'[chmv](:r?\d+)?([>=][chmv](:r?\d+)?)*', o): sys.exit("характеристики: " + o)
    return o
for l in (D / "stats.txt").read_text().splitlines():
    n, *parts = l.split('|'); d = stats[n] = {}
    for p in parts:
        k, body = p.split(':', 1) if re.match(r'(\d+|dmg):', p) else ('main', p)
        d[k] = {c: order(o) for c, o in (x.split('=', 1) for x in body.split())}
if set(stats) != set(ID): sys.exit("характеристики есть не у всех спеков")
def tbl(t): return '{ ' + ', '.join(f'{c} = "{o}"' for c, o in t.items()) + ' }'
STR = 'paladin warrior death-knight'.split(); AGI = 'hunter rogue feral guardian enhancement brewmaster windwalker havoc vengeance'.split()
def main_stat(n):
    if n in ('holy-paladin', 'devourer-demon-hunter'): return 'int'
    if any(x in n for x in STR): return 'str'
    if any(x in n for x in AGI): return 'agi'
    return 'int'
def stat_lua(n, d):
    o = [f'main = "{main_stat(n)}"', 'stats = ' + tbl(d['main'])]
    if 'dmg' in d: o.append('damage = ' + tbl(d['dmg']))
    h = [f'[{k}] = {tbl(v)}' for k, v in d.items() if k.isdigit()]
    if h: o.append('hero = { ' + ', '.join(h) + ' }')
    return '{ ' + ', '.join(o) + ' }'
tal = {}
for l in (D / "tal.txt").read_text().splitlines():
    k, c, h = l.split(); c = re.sub(r'\{(\d+)\}', lambda m: 'A' * int(m[1]), c)
    if H(c) != h: sys.exit("контрольная сумма: " + k)
    tal.setdefault(k.rsplit('.', 1)[0], []).append(c)
uq = (D / "uq.txt").read_text().split(); B = 'abcdefghijklmnopqrstuvwxyz'
dec = {B[i // 26] + B[i % 26]: v for i, v in enumerate(uq)}; dec['0'] = None
CTX = {'r': 'raid', 'm': 'mplus', 'd': 'delves'}
out = [f'-- GelbergGuide: таланты, BiS и аксессуары по режимам. Файл собирает tools/gen_builds.py, руками не править.',
 f'-- Источник: {SRC}, патч {PATCH}, собрано {DATE}.', 'local ADDON_NAME, ns = ...', '',
 f'ns.BUILDS = {{ source = "{SRC}", updated = "{DATE}", patch = "{PATCH}" }}', '',
 '-- предметы, которых нет в добыче боссов: крафт и катализатор',
 'ns.ITEM_KIND = {}',
 'for _, id in ipairs({ ' + ', '.join(CRAFT) + ' }) do ns.ITEM_KIND[id] = "craft" end',
 'for _, id in ipairs({ ' + ', '.join(CAT) + ' }) do ns.ITEM_KIND[id] = "catalyst" end', '',
 'local function Set(spec, talents, trinkets, bis, order)', '    local d = ns.BASE[spec]', '    if not d then return end',
 '    d.talents, d.trinkets, d.bis, d.order = talents, trinkets, bis, order', 'end', '']
for l in (D / "bis.txt").read_text().splitlines():
    n, a, m, r, t = l.rsplit(' #', 1)[0].split('|')
    a = [dec[x] for x in a.split()]
    def patch(d):
        o = list(a)
        for p in d.split():
            i, v = p.split(':'); o[int(i)] = dec[v]
        return o
    sets = {'all': a, 'mplus': patch(m), 'raid': patch(r)}
    out.append(f'-- {n}'); out.append(f'Set({ID[n]}, {{')
    codes, plan, seen = tal[n], PLAN[n], set()
    assert len(codes) == len(plan), n
    for c, p in zip(codes, plan):
        for x in p[0]:
            if (x, c) in seen: continue
            seen.add((x, c)); hero = f', hero = {HERO[p[2]]}' if len(p) > 2 else ''
            out.append(f'    {{ context = "{CTX[x]}", kind = "{p[1]}"{hero}, string = "{c}" }},')
    out.append('}, {')
    tt = {}
    for part in t.split('/'):
        c, body = part.split('=', 1); o = tt.setdefault(c, {})
        for seg in body.split(';'):
            T, ids = seg.split(':'); T = T if T in ('S', 'A', 'B', 'C', 'DEF') else 'D'
            o.setdefault(T, []).extend(dec[x] for x in ids.split())
    if 'all' not in tt: tt['all'] = tt['mplus']
    for c, o in sorted(tt.items()):
        out.append(f'    {c} = {{ ' + ', '.join(f'{T} = {{ {", ".join(v)} }}' for T, v in o.items()) + ' },')
    out.append('}, {')
    for c in ('all', 'mplus', 'raid'):
        out.append(f'    {c} = {{ ' + ', '.join(f'{s} = {v}' for s, v in zip(SLOTS, sets[c]) if v) + ' },')
    out.append('}, ' + stat_lua(n, stats[n]) + ')'); out.append('')
(R / "Data_Builds.lua").write_text('\n'.join(out), encoding='utf-8')
print("ok", len(out))
