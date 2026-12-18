-- GelbergGuide: подсказка при входе в подземелье или рейд.
-- Показывает, какие предметы из последнего анализа падают именно здесь.
local ADDON_NAME, ns = ...
local L = ns.L
local S = ns.Skin

local H = {}
ns.Hints = H

local frame
local rows = {}
local ROW_H = 24
local hideTimer

local function Build()
    frame = S.Panel(UIParent, S.C.bg, "GelbergGuideHint")
    frame:SetSize(360, 60)
    frame:SetPoint("TOP", UIParent, "TOP", 0, -150)
    frame:SetFrameStrata("HIGH")
    frame:SetClampedToScreen(true)
    frame:Hide()
    frame.title = S.Text(frame, 12, S.Accent())
    frame.title:SetPoint("TOPLEFT", 10, -8)
    frame.title:SetPoint("RIGHT", -28, 0)
    frame.title:SetJustifyH("LEFT")
    local close = S.Close(frame)
    close:SetPoint("TOPRIGHT", -4, -4)
    close:SetScript("OnClick", function() frame:Hide() end)
    return frame
end

local function Row(i)
    if rows[i] then return rows[i] end
    local r = CreateFrame("Button", nil, frame)
    r:SetHeight(ROW_H)
    r:SetPoint("TOPLEFT", 10, -28 - (i - 1) * ROW_H)
    r:SetPoint("RIGHT", -10, 0)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(20, 20)
    r.icon:SetPoint("LEFT")
    r.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    r.name = S.Text(r, 12)
    r.name:SetPoint("LEFT", r.icon, "RIGHT", 6, 5)
    r.name:SetPoint("RIGHT")
    r.name:SetJustifyH("LEFT")
    r.name:SetWordWrap(false)
    r.sub = S.Text(r, 10, S.C.dim)
    r.sub:SetPoint("TOPLEFT", r.name, "BOTTOMLEFT", 0, -1)
    r.sub:SetPoint("RIGHT")
    r.sub:SetJustifyH("LEFT")
    r.sub:SetWordWrap(false)
    r:SetScript("OnEnter", function(self)
        if not self.itemID then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetItemByID(self.itemID)
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    rows[i] = r
    return r
end

local function FillRow(r, it)
    r.itemID = it.id
    r.icon:SetTexture((C_Item.GetItemIconByID and C_Item.GetItemIconByID(it.id)) or 134400)
    local name = C_Item.GetItemNameByID and C_Item.GetItemNameByID(it.id)
    local color = ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[4] and ITEM_QUALITY_COLORS[4].hex or "|cffa335ee"
    if name then
        r.name:SetText(color .. name .. "|r" .. (it.bis and "  |cffffd100BiS|r" or ""))
    else
        r.name:SetText("|cff808080...|r")
        if Item and Item.CreateFromItemID then
            Item:CreateFromItemID(it.id):ContinueOnItemLoad(function()
                if frame and frame:IsShown() then FillRow(r, it) end
            end)
        end
    end
    local sub = (ns.SLOT_TEXT[it.slot] or it.slot or "")
    if it.boss then sub = sub .. "  —  " .. it.boss end
    r.sub:SetText(sub)
end

function H.Show(src)
    if not frame then Build() end
    frame.title:SetText(L("Здесь падают твои предметы: ") .. src.name)
    local n = math.min(#src.items, 6)
    for i = 1, #rows do rows[i]:Hide() end
    for i = 1, n do
        local r = Row(i)
        FillRow(r, src.items[i])
        r:Show()
    end
    frame:SetHeight(36 + n * ROW_H)
    frame:Show()
    if hideTimer then hideTimer:Cancel() end
    hideTimer = C_Timer.NewTimer(25, function() if frame then frame:Hide() end end)
end

local function Norm(s) return (s or ""):lower() end

function H.Check()
    if not ns.db or ns.db.hintOff then return end
    local last = ns.char and ns.char.last
    if not last or not last.sources then return end
    local name, instType = GetInstanceInfo()
    if instType ~= "party" and instType ~= "raid" then return end
    local n = Norm(name)
    if n == "" then return end
    for _, src in ipairs(last.sources) do
        local sn = Norm(src.name)
        if sn == n or sn:find(n, 1, true) or n:find(sn, 1, true) then
            H.Show(src)
            return
        end
    end
end

function H.SetEnabled(on)
    ns.db.hintOff = (not on) or nil
    if not on and frame then frame:Hide() end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent", function()
    -- подождём, пока клиент заполнит данные о зоне
    C_Timer.After(3, function() pcall(H.Check) end)
end)
