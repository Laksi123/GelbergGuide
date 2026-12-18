-- GelbergGuide: общие помощники для анализа
--  * пересчёт рейтингов предмета в проценты (что даст замена)
--  * тир и катализатор
--  * сохранение результата анализа: подсказка при входе в подземелье и список персонажей
local ADDON_NAME, ns = ...
local L = ns.L

local E = {}
ns.Extras = E

local IsSecret = issecretvalue or function() return false end

----------------------------------------------------------------------
-- Рейтинги -> проценты
----------------------------------------------------------------------
local CR = {
    crit = CR_CRIT_MELEE or 9,
    haste = CR_HASTE_MELEE or 18,
    mastery = CR_MASTERY or 26,
    vers = CR_VERSATILITY_DAMAGE_DONE or 29,
}

local function RatingToPct(key, rating)
    if not rating or rating <= 0 then return 0 end
    local f = GetCombatRatingBonusForCombatRatingValue
    if not f then return nil end
    local ok, v = pcall(f, CR[key], rating)
    if not ok or type(v) ~= "number" or IsSecret(v) then return nil end
    if key == "mastery" and GetMasteryEffect then
        local ok2, _, coef = pcall(GetMasteryEffect)
        if ok2 and type(coef) == "number" and not IsSecret(coef) then v = v * coef end
    end
    return v
end

-- sec, curSec: таблицы рейтингов { crit, haste, mastery, vers }. Возвращает проценты изменения.
function E.StatDelta(sec, curSec)
    if not sec then return nil end
    local out, any = {}, false
    for key in pairs(CR) do
        local a = RatingToPct(key, sec[key] or 0)
        local b = RatingToPct(key, curSec and curSec[key] or 0)
        if a and b then
            local d = a - b
            if math.abs(d) >= 0.05 then
                out[key] = d
                any = true
            end
        end
    end
    return any and out or nil
end

function E.DeltaText(delta)
    if not delta then return nil end
    local order = { "crit", "haste", "mastery", "vers" }
    local short = ns.Analyzer and ns.Analyzer.STAT_SHORT or {}
    local parts = {}
    for _, k in ipairs(order) do
        local d = delta[k]
        if d then
            local color = d > 0 and "|cff4ddb66" or "|cffff6060"
            parts[#parts + 1] = string.format("%s%s %+.1f%%|r", color, short[k] or k, d)
        end
    end
    if #parts == 0 then return nil end
    return table.concat(parts, ", ")
end

----------------------------------------------------------------------
-- Тир и катализатор
----------------------------------------------------------------------
local TIER_SLOT_LIST = { "HEAD", "SHOULDER", "CHEST", "HANDS", "LEGS" }

-- Заряды катализатора ищем по названию валюты: точный ID зависит от сезона
function E.CatalystCharges()
    local C = C_CurrencyInfo
    if not (C and C.GetCurrencyListSize and C.GetCurrencyListInfo) then return nil end
    local ok, size = pcall(C.GetCurrencyListSize)
    if not ok or not size then return nil end
    for i = 1, size do
        local ok2, info = pcall(C.GetCurrencyListInfo, i)
        if ok2 and info and not info.isHeader and type(info.name) == "string" then
            local n = info.name:lower()
            if n:find("catalyst", 1, true) or info.name:find("атализатор") then
                return info.quantity, info.name
            end
        end
    end
    return nil
end

function E.TierInfo(gear, tierSet, tierCount)
    local missing = {}
    for _, slot in ipairs(TIER_SLOT_LIST) do
        local e = gear[slot]
        if e and e.link and not (tierSet and e.setID == tierSet) then
            missing[#missing + 1] = { slot = slot, link = e.link, ilvl = e.ilvl }
        elseif e and not e.link then
            missing[#missing + 1] = { slot = slot, empty = true }
        end
    end
    local charges, name = E.CatalystCharges()
    return { count = tierCount or 0, missing = missing, charges = charges, currency = name }
end

----------------------------------------------------------------------
-- Сохранение результата: подсказки и список персонажей
----------------------------------------------------------------------
local function CharKey()
    local name = UnitName("player")
    local realm = GetNormalizedRealmName and GetNormalizedRealmName() or GetRealmName()
    return (name or "?") .. "-" .. (realm or "?")
end
E.CharKey = CharKey

function E.Save(result)
    if not (ns.char and ns.db) then return end
    local last = { time = time(), specID = result.specID, avg = result.avg, sources = {} }
    for _, res in ipairs(result.results) do
        if res.kind == "M+" or res.kind == "Рейд" then
            local items = {}
            for i, p in ipairs(res.picks) do
                if i > 10 then break end
                items[#items + 1] = { id = p.item.itemID, slot = p.slot, boss = p.item.boss, bis = p.isBis and true or false, ilvl = p.ilvl }
            end
            if #items > 0 then last.sources[#last.sources + 1] = { name = res.name, kind = res.kind, items = items } end
        end
    end
    last.trinkets = {}
    for i, t in ipairs(result.trinkets or {}) do
        if i > 80 then break end
        last.trinkets[#last.trinkets + 1] = { id = t.id, source = t.source, boss = t.boss, kind = t.kind }
    end
    ns.char.last = last

    ns.db.alts = ns.db.alts or {}
    local _, classFile = UnitClass("player")
    local best = result.results[1]
    ns.db.alts[CharKey()] = {
        name = UnitName("player"), classFile = classFile, specID = result.specID, avg = result.avg,
        time = time(), best = best and best.name, bestKind = best and best.kind,
        bisHave = result.bisHave, bisTotal = result.bisTotal, tierCount = result.tierCount,
    }
end
