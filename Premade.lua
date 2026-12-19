-- GelbergGuide: «Группы». Поиск групп: допинформация в строке группы и свои фильтры.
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
        rows = true, showRating = true, showBest = true, showClasses = true, showKey = true, showRealm = true,
        filter = false, minScore = 0, keyMin = 0, keyMax = 0, needRole = false, noMyClass = false,
        wordsInc = "", wordsExc = "", useDungeons = false, bestMin = 0, bestMax = 0,
    }
    for k, v in pairs(def) do if c[k] == nil then c[k] = v end end
    if type(c.dungeons) ~= "table" then c.dungeons = {} end
    return c
end

function P.Toggle(key) local c = P.Cfg() c[key] = not c[key] end

local function ToNum(t, lo, hi)
    local n = tonumber((tostring(t or ""):gsub("%s", ""))) or 0
    n = math.floor(n)
    if n < lo then n = lo end
    if n > hi then n = hi end
    return n
end
function P.SetNumber(key, t, lo, hi) P.Cfg()[key] = ToNum(t, lo, hi) end
function P.SetWords(key, t) P.Cfg()[key] = tostring(t or ""):sub(1, 200) end

local function SplitWords(s)
    local list = {}
    for raw in tostring(s or ""):gmatch("[^,;]+") do
        local w = raw:lower():gsub("^%s+", ""):gsub("%s+$", "")
        if w ~= "" then list[#list + 1] = w end
    end
    return list
end

----------------------------------------------------------------------
-- Данные группы
----------------------------------------------------------------------
local function GetInfo(resultID)
    if not (C_LFGList and C_LFGList.GetSearchResultInfo) then return nil end
    local ok, info = pcall(C_LFGList.GetSearchResultInfo, resultID)
    if ok and type(info) == "table" then return info end
end

-- уровень ключа берём из названия группы: «+12», «12+», «key 12»
local function KeyFromName(name)
    name = plain(name)
    if type(name) ~= "string" then return nil end
    -- убираем цветовые коды и иконки, полноширинный плюс приводим к обычному
    local t = name:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|T.-|t", ""):gsub("\239\188\139", "+")
    local n = t:match("%+%s*(%d%d?)") or t:match("(%d%d?)%s*%+") or t:lower():match("key%s*(%d%d?)")
        or t:lower():match("ключ%s*(%d%d?)") or t:match("^%s*(%d%d?)%s*$")
    n = tonumber(n)
    if n and n >= 2 and n <= 40 then return n end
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
        local ok, role, class = pcall(C_LFGList.GetSearchResultMemberInfo, resultID, i)
        if ok and class and plain(class) then list[#list + 1] = { role = role, class = class } end
    end
    return list
end

local ROLE_ICON = { TANK = "T", HEALER = "H", DAMAGER = "D" }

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

local myRealm
local function MyRealm()
    if not myRealm then
        local ok, r = pcall(GetNormalizedRealmName)
        myRealm = (ok and r) or ""
    end
    return myRealm
end

local function Extra(resultID)
    local c = P.Cfg()
    local info = GetInfo(resultID)
    if not info then return nil end
    local parts = {}
    if c.showKey then
        local k = KeyFromName(info.name)
        if k then parts[#parts + 1] = "|cffffd100+" .. k .. "|r" end
    end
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
            local normal = realm:gsub("[%s%-']", "")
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
-- Строка группы в списке
----------------------------------------------------------------------
local function OnEntryUpdate(self)
    local c = P.Cfg()
    local fs = self.GGExtra
    local resultID = self.resultID
    local extra = c.rows and resultID and Extra(resultID) or nil
    if not extra then
        if fs then fs:SetText("") end
        return
    end
    if not fs then
        fs = self:CreateFontString(nil, "OVERLAY")
        fs:SetFont(STANDARD_TEXT_FONT, 11, "")
        fs:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 118, 7)
        fs:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", -8, 7)
        fs:SetJustifyH("LEFT")
        fs:SetWordWrap(false)
        self.GGExtra = fs
    end
    fs:SetText(extra)
end

----------------------------------------------------------------------
-- Фильтры
----------------------------------------------------------------------
local function MyRole()
    local spec = GetSpecialization and GetSpecialization()
    if spec and GetSpecializationRole then return GetSpecializationRole(spec) end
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

local function Passes(resultID, c, words, bad, role)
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
    if false and (c.keyMin > 0 or c.keyMax > 0) then
        local k = KeyFromName(info.name)
        if k then
            if c.keyMin > 0 and k < c.keyMin then return false end
            if c.keyMax > 0 and k > c.keyMax then return false end
        end
    end
    if c.needRole and role and C_LFGList.GetSearchResultMemberCounts then
        local ok, counts = pcall(C_LFGList.GetSearchResultMemberCounts, resultID)
        if ok and type(counts) == "table" then
            local rem = counts[role .. "_REMAINING"]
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
    if #words > 0 or #bad > 0 then
        local txt = ((plain(info.name) or "") .. " " .. (plain(info.comment) or "")):lower()
        for _, w in ipairs(bad) do
            if txt:find(w, 1, true) then return false end
        end
        if #words > 0 then
            local hit = false
            for _, w in ipairs(words) do
                if txt:find(w, 1, true) then hit = true break end
            end
            if not hit then return false end
        end
    end
    return true
end

local filtering
local function ApplyFilter(panel)
    local c = P.Cfg()
    if not c.filter or filtering then return end
    if not panel or type(panel.results) ~= "table" then return end
    local words, bad = SplitWords(c.wordsInc), SplitWords(c.wordsExc)
    local role = MyRole()
    local out = {}
    for _, id in ipairs(panel.results) do
        if Passes(id, c, words, bad, role) then out[#out + 1] = id end
    end
    if #out == #panel.results then return end
    panel.results = out
    panel.totalResults = #out
    filtering = true
    if LFGListSearchPanel_UpdateResults then pcall(LFGListSearchPanel_UpdateResults, panel) end
    filtering = false
end

function P.Available()
    return type(LFGListSearchEntry_Update) == "function" or type(LFGListSearchPanel_UpdateResultList) == "function"
end

function P.Refresh()
    local panel = LFGListFrame and LFGListFrame.SearchPanel
    if panel and panel:IsShown() then
        if LFGListSearchPanel_UpdateResultList then pcall(LFGListSearchPanel_UpdateResultList, panel) end
        if LFGListSearchPanel_UpdateResults then pcall(LFGListSearchPanel_UpdateResults, panel) end
    end
end

-- новый поиск (как кнопка обновления рядом со строкой поиска)
function P.Search()
    local panel = LFGListFrame and LFGListFrame.SearchPanel
    if not panel then return end
    if LFGListSearchPanel_DoSearch then
        pcall(LFGListSearchPanel_DoSearch, panel)
    elseif panel.RefreshButton and panel.RefreshButton.Click then
        pcall(panel.RefreshButton.Click, panel.RefreshButton)
    end
end


local hooked
local HookPanel
local function InstallHooks()
    pcall(HookPanel)
    if hooked then return end
    if type(LFGListSearchEntry_Update) == "function" then
        hooksecurefunc("LFGListSearchEntry_Update", Guard("row", OnEntryUpdate))
        hooked = true
    end
    if type(LFGListSearchPanel_UpdateResultList) == "function" then
        hooksecurefunc("LFGListSearchPanel_UpdateResultList", Guard("filter", ApplyFilter))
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
    local c = P.Cfg()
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

    local function Refresh() P.Refresh() P.Search() end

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
        end)
        controls[#controls + 1] = function() cb:SetChecked(P.Cfg()[key] and true or false) end
        y = y - 22
    end

    local function Edit(text, key, numeric, lo, hi, x, w)
        local t = S.Text(panel, 10, S.C.dim)
        t:SetPoint("TOPLEFT", x or 12, y)
        t:SetText(text)
        local e = S.EditBox(panel, 22)
        e:SetPoint("TOPLEFT", x or 12, y - 14)
        e:SetWidth(w or (W - 24))
        if numeric then e:SetMaxLetters(5) else e:SetMaxLetters(200) end
        local function Commit(self)
            if numeric then P.SetNumber(key, self:GetText(), lo, hi) else P.SetWords(key, self:GetText()) end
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
    Edit(L("Мин. рейтинг лидера"), "minScore", true, 0, 5000)
    y = y - 40
    Edit(L("Лучший ключ лидера от"), "bestMin", true, 0, 40, 12, 100)
    local saveY = y
    Edit(L("до"), "bestMax", true, 0, 40, 124, 100)
    y = saveY - 40
    local nt = S.Text(panel, 9, S.C.dim)
    nt:SetPoint("TOPLEFT", 12, y + 2)
    nt:SetWidth(W - 24)
    nt:SetJustifyH("LEFT")
    nt:SetText(L("Игра скрывает названия групп от аддонов: ключ и слова из названия фильтровать нельзя."))
    y = y - 24
    Check(L("Есть место под мою роль"), "needRole")
    Check(L("Нет моего класса в группе"), "noMyClass")
    y = y - 2
    Edit(L("Слова в названии (через запятую)"), "wordsInc", false)
    y = y - 40
    Edit(L("Скрывать со словами"), "wordsExc", false)
    y = y - 44

    local line = S.Text(panel, 11, S.C.dim)
    line:SetPoint("TOPLEFT", 12, y)
    line:SetText(L("Показывать в строке:"))
    y = y - 20
    Check(L("Строку с данными"), "rows")
    Check(L("Уровень ключа"), "showKey")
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
        panel:SetHeight(-dungeonTop + #pool * 21 + 82)
    end

    local apply = S.Button(panel, L("Обновить поиск"), W - 24, 24, 11)
    apply:SetPoint("BOTTOMLEFT", 12, 42)
    apply:SetScript("OnClick", function() P.Refresh() P.Search() end)

    local reset = S.Button(panel, L("Сбросить фильтр"), W - 24, 24, 11)
    reset:SetPoint("BOTTOMLEFT", 12, 12)
    reset:SetScript("OnClick", function()
        local cfg = P.Cfg()
        cfg.filter, cfg.minScore, cfg.keyMin, cfg.keyMax = false, 0, 0, 0
        cfg.bestMin, cfg.bestMax = 0, 0
        cfg.needRole, cfg.noMyClass, cfg.wordsInc, cfg.wordsExc = false, false, "", ""
        cfg.useDungeons, cfg.dungeons = false, {}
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
    pnl:Show()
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
