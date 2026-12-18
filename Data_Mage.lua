-- GelbergGuide: Mage
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Mage Arcane
ns.BASE[62] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Скорость > Критический удар > Искусность > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Все топ-игроки в M+ берут «Солнечную ярость».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "{s:365350|Arcane Surge} и {s:321507|Touch of the Magi} — вместе и на откате. Малое окно {s:321507|Touch of the Magi} не задерживай, иначе кулдауны разъедутся.",
            "Заряды «Тайного залпа» копи через {s:5143|Arcane Missiles} (нужно «Ясность мысли») и трать {s:44425|Arcane Barrage}.",
        } },
        { title = "Начало боя", lines = {
            "Зелье, {s:365350|Arcane Surge} заранее, аксессуар, {s:5143|Arcane Missiles}, {s:44425|Arcane Barrage}, {s:321507|Touch of the Magi}.",
        } },
        { title = "Одна цель: что важнее («Солнечная ярость»)", lines = {
            "1. {s:1295942|Prismatic Bolt}, если нет «Ясности мысли» или 6 зарядов «Накопленной силы».",
            "2. {s:44425|Arcane Barrage} на 25 зарядах «Тайного залпа» или с «Ясностью» на 12+.",
            "3. {s:5143|Arcane Missiles}, если зарядов меньше 12.",
            "4. {s:1295942|Prismatic Bolt}, {s:153626|Arcane Orb} перед переполнением.",
            "5. {s:30451|Arcane Blast} как заполнитель.",
        } },
        { title = "Несколько целей", lines = {
            "{s:153626|Arcane Orb} на откате. {s:153626|Arcane Orb} или {s:1241462|Arcane Pulse} на 12+ зарядах тоже повод для {s:44425|Arcane Barrage}.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 240133 },  -- Sunfire Silk Spellthread
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 243957 },  -- Eyes of the Eagle
        { label = "Оружие", item = 273072 },  -- Rite of the Hash'ey
    },
    gems = {
        { label = "Главный камень", item = 240983 },
        { label = "Крит + универсальность", item = 240910 },
        { label = "Универсальность + крит", item = 240914 },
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
        { label = "Запястья (портняжное дело)", item = 239648 },
        { label = "Спина (портняжное дело)", item = 239656 },
        { label = "Кольцо (ювелирное дело)", item = 240949 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 24, haste = 28, mastery = 34, vers = 11 },
    statWeights = { crit = 0.85, haste = 1, mastery = 0.7, vers = 0.4 },
    trinkets = { all = { S = { 281215, 250215 }, A = { 270164, 270167, 270168, 270170, 270169, 273796, 250224, 251792 }, B = { 273649, 250259, 273794, 193757, 270161 }, C = { 250214, 270603, 251785, 251784, 264878, 270602 } } },
    bis = { all = {
        HEAD = 271564,
        NECK = 268265,
        SHOULDER = 271562,
        BACK = 239656,
        CHEST = 271567,
        WRIST = 239648,
        HANDS = 271565,
        WAIST = 268232,
        LEGS = 271563,
        FEET = 268255,
        FINGER1 = 268266,
        FINGER2 = 240949,
        TRINKET1 = 270164,
        TRINKET2 = 250215,
        MAINHAND = 271092,
        OFFHAND = 245769,
    } },
}

-- Mage Fire
ns.BASE[63] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Скорость > Искусность > Универсальность > Критический удар" },
    statsNote = "Крит у огненного мага низкий в цифрах, потому что его много дают таланты. Порядок — по данным 50 лучших игроков в M+; для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Все топ-игроки в M+ берут «Солнечную ярость».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "«Разогрев» от крита {s:133|Fireball} превращай в «Огненную глыбу!» через {s:108853|Fire Blast} — он вне глобального кулдауна, можно прямо во время каста.",
            "Не копи заряды {s:108853|Fire Blast}: держи один, а к {s:190319|Combustion} — минимум два. {s:190319|Combustion} — на откате, {s:55342|Mirror Image} — на откате в M+.",
            "Всегда что-то кастуй; в движении помогает {s:212653|Shimmer}.",
        } },
        { title = "Начало боя", lines = {
            "{s:11366|Pyroblast} заранее, {s:108853|Fire Blast} до «Разжигателя», зелье и аксессуар, {s:133|Fireball} в {s:190319|Combustion}, {s:153561|Meteor}, затем {s:11366|Pyroblast} и {s:108853|Fire Blast} по очереди; без зарядов — {s:2948|Scorch}.",
        } },
        { title = "Одна цель", lines = {
            "1. {s:133|Fireball}, в конце каста — {s:11366|Pyroblast} с «Огненной глыбой!».",
            "2. {s:108853|Fire Blast}, чтобы превратить «Разогрев», не переполняя заряды.",
            "3. {s:190319|Combustion} на откате вместе с {s:153561|Meteor}.",
        } },
        { title = "Несколько целей", lines = {
            "От 5 целей вместо {s:11366|Pyroblast} — {s:2120|Flamestrike}, и в окне {s:190319|Combustion} тоже.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 240133 },  -- Sunfire Silk Spellthread
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 243957 },  -- Eyes of the Eagle
        { label = "Оружие", item = 273072 },  -- Rite of the Hash'ey
    },
    gems = {
        { label = "Главный камень", item = 240983 },
        { label = "Универсальность + скорость", item = 240916 },
        { label = "Скорость + универсальность", item = 240894 },
    },
    consumables = {
        { label = "Еда", item = 255846 },
        { label = "Еда (замена)", item = 255845 },
        { label = "Настой", item = 241324 },
        { label = "Настой (замена)", item = 241322 },
        { label = "Боевое зелье", item = 241308 },
        { label = "Боевое зелье (замена)", item = 241288 },
        { label = "Зелье здоровья", item = 271884 },
        { label = "Масло для оружия", item = 243734 },
        { label = "Руна усиления", item = 259085 },
    },
    crafts = {
        { label = "Запястья (портняжное дело)", item = 239648 },
        { label = "Пояс (портняжное дело)", item = 239649 },
        { label = "Спина (портняжное дело)", item = 239656 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 14, haste = 32, mastery = 15, vers = 10 },
    statWeights = { crit = 0.4, haste = 1, mastery = 0.85, vers = 0.7 },
    trinkets = { all = { S = { 270164, 273796, 270167, 270169 }, A = { 250214, 270170, 250259 }, B = { 250224, 273649 }, C = { 281215, 270161, 270168, 273794, 274493, 251792 } } },
    bis = { all = {
        HEAD = 271564,
        NECK = 268265,
        SHOULDER = 271562,
        BACK = 239656,
        CHEST = 271567,
        WRIST = 239648,
        HANDS = 271565,
        WAIST = 239649,
        LEGS = 271563,
        FEET = 268255,
        FINGER1 = 281029,
        FINGER2 = 268266,
        TRINKET1 = 273796,
        TRINKET2 = 270164,
        MAINHAND = 271092,
        OFFHAND = 245769,
    } },
}

-- Mage Frost
ns.BASE[64] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Искусность > Критический удар > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Чаще берут «Морозный огонь», реже «Заклинателя».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Кулдауны — на откате: {s:84714|Frozen Orb}, {s:199786|Glacial Spike}, {s:190356|Blizzard} (только по площади).",
            "Заряды «Заморозки» трать {s:30455|Ice Lance}, набирай — {s:44614|Flurry}, {s:116|Frostbolt} и {s:205021|Ray of Frost}.",
        } },
        { title = "Начало боя", lines = {
            "{s:116|Frostbolt} заранее, зелье и аксессуары, {s:205021|Ray of Frost}, дальше по приоритету.",
        } },
        { title = "Одна цель: что важнее («Морозный огонь»)", lines = {
            "1. {s:199786|Glacial Spike}, сразу за ним {s:1247777|Comet Storm}.",
            "2. {s:44614|Flurry} с «Ледяной мыслью», если нет «Термической пустоты».",
            "3. {s:30455|Ice Lance} с 2 «Ледяными пальцами», {s:84714|Frozen Orb}.",
            "4. {s:30455|Ice Lance} на 12+ зарядах «Заморозки».",
            "5. {s:44614|Flurry}, затем {s:431044|Frostfire Bolt}.",
        } },
        { title = "Несколько целей", lines = {
            "Порядок тот же; «Заклинателю» — {s:190356|Blizzard} первым при «Ледяном дожде». «Морозному огню» — {s:205021|Ray of Frost} перед последним {s:44614|Flurry}.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 240133 },  -- Sunfire Silk Spellthread
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 243957 },  -- Eyes of the Eagle
        { label = "Оружие", item = 273072 },  -- Rite of the Hash'ey
    },
    gems = {
        { label = "Главный камень", item = 240983 },
        { label = "Крит + искусность", item = 240908 },
        { label = "Крит + скорость", item = 240906 },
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
        { label = "Запястья (портняжное дело)", item = 239648 },
        { label = "Пояс (портняжное дело)", item = 239649 },
        { label = "Спина (портняжное дело)", item = 239656 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 29, haste = 24, mastery = 57, vers = 4 },
    statWeights = { crit = 0.85, haste = 0.7, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 281215, 270164, 270167 }, A = { 273796, 273649, 250224, 250215, 270170, 270168 }, B = { 250259, 193757, 250214, 270161, 270169, 251792, 274493, 248583, 246305, 246304 }, C = { 273794, 158368, 246306, 246307, 241340, 251785, 251784, 251786, 274496, 274497, 251783 } } },
    bis = { all = {
        HEAD = 271564,
        NECK = 268265,
        SHOULDER = 271562,
        BACK = 239656,
        CHEST = 271567,
        WRIST = 239648,
        HANDS = 271565,
        WAIST = 239649,
        LEGS = 271563,
        FEET = 268218,
        FINGER1 = 281029,
        FINGER2 = 268252,
        TRINKET1 = 281215,
        TRINKET2 = 270164,
        MAINHAND = 271092,
        OFFHAND = 245769,
    } },
}

-- English
E["Интеллект > Скорость > Критический удар > Искусность > Универсальность"] = "Intellect > Haste > Critical Strike > Mastery > Versatility"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["Все топ-игроки в M+ берут «Солнечную ярость»."] = "Every top M+ player takes Sunfury."
E["Главное правило"] = "The main rule"
E["{s:365350|Arcane Surge} и {s:321507|Touch of the Magi} — вместе и на откате. Малое окно {s:321507|Touch of the Magi} не задерживай, иначе кулдауны разъедутся."] = "{s:365350|Arcane Surge} and {s:321507|Touch of the Magi} together and on cooldown. Never delay the small {s:321507|Touch of the Magi} window or your cooldowns desync."
E["Заряды «Тайного залпа» копи через {s:5143|Arcane Missiles} (нужно «Ясность мысли») и трать {s:44425|Arcane Barrage}."] = "Build Arcane Salvo stacks with {s:5143|Arcane Missiles} (needs Clearcasting) and spend them with {s:44425|Arcane Barrage}."
E["Начало боя"] = "Opener"
E["Зелье, {s:365350|Arcane Surge} заранее, аксессуар, {s:5143|Arcane Missiles}, {s:44425|Arcane Barrage}, {s:321507|Touch of the Magi}."] = "Potion, {s:365350|Arcane Surge} in advance, trinket, {s:5143|Arcane Missiles}, {s:44425|Arcane Barrage}, {s:321507|Touch of the Magi}."
E["Одна цель: что важнее («Солнечная ярость»)"] = "Single target priority (Sunfury)"
E["1. {s:1295942|Prismatic Bolt}, если нет «Ясности мысли» или 6 зарядов «Накопленной силы»."] = "1. {s:1295942|Prismatic Bolt} if you have no Clearcasting or 6 Cumulative Power stacks."
E["2. {s:44425|Arcane Barrage} на 25 зарядах «Тайного залпа» или с «Ясностью» на 12+."] = "2. {s:44425|Arcane Barrage} at 25 Arcane Salvo stacks, or with Clearcasting at 12+."
E["3. {s:5143|Arcane Missiles}, если зарядов меньше 12."] = "3. {s:5143|Arcane Missiles} below 12 stacks."
E["4. {s:1295942|Prismatic Bolt}, {s:153626|Arcane Orb} перед переполнением."] = "4. {s:1295942|Prismatic Bolt}, {s:153626|Arcane Orb} before it caps."
E["5. {s:30451|Arcane Blast} как заполнитель."] = "5. {s:30451|Arcane Blast} as filler."
E["Несколько целей"] = "Multiple targets"
E["{s:153626|Arcane Orb} на откате. {s:153626|Arcane Orb} или {s:1241462|Arcane Pulse} на 12+ зарядах тоже повод для {s:44425|Arcane Barrage}."] = "{s:153626|Arcane Orb} on cooldown. {s:153626|Arcane Orb} or {s:1241462|Arcane Pulse} at 12+ stacks is also a trigger for {s:44425|Arcane Barrage}."
E["Голова"] = "Head"
E["Плечи"] = "Shoulders"
E["Грудь"] = "Chest"
E["Ноги"] = "Legs"
E["Ступни"] = "Feet"
E["Кольца"] = "Rings"
E["Оружие"] = "Weapon"
E["Главный камень"] = "Main gem"
E["Крит + универсальность"] = "Crit + versatility"
E["Универсальность + крит"] = "Versatility + crit"
E["Еда"] = "Food"
E["Еда (замена)"] = "Food (alternative)"
E["Настой"] = "Flask"
E["Настой (замена)"] = "Flask (alternative)"
E["Боевое зелье"] = "Combat potion"
E["Боевое зелье (замена)"] = "Combat potion (alternative)"
E["Зелье здоровья"] = "Health potion"
E["Масло для оружия"] = "Weapon oil"
E["Руна усиления"] = "Augment rune"
E["Запястья (портняжное дело)"] = "Wrists (tailoring)"
E["Спина (портняжное дело)"] = "Back (tailoring)"
E["Кольцо (ювелирное дело)"] = "Ring (jewelcrafting)"
E["murlok.io: топ-50 M+, сезон 2"] = "murlok.io: top 50 M+, season 2"
E["Интеллект > Скорость > Искусность > Универсальность > Критический удар"] = "Intellect > Haste > Mastery > Versatility > Critical Strike"
E["Крит у огненного мага низкий в цифрах, потому что его много дают таланты. Порядок — по данным 50 лучших игроков в M+; для точного ответа просимулируй персонажа в Raidbots."] = "Fire's crit number is low because talents give a lot of it. Order taken from the top 50 players in M+; for an exact answer, sim your character on Raidbots."
E["«Разогрев» от крита {s:133|Fireball} превращай в «Огненную глыбу!» через {s:108853|Fire Blast} — он вне глобального кулдауна, можно прямо во время каста."] = "Turn Heating Up from {s:133|Fireball} crits into Hot Streak! with {s:108853|Fire Blast} - it is off the global cooldown, even mid-cast."
E["Не копи заряды {s:108853|Fire Blast}: держи один, а к {s:190319|Combustion} — минимум два. {s:190319|Combustion} — на откате, {s:55342|Mirror Image} — на откате в M+."] = "Never cap {s:108853|Fire Blast} charges: keep one, and at least two going into {s:190319|Combustion}. {s:190319|Combustion} on cooldown, {s:55342|Mirror Image} on cooldown in M+."
E["Всегда что-то кастуй; в движении помогает {s:212653|Shimmer}."] = "Always be casting; {s:212653|Shimmer} helps while moving."
E["{s:11366|Pyroblast} заранее, {s:108853|Fire Blast} до «Разжигателя», зелье и аксессуар, {s:133|Fireball} в {s:190319|Combustion}, {s:153561|Meteor}, затем {s:11366|Pyroblast} и {s:108853|Fire Blast} по очереди; без зарядов — {s:2948|Scorch}."] = "{s:11366|Pyroblast} in advance, {s:108853|Fire Blast} for Firestarter, potion and trinket, {s:133|Fireball} into {s:190319|Combustion}, {s:153561|Meteor}, then alternate {s:11366|Pyroblast} and {s:108853|Fire Blast}; with no charges use {s:2948|Scorch}."
E["Одна цель"] = "Single target"
E["1. {s:133|Fireball}, в конце каста — {s:11366|Pyroblast} с «Огненной глыбой!»."] = "1. {s:133|Fireball}, at the end of the cast {s:11366|Pyroblast} with Hot Streak!."
E["2. {s:108853|Fire Blast}, чтобы превратить «Разогрев», не переполняя заряды."] = "2. {s:108853|Fire Blast} to convert Heating Up without capping charges."
E["3. {s:190319|Combustion} на откате вместе с {s:153561|Meteor}."] = "3. {s:190319|Combustion} on cooldown together with {s:153561|Meteor}."
E["От 5 целей вместо {s:11366|Pyroblast} — {s:2120|Flamestrike}, и в окне {s:190319|Combustion} тоже."] = "On 5+ targets use {s:2120|Flamestrike} instead of {s:11366|Pyroblast}, also inside {s:190319|Combustion}."
E["Универсальность + скорость"] = "Versatility + haste"
E["Скорость + универсальность"] = "Haste + versatility"
E["Пояс (портняжное дело)"] = "Waist (tailoring)"
E["Интеллект > Искусность > Критический удар > Скорость > Универсальность"] = "Intellect > Mastery > Critical Strike > Haste > Versatility"
E["Чаще берут «Морозный огонь», реже «Заклинателя»."] = "Most take Frostfire, the rest Spellslinger."
E["Кулдауны — на откате: {s:84714|Frozen Orb}, {s:199786|Glacial Spike}, {s:190356|Blizzard} (только по площади)."] = "Use cooldowns on cooldown: {s:84714|Frozen Orb}, {s:199786|Glacial Spike}, {s:190356|Blizzard} (AoE only)."
E["Заряды «Заморозки» трать {s:30455|Ice Lance}, набирай — {s:44614|Flurry}, {s:116|Frostbolt} и {s:205021|Ray of Frost}."] = "Spend Freezing stacks with {s:30455|Ice Lance}, build them with {s:44614|Flurry}, {s:116|Frostbolt} and {s:205021|Ray of Frost}."
E["{s:116|Frostbolt} заранее, зелье и аксессуары, {s:205021|Ray of Frost}, дальше по приоритету."] = "{s:116|Frostbolt} in advance, potion and trinkets, {s:205021|Ray of Frost}, then the priority."
E["Одна цель: что важнее («Морозный огонь»)"] = "Single target priority (Frostfire)"
E["1. {s:199786|Glacial Spike}, сразу за ним {s:1247777|Comet Storm}."] = "1. {s:199786|Glacial Spike}, then {s:1247777|Comet Storm} right after it."
E["2. {s:44614|Flurry} с «Ледяной мыслью», если нет «Термической пустоты»."] = "2. {s:44614|Flurry} with Brain Freeze if Thermal Void is not up."
E["3. {s:30455|Ice Lance} с 2 «Ледяными пальцами», {s:84714|Frozen Orb}."] = "3. {s:30455|Ice Lance} with 2 Fingers of Frost, {s:84714|Frozen Orb}."
E["4. {s:30455|Ice Lance} на 12+ зарядах «Заморозки»."] = "4. {s:30455|Ice Lance} at 12+ Freezing stacks."
E["5. {s:44614|Flurry}, затем {s:431044|Frostfire Bolt}."] = "5. {s:44614|Flurry}, then {s:431044|Frostfire Bolt}."
E["Порядок тот же; «Заклинателю» — {s:190356|Blizzard} первым при «Ледяном дожде». «Морозному огню» — {s:205021|Ray of Frost} перед последним {s:44614|Flurry}."] = "Same order; Spellslinger starts with {s:190356|Blizzard} when Freezing Rain is up. Frostfire adds {s:205021|Ray of Frost} before the last {s:44614|Flurry}."
E["Крит + искусность"] = "Crit + mastery"
E["Крит + скорость"] = "Crit + haste"
