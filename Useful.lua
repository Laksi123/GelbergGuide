-- GelbergGuide: «Полезно». Мелкие удобства. Всё выключено по умолчанию и включается во вкладке «Полезно».
local ADDON_NAME, ns = ...
local L = ns.L

local U = {}
ns.Useful = U

local seenErr = {}
local function Guard(where, fn)
    return function(...)
        local ok, err = pcall(fn, ...)
        if not ok then
            local key = where .. tostring(err):sub(1, 120)
            if not seenErr[key] then
                seenErr[key] = true
                ns.Print("|cffff6060[Useful/" .. where .. "]|r " .. tostring(err))
            end
        end
    end
end

local function plain(v)
    if issecretvalue and issecretvalue(v) then return nil end
    return v
end

local EMPTY = setmetatable({}, { __index = function() return false end, __newindex = function() end })
function U.Cfg()
    -- события могут прийти до загрузки настроек (PLAYER_LOGIN): тогда всё выключено
    if not ns.db then return EMPTY end
    ns.db.useful = ns.db.useful or {}
    local c = ns.db.useful
    local def = {
        sell = false, sellMsg = true, keepGear = false, sellBtn = true,
        repair = false, guild = true, repMsg = true,
        invite = false, resurrect = false,
        quests = false, questDone = false,
        filter = false, filterWords = "", hideLoot = false,
        warnDur = false, durLevel = 25, warnBags = false, bagsLevel = 4,
        fastLoot = false,
    }
    for k, v in pairs(def) do if c[k] == nil then c[k] = v end end
    return c
end

function U.Toggle(key) local c = U.Cfg() c[key] = not c[key] end

local function Cycle(key, list)
    local c = U.Cfg()
    for i, v in ipairs(list) do
        if v == c[key] then c[key] = list[i % #list + 1] return end
    end
    c[key] = list[1]
end
local DUR_LIST, BAG_LIST = { 10, 20, 25, 30, 40, 50 }, { 2, 4, 6, 8, 12 }
function U.CycleDur() Cycle("durLevel", DUR_LIST) U.CheckWarn() end
function U.CycleBags() Cycle("bagsLevel", BAG_LIST) U.CheckWarn() end

local function Money(copper)
    if C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString then return C_CurrencyInfo.GetCoinTextureString(copper) end
    if GetCoinTextureString then return GetCoinTextureString(copper) end
    return tostring(copper)
end

----------------------------------------------------------------------
-- Серые вещи: список и продажа
----------------------------------------------------------------------
local POOR = (Enum and Enum.ItemQuality and Enum.ItemQuality.Poor) or 0

-- список серых вещей, которые будут проданы: { {bag, slot, link, count, price}, ... }
function U.ScanJunk()
    local c = U.Cfg()
    local list = {}
    if not (C_Container and C_Container.GetContainerNumSlots) then return list end
    local lastBag = NUM_TOTAL_EQUIPPED_BAG_SLOTS or 5
    for bag = 0, lastBag do
        for slot = 1, C_Container.GetContainerNumSlots(bag) do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.quality == POOR and not info.hasNoValue then
                local skip = false
                if c.keepGear and info.itemID and C_Item and C_Item.GetItemInfoInstant then
                    local _, _, _, _, _, classID = C_Item.GetItemInfoInstant(info.itemID)
                    if classID == 2 or classID == 4 then skip = true end
                end
                if not skip then
                    local price
                    if info.hyperlink and C_Item and C_Item.GetItemInfo then
                        price = select(11, C_Item.GetItemInfo(info.hyperlink))
                    end
                    list[#list + 1] = {
                        bag = bag, slot = slot, link = info.hyperlink, count = info.stackCount or 1,
                        price = type(price) == "number" and price * (info.stackCount or 1) or 0,
                    }
                end
            end
        end
    end
    return list
end

function U.SellJunk()
    local list = U.ScanJunk()
    local total = 0
    for _, it in ipairs(list) do
        C_Container.UseContainerItem(it.bag, it.slot)
        total = total + it.price
    end
    return #list, total
end

----------------------------------------------------------------------
-- Ремонт
----------------------------------------------------------------------
function U.Repair()
    local c = U.Cfg()
    if not (CanMerchantRepair and CanMerchantRepair()) then return end
    local cost, canRepair = GetRepairAllCost()
    if not canRepair or not cost or cost <= 0 then return end
    local guildOk = false
    if c.guild and IsInGuild and IsInGuild() and CanGuildBankRepair and CanGuildBankRepair() then
        local limit = GetGuildBankWithdrawMoney and GetGuildBankWithdrawMoney() or 0
        guildOk = (limit == -1) or (limit >= cost)
    end
    if guildOk then
        RepairAllItems(true)
        if c.repMsg then ns.Print(L("починено за счёт гильдии: ") .. Money(cost)) end
    elseif GetMoney() >= cost then
        RepairAllItems()
        if c.repMsg then ns.Print(L("починено за ") .. Money(cost)) end
    elseif c.repMsg then
        ns.Print(L("не хватает золота на ремонт: нужно ") .. Money(cost))
    end
end

----------------------------------------------------------------------
-- Кнопка «Продать серое» у торговца (работает всегда, список по наведению)
----------------------------------------------------------------------
local sellBtn
local function UpdateSellBtn()
    if not sellBtn then return end
    local c = U.Cfg()
    if not c.sellBtn or not (MerchantFrame and MerchantFrame:IsShown()) then sellBtn:Hide() return end
    local list = U.ScanJunk()
    local total = 0
    for _, it in ipairs(list) do total = total + it.price end
    sellBtn.list, sellBtn.total = list, total
    sellBtn:SetText(L("Продать серое") .. " (" .. #list .. ")")
    sellBtn:SetEnabled(#list > 0)
    sellBtn:Show()
end

local function EnsureSellBtn()
    if sellBtn or not MerchantFrame then return end
    sellBtn = CreateFrame("Button", "GelbergGuideSellJunk", MerchantFrame, "UIPanelButtonTemplate")
    sellBtn:SetSize(150, 22)
    sellBtn:SetPoint("TOPRIGHT", MerchantFrame, "BOTTOMRIGHT", 0, 2)
    sellBtn:SetScript("OnClick", Guard("SellBtn", function()
        local n, total = U.SellJunk()
        if n > 0 then ns.Print(L("продано серых вещей: ") .. n .. (total > 0 and (" (" .. Money(total) .. ")") or "")) end
        C_Timer.After(0.5, UpdateSellBtn)
    end))
    sellBtn:SetScript("OnEnter", Guard("SellTip", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine(L("Будет продано"))
        local list = self.list or {}
        if #list == 0 then GameTooltip:AddLine(L("серых вещей нет"), 0.7, 0.7, 0.7) end
        for i, it in ipairs(list) do
            if i > 20 then GameTooltip:AddLine("...", 0.7, 0.7, 0.7) break end
            GameTooltip:AddDoubleLine((it.link or "?") .. (it.count > 1 and (" x" .. it.count) or ""), it.price > 0 and Money(it.price) or "", 1, 1, 1, 1, 1, 1)
        end
        if (self.total or 0) > 0 then GameTooltip:AddLine(L("Всего: ") .. Money(self.total), 1, 0.82, 0) end
        GameTooltip:Show()
    end))
    sellBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

----------------------------------------------------------------------
-- Фильтр чата
----------------------------------------------------------------------
-- нижний регистр с учётом кириллицы (UTF-8)
local function Lower(s)
    s = s:lower()
    s = s:gsub("\208([\144-\159])", function(c) return "\208" .. string.char(c:byte() + 32) end)
    s = s:gsub("\208([\160-\175])", function(c) return "\209" .. string.char(c:byte() - 32) end)
    s = s:gsub("\208\129", "\209\145")
    return s
end

local words, wordsSrc = {}, nil
local function Words()
    local c = U.Cfg()
    if c.filterWords ~= wordsSrc then
        wordsSrc = c.filterWords
        words = {}
        for raw in tostring(wordsSrc or ""):gmatch("[^,;\n]+") do
            local w = raw:gsub("^%s+", ""):gsub("%s+$", "")
            if w ~= "" then words[#words + 1] = Lower(w) end
        end
    end
    return words
end

function U.SetWords(text) U.Cfg().filterWords = tostring(text or "") end

local function ChatFilter(_, event, msg, ...)
    local c = U.Cfg()
    if event == "CHAT_MSG_LOOT" and c.hideLoot then
        local guid = plain((select(11, ...)))
        local me = UnitGUID and plain(UnitGUID("player"))
        if type(guid) == "string" and guid ~= "" and guid ~= me then return true end
    end
    if not c.filter then return false end
    msg = plain(msg)
    if type(msg) ~= "string" then return false end
    local low = Lower(msg)
    for _, w in ipairs(Words()) do
        if low:find(w, 1, true) then return true end
    end
    return false
end

local FILTER_EVENTS = { "CHAT_MSG_SYSTEM", "CHAT_MSG_CHANNEL", "CHAT_MSG_YELL", "CHAT_MSG_SAY", "CHAT_MSG_GUILD", "CHAT_MSG_LOOT" }
if ChatFrame_AddMessageEventFilter then
    local report = Guard("Filter", function(err) error(err, 0) end)
    for _, e in ipairs(FILTER_EVENTS) do
        ChatFrame_AddMessageEventFilter(e, function(...)
            local ok, res = pcall(ChatFilter, ...)
            if not ok then report(res) return false end
            return res
        end)
    end
end

----------------------------------------------------------------------
-- Предупреждения: прочность и сумки
----------------------------------------------------------------------
local warn
function U.PlaceWarn()
    if not warn then return end
    local p = U.Cfg().warnPoint
    warn:ClearAllPoints()
    if type(p) == "table" and p[1] and p[2] then
        warn:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", p[1], p[2])
    else
        warn:SetPoint("TOP", UIParent, "TOP", 0, -140)
    end
end

local function EnsureWarn()
    if warn then return warn end
    warn = CreateFrame("Frame", "GelbergGuideWarn", UIParent)
    warn:SetSize(220, 40)
    warn:SetFrameStrata("HIGH")
    warn:SetMovable(true)
    warn:EnableMouse(true)
    warn:RegisterForDrag("LeftButton")
    local bg = warn:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0, 0, 0, 0.6)
    warn.text = warn:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    warn.text:SetPoint("CENTER")
    warn.text:SetJustifyH("CENTER")
    warn:SetScript("OnDragStart", function(self) self:StartMoving() end)
    warn:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local l, b = self:GetLeft(), self:GetBottom()
        if l and b then U.Cfg().warnPoint = { l, b } end
    end)
    local ag = warn:CreateAnimationGroup()
    local a = ag:CreateAnimation("Alpha")
    a:SetFromAlpha(1) a:SetToAlpha(0.45) a:SetDuration(0.7)
    ag:SetLooping("BOUNCE")
    warn.ag = ag
    warn:Hide()
    U.PlaceWarn()
    return warn
end

function U.ResetWarnPos() U.Cfg().warnPoint = nil U.PlaceWarn() end

local function MinDurability()
    local worst
    for slot = 1, 19 do
        if slot ~= 4 then
            local cur, max = GetInventoryItemDurability(slot)
            cur, max = plain(cur), plain(max)
            if type(cur) == "number" and type(max) == "number" and max > 0 then
                local pct = cur / max * 100
                if not worst or pct < worst then worst = pct end
            end
        end
    end
    return worst
end

local function FreeSlots()
    if not (C_Container and C_Container.GetContainerNumFreeSlots) then return nil end
    local free = 0
    for bag = 0, (NUM_BAG_SLOTS or 4) do
        local n, kind = C_Container.GetContainerNumFreeSlots(bag)
        if type(n) == "number" and (kind == nil or kind == 0) then free = free + n end
    end
    return free
end

local testUntil = 0
function U.CheckWarn()
    local c = U.Cfg()
    local lines = {}
    if c.warnDur then
        local pct = MinDurability()
        if pct and pct <= c.durLevel then lines[#lines + 1] = "|cffff5050" .. L("Прочность: ") .. math.floor(pct + 0.5) .. "%|r" end
    end
    if c.warnBags then
        local free = FreeSlots()
        if free and free <= c.bagsLevel then lines[#lines + 1] = "|cffffd100" .. L("Сумки: свободно ") .. free .. "|r" end
    end
    if GetTime() < testUntil then lines[#lines + 1] = L("Так выглядит предупреждение") end
    if #lines == 0 then
        if warn then warn.ag:Stop() warn:Hide() end
        return
    end
    EnsureWarn()
    warn.text:SetText(table.concat(lines, "\n"))
    warn:SetHeight(12 + 20 * #lines)
    warn:Show()
    if not warn.ag:IsPlaying() then warn.ag:Play() end
end

function U.TestWarn()
    testUntil = GetTime() + 6
    U.CheckWarn()
    C_Timer.After(6.2, Guard("TestWarn", U.CheckWarn))
end

----------------------------------------------------------------------
-- События: торговец, группа, квесты, добыча
----------------------------------------------------------------------
local function KnownPlayer(guid)
    guid = plain(guid)
    if type(guid) ~= "string" then return false end
    if C_FriendList and C_FriendList.IsFriend and C_FriendList.IsFriend(guid) then return true end
    if C_BattleNet and C_BattleNet.GetAccountInfoByGUID and C_BattleNet.GetAccountInfoByGUID(guid) then return true end
    if IsGuildMember and IsGuildMember(guid) then return true end
    return false
end

local function OnQuestEvent(event)
    local c = U.Cfg()
    if IsShiftKeyDown and IsShiftKeyDown() then return end
    if event == "QUEST_DETAIL" then
        if c.quests then AcceptQuest() end
    elseif event == "QUEST_ACCEPT_CONFIRM" then
        if c.quests then ConfirmAcceptQuest() end
    elseif event == "QUEST_PROGRESS" then
        if c.questDone and IsQuestCompletable and IsQuestCompletable() then CompleteQuest() end
    elseif event == "QUEST_COMPLETE" then
        if c.questDone and GetNumQuestChoices() <= 1 then GetQuestReward(1) end
    elseif event == "GOSSIP_SHOW" then
        if not (c.quests or c.questDone) or not C_GossipInfo then return end
        local opts = C_GossipInfo.GetOptions and C_GossipInfo.GetOptions() or {}
        if #opts > 0 then return end
        if c.questDone and C_GossipInfo.GetActiveQuests then
            for _, q in ipairs(C_GossipInfo.GetActiveQuests()) do
                if q.isComplete and q.questID then C_GossipInfo.SelectActiveQuest(q.questID) return end
            end
        end
        if c.quests and C_GossipInfo.GetAvailableQuests then
            local av = C_GossipInfo.GetAvailableQuests()
            if av and av[1] and av[1].questID then C_GossipInfo.SelectAvailableQuest(av[1].questID) end
        end
    elseif event == "QUEST_GREETING" then
        if c.questDone and GetNumActiveQuests then
            for i = 1, GetNumActiveQuests() do
                local _, done = GetActiveTitle(i)
                if done then SelectActiveQuest(i) return end
            end
        end
        if c.quests and GetNumAvailableQuests and GetNumAvailableQuests() > 0 then SelectAvailableQuest(1) end
    end
end

local function OnLoot(autoLoot)
    local c = U.Cfg()
    if not c.fastLoot or (IsShiftKeyDown and IsShiftKeyDown()) then return end
    if autoLoot == true then return end -- игра сама заберёт всё
    for i = GetNumLootItems(), 1, -1 do LootSlot(i) end
end

local EVENTS = {
    "MERCHANT_SHOW", "MERCHANT_CLOSED", "BAG_UPDATE_DELAYED", "PLAYER_ENTERING_WORLD", "UPDATE_INVENTORY_DURABILITY",
    "PARTY_INVITE_REQUEST", "RESURRECT_REQUEST",
    "QUEST_DETAIL", "QUEST_ACCEPT_CONFIRM", "QUEST_PROGRESS", "QUEST_COMPLETE", "GOSSIP_SHOW", "QUEST_GREETING",
    "LOOT_READY",
}
local ev = CreateFrame("Frame")
for _, e in ipairs(EVENTS) do ev:RegisterEvent(e) end
ev:SetScript("OnEvent", Guard("Event", function(_, event, ...)
    local c = U.Cfg()
    if event == "MERCHANT_SHOW" then
        EnsureSellBtn()
        if c.repair then U.Repair() end
        if c.sell then
            local n, total = U.SellJunk()
            if n > 0 and c.sellMsg then
                ns.Print(L("продано серых вещей: ") .. n .. (total > 0 and (" (" .. Money(total) .. ")") or ""))
            end
        end
        C_Timer.After(0.6, Guard("SellBtnUpd", UpdateSellBtn))
    elseif event == "MERCHANT_CLOSED" then
        if sellBtn then sellBtn:Hide() end
    elseif event == "BAG_UPDATE_DELAYED" then
        UpdateSellBtn()
        U.CheckWarn()
    elseif event == "PLAYER_ENTERING_WORLD" or event == "UPDATE_INVENTORY_DURABILITY" then
        U.CheckWarn()
    elseif event == "PARTY_INVITE_REQUEST" then
        if c.invite and KnownPlayer((select(8, ...))) then
            AcceptGroup()
            if StaticPopup_Hide then StaticPopup_Hide("PARTY_INVITE") end
        end
    elseif event == "RESURRECT_REQUEST" then
        if c.resurrect then
            AcceptResurrect()
            if StaticPopup_Hide then
                StaticPopup_Hide("RESURRECT") StaticPopup_Hide("RESURRECT_NO_SICKNESS") StaticPopup_Hide("RESURRECT_NO_TIMER")
            end
        end
    elseif event == "LOOT_READY" then
        OnLoot((...))
    else
        OnQuestEvent(event)
    end
end))

----------------------------------------------------------------------
-- Перенос настроек: экспорт и импорт одной строкой
----------------------------------------------------------------------
-- что переносим: account = ns.db, char = ns.char; позиции окон не переносим
local ACCOUNT_KEYS = { "useful", "meter", "statMarks", "hintOff", "readyOff", "bagMarkOff", "lang", "custom" }
local CHAR_KEYS = { "rot", "sources" }
local SKIP = { point = true, cdPoint = true, warnPoint = true, pos = true }

local function Ser(v, depth)
    local t = type(v)
    if t == "boolean" then return v and "t" or "f" end
    if t == "number" then return string.format("%.14g", v) end
    if t == "string" then
        return '"' .. v:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n") .. '"'
    end
    if t == "table" and (depth or 0) < 8 then
        local out = {}
        for k, val in pairs(v) do
            local tk, tv = type(k), type(val)
            if (tk == "string" or tk == "number") and not SKIP[k]
                and (tv == "boolean" or tv == "number" or tv == "string" or tv == "table") then
                out[#out + 1] = Ser(k) .. ":" .. Ser(val, (depth or 0) + 1)
            end
        end
        table.sort(out)
        return "{" .. table.concat(out, ",") .. "}"
    end
    return "f"
end

local function Parse(s)
    local pos = 1
    local function peek() return s:sub(pos, pos) end
    local value
    function value(depth)
        if depth > 9 then error("слишком глубоко") end
        local ch = peek()
        if ch == "t" then pos = pos + 1 return true end
        if ch == "f" then pos = pos + 1 return false end
        if ch == '"' then
            pos = pos + 1
            local buf = {}
            while true do
                local c = peek()
                if c == "" then error("строка оборвана") end
                pos = pos + 1
                if c == '"' then break end
                if c == "\\" then
                    local n = peek() pos = pos + 1
                    buf[#buf + 1] = (n == "n") and "\n" or n
                else
                    buf[#buf + 1] = c
                end
            end
            return table.concat(buf)
        end
        if ch == "{" then
            pos = pos + 1
            local tbl = {}
            while peek() ~= "}" do
                if peek() == "" then error("таблица оборвана") end
                local k = value(depth + 1)
                if peek() ~= ":" then error("ожидалось :") end
                pos = pos + 1
                tbl[k] = value(depth + 1)
                if peek() == "," then pos = pos + 1 end
            end
            pos = pos + 1
            return tbl
        end
        local num = s:match("^-?[%d%.eE+-]+", pos)
        if num and tonumber(num) then pos = pos + #num return tonumber(num) end
        error("неожиданный символ на позиции " .. pos)
    end
    local v = value(0)
    if pos <= #s then error("лишние данные") end
    return v
end

local function Sum(s)
    local h = 0
    for i = 1, #s do h = (h * 31 + s:byte(i)) % 65521 end
    return string.format("%04x", h)
end

function U.Export()
    local data = { a = {}, c = {} }
    for _, k in ipairs(ACCOUNT_KEYS) do if ns.db[k] ~= nil then data.a[k] = ns.db[k] end end
    for _, k in ipairs(CHAR_KEYS) do if ns.char and ns.char[k] ~= nil then data.c[k] = ns.char[k] end end
    local payload = Ser(data)
    return "GG1|" .. payload .. "|" .. Sum(payload)
end

local function KeepSkipped(new, old)
    if type(new) ~= "table" or type(old) ~= "table" then return end
    for k in pairs(SKIP) do if old[k] ~= nil then new[k] = old[k] end end
end

-- возвращает true или false и текст ошибки
function U.Import(text)
    text = tostring(text or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local payload, sum = text:match("^GG1|(.*)|(%x+)$")
    if not payload then return false, L("это не строка настроек") end
    if Sum(payload) ~= sum then return false, L("строка повреждена: контрольная сумма не совпала") end
    local ok, data = pcall(Parse, payload)
    if not ok or type(data) ~= "table" then return false, L("не удалось разобрать строку") end
    local n = 0
    for _, k in ipairs(ACCOUNT_KEYS) do
        local v = type(data.a) == "table" and data.a[k]
        if v ~= nil and type(v) == type(ns.db[k] == nil and v or ns.db[k]) then
            KeepSkipped(v, ns.db[k])
            ns.db[k] = v
            n = n + 1
        end
    end
    for _, k in ipairs(CHAR_KEYS) do
        local v = type(data.c) == "table" and data.c[k]
        if v ~= nil and ns.char and type(v) == type(ns.char[k] == nil and v or ns.char[k]) then
            KeepSkipped(v, ns.char[k])
            ns.char[k] = v
            n = n + 1
        end
    end
    return true, n
end
