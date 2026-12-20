-- GelbergGuide: служебные инструменты.
-- /gg errors   журнал ошибок аддона (текст можно скопировать)
-- /gg debug    отчёт для сообщения об ошибке: версии, настройки, модули
-- /gg perf     память и время работы модулей
-- /gg export   строка настроек; /gg import  загрузить настройки из строки
-- Здесь же миграции сохранённых данных при смене формата.
local ADDON_NAME, ns = ...
local L = ns.L
local S = ns.Skin
local Safe = ns.Safe

local T = {}
ns.Tools = T

local function Meta(field)
    local f = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
    return f and f(ADDON_NAME, field) or "?"
end

----------------------------------------------------------------------
-- Журнал ошибок
----------------------------------------------------------------------
local errList = {}
local MAX_ERRORS = 30

local function Persist()
    if ns.db then ns.db.errors = errList end
end

local function AddError(text)
    text = tostring(text or "")
    if #text > 1500 then text = text:sub(1, 1500) end
    local stamp = date("%d.%m %H:%M")
    for _, e in ipairs(errList) do
        if e.text == text then
            e.count = (e.count or 1) + 1
            e.last = stamp
            Persist()
            return
        end
    end
    table.insert(errList, 1, { text = text, count = 1, last = stamp, ver = Meta("Version") })
    while #errList > MAX_ERRORS do table.remove(errList) end
    Persist()
end

function T.LogError(text) pcall(AddError, text) end

-- Перехват ошибок: пишем только те, что относятся к GelbergGuide, и отдаём дальше стандартному обработчику
do
    local prev = geterrorhandler and geterrorhandler()
    if seterrorhandler then
        seterrorhandler(function(msg, ...)
            pcall(function()
                local s = tostring(msg)
                if s:find("GelbergGuide", 1, true) then
                    local stack = debugstack and debugstack(3, 6, 0) or ""
                    AddError(s .. (stack ~= "" and ("\n" .. stack) or ""))
                end
            end)
            if prev then return prev(msg, ...) end
        end)
    end
end

----------------------------------------------------------------------
-- Окно с текстом, который можно скопировать
----------------------------------------------------------------------
local box

local function BuildBox()
    box = S.Panel(UIParent, S.C.bg, "GelbergGuideTextBox")
    box:SetSize(660, 440)
    box:SetFrameStrata("DIALOG")
    box:SetClampedToScreen(true)
    box:SetMovable(true)
    box:EnableMouse(true)
    box:RegisterForDrag("LeftButton")
    box:SetScript("OnDragStart", function(self) self:StartMoving() end)
    box:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    box:SetPoint("CENTER")
    box:Hide()
    table.insert(UISpecialFrames, "GelbergGuideTextBox")

    box.title = S.Text(box, 14, S.Accent())
    box.title:SetPoint("TOPLEFT", 12, -10)
    box.close = S.Close(box)
    box.close:SetPoint("TOPRIGHT", -6, -6)

    box.scroll = CreateFrame("ScrollFrame", "GelbergGuideTextBoxScroll", box, "UIPanelScrollFrameTemplate")
    box.scroll:SetPoint("TOPLEFT", 12, -40)
    box.scroll:SetPoint("BOTTOMRIGHT", -32, 46)
    box.edit = CreateFrame("EditBox", nil, box.scroll)
    box.edit:SetMultiLine(true)
    box.edit:SetAutoFocus(false)
    box.edit:SetFontObject(ChatFontNormal)
    box.edit:SetWidth(600)
    box.edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    box.scroll:SetScrollChild(box.edit)

    box.selectAll = S.Button(box, L("Выделить всё"), 130, 22, 11)
    box.selectAll:SetPoint("BOTTOMLEFT", 12, 12)
    box.selectAll:SetScript("OnClick", function() box.edit:SetFocus() box.edit:HighlightText() end)

    box.apply = S.Button(box, "", 180, 22, 11)
    box.apply:SetPoint("BOTTOMRIGHT", -12, 12)
    box.apply:SetScript("OnClick", function()
        if box.onApply then box.onApply(box.edit:GetText() or "") end
    end)

    box.note = S.Text(box, 10, S.C.dim)
    box.note:SetPoint("BOTTOMLEFT", box.selectAll, "BOTTOMRIGHT", 12, 4)
    box.note:SetWidth(300)
    box.note:SetJustifyH("LEFT")
end

local function ShowBox(title, text, note, applyLabel, onApply)
    if not box then BuildBox() end
    box.title:SetText(title)
    box.edit:SetText(text or "")
    box.edit:SetCursorPosition(0)
    box.note:SetText(note or "")
    box.onApply = onApply
    box.apply:SetShown(onApply ~= nil)
    if applyLabel then box.apply:SetLabel(applyLabel) end
    box:Show()
end

----------------------------------------------------------------------
-- /gg errors
----------------------------------------------------------------------
local function ShowErrors()
    if #errList == 0 then
        ns.Print(L("ошибок аддона нет"))
        return
    end
    local out = {}
    for i, e in ipairs(errList) do
        out[#out + 1] = ("#%d  x%d  %s  v%s"):format(i, e.count or 1, e.last or "", tostring(e.ver or "?"))
        out[#out + 1] = e.text
        out[#out + 1] = ""
    end
    ShowBox(L("Журнал ошибок GelbergGuide"), table.concat(out, "\n"), L("Скопируй текст и пришли разработчику"))
end

----------------------------------------------------------------------
-- /gg debug
----------------------------------------------------------------------
local function DataVersion()
    local newest, patch, y, m, d = nil, nil, 0, 0, 0
    for _, spec in pairs(ns.BASE or {}) do
        local dd, mm, yy = tostring(spec.updated or ""):match("^(%d+)%.(%d+)%.(%d+)$")
        if dd then
            dd, mm, yy = tonumber(dd), tonumber(mm), tonumber(yy)
            if yy * 10000 + mm * 100 + dd > y * 10000 + m * 100 + d then
                y, m, d, newest, patch = yy, mm, dd, spec.updated, spec.patch
            end
        end
    end
    return newest or "?", patch or "?"
end

local function DebugReport()
    local gv, gb, gd, gtoc = GetBuildInfo()
    local dUpdated, dPatch = DataVersion()
    local lines = {
        "GelbergGuide " .. tostring(Meta("Version")),
        ("Game: %s (build %s, %s), interface %s"):format(tostring(gv), tostring(gb), tostring(gd), tostring(gtoc)),
        "Client locale: " .. tostring(GetLocale()) .. ", addon language: " .. tostring(ns.lang),
        ("Guide data: updated %s, patch %s"):format(dUpdated, dPatch),
        "DB version: " .. tostring(ns.db and ns.db.dbVersion),
    }
    local feats = {}
    for k, v in pairs(Safe.Features()) do feats[#feats + 1] = k .. "=" .. (v and "yes" or "no") end
    table.sort(feats)
    lines[#lines + 1] = "Features: " .. table.concat(feats, ", ")
    local mods = {}
    for k, v in pairs(ns.Disabled) do if v then mods[#mods + 1] = k end end
    lines[#lines + 1] = "Disabled modules: " .. (#mods > 0 and table.concat(mods, ", ") or "none")
    lines[#lines + 1] = ("Meter: %s, windows: %s"):format(ns.Meter and ns.Meter.On and tostring(ns.Meter.On()) or "?", ns.Meter and ns.Meter.Count and tostring(ns.Meter.Count()) or "?")
    lines[#lines + 1] = "Errors logged: " .. #errList
    local okSpec, specID = pcall(function() return ns.GetPlayerSpecID and ns.GetPlayerSpecID() end)
    lines[#lines + 1] = "Spec ID: " .. tostring(okSpec and specID or "?")
    local others = {}
    for _, name in ipairs({ "GelbergKick", "GelbergPlates", "GelbergFPS" }) do
        local loaded = (C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded(name)) or (IsAddOnLoaded and IsAddOnLoaded(name))
        others[#others + 1] = name .. "=" .. (loaded and "loaded" or "no")
    end
    lines[#lines + 1] = "Other addons: " .. table.concat(others, ", ")
    return table.concat(lines, "\n")
end

----------------------------------------------------------------------
-- /gg perf
----------------------------------------------------------------------
local function PerfReport()
    local lines = {}
    local update = (C_AddOns and C_AddOns.UpdateAddOnMemoryUsage) or UpdateAddOnMemoryUsage
    local getMem = (C_AddOns and C_AddOns.GetAddOnMemoryUsage) or GetAddOnMemoryUsage
    local getCpu = (C_AddOns and C_AddOns.GetAddOnCPUUsage) or GetAddOnCPUUsage
    if update then pcall(update) end
    lines[#lines + 1] = L("Память:")
    for _, name in ipairs({ "GelbergGuide", "GelbergKick", "GelbergPlates", "GelbergFPS" }) do
        local loaded = (C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded(name)) or (IsAddOnLoaded and IsAddOnLoaded(name))
        if loaded and getMem then
            local ok, kb = pcall(getMem, name)
            if ok and type(kb) == "number" then lines[#lines + 1] = ("  %s: %.0f KB"):format(name, kb) end
        end
    end
    local profiling = GetCVar and GetCVar("scriptProfile") == "1"
    if profiling and getCpu then
        local ok, ms = pcall(getCpu, ADDON_NAME)
        if ok and type(ms) == "number" then lines[#lines + 1] = ("CPU GelbergGuide: %.0f ms %s"):format(ms, L("за сессию")) end
    else
        lines[#lines + 1] = L("CPU: чтобы видеть общую нагрузку, включи /console scriptProfile 1 и перезагрузи интерфейс (потом выключи).")
    end
    lines[#lines + 1] = ""
    lines[#lines + 1] = L("Время вызовов модулей (мс):")
    local names = {}
    for name in pairs(ns.Perf) do names[#names + 1] = name end
    table.sort(names, function(a, b) return (ns.Perf[a].total or 0) > (ns.Perf[b].total or 0) end)
    if #names == 0 then lines[#lines + 1] = "  " .. L("пока нет данных") end
    for _, name in ipairs(names) do
        local p = ns.Perf[name]
        lines[#lines + 1] = ("  %s: %d %s, %.2f %s, max %.2f, %s %d"):format(name, p.calls, L("вызовов"),
            p.total / math.max(p.calls, 1), L("в среднем"), p.max, L("ошибок"), p.errors)
    end
    return table.concat(lines, "\n")
end

----------------------------------------------------------------------
-- Экспорт и импорт настроек
----------------------------------------------------------------------
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local function Enc64(data)
    local out = {}
    for i = 1, #data, 3 do
        local a, b, c = data:byte(i, i + 2)
        local n = a * 65536 + (b or 0) * 256 + (c or 0)
        local c1 = math.floor(n / 262144) % 64
        local c2 = math.floor(n / 4096) % 64
        local c3 = math.floor(n / 64) % 64
        local c4 = n % 64
        out[#out + 1] = B64:sub(c1 + 1, c1 + 1) .. B64:sub(c2 + 1, c2 + 1)
            .. (b and B64:sub(c3 + 1, c3 + 1) or "=") .. (c and B64:sub(c4 + 1, c4 + 1) or "=")
    end
    return table.concat(out)
end

local DEC = {}
for i = 1, #B64 do DEC[B64:byte(i)] = i - 1 end

local function Dec64(s)
    local out = {}
    for i = 1, #s, 4 do
        local c1, c2, c3, c4 = s:byte(i, i + 3)
        local v1, v2 = DEC[c1], DEC[c2]
        if not v1 or not v2 then return nil end
        local v3, v4 = c3 and DEC[c3], c4 and DEC[c4]
        local n = v1 * 262144 + v2 * 4096 + (v3 or 0) * 64 + (v4 or 0)
        out[#out + 1] = string.char(math.floor(n / 65536) % 256)
        if v3 then out[#out + 1] = string.char(math.floor(n / 256) % 256) end
        if v4 then out[#out + 1] = string.char(n % 256) end
    end
    return table.concat(out)
end

local function Checksum(s)
    local h = 0
    for i = 1, #s do h = (h * 31 + s:byte(i)) % 4294967296 end
    return ("%08x"):format(h)
end

local function Ser(v, out, depth)
    local t = type(v)
    if t == "boolean" then out[#out + 1] = v and "T" or "F"
    elseif t == "number" then
        if v ~= v or v == math.huge or v == -math.huge then out[#out + 1] = "n0;" else out[#out + 1] = "n" .. ("%.17g"):format(v) .. ";" end
    elseif t == "string" then out[#out + 1] = "s" .. #v .. ":" .. v
    elseif t == "table" then
        if depth > 8 then error("too deep") end
        out[#out + 1] = "{"
        for k, x in pairs(v) do
            local tk, tx = type(k), type(x)
            if (tk == "string" or tk == "number") and (tx == "boolean" or tx == "number" or tx == "string" or tx == "table") then
                Ser(k, out, depth + 1)
                Ser(x, out, depth + 1)
            end
        end
        out[#out + 1] = "}"
    else error("bad type") end
end

local function Parse(s, i, depth)
    if depth > 9 then error("too deep") end
    local c = s:sub(i, i)
    if c == "T" then return true, i + 1 end
    if c == "F" then return false, i + 1 end
    if c == "n" then
        local j = s:find(";", i, true)
        local n = j and tonumber(s:sub(i + 1, j - 1))
        if not n then error("bad number") end
        return n, j + 1
    end
    if c == "s" then
        local j = s:find(":", i, true)
        local len = j and tonumber(s:sub(i + 1, j - 1))
        if not len or len < 0 or len > 100000 then error("bad string") end
        local str = s:sub(j + 1, j + len)
        if #str ~= len then error("short string") end
        return str, j + len + 1
    end
    if c == "{" then
        local t, k, v = {}
        i = i + 1
        while s:sub(i, i) ~= "}" do
            if i > #s then error("unterminated") end
            k, i = Parse(s, i, depth + 1)
            if type(k) ~= "string" and type(k) ~= "number" then error("bad key") end
            v, i = Parse(s, i, depth + 1)
            t[k] = v
        end
        return t, i + 1
    end
    error("bad data")
end

local SKIP = { errors = true, backup = true, alts = true, custom = true }

function T.Export()
    local copy = {}
    for k, v in pairs(ns.db) do if not SKIP[k] then copy[k] = v end end
    local out = {}
    Ser(copy, out, 0)
    local raw = table.concat(out)
    return "GG1:" .. Checksum(raw) .. ":" .. Enc64(raw)
end

function T.Import(text)
    text = (text or ""):gsub("%s+", "")
    if #text > 90000 then return false, L("строка слишком длинная") end
    local sum, body = text:match("^GG1:(%x+):(.+)$")
    if not sum then return false, L("это не строка настроек GelbergGuide") end
    local raw = Dec64(body)
    if not raw or Checksum(raw) ~= sum then return false, L("строка повреждена: скопируй её целиком") end
    local ok, data = pcall(function() local v = Parse(raw, 1, 0) return v end)
    if not ok or type(data) ~= "table" then return false, L("не удалось прочитать строку") end
    local applied = 0
    for k, v in pairs(data) do
        if type(k) == "string" and not SKIP[k] and k ~= "dbVersion" then
            local cur = ns.db[k]
            if cur == nil or type(cur) == type(v) then
                ns.db[k] = v
                applied = applied + 1
            end
        end
    end
    return true, applied
end

----------------------------------------------------------------------
-- Миграции сохранённых данных
----------------------------------------------------------------------
local CURRENT_DB = 1
-- [n] = функция, которая приводит данные версии n-1 к версии n. Новые версии добавляем сюда.
local MIGRATIONS = {
    [1] = function(db) end,   -- базовая версия: вводим счётчик версии
}

local function DeepCopy(v, depth)
    if type(v) ~= "table" or (depth or 0) > 8 then return v end
    local t = {}
    for k, x in pairs(v) do t[k] = DeepCopy(x, (depth or 0) + 1) end
    return t
end

function T.Migrate()
    local db = ns.db
    if not db then return end
    local v = db.dbVersion or 0
    if v >= CURRENT_DB then return end
    if v > 0 then
        -- запасная копия на случай, если новая версия данных окажется неудачной
        local snap = {}
        for k, x in pairs(db) do if k ~= "backup" and k ~= "errors" then snap[k] = DeepCopy(x) end end
        db.backup = { version = v, time = date("%d.%m.%Y %H:%M"), data = snap }
    end
    for n = v + 1, CURRENT_DB do
        local f = MIGRATIONS[n]
        if f then
            local ok, err = pcall(f, db)
            if not ok then T.LogError("migration " .. n .. ": " .. tostring(err)) end
        end
    end
    db.dbVersion = CURRENT_DB
end

----------------------------------------------------------------------
-- Запуск и команды
----------------------------------------------------------------------
function T.Init()
    -- подхватываем сохранённый журнал ошибок
    local saved = ns.db and ns.db.errors
    if type(saved) == "table" then
        local merged = {}
        for _, e in ipairs(errList) do merged[#merged + 1] = e end
        for _, e in ipairs(saved) do
            local dup = false
            for _, m in ipairs(merged) do if m.text == e.text then dup = true break end end
            if not dup and type(e) == "table" and e.text then merged[#merged + 1] = e end
        end
        while #merged > MAX_ERRORS do table.remove(merged) end
        errList = merged
    end
    Persist()
    T.Migrate()
    -- защита вызовов: ошибка в одном окне не ломает остальное и попадает в журнал
    Safe.GuardModule("Detail", ns.Detail, { "Open", "Refresh" })
    Safe.GuardModule("Compare", ns.Compare, { "Toggle", "Show", "Update" })
    Safe.GuardModule("Hints", ns.Hints, { "Show" })
end

function T.Command(cmd, msg)
    if cmd == "errors" then
        local arg = (msg or ""):lower():match("^%S+%s+(%S+)")
        if arg == "clear" then
            errList = {}
            Persist()
            ns.Print(L("журнал ошибок очищен"))
        else
            ShowErrors()
        end
        return true
    elseif cmd == "debug" then
        ShowBox(L("Отчёт GelbergGuide"), DebugReport(), L("Скопируй и пришли вместе с описанием ошибки"))
        return true
    elseif cmd == "perf" then
        ShowBox(L("Нагрузка GelbergGuide"), PerfReport(), "")
        return true
    elseif cmd == "export" then
        ShowBox(L("Экспорт настроек"), T.Export(), L("Скопируй строку целиком и сохрани или отправь"))
        return true
    elseif cmd == "import" then
        ShowBox(L("Импорт настроек"), "", L("Вставь строку настроек (Ctrl+V) и нажми кнопку"), L("Импортировать"), function(text)
            local ok, res = T.Import(text)
            if ok then
                ns.Print(L("настройки загружены, параметров: ") .. res .. ". " .. L("Введи /reload, чтобы применить."))
                if box then box:Hide() end
            else
                ns.Print("|cffff6060" .. tostring(res) .. "|r")
            end
        end)
        return true
    elseif cmd == "help" then
        ns.Print("/gg errors | debug | perf | export | import | meter | hint | rot | ready | simc | lang | minimap")
        return true
    end
    return false
end
