-- GelbergGuide: безопасная работа с «закрытыми» значениями Midnight и защита вызовов.
-- В бою игра прячет часть чисел и строк (secret). Любое сравнение или арифметика с ними даёт ошибку.
-- Все такие операции делаем только через этот модуль, а не руками в каждом файле.
local ADDON_NAME, ns = ...

local Safe = {}
ns.Safe = Safe

-- закрыто ли значение игрой
function Safe.IsSecret(v)
    if issecretvalue then
        local ok, r = pcall(issecretvalue, v)
        return ok and r == true
    end
    return false
end

-- значение есть и не закрыто
function Safe.Plain(v)
    return v ~= nil and not Safe.IsSecret(v)
end

function Safe.Num(v, default)
    if type(v) == "number" and not Safe.IsSecret(v) then return v end
    return default
end

function Safe.Str(v, default)
    if type(v) == "string" and not Safe.IsSecret(v) then return v end
    return default
end

-- сравнение на равенство: любое из значений может быть закрыто
function Safe.Same(a, b)
    if a == nil or b == nil then return false end
    local ok, eq = pcall(function() return a == b end)
    return ok and eq == true
end

-- нижний регистр с учётом кириллицы (обычный lower меняет только латиницу)
function ns.Lower(s)
    s = s:lower()
    s = s:gsub("\208([\144-\159])", function(c) return "\208" .. string.char(c:byte() + 32) end)
    s = s:gsub("\208([\160-\175])", function(c) return "\209" .. string.char(c:byte() - 32) end)
    s = s:gsub("\208\129", "\209\145")
    return s
end

-- Старые глобальные функции Blizzard держит временно, поэтому сначала берём новые
local CSI, CSB = C_SpecializationInfo or {}, C_SpellBook or {}
ns.API = {
    GetSpecialization = CSI.GetSpecialization or GetSpecialization,
    GetSpecializationInfo = CSI.GetSpecializationInfo or GetSpecializationInfo,
    GetNumSpecializationsForClassID = CSI.GetNumSpecializationsForClassID or GetNumSpecializationsForClassID,
    IsPlayerSpell = CSB.IsSpellKnown or IsPlayerSpell,
    IsSpellInBook = CSB.IsSpellInSpellBook or IsSpellKnown,
    AddMessageEventFilter = (ChatFrameUtil and ChatFrameUtil.AddMessageEventFilter) or ChatFrame_AddMessageEventFilter,
}

-- вызов без риска: возвращает true и результаты или false и текст ошибки
function Safe.Call(fn, ...)
    if type(fn) ~= "function" then return false, "not a function" end
    return pcall(fn, ...)
end

----------------------------------------------------------------------
-- Защита модулей
----------------------------------------------------------------------
ns.Disabled = {}      -- [имя модуля] = true, если модуль отключён из-за частых ошибок
ns.Perf = {}          -- [имя] = { calls, total (мс), max (мс), errors }
local fails = {}      -- [имя] = { время ошибок }
local MAX_FAILS, WINDOW = 5, 60

local function Record(name, elapsed, failed)
    local p = ns.Perf[name]
    if not p then p = { calls = 0, total = 0, max = 0, errors = 0 } ns.Perf[name] = p end
    p.calls = p.calls + 1
    p.total = p.total + elapsed
    if elapsed > p.max then p.max = elapsed end
    if failed then p.errors = p.errors + 1 end
end

-- Оборачивает функцию: ошибка не ломает остальное, записывается в журнал, время замеряется.
-- Если за минуту больше пяти ошибок, модуль отключается до перезагрузки интерфейса.
function Safe.Guard(name, fn)
    return function(...)
        if ns.Disabled[name] then return end
        local t0 = debugprofilestop and debugprofilestop() or 0
        local res = { pcall(fn, ...) }
        local dt = (debugprofilestop and debugprofilestop() or 0) - t0
        local ok = res[1]
        Record(name, dt, not ok)
        if not ok then
            if ns.Tools and ns.Tools.LogError then ns.Tools.LogError(name .. ": " .. tostring(res[2])) end
            local now = GetTime and GetTime() or 0
            local list = fails[name] or {}
            fails[name] = list
            list[#list + 1] = now
            for i = #list, 1, -1 do
                if now - list[i] > WINDOW then table.remove(list, i) end
            end
            if #list >= MAX_FAILS then
                ns.Disabled[name] = true
                if ns.Print then
                    ns.Print(("|cffff6060%s: отключён до перезагрузки из-за частых ошибок.|r /gg errors"):format(name))
                end
            end
            return
        end
        return unpack(res, 2)
    end
end

-- Оборачивает перечисленные функции модуля (ns.Detail и т.п.)
function Safe.GuardModule(name, mod, keys)
    if type(mod) ~= "table" then return end
    for _, k in ipairs(keys) do
        if type(mod[k]) == "function" and not (ns.GuardedFns and ns.GuardedFns[mod[k]]) then
            local g = Safe.Guard(name .. "." .. k, mod[k])
            ns.GuardedFns = ns.GuardedFns or setmetatable({}, { __mode = "k" })
            ns.GuardedFns[g] = true
            mod[k] = g
        end
    end
end

-- Какие возможности игры доступны в этой версии
function Safe.Features()
    return {
        meter = (C_DamageMeter and C_DamageMeter.GetCombatSessionFromType) and true or false,
        assistedCombat = (C_AssistedCombat and C_AssistedCombat.GetNextCastSpell) and true or false,
        encounterTimeline = (C_EncounterTimeline and true) or false,
        adventureGuide = (EJ_SelectInstance and true) or false,
        mythicPlus = (C_MythicPlus and true) or false,
    }
end
