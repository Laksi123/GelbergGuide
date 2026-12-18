-- GelbergGuide: Evoker
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Evoker Devastation
ns.BASE[1467] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Критический удар > Искусность > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-игроки в M+ берут «Командира чешуи».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "{s:357208|Fire Breath} и {s:359073|Eternity Surge} — на откате, лучше под {s:375087|Dragonrage}. {s:375087|Dragonrage} и {s:357210|Deep Breath} — тоже на откате.",
            "Сущность до 3 целей трать на {s:356995|Disintegrate}, от 4 кучных — на {s:357211|Pyre}. Заполнители: {s:1265867|Azure Sweep} по проку, {s:361469|Living Flame} на 1-2 целях, {s:362969|Azure Strike} на 3+.",
            "{s:358267|Hover} вне глобального кулдауна, но мешает касту во время анимации — жми сразу после мгновенного заклинания.",
        } },
        { title = "Начало боя", lines = {
            "{s:358267|Hover} дважды и {s:361469|Living Flame} заранее, {s:357210|Deep Breath}, {s:375087|Dragonrage} с зельем, {s:370553|Tip the Scales} и аксессуар, {s:359073|Eternity Surge}, {s:357208|Fire Breath} (1-я ступень), {s:356995|Disintegrate} пока есть сущность.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:357210|Deep Breath}, {s:375087|Dragonrage}.",
            "2. {s:357208|Fire Breath} на 1-й ступени, {s:359073|Eternity Surge} на 1-й ступени.",
            "3. Сущность и «Прилив сущности» — в {s:356995|Disintegrate} цепочкой.",
            "4. {s:1265867|Azure Sweep} с зарядом, иначе {s:361469|Living Flame}.",
        } },
        { title = "Несколько целей", lines = {
            "{s:436335|Mass Disintegrate} важнее {s:357211|Pyre} — по двум разным целям. {s:357211|Pyre} от 4 целей, {s:356995|Disintegrate} — до 3. Ступень {s:359073|Eternity Surge} — по числу врагов.",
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
        { label = "Крит + скорость", item = 240906 },
        { label = "Крит + искусность", item = 240908 },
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
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 28, haste = 17, mastery = 48, vers = 3 },
    statWeights = { crit = 1, haste = 0.7, mastery = 0.85, vers = 0.4 },
    trinkets = { all = { S = { 281215, 270164, 270167, 273796 }, A = { 250214, 270170, 250215, 250224, 270169 }, B = { 273649, 193757, 250259, 251792 }, C = { 270161, 270168, 273794, 274493 } } },
    bis = { all = {
        HEAD = 271501,
        NECK = 268265,
        SHOULDER = 271499,
        BACK = 239656,
        CHEST = 271504,
        WRIST = 244584,
        HANDS = 271502,
        WAIST = 244581,
        LEGS = 271500,
        FEET = 268258,
        FINGER1 = 281029,
        FINGER2 = 268252,
        TRINKET1 = 281215,
        TRINKET2 = 270164,
        MAINHAND = 271092,
        OFFHAND = 245769,
    } },
}

-- Evoker Preservation
ns.BASE[1468] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Скорость > Критический удар > Искусность > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-лекари берут «Формирователя пламени».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Держи {s:366155|Reversion} на группе, двойной — на важных целях. Сначала готовься, потом лечи, когда урон пришёл.",
            "{s:364343|Echo} копирует сильные заклинания — разгоняй его перед известным уроном.",
        } },
        { title = "Лечение: что важнее", lines = {
            "1. {s:366155|Reversion} на всех; {s:373861|Temporal Anomaly} в {s:366155|Reversion} на танке — самый простой старт. {s:357208|Fire Breath} на врагах на максимальной ступени.",
            "2. {s:355936|Dream Breath} — прямо перед уроном или на первом тике.",
            "3. Ответ на урон: {s:360995|Verdant Embrace} для одного, {s:355913|Emerald Blossom} для группы, {s:444088|Consume Flame} — мгновенно добрать.",
            "4. «Прилив сущности» трать сначала на {s:355913|Emerald Blossom}.",
            "5. После {s:364343|Echo}: {s:355936|Dream Breath}, {s:1256577|Merithra's Blessing} после большого удара или {s:360995|Verdant Embrace}.",
        } },
        { title = "Кулдауны и урон", lines = {
            "{s:370537|Stasis} и {s:370553|Tip the Scales} — короткие, {s:359816|Dream Flight} — средний, {s:363534|Rewind} — после сильного урона, не раньше. Защита: {s:363916|Obsidian Scales}, {s:357170|Time Dilation}.",
            "Свободные глобалы — в урон: {s:357208|Fire Breath}, {s:357210|Deep Breath}, {s:356995|Disintegrate}, {s:361469|Living Flame}.",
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
        { label = "Настой (замена)", item = 241326 },
        { label = "Боевое зелье", item = 241308 },
        { label = "Боевое зелье (замена)", item = 241288 },
        { label = "Зелье здоровья", item = 271884 },
        { label = "Зелье маны", item = 241300 },
        { label = "Масло для оружия", item = 243734 },
        { label = "Руна усиления", item = 259085 },
    },
    crafts = {
        { label = "Запястья (кожевничество)", item = 244584 },
        { label = "Пояс (кожевничество)", item = 244581 },
        { label = "Кольцо (ювелирное дело)", item = 240949 },
        { label = "Спина (портняжное дело)", item = 239656 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 23, haste = 23, mastery = 44, vers = 11 },
    statWeights = { crit = 0.85, haste = 1, mastery = 0.7, vers = 0.4 },
    trinkets = { all = { S = { 270162 }, A = { 270164, 270167, 250214, 281215, 280835, 270171 }, B = { 248583, 251792, 250215, 273796, 264507, 270169, 273649, 250248, 193757, 250254, 250255, 249343 }, C = { 251788, 251789 } } },
    bis = { all = {
        HEAD = 271501,
        NECK = 268265,
        SHOULDER = 271499,
        BACK = 239656,
        CHEST = 271504,
        WRIST = 244584,
        HANDS = 271502,
        WAIST = 244581,
        LEGS = 271500,
        FEET = 268258,
        FINGER1 = 240949,
        FINGER2 = 268266,
        TRINKET1 = 270162,
        TRINKET2 = 270171,
        MAINHAND = 271092,
        OFFHAND = 245769,
    } },
}

-- Evoker Augmentation
ns.BASE[1473] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Искусность > Критический удар > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Чаще берут «Хранителя времени» (3 из 4), реже «Командира чешуи».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "{s:395152|Ebon Might} — главный источник урона: держи его на союзниках, обновляй за 4 секунды до конца. {s:395160|Eruption} продлевает его — трать сущность во время баффа.",
            "{s:403631|Breath of Eons} — на откате, совмещай с кулдаунами союзников.",
        } },
        { title = "Начало боя", lines = {
            "{s:360827|Blistering Scales} на танке, {s:361469|Living Flame} заранее, {s:409311|Prescience} дважды, {s:395152|Ebon Might}, {s:403631|Breath of Eons}, аксессуар и зелье, {s:370553|Tip the Scales} + {s:357208|Fire Breath}, {s:396286|Upheaval}, {s:404977|Time Skip}, ещё {s:409311|Prescience}, {s:395160|Eruption}.",
        } },
        { title = "Что важнее", lines = {
            "1. Держи {s:409311|Prescience} на выбранных бойцах.",
            "2. Обнови {s:395152|Ebon Might} за 4 секунды до конца.",
            "3. {s:357208|Fire Breath} на 1-й ступени, {s:396286|Upheaval} по всем врагам.",
            "4. {s:395160|Eruption} под {s:395152|Ebon Might}, затем {s:361469|Living Flame} для сущности.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 240133 },  -- Sunfire Silk Spellthread
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 243959 },  -- Zul'jin's Mastery
        { label = "Оружие", item = 244031 },  -- Arcane Mastery
    },
    gems = {
        { label = "Главный камень", item = 240983 },
        { label = "Искусность + крит", item = 240898 },
        { label = "Крит + искусность", item = 240908 },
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
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 22, haste = 12, mastery = 12, vers = 2 },
    statWeights = { crit = 0.85, haste = 0.7, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 270168, 281215, 250224, 270164, 270167, 270161 }, A = { 270169, 249346, 270170, 250215, 250214 }, B = { 273796, 250259, 273794, 246304, 248583 }, C = { 193757, 158368, 273649, 274493, 251792, 246305 } } },
    bis = { all = {
        HEAD = 271501,
        NECK = 268265,
        SHOULDER = 271499,
        BACK = 268253,
        CHEST = 271504,
        WRIST = 244584,
        HANDS = 271502,
        WAIST = 244581,
        LEGS = 271500,
        FEET = 268258,
        FINGER1 = 281029,
        FINGER2 = 268249,
        TRINKET1 = 281215,
        TRINKET2 = 270168,
        MAINHAND = 271092,
        OFFHAND = 268197,
    } },
}

-- English
E["Интеллект > Критический удар > Искусность > Скорость > Универсальность"] = "Intellect > Critical Strike > Mastery > Haste > Versatility"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["Почти все топ-игроки в M+ берут «Командира чешуи»."] = "Almost every top M+ player takes Scalecommander."
E["Главное правило"] = "The main rule"
E["{s:357208|Fire Breath} и {s:359073|Eternity Surge} — на откате, лучше под {s:375087|Dragonrage}. {s:375087|Dragonrage} и {s:357210|Deep Breath} — тоже на откате."] = "{s:357208|Fire Breath} and {s:359073|Eternity Surge} on cooldown, ideally during {s:375087|Dragonrage}. {s:375087|Dragonrage} and {s:357210|Deep Breath} on cooldown too."
E["Сущность до 3 целей трать на {s:356995|Disintegrate}, от 4 кучных — на {s:357211|Pyre}. Заполнители: {s:1265867|Azure Sweep} по проку, {s:361469|Living Flame} на 1-2 целях, {s:362969|Azure Strike} на 3+."] = "Up to 3 targets spend Essence on {s:356995|Disintegrate}, on 4+ stacked targets on {s:357211|Pyre}. Fillers: {s:1265867|Azure Sweep} when procced, {s:361469|Living Flame} on 1-2 targets, {s:362969|Azure Strike} on 3+."
E["{s:358267|Hover} вне глобального кулдауна, но мешает касту во время анимации — жми сразу после мгновенного заклинания."] = "{s:358267|Hover} is off the global cooldown but blocks casting during its animation - press it right after an instant."
E["Начало боя"] = "Opener"
E["{s:358267|Hover} дважды и {s:361469|Living Flame} заранее, {s:357210|Deep Breath}, {s:375087|Dragonrage} с зельем, {s:370553|Tip the Scales} и аксессуар, {s:359073|Eternity Surge}, {s:357208|Fire Breath} (1-я ступень), {s:356995|Disintegrate} пока есть сущность."] = "{s:358267|Hover} twice and {s:361469|Living Flame} in advance, {s:357210|Deep Breath}, {s:375087|Dragonrage} with potion, {s:370553|Tip the Scales} and trinket, {s:359073|Eternity Surge}, {s:357208|Fire Breath} (rank 1), {s:356995|Disintegrate} while you have Essence."
E["Одна цель: что важнее"] = "Single target priority"
E["2. {s:357208|Fire Breath} на 1-й ступени, {s:359073|Eternity Surge} на 1-й ступени."] = "2. {s:357208|Fire Breath} at rank 1, {s:359073|Eternity Surge} at rank 1."
E["3. Сущность и «Прилив сущности» — в {s:356995|Disintegrate} цепочкой."] = "3. Spend Essence and Essence Burst on chained {s:356995|Disintegrate}."
E["4. {s:1265867|Azure Sweep} с зарядом, иначе {s:361469|Living Flame}."] = "4. {s:1265867|Azure Sweep} with a stack, otherwise {s:361469|Living Flame}."
E["Несколько целей"] = "Multiple targets"
E["{s:436335|Mass Disintegrate} важнее {s:357211|Pyre} — по двум разным целям. {s:357211|Pyre} от 4 целей, {s:356995|Disintegrate} — до 3. Ступень {s:359073|Eternity Surge} — по числу врагов."] = "{s:436335|Mass Disintegrate} comes before {s:357211|Pyre} - on two different targets. {s:357211|Pyre} on 4+ targets, {s:356995|Disintegrate} on 3 or fewer. Match {s:359073|Eternity Surge} rank to the enemy count."
E["Голова"] = "Head"
E["Плечи"] = "Shoulders"
E["Грудь"] = "Chest"
E["Ноги"] = "Legs"
E["Ступни"] = "Feet"
E["Кольца"] = "Rings"
E["Оружие"] = "Weapon"
E["Главный камень"] = "Main gem"
E["Крит + скорость"] = "Crit + haste"
E["Крит + искусность"] = "Crit + mastery"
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
E["Интеллект > Скорость > Критический удар > Искусность > Универсальность"] = "Intellect > Haste > Critical Strike > Mastery > Versatility"
E["Почти все топ-лекари берут «Формирователя пламени»."] = "Almost every top healer takes Flameshaper."
E["Держи {s:366155|Reversion} на группе, двойной — на важных целях. Сначала готовься, потом лечи, когда урон пришёл."] = "Keep {s:366155|Reversion} on the group, double on important targets. Prepare first, then heal when the damage lands."
E["{s:364343|Echo} копирует сильные заклинания — разгоняй его перед известным уроном."] = "{s:364343|Echo} duplicates strong spells - ramp it before known damage."
E["Лечение: что важнее"] = "Healing priority"
E["1. {s:366155|Reversion} на всех; {s:373861|Temporal Anomaly} в {s:366155|Reversion} на танке — самый простой старт. {s:357208|Fire Breath} на врагах на максимальной ступени."] = "1. {s:366155|Reversion} on everyone; {s:373861|Temporal Anomaly} into {s:366155|Reversion} on the tank is the easiest setup. {s:357208|Fire Breath} on enemies at max rank."
E["2. {s:355936|Dream Breath} — прямо перед уроном или на первом тике."] = "2. {s:355936|Dream Breath} right before damage or on its first tick."
E["3. Ответ на урон: {s:360995|Verdant Embrace} для одного, {s:355913|Emerald Blossom} для группы, {s:444088|Consume Flame} — мгновенно добрать."] = "3. Answering damage: {s:360995|Verdant Embrace} for one target, {s:355913|Emerald Blossom} for the group, {s:444088|Consume Flame} for instant healing."
E["4. «Прилив сущности» трать сначала на {s:355913|Emerald Blossom}."] = "4. Spend Essence Burst on {s:355913|Emerald Blossom} first."
E["5. После {s:364343|Echo}: {s:355936|Dream Breath}, {s:1256577|Merithra's Blessing} после большого удара или {s:360995|Verdant Embrace}."] = "5. After {s:364343|Echo}: {s:355936|Dream Breath}, {s:1256577|Merithra's Blessing} after a big hit, or {s:360995|Verdant Embrace}."
E["Кулдауны и урон"] = "Cooldowns and damage"
E["{s:370537|Stasis} и {s:370553|Tip the Scales} — короткие, {s:359816|Dream Flight} — средний, {s:363534|Rewind} — после сильного урона, не раньше. Защита: {s:363916|Obsidian Scales}, {s:357170|Time Dilation}."] = "{s:370537|Stasis} and {s:370553|Tip the Scales} are short, {s:359816|Dream Flight} medium, {s:363534|Rewind} after heavy damage, not before. Defence: {s:363916|Obsidian Scales}, {s:357170|Time Dilation}."
E["Свободные глобалы — в урон: {s:357208|Fire Breath}, {s:357210|Deep Breath}, {s:356995|Disintegrate}, {s:361469|Living Flame}."] = "Spare globals go to damage: {s:357208|Fire Breath}, {s:357210|Deep Breath}, {s:356995|Disintegrate}, {s:361469|Living Flame}."
E["Универсальность + скорость"] = "Versatility + haste"
E["Скорость + универсальность"] = "Haste + versatility"
E["Зелье маны"] = "Mana potion"
E["Кольцо (ювелирное дело)"] = "Ring (jewelcrafting)"
E["Интеллект > Искусность > Критический удар > Скорость > Универсальность"] = "Intellect > Mastery > Critical Strike > Haste > Versatility"
E["Чаще берут «Хранителя времени» (3 из 4), реже «Командира чешуи»."] = "Most take Chronowarden (3 of 4), the rest Scalecommander."
E["{s:395152|Ebon Might} — главный источник урона: держи его на союзниках, обновляй за 4 секунды до конца. {s:395160|Eruption} продлевает его — трать сущность во время баффа."] = "{s:395152|Ebon Might} is your main damage source: keep it on allies and refresh with about 4 seconds left. {s:395160|Eruption} extends it - spend Essence during the buff."
E["{s:403631|Breath of Eons} — на откате, совмещай с кулдаунами союзников."] = "{s:403631|Breath of Eons} on cooldown, lined up with your allies' cooldowns."
E["{s:360827|Blistering Scales} на танке, {s:361469|Living Flame} заранее, {s:409311|Prescience} дважды, {s:395152|Ebon Might}, {s:403631|Breath of Eons}, аксессуар и зелье, {s:370553|Tip the Scales} + {s:357208|Fire Breath}, {s:396286|Upheaval}, {s:404977|Time Skip}, ещё {s:409311|Prescience}, {s:395160|Eruption}."] = "{s:360827|Blistering Scales} on the tank, {s:361469|Living Flame} in advance, {s:409311|Prescience} twice, {s:395152|Ebon Might}, {s:403631|Breath of Eons}, trinket and potion, {s:370553|Tip the Scales} + {s:357208|Fire Breath}, {s:396286|Upheaval}, {s:404977|Time Skip}, one more {s:409311|Prescience}, {s:395160|Eruption}."
E["Что важнее"] = "Priority"
E["1. Держи {s:409311|Prescience} на выбранных бойцах."] = "1. Keep {s:409311|Prescience} on your chosen DPS players."
E["2. Обнови {s:395152|Ebon Might} за 4 секунды до конца."] = "2. Refresh {s:395152|Ebon Might} with about 4 seconds left."
E["3. {s:357208|Fire Breath} на 1-й ступени, {s:396286|Upheaval} по всем врагам."] = "3. {s:357208|Fire Breath} at rank 1, {s:396286|Upheaval} upranked to hit every enemy."
E["4. {s:395160|Eruption} под {s:395152|Ebon Might}, затем {s:361469|Living Flame} для сущности."] = "4. {s:395160|Eruption} during {s:395152|Ebon Might}, then {s:361469|Living Flame} to build Essence."
E["Искусность + крит"] = "Mastery + crit"
