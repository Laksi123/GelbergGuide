-- GelbergGuide: свой тёмный минималистичный стиль (без стандартных шаблонов Blizzard)
local ADDON_NAME, ns = ...
local L = ns.L

local S = {}
ns.Skin = S

S.C = {
    bg      = { 0.05, 0.05, 0.06, 0.96 },
    panel   = { 0.085, 0.085, 0.10, 1 },
    panel2  = { 0.11, 0.11, 0.13, 1 },
    border  = { 0.20, 0.20, 0.23, 1 },
    text    = { 0.92, 0.92, 0.94 },
    dim     = { 0.55, 0.55, 0.60 },
    good    = { 0.30, 0.85, 0.40 },
    warn    = { 1.00, 0.80, 0.25 },
    bad     = { 1.00, 0.35, 0.35 },
}

local FONT = STANDARD_TEXT_FONT
local accent

-- цвет класса игрока
function S.Accent()
    if not accent then
        local _, class = UnitClass("player")
        local c = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
        accent = c and { c.r, c.g, c.b } or { 0.25, 0.75, 1 }
    end
    return accent
end

function S.Hex(c)
    return string.format("|cff%02x%02x%02x", c[1] * 255, c[2] * 255, c[3] * 255)
end

function S.Text(parent, size, color, flags, layer)
    local fs = parent:CreateFontString(nil, layer or "OVERLAY")
    fs:SetFont(FONT, size or 12, flags or "")
    fs:SetShadowColor(0, 0, 0, 0.9)
    fs:SetShadowOffset(1, -1)
    local c = color or S.C.text
    fs:SetTextColor(c[1], c[2], c[3])
    fs:SetJustifyH("LEFT")
    return fs
end

-- тонкая рамка в 1 пиксель
function S.Border(frame, color, inset)
    color = color or S.C.border
    inset = inset or 0
    local t = {}
    local function edge()
        local tex = frame:CreateTexture(nil, "BORDER")
        tex:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
        t[#t + 1] = tex
        return tex
    end
    local top, bottom, left, right = edge(), edge(), edge(), edge()
    top:SetPoint("TOPLEFT", -inset, inset); top:SetPoint("TOPRIGHT", inset, inset); top:SetHeight(1)
    bottom:SetPoint("BOTTOMLEFT", -inset, -inset); bottom:SetPoint("BOTTOMRIGHT", inset, -inset); bottom:SetHeight(1)
    left:SetPoint("TOPLEFT", -inset, inset); left:SetPoint("BOTTOMLEFT", -inset, -inset); left:SetWidth(1)
    right:SetPoint("TOPRIGHT", inset, inset); right:SetPoint("BOTTOMRIGHT", inset, -inset); right:SetWidth(1)
    frame.SetBorderColor = function(_, r, g, b, a)
        for _, tex in ipairs(t) do tex:SetColorTexture(r, g, b, a or 1) end
    end
    return t
end

function S.Fill(frame, color, layer)
    local tex = frame:CreateTexture(nil, layer or "BACKGROUND")
    tex:SetAllPoints()
    tex:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
    return tex
end

function S.Panel(parent, color, name)
    local f = CreateFrame("Frame", name, parent)
    f.bg = S.Fill(f, color or S.C.bg)
    S.Border(f)
    return f
end

-- кнопка: тёмный фон, рамка, подсветка при наведении, выбранное состояние цветом класса
function S.Button(parent, text, w, h, size)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w or 100, h or 22)
    b.bg = S.Fill(b, S.C.panel2)
    S.Border(b)
    b.hover = b:CreateTexture(nil, "HIGHLIGHT")
    b.hover:SetAllPoints()
    b.hover:SetColorTexture(1, 1, 1, 0.06)
    b.label = S.Text(b, size or 11)
    b.label:SetPoint("CENTER")
    b.label:SetJustifyH("CENTER")
    b.label:SetText(text or "")
    b:SetFontString(b.label)
    b.bar = b:CreateTexture(nil, "ARTWORK")
    b.bar:SetPoint("BOTTOMLEFT", 1, 1)
    b.bar:SetPoint("BOTTOMRIGHT", -1, 1)
    b.bar:SetHeight(2)
    b.bar:Hide()
    function b:SetLabel(t) self.label:SetText(t) end
    function b:SetSelected(sel)
        local a = S.Accent()
        if sel then
            self.bar:SetColorTexture(a[1], a[2], a[3], 1)
            self.bar:Show()
            self.label:SetTextColor(a[1], a[2], a[3])
            self.bg:SetColorTexture(0.14, 0.14, 0.16, 1)
        else
            self.bar:Hide()
            self.label:SetTextColor(S.C.text[1], S.C.text[2], S.C.text[3])
            self.bg:SetColorTexture(S.C.panel2[1], S.C.panel2[2], S.C.panel2[3], 1)
        end
    end
    function b:SetDim(dim)
        local c = dim and S.C.dim or S.C.text
        self.label:SetTextColor(c[1], c[2], c[3])
    end
    return b
end

-- вкладка слева: полоска цвета класса у левого края
function S.Tab(parent, text, w, h)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(w or 100, h or 26)
    b.bg = S.Fill(b, { 0, 0, 0, 0 })
    b.hover = b:CreateTexture(nil, "HIGHLIGHT")
    b.hover:SetAllPoints()
    b.hover:SetColorTexture(1, 1, 1, 0.05)
    b.bar = b:CreateTexture(nil, "ARTWORK")
    b.bar:SetPoint("TOPLEFT")
    b.bar:SetPoint("BOTTOMLEFT")
    b.bar:SetWidth(3)
    b.label = S.Text(b, 12)
    b.label:SetPoint("LEFT", 12, 0)
    b.label:SetText(text)
    function b:SetSelected(sel)
        local a = S.Accent()
        if sel then
            self.bar:SetColorTexture(a[1], a[2], a[3], 1)
            self.bg:SetColorTexture(1, 1, 1, 0.06)
            self.label:SetTextColor(1, 1, 1)
        else
            self.bar:SetColorTexture(0, 0, 0, 0)
            self.bg:SetColorTexture(0, 0, 0, 0)
            self.label:SetTextColor(S.C.dim[1], S.C.dim[2], S.C.dim[3])
        end
    end
    return b
end

function S.Close(parent)
    local b = CreateFrame("Button", nil, parent)
    b:SetSize(22, 22)
    b.label = S.Text(b, 16, S.C.dim)
    b.label:SetPoint("CENTER", 0, 1)
    b.label:SetText("x")
    b:SetScript("OnEnter", function(self) self.label:SetTextColor(1, 0.4, 0.4) end)
    b:SetScript("OnLeave", function(self) self.label:SetTextColor(S.C.dim[1], S.C.dim[2], S.C.dim[3]) end)
    b:SetScript("OnClick", function() parent:Hide() end)
    return b
end

function S.EditBox(parent, h)
    local e = CreateFrame("EditBox", nil, parent)
    e:SetHeight(h or 22)
    e.bg = S.Fill(e, { 0.03, 0.03, 0.04, 1 })
    S.Border(e)
    e:SetFont(FONT, 11, "")
    e:SetTextColor(S.C.text[1], S.C.text[2], S.C.text[3])
    e:SetTextInsets(6, 6, 0, 0)
    e:SetAutoFocus(false)
    e:SetScript("OnEditFocusGained", function(self)
        local a = S.Accent()
        self:SetBorderColor(a[1], a[2], a[3], 1)
    end)
    e:SetScript("OnEditFocusLost", function(self)
        local c = S.C.border
        self:SetBorderColor(c[1], c[2], c[3], 1)
    end)
    return e
end

-- прокрутка со своей тонкой полосой
function S.Scroll(parent)
    local sf = CreateFrame("ScrollFrame", nil, parent)
    local content = CreateFrame("Frame", nil, sf)
    content:SetSize(10, 10)
    sf:SetScrollChild(content)

    local track = CreateFrame("Frame", nil, parent)
    track:SetWidth(4)
    track:SetPoint("TOPLEFT", sf, "TOPRIGHT", 6, 0)
    track:SetPoint("BOTTOMLEFT", sf, "BOTTOMRIGHT", 6, 0)
    S.Fill(track, { 1, 1, 1, 0.05 })

    local thumb = CreateFrame("Frame", nil, track)
    thumb:SetWidth(4)
    thumb.tex = S.Fill(thumb, { 1, 1, 1, 0.25 })
    thumb:EnableMouse(true)

    local function Update()
        local range = sf:GetVerticalScrollRange()
        local h = track:GetHeight()
        if range <= 0 or h <= 0 then
            thumb:Hide()
            return
        end
        thumb:Show()
        local visible = sf:GetHeight()
        local th = math.max(24, h * visible / (visible + range))
        thumb:SetHeight(th)
        local pos = sf:GetVerticalScroll() / range
        thumb:ClearAllPoints()
        thumb:SetPoint("TOP", track, "TOP", 0, -(h - th) * pos)
    end

    sf:EnableMouseWheel(true)
    sf:SetScript("OnMouseWheel", function(self, delta)
        local range = self:GetVerticalScrollRange()
        self:SetVerticalScroll(math.max(0, math.min(range, self:GetVerticalScroll() - delta * 40)))
        Update()
    end)
    sf:SetScript("OnScrollRangeChanged", function(self)
        local range = self:GetVerticalScrollRange()
        if self:GetVerticalScroll() > range then self:SetVerticalScroll(range) end
        Update()
    end)
    sf:SetScript("OnSizeChanged", Update)

    -- перетаскивание ползунка
    thumb:SetScript("OnMouseDown", function(self)
        local _, cy = GetCursorPosition()
        self.startY = cy / self:GetEffectiveScale()
        self.startScroll = sf:GetVerticalScroll()
        self:SetScript("OnUpdate", function()
            local _, y = GetCursorPosition()
            y = y / self:GetEffectiveScale()
            local range = sf:GetVerticalScrollRange()
            local free = track:GetHeight() - self:GetHeight()
            if free > 0 then
                local v = self.startScroll + (self.startY - y) / free * range
                sf:SetVerticalScroll(math.max(0, math.min(range, v)))
                Update()
            end
        end)
    end)
    thumb:SetScript("OnMouseUp", function(self) self:SetScript("OnUpdate", nil) end)

    sf.content = content
    sf.UpdateThumb = Update
    return sf
end

-- горизонтальная полоска значения (для характеристик и оценок)
function S.Bar(parent, h)
    local f = CreateFrame("Frame", nil, parent)
    f:SetHeight(h or 6)
    S.Fill(f, { 1, 1, 1, 0.06 })
    f.fill = f:CreateTexture(nil, "ARTWORK")
    f.fill:SetPoint("TOPLEFT")
    f.fill:SetPoint("BOTTOMLEFT")
    f.mark = f:CreateTexture(nil, "OVERLAY")
    f.mark:SetWidth(2)
    f.mark:SetPoint("TOP", f, "TOPLEFT", 0, 2)
    f.mark:SetPoint("BOTTOM", f, "BOTTOMLEFT", 0, -2)
    f.mark:SetColorTexture(1, 1, 1, 0.8)
    f.mark:Hide()
    -- value и mark — доли от 0 до 1
    function f:Set(value, color, mark, width)
        local w = width or self:GetWidth()
        value = math.max(0, math.min(1, value or 0))
        self.fill:SetWidth(math.max(1, w * value))
        local c = color or S.Accent()
        self.fill:SetColorTexture(c[1], c[2], c[3], 0.9)
        if mark then
            self.mark:ClearAllPoints()
            self.mark:SetPoint("TOP", self, "TOPLEFT", w * math.max(0, math.min(1, mark)), 2)
            self.mark:SetPoint("BOTTOM", self, "BOTTOMLEFT", w * math.max(0, math.min(1, mark)), -2)
            self.mark:Show()
        else
            self.mark:Hide()
        end
    end
    return f
end


-- ползунок: тонкая дорожка и прямоугольный бегунок цвета класса
function S.SliderBar(parent)
    local s = CreateFrame("Slider", nil, parent)
    s:SetOrientation("HORIZONTAL")
    s:SetHeight(14)
    local track = s:CreateTexture(nil, "BACKGROUND")
    track:SetPoint("LEFT", 0, 0)
    track:SetPoint("RIGHT", 0, 0)
    track:SetHeight(4)
    track:SetColorTexture(1, 1, 1, 0.1)
    local a = S.Accent()
    local thumb = s:CreateTexture(nil, "OVERLAY")
    thumb:SetSize(8, 14)
    thumb:SetColorTexture(a[1], a[2], a[3], 1)
    s:SetThumbTexture(thumb)
    return s
end

-- галочка: квадрат с рамкой, внутри квадрат цвета класса
function S.Check(parent)
    local cb = CreateFrame("CheckButton", nil, parent)
    cb:SetSize(16, 16)
    S.Fill(cb, { 0.03, 0.03, 0.04, 1 })
    S.Border(cb)
    local a = S.Accent()
    local mark = cb:CreateTexture(nil, "ARTWORK")
    mark:SetPoint("TOPLEFT", 3, -3)
    mark:SetPoint("BOTTOMRIGHT", -3, 3)
    mark:SetColorTexture(a[1], a[2], a[3], 1)
    cb:SetCheckedTexture(mark)
    local hl = cb:CreateTexture(nil, "HIGHLIGHT")
    hl:SetAllPoints()
    hl:SetColorTexture(1, 1, 1, 0.08)
    return cb
end

-- полоса заголовка окна с линией цвета класса
function S.HeaderStrip(win, height)
    local head = CreateFrame("Frame", nil, win)
    head:SetPoint("TOPLEFT", 1, -1)
    head:SetPoint("TOPRIGHT", -1, -1)
    head:SetHeight(height or 34)
    S.Fill(head, S.C.panel)
    local a = S.Accent()
    local line = head:CreateTexture(nil, "ARTWORK")
    line:SetPoint("BOTTOMLEFT")
    line:SetPoint("BOTTOMRIGHT")
    line:SetHeight(1)
    line:SetColorTexture(a[1], a[2], a[3], 0.6)
    return head
end

-- переключатель языка RU / EN (перезагружает интерфейс)
function S.LangSwitch(parent, ns)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(58, 20)
    for i, code in ipairs({ "ru", "en" }) do
        local b = S.Button(f, code:upper(), 28, 20, 10)
        b:SetPoint("LEFT", (i - 1) * 30, 0)
        b:SetSelected(ns.lang == code)
        b:SetScript("OnClick", function()
            if ns.lang ~= code then ns.ChangeLanguage(code) end
        end)
        b:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
            GameTooltip:SetText(ns.L("Язык интерфейса") .. " / Language")
            GameTooltip:AddLine(ns.L("Переключение перезагрузит интерфейс."), 0.8, 0.8, 0.8, true)
            GameTooltip:Show()
        end)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    return f
end
