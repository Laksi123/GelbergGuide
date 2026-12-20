-- GelbergGuide: подробный разбор игрока из счётчика (как Recount или Details).
-- Клик по строке игрока в окне счётчика открывает большое окно:
-- слева бойцы, справа график нажатий кнопок по времени и список заклинаний с суммой, «в сек», % и числом нажатий.
-- Суммы по заклинаниям даёт встроенный счётчик Blizzard (C_DamageMeter). В бою эти числа закрыты,
-- поэтому окно во время боя показывает последний снимок, а после боя обновляется само.
-- Нажатия кнопок аддон считает сам по своим заклинаниям (UNIT_SPELLCAST_SUCCEEDED, игрок).
local ADDON_NAME, ns = ...
local L = ns.L
local S = ns.Skin

local D = {}
ns.Detail = D

local METRICS = {
    { "Урон", "DamageDone", 0, true },
    { "Исцеление", "HealingDone", 2, true },
    { "Принятый урон", "DamageTaken", 7, false },
    { "Поглощение", "Absorbs", 4, false },
    { "Прерывания", "Interrupts", 5, false },
    { "Рассеивания", "Dispels", 6, false },
}
local W, H = 800, 540
local LEFT_W = 176
local ROW_H, ROWS = 20, 14
local PLAYER_ROWS = 18
local BUCKET = 2            -- секунд в одном столбике графика
local MAX_BUCKETS = 300
local KEEP_FIGHTS = 15
local WHITE = "Interface\\Buttons\\WHITE8X8"
-- цвета долей: один и тот же цвет у куска полосы долей и у строки заклинания
local PAL = {
    { 0.35, 0.65, 1.00 }, { 1.00, 0.60, 0.25 }, { 0.45, 0.85, 0.45 }, { 0.80, 0.50, 0.95 },
    { 1.00, 0.85, 0.30 }, { 0.30, 0.85, 0.85 }, { 1.00, 0.45, 0.55 }, { 0.65, 0.75, 0.40 },
}
local OTHER_C = { 0.5, 0.5, 0.55 }

local function Plain(v)
    return type(v) == "number" and not (issecretvalue and issecretvalue(v))
end
local function PlainStr(v)
    return type(v) == "string" and not (issecretvalue and issecretvalue(v))
end
local function SameGUID(a, b) return ns.Safe.Same(a, b) end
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
local function Clock(sec)
    sec = math.max(0, math.floor(sec or 0))
    return ("%d:%02d"):format(math.floor(sec / 60), sec % 60)
end
local function InCombat()
    return InCombatLockdown and InCombatLockdown() or false
end

----------------------------------------------------------------------
-- Свой учёт нажатий кнопок
----------------------------------------------------------------------
local fights = {}                 -- последние бои: { name, t0, dur, casts = {}, buckets = {}, n }
local overall = { casts = {}, n = 0 }
local cur                         -- бой, который идёт сейчас
local fightNo = 0

local function NewFight()
    fightNo = fightNo + 1
    local zone = GetZoneText and GetZoneText() or ""
    return { name = (zone ~= "" and zone or L("Бой")) .. " #" .. fightNo, t0 = GetTime(), casts = {}, buckets = {}, n = 0 }
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_REGEN_DISABLED")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("ENCOUNTER_START")
ev:RegisterEvent("ENCOUNTER_END")
ev:RegisterEvent("DAMAGE_METER_RESET")
ev:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
ev:SetScript("OnEvent", function(_, event, a1, a2, a3)
    local ok, err = pcall(function()
        if event == "PLAYER_REGEN_DISABLED" then
            if not cur then cur = NewFight() end
        elseif event == "PLAYER_REGEN_ENABLED" then
            if cur then
                cur.dur = GetTime() - cur.t0
                table.insert(fights, cur)
                while #fights > KEEP_FIGHTS do table.remove(fights, 1) end
                cur = nil
                if D.frame and D.frame:IsShown() then D.Refresh() end
            end
        elseif event == "ENCOUNTER_START" then
            if not cur then cur = NewFight() end
            if PlainStr(a2) then cur.name = a2 end
        elseif event == "ENCOUNTER_END" then
            if cur and PlainStr(a2) then cur.name = a2 end
        elseif event == "DAMAGE_METER_RESET" then
            wipe(fights)
            overall = { casts = {}, n = 0 }
            fightNo = 0
            if D.frame and D.frame:IsShown() then D.Refresh() end
        elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
            local spellID = a3
            if not Plain(spellID) then return end
            overall.casts[spellID] = (overall.casts[spellID] or 0) + 1
            overall.n = overall.n + 1
            if cur then
                cur.casts[spellID] = (cur.casts[spellID] or 0) + 1
                cur.n = cur.n + 1
                local b = math.floor((GetTime() - cur.t0) / BUCKET) + 1
                if b <= MAX_BUCKETS then cur.buckets[b] = (cur.buckets[b] or 0) + 1 end
            end
        end
    end)
    if not ok and not D.errShown then D.errShown = true ns.Print("|cffff6060[Detail]|r " .. tostring(err)) end
end)

----------------------------------------------------------------------
-- Данные счётчика
----------------------------------------------------------------------
local function TypeEnum(m)
    return Enumeration("DamageMeterType", m[2], m[3])
end

-- period: "current", "overall" или номер боя из списка C_DamageMeter
local function SessionData(period, metric)
    if not (C_DamageMeter and C_DamageMeter.GetCombatSessionFromType) then return end
    local ok, res
    if type(period) == "number" then
        if not C_DamageMeter.GetCombatSessionFromID then return end
        ok, res = pcall(C_DamageMeter.GetCombatSessionFromID, period, TypeEnum(metric))
    else
        local st = (period == "overall") and Enumeration("DamageMeterSessionType", "Overall", 0)
            or Enumeration("DamageMeterSessionType", "Current", 1)
        ok, res = pcall(C_DamageMeter.GetCombatSessionFromType, st, TypeEnum(metric))
    end
    if ok then return res end
end

local function SourceData(period, metric, guid)
    if not guid then return end
    local ok, res
    if type(period) == "number" then
        if not C_DamageMeter.GetCombatSessionSourceFromID then return end
        ok, res = pcall(C_DamageMeter.GetCombatSessionSourceFromID, period, TypeEnum(metric), guid)
    else
        if not C_DamageMeter.GetCombatSessionSourceFromType then return end
        local st = (period == "overall") and Enumeration("DamageMeterSessionType", "Overall", 0)
            or Enumeration("DamageMeterSessionType", "Current", 1)
        ok, res = pcall(C_DamageMeter.GetCombatSessionSourceFromType, st, TypeEnum(metric), guid)
    end
    if ok then return res end
end

local function AvailableSessions()
    local out = {}
    if C_DamageMeter and C_DamageMeter.GetAvailableCombatSessions then
        local ok, list = pcall(C_DamageMeter.GetAvailableCombatSessions)
        if ok and type(list) == "table" then
            for _, s in ipairs(list) do out[#out + 1] = s end
        end
    end
    return out
end

-- запись наших нажатий, подходящая под период
local function FightFor(period)
    if period == "current" then return cur or fights[#fights] end
    if type(period) == "number" then
        local dur
        for _, s in ipairs(AvailableSessions()) do
            if s.sessionID == period and Plain(s.durationSeconds) then dur = s.durationSeconds end
        end
        if not dur then return end
        local best, bestDiff
        for _, f in ipairs(fights) do
            if f.dur then
                local d = math.abs(f.dur - dur)
                if d <= 3 and (not bestDiff or d < bestDiff) then best, bestDiff = f, d end
            end
        end
        return best
    end
end

----------------------------------------------------------------------
-- Окно
----------------------------------------------------------------------
local frame
local state = { metric = 1, period = "current", guid = nil, name = nil, class = nil }
local snapshot = {}          -- последние данные, показанные вне боя

local function ClassRGB(cls)
    local c = cls and RAID_CLASS_COLORS and RAID_CLASS_COLORS[cls]
    if c then return c.r, c.g, c.b end
    return 0.6, 0.6, 0.65
end

local function SpellInfo(spellID)
    if not Plain(spellID) then return "?", 134400 end
    local name, icon
    if C_Spell and C_Spell.GetSpellInfo then
        local ok, info = pcall(C_Spell.GetSpellInfo, spellID)
        if ok and info then name, icon = info.name, info.iconID end
    end
    return name or ("#" .. spellID), icon or 134400
end

local popup, popupCatcher
local function HidePopup()
    if popup then popup:Hide() end
    if popupCatcher then popupCatcher:Hide() end
end

local function ShowPopup(anchor, items)
    if not popup then
        popupCatcher = CreateFrame("Button", nil, UIParent)
        popupCatcher:SetAllPoints(UIParent)
        popupCatcher:SetFrameStrata("FULLSCREEN_DIALOG")
        popupCatcher:SetScript("OnClick", HidePopup)
        popupCatcher:Hide()
        popup = S.Panel(UIParent, S.C.panel, "GelbergGuideDetailPopup")
        popup:SetFrameStrata("FULLSCREEN_DIALOG")
        popup:SetFrameLevel(popupCatcher:GetFrameLevel() + 5)
        popup:SetClampedToScreen(true)
        popup.items = {}
    end
    if popup:IsShown() then HidePopup() return end
    local y = -4
    for i, it in ipairs(items) do
        local b = popup.items[i]
        if not b then
            b = CreateFrame("Button", nil, popup)
            b:SetHeight(20)
            b.hl = b:CreateTexture(nil, "HIGHLIGHT")
            b.hl:SetAllPoints()
            b.hl:SetColorTexture(1, 1, 1, 0.09)
            b.fs = S.Text(b, 11, S.C.text)
            b.fs:SetPoint("LEFT", 8, 0)
            popup.items[i] = b
        end
        b:ClearAllPoints()
        b:SetPoint("TOPLEFT", popup, "TOPLEFT", 3, y)
        b:SetPoint("TOPRIGHT", popup, "TOPRIGHT", -3, y)
        b.fs:SetText(it.text)
        if it.on then b.fs:SetTextColor(unpack(S.Accent())) else b.fs:SetTextColor(0.85, 0.85, 0.9) end
        b:SetScript("OnClick", function() HidePopup() it.fn() end)
        b:Show()
        y = y - 20
    end
    for i = #items + 1, #popup.items do popup.items[i]:Hide() end
    popup:SetSize(230, -y + 4)
    popup:ClearAllPoints()
    popup:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
    popupCatcher:Show()
    popup:Show()
end

local function Build()
    frame = S.Panel(UIParent, S.C.bg, "GelbergGuideDetail")
    D.frame = frame
    frame:SetSize(W, H)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local p, _, rp, x, y = self:GetPoint()
        ns.db.detailPos = { p, rp, x, y }
    end)
    frame:SetPoint("CENTER")
    frame:Hide()
    table.insert(UISpecialFrames, "GelbergGuideDetail")

    frame.title = S.Text(frame, 14, S.Accent())
    frame.title:SetPoint("TOPLEFT", 12, -10)
    frame.close = S.Close(frame)
    frame.close:SetPoint("TOPRIGHT", -6, -6)

    frame.periodBtn = S.Button(frame, "", 250, 22, 11)
    frame.periodBtn:SetPoint("TOPRIGHT", -34, -8)
    frame.periodBtn:SetScript("OnClick", function(self)
        local items = {
            { text = L("Текущий бой"), on = state.period == "current", fn = function() state.period = "current" D.Refresh(true) end },
            { text = L("Весь забег"), on = state.period == "overall", fn = function() state.period = "overall" D.Refresh(true) end },
        }
        local list = AvailableSessions()
        for i = #list, math.max(1, #list - 12), -1 do
            local s = list[i]
            local dur = Plain(s.durationSeconds) and ("  " .. Clock(s.durationSeconds)) or ""
            items[#items + 1] = { text = tostring(s.name or ("#" .. s.sessionID)) .. dur, on = state.period == s.sessionID,
                fn = function() state.period = s.sessionID D.Refresh(true) end }
        end
        ShowPopup(self, items)
    end)

    -- вкладки показателей
    frame.tabs = {}
    local x = 12
    for i, m in ipairs(METRICS) do
        local b = S.Button(frame, L(m[1]), 112, 22, 11)
        b:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -38)
        b:SetScript("OnClick", function() state.metric = i D.Refresh(true) end)
        frame.tabs[i] = b
        x = x + 116
    end

    -- левая колонка: бойцы
    frame.players = {}
    frame.playersTitle = S.Text(frame, 10, S.C.dim)
    frame.playersTitle:SetPoint("TOPLEFT", 12, -70)
    for i = 1, PLAYER_ROWS do
        local r = CreateFrame("Button", nil, frame)
        r:SetHeight(20)
        r:SetPoint("TOPLEFT", frame, "TOPLEFT", 10, -84 - (i - 1) * 22)
        r:SetWidth(LEFT_W)
        r.bar = CreateFrame("StatusBar", nil, r)
        r.bar:SetAllPoints()
        r.bar:SetStatusBarTexture(WHITE)
        r.sel = r:CreateTexture(nil, "BORDER")
        r.sel:SetAllPoints()
        r.sel:SetColorTexture(1, 1, 1, 0.12)
        r.sel:Hide()
        r.hl = r:CreateTexture(nil, "HIGHLIGHT")
        r.hl:SetAllPoints()
        r.hl:SetColorTexture(1, 1, 1, 0.07)
        r.fs = S.Text(r.bar, 11, S.C.text, "OUTLINE")
        r.fs:SetPoint("LEFT", 6, 0)
        r.fs:SetWidth(LEFT_W - 60)
        r.fs:SetJustifyH("LEFT")
        r.fs:SetWordWrap(false)
        r.val = S.Text(r.bar, 10, S.C.text, "OUTLINE")
        r.val:SetPoint("RIGHT", -4, 0)
        r.val:SetJustifyH("RIGHT")
        r:SetScript("OnClick", function(self)
            if self.src then
                state.guid, state.name, state.class = self.src.sourceGUID, self.src.name, self.src.classFilename
                D.Refresh(true)
            end
        end)
        frame.players[i] = r
    end

    -- график нажатий
    local gx = LEFT_W + 26
    frame.graphTitle = S.Text(frame, 10, S.C.dim)
    frame.graphTitle:SetPoint("TOPLEFT", gx, -70)
    frame.graph = CreateFrame("Frame", nil, frame)
    frame.graph:SetPoint("TOPLEFT", frame, "TOPLEFT", gx, -86)
    frame.graph:SetSize(W - gx - 14, 84)
    frame.graph.bg = frame.graph:CreateTexture(nil, "BACKGROUND")
    frame.graph.bg:SetAllPoints()
    frame.graph.bg:SetColorTexture(1, 1, 1, 0.04)
    frame.graph.bars = {}
    frame.graph.note = S.Text(frame.graph, 11, S.C.dim)
    frame.graph.note:SetPoint("CENTER")
    frame.graph.t0 = S.Text(frame.graph, 9, S.C.dim)
    frame.graph.t0:SetPoint("TOPLEFT", frame.graph, "BOTTOMLEFT", 0, -2)
    frame.graph.t1 = S.Text(frame.graph, 9, S.C.dim)
    frame.graph.t1:SetPoint("TOPRIGHT", frame.graph, "BOTTOMRIGHT", 0, -2)
    frame.graph.max = S.Text(frame.graph, 9, S.C.dim)
    frame.graph.max:SetPoint("TOPLEFT", frame.graph, "TOPLEFT", 3, -2)

    -- полоса долей: из каких заклинаний складывается итог
    frame.shareLabel = S.Text(frame, 10, S.C.dim)
    frame.shareLabel:SetPoint("TOPLEFT", gx, -86 - 84 - 20)
    frame.share = CreateFrame("Frame", nil, frame)
    frame.share:SetPoint("TOPLEFT", frame, "TOPLEFT", gx, -86 - 84 - 34)
    frame.share:SetSize(W - gx - 14, 10)
    frame.share.bg = frame.share:CreateTexture(nil, "BACKGROUND")
    frame.share.bg:SetAllPoints()
    frame.share.bg:SetColorTexture(1, 1, 1, 0.05)
    frame.share.seg = {}
    for i = 1, 9 do
        local t = frame.share:CreateTexture(nil, "ARTWORK")
        t:SetHeight(10)
        t:Hide()
        frame.share.seg[i] = t
    end

    -- список заклинаний
    local top = -86 - 84 - 50
    frame.hdrName = S.Text(frame, 10, S.C.dim)
    frame.hdrName:SetPoint("TOPLEFT", gx + 28, top + 14)
    frame.hdrCasts = S.Text(frame, 10, S.C.dim)
    frame.hdrPct = S.Text(frame, 10, S.C.dim)
    frame.hdrPer = S.Text(frame, 10, S.C.dim)
    frame.hdrTotal = S.Text(frame, 10, S.C.dim)
    for _, f in ipairs({ frame.hdrCasts, frame.hdrPct, frame.hdrPer, frame.hdrTotal }) do f:SetJustifyH("RIGHT") end
    local rx = W - 14 - 6
    frame.hdrCasts:SetPoint("TOPRIGHT", frame, "TOPLEFT", rx, top + 14)
    frame.hdrCasts:SetWidth(52)
    frame.hdrPct:SetPoint("TOPRIGHT", frame, "TOPLEFT", rx - 56, top + 14)
    frame.hdrPct:SetWidth(40)
    frame.hdrPer:SetPoint("TOPRIGHT", frame, "TOPLEFT", rx - 100, top + 14)
    frame.hdrPer:SetWidth(64)
    frame.hdrTotal:SetPoint("TOPRIGHT", frame, "TOPLEFT", rx - 168, top + 14)
    frame.hdrTotal:SetWidth(72)

    frame.spells = {}
    for i = 1, ROWS do
        local r = CreateFrame("Button", nil, frame)
        r:SetHeight(ROW_H)
        r:SetPoint("TOPLEFT", frame, "TOPLEFT", gx, top - (i - 1) * (ROW_H + 2))
        r:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -14, top - (i - 1) * (ROW_H + 2))
        r.track = r:CreateTexture(nil, "BACKGROUND")
        r.track:SetAllPoints()
        r.track:SetColorTexture(1, 1, 1, 0.04)
        r.bar = CreateFrame("StatusBar", nil, r)
        r.bar:SetAllPoints()
        r.bar:SetStatusBarTexture(WHITE)
        r.hl = r:CreateTexture(nil, "HIGHLIGHT")
        r.hl:SetAllPoints()
        r.hl:SetColorTexture(1, 1, 1, 0.07)
        r.sw = r.bar:CreateTexture(nil, "OVERLAY")
        r.sw:SetWidth(3)
        r.sw:SetPoint("TOPLEFT")
        r.sw:SetPoint("BOTTOMLEFT")
        r.icon = r.bar:CreateTexture(nil, "OVERLAY")
        r.icon:SetSize(ROW_H - 4, ROW_H - 4)
        r.icon:SetPoint("LEFT", 7, 0)
        r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        r.name = S.Text(r.bar, 11, S.C.text, "OUTLINE")
        r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 0)
        r.name:SetJustifyH("LEFT")
        r.name:SetWordWrap(false)
        r.casts = S.Text(r.bar, 11, S.C.text, "OUTLINE")
        r.pct = S.Text(r.bar, 11, S.C.dim, "OUTLINE")
        r.per = S.Text(r.bar, 11, S.C.dim, "OUTLINE")
        r.total = S.Text(r.bar, 11, S.C.text, "OUTLINE")
        for _, f in ipairs({ r.casts, r.pct, r.per, r.total }) do f:SetJustifyH("RIGHT") end
        r.casts:SetPoint("RIGHT", r, "RIGHT", -6, 0) r.casts:SetWidth(52)
        r.pct:SetPoint("RIGHT", r, "RIGHT", -62, 0) r.pct:SetWidth(40)
        r.per:SetPoint("RIGHT", r, "RIGHT", -106, 0) r.per:SetWidth(64)
        r.total:SetPoint("RIGHT", r, "RIGHT", -174, 0) r.total:SetWidth(72)
        r.name:SetPoint("RIGHT", r, "RIGHT", -252, 0)
        r:SetScript("OnEnter", function(self)
            if self.spellID and Plain(self.spellID) then
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                pcall(GameTooltip.SetSpellByID, GameTooltip, self.spellID)
                GameTooltip:Show()
            end
        end)
        r:SetScript("OnLeave", function() GameTooltip:Hide() end)
        frame.spells[i] = r
    end

    frame.note = S.Text(frame, 10, S.C.dim)
    frame.note:SetPoint("BOTTOMLEFT", 12, 10)
    frame.note:SetWidth(W - 24)
    frame.note:SetJustifyH("LEFT")
    return frame
end

local function DrawGraph(fight, color)
    local g = frame.graph
    for _, b in ipairs(g.bars) do b:Hide() end
    if not fight then
        g.note:SetText(L("Для этого периода нет записи нажатий. Она ведётся с момента входа в игру."))
        g.note:Show()
        g.t0:SetText("") g.t1:SetText("") g.max:SetText("")
        return
    end
    local dur = fight.dur or (GetTime() - fight.t0)
    local n = math.max(1, math.min(MAX_BUCKETS, math.ceil(dur / BUCKET)))
    local mx = 1
    for i = 1, n do if (fight.buckets[i] or 0) > mx then mx = fight.buckets[i] end end
    if fight.n == 0 then
        g.note:SetText(L("В этом бою нажатий не записано."))
        g.note:Show()
    else
        g.note:Hide()
    end
    local gw, gh = g:GetWidth(), g:GetHeight() - 4
    local bw = gw / n
    local r, gr, b = unpack(color)
    for i = 1, n do
        local bar = g.bars[i]
        if not bar then
            bar = g:CreateTexture(nil, "ARTWORK")
            g.bars[i] = bar
        end
        local v = fight.buckets[i] or 0
        if v > 0 then
            bar:ClearAllPoints()
            bar:SetPoint("BOTTOMLEFT", g, "BOTTOMLEFT", (i - 1) * bw, 2)
            bar:SetSize(math.max(bw - 1, 1), math.max(2, gh * v / mx))
            bar:SetColorTexture(r, gr, b, 0.85)
            bar:Show()
        else
            bar:Hide()
        end
    end
    g.t0:SetText("0:00")
    g.t1:SetText(Clock(dur))
    g.max:SetText(mx .. " / " .. BUCKET .. " " .. L("с"))
end

local function FillPlayers(sess, metric)
    local sources = sess and sess.combatSources
    local n = type(sources) == "table" and #sources or 0
    frame.playersTitle:SetText(L("Игроки"))
    for i = 1, PLAYER_ROWS do
        local r = frame.players[i]
        local src = (i <= n) and sources[i] or nil
        r.src = src
        if src then
            local cr, cg, cb = ClassRGB(src.classFilename)
            r.bar:SetStatusBarColor(cr * 0.7, cg * 0.7, cb * 0.7, 0.55)
            pcall(function()
                r.bar:SetMinMaxValues(0, type(sess.maxAmount) == "number" and sess.maxAmount or 1)
                r.bar:SetValue(type(src.totalAmount) == "number" and src.totalAmount or 0)
            end)
            if type(src.name) == "string" then pcall(r.fs.SetText, r.fs, i .. ". " .. src.name) else r.fs:SetText("") end
            local ok = pcall(function() r.val:SetFormattedText("%s", Abbr(src.totalAmount)) end)
            if not ok then r.val:SetText("") end
            local same = SameGUID(src.sourceGUID, state.guid)
            r.sel:SetShown(same and true or false)
            r:Show()
        else
            r:Hide()
        end
    end
    return sources, n
end

function D.Refresh(force)
    if not frame or not frame:IsShown() then return end
    local metric = METRICS[state.metric] or METRICS[1]
    local combat = InCombat()
    -- в бою числа закрыты: оставляем последний снимок
    if combat and not force then
        frame.note:SetText(L("Идёт бой: числа закрыты игрой. Окно обновится после боя."))
        return
    end
    for i, b in ipairs(frame.tabs) do b:SetSelected(i == state.metric) end
    local periodName
    if state.period == "current" then periodName = L("Текущий бой")
    elseif state.period == "overall" then periodName = L("Весь забег")
    else
        periodName = "#" .. tostring(state.period)
        for _, s in ipairs(AvailableSessions()) do
            if s.sessionID == state.period then periodName = tostring(s.name or periodName) end
        end
    end
    frame.periodBtn:SetLabel(L("Период: ") .. periodName)

    local sess = SessionData(state.period, metric)
    local sources, n = FillPlayers(sess, metric)

    -- если игрок ещё не выбран, берём себя
    if not state.guid and type(sources) == "table" then
        for _, s in ipairs(sources) do
            if s.isLocalPlayer then state.guid, state.name, state.class = s.sourceGUID, s.name, s.classFilename break end
        end
        if not state.guid and sources[1] then state.guid, state.name, state.class = sources[1].sourceGUID, sources[1].name, sources[1].classFilename end
    end
    frame.title:SetText((PlainStr(state.name) and state.name or L("Подробно")) .. "  |cff8a8a99" .. L(metric[1]) .. "|r")
    local cr, cg, cb = ClassRGB(state.class)
    frame.title:SetTextColor(cr, cg, cb)

    -- график нажатий (только для игрока, то есть для тебя)
    local mine = false
    if type(sources) == "table" then
        for _, s in ipairs(sources) do
            if s.isLocalPlayer and SameGUID(s.sourceGUID, state.guid) then mine = true end
        end
    end
    if mine or SameGUID(state.guid, UnitGUID("player")) then
        frame.graphTitle:SetText(L("Нажатия кнопок по времени") .. "  (" .. BUCKET .. " " .. L("с") .. ")")
        if state.period == "overall" then
            DrawGraph(nil, { cr, cg, cb })
            frame.graph.note:SetText(L("График есть для отдельного боя. Выбери бой в списке периодов."))
        else
            DrawGraph(FightFor(state.period), { cr, cg, cb })
        end
    else
        frame.graphTitle:SetText(L("Нажатия кнопок по времени"))
        DrawGraph(nil, { cr, cg, cb })
        frame.graph.note:SetText(L("Нажатия считаются только у тебя: игра не отдаёт аддонам чужие."))
    end

    -- заклинания
    local src = SourceData(state.period, metric, state.guid)
    local spells = src and src.combatSpells
    local cnt = (type(spells) == "table") and #spells or 0
    local casts
    if mine or SameGUID(state.guid, UnitGUID("player")) then
        if state.period == "overall" then casts = overall.casts
        else
            local f = FightFor(state.period)
            casts = f and f.casts
        end
    end
    local total = src and src.totalAmount
    if not Plain(total) then total = nil end
    frame.hdrName:SetText(L("заклинание"))
    frame.hdrTotal:SetText(L("всего"))
    frame.hdrPer:SetText(metric[4] and L("в сек") or "")
    frame.hdrPct:SetText("%")
    frame.hdrCasts:SetText(metric[4] and L("нажатий") or "")
    for i = 1, ROWS do
        local r = frame.spells[i]
        local sp = (i <= cnt) and spells[i] or nil
        if sp then
            local name, icon = SpellInfo(sp.spellID)
            if type(sp.creatureName) == "string" and PlainStr(sp.creatureName) and sp.creatureName ~= "" and metric[1] == "Принятый урон" then
                name = sp.creatureName .. ": " .. name
            end
            r.spellID = sp.spellID
            r.icon:SetTexture(icon)
            r.name:SetText(name)
            local pc = PAL[i] or OTHER_C
            r.sw:SetColorTexture(pc[1], pc[2], pc[3], 1)
            r.bar:SetStatusBarColor(pc[1] * 0.6, pc[2] * 0.6, pc[3] * 0.6, 0.55)
            pcall(function()
                r.bar:SetMinMaxValues(0, type(src.maxAmount) == "number" and src.maxAmount or 1)
                r.bar:SetValue(type(sp.totalAmount) == "number" and sp.totalAmount or 0)
            end)
            local ok = pcall(function() r.total:SetFormattedText("%s", Abbr(sp.totalAmount)) end)
            if not ok then r.total:SetText("") end
            if metric[4] and type(sp.amountPerSecond) == "number" then
                local ok2 = pcall(function() r.per:SetFormattedText("%s", Abbr(sp.amountPerSecond)) end)
                if not ok2 then r.per:SetText("") end
            else
                r.per:SetText("")
            end
            if total and Plain(sp.totalAmount) and total > 0 then
                r.pct:SetText(("%d%%"):format(math.floor(sp.totalAmount / total * 100 + 0.5)))
            else
                r.pct:SetText("")
            end
            if casts and metric[4] and Plain(sp.spellID) then
                r.casts:SetText(casts[sp.spellID] and tostring(casts[sp.spellID]) or "-")
            else
                r.casts:SetText("")
            end
            -- пометки принятого урона: смертельный красным, избегаемый жёлтым
            if metric[1] == "Принятый урон" then
                if sp.isDeadly == true then r.name:SetTextColor(1, 0.4, 0.4)
                elseif sp.isAvoidable == true then r.name:SetTextColor(1, 0.85, 0.35)
                else r.name:SetTextColor(1, 1, 1) end
            else
                r.name:SetTextColor(1, 1, 1)
            end
            r:Show()
        else
            r.spellID = nil
            r:Hide()
        end
    end

    -- полоса долей (только если числа открыты)
    do
        local sh = frame.share
        local shown = false
        if total and total > 0 and cnt > 0 then
            local used, x, wTot = 0, 0, sh:GetWidth()
            local n = math.min(cnt, 8)
            local okAll = true
            for i = 1, n do
                local v = spells[i] and spells[i].totalAmount
                if not Plain(v) or type(v) ~= "number" then okAll = false break end
            end
            if okAll then
                shown = true
                for i = 1, 9 do
                    local seg = sh.seg[i]
                    local share
                    if i <= n then share = spells[i].totalAmount / total
                    elseif i == 9 then share = math.max(0, 1 - used) end
                    if share and share > 0.002 then
                        local c = (i <= n) and PAL[i] or OTHER_C
                        seg:SetColorTexture(c[1], c[2], c[3], 0.9)
                        seg:ClearAllPoints()
                        seg:SetPoint("LEFT", sh, "LEFT", x, 0)
                        seg:SetWidth(math.max(1, share * wTot - 1))
                        seg:Show()
                        x = x + share * wTot
                        if i <= n then used = used + share end
                    else
                        seg:Hide()
                    end
                end
            end
        end
        if not shown then for i = 1, 9 do sh.seg[i]:Hide() end end
        frame.shareLabel:SetText(shown and L("Доли заклинаний в итоге") or "")
    end

    local parts = {}
    if cnt == 0 then parts[#parts + 1] = L("Нет данных по заклинаниям для этого игрока и периода.") end
    if metric[1] == "Принятый урон" then parts[#parts + 1] = L("Красным отмечен смертельный урон, жёлтым избегаемый.") end
    if cnt > ROWS then parts[#parts + 1] = L("Показаны первые ") .. ROWS .. "." end
    frame.note:SetText(table.concat(parts, " "))
end

function D.Open(src, metricKey, period)
    if not frame then Build() end
    if ns.db.detailPos then
        local p = ns.db.detailPos
        frame:ClearAllPoints()
        frame:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    end
    if metricKey then
        if metricKey == "Dps" then metricKey = "DamageDone" elseif metricKey == "Hps" then metricKey = "HealingDone" end
        for i, m in ipairs(METRICS) do if m[2] == metricKey then state.metric = i end end
    end
    if period then state.period = period end
    if src then
        state.guid, state.name, state.class = src.sourceGUID, src.name, src.classFilename
    end
    frame:Show()
    frame:Raise()
    D.Refresh(true)
end

function D.Close() if frame then frame:Hide() end HidePopup() end

-- после боя и по событиям счётчика обновляем открытое окно
local ev2 = CreateFrame("Frame")
ev2:RegisterEvent("DAMAGE_METER_COMBAT_SESSION_UPDATED")
ev2:RegisterEvent("DAMAGE_METER_CURRENT_SESSION_UPDATED")
local last = 0
ev2:SetScript("OnEvent", function()
    if not (frame and frame:IsShown()) then return end
    local now = GetTime()
    if now - last < 1 then return end
    last = now
    pcall(D.Refresh)
end)
