-- GelbergGuide: DemonHunter
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Demon Hunter Havoc
ns.BASE[577] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Ловкость > Критический удар > Искусность > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-игроки в M+ берут «Алдрачийского разорителя».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Ярость тратится на {s:162794|Chaos Strike} и {s:188499|Blade Dance}; в облике демона они становятся {s:201427|Annihilation} и {s:210152|Death Sweep}.",
            "{s:258860|Essence Break} — на откате. Если до {s:198013|Eye Beam} меньше 10 секунд, лучше подождать и нажать его перед {s:191427|Metamorphosis}.",
            "{s:185123|Throw Glaive} сам не жми — его заряды тратит «Кричащая жестокость». {s:198793|Vengeful Retreat} можно совмещать с другими способностями.",
        } },
        { title = "Начало боя", lines = {
            "{s:258920|Immolation Aura} за секунду до пулла, {s:370965|The Hunt}, зелье и аксессуар, {s:442294|Reaver's Glaive}, {s:198013|Eye Beam}, {s:258860|Essence Break}, {s:210152|Death Sweep}, {s:201427|Annihilation}, {s:210152|Death Sweep}, {s:198793|Vengeful Retreat} и {s:191427|Metamorphosis}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:370965|The Hunt}, если {s:442294|Reaver's Glaive} не готов; {s:442294|Reaver's Glaive}.",
            "2. {s:258860|Essence Break}, {s:198793|Vengeful Retreat} вместе с {s:198013|Eye Beam}.",
            "3. {s:210152|Death Sweep}, {s:191427|Metamorphosis}, {s:201427|Annihilation}.",
            "4. {s:188499|Blade Dance}, {s:162794|Chaos Strike}.",
            "5. {s:258920|Immolation Aura}, {s:232893|Felblade}.",
        } },
        { title = "Несколько целей", lines = {
            "{s:258920|Immolation Aura} первым при 2 зарядах. {s:210152|Death Sweep} — главный удар по площади в облике демона.",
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
        { label = "Крит + искусность", item = 240908 },
        { label = "Искусность + крит", item = 240898 },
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
        { label = "Запястья (кожевничество)", item = 244576 },
        { label = "Ступни (кожевничество)", item = 244569 },
        { label = "Левая рука (кузнечное дело)", item = 237840 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 35, haste = 17, mastery = 77, vers = 2 },
    statWeights = { crit = 1, haste = 0.7, mastery = 0.85, vers = 0.4 },
    trinkets = { all = { S = { 270173 }, A = { 270175, 270168, 281215 }, B = { 270166, 270165 }, C = { 270164, 250225, 250462, 250214, 159617, 273796, 158374, 250228, 246304, 193757 } } },
    bis = { all = {
        HEAD = 271537,
        NECK = 268265,
        SHOULDER = 271535,
        BACK = 268253,
        CHEST = 271540,
        WRIST = 244576,
        HANDS = 271538,
        WAIST = 268256,
        LEGS = 271536,
        FEET = 244569,
        FINGER1 = 281029,
        FINGER2 = 268252,
        TRINKET1 = 270173,
        TRINKET2 = 281215,
        MAINHAND = 268209,
        OFFHAND = 237840,
    } },
}

-- Demon Hunter Vengeance
ns.BASE[581] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Ловкость > Скорость > Критический удар > Искусность > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-танки берут «Аннигилятора».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Стой рядом с врагами: защита держится на ресурсах, которые ты набираешь ударами.",
            "{s:258920|Immolation Aura} и {s:204596|Sigil of Flame} — на откате. {s:204021|Fiery Brand} и {s:162264|Metamorphosis} — и урон, и защита, жми как можно чаще. {s:203720|Demon Spikes} — когда их нет.",
        } },
        { title = "Начало боя («Аннигилятор»)", lines = {
            "{s:258920|Immolation Aura} заранее, {s:390163|Sigil of Spite}, {s:204021|Fiery Brand}, {s:263642|Fracture} до 4 душ, {s:247454|Spirit Bomb}, {s:162264|Metamorphosis}, {s:263642|Fracture}, {s:247454|Spirit Bomb}.",
        } },
        { title = "Порядок («Аннигилятор»)", lines = {
            "1. {s:204021|Fiery Brand} при 3 зарядах «Пустотного падения» и готовом {s:162264|Metamorphosis}, или перед 2 зарядами.",
            "2. {s:162264|Metamorphosis} при 0-1 заряде «Пустотного падения».",
            "3. При 3 зарядах «Пустотного падения»: {s:247454|Spirit Bomb} на 6 душах или {s:228477|Soul Cleave} на 3.",
            "4. {s:263642|Fracture} перед 2 зарядами, {s:258920|Immolation Aura}, {s:207407|Soul Carver}, {s:390163|Sigil of Spite}.",
            "5. {s:228477|Soul Cleave} на 3 душах, {s:212084|Fel Devastation} под {s:204021|Fiery Brand}, {s:204596|Sigil of Flame}, {s:263642|Fracture}, {s:232893|Felblade}.",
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
        { label = "Крит + универсальность", item = 240910 },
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
        { label = "Левая рука (кузнечное дело)", item = 237840 },
        { label = "Кольцо (ювелирное дело)", item = 240949 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 26, haste = 28, mastery = 69, vers = 7 },
    statWeights = { crit = 0.85, haste = 1, mastery = 0.7, vers = 0.4 },
    trinkets = { all = { S = { 281215, 270175, 270173, 280617 }, A = { 270164, 270165, 270168, 250245, 250228 }, B = { 159617, 250225, 250215, 273796, 273797, 270166, 250462, 246304, 250244, 270174 }, C = { 270160, 250243, 193757, 158374, 250214, 250259, 246307, 241340 } } },
    bis = { all = {
        HEAD = 271537,
        NECK = 268265,
        SHOULDER = 271535,
        BACK = 271532,
        CHEST = 271540,
        WRIST = 244576,
        HANDS = 271538,
        WAIST = 271534,
        LEGS = 271536,
        FEET = 268247,
        FINGER1 = 281029,
        FINGER2 = 240949,
        TRINKET1 = 281215,
        TRINKET2 = 270173,
        MAINHAND = 268209,
        OFFHAND = 237840,
    } },
}

-- Demon Hunter Devourer
ns.BASE[1480] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Искусность > Скорость > Критический удар > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Чаще берут «Опалённого Бездной» (2 из 3), реже «Аннигилятора».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Осколки душ дают ярость и открывают {s:471306|Void Metamorphosis}. Собирай их, пробегая по ним, или {s:1226019|Reap}.",
            "{s:473728|Void Ray} вне {s:471306|Void Metamorphosis} стоит 100 ярости, внутри — на откате. Канал доводи до конца. В {s:471306|Void Metamorphosis} жми {s:1221167|Collapsing Star} как можно чаще.",
            "{s:1226033|Eradicate} делает следующий {s:1226019|Reap} / {s:1245453|Cull} ударом по конусу — на одной цели он не нужен.",
        } },
        { title = "Вне «Пустотного облика»", lines = {
            "1. {s:473662|Consume} с «Выбросом душ», {s:1226019|Reap} на 4+ душах.",
            "2. {s:1241937|Soul Immolation}, если не активно, {s:1245412|Voidblade}.",
            "3. {s:471306|Void Metamorphosis}, {s:1239519|Hungering Slash}.",
            "4. {s:473728|Void Ray}, затем {s:473662|Consume}.",
        } },
        { title = "В «Пустотном облике»", lines = {
            "{s:473662|Consume} с «Выбросом душ», {s:1245453|Cull} на 4+ душах, {s:473728|Void Ray}, {s:1221167|Collapsing Star}, {s:1217610|Devour}. На выходе — {s:1241937|Soul Immolation}.",
        } },
        { title = "Несколько целей", lines = {
            "{s:1226033|Eradicate} на 8-10 душах. {s:1226019|Reap} / {s:1245453|Cull} можно для урона, если не крадёшь души у следующего {s:1226033|Eradicate}.",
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
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 21, haste = 23, mastery = 39, vers = 2 },
    statWeights = { crit = 0.7, haste = 0.85, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 270164, 281215 }, A = { 250215, 270167, 273796, 270161, 193757, 250224, 270169 }, B = { 251792, 250259, 273649, 270170, 270168 }, C = { 251785, 251783, 273794, 246304, 251786 } } },
    bis = { all = {
        HEAD = 271537,
        NECK = 268265,
        SHOULDER = 271535,
        BACK = 268253,
        CHEST = 271540,
        WRIST = 244576,
        HANDS = 271538,
        WAIST = 268256,
        LEGS = 271536,
        FEET = 244569,
        FINGER1 = 281029,
        FINGER2 = 268249,
        TRINKET1 = 281215,
        TRINKET2 = 270164,
        MAINHAND = 271092,
        OFFHAND = 268211,
    } },
}

-- English
E["Ловкость > Критический удар > Искусность > Скорость > Универсальность"] = "Agility > Critical Strike > Mastery > Haste > Versatility"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["Почти все топ-игроки в M+ берут «Алдрачийского разорителя»."] = "Almost every top M+ player takes Aldrachi Reaver."
E["Главное правило"] = "The main rule"
E["Ярость тратится на {s:162794|Chaos Strike} и {s:188499|Blade Dance}; в облике демона они становятся {s:201427|Annihilation} и {s:210152|Death Sweep}."] = "Spend Fury on {s:162794|Chaos Strike} and {s:188499|Blade Dance}; in demon form they become {s:201427|Annihilation} and {s:210152|Death Sweep}."
E["{s:258860|Essence Break} — на откате. Если до {s:198013|Eye Beam} меньше 10 секунд, лучше подождать и нажать его перед {s:191427|Metamorphosis}."] = "{s:258860|Essence Break} on cooldown. If {s:198013|Eye Beam} is less than 10 seconds away, wait and cast it before {s:191427|Metamorphosis}."
E["{s:185123|Throw Glaive} сам не жми — его заряды тратит «Кричащая жестокость». {s:198793|Vengeful Retreat} можно совмещать с другими способностями."] = "Do not press {s:185123|Throw Glaive} yourself - Screaming Brutality spends its charges. {s:198793|Vengeful Retreat} can be paired with other casts."
E["Начало боя"] = "Opener"
E["{s:258920|Immolation Aura} за секунду до пулла, {s:370965|The Hunt}, зелье и аксессуар, {s:442294|Reaver's Glaive}, {s:198013|Eye Beam}, {s:258860|Essence Break}, {s:210152|Death Sweep}, {s:201427|Annihilation}, {s:210152|Death Sweep}, {s:198793|Vengeful Retreat} и {s:191427|Metamorphosis}."] = "{s:258920|Immolation Aura} a second before the pull, {s:370965|The Hunt}, potion and trinket, {s:442294|Reaver's Glaive}, {s:198013|Eye Beam}, {s:258860|Essence Break}, {s:210152|Death Sweep}, {s:201427|Annihilation}, {s:210152|Death Sweep}, {s:198793|Vengeful Retreat} and {s:191427|Metamorphosis}."
E["Одна цель: что важнее"] = "Single target priority"
E["1. {s:370965|The Hunt}, если {s:442294|Reaver's Glaive} не готов; {s:442294|Reaver's Glaive}."] = "1. {s:370965|The Hunt} if {s:442294|Reaver's Glaive} is not ready; {s:442294|Reaver's Glaive}."
E["2. {s:258860|Essence Break}, {s:198793|Vengeful Retreat} вместе с {s:198013|Eye Beam}."] = "2. {s:258860|Essence Break}, {s:198793|Vengeful Retreat} together with {s:198013|Eye Beam}."
E["Несколько целей"] = "Multiple targets"
E["{s:258920|Immolation Aura} первым при 2 зарядах. {s:210152|Death Sweep} — главный удар по площади в облике демона."] = "{s:258920|Immolation Aura} first at 2 charges. {s:210152|Death Sweep} is your main AoE hit in demon form."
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
E["Левая рука (кузнечное дело)"] = "Off hand (blacksmithing)"
E["murlok.io: топ-50 M+, сезон 2"] = "murlok.io: top 50 M+, season 2"
E["Ловкость > Скорость > Критический удар > Искусность > Универсальность"] = "Agility > Haste > Critical Strike > Mastery > Versatility"
E["Почти все топ-танки берут «Аннигилятора»."] = "Almost every top tank takes Annihilator."
E["Стой рядом с врагами: защита держится на ресурсах, которые ты набираешь ударами."] = "Stay close to enemies: your defence depends on resources you build by hitting them."
E["{s:258920|Immolation Aura} и {s:204596|Sigil of Flame} — на откате. {s:204021|Fiery Brand} и {s:162264|Metamorphosis} — и урон, и защита, жми как можно чаще. {s:203720|Demon Spikes} — когда их нет."] = "{s:258920|Immolation Aura} and {s:204596|Sigil of Flame} on cooldown. {s:204021|Fiery Brand} and {s:162264|Metamorphosis} are both damage and defence - use them as often as possible. {s:203720|Demon Spikes} when they are not available."
E["Начало боя («Аннигилятор»)"] = "Opener (Annihilator)"
E["{s:258920|Immolation Aura} заранее, {s:390163|Sigil of Spite}, {s:204021|Fiery Brand}, {s:263642|Fracture} до 4 душ, {s:247454|Spirit Bomb}, {s:162264|Metamorphosis}, {s:263642|Fracture}, {s:247454|Spirit Bomb}."] = "{s:258920|Immolation Aura} in advance, {s:390163|Sigil of Spite}, {s:204021|Fiery Brand}, {s:263642|Fracture} to 4 souls, {s:247454|Spirit Bomb}, {s:162264|Metamorphosis}, {s:263642|Fracture}, {s:247454|Spirit Bomb}."
E["Порядок («Аннигилятор»)"] = "Priority (Annihilator)"
E["1. {s:204021|Fiery Brand} при 3 зарядах «Пустотного падения» и готовом {s:162264|Metamorphosis}, или перед 2 зарядами."] = "1. {s:204021|Fiery Brand} with 3 Voidfall stacks and {s:162264|Metamorphosis} ready, or before 2 charges."
E["2. {s:162264|Metamorphosis} при 0-1 заряде «Пустотного падения»."] = "2. {s:162264|Metamorphosis} at 0-1 Voidfall stacks."
E["3. При 3 зарядах «Пустотного падения»: {s:247454|Spirit Bomb} на 6 душах или {s:228477|Soul Cleave} на 3."] = "3. At 3 Voidfall stacks: {s:247454|Spirit Bomb} at 6 souls or {s:228477|Soul Cleave} at 3."
E["4. {s:263642|Fracture} перед 2 зарядами, {s:258920|Immolation Aura}, {s:207407|Soul Carver}, {s:390163|Sigil of Spite}."] = "4. {s:263642|Fracture} before 2 charges, {s:258920|Immolation Aura}, {s:207407|Soul Carver}, {s:390163|Sigil of Spite}."
E["5. {s:228477|Soul Cleave} на 3 душах, {s:212084|Fel Devastation} под {s:204021|Fiery Brand}, {s:204596|Sigil of Flame}, {s:263642|Fracture}, {s:232893|Felblade}."] = "5. {s:228477|Soul Cleave} at 3 souls, {s:212084|Fel Devastation} during {s:204021|Fiery Brand}, {s:204596|Sigil of Flame}, {s:263642|Fracture}, {s:232893|Felblade}."
E["Скорость + крит"] = "Haste + crit"
E["Крит + универсальность"] = "Crit + versatility"
E["Кольцо (ювелирное дело)"] = "Ring (jewelcrafting)"
E["Интеллект > Искусность > Скорость > Критический удар > Универсальность"] = "Intellect > Mastery > Haste > Critical Strike > Versatility"
E["Чаще берут «Опалённого Бездной» (2 из 3), реже «Аннигилятора»."] = "Most take Void-Scarred (2 of 3), the rest Annihilator."
E["Осколки душ дают ярость и открывают {s:471306|Void Metamorphosis}. Собирай их, пробегая по ним, или {s:1226019|Reap}."] = "Soul Fragments give Fury and unlock {s:471306|Void Metamorphosis}. Collect them by running over them or with {s:1226019|Reap}."
E["{s:473728|Void Ray} вне {s:471306|Void Metamorphosis} стоит 100 ярости, внутри — на откате. Канал доводи до конца. В {s:471306|Void Metamorphosis} жми {s:1221167|Collapsing Star} как можно чаще."] = "{s:473728|Void Ray} costs 100 Fury outside {s:471306|Void Metamorphosis} and has a cooldown inside it. Always finish the channel. Inside {s:471306|Void Metamorphosis} cast {s:1221167|Collapsing Star} as often as you can."
E["{s:1226033|Eradicate} делает следующий {s:1226019|Reap} / {s:1245453|Cull} ударом по конусу — на одной цели он не нужен."] = "{s:1226033|Eradicate} turns your next {s:1226019|Reap} / {s:1245453|Cull} into a frontal cone - it does nothing on single target."
E["Вне «Пустотного облика»"] = "Outside Void Metamorphosis"
E["1. {s:473662|Consume} с «Выбросом душ», {s:1226019|Reap} на 4+ душах."] = "1. {s:473662|Consume} with Soulburst, {s:1226019|Reap} at 4+ souls."
E["2. {s:1241937|Soul Immolation}, если не активно, {s:1245412|Voidblade}."] = "2. {s:1241937|Soul Immolation} if not active, {s:1245412|Voidblade}."
E["4. {s:473728|Void Ray}, затем {s:473662|Consume}."] = "4. {s:473728|Void Ray}, then {s:473662|Consume}."
E["В «Пустотном облике»"] = "Inside Void Metamorphosis"
E["{s:473662|Consume} с «Выбросом душ», {s:1245453|Cull} на 4+ душах, {s:473728|Void Ray}, {s:1221167|Collapsing Star}, {s:1217610|Devour}. На выходе — {s:1241937|Soul Immolation}."] = "{s:473662|Consume} with Soulburst, {s:1245453|Cull} at 4+ souls, {s:473728|Void Ray}, {s:1221167|Collapsing Star}, {s:1217610|Devour}. As you leave it, {s:1241937|Soul Immolation}."
E["{s:1226033|Eradicate} на 8-10 душах. {s:1226019|Reap} / {s:1245453|Cull} можно для урона, если не крадёшь души у следующего {s:1226033|Eradicate}."] = "{s:1226033|Eradicate} at 8-10 souls. {s:1226019|Reap} / {s:1245453|Cull} are fine for extra damage if they do not steal souls from the next {s:1226033|Eradicate}."
