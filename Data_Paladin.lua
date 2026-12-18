-- GelbergGuide: Paladin
local ADDON_NAME, ns = ...
ns.BASE = ns.BASE or {}
local E = ns.EN

-- Paladin Holy
ns.BASE[65] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Интеллект > Скорость > Критический удар > Универсальность > Искусность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-лекари берут «Кузнеца Света».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Набирай и трать Силу Света как можно чаще — на этом держится весь урон и лечение.",
            "Силу Света трать в основном на {s:156322|Eternal Flame}. Если цели полные, лучше {s:85222|Light of Dawn}.",
            "{s:82326|Holy Light} дорогой: только когда нужно лечение, а Силы Света и прока «Прилива Света» нет.",
        } },
        { title = "Лечение: что важнее", lines = {
            "1. Потрать Силу Света, если её 5 ({s:156322|Eternal Flame} или {s:85222|Light of Dawn}).",
            "2. {s:375576|Divine Toll}.",
            "3. {s:19750|Flash of Light} с проком «Прилива Света».",
            "4. {s:20473|Holy Shock}.",
            "5. Потрать Силу Света, затем {s:20271|Judgment}.",
        } },
        { title = "Урон и кулдауны", lines = {
            "Если лечить некого, трать Силу Света на {s:53600|Shield of the Righteous} — это урон и немного маны. {s:20271|Judgment} в M+ — на откате.",
            "{s:31884|Avenging Wrath} — на откате или под тяжёлый момент. {s:31821|Aura Mastery} — прямо перед большим уроном по группе. {s:200025|Beacon of Virtue} — экономно, он быстро тратит ману.",
        } },
    },
    enchants = {
        { label = "Голова", item = 244007 },  -- Empowered Rune of Avoidance
        { label = "Плечи", item = 243991 },  -- Amirdrassil's Grace
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 240133 },  -- Sunfire Silk Spellthread
        { label = "Ступни", item = 243953 },  -- Lynx's Dexterity
        { label = "Кольца", item = 244015 },  -- Silvermoon's Alacrity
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
        { label = "Запястья (кузнечное дело)", item = 237834 },
        { label = "Кольцо (ювелирное дело)", item = 240949 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 26, haste = 26, mastery = 41, vers = 12 },
    statWeights = { crit = 0.85, haste = 1, mastery = 0.4, vers = 0.7 },
    trinkets = { all = { S = { 270162, 281215, 270164 }, A = { 270167, 280835, 250255, 250215, 250214, 270169 }, B = { 270171, 248583, 251792, 273796, 273649, 250248, 245829 }, C = { 250254, 193757 } } },
    bis = { all = {
        HEAD = 271465,
        NECK = 268265,
        SHOULDER = 271463,
        BACK = 268248,
        CHEST = 271468,
        WRIST = 237834,
        HANDS = 271466,
        WAIST = 271445,
        LEGS = 271464,
        FEET = 268245,
        FINGER1 = 240949,
        FINGER2 = 268266,
        TRINKET1 = 270162,
        TRINKET2 = 270171,
        MAINHAND = 268210,
        OFFHAND = 268196,
    } },
}

-- Paladin Protection
ns.BASE[66] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Сила > Критический удар > Скорость > Искусность > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Почти все топ-танки берут «Кузнеца Света».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "{s:53600|Shield of the Righteous} должен висеть почти всегда — это твоя основная защита.",
            "{s:85673|Word of Glory} — главное лечение. Жми его, когда он бесплатный («Сияющий свет»), а Силу Света оставляй на {s:53600|Shield of the Righteous}.",
            "{s:31884|Avenging Wrath} — почти на откате. {s:31850|Ardent Defender} — короткая защита, {s:86659|Guardian of Ancient Kings} — большая.",
        } },
        { title = "Начало боя", lines = {
            "До пулла {s:26573|Consecration} и {s:204019|Blessed Hammer}. Затем {s:31884|Avenging Wrath}, {s:31935|Avenger's Shield}, {s:24275|Hammer of Wrath}, {s:53600|Shield of the Righteous}, {s:375576|Divine Toll}.",
        } },
        { title = "Порядок («Кузнец Света»)", lines = {
            "1. {s:53600|Shield of the Righteous}, чтобы не переполнять Силу Света.",
            "2. {s:24275|Hammer of Wrath} при 2 зарядах.",
            "3. {s:31935|Avenger's Shield} на 2+ целях или при проке.",
            "4. {s:24275|Hammer of Wrath}, затем {s:432472|Sacred Weapon}, если бафф кончается.",
            "5. {s:20271|Judgment}, затем {s:432459|Holy Bulwark} при 2 зарядах.",
            "6. {s:31935|Avenger's Shield}, {s:204019|Blessed Hammer}, {s:26573|Consecration}.",
        } },
    },
    enchants = {
        { label = "Голова", item = 243951 },  -- Empowered Hex of Leeching
        { label = "Плечи", item = 244021 },  -- Silvermoon's Mending
        { label = "Грудь", item = 243977 },  -- Mark of the Worldsoul
        { label = "Ноги", item = 244641 },  -- Forest Hunter's Armor Kit
        { label = "Ступни", item = 243983 },  -- Shaladrassil's Roots
        { label = "Кольца", item = 243957 },  -- Eyes of the Eagle
        { label = "Оружие", item = 244029 },  -- Acuity of the Ren'dorei
    },
    gems = {
        { label = "Главный камень", item = 240983 },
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
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 32, haste = 29, mastery = 30, vers = 4 },
    statWeights = { crit = 1, haste = 0.85, mastery = 0.7, vers = 0.4 },
    trinkets = { all = { S = { 270164, 270173, 270175, 270165, 270168 }, A = { 273796, 270163, 281215, 280617, 273797, 158367, 250259, 250245, 250229 }, B = { 250228, 273795, 193762 }, C = { 241340, 250238, 193757 } } },
    bis = { all = {
        HEAD = 271465,
        NECK = 268265,
        SHOULDER = 271463,
        BACK = 268253,
        CHEST = 271468,
        WRIST = 237834,
        HANDS = 271466,
        WAIST = 268259,
        LEGS = 271464,
        FEET = 237828,
        FINGER1 = 281029,
        FINGER2 = 240949,
        TRINKET1 = 281215,
        TRINKET2 = 270173,
        MAINHAND = 268209,
        OFFHAND = 268196,
    } },
}

-- Paladin Retribution
ns.BASE[70] = {
    source = "murlok.io, Method.gg",
    updated = "18.12.2026",
    patch = "12.1.7",
    stats = { all = "Сила > Искусность > Критический удар > Скорость > Универсальность" },
    statsNote = "Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots.",
    heroNote = "Все топ-игроки в M+ берут «Вестника солнца».",
    talents = {},
    rotation = {
        { title = "Главное правило", lines = {
            "Генераторы важнее трат, но Силу Света не переполняй.",
            "Под {s:31884|Avenging Wrath} и {s:343527|Execution Sentence} трать как можно больше Силы Света.",
        } },
        { title = "Начало боя", lines = {
            "{s:184575|Blade of Justice}, {s:31884|Avenging Wrath} с аксессуарами и зельем, {s:343527|Execution Sentence}, {s:255937|Wake of Ashes}, {s:383328|Final Verdict} дважды, {s:375576|Divine Toll}.",
        } },
        { title = "Одна цель: что важнее", lines = {
            "1. {s:31884|Avenging Wrath} и {s:343527|Execution Sentence}.",
            "2. {s:53385|Divine Storm} с проком «Божественного арбитра» при 5 Силы Света.",
            "3. {s:383328|Final Verdict} при 5 Силы Света.",
            "4. {s:24275|Hammer of Wrath} при 2 зарядах, {s:255937|Wake of Ashes}, {s:375576|Divine Toll}.",
            "5. {s:184575|Blade of Justice}, {s:383328|Final Verdict} при 4.",
            "6. {s:20271|Judgment} / {s:24275|Hammer of Wrath}, {s:383328|Final Verdict} при 3, {s:407480|Templar Strike}.",
        } },
        { title = "Несколько целей", lines = {
            "Тот же порядок, но вместо {s:383328|Final Verdict} трать Силу Света на {s:53385|Divine Storm}.",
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
        { label = "Скорость + искусность", item = 240892 },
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
        { label = "Запястья (кузнечное дело)", item = 237834 },
        { label = "Ступни (кузнечное дело)", item = 237828 },
        { label = "Кольцо (ювелирное дело)", item = 251513 },
    },
    statTargets = { source = "murlok.io: топ-50 M+, сезон 2", crit = 31, haste = 21, mastery = 52, vers = 3 },
    statWeights = { crit = 0.85, haste = 0.7, mastery = 1, vers = 0.4 },
    trinkets = { all = { S = { 270173, 270175 }, A = {}, B = { 270164, 270165, 273796, 193762, 270168, 281215 }, C = { 250259, 250228, 270163, 158367, 250229, 273797, 250245, 246304, 246305, 251792, 274493 } } },
    bis = { all = {
        HEAD = 271465,
        NECK = 268265,
        SHOULDER = 271463,
        BACK = 268253,
        CHEST = 271468,
        WRIST = 237834,
        HANDS = 271466,
        WAIST = 268259,
        LEGS = 271464,
        FEET = 237828,
        FINGER1 = 281029,
        FINGER2 = 251513,
        TRINKET1 = 270175,
        TRINKET2 = 270173,
        MAINHAND = 268213,
    } },
}

-- English
E["Интеллект > Скорость > Критический удар > Универсальность > Искусность"] = "Intellect > Haste > Critical Strike > Versatility > Mastery"
E["Порядок — по данным 50 лучших игроков в M+. Разница между соседними характеристиками небольшая: для точного ответа просимулируй персонажа в Raidbots."] = "Order taken from the top 50 players in M+. Neighbouring stats are close: for an exact answer, sim your character on Raidbots."
E["Почти все топ-лекари берут «Кузнеца Света»."] = "Almost every top healer takes Lightsmith."
E["Главное правило"] = "The main rule"
E["Набирай и трать Силу Света как можно чаще — на этом держится весь урон и лечение."] = "Generate and spend Holy Power as often as possible - all your healing and damage relies on it."
E["Силу Света трать в основном на {s:156322|Eternal Flame}. Если цели полные, лучше {s:85222|Light of Dawn}."] = "Spend Holy Power mostly on {s:156322|Eternal Flame}. If nobody needs it, use {s:85222|Light of Dawn} instead."
E["{s:82326|Holy Light} дорогой: только когда нужно лечение, а Силы Света и прока «Прилива Света» нет."] = "{s:82326|Holy Light} is expensive: use it only when healing is needed and you have no Holy Power or Infusion of Light."
E["Лечение: что важнее"] = "Healing priority"
E["1. Потрать Силу Света, если её 5 ({s:156322|Eternal Flame} или {s:85222|Light of Dawn})."] = "1. Spend Holy Power at 5 ({s:156322|Eternal Flame} or {s:85222|Light of Dawn})."
E["3. {s:19750|Flash of Light} с проком «Прилива Света»."] = "3. {s:19750|Flash of Light} with an Infusion of Light proc."
E["5. Потрать Силу Света, затем {s:20271|Judgment}."] = "5. Spend Holy Power, then {s:20271|Judgment}."
E["Урон и кулдауны"] = "Damage and cooldowns"
E["Если лечить некого, трать Силу Света на {s:53600|Shield of the Righteous} — это урон и немного маны. {s:20271|Judgment} в M+ — на откате."] = "If nobody needs healing, spend Holy Power on {s:53600|Shield of the Righteous} - damage and a bit of mana. {s:20271|Judgment} on cooldown in M+."
E["{s:31884|Avenging Wrath} — на откате или под тяжёлый момент. {s:31821|Aura Mastery} — прямо перед большим уроном по группе. {s:200025|Beacon of Virtue} — экономно, он быстро тратит ману."] = "{s:31884|Avenging Wrath} on cooldown or for a heavy moment. {s:31821|Aura Mastery} right before big group damage. {s:200025|Beacon of Virtue} sparingly - it drains mana fast."
E["Голова"] = "Head"
E["Плечи"] = "Shoulders"
E["Грудь"] = "Chest"
E["Ноги"] = "Legs"
E["Ступни"] = "Feet"
E["Кольца"] = "Rings"
E["Оружие"] = "Weapon"
E["Главный камень"] = "Main gem"
E["Универсальность + скорость"] = "Versatility + haste"
E["Скорость + универсальность"] = "Haste + versatility"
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
E["Запястья (кузнечное дело)"] = "Wrists (blacksmithing)"
E["Кольцо (ювелирное дело)"] = "Ring (jewelcrafting)"
E["murlok.io: топ-50 M+, сезон 2"] = "murlok.io: top 50 M+, season 2"
E["Сила > Критический удар > Скорость > Искусность > Универсальность"] = "Strength > Critical Strike > Haste > Mastery > Versatility"
E["Почти все топ-танки берут «Кузнеца Света»."] = "Almost every top tank takes Lightsmith."
E["{s:53600|Shield of the Righteous} должен висеть почти всегда — это твоя основная защита."] = "Keep {s:53600|Shield of the Righteous} up almost all the time - it is your main mitigation."
E["{s:85673|Word of Glory} — главное лечение. Жми его, когда он бесплатный («Сияющий свет»), а Силу Света оставляй на {s:53600|Shield of the Righteous}."] = "{s:85673|Word of Glory} is your main heal. Cast it when it is free (Shining Light) and keep Holy Power for {s:53600|Shield of the Righteous}."
E["{s:31884|Avenging Wrath} — почти на откате. {s:31850|Ardent Defender} — короткая защита, {s:86659|Guardian of Ancient Kings} — большая."] = "{s:31884|Avenging Wrath} almost on cooldown. {s:31850|Ardent Defender} is the short defensive, {s:86659|Guardian of Ancient Kings} the big one."
E["Начало боя"] = "Opener"
E["До пулла {s:26573|Consecration} и {s:204019|Blessed Hammer}. Затем {s:31884|Avenging Wrath}, {s:31935|Avenger's Shield}, {s:24275|Hammer of Wrath}, {s:53600|Shield of the Righteous}, {s:375576|Divine Toll}."] = "Before the pull {s:26573|Consecration} and {s:204019|Blessed Hammer}. Then {s:31884|Avenging Wrath}, {s:31935|Avenger's Shield}, {s:24275|Hammer of Wrath}, {s:53600|Shield of the Righteous}, {s:375576|Divine Toll}."
E["Порядок («Кузнец Света»)"] = "Priority (Lightsmith)"
E["1. {s:53600|Shield of the Righteous}, чтобы не переполнять Силу Света."] = "1. {s:53600|Shield of the Righteous} so Holy Power does not cap."
E["2. {s:24275|Hammer of Wrath} при 2 зарядах."] = "2. {s:24275|Hammer of Wrath} at 2 charges."
E["3. {s:31935|Avenger's Shield} на 2+ целях или при проке."] = "3. {s:31935|Avenger's Shield} on 2+ targets or with a proc."
E["4. {s:24275|Hammer of Wrath}, затем {s:432472|Sacred Weapon}, если бафф кончается."] = "4. {s:24275|Hammer of Wrath}, then {s:432472|Sacred Weapon} if its buff is running out."
E["5. {s:20271|Judgment}, затем {s:432459|Holy Bulwark} при 2 зарядах."] = "5. {s:20271|Judgment}, then {s:432459|Holy Bulwark} at 2 charges."
E["Скорость + крит"] = "Haste + crit"
E["Крит + скорость"] = "Crit + haste"
E["Ступни (кузнечное дело)"] = "Feet (blacksmithing)"
E["Сила > Искусность > Критический удар > Скорость > Универсальность"] = "Strength > Mastery > Critical Strike > Haste > Versatility"
E["Все топ-игроки в M+ берут «Вестника солнца»."] = "Every top M+ player takes Herald of the Sun."
E["Генераторы важнее трат, но Силу Света не переполняй."] = "Generators come before spenders, but never cap Holy Power."
E["Под {s:31884|Avenging Wrath} и {s:343527|Execution Sentence} трать как можно больше Силы Света."] = "During {s:31884|Avenging Wrath} and {s:343527|Execution Sentence} spend as much Holy Power as you can."
E["{s:184575|Blade of Justice}, {s:31884|Avenging Wrath} с аксессуарами и зельем, {s:343527|Execution Sentence}, {s:255937|Wake of Ashes}, {s:383328|Final Verdict} дважды, {s:375576|Divine Toll}."] = "{s:184575|Blade of Justice}, {s:31884|Avenging Wrath} with trinkets and potion, {s:343527|Execution Sentence}, {s:255937|Wake of Ashes}, {s:383328|Final Verdict} twice, {s:375576|Divine Toll}."
E["Одна цель: что важнее"] = "Single target priority"
E["1. {s:31884|Avenging Wrath} и {s:343527|Execution Sentence}."] = "1. {s:31884|Avenging Wrath} and {s:343527|Execution Sentence}."
E["2. {s:53385|Divine Storm} с проком «Божественного арбитра» при 5 Силы Света."] = "2. {s:53385|Divine Storm} with a Divine Arbiter proc at 5 Holy Power."
E["3. {s:383328|Final Verdict} при 5 Силы Света."] = "3. {s:383328|Final Verdict} at 5 Holy Power."
E["4. {s:24275|Hammer of Wrath} при 2 зарядах, {s:255937|Wake of Ashes}, {s:375576|Divine Toll}."] = "4. {s:24275|Hammer of Wrath} at 2 charges, {s:255937|Wake of Ashes}, {s:375576|Divine Toll}."
E["5. {s:184575|Blade of Justice}, {s:383328|Final Verdict} при 4."] = "5. {s:184575|Blade of Justice}, {s:383328|Final Verdict} at 4."
E["6. {s:20271|Judgment} / {s:24275|Hammer of Wrath}, {s:383328|Final Verdict} при 3, {s:407480|Templar Strike}."] = "6. {s:20271|Judgment} / {s:24275|Hammer of Wrath}, {s:383328|Final Verdict} at 3, {s:407480|Templar Strike}."
E["Несколько целей"] = "Multiple targets"
E["Тот же порядок, но вместо {s:383328|Final Verdict} трать Силу Света на {s:53385|Divine Storm}."] = "Same order, but spend Holy Power on {s:53385|Divine Storm} instead of {s:383328|Final Verdict}."
E["Скорость + искусность"] = "Haste + mastery"
