-- GelbergGuide: помощник по великому хранилищу.
-- Показывает прогресс по строкам хранилища и подсказывает лучший предмет для выбора.
local ADDON_NAME, ns = ...
local L = ns.L

local V = {}
ns.Vault = V

local W = C_WeeklyRewards

local TYPE_TEXT = {
    Raid = "Рейд",
    Activities = "Подземелья (M+)",
    World = "Вылазки и мир",
    RankedPvP = "PvP",
}
ns.RegisterLocalize(TYPE_TEXT)

local function ItemIDFromLink(link)
    return link and tonumber(link:match("item:(%d+)"))
end

local function SafeCall(f, ...)
    if not f then return nil end
    local ok, a, b = pcall(f, ...)
    if ok then return a, b end
end

-- Прогресс по строкам хранилища
function V.Progress()
    if not (W and W.GetActivities and Enum and Enum.WeeklyRewardChestThresholdType) then return nil end
    local out = {}
    for typeName, typeID in pairs(Enum.WeeklyRewardChestThresholdType) do
        local acts = SafeCall(W.GetActivities, typeID)
        if type(acts) == "table" and #acts > 0 then
            table.sort(acts, function(a, b) return (a.index or 0) < (b.index or 0) end)
            local line = { type = typeName, text = TYPE_TEXT[typeName] or typeName, slots = {} }
            for _, a in ipairs(acts) do
                line.slots[#line.slots + 1] = {
                    progress = a.progress or 0, threshold = a.threshold or 0, level = a.level,
                    done = (a.progress or 0) >= (a.threshold or 1), id = a.id,
                }
            end
            out[#out + 1] = line
        end
    end
    table.sort(out, function(a, b) return a.type < b.type end)
    return out
end

local function Rewards()
    local list = {}
    if not (W and W.GetActivities and Enum and Enum.WeeklyRewardChestThresholdType) then return list end
    local claimable = SafeCall(W.CanClaimRewards)
    for _, typeID in pairs(Enum.WeeklyRewardChestThresholdType) do
        local acts = SafeCall(W.GetActivities, typeID)
        if type(acts) == "table" then
            for _, a in ipairs(acts) do
                if claimable and type(a.rewards) == "table" then
                    for _, r in ipairs(a.rewards) do
                        local dbID = r.itemDBID or r.id
                        local link = dbID and SafeCall(W.GetItemHyperlink, dbID)
                        if link then list[#list + 1] = { link = link, real = true } end
                    end
                elseif a.id and (a.progress or 0) >= (a.threshold or 1) and W.GetExampleRewardItemHyperlinks then
                    local link = SafeCall(W.GetExampleRewardItemHyperlinks, a.id)
                    if link then list[#list + 1] = { link = link, real = false } end
                end
            end
        end
    end
    return list
end

-- Оценка предмета: BiS и прирост уровня важнее всего
function V.Choices()
    local A = ns.Analyzer
    if not A then return {} end
    local specID = ns.GetPlayerSpecID()
    local gear, _, tierSet = A.ScanGear()
    local bis = specID and A.FitPairs(ns.GetBis(specID, ns.char.context), gear) or {}
    local out, seen = {}, {}
    for _, r in ipairs(Rewards()) do
        local id = ItemIDFromLink(r.link)
        if id and not seen[r.link] then
            seen[r.link] = true
            local slots = A.ItemSlots(id)
            local ilvl = A.ItemLevel(r.link)
            local best
            for _, slot in ipairs(slots or {}) do
                local cur = gear[slot]
                local curIlvl = cur and cur.ilvl or 0
                local isBis = bis[slot] == id
                local gain = ilvl and (ilvl - curIlvl) or 0
                local score = (isBis and 40 or 0) + gain
                if cur and cur.id == id then score = score - 100 end
                if not best or score > best.score then
                    best = {
                        score = score, slot = slot, isBis = isBis, curLink = cur and cur.link,
                        curIlvl = curIlvl > 0 and curIlvl or nil, gain = gain,
                        delta = ns.Extras and ns.Extras.StatDelta(A.Secondary(A.ItemStats(r.link)), cur and cur.sec) or nil,
                    }
                end
            end
            out[#out + 1] = {
                id = id, link = r.link, ilvl = ilvl, real = r.real,
                slot = best and best.slot, isBis = best and best.isBis, curLink = best and best.curLink,
                curIlvl = best and best.curIlvl, gain = best and best.gain or 0, score = best and best.score or -999,
                delta = best and best.delta,
            }
        end
    end
    table.sort(out, function(a, b) return a.score > b.score end)
    return out
end
