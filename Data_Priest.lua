-- GelbergGuide: Priest
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Priest Discipline
ns.BASE[256] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Скорость > Искусность > Критический удар > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Чаще всего берут «Оракула», реже «Ткача Бездны».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Искупление лечит раненых союзников от твоего урона. В M+ один {s:194509|Power Word: Radiance} накрывает всю группу.",
            "Главное лечение — {s:1253593|Void Shield}. Держи заряд под большой урон.",
            "После каждого {s:47540|Penance} ставь {s:17|Power Word: Shield} или {s:1253593|Void Shield} — щит будет больше («Благо и горе»).",
        } },
        { title = "Урон: что важнее", lines = {
            "1. {s:589|Shadow Word: Pain} — всегда висит.",
            "2. {s:32379|Shadow Word: Death} на цели ниже 20%.",
            "3. {s:8092|Mind Blast}, затем {s:47540|Penance}.",
            "4. {s:32379|Shadow Word: Death} вне добивания, затем {s:585|Smite}.",
        } },
        { title = "Кулдауны", lines = {
            "{s:472433|Evangelism} — разгон: 5 Искуплений и два мгновенных {s:194509|Power Word: Radiance}. {s:1252217|Shadow Mend} — для сильного лечения одной цели.",
            "{s:33206|Pain Suppression} — танку или тому, кого вот-вот сильно ударят. {s:62618|Power Word: Barrier} — только когда защита действительно нужна.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 240155 },  -- Arcanoweave Spellthread
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 244015 },  -- Silvermoon's Alacrity
        { label = "Оружие", item = 273072 },  -- Rite of the Hash'ey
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
        { label = "Запястья (портняжное дело)", item = 239648 },
        { label = "Пояс (портняжное дело)", item = 239649 },
        { label = "Спина (портняжное дело)", item = 239656 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 21, haste = 32, mastery = 38, vers = 4 },
    statWeights = { crit = 0.7, haste = 1, mastery = 0.85, vers = 0.4 },
    trinkets = { all = { S = { 270167, 270169 }, A = { 280835, 270164, 270162 }, B = { 251792, 248583, 230639, 250214 }, C = { 273649, 273796, 250215, 250255 } } },
    bis = { all = {
        HEAD = 271555,
        NECK = 268265,
        SHOULDER = 271553,
        BACK = 239656,
        CHEST = 271558,
        WRIST = 239648,
        HANDS = 271556,
        WAIST = 239649,
        LEGS = 271554,
        FEET = 268255,
        FINGER1 = 281029,
        FINGER2 = 268266,
        TRINKET1 = 270162,
        TRINKET2 = 270167,
        MAINHAND = 271092,
        OFFHAND = 245769,
    } },
}

-- Priest Holy
ns.BASE[257] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Скорость > Критический удар > Искусность > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-лекари берут «Оракула».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Основа лечения в M+ — {s:2050|Holy Word: Serenity}. После него следующая {s:2061|Flash Heal} становится «Благословением» — трать её быстро.",
            "Весь цикл простой: {s:2050|Holy Word: Serenity}, {s:33076|Prayer of Mending} и {s:2061|Flash Heal}.",
        } },
        { title = "Лечение: что важнее", lines = {
            "1. {s:33076|Prayer of Mending} при 2 зарядах, {s:2050|Holy Word: Serenity} при 2 зарядах.",
            "2. «Благословение» (усиленная {s:2061|Flash Heal}).",
            "3. {s:33076|Prayer of Mending}, {s:2050|Holy Word: Serenity}.",
            "4. {s:132157|Holy Nova} (с «Вспышкой света»), затем {s:2061|Flash Heal}.",
        } },
        { title = "Урон и кулдауны", lines = {
            "Урон: {s:88625|Holy Word: Chastise}, {s:14914|Holy Fire}, {s:585|Smite} (или {s:132157|Holy Nova} от 4 целей).",
            "{s:200183|Apotheosis} — главный кулдаун: жми как можно больше Слов Света. {s:64843|Divine Hymn} — массовое лечение, {s:47788|Guardian Spirit} — спасти танка, {s:10060|Power Infusion} — бойцу под его кулдаун.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 240133 },  -- Sunfire Silk Spellthread
        { label = "Ступни", item = 243983 },  -- Shaladrassil's Roots
        { label = "Кольца", item = 244017 },  -- Silvermoon's Tenacity
        { label = "Оружие", item = 244029 },  -- Acuity of the Ren'dorei
    },
    gems = {
        { label = "Главный камень", item = 240983 },
        { label = "Крит + универсальность", item = 240910 },
        { label = "Универсальность + скорость", item = 240916 },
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
        { label = "Запястья (портняжное дело)", item = 239648 },
        { label = "Пояс (портняжное дело)", item = 239649 },
        { label = "Кольцо (ювелирное дело)", item = 240949 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 24, haste = 27, mastery = 21, vers = 10 },
    statWeights = { crit = 0.85, haste = 1, mastery = 0.7, vers = 0.4 },
    trinkets = { all = { S = { 270162, 270164 }, A = { 270167, 270169, 250214, 250215, 280835 }, B = { 248583, 251792 }, C = { 230639, 250255, 273649, 273796 } } },
    bis = { all = {
        HEAD = 271555,
        NECK = 268265,
        SHOULDER = 271553,
        BACK = 268253,
        CHEST = 271558,
        WRIST = 239648,
        HANDS = 271556,
        WAIST = 239649,
        LEGS = 271554,
        FEET = 268255,
        FINGER1 = 268266,
        FINGER2 = 240949,
        TRINKET1 = 270162,
        TRINKET2 = 270164,
        MAINHAND = 271092,
        OFFHAND = 245769,
    } },
}

-- Priest Shadow
ns.BASE[258] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Искусность > Скорость > Критический удар > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Чаще берут «Архонта» (примерно 3 из 4), реже «Ткача Бездны».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Ставь периодические заклинания до {s:228260|Voidform}, чтобы не тратить на них время в окне.",
            "Обновляй {s:34914|Vampiric Touch} и {s:589|Shadow Word: Pain} в последние 30% длительности. В движении — мгновенные: {s:335467|Shadow Word: Madness}, {s:589|Shadow Word: Pain}, {s:32379|Shadow Word: Death}, {s:1227280|Tentacle Slam}.",
        } },
        { title = "Начало боя («Архонт»)", lines = {
            "{s:8092|Mind Blast}, {s:1227280|Tentacle Slam}, {s:589|Shadow Word: Pain}, {s:120644|Halo}, {s:1242173|Void Volley}, {s:228260|Voidform}, {s:10060|Power Infusion} с аксессуаром и зельем, {s:335467|Shadow Word: Madness}, {s:1242173|Void Volley}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. Держи {s:34914|Vampiric Touch} (через {s:1227280|Tentacle Slam} или вручную).",
            "2. {s:120644|Halo}, {s:228260|Voidform}, {s:10060|Power Infusion}.",
            "3. {s:335467|Shadow Word: Madness}, если не висит или почти полное Безумие.",
            "4. {s:1227280|Tentacle Slam} перед переполнением зарядов, {s:8092|Mind Blast}.",
            "5. {s:391403|Mind Flay: Insanity} под {s:335467|Shadow Word: Madness}, {s:32379|Shadow Word: Death} ниже 20%, {s:1242173|Void Volley}.",
            "6. {s:15407|Mind Flay} — прерывай, как только готово что-то другое.",
        } },
        { title = "Несколько целей", lines = {
            "Порядок тот же, но держи {s:34914|Vampiric Touch} и {s:589|Shadow Word: Pain} на всех, кто проживёт дольше. Сначала раскидай {s:34914|Vampiric Touch}, потом жми большие кулдауны.",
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
        { label = "Скорость + крит", item = 240890 },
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
        { label = "Запястья (портняжное дело)", item = 239648 },
        { label = "Пояс (портняжное дело)", item = 239649 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 21, haste = 26, mastery = 18, vers = 2 },
    statWeights = { crit = 0.7, haste = 0.85, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 281215 }, A = { 250215, 273796, 270167, 270164 }, B = { 270169, 250214 }, C = { 248583, 251792 } } },
    bis = { all = {
        HEAD = 271555,
        NECK = 268265,
        SHOULDER = 271553,
        BACK = 268253,
        CHEST = 271558,
        WRIST = 239648,
        HANDS = 271556,
        WAIST = 239649,
        LEGS = 271554,
        FEET = 268255,
        FINGER1 = 281029,
        FINGER2 = 268249,
        TRINKET1 = 281215,
        TRINKET2 = 270169,
        MAINHAND = 271092,
        OFFHAND = 268197,
    } },
}

-- English
E["Интеллект > Скорость > Искусность > Критический удар > Универсальность"] = "Intellect > Haste > Mastery > Critical Strike > Versatility"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["Чаще всего берут «Оракула», реже «Ткача Бездны»."] = "Most take Oracle, some take Voidweaver."
E["Главное правило"] = "The main rule"
E["Искупление лечит раненых союзников от твоего урона. В M+ один {s:194509|Power Word: Radiance} накрывает всю группу."] = "Atonement heals injured allies from your damage. In M+ a single {s:194509|Power Word: Radiance} covers the whole group."
E["Главное лечение — {s:1253593|Void Shield}. Держи заряд под большой урон."] = "Your main heal is {s:1253593|Void Shield}. Keep a charge for big damage."
E["После каждого {s:47540|Penance} ставь {s:17|Power Word: Shield} или {s:1253593|Void Shield} — щит будет больше («Благо и горе»)."] = "After each {s:47540|Penance} cast {s:17|Power Word: Shield} or {s:1253593|Void Shield} - the shield is bigger (Weal and Woe)."
E["Урон: что важнее"] = "Damage priority"
E["1. {s:589|Shadow Word: Pain} — всегда висит."] = "1. {s:589|Shadow Word: Pain} - always up."
E["2. {s:32379|Shadow Word: Death} на цели ниже 20%."] = "2. {s:32379|Shadow Word: Death} on targets below 20%."
E["3. {s:8092|Mind Blast}, затем {s:47540|Penance}."] = "3. {s:8092|Mind Blast}, then {s:47540|Penance}."
E["4. {s:32379|Shadow Word: Death} вне добивания, затем {s:585|Smite}."] = "4. {s:32379|Shadow Word: Death} outside execute, then {s:585|Smite}."
E["Кулдауны"] = "Cooldowns"
E["{s:472433|Evangelism} — разгон: 5 Искуплений и два мгновенных {s:194509|Power Word: Radiance}. {s:1252217|Shadow Mend} — для сильного лечения одной цели."] = "{s:472433|Evangelism} is your ramp: 5 Atonements and two instant {s:194509|Power Word: Radiance}. {s:1252217|Shadow Mend} is for heavy single-target healing."
E["{s:33206|Pain Suppression} — танку или тому, кого вот-вот сильно ударят. {s:62618|Power Word: Barrier} — только когда защита действительно нужна."] = "{s:33206|Pain Suppression} on the tank or anyone about to take a big hit. {s:62618|Power Word: Barrier} only when the damage reduction really matters."
E["Голова"] = "Head"
E["Плечи"] = "Shoulders"
E["Грудь"] = "Chest"
E["Ноги"] = "Legs"
E["Ступни"] = "Feet"
E["Кольца"] = "Rings"
E["Оружие"] = "Weapon"
E["Главный камень"] = "Main gem"
E["Скорость + крит"] = "Haste + crit"
E["Скорость + искусность"] = "Haste + mastery"
E["Еда"] = "Food"
E["Еда (замена)"] = "Food (alternative)"
E["Настой"] = "Flask"
E["Настой (замена)"] = "Flask (alternative)"
E["Боевое зелье"] = "Combat potion"
E["Боевое зелье (замена)"] = "Combat potion (alternative)"
E["Зелье здоровья"] = "Health potion"
E["Зелье маны"] = "Mana potion"
E["Масло для оружия"] = "Weapon oil"
E["Руна усиления"] = "Augment rune"
E["Запястья (портняжное дело)"] = "Wrists (tailoring)"
E["Пояс (портняжное дело)"] = "Waist (tailoring)"
E["Спина (портняжное дело)"] = "Back (tailoring)"
E["murlok.io: топ-50 M+, сезон 2"] = "murlok.io: top 50 M+, season 2"
E["Интеллект > Скорость > Критический удар > Искусность > Универсальность"] = "Intellect > Haste > Critical Strike > Mastery > Versatility"
E["Почти все топ-лекари берут «Оракула»."] = "Almost every top healer takes Oracle."
E["Основа лечения в M+ — {s:2050|Holy Word: Serenity}. После него следующая {s:2061|Flash Heal} становится «Благословением» — трать её быстро."] = "The core of M+ healing is {s:2050|Holy Word: Serenity}. After it your next {s:2061|Flash Heal} becomes Benediction - spend it quickly."
E["Весь цикл простой: {s:2050|Holy Word: Serenity}, {s:33076|Prayer of Mending} и {s:2061|Flash Heal}."] = "The whole loop is simple: {s:2050|Holy Word: Serenity}, {s:33076|Prayer of Mending} and {s:2061|Flash Heal}."
E["Лечение: что важнее"] = "Healing priority"
E["1. {s:33076|Prayer of Mending} при 2 зарядах, {s:2050|Holy Word: Serenity} при 2 зарядах."] = "1. {s:33076|Prayer of Mending} at 2 charges, {s:2050|Holy Word: Serenity} at 2 charges."
E["2. «Благословение» (усиленная {s:2061|Flash Heal})."] = "2. Benediction (empowered {s:2061|Flash Heal})."
E["4. {s:132157|Holy Nova} (с «Вспышкой света»), затем {s:2061|Flash Heal}."] = "4. {s:132157|Holy Nova} (with Lightburst), then {s:2061|Flash Heal}."
E["Урон и кулдауны"] = "Damage and cooldowns"
E["Урон: {s:88625|Holy Word: Chastise}, {s:14914|Holy Fire}, {s:585|Smite} (или {s:132157|Holy Nova} от 4 целей)."] = "Damage: {s:88625|Holy Word: Chastise}, {s:14914|Holy Fire}, {s:585|Smite} (or {s:132157|Holy Nova} on 4+ targets)."
E["{s:200183|Apotheosis} — главный кулдаун: жми как можно больше Слов Света. {s:64843|Divine Hymn} — массовое лечение, {s:47788|Guardian Spirit} — спасти танка, {s:10060|Power Infusion} — бойцу под его кулдаун."] = "{s:200183|Apotheosis} is your main cooldown: cast as many Holy Words as you can. {s:64843|Divine Hymn} for group healing, {s:47788|Guardian Spirit} to save the tank, {s:10060|Power Infusion} on a DPS during their cooldown."
E["Крит + универсальность"] = "Crit + versatility"
E["Универсальность + скорость"] = "Versatility + haste"
E["Кольцо (ювелирное дело)"] = "Ring (jewelcrafting)"
E["Интеллект > Искусность > Скорость > Критический удар > Универсальность"] = "Intellect > Mastery > Haste > Critical Strike > Versatility"
E["Чаще берут «Архонта» (примерно 3 из 4), реже «Ткача Бездны»."] = "Most take Archon (about 3 of 4), the rest Voidweaver."
E["Ставь периодические заклинания до {s:228260|Voidform}, чтобы не тратить на них время в окне."] = "Apply your DoTs before {s:228260|Voidform} so you do not waste time on them inside the window."
E["Обновляй {s:34914|Vampiric Touch} и {s:589|Shadow Word: Pain} в последние 30% длительности. В движении — мгновенные: {s:335467|Shadow Word: Madness}, {s:589|Shadow Word: Pain}, {s:32379|Shadow Word: Death}, {s:1227280|Tentacle Slam}."] = "Refresh {s:34914|Vampiric Touch} and {s:589|Shadow Word: Pain} in the last 30% of their duration. While moving use instants: {s:335467|Shadow Word: Madness}, {s:589|Shadow Word: Pain}, {s:32379|Shadow Word: Death}, {s:1227280|Tentacle Slam}."
E["Начало боя («Архонт»)"] = "Opener (Archon)"
E["{s:8092|Mind Blast}, {s:1227280|Tentacle Slam}, {s:589|Shadow Word: Pain}, {s:120644|Halo}, {s:1242173|Void Volley}, {s:228260|Voidform}, {s:10060|Power Infusion} с аксессуаром и зельем, {s:335467|Shadow Word: Madness}, {s:1242173|Void Volley}."] = "{s:8092|Mind Blast}, {s:1227280|Tentacle Slam}, {s:589|Shadow Word: Pain}, {s:120644|Halo}, {s:1242173|Void Volley}, {s:228260|Voidform}, {s:10060|Power Infusion} with trinket and potion, {s:335467|Shadow Word: Madness}, {s:1242173|Void Volley}."
E["Одна цель: что важнее"] = "Single target priority"
E["1. Держи {s:34914|Vampiric Touch} (через {s:1227280|Tentacle Slam} или вручную)."] = "1. Keep {s:34914|Vampiric Touch} up (via {s:1227280|Tentacle Slam} or by hand)."
E["3. {s:335467|Shadow Word: Madness}, если не висит или почти полное Безумие."] = "3. {s:335467|Shadow Word: Madness} if it is missing or Insanity is nearly capped."
E["4. {s:1227280|Tentacle Slam} перед переполнением зарядов, {s:8092|Mind Blast}."] = "4. {s:1227280|Tentacle Slam} before capping charges, {s:8092|Mind Blast}."
E["5. {s:391403|Mind Flay: Insanity} под {s:335467|Shadow Word: Madness}, {s:32379|Shadow Word: Death} ниже 20%, {s:1242173|Void Volley}."] = "5. {s:391403|Mind Flay: Insanity} during {s:335467|Shadow Word: Madness}, {s:32379|Shadow Word: Death} below 20%, {s:1242173|Void Volley}."
E["6. {s:15407|Mind Flay} — прерывай, как только готово что-то другое."] = "6. {s:15407|Mind Flay} - cut it as soon as anything else is ready."
E["Несколько целей"] = "Multiple targets"
E["Порядок тот же, но держи {s:34914|Vampiric Touch} и {s:589|Shadow Word: Pain} на всех, кто проживёт дольше. Сначала раскидай {s:34914|Vampiric Touch}, потом жми большие кулдауны."] = "Same order, but keep {s:34914|Vampiric Touch} and {s:589|Shadow Word: Pain} on everything that lives a while. Spread {s:34914|Vampiric Touch} first, then press big cooldowns."
E["Крит + скорость"] = "Crit + haste"
