-- GelbergGuide: Druid
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Druid Balance
ns.BASE[102] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Искусность > Скорость > Критический удар > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Чаще берут «Избранника Элуны» (3 из 4), реже «Хранителя рощи».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Держи {s:93402|Sunfire} и {s:8921|Moonfire}; обновляй в последние 30% или в движении.",
            "Не копи кулдауны на мелкие пачки, если они не переполняются. В облик медведя без нужды не уходи. {s:22812|Barkskin} — до урона.",
        } },
        { title = "Начало боя", lines = {
            "{s:190984|Wrath} за 3-4 секунды, {s:8921|Moonfire}, {s:93402|Sunfire}, {s:1233346|Solar Eclipse}, {s:190984|Wrath}, {s:202770|Fury of Elune}, {s:205636|Force of Nature}, {s:102560|Incarnation: Chosen of Elune}, затем {s:78674|Starsurge} / {s:191034|Starfall}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:8921|Moonfire}, {s:93402|Sunfire}.",
            "2. {s:205636|Force of Nature} под {s:194223|Celestial Alignment} или «Затмение», {s:202770|Fury of Elune} вместе с ними.",
            "3. {s:1233346|Solar Eclipse} при 2 зарядах.",
            "4. {s:191034|Starfall} на проки «Звёздного ткача».",
            "5. {s:78674|Starsurge} — главная трата силы Астрала, затем {s:190984|Wrath}.",
        } },
        { title = "Несколько целей («Избранник Элуны»)", lines = {
            "{s:8921|Moonfire} на всех, {s:93402|Sunfire}, {s:102560|Incarnation: Chosen of Elune} вне «Затмения», {s:202770|Fury of Elune}, {s:1233272|Lunar Eclipse} перед переполнением, {s:191034|Starfall}, {s:194153|Starfire}. Заполнитель: {s:190984|Wrath} в «Солнечном затмении» до 3 целей, {s:194153|Starfire} в «Лунном» от 4.",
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
        { label = "Искусность + крит", item = 240898 },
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
        { label = "Запястья (кожевничество)", item = 244576 },
        { label = "Ступни (кожевничество)", item = 244569 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 19, haste = 24, mastery = 26, vers = 3 },
    statWeights = { crit = 0.7, haste = 0.85, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 281215, 273796 }, A = { 270169, 250215, 270164, 270167 }, B = { 250214, 193757, 270168 }, C = { 270161, 270170, 250259, 250224 } } },
    bis = { all = {
        HEAD = 271528,
        NECK = 268265,
        SHOULDER = 271526,
        BACK = 268253,
        CHEST = 271531,
        WRIST = 244576,
        HANDS = 271529,
        WAIST = 268256,
        LEGS = 271527,
        FEET = 244569,
        FINGER1 = 281029,
        FINGER2 = 268249,
        TRINKET1 = 281215,
        TRINKET2 = 270169,
        MAINHAND = 271092,
        OFFHAND = 245769,
    } },
}

-- Druid Feral
ns.BASE[103] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Ловкость > Искусность > Скорость > Критический удар > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Чаще берут «Друида Когтя» (3 из 4), реже «Дикого ловчего».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Ограничение — энергия, а не глобальный кулдаун. Обновляй кровотечения в последние 30%, раньше — теряешь время.",
            "{s:5217|Tiger's Fury} усиливает {s:1822|Rake} и {s:1079|Rip} на всё время действия. {s:1822|Rake} из {s:5215|Prowl} даёт «Удар из засады». {s:274837|Feral Frenzy} — только под {s:5217|Tiger's Fury}.",
        } },
        { title = "Начало боя", lines = {
            "{s:5215|Prowl}, {s:5217|Tiger's Fury} заранее, {s:1822|Rake}, {s:106951|Berserk} с зельем, {s:274837|Feral Frenzy}, {s:1079|Rip}, {s:391528|Convoke the Spirits}, {s:22568|Ferocious Bite}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. Кулдауны: {s:5217|Tiger's Fury}, {s:106951|Berserk}, {s:274837|Feral Frenzy}, {s:391528|Convoke the Spirits} (когда {s:1079|Rip} не спадёт и активны {s:5217|Tiger's Fury} и {s:106951|Berserk}).",
            "2. {s:22568|Ferocious Bite} на прок «Жажды хищника».",
            "3. {s:1079|Rip} на 5 приёмах, если нет или пора обновить; иначе {s:22568|Ferocious Bite} на 5 с 50+ энергии.",
            "4. {s:5221|Shred} на «Внезапную засаду», {s:1822|Rake} при обновлении, затем {s:5221|Shred}.",
        } },
        { title = "Несколько целей", lines = {
            "Вместо {s:1079|Rip} — {s:285381|Primal Wrath} (обновляй ниже 6,5 секунды), {s:1243807|Frantic Frenzy} на откате, {s:213764|Swipe} под {s:106951|Berserk} и на «Ясность мысли». {s:1822|Rake} раскидывай, если целей немного.",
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
        { label = "Крит + скорость", item = 240906 },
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
        { label = "Запястья (кожевничество)", item = 244576 },
        { label = "Ступни (кожевничество)", item = 244569 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 27, haste = 20, mastery = 75, vers = 3 },
    statWeights = { crit = 0.7, haste = 0.85, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 270175, 270173, 281215 }, A = { 270164, 270165, 159617, 273796 }, B = { 250215, 250214, 270166, 250225 }, C = { 250259, 250228, 273797 } } },
    bis = { all = {
        HEAD = 271528,
        NECK = 268265,
        SHOULDER = 271526,
        BACK = 268253,
        CHEST = 271531,
        WRIST = 244576,
        HANDS = 271529,
        WAIST = 268256,
        LEGS = 271527,
        FEET = 244569,
        FINGER1 = 281029,
        FINGER2 = 268249,
        TRINKET1 = 270175,
        TRINKET2 = 281215,
        MAINHAND = 268215,
    } },
}

-- Druid Guardian
ns.BASE[104] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Ловкость > Скорость > Критический удар > Искусность > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Все топ-танки в M+ берут «Избранника Элуны».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Держи хотя бы 1 заряд {s:192081|Ironfur} при физическом уроне. Не трать ярость впустую.",
            "{s:22812|Barkskin} и {s:61336|Survival Instincts} не накладывай друг на друга. {s:22842|Frenzied Regeneration} — чуть до урона, {s:8936|Regrowth} — на прок «Сна Кенария».",
            "{s:117679|Incarnation} и {s:204066|Lunar Beam} — как можно чаще: это и урон, и защита.",
        } },
        { title = "Начало боя", lines = {
            "Облик медведя, {s:22812|Barkskin}, {s:204066|Lunar Beam}, зелье, {s:117679|Incarnation}, {s:77758|Thrash}, {s:33917|Mangle}, {s:192081|Ironfur}, {s:33917|Mangle}, {s:77758|Thrash}.",
        } },
        { title = "Порядок («Избранник Элуны»)", lines = {
            "1. Держи {s:8921|Moonfire}.",
            "2. {s:77758|Thrash} до 3 зарядов, {s:204066|Lunar Beam}.",
            "3. {s:77758|Thrash}, {s:33917|Mangle}.",
            "4. {s:6807|Maul}, если ярости меньше 60 и {s:192081|Ironfur} не нужен.",
            "5. {s:8921|Moonfire} как заполнитель.",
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
        { label = "Крит + скорость", item = 240906 },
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
        { label = "Запястья (кожевничество)", item = 244576 },
        { label = "Ступни (кожевничество)", item = 244569 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 29, haste = 28, mastery = 22, vers = 5 },
    statWeights = { crit = 0.85, haste = 1, mastery = 0.7, vers = 0.4 },
    trinkets = { all = { S = { 270164, 270173, 270175, 270165, 270168 }, A = { 270166, 273796, 273797, 280617, 281215, 250215, 250245 }, B = { 250228, 250214, 159617, 250259 }, C = { 246304, 246305, 246306, 246307, 241340, 250225, 193757 } } },
    bis = { all = {
        HEAD = 271528,
        NECK = 268265,
        SHOULDER = 271526,
        BACK = 268253,
        CHEST = 271531,
        WRIST = 244576,
        HANDS = 271529,
        WAIST = 268256,
        LEGS = 271527,
        FEET = 244569,
        FINGER1 = 281029,
        FINGER2 = 268252,
        TRINKET1 = 281215,
        TRINKET2 = 270175,
        MAINHAND = 268215,
    } },
}

-- Druid Restoration
ns.BASE[105] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Скорость > Искусность > Универсальность > Критический удар" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-лекари берут «Дикого ловчего» и играют с обликом кошки.",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Держи {s:33763|Lifebloom} всегда (обычно на танке), обновляй в последние 4,5 секунды.",
            "Вешай лечение заранее, до урона. Когда спокойно — уходи в кошку и наноси урон.",
        } },
        { title = "Лечение: что важнее", lines = {
            "1. {s:33763|Lifebloom} на танке.",
            "2. {s:145205|Efflorescence} там, где стоит больше союзников.",
            "3. {s:18562|Swiftmend} и {s:48438|Wild Growth} на откате, {s:29166|Innervate} — рано и часто.",
            "4. Перед уроном по группе — {s:774|Rejuvenation}, во время — {s:18562|Swiftmend} и {s:48438|Wild Growth}, потом {s:8936|Regrowth}.",
            "5. Точечно: {s:18562|Swiftmend} + {s:8936|Regrowth} или {s:132158|Nature's Swiftness} + {s:8936|Regrowth}.",
        } },
        { title = "Урон и кулдауны", lines = {
            "Урон: {s:8921|Moonfire} и {s:93402|Sunfire}, затем кошка — {s:1822|Rake} на всех, {s:1079|Rip} на 5 приёмах, {s:22568|Ferocious Bite}. Кончилась энергия — обнови {s:8921|Moonfire} и {s:93402|Sunfire}.",
            "{s:391528|Convoke the Spirits} — примерно раз в минуту. {s:740|Tranquility} — только под большой урон по группе. {s:102342|Ironbark} — танку или тому, кого сильно бьют.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 240155 },  -- Arcanoweave Spellthread
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 244015 },  -- Silvermoon's Alacrity
        { label = "Оружие", item = 243973 },  -- Berserker's Rage
    },
    gems = {
        { label = "Главный камень", item = 240983 },
        { label = "Скорость + искусность", item = 240892 },
        { label = "Искусность + универсальность", item = 240902 },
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
        { label = "Плечи (кожевничество)", item = 244572 },
        { label = "Запястья (кожевничество)", item = 244576 },
        { label = "Ступни (кожевничество)", item = 244569 },
        { label = "Кольцо (ювелирное дело)", item = 240949 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 10, haste = 32, mastery = 44, vers = 7 },
    statWeights = { crit = 0.4, haste = 1, mastery = 0.85, vers = 0.7 },
    trinkets = { all = { S = { 270162 }, A = { 270167, 270164 }, B = { 250214, 280835 }, C = { 270169, 248583, 251792, 273649, 273796, 250215, 250248, 193757, 264507, 250254, 250255 } } },
    bis = { all = {
        HEAD = 271528,
        NECK = 268265,
        SHOULDER = 244572,
        BACK = 268253,
        CHEST = 271531,
        WRIST = 244576,
        HANDS = 271529,
        WAIST = 268256,
        LEGS = 271527,
        FEET = 244569,
        FINGER1 = 281029,
        FINGER2 = 240949,
        TRINKET1 = 270162,
        TRINKET2 = 270167,
        MAINHAND = 271092,
        OFFHAND = 268197,
    } },
}

-- English
E["Интеллект > Искусность > Скорость > Критический удар > Универсальность"] = "Intellect > Mastery > Haste > Critical Strike > Versatility"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["Чаще берут «Избранника Элуны» (3 из 4), реже «Хранителя рощи»."] = "Most take Elune's Chosen (3 of 4), the rest Keeper of the Grove."
E["Главное правило"] = "The main rule"
E["Держи {s:93402|Sunfire} и {s:8921|Moonfire}; обновляй в последние 30% или в движении."] = "Keep {s:93402|Sunfire} and {s:8921|Moonfire} up; refresh in the last 30% or while moving."
E["Не копи кулдауны на мелкие пачки, если они не переполняются. В облик медведя без нужды не уходи. {s:22812|Barkskin} — до урона."] = "Do not hold cooldowns for small packs unless they would cap. Avoid Bear Form unless needed. {s:22812|Barkskin} before damage lands."
E["Начало боя"] = "Opener"
E["{s:190984|Wrath} за 3-4 секунды, {s:8921|Moonfire}, {s:93402|Sunfire}, {s:1233346|Solar Eclipse}, {s:190984|Wrath}, {s:202770|Fury of Elune}, {s:205636|Force of Nature}, {s:102560|Incarnation: Chosen of Elune}, затем {s:78674|Starsurge} / {s:191034|Starfall}."] = "{s:190984|Wrath} 3-4 seconds before the pull, {s:8921|Moonfire}, {s:93402|Sunfire}, {s:1233346|Solar Eclipse}, {s:190984|Wrath}, {s:202770|Fury of Elune}, {s:205636|Force of Nature}, {s:102560|Incarnation: Chosen of Elune}, then {s:78674|Starsurge} / {s:191034|Starfall}."
E["Одна цель: что важнее"] = "Single target priority"
E["2. {s:205636|Force of Nature} под {s:194223|Celestial Alignment} или «Затмение», {s:202770|Fury of Elune} вместе с ними."] = "2. {s:205636|Force of Nature} with {s:194223|Celestial Alignment} or Eclipse, {s:202770|Fury of Elune} together with them."
E["3. {s:1233346|Solar Eclipse} при 2 зарядах."] = "3. {s:1233346|Solar Eclipse} at 2 charges."
E["4. {s:191034|Starfall} на проки «Звёздного ткача»."] = "4. {s:191034|Starfall} on Starweaver procs."
E["5. {s:78674|Starsurge} — главная трата силы Астрала, затем {s:190984|Wrath}."] = "5. {s:78674|Starsurge} as your main Astral Power spender, then {s:190984|Wrath}."
E["Несколько целей («Избранник Элуны»)"] = "Multiple targets (Elune's Chosen)"
E["{s:8921|Moonfire} на всех, {s:93402|Sunfire}, {s:102560|Incarnation: Chosen of Elune} вне «Затмения», {s:202770|Fury of Elune}, {s:1233272|Lunar Eclipse} перед переполнением, {s:191034|Starfall}, {s:194153|Starfire}. Заполнитель: {s:190984|Wrath} в «Солнечном затмении» до 3 целей, {s:194153|Starfire} в «Лунном» от 4."] = "{s:8921|Moonfire} on everything, {s:93402|Sunfire}, {s:102560|Incarnation: Chosen of Elune} outside Eclipse, {s:202770|Fury of Elune}, {s:1233272|Lunar Eclipse} before capping, {s:191034|Starfall}, {s:194153|Starfire}. Filler: {s:190984|Wrath} in Solar Eclipse up to 3 targets, {s:194153|Starfire} in Lunar on 4+."
E["Голова"] = "Head"
E["Плечи"] = "Shoulders"
E["Грудь"] = "Chest"
E["Ноги"] = "Legs"
E["Ступни"] = "Feet"
E["Кольца"] = "Rings"
E["Оружие"] = "Weapon"
E["Главный камень"] = "Main gem"
E["Крит + искусность"] = "Crit + mastery"
E["Искусность + крит"] = "Mastery + crit"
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
E["murlok.io: топ-50 M+, сезон 2"] = "murlok.io: top 50 M+, season 2"
E["Ловкость > Искусность > Скорость > Критический удар > Универсальность"] = "Agility > Mastery > Haste > Critical Strike > Versatility"
E["Чаще берут «Друида Когтя» (3 из 4), реже «Дикого ловчего»."] = "Most take Druid of the Claw (3 of 4), the rest Wildstalker."
E["Ограничение — энергия, а не глобальный кулдаун. Обновляй кровотечения в последние 30%, раньше — теряешь время."] = "Energy is your limit, not the global cooldown. Refresh bleeds in the last 30%; earlier wastes duration."
E["{s:5217|Tiger's Fury} усиливает {s:1822|Rake} и {s:1079|Rip} на всё время действия. {s:1822|Rake} из {s:5215|Prowl} даёт «Удар из засады». {s:274837|Feral Frenzy} — только под {s:5217|Tiger's Fury}."] = "{s:5217|Tiger's Fury} snapshots {s:1822|Rake} and {s:1079|Rip}. {s:1822|Rake} from {s:5215|Prowl} gets Pouncing Strikes. {s:274837|Feral Frenzy} only during {s:5217|Tiger's Fury}."
E["{s:5215|Prowl}, {s:5217|Tiger's Fury} заранее, {s:1822|Rake}, {s:106951|Berserk} с зельем, {s:274837|Feral Frenzy}, {s:1079|Rip}, {s:391528|Convoke the Spirits}, {s:22568|Ferocious Bite}."] = "{s:5215|Prowl}, {s:5217|Tiger's Fury} before the pull, {s:1822|Rake}, {s:106951|Berserk} with potion, {s:274837|Feral Frenzy}, {s:1079|Rip}, {s:391528|Convoke the Spirits}, {s:22568|Ferocious Bite}."
E["1. Кулдауны: {s:5217|Tiger's Fury}, {s:106951|Berserk}, {s:274837|Feral Frenzy}, {s:391528|Convoke the Spirits} (когда {s:1079|Rip} не спадёт и активны {s:5217|Tiger's Fury} и {s:106951|Berserk})."] = "1. Cooldowns: {s:5217|Tiger's Fury}, {s:106951|Berserk}, {s:274837|Feral Frenzy}, {s:391528|Convoke the Spirits} (when {s:1079|Rip} will not expire and {s:5217|Tiger's Fury} and {s:106951|Berserk} are active)."
E["2. {s:22568|Ferocious Bite} на прок «Жажды хищника»."] = "2. {s:22568|Ferocious Bite} on an Apex Predator's Craving proc."
E["3. {s:1079|Rip} на 5 приёмах, если нет или пора обновить; иначе {s:22568|Ferocious Bite} на 5 с 50+ энергии."] = "3. {s:1079|Rip} at 5 combo points if missing or due; otherwise {s:22568|Ferocious Bite} at 5 with 50+ energy."
E["4. {s:5221|Shred} на «Внезапную засаду», {s:1822|Rake} при обновлении, затем {s:5221|Shred}."] = "4. {s:5221|Shred} on Sudden Ambush, {s:1822|Rake} when due, then {s:5221|Shred}."
E["Несколько целей"] = "Multiple targets"
E["Вместо {s:1079|Rip} — {s:285381|Primal Wrath} (обновляй ниже 6,5 секунды), {s:1243807|Frantic Frenzy} на откате, {s:213764|Swipe} под {s:106951|Berserk} и на «Ясность мысли». {s:1822|Rake} раскидывай, если целей немного."] = "Use {s:285381|Primal Wrath} instead of {s:1079|Rip} (refresh below 6.5 seconds), {s:1243807|Frantic Frenzy} on cooldown, {s:213764|Swipe} during {s:106951|Berserk} and on Clearcasting. Spread {s:1822|Rake} when there are few targets."
E["Искусность + скорость"] = "Mastery + haste"
E["Крит + скорость"] = "Crit + haste"
E["Ловкость > Скорость > Критический удар > Искусность > Универсальность"] = "Agility > Haste > Critical Strike > Mastery > Versatility"
E["Все топ-танки в M+ берут «Избранника Элуны»."] = "Every top M+ tank takes Elune's Chosen."
E["Держи хотя бы 1 заряд {s:192081|Ironfur} при физическом уроне. Не трать ярость впустую."] = "Keep at least 1 {s:192081|Ironfur} stack up while taking physical damage. Do not let rage cap."
E["{s:22812|Barkskin} и {s:61336|Survival Instincts} не накладывай друг на друга. {s:22842|Frenzied Regeneration} — чуть до урона, {s:8936|Regrowth} — на прок «Сна Кенария»."] = "Do not overlap {s:22812|Barkskin} and {s:61336|Survival Instincts}. {s:22842|Frenzied Regeneration} slightly before damage, {s:8936|Regrowth} on Dream of Cenarius procs."
E["{s:117679|Incarnation} и {s:204066|Lunar Beam} — как можно чаще: это и урон, и защита."] = "Use {s:117679|Incarnation} and {s:204066|Lunar Beam} as much as possible: they are both damage and defence."
E["Облик медведя, {s:22812|Barkskin}, {s:204066|Lunar Beam}, зелье, {s:117679|Incarnation}, {s:77758|Thrash}, {s:33917|Mangle}, {s:192081|Ironfur}, {s:33917|Mangle}, {s:77758|Thrash}."] = "Bear Form, {s:22812|Barkskin}, {s:204066|Lunar Beam}, potion, {s:117679|Incarnation}, {s:77758|Thrash}, {s:33917|Mangle}, {s:192081|Ironfur}, {s:33917|Mangle}, {s:77758|Thrash}."
E["Порядок («Избранник Элуны»)"] = "Priority (Elune's Chosen)"
E["1. Держи {s:8921|Moonfire}."] = "1. Keep {s:8921|Moonfire} up."
E["2. {s:77758|Thrash} до 3 зарядов, {s:204066|Lunar Beam}."] = "2. {s:77758|Thrash} to 3 stacks, {s:204066|Lunar Beam}."
E["4. {s:6807|Maul}, если ярости меньше 60 и {s:192081|Ironfur} не нужен."] = "4. {s:6807|Maul} if you have less than 60 rage and do not need {s:192081|Ironfur}."
E["5. {s:8921|Moonfire} как заполнитель."] = "5. {s:8921|Moonfire} as filler."
E["Скорость + крит"] = "Haste + crit"
E["Интеллект > Скорость > Искусность > Универсальность > Критический удар"] = "Intellect > Haste > Mastery > Versatility > Critical Strike"
E["Почти все топ-лекари берут «Дикого ловчего» и играют с обликом кошки."] = "Almost every top healer takes Wildstalker and weaves Cat Form."
E["Держи {s:33763|Lifebloom} всегда (обычно на танке), обновляй в последние 4,5 секунды."] = "Keep {s:33763|Lifebloom} up at all times (usually on the tank), refresh in its last 4.5 seconds."
E["Вешай лечение заранее, до урона. Когда спокойно — уходи в кошку и наноси урон."] = "Pre-apply HoTs before damage lands. When things are calm, go Cat Form and deal damage."
E["Лечение: что важнее"] = "Healing priority"
E["1. {s:33763|Lifebloom} на танке."] = "1. {s:33763|Lifebloom} on the tank."
E["2. {s:145205|Efflorescence} там, где стоит больше союзников."] = "2. {s:145205|Efflorescence} under the most allies."
E["3. {s:18562|Swiftmend} и {s:48438|Wild Growth} на откате, {s:29166|Innervate} — рано и часто."] = "3. {s:18562|Swiftmend} and {s:48438|Wild Growth} on cooldown, {s:29166|Innervate} early and often."
E["4. Перед уроном по группе — {s:774|Rejuvenation}, во время — {s:18562|Swiftmend} и {s:48438|Wild Growth}, потом {s:8936|Regrowth}."] = "4. Before group damage use {s:774|Rejuvenation}, during it {s:18562|Swiftmend} and {s:48438|Wild Growth}, then {s:8936|Regrowth}."
E["5. Точечно: {s:18562|Swiftmend} + {s:8936|Regrowth} или {s:132158|Nature's Swiftness} + {s:8936|Regrowth}."] = "5. Spot healing: {s:18562|Swiftmend} + {s:8936|Regrowth} or {s:132158|Nature's Swiftness} + {s:8936|Regrowth}."
E["Урон и кулдауны"] = "Damage and cooldowns"
E["Урон: {s:8921|Moonfire} и {s:93402|Sunfire}, затем кошка — {s:1822|Rake} на всех, {s:1079|Rip} на 5 приёмах, {s:22568|Ferocious Bite}. Кончилась энергия — обнови {s:8921|Moonfire} и {s:93402|Sunfire}."] = "Damage: {s:8921|Moonfire} and {s:93402|Sunfire}, then Cat Form - {s:1822|Rake} on everything, {s:1079|Rip} at 5 combo points, {s:22568|Ferocious Bite}. Out of energy - refresh {s:8921|Moonfire} and {s:93402|Sunfire}."
E["{s:391528|Convoke the Spirits} — примерно раз в минуту. {s:740|Tranquility} — только под большой урон по группе. {s:102342|Ironbark} — танку или тому, кого сильно бьют."] = "{s:391528|Convoke the Spirits} about once a minute. {s:740|Tranquility} only for big group damage. {s:102342|Ironbark} on the tank or whoever takes big hits."
E["Скорость + искусность"] = "Haste + mastery"
E["Искусность + универсальность"] = "Mastery + versatility"
E["Зелье маны"] = "Mana potion"
E["Плечи (кожевничество)"] = "Shoulders (leatherworking)"
E["Кольцо (ювелирное дело)"] = "Ring (jewelcrafting)"
