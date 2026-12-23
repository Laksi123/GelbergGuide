-- GelbergGuide: окно гайда (свой тёмный стиль)
local ADDON_NAME, ns = ...
local L = ns.L
local S = ns.Skin

local W, H = 540, 660
local TAB_W = 118
local LEFT = 14 + TAB_W + 12
local CW = W - LEFT - 26          -- ширина области содержимого

local frame, scroll, content
local state = { spec = nil, tab = "guide", edit = false }
local activeInput

local TABS = {
    { key = "guide", text = "Гайд", group = "ГАЙД" },
    { key = "enchants", text = "Чары и камни" },
    { key = "consumables", text = "Расходники" },
    { key = "trinkets", text = "Аксессуары" },
    { key = "crafts", text = "Крафт" },
    { key = "bis", text = "BiS" },
    { key = "analysis", text = "Анализ", group = "ПЕРСОНАЖ" },
    { key = "vault", text = "Хранилище" },
    { key = "ready", text = "Готов к ключу" },
    { key = "alts", text = "Персонажи" },
    { key = "meter", text = "Счётчик", group = "ИНСТРУМЕНТЫ" },
    { key = "premade", text = "Группы" },
    { key = "useful", text = "Полезно" },
}
ns.RegisterLocalize(TABS)
-- вкладки, которые не зависят от выбранной специализации
local NO_SPEC = { analysis = true, vault = true, ready = true, alts = true, meter = true, useful = true, premade = true }

local INV_SLOT = {
    HEAD = { 1 }, NECK = { 2 }, SHOULDER = { 3 }, BACK = { 15 }, CHEST = { 5 },
    WRIST = { 9 }, HANDS = { 10 }, WAIST = { 6 }, LEGS = { 7 }, FEET = { 8 },
    FINGER1 = { 11, 12 }, FINGER2 = { 11, 12 }, TRINKET1 = { 13, 14 }, TRINKET2 = { 13, 14 },
    MAINHAND = { 16 }, OFFHAND = { 17 },
}

local INVTYPE_SLOT = {
    [1] = "HEAD", [2] = "NECK", [3] = "SHOULDER", [5] = "CHEST", [20] = "CHEST",
    [6] = "WAIST", [7] = "LEGS", [8] = "FEET", [9] = "WRIST", [10] = "HANDS",
    [11] = "FINGER", [12] = "TRINKET", [16] = "BACK",
    [13] = "WEAPON", [17] = "MAINHAND", [21] = "MAINHAND", [15] = "MAINHAND",
    [14] = "OFFHAND", [22] = "OFFHAND", [23] = "OFFHAND",
}

----------------------------------------------------------------------
-- Помощники
----------------------------------------------------------------------
local function ClassColor(classFile)
    local c = classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[classFile]
    if c then return c.r, c.g, c.b end
    return 1, 1, 1
end

local function Tokens(text)
    return (text:gsub("{s:(%d+)|([^}]*)}", function(id, fallback)
        id = tonumber(id)
        local name = C_Spell and C_Spell.GetSpellName and C_Spell.GetSpellName(id)
        if not name then return fallback end
        -- язык аддона не совпадает с языком клиента: имя спелла берём из текста гайда
        if ns.lang == "en" and GetLocale() == "ruRU" then name = fallback end
        local icon = C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(id)
        return (icon and ("|T" .. icon .. ":14:14:0:0|t ") or "") .. "|cff71d5ff" .. name .. "|r"
    end))
end

local renderQueued = false
local function RequestRender()
    if renderQueued then return end
    renderQueued = true
    C_Timer.After(0.15, function()
        renderQueued = false
        ns.Render()
    end)
end

local function InsertLink(link)
    if not link then return end
    if ChatFrameUtil and ChatFrameUtil.InsertLink then
        if ChatFrameUtil.InsertLink(link) then return end
    end
    if ChatEdit_InsertLink then ChatEdit_InsertLink(link) end
end

local function IsEquipped(slot, id)
    if not id then return false end
    for _, invSlot in ipairs(INV_SLOT[slot] or {}) do
        if GetInventoryItemID("player", invSlot) == id then return true end
    end
    return false
end

local function Divider(parent, x1, y1, x2)
    local t = parent:CreateTexture(nil, "ARTWORK")
    t:SetColorTexture(1, 1, 1, 0.06)
    t:SetHeight(1)
    t:SetPoint("TOPLEFT", x1, y1)
    t:SetPoint("TOPRIGHT", x2, y1)
    return t
end

----------------------------------------------------------------------
-- Строки содержимого
----------------------------------------------------------------------
local pools = {}
local y = 0

local function Acquire(kind, create)
    local p = pools[kind]
    if not p then
        p = { list = {}, used = 0 }
        pools[kind] = p
    end
    p.used = p.used + 1
    local row = p.list[p.used]
    if not row then
        row = create()
        p.list[p.used] = row
    end
    row:ClearAllPoints()
    row:Show()
    return row
end

local function ReleaseAll()
    for _, p in pairs(pools) do
        for _, row in ipairs(p.list) do
            row:Hide()
            if row.box then row.box:ClearFocus() end
        end
        p.used = 0
    end
    y = 0
    activeInput = nil
end

local function Place(row, height, indent)
    row:SetPoint("TOPLEFT", content, "TOPLEFT", indent or 0, y)
    row:SetWidth(CW - (indent or 0))
    row:SetHeight(height)
    y = y - height
end

local function Gap(n) y = y - (n or 6) end

local function Header(key, text)
    local row = Acquire("header", function()
        local b = CreateFrame("Button", nil, content)
        b.sign = S.Text(b, 12, S.C.dim)
        b.sign:SetPoint("LEFT", 2, 0)
        b.text = S.Text(b, 13)
        b.text:SetPoint("LEFT", 18, 0)
        b.line = b:CreateTexture(nil, "ARTWORK")
        b.line:SetHeight(1)
        b.line:SetPoint("BOTTOMLEFT", 0, 0)
        b.line:SetPoint("BOTTOMRIGHT", 0, 0)
        b:SetScript("OnEnter", function(self) self.text:SetTextColor(1, 1, 1) end)
        b:SetScript("OnLeave", function(self)
            local a = S.Accent()
            self.text:SetTextColor(a[1], a[2], a[3])
        end)
        return b
    end)
    local a = S.Accent()
    row.text:SetTextColor(a[1], a[2], a[3])
    row.line:SetColorTexture(a[1], a[2], a[3], 0.25)
    local collapsed = key and ns.char.collapsed[key]
    row.sign:SetText(key and (collapsed and "+" or "-") or "")
    row.text:SetText(text)
    row:SetScript("OnClick", function()
        if not key then return end
        ns.char.collapsed[key] = not ns.char.collapsed[key] or nil
        ns.Render()
    end)
    Gap(4)
    Place(row, 22)
    Gap(6)
    return not collapsed
end

local function Text(text, color, indent, size)
    local row = Acquire("text" .. (size or 12), function()
        local f = CreateFrame("Frame", nil, content)
        f.fs = S.Text(f, size or 12)
        f.fs:SetPoint("TOPLEFT")
        f.fs:SetWordWrap(true)
        f.fs:SetSpacing(2)
        return f
    end)
    indent = indent or 0
    local c = color or S.C.text
    row.fs:SetWidth(CW - indent - 4)
    row.fs:SetText(text)
    row.fs:SetTextColor(c[1], c[2], c[3])
    Place(row, row.fs:GetStringHeight() + 5, indent)
end

local function Note(text) Text(text, S.C.dim, 0, 11) end

-- Подсказки предметов из базы показывали базовый уровень (219, 108, 59). Для рядов снаряжения
-- строим ссылку с кодами бонусов: контекст «Эпохальный ключ» + максимум дорожки «Миф» (ур. 341).
-- Коды и уровни взяты с Wowhead (подсказки предметов, сезон 2); в новом сезоне меняются здесь.
ns.SEASON_BONUS = ns.SEASON_BONUS or "13440:12856"
ns.SEASON_ILVL = ns.SEASON_ILVL or 341

-- Ремесленные предметы: в базе у них стоит уровень 44, а настоящий зависит от материалов.
-- Максимум по руководствам сезона 2: Искра приливов + 80 Мистических гербов «Миф», высокое качество.
ns.CRAFT_ILVL = ns.CRAFT_ILVL or 331

local function OverrideItemLevel(tip, n)
    if not (ITEM_LEVEL and n) then return end
    local pat = "^" .. ITEM_LEVEL:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"):gsub("%%%%d", "%%d+") .. "$"
    for i = 2, 6 do
        local fs = _G[tip:GetName() .. "TextLeft" .. i]
        local t = fs and fs:GetText()
        if t and t:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):find(pat) then
            fs:SetText((ITEM_LEVEL:gsub("%%d", tostring(n))))
            return
        end
    end
end

local function ItemRow(id, label, onRemove, equipSlot, extra, link, tipLines, forceQuality, ilvlOverride)
    local seasonShown = false
    if id and not link and forceQuality then
        link = ("item:%d:0:0:0:0:0:0:0:90:0:0:0:2:%s"):format(id, ns.SEASON_BONUS)
        seasonShown = true
    end
    local row = Acquire("item", function()
        local b = CreateFrame("Button", nil, content)
        b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        b.hover = b:CreateTexture(nil, "HIGHLIGHT")
        b.hover:SetAllPoints()
        b.hover:SetColorTexture(1, 1, 1, 0.05)
        b.label = S.Text(b, 11, S.C.dim)
        b.label:SetPoint("LEFT", 2, 0)
        b.label:SetWidth(86)
        b.label:SetWordWrap(false)
        b.iconBorder = b:CreateTexture(nil, "BACKGROUND")
        b.iconBorder:SetSize(24, 24)
        b.iconBorder:SetPoint("LEFT", 90, 0)
        b.iconBorder:SetColorTexture(0, 0, 0, 1)
        b.icon = b:CreateTexture(nil, "ARTWORK")
        b.icon:SetSize(22, 22)
        b.icon:SetPoint("CENTER", b.iconBorder)
        b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        b.name = S.Text(b, 12)
        b.name:SetWordWrap(false)
        b.extra = S.Text(b, 10, S.C.dim)
        b.extra:SetWordWrap(false)
        b.check = b:CreateTexture(nil, "OVERLAY")
        b.check:SetSize(14, 14)
        b.check:SetPoint("RIGHT", -2, 0)
        b.check:SetTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
        return b
    end)
    row.label:SetText(label or "")
    row.check:SetShown(equipSlot ~= nil and IsEquipped(equipSlot, id))

    row.name:ClearAllPoints()
    row.extra:ClearAllPoints()
    if extra and extra ~= "" then
        row.name:SetPoint("TOPLEFT", row.iconBorder, "TOPRIGHT", 8, 1)
        row.extra:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -1)
        row.extra:SetPoint("RIGHT", -20, 0)
        row.extra:SetText(extra)
        row.extra:Show()
    else
        row.name:SetPoint("LEFT", row.iconBorder, "RIGHT", 8, 0)
        row.extra:Hide()
    end
    row.name:SetPoint("RIGHT", -20, 0)

    if not id then
        row.icon:SetTexture("Interface\\PaperDoll\\UI-Backpack-EmptySlot")
        row.name:SetText(L("|cff606066— не выбрано —|r"))
    else
        local icon = C_Item.GetItemIconByID and C_Item.GetItemIconByID(id)
        row.icon:SetTexture(icon or 134400)
        local name = C_Item.GetItemNameByID and C_Item.GetItemNameByID(id)
        if name then
            -- предметы сезона из ключей, рейда и BiS эпические; базовое качество в базе у них часто «редкое»
            local q = forceQuality or (C_Item.GetItemQualityByID and C_Item.GetItemQualityByID(id))
            local hex = q and ITEM_QUALITY_COLORS and ITEM_QUALITY_COLORS[q] and ITEM_QUALITY_COLORS[q].hex or "|cffffffff"
            row.name:SetText(hex .. name .. "|r")
        else
            row.name:SetText(L("|cff808080Загрузка...|r"))
            if Item and Item.CreateFromItemID then
                Item:CreateFromItemID(id):ContinueOnItemLoad(RequestRender)
            end
        end
    end

    row:SetScript("OnEnter", function(self)
        if not id then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if link then GameTooltip:SetHyperlink(link) else GameTooltip:SetItemByID(id) end
        if ilvlOverride then pcall(OverrideItemLevel, GameTooltip, ilvlOverride) end
        if tipLines then
            GameTooltip:AddLine(" ")
            for _, l in ipairs(tipLines) do GameTooltip:AddLine(l, 0.8, 0.8, 0.85, true) end
        end
        if seasonShown then
            GameTooltip:AddLine(L("Показан максимальный уровень дорожки «Миф»: ") .. ns.SEASON_ILVL, 0.6, 0.8, 1, true)
        end
        if state.edit and onRemove then GameTooltip:AddLine(L("Правый клик — убрать"), 1, 0.4, 0.4) end
        GameTooltip:AddLine(L("Shift+клик — ссылка в чат"), 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", function() GameTooltip:Hide() end)
    row:SetScript("OnClick", function(_, button)
        if not id then return end
        if button == "RightButton" and state.edit and onRemove then
            onRemove()
            return
        end
        if IsModifiedClick and IsModifiedClick("CHATLINK") then
            local _, itemLink = C_Item.GetItemInfo(id)
            InsertLink(link or itemLink)
        end
    end)
    Place(row, 30)
end

local function Input(hint, onSubmit, initial)
    local row = Acquire("input", function()
        local f = CreateFrame("Frame", nil, content)
        f.hint = S.Text(f, 11, S.C.dim)
        f.hint:SetPoint("TOPLEFT", 0, 0)
        f.box = S.EditBox(f, 22)
        f.box:SetPoint("TOPLEFT", 0, -16)
        f.box:SetPoint("TOPRIGHT", 0, -16)
        f.box:SetMaxLetters(20000)
        f.box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        f.box:HookScript("OnEditFocusGained", function(self) activeInput = self end)
        return f
    end)
    row.hint:SetWidth(CW)
    row.hint:SetText(hint)
    row.box:SetText(initial or "")
    row.box:SetScript("OnEnterPressed", function(self)
        local t = self:GetText()
        self:ClearFocus()
        onSubmit(t)
    end)
    Place(row, 42)
    Gap(4)
end

local function Copy(str)
    local row = Acquire("copy", function()
        local f = CreateFrame("Frame", nil, content)
        f.box = S.EditBox(f, 22)
        f.box:SetPoint("TOPLEFT")
        f.box:SetPoint("TOPRIGHT")
        f.box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
        f.box:HookScript("OnEditFocusGained", function(self) self:HighlightText() end)
        f.hint = S.Text(f, 10, S.C.dim)
        f.hint:SetPoint("TOPLEFT", 0, -25)
        f.hint:SetText(L("Кликни, нажми Ctrl+C и вставь в окне талантов через «Импорт»"))
        return f
    end)
    row.box:SetText(str or "")
    row.box:SetCursorPosition(0)
    row.box:SetScript("OnTextChanged", function(self, userInput)
        if userInput then
            self:SetText(str or "")
            self:HighlightText()
        end
    end)
    Place(row, 40)
end

local function SmallButton(text, onClick, width)
    local row = Acquire("button", function()
        local f = CreateFrame("Frame", nil, content)
        f.b = S.Button(f, "", 120, 22, 11)
        f.b:SetPoint("TOPLEFT")
        return f
    end)
    row.b:SetWidth(width or 120)
    row.b:SetLabel(text)
    row.b:SetScript("OnClick", onClick)
    Place(row, 22)
    Gap(4)
end

-- строка характеристики с полоской и отметкой цели
local function StatRow(name, value, ev)
    local row = Acquire("stat", function()
        local f = CreateFrame("Frame", nil, content)
        f.name = S.Text(f, 12)
        f.name:SetPoint("TOPLEFT", 0, 0)
        f.value = S.Text(f, 12)
        f.value:SetPoint("TOPRIGHT", -64, 0)
        f.value:SetJustifyH("RIGHT")
        f.tag = S.Text(f, 11)
        f.tag:SetPoint("TOPRIGHT", 0, 0)
        f.tag:SetJustifyH("RIGHT")
        f.bar = S.Bar(f, 5)
        f.bar:SetPoint("TOPLEFT", 0, -18)
        f.bar:SetPoint("TOPRIGHT", 0, -18)
        return f
    end)
    row.name:SetText(name)
    if value then
        row.value:SetText(string.format("%.1f%%", value) .. (ev and (L("  |cff808088цель ") .. ev.target .. "%|r") or ""))
    else
        row.value:SetText("—")
    end
    if ev then
        row.tag:SetText(ev.text)
        row.tag:SetTextColor(ev.color[1], ev.color[2], ev.color[3])
    else
        row.tag:SetText("")
    end
    Place(row, 30)
    local scaleMax = ev and ev.target * 1.6 or 100
    row.bar:Set((value or 0) / scaleMax, ev and ev.color or S.Accent(), ev and (ev.target / scaleMax) or nil, CW)
end

-- строка варианта анализа с полоской оценки
local function ScoreRow(rank, title, kind, score, maxScore, highlight, onClick)
    local row = Acquire("score", function()
        local f = CreateFrame("Button", nil, content)
        f.hover = f:CreateTexture(nil, "HIGHLIGHT")
        f.hover:SetAllPoints()
        f.hover:SetColorTexture(1, 1, 1, 0.06)
        f.rank = S.Text(f, 12, S.C.dim)
        f.rank:SetPoint("TOPLEFT", 0, 0)
        f.title = S.Text(f, 12)
        f.title:SetPoint("TOPLEFT", 22, 0)
        f.title:SetPoint("RIGHT", -64, 0)
        f.title:SetWordWrap(false)
        f.kind = S.Text(f, 10, S.C.dim)
        f.kind:SetPoint("TOPRIGHT", 0, -1)
        f.kind:SetJustifyH("RIGHT")
        f.bar = S.Bar(f, 4)
        f.bar:SetPoint("TOPLEFT", 22, -18)
        f.bar:SetPoint("TOPRIGHT", 0, -18)
        return f
    end)
    row.rank:SetText(rank .. ".")
    row.title:SetText(title)
    local c = highlight and S.Accent() or S.C.text
    row.title:SetTextColor(c[1], c[2], c[3])
    row.kind:SetText(L(kind))
    row:SetScript("OnClick", onClick)
    Place(row, 28)
    row.bar:Set(maxScore > 0 and score / maxScore or 0, highlight and S.Accent() or { 0.5, 0.5, 0.55 }, nil, CW - 22)
end

local function ParseItemInput(t)
    return ns.ParseItemID(t), t:match("=%s*(.-)%s*$")
end

----------------------------------------------------------------------
-- Вкладки
----------------------------------------------------------------------
local BUILD = {}

function BUILD.guide(spec, ctx)
    local ctxText = ns.CONTEXT_TEXT[ctx]
    local mine = spec == ns.GetPlayerSpecID()

    if mine and ns.GetInfo(spec, "statTargets") and Header("mystats", L("Твои характеристики")) then
        local cur = ns.GetPlayerStats()
        for _, s in ipairs(ns.STAT_KEYS) do
            StatRow(s.text, cur[s.key], ns.EvaluateStat(spec, s.key, cur[s.key]))
        end
        local t = ns.GetInfo(spec, "statTargets")
        Note(L("Цель — средние значения (") .. (t.source or L("топ-игроки")) .. L("). «Добрать» — заметно ниже цели, «перебор» — заметно выше."))
        SmallButton(ns.db.statMarks == false and L("Пометки в окне персонажа: выкл") or L("Пометки в окне персонажа: вкл"), function()
            ns.db.statMarks = ns.db.statMarks == false
            ns.RefreshStatMarks()
            ns.Render()
        end, 240)
        Gap(6)
    end

    if Header("stats", L("Приоритет характеристик")) then
        local s, isCustom, heroID = ns.GetStats(spec, ctx)
        Text(s or L("Нет данных"), { 1, 0.82, 0.3 })
        if not isCustom then
            if heroID then Note(string.format(L("Порядок под твои героические таланты: %s."), ns.HeroName(heroID))) end
            local dmg = ns.GetDamageStats(spec, ctx)
            if dmg then
                Note(L("Это порядок для выживания. Если важнее урон:"))
                Text(dmg, { 0.85, 0.75, 0.5 })
            end
            local b = ns.BUILDS
            if b then
                Note(string.format(L("«=» — характеристики равны. Уровень предмета обычно важнее порядка: спорные вещи проверяй симуляцией в Raidbots. Источник: %s, патч %s."), b.source, b.patch))
            end
        end
        if state.edit then
            Input(L("Свой приоритет для «") .. ctxText .. L("». Пустая строка — вернуть встроенный."),
                function(t) ns.SetStats(spec, ctx, t) end, isCustom and s or "")
        end
        Gap(6)
    end

    if Header("talents", L("Таланты")) then
        local hero = mine and ns.GetHeroName()
        if hero then Text(L("Твои героические таланты: ") .. hero, { 0.6, 0.8, 1 }) end
        local hn = ns.GetInfo(spec, "heroNote")
        if hn then Note(ns.HeroText(hn)) end
        local shown, cur = 0, mine and ns.CurrentTalentString()
        for i, b in ipairs(ns.GetTalents(spec)) do
            if not b.context or b.context == ctx or b.context == "all" then
                shown = shown + 1
                local label = b.label
                if b.kind then label = ctxText .. ": " .. L(b.kind) .. (b.hero and (" — «" .. ns.HeroName(b.hero) .. "»") or "") end
                if not label or label == "" then label = L("Сборка ") .. i end
                if cur and ns.SameTalents(cur, b.string) then label = label .. "  |cff4ddb66" .. L("стоит сейчас") .. "|r" end
                Text(label, b.custom and { 0.6, 0.8, 1 } or nil)
                Copy(b.string)
                if state.edit and b.custom then
                    SmallButton(L("Удалить"), function() ns.RemoveFromList(spec, "talents", b.custom) end)
                end
                Gap(4)
            end
        end
        if shown == 0 then
            Note(L("Для «") .. ctxText .. L("» строк импорта пока нет. Нажми «Изменить» и вставь строку: в окне талантов её копирует кнопка «Экспорт»."))
        else
            Note(L("Как поставить: скопируй строку (Ctrl+C), открой окно талантов, в списке сборок выбери «Импорт» и вставь её."))
            if ns.BUILDS then Note(string.format(L("Сборки: %s, патч %s, собраны %s."), ns.BUILDS.source, ns.BUILDS.patch, ns.BUILDS.updated)) end
        end
        if mine then
            SmallButton(L("Сохранить мои текущие таланты для «") .. ctxText .. "»", function()
                local str = ns.CurrentTalentString()
                if not str then
                    ns.Print(L("не удалось получить строку талантов"))
                    return
                end
                local label = ctxText .. L(" — мои таланты")
                local myHero = ns.GetHeroName()
                if myHero then label = label .. " (" .. myHero .. ")" end
                ns.AddTalent(spec, label, str, ctx)
                ns.Print(L("таланты сохранены в гайд для «") .. ctxText .. "»")
            end, CW)
        end
        if state.edit then
            Input(L("Вставь строку импорта талантов и нажми Enter"), function(t)
                t = (t or ""):gsub("%s+", "")
                if t == "" then return end
                local label = ctxText
                local myHero = mine and ns.GetHeroName()
                if myHero then label = label .. " — " .. myHero end
                ns.AddTalent(spec, label, t, ctx)
            end)
        end
        Gap(6)
    end

    if Header("rotation", L("Ротация")) then
        if mine and ns.Rotation then
            local R = ns.Rotation
            if not R.Available() then
                Note(L("Подсказка ротации недоступна: в этой версии игры нет помощника ротации Blizzard."))
            else
                local c = R.Cfg()
                SmallButton(c.on and L("Подсказка ротации: вкл") or L("Подсказка ротации: выкл"), function()
                    R.SetEnabled(not c.on)
                    ns.Render()
                end, 240)
                if c.on then
                    SmallButton(c.locked and L("Окно закреплено: да") or L("Окно закреплено: нет"), function()
                        R.SetLocked(not c.locked)
                        ns.Render()
                    end, 240)
                    SmallButton(c.nameOn == false and L("Название заклинания: выкл") or L("Название заклинания: вкл"), function()
                        R.SetName(c.nameOn == false)
                        ns.Render()
                    end, 240)
                    SmallButton(c.why == false and L("Пояснение из гайда: выкл") or L("Пояснение из гайда: вкл"), function()
                        R.SetWhy(c.why == false)
                        ns.Render()
                    end, 240)
                    SmallButton(L("Размер значка: ") .. (c.size or 48), function()
                        R.CycleSize()
                        ns.Render()
                    end, 240)
                    SmallButton(c.key == false and L("Показывать клавишу: выкл") or L("Показывать клавишу: вкл"), function()
                        R.SetKey(c.key == false)
                        ns.Render()
                    end, 240)
                    SmallButton(L("Фон окна: ") .. math.floor((c.alpha or 1) * 100 + 0.5) .. "%", function()
                        R.CycleAlpha()
                        ns.Render()
                    end, 240)
                    SmallButton(c.hl == false and L("Подсветка кнопки на панели: выкл") or L("Подсветка кнопки на панели: вкл"), function()
                        R.SetHighlight(c.hl == false)
                        ns.Render()
                    end, 240)
                    if c.hl ~= false then
                        SmallButton(L("Стиль подсветки: ") .. L(R.HlStyleName()), function()
                            R.CycleHlStyle()
                            ns.Render()
                        end, 240)
                        SmallButton(L("Цвет подсветки: ") .. L(R.HlColorName()), function()
                            R.CycleHlColor()
                            ns.Render()
                        end, 240)
                    end
                    SmallButton(c.cdOn == false and L("Напоминания о кулдаунах: выкл") or L("Напоминания о кулдаунах: вкл"), function()
                        R.SetCdOn(c.cdOn == false)
                        ns.Render()
                    end, 240)
                    SmallButton(L("Вернуть значки кулдаунов под окно"), function()
                        R.ResetCdPos()
                        ns.Render()
                    end, 240)
                    SmallButton(c.cdSound and L("Звук при готовности кулдауна: вкл") or L("Звук при готовности кулдауна: выкл"), function()
                        R.SetCdSound(not c.cdSound)
                        ns.Render()
                    end, 240)
                    SmallButton(c.cdFlash == false and L("Мигание при готовности кулдауна: выкл") or L("Мигание при готовности кулдауна: вкл"), function()
                        R.SetCdFlash(c.cdFlash == false)
                        ns.Render()
                    end, 240)
                    SmallButton(L("Звук сигнала: ") .. L(R.SoundName()), function()
                        R.CycleSound()
                        ns.Render()
                    end, 240)
                    SmallButton(L("Проверить сигнал готовности"), function() R.TestAlert() end, 240)
                    Input(L("Свои кулдауны: ID или названия через запятую (пусто — авто). Enter"), function(t)
                        R.SetCds(t)
                        ns.Render()
                    end, R.GetCdsText())
                    SmallButton(c.logPrint == false and L("Итог боя в чат: выкл") or L("Итог боя в чат: вкл"), function()
                        R.SetLogPrint(c.logPrint == false)
                        ns.Render()
                    end, 240)
                    local lines = R.LogLines(5)
                    if #lines == 0 then
                        Note(L("Лог боёв пока пуст: он пишется после боёв длиннее 15 секунд, пока включены напоминания о кулдаунах."))
                    else
                        Text(L("Последние бои (кулдаун: сколько раз использован, простой):"), { 0.6, 0.8, 1 })
                        for _, ln in ipairs(lines) do Text(ln, nil, 10, 10) end
                        SmallButton(L("Очистить лог"), function() R.ClearLog() ns.Render() end, 240)
                    end
                    Note(L("Кулдауны: если список пуст, берутся заклинания ротации с откатом от 60 секунд. Яркая зелёная рамка — готово. В бою Blizzard скрывает числа отката, тогда значок показывает только вращение отката."))
                    Input(L("Ширина окна в пикселях (пусто — автоматически). Enter"), function(t)
                        R.SetSize(tonumber(t), c.h)
                        ns.Render()
                    end, c.w and tostring(c.w) or "")
                    Input(L("Высота окна в пикселях (пусто — автоматически). Enter"), function(t)
                        R.SetSize(c.w, tonumber(t))
                        ns.Render()
                    end, c.h and tostring(c.h) or "")
                    Note(L("Размер можно менять и мышью: потяни за правый нижний угол окна, пока оно не закреплено."))
                end
                Note(L("Рекомендацию даёт встроенный помощник ротации Blizzard. Окно можно перетащить мышью."))
                if ns.BagMarks then
                    SmallButton(ns.BagMarks.On() and L("Отметки вещей из гайда в сумке: вкл") or L("Отметки вещей из гайда в сумке: выкл"), function()
                        ns.BagMarks.Set(not ns.BagMarks.On())
                        ns.Render()
                    end, 240)
                end
            end
            Gap(6)
        end
        local rot = ns.GetInfo(spec, "rotation")
        if rot and #rot > 0 then
            for _, sec in ipairs(rot) do
                Text(ns.HeroText(sec.title), { 1, 0.82, 0.3 })
                for _, line in ipairs(sec.lines) do Text(Tokens(ns.HeroText(line)), nil, 10) end
                Gap(4)
            end
        end
        local notes = ns.GetNotes(spec)
        if #notes > 0 then
            Text(L("Мои заметки"), { 0.6, 0.8, 1 })
            for i, n in ipairs(notes) do
                Text("- " .. n.text, nil, 10)
                if state.edit then
                    SmallButton(L("Удалить"), function() ns.RemoveFromList(spec, "notes", i) end)
                end
            end
        end
        if (not rot or #rot == 0) and #notes == 0 then Note(L("Нет данных по ротации.")) end
        if state.edit then
            Input(L("Своя заметка к ротации — Enter"), function(t)
                if t and t ~= "" then ns.AddNote(spec, t) end
            end)
        end
    end
end

-- Анализ
local SOURCES = {
    { key = "mplus", text = "M+" },
    { key = "raid", text = "Рейд" },
    { key = "delves", text = "Вылазки" },
    { key = "craft", text = "Крафт" },
}
ns.RegisterLocalize(SOURCES)

local function SourceChips()
    local row = Acquire("chips", function()
        local f = CreateFrame("Frame", nil, content)
        f.buttons = {}
        local bw = (CW - 3 * 4) / 4
        for i, s in ipairs(SOURCES) do
            local b = S.Button(f, s.text, bw, 24, 12)
            b:SetPoint("TOPLEFT", (i - 1) * (bw + 4), 0)
            b.key = s.key
            b:SetScript("OnClick", function()
                ns.char.sources[s.key] = not ns.char.sources[s.key]
                ns.Render()
            end)
            f.buttons[i] = b
        end
        return f
    end)
    for _, b in ipairs(row.buttons) do b:SetSelected(ns.char.sources[b.key]) end
    Place(row, 24)
    Gap(8)
end

local KIND_KEY = { ["M+"] = "mplus", ["Рейд"] = "raid", ["Вылазки"] = "delves", ["Крафт"] = "craft" }

-- переключатель: BiS из выбранного режима или лучшее отовсюду
local function BisSwitch(ctx)
    if ctx ~= "raid" and ctx ~= "mplus" then
        Note(L("Для вылазок показан общий BiS: лучшее из всех источников."))
        return
    end
    local all = ns.char.bisOverall
    SmallButton(all and L("Сейчас: общий BiS (всё лучшее)") or (L("Сейчас: BiS только из «") .. ns.CONTEXT_TEXT[ctx] .. "»"), function()
        ns.char.bisOverall = not all
        ns.DataChanged()
        ns.Render()
    end, CW)
    Note(all and L("Нажми, чтобы видеть только то, что можно добыть в этом режиме.") or L("Крафт и части комплекта из катализатора входят. Нажми, чтобы увидеть лучшее из всех источников."))
end

function BUILD.analysis(spec, ctx)
    local A = ns.Analyzer
    if spec ~= ns.GetPlayerSpecID() then
        Text(L("Анализ работает только для твоей текущей специализации. Нажми «Мой спек»."), S.C.dim)
        return
    end

    Header(nil, L("Где искать предметы"))
    SourceChips()
    SmallButton(A.state == "running" and L("Анализирую...") or L("Анализировать экипировку"), function()
        if A.state ~= "running" then A.Run() end
    end, CW)
    SmallButton(L("Сравнение экипировки"), function() if ns.Compare then ns.Compare.Toggle() end end, CW)
    SmallButton(L("Строка для Raidbots (SimC)"), function() if ns.SimC then ns.SimC.Show() end end, CW)
    Note(L("Добыча берётся из путеводителя по приключениям для твоего класса и спека. Сравнение — с BiS и аксессуарами для «") .. ns.CONTEXT_TEXT[ctx] .. "».")
    Gap(6)

    if A.state == "error" then
        Text(L("Ошибка анализа: ") .. tostring(A.error), S.C.bad)
        return
    end
    local r = A.result
    if not r then
        Note(L("Нажми «Анализировать», чтобы получить совет."))
        return
    end
    -- режим, спек или вид BiS поменяли: старый совет уже неверный, считаем заново
    if A.state ~= "running" and (r.ctx ~= ctx or r.specID ~= spec or r.overall ~= (ns.char.bisOverall or false)) then
        A.result = nil
        C_Timer.After(0, function() if A.state ~= "running" then A.Run() end end)
        Note(L("Пересчитываю для «") .. ns.CONTEXT_TEXT[ctx] .. "»...")
        return
    end

    local list = {}
    for _, res in ipairs(r.results) do
        if ns.char.sources[KIND_KEY[res.kind] or "craft"] then list[#list + 1] = res end
    end

    if (r.itemsTotal or 0) == 0 and (ns.char.sources.mplus or ns.char.sources.raid) then
        Text(L("Путеводитель по приключениям не вернул ни одного предмета. Открой его один раз (Shift+J), подожди пару секунд и нажми «Анализировать» ещё раз."), S.C.bad)
        for i, res in ipairs(r.results) do
            if i > 3 then break end
            local d = res.diag
            if d then
                Note(string.format("%s: %s %d, %s %d, %s [id %s, tier %s, diff %s]", res.name, L("боссов"), d.bosses or 0, L("предметов в журнале"), d.raw or 0, d.mode or "?", tostring(d.id), tostring(d.tier), tostring(d.diff)))
            end
        end
        Gap(6)
    end

    BisSwitch(ctx)
    if #(r.targets or {}) > 0 and Header("an_targets", L("Что менять и где добыть")) then
        local shown = 0
        if r.bisTotal and r.bisTotal > 0 then
            Text(string.format(L("BiS: надето %d из %d"), r.bisHave or 0, r.bisTotal), S.C.good)
        end
        for _, t in ipairs(r.targets) do
            if shown >= 12 then break end
            shown = shown + 1
            local parts = {}
            local tips = {}
            if t.inBag then parts[#parts + 1] = "|cff4ddb66" .. L("уже в сумке") .. "|r" end
            local dtext = ns.Extras and ns.Extras.DeltaText(t.delta)
            if dtext then tips[#tips + 1] = L("Если надеть: ") .. dtext end
            if t.found and t.found[1] then
                local f = t.found[1]
                parts[#parts + 1] = f.name .. (f.boss and (": " .. f.boss) or "")
                if #t.found > 1 then parts[#parts + 1] = string.format(L("ещё источников: %d"), #t.found - 1) end
            elseif t.kind == "catalyst" then
                parts[#parts + 1] = L("катализатор: подойдёт предмет этого слота из рейда или M+")
            elseif t.kind == "craft" then
                parts[#parts + 1] = L("крафт: сделай сам или закажи")
            else
                parts[#parts + 1] = L("падает в другом режиме или из источника, который выключен")
            end
            if t.curIlvl then parts[#parts + 1] = L("надето ур. ") .. t.curIlvl end
            if t.curLink then
                tips[#tips + 1] = L("Сейчас надето: ") .. t.curLink .. (t.curIlvl and (L(" (ур. ") .. t.curIlvl .. ")") or "")
            else
                tips[#tips + 1] = L("Сейчас в этом слоте ничего нет")
            end
            ItemRow(t.id, ns.SLOT_TEXT[t.slot] or t.slot, nil, nil, table.concat(parts, ",  "), t.link, tips, 4)
        end
        Note(L("Это предметы из BiS, которых на тебе нет. Сверху те, что можно добыть в выбранных источниках."))
        Gap(6)
    end

    local best = list[1]
    if state.anPick then
        for _, res in ipairs(list) do
            if res.name == state.anPick then best = res end
        end
    end

    if Header("an_best", (best and best ~= list[1]) and (L("Выбрано: ") .. best.name) or L("Куда идти сейчас")) then
        if not best or best.score <= 0 then
            if (r.itemsTotal or 0) > 0 then
                Text(L("Сильных улучшений не найдено: экипировка уже хорошая для выбранных источников."), S.C.good)
            end
        else
            Text(best.name, S.Accent(), 0, 15)
            Note(L(best.kind) .. (r.time and (L(", анализ в ") .. r.time) or ""))
            if (best.bisCount or 0) > 0 or (best.upCount or 0) > 0 then
                Text(string.format(L("BiS-предметов: %d, с повышением уровня: %d"), best.bisCount or 0, best.upCount or 0), S.C.good)
            end
            if best.useful and (best.count or 0) > 0 then
                Text(string.format(L("Полезных для тебя предметов: %d из %d. Чем больше доля, тем выше шанс, что добыча пригодится."), best.useful, best.count))
            end
            if best.note then Text(best.note) end
            for i, p in ipairs(best.picks) do
                if i > 12 then break end
                local parts = {}
                local stats = A.TopStats(p.sec)
                if stats ~= "" then parts[#parts + 1] = stats end
                if p.ilvl then
                    local diff = p.curIlvl and (p.ilvl - p.curIlvl)
                    local dtext = ""
                    if diff and diff > 0 then dtext = " |cff4ddb66(+" .. diff .. ")|r"
                    elseif diff and diff < 0 then dtext = " |cffff6060(" .. diff .. ", " .. L("ниже надетого") .. ")|r" end
                    parts[#parts + 1] = L("ур. ") .. p.ilvl .. dtext
                end
                if p.item.boss then parts[#parts + 1] = p.item.boss end
                local tips = {}
                local pdelta = ns.Extras and ns.Extras.DeltaText(p.delta)
                if pdelta then tips[#tips + 1] = L("Если надеть: ") .. pdelta end
                if p.curLink then
                    tips[#tips + 1] = L("Сейчас надето: ") .. p.curLink .. (p.curIlvl and (L(" (ур. ") .. p.curIlvl .. ")") or "")
                else
                    tips[#tips + 1] = L("Сейчас в этом слоте ничего нет")
                end
                if p.tierSlot then
                    tips[#tips + 1] = L("Слот комплекта: этот предмет можно превратить в часть комплекта в катализаторе.")
                end
                ItemRow(p.item.itemID, i .. ". " .. (ns.SLOT_TEXT[p.slot] or p.slot), nil, nil, table.concat(parts, ",  "), p.item.link, tips, 4)
            end
            if best.kind == "M+" then
                Note(L("Уровень предметов указан для эпохального ключа. Наведи на предмет, чтобы сравнить с надетым."))
            elseif best.kind == "Рейд" then
                Note(L("Уровень предметов указан для эпохальной сложности. Наведи на предмет, чтобы сравнить с надетым."))
            end
        end
        Gap(6)
    end

    if r.dungeonFallback and ns.char.sources.mplus then
        Note(L("Список подземелий сезона ещё не загрузился, поэтому взяты все подземелья дополнения. Нажми «Анализировать» ещё раз через пару секунд."))
    end

    if #list > 1 and Header("an_other", L("Все варианты")) then
        local maxScore = list[1].score
        for i = 1, math.min(14, #list) do
            local res = list[i]
            local suffix = "  |cff9a9aa8" .. (res.useful and string.format(L("полезно %d из %d"), res.useful, res.count or 0) or (#res.picks > 0 and string.format(L("предметов: %d"), #res.picks) or ""))
            if (res.bisCount or 0) > 0 then suffix = suffix .. ", BiS: " .. res.bisCount end
            suffix = suffix .. "|r"
            ScoreRow(i, res.name .. suffix, res.kind, math.min(res.score, maxScore), maxScore, res == best, function()
                state.anPick = res.name
                ns.Render()
            end)
        end
        Note(L("Нажми на подземелье, чтобы посмотреть, какие предметы в нём брать и в каком порядке."))
        Gap(6)
    end

    if Header("an_weak", L("Слабые слоты")) then
        if #r.weak == 0 then
            Text(L("Слабых слотов нет."), S.C.good)
        else
            for i, wk in ipairs(r.weak) do
                if i > 10 then break end
                local c = wk.weight >= 1 and S.C.bad or S.C.warn
                Text(S.Hex(c) .. (ns.SLOT_TEXT[wk.slot] or wk.slot) .. "|r — " .. table.concat(wk.reasons, ", "))
            end
        end
        Note(string.format(L("Средний уровень предметов: %d, комплект: %d/4"), math.floor((r.avg or 0) + 0.5), r.tierCount or 0))
        if r.tierSlotsWeak then
            Note(L("Для слотов комплекта подойдёт любой хороший предмет: его можно превратить в часть комплекта в катализаторе."))
        end
        Gap(6)
    end

    if r.tier and Header("an_tier", L("Тир и катализатор")) then
        if (r.tier.count or 0) >= 4 then
            Text(L("Комплект собран: 4 из 4."), S.C.good)
        else
            Text(string.format(L("Комплект: %d из 4. Нужно ещё: %d."), r.tier.count or 0, 4 - (r.tier.count or 0)), S.C.warn)
            local cand = {}
            for _, m in ipairs(r.tier.missing or {}) do
                if m.link then cand[#cand + 1] = m end
            end
            table.sort(cand, function(a, b) return (a.ilvl or 0) > (b.ilvl or 0) end)
            for i, m in ipairs(cand) do
                if i > 4 - (r.tier.count or 0) then break end
                local id = tonumber(m.link:match("item:(%d+)"))
                ItemRow(id, ns.SLOT_TEXT[m.slot] or m.slot, nil, nil,
                    L("можно превратить в катализаторе") .. (m.ilvl and (", " .. L("ур. ") .. m.ilvl) or ""), m.link)
            end
            Note(L("В катализаторе лучше превращать самые сильные предметы в слотах комплекта."))
        end
        if r.tier.charges then
            Note(L("Зарядов катализатора: ") .. r.tier.charges)
        else
            Note(L("Заряды катализатора не нашлись: посмотри их в окне валют."))
        end
        Gap(6)
    end

    if Header("an_fix", L("Чары и камни")) then
        if #r.problems == 0 then
            Text(L("Всё зачаровано, гнёзда заполнены."), S.C.good)
        else
            for _, p in ipairs(r.problems) do
                Text(S.Hex(S.C.bad) .. (ns.SLOT_TEXT[p.slot] or p.slot) .. "|r — " .. p.text)
            end
            Note(L("Что ставить — на вкладке «Чары и камни»."))
        end
    end
end

function BUILD.vault()
    local V = ns.Vault
    Header(nil, L("Великое хранилище"))
    local prog = V and V.Progress()
    if not prog then
        Text(L("Хранилище недоступно в этой версии клиента."), S.C.dim)
        return
    end
    for _, line in ipairs(prog) do
        local parts = {}
        for _, sl in ipairs(line.slots) do
            local c = sl.done and "|cff4ddb66" or "|cff9a9aa8"
            parts[#parts + 1] = c .. math.min(sl.progress, sl.threshold) .. "/" .. sl.threshold .. "|r"
        end
        Text(line.text .. ":   " .. table.concat(parts, "    "))
    end
    Gap(8)

    local ok, choices = pcall(V.Choices)
    if not ok or #choices == 0 then
        Note(L("Пока нечего сравнивать. Когда строки хранилища откроются, здесь появится совет, какой предмет брать."))
        return
    end
    if Header(nil, L("Что выбрать")) then
        for i, c in ipairs(choices) do
            if i > 12 then break end
            local parts = {}
            if c.isBis then parts[#parts + 1] = "|cffffd100BiS|r" end
            if c.ilvl then
                local d = c.curIlvl and (c.ilvl - c.curIlvl)
                local dt = ""
                if d and d > 0 then dt = " |cff4ddb66(+" .. d .. ")|r" elseif d and d < 0 then dt = " |cffff6060(" .. d .. ")|r" end
                parts[#parts + 1] = L("ур. ") .. c.ilvl .. dt
            end
            if not c.real then parts[#parts + 1] = L("пример награды") end
            local tips = {}
            local dtext = ns.Extras and ns.Extras.DeltaText(c.delta)
            if dtext then tips[#tips + 1] = L("Если надеть: ") .. dtext end
            if c.curLink then tips[#tips + 1] = L("Сейчас надето: ") .. c.curLink end
            local label = (i == 1 and (L("Лучший") .. ": ") or (i .. ". ")) .. (c.slot and (ns.SLOT_TEXT[c.slot] or c.slot) or "")
            ItemRow(c.id, label, nil, nil, table.concat(parts, ",  "), c.link, tips, 4)
        end
        Note(L("Оценка простая: BiS и прирост уровня предмета. Для точного ответа просимулируй персонажа в Raidbots."))
    end
end

function BUILD.ready()
    Header(nil, L("Готов к ключу"))
    SmallButton(L("Проверить ещё раз"), function() ns.Render() end, CW)
    local list, err = ns.Ready.Check()
    if not list then
        Text(err or "", S.C.warn)
        return
    end
    local bad = 0
    for _, c in ipairs(list) do
        if not c.ok then bad = bad + 1 end
        local tag = c.ok and ("|cff4ddb66" .. L("да") .. "|r") or ("|cffff6060" .. L("нет") .. "|r")
        Text(tag .. "   " .. c.text .. " — " .. (c.detail or ""))
    end
    Gap(6)
    if bad == 0 then
        Text(L("Всё готово, можно начинать."), S.C.good)
    else
        Text(string.format(L("Не готово пунктов: %d."), bad), S.C.warn)
    end
    Note(L("Когда группа начинает проверку готовности, аддон пишет в чат, чего не хватает. Отключить: /gg ready off"))
end

function BUILD.alts()
    Header(nil, L("Мои персонажи"))
    local list = {}
    for key, a in pairs(ns.db.alts or {}) do list[#list + 1] = { key = key, a = a } end
    table.sort(list, function(x, y) return (x.a.time or 0) > (y.a.time or 0) end)
    if #list == 0 then
        Note(L("Пока пусто. Нажми «Анализировать» на каждом персонаже, и он появится в этом списке."))
        return
    end
    for _, e in ipairs(list) do
        local a = e.a
        local col = a.classFile and RAID_CLASS_COLORS and RAID_CLASS_COLORS[a.classFile]
        local hex = col and col.colorStr and ("|c" .. col.colorStr) or "|cffffffff"
        local spec = a.specID and ns.GetSpecEntry(a.specID)
        local head = hex .. (a.name or e.key) .. "|r"
        if spec then head = head .. " — " .. spec.specName end
        if a.avg then head = head .. ", " .. L("ур. ") .. math.floor(a.avg + 0.5) end
        Text(head)
        local info = {}
        if a.best then info[#info + 1] = L("куда идти: ") .. a.best end
        if a.bisTotal and a.bisTotal > 0 then info[#info + 1] = "BiS " .. (a.bisHave or 0) .. "/" .. a.bisTotal end
        if a.time then info[#info + 1] = date("%d.%m %H:%M", a.time) end
        Note(table.concat(info, ",  "))
        Gap(4)
    end
    SmallButton(L("Забыть остальных персонажей"), function()
        local keep = ns.Extras.CharKey()
        local mine = ns.db.alts and ns.db.alts[keep]
        ns.db.alts = {}
        if mine then ns.db.alts[keep] = mine end
        ns.Render()
    end, CW)
    Note(L("Результат обновляется, когда ты нажимаешь «Анализировать» на этом персонаже."))
end

local function ListSection(spec, field, key, title, hint)
    if Header(key, title) then
        local list = ns.GetList(spec, field)
        for i, e in ipairs(list) do
            ItemRow(e.item, e.label, function() ns.RemoveFromList(spec, field, i) end)
        end
        if #list == 0 then Note(L("Пусто.")) end
        if state.edit then
            Input(hint or L("Shift+клик по предмету (или его ID). Подпись — через «= подпись»."), function(t)
                local id, label = ParseItemInput(t)
                if id then ns.AddToList(spec, field, id, label) else ns.Print(L("не нашёл ID предмета в строке")) end
            end)
        end
        Gap(6)
    end
end

function BUILD.enchants(spec)
    ListSection(spec, "enchants", "enchants", L("Чары"))
    ListSection(spec, "gems", "gems", L("Камни"))
end

function BUILD.consumables(spec)
    ListSection(spec, "consumables", "consumables", L("Расходники"))
end

function BUILD.meter()
    local M = ns.Meter
    if not M then return end
    if Header("meter", L("Счётчик урона и исцеления")) then
        if not M.Available() then
            Note(L("Счётчик недоступен: в этой версии игры нет встроенного счётчика Blizzard."))
        else
            local c = M.Cfg()
            SmallButton(M.On() and L("Счётчик: вкл") or L("Счётчик: выкл"), function()
                M.SetEnabled(not M.On())
                ns.Render()
            end, 240)
            if M.On() then
                -- окна счётчика: у каждого свои показатель, размер и положение
                local cnt = M.Count()
                if cnt > 1 then
                    SmallButton(L("Настраиваю окно: ") .. M.sel .. " / " .. cnt, function()
                        M.Select(M.sel % cnt + 1)
                        ns.Render()
                    end, 240)
                end
                if cnt < 4 then
                    SmallButton(L("Добавить окно"), function() M.AddWindow() ns.Render() end, 240)
                end
                if M.sel > 1 then
                    SmallButton(L("Убрать это окно"), function() M.RemoveWindow(M.sel) ns.Render() end, 240)
                end
                c = M.Cfg()
                SmallButton(L("Показатель: ") .. M.MetricName(), function() M.CycleMetric() ns.Render() end, 240)
                SmallButton(L("Период: ") .. M.SessionName(), function() M.ToggleSession() ns.Render() end, 240)
                SmallButton(L("Главная колонка: ") .. (c.main == "total" and L("всего") or L("в сек")), function() M.ToggleMain() ns.Render() end, 240)
                SmallButton(c.showPer and L("Колонка «в сек»: вкл") or L("Колонка «в сек»: выкл"), function() M.SetShowPer(not c.showPer) ns.Render() end, 240)
                SmallButton(c.showPct and L("Колонка «%»: вкл") or L("Колонка «%»: выкл"), function() M.SetShowPct(not c.showPct) ns.Render() end, 240)
                SmallButton(L("Строк в списке: ") .. c.rows, function() M.CycleRows() ns.Render() end, 240)
                SmallButton(c.h and (L("Высота окна: задана мышью (сбросить)")) or L("Высота окна: по числу строк"), function() M.AutoHeight() ns.Render() end, 240)
                SmallButton(L("Высота строки: ") .. c.rowH, function() M.CycleRowH() ns.Render() end, 240)
                SmallButton(L("Размер шрифта: ") .. c.font, function() M.CycleFont() ns.Render() end, 240)
                SmallButton(L("Фон окна: ") .. math.floor(c.alpha * 100 + 0.5) .. "%", function() M.CycleAlpha() ns.Render() end, 240)
                SmallButton(c.locked and L("Окно закреплено: да") or L("Окно закреплено: нет"), function()
                    M.SetLocked(not c.locked)
                    ns.Render()
                end, 240)
                Input(L("Ширина окна в пикселях (180-700). Enter"), function(t)
                    M.SetWidth(t)
                    ns.Render()
                end, tostring(c.w))
                SmallButton(L("Автосброс данных: ") .. M.AutoName(), function() M.CycleAuto() ns.Render() end, 240)
                SmallButton(L("Вернуть окно на место"), function() M.ResetPos() end, 240)
                SmallButton(L("Сбросить данные счётчика"), function() M.ResetData() end, 240)
            end
            Gap(4)
            Note(L("Кнопка «+» в углу окна добавляет ещё одно окно (до четырёх): у каждого свой показатель, размер и место. «x» убирает лишнее окно."))
            Note(L("Клик по названию показателя в окне открывает список: урон, урон в секунду, исцеление, принятый урон и другое, а также период и сброс данных."))
            Note(L("Твоя строка всегда видна: если ты не в верхних строках, последняя строка показывает тебя."))
            Note(L("Данные берутся из встроенного счётчика Blizzard, он продолжает работать. Если он тебе больше не нужен, скрой его в настройках игры."))
        end
        Gap(6)
    end
end

function BUILD.premade()
    local P = ns.Premade
    if not P then return end
    local c = P.Cfg()
    local function onoff(v) return v and L("вкл") or L("выкл") end
    local function Tog(label, key, w) SmallButton(L(label) .. onoff(c[key]), function() P.Toggle(key) P.Refresh() ns.Render() end, w or 320) end
    if not P.Available() then
        Note(L("Окно поиска групп в этой версии игры устроено иначе, дополнения для него недоступны."))
    end
    if Header("premade_rows", L("Строка группы в списке")) then
        Tog("Дополнительная информация в строке: ", "rows")
        if c.rows then
            Tog("Рейтинг M+ лидера: ", "showRating")
            Tog("Лучший ключ лидера в этом подземелье: ", "showBest")
            Tog("Сервер лидера: ", "showRealm")
            Tog("Классы группы значками: ", "showClasses")
        end
        Note(L("Когда фильтр включён, те же настройки есть в панели справа от окна «Подземелья и рейды»."))
        Note(L("Зелёный «лучш.» значит, что лидер прошёл этот ключ в срок, оранжевый: не уложился. Название группы и уровень предмета лидера игра аддонам не отдаёт."))
        Gap(6)
    end
    if Header("premade_filter", L("Фильтр групп")) then
        Tog("Фильтр: ", "filter")
        if c.filter then
            Input(L("Мин. рейтинг лидера (0 = не фильтровать). Enter"), function(t) P.SetNumber("minScore", t, 0, 5000) P.Refresh() ns.Render() end, tostring(c.minScore))
            Input(L("Лучший ключ лидера в этом подземелье от (0 = любой). Enter"), function(t) P.SetNumber("bestMin", t, 0, 40) P.Refresh() ns.Render() end, tostring(c.bestMin))
            Input(L("Лучший ключ лидера в этом подземелье до (0 = любой). Enter"), function(t) P.SetNumber("bestMax", t, 0, 40) P.Refresh() ns.Render() end, tostring(c.bestMax))
            Tog("Только группы со свободным местом под мою роль: ", "needRole")
            Tog("Затемнять группы, где уже есть мой класс: ", "noMyClass")
        end
        Note(L("Неподходящие группы затемняются, а не исчезают: если убирать их из списка, ломается окно заявок в твою группу. Подземелья выбираются в панели справа от окна поиска."))
        Gap(6)
    end
end

function BUILD.useful()
    local U = ns.Useful
    if not U then return end
    local c = U.Cfg()
    local function onoff(v) return v and L("вкл") or L("выкл") end
    local function Tog(label, key, w) SmallButton(L(label) .. onoff(c[key]), function() U.Toggle(key) ns.Render() end, w or 300) end

    if Header("useful_sell", L("Серые вещи")) then
        Tog("Автопродажа серых вещей: ", "sell")
        Tog("Не продавать серую экипировку: ", "keepGear")
        Tog("Сообщение о продаже: ", "sellMsg")
        Tog("Кнопка «Продать серое» у торговца: ", "sellBtn")
        Note(L("Серый хлам продаётся сам, когда открываешь окно торговца. Кнопка под окном торговца продаёт серое вручную, а по наведению показывает список. Вещи белого качества и выше не затрагиваются."))
        Gap(6)
    end
    if Header("useful_repair", L("Ремонт экипировки")) then
        Tog("Авторемонт: ", "repair")
        Tog("Сначала за счёт гильдии: ", "guild")
        Tog("Сообщение о ремонте: ", "repMsg")
        Note(L("Работает у торговцев, которые умеют чинить. Если гильдия не может оплатить, чинится за твои деньги. Если золота не хватает, ты увидишь сообщение."))
        Gap(6)
    end
    if Header("useful_group", L("Группа и воскрешение")) then
        Tog("Принимать приглашения от друзей и гильдии: ", "invite")
        Tog("Принимать воскрешение: ", "resurrect")
        Note(L("Приглашения принимаются только от друзей (игровых и Battle.net) и членов гильдии. Остальные приходят как обычно."))
        Gap(6)
    end
    if Header("useful_quests", L("Квесты")) then
        Tog("Автоприём квестов: ", "quests")
        Tog("Автосдача квестов: ", "questDone")
        Note(L("Работает у персонажей без других пунктов диалога. Если у квеста несколько наград на выбор, сдача останавливается, выбираешь ты. Удерживай Shift, чтобы временно отключить."))
        Gap(6)
    end
    if Header("useful_chat", L("Чат")) then
        Tog("Фильтр по словам: ", "filter")
        Input(L("Слова через запятую (регистр не важен). Enter"), function(t) U.SetWords(t) ns.Render() end, c.filterWords or "")
        Tog("Скрывать чужую добычу: ", "hideLoot")
        Note(L("Фильтр скрывает сообщения со словами из списка в системном чате, общих каналах, крике, обычной речи, гильдии и добыче. Твоя добыча остаётся."))
        Gap(6)
    end
    if Header("useful_warn", L("Предупреждения")) then
        Tog("Предупреждать о низкой прочности: ", "warnDur")
        if c.warnDur then
            SmallButton(L("Порог прочности: ") .. c.durLevel .. "%", function() U.CycleDur() ns.Render() end, 300)
        end
        Tog("Предупреждать о полных сумках: ", "warnBags")
        if c.warnBags then
            SmallButton(L("Порог свободных ячеек: ") .. c.bagsLevel, function() U.CycleBags() ns.Render() end, 300)
        end
        SmallButton(L("Показать для проверки"), function() U.TestWarn() end, 300)
        SmallButton(L("Вернуть значок на место"), function() U.ResetWarnPos() end, 300)
        Note(L("Мигающая надпись появляется сверху экрана. Её можно перетащить мышью. Ячейки считаются только в обычных сумках, без сумки для реагентов."))
        Gap(6)
    end
    if Header("useful_loot", L("Добыча")) then
        Tog("Быстрый лут: ", "fastLoot")
        Note(L("Весь лут забирается сразу, без ожидания окна. Удерживай Shift, чтобы забрать вручную. Если в игре включён автолут, он и так работает."))
        Gap(6)
    end
    if Header("useful_backup", L("Перенос настроек")) then
        Input(L("Твоя строка настроек: выдели всё (Ctrl+A) и скопируй (Ctrl+C)"), function() end, ns.Tools.Export())
        Input(L("Вставь строку настроек и нажми Enter"), function(t)
            local ok, res = ns.Tools.Import(t)
            if ok then
                ns.Print(L("настройки загружены, разделов: ") .. res .. L(". Нажми «Перезагрузить интерфейс»."))
            else
                ns.Print("|cffff6060" .. res .. "|r")
            end
        end, "")
        SmallButton(L("Перезагрузить интерфейс"), function() ReloadUI() end, 300)
        Note(L("Строка содержит настройки аддона, свои списки и параметры окон, но не положение окон и не список персонажей. После вставки перезагрузи интерфейс."))
        Gap(6)
    end
end

local CRAFT_STAT = { crit = "Критический удар", haste = "Скорость", mastery = "Искусность", vers = "Универсальность" }

-- два лучших вторичных параметра по весам специализации
local function TopTwoStats(spec, ctx)
    local w = ns.StatWeights(spec, ctx)
    local arr = {}
    for k, v in pairs(w) do if CRAFT_STAT[k] and type(v) == "number" then arr[#arr + 1] = { k = k, v = v } end end
    table.sort(arr, function(a, b) if a.v ~= b.v then return a.v > b.v end return a.k < b.k end)
    if #arr < 2 then return nil end
    return CRAFT_STAT[arr[1].k], CRAFT_STAT[arr[2].k]
end

-- Эмбеллишменты сезона 2 (Method.gg, Conquest Capped): две штуки одновременно
local EMBELLISHMENTS = {
    { 240166, "Броня: основной выбор. Усиливает основной параметр тебе и союзнику." },
    { 273068, "Почти любая вещь. Чуть слабее Arcanoweave Lining, но подходит, когда её некуда поставить." },
    { 273059, "Оружие (кузнечное дело). Ставь на оружие; бонус охоты не работает в подземельях." },
}

function BUILD.crafts(spec, ctx)
    if Header("craftguide", L("Как крафтить")) then
        local a, b = TopTwoStats(spec, ctx)
        Text(L("1. Материалы: Искра приливов (Spark of Tides) ×2, для двуручного оружия ×4, и 80 Мистических гербов Героя или Мифа (Hero / Myth Mistcrest), плюс обычные материалы рецепта."), nil, 10)
        Text(L("2. Уровень предмета: только Искра — до 305; с гербами Героя (Hero Mistcrest) — до 318; с гербами Мифа (Myth Mistcrest) — до ") .. ns.CRAFT_ILVL .. L(". Нужно высшее качество крафта."), nil, 10)
        if a and b then
            Text(L("3. Характеристики: добавь Талассийское послание (Thalassian Missive) и выбери ") .. L(a) .. L(" и ") .. L(b) .. L(". Без послания параметры будут случайными."), nil, 10)
        else
            Text(L("3. Характеристики: добавь Талассийское послание (Thalassian Missive) и выбери два лучших вторичных параметра из вкладки «Гайд». Без послания параметры будут случайными."), nil, 10)
        end
        Text(L("4. Эмбеллишмент: можно носить два одновременно. Ставится как добавочный материал при крафте."), nil, 10)
        Text(L("Не крафть вещи в слоты комплекта (голова, плечи, грудь, руки, ноги): их нельзя пропустить через катализатор."), S.C.dim, 10)
        Gap(6)
    end
    if Header("craftemb", L("Добавочные материалы (эмбеллишменты)")) then
        for _, e in ipairs(EMBELLISHMENTS) do
            ItemRow(e[1], nil, nil, nil, L(e[2]), nil, nil, 4)
        end
        Gap(6)
    end
    local a, b = TopTwoStats(spec, ctx)
    if Header("crafts", L("Крафт и украшения")) then
        local list = ns.GetList(spec, "crafts")
        for i, e in ipairs(list) do
            local tips = {
                L("Максимум: уровень ") .. ns.CRAFT_ILVL .. L(" (Spark of Tides + 80 Myth Mistcrest, высшее качество)."),
            }
            if a and b then tips[#tips + 1] = L("Характеристики: ") .. L(a) .. L(" и ") .. L(b) .. L(" (через Thalassian Missive).") end
            tips[#tips + 1] = L("Эмбеллишмент: Arcanoweave Lining (броня) или Adorned Fang (любая вещь).")
            ItemRow(e.item, e.label, function() ns.RemoveFromList(spec, "crafts", i) end, nil, nil, nil, tips, nil, ns.CRAFT_ILVL)
        end
        if #list == 0 then Note(L("Пусто.")) end
        if state.edit then
            Input(L("Shift+клик по ремесленному предмету или украшению. Подпись — через «= подпись»."), function(t)
                local id, label = ParseItemInput(t)
                if id then ns.AddToList(spec, "crafts", id, label) else ns.Print(L("не нашёл ID предмета в строке")) end
            end)
        end
        Gap(6)
    end
end

function BUILD.trinkets(spec, ctx)
    local tr = ns.GetTrinkets(spec, ctx)
    local any = false
    local TIER_COLOR = { S = { 1, 0.5, 0.1 }, A = { 0.65, 0.4, 1 }, B = { 0.3, 0.6, 1 }, C = { 0.6, 0.6, 0.6 }, D = { 0.45, 0.45, 0.45 }, DEF = { 0.3, 0.8, 0.5 } }
    -- откуда падает: известно после анализа
    local from = {}
    for _, t in ipairs(ns.char.last and ns.char.last.trinkets or {}) do
        from[t.id] = t.source .. (t.boss and (": " .. t.boss) or "")
    end
    local mine = spec == ns.GetPlayerSpecID()
    for _, tier in ipairs(ns.TIERS) do
        local list = tr[tier] or {}
        local title = tier == "DEF" and L("Защитные") or (L("Уровень ") .. tier)
        if (#list > 0 or state.edit) and Header("tr_" .. tier, title) then
            for i, id in ipairs(list) do
                any = true
                ItemRow(id, S.Hex(TIER_COLOR[tier]) .. (tier == "DEF" and "+" or tier) .. "|r", function() ns.RemoveTrinket(spec, ctx, tier, i) end,
                    mine and "TRINKET1" or nil, mine and from[id] or nil, nil, nil, 4)
            end
            if #list == 0 then Note(L("Пусто.")) end
            if state.edit then
                Input(L("Shift+клик по аксессуару — добавить в уровень ") .. (tier == "DEF" and L("Защитные") or tier), function(t)
                    local id = ns.ParseItemID(t)
                    if id then ns.AddTrinket(spec, ctx, tier, id) end
                end)
            end
            Gap(4)
        elseif #list > 0 then any = true end
    end
    if any and ns.BUILDS then
        Note(string.format(L("S — лучшие, D — слабые. Оценка для предметов одного уровня: аксессуар заметно выше уровнем может быть лучше. Источник: %s."), ns.BUILDS.source))
    end
    if not any and not state.edit then
        Note(L("Список аксессуаров для «") .. ns.CONTEXT_TEXT[ctx] .. L("» пока пуст. Его можно заполнить в режиме «Изменить»."))
    end

    -- остальные аксессуары сезона из последнего анализа: у них нет оценки
    if spec == ns.GetPlayerSpecID() then
        local rated = {}
        for _, list in pairs(tr) do
            for _, id in ipairs(list) do rated[id] = true end
        end
        local last = ns.char.last
        local extra = {}
        for _, t in ipairs(last and last.trinkets or {}) do
            if not rated[t.id] then extra[#extra + 1] = t end
        end
        if Header("tr_other", L("Другие аксессуары сезона (без оценки)")) then
            if not last or not last.trinkets or #last.trinkets == 0 then
                Note(L("Список появится после анализа: нажми «Анализировать» на вкладке «Анализ»."))
            elseif #extra == 0 then
                Note(L("Все аксессуары сезона для твоей специализации уже есть в списке выше."))
            else
                for i, t in ipairs(extra) do
                    if i > 40 then break end
                    local where = t.source .. (t.boss and (": " .. t.boss) or "")
                    ItemRow(t.id, "?", nil, "TRINKET1", where, nil, nil, 4)
                end
                Note(L("Эти аксессуары падают для твоей специализации, но оценки для них нет. Свои оценки можно добавить в режиме «Изменить»."))
            end
            Gap(6)
        end
    end
end

function BUILD.bis(spec, ctx)
    BisSwitch(ctx)
    local bis = ns.GetBis(spec, ctx)
    local mine = spec == ns.GetPlayerSpecID()
    local count = 0
    local have = 0
    for _, s in ipairs(ns.SLOTS) do
        local bid = bis[s.key]
        if bid then count = count + 1 end
        local extra
        if mine and bid then
            if IsEquipped(s.key, bid) then
                have = have + 1
            elseif C_Item.GetItemCount and C_Item.GetItemCount(bid, true) > 0 then
                extra = "|cff4ddb66" .. L("уже в сумке") .. "|r"
            end
        end
        local kind = bid and ns.ITEM_KIND[bid]
        if kind and not extra then extra = kind == "craft" and L("крафт") or L("катализатор") end
        ItemRow(bid, s.text, function() ns.SetBis(spec, ctx, s.key, nil) end, mine and s.key or nil, extra, nil, nil, 4)
    end
    if mine and count > 0 then
        Gap(4)
        Text(string.format(L("BiS: надето %d из %d"), have, count), S.C.good)
    end
    if mine then
        Gap(4)
        Note(L("Зелёная галочка — предмет уже надет."))
    end
    if count == 0 and not state.edit then
        Note(L("BiS-список для «") .. ns.CONTEXT_TEXT[ctx] .. L("» пока пуст. Нажми «Изменить» и добавь предметы shift-кликом — они сами встанут в нужный слот."))
    end
    if state.edit then
        Gap(4)
        Input(L("Shift+клик по предмету — он встанет в свой слот. Правый клик по слоту — очистить."), function(t)
            local id = ns.ParseItemID(t)
            if not id then return end
            local invType = C_Item.GetItemInventoryTypeByID and C_Item.GetItemInventoryTypeByID(id)
            local slot = invType and INVTYPE_SLOT[invType]
            if not slot then
                ns.Print(L("не удалось понять, в какой слот этот предмет"))
                return
            end
            if slot == "FINGER" or slot == "TRINKET" then
                slot = bis[slot .. "1"] and (slot .. "2") or (slot .. "1")
            elseif slot == "WEAPON" then
                slot = bis.MAINHAND and "OFFHAND" or "MAINHAND"
            end
            ns.SetBis(spec, ctx, slot, id)
        end)
    end
end

----------------------------------------------------------------------
-- Окно
----------------------------------------------------------------------
local specLabel, specIcon, heroLabel, sourceLabel, editBtn, resetBtn
local ctxButtons, tabButtons = {}, {}

local function StepSpec(dir)
    local specs = ns.GetAllSpecs()
    if #specs == 0 then return end
    local _, i = ns.GetSpecEntry(state.spec)
    i = ((i or 1) - 1 + dir) % #specs + 1
    state.spec = specs[i].specID
    ns.Render()
end

local shareFrame
local function OpenShare(mode)
    if not shareFrame then
        local f = S.Panel(UIParent, S.C.bg, "GelbergGuideShareFrame")
        f:SetSize(480, 120)
        f:SetPoint("CENTER")
        f:SetFrameStrata("FULLSCREEN_DIALOG")
        f:EnableMouse(true)
        tinsert(UISpecialFrames, "GelbergGuideShareFrame")
        f.title = S.Text(f, 13)
        f.title:SetPoint("TOPLEFT", 14, -12)
        local close = S.Close(f)
        close:SetPoint("TOPRIGHT", -6, -6)
        f.box = S.EditBox(f, 24)
        f.box:SetPoint("TOPLEFT", 14, -40)
        f.box:SetPoint("TOPRIGHT", -14, -40)
        f.box:SetMaxLetters(0)
        f.box:SetScript("OnEscapePressed", function() f:Hide() end)
        f.apply = S.Button(f, L("Применить"), 120, 24, 12)
        f.apply:SetPoint("BOTTOMLEFT", 14, 14)
        f.apply:SetScript("OnClick", function()
            local spec, err = ns.Import(f.box:GetText())
            if spec then
                local e = ns.GetSpecEntry(spec)
                ns.Print(L("импортировано: ") .. (e and (e.className .. " — " .. e.specName) or tostring(spec)))
                state.spec = spec
                f:Hide()
                ns.Render()
            else
                ns.Print(L("|cffff4040ошибка импорта:|r ") .. tostring(err))
            end
        end)
        local done = S.Button(f, L("Закрыть"), 120, 24, 12)
        done:SetPoint("BOTTOMRIGHT", -14, 14)
        done:SetScript("OnClick", function() f:Hide() end)
        shareFrame = f
    end
    local f = shareFrame
    if mode == "export" then
        local s, err = ns.Export(state.spec)
        if not s then ns.Print(err) return end
        f.title:SetText(L("Экспорт: скопируй строку (Ctrl+C) и отправь другу"))
        f.box:SetText(s)
        f.apply:Hide()
        f:Show()
        f.box:SetFocus()
        f.box:HighlightText()
    else
        f.title:SetText(L("Импорт: вставь строку GelbergGuide (Ctrl+V)"))
        f.box:SetText("")
        f.apply:Show()
        f:Show()
        f.box:SetFocus()
    end
end

local function BuildFrame()
    frame = S.Panel(UIParent, S.C.bg, "GelbergGuideFrame")
    frame:SetSize(W, H)
    frame:SetFrameStrata("HIGH")
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:SetClampedToScreen(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) if not self.attached then self:StartMoving() end end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        if not self.attached then
            local p, _, rp, x, yy = self:GetPoint()
            ns.db.pos = { p, rp, x, yy }
        end
    end)
    frame:Hide()
    tinsert(UISpecialFrames, "GelbergGuideFrame")

    -- заголовок
    local head = CreateFrame("Frame", nil, frame)
    head:SetPoint("TOPLEFT", 1, -1)
    head:SetPoint("TOPRIGHT", -1, -1)
    head:SetHeight(32)
    S.Fill(head, S.C.panel)
    local a = S.Accent()
    local accentLine = head:CreateTexture(nil, "ARTWORK")
    accentLine:SetPoint("BOTTOMLEFT")
    accentLine:SetPoint("BOTTOMRIGHT")
    accentLine:SetHeight(1)
    accentLine:SetColorTexture(a[1], a[2], a[3], 0.6)
    local title = S.Text(head, 14)
    title:SetPoint("LEFT", 12, 0)
    title:SetText(S.Hex(a) .. "Gelberg|rGuide")
    local author = S.Text(head, 10, S.C.dim)
    author:SetPoint("LEFT", title, "RIGHT", 8, -1)
    author:SetText("by alexgelberg")
    local close = S.Close(frame)
    close:SetPoint("TOPRIGHT", -5, -6)
    local lang = S.LangSwitch(frame, ns)
    lang:SetPoint("RIGHT", close, "LEFT", -6, 0)

    -- выбор специализации
    local prev = S.Button(frame, "<", 26, 26, 14)
    prev:SetPoint("TOPLEFT", 14, -44)
    prev:SetScript("OnClick", function() StepSpec(-1) end)
    local mineB = S.Button(frame, L("Мой спек"), 92, 26, 11)
    mineB:SetPoint("TOPRIGHT", -14, -44)
    mineB:SetScript("OnClick", function()
        state.spec = ns.GetPlayerSpecID() or state.spec
        ns.Render()
    end)
    local nextB = S.Button(frame, ">", 26, 26, 14)
    nextB:SetPoint("RIGHT", mineB, "LEFT", -6, 0)
    nextB:SetScript("OnClick", function() StepSpec(1) end)
    specIcon = frame:CreateTexture(nil, "ARTWORK")
    specIcon:SetSize(22, 22)
    specIcon:SetPoint("LEFT", prev, "RIGHT", 10, 0)
    specIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    specLabel = S.Text(frame, 14)
    specLabel:SetPoint("LEFT", specIcon, "RIGHT", 8, 0)
    specLabel:SetPoint("RIGHT", nextB, "LEFT", -6, 0)
    specLabel:SetWordWrap(false)

    heroLabel = S.Text(frame, 11, S.C.dim)
    heroLabel:SetPoint("TOPLEFT", 16, -78)
    heroLabel:SetPoint("TOPRIGHT", -16, -78)

    -- контент
    local cw = (W - 28 - 8) / #ns.CONTEXTS
    for i, c in ipairs(ns.CONTEXTS) do
        local b = S.Button(frame, c.text, cw, 24, 12)
        b:SetPoint("TOPLEFT", 14 + (i - 1) * (cw + 4), -96)
        b:SetScript("OnClick", function()
            ns.char.context = c.key
            ns.Render()
        end)
        b.key = c.key
        ctxButtons[i] = b
    end

    Divider(frame, 1, -130, -1)

    -- вкладки слева
    local tabBg = CreateFrame("Frame", nil, frame)
    tabBg:SetPoint("TOPLEFT", 1, -131)
    tabBg:SetPoint("BOTTOMLEFT", 1, 50)
    tabBg:SetWidth(TAB_W + 14)
    S.Fill(tabBg, { 0, 0, 0, 0.25 })
    local ty = -138
    for i, t in ipairs(TABS) do
        if t.group then
            if i > 1 then ty = ty - 10 end
            local strip = CreateFrame("Frame", nil, frame)
            strip:SetSize(TAB_W + 12, 22)
            strip:SetPoint("TOPLEFT", 1, ty)
            local bgt = strip:CreateTexture(nil, "BACKGROUND")
            bgt:SetAllPoints()
            bgt:SetColorTexture(1, 1, 1, 0.07)
            local ac = S.Accent()
            local edge = strip:CreateTexture(nil, "ARTWORK")
            edge:SetPoint("BOTTOMLEFT") edge:SetPoint("BOTTOMRIGHT") edge:SetHeight(1)
            edge:SetColorTexture(ac[1], ac[2], ac[3], 0.6)
            local g = S.Text(strip, 12, { 1, 1, 1 }, "OUTLINE")
            g:SetPoint("LEFT", 12, 0)
            g:SetText(t.group)
            ty = ty - 26
        end
        local b = S.Tab(frame, t.text, TAB_W + 12, 26)
        b:SetPoint("TOPLEFT", 1, ty)
        ty = ty - 26
        b.key = t.key
        b:SetScript("OnClick", function()
            state.tab = t.key
            scroll:SetVerticalScroll(0)
            ns.Render()
        end)
        tabButtons[i] = b
    end

    -- область содержимого
    scroll = S.Scroll(frame)
    scroll:SetPoint("TOPLEFT", LEFT, -142)
    scroll:SetPoint("BOTTOMRIGHT", -20, 56)
    content = scroll.content
    content:SetWidth(CW)

    -- низ окна
    local foot = CreateFrame("Frame", nil, frame)
    foot:SetPoint("BOTTOMLEFT", 1, 1)
    foot:SetPoint("BOTTOMRIGHT", -1, 1)
    foot:SetHeight(48)
    S.Fill(foot, S.C.panel)
    Divider(foot, 0, 0, 0)

    sourceLabel = S.Text(foot, 10, S.C.dim)
    sourceLabel:SetPoint("TOPLEFT", 12, -6)
    sourceLabel:SetPoint("TOPRIGHT", -12, -6)
    sourceLabel:SetWordWrap(false)

    editBtn = S.Button(foot, L("Изменить"), 100, 22, 11)
    editBtn:SetPoint("BOTTOMLEFT", 12, 6)
    editBtn:SetScript("OnClick", function()
        state.edit = not state.edit
        ns.Render()
    end)
    local exp = S.Button(foot, L("Экспорт"), 90, 22, 11)
    exp:SetPoint("LEFT", editBtn, "RIGHT", 4, 0)
    exp:SetScript("OnClick", function() OpenShare("export") end)
    local imp = S.Button(foot, L("Импорт"), 90, 22, 11)
    imp:SetPoint("LEFT", exp, "RIGHT", 4, 0)
    imp:SetScript("OnClick", function() OpenShare("import") end)
    resetBtn = S.Button(foot, L("Сбросить мои правки"), 150, 22, 11)
    resetBtn:SetPoint("BOTTOMRIGHT", -12, 6)
    resetBtn:SetScript("OnClick", function(self)
        if not ns.HasCustom(state.spec) then
            ns.Print(L("для этой специализации нет твоих правок"))
            return
        end
        if self.armed then
            self.armed = nil
            self:SetLabel(L("Сбросить мои правки"))
            ns.ResetCustom(state.spec)
            ns.Print(L("правки для этой специализации сброшены"))
        else
            self.armed = true
            self:SetLabel(L("Точно? Нажми ещё"))
            C_Timer.After(3, function()
                if self.armed then
                    self.armed = nil
                    self:SetLabel(L("Сбросить мои правки"))
                end
            end)
        end
    end)

    frame:SetScript("OnShow", function() ns.Render() end)
end

function ns.Render()
    if not frame or not frame:IsShown() then return end
    local spec = state.spec
    local ctx = ns.char.context
    ReleaseAll()

    local e = ns.GetSpecEntry(spec)
    if e then
        local r, g, b = ClassColor(e.classFile)
        specIcon:SetTexture(e.icon)
        specLabel:SetText(e.className .. ": " .. e.specName)
        specLabel:SetTextColor(r, g, b)
    else
        specIcon:SetTexture(nil)
        specLabel:SetText(L("Специализация не выбрана"))
        specLabel:SetTextColor(1, 1, 1)
    end

    local mine = spec == ns.GetPlayerSpecID()
    local hero = mine and ns.GetHeroName()
    heroLabel:SetText(hero and (L("Героические таланты: |cff99ccff") .. hero .. "|r") or (mine and "" or L("Просмотр чужой специализации")))

    for _, b in ipairs(ctxButtons) do b:SetSelected(b.key == ctx) end
    for _, b in ipairs(tabButtons) do b:SetSelected(b.key == state.tab) end
    editBtn:SetLabel(state.edit and L("Готово") or L("Изменить"))
    editBtn:SetSelected(state.edit)

    local base = ns.BASE[spec]
    local src = base and (L("Данные: ") .. base.source .. ", " .. base.updated .. L(", патч ") .. base.patch) or L("Встроенных данных нет")
    if ns.HasCustom(spec) then src = src .. L("  |cff99ccff+ твои правки|r") end
    sourceLabel:SetText(src)

    if NO_SPEC[state.tab] then
        BUILD[state.tab](spec, ctx)
    elseif spec and not ns.HasAnyData(spec) and not state.edit then
        Text(L("Для этой специализации пока нет данных.\n\nНажми «Изменить», чтобы заполнить её самому, или «Импорт», чтобы вставить строку от друга."), S.C.dim)
    elseif spec then
        BUILD[state.tab](spec, ctx)
    end
    if state.edit and not NO_SPEC[state.tab] then
        Gap(10)
        Note(L("Режим изменения. Правки сохраняются только у тебя; встроенные данные не меняются. «Экспорт» даёт строку, чтобы поделиться правками."))
    end
    content:SetHeight(math.max(10, -y + 10))
    scroll.UpdateThumb()
end

function ns.Toggle(attached)
    if not frame then BuildFrame() end
    if frame:IsShown() and frame.attached == attached then
        frame:Hide()
        return
    end
    frame.attached = attached
    frame:ClearAllPoints()
    if attached and CharacterFrame then
        frame:SetPoint("TOPLEFT", CharacterFrame, "TOPRIGHT", 42, 0)
    else
        local p = ns.db.pos
        if p then frame:SetPoint(p[1], UIParent, p[2], p[3], p[4]) else frame:SetPoint("CENTER") end
    end
    state.spec = ns.GetPlayerSpecID() or state.spec or (ns.GetAllSpecs()[1] and ns.GetAllSpecs()[1].specID)
    if frame:IsShown() then ns.Render() else frame:Show() end
end

function ns.OnPlayerSpecChanged()
    if frame and frame:IsShown() then
        state.spec = ns.GetPlayerSpecID() or state.spec
        ns.Render()
    end
end

----------------------------------------------------------------------
-- Кнопка у окна персонажа и shift-клик в поля ввода
----------------------------------------------------------------------
function ns.InitUI()
    local function OnInsertLink(link)
        if activeInput and activeInput:IsVisible() and activeInput:HasFocus() and link then
            activeInput:Insert(link)
        end
    end
    if ChatEdit_InsertLink then pcall(hooksecurefunc, "ChatEdit_InsertLink", OnInsertLink) end
    if ChatFrameUtil and ChatFrameUtil.InsertLink then pcall(hooksecurefunc, ChatFrameUtil, "InsertLink", OnInsertLink) end

    if not CharacterFrame then return end
    local b = CreateFrame("Button", "GelbergGuideCharButton", CharacterFrame)
    b:SetSize(34, 34)
    b:SetPoint("TOPLEFT", CharacterFrame, "TOPRIGHT", 3, -36)
    S.Fill(b, { 0, 0, 0, 1 })
    local a = S.Accent()
    S.Border(b, { a[1], a[2], a[3], 0.8 })
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetPoint("TOPLEFT", 2, -2)
    b.icon:SetPoint("BOTTOMRIGHT", -2, 2)
    b.icon:SetTexture("Interface\\AddOns\\GelbergGuide\\Media\\icon")
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local hl = b:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints(b.icon)
    hl:SetColorTexture(1, 1, 1, 0.15)
    b:SetScript("OnClick", function() ns.Toggle(true) end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("GelbergGuide")
        GameTooltip:AddLine(L("Характеристики, таланты, ротация, BiS, анализ экипировки"), 1, 1, 1, true)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)

    CharacterFrame:HookScript("OnHide", function()
        if frame and frame:IsShown() and frame.attached then frame:Hide() end
    end)
end
