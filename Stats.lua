-- GelbergGuide: оценка характеристик (норм / добрать / перебор) и пометки в окне персонажа
local ADDON_NAME, ns = ...
local L = ns.L

local IsSecret = issecretvalue or function() return false end

ns.STAT_KEYS = {
    { key = "crit", text = "Критический удар" },
    { key = "haste", text = "Скорость" },
    { key = "mastery", text = "Искусность" },
    { key = "vers", text = "Универсальность" },
}
ns.RegisterLocalize(ns.STAT_KEYS)

local function Safe(f, ...)
    if not f then return nil end
    local ok, v = pcall(f, ...)
    if ok and v ~= nil and not IsSecret(v) then return v end
end

-- Проценты характеристик игрока, как в окне персонажа
function ns.GetPlayerStats()
    local out = {}
    out.crit = Safe(GetCritChance)
    out.haste = Safe(GetHaste)
    out.mastery = Safe(GetMasteryEffect)
    local cr = CR_VERSATILITY_DAMAGE_DONE
    if cr then
        local a = Safe(GetCombatRatingBonus, cr)
        local b = Safe(GetVersatilityBonus, cr)
        if a then out.vers = a + (b or 0) end
    end
    return out
end

-- Возвращает { status = "good"|"low"|"high", text, color, target, low, high } или nil
function ns.EvaluateStat(specID, key, value)
    local t = specID and ns.GetInfo(specID, "statTargets")
    if not t or not t[key] or not value then return nil end
    local target = t[key]
    local low = target - math.max(2, target * 0.1)
    local high = target + math.max(4, target * 0.15)
    local C = ns.Skin.C
    if value < low then
        return { status = "low", text = L("добрать"), color = C.warn, target = target, low = low, high = high }
    elseif value > high then
        return { status = "high", text = L("перебор"), color = C.bad, target = target, low = low, high = high }
    end
    return { status = "good", text = L("норм"), color = C.good, target = target, low = low, high = high }
end

----------------------------------------------------------------------
-- Пометки справа от значений в окне персонажа
----------------------------------------------------------------------
local marks = {}      -- [строка характеристики] = fontstring
local markPass = {}   -- [строка] = номер обновления
local pass = 1

local function Mark(statFrame, key, unit)
    if unit and unit ~= "player" then return end
    if not statFrame then return end
    local fs = marks[statFrame]
    if not fs then
        fs = statFrame:CreateFontString(nil, "OVERLAY")
        fs:SetFont(STANDARD_TEXT_FONT, 10, "")
        fs:SetShadowColor(0, 0, 0, 1)
        fs:SetShadowOffset(1, -1)
        marks[statFrame] = fs
    end
    markPass[statFrame] = pass
    if not ns.db or ns.db.statMarks == false then fs:Hide() return end

    local spec = ns.GetPlayerSpecID()
    local value = ns.GetPlayerStats()[key]
    local ev = ns.EvaluateStat(spec, key, value)
    if not ev then fs:Hide() return end

    fs:ClearAllPoints()
    if statFrame.Value then
        fs:SetPoint("RIGHT", statFrame.Value, "LEFT", -6, 0)
    else
        fs:SetPoint("RIGHT", statFrame, "RIGHT", -60, 0)
    end
    fs:SetText(ev.text)
    fs:SetTextColor(ev.color[1], ev.color[2], ev.color[3])
    fs:Show()
end

function ns.InitStatMarks()
    local hooks = {
        PaperDollFrame_SetCritChance = "crit",
        PaperDollFrame_SetHaste = "haste",
        PaperDollFrame_SetMastery = "mastery",
        PaperDollFrame_SetVersatility = "vers",
    }
    for func, key in pairs(hooks) do
        if _G[func] then
            pcall(hooksecurefunc, func, function(statFrame, unit)
                pcall(Mark, statFrame, key, unit)
            end)
        end
    end
    -- строки окна персонажа переиспользуются: прячем пометки на строках,
    -- которые в этот раз показали другую характеристику
    if PaperDollFrame_UpdateStats then
        pcall(hooksecurefunc, "PaperDollFrame_UpdateStats", function()
            for frame, fs in pairs(marks) do
                if markPass[frame] ~= pass then fs:Hide() end
            end
            pass = pass + 1
        end)
    end
end

-- Выключение прячет пометки сразу; включение покажет их при следующем обновлении окна персонажа
function ns.RefreshStatMarks()
    if ns.db and ns.db.statMarks == false then
        for _, fs in pairs(marks) do fs:Hide() end
    end
end
