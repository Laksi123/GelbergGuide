-- GelbergGuide: анализ экипировки и подбор, куда идти фармить
--
-- 1. Смотрим надетые предметы: уровень, характеристики, чары, камни, комплект, BiS.
-- 2. Находим слабые слоты и считаем, насколько каждый «слабый» (вес 0..1.5).
-- 3. Из путеводителя по приключениям берём добычу подземелий сезона и рейдов
--    с фильтром на твой класс и специализацию.
-- 4. Каждому предмету даём оценку: закрывает ли он слабый слот и насколько хороши
--    его характеристики с учётом того, каких характеристик тебе не хватает до цели.
-- 5. Складываем лучшие находки по каждому подземелью / рейду и сортируем.
local ADDON_NAME, ns = ...
local L = ns.L

local A = {}
ns.Analyzer = A

local STAT_MOD = {
    crit = "ITEM_MOD_CRIT_RATING_SHORT",
    haste = "ITEM_MOD_HASTE_RATING_SHORT",
    mastery = "ITEM_MOD_MASTERY_RATING_SHORT",
    vers = "ITEM_MOD_VERSATILITY",
}
A.STAT_SHORT = { crit = "крит", haste = "скорость", mastery = "искусность", vers = "универсальность" }
ns.RegisterLocalize(A.STAT_SHORT)

local SLOT_INV = {
    HEAD = 1, NECK = 2, SHOULDER = 3, BACK = 15, CHEST = 5, WRIST = 9, HANDS = 10,
    WAIST = 6, LEGS = 7, FEET = 8, FINGER1 = 11, FINGER2 = 12, TRINKET1 = 13, TRINKET2 = 14,
    MAINHAND = 16, OFFHAND = 17,
}
local TIER_SLOTS = { HEAD = true, SHOULDER = true, CHEST = true, HANDS = true, LEGS = true }
local ENCHANT_SLOTS = { "HEAD", "SHOULDER", "CHEST", "LEGS", "FEET", "FINGER1", "FINGER2", "MAINHAND", "OFFHAND" }
local PAIR = { FINGER1 = "FINGER2", FINGER2 = "FINGER1", TRINKET1 = "TRINKET2", TRINKET2 = "TRINKET1" }

-- тип предмета -> возможные слоты
local INVTYPE_SLOTS = {
    [1] = { "HEAD" }, [2] = { "NECK" }, [3] = { "SHOULDER" }, [5] = { "CHEST" }, [20] = { "CHEST" },
    [6] = { "WAIST" }, [7] = { "LEGS" }, [8] = { "FEET" }, [9] = { "WRIST" }, [10] = { "HANDS" },
    [11] = { "FINGER1", "FINGER2" }, [12] = { "TRINKET1", "TRINKET2" }, [16] = { "BACK" },
    [13] = { "MAINHAND", "OFFHAND" }, [17] = { "MAINHAND" }, [21] = { "MAINHAND" }, [15] = { "MAINHAND" },
    [14] = { "OFFHAND" }, [22] = { "OFFHAND" }, [23] = { "OFFHAND" },
}

local EQUIPLOC_SLOTS = {
    INVTYPE_HEAD = { "HEAD" }, INVTYPE_NECK = { "NECK" }, INVTYPE_SHOULDER = { "SHOULDER" },
    INVTYPE_CLOAK = { "BACK" }, INVTYPE_CHEST = { "CHEST" }, INVTYPE_ROBE = { "CHEST" },
    INVTYPE_WAIST = { "WAIST" }, INVTYPE_LEGS = { "LEGS" }, INVTYPE_FEET = { "FEET" },
    INVTYPE_WRIST = { "WRIST" }, INVTYPE_HAND = { "HANDS" },
    INVTYPE_FINGER = { "FINGER1", "FINGER2" }, INVTYPE_TRINKET = { "TRINKET1", "TRINKET2" },
    INVTYPE_WEAPON = { "MAINHAND", "OFFHAND" }, INVTYPE_2HWEAPON = { "MAINHAND" },
    INVTYPE_WEAPONMAINHAND = { "MAINHAND" }, INVTYPE_WEAPONOFFHAND = { "OFFHAND" },
    INVTYPE_SHIELD = { "OFFHAND" }, INVTYPE_HOLDABLE = { "OFFHAND" },
    INVTYPE_RANGED = { "MAINHAND" }, INVTYPE_RANGEDRIGHT = { "MAINHAND" },
}

-- Слоты предмета по ID. GetItemInfoInstant работает без кэша клиента,
-- в отличие от GetItemInventoryTypeByID, который для чужих предметов часто пуст.
local function ItemSlots(itemID)
    local equipLoc
    if C_Item and C_Item.GetItemInfoInstant then
        local ok, _, _, _, loc = pcall(C_Item.GetItemInfoInstant, itemID)
        if ok then equipLoc = loc end
    end
    if equipLoc and EQUIPLOC_SLOTS[equipLoc] then return EQUIPLOC_SLOTS[equipLoc], equipLoc end
    local invType = C_Item and C_Item.GetItemInventoryTypeByID and C_Item.GetItemInventoryTypeByID(itemID)
    return invType and INVTYPE_SLOTS[invType], equipLoc
end

-- сложности по порядку предпочтения: журнал поддерживает не все для каждого подземелья
local DIFFS_MPLUS = { 8, 23, 2, 1 }     -- ключ, эпохальный, героический, обычный
local DIFFS_RAID = { 16, 15, 14 }       -- эпохальный, героический, обычный

----------------------------------------------------------------------
-- Характеристики предмета
----------------------------------------------------------------------
local function ItemStats(link)
    if not link then return {} end
    local f = (C_Item and C_Item.GetItemStats) or GetItemStats
    if not f then return {} end
    local ok, st = pcall(f, link)
    if ok and type(st) == "table" then return st end
    return {}
end

local function Secondary(st)
    local s = {}
    for k, mod in pairs(STAT_MOD) do s[k] = st[mod] or 0 end
    return s
end

local function Sockets(st)
    local n = 0
    for k, v in pairs(st) do
        if type(k) == "string" and k:find("^EMPTY_SOCKET_") then n = n + (v or 0) end
    end
    return n
end

-- Веса характеристик: порядок для режима, плюс сдвиг к тем, которых не хватает до цели.
-- Цели собраны у игроков M+, поэтому в других режимах сдвиг слабее.
function A.Weights(specID, cur, ctx)
    local base = ns.StatWeights(specID, ctx, cur)
    local lim = ctx == "mplus" and 0.5 or 0.2
    local t = ns.GetInfo(specID, "statTargets")
    local w = {}
    for k in pairs(STAT_MOD) do
        w[k] = base[k] or 0.5
        if t and t[k] and cur and cur[k] then
            local d = (t[k] - cur[k]) / math.max(t[k], 5)
            w[k] = w[k] * (1 + math.max(-lim, math.min(lim, d)))
        end
    end
    return w
end

-- 0..1: насколько вторичные характеристики предмета хороши для тебя
local function StatQuality(sec, w)
    local total, val, maxW = 0, 0, 0
    for k, v in pairs(sec) do
        total = total + v
        val = val + v * (w[k] or 0)
        if (w[k] or 0) > maxW then maxW = w[k] end
    end
    if total <= 0 or maxW <= 0 then return nil end
    return val / (total * maxW)
end

function A.TopStats(sec)
    local list = {}
    for k, v in pairs(sec) do
        if v > 0 then list[#list + 1] = { k = k, v = v } end
    end
    table.sort(list, function(a, b) return a.v > b.v end)
    local out = {}
    for i = 1, math.min(2, #list) do out[i] = A.STAT_SHORT[list[i].k] end
    return table.concat(out, " + ")
end

local function ItemLevel(link)
    if not link then return nil end
    local f = (C_Item and C_Item.GetDetailedItemLevelInfo) or GetDetailedItemLevelInfo
    local ok, ilvl = pcall(f, link)
    if ok and type(ilvl) == "number" then return ilvl end
end

local function SetID(link)
    if not link then return nil end
    local ok, setID = pcall(function() return select(16, C_Item.GetItemInfo(link)) end)
    if ok then return setID end
end

-- Двуручное: обычное (17), лук (15), ружьё и арбалет (26, кроме жезлов)
local function IsTwoHand(itemID, invType)
    if invType == 17 or invType == 15 then return true end
    if invType ~= 26 then return false end
    local ok, sub = pcall(function() return select(7, C_Item.GetItemInfoInstant(itemID)) end)
    return not (ok and sub == 19)
end

----------------------------------------------------------------------
-- 1. Экипировка
----------------------------------------------------------------------
function A.ScanGear()
    local gear = {}
    local setCount = {}
    for slot, inv in pairs(SLOT_INV) do
        local link = GetInventoryItemLink("player", inv)
        local e = { slot = slot, link = link, id = GetInventoryItemID("player", inv) }
        if link then
            local st = ItemStats(link)
            e.ilvl = ItemLevel(link)
            e.sec = Secondary(st)
            e.sockets = Sockets(st)
            e.gems = 0
            for i = 1, e.sockets do
                local ok, g = pcall(C_Item.GetItemGem, link, i)
                if ok and g then e.gems = e.gems + 1 end
            end
            local enchant = link:match("item:%d+:(%d*)")
            e.enchanted = enchant ~= nil and enchant ~= "" and enchant ~= "0"
            e.invType = C_Item.GetItemInventoryTypeByID and C_Item.GetItemInventoryTypeByID(e.id)
            e.twoHand = IsTwoHand(e.id, e.invType)
            e.setID = SetID(link)
            if TIER_SLOTS[slot] and e.setID then
                setCount[e.setID] = (setCount[e.setID] or 0) + 1
            end
        end
        gear[slot] = e
    end
    local tierSet, tierCount = nil, 0
    for id, n in pairs(setCount) do
        if n > tierCount then tierSet, tierCount = id, n end
    end
    local _, avg = GetAverageItemLevel()
    return gear, avg, tierSet, tierCount
end

----------------------------------------------------------------------
-- 2. Слабые слоты и проблемы
----------------------------------------------------------------------
-- левая рука пустая, потому что в правой двуручное (воин «Неистовство», 72, носит два двуручных)
function A.OffhandNotNeeded(slot, gear, specID)
    return slot == "OFFHAND" and specID ~= 72 and gear.MAINHAND ~= nil and gear.MAINHAND.twoHand == true
end

-- Кольца и аксессуары можно носить в любом из двух слотов: переставляем цели так,
-- чтобы надетый BiS-предмет стоял напротив самого себя
function A.FitPairs(bis, gear)
    local out = {}
    for k, v in pairs(bis or {}) do out[k] = v end
    for _, p in ipairs({ { "FINGER1", "FINGER2" }, { "TRINKET1", "TRINKET2" } }) do
        local a, b = p[1], p[2]
        local ga, gb = gear[a] and gear[a].id, gear[b] and gear[b].id
        if (ga and ga == out[b] and ga ~= out[a]) or (gb and gb == out[a] and gb ~= out[b]) then
            out[a], out[b] = out[b], out[a]
        end
    end
    return out
end

-- оценка аксессуаров: [ID] = уровень
local TIER_VALUE = { S = 1, A = 0.8, B = 0.6, C = 0.4, D = 0.2, DEF = 0.6 }
function A.TrinketTiers(specID, ctx)
    local map, list = {}, ns.GetTrinkets(specID, ctx)
    for i = #ns.TIERS, 1, -1 do
        for _, id in ipairs(list[ns.TIERS[i]] or {}) do map[id] = ns.TIERS[i] end
    end
    return map
end

function A.Weakness(specID, ctx, gear, avg, tierSet, tierCount, w, ref)
    local weak = {}
    local bis = A.FitPairs(ns.GetBis(specID, ctx), gear)
    local rated = A.TrinketTiers(specID, ctx)
    for slot, e in pairs(gear) do
        local r = { weight = 0, reasons = {} }
        if not e.link then
            if not A.OffhandNotNeeded(slot, gear, specID) then
                r.weight = 1
                r.reasons[#r.reasons + 1] = L("пусто")
            end
        else
            -- главное: насколько слот отстаёт от остальной экипировки; отставание от сезона весит меньше,
            -- иначе у недоодетого персонажа все слоты выглядят одинаково плохими
            local il, mid, top = e.ilvl or 0, avg or 0, ref or 0
            if il > 0 then
                local behind = mid > 0 and math.max(0, math.min(1, (mid - 2 - il) / 20)) or 0
                local season = top > 0 and math.max(0, math.min(1, (top - 6 - il) / 60)) or 0
                r.weight = r.weight + behind * 0.8 + season * 0.4
                if mid - il >= 5 then
                    r.reasons[#r.reasons + 1] = string.format(L("уровень %d при среднем %d"), il, mid)
                elseif top - il >= 13 then
                    r.reasons[#r.reasons + 1] = string.format(L("старый предмет: уровень %d, а в добыче сезона до %d"), il, top)
                end
            end
            if slot:find("TRINKET") then
                -- у аксессуаров важен эффект, а не характеристики
                local tier = rated[e.id]
                local v = tier and TIER_VALUE[tier] or 0.3
                if v < 0.8 and bis[slot] ~= e.id then
                    r.weight = r.weight + (0.8 - v)
                    r.reasons[#r.reasons + 1] = tier and (L("аксессуар уровня ") .. (tier == "DEF" and L("Защитные") or tier)) or L("аксессуара нет в рейтинге")
                end
            else
                local q = StatQuality(e.sec, w)
                if q and q < 0.75 then
                    r.weight = r.weight + 0.4
                    r.reasons[#r.reasons + 1] = L("слабые характеристики (") .. A.TopStats(e.sec) .. ")"
                end
            end
            if TIER_SLOTS[slot] and tierCount < 4 and not (tierSet and e.setID == tierSet) then
                r.weight = r.weight + 0.5
                r.reasons[#r.reasons + 1] = string.format(L("не часть комплекта (%d/4)"), tierCount)
            end
            local bisID = bis[slot]
            if bisID and e.id ~= bisID then
                r.weight = r.weight + 0.3
                r.reasons[#r.reasons + 1] = L("не BiS")
            end
        end
        r.weight = math.min(1.5, r.weight)
        weak[slot] = r
    end
    return weak
end

function A.Problems(gear)
    local list = {}
    for _, slot in ipairs(ENCHANT_SLOTS) do
        local e = gear[slot]
        local isWeapon = slot ~= "OFFHAND" or (e and (e.invType == 13 or e.invType == 22 or e.invType == 17))
        if e and e.link and isWeapon and not e.enchanted then
            list[#list + 1] = { slot = slot, text = L("нет чар") }
        end
    end
    for slot, e in pairs(gear) do
        if e.link and e.sockets and e.sockets > e.gems then
            list[#list + 1] = { slot = slot, text = string.format(L("пустое гнездо (%d)"), e.sockets - e.gems) }
        end
    end
    return list
end

----------------------------------------------------------------------
-- 3. Источники добычи из путеводителя
----------------------------------------------------------------------
local function EJIndex(isRaid, onlyCurrentTier)
    local idx = {}
    local numTiers = EJ_GetNumTiers and EJ_GetNumTiers() or 0
    local first = onlyCurrentTier and numTiers or 1
    for tier = first, numTiers do
        EJ_SelectTier(tier)
        local i = 1
        while true do
            local id, name = EJ_GetInstanceByIndex(i, isRaid)
            if not id then break end
            idx[#idx + 1] = { id = id, name = name, tier = tier }
            i = i + 1
        end
    end
    return idx
end

function A.SeasonDungeons()
    local out = {}
    if not (C_ChallengeMode and C_ChallengeMode.GetMapTable) then return out, true end
    local maps = C_ChallengeMode.GetMapTable() or {}
    if #maps == 0 then
        -- список сезона ещё не пришёл с сервера: берём подземелья текущего дополнения
        if C_MythicPlus and C_MythicPlus.RequestMapInfo then pcall(C_MythicPlus.RequestMapInfo) end
        for _, inst in ipairs(EJIndex(false, true)) do
            out[#out + 1] = { name = inst.name, instanceID = inst.id, tier = inst.tier }
        end
        return out, true
    end
    local idx = EJIndex(false, false)
    for _, mapID in ipairs(maps) do
        local name = C_ChallengeMode.GetMapUIInfo(mapID)
        if name then
            local lname = name:lower()
            local found
            for _, inst in ipairs(idx) do
                local iname = inst.name:lower()
                if iname == lname then found = inst break end
            end
            if not found then
                for _, inst in ipairs(idx) do
                    local iname = inst.name:lower()
                    if iname:find(lname, 1, true) or lname:find(iname, 1, true) then found = inst break end
                end
            end
            if found then out[#out + 1] = { name = name, instanceID = found.id, tier = found.tier } end
        end
    end
    return out, false
end

function A.Raids()
    local out = {}
    for _, inst in ipairs(EJIndex(true, true)) do
        out[#out + 1] = { name = inst.name, instanceID = inst.id, tier = inst.tier }
    end
    return out
end

-- тип брони класса: 1 ткань, 2 кожа, 3 кольчуга, 4 латы
local CLASS_ARMOR = { [1] = 4, [2] = 4, [3] = 3, [4] = 2, [5] = 1, [6] = 4, [7] = 3, [8] = 1, [9] = 1, [10] = 2, [11] = 2, [12] = 2, [13] = 3 }

local function ReadLoot(instanceID, classFilter)
    local items, pending, bosses, raw = {}, false, 0, 0
    local e = 1
    while true do
        local bossName, _, encounterID = EJ_GetEncounterInfoByIndex(e, instanceID)
        if not bossName and e == 1 then bossName, _, encounterID = EJ_GetEncounterInfoByIndex(e) end
        if not bossName then break end
        bosses = bosses + 1
        EJ_SelectEncounter(encounterID)
        local n = EJ_GetNumLoot() or 0
        for j = 1, n do
            local info = C_EncounterJournal.GetLootInfoByIndex(j)
            if info and info.itemID then
                raw = raw + 1
                local keep = true
                if classFilter then
                    local _, _, _, equipLoc, _, itemClass, itemSub = C_Item.GetItemInfoInstant(info.itemID)
                    if itemClass == 4 and itemSub and itemSub >= 1 and itemSub <= 4 and equipLoc ~= "INVTYPE_CLOAK" then
                        keep = itemSub == CLASS_ARMOR[classFilter]
                    end
                end
                if keep then
                    if not info.link then pending = true end
                    items[#items + 1] = { itemID = info.itemID, link = info.link, boss = bossName }
                end
            end
        end
        e = e + 1
    end
    return items, pending, bosses, raw
end

local function SelectInstance(instanceID, tier, difficulty)
    -- сначала дополнение, к которому относится подземелье, потом само подземелье
    if tier and EJ_SelectTier then pcall(EJ_SelectTier, tier) end
    EJ_SelectInstance(instanceID)
    pcall(EJ_SetDifficulty, difficulty)
end

local function ScanLoot(instanceID, tier, diffs, classID, specID)
    local items, pending, bosses, raw, mode, usedDiff = {}, false, 0, 0, "filter", nil
    for _, difficulty in ipairs(diffs) do
        local valid = true
        if EJ_IsValidInstanceDifficulty then
            EJ_SelectInstance(instanceID)
            local ok, v = pcall(EJ_IsValidInstanceDifficulty, difficulty)
            if ok and v == false then valid = false end
        end
        if valid then
            SelectInstance(instanceID, tier, difficulty)
            pcall(EJ_SetLootFilter, classID, specID)
            if C_EncounterJournal and C_EncounterJournal.SetSlotFilter and Enum and Enum.ItemSlotFilterType then
                pcall(C_EncounterJournal.SetSlotFilter, Enum.ItemSlotFilterType.NoFilter)
            end
            items, pending, bosses, raw = ReadLoot(instanceID, nil)
            mode = "filter"
            if #items == 0 and bosses > 0 then
                -- фильтр класса в журнале ничего не вернул: берём всё и отбираем сами
                if EJ_ResetLootFilter then pcall(EJ_ResetLootFilter) end
                SelectInstance(instanceID, tier, difficulty)
                items, pending, bosses, raw = ReadLoot(instanceID, classID)
                mode = "manual"
            end
            usedDiff = difficulty
            if #items > 0 then break end
        end
    end
    local ejName
    if EJ_GetInstanceInfo then
        local ok, n = pcall(EJ_GetInstanceInfo, instanceID)
        if ok then ejName = n end
    end
    return items, pending, { bosses = bosses, raw = raw, mode = mode, id = instanceID, tier = tier, ejName = ejName, diff = usedDiff }
end

----------------------------------------------------------------------
-- 4. Оценка источника
----------------------------------------------------------------------
-- Оценка = средняя польза одного предмета из этой добычи. Большой список с парой нужных вещей
-- поэтому проигрывает короткому, где пригодится почти всё.
local function ScoreItems(items, weak, w, specID, ctx, gear)
    local bis = A.FitPairs(ns.GetBis(specID, ctx), gear or {})
    local rated = A.TrinketTiers(specID, ctx)
    local bestGain = {}

    local cands = {}
    for _, it in ipairs(items) do
        local slots, equipLoc = ItemSlots(it.itemID)
        if slots then
            local sec = Secondary(ItemStats(it.link))
            local q = StatQuality(sec, w)
            local quality
            if equipLoc == "INVTYPE_TRINKET" then
                quality = rated[it.itemID] and TIER_VALUE[rated[it.itemID]] or 0.3
            else
                quality = 0.4 + 0.6 * (q or 0.6)
            end
            local ilvl = ItemLevel(it.link or it.itemID)
            for _, slot in ipairs(slots) do
                local wk = weak[slot]
                local cur = gear and gear[slot]
                local pair = PAIR[slot]
                local haveAlready = (cur and cur.id == it.itemID) or (pair and gear and gear[pair] and gear[pair].id == it.itemID)
                if wk and not haveAlready then
                    local isBis = bis[slot] == it.itemID
                    local gain
                    if isBis then
                        -- BiS-предмет всегда цель, даже если надетый ему почти равен по уровню
                        gain = 2 + math.max(wk.weight, 0.3)
                        if ilvl and cur and cur.ilvl and ilvl < cur.ilvl then
                            -- BiS ниже надетого по уровню: цель остаётся, но идёт после настоящих улучшений
                            gain = gain * math.max(0.35, 1 - (cur.ilvl - ilvl) / 40)
                        end
                    elseif wk.weight > 0 then
                        gain = wk.weight * quality
                        -- предмет ниже уровнем, чем надетый, ценится меньше; выше — больше
                        if ilvl and cur and cur.ilvl then
                            gain = gain * math.max(0.3, math.min(1.5, 1 + (ilvl - cur.ilvl) / 30))
                        end
                    end
                    if gain then
                        -- вещь ниже уровнем, чем надетая, полезной не считаем
                        local lower = ilvl and cur and cur.ilvl and ilvl < cur.ilvl
                        if isBis or (gain >= 0.15 and not lower) then
                            bestGain[it.itemID] = math.max(bestGain[it.itemID] or 0, gain)
                        end
                        cands[#cands + 1] = {
                            gain = gain, slot = slot, item = it, sec = sec, ilvl = ilvl, isBis = isBis,
                            curLink = cur and cur.link, curIlvl = cur and cur.ilvl,
                            tierSlot = TIER_SLOTS[slot] and true or false,
                        }
                    end
                end
            end
        end
    end
    table.sort(cands, function(a, b) return a.gain > b.gain end)

    -- один предмет — один слот, один слот — один предмет
    local usedSlot, usedItem, picks = {}, {}, {}
    for _, c in ipairs(cands) do
        if not usedSlot[c.slot] and not usedItem[c.item.itemID] then
            usedSlot[c.slot] = true
            usedItem[c.item.itemID] = true
            picks[#picks + 1] = c
        end
    end
    for _, c in ipairs(picks) do
        if ns.Extras and c.item.link then
            c.delta = ns.Extras.StatDelta(c.sec, gear and gear[c.slot] and gear[c.slot].sec)
        end
    end
    local sum, useful = 0, 0
    for _, g in pairs(bestGain) do sum, useful = sum + g, useful + 1 end
    return #items > 0 and sum / #items or 0, picks, useful
end

A.ItemStats, A.Secondary, A.ItemSlots, A.ItemLevel = ItemStats, Secondary, ItemSlots, ItemLevel

----------------------------------------------------------------------
-- 5. Запуск
----------------------------------------------------------------------
A.state = "idle"   -- idle | running | done | error
A.result = nil

local tries = 0

local function BestStatsText(w)
    local list = {}
    for k, v in pairs(w) do
        if k ~= "vers" then list[#list + 1] = { k = k, v = v } end
    end
    table.sort(list, function(a, b) return a.v > b.v end)
    return A.STAT_SHORT[list[1].k] .. " + " .. A.STAT_SHORT[list[2].k]
end

local function Analyze()
    local specID = ns.GetPlayerSpecID()
    if not specID then return nil, L("не удалось определить специализацию") end
    -- журнал приключений загружается по требованию: без него добыча может быть пустой
    local load = (C_AddOns and C_AddOns.LoadAddOn) or LoadAddOn
    if load and not (EncounterJournal) then pcall(load, "Blizzard_EncounterJournal") end
    local _, _, classID = UnitClass("player")
    local ctx = ns.char.context
    local src = ns.char.sources

    local cur = ns.GetPlayerStats()
    local w = A.Weights(specID, cur, ctx)
    local gear, avg, tierSet, tierCount = A.ScanGear()

    local sources, pending = {}, false
    local prevTier = EJ_GetCurrentTier and EJ_GetCurrentTier()
    local prevDiff = EJ_GetDifficulty and EJ_GetDifficulty()

    -- 1) собираем добычу всех выбранных источников
    local dungeonFallback = false
    if src.mplus then
        local dungeons
        dungeons, dungeonFallback = A.SeasonDungeons()
        for _, d in ipairs(dungeons) do
            local items, p, diag = ScanLoot(d.instanceID, d.tier, DIFFS_MPLUS, classID, specID)
            pending = pending or p
            sources[#sources + 1] = { kind = "M+", name = d.name, items = items, diag = diag }
        end
    end
    if src.raid then
        local raidSrc, maxIlvl = {}, 0
        for _, r in ipairs(A.Raids()) do
            local items, p, diag = ScanLoot(r.instanceID, r.tier, DIFFS_RAID, classID, specID)
            pending = pending or p
            local top = 0
            for _, it in ipairs(items) do
                local il = ItemLevel(it.link or it.itemID) or 0
                if il > top then top = il end
            end
            if top > maxIlvl then maxIlvl = top end
            raidSrc[#raidSrc + 1] = { kind = "Рейд", name = r.name, items = items, top = top, diag = diag }
        end
        -- оставляем только рейды текущего сезона (с самым высоким уровнем добычи)
        for _, r in ipairs(raidSrc) do
            if maxIlvl == 0 or r.top == 0 or r.top >= maxIlvl - 6 then sources[#sources + 1] = r end
        end
    end

    if prevTier and EJ_SelectTier then pcall(EJ_SelectTier, prevTier) end
    if EJ_ResetLootFilter then pcall(EJ_ResetLootFilter) end
    if prevDiff and EJ_SetDifficulty then pcall(EJ_SetDifficulty, prevDiff) end

    -- 2) эталонный уровень предметов сезона и откуда падает каждый предмет
    local ref, itemsTotal = 0, 0
    local where = {}
    for _, sc in ipairs(sources) do
        sc.count = #sc.items
        itemsTotal = itemsTotal + sc.count
        for _, it in ipairs(sc.items) do
            local il = ItemLevel(it.link or it.itemID)
            if il and il > ref then ref = il end
            where[it.itemID] = where[it.itemID] or {}
            table.insert(where[it.itemID], { kind = sc.kind, name = sc.name, boss = it.boss, link = it.link })
        end
    end

    -- аксессуары сезона, которые падают для твоей специализации
    local trinkets, seenTr = {}, {}
    for _, sc in ipairs(sources) do
        for _, it in ipairs(sc.items) do
            if not seenTr[it.itemID] then
                local _, equipLoc = ItemSlots(it.itemID)
                if equipLoc == "INVTYPE_TRINKET" then
                    seenTr[it.itemID] = true
                    trinkets[#trinkets + 1] = { id = it.itemID, source = sc.name, boss = it.boss, kind = sc.kind }
                end
            end
        end
    end

    local weak = A.Weakness(specID, ctx, gear, avg, tierSet, tierCount, w, ref)

    -- 3) оценка источников
    local results = {}
    for _, sc in ipairs(sources) do
        local score, picks, useful = ScoreItems(sc.items, weak, w, specID, ctx, gear)
        local bisCount, upCount = 0, 0
        for _, pk in ipairs(picks) do
            if pk.isBis then bisCount = bisCount + 1 end
            if pk.ilvl and pk.curIlvl and pk.ilvl > pk.curIlvl then upCount = upCount + 1 end
        end
        results[#results + 1] = { kind = sc.kind, name = sc.name, score = score, picks = picks, count = sc.count, diag = sc.diag, bisCount = bisCount, upCount = upCount, useful = useful }
    end

    -- 4) цели по BiS: что надето не то, и где именно падает нужный предмет
    local bis = A.FitPairs(ns.GetBis(specID, ctx), gear)
    local targets = {}
    for _, sl in ipairs(ns.SLOTS) do
        local id = bis[sl.key]
        local cg = gear[sl.key]
        local have = cg and cg.id == id
        if id and not have then
            local srcs = where[id]
            table.sort(srcs or {}, function(a, b) return (a.kind == "M+" and 0 or 1) < (b.kind == "M+" and 0 or 1) end)
            local bagCount = C_Item.GetItemCount and C_Item.GetItemCount(id, true) or 0
            local tlink = srcs and srcs[1] and srcs[1].link
            targets[#targets + 1] = {
                slot = sl.key, id = id, weight = weak[sl.key] and weak[sl.key].weight or 0,
                curLink = cg and cg.link, curIlvl = cg and cg.ilvl,
                found = srcs, link = tlink, inBag = bagCount > 0, kind = ns.ITEM_KIND[id],
                delta = (tlink and ns.Extras) and ns.Extras.StatDelta(Secondary(ItemStats(tlink)), cg and cg.sec) or nil,
            }
        end
    end
    local bisTotal = 0
    for _, sl in ipairs(ns.SLOTS) do
        if bis[sl.key] then bisTotal = bisTotal + 1 end
    end
    local bisHave = bisTotal - #targets
    table.sort(targets, function(a, b)
        if a.inBag ~= b.inBag then return a.inBag end
        local fa, fb = a.found and 1 or 0, b.found and 1 or 0
        if fa ~= fb then return fa > fb end
        return a.weight > b.weight
    end)

    -- слабые слоты по убыванию
    local weakList, weakSum = {}, 0
    for slot, r in pairs(weak) do
        if r.weight > 0 then
            weakList[#weakList + 1] = { slot = slot, weight = r.weight, reasons = r.reasons }
            weakSum = weakSum + r.weight
        end
    end
    table.sort(weakList, function(a, b) return a.weight > b.weight end)

    if src.delves and #weakList > 0 then
        results[#results + 1] = {
            kind = "Вылазки", name = L("Вылазки"), score = weakSum / #ns.SLOTS * 0.6, picks = {},
            note = string.format(L("Сундуки дают предмет в случайный слот, а в великом хранилище можно выбрать. Выгодно, когда слабых слотов много — сейчас их %d."), #weakList)
                .. "\n" .. L("Слабые слоты: ") .. (function()
                    local names = {}
                    for i, wl in ipairs(weakList) do
                        if i > 6 then break end
                        names[#names + 1] = ns.SLOT_TEXT[wl.slot] or wl.slot
                    end
                    return table.concat(names, ", ")
                end)(),
        }
    end

    if src.craft then
        -- 1) BiS-предметы, которые крафтятся
        local craftPicks = {}
        for _, t in ipairs(targets) do
            if t.kind == "craft" and not t.found and not t.inBag then
                local link = select(2, C_Item.GetItemInfo(t.id))
                local gain = 2 + t.weight
                craftPicks[#craftPicks + 1] = {
                    gain = gain, slot = t.slot, isBis = true,
                    item = { itemID = t.id, link = link }, sec = link and Secondary(ItemStats(link)) or {},
                    curLink = t.curLink, curIlvl = t.curIlvl, tierSlot = TIER_SLOTS[t.slot] and true or false,
                }
            end
        end
        -- 2) слабый слот, который можно закрыть заказом
        local best
        for _, wl in ipairs(weakList) do
            if not wl.slot:find("TRINKET") and not (TIER_SLOTS[wl.slot] and tierCount < 4) then
                best = wl
                break
            end
        end
        table.sort(craftPicks, function(a, b) return a.gain > b.gain end)
        local note
        if best and #craftPicks == 0 then
            note = L("Закажи или скрафти этот слот с характеристиками: ") .. BestStatsText(w) .. " (" .. (ns.SLOT_TEXT[best.slot] or best.slot) .. ")."
        end
        if #craftPicks > 0 or best then
            results[#results + 1] = {
                kind = "Крафт", name = L("Крафт"),
                score = math.max(craftPicks[1] and craftPicks[1].gain or 0, best and best.weight or 0), picks = craftPicks, note = note,
                bisCount = #craftPicks, upCount = 0,
            }
        end
    end

    -- крафт не случайная добыча, его с подземельями не сравнить: всегда в конце списка
    table.sort(results, function(a, b)
        local ca, cb = a.kind == "Крафт", b.kind == "Крафт"
        if ca ~= cb then return cb end
        return a.score > b.score
    end)

    local final = {
        specID = specID, ctx = ctx, overall = ns.char.bisOverall or false, avg = avg, tierCount = tierCount,
        bisHave = bisHave, bisTotal = bisTotal, trinkets = trinkets,
        tier = ns.Extras and ns.Extras.TierInfo(gear, tierSet, tierCount) or nil,
        weights = w, stats = cur, weak = weakList, problems = A.Problems(gear),
        results = results, targets = targets, itemsTotal = itemsTotal, refIlvl = ref,
        time = date("%H:%M"), dungeonFallback = dungeonFallback,
        tierSlotsWeak = (function()
            for _, wl in ipairs(weakList) do
                if TIER_SLOTS[wl.slot] and tierCount < 4 then return true end
            end
            return false
        end)(),
    }
    if ns.Extras then pcall(ns.Extras.Save, final) end
    return final, nil, pending
end

-- ошибка в отрисовке окна не должна оставлять анализ в вечном «Анализирую...»
local function Redraw()
    if not ns.Render then return end
    local ok, err = pcall(ns.Render)
    if not ok then geterrorhandler()(err) end
end

function A.Run()
    A.state = "running"
    Redraw()
    C_Timer.After(0.05, function()
        local ok, res, err, pending = pcall(Analyze)
        if not ok then
            A.state = "error"
            A.error = tostring(res)
        elseif not res then
            A.state = "error"
            A.error = err
        else
            A.result = res
            A.state = "done"
            -- часть предметов ещё не загрузилась с сервера: повторим чуть позже
            if pending and tries < 3 then
                tries = tries + 1
                C_Timer.After(1.5, A.Run)
            else
                tries = 0
            end
        end
        Redraw()
    end)
end
