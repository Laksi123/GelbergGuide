-- GelbergGuide: отметки в сумке.
-- Вещи, которые есть в твоём руководстве для текущей специализации (BiS и аксессуары),
-- получают цветную рамку на кнопке в сумке: золотая — BiS, голубая — аксессуар из списка.
local ADDON_NAME, ns = ...
local L = ns.L

local M = {}
ns.BagMarks = M

local GOLD, CYAN = { 1, 0.82, 0.1 }, { 0.3, 0.8, 1 }
local marks = {}

function M.On() return not (ns.db and ns.db.bagMarkOff) end

function M.Set(on)
    if not ns.db then return end
    ns.db.bagMarkOff = (not on) or nil
    M.Refresh()
end

local function Kind(id)
    local tags = ns.itemIndex and ns.itemIndex[id]
    if not tags then return nil end
    local isGear = false
    if C_Item and C_Item.GetItemInfoInstant then
        local _, _, _, _, _, classID = C_Item.GetItemInfoInstant(id)
        isGear = (classID == 2 or classID == 4)
    end
    if not isGear then return nil end
    for _, t in ipairs(tags) do
        if t:find("^BiS") then return GOLD end
    end
    return CYAN
end

local function Mark(button)
    local m = marks[button]
    if m then return m end
    m = CreateFrame("Frame", nil, button)
    m:SetAllPoints()
    m:SetFrameLevel((button:GetFrameLevel() or 1) + 5)
    m.edges = {}
    for i = 1, 4 do m.edges[i] = m:CreateTexture(nil, "OVERLAY") end
    local T = 2
    m.edges[1]:SetPoint("TOPLEFT") m.edges[1]:SetPoint("TOPRIGHT") m.edges[1]:SetHeight(T)
    m.edges[2]:SetPoint("BOTTOMLEFT") m.edges[2]:SetPoint("BOTTOMRIGHT") m.edges[2]:SetHeight(T)
    m.edges[3]:SetPoint("TOPLEFT") m.edges[3]:SetPoint("BOTTOMLEFT") m.edges[3]:SetWidth(T)
    m.edges[4]:SetPoint("TOPRIGHT") m.edges[4]:SetPoint("BOTTOMRIGHT") m.edges[4]:SetWidth(T)
    marks[button] = m
    return m
end

local function Update(button)
    local color
    if M.On() and button.GetBagID and C_Container and C_Container.GetContainerItemID then
        local ok, id = pcall(function() return C_Container.GetContainerItemID(button:GetBagID(), button:GetID()) end)
        if ok and type(id) == "number" and not (issecretvalue and issecretvalue(id)) then color = Kind(id) end
    end
    local m = marks[button]
    if color then
        m = Mark(button)
        for i = 1, 4 do m.edges[i]:SetColorTexture(color[1], color[2], color[3], 1) end
        m:Show()
    elseif m then
        m:Hide()
    end
end

local function Frames()
    local list = {}
    if ContainerFrameCombinedBags then list[#list + 1] = ContainerFrameCombinedBags end
    for i = 1, 13 do
        local f = _G["ContainerFrame" .. i]
        if f then list[#list + 1] = f end
    end
    return list
end

function M.Refresh()
    for _, f in ipairs(Frames()) do
        if f:IsShown() and f.EnumerateValidItems then
            pcall(function() for _, b in f:EnumerateValidItems() do Update(b) end end)
        end
    end
    -- кнопки, которые уже не показываются
    for b, m in pairs(marks) do if not M.On() then m:Hide() end end
end

local seenErr = {}
local function Safe(fn)
    local ok, err = pcall(fn)
    if not ok and not seenErr[tostring(err)] then
        seenErr[tostring(err)] = true
        ns.Print("|cffff6060[BagMarks]|r " .. tostring(err))
    end
end

local queued
local function Queue()
    if queued then return end
    queued = true
    C_Timer.After(0.15, function() queued = false Safe(M.Refresh) end)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("BAG_UPDATE_DELAYED")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_SPECIALIZATION_CHANGED")
ev:SetScript("OnEvent", function(_, event)
    Safe(function()
        if event == "PLAYER_ENTERING_WORLD" then
            for _, f in ipairs(Frames()) do
                if f.HookScript and not f.ggHooked then f.ggHooked = true f:HookScript("OnShow", Queue) end
            end
        end
        Queue()
    end)
end)
