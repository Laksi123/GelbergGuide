-- GelbergGuide: Warrior
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Warrior Arms
ns.BASE[71] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Сила > Критический удар > Скорость > Искусность > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "У топ-игроков в M+ почти все берут «Убийцу».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Ярость кончается быстро: её главный источник — автоатаки. Не сбивай их лишними рывками.",
            "{s:107574|Avatar} и {s:167105|Colossus Smash} используй сразу, как готовы: «Управление гневом» быстро их перезаряжает.",
        } },
        { title = "Начало боя", lines = {
            "{s:100|Charge}, {s:772|Rend}, {s:167105|Colossus Smash}, {s:107574|Avatar} вместе с {s:5308|Execute}, затем {s:227847|Bladestorm}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:772|Rend}, если не висит.",
            "2. {s:107574|Avatar} и {s:167105|Colossus Smash}.",
            "3. {s:5308|Execute} при 2 зарядах «Внезапной смерти».",
            "4. {s:1269383|Heroic Strike} при проке.",
            "5. {s:12294|Mortal Strike}.",
            "6. {s:5308|Execute} при 1 заряде «Внезапной смерти».",
            "7. {s:7384|Overpower}, затем {s:1464|Slam}, когда больше нечего нажать.",
        } },
        { title = "Фаза добивания", lines = {
            "{s:1269383|Heroic Strike}, {s:167105|Colossus Smash}, {s:5308|Execute}, {s:12294|Mortal Strike}, {s:5308|Execute}. {s:7384|Overpower} — если ярости меньше 40.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 244643 },  -- Blood Knight's Armor Kit
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 243957 },  -- Eyes of the Eagle
        { label = "Оружие", item = 273072 },  -- Rite of the Hash'ey
    },
    gems = {
        { label = "Главный камень", item = 240967 },
        { label = "Скорость + крит", item = 240890 },
        { label = "Крит + скорость", item = 240906 },
    },
    consumables = {
        { label = "Еда", item = 255846 },
        { label = "Еда (замена)", item = 255845 },
        { label = "Настой", item = 241326 },
        { label = "Настой (замена)", item = 241324 },
        { label = "Боевое зелье", item = 241308 },
        { label = "Боевое зелье (замена)", item = 241288 },
        { label = "Зелье здоровья", item = 271884 },
        { label = "Масло для оружия", item = 243734 },
        { label = "Руна усиления", item = 259085 },
    },
    crafts = {
        { label = "Запястья (кузнечное дело)", item = 237834 },
        { label = "Ступни (кузнечное дело)", item = 237828 },
        { label = "Кольцо (ювелирное дело)", item = 240949 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 34, haste = 24, mastery = 30, vers = 2 },
    statWeights = { crit = 1, haste = 0.85, mastery = 0.7, vers = 0.4 },
    trinkets = { all = { S = { 270173, 270175, 270164 }, A = { 273796, 281215, 250228, 270165 }, B = { 250238, 250229, 193757, 193762 }, C = { 270168, 273797, 270163, 273795 } } },
    bis = { all = {
        HEAD = 271456,
        NECK = 268265,
        SHOULDER = 271454,
        BACK = 268253,
        CHEST = 271459,
        WRIST = 237834,
        HANDS = 271457,
        WAIST = 268259,
        LEGS = 271455,
        FEET = 237828,
        FINGER1 = 281029,
        FINGER2 = 273792,
        TRINKET1 = 270173,
        TRINKET2 = 281215,
        MAINHAND = 268213,
    } },
}

-- Warrior Fury
ns.BASE[72] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Сила > Искусность > Скорость > Критический удар > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Чаще берут «Убийцу» (примерно 3 из 4), реже «Горного тана».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "{s:184367|Rampage} — главный урон и держит исступление. Не переполняй ярость.",
            "{s:1719|Recklessness} и {s:107574|Avatar} не держи дольше 10 секунд, только под массовый пулл.",
            "{s:227847|Bladestorm} — на откате; можно чуть подождать {s:1719|Recklessness}, если до неё меньше 15 секунд.",
        } },
        { title = "Начало боя", lines = {
            "{s:100|Charge}, {s:23881|Bloodthirst}, {s:1719|Recklessness} с {s:107574|Avatar}, {s:184367|Rampage}, {s:227847|Bladestorm}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:1719|Recklessness} и {s:107574|Avatar}.",
            "2. {s:184367|Rampage}, если нет исступления.",
            "3. {s:227847|Bladestorm}.",
            "4. {s:5308|Execute} при 2 зарядах «Внезапной смерти».",
            "5. {s:184367|Rampage}, затем {s:5308|Execute}.",
            "6. {s:335097|Crushing Blow}, {s:335096|Bloodbath}, {s:85288|Raging Blow}, {s:23881|Bloodthirst}.",
            "7. {s:384110|Wrecking Throw}, затем {s:190411|Whirlwind} как заполнитель.",
        } },
        { title = "Несколько целей", lines = {
            "{s:190411|Whirlwind} перед ударами, чтобы они били по всем. С «Горным таном» добавь {s:435607|Thunder Blast} при 2 зарядах и {s:6343|Thunder Clap}.",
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
        { label = "Искусность + скорость", item = 240900 },
        { label = "Скорость + искусность", item = 240892 },
    },
    consumables = {
        { label = "Еда", item = 255846 },
        { label = "Еда (замена)", item = 255845 },
        { label = "Настой", item = 241322 },
        { label = "Настой (замена)", item = 241324 },
        { label = "Боевое зелье", item = 241308 },
        { label = "Боевое зелье (замена)", item = 241288 },
        { label = "Зелье здоровья", item = 271884 },
        { label = "Масло для оружия", item = 243734 },
        { label = "Руна усиления", item = 259085 },
    },
    crafts = {
        { label = "Запястья (кузнечное дело)", item = 237834 },
        { label = "Ступни (кузнечное дело)", item = 237828 },
        { label = "Кольцо (ювелирное дело)", item = 240949 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 23, haste = 26, mastery = 47, vers = 2 },
    statWeights = { crit = 0.7, haste = 0.85, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 270173, 270175, 270164 }, A = { 273796, 281215, 250228, 270165 }, B = { 250238, 250229, 193757, 193762 }, C = { 270168, 273797, 270163, 273795 } } },
    bis = { all = {
        HEAD = 271456,
        NECK = 268265,
        SHOULDER = 271454,
        BACK = 271451,
        CHEST = 271459,
        WRIST = 237834,
        HANDS = 271457,
        WAIST = 268259,
        LEGS = 271455,
        FEET = 237828,
        FINGER1 = 281029,
        FINGER2 = 252258,
        TRINKET1 = 270173,
        TRINKET2 = 281215,
        MAINHAND = 268213,
        OFFHAND = 280799,
    } },
}

-- Warrior Protection
ns.BASE[73] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Сила > Скорость > Критический удар > Искусность > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-танки берут «Горного тана».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Держи {s:2565|Shield Block} и {s:190456|Ignore Pain}, пока танкуешь. Без ярости не будет ни того, ни другого.",
            "{s:871|Shield Wall}, {s:23920|Spell Reflection} и {s:1160|Demoralizing Shout} жми часто, не копи.",
        } },
        { title = "Начало боя", lines = {
            "{s:100|Charge} + {s:107574|Avatar} + {s:2565|Shield Block}, затем {s:1160|Demoralizing Shout}, {s:385952|Shield Charge}.",
        } },
        { title = "Порядок («Горный тан»)", lines = {
            "1. {s:2565|Shield Block}, если спал или копит заряды.",
            "2. {s:190456|Ignore Pain}, чтобы не переполнять ярость.",
            "3. {s:1160|Demoralizing Shout}, затем {s:385952|Shield Charge}.",
            "4. {s:435607|Thunder Blast} при 2 зарядах.",
            "5. {s:23922|Shield Slam} — на откате.",
            "6. {s:435607|Thunder Blast}, {s:6343|Thunder Clap}, {s:5308|Execute}, {s:6572|Revenge}.",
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
        { label = "Пояс (кузнечное дело)", item = 237830 },
        { label = "Ступни (кузнечное дело)", item = 237828 },
        { label = "Спина (портняжное дело)", item = 239656 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 26, haste = 32, mastery = 37, vers = 5 },
    statWeights = { crit = 0.85, haste = 1, mastery = 0.7, vers = 0.4 },
    trinkets = { all = { S = { 270164, 270173, 270175, 270165, 270168 }, A = { 273796, 270163, 281215, 280617, 273797, 158367, 250259, 250245, 250229 }, B = { 250228, 273795, 193762 }, C = { 241340, 250238, 193757 } } },
    bis = { all = {
        HEAD = 271456,
        NECK = 268265,
        SHOULDER = 271454,
        BACK = 239656,
        CHEST = 271459,
        WRIST = 237834,
        HANDS = 271457,
        WAIST = 237830,
        LEGS = 271455,
        FEET = 237828,
        FINGER1 = 281029,
        FINGER2 = 268266,
        TRINKET1 = 281215,
        TRINKET2 = 270173,
        MAINHAND = 268202,
        OFFHAND = 268196,
    } },
}

-- English
E["Сила > Критический удар > Скорость > Искусность > Универсальность"] = "Strength > Critical Strike > Haste > Mastery > Versatility"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["У топ-игроков в M+ почти все берут «Убийцу»."] = "Almost every top M+ player takes Slayer."
E["Главное правило"] = "The main rule"
E["Ярость кончается быстро: её главный источник — автоатаки. Не сбивай их лишними рывками."] = "Rage runs out fast: your auto attacks are the main source. Do not break them with extra charges."
E["{s:107574|Avatar} и {s:167105|Colossus Smash} используй сразу, как готовы: «Управление гневом» быстро их перезаряжает."] = "Use {s:107574|Avatar} and {s:167105|Colossus Smash} as soon as they are ready: Anger Management brings them back quickly."
E["Начало боя"] = "Opener"
E["{s:100|Charge}, {s:772|Rend}, {s:167105|Colossus Smash}, {s:107574|Avatar} вместе с {s:5308|Execute}, затем {s:227847|Bladestorm}."] = "{s:100|Charge}, {s:772|Rend}, {s:167105|Colossus Smash}, {s:107574|Avatar} together with {s:5308|Execute}, then {s:227847|Bladestorm}."
E["Одна цель: что важнее"] = "Single target priority"
E["1. {s:772|Rend}, если не висит."] = "1. {s:772|Rend} if it is missing."
E["2. {s:107574|Avatar} и {s:167105|Colossus Smash}."] = "2. {s:107574|Avatar} and {s:167105|Colossus Smash}."
E["3. {s:5308|Execute} при 2 зарядах «Внезапной смерти»."] = "3. {s:5308|Execute} with 2 Sudden Death stacks."
E["4. {s:1269383|Heroic Strike} при проке."] = "4. {s:1269383|Heroic Strike} when it procs."
E["6. {s:5308|Execute} при 1 заряде «Внезапной смерти»."] = "6. {s:5308|Execute} with 1 Sudden Death stack."
E["7. {s:7384|Overpower}, затем {s:1464|Slam}, когда больше нечего нажать."] = "7. {s:7384|Overpower}, then {s:1464|Slam} when there is nothing else."
E["Фаза добивания"] = "Execute phase"
E["{s:1269383|Heroic Strike}, {s:167105|Colossus Smash}, {s:5308|Execute}, {s:12294|Mortal Strike}, {s:5308|Execute}. {s:7384|Overpower} — если ярости меньше 40."] = "{s:1269383|Heroic Strike}, {s:167105|Colossus Smash}, {s:5308|Execute}, {s:12294|Mortal Strike}, {s:5308|Execute}. {s:7384|Overpower} if you have less than 40 rage."
E["Голова"] = "Head"
E["Плечи"] = "Shoulders"
E["Грудь"] = "Chest"
E["Ноги"] = "Legs"
E["Ступни"] = "Feet"
E["Кольца"] = "Rings"
E["Оружие"] = "Weapon"
E["Главный камень"] = "Main gem"
E["Скорость + крит"] = "Haste + crit"
E["Крит + скорость"] = "Crit + haste"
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
E["Ступни (кузнечное дело)"] = "Feet (blacksmithing)"
E["Кольцо (ювелирное дело)"] = "Ring (jewelcrafting)"
E["murlok.io: топ-50 M+, сезон 2"] = "murlok.io: top 50 M+, season 2"
E["Сила > Искусность > Скорость > Критический удар > Универсальность"] = "Strength > Mastery > Haste > Critical Strike > Versatility"
E["Чаще берут «Убийцу» (примерно 3 из 4), реже «Горного тана»."] = "Most take Slayer (about 3 of 4), the rest Mountain Thane."
E["{s:184367|Rampage} — главный урон и держит исступление. Не переполняй ярость."] = "{s:184367|Rampage} is your main damage and keeps Enrage up. Do not cap rage."
E["{s:1719|Recklessness} и {s:107574|Avatar} не держи дольше 10 секунд, только под массовый пулл."] = "Do not hold {s:1719|Recklessness} and {s:107574|Avatar} for more than 10 seconds, only for a big pull."
E["{s:227847|Bladestorm} — на откате; можно чуть подождать {s:1719|Recklessness}, если до неё меньше 15 секунд."] = "{s:227847|Bladestorm} on cooldown; you can wait for {s:1719|Recklessness} if it is less than 15 seconds away."
E["{s:100|Charge}, {s:23881|Bloodthirst}, {s:1719|Recklessness} с {s:107574|Avatar}, {s:184367|Rampage}, {s:227847|Bladestorm}."] = "{s:100|Charge}, {s:23881|Bloodthirst}, {s:1719|Recklessness} with {s:107574|Avatar}, {s:184367|Rampage}, {s:227847|Bladestorm}."
E["1. {s:1719|Recklessness} и {s:107574|Avatar}."] = "1. {s:1719|Recklessness} and {s:107574|Avatar}."
E["2. {s:184367|Rampage}, если нет исступления."] = "2. {s:184367|Rampage} if you are not Enraged."
E["4. {s:5308|Execute} при 2 зарядах «Внезапной смерти»."] = "4. {s:5308|Execute} with 2 Sudden Death stacks."
E["5. {s:184367|Rampage}, затем {s:5308|Execute}."] = "5. {s:184367|Rampage}, then {s:5308|Execute}."
E["7. {s:384110|Wrecking Throw}, затем {s:190411|Whirlwind} как заполнитель."] = "7. {s:384110|Wrecking Throw}, then {s:190411|Whirlwind} as filler."
E["Несколько целей"] = "Multiple targets"
E["{s:190411|Whirlwind} перед ударами, чтобы они били по всем. С «Горным таном» добавь {s:435607|Thunder Blast} при 2 зарядах и {s:6343|Thunder Clap}."] = "{s:190411|Whirlwind} before your strikes so they cleave. With Mountain Thane add {s:435607|Thunder Blast} at 2 charges and {s:6343|Thunder Clap}."
E["Искусность + скорость"] = "Mastery + haste"
E["Скорость + искусность"] = "Haste + mastery"
E["Сила > Скорость > Критический удар > Искусность > Универсальность"] = "Strength > Haste > Critical Strike > Mastery > Versatility"
E["Почти все топ-танки берут «Горного тана»."] = "Almost every top tank takes Mountain Thane."
E["Держи {s:2565|Shield Block} и {s:190456|Ignore Pain}, пока танкуешь. Без ярости не будет ни того, ни другого."] = "Keep {s:2565|Shield Block} and {s:190456|Ignore Pain} up while tanking. Without rage you have neither."
E["{s:871|Shield Wall}, {s:23920|Spell Reflection} и {s:1160|Demoralizing Shout} жми часто, не копи."] = "Press {s:871|Shield Wall}, {s:23920|Spell Reflection} and {s:1160|Demoralizing Shout} often, do not save them."
E["{s:100|Charge} + {s:107574|Avatar} + {s:2565|Shield Block}, затем {s:1160|Demoralizing Shout}, {s:385952|Shield Charge}."] = "{s:100|Charge} + {s:107574|Avatar} + {s:2565|Shield Block}, then {s:1160|Demoralizing Shout}, {s:385952|Shield Charge}."
E["Порядок («Горный тан»)"] = "Priority (Mountain Thane)"
E["1. {s:2565|Shield Block}, если спал или копит заряды."] = "1. {s:2565|Shield Block} if it is down or about to cap charges."
E["2. {s:190456|Ignore Pain}, чтобы не переполнять ярость."] = "2. {s:190456|Ignore Pain} so rage does not cap."
E["3. {s:1160|Demoralizing Shout}, затем {s:385952|Shield Charge}."] = "3. {s:1160|Demoralizing Shout}, then {s:385952|Shield Charge}."
E["4. {s:435607|Thunder Blast} при 2 зарядах."] = "4. {s:435607|Thunder Blast} at 2 charges."
E["5. {s:23922|Shield Slam} — на откате."] = "5. {s:23922|Shield Slam} on cooldown."
E["Скорость + универсальность"] = "Haste + versatility"
E["Пояс (кузнечное дело)"] = "Waist (blacksmithing)"
E["Спина (портняжное дело)"] = "Back (tailoring)"
