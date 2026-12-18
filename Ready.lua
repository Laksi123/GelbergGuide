-- GelbergGuide: проверка «Готов к ключу»
-- Еда, флакон, чары, камни, прочность и зелья. Ауры читаются только вне боя.
local ADDON_NAME, ns = ...
local L = ns.L

local R = {}
ns.Ready = R

local IsSecret = issecretvalue or function() return false end

local FOOD_PATTERNS = { "well fed", "сыт" }
local FLASK_PATTERNS = { "flask", "phial", "фляг", "настой", "склянк" }
-- зелья и камень здоровья из данных (ID из списка расходников)
local POTION_IDS = { 241308, 241288, 271884, 241300 }

local function AuraList()
    local out = {}
    if not (C_UnitAuras and C_UnitAuras.GetAuraDataByIndex) then return nil end
    for i = 1, 60 do
        local ok, data = pcall(C_UnitAuras.GetAuraDataByIndex, "player", i, "HELPFUL")
        if not ok or not data then break end
        local name, spellId = data.name, data.spellId
        if not IsSecret(name) and not IsSecret(spellId) then
            out[#out + 1] = { name = type(name) == "string" and name:lower() or "", spellId = spellId }
        else
            return nil
        end
    end
    return out
end

local function HasPattern(auras, patterns)
    for _, a in ipairs(auras) do
        for _, p in ipairs(patterns) do
            if a.name:find(p, 1, true) then return true, a.name end
        end
    end
    return false
end

-- ID заклинаний от предметов из списка расходников (флаконы)
local function ConsumableSpellSet(specID)
    local set = {}
    for _, e in ipairs(ns.GetList(specID, "consumables") or {}) do
        if e.item and C_Item.GetItemSpell then
            local ok, _, spellID = pcall(C_Item.GetItemSpell, e.item)
            if ok and spellID then set[spellID] = true end
        end
    end
    return set
end

function R.Check()
    local list = {}
    local function add(key, ok, text, detail)
        list[#list + 1] = { key = key, ok = ok, text = text, detail = detail }
    end
    local specID = ns.GetPlayerSpecID()

    if InCombatLockdown and InCombatLockdown() then
        return nil, L("В бою проверка недоступна: ауры скрыты.")
    end
    local auras = AuraList()
    if auras then
        local food = HasPattern(auras, FOOD_PATTERNS)
        add("food", food, L("Еда"), food and L("есть бафф еды") or L("нет баффа еды"))
        local flask = HasPattern(auras, FLASK_PATTERNS)
        if not flask and specID then
            local set = ConsumableSpellSet(specID)
            for _, a in ipairs(auras) do
                if a.spellId and set[a.spellId] then flask = true break end
            end
        end
        add("flask", flask, L("Флакон"), flask and L("есть бафф флакона") or L("нет баффа флакона"))
    else
        add("food", false, L("Еда и флакон"), L("не удалось прочитать ауры"))
    end

    local A = ns.Analyzer
    if A then
        local gear = A.ScanGear()
        local problems = A.Problems(gear)
        local enchants, sockets = {}, {}
        for _, p in ipairs(problems) do
            local slot = ns.SLOT_TEXT[p.slot] or p.slot
            if p.text == L("нет чар") then enchants[#enchants + 1] = slot else sockets[#sockets + 1] = slot end
        end
        add("ench", #enchants == 0, L("Чары"), #enchants == 0 and L("всё зачаровано") or (L("нет: ") .. table.concat(enchants, ", ")))
        add("gems", #sockets == 0, L("Камни"), #sockets == 0 and L("гнёзда заполнены") or (L("пусто: ") .. table.concat(sockets, ", ")))
    end

    local lowest, lowSlot = 100, nil
    for inv = 1, 17 do
        local cur, max = GetInventoryItemDurability(inv)
        if cur and max and max > 0 then
            local pct = cur / max * 100
            if pct < lowest then lowest, lowSlot = pct, inv end
        end
    end
    add("dur", lowest >= 40, L("Прочность"), string.format(L("самая низкая: %d%%"), math.floor(lowest + 0.5)))

    local potions = 0
    for _, id in ipairs(POTION_IDS) do
        potions = potions + (C_Item.GetItemCount and C_Item.GetItemCount(id) or 0)
    end
    add("pots", potions > 0, L("Зелья"), potions > 0 and string.format(L("в сумке: %d"), potions) or L("в сумке нет боевых зелий и камня здоровья"))

    return list
end

-- Сообщение в чат при проверке готовности группы
local ev = CreateFrame("Frame")
ev:RegisterEvent("READY_CHECK")
ev:SetScript("OnEvent", function()
    if not ns.db or ns.db.readyOff then return end
    local ok, list = pcall(R.Check)
    if not ok or not list then return end
    local bad = {}
    for _, c in ipairs(list) do
        if not c.ok then bad[#bad + 1] = c.text end
    end
    if #bad > 0 then
        ns.Print(L("перед ключом не хватает: ") .. table.concat(bad, ", "))
    end
end)
