-- GelbergGuide: строка на подсказке предмета («BiS M+ (Голова)», «аксессуар S в Рейд» и т.д.)
local ADDON_NAME, ns = ...
local L = ns.L

local IsSecret = issecretvalue or function() return false end

local function OnItemTooltip(tooltip, data)
    if not ns.db or not data then return end
    local id = data.id
    if id == nil or IsSecret(id) then return end
    local tags = ns.itemIndex[id]
    if not tags or #tags == 0 then return end
    tooltip:AddLine(L("|cff40c0ffГайд:|r ") .. table.concat(tags, ", "), 1, 1, 1, true)
end

function ns.InitTooltip()
    if TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall and Enum and Enum.TooltipDataType then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip, data)
            pcall(OnItemTooltip, tooltip, data)
        end)
    end
end
