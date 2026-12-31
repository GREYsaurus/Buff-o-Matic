-- the secure buttons. the game does the cast. attributes only get written out of combat, a state driver clears them in it
-- careful: keep useOnKeyDown=false + "LeftButtonUp", else the ActionButtonUseKeyDown CVar makes it act on key down
local _, ns = ...
local SB = {}
ns.SecureButton = SB

local COMBAT_SNIPPET = [[
    if newstate == "combat" then
        self:SetAttribute("type", nil)
        self:SetAttribute("spell", nil)
        self:SetAttribute("unit", nil)
    end
]]

function SB.CreateMain(parent)
    local b = CreateFrame("Button", "BuffOMaticMainButton", parent, "SecureActionButtonTemplate, SecureHandlerStateTemplate")
    b:SetSize(40, 40)
    b:RegisterForClicks("LeftButtonUp")
    b:SetAttribute("useOnKeyDown", false)
    b:SetAttribute("_onstate-bomcombat", COMBAT_SNIPPET)
    RegisterStateDriver(b, "bomcombat", "[combat] combat; nocombat")
    b:SetScript("PreClick", function(self) ns.OnMainPreClick(self) end)
    ns.mainButton = b
    return b
end

-- optional button per member ("memberButtons"), with that member's blessing. set up out of combat, still works in combat
-- as a plain button for that unit token, just without smart selection
function SB.CreateRow(parent, i)
    local b = CreateFrame("Button", "BuffOMaticRow" .. i, parent, "SecureActionButtonTemplate")
    -- Left click = optional secure cast (type1 only); right click = settings menu.
    -- Right click has no secure action type, so it can never cast.
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:SetAttribute("useOnKeyDown", false)
    b:SetScript("PostClick", function(self, button)
        if button == "RightButton" and ns.UI and ns.UI.OpenMemberMenu then ns.UI.OpenMemberMenu(self) end
    end)
    return b
end

function SB.SetRowAction(b, unit, spellName)
    if InCombatLockdown() then return false end
    if unit and spellName then
        b:SetAttribute("type1", "spell")
        b:SetAttribute("spell", spellName)
        b:SetAttribute("unit", unit)
    else
        b:SetAttribute("type1", nil)
        b:SetAttribute("spell", nil)
        b:SetAttribute("unit", nil)
    end
    return true
end
