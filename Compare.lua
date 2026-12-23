-- GelbergGuide: сравнение экипировки.
-- Окно со всеми слотами: что надето, уровень предмета и статус слота:
-- зелёный «есть замена» (в сумке или где добыть), жёлтый «BiS: крафт или другой источник»,
-- красный «слабый слот» или пусто, серый «в порядке». Данные берутся из анализа экипировки (кнопка «Анализировать»).
local ADDON_NAME, ns = ...
local L = ns.L
local S = ns.Skin

local C = {}
ns.Compare = C

local GRID = {
    { "HEAD", "NECK", "SHOULDER", "BACK" },
    { "CHEST", "WRIST", "HANDS", "WAIST" },
    { "LEGS", "FEET", "FINGER1", "FINGER2" },
    { "TRINKET1", "TRINKET2", "MAINHAND", "OFFHAND" },
}
local CARD_W, CARD_H, GAP = 190, 76, 8
local W = 4 * CARD_W + 3 * GAP + 24
local H = 56 + 4 * (CARD_H + GAP) + 36

local STATUS = {
    upgrade = { 0.30, 0.86, 0.40, "Есть замена" },
    bag     = { 0.20, 1.00, 0.55, "Замена уже в сумке" },
    craft   = { 1.00, 0.80, 0.25, "BiS: крафт или другой источник" },
    weak    = { 1.00, 0.35, 0.35, "Слабый слот" },
    empty   = { 1.00, 0.35, 0.35, "Пусто" },
    twohand = { 0.55, 0.55, 0.60, "Двуручное в правой руке" },
    ok      = { 0.55, 0.55, 0.60, "В порядке" },
}

local frame

local function SlotIcon(e)
    if not (e and e.id) then return 134400 end
    local ic
    if C_Item and C_Item.GetItemIconByID then ic = C_Item.GetItemIconByID(e.id) end
    return ic or 134400
end

local function Card(parent, slot)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(CARD_W, CARD_H)
    b.bg = b:CreateTexture(nil, "BACKGROUND")
    b.bg:SetAllPoints()
    b.bg:SetColorTexture(1, 1, 1, 0.045)
    b.side = b:CreateTexture(nil, "ARTWORK")
    b.side:SetWidth(3)
    b.side:SetPoint("TOPLEFT")
    b.side:SetPoint("BOTTOMLEFT")
    b.hl = b:CreateTexture(nil, "HIGHLIGHT")
    b.hl:SetAllPoints()
    b.hl:SetColorTexture(1, 1, 1, 0.07)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(40, 40)
    b.icon:SetPoint("TOPLEFT", 10, -8)
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    b.slotName = S.Text(b, 10, S.C.dim)
    b.slotName:SetPoint("TOPLEFT", b.icon, "TOPRIGHT", 8, 0)
    b.ilvl = S.Text(b, 16, S.C.text, "OUTLINE")
    b.ilvl:SetPoint("TOPLEFT", b.slotName, "BOTTOMLEFT", 0, -2)
    b.status = S.Text(b, 11, S.C.text, "OUTLINE")
    b.status:SetPoint("TOPRIGHT", -8, -10)
    b.status:SetJustifyH("RIGHT")
    b.line = S.Text(b, 10, S.C.dim)
    b.line:SetPoint("BOTTOMLEFT", 10, 8)
    b.line:SetWidth(CARD_W - 18)
    b.line:SetJustifyH("LEFT")
    b.line:SetWordWrap(false)
    b.slot = slot
    b:SetScript("OnEnter", function(self)
        if not self.tip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        for i, ln in ipairs(self.tip) do
            if i == 1 then GameTooltip:SetText(ln, 1, 1, 1) else GameTooltip:AddLine(ln, 0.85, 0.85, 0.9, true) end
        end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return b
end

local function Update()
    if not frame or not frame:IsShown() then return end
    local A = ns.Analyzer
    local gear = A and A.ScanGear and A.ScanGear() or {}
    local r = A and A.result
    local bySlot, weakBySlot = {}, {}
    if r then
        for _, t in ipairs(r.targets or {}) do
            if not bySlot[t.slot] then bySlot[t.slot] = t end
        end
        for _, w in ipairs(r.weak or {}) do weakBySlot[w.slot] = w end
    end
    frame.note:SetText(r and (L("Данные анализа на ") .. (r.time or "")) or L("Нажми «Анализировать экипировку» на вкладке «Анализ», чтобы появились подсказки."))

    local up, weak, okN = 0, 0, 0
    for _, card in pairs(frame.cards) do
        local slot = card.slot
        local e = gear[slot]
        local t = bySlot[slot]
        local key
        if not (e and e.link) and not t and A and A.OffhandNotNeeded(slot, gear, ns.GetPlayerSpecID()) then key = "twohand"
        elseif not (e and e.link) then key = "empty"
        elseif t and t.inBag then key = "bag"
        elseif t and ((t.found and t.found[1]) or t.kind ~= "craft") then key = "upgrade"
        elseif t then key = "craft"
        elseif weakBySlot[slot] then key = "weak"
        else key = "ok" end
        local st = STATUS[key]
        card.side:SetColorTexture(st[1], st[2], st[3], 1)
        card.status:SetText(L(st[4]))
        card.status:SetTextColor(st[1], st[2], st[3])
        card.slotName:SetText(ns.SLOT_TEXT[slot] or slot)
        card.icon:SetTexture(SlotIcon(e))
        card.icon:SetDesaturated(not (e and e.link))
        card.ilvl:SetText((e and e.ilvl) and tostring(e.ilvl) or "-")

        local tip = { ns.SLOT_TEXT[slot] or slot }
        if e and e.link then tip[#tip + 1] = L("Сейчас надето: ") .. e.link .. (e.ilvl and (" (" .. e.ilvl .. ")") or "") end
        local lineText = ""
        if t then
            local name = t.link and t.link:match("%[(.-)%]") or (C_Item.GetItemNameByID and C_Item.GetItemNameByID(t.id)) or ""
            local src = t.found and t.found[1] and t.found[1].name
            lineText = (name ~= "" and name or "") .. ((src and src ~= "") and (" · " .. src) or "")
            tip[#tip + 1] = L("Цель: ") .. (t.link or name)
            local dtext = ns.Extras and ns.Extras.DeltaText and ns.Extras.DeltaText(t.delta)
            if dtext then tip[#tip + 1] = L("Если надеть: ") .. dtext end
            if t.inBag then tip[#tip + 1] = L("Уже лежит в сумке.") end
            if t.found then
                for i, f in ipairs(t.found) do
                    if i > 4 then break end
                    tip[#tip + 1] = "- " .. (f.name or "?") .. (f.boss and (": " .. f.boss) or "")
                end
            else
                tip[#tip + 1] = L("Нет в выбранных источниках: крафт, вылазки или другой источник.")
            end
            up = up + 1
        elseif weakBySlot[slot] then
            local reasons = weakBySlot[slot].reasons
            if type(reasons) == "table" and reasons[1] then
                lineText = tostring(reasons[1])
                for _, rs in ipairs(reasons) do tip[#tip + 1] = "- " .. tostring(rs) end
            end
            weak = weak + 1
        elseif key == "ok" or key == "twohand" then
            okN = okN + 1
        end
        card.line:SetText(lineText)
        card.tip = tip
    end
    frame.summary:SetText(("|cff4ddb66%d|r %s   |cffff6060%d|r %s   |cff9a9aa5%d|r %s"):format(
        up, L("замен"), weak, L("слабых"), okN, L("в порядке")))
end

local function Build()
    frame = S.Panel(UIParent, S.C.bg, "GelbergGuideCompare")
    C.frame = frame
    frame:SetSize(W, H)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    frame:SetPoint("CENTER")
    frame:Hide()
    table.insert(UISpecialFrames, "GelbergGuideCompare")

    frame.title = S.Text(frame, 14, S.Accent())
    frame.title:SetPoint("TOPLEFT", 12, -10)
    frame.title:SetText(L("Сравнение экипировки"))
    frame.summary = S.Text(frame, 11, S.C.text)
    frame.summary:SetPoint("TOPRIGHT", -40, -13)
    frame.summary:SetJustifyH("RIGHT")
    frame.close = S.Close(frame)
    frame.close:SetPoint("TOPRIGHT", -6, -6)

    frame.cards = {}
    for row, slots in ipairs(GRID) do
        for col, slot in ipairs(slots) do
            local c = Card(frame, slot)
            c:SetPoint("TOPLEFT", frame, "TOPLEFT", 12 + (col - 1) * (CARD_W + GAP), -44 - (row - 1) * (CARD_H + GAP))
            frame.cards[slot] = c
        end
    end

    frame.note = S.Text(frame, 10, S.C.dim)
    frame.note:SetPoint("BOTTOMLEFT", 12, 12)
    frame.note:SetWidth(W - 200)
    frame.note:SetJustifyH("LEFT")

    frame.run = S.Button(frame, L("Анализировать экипировку"), 180, 22, 11)
    frame.run:SetPoint("BOTTOMRIGHT", -12, 8)
    frame.run:SetScript("OnClick", function()
        local A = ns.Analyzer
        if A and A.state ~= "running" and ns.GetPlayerSpecID and A.Run then A.Run() end
    end)

    frame:SetScript("OnShow", Update)
    local acc = 0
    frame:SetScript("OnUpdate", function(_, e)
        acc = acc + e
        if acc < 0.6 then return end
        acc = 0
        Update()
    end)
    return frame
end

function C.Toggle()
    if not frame then Build() end
    if frame:IsShown() then frame:Hide() else frame:Show() end
end

function C.Show()
    if not frame then Build() end
    frame:Show()
end

C.Update = Update
