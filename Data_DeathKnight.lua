-- GelbergGuide: DeathKnight
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Death Knight Blood
ns.BASE[250] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Сила > Скорость > Критический удар > Искусность > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-танки берут «Сан'лейн».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "{s:49998|Death Strike} — чтобы не умереть или когда силы рун больше 75. Держи не меньше 5 зарядов {s:195181|Bone Shield}.",
            "{s:55233|Vampiric Blood} — главная защита, {s:49028|Dancing Rune Weapon} — на откате (урон и защита), {s:48707|Anti-Magic Shell} — от опасной магии, {s:48792|Icebound Fortitude} — не накладывай на другие защиты.",
            "Руна на оружие: «Руна кровопускания».",
        } },
        { title = "Начало боя", lines = {
            "{s:195292|Death's Caress} заранее, {s:43265|Death and Decay}, {s:49028|Dancing Rune Weapon} и {s:46585|Raise Dead} с зельем, {s:50842|Blood Boil}, {s:433901|Vampiric Strike} дважды, {s:49998|Death Strike}.",
        } },
        { title = "Порядок вне «Танцующего оружия»", lines = {
            "1. {s:49998|Death Strike} по необходимости, {s:195182|Marrowrend} — держать {s:195181|Bone Shield}.",
            "2. {s:1263824|Consumption} на 1-й ступени, {s:43265|Death and Decay}.",
            "3. {s:50842|Blood Boil} с проком «Точки кипения», {s:433901|Vampiric Strike}.",
            "4. {s:50842|Blood Boil}, чтобы не переполнять заряды, затем {s:206930|Heart Strike}.",
        } },
        { title = "Внутри «Танцующего оружия»", lines = {
            "{s:50842|Blood Boil} один раз, {s:43265|Death and Decay} с проком «Багрового бича», {s:433901|Vampiric Strike}, затем {s:50842|Blood Boil}. После окна — {s:1263824|Consumption} на 3-й ступени.",
        } },
    },
    enchants = {
        { label = "Голова", item = 243981 },  -- Empowered Blessing of Speed
        { label = "Плечи", item = 243963 },  -- Akil'zon's Swiftness
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 244641 },  -- Forest Hunter's Armor Kit
        { label = "Ступни", item = 244009 },  -- Farstrider's Hunt
        { label = "Кольца", item = 243957 },  -- Eyes of the Eagle
    },
    gems = {
        { label = "Главный камень", item = 240983 },
        { label = "Скорость + крит", item = 240890 },
        { label = "Скорость + универсальность", item = 240894 },
    },
    consumables = {
        { label = "Еда", item = 255846 },
        { label = "Еда (замена)", item = 255845 },
        { label = "Настой", item = 241324 },
        { label = "Настой (замена)", item = 241326 },
        { label = "Боевое зелье", item = 241308 },
        { label = "Боевое зелье (замена)", item = 241288 },
        { label = "Зелье здоровья", item = 271884 },
        { label = "Масло для оружия", item = 243734 },
        { label = "Руна усиления", item = 259085 },
    },
    crafts = {
        { label = "Запястья (кузнечное дело)", item = 237834 },
        { label = "Кисти рук (кузнечное дело)", item = 237836 },
        { label = "Ступни (кузнечное дело)", item = 237828 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 27, haste = 29, mastery = 51, vers = 6 },
    statWeights = { crit = 0.85, haste = 1, mastery = 0.7, vers = 0.4 },
    trinkets = { all = { S = { 270173, 270175 }, A = { 270165, 273796, 250238, 250259, 193762, 273797, 270164, 274493, 158367 }, B = { 250245, 270168, 270163, 251783, 250228 }, C = { 273795, 250229 } } },
    bis = { all = {
        HEAD = 271474,
        NECK = 268265,
        SHOULDER = 271472,
        BACK = 268253,
        CHEST = 271477,
        WRIST = 237834,
        HANDS = 237836,
        WAIST = 268259,
        LEGS = 271473,
        FEET = 237828,
        FINGER1 = 281029,
        FINGER2 = 268266,
        TRINKET1 = 270175,
        TRINKET2 = 281215,
        MAINHAND = 268213,
    } },
}

-- Death Knight Frost
ns.BASE[251] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Сила > Искусность > Критический удар > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Все топ-игроки в M+ берут «Вестника смерти».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Руны трать на {s:49020|Obliterate} и {s:207230|Frostscythe} (их усиливает «Машина смерти»), силу рун — на {s:49143|Frost Strike} и {s:194913|Glacial Advance}.",
            "{s:49184|Howling Blast} — только с проком «Изморози». {s:51271|Pillar of Frost} — на откате, {s:279302|Frostwyrm's Fury} — сразу после него. Не забывай {s:439843|Reaper's Mark}.",
            "Руна на оружие: «Руна павшего рыцаря».",
        } },
        { title = "Начало боя", lines = {
            "{s:47568|Empower Rune Weapon}, {s:49020|Obliterate}, {s:51271|Pillar of Frost} + {s:279302|Frostwyrm's Fury} + {s:1249658|Breath of Sindragosa} + {s:46585|Raise Dead} с зельем и аксессуаром, {s:49020|Obliterate}, {s:47568|Empower Rune Weapon}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:51271|Pillar of Frost}, {s:279302|Frostwyrm's Fury}, {s:47568|Empower Rune Weapon} при 2 зарядах, {s:1249658|Breath of Sindragosa}.",
            "2. {s:49020|Obliterate} с 2 зарядами «Машины смерти».",
            "3. {s:49143|Frost Strike}, если рун 1 или меньше.",
            "4. {s:49020|Obliterate} с «Машиной смерти», {s:49184|Howling Blast} с «Изморозью».",
            "5. {s:49143|Frost Strike} при 75+ силы рун или под {s:51271|Pillar of Frost}.",
            "6. {s:49020|Obliterate}, {s:49143|Frost Strike}, {s:46585|Raise Dead}.",
        } },
        { title = "Несколько целей", lines = {
            "От 3 целей вместо {s:49020|Obliterate} — {s:207230|Frostscythe}, вместо {s:49143|Frost Strike} — {s:194913|Glacial Advance}. Держи {s:196770|Remorseless Winter}.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 244641 },  -- Forest Hunter's Armor Kit
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 243957 },  -- Eyes of the Eagle
    },
    gems = {
        { label = "Главный камень", item = 240983 },
        { label = "Скорость + крит", item = 240890 },
        { label = "Скорость + искусность", item = 240892 },
    },
    consumables = {
        { label = "Еда", item = 255846 },
        { label = "Еда (замена)", item = 255845 },
        { label = "Настой", item = 241322 },
        { label = "Настой (замена)", item = 241326 },
        { label = "Боевое зелье", item = 241308 },
        { label = "Боевое зелье (замена)", item = 241288 },
        { label = "Зелье здоровья", item = 271884 },
        { label = "Масло для оружия", item = 243734 },
        { label = "Руна усиления", item = 259085 },
    },
    crafts = {
        { label = "Запястья (кузнечное дело)", item = 237834 },
        { label = "Ступни (кузнечное дело)", item = 237828 },
        { label = "Кольцо (ювелирное дело)", item = 251513 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 30, haste = 21, mastery = 69, vers = 2 },
    statWeights = { crit = 0.85, haste = 0.7, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 270173, 281215, 270175 }, A = { 270165, 270164 }, B = { 273797, 250259, 250238, 273796 }, C = { 270168, 250228, 193762 } } },
    bis = { all = {
        HEAD = 271474,
        NECK = 268265,
        SHOULDER = 271472,
        BACK = 268253,
        CHEST = 271477,
        WRIST = 237834,
        HANDS = 271475,
        WAIST = 268259,
        LEGS = 271473,
        FEET = 237828,
        FINGER1 = 281029,
        FINGER2 = 251513,
        TRINKET1 = 270175,
        TRINKET2 = 281215,
        MAINHAND = 268209,
        OFFHAND = 268202,
    } },
}

-- Death Knight Unholy
ns.BASE[252] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Сила > Искусность > Критический удар > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-игроки в M+ берут «Сан'лейн».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "{s:85948|Festering Strike} вешает заряды вурдалаков, {s:55090|Scourge Strike} их тратит. Силу рун трать на {s:47541|Death Coil} и {s:207317|Epidemic}.",
            "Держи «Вирулентную чуму» ({s:1247378|Putrefy} или {s:77575|Outbreak}). {s:42650|Army of the Dead} — самый большой кулдаун, жми вместе с {s:1233448|Dark Transformation}.",
            "Руна на оружие: «Руна Апокалипсиса».",
        } },
        { title = "Начало боя", lines = {
            "{s:77575|Outbreak}, {s:85948|Festering Strike}, {s:455397|Festering Scythe}, {s:42650|Army of the Dead} с аксессуаром и зельем, {s:1233448|Dark Transformation} + {s:1247378|Putrefy}, {s:1242174|Necrotic Coil} дважды, {s:1247378|Putrefy}, {s:343294|Soul Reaper}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:42650|Army of the Dead} и {s:1233448|Dark Transformation} на откате.",
            "2. {s:1247378|Putrefy} при 2 зарядах, {s:455397|Festering Scythe}, если дебафф спадает.",
            "3. {s:433895|Vampiric Strike} ради зарядов «Сущности Кровавой королевы».",
            "4. {s:1242174|Necrotic Coil}, {s:47541|Death Coil} с «Внезапной гибелью».",
            "5. {s:85948|Festering Strike} без зарядов вурдалаков, {s:55090|Scourge Strike} с ними, затем {s:47541|Death Coil}.",
        } },
        { title = "Несколько целей", lines = {
            "{s:43265|Death and Decay} от 2 целей, {s:383269|Graveyard} от 4, {s:207317|Epidemic} от 3 вместо {s:47541|Death Coil}.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 244641 },  -- Forest Hunter's Armor Kit
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 243957 },  -- Eyes of the Eagle
    },
    gems = {
        { label = "Главный камень", item = 240983 },
        { label = "Крит + искусность", item = 240908 },
        { label = "Искусность + крит", item = 240898 },
    },
    consumables = {
        { label = "Еда", item = 255846 },
        { label = "Еда (замена)", item = 255845 },
        { label = "Настой", item = 241322 },
        { label = "Настой (замена)", item = 241326 },
        { label = "Боевое зелье", item = 241308 },
        { label = "Боевое зелье (замена)", item = 241288 },
        { label = "Зелье здоровья", item = 271884 },
        { label = "Масло для оружия", item = 243734 },
        { label = "Руна усиления", item = 259085 },
    },
    crafts = {
        { label = "Запястья (кузнечное дело)", item = 237834 },
        { label = "Ступни (кузнечное дело)", item = 237828 },
        { label = "Кольцо (ювелирное дело)", item = 251513 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 31, haste = 19, mastery = 61, vers = 2 },
    statWeights = { crit = 0.85, haste = 0.7, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 270175, 270173, 281215 }, A = { 270165, 270164, 250228, 273797, 245829 }, B = { 251783, 245855, 193757, 250229, 251792, 274497 }, C = { 245750, 251782, 250238, 270163, 250462, 274493, 270168, 274496, 273796, 193762, 250259, 250245, 158367, 280123 } } },
    bis = { all = {
        HEAD = 271474,
        NECK = 268265,
        SHOULDER = 271472,
        BACK = 268253,
        CHEST = 271477,
        WRIST = 237834,
        HANDS = 271475,
        WAIST = 268259,
        LEGS = 271473,
        FEET = 237828,
        FINGER1 = 281029,
        FINGER2 = 251513,
        TRINKET1 = 270175,
        TRINKET2 = 281215,
        MAINHAND = 268213,
    } },
}

-- English
E["Сила > Скорость > Критический удар > Искусность > Универсальность"] = "Strength > Haste > Critical Strike > Mastery > Versatility"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["Почти все топ-танки берут «Сан'лейн»."] = "Almost every top tank takes San'layn."
E["Главное правило"] = "The main rule"
E["{s:49998|Death Strike} — чтобы не умереть или когда силы рун больше 75. Держи не меньше 5 зарядов {s:195181|Bone Shield}."] = "{s:49998|Death Strike} to avoid dying or above 75 Runic Power. Keep at least 5 {s:195181|Bone Shield} charges."
E["{s:55233|Vampiric Blood} — главная защита, {s:49028|Dancing Rune Weapon} — на откате (урон и защита), {s:48707|Anti-Magic Shell} — от опасной магии, {s:48792|Icebound Fortitude} — не накладывай на другие защиты."] = "{s:55233|Vampiric Blood} is your main defensive, {s:49028|Dancing Rune Weapon} on cooldown (damage and defence), {s:48707|Anti-Magic Shell} against dangerous magic, {s:48792|Icebound Fortitude} - do not overlap it with others."
E["Руна на оружие: «Руна кровопускания»."] = "Weapon rune: Rune of Sanguination."
E["Начало боя"] = "Opener"
E["{s:195292|Death's Caress} заранее, {s:43265|Death and Decay}, {s:49028|Dancing Rune Weapon} и {s:46585|Raise Dead} с зельем, {s:50842|Blood Boil}, {s:433901|Vampiric Strike} дважды, {s:49998|Death Strike}."] = "{s:195292|Death's Caress} in advance, {s:43265|Death and Decay}, {s:49028|Dancing Rune Weapon} and {s:46585|Raise Dead} with potion, {s:50842|Blood Boil}, {s:433901|Vampiric Strike} twice, {s:49998|Death Strike}."
E["Порядок вне «Танцующего оружия»"] = "Priority outside Dancing Rune Weapon"
E["1. {s:49998|Death Strike} по необходимости, {s:195182|Marrowrend} — держать {s:195181|Bone Shield}."] = "1. {s:49998|Death Strike} when needed, {s:195182|Marrowrend} to keep {s:195181|Bone Shield}."
E["2. {s:1263824|Consumption} на 1-й ступени, {s:43265|Death and Decay}."] = "2. {s:1263824|Consumption} at rank 1, {s:43265|Death and Decay}."
E["3. {s:50842|Blood Boil} с проком «Точки кипения», {s:433901|Vampiric Strike}."] = "3. {s:50842|Blood Boil} with a Boiling Point proc, {s:433901|Vampiric Strike}."
E["4. {s:50842|Blood Boil}, чтобы не переполнять заряды, затем {s:206930|Heart Strike}."] = "4. {s:50842|Blood Boil} so charges do not cap, then {s:206930|Heart Strike}."
E["Внутри «Танцующего оружия»"] = "Inside Dancing Rune Weapon"
E["{s:50842|Blood Boil} один раз, {s:43265|Death and Decay} с проком «Багрового бича», {s:433901|Vampiric Strike}, затем {s:50842|Blood Boil}. После окна — {s:1263824|Consumption} на 3-й ступени."] = "{s:50842|Blood Boil} once, {s:43265|Death and Decay} with a Crimson Scourge proc, {s:433901|Vampiric Strike}, then {s:50842|Blood Boil}. After the window use {s:1263824|Consumption} at rank 3."
E["Голова"] = "Head"
E["Плечи"] = "Shoulders"
E["Грудь"] = "Chest"
E["Ноги"] = "Legs"
E["Ступни"] = "Feet"
E["Кольца"] = "Rings"
E["Главный камень"] = "Main gem"
E["Скорость + крит"] = "Haste + crit"
E["Скорость + универсальность"] = "Haste + versatility"
E["Еда"] = "Food"
E["Еда (замена)"] = "Food (alternative)"
E["Настой"] = "Flask"
E["Настой (замена)"] = "Flask (alternative)"
E["Боевое зелье"] = "Combat potion"
E["Боевое зелье (замена)"] = "Combat potion (alternative)"
E["Зелье здоровья"] = "Health potion"
E["Масло для оружия"] = "Weapon oil"
E["Руна усиления"] = "Augment rune"
E["Запястья (кузнечное дело)"] = "Wrists (blacksmithing)"
E["Кисти рук (кузнечное дело)"] = "Hands (blacksmithing)"
E["Ступни (кузнечное дело)"] = "Feet (blacksmithing)"
E["murlok.io: топ-50 M+, сезон 2"] = "murlok.io: top 50 M+, season 2"
E["Сила > Искусность > Критический удар > Скорость > Универсальность"] = "Strength > Mastery > Critical Strike > Haste > Versatility"
E["Все топ-игроки в M+ берут «Вестника смерти»."] = "Every top M+ player takes Deathbringer."
E["Руны трать на {s:49020|Obliterate} и {s:207230|Frostscythe} (их усиливает «Машина смерти»), силу рун — на {s:49143|Frost Strike} и {s:194913|Glacial Advance}."] = "Spend runes on {s:49020|Obliterate} and {s:207230|Frostscythe} (boosted by Killing Machine), Runic Power on {s:49143|Frost Strike} and {s:194913|Glacial Advance}."
E["{s:49184|Howling Blast} — только с проком «Изморози». {s:51271|Pillar of Frost} — на откате, {s:279302|Frostwyrm's Fury} — сразу после него. Не забывай {s:439843|Reaper's Mark}."] = "{s:49184|Howling Blast} only with a Rime proc. {s:51271|Pillar of Frost} on cooldown, {s:279302|Frostwyrm's Fury} right after it. Do not forget {s:439843|Reaper's Mark}."
E["Руна на оружие: «Руна павшего рыцаря»."] = "Weapon rune: Rune of the Fallen Crusader."
E["{s:47568|Empower Rune Weapon}, {s:49020|Obliterate}, {s:51271|Pillar of Frost} + {s:279302|Frostwyrm's Fury} + {s:1249658|Breath of Sindragosa} + {s:46585|Raise Dead} с зельем и аксессуаром, {s:49020|Obliterate}, {s:47568|Empower Rune Weapon}."] = "{s:47568|Empower Rune Weapon}, {s:49020|Obliterate}, {s:51271|Pillar of Frost} + {s:279302|Frostwyrm's Fury} + {s:1249658|Breath of Sindragosa} + {s:46585|Raise Dead} with potion and trinket, {s:49020|Obliterate}, {s:47568|Empower Rune Weapon}."
E["Одна цель: что важнее"] = "Single target priority"
E["1. {s:51271|Pillar of Frost}, {s:279302|Frostwyrm's Fury}, {s:47568|Empower Rune Weapon} при 2 зарядах, {s:1249658|Breath of Sindragosa}."] = "1. {s:51271|Pillar of Frost}, {s:279302|Frostwyrm's Fury}, {s:47568|Empower Rune Weapon} at 2 charges, {s:1249658|Breath of Sindragosa}."
E["2. {s:49020|Obliterate} с 2 зарядами «Машины смерти»."] = "2. {s:49020|Obliterate} with 2 Killing Machine stacks."
E["3. {s:49143|Frost Strike}, если рун 1 или меньше."] = "3. {s:49143|Frost Strike} if you have 1 rune or less."
E["4. {s:49020|Obliterate} с «Машиной смерти», {s:49184|Howling Blast} с «Изморозью»."] = "4. {s:49020|Obliterate} with Killing Machine, {s:49184|Howling Blast} with Rime."
E["5. {s:49143|Frost Strike} при 75+ силы рун или под {s:51271|Pillar of Frost}."] = "5. {s:49143|Frost Strike} at 75+ Runic Power or during {s:51271|Pillar of Frost}."
E["Несколько целей"] = "Multiple targets"
E["От 3 целей вместо {s:49020|Obliterate} — {s:207230|Frostscythe}, вместо {s:49143|Frost Strike} — {s:194913|Glacial Advance}. Держи {s:196770|Remorseless Winter}."] = "On 3+ targets use {s:207230|Frostscythe} instead of {s:49020|Obliterate} and {s:194913|Glacial Advance} instead of {s:49143|Frost Strike}. Keep {s:196770|Remorseless Winter} up."
E["Скорость + искусность"] = "Haste + mastery"
E["Кольцо (ювелирное дело)"] = "Ring (jewelcrafting)"
E["Почти все топ-игроки в M+ берут «Сан'лейн»."] = "Almost every top M+ player takes San'layn."
E["{s:85948|Festering Strike} вешает заряды вурдалаков, {s:55090|Scourge Strike} их тратит. Силу рун трать на {s:47541|Death Coil} и {s:207317|Epidemic}."] = "{s:85948|Festering Strike} adds Lesser Ghoul stacks, {s:55090|Scourge Strike} consumes them. Spend Runic Power on {s:47541|Death Coil} and {s:207317|Epidemic}."
E["Держи «Вирулентную чуму» ({s:1247378|Putrefy} или {s:77575|Outbreak}). {s:42650|Army of the Dead} — самый большой кулдаун, жми вместе с {s:1233448|Dark Transformation}."] = "Keep Virulent Plague up ({s:1247378|Putrefy} or {s:77575|Outbreak}). {s:42650|Army of the Dead} is your biggest cooldown, use it with {s:1233448|Dark Transformation}."
E["Руна на оружие: «Руна Апокалипсиса»."] = "Weapon rune: Rune of the Apocalypse."
E["{s:77575|Outbreak}, {s:85948|Festering Strike}, {s:455397|Festering Scythe}, {s:42650|Army of the Dead} с аксессуаром и зельем, {s:1233448|Dark Transformation} + {s:1247378|Putrefy}, {s:1242174|Necrotic Coil} дважды, {s:1247378|Putrefy}, {s:343294|Soul Reaper}."] = "{s:77575|Outbreak}, {s:85948|Festering Strike}, {s:455397|Festering Scythe}, {s:42650|Army of the Dead} with trinket and potion, {s:1233448|Dark Transformation} + {s:1247378|Putrefy}, {s:1242174|Necrotic Coil} twice, {s:1247378|Putrefy}, {s:343294|Soul Reaper}."
E["1. {s:42650|Army of the Dead} и {s:1233448|Dark Transformation} на откате."] = "1. {s:42650|Army of the Dead} and {s:1233448|Dark Transformation} on cooldown."
E["2. {s:1247378|Putrefy} при 2 зарядах, {s:455397|Festering Scythe}, если дебафф спадает."] = "2. {s:1247378|Putrefy} at 2 charges, {s:455397|Festering Scythe} if its debuff is fading."
E["3. {s:433895|Vampiric Strike} ради зарядов «Сущности Кровавой королевы»."] = "3. {s:433895|Vampiric Strike} for Essence of the Blood Queen stacks."
E["4. {s:1242174|Necrotic Coil}, {s:47541|Death Coil} с «Внезапной гибелью»."] = "4. {s:1242174|Necrotic Coil}, {s:47541|Death Coil} with Sudden Doom."
E["5. {s:85948|Festering Strike} без зарядов вурдалаков, {s:55090|Scourge Strike} с ними, затем {s:47541|Death Coil}."] = "5. {s:85948|Festering Strike} with no ghoul stacks, {s:55090|Scourge Strike} with them, then {s:47541|Death Coil}."
E["{s:43265|Death and Decay} от 2 целей, {s:383269|Graveyard} от 4, {s:207317|Epidemic} от 3 вместо {s:47541|Death Coil}."] = "{s:43265|Death and Decay} on 2+ targets, {s:383269|Graveyard} on 4+, {s:207317|Epidemic} on 3+ instead of {s:47541|Death Coil}."
E["Крит + искусность"] = "Crit + mastery"
E["Искусность + крит"] = "Mastery + crit"
