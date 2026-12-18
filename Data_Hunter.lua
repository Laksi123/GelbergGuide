-- GelbergGuide: Hunter
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Hunter Beast Mastery
ns.BASE[253] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Ловкость > Искусность > Критический удар > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Все топ-игроки в M+ берут «Вожака стаи».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "У {s:217200|Barbed Shot} и {s:34026|Kill Command} по 2 заряда — не давай им копиться.",
            "{s:19574|Bestial Wrath} — главный кулдаун раз в 30 секунд, держи его как можно чаще.",
        } },
        { title = "Начало боя", lines = {
            "{s:257284|Hunter's Mark} до пулла, {s:217200|Barbed Shot} дважды, {s:19574|Bestial Wrath}, {s:34026|Kill Command}, {s:193455|Cobra Shot}, {s:217200|Barbed Shot}, {s:34026|Kill Command}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:217200|Barbed Shot}, если скоро {s:19574|Bestial Wrath} или почти 2 заряда.",
            "2. {s:19574|Bestial Wrath}, когда у {s:217200|Barbed Shot} меньше 1 заряда.",
            "3. {s:34026|Kill Command} под «Вой вожака стаи» или «Союзника природы».",
            "4. {s:193455|Cobra Shot} при максимуме «Клыка кобры».",
            "5. {s:217200|Barbed Shot}, затем {s:193455|Cobra Shot} как заполнитель.",
        } },
        { title = "Несколько целей", lines = {
            "{s:1264359|Wild Thrash} на откате — он держит «Звериный раскол». Жми его сразу после {s:19574|Bestial Wrath}. Ставь питомцев в центр пачки.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 244641 },  -- Forest Hunter's Armor Kit
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 243957 },  -- Eyes of the Eagle
        { label = "Оружие", item = 273072 },  -- Rite of the Hash'ey
    },
    gems = {
        { label = "Искусность + крит", item = 240898 },
        { label = "Крит + искусность", item = 240908 },
        { label = "Скорость + крит", item = 240890 },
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
        { label = "Запястья (кожевничество)", item = 244584 },
        { label = "Пояс (кожевничество)", item = 244581 },
        { label = "Спина (портняжное дело)", item = 239656 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 40, haste = 11, mastery = 77, vers = 4 },
    statWeights = { crit = 0.85, haste = 0.7, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 281215, 270175, 270168 }, A = { 270165, 270173, 159617, 273796, 270164, 250215 }, B = { 270166, 273797, 250228, 193757, 246304 }, C = { 274493, 250214, 250259, 250225, 158374, 246305, 246307, 274496, 274497 } } },
    bis = { all = {
        HEAD = 271492,
        NECK = 268265,
        SHOULDER = 271490,
        BACK = 239656,
        CHEST = 271495,
        WRIST = 244584,
        HANDS = 271493,
        WAIST = 244581,
        LEGS = 271491,
        FEET = 268258,
        FINGER1 = 281029,
        FINGER2 = 268249,
        TRINKET1 = 270175,
        TRINKET2 = 281215,
        MAINHAND = 268207,
    } },
}

-- Hunter Marksmanship
ns.BASE[254] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Ловкость > Критический удар > Искусность > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-игроки в M+ берут «Часового».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Кулдауны всегда в работе: {s:19434|Aimed Shot} никогда не должен стоять на 2 зарядах, {s:257044|Rapid Fire} — на откате.",
            "Не переполняй «Точные выстрелы». В движении стреляй {s:185358|Arcane Shot} или {s:56641|Steady Shot}.",
        } },
        { title = "Начало боя", lines = {
            "{s:257284|Hunter's Mark} и {s:19434|Aimed Shot} до пулла, {s:212431|Explosive Shot} дважды, {s:260243|Volley}, {s:288613|Trueshot}, {s:19434|Aimed Shot}, {s:257044|Rapid Fire}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:53351|Kill Shot} на «Точные выстрелы».",
            "2. {s:212431|Explosive Shot} и {s:260243|Volley} на откате, затем {s:1264902|Moonlight Chakram}.",
            "3. {s:288613|Trueshot}, {s:257044|Rapid Fire}, {s:392060|Wailing Arrow}.",
            "4. {s:185358|Arcane Shot} на «Точные выстрелы».",
            "5. {s:19434|Aimed Shot}, затем {s:56641|Steady Shot} как заполнитель.",
        } },
        { title = "Несколько целей", lines = {
            "«Трюковые выстрелы» включает {s:2643|Multi-Shot} по 3+ целям или {s:260243|Volley}. {s:257044|Rapid Fire} и {s:19434|Aimed Shot} их тратят — обновляй перед каждым.",
        } },
    },
    enchants = {
        { label = "Голова", item = 243951 },  -- Empowered Hex of Leeching
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 244641 },  -- Forest Hunter's Armor Kit
        { label = "Ступни", item = 243983 },  -- Shaladrassil's Roots
        { label = "Кольца", item = 243957 },  -- Eyes of the Eagle
        { label = "Оружие", item = 273072 },  -- Rite of the Hash'ey
    },
    gems = {
        { label = "Крит + искусность", item = 240908 },
        { label = "Искусность + крит", item = 240898 },
        { label = "Скорость + крит", item = 240890 },
    },
    consumables = {
        { label = "Еда", item = 255846 },
        { label = "Еда (замена)", item = 255845 },
        { label = "Настой", item = 241326 },
        { label = "Настой (замена)", item = 241322 },
        { label = "Боевое зелье", item = 241308 },
        { label = "Боевое зелье (замена)", item = 241288 },
        { label = "Зелье здоровья", item = 271884 },
        { label = "Масло для оружия", item = 243734 },
        { label = "Руна усиления", item = 259085 },
    },
    crafts = {
        { label = "Запястья (кожевничество)", item = 244584 },
        { label = "Пояс (кожевничество)", item = 244581 },
        { label = "Спина (портняжное дело)", item = 239656 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 45, haste = 11, mastery = 22, vers = 4 },
    statWeights = { crit = 1, haste = 0.7, mastery = 0.85, vers = 0.4 },
    trinkets = { all = { S = { 270175, 270168 }, A = { 281215, 270173 }, B = { 159617, 270165, 273796, 270164 }, C = { 250225, 270166, 250214, 250228, 158374, 193757, 246304, 250259 } } },
    bis = { all = {
        HEAD = 271492,
        NECK = 268265,
        SHOULDER = 271490,
        BACK = 239656,
        CHEST = 271495,
        WRIST = 244584,
        HANDS = 271493,
        WAIST = 244581,
        LEGS = 271491,
        FEET = 268258,
        FINGER1 = 281029,
        FINGER2 = 251136,
        TRINKET1 = 270175,
        TRINKET2 = 270168,
        MAINHAND = 268207,
    } },
}

-- Hunter Survival
ns.BASE[255] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Ловкость > Искусность > Критический удар > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-игроки в M+ берут «Часового».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Следи за концентрацией, зарядами «Острия копья» и {s:259495|Wildfire Bomb}. {s:259489|Kill Command} даёт концентрацию и заряды «Острия».",
            "Заряды «Острия копья» трать на самые сильные удары.",
        } },
        { title = "Начало боя", lines = {
            "{s:257284|Hunter's Mark}, {s:1250646|Takedown}, {s:259495|Wildfire Bomb}, {s:1261193|Boomstick}, {s:259489|Kill Command}, {s:259495|Wildfire Bomb}, {s:1264902|Moonlight Chakram}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:259489|Kill Command} ради зарядов «Острия».",
            "2. {s:259495|Wildfire Bomb} под «Метку часового» или перед переполнением.",
            "3. {s:1250646|Takedown}, {s:1261193|Boomstick}, {s:1264902|Moonlight Chakram}.",
            "4. {s:1251592|Flamefang Pitch}, {s:1259003|Raptor Swipe} с «Остриём».",
            "5. {s:186270|Raptor Strike}, {s:259489|Kill Command}, {s:259495|Wildfire Bomb}.",
        } },
        { title = "Несколько целей", lines = {
            "{s:1261193|Boomstick} сразу после {s:259489|Kill Command} — это главный удар по площади. {s:259495|Wildfire Bomb} — перед переполнением зарядов.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 244641 },  -- Forest Hunter's Armor Kit
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 243957 },  -- Eyes of the Eagle
        { label = "Оружие", item = 273072 },  -- Rite of the Hash'ey
    },
    gems = {
        { label = "Главный камень", item = 240983 },
        { label = "Искусность + крит", item = 240898 },
        { label = "Скорость + крит", item = 240890 },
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
        { label = "Запястья (кожевничество)", item = 244584 },
        { label = "Пояс (кожевничество)", item = 244581 },
        { label = "Ступни (кожевничество)", item = 244577 },
        { label = "Кольцо (ювелирное дело)", item = 240949 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 34, haste = 21, mastery = 33, vers = 2 },
    statWeights = { crit = 0.85, haste = 0.7, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 270173, 270175, 281215 }, A = { 270165, 270164 }, B = { 159617, 250214, 250215, 273796 }, C = { 250225, 193757, 250259, 270166, 250228 } } },
    bis = { all = {
        HEAD = 271492,
        NECK = 268265,
        SHOULDER = 271490,
        BACK = 268253,
        CHEST = 271495,
        WRIST = 244584,
        HANDS = 271493,
        WAIST = 244581,
        LEGS = 271491,
        FEET = 244577,
        FINGER1 = 281029,
        FINGER2 = 240949,
        TRINKET1 = 270175,
        TRINKET2 = 281215,
        MAINHAND = 268215,
    } },
}

-- English
E["Ловкость > Искусность > Критический удар > Скорость > Универсальность"] = "Agility > Mastery > Critical Strike > Haste > Versatility"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["Все топ-игроки в M+ берут «Вожака стаи»."] = "Every top M+ player takes Pack Leader."
E["Главное правило"] = "The main rule"
E["У {s:217200|Barbed Shot} и {s:34026|Kill Command} по 2 заряда — не давай им копиться."] = "{s:217200|Barbed Shot} and {s:34026|Kill Command} have 2 charges each - do not let them cap."
E["{s:19574|Bestial Wrath} — главный кулдаун раз в 30 секунд, держи его как можно чаще."] = "{s:19574|Bestial Wrath} is your main cooldown every 30 seconds - keep it up as much as possible."
E["Начало боя"] = "Opener"
E["{s:257284|Hunter's Mark} до пулла, {s:217200|Barbed Shot} дважды, {s:19574|Bestial Wrath}, {s:34026|Kill Command}, {s:193455|Cobra Shot}, {s:217200|Barbed Shot}, {s:34026|Kill Command}."] = "{s:257284|Hunter's Mark} before the pull, {s:217200|Barbed Shot} twice, {s:19574|Bestial Wrath}, {s:34026|Kill Command}, {s:193455|Cobra Shot}, {s:217200|Barbed Shot}, {s:34026|Kill Command}."
E["Одна цель: что важнее"] = "Single target priority"
E["1. {s:217200|Barbed Shot}, если скоро {s:19574|Bestial Wrath} или почти 2 заряда."] = "1. {s:217200|Barbed Shot} if {s:19574|Bestial Wrath} is coming or you are close to 2 charges."
E["2. {s:19574|Bestial Wrath}, когда у {s:217200|Barbed Shot} меньше 1 заряда."] = "2. {s:19574|Bestial Wrath} when {s:217200|Barbed Shot} has less than 1 charge."
E["3. {s:34026|Kill Command} под «Вой вожака стаи» или «Союзника природы»."] = "3. {s:34026|Kill Command} with Howl of the Pack Leader or Nature's Ally."
E["4. {s:193455|Cobra Shot} при максимуме «Клыка кобры»."] = "4. {s:193455|Cobra Shot} at max Cobra Fang stacks."
E["5. {s:217200|Barbed Shot}, затем {s:193455|Cobra Shot} как заполнитель."] = "5. {s:217200|Barbed Shot}, then {s:193455|Cobra Shot} as filler."
E["Несколько целей"] = "Multiple targets"
E["{s:1264359|Wild Thrash} на откате — он держит «Звериный раскол». Жми его сразу после {s:19574|Bestial Wrath}. Ставь питомцев в центр пачки."] = "{s:1264359|Wild Thrash} on cooldown - it keeps Beast Cleave up. Use it right after {s:19574|Bestial Wrath}. Put your pets in the middle of the pack."
E["Голова"] = "Head"
E["Плечи"] = "Shoulders"
E["Грудь"] = "Chest"
E["Ноги"] = "Legs"
E["Ступни"] = "Feet"
E["Кольца"] = "Rings"
E["Оружие"] = "Weapon"
E["Искусность + крит"] = "Mastery + crit"
E["Крит + искусность"] = "Crit + mastery"
E["Скорость + крит"] = "Haste + crit"
E["Еда"] = "Food"
E["Еда (замена)"] = "Food (alternative)"
E["Настой"] = "Flask"
E["Настой (замена)"] = "Flask (alternative)"
E["Боевое зелье"] = "Combat potion"
E["Боевое зелье (замена)"] = "Combat potion (alternative)"
E["Зелье здоровья"] = "Health potion"
E["Масло для оружия"] = "Weapon oil"
E["Руна усиления"] = "Augment rune"
E["Запястья (кожевничество)"] = "Wrists (leatherworking)"
E["Пояс (кожевничество)"] = "Waist (leatherworking)"
E["Спина (портняжное дело)"] = "Back (tailoring)"
E["murlok.io: топ-50 M+, сезон 2"] = "murlok.io: top 50 M+, season 2"
E["Ловкость > Критический удар > Искусность > Скорость > Универсальность"] = "Agility > Critical Strike > Mastery > Haste > Versatility"
E["Почти все топ-игроки в M+ берут «Часового»."] = "Almost every top M+ player takes Sentinel."
E["Кулдауны всегда в работе: {s:19434|Aimed Shot} никогда не должен стоять на 2 зарядах, {s:257044|Rapid Fire} — на откате."] = "Keep cooldowns rolling: {s:19434|Aimed Shot} should never sit at 2 charges, {s:257044|Rapid Fire} on cooldown."
E["Не переполняй «Точные выстрелы». В движении стреляй {s:185358|Arcane Shot} или {s:56641|Steady Shot}."] = "Do not overcap Precise Shots. While moving use {s:185358|Arcane Shot} or {s:56641|Steady Shot}."
E["{s:257284|Hunter's Mark} и {s:19434|Aimed Shot} до пулла, {s:212431|Explosive Shot} дважды, {s:260243|Volley}, {s:288613|Trueshot}, {s:19434|Aimed Shot}, {s:257044|Rapid Fire}."] = "{s:257284|Hunter's Mark} and {s:19434|Aimed Shot} before the pull, {s:212431|Explosive Shot} twice, {s:260243|Volley}, {s:288613|Trueshot}, {s:19434|Aimed Shot}, {s:257044|Rapid Fire}."
E["1. {s:53351|Kill Shot} на «Точные выстрелы»."] = "1. {s:53351|Kill Shot} to spend Precise Shots."
E["2. {s:212431|Explosive Shot} и {s:260243|Volley} на откате, затем {s:1264902|Moonlight Chakram}."] = "2. {s:212431|Explosive Shot} and {s:260243|Volley} on cooldown, then {s:1264902|Moonlight Chakram}."
E["4. {s:185358|Arcane Shot} на «Точные выстрелы»."] = "4. {s:185358|Arcane Shot} to spend Precise Shots."
E["5. {s:19434|Aimed Shot}, затем {s:56641|Steady Shot} как заполнитель."] = "5. {s:19434|Aimed Shot}, then {s:56641|Steady Shot} as filler."
E["«Трюковые выстрелы» включает {s:2643|Multi-Shot} по 3+ целям или {s:260243|Volley}. {s:257044|Rapid Fire} и {s:19434|Aimed Shot} их тратят — обновляй перед каждым."] = "Trick Shots comes from {s:2643|Multi-Shot} on 3+ targets or {s:260243|Volley}. {s:257044|Rapid Fire} and {s:19434|Aimed Shot} use it up - reapply before each."
E["Следи за концентрацией, зарядами «Острия копья» и {s:259495|Wildfire Bomb}. {s:259489|Kill Command} даёт концентрацию и заряды «Острия»."] = "Watch Focus, Tip of the Spear stacks and {s:259495|Wildfire Bomb} charges. {s:259489|Kill Command} gives Focus and Tip stacks."
E["Заряды «Острия копья» трать на самые сильные удары."] = "Spend Tip of the Spear on your strongest abilities."
E["1. {s:259489|Kill Command} ради зарядов «Острия»."] = "1. {s:259489|Kill Command} for Tip stacks."
E["2. {s:259495|Wildfire Bomb} под «Метку часового» или перед переполнением."] = "2. {s:259495|Wildfire Bomb} with Sentinel's Mark or before capping charges."
E["4. {s:1251592|Flamefang Pitch}, {s:1259003|Raptor Swipe} с «Остриём»."] = "4. {s:1251592|Flamefang Pitch}, {s:1259003|Raptor Swipe} with Tip."
E["{s:1261193|Boomstick} сразу после {s:259489|Kill Command} — это главный удар по площади. {s:259495|Wildfire Bomb} — перед переполнением зарядов."] = "{s:1261193|Boomstick} right after {s:259489|Kill Command} - it is your main AoE cone. {s:259495|Wildfire Bomb} before charges cap."
E["Главный камень"] = "Main gem"
E["Ступни (кожевничество)"] = "Feet (leatherworking)"
E["Кольцо (ювелирное дело)"] = "Ring (jewelcrafting)"
