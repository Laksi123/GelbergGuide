-- GelbergGuide: Shaman
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Shaman Elemental
ns.BASE[262] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Искусность > Критический удар > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Все топ-игроки в M+ берут «Провидца».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Держи {s:188389|Flame Shock} на цели — тогда {s:51505|Lava Burst} всегда критует. С «Повелителем стихий» не кастуй два {s:51505|Lava Burst} подряд.",
            "{s:114049|Ascendance} — после {s:191634|Stormkeeper}. После {s:443454|Ancestral Swiftness} кастуй заклинание с временем произнесения. В движении — {s:79206|Spiritwalker's Grace}.",
        } },
        { title = "Начало боя", lines = {
            "{s:191634|Stormkeeper} за 3 секунды до пулла, {s:51505|Lava Burst} за 1,5 секунды, {s:443454|Ancestral Swiftness}, {s:114049|Ascendance} с аксессуаром и зельем, {s:188196|Lightning Bolt}, {s:51505|Lava Burst}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:191634|Stormkeeper}, {s:443454|Ancestral Swiftness}, {s:114049|Ascendance} (с героизмом).",
            "2. Обнови {s:188389|Flame Shock} через {s:470057|Voltaic Blaze}, если осталось меньше 6 секунд.",
            "3. {s:117014|Elemental Blast}, если Водоворот почти полный.",
            "4. {s:51505|Lava Burst} без бафа «Повелителя стихий».",
            "5. {s:117014|Elemental Blast} с «Повелителем стихий», затем {s:188196|Lightning Bolt}.",
        } },
        { title = "Несколько целей", lines = {
            "2 цели: {s:470057|Voltaic Blaze} на откате, {s:188443|Chain Lightning} вместо {s:188196|Lightning Bolt}. От 3 целей: {s:191634|Stormkeeper}, {s:443454|Ancestral Swiftness}, {s:470057|Voltaic Blaze}, {s:114049|Ascendance}, {s:61882|Earthquake}, {s:188443|Chain Lightning}; на 5+ всегда {s:61882|Earthquake}.",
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
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 25, haste = 23, mastery = 65, vers = 3 },
    statWeights = { crit = 0.85, haste = 0.7, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 273796, 250215, 281215, 270164 }, A = { 270167, 250214 }, B = { 246304, 250259, 270170, 250224, 273649 }, C = { 246305, 270161, 273794, 193757 } } },
    bis = { all = {
        HEAD = 271483,
        NECK = 268265,
        SHOULDER = 271481,
        BACK = 268253,
        CHEST = 271486,
        WRIST = 244584,
        HANDS = 271484,
        WAIST = 244581,
        LEGS = 271482,
        FEET = 244577,
        FINGER1 = 281029,
        FINGER2 = 268252,
        TRINKET1 = 281215,
        TRINKET2 = 270164,
        MAINHAND = 271092,
        OFFHAND = 268196,
    } },
}

-- Shaman Enhancement
ns.BASE[263] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Ловкость > Искусность > Критический удар > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Все топ-игроки в M+ берут «Вестника бури».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "{s:187874|Crash Lightning}, {s:17364|Stormstrike} и {s:60103|Lava Lash} — на откате: «Темп стихий» сбрасывает их за потраченные заряды «Оружия Водоворота».",
            "Заряды «Оружия Водоворота» трать как можно позже, но не теряй. На 5 — только если больше нечего нажать.",
            "{s:384352|Doom Winds} — главный кулдаун раз в минуту, {s:114051|Ascendance} — раз в 2 минуты.",
        } },
        { title = "Начало боя", lines = {
            "{s:470057|Voltaic Blaze}, {s:114051|Ascendance}, {s:187874|Crash Lightning}, {s:17364|Stormstrike}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:470057|Voltaic Blaze}, {s:187874|Crash Lightning}.",
            "2. {s:17364|Stormstrike} под {s:384352|Doom Winds}.",
            "3. {s:454009|Tempest} или {s:318044|Lightning Bolt} на 10 зарядах.",
            "4. {s:17364|Stormstrike}, {s:60103|Lava Lash}.",
            "5. {s:318044|Lightning Bolt} на 5+ зарядах.",
        } },
        { title = "Несколько целей", lines = {
            "От 2 целей вместо {s:318044|Lightning Bolt} — {s:188443|Chain Lightning}. Потрать заряды перед {s:384352|Doom Winds}, чтобы «Призыв Торима» настроился на нужное заклинание.",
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
        { label = "Скорость + крит", item = 240890 },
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
        { label = "Запястья (кожевничество)", item = 244584 },
        { label = "Пояс (кожевничество)", item = 244581 },
        { label = "Ступни (кожевничество)", item = 244577 },
        { label = "Кольцо (ювелирное дело)", item = 240949 },
        { label = "Левая рука (кузнечное дело)", item = 237850 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 29, haste = 20, mastery = 74, vers = 2 },
    statWeights = { crit = 0.85, haste = 0.7, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 270175, 270173, 281215 }, A = { 270164, 270165, 273796, 250225, 250228 }, B = { 250215, 250214, 159617, 248583, 251792, 270166 }, C = { 270168, 265657, 274493, 250259, 158374, 273797 } } },
    bis = { all = {
        HEAD = 271483,
        NECK = 268265,
        SHOULDER = 271481,
        BACK = 268253,
        CHEST = 271486,
        WRIST = 244584,
        HANDS = 271484,
        WAIST = 244581,
        LEGS = 271482,
        FEET = 244577,
        FINGER1 = 240949,
        FINGER2 = 281029,
        TRINKET1 = 270175,
        TRINKET2 = 270173,
        MAINHAND = 268209,
        OFFHAND = 237850,
    } },
}

-- Shaman Restoration
ns.BASE[264] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Критический удар > Универсальность > Скорость > Искусность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-лекари берут «Тотемного».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Лечение — по приоритету, а не по кругу. Кулдауны всегда в работе, но не накладывай их на кулдауны другого лекаря без нужды.",
            "Ты единственный лекарь с прерыванием — {s:57994|Wind Shear}. Помогай группе кикать.",
        } },
        { title = "Лечение: что важнее", lines = {
            "1. {s:444995|Surging Totem} — держи активным.",
            "2. {s:5394|Healing Stream Totem} на откате.",
            "3. {s:462486|Downpour} до того, как {s:444995|Surging Totem} пропадёт.",
            "4. {s:61295|Riptide} — сначала на тех, у кого его нет. {s:73685|Unleash Life} на откате.",
            "5. {s:77472|Healing Wave} на одного или {s:1064|Chain Heal} на нескольких.",
        } },
        { title = "Урон и кулдауны", lines = {
            "Урон: {s:188389|Flame Shock}, {s:51505|Lava Burst} на откате (мгновенный с проком «Волны лавы»), {s:188196|Lightning Bolt} или {s:188443|Chain Lightning}.",
            "{s:98008|Spirit Link Totem} — когда группа стоит кучно, {s:114049|Ascendance} — мгновенно лечит всех рядом, {s:108280|Healing Tide Totem} — под пики урона.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 244003 },  -- Mark of the Magister
        { label = "Ноги", item = 240155 },  -- Arcanoweave Spellthread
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
        { label = "Настой", item = 241326 },
        { label = "Настой (замена)", item = 241321 },
        { label = "Боевое зелье", item = 241308 },
        { label = "Боевое зелье (замена)", item = 241288 },
        { label = "Зелье здоровья", item = 271884 },
        { label = "Зелье маны", item = 241300 },
        { label = "Масло для оружия", item = 243734 },
        { label = "Руна усиления", item = 259085 },
    },
    crafts = {
        { label = "Запястья (кожевничество)", item = 244584 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 32, haste = 15, mastery = 65, vers = 13 },
    statWeights = { crit = 1, haste = 0.7, mastery = 0.4, vers = 0.85 },
    trinkets = { all = { S = { 270162, 281215, 270164, 270167 }, A = { 270169, 193757, 250215, 248583, 251792, 250255 }, B = { 250214, 273796 }, C = { 250248 } } },
    bis = { all = {
        HEAD = 271483,
        NECK = 268265,
        SHOULDER = 271481,
        BACK = 268253,
        CHEST = 271486,
        WRIST = 244584,
        HANDS = 271484,
        WAIST = 268216,
        LEGS = 271482,
        FEET = 271440,
        FINGER1 = 268252,
        FINGER2 = 272148,
        TRINKET1 = 270162,
        TRINKET2 = 250255,
        MAINHAND = 271092,
        OFFHAND = 268196,
    } },
}

-- English
E["Интеллект > Искусность > Критический удар > Скорость > Универсальность"] = "Intellect > Mastery > Critical Strike > Haste > Versatility"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["Все топ-игроки в M+ берут «Провидца»."] = "Every top M+ player takes Farseer."
E["Главное правило"] = "The main rule"
E["Держи {s:188389|Flame Shock} на цели — тогда {s:51505|Lava Burst} всегда критует. С «Повелителем стихий» не кастуй два {s:51505|Lava Burst} подряд."] = "Keep {s:188389|Flame Shock} on the target so {s:51505|Lava Burst} always crits. With Master of the Elements do not cast two {s:51505|Lava Burst} in a row."
E["{s:114049|Ascendance} — после {s:191634|Stormkeeper}. После {s:443454|Ancestral Swiftness} кастуй заклинание с временем произнесения. В движении — {s:79206|Spiritwalker's Grace}."] = "{s:114049|Ascendance} after {s:191634|Stormkeeper}. After {s:443454|Ancestral Swiftness} use a spell with a cast time. While moving use {s:79206|Spiritwalker's Grace}."
E["Начало боя"] = "Opener"
E["{s:191634|Stormkeeper} за 3 секунды до пулла, {s:51505|Lava Burst} за 1,5 секунды, {s:443454|Ancestral Swiftness}, {s:114049|Ascendance} с аксессуаром и зельем, {s:188196|Lightning Bolt}, {s:51505|Lava Burst}."] = "{s:191634|Stormkeeper} 3 seconds before the pull, {s:51505|Lava Burst} 1.5 seconds before, {s:443454|Ancestral Swiftness}, {s:114049|Ascendance} with trinket and potion, {s:188196|Lightning Bolt}, {s:51505|Lava Burst}."
E["Одна цель: что важнее"] = "Single target priority"
E["1. {s:191634|Stormkeeper}, {s:443454|Ancestral Swiftness}, {s:114049|Ascendance} (с героизмом)."] = "1. {s:191634|Stormkeeper}, {s:443454|Ancestral Swiftness}, {s:114049|Ascendance} (with Bloodlust)."
E["2. Обнови {s:188389|Flame Shock} через {s:470057|Voltaic Blaze}, если осталось меньше 6 секунд."] = "2. Refresh {s:188389|Flame Shock} with {s:470057|Voltaic Blaze} if less than 6 seconds remain."
E["3. {s:117014|Elemental Blast}, если Водоворот почти полный."] = "3. {s:117014|Elemental Blast} if Maelstrom is nearly capped."
E["4. {s:51505|Lava Burst} без бафа «Повелителя стихий»."] = "4. {s:51505|Lava Burst} without the Master of the Elements buff."
E["5. {s:117014|Elemental Blast} с «Повелителем стихий», затем {s:188196|Lightning Bolt}."] = "5. {s:117014|Elemental Blast} with Master of the Elements, then {s:188196|Lightning Bolt}."
E["Несколько целей"] = "Multiple targets"
E["2 цели: {s:470057|Voltaic Blaze} на откате, {s:188443|Chain Lightning} вместо {s:188196|Lightning Bolt}. От 3 целей: {s:191634|Stormkeeper}, {s:443454|Ancestral Swiftness}, {s:470057|Voltaic Blaze}, {s:114049|Ascendance}, {s:61882|Earthquake}, {s:188443|Chain Lightning}; на 5+ всегда {s:61882|Earthquake}."] = "2 targets: {s:470057|Voltaic Blaze} on cooldown, {s:188443|Chain Lightning} instead of {s:188196|Lightning Bolt}. On 3+: {s:191634|Stormkeeper}, {s:443454|Ancestral Swiftness}, {s:470057|Voltaic Blaze}, {s:114049|Ascendance}, {s:61882|Earthquake}, {s:188443|Chain Lightning}; on 5+ always {s:61882|Earthquake}."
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
E["Ступни (кожевничество)"] = "Feet (leatherworking)"
E["murlok.io: топ-50 M+, сезон 2"] = "murlok.io: top 50 M+, season 2"
E["Ловкость > Искусность > Критический удар > Скорость > Универсальность"] = "Agility > Mastery > Critical Strike > Haste > Versatility"
E["Все топ-игроки в M+ берут «Вестника бури»."] = "Every top M+ player takes Stormbringer."
E["{s:187874|Crash Lightning}, {s:17364|Stormstrike} и {s:60103|Lava Lash} — на откате: «Темп стихий» сбрасывает их за потраченные заряды «Оружия Водоворота»."] = "{s:187874|Crash Lightning}, {s:17364|Stormstrike} and {s:60103|Lava Lash} on cooldown: Elemental Tempo refunds them for each Maelstrom Weapon stack you spend."
E["Заряды «Оружия Водоворота» трать как можно позже, но не теряй. На 5 — только если больше нечего нажать."] = "Spend Maelstrom Weapon as late as you can without wasting stacks. At 5 only if there is nothing else to press."
E["{s:384352|Doom Winds} — главный кулдаун раз в минуту, {s:114051|Ascendance} — раз в 2 минуты."] = "{s:384352|Doom Winds} is your main 1-minute cooldown, {s:114051|Ascendance} the 2-minute one."
E["2. {s:17364|Stormstrike} под {s:384352|Doom Winds}."] = "2. {s:17364|Stormstrike} during {s:384352|Doom Winds}."
E["3. {s:454009|Tempest} или {s:318044|Lightning Bolt} на 10 зарядах."] = "3. {s:454009|Tempest} or {s:318044|Lightning Bolt} at 10 stacks."
E["5. {s:318044|Lightning Bolt} на 5+ зарядах."] = "5. {s:318044|Lightning Bolt} at 5+ stacks."
E["От 2 целей вместо {s:318044|Lightning Bolt} — {s:188443|Chain Lightning}. Потрать заряды перед {s:384352|Doom Winds}, чтобы «Призыв Торима» настроился на нужное заклинание."] = "On 2+ targets use {s:188443|Chain Lightning} instead of {s:318044|Lightning Bolt}. Spend stacks before {s:384352|Doom Winds} so Thorim's Invocation primes the right spell."
E["Скорость + крит"] = "Haste + crit"
E["Кольцо (ювелирное дело)"] = "Ring (jewelcrafting)"
E["Левая рука (кузнечное дело)"] = "Off hand (blacksmithing)"
E["Интеллект > Критический удар > Универсальность > Скорость > Искусность"] = "Intellect > Critical Strike > Versatility > Haste > Mastery"
E["Почти все топ-лекари берут «Тотемного»."] = "Almost every top healer takes Totemic."
E["Лечение — по приоритету, а не по кругу. Кулдауны всегда в работе, но не накладывай их на кулдауны другого лекаря без нужды."] = "Healing follows a priority, not a fixed loop. Keep cooldowns rolling, but do not overlap them with another healer's without need."
E["Ты единственный лекарь с прерыванием — {s:57994|Wind Shear}. Помогай группе кикать."] = "You are the only healer with an interrupt - {s:57994|Wind Shear}. Help your group kick."
E["Лечение: что важнее"] = "Healing priority"
E["1. {s:444995|Surging Totem} — держи активным."] = "1. {s:444995|Surging Totem} - keep it active."
E["2. {s:5394|Healing Stream Totem} на откате."] = "2. {s:5394|Healing Stream Totem} on cooldown."
E["3. {s:462486|Downpour} до того, как {s:444995|Surging Totem} пропадёт."] = "3. {s:462486|Downpour} before {s:444995|Surging Totem} expires."
E["4. {s:61295|Riptide} — сначала на тех, у кого его нет. {s:73685|Unleash Life} на откате."] = "4. {s:61295|Riptide} - on targets without it first. {s:73685|Unleash Life} on cooldown."
E["5. {s:77472|Healing Wave} на одного или {s:1064|Chain Heal} на нескольких."] = "5. {s:77472|Healing Wave} for one target or {s:1064|Chain Heal} for several."
E["Урон и кулдауны"] = "Damage and cooldowns"
E["Урон: {s:188389|Flame Shock}, {s:51505|Lava Burst} на откате (мгновенный с проком «Волны лавы»), {s:188196|Lightning Bolt} или {s:188443|Chain Lightning}."] = "Damage: {s:188389|Flame Shock}, {s:51505|Lava Burst} on cooldown (instant with Lava Surge), {s:188196|Lightning Bolt} or {s:188443|Chain Lightning}."
E["{s:98008|Spirit Link Totem} — когда группа стоит кучно, {s:114049|Ascendance} — мгновенно лечит всех рядом, {s:108280|Healing Tide Totem} — под пики урона."] = "{s:98008|Spirit Link Totem} when the group is stacked, {s:114049|Ascendance} instantly heals everyone nearby, {s:108280|Healing Tide Totem} for damage spikes."
E["Крит + универсальность"] = "Crit + versatility"
E["Универсальность + крит"] = "Versatility + crit"
E["Зелье маны"] = "Mana potion"
