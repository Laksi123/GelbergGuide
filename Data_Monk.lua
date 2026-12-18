-- GelbergGuide: Monk
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Monk Brewmaster
ns.BASE[268] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Ловкость > Критический удар > Универсальность > Искусность > Скорость" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-танки берут «Мастера гармонии».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Держи {s:322120|Shuffle} — он сильно усиливает пошатывание; его дают основные удары.",
            "{s:119582|Purifying Brew} снимает половину пошатывания и усиливает следующий {s:322507|Celestial Brew}. {s:121253|Keg Smash} и {s:100780|Tiger Palm} сокращают откат {s:322507|Celestial Brew}.",
            "{s:115203|Fortifying Brew} — большая защита: +20% здоровья и −20% урона.",
        } },
        { title = "Начало боя", lines = {
            "{s:123986|Chi Burst} за 2 секунды, {s:100784|Blackout Kick}, {s:132578|Invoke Niuzao}, {s:322507|Celestial Brew}, {s:100780|Tiger Palm}, {s:115181|Breath of Fire}, {s:121253|Keg Smash}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:100784|Blackout Kick} — включает «Комбо из нокаута».",
            "2. {s:123986|Chi Burst}, {s:132578|Invoke Niuzao}.",
            "3. {s:100780|Tiger Palm} на «Комбо из нокаута».",
            "4. {s:121253|Keg Smash}, {s:115181|Breath of Fire}, {s:325153|Exploding Keg}, {s:100780|Tiger Palm}.",
        } },
        { title = "Несколько целей", lines = {
            "{s:100784|Blackout Kick}, {s:123986|Chi Burst}, {s:132578|Invoke Niuzao}, {s:121253|Keg Smash}, {s:115181|Breath of Fire}, {s:325153|Exploding Keg}, {s:101546|Spinning Crane Kick}.",
        } },
    },
    enchants = {
        { label = "Голова", item = 243951 },  -- Empowered Hex of Leeching
        { label = "Плечи", item = 244021 },  -- Silvermoon's Mending
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 244641 },  -- Forest Hunter's Armor Kit
        { label = "Ступни", item = 243983 },  -- Shaladrassil's Roots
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
        { label = "Настой", item = 241326 },
        { label = "Настой (замена)", item = 241321 },
        { label = "Боевое зелье", item = 241308 },
        { label = "Боевое зелье (замена)", item = 241288 },
        { label = "Зелье здоровья", item = 271884 },
        { label = "Масло для оружия", item = 243734 },
        { label = "Руна усиления", item = 259085 },
    },
    crafts = {
        { label = "Запястья (кожевничество)", item = 244576 },
        { label = "Ступни (кожевничество)", item = 244569 },
        { label = "Кольцо (ювелирное дело)", item = 251513 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 36, haste = 7, mastery = 27, vers = 16 },
    statWeights = { crit = 1, haste = 0.4, mastery = 0.7, vers = 0.85 },
    trinkets = { all = { S = { 270175, 270168, 281215, 250245, 270173 }, A = { 159617, 158374, 250215, 270164, 250228, 270166, 250259, 250214, 248583, 270165, 270160, 265657, 280617 }, B = { 273796, 251785, 159618, 274493, 250225, 193757, 273797, 250243, 251792, 250244, 246307, 241340 }, C = { 274498, 251790, 251783, 246306, 274499, 274497, 270174 } } },
    bis = { all = {
        HEAD = 271519,
        NECK = 268265,
        SHOULDER = 271517,
        BACK = 268248,
        CHEST = 271522,
        WRIST = 244576,
        HANDS = 271520,
        WAIST = 271516,
        LEGS = 271518,
        FEET = 244569,
        FINGER1 = 251513,
        FINGER2 = 251148,
        TRINKET1 = 281215,
        TRINKET2 = 270175,
        MAINHAND = 268215,
    } },
}

-- Monk Mistweaver
ns.BASE[270] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Скорость > Искусность > Критический удар > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-лекари берут «Проводника Небожителей».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Держи способности на откате весь бой, а большие кулдауны планируй под механики.",
            "Удары нужны, чтобы сбрасывать {s:107428|Rising Sun Kick} — он продлевает {s:115151|Renewing Mist}.",
        } },
        { title = "Что важнее", lines = {
            "1. {s:116670|Vivify}, если кто-то вот-вот умрёт.",
            "2. {s:115151|Renewing Mist} и {s:107428|Rising Sun Kick} на откате.",
            "3. {s:116680|Thunder Focus Tea}, как только готов.",
            "4. {s:115869|Mana Tea}, когда есть время.",
            "5. Остальное время — {s:100784|Blackout Kick} и {s:100780|Tiger Palm}.",
        } },
        { title = "Кулдауны", lines = {
            "{s:325197|Invoke Chi-Ji, the Red Crane} — обычный выбор в M+: в его окне жми {s:124682|Enveloping Mist} по необходимости и {s:107428|Rising Sun Kick}.",
            "{s:115310|Revival} — восстановить здоровье группе и снять вредные эффекты. {s:116849|Life Cocoon} — спасти союзника. Не жми все сильные кулдауны сразу.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 244021 },  -- Silvermoon's Mending
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 240133 },  -- Sunfire Silk Spellthread
        { label = "Ступни", item = 243983 },  -- Shaladrassil's Roots
        { label = "Кольца", item = 244015 },  -- Silvermoon's Alacrity
        { label = "Оружие", item = 244029 },  -- Acuity of the Ren'dorei
    },
    gems = {
        { label = "Главный камень", item = 240983 },
        { label = "Скорость + крит", item = 240890 },
        { label = "Скорость + искусность", item = 240892 },
    },
    consumables = {
        { label = "Еда", item = 255846 },
        { label = "Еда (замена)", item = 255845 },
        { label = "Настой", item = 241324 },
        { label = "Настой (замена)", item = 241322 },
        { label = "Боевое зелье", item = 241308 },
        { label = "Боевое зелье (замена)", item = 241288 },
        { label = "Зелье здоровья", item = 271884 },
        { label = "Зелье маны", item = 241300 },
        { label = "Масло для оружия", item = 243734 },
        { label = "Руна усиления", item = 259085 },
    },
    crafts = {
        { label = "Запястья (кожевничество)", item = 244576 },
        { label = "Пояс (кожевничество)", item = 244573 },
        { label = "Ступни (кожевничество)", item = 244569 },
        { label = "Кольцо (ювелирное дело)", item = 240949 },
        { label = "Спина (портняжное дело)", item = 239656 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 19, haste = 31, vers = 6 },
    statWeights = { crit = 0.7, haste = 1, mastery = 0.85, vers = 0.4 },
    trinkets = { all = { S = { 270162 }, A = { 270167, 270164, 281215, 280835, 270171 }, B = { 270169, 250248, 248583, 251792, 273796, 250255 }, C = { 274493, 250215, 193757, 250254, 250214, 264507 } } },
    bis = { all = {
        HEAD = 271519,
        NECK = 268265,
        SHOULDER = 271517,
        BACK = 239656,
        CHEST = 271522,
        WRIST = 244576,
        HANDS = 271520,
        WAIST = 244573,
        LEGS = 271518,
        FEET = 244569,
        FINGER1 = 281029,
        FINGER2 = 240949,
        TRINKET1 = 270162,
        TRINKET2 = 270167,
        MAINHAND = 281056,
        OFFHAND = 268263,
    } },
}

-- English
E["Ловкость > Критический удар > Универсальность > Искусность > Скорость"] = "Agility > Critical Strike > Versatility > Mastery > Haste"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["Почти все топ-танки берут «Мастера гармонии»."] = "Almost every top tank takes Master of Harmony."
E["Главное правило"] = "The main rule"
E["Держи {s:322120|Shuffle} — он сильно усиливает пошатывание; его дают основные удары."] = "Keep {s:322120|Shuffle} up - it greatly improves Stagger; your core abilities provide it."
E["{s:119582|Purifying Brew} снимает половину пошатывания и усиливает следующий {s:322507|Celestial Brew}. {s:121253|Keg Smash} и {s:100780|Tiger Palm} сокращают откат {s:322507|Celestial Brew}."] = "{s:119582|Purifying Brew} clears half of your Stagger and empowers your next {s:322507|Celestial Brew}. {s:121253|Keg Smash} and {s:100780|Tiger Palm} cut {s:322507|Celestial Brew}'s cooldown."
E["{s:115203|Fortifying Brew} — большая защита: +20% здоровья и −20% урона."] = "{s:115203|Fortifying Brew} is your big defensive: +20% health and -20% damage taken."
E["Начало боя"] = "Opener"
E["{s:123986|Chi Burst} за 2 секунды, {s:100784|Blackout Kick}, {s:132578|Invoke Niuzao}, {s:322507|Celestial Brew}, {s:100780|Tiger Palm}, {s:115181|Breath of Fire}, {s:121253|Keg Smash}."] = "{s:123986|Chi Burst} 2 seconds before, {s:100784|Blackout Kick}, {s:132578|Invoke Niuzao}, {s:322507|Celestial Brew}, {s:100780|Tiger Palm}, {s:115181|Breath of Fire}, {s:121253|Keg Smash}."
E["Одна цель: что важнее"] = "Single target priority"
E["1. {s:100784|Blackout Kick} — включает «Комбо из нокаута»."] = "1. {s:100784|Blackout Kick} - triggers Blackout Combo."
E["3. {s:100780|Tiger Palm} на «Комбо из нокаута»."] = "3. {s:100780|Tiger Palm} to spend Blackout Combo."
E["Несколько целей"] = "Multiple targets"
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
E["Запястья (кожевничество)"] = "Wrists (leatherworking)"
E["Ступни (кожевничество)"] = "Feet (leatherworking)"
E["Кольцо (ювелирное дело)"] = "Ring (jewelcrafting)"
E["murlok.io: топ-50 M+, сезон 2"] = "murlok.io: top 50 M+, season 2"
E["Интеллект > Скорость > Искусность > Критический удар > Универсальность"] = "Intellect > Haste > Mastery > Critical Strike > Versatility"
E["Почти все топ-лекари берут «Проводника Небожителей»."] = "Almost every top healer takes Conduit of the Celestials."
E["Держи способности на откате весь бой, а большие кулдауны планируй под механики."] = "Keep abilities on cooldown all fight and plan big cooldowns around mechanics."
E["Удары нужны, чтобы сбрасывать {s:107428|Rising Sun Kick} — он продлевает {s:115151|Renewing Mist}."] = "Your strikes reset {s:107428|Rising Sun Kick}, which keeps {s:115151|Renewing Mist} going."
E["Что важнее"] = "Priority"
E["1. {s:116670|Vivify}, если кто-то вот-вот умрёт."] = "1. {s:116670|Vivify} if someone is about to die."
E["2. {s:115151|Renewing Mist} и {s:107428|Rising Sun Kick} на откате."] = "2. {s:115151|Renewing Mist} and {s:107428|Rising Sun Kick} on cooldown."
E["3. {s:116680|Thunder Focus Tea}, как только готов."] = "3. {s:116680|Thunder Focus Tea} whenever it is ready."
E["4. {s:115869|Mana Tea}, когда есть время."] = "4. {s:115869|Mana Tea} when you have time."
E["5. Остальное время — {s:100784|Blackout Kick} и {s:100780|Tiger Palm}."] = "5. Fill the rest with {s:100784|Blackout Kick} and {s:100780|Tiger Palm}."
E["Кулдауны"] = "Cooldowns"
E["{s:325197|Invoke Chi-Ji, the Red Crane} — обычный выбор в M+: в его окне жми {s:124682|Enveloping Mist} по необходимости и {s:107428|Rising Sun Kick}."] = "{s:325197|Invoke Chi-Ji, the Red Crane} is the usual M+ choice: during it use {s:124682|Enveloping Mist} when needed and {s:107428|Rising Sun Kick}."
E["{s:115310|Revival} — восстановить здоровье группе и снять вредные эффекты. {s:116849|Life Cocoon} — спасти союзника. Не жми все сильные кулдауны сразу."] = "{s:115310|Revival} to top up the group and remove harmful effects. {s:116849|Life Cocoon} to save an ally. Do not use all your big cooldowns at once."
E["Скорость + крит"] = "Haste + crit"
E["Скорость + искусность"] = "Haste + mastery"
E["Зелье маны"] = "Mana potion"
E["Пояс (кожевничество)"] = "Waist (leatherworking)"
E["Спина (портняжное дело)"] = "Back (tailoring)"
