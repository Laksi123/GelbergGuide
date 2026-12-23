-- GelbergGuide: «Группы». Поиск групп: допинформация в строке группы и свои фильтры.
-- ВАЖНО: ничего не пишем в окно поиска Blizzard и не вызываем его функции (UpdateResultList, DoSearch
-- и другие). Иначе «заражается» всё окно групп, и список заявок в свою группу падает с ошибкой
-- secret value. Поэтому неподходящие группы затемняются, а не убираются из списка.
local ADDON_NAME, ns = ...
local L = ns.L

local P = {}
ns.Premade = P


local seenErr = {}
local function Guard(where, fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            local key = where .. tostring(err):sub(1, 120)
            if not seenErr[key] then
                seenErr[key] = true
                ns.Print("|cffff6060[Premade/" .. where .. "]|r " .. tostring(err))
            end
        end
    end
end

local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

function P.Cfg()
    ns.db.premade = ns.db.premade or {}
    ns.db.premadeLog = nil
    local c = ns.db.premade
    local def = {
        rows = true, showRating = true, showBest = true, showClasses = true, showRealm = true,
        filter = false, minScore = 0, needRole = false, noMyClass = false, bestMin = 0, bestMax = 0,
    }
    for k, v in pairs(def) do if c[k] == nil then c[k] = v end end
    -- названия групп игра от аддонов скрывает: фильтров по ключу и словам больше нет
    c.keyMin, c.keyMax, c.wordsInc, c.wordsExc, c.showKey, c.useDungeons = nil, nil, nil, nil, nil, nil
    if type(c.dungeons) ~= "table" then c.dungeons = {} end
    return c
end

function P.Toggle(key)
    local c = P.Cfg()
    c[key] = not c[key]
    if key == "filter" and P.UpdatePanel then P.UpdatePanel() end
end

local function ToNum(t, lo, hi)
    local n = tonumber((tostring(t or ""):gsub("%s", ""))) or 0
    n = math.floor(n)
    if n < lo then n = lo end
    if n > hi then n = hi end
    return n
end
function P.SetNumber(key, t, lo, hi) P.Cfg()[key] = ToNum(t, lo, hi) end

----------------------------------------------------------------------
-- Данные группы
----------------------------------------------------------------------
local function GetInfo(resultID)
    if not (C_LFGList and C_LFGList.GetSearchResultInfo) then return nil end
    local ok, info = pcall(C_LFGList.GetSearchResultInfo, resultID)
    -- в ключе и на боссе игра закрывает эти данные целиком
    if ok and plain(info) and type(info) == "table" and plain(info.searchResultID) ~= nil then return info end
end

local function ScoreColor(score)
    if C_ChallengeMode and C_ChallengeMode.GetDungeonScoreRarityColor then
        local ok, col = pcall(C_ChallengeMode.GetDungeonScoreRarityColor, score)
        if ok and col and col.GetRGB then
            local r, g, b = col:GetRGB()
            return string.format("|cff%02x%02x%02x", math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
        end
    end
    return "|cffffffff"
end

-- лучший пробег лидера в подземелье этой группы
local function BestRun(info)
    local d = plain(info.leaderDungeonScoreInfo)
    if type(d) ~= "table" then return nil end
    if d.bestRunLevel then return d end
    for _, v in pairs(d) do
        if type(v) == "table" and v.bestRunLevel and (v.bestRunLevel or 0) > 0 then return v end
    end
end

local function Members(resultID, info)
    local n = plain(info.numMembers)
    if type(n) ~= "number" or n < 1 or n > 5 then return nil end
    local list = {}
    for i = 1, n do
        local ok, m = pcall(C_LFGList.GetSearchResultPlayerInfo, resultID, i)
        local class = ok and plain(m) and type(m) == "table" and plain(m.classFilename)
        if class then list[#list + 1] = { role = plain(m.assignedRole), class = class } end
    end
    return list
end

local function ClassIcon(class)
    local c = CLASS_ICON_TCOORDS and CLASS_ICON_TCOORDS[class]
    if not c then return "" end
    return string.format("|TInterface\\GLUES\\CHARACTERCREATE\\UI-CHARACTERCREATE-CLASSES:13:13:0:0:256:256:%d:%d:%d:%d|t",
        math.floor(c[1] * 256 + 0.5), math.floor(c[2] * 256 + 0.5), math.floor(c[3] * 256 + 0.5), math.floor(c[4] * 256 + 0.5))
end

local function RealmOf(name)
    name = plain(name)
    if type(name) ~= "string" then return nil end
    return name:match("%-(.+)$")
end

local function Extra(resultID)
    local c = P.Cfg()
    local info = GetInfo(resultID)
    if not info then return nil end
    local parts = {}
    if c.showRating then
        local s = plain(info.leaderOverallDungeonScore)
        if type(s) == "number" and s > 0 then parts[#parts + 1] = ScoreColor(s) .. s .. "|r" end
    end
    if c.showBest then
        local b = BestRun(info)
        if b and (b.bestRunLevel or 0) > 0 then
            local ok = b.finishedSuccess and "|cff40ff40" or "|cffff8040"
            parts[#parts + 1] = ok .. L("лучш. ") .. "+" .. b.bestRunLevel .. "|r"
        end
    end
    if c.showRealm then
        local realm = RealmOf(info.leaderName)
        if realm and realm ~= "" then
            parts[#parts + 1] = "|cff9aa0a6" .. realm .. "|r"
        end
    end
    local text = table.concat(parts, " | ")
    if c.showClasses then
        local m = Members(resultID, info)
        if m and #m > 0 then
            local icons = {}
            for _, x in ipairs(m) do icons[#icons + 1] = ClassIcon(x.class) end
            text = (text ~= "" and (text .. "  ") or "") .. table.concat(icons, "")
        end
    end
    if text == "" then return nil end
    return text
end

----------------------------------------------------------------------
-- Фильтры
----------------------------------------------------------------------
local function MyRole()
    local spec = ns.API.GetSpecialization and ns.API.GetSpecialization()
    if spec then return (select(5, ns.API.GetSpecializationInfo(spec))) end
end

-- подземелья текущего пула M+ (названия на языке клиента)
function P.Pool()
    local list = {}
    if C_MythicPlus and C_MythicPlus.RequestMapInfo then pcall(C_MythicPlus.RequestMapInfo) end
    if C_ChallengeMode and C_ChallengeMode.GetMapTable then
        local ok, maps = pcall(C_ChallengeMode.GetMapTable)
        if ok and type(maps) == "table" then
            for _, id in ipairs(maps) do
                local ok2, name = pcall(C_ChallengeMode.GetMapUIInfo, id)
                if ok2 and type(name) == "string" and name ~= "" then list[#list + 1] = name end
            end
        end
    end
    table.sort(list)
    return list
end

local actNames = {}
local function ActivityName(info)
    local id = plain(info.activityID)
    if type(id) ~= "number" then
        local t = plain(info.activityIDs)
        id = type(t) == "table" and t[1] or nil
    end
    if type(id) ~= "number" then return nil end
    local cached = actNames[id]
    if cached ~= nil then return cached or nil end
    local name
    if C_LFGList and C_LFGList.GetActivityInfoTable then
        local ok, a = pcall(C_LFGList.GetActivityInfoTable, id)
        if ok and type(a) == "table" then name = plain(a.fullName) or plain(a.shortName) end
    end
    actNames[id] = type(name) == "string" and name:lower() or false
    return actNames[id] or nil
end

local function DungeonAllowed(info, c)
    local picked = {}
    for name, on in pairs(c.dungeons) do
        if on then picked[#picked + 1] = name:lower() end
    end
    if #picked == 0 then return true end
    local act = ActivityName(info)
    if not act then return true end
    for _, n in ipairs(picked) do
        if act:find(n, 1, true) then return true end
    end
    return false
end

local function Passes(resultID, c, role)
    local info = GetInfo(resultID)
    if not info then return true end
    if not DungeonAllowed(info, c) then return false end
    if c.minScore > 0 then
        local s = plain(info.leaderOverallDungeonScore)
        if type(s) == "number" and s < c.minScore then return false end
    end
    if c.bestMin > 0 or c.bestMax > 0 then
        local b = BestRun(info)
        local lvl = b and plain(b.bestRunLevel) or 0
        if type(lvl) ~= "number" then lvl = 0 end
        if c.bestMin > 0 and lvl < c.bestMin then return false end
        if c.bestMax > 0 and lvl > c.bestMax then return false end
    end
    if c.needRole and role and C_LFGList.GetSearchResultMemberCounts then
        local ok, counts = pcall(C_LFGList.GetSearchResultMemberCounts, resultID)
        if ok and plain(counts) and type(counts) == "table" then
            local rem = plain(counts[role .. "_REMAINING"])
            if type(rem) == "number" and rem <= 0 then return false end
        end
    end
    if c.noMyClass then
        local _, myClass = UnitClass("player")
        local m = Members(resultID, info)
        if m and myClass then
            for _, x in ipairs(m) do
                if x.class == myClass then return false end
            end
        end
    end
    return true
end

-- заявки, которые ты уже отправил, не затемняем
local function Applied(resultID)
    if not C_LFGList.GetApplicationInfo then return false end
    local ok, _, status, pending = pcall(C_LFGList.GetApplicationInfo, resultID)
    return ok and ((plain(status) ~= nil and plain(status) ~= "none") or plain(pending) ~= nil)
end

----------------------------------------------------------------------
-- Строка группы в списке: данные лидера и затемнение неподходящих
----------------------------------------------------------------------
local DIM = 0.22
local texts = {}     -- [строка списка] = надпись (в самой строке Blizzard ничего не храним)
local dimmed = {}    -- [строка списка] = true, если мы её затемнили

local function UpdateRow(row)
    local c = P.Cfg()
    local resultID = plain(row.resultID)
    local dim = c.filter and resultID and not Passes(resultID, c, MyRole()) and not Applied(resultID)
    if dim then
        row:SetAlpha(DIM)
        dimmed[row] = true
    elseif dimmed[row] then
        row:SetAlpha(1)
        dimmed[row] = nil
    end

    local fs = texts[row]
    local extra = c.rows and resultID and Extra(resultID) or nil
    if not extra then
        if fs then fs:SetText("") end
        return
    end
    if not fs then
        fs = row:CreateFontString(nil, "OVERLAY")
        fs:SetFont(STANDARD_TEXT_FONT, 11, "")
        fs:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 118, 7)
        fs:SetPoint("BOTTOMRIGHT", row, "BOTTOMRIGHT", -8, 7)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(false)
        texts[row] = fs
    end
    fs:SetText(extra)
end

local function SearchPanel()
    local sp = LFGListFrame and LFGListFrame.SearchPanel
    if sp and sp:IsShown() then return sp end
end

-- сколько групп в списке подходит: возвращает подходящих и всего
function P.Count()
    local sp = LFGListFrame and LFGListFrame.SearchPanel
    local list = sp and sp.results
    if type(list) ~= "table" then return 0, 0 end
    local c, role, good = P.Cfg(), MyRole(), 0
    for _, id in ipairs(list) do
        if Passes(id, c, role) then good = good + 1 end
    end
    return good, #list
end

function P.Available()
    return type(LFGListSearchEntry_Update) == "function"
end

-- перекрасить видимые строки после смены настроек (список Blizzard только читаем)
P.Refresh = Guard("refresh", function()
    local sp = SearchPanel()
    if sp and sp.ScrollBox and sp.ScrollBox.ForEachFrame then
        sp.ScrollBox:ForEachFrame(function(row) UpdateRow(row) end)
    end
    if P.UpdateCount then P.UpdateCount() end
end)

local hooked
local HookPanel
local function InstallHooks()
    pcall(HookPanel)
    if hooked then return end
    if type(LFGListSearchEntry_Update) == "function" then
        hooksecurefunc("LFGListSearchEntry_Update", Guard("row", UpdateRow))
        hooked = true
    end
    if type(LFGListSearchPanel_UpdateResultList) == "function" then
        hooksecurefunc("LFGListSearchPanel_UpdateResultList", Guard("count", function() if P.UpdateCount then P.UpdateCount() end end))
        hooked = true
    end
end

----------------------------------------------------------------------
-- Панель фильтра рядом с окном «Подземелья и рейды»
----------------------------------------------------------------------
local panel
local function BuildPanel()
    if panel then return panel end
    local S = ns.Skin
    if not S then return end
    local W = 236
    panel = S.Panel(UIParent, S.C.bg)
    panel:SetSize(W, 470)
    panel:SetFrameStrata("HIGH")
    panel:Hide()

    local title = S.Text(panel, 13)
    title:SetPoint("TOPLEFT", 12, -10)
    title:SetText("|cff40c0ffGelberg|rGuide: " .. L("фильтр групп"))

    local y = -36
    local controls = {}

    local function Refresh() P.Refresh() end

    local function Check(text, key)
        local cb = S.Check(panel)
        cb:SetPoint("TOPLEFT", 12, y)
        local t = S.Text(panel, 11)
        t:SetPoint("LEFT", cb, "RIGHT", 6, 0)
        t:SetWidth(W - 48)
        t:SetJustifyH("LEFT")
        t:SetText(text)
        cb:SetScript("OnClick", function(self)
            P.Cfg()[key] = self:GetChecked() and true or false
            Refresh()
            if key == "filter" and P.UpdatePanel then P.UpdatePanel() end
        end)
        controls[#controls + 1] = function() cb:SetChecked(P.Cfg()[key] and true or false) end
        y = y - 22
    end

    local function Edit(text, key, lo, hi, x, w)
        local t = S.Text(panel, 10, S.C.dim)
        t:SetPoint("TOPLEFT", x or 12, y)
        t:SetText(text)
        local e = S.EditBox(panel, 22)
        e:SetPoint("TOPLEFT", x or 12, y - 14)
        e:SetWidth(w or (W - 24))
        e:SetMaxLetters(5)
        local function Commit(self)
            P.SetNumber(key, self:GetText(), lo, hi)
            self:SetText(tostring(P.Cfg()[key] or ""))
            Refresh()
        end
        e:SetScript("OnEnterPressed", function(self) Commit(self) self:ClearFocus() end)
        e:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        e:HookScript("OnEditFocusLost", Commit)
        controls[#controls + 1] = function() e:SetText(tostring(P.Cfg()[key] or "")) end
        return e
    end

    Check(L("Включить фильтр"), "filter")
    y = y - 4
    Edit(L("Мин. рейтинг лидера"), "minScore", 0, 5000)
    y = y - 40
    Edit(L("Лучший ключ лидера от"), "bestMin", 0, 40, 12, 100)
    local saveY = y
    Edit(L("до"), "bestMax", 0, 40, 124, 100)
    y = saveY - 40
    local nt = S.Text(panel, 9, S.C.dim)
    nt:SetPoint("TOPLEFT", 12, y + 2)
    nt:SetWidth(W - 24)
    nt:SetJustifyH("LEFT")
    nt:SetText(L("Неподходящие группы затемняются. Названия групп игра от аддонов скрывает."))
    y = y - 26
    local cnt = S.Text(panel, 11, S.Accent())
    cnt:SetPoint("TOPLEFT", 12, y)
    P.UpdateCount = function()
        if not panel:IsShown() then return end
        local good, total = P.Count()
        cnt:SetText(string.format(L("Подходит групп: %d из %d"), good, total))
    end
    y = y - 20
    Check(L("Есть место под мою роль"), "needRole")
    Check(L("Нет моего класса в группе"), "noMyClass")
    y = y - 6

    local line = S.Text(panel, 11, S.C.dim)
    line:SetPoint("TOPLEFT", 12, y)
    line:SetText(L("Показывать в строке:"))
    y = y - 20
    Check(L("Строку с данными"), "rows")
    Check(L("Рейтинг лидера"), "showRating")
    Check(L("Лучший ключ лидера"), "showBest")
    Check(L("Сервер лидера"), "showRealm")
    Check(L("Классы группы"), "showClasses")

    y = y - 6
    local dh = S.Text(panel, 11, S.C.dim)
    dh:SetPoint("TOPLEFT", 12, y)
    dh:SetText(L("Подземелья (ничего не отмечено = все):"))
    y = y - 20
    local dungeonTop = y
    local dRows = {}
    local function DungeonRow(i)
        if dRows[i] then return dRows[i] end
        local cb = S.Check(panel)
        cb:SetPoint("TOPLEFT", 12, dungeonTop - (i - 1) * 21)
        local t = S.Text(panel, 11)
        t:SetPoint("LEFT", cb, "RIGHT", 6, 0)
        t:SetWidth(W - 48)
        t:SetJustifyH("LEFT")
        cb:SetScript("OnClick", function(self)
            local nm = self.dungeon
            if nm then P.Cfg().dungeons[nm] = self:GetChecked() and true or false end
            Refresh()
        end)
        dRows[i] = { cb = cb, text = t }
        return dRows[i]
    end
    local function SyncDungeons()
        local pool = P.Pool()
        local dung = P.Cfg().dungeons
        for i, name in ipairs(pool) do
            local r = DungeonRow(i)
            r.cb.dungeon = name
            r.cb:SetChecked(dung[name] and true or false)
            r.text:SetText(name)
            r.cb:Show() r.text:Show()
        end
        for i = #pool + 1, #dRows do dRows[i].cb:Hide() dRows[i].text:Hide() end
        panel:SetHeight(-dungeonTop + #pool * 21 + 50)
    end

    local reset = S.Button(panel, L("Сбросить фильтр"), W - 24, 24, 11)
    reset:SetPoint("BOTTOMLEFT", 12, 12)
    reset:SetScript("OnClick", function()
        local cfg = P.Cfg()
        cfg.minScore, cfg.bestMin, cfg.bestMax = 0, 0, 0
        cfg.needRole, cfg.noMyClass, cfg.dungeons = false, false, {}
        for _, fn in ipairs(controls) do fn() end
        SyncDungeons()
        Refresh()
    end)

    function panel:Sync() for _, fn in ipairs(controls) do fn() end SyncDungeons() end
    return panel
end

local function PlacePanel()
    local pnl = BuildPanel()
    if not pnl then return end
    pnl:ClearAllPoints()
    local anchor = PVEFrame or (LFGListFrame and LFGListFrame:GetParent()) or UIParent
    pnl:SetPoint("TOPLEFT", anchor, "TOPRIGHT", 4, 0)
    pnl:Sync()
    pnl:SetShown(P.Cfg().filter and true or false)
    P.UpdateCount()
end

-- Панель видна только при включённом фильтре; включить его можно на вкладке «Группы» в окне гайда.
function P.UpdatePanel()
    local sp = LFGListFrame and LFGListFrame.SearchPanel
    if P.Cfg().filter and sp and sp:IsShown() then PlacePanel()
    elseif panel then panel:Hide() end
end

local function HidePanel() if panel then panel:Hide() end end

local panelHooked
function HookPanel()
    if panelHooked then return end
    local sp = LFGListFrame and LFGListFrame.SearchPanel
    if not sp then return end
    panelHooked = true
    sp:HookScript("OnShow", Guard("panelShow", PlacePanel))
    sp:HookScript("OnHide", Guard("panelHide", HidePanel))
    if PVEFrame then PVEFrame:HookScript("OnHide", HidePanel) end
    if sp:IsShown() then PlacePanel() end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(_, event, name)
    if event == "PLAYER_LOGIN" then
        pcall(InstallHooks)
    elseif event == "ADDON_LOADED" and name == "Blizzard_GroupFinder" then
        pcall(InstallHooks)
    end
end)
