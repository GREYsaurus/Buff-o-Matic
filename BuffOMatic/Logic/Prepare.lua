-- puts the next cast on the secure button. button and api are passed in so tests can fake combat lockdown
--   never touch protected attributes while api.inCombat() is true
--   the UI shows exactly the action last applied (ns.prepared)
--   an action belongs to a GUID. Validate() rejects it if the unit token now points at someone else (party reorder)
local _, ns = ...
local Pr = {}
ns.Prepare = Pr

-- action = { guid, unit, family, spellName, spellID, greater, affected } or nil
function Pr.Apply(button, action, api)
    if api.inCombat() then return false, "COMBAT" end
    if action then
        button:SetAttribute("type", "spell")
        button:SetAttribute("spell", action.spellName)
        button:SetAttribute("unit", action.unit)
    else
        button:SetAttribute("type", nil)
        button:SetAttribute("spell", nil)
        button:SetAttribute("unit", nil)
    end
    return true
end

function Pr.Validate(action, guidForUnit)
    return action ~= nil and guidForUnit ~= nil and guidForUnit == action.guid
end
