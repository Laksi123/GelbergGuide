-- GelbergGuide: строка SimulationCraft для Raidbots (Quick Sim)
-- Собирается из надетых предметов, как это делает аддон SimulationCraft.
local ADDON_NAME, ns = ...
local L = ns.L
local S = ns.Skin

local SC = {}
ns.SimC = SC

local SIMC_SLOTS = {
    { inv = 1, name = "head" }, { inv = 2, name = "neck" }, { inv = 3, name = "shoulder" },
    { inv = 15, name = "back" }, { inv = 5, name = "chest" }, { inv = 9, name = "wrist" },
    { inv = 10, name = "hands" }, { inv = 6, name = "waist" }, { inv = 7, name = "legs" },
    { inv = 8, name = "feet" }, { inv = 11, name = "finger1" }, { inv = 12, name = "finger2" },
    { inv = 13, name = "trinket1" }, { inv = 14, name = "trinket2" },
    { inv = 16, name = "main_hand" }, { inv = 17, name = "off_hand" },
}

-- имена специализаций в SimulationCraft (по-английски, независимо от языка клиента)
local SPEC_NAME = {
    [62] = "arcane", [63] = "fire", [64] = "frost",
    [65] = "holy", [66] = "protection", [70] = "retribution",
    [71] = "arms", [72] = "fury", [73] = "protection",
    [102] = "balance", [103] = "feral", [104] = "guardian", [105] = "restoration",
    [250] = "blood", [251] = "frost", [252] = "unholy",
    [253] = "beast_mastery", [254] = "marksmanship", [255] = "survival",
    [256] = "discipline", [257] = "holy", [258] = "shadow",
    [259] = "assassination", [260] = "outlaw", [261] = "subtlety",
    [262] = "elemental", [263] = "enhancement", [264] = "restoration",
    [265] = "affliction", [266] = "demonology", [267] = "destruction",
    [268] = "brewmaster", [269] = "windwalker", [270] = "mistweaver",
    [577] = "havoc", [581] = "vengeance", [1480] = "devourer",
    [1467] = "devastation", [1468] = "preservation", [1473] = "augmentation",
}

local ROLE = { TANK = "tank", HEALER = "heal", DAMAGER = "attack" }

local function Snake(s)
    s = s:gsub("(%l)(%u)", "%1_%2")
    return s:lower()
end

-- разбор ссылки: item:ID:чары:камни...:контекст:число бонусов:бонусы
local function ParseLink(link)
    local body = link:match("item:([^|]+)")
    if not body then return nil end
    local f = {}
    for v in (body .. ":"):gmatch("([^:]*):") do f[#f + 1] = v end
    local id = tonumber(f[1])
    if not id then return nil end
    local t = { id = id }
    local ench = tonumber(f[2])
    if ench and ench > 0 then t.enchant = ench end
    local gems = {}
    for i = 3, 6 do
        local g = tonumber(f[i])
        if g and g > 0 then gems[#gems + 1] = g end
    end
    if #gems > 0 then t.gems = gems end
    local ctx = tonumber(f[12])
    if ctx and ctx > 0 then t.context = ctx end
    local nb = tonumber(f[13]) or 0
    local bonus = {}
    for i = 1, nb do
        local b = tonumber(f[13 + i])
        if b then bonus[#bonus + 1] = b end
    end
    if #bonus > 0 then t.bonus = bonus end
    return t
end

function SC.Build()
    local lines = {}
    local name = UnitName("player")
    local _, classFile = UnitClass("player")
    local _, raceToken = UnitRace("player")
    local specID = ns.GetPlayerSpecID()
    local specName = specID and SPEC_NAME[specID]
    local role = ROLE[select(5, ns.API.GetSpecializationInfo(ns.API.GetSpecialization() or 1)) or ""] or "attack"

    lines[#lines + 1] = "# Created by GelbergGuide (alexgelberg)"
    lines[#lines + 1] = string.format('%s="%s"', Snake(classFile or "warrior"), name or "Character")
    lines[#lines + 1] = "level=" .. (UnitLevel("player") or 90)
    local race = raceToken and Snake(raceToken) or "human"
    if race == "scourge" then race = "undead" end
    lines[#lines + 1] = "race=" .. race
    local region = GetCurrentRegionName and GetCurrentRegionName()
    if region then lines[#lines + 1] = "region=" .. region:lower() end
    local realm = GetNormalizedRealmName and GetNormalizedRealmName()
    if realm then lines[#lines + 1] = "server=" .. realm:lower() end
    lines[#lines + 1] = "role=" .. role
    if specName then lines[#lines + 1] = "spec=" .. specName end

    -- талант-строка текущей раскладки
    local cfg = C_ClassTalents and C_ClassTalents.GetActiveConfigID and C_ClassTalents.GetActiveConfigID()
    if cfg and C_Traits and C_Traits.GenerateImportString then
        local ok, str = pcall(C_Traits.GenerateImportString, cfg)
        if ok and type(str) == "string" and str ~= "" then lines[#lines + 1] = "talents=" .. str end
    end
    lines[#lines + 1] = ""

    for _, sl in ipairs(SIMC_SLOTS) do
        local link = GetInventoryItemLink("player", sl.inv)
        local it = link and ParseLink(link)
        if it then
            local parts = { sl.name .. "=,id=" .. it.id }
            if it.bonus then parts[#parts + 1] = "bonus_id=" .. table.concat(it.bonus, "/") end
            if it.gems then parts[#parts + 1] = "gem_id=" .. table.concat(it.gems, "/") end
            if it.enchant then parts[#parts + 1] = "enchant_id=" .. it.enchant end
            lines[#lines + 1] = table.concat(parts, ",")
        end
    end
    return table.concat(lines, "\n")
end

----------------------------------------------------------------------
-- Окно с текстом для копирования
----------------------------------------------------------------------
local win

local function BuildWindow()
    win = S.Panel(UIParent, S.C.bg, "GelbergGuideSimC")
    win:SetSize(520, 330)
    win:SetPoint("CENTER")
    win:SetFrameStrata("DIALOG")
    win:SetMovable(true)
    win:EnableMouse(true)
    win:RegisterForDrag("LeftButton")
    win:SetScript("OnDragStart", win.StartMoving)
    win:SetScript("OnDragStop", win.StopMovingOrSizing)
    win:Hide()
    tinsert(UISpecialFrames, "GelbergGuideSimC")

    win.title = S.Text(win, 14, S.Accent())
    win.title:SetPoint("TOPLEFT", 12, -10)
    local close = S.Close(win)
    close:SetPoint("TOPRIGHT", -6, -6)
    close:SetScript("OnClick", function() win:Hide() end)

    win.hint = S.Text(win, 11, S.C.dim)
    win.hint:SetPoint("TOPLEFT", 12, -34)
    win.hint:SetPoint("RIGHT", -12, 0)
    win.hint:SetJustifyH("LEFT")
    win.hint:SetWordWrap(true)

    local sf = CreateFrame("ScrollFrame", "GelbergGuideSimCScroll", win, "InputScrollFrameTemplate")
    sf:SetPoint("TOPLEFT", 12, -74)
    sf:SetPoint("BOTTOMRIGHT", -12, 12)
    sf.EditBox:SetFontObject(ChatFontNormal)
    sf.EditBox:SetWidth(sf:GetWidth() - 18)
    sf.EditBox:SetMaxLetters(0)
    if sf.CharCount then sf.CharCount:Hide() end
    sf.EditBox:SetScript("OnEscapePressed", function() win:Hide() end)
    win.edit = sf.EditBox
end

function SC.Show()
    if not win then BuildWindow() end
    win.title:SetText(L("Строка для Raidbots"))
    win.hint:SetText(L("Выделено всё: нажми Ctrl+C. Затем открой raidbots.com, выбери Quick Sim и вставь текст (Ctrl+V)."))
    local ok, text = pcall(SC.Build)
    win.edit:SetText(ok and text or (L("Ошибка: ") .. tostring(text)))
    win:Show()
    win.edit:SetFocus()
    win.edit:HighlightText()
end
