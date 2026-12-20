-- GelbergGuide: счётчик урона, исцеления и другого. Отдельное окно, включается и выключается.
-- Данные даёт встроенный счётчик Blizzard (C_DamageMeter). В бою числа закрыты («секретные»),
-- поэтому с ними ничего не считается: их только передают в полосы и текст.
local ADDON_NAME, ns = ...
local L = ns.L
local S = ns.Skin

local M = {}
ns.Meter = M

local METRICS = {
    { "Урон", "DamageDone", 0, true },
    { "Исцеление", "HealingDone", 2, true },
    { "Принятый урон", "DamageTaken", 7, true },
    { "Поглощение", "Absorbs", 4, false },
    { "Прерывания", "Interrupts", 5, false },
    { "Рассеивания", "Dispels", 6, false },
    { "Урон в секунду", "Dps", 1, false, true },
    { "Исцеление в секунду", "Hps", 3, false, true },
    { "Избегаемый урон", "AvoidableDamageTaken", 8, false },
}
-- порядок в выпадающем списке (номера из METRICS)
local MENU_ORDER = { 1, 7, 2, 8, 3, 9, 4, 5, 6 }
local SESSIONS = {
    current = { "Текущий бой", "Current", 1 },
    overall = { "Весь забег", "Overall", 0 },
}
local ROWS = { 5, 8, 10, 12, 15 }
local ROW_H = { 16, 18, 20, 24 }
local FONTS = { 10, 11, 12, 14 }
local ALPHAS = { 1, 0.8, 0.5, 0.2 }
local MAX_ROWS = 40
local HEADER_H = 24
local COLS_H = 14
local TOP = HEADER_H + COLS_H
local COL_TOTAL, COL_PER, COL_PCT = 58, 58, 38
local GAP = 2
local WHITE = "Interface\\Buttons\\WHITE8X8"

local MAXWIN = 4
local wins = {}          -- окна по номерам: { i =, frame =, rows = }
local ticker
local seenErr = {}
M.sel = 1                -- какое окно сейчас настраивается в панели аддона

local function Guard(where, fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            local key = where .. tostring(err):sub(1, 120)
            if not seenErr[key] then
                seenErr[key] = true
                ns.Print("|cffff6060[Meter/" .. where .. "]|r " .. tostring(err))
            end
        end
    end
end

local function Defaults(c)
    if c.metric == nil then c.metric = 1 end
    if c.session == nil then c.session = "current" end
    if c.rows == nil then c.rows = 8 end
    if c.rowH == nil then c.rowH = 20 end
    if c.font == nil then c.font = 11 end
    if c.alpha == nil then c.alpha = 0.8 end
    if c.w == nil or (c.w == 300 and not c.wMig) then c.w = 340 end
    c.wMig = true
    if c.showPer == nil then c.showPer = true end
    if c.main == nil then c.main = "per" end
    if c.showPct == nil then c.showPct = true end
    return c
end

-- Окно 1 хранится прямо в ns.db.meter (так было раньше), дополнительные: ns.db.meter.extra[1..3]
local function CfgOf(i)
    ns.db.meter = ns.db.meter or {}
    local base = ns.db.meter
    if i == nil or i <= 1 then return Defaults(base) end
    base.extra = base.extra or {}
    local c = base.extra[i - 1]
    if not c then return Defaults(base) end
    return Defaults(c)
end

function M.Count()
    if not ns.db then return 1 end
    ns.db.meter = ns.db.meter or {}
    local e = ns.db.meter.extra
    return 1 + (e and #e or 0)
end

function M.Cfg(i)
    i = i or M.sel or 1
    if i > M.Count() then i = 1 M.sel = 1 end
    return CfgOf(i)
end

function M.Available()
    return C_DamageMeter ~= nil and C_DamageMeter.GetCombatSessionFromType ~= nil
end

local function Plain(v)
    return type(v) == "number" and not (issecretvalue and issecretvalue(v))
end

local function Enumeration(group, name, fallback)
    local e = Enum and Enum[group]
    return (e and e[name]) or fallback
end

local function Abbr(v)
    if AbbreviateNumbers then return AbbreviateNumbers(v) end
    if Plain(v) then
        if v >= 1e6 then return ("%.2fM"):format(v / 1e6) end
        if v >= 1e3 then return ("%.1fK"):format(v / 1e3) end
        return ("%d"):format(v)
    end
    return v
end

----------------------------------------------------------------------
-- Окно
----------------------------------------------------------------------
local function Save(w)
    local p, _, rp, x, y = w.frame:GetPoint()
    CfgOf(w.i).point = { p, rp, x, y }
end

local function HeaderButton(parent, size)
    local b = CreateFrame("Button", nil, parent)
    b.fs = S.Text(b, size or 11, S.Accent())
    b.fs:SetPoint("LEFT")
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    b.hl:SetColorTexture(1, 1, 1, 0.08)
    function b:SetLabel(t)
        self.fs:SetText(t)
        self:SetSize(math.max((self.fs:GetStringWidth() or 40) + 8, 24), 18)
    end
    return b
end

local function IconButton(parent, text, tip, onClick)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(16, 16)
    b.fs = S.Text(b, 15, S.C.dim)
    b.fs:SetPoint("CENTER", 0, 1)
    b.fs:SetText(text)
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    b.hl:SetColorTexture(1, 1, 1, 0.12)
    b:SetScript("OnClick", onClick)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText(tip)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

local function Build(w)
    local name = (w.i == 1) and "GelbergGuideMeter" or ("GelbergGuideMeter" .. w.i)
    local frame = S.Panel(UIParent, S.C.bg, name)
    w.frame = frame
    frame:SetFrameStrata("MEDIUM")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) if not CfgOf(w.i).locked then self:StartMoving() end end)
    frame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() Save(w) end)

    frame.metricBtn = HeaderButton(frame, 12)
    frame.metricBtn:SetPoint("TOPLEFT", 6, -3)
    frame.metricBtn:SetScript("OnClick", function() M.ToggleMenu(w) end)
    frame.sessionBtn = HeaderButton(frame, 10)
    frame.sessionBtn:SetPoint("LEFT", frame.metricBtn, "RIGHT", 6, 0)
    frame.sessionBtn.fs:SetTextColor(unpack(S.C.dim))
    frame.sessionBtn:SetScript("OnClick", function() M.ToggleMenu(w) end)

    -- кнопки справа сверху: сброс, «+» (добавить окно), «x» (убрать окно, кроме первого)
    frame.reset = CreateFrame("Button", nil, frame)
    frame.reset:SetSize(16, 16)
    frame.reset:SetPoint("TOPRIGHT", -6, -4)
    frame.reset.icon = frame.reset:CreateTexture(nil, "ARTWORK")
    frame.reset.icon:SetAllPoints()
    frame.reset.icon:SetTexture("Interface\\Buttons\\UI-RefreshButton")
    frame.reset.icon:SetVertexColor(0.75, 0.75, 0.8)
    frame.reset.hl = frame.reset:CreateTexture(nil, "HIGHLIGHT")
    frame.reset.hl:SetAllPoints()
    frame.reset.hl:SetColorTexture(1, 1, 1, 0.12)
    frame.reset:SetScript("OnClick", function() M.ResetData() end)
    frame.reset:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
        GameTooltip:SetText(L("Сбросить данные"))
        GameTooltip:Show()
    end)
    frame.reset:SetScript("OnLeave", function() GameTooltip:Hide() end)

    frame.add = IconButton(frame, "+", L("Добавить окно"), function() M.AddWindow() end)
    frame.add:SetPoint("RIGHT", frame.reset, "LEFT", -2, 0)
    frame.close = IconButton(frame, "x", L("Убрать это окно"), function() M.RemoveWindow(w.i) end)
    frame.close:SetPoint("RIGHT", frame.add, "LEFT", -2, 0)

    frame.total = S.Text(frame, 10, S.C.dim)
    frame.total:SetPoint("TOPRIGHT", -62, -6)
    frame.total:SetJustifyH("RIGHT")

    frame.line = frame:CreateTexture(nil, "ARTWORK")
    frame.line:SetColorTexture(1, 1, 1, 0.07)
    frame.line:SetPoint("TOPLEFT", 4, -HEADER_H)
    frame.line:SetPoint("TOPRIGHT", -4, -HEADER_H)
    frame.line:SetHeight(1)

    -- подписи колонок
    frame.colTotal = S.Text(frame, 9, S.C.dim)
    frame.colTotal:SetJustifyH("RIGHT")
    frame.colPer = S.Text(frame, 9, S.C.dim)
    frame.colPer:SetJustifyH("RIGHT")
    frame.colPct = S.Text(frame, 9, S.C.dim)
    frame.colPct:SetJustifyH("RIGHT")
    frame.colName = S.Text(frame, 9, S.C.dim)
    frame.colName:SetPoint("TOPLEFT", frame, "TOPLEFT", 28, -HEADER_H - 3)

    frame.empty = S.Text(frame, 11, S.C.dim)
    frame.empty:SetPoint("TOP", frame, "TOP", 0, -TOP - 8)

    if frame.SetResizable then frame:SetResizable(true) end
    if frame.SetResizeBounds then frame:SetResizeBounds(180, 60, 700, 900) end
    frame.grip = CreateFrame("Button", nil, frame)
    frame.grip:SetSize(14, 14)
    frame.grip:SetPoint("BOTTOMRIGHT", -1, 1)
    frame.grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    frame.grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    frame.grip:SetScript("OnMouseDown", function() frame.sizing = true frame:StartSizing("BOTTOMRIGHT") end)
    frame.grip:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
        frame.sizing = false
        local c = CfgOf(w.i)
        c.w = math.floor(frame:GetWidth() + 0.5)
        c.h = math.floor(frame:GetHeight() + 0.5)
        M.Layout(w)
        M.Refresh(w)
    end)
    return frame
end

local function Row(w, i)
    if w.rows[i] then return w.rows[i] end
    local r = CreateFrame("Button", nil, w.frame)
    r:RegisterForClicks("LeftButtonUp")
    r:RegisterForDrag("LeftButton")
    -- перетаскивание за строку двигает всё окно, клик открывает подробный разбор игрока
    r:SetScript("OnDragStart", function() if not CfgOf(w.i).locked then w.frame:StartMoving() end end)
    r:SetScript("OnDragStop", function() w.frame:StopMovingOrSizing() Save(w) end)
    r:SetScript("OnClick", function(self)
        if self.src and ns.Detail then
            local c = CfgOf(w.i)
            local mt = METRICS[c.metric] or METRICS[1]
            ns.Detail.Open(self.src, mt[2], c.session)
        end
    end)
    r:SetScript("OnEnter", function() GameTooltip:SetOwner(w.frame, "ANCHOR_NONE") GameTooltip:SetPoint("BOTTOMLEFT", w.frame, "TOPLEFT", 0, 2) GameTooltip:SetText(L("Клик: подробный разбор игрока")) GameTooltip:Show() end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    r.track = r:CreateTexture(nil, "BACKGROUND")
    r.track:SetAllPoints()
    r.track:SetColorTexture(1, 1, 1, 0.045)
    r.bar = CreateFrame("StatusBar", nil, r)
    r.bar:SetStatusBarTexture(WHITE)
    r.bar:SetAllPoints()
    r.bar:SetFrameLevel(r:GetFrameLevel() + 1)
    -- светлая полоска на конце заливки: делает шкалу объёмной
    r.spark = r.bar:CreateTexture(nil, "OVERLAY")
    r.spark:SetColorTexture(1, 1, 1, 0.38)
    r.spark:SetWidth(2)
    local fill = r.bar:GetStatusBarTexture()
    if fill then
        r.spark:SetPoint("TOPRIGHT", fill, "TOPRIGHT")
        r.spark:SetPoint("BOTTOMRIGHT", fill, "BOTTOMRIGHT")
    end
    r.stripe = r.bar:CreateTexture(nil, "OVERLAY")
    r.stripe:SetWidth(3)
    r.stripe:SetPoint("TOPLEFT")
    r.stripe:SetPoint("BOTTOMLEFT")
    r.icon = r.bar:CreateTexture(nil, "OVERLAY")
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.rank = S.Text(r.bar, 10, S.C.dim, "", "OVERLAY")
    r.name = S.Text(r.bar, 11, S.C.text, "OUTLINE", "OVERLAY")
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r.total = S.Text(r.bar, 11, S.C.text, "OUTLINE", "OVERLAY")
    r.total:SetJustifyH("RIGHT")
    r.per = S.Text(r.bar, 11, S.C.dim, "OUTLINE", "OVERLAY")
    r.per:SetJustifyH("RIGHT")
    r.pct = S.Text(r.bar, 11, S.C.dim, "OUTLINE", "OVERLAY")
    r.pct:SetJustifyH("RIGHT")
    w.rows[i] = r
    return r
end

local function FontPath()
    return STANDARD_TEXT_FONT
end

-- Колонки слева направо: имя, ГЛАВНАЯ (крупно, посередине), второстепенная, проценты.
-- Главная колонка по умолчанию «в сек»; у показателей без «в сек» главная — «всего».
local COL_MAIN, COL_SEC = 66, 54
local function ApplyColumns(w, showPer, showPct, mainKey, unitPer)
    local frame, rows = w.frame, w.rows
    local main = (showPer and mainKey == "per") and "per" or "total"
    local key = (showPer and "1" or "0") .. (showPct and "1" or "0") .. main .. (unitPer and "u" or "")
    if w.layoutKey == key then return end
    w.layoutKey = key
    local c = CfgOf(w.i)
    local fs = c.font
    local font = FontPath()
    for i = 1, MAX_ROWS do
        local r = rows[i]
        if r then
            local mainFS = (main == "per") and r.per or r.total
            local secFS = (main == "per") and r.total or r.per
            local off = -6
            local function Place(f, wd, on)
                f:ClearAllPoints()
                f:SetShown(on)
                if on then
                    f:SetPoint("RIGHT", r, "RIGHT", off, 0)
                    f:SetWidth(wd)
                    off = off - wd - 4
                end
            end
            Place(r.pct, COL_PCT, showPct)
            Place(secFS, COL_SEC, showPer)
            Place(mainFS, COL_MAIN, true)
            pcall(mainFS.SetFont, mainFS, font, fs + 1, "OUTLINE")
            mainFS:SetTextColor(1, 1, 1)
            pcall(secFS.SetFont, secFS, font, math.max(fs - 1, 9), "OUTLINE")
            secFS:SetTextColor(0.66, 0.66, 0.72)
            pcall(r.pct.SetFont, r.pct, font, math.max(fs - 1, 9), "OUTLINE")
            r.pct:SetTextColor(0.66, 0.66, 0.72)
            r.name:ClearAllPoints()
            r.name:SetPoint("LEFT", r.rank, "RIGHT", 2, 0)
            r.name:SetPoint("RIGHT", r, "RIGHT", off - 2, 0)
        end
    end
    local off = -8
    local function Label(f, wd, on, text, strong)
        f:ClearAllPoints()
        f:SetShown(on)
        if on then
            f:SetPoint("TOPRIGHT", frame, "TOPRIGHT", off, -HEADER_H - 3)
            f:SetWidth(wd)
            f:SetText(text)
            if strong then f:SetTextColor(unpack(S.Accent())) else f:SetTextColor(unpack(S.C.dim)) end
            off = off - wd - 4
        end
    end
    local labPer, labTotal = L("в сек"), L("всего")
    Label(frame.colPct, COL_PCT, showPct, "%", false)
    if main == "per" then
        Label(frame.colTotal, COL_SEC, showPer, labTotal, false)
        Label(frame.colPer, COL_MAIN, true, labPer, true)
    else
        Label(frame.colPer, COL_SEC, showPer, labPer, false)
        Label(frame.colTotal, COL_MAIN, true, unitPer and labPer or labTotal, true)
    end
    frame.colName:SetText(L("игрок"))
end

local function WinOf(w)
    if type(w) == "table" then return w end
    return wins[w or M.sel or 1]
end

function M.Layout(w)
    w = WinOf(w)
    if not w or not w.frame then return end
    local frame = w.frame
    local c = CfgOf(w.i)
    local h, fs = c.rowH, c.font
    frame:SetWidth(c.w)
    frame.bg:SetAlpha(c.alpha)
    if frame.SetBorderColor then frame:SetBorderColor(0.25, 0.25, 0.28, c.alpha) end
    frame:EnableMouse(not c.locked)
    frame.grip:SetShown(not c.locked)
    frame.close:SetShown(w.i > 1)
    frame.add:SetShown(M.Count() < MAXWIN)
    w.layoutKey = nil
    for i = 1, MAX_ROWS do
        local r = Row(w, i)
        r:ClearAllPoints()
        r:SetPoint("TOPLEFT", frame, "TOPLEFT", 4, -TOP - 2 - (i - 1) * (h + GAP))
        r:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -4, -TOP - 2 - (i - 1) * (h + GAP))
        r:SetHeight(h)
        r.icon:SetSize(h - 4, h - 4)
        r.icon:ClearAllPoints()
        r.icon:SetPoint("LEFT", r, "LEFT", 6, 0)
        r.rank:ClearAllPoints()
        r.rank:SetPoint("LEFT", r.icon, "RIGHT", 4, 0)
        r.rank:SetWidth(14)
        r.rank:SetJustifyH("LEFT")
        r.name:ClearAllPoints()
        r.name:SetPoint("LEFT", r.rank, "RIGHT", 2, 0)
        pcall(r.name.SetFont, r.name, FontPath(), fs, "OUTLINE")
        pcall(r.rank.SetFont, r.rank, FontPath(), math.max(fs - 1, 9), "")
    end
    frame:ClearAllPoints()
    if c.point then
        frame:SetPoint(c.point[1], UIParent, c.point[2], c.point[3], c.point[4])
    else
        frame:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -20, 200)
    end
end

----------------------------------------------------------------------
-- Данные
----------------------------------------------------------------------
local function ClassColor(cls)
    local c = cls and RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]
    if c then return c.r, c.g, c.b end
    return 0.6, 0.6, 0.65
end

local function DarkColor(r, g, b, f) return r * f, g * f, b * f end

local function FillRow(r, idx, src, maxAmt, total, showPer, showPct)
    r.src = src
    local cr, cg, cb = ClassColor(src.classFilename)
    local mine = src.isLocalPlayer
    local br, bg, bb = DarkColor(cr, cg, cb, 0.75)
    local ba = mine and 0.85 or 0.6
    r.bar:SetStatusBarColor(br, bg, bb, ba)
    -- вертикальный градиент: сверху светлее, снизу темнее
    local fill = r.bar:GetStatusBarTexture()
    if fill and fill.SetGradient and CreateColor then
        pcall(fill.SetGradient, fill, "VERTICAL",
            CreateColor(br * 0.72, bg * 0.72, bb * 0.72, ba),
            CreateColor(math.min(br * 1.3, 1), math.min(bg * 1.3, 1), math.min(bb * 1.3, 1), ba))
    end
    r.stripe:SetColorTexture(cr, cg, cb, 1)
    pcall(function()
        local mx, val = 1, 0
        if type(maxAmt) == "number" then mx = maxAmt end
        if type(src.totalAmount) == "number" then val = src.totalAmount end
        r.bar:SetMinMaxValues(0, mx)
        r.bar:SetValue(val)
    end)
    local icon = src.specIconID
    if Plain(icon) and icon > 0 then
        r.icon:SetTexture(icon)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    elseif src.classFilename and CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[src.classFilename] then
        r.icon:SetTexture("Interface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES")
        r.icon:SetTexCoord(unpack(CLASS_ICON_TCOORDS[src.classFilename]))
    else
        r.icon:SetTexture(134400)
    end
    r.rank:SetText(tostring(idx) .. ".")
    if type(src.name) == "string" then pcall(r.name.SetText, r.name, src.name) else r.name:SetText("") end
    if mine then r.name:SetTextColor(1, 0.88, 0.35) else r.name:SetTextColor(1, 1, 1) end

    local ok = pcall(function() r.total:SetFormattedText("%s", Abbr(src.totalAmount)) end)
    if not ok then r.total:SetText("") end
    if showPer and type(src.amountPerSecond) == "number" then
        local ok2 = pcall(function() r.per:SetFormattedText("%s", Abbr(src.amountPerSecond)) end)
        if not ok2 then r.per:SetText("") end
    else
        r.per:SetText("")
    end
    if showPct and Plain(src.totalAmount) and Plain(total) and total > 0 then
        r.pct:SetText(("%d%%"):format(math.floor(src.totalAmount / total * 100 + 0.5)))
    else
        r.pct:SetText("")
    end
    r:Show()
end

local function DurationText(sessionEnum)
    if not (C_DamageMeter and C_DamageMeter.GetSessionDurationSeconds) then return "" end
    local ok, d = pcall(C_DamageMeter.GetSessionDurationSeconds, sessionEnum)
    if ok and Plain(d) and d > 0 then
        return ("%d:%02d"):format(math.floor(d / 60), math.floor(d % 60))
    end
    return ""
end

local function RefreshOne(w)
    local frame, rows = w.frame, w.rows
    if not frame or not frame:IsShown() then return end
    local c = CfgOf(w.i)
    local metric = METRICS[c.metric] or METRICS[1]
    local sess = SESSIONS[c.session] or SESSIONS.current
    frame.metricBtn:SetLabel(L(metric[1]))
    local dur = DurationText(Enumeration("DamageMeterSessionType", sess[2], sess[3]))
    frame.sessionBtn:SetLabel(L(sess[1]) .. (dur ~= "" and ("  " .. dur) or ""))

    for i = 1, MAX_ROWS do if rows[i] then rows[i]:Hide() end end
    local showPer = metric[4] and c.showPer
    local showPct = c.showPct
    ApplyColumns(w, showPer, showPct, c.main, metric[5])

    local session
    if M.Available() then
        local ok, res = pcall(C_DamageMeter.GetCombatSessionFromType,
            Enumeration("DamageMeterSessionType", sess[2], sess[3]),
            Enumeration("DamageMeterType", metric[2], metric[3]))
        if ok then session = res end
    end
    local sources = session and session.combatSources
    local n = (type(sources) == "table") and #sources or 0

    frame.total:SetText("")
    if session and type(session.totalAmount) == "number" then
        pcall(function() frame.total:SetFormattedText("%s %s", L("Всего"), Abbr(session.totalAmount)) end)
    end

    -- сколько строк помещается: по высоте окна, если её задали мышью, иначе по настройке
    local capacity = c.rows
    if c.h then capacity = math.floor((c.h - TOP - 6) / (c.rowH + GAP)) end
    capacity = math.max(1, math.min(capacity, MAX_ROWS))
    local shown = math.min(n, capacity)
    if shown == 0 then
        frame.empty:SetText(L("Пока нет данных"))
        frame.empty:Show()
        if not frame.sizing then frame:SetHeight(c.h or (TOP + 34)) end
        return
    end
    frame.empty:Hide()

    local localIdx
    for i = 1, n do if sources[i].isLocalPlayer then localIdx = i break end end

    local total = session.totalAmount
    if not Plain(total) then total = nil end
    for i = 1, shown do
        local idx, src = i, sources[i]
        -- ты всегда виден: если не попал в список, последняя строка показывает тебя
        if i == shown and localIdx and localIdx > shown then idx, src = localIdx, sources[localIdx] end
        FillRow(Row(w, i), idx, src, session.maxAmount, total, showPer, showPct)
    end
    if not frame.sizing then frame:SetHeight(c.h or (TOP + 6 + shown * (c.rowH + GAP))) end
end

-- без аргумента обновляет все окна, с номером или окном только его
function M.Refresh(w)
    if not ns.db then return end
    if w ~= nil then
        w = WinOf(w)
        if w then RefreshOne(w) end
        return
    end
    for i = 1, M.Count() do
        local x = wins[i]
        if x and x.frame then RefreshOne(x) end
    end
end

----------------------------------------------------------------------
-- Выпадающий список показателей и периода (свой, без стандартных меню Blizzard)
----------------------------------------------------------------------
local menu, catcher
local MENU_ROW = 20

local function HideMenu()
    if menu then menu:Hide() end
    if catcher then catcher:Hide() end
end

local function MenuItem(i)
    menu.items = menu.items or {}
    local b = menu.items[i]
    if b then return b end
    b = CreateFrame("Button", nil, menu)
    b:SetHeight(MENU_ROW)
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    b.hl:SetColorTexture(1, 1, 1, 0.09)
    b.mark = b:CreateTexture(nil, "OVERLAY")
    b.mark:SetSize(3, MENU_ROW - 6)
    b.mark:SetPoint("LEFT", 2, 0)
    b.fs = S.Text(b, 12, S.C.text)
    b.fs:SetPoint("LEFT", 10, 0)
    menu.items[i] = b
    return b
end

local function BuildMenu()
    if menu then return end
    catcher = CreateFrame("Button", nil, UIParent)
    catcher:SetAllPoints(UIParent)
    catcher:SetFrameStrata("DIALOG")
    catcher:SetScript("OnClick", HideMenu)
    catcher:Hide()
    menu = S.Panel(UIParent, S.C.panel, "GelbergGuideMeterMenu")
    menu:SetFrameStrata("DIALOG")
    menu:SetFrameLevel(catcher:GetFrameLevel() + 5)
    menu:SetClampedToScreen(true)
    menu:Hide()
    menu.title = S.Text(menu, 10, S.C.dim)
    menu.title2 = S.Text(menu, 10, S.C.dim)
end

function M.ToggleMenu(w)
    w = WinOf(w)
    if not w or not w.frame then return end
    BuildMenu()
    if menu:IsShown() then HideMenu() return end
    local c = CfgOf(w.i)
    local y = -6
    local n = 0
    menu.title:ClearAllPoints()
    menu.title:SetPoint("TOPLEFT", 10, y)
    menu.title:SetText(L("Показатель"))
    y = y - 16
    local function Add(text, selected, onClick)
        n = n + 1
        local b = MenuItem(n)
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", menu, "TOPLEFT", 4, y)
        b:SetPoint("TOPRIGHT", menu, "TOPRIGHT", -4, y)
        b.fs:SetText(text)
        if selected then
            b.mark:SetColorTexture(unpack(S.Accent()))
            b.mark:Show()
            b.fs:SetTextColor(1, 1, 1)
        else
            b.mark:Hide()
            b.fs:SetTextColor(0.8, 0.8, 0.84)
        end
        b:SetScript("OnClick", function() onClick() HideMenu() end)
        b:Show()
        y = y - MENU_ROW
    end
    for _, idx in ipairs(MENU_ORDER) do
        Add(L(METRICS[idx][1]), c.metric == idx, function() c.metric = idx w.layoutKey = nil M.Refresh(w) end)
    end
    y = y - 4
    menu.title2:ClearAllPoints()
    menu.title2:SetPoint("TOPLEFT", 10, y)
    menu.title2:SetText(L("Период"))
    y = y - 16
    for _, key in ipairs({ "current", "overall" }) do
        Add(L(SESSIONS[key][1]), c.session == key, function() c.session = key M.Refresh(w) end)
    end
    y = y - 4
    Add(L("Сбросить данные"), false, function() M.ResetData() end)
    if M.Count() < MAXWIN then Add(L("Добавить окно"), false, function() M.AddWindow() end) end
    if w.i > 1 then Add(L("Убрать это окно"), false, function() M.RemoveWindow(w.i) end) end
    for i = n + 1, #menu.items do menu.items[i]:Hide() end
    menu:SetSize(190, -y + 6)
    menu:ClearAllPoints()
    menu:SetPoint("TOPLEFT", w.frame.metricBtn, "BOTTOMLEFT", 0, -2)
    catcher:Show()
    menu:Show()
end

----------------------------------------------------------------------
-- Управление
----------------------------------------------------------------------
function M.On() return CfgOf(1).on and true or false end

function M.Apply()
    local c1 = CfgOf(1)
    local count = M.Count()
    if c1.on and M.Available() then
        for i = 1, count do
            local w = wins[i]
            if not w then w = { i = i, rows = {} } wins[i] = w end
            if not w.frame then Build(w) end
            M.Layout(w)
            w.frame:Show()
        end
        for i = count + 1, #wins do
            if wins[i] and wins[i].frame then wins[i].frame:Hide() end
        end
        if not ticker then ticker = C_Timer.NewTicker(0.5, Guard("Refresh", function() M.Refresh() end)) end
        M.Refresh()
    else
        for i = 1, #wins do if wins[i] and wins[i].frame then wins[i].frame:Hide() end end
        HideMenu()
        if ticker then ticker:Cancel() ticker = nil end
    end
end

function M.SetEnabled(v)
    if v and not M.Available() then
        ns.Print(L("встроенный счётчик Blizzard недоступен в этой версии игры"))
        return
    end
    CfgOf(1).on = v and true or false
    M.Apply()
end

-- Новое окно получает настройки первого, но другой показатель и своё место
function M.AddWindow()
    local base = CfgOf(1)
    base.extra = base.extra or {}
    if #base.extra >= MAXWIN - 1 then
        ns.Print(L("Больше окон добавить нельзя"))
        return
    end
    local used = { [base.metric] = true }
    for _, e in ipairs(base.extra) do used[e.metric] = true end
    local metric = 3
    for _, idx in ipairs({ 3, 4, 7, 2, 1, 5, 6, 8, 9 }) do
        if not used[idx] then metric = idx break end
    end
    local n = {}
    for _, k in ipairs({ "session", "rows", "rowH", "font", "alpha", "w", "showPer", "main", "showPct", "locked" }) do n[k] = base[k] end
    n.metric = metric
    local prev = (#base.extra == 0) and base or base.extra[#base.extra]
    local p = prev.point or { "BOTTOMRIGHT", "BOTTOMRIGHT", -20, 200 }
    local h = (wins[#base.extra + 1] and wins[#base.extra + 1].frame and wins[#base.extra + 1].frame:GetHeight()) or 200
    local sign = tostring(p[1]):find("TOP") and -1 or 1
    n.point = { p[1], p[2], p[3], p[4] + sign * (h + 8) }
    base.extra[#base.extra + 1] = n
    M.sel = #base.extra + 1
    M.Apply()
end

function M.RemoveWindow(i)
    i = i or M.sel
    if not i or i <= 1 then return end
    local base = CfgOf(1)
    if not (base.extra and base.extra[i - 1]) then return end
    table.remove(base.extra, i - 1)
    if M.sel >= i then M.sel = math.max(1, M.sel - 1) end
    HideMenu()
    M.Apply()
end

function M.Select(i)
    i = tonumber(i) or 1
    M.sel = math.max(1, math.min(i, M.Count()))
end

local function Next(list, cur)
    for i, v in ipairs(list) do if v == cur then return list[i % #list + 1] end end
    return list[1]
end

-- Все настройки ниже относятся к выбранному в панели окну (M.sel)
function M.CycleMetric() local c = M.Cfg() c.metric = c.metric % #METRICS + 1 M.Refresh() end
function M.ToggleSession() local c = M.Cfg() c.session = c.session == "current" and "overall" or "current" M.Refresh() end
function M.CycleRows() local c = M.Cfg() c.rows = Next(ROWS, c.rows) c.h = nil M.Apply() end
function M.AutoHeight() M.Cfg().h = nil M.Apply() end
function M.CycleRowH() local c = M.Cfg() c.rowH = Next(ROW_H, c.rowH) M.Apply() end
function M.CycleFont() local c = M.Cfg() c.font = Next(FONTS, c.font) M.Apply() end
function M.CycleAlpha() local c = M.Cfg() c.alpha = Next(ALPHAS, c.alpha) M.Apply() end
local function Relayout() local w = wins[M.sel] if w then w.layoutKey = nil end M.Refresh() end
function M.ToggleMain() local c = M.Cfg() c.main = (c.main == "per") and "total" or "per" Relayout() end
function M.SetShowPer(v) M.Cfg().showPer = v and true or false Relayout() end
function M.SetShowPct(v) M.Cfg().showPct = v and true or false Relayout() end
-- автосброс: 0 — выкл, 1 — при входе в подземелье или рейд, 2 — при каждом входе в новую зону (общий для всех окон)
local AUTO_NAMES = { [0] = "выкл", [1] = "вход в подземелье или рейд", [2] = "любая новая зона" }
function M.AutoName() return L(AUTO_NAMES[CfgOf(1).autoReset or 0]) end
function M.CycleAuto() local c = CfgOf(1) c.autoReset = ((c.autoReset or 0) + 1) % 3 end

local lastZone
local function CheckAutoReset(isReload)
    local c = CfgOf(1)
    local mode = c.autoReset or 0
    local name, instType, _, _, _, _, _, instID = GetInstanceInfo()
    local zone = tostring(instID or 0) .. ":" .. tostring(name)
    local changed = lastZone ~= nil and zone ~= lastZone
    lastZone = zone
    if mode == 0 or isReload or not changed then return end
    if InCombatLockdown and InCombatLockdown() then return end
    if mode == 1 and not (instType == "party" or instType == "raid" or instType == "scenario") then return end
    M.ResetData()
end

function M.SetLocked(v) M.Cfg().locked = v and true or false M.Apply() end
function M.SetWidth(wd) local c = M.Cfg() c.w = math.max(180, math.min(700, tonumber(wd) or 280)) M.Apply() end
function M.ResetPos() M.Cfg().point = nil M.Apply() end
function M.ResetData()
    if C_DamageMeter and C_DamageMeter.ResetAllCombatSessions then
        local ok = pcall(C_DamageMeter.ResetAllCombatSessions)
        if not ok then ns.Print(L("не удалось сбросить данные счётчика")) end
    end
    M.Refresh()
end
function M.MetricName() return L((METRICS[M.Cfg().metric] or METRICS[1])[1]) end
function M.SessionName() return L((SESSIONS[M.Cfg().session] or SESSIONS.current)[1]) end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("DAMAGE_METER_CURRENT_SESSION_UPDATED")
ev:RegisterEvent("DAMAGE_METER_COMBAT_SESSION_UPDATED")
ev:RegisterEvent("DAMAGE_METER_RESET")
local last = 0
ev:SetScript("OnEvent", Guard("Event", function(_, event, isInitial, isReload)
    if event == "PLAYER_ENTERING_WORLD" then
        C_Timer.After(1.5, Guard("Apply", M.Apply))
        C_Timer.After(2, Guard("Auto", function() CheckAutoReset(isInitial or isReload) end))
        return
    end
    local now = GetTime and GetTime() or 0
    if now - last > 0.2 then last = now M.Refresh() end
end))
