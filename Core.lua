-- GelbergGuide: гайд по классу прямо в игре
-- Разработчик: alexgelberg
local ADDON_NAME, ns = ...
local L = ns.L

ns.CONTEXTS = {
    { key = "raid", text = "Рейд" },
    { key = "mplus", text = "M+" },
    { key = "delves", text = "Вылазки" },
}
ns.CONTEXT_TEXT = { raid = "Рейд", mplus = "M+", delves = "Вылазки", all = "Везде" }

ns.SLOTS = {
    { key = "HEAD", text = "Голова" },
    { key = "NECK", text = "Шея" },
    { key = "SHOULDER", text = "Плечи" },
    { key = "BACK", text = "Спина" },
    { key = "CHEST", text = "Грудь" },
    { key = "WRIST", text = "Запястья" },
    { key = "HANDS", text = "Кисти рук" },
    { key = "WAIST", text = "Пояс" },
    { key = "LEGS", text = "Ноги" },
    { key = "FEET", text = "Ступни" },
    { key = "FINGER1", text = "Кольцо 1" },
    { key = "FINGER2", text = "Кольцо 2" },
    { key = "TRINKET1", text = "Аксессуар 1" },
    { key = "TRINKET2", text = "Аксессуар 2" },
    { key = "MAINHAND", text = "Правая рука" },
    { key = "OFFHAND", text = "Левая рука" },
}
ns.SLOT_TEXT = {}
ns.RegisterLocalize(ns.CONTEXTS)
ns.RegisterLocalize(ns.CONTEXT_TEXT)
ns.RegisterLocalize(ns.SLOTS)
ns.RegisterLocalize(ns.SLOT_TEXT)
for _, s in ipairs(ns.SLOTS) do ns.SLOT_TEXT[s.key] = s.text end

ns.TIERS = { "S", "A", "B", "C", "D", "DEF" }   -- DEF: защитные, для танков
ns.RegisterLocalize(ns.BASE)

ns.LISTS = {
    enchants = "Чары",
    gems = "Камни",
    consumables = "Расходники",
    crafts = "Крафт",
}
ns.RegisterLocalize(ns.LISTS)

function ns.Print(msg)
    print("|cff40c0ffGelbergGuide|r: " .. msg)
end

local function DeepCopy(v)
    if type(v) ~= "table" then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = DeepCopy(x) end
    return t
end
ns.DeepCopy = DeepCopy

----------------------------------------------------------------------
-- Специализации
----------------------------------------------------------------------
-- Все специализации игры по порядку: { specID, classID, classFile, className, specName, icon }
function ns.GetAllSpecs()
    if ns.allSpecs then return ns.allSpecs end
    local list = {}
    local numClasses = GetNumClasses and GetNumClasses() or 13
    for classID = 1, numClasses do
        local className, classFile = GetClassInfo(classID)
        if className then
            local n = ns.API.GetNumSpecializationsForClassID(classID) or 0
            for i = 1, n do
                local specID, specName, _, icon = GetSpecializationInfoForClassID(classID, i)
                if specID then
                    list[#list + 1] = {
                        specID = specID, classID = classID, classFile = classFile,
                        className = className, specName = specName, icon = icon,
                    }
                end
            end
        end
    end
    ns.allSpecs = list
    return list
end

function ns.GetSpecEntry(specID)
    for i, e in ipairs(ns.GetAllSpecs()) do
        if e.specID == specID then return e, i end
    end
end

function ns.GetPlayerSpecID()
    local idx = ns.API.GetSpecialization and ns.API.GetSpecialization()
    if not idx then return nil end
    return (ns.API.GetSpecializationInfo(idx))
end

-- Деревья героических талантов: номер -> запасное имя, если игра не отдала своё
ns.HERO = {
    [18] = L("Ткач Бездны"),
    [19] = L("Архонт"),
    [20] = L("Оракул"),
    [21] = L("Друид Когтя"),
    [22] = L("Дикий ловчий"),
    [23] = L("Хранитель рощи"),
    [24] = L("Избранник Элуны"),
    [31] = L("Сан'лейн"),
    [32] = L("Всадник Апокалипсиса"),
    [33] = L("Вестник смерти"),
    [34] = L("Опалённый Скверной"),
    [35] = L("Алдрачийский разоритель"),
    [36] = L("Командир чешуи"),
    [37] = L("Формирователь пламени"),
    [38] = L("Хранитель времени"),
    [39] = L("Солнечная ярость"),
    [40] = L("Заклинатель"),
    [41] = L("Морозный огонь"),
    [42] = L("Часовой"),
    [43] = L("Вожак стаи"),
    [44] = L("Тёмный следопыт"),
    [48] = L("Храмовник"),
    [49] = L("Кузнец Света"),
    [50] = L("Вестник солнца"),
    [51] = L("Обманщик"),
    [52] = L("Связанный судьбой"),
    [53] = L("Ловец смерти"),
    [54] = L("Тотемный"),
    [55] = L("Вестник бури"),
    [56] = L("Провидец"),
    [57] = L("Жнец душ"),
    [58] = L("Адский призыватель"),
    [59] = L("Демонопоклонник"),
    [60] = L("Убийца"),
    [61] = L("Горный тан"),
    [62] = L("Колосс"),
    [64] = L("Проводник Небожителей"),
    [65] = L("Шадо-Пан"),
    [66] = L("Мастер гармонии"),
    [124] = L("Аннигилятор"),
    [126] = L("Опалённый Бездной"),
}
-- те же имена в других падежах: встречаются в текстах гайда
local HERO_FORMS = {
    ["Вестника смерти"] = 33,
    ["Алдрачийского разорителя"] = 35,
    ["Аннигилятора"] = 124,
    ["Опалённого Бездной"] = 126,
    ["Избранника Элуны"] = 24,
    ["Хранителя рощи"] = 23,
    ["Друида Когтя"] = 21,
    ["Дикого ловчего"] = 22,
    ["Командира чешуи"] = 36,
    ["Формирователя пламени"] = 37,
    ["Хранителя времени"] = 38,
    ["Вожака стаи"] = 43,
    ["Часового"] = 42,
    ["Солнечную ярость"] = 39,
    ["Заклинателя"] = 40,
    ["Мастера гармонии"] = 66,
    ["Проводника Небожителей"] = 64,
    ["Кузнеца Света"] = 49,
    ["Вестника солнца"] = 50,
    ["Оракула"] = 20,
    ["Ткача Бездны"] = 18,
    ["Архонта"] = 19,
    ["Обманщика"] = 51,
    ["Провидца"] = 56,
    ["Вестника бури"] = 55,
    ["Тотемного"] = 54,
    ["Жнеца душ"] = 57,
    ["Адского призывателя"] = 58,
    ["Демонопоклонника"] = 59,
    ["Демонопоклоннику"] = 59,
    ["Убийцу"] = 60,
    ["Горного тана"] = 61,
    ["Горным таном"] = 61,
}

function ns.GetHeroID()
    if not (C_ClassTalents and C_ClassTalents.GetActiveHeroTalentSpec) then return nil end
    local ok, id = pcall(C_ClassTalents.GetActiveHeroTalentSpec)
    return ok and id or nil
end

-- официальное имя на языке клиента
local heroCache = {}
local function OfficialHero(id)
    if heroCache[id] then return heroCache[id] end
    local configID = C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_ClassTalents.GetActiveConfigID()
    if not configID or not (C_Traits and C_Traits.GetSubTreeInfo) then return nil end
    local ok, info = pcall(C_Traits.GetSubTreeInfo, configID, id)
    local name = ok and info and info.name
    if name and name ~= "" then heroCache[id] = name return name end
end

function ns.HeroName(id)
    return id and (OfficialHero(id) or ns.HERO[id])
end

function ns.GetHeroName() return ns.HeroName(ns.GetHeroID()) end

-- в тексте гайда ставит имена из игры вместо переведённых вручную
local heroByName
function ns.HeroText(text)
    if type(text) ~= "string" then return text end
    if not heroByName then
        heroByName = {}
        for id, name in pairs(ns.HERO) do heroByName[name] = id end
        for name, id in pairs(HERO_FORMS) do heroByName[name] = id end
    end
    return (text:gsub("«(.-)»", function(name)
        local id = heroByName[name]
        local real = id and OfficialHero(id)
        -- имя совпало с игрой: оставляем как есть, с правильным падежом
        if real and real ~= ns.HERO[id] then return "«" .. real .. "»" end
    end))
end

----------------------------------------------------------------------
-- Данные: встроенные + твои правки
----------------------------------------------------------------------
local function Base(specID) return ns.BASE[specID] or {} end
local function Custom(specID) return ns.db.custom[specID] end

local function CustomFor(specID)
    local c = ns.db.custom[specID]
    if not c then
        c = {}
        ns.db.custom[specID] = c
    end
    return c
end

function ns.HasCustom(specID)
    return ns.db.custom[specID] ~= nil and next(ns.db.custom[specID]) ~= nil
end

function ns.HasAnyData(specID)
    return ns.BASE[specID] ~= nil or ns.HasCustom(specID)
end

function ns.GetInfo(specID, field)
    local c = Custom(specID)
    if c and c[field] ~= nil then return c[field] end
    return Base(specID)[field]
end

-- Поля по контенту: сначала точный контент, потом «везде»
local function ByContext(t, ctx)
    if not t then return nil end
    if t[ctx] ~= nil then return t[ctx] end
    return t.all
end

-- Порядок характеристик. Код: c крит, h скорость, m искусность, v универсальность;
-- «=» — равны, «h:22» — до 22%, «h:r700» — до 700 рейтинга.
local STAT_OF = { c = "crit", h = "haste", m = "mastery", v = "vers" }
local STAT_TEXT = { crit = L("Критический удар"), haste = L("Скорость"), mastery = L("Искусность"), vers = L("Универсальность") }
local MAIN_TEXT = { str = L("Сила"), agi = L("Ловкость"), int = L("Интеллект") }

-- код -> { { {k="haste", cap=22}, {k="crit"} }, ... }: группы равных по важности
local function ParseOrder(code)
    local groups = {}
    for part in code:gmatch("[^>]+") do
        local g = {}
        for one in part:gmatch("[^=]+") do
            local k, r, n = one:match("^(%a):?(r?)(%d*)$")
            if k and STAT_OF[k] then
                g[#g + 1] = { k = STAT_OF[k], cap = r == "" and tonumber(n) or nil, rating = r == "r" and tonumber(n) or nil }
            end
        end
        if #g > 0 then groups[#groups + 1] = g end
    end
    return groups
end

-- порядок, который игрок вписал сам: ищем в тексте названия характеристик
local function ParseText(text)
    local groups, seen, n = {}, {}, 0
    for part in text:gmatch("[^>]+") do
        local g = {}
        for one in part:gmatch("[^=]+") do
            for k, name in pairs(STAT_TEXT) do
                if not seen[k] and one:find(name, 1, true) then
                    seen[k] = true
                    n = n + 1
                    g[#g + 1] = { k = k }
                end
            end
        end
        if #g > 0 then groups[#groups + 1] = g end
    end
    return n >= 2 and groups or nil
end

function ns.FormatOrder(specID, code)
    local out = {}
    local o = Base(specID).order
    if o and MAIN_TEXT[o.main] then out[1] = MAIN_TEXT[o.main] end
    for _, g in ipairs(ParseOrder(code)) do
        local t = {}
        for i, s in ipairs(g) do
            t[i] = STAT_TEXT[s.k]
            if s.cap then t[i] = t[i] .. string.format(L(" (до %d%%)"), s.cap) end
            if s.rating then t[i] = t[i] .. string.format(L(" (до %d рейтинга)"), s.rating) end
        end
        out[#out + 1] = table.concat(t, " = ")
    end
    return table.concat(out, " > ")
end

-- встроенный код: сначала под твои героические таланты, потом под режим
function ns.StatCode(specID, ctx)
    local o = Base(specID).order
    if not o then return nil end
    if o.hero and specID == ns.GetPlayerSpecID() then
        local id = ns.GetHeroID()
        local v = id and ByContext(o.hero[id], ctx)
        if v then return v, id end
    end
    return ByContext(o.stats, ctx)
end

function ns.GetStats(specID, ctx)
    local c = Custom(specID)
    local v = c and ByContext(c.stats, ctx)
    if v ~= nil then return v, true end
    local code, hero = ns.StatCode(specID, ctx)
    return code and ns.FormatOrder(specID, code), false, hero
end

-- порядок для танков, если важнее урон
function ns.GetDamageStats(specID, ctx)
    local o = Base(specID).order
    local code = o and ByContext(o.damage, ctx)
    return code and ns.FormatOrder(specID, code)
end

-- вес характеристик по порядку: первая 1, вторая 0.85, третья 0.7, четвёртая 0.4; равные получают среднее
local PLACE = { 1, 0.85, 0.7, 0.4 }
function ns.StatWeights(specID, ctx, cur)
    local c = Custom(specID)
    local text = c and ByContext(c.stats, ctx)
    local groups = text and ParseText(text)
    if not groups then
        local code = ns.StatCode(specID, ctx)
        groups = code and ParseOrder(code)
    end
    if not groups then return { crit = 1, haste = 1, mastery = 1, vers = 0.5 } end
    local w, place = {}, 0
    local last = {}
    for i, g in ipairs(groups) do for _, s in ipairs(g) do last[s.k] = i end end
    for i, g in ipairs(groups) do
        local take = {}
        for _, s in ipairs(g) do
            local full = s.cap and cur and cur[s.k] and cur[s.k] >= s.cap
            -- порог набран: характеристика уходит на своё второе место в списке
            if not w[s.k] and not (full and last[s.k] > i) then take[#take + 1] = { k = s.k, full = full } end
        end
        local sum = 0
        for n = 1, #take do sum = sum + (PLACE[place + n] or 0.4) end
        for _, t in ipairs(take) do
            w[t.k] = sum / #take
            if t.full then w[t.k] = w[t.k] * 0.6 end
        end
        place = place + #take
    end
    for k in pairs(STAT_TEXT) do w[k] = w[k] or 0.4 end
    return w
end

function ns.SetStats(specID, ctx, text)
    local c = CustomFor(specID)
    c.stats = c.stats or {}
    if text == nil or text == "" then
        c.stats[ctx] = nil
    else
        c.stats[ctx] = text
    end
    ns.DataChanged()
end

function ns.GetList(specID, field)
    local c = Custom(specID)
    if c and c[field] then return c[field] end
    return Base(specID)[field] or {}
end

local function EditableList(specID, field)
    local c = CustomFor(specID)
    if not c[field] then c[field] = DeepCopy(Base(specID)[field] or {}) end
    return c[field]
end

function ns.AddToList(specID, field, item, label)
    local list = EditableList(specID, field)
    list[#list + 1] = { label = label or "", item = item }
    ns.DataChanged()
end

function ns.RemoveFromList(specID, field, index)
    local list = EditableList(specID, field)
    table.remove(list, index)
    ns.DataChanged()
end

-- Таланты и заметки к ротации — простые списки
-- встроенные сборки и твои вместе: свои не вытесняют встроенные (custom — номер в твоём списке)
function ns.GetTalents(specID)
    local out, seen = {}, {}
    for _, b in ipairs(Base(specID).talents or {}) do out[#out + 1] = b end
    local c = Custom(specID)
    for i, b in ipairs(c and c.talents or {}) do
        local key = tostring(b.context) .. tostring(b.string)
        if not seen[key] then
            seen[key] = true
            out[#out + 1] = { label = b.label, string = b.string, context = b.context, custom = i }
        end
    end
    return out
end

function ns.AddTalent(specID, label, str, ctx)
    local c = CustomFor(specID)
    c.talents = c.talents or {}
    for _, b in ipairs(c.talents) do
        if b.string == str and b.context == ctx then return end
    end
    c.talents[#c.talents + 1] = { label = label, string = str, context = ctx }
    ns.DataChanged()
end

-- строка талантов, которые стоят сейчас
function ns.CurrentTalentString()
    local id = C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_ClassTalents.GetActiveConfigID()
    if not (id and C_Traits and C_Traits.GenerateImportString) then return nil end
    local ok, res = pcall(C_Traits.GenerateImportString, id)
    if ok and type(res) == "string" and res ~= "" then return res end
end

-- одинаковые ли сборки: заголовок строки (первые 26 знаков) у разных сайтов отличается, его не сравниваем
function ns.SameTalents(a, b)
    if type(a) ~= "string" or type(b) ~= "string" then return false end
    return a:sub(27):gsub("A+$", "") == b:sub(27):gsub("A+$", "")
end

function ns.GetNotes(specID)
    return ns.GetList(specID, "notes")
end

function ns.AddNote(specID, text)
    local list = EditableList(specID, "notes")
    list[#list + 1] = { text = text }
    ns.DataChanged()
end

-- Аксессуары по уровням
function ns.GetTrinkets(specID, ctx)
    local c = Custom(specID)
    local v = c and ByContext(c.trinkets, ctx)
    if v then return v end
    return ByContext(Base(specID).trinkets, ctx) or {}
end

local function EditableByContext(specID, field, ctx)
    local c = CustomFor(specID)
    c[field] = c[field] or {}
    if not c[field][ctx] then
        local base = ByContext(Base(specID)[field], ctx)
        local inherited = ByContext(c[field], ctx)
        c[field][ctx] = DeepCopy(inherited or base or {})
    end
    return c[field][ctx]
end

function ns.AddTrinket(specID, ctx, tier, item)
    local t = EditableByContext(specID, "trinkets", ctx)
    t[tier] = t[tier] or {}
    table.insert(t[tier], item)
    ns.DataChanged()
end

function ns.RemoveTrinket(specID, ctx, tier, index)
    local t = EditableByContext(specID, "trinkets", ctx)
    if t[tier] then table.remove(t[tier], index) end
    ns.DataChanged()
end

-- BiS по слотам
function ns.GetBis(specID, ctx)
    -- «Общий BiS»: лучшее из всех источников, а не только из выбранного режима
    if ns.char and ns.char.bisOverall then ctx = "all" end
    local c = Custom(specID)
    local v = c and ByContext(c.bis, ctx)
    if v then return v end
    return ByContext(Base(specID).bis, ctx) or {}
end

function ns.SetBis(specID, ctx, slot, item)
    local t = EditableByContext(specID, "bis", ctx)
    t[slot] = item
    ns.DataChanged()
end

function ns.ResetCustom(specID)
    ns.db.custom[specID] = nil
    ns.DataChanged()
end

-- Из ссылки на предмет или из числа получаем ID
function ns.ParseItemID(text)
    if not text then return nil end
    local id = text:match("item:(%d+)") or text:match("^%s*(%d+)%s*$")
    return id and tonumber(id)
end

----------------------------------------------------------------------
-- Индекс для подсказок на предметах (только твоя текущая специализация)
----------------------------------------------------------------------
ns.itemIndex = {}

local function AddTag(id, tag)
    if not id then return end
    local t = ns.itemIndex[id]
    if not t then
        t = {}
        ns.itemIndex[id] = t
    end
    for _, x in ipairs(t) do
        if x == tag then return end
    end
    t[#t + 1] = tag
end

function ns.RebuildIndex()
    wipe(ns.itemIndex)
    local specID = ns.GetPlayerSpecID()
    if not specID then return end
    for _, ctx in ipairs(ns.CONTEXTS) do
        local bis = ns.GetBis(specID, ctx.key)
        for slot, id in pairs(bis) do
            AddTag(id, "BiS " .. ctx.text .. " (" .. (ns.SLOT_TEXT[slot] or slot) .. ")")
        end
        local tr = ns.GetTrinkets(specID, ctx.key)
        for _, tier in ipairs(ns.TIERS) do
            for _, id in ipairs(tr[tier] or {}) do
                AddTag(id, L("аксессуар ") .. tier .. L(" в ") .. ctx.text)
            end
        end
    end
    for field, name in pairs(ns.LISTS) do
        for _, e in ipairs(ns.GetList(specID, field)) do
            AddTag(e.item, name:lower() .. ((e.label and e.label ~= "") and (": " .. e.label) or ""))
        end
    end
end

function ns.DataChanged()
    ns.RebuildIndex()
    if ns.Render then ns.Render() end
end

----------------------------------------------------------------------
-- Обмен: экспорт и импорт правок одной специализации
----------------------------------------------------------------------
local PREFIX = "GCX1:"

function ns.Export(specID)
    local E = C_EncodingUtil
    if not (E and E.SerializeCBOR and E.CompressString and E.EncodeBase64) then
        return nil, L("в этой версии игры нет функций для экспорта")
    end
    local data = ns.db.custom[specID]
    if not data or next(data) == nil then
        return nil, L("для этой специализации нет твоих правок")
    end
    local ok, s = pcall(function()
        return PREFIX .. E.EncodeBase64(E.CompressString(E.SerializeCBOR({ v = 1, spec = specID, data = data })))
    end)
    if ok then return s end
    return nil, L("не удалось упаковать данные")
end

function ns.Import(str)
    local E = C_EncodingUtil
    if not (E and E.DeserializeCBOR and E.DecompressString and E.DecodeBase64) then
        return nil, L("в этой версии игры нет функций для импорта")
    end
    str = (str or ""):gsub("%s+", "")
    if str:sub(1, #PREFIX) ~= PREFIX then
        return nil, L("это не строка GelbergGuide")
    end
    local ok, payload = pcall(function()
        return E.DeserializeCBOR(E.DecompressString(E.DecodeBase64(str:sub(#PREFIX + 1))))
    end)
    if not ok or type(payload) ~= "table" or type(payload.spec) ~= "number" or type(payload.data) ~= "table" then
        return nil, L("строка повреждена")
    end
    ns.db.custom[payload.spec] = payload.data
    ns.DataChanged()
    return payload.spec
end

----------------------------------------------------------------------
-- Запуск
----------------------------------------------------------------------
local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_LOGIN")
ev:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
ev:RegisterEvent("TRAIT_CONFIG_UPDATED")
ev:SetScript("OnEvent", function(_, event, unit)
    if event == "PLAYER_LOGIN" then
        GelbergGuideDB = GelbergGuideDB or {}
        GelbergGuideDB.custom = GelbergGuideDB.custom or {}
        GelbergGuideDB.alts = GelbergGuideDB.alts or {}
        GelbergGuideCharDB = GelbergGuideCharDB or {}
        GelbergGuideCharDB.collapsed = GelbergGuideCharDB.collapsed or {}
        GelbergGuideCharDB.context = GelbergGuideCharDB.context or "mplus"
        GelbergGuideCharDB.sources = GelbergGuideCharDB.sources or { mplus = true, raid = true, delves = true, craft = true }
        ns.db = GelbergGuideDB
        ns.char = GelbergGuideCharDB
        if ns.Tools then ns.Tools.Init() end
        ns.SetLanguage(ns.db.lang)
        ns.ApplyLocale()
        ns.RebuildIndex()
        if C_MythicPlus and C_MythicPlus.RequestMapInfo then pcall(C_MythicPlus.RequestMapInfo) end
        if ns.InitUI then ns.InitUI() end
        if ns.InitTooltip then ns.InitTooltip() end
        if ns.InitStatMarks then pcall(ns.InitStatMarks) end
        if ns.InitMinimap then pcall(ns.InitMinimap) end
        ns.Print(L("загружен. Кнопка «Гайд» у окна персонажа или команда /gg"))
        return
    end
    if not ns.db then return end
    if event == "PLAYER_SPECIALIZATION_CHANGED" and unit ~= "player" then return end
    ns.RebuildIndex()
    if ns.OnPlayerSpecChanged then ns.OnPlayerSpecChanged() end
end)

SLASH_GELBERGGUIDE1 = "/gg"
SLASH_GELBERGGUIDE3 = "/gc"
SLASH_GELBERGGUIDE2 = "/gelbergguide"
SlashCmdList.GELBERGGUIDE = function(msg)
    if not ns.db then return end
    local cmd = (msg or ""):lower():match("^(%S*)")
    if cmd == "lang" then
        local arg = (msg or ""):lower():match("^%S+%s+(%S+)")
        if arg == "ru" or arg == "en" or arg == "auto" then ns.ChangeLanguage(arg)
        else ns.Print(L("язык: ") .. ns.lang .. " (ru / en / auto)") end
        return
    end
    if cmd == "simc" then
        if ns.SimC then ns.SimC.Show() end
        return
    end
    if cmd == "hint" then
        local arg = (msg or ""):lower():match("^%S+%s+(%S+)")
        if arg == "off" then ns.Hints.SetEnabled(false) ns.Print(L("подсказка при входе в подземелье выключена"))
        elseif arg == "on" then ns.Hints.SetEnabled(true) ns.Print(L("подсказка при входе в подземелье включена"))
        elseif arg == "test" then
            local last = ns.char.last
            if last and last.sources and last.sources[1] then ns.Hints.Show(last.sources[1])
            else ns.Print(L("сначала нажми «Анализировать» на вкладке «Анализ»")) end
        else ns.Print("/gg hint on | off | test") end
        return
    end
    if cmd == "meter" then
        local arg = (msg or ""):lower():match("^%S+%s+(%S+)")
        local Mt = ns.Meter
        if arg == "on" then Mt.SetEnabled(true) ns.Print(L("счётчик включён"))
        elseif arg == "off" then Mt.SetEnabled(false) ns.Print(L("счётчик выключен"))
        elseif arg == "reset" then Mt.ResetData()
        else ns.Print("/gg meter on | off | reset") end
        return
    end
    if cmd == "rot" then
        local arg = (msg or ""):lower():match("^%S+%s+(%S+)")
        local R = ns.Rotation
        if arg == "on" then R.SetEnabled(true) ns.Print(L("подсказка ротации включена"))
        elseif arg == "off" then R.SetEnabled(false) ns.Print(L("подсказка ротации выключена"))
        elseif arg == "lock" then R.SetLocked(true) ns.Print(L("окно подсказки ротации закреплено"))
        elseif arg == "unlock" then R.SetLocked(false) ns.Print(L("окно подсказки ротации можно двигать"))
        elseif arg == "status" then
            local ok, why = R.Status()
            ns.Print(L("помощник ротации Blizzard: ") .. (ok and L("доступен") or (L("недоступен ") .. tostring(why or ""))))
            if R.Available() then
                local sok, id = pcall(C_AssistedCombat.GetNextCastSpell)
                ns.Print(L("следующее заклинание: ") .. tostring(sok and id or "нет"))
            end
        else ns.Print("/gg rot on | off | lock | unlock | status") end
        return
    end
    if cmd == "ready" then
        local arg = (msg or ""):lower():match("^%S+%s+(%S+)")
        if arg == "off" then ns.db.readyOff = true ns.Print(L("сообщения при проверке готовности выключены")) return end
        if arg == "on" then ns.db.readyOff = nil ns.Print(L("сообщения при проверке готовности включены")) return end
        local list, err = ns.Ready.Check()
        if not list then ns.Print(err or "") return end
        for _, item in ipairs(list) do
            ns.Print((item.ok and "|cff4ddb66+|r " or "|cffff6060-|r ") .. item.text .. ": " .. (item.detail or ""))
        end
        return
    end
    if cmd == "minimap" then
        local hidden = ns.db.minimap and ns.db.minimap.hide
        if ns.SetMinimapShown then ns.SetMinimapShown(hidden and true or false) end
        ns.Print(hidden and L("кнопка у миникарты показана") or L("кнопка у миникарты скрыта"))
        return
    end
    if ns.Tools and ns.Tools.Command(cmd, msg) then return end
    local ok, err = pcall(function() ns.Toggle(false) end)
    if not ok then ns.Print(L("|cffff2020ошибка:|r ") .. tostring(err)) end
end

function GelbergGuide_OnCompartmentClick()
    if ns.Toggle then ns.Toggle(false) end
end
