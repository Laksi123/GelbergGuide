-- GelbergGuide: Rogue
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Rogue Assassination
ns.BASE[259] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Ловкость > Критический удар > Скорость > Искусность > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Топ-игроки делятся почти поровну: «Связанный судьбой» чуть чаще, чем «Ловец смерти».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Держи {s:703|Garrote} и {s:1943|Rupture} на основной цели и как можно дольше бафф {s:32645|Envenom}.",
            "{s:32645|Envenom} — от 5 приёмов (7 под «Темнейшую ночь»). {s:360194|Deathmark} и {s:385627|Kingsbane} — вместе и на откате.",
            "{s:1856|Vanish} нужен для «Улучшенной гарроты» — на одной цели жми вместе с {s:360194|Deathmark}.",
        } },
        { title = "Начало боя", lines = {
            "{s:703|Garrote}, {s:1329|Mutilate} до 5, {s:1943|Rupture}, {s:1329|Mutilate} до 5, {s:32645|Envenom}, аксессуары и зелье, {s:360194|Deathmark}, {s:385627|Kingsbane}, {s:703|Garrote}, {s:1329|Mutilate}, {s:32645|Envenom}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. Обнови {s:703|Garrote}, затем {s:1943|Rupture}.",
            "2. {s:360194|Deathmark} и {s:385627|Kingsbane} на откате.",
            "3. {s:32645|Envenom} на 5+ приёмах.",
            "4. Набирай приёмы {s:1329|Mutilate} и {s:8676|Ambush}.",
        } },
        { title = "Несколько целей", lines = {
            "Кровотечения раскидывай {s:1247227|Crimson Tempest}, приёмы набирай {s:51723|Fan of Knives} от 2 целей. В M+ {s:1856|Vanish} можно копить для пулла без невидимости.",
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
        { label = "Крит + скорость", item = 240906 },
        { label = "Скорость + крит", item = 240890 },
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
        { label = "Запястья (кожевничество)", item = 244576 },
        { label = "Ступни (кожевничество)", item = 244569 },
        { label = "Левая рука (кузнечное дело)", item = 237837 },
        { label = "Спина (портняжное дело)", item = 239656 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 41, haste = 26, mastery = 43, vers = 3 },
    statWeights = { crit = 1, haste = 0.85, mastery = 0.7, vers = 0.4 },
    trinkets = { all = { S = { 270175, 281215 }, A = { 270165, 270168 }, B = { 270173, 270164, 159617, 250215, 273796, 250225, 250228, 270166, 250259 }, C = { 193701, 193757, 273797, 250214 } } },
    bis = { all = {
        HEAD = 271510,
        NECK = 268265,
        SHOULDER = 271508,
        BACK = 239656,
        CHEST = 271513,
        WRIST = 244576,
        HANDS = 271511,
        WAIST = 268227,
        LEGS = 271509,
        FEET = 244569,
        FINGER1 = 281029,
        FINGER2 = 240949,
        TRINKET1 = 270175,
        TRINKET2 = 281215,
        MAINHAND = 271093,
        OFFHAND = 237837,
    } },
}

-- Rogue Outlaw
ns.BASE[260] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Ловкость > Критический удар > Скорость > Универсальность > Искусность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-игроки в M+ берут «Обманщика».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Всегда что-то жми: чем чище игра, тем быстрее «Неугомонные клинки» откатывают кулдауны.",
            "{s:13750|Adrenaline Rush} — главный кулдаун. {s:381989|Keep It Rolling} продлевает {s:315508|Roll the Bones} на 30 секунд. {s:1277933|Preparation} сбрасывает кулдауны — копи под сильные моменты.",
        } },
        { title = "Начало боя", lines = {
            "{s:13750|Adrenaline Rush}, {s:315508|Roll the Bones}, {s:5171|Slice and Dice}, {s:381989|Keep It Rolling} при 3+ уровне, {s:271877|Blade Rush}, {s:1752|Sinister Strike} и {s:185763|Pistol Shot} до 6 приёмов, {s:315341|Between the Eyes}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:315508|Roll the Bones}, если уровень 1 или ниже; {s:381989|Keep It Rolling} при 3+.",
            "2. {s:1277933|Preparation}, когда {s:315341|Between the Eyes}, {s:13750|Adrenaline Rush}, {s:51690|Killing Spree} и {s:271877|Blade Rush} на откате.",
            "3. {s:13750|Adrenaline Rush} на 2 и меньше приёмах, затем {s:51690|Killing Spree}.",
            "4. {s:271877|Blade Rush}, {s:315341|Between the Eyes} на 6+, {s:2098|Dispatch} на 6+.",
            "5. {s:185763|Pistol Shot} с 6 зарядами «Удачного момента», иначе {s:1752|Sinister Strike}.",
        } },
        { title = "Несколько целей", lines = {
            "{s:13877|Blade Flurry} от 2 целей, если не активен. На 4+ целях обновляй его на 4 и меньше приёмах.",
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
        { label = "Настой (замена)", item = 241324 },
        { label = "Боевое зелье", item = 241308 },
        { label = "Боевое зелье (замена)", item = 241288 },
        { label = "Зелье здоровья", item = 271884 },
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
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 36, haste = 25, mastery = 15, vers = 11 },
    statWeights = { crit = 1, haste = 0.85, mastery = 0.4, vers = 0.7 },
    trinkets = { all = { S = { 270173, 270175, 281215, 270165 }, A = { 159617, 270164, 270166, 273796, 250225, 250214, 250215 }, B = { 273797, 250228, 158374 }, C = { 193757, 250245 } } },
    bis = { all = {
        HEAD = 271510,
        NECK = 268265,
        SHOULDER = 271508,
        BACK = 239656,
        CHEST = 271513,
        WRIST = 244576,
        HANDS = 271511,
        WAIST = 244573,
        LEGS = 271509,
        FEET = 244569,
        FINGER1 = 240949,
        FINGER2 = 268252,
        TRINKET1 = 270173,
        TRINKET2 = 281215,
        MAINHAND = 268209,
        OFFHAND = 271093,
    } },
}

-- Rogue Subtlety
ns.BASE[261] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Ловкость > Искусность > Критический удар > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Все топ-игроки в M+ берут «Обманщика».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Добивающие удары — от 6 приёмов. Оставайся в незаметности, когда можешь.",
            "{s:121471|Shadow Blades} и {s:185313|Shadow Dance} — вместе; на каждое окно {s:121471|Shadow Blades} держи 2 заряда {s:185313|Shadow Dance}. Главные кулдауны: {s:280719|Secret Technique}, {s:185313|Shadow Dance}, {s:121471|Shadow Blades}.",
        } },
        { title = "Начало боя", lines = {
            "{s:1784|Stealth}, {s:185438|Shadowstrike}, {s:196819|Eviscerate}, {s:1856|Vanish} + {s:185438|Shadowstrike}, {s:426591|Goremaw's Bite}, {s:196819|Eviscerate}, {s:185313|Shadow Dance} + {s:121471|Shadow Blades} + {s:197835|Shuriken Storm} с аксессуарами, {s:280719|Secret Technique}, затем {s:185438|Shadowstrike} и {s:196819|Eviscerate} по очереди.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:426591|Goremaw's Bite} на откате.",
            "2. {s:185313|Shadow Dance} на 6+ приёмах, когда готова {s:280719|Secret Technique}; внутри — {s:121471|Shadow Blades} и {s:280719|Secret Technique}.",
            "3. Добивающие: {s:280719|Secret Technique}, {s:441423|Coup de Grace}, {s:196819|Eviscerate}.",
            "4. Набор приёмов: {s:185438|Shadowstrike} в «Танце», {s:53|Backstab} вне его.",
        } },
        { title = "Несколько целей", lines = {
            "От 2 целей набирай {s:197835|Shuriken Storm}, добивай {s:319175|Black Powder}. После {s:1856|Vanish} — {s:197835|Shuriken Storm}.",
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
        { label = "Запястья (кожевничество)", item = 244576 },
        { label = "Ступни (кожевничество)", item = 244569 },
        { label = "Левая рука (кузнечное дело)", item = 237837 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 32, haste = 23, mastery = 90, vers = 3 },
    statWeights = { crit = 0.85, haste = 0.7, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 270175, 270173 }, A = { 281215, 270165, 270164, 273797, 250215 }, B = { 270168, 250214, 270166, 250259, 159617, 251785 }, C = { 273796, 251792, 250225, 193757, 274493, 158374, 250228, 248583 } } },
    bis = { all = {
        HEAD = 271510,
        NECK = 268265,
        SHOULDER = 271508,
        BACK = 268253,
        CHEST = 271513,
        WRIST = 244576,
        HANDS = 271511,
        WAIST = 268256,
        LEGS = 271509,
        FEET = 244569,
        FINGER1 = 281029,
        FINGER2 = 268249,
        TRINKET1 = 270175,
        TRINKET2 = 281215,
        MAINHAND = 271093,
        OFFHAND = 237837,
    } },
}

-- English
E["Ловкость > Критический удар > Скорость > Искусность > Универсальность"] = "Agility > Critical Strike > Haste > Mastery > Versatility"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["Топ-игроки делятся почти поровну: «Связанный судьбой» чуть чаще, чем «Ловец смерти»."] = "Top players are split almost evenly: Fatebound slightly more often than Deathstalker."
E["Главное правило"] = "The main rule"
E["Держи {s:703|Garrote} и {s:1943|Rupture} на основной цели и как можно дольше бафф {s:32645|Envenom}."] = "Keep {s:703|Garrote} and {s:1943|Rupture} on your main target and keep the {s:32645|Envenom} buff up as much as possible."
E["{s:32645|Envenom} — от 5 приёмов (7 под «Темнейшую ночь»). {s:360194|Deathmark} и {s:385627|Kingsbane} — вместе и на откате."] = "{s:32645|Envenom} at 5+ combo points (7 with Darkest Night). {s:360194|Deathmark} and {s:385627|Kingsbane} together and on cooldown."
E["{s:1856|Vanish} нужен для «Улучшенной гарроты» — на одной цели жми вместе с {s:360194|Deathmark}."] = "{s:1856|Vanish} is for Improved Garrote - on single target use it with {s:360194|Deathmark}."
E["Начало боя"] = "Opener"
E["{s:703|Garrote}, {s:1329|Mutilate} до 5, {s:1943|Rupture}, {s:1329|Mutilate} до 5, {s:32645|Envenom}, аксессуары и зелье, {s:360194|Deathmark}, {s:385627|Kingsbane}, {s:703|Garrote}, {s:1329|Mutilate}, {s:32645|Envenom}."] = "{s:703|Garrote}, {s:1329|Mutilate} to 5, {s:1943|Rupture}, {s:1329|Mutilate} to 5, {s:32645|Envenom}, trinkets and potion, {s:360194|Deathmark}, {s:385627|Kingsbane}, {s:703|Garrote}, {s:1329|Mutilate}, {s:32645|Envenom}."
E["Одна цель: что важнее"] = "Single target priority"
E["1. Обнови {s:703|Garrote}, затем {s:1943|Rupture}."] = "1. Refresh {s:703|Garrote}, then {s:1943|Rupture}."
E["2. {s:360194|Deathmark} и {s:385627|Kingsbane} на откате."] = "2. {s:360194|Deathmark} and {s:385627|Kingsbane} on cooldown."
E["3. {s:32645|Envenom} на 5+ приёмах."] = "3. {s:32645|Envenom} at 5+ combo points."
E["4. Набирай приёмы {s:1329|Mutilate} и {s:8676|Ambush}."] = "4. Build combo points with {s:1329|Mutilate} and {s:8676|Ambush}."
E["Несколько целей"] = "Multiple targets"
E["Кровотечения раскидывай {s:1247227|Crimson Tempest}, приёмы набирай {s:51723|Fan of Knives} от 2 целей. В M+ {s:1856|Vanish} можно копить для пулла без невидимости."] = "Spread bleeds with {s:1247227|Crimson Tempest}, build combo points with {s:51723|Fan of Knives} on 2+ targets. In M+ you can save {s:1856|Vanish} for pulls without Stealth."
E["Голова"] = "Head"
E["Плечи"] = "Shoulders"
E["Грудь"] = "Chest"
E["Ноги"] = "Legs"
E["Ступни"] = "Feet"
E["Кольца"] = "Rings"
E["Оружие"] = "Weapon"
E["Главный камень"] = "Main gem"
E["Крит + скорость"] = "Crit + haste"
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
E["Ступни (кожевничество)"] = "Feet (leatherworking)"
E["Левая рука (кузнечное дело)"] = "Off hand (blacksmithing)"
E["Спина (портняжное дело)"] = "Back (tailoring)"
E["murlok.io: топ-50 M+, сезон 2"] = "murlok.io: top 50 M+, season 2"
E["Ловкость > Критический удар > Скорость > Универсальность > Искусность"] = "Agility > Critical Strike > Haste > Versatility > Mastery"
E["Почти все топ-игроки в M+ берут «Обманщика»."] = "Almost every top M+ player takes Trickster."
E["Всегда что-то жми: чем чище игра, тем быстрее «Неугомонные клинки» откатывают кулдауны."] = "Always be pressing something: the cleaner you play, the faster Restless Blades brings cooldowns back."
E["{s:13750|Adrenaline Rush} — главный кулдаун. {s:381989|Keep It Rolling} продлевает {s:315508|Roll the Bones} на 30 секунд. {s:1277933|Preparation} сбрасывает кулдауны — копи под сильные моменты."] = "{s:13750|Adrenaline Rush} is your main cooldown. {s:381989|Keep It Rolling} extends {s:315508|Roll the Bones} by 30 seconds. {s:1277933|Preparation} resets cooldowns - save it for damage windows."
E["{s:13750|Adrenaline Rush}, {s:315508|Roll the Bones}, {s:5171|Slice and Dice}, {s:381989|Keep It Rolling} при 3+ уровне, {s:271877|Blade Rush}, {s:1752|Sinister Strike} и {s:185763|Pistol Shot} до 6 приёмов, {s:315341|Between the Eyes}."] = "{s:13750|Adrenaline Rush}, {s:315508|Roll the Bones}, {s:5171|Slice and Dice}, {s:381989|Keep It Rolling} at stage 3+, {s:271877|Blade Rush}, {s:1752|Sinister Strike} and {s:185763|Pistol Shot} to 6 combo points, {s:315341|Between the Eyes}."
E["1. {s:315508|Roll the Bones}, если уровень 1 или ниже; {s:381989|Keep It Rolling} при 3+."] = "1. {s:315508|Roll the Bones} if stage 1 or lower; {s:381989|Keep It Rolling} at stage 3+."
E["2. {s:1277933|Preparation}, когда {s:315341|Between the Eyes}, {s:13750|Adrenaline Rush}, {s:51690|Killing Spree} и {s:271877|Blade Rush} на откате."] = "2. {s:1277933|Preparation} when {s:315341|Between the Eyes}, {s:13750|Adrenaline Rush}, {s:51690|Killing Spree} and {s:271877|Blade Rush} are all on cooldown."
E["3. {s:13750|Adrenaline Rush} на 2 и меньше приёмах, затем {s:51690|Killing Spree}."] = "3. {s:13750|Adrenaline Rush} at 2 or fewer combo points, then {s:51690|Killing Spree}."
E["4. {s:271877|Blade Rush}, {s:315341|Between the Eyes} на 6+, {s:2098|Dispatch} на 6+."] = "4. {s:271877|Blade Rush}, {s:315341|Between the Eyes} at 6+, {s:2098|Dispatch} at 6+."
E["5. {s:185763|Pistol Shot} с 6 зарядами «Удачного момента», иначе {s:1752|Sinister Strike}."] = "5. {s:185763|Pistol Shot} with 6 Opportunity stacks, otherwise {s:1752|Sinister Strike}."
E["{s:13877|Blade Flurry} от 2 целей, если не активен. На 4+ целях обновляй его на 4 и меньше приёмах."] = "{s:13877|Blade Flurry} on 2+ targets if it is not active. On 4+ targets refresh it at 4 or fewer combo points."
E["Крит + универсальность"] = "Crit + versatility"
E["Универсальность + крит"] = "Versatility + crit"
E["Пояс (кожевничество)"] = "Waist (leatherworking)"
E["Кольцо (ювелирное дело)"] = "Ring (jewelcrafting)"
E["Ловкость > Искусность > Критический удар > Скорость > Универсальность"] = "Agility > Mastery > Critical Strike > Haste > Versatility"
E["Все топ-игроки в M+ берут «Обманщика»."] = "Every top M+ player takes Trickster."
E["Добивающие удары — от 6 приёмов. Оставайся в незаметности, когда можешь."] = "Use finishers at 6+ combo points. Stay in Stealth when you can."
E["{s:121471|Shadow Blades} и {s:185313|Shadow Dance} — вместе; на каждое окно {s:121471|Shadow Blades} держи 2 заряда {s:185313|Shadow Dance}. Главные кулдауны: {s:280719|Secret Technique}, {s:185313|Shadow Dance}, {s:121471|Shadow Blades}."] = "Use {s:121471|Shadow Blades} and {s:185313|Shadow Dance} together; have 2 {s:185313|Shadow Dance} charges for each {s:121471|Shadow Blades} window. Your real cooldowns: {s:280719|Secret Technique}, {s:185313|Shadow Dance}, {s:121471|Shadow Blades}."
E["{s:1784|Stealth}, {s:185438|Shadowstrike}, {s:196819|Eviscerate}, {s:1856|Vanish} + {s:185438|Shadowstrike}, {s:426591|Goremaw's Bite}, {s:196819|Eviscerate}, {s:185313|Shadow Dance} + {s:121471|Shadow Blades} + {s:197835|Shuriken Storm} с аксессуарами, {s:280719|Secret Technique}, затем {s:185438|Shadowstrike} и {s:196819|Eviscerate} по очереди."] = "{s:1784|Stealth}, {s:185438|Shadowstrike}, {s:196819|Eviscerate}, {s:1856|Vanish} + {s:185438|Shadowstrike}, {s:426591|Goremaw's Bite}, {s:196819|Eviscerate}, {s:185313|Shadow Dance} + {s:121471|Shadow Blades} + {s:197835|Shuriken Storm} with trinkets, {s:280719|Secret Technique}, then alternate {s:185438|Shadowstrike} and {s:196819|Eviscerate}."
E["1. {s:426591|Goremaw's Bite} на откате."] = "1. {s:426591|Goremaw's Bite} on cooldown."
E["2. {s:185313|Shadow Dance} на 6+ приёмах, когда готова {s:280719|Secret Technique}; внутри — {s:121471|Shadow Blades} и {s:280719|Secret Technique}."] = "2. {s:185313|Shadow Dance} at 6+ combo points when {s:280719|Secret Technique} is ready; inside it use {s:121471|Shadow Blades} and {s:280719|Secret Technique}."
E["3. Добивающие: {s:280719|Secret Technique}, {s:441423|Coup de Grace}, {s:196819|Eviscerate}."] = "3. Finishers: {s:280719|Secret Technique}, {s:441423|Coup de Grace}, {s:196819|Eviscerate}."
E["4. Набор приёмов: {s:185438|Shadowstrike} в «Танце», {s:53|Backstab} вне его."] = "4. Builders: {s:185438|Shadowstrike} in Dance, {s:53|Backstab} outside it."
E["От 2 целей набирай {s:197835|Shuriken Storm}, добивай {s:319175|Black Powder}. После {s:1856|Vanish} — {s:197835|Shuriken Storm}."] = "On 2+ targets build with {s:197835|Shuriken Storm} and finish with {s:319175|Black Powder}. After {s:1856|Vanish} use {s:197835|Shuriken Storm}."
E["Искусность + крит"] = "Mastery + crit"
E["Крит + искусность"] = "Crit + mastery"
E["Скорость + искусность"] = "Haste + mastery"
