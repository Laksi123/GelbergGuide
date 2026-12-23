-- GelbergGuide: подсказка ротации.
-- Показывает заклинание, которое рекомендует встроенный помощник ротации Blizzard
-- (C_AssistedCombat), и под ним коротко поясняет, зачем оно, по нашему руководству.
-- Сам решать, что нажимать, аддон в Midnight не может: данные об откатах и аурах в бою закрыты.
local ADDON_NAME, ns = ...
local L = ns.L
local S = ns.Skin

local R = {}
ns.Rotation = R

local frame, ticker

-- Ошибки не должны сыпаться потоком: ловим их и показываем каждую один раз в чате.
local seenErr = {}
local function Guard(where, fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            local key = where .. tostring(err):sub(1, 120)
            if not seenErr[key] then
                seenErr[key] = true
                ns.Print("|cffff6060[Rotation/" .. where .. "]|r " .. tostring(err))
            end
        end
    end
end
local lastSpell, lastSpec
local explain = {}   -- spellID -> { text, title }

local SIZES = { 32, 40, 48, 64 }
local ALPHAS = { 1, 0.6, 0.3, 0 }
local lastKey, keyStamp = nil, 0

-- настройки хранятся на персонажа (если он известен), иначе на аккаунт
function R.Cfg()
    local holder = ns.char or ns.db
    holder.rot = holder.rot or { on = false, size = 48, locked = false, why = true }
    local c = holder.rot
    if c.key == nil then c.key = true end
    if c.alpha == nil then c.alpha = 1 end
    return c
end

function R.Available()
    return C_AssistedCombat and C_AssistedCombat.GetNextCastSpell ~= nil
end

-- (доступен ли помощник, причина)
function R.Status()
    if not R.Available() then return false, "API" end
    if C_AssistedCombat.IsAvailable then
        local ok, avail, why = pcall(C_AssistedCombat.IsAvailable)
        if ok then return avail ~= false, why end
    end
    return true
end

local function SpellName(id, fallback)
    local n = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)
    return n or fallback or ("#" .. id)
end

-- клавиша заклинания: ищем кнопку на панелях и берём её назначение
local function ShortKey(key)
    key = key:upper()
    key = key:gsub("SHIFT%-", "S+"):gsub("CTRL%-", "C+"):gsub("ALT%-", "A+")
    key = key:gsub("BUTTON(%d+)", "M%1"):gsub("MOUSEWHEELUP", "WU"):gsub("MOUSEWHEELDOWN", "WD")
    key = key:gsub("NUMPAD", "N"):gsub("SPACE", "Spc")
    return key
end

local BAR_CMD = {
    [0] = "ACTIONBUTTON", [1] = "ACTIONBUTTON", [2] = "MULTIACTIONBAR3BUTTON",
    [3] = "MULTIACTIONBAR4BUTTON", [4] = "MULTIACTIONBAR2BUTTON", [5] = "MULTIACTIONBAR1BUTTON",
    -- страницы форм друида и незаметности: те же кнопки главной панели
    [6] = "ACTIONBUTTON", [7] = "ACTIONBUTTON", [8] = "ACTIONBUTTON", [9] = "ACTIONBUTTON",
    [12] = "MULTIACTIONBAR5BUTTON", [13] = "MULTIACTIONBAR6BUTTON", [14] = "MULTIACTIONBAR7BUTTON",
}

local function SlotCommand(slot)
    local prefix = BAR_CMD[math.floor((slot - 1) / 12)]
    if not prefix then return nil end
    return prefix .. ((slot - 1) % 12 + 1)
end

-- все слоты панелей, где лежит заклинание (или его базовая форма)
local function Slots(id)
    local out = {}
    if not (C_ActionBar and C_ActionBar.FindSpellActionButtons) then return out end
    local ids = { id }
    local base = C_Spell.GetBaseSpell and C_Spell.GetBaseSpell(id)
    if base and base ~= id then ids[2] = base end
    for _, sid in ipairs(ids) do
        local ok, slots = pcall(C_ActionBar.FindSpellActionButtons, sid)
        if ok and type(slots) == "table" then
            for _, slot in ipairs(slots) do out[#out + 1] = slot end
        end
    end
    return out
end

-- страница главной панели, которая видна сейчас (в форме или незаметности она другая)
local function MainPage()
    local A = C_ActionBar
    local bonus = A and A.GetBonusBarOffset and A.GetBonusBarOffset()
    local page = A and A.GetActionBarPage and A.GetActionBarPage() or 1
    if page == 1 and type(bonus) == "number" and bonus > 0 then return 5 + bonus end
    return page - 1
end

local function FindKey(id)
    local slots, page, other = Slots(id), MainPage(), nil
    for _, slot in ipairs(slots) do
        local cmd = SlotCommand(slot)
        local k = cmd and GetBindingKey(cmd)
        if k then
            local bar = math.floor((slot - 1) / 12)
            -- сначала кнопки, которые видны сейчас; остальные страницы главной панели запасные
            if BAR_CMD[bar] ~= "ACTIONBUTTON" or bar == page then return ShortKey(k) end
            other = other or ShortKey(k)
        end
    end
    return other
end
R.FindKey = FindKey

-- ===== подсветка кнопки на панели действий =====
-- Кнопки стандартных панелей Blizzard, а также Bartender4 и ElvUI (по полю action)
local BUTTON_PREFIXES = {
    { "ActionButton", 12 }, { "MultiBarBottomLeftButton", 12 }, { "MultiBarBottomRightButton", 12 },
    { "MultiBarRightButton", 12 }, { "MultiBarLeftButton", 12 }, { "MultiBar5Button", 12 },
    { "MultiBar6Button", 12 }, { "MultiBar7Button", 12 }, { "BT4Button", 180 },
}
for bar = 1, 10 do BUTTON_PREFIXES[#BUTTON_PREFIXES + 1] = { "ElvUI_Bar" .. bar .. "Button", 12 } end

local function ButtonsForSlots(slots)
    local want, found = {}, {}
    for _, s in ipairs(slots) do want[s] = true end
    if next(want) == nil then return found end
    for _, p in ipairs(BUTTON_PREFIXES) do
        for i = 1, p[2] do
            local b = _G[p[1] .. i]
            if b and b.IsVisible and b:IsVisible() then
                local a = b.action
                if not a and b.GetAttribute then a = b:GetAttribute("action") end
                if type(a) == "number" and want[a] then found[#found + 1] = b end
            end
        end
    end
    return found
end

local hlPool, hlUsed = {}, 0
local function NewGlow()
    local g = CreateFrame("Frame", nil, UIParent)
    g:SetFrameStrata("HIGH")
    g.edges = {}
    for i = 1, 4 do
        local t = g:CreateTexture(nil, "OVERLAY")
        t:SetColorTexture(1, 0.85, 0.1, 1)
        g.edges[i] = t
    end
    g.ag = g:CreateAnimationGroup()
    g.ag:SetLooping("BOUNCE")
    local a = g.ag:CreateAnimation("Alpha")
    a:SetFromAlpha(1) a:SetToAlpha(0.35) a:SetDuration(0.45)
    return g
end

local HL_STYLES = { "dim", "solid", "pulse" }
local HL_STYLE_NAMES = { dim = "Затемнение остальных", solid = "Сплошная рамка", pulse = "Пульсация" }
local HL_COLORS = { { 1, 0.85, 0.1 }, { 0.2, 1, 0.3 }, { 1, 0.25, 0.25 }, { 0.3, 0.8, 1 } }
local HL_COLOR_NAMES = { "Жёлтый", "Зелёный", "Красный", "Голубой" }

local dimmed = {}
local function HideHighlights()
    for i = 1, #hlPool do hlPool[i]:Hide() if hlPool[i].ag then hlPool[i].ag:Stop() end end
    hlUsed = 0
    for b, a in pairs(dimmed) do b:SetAlpha(a) end
    wipe(dimmed)
end

local function ShowHighlight(btn, style, color)
    hlUsed = hlUsed + 1
    local g = hlPool[hlUsed]
    if not g then g = NewGlow() hlPool[hlUsed] = g end
    for i = 1, 4 do g.edges[i]:SetColorTexture(color[1], color[2], color[3], 1) end
    local T = style == "pulse" and 3 or 4
    g:SetParent(btn)
    g:ClearAllPoints()
    g:SetPoint("TOPLEFT", btn, "TOPLEFT", -T, T)
    g:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", T, -T)
    g:SetFrameStrata("HIGH")
    local e = g.edges
    e[1]:ClearAllPoints() e[1]:SetPoint("TOPLEFT") e[1]:SetPoint("TOPRIGHT") e[1]:SetHeight(T)
    e[2]:ClearAllPoints() e[2]:SetPoint("BOTTOMLEFT") e[2]:SetPoint("BOTTOMRIGHT") e[2]:SetHeight(T)
    e[3]:ClearAllPoints() e[3]:SetPoint("TOPLEFT") e[3]:SetPoint("BOTTOMLEFT") e[3]:SetWidth(T)
    e[4]:ClearAllPoints() e[4]:SetPoint("TOPRIGHT") e[4]:SetPoint("BOTTOMRIGHT") e[4]:SetWidth(T)
    g:Show()
    g:SetAlpha(1)
    if style == "pulse" then g.ag:Play() else g.ag:Stop() end
end

local function DimOthers(keep)
    local isKeep = {}
    for _, b in ipairs(keep) do isKeep[b] = true end
    for _, p in ipairs(BUTTON_PREFIXES) do
        for i = 1, p[2] do
            local b = _G[p[1] .. i]
            if b and b.IsVisible and b:IsVisible() and not isKeep[b] and b.SetAlpha and not dimmed[b] then
                dimmed[b] = b:GetAlpha()
                b:SetAlpha(0.3)
            end
        end
    end
end

local hlSpell
local function UpdateHighlight(id)
    local c = R.Cfg()
    if not id or c.hl == false then
        if hlSpell then HideHighlights() hlSpell = nil end
        return
    end
    if id == hlSpell then return end
    hlSpell = id
    HideHighlights()
    local style = c.hlStyle or "dim"
    local color = HL_COLORS[c.hlColor or 1] or HL_COLORS[1]
    local found = ButtonsForSlots(Slots(id))
    for _, b in ipairs(found) do ShowHighlight(b, style, color) end
    if style == "dim" and #found > 0 then DimOthers(found) end
end
R.Slots = Slots

-- строки руководства -> пояснения по заклинаниям
local function BuildExplain()
    wipe(explain)
    local spec = ns.GetPlayerSpecID and ns.GetPlayerSpecID()
    lastSpec = spec
    if not spec then return end
    local rot = ns.GetInfo(spec, "rotation")
    if not rot then return end
    for _, sec in ipairs(rot) do
        for _, line in ipairs(sec.lines or {}) do
            local clean = line:gsub("{s:(%d+)|([^}]*)}", function(id, name)
                return SpellName(tonumber(id), name)
            end)
            clean = clean:gsub("^%d+%.%s*", "")
            for sid in line:gmatch("{s:(%d+)|") do
                local id = tonumber(sid)
                if not explain[id] then explain[id] = { text = clean, title = sec.title } end
            end
        end
    end
end

local function Save()
    local p, _, rp, x, y = frame:GetPoint()
    local c = R.Cfg()
    c.point = { p, rp, x, y }
end

local function Build()
    frame = S.Panel(UIParent, S.C.bg, "GelbergGuideRotation")
    frame:SetFrameStrata("MEDIUM")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) if not R.Cfg().locked then self:StartMoving() end end)
    frame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() Save() end)

    frame.btn = CreateFrame("Button", nil, frame)
    frame.btn:SetPoint("TOPLEFT", 4, -4)
    frame.icon = frame.btn:CreateTexture(nil, "ARTWORK")
    frame.icon:SetAllPoints()
    frame.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    frame.cd = CreateFrame("Cooldown", nil, frame.btn, "CooldownFrameTemplate")
    frame.cd:SetAllPoints()
    frame.btn:SetScript("OnEnter", function(self)
        if not lastSpell then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetSpellByID(lastSpell)
        GameTooltip:Show()
    end)
    frame.btn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    frame.btn:RegisterForDrag("LeftButton")
    frame.btn:SetScript("OnDragStart", function() if not R.Cfg().locked then frame:StartMoving() end end)
    frame.btn:SetScript("OnDragStop", function() frame:StopMovingOrSizing() Save() end)

    -- клавиша: крупно, на тёмной подложке внизу значка
    frame.keyBg = frame.btn:CreateTexture(nil, "OVERLAY", nil, 6)
    frame.keyBg:SetColorTexture(0, 0, 0, 0.72)
    frame.keyBg:SetPoint("BOTTOMLEFT", 0, 0)
    frame.keyBg:SetPoint("BOTTOMRIGHT", 0, 0)
    frame.keyBg:Hide()
    frame.key = S.Text(frame.btn, 20, { 1, 0.85, 0.2 }, "THICKOUTLINE", "OVERLAY")
    frame.key:SetPoint("BOTTOM", frame.btn, "BOTTOM", 0, 2)
    frame.key:SetJustifyH("CENTER")

    if frame.SetResizable then frame:SetResizable(true) end
    if frame.SetResizeBounds then frame:SetResizeBounds(110, 34, 700, 400) end
    frame.grip = CreateFrame("Button", nil, frame)
    frame.grip:SetSize(14, 14)
    frame.grip:SetPoint("BOTTOMRIGHT", -1, 1)
    frame.grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    frame.grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    frame.grip:SetScript("OnMouseDown", function() frame.sizing = true frame:StartSizing("BOTTOMRIGHT") end)
    frame.grip:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
        frame.sizing = false
        local c = R.Cfg()
        c.w, c.h = math.floor(frame:GetWidth() + 0.5), math.floor(frame:GetHeight() + 0.5)
        R.Apply()
    end)

    frame.name = S.Text(frame, 12, S.Accent())
    frame.name:SetJustifyH("LEFT")
    frame.name:SetWordWrap(false)
    frame.why = S.Text(frame, 11, S.C.dim)
    frame.why:SetJustifyH("LEFT")
    frame.why:SetJustifyV("TOP")
    frame.why:SetWordWrap(true)
    return frame
end

local LayoutCds
local AUTO_TEXT_W = 230

-- Подгоняем окно под содержимое, если размер не задан вручную
local function Fit()
    local c = R.Cfg()
    if c.w and c.h then return end
    local size = c.size or 48
    local showWhy = c.why ~= false
    local showName = c.nameOn ~= false
    local nameW = showName and ((frame.name:GetStringWidth() or 0) + 2) or 0
    local whyW = showWhy and math.min(frame.why:GetStringWidth() or 0, AUTO_TEXT_W) or 0
    local textW = math.max(math.min(math.max(nameW, whyW), AUTO_TEXT_W), 60)
    if not c.w then
        if not showName and not showWhy then
            frame:SetWidth(size + 8)
        else
            frame:SetWidth(size + 8 + 8 + textW + 6)
        end
        frame.name:SetWidth(textW)
        frame.why:SetWidth(textW)
    end
    if not c.h then
        local h = size + 8
        if showWhy and whyW > 0 then
            h = math.max(h, 8 + (showName and 16 or 0) + (frame.why:GetStringHeight() or 0) + 8)
        end
        frame:SetHeight(h)
    end
end

local function Layout()
    local c = R.Cfg()
    local size = c.size or 48
    local w = c.w or (size + 8 + 8 + AUTO_TEXT_W + 6)
    local h = c.h or (size + 8)
    frame.btn:SetSize(size, size)
    local keySize = math.max(14, math.floor(size * 0.42))
    local path = frame.key:GetFont()
    if path then pcall(frame.key.SetFont, frame.key, path, keySize, "THICKOUTLINE") end
    frame.keyBg:SetHeight(keySize + 6)
    local textW = math.max(w - size - 8 - 8 - 6, 20)
    frame.name:ClearAllPoints()
    frame.name:SetPoint("TOPLEFT", frame.btn, "TOPRIGHT", 8, -2)
    frame.name:SetWidth(textW)
    frame.name:SetShown(c.nameOn ~= false)
    frame.why:ClearAllPoints()
    if c.nameOn ~= false then
        frame.why:SetPoint("TOPLEFT", frame.name, "BOTTOMLEFT", 0, -2)
    else
        frame.why:SetPoint("TOPLEFT", frame.btn, "TOPRIGHT", 8, -2)
    end
    frame.why:SetWidth(textW)
    frame.why:SetHeight(math.max(h - 34, 10))
    frame.why:SetShown(c.why ~= false)
    frame:SetSize(w, h)
    LayoutCds()
    frame:EnableMouse(not c.locked)
    frame.grip:SetShown(not c.locked)
    local a = c.alpha or 1
    frame.bg:SetAlpha(a)
    if frame.SetBorderColor then frame:SetBorderColor(0.25, 0.25, 0.28, a) end
    frame:ClearAllPoints()
    if c.point then
        frame:SetPoint(c.point[1], UIParent, c.point[2], c.point[3], c.point[4])
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, -160)
    end
end


-- ===== напоминания о больших кулдаунах =====
-- Список: свой (c.cds) или автоматический: заклинания ротации с базовым откатом от 60 с.
local CD_MIN = 60
local cdList, cdBtns = {}, {}
local cdBox

-- контейнер значков: можно перетащить мышью в любое место экрана
local function EnsureCdBox()
    if cdBox then return cdBox end
    cdBox = CreateFrame("Frame", nil, UIParent)
    cdBox:SetFrameStrata("MEDIUM")
    cdBox:SetClampedToScreen(true)
    cdBox:SetMovable(true)
    return cdBox
end

local function BaseCooldownMs(id)
    local f = (C_Spell and C_Spell.GetSpellBaseCooldown) or GetSpellBaseCooldown
    if not f then return 0 end
    local ok, ms = pcall(f, id)
    return (ok and tonumber(ms)) or 0
end

local function KnownSpell(id)
    local A = ns.API
    if A.IsPlayerSpell and A.IsPlayerSpell(id) then return true end
    if A.IsSpellInBook and A.IsSpellInBook(id) then return true end
    return false
end

local function BuildCdList()
    wipe(cdList)
    local c = R.Cfg()
    if c.cds and #c.cds > 0 then
        for _, id in ipairs(c.cds) do if KnownSpell(id) then cdList[#cdList + 1] = id end end
    elseif C_AssistedCombat and C_AssistedCombat.GetRotationSpells then
        local ok, list = pcall(C_AssistedCombat.GetRotationSpells)
        if ok and type(list) == "table" then
            local seen = {}
            for _, id in ipairs(list) do
                if type(id) == "number" and not seen[id] and KnownSpell(id) and BaseCooldownMs(id) >= CD_MIN * 1000 then
                    seen[id] = true
                    cdList[#cdList + 1] = id
                end
            end
            table.sort(cdList, function(a, b) return BaseCooldownMs(a) > BaseCooldownMs(b) end)
        end
    end
    while #cdList > 8 do table.remove(cdList) end
end

local function CdButton(i)
    local b = cdBtns[i]
    if b then return b end
    b = CreateFrame("Frame", nil, EnsureCdBox())
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b.cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    b.cd:SetAllPoints()
    b.edges = {}
    for k = 1, 4 do
        local t = b:CreateTexture(nil, "OVERLAY")
        t:SetColorTexture(0.2, 1, 0.3, 1)
        b.edges[k] = t
    end
    b.edges[1]:SetPoint("TOPLEFT") b.edges[1]:SetPoint("TOPRIGHT") b.edges[1]:SetHeight(2)
    b.edges[2]:SetPoint("BOTTOMLEFT") b.edges[2]:SetPoint("BOTTOMRIGHT") b.edges[2]:SetHeight(2)
    b.edges[3]:SetPoint("TOPLEFT") b.edges[3]:SetPoint("BOTTOMLEFT") b.edges[3]:SetWidth(2)
    b.edges[4]:SetPoint("TOPRIGHT") b.edges[4]:SetPoint("BOTTOMRIGHT") b.edges[4]:SetWidth(2)
    -- мигание при готовности
    b.flash = b:CreateTexture(nil, "OVERLAY", nil, 7)
    b.flash:SetAllPoints()
    b.flash:SetColorTexture(1, 1, 1, 0.8)
    b.flash:SetBlendMode("ADD")
    b.flash:SetAlpha(0)
    b.flashAG = b.flash:CreateAnimationGroup()
    b.flashAG:SetLooping("BOUNCE")
    local fa = b.flashAG:CreateAnimation("Alpha")
    fa:SetFromAlpha(0) fa:SetToAlpha(1) fa:SetDuration(0.25)
    b.cd:SetScript("OnCooldownDone", function() R.CdDone(b) end)
    b:EnableMouse(true)
    b:RegisterForDrag("LeftButton")
    b:SetScript("OnDragStart", function()
        if not R.Cfg().locked then cdBox:StartMoving() end
    end)
    b:SetScript("OnDragStop", function()
        cdBox:StopMovingOrSizing()
        local l, bt = cdBox:GetLeft(), cdBox:GetBottom()
        if l and bt then
            R.Cfg().cdPoint = { l, bt }
            cdBox:ClearAllPoints()
            cdBox:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", l, bt)
        end
    end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetSpellByID(self.spell)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    cdBtns[i] = b
    return b
end

function LayoutCds()
    if not frame then return end
    local c = R.Cfg()
    local sz = math.max(24, math.floor((c.size or 48) * 0.6))
    local box = EnsureCdBox()
    box:SetSize(math.max(#cdList, 1) * (sz + 3), sz)
    box:ClearAllPoints()
    if c.cdPoint then
        box:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", c.cdPoint[1], c.cdPoint[2])
    else
        box:SetPoint("TOPLEFT", frame, "BOTTOMLEFT", 0, -3)
    end
    box:SetShown(frame:IsShown())
    for i, id in ipairs(cdList) do
        local b = CdButton(i)
        b.spell = id
        b.icon:SetTexture((C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(id)) or 134400)
        b:SetSize(sz, sz)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", box, "TOPLEFT", (i - 1) * (sz + 3), 0)
        b:SetShown(c.cdOn ~= false)
    end
    for i = #cdList + 1, #cdBtns do cdBtns[i]:Hide() end
end

-- сигнал «кулдаун готов»: звук и/или мигание значка (включаются отдельно)
local SOUNDS = {
    { "Колокольчик", "UI_BNET_TOAST", 18019 },
    { "Пинг на карте", "MAP_PING", 3175 },
    { "Сообщение", "TELL_MESSAGE", 3081 },
    { "Квест выполнен", "IG_QUEST_LIST_COMPLETE", 878 },
    { "Будильник", "ALARM_CLOCK_WARNING_3", 12867 },
    { "Рейдовое предупреждение", "RAID_WARNING", 8959 },
}

local function PlaySignal(idx)
    local s = SOUNDS[idx or 1] or SOUNDS[1]
    local id = (SOUNDKIT and SOUNDKIT[s[2]]) or s[3]
    pcall(PlaySound, id, "Master")
end

function R.SoundName() return SOUNDS[R.Cfg().cdSoundId or 1][1] end
function R.CycleSound()
    local c = R.Cfg()
    c.cdSoundId = ((c.cdSoundId or 1) % #SOUNDS) + 1
    PlaySignal(c.cdSoundId)
end

function R.Alert(b, force)
    local c = R.Cfg()
    local now = GetTime and GetTime() or 0
    if not force and b.lastAlert and now - b.lastAlert < 3 then return end
    b.lastAlert = now
    if c.cdFlash ~= false and b.flashAG then
        b.flashAG:Play()
        C_Timer.After(1.5, function() b.flashAG:Stop() b.flash:SetAlpha(0) end)
    end
    if c.cdSound then PlaySignal(c.cdSoundId) end
end

-- Игра сама сообщает, что вращение отката закончилось: так работает и в бою, когда числа закрыты
function R.CdDone(b)
    local c = R.Cfg()
    if c.cdOn == false then return end
    -- откат короче 2 секунд — это общий откат, а не большой кулдаун
    if b.castAt and GetTime() - b.castAt >= 2 then
        R.Alert(b)
        R.LogReady(b.spell)
    end
    b.castAt = nil
end

function R.TestAlert()
    local b = cdBtns[1]
    if b and b:IsShown() then R.Alert(b, true) else ns.Print(L("нет значков кулдаунов для проверки")) end
end
function R.SetCdSound(v) R.Cfg().cdSound = v and true or false end
function R.SetCdFlash(v) R.Cfg().cdFlash = v and true or false end

local function SetEdges(b, on)
    for k = 1, 4 do b.edges[k]:SetShown(on) end
end

local function UpdateCds()
    local c = R.Cfg()
    if c.cdOn == false then
        for i = 1, #cdBtns do cdBtns[i]:Hide() end
        return
    end
    for i, id in ipairs(cdList) do
        local b = cdBtns[i]
        if b then
            b:Show()
            local ready
            local info = C_Spell.GetSpellCooldown and C_Spell.GetSpellCooldown(id)
            local st, du = info and info.startTime, info and info.duration
            if info and not (issecretvalue and (issecretvalue(st) or issecretvalue(du))) then
                ready = not ((du or 0) > 1.6 and (st or 0) > 0)
                if b.lastSt ~= st or b.lastDu ~= du then
                    b.lastSt, b.lastDu = st, du
                    b.cd:SetCooldown(st or 0, du or 0)
                end
            elseif C_Spell.GetSpellCooldownDuration and b.cd.SetCooldownFromDurationObject then
                -- числа закрыты: пусть рисует игра, готовность не определяем
                pcall(function() b.cd:SetCooldownFromDurationObject(C_Spell.GetSpellCooldownDuration(id)) end)
            end
            if ready ~= nil then b.lastReady = ready end
            b.icon:SetDesaturated(ready == false)
            b.icon:SetAlpha(ready == false and 0.55 or 1)
            SetEdges(b, ready == true)
        end
    end
end


-- ===== лог боёв =====
-- Для каждого большого кулдауна считаем, сколько раз он был использован и сколько секунд
-- простоял готовым. Игра скрывает числа отката в бою, поэтому ориентируемся только на то,
-- идёт ли вращение отката на значке (это видно без чтения закрытых данных).
local fight
local LOG_MAX = 10

local function Holder()
    local h = ns.char or ns.db
    h.rotLog = h.rotLog or {}
    return h.rotLog
end

local function FightStart()
    if not frame or R.Cfg().cdOn == false or #cdList == 0 then fight = nil return end
    local now = GetTime and GetTime() or 0
    fight = { t0 = now, time = time and time() or 0, cds = {} }
    for i, id in ipairs(cdList) do
        local b = cdBtns[i]
        local busy = b and b.lastReady == false or false
        fight.cds[id] = { use = 0, idle = 0, busy = busy, ready = (not busy) and now or nil, shownAt = nil }
    end
end

-- Использование: успешный каст нашего кулдауна. Готовность: игра сообщила, что откат закончился.
local function CdIndexFor(spellID)
    for i, id in ipairs(cdList) do
        if id == spellID then return i, id end
    end
    local base = C_Spell.GetBaseSpell and C_Spell.GetBaseSpell(spellID)
    if base and base ~= spellID then
        for i, id in ipairs(cdList) do
            if id == base then return i, id end
        end
    end
end

function R.OnCast(spellID)
    if type(spellID) ~= "number" or (issecretvalue and issecretvalue(spellID)) then return end
    local i, id = CdIndexFor(spellID)
    if not i then return end
    local now = GetTime and GetTime() or 0
    local b = cdBtns[i]
    if b then b.castAt = now end
    local st = fight and fight.cds[id]
    if st and not st.busy then
        st.busy = true
        st.use = st.use + 1
        if st.ready then st.idle = st.idle + math.max(now - st.ready, 0) st.ready = nil end
    end
end

function R.LogReady(id)
    local st = fight and id and fight.cds[id]
    if st and st.busy then
        st.busy = false
        st.ready = GetTime and GetTime() or 0
    end
end

local function FmtTime(s) return ("%d:%02d"):format(math.floor(s / 60), math.floor(s % 60)) end

function R.LogLines(limit)
    local out = {}
    local log = Holder()
    for i = #log, math.max(#log - (limit or 5) + 1, 1), -1 do
        local f = log[i]
        local parts = {}
        for _, e in ipairs(f.cds) do
            local nm = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(e.id) or ("#" .. e.id)
            parts[#parts + 1] = ("%s: %d x, %s %d %s"):format(nm, e.use, L("простой"), math.floor(e.idle + 0.5), L("с"))
        end
        out[#out + 1] = (date and date("%H:%M", f.time) or "") .. " " .. L("бой") .. " " .. FmtTime(f.dur) .. " - " .. table.concat(parts, "; ")
    end
    return out
end

local function FightEnd()
    if not fight then return end
    local f = fight
    fight = nil
    local now = GetTime and GetTime() or 0
    local dur = now - f.t0
    if dur < 15 then return end
    local rec = { time = f.time, dur = dur, cds = {} }
    for _, id in ipairs(cdList) do
        local st = f.cds[id]
        if st then
            if not st.busy and st.ready then st.idle = st.idle + (now - st.ready) end
            rec.cds[#rec.cds + 1] = { id = id, use = st.use, idle = st.idle }
        end
    end
    if #rec.cds == 0 then return end
    local log = Holder()
    log[#log + 1] = rec
    while #log > LOG_MAX do table.remove(log, 1) end
    if R.Cfg().logPrint ~= false then
        ns.Print(R.LogLines(1)[1])
    end
end

function R.ClearLog() wipe(Holder()) end
function R.SetLogPrint(v) R.Cfg().logPrint = v and true or false end

function R.RefreshCds()
    BuildCdList()
    LayoutCds()
end

-- список своих кулдаунов: "ID или название, ..." (пусто — автоматически)
function R.SetCds(text)
    local c = R.Cfg()
    text = (text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then c.cds = nil R.RefreshCds() return 0 end
    local list = {}
    for raw in text:gmatch("[^,;]+") do
        local part = raw:gsub("^%s+", ""):gsub("%s+$", "")
        local id = tonumber(part)
        if not id then
            local info = C_Spell.GetSpellInfo and C_Spell.GetSpellInfo(part)
            id = info and info.spellID
        end
        if id then list[#list + 1] = id end
    end
    c.cds = #list > 0 and list or nil
    R.RefreshCds()
    return #list
end
function R.GetCdsText()
    local c = R.Cfg()
    local t = {}
    for _, id in ipairs(c.cds or {}) do t[#t + 1] = tostring(id) end
    return table.concat(t, ", ")
end
function R.ResetCdPos() R.Cfg().cdPoint = nil LayoutCds() end
function R.CdList() return cdList end
function R.SetCdOn(v) R.Cfg().cdOn = v and true or false R.RefreshCds() end
function R.HlStyleName() return HL_STYLE_NAMES[R.Cfg().hlStyle or "dim"] end
function R.HlColorName() return HL_COLOR_NAMES[R.Cfg().hlColor or 1] end
function R.CycleHlStyle()
    local c = R.Cfg()
    local cur = c.hlStyle or "dim"
    for i, s in ipairs(HL_STYLES) do if s == cur then c.hlStyle = HL_STYLES[i % #HL_STYLES + 1] break end end
    hlSpell = nil
end
function R.CycleHlColor()
    local c = R.Cfg()
    c.hlColor = ((c.hlColor or 1) % #HL_COLORS) + 1
    hlSpell = nil
end
function R.SetHighlight(v) R.Cfg().hl = v and true or false hlSpell = nil end

local function Update()
    if not frame or not frame:IsShown() then return end
    local spec = ns.GetPlayerSpecID and ns.GetPlayerSpecID()
    if spec ~= lastSpec then BuildExplain() end

    local ok, id = pcall(C_AssistedCombat.GetNextCastSpell)
    if not ok or type(id) ~= "number" or (issecretvalue and issecretvalue(id)) then id = nil end

    local c = R.Cfg()
    local key
    if id and c.key then
        local now = GetTime and GetTime() or 0
        if id ~= lastSpell or now - keyStamp > 1 then
            lastKey = FindKey(id)
            keyStamp = now
        end
        key = lastKey
    end
    frame.key:SetText(key or "")
    frame.keyBg:SetShown(key ~= nil)

    local label = id and (SpellName(id) .. ((c.key and not key) and L("  |cffff6060не на панели|r") or "")) or nil
    if id ~= lastSpell or label ~= frame.shown then
        lastSpell = id
        frame.shown = label
        if id then
            local tex = C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(id)
            frame.icon:SetTexture(tex or 134400)
            frame.name:SetText(label)
            local e = explain[id]
            frame.why:SetText(e and e.text or "")
        else
            frame.icon:SetTexture(134400)
            frame.name:SetText(L("|cff808080Нет рекомендации|r"))
            frame.why:SetText(L("Выбери цель или начни бой."))
        end
        Fit()
    end

    if id then
        local usable = true
        if C_Spell.IsSpellUsable then
            local u = C_Spell.IsSpellUsable(id)
            if not (issecretvalue and issecretvalue(u)) and u == false then usable = false end
        end
        frame.icon:SetDesaturated(not usable)
        frame.icon:SetAlpha(usable and 1 or 0.6)
        if C_Spell.GetSpellCooldown then
            local info = C_Spell.GetSpellCooldown(id)
            if info and not (issecretvalue and (issecretvalue(info.startTime) or issecretvalue(info.duration))) then
                frame.cd:SetCooldown(info.startTime or 0, info.duration or 0)
            end
        end
    else
        frame.icon:SetDesaturated(true)
        frame.icon:SetAlpha(0.4)
    end
    UpdateHighlight(id)
    UpdateCds()
end

function R.Apply()
    local c = R.Cfg()
    if c.on and R.Available() then
        if not frame then Build() end
        Layout()
        BuildExplain()
        hlSpell = nil
        R.RefreshCds()
        lastSpell = false
        frame:Show()
        if cdBox then cdBox:Show() end
        if not ticker then ticker = C_Timer.NewTicker(0.1, Guard("Update", Update)) end
        Update()
    else
        if frame then frame:Hide() end
        if cdBox then cdBox:Hide() end
        HideHighlights() hlSpell = nil
        if ticker then ticker:Cancel() ticker = nil end
    end
end

function R.SetEnabled(on)
    if on and not R.Available() then
        ns.Print(L("помощник ротации Blizzard недоступен в этой версии игры"))
        return
    end
    R.Cfg().on = on and true or false
    R.Apply()
end

function R.SetLocked(v) R.Cfg().locked = v and true or false R.Apply() end
function R.SetWhy(v) R.Cfg().why = v and true or false R.Apply() end
function R.SetName(v) R.Cfg().nameOn = v and true or false R.Apply() end
function R.SetKey(v) R.Cfg().key = v and true or false lastSpell = false R.Apply() end
function R.SetSize(w, h)
    local c = R.Cfg()
    c.w = w and math.max(110, math.min(700, w)) or nil
    c.h = h and math.max(34, math.min(400, h)) or nil
    R.Apply()
end
function R.CycleAlpha()
    local c = R.Cfg()
    local cur, nxt = c.alpha or 1, ALPHAS[1]
    for i, a in ipairs(ALPHAS) do if math.abs(a - cur) < 0.01 then nxt = ALPHAS[i % #ALPHAS + 1] end end
    c.alpha = nxt
    R.Apply()
end
function R.CycleSize()
    local c = R.Cfg()
    local cur, nxt = c.size or 48, SIZES[1]
    for i, s in ipairs(SIZES) do if s == cur then nxt = SIZES[i % #SIZES + 1] end end
    c.size = nxt
    R.Apply()
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
ev:RegisterEvent("UPDATE_BINDINGS")
ev:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
ev:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
ev:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
ev:RegisterEvent("SPELLS_CHANGED")
ev:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
ev:RegisterEvent("PLAYER_REGEN_DISABLED")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("TRAIT_CONFIG_UPDATED")
ev:SetScript("OnEvent", Guard("Event", function(_, event, _, _, spellID)
    if event == "UNIT_SPELLCAST_SUCCEEDED" then R.OnCast(spellID) return end
    if event == "PLAYER_SPECIALIZATION_CHANGED" and frame then BuildExplain() lastSpell = false end
    if event == "PLAYER_REGEN_DISABLED" then FightStart() end
    if event == "PLAYER_REGEN_ENABLED" then FightEnd() end
    if event == "UPDATE_BINDINGS" or event == "ACTIONBAR_SLOT_CHANGED" or event == "UPDATE_BONUS_ACTIONBAR" or event == "ACTIONBAR_PAGE_CHANGED" then keyStamp = 0 hlSpell = nil end
    if (event == "SPELLS_CHANGED" or event == "TRAIT_CONFIG_UPDATED" or event == "PLAYER_SPECIALIZATION_CHANGED") and frame then
        C_Timer.After(0.5, Guard("Cds", R.RefreshCds))
    end
    if event == "PLAYER_ENTERING_WORLD" then C_Timer.After(1, Guard("Apply", R.Apply)) end
end))
