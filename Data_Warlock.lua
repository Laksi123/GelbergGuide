-- GelbergGuide: Warlock
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Warlock Affliction
ns.BASE[265] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Скорость > Критический удар > Искусность > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Чаще берут «Жнеца душ» (2 из 3), реже «Адского призывателя».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Держи {s:980|Agony} и {s:172|Corruption} (или {s:445465|Wither}) на всех целях. {s:1257052|Dark Harvest} — на откате или под важные цели.",
            "Копи осколки к окнам урона. {s:205180|Summon Darkglare} больше не продлевает эффекты — обнови короткие перед ним.",
            "Часто ешь камни здоровья и не забывай делать новые.",
        } },
        { title = "Начало боя", lines = {
            "{s:48181|Haunt} заранее, {s:980|Agony}, {s:172|Corruption}, {s:205180|Summon Darkglare} с аксессуарами, все осколки в {s:316099|Unstable Affliction}, {s:1257052|Dark Harvest}, снова {s:316099|Unstable Affliction}, {s:1261149|Malefic Grasp}.",
        } },
        { title = "Одна цель", lines = {
            "1. {s:48181|Haunt} на откате.",
            "2. {s:172|Corruption} (или {s:445465|Wither}) и {s:980|Agony}.",
            "3. Осколки до нуля, затем {s:1257052|Dark Harvest}.",
            "4. {s:388667|Drain Soul} или {s:686|Shadow Bolt} как заполнитель.",
        } },
        { title = "Несколько целей", lines = {
            "Раскидай {s:980|Agony} по пачке, {s:48181|Haunt}, {s:205180|Summon Darkglare}, затем все осколки в {s:27243|Seed of Corruption}. Без осколков — {s:1257052|Dark Harvest} и снова 4-6 {s:980|Agony}.",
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
        { label = "Скорость + крит", item = 240890 },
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
        { label = "Пояс (портняжное дело)", item = 239649 },
        { label = "Спина (портняжное дело)", item = 239656 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 26, haste = 29, mastery = 72, vers = 4 },
    statWeights = { crit = 0.85, haste = 1, mastery = 0.7, vers = 0.4 },
    trinkets = { all = { S = { 270164, 273649, 273796, 270167, 281215 }, A = { 250214, 270170, 250259, 250215 }, B = { 250224, 270169, 193757 }, C = { 270161, 273794, 274493, 251792 } } },
    bis = { all = {
        HEAD = 271546,
        NECK = 268265,
        SHOULDER = 271544,
        BACK = 239656,
        CHEST = 271549,
        WRIST = 239648,
        HANDS = 271547,
        WAIST = 239649,
        LEGS = 271545,
        FEET = 268255,
        FINGER1 = 281029,
        FINGER2 = 268252,
        TRINKET1 = 281215,
        TRINKET2 = 270164,
        MAINHAND = 271092,
        OFFHAND = 245769,
    } },
}

-- Warlock Demonology
ns.BASE[266] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Скорость > Критический удар > Искусность > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Все топ-игроки в M+ берут «Диаболиста».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Не переполняй осколки и проки «Демонического ядра».",
            "К каждому {s:265187|Summon Demonic Tyrant} приходи с 4-5 осколками и 2-3 проками ядра. Думай о следующем Тиране, а не о текущем.",
            "Не жми кулдауны на пачки, которые умрут быстрее чем за 20 секунд.",
        } },
        { title = "Начало боя", lines = {
            "{s:264130|Power Siphon} за 5 секунд (или {s:686|Shadow Bolt} дважды), {s:104316|Call Dreadstalkers}, гримуар, {s:686|Shadow Bolt} до 5 осколков, {s:265187|Summon Demonic Tyrant}, {s:105174|Hand of Gul'dan} на 3+.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:104316|Call Dreadstalkers} на откате.",
            "2. {s:264130|Power Siphon}, если ядер мало.",
            "3. {s:196277|Implosion} при 6+ бесах.",
            "4. {s:264178|Demonbolt} перед переполнением ядер, {s:105174|Hand of Gul'dan} на 3+ осколках.",
            "5. {s:264178|Demonbolt} с 2+ ядрами, затем {s:686|Shadow Bolt}.",
        } },
        { title = "Несколько целей", lines = {
            "Тиран по-прежнему центр. Часто жми {s:196277|Implosion}, копи осколки и ядра к Тирану. {s:460551|Doom} раскидывай мгновенными {s:264178|Demonbolt}.",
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
        { label = "Скорость + крит", item = 240890 },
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
        { label = "Пояс (портняжное дело)", item = 239649 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 28, haste = 25, mastery = 49, vers = 3 },
    statWeights = { crit = 0.85, haste = 1, mastery = 0.7, vers = 0.4 },
    trinkets = { all = { S = { 281215, 273649, 270164, 273796 }, A = { 270167, 250215, 250214, 270170, 250259 }, B = { 250224, 270169, 193757 }, C = { 270161, 273794, 274493, 251792 } } },
    bis = { all = {
        HEAD = 271546,
        NECK = 268265,
        SHOULDER = 271544,
        BACK = 268253,
        CHEST = 271549,
        WRIST = 239648,
        HANDS = 271547,
        WAIST = 239649,
        LEGS = 271545,
        FEET = 268255,
        FINGER1 = 281029,
        FINGER2 = 268252,
        TRINKET1 = 281215,
        TRINKET2 = 270169,
        MAINHAND = 271092,
        OFFHAND = 245769,
    } },
}

-- Warlock Destruction
ns.BASE[267] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Скорость > Искусность > Критический удар > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Чаще берут «Диаболиста» (2 из 3), реже «Адского призывателя».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Главное — держать урон без простоев и не переполнять осколки и заряды {s:17962|Conflagrate}.",
            "{s:1122|Summon Infernal} — главный кулдаун: даёт осколки и усиленный {s:116858|Chaos Bolt}.",
        } },
        { title = "Начало боя («Диаболист»)", lines = {
            "{s:265321|Soulfire} за 4 секунды, {s:1122|Summon Infernal} с аксессуаром и зельем, {s:17962|Conflagrate}.",
        } },
        { title = "Одна цель: что важнее («Диаболист»)", lines = {
            "1. {s:116858|Chaos Bolt} на прок «Демонического искусства».",
            "2. Держи {s:348|Immolate}, {s:1122|Summon Infernal}.",
            "3. {s:17877|Shadowburn} с «Дьявольской жестокостью» или в добивании.",
            "4. {s:116858|Chaos Bolt}, чтобы не переполнять осколки.",
            "5. {s:265321|Soulfire} с «Обратной тягой», {s:17962|Conflagrate} перед 2 зарядами, {s:29722|Incinerate}.",
        } },
        { title = "Несколько целей", lines = {
            "{s:80240|Havoc} — как только появилась вторая цель, с полными ресурсами. {s:5740|Rain of Fire} — «Диаболисту» только от 8 целей. {s:428522|Ruination} хорош по кучке.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 240133 },  -- Sunfire Silk Spellthread
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 243957 },  -- Eyes of the Eagle
        { label = "Оружие", item = 244029 },  -- Acuity of the Ren'dorei
    },
    gems = {
        { label = "Главный камень", item = 240983 },
        { label = "Крит + скорость", item = 240906 },
        { label = "Крит + искусность", item = 240908 },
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
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 28, haste = 24, mastery = 62, vers = 3 },
    statWeights = { crit = 0.7, haste = 1, mastery = 0.85, vers = 0.4 },
    trinkets = { all = { S = { 281215, 270164, 250215 }, A = { 270169, 270167, 273796 }, B = { 273649, 250224, 193757, 250214, 270170, 250259 }, C = { 270161, 273794, 274493, 251792 } } },
    bis = { all = {
        HEAD = 271546,
        NECK = 268265,
        SHOULDER = 271544,
        BACK = 239656,
        CHEST = 271549,
        WRIST = 239648,
        HANDS = 271547,
        WAIST = 239649,
        LEGS = 271545,
        FEET = 271548,
        FINGER1 = 281029,
        FINGER2 = 251136,
        TRINKET1 = 270164,
        TRINKET2 = 250215,
        MAINHAND = 271092,
        OFFHAND = 245769,
    } },
}

-- English
E["Интеллект > Скорость > Критический удар > Искусность > Универсальность"] = "Intellect > Haste > Critical Strike > Mastery > Versatility"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["Чаще берут «Жнеца душ» (2 из 3), реже «Адского призывателя»."] = "Most take Soul Harvester (2 of 3), the rest Hellcaller."
E["Главное правило"] = "The main rule"
E["Держи {s:980|Agony} и {s:172|Corruption} (или {s:445465|Wither}) на всех целях. {s:1257052|Dark Harvest} — на откате или под важные цели."] = "Keep {s:980|Agony} and {s:172|Corruption} (or {s:445465|Wither}) on every target. {s:1257052|Dark Harvest} on cooldown or for important targets."
E["Копи осколки к окнам урона. {s:205180|Summon Darkglare} больше не продлевает эффекты — обнови короткие перед ним."] = "Pool shards for burn windows. {s:205180|Summon Darkglare} no longer extends DoTs - refresh short ones before it."
E["Часто ешь камни здоровья и не забывай делать новые."] = "Use Healthstones often and remember to make new ones."
E["Начало боя"] = "Opener"
E["{s:48181|Haunt} заранее, {s:980|Agony}, {s:172|Corruption}, {s:205180|Summon Darkglare} с аксессуарами, все осколки в {s:316099|Unstable Affliction}, {s:1257052|Dark Harvest}, снова {s:316099|Unstable Affliction}, {s:1261149|Malefic Grasp}."] = "{s:48181|Haunt} in advance, {s:980|Agony}, {s:172|Corruption}, {s:205180|Summon Darkglare} with trinkets, all shards into {s:316099|Unstable Affliction}, {s:1257052|Dark Harvest}, {s:316099|Unstable Affliction} again, {s:1261149|Malefic Grasp}."
E["Одна цель"] = "Single target"
E["1. {s:48181|Haunt} на откате."] = "1. {s:48181|Haunt} on cooldown."
E["2. {s:172|Corruption} (или {s:445465|Wither}) и {s:980|Agony}."] = "2. {s:172|Corruption} (or {s:445465|Wither}) and {s:980|Agony}."
E["3. Осколки до нуля, затем {s:1257052|Dark Harvest}."] = "3. Spend shards to 0, then {s:1257052|Dark Harvest}."
E["4. {s:388667|Drain Soul} или {s:686|Shadow Bolt} как заполнитель."] = "4. {s:388667|Drain Soul} or {s:686|Shadow Bolt} as filler."
E["Несколько целей"] = "Multiple targets"
E["Раскидай {s:980|Agony} по пачке, {s:48181|Haunt}, {s:205180|Summon Darkglare}, затем все осколки в {s:27243|Seed of Corruption}. Без осколков — {s:1257052|Dark Harvest} и снова 4-6 {s:980|Agony}."] = "Spread {s:980|Agony} across the pack, {s:48181|Haunt}, {s:205180|Summon Darkglare}, then dump shards into {s:27243|Seed of Corruption}. Out of shards use {s:1257052|Dark Harvest} and reapply 4-6 {s:980|Agony}."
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
E["Запястья (портняжное дело)"] = "Wrists (tailoring)"
E["Пояс (портняжное дело)"] = "Waist (tailoring)"
E["Спина (портняжное дело)"] = "Back (tailoring)"
E["murlok.io: топ-50 M+, сезон 2"] = "murlok.io: top 50 M+, season 2"
E["Все топ-игроки в M+ берут «Диаболиста»."] = "Every top M+ player takes Diabolist."
E["Не переполняй осколки и проки «Демонического ядра»."] = "Never cap Soul Shards or Demonic Core procs."
E["К каждому {s:265187|Summon Demonic Tyrant} приходи с 4-5 осколками и 2-3 проками ядра. Думай о следующем Тиране, а не о текущем."] = "Enter each {s:265187|Summon Demonic Tyrant} with 4-5 shards and 2-3 Core procs. Plan for the next Tyrant, not the current one."
E["Не жми кулдауны на пачки, которые умрут быстрее чем за 20 секунд."] = "Do not press cooldowns on packs that die in under 20 seconds."
E["{s:264130|Power Siphon} за 5 секунд (или {s:686|Shadow Bolt} дважды), {s:104316|Call Dreadstalkers}, гримуар, {s:686|Shadow Bolt} до 5 осколков, {s:265187|Summon Demonic Tyrant}, {s:105174|Hand of Gul'dan} на 3+."] = "{s:264130|Power Siphon} 5 seconds before (or {s:686|Shadow Bolt} twice), {s:104316|Call Dreadstalkers}, grimoire, {s:686|Shadow Bolt} to 5 shards, {s:265187|Summon Demonic Tyrant}, {s:105174|Hand of Gul'dan} at 3+."
E["Одна цель: что важнее"] = "Single target priority"
E["1. {s:104316|Call Dreadstalkers} на откате."] = "1. {s:104316|Call Dreadstalkers} on cooldown."
E["2. {s:264130|Power Siphon}, если ядер мало."] = "2. {s:264130|Power Siphon} if you have few Cores."
E["3. {s:196277|Implosion} при 6+ бесах."] = "3. {s:196277|Implosion} with 6+ Imps."
E["4. {s:264178|Demonbolt} перед переполнением ядер, {s:105174|Hand of Gul'dan} на 3+ осколках."] = "4. {s:264178|Demonbolt} before Cores cap, {s:105174|Hand of Gul'dan} at 3+ shards."
E["5. {s:264178|Demonbolt} с 2+ ядрами, затем {s:686|Shadow Bolt}."] = "5. {s:264178|Demonbolt} with 2+ Cores, then {s:686|Shadow Bolt}."
E["Тиран по-прежнему центр. Часто жми {s:196277|Implosion}, копи осколки и ядра к Тирану. {s:460551|Doom} раскидывай мгновенными {s:264178|Demonbolt}."] = "Tyrant is still the centrepiece. Use {s:196277|Implosion} a lot, pool shards and Cores for Tyrant. Spread {s:460551|Doom} with instant {s:264178|Demonbolt}."
E["Интеллект > Скорость > Искусность > Критический удар > Универсальность"] = "Intellect > Haste > Mastery > Critical Strike > Versatility"
E["Чаще берут «Диаболиста» (2 из 3), реже «Адского призывателя»."] = "Most take Diabolist (2 of 3), the rest Hellcaller."
E["Главное — держать урон без простоев и не переполнять осколки и заряды {s:17962|Conflagrate}."] = "Keep up constant damage and never cap Soul Shards or {s:17962|Conflagrate} charges."
E["{s:1122|Summon Infernal} — главный кулдаун: даёт осколки и усиленный {s:116858|Chaos Bolt}."] = "{s:1122|Summon Infernal} is your main cooldown: it gives shards and empowered {s:116858|Chaos Bolt}."
E["Начало боя («Диаболист»)"] = "Opener (Diabolist)"
E["{s:265321|Soulfire} за 4 секунды, {s:1122|Summon Infernal} с аксессуаром и зельем, {s:17962|Conflagrate}."] = "{s:265321|Soulfire} 4 seconds before, {s:1122|Summon Infernal} with trinket and potion, {s:17962|Conflagrate}."
E["Одна цель: что важнее («Диаболист»)"] = "Single target priority (Diabolist)"
E["1. {s:116858|Chaos Bolt} на прок «Демонического искусства»."] = "1. {s:116858|Chaos Bolt} on a Demonic Art proc."
E["2. Держи {s:348|Immolate}, {s:1122|Summon Infernal}."] = "2. Keep {s:348|Immolate} up, {s:1122|Summon Infernal}."
E["3. {s:17877|Shadowburn} с «Дьявольской жестокостью» или в добивании."] = "3. {s:17877|Shadowburn} with Fiendish Cruelty or in execute."
E["4. {s:116858|Chaos Bolt}, чтобы не переполнять осколки."] = "4. {s:116858|Chaos Bolt} so shards do not cap."
E["5. {s:265321|Soulfire} с «Обратной тягой», {s:17962|Conflagrate} перед 2 зарядами, {s:29722|Incinerate}."] = "5. {s:265321|Soulfire} with Backdraft, {s:17962|Conflagrate} before 2 charges, {s:29722|Incinerate}."
E["{s:80240|Havoc} — как только появилась вторая цель, с полными ресурсами. {s:5740|Rain of Fire} — «Диаболисту» только от 8 целей. {s:428522|Ruination} хорош по кучке."] = "{s:80240|Havoc} as soon as a second target appears, with full resources. {s:5740|Rain of Fire} for Diabolist only on 8+ targets. {s:428522|Ruination} is strong on a group."
E["Крит + искусность"] = "Crit + mastery"
