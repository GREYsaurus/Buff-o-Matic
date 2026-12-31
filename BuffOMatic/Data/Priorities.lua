-- default blessing priorities, my judgment calls. change them with /bfm classprio, /bfm prio, /bfm assign
-- Kings when unsure, Might for physical damage, Wisdom for healers. hunters get Might last, not checked on Forever
local _, ns = ...
local P = {}
ns.Priorities = P

P.ROLES = { "TANK", "HEALER", "DAMAGER", "NONE" }

-- [CLASS][ROLE] = ordered list. Missing roles fall back to NONE.
P.DEFAULTS = {
    WARRIOR = {
        TANK = { "KINGS", "MIGHT" },
        DAMAGER = { "MIGHT", "KINGS" },
        NONE = { "KINGS", "MIGHT" },   -- don't assume every warrior is a tank (or DPS)
    },
    ROGUE = {
        NONE = { "MIGHT", "KINGS" },
    },
    HUNTER = {
        NONE = { "KINGS", "WISDOM", "MIGHT" },
    },
    MAGE = {
        NONE = { "KINGS", "WISDOM" },
    },
    WARLOCK = {
        NONE = { "KINGS", "WISDOM" },
    },
    PRIEST = {
        HEALER = { "WISDOM", "KINGS" },
        NONE = { "KINGS", "WISDOM" },
    },
    DRUID = {
        TANK = { "KINGS", "MIGHT" },
        HEALER = { "WISDOM", "KINGS" },
        DAMAGER = { "KINGS", "MIGHT", "WISDOM" },  -- cat vs moonkin unknown: Kings is safe
        NONE = { "KINGS", "WISDOM", "MIGHT" },
    },
    PALADIN = {
        TANK = { "KINGS", "WISDOM", "MIGHT" },
        HEALER = { "WISDOM", "KINGS" },
        DAMAGER = { "MIGHT", "KINGS", "WISDOM" },
        NONE = { "KINGS", "WISDOM", "MIGHT" },
    },
    SHAMAN = {
        HEALER = { "WISDOM", "KINGS" },
        DAMAGER = { "KINGS", "MIGHT", "WISDOM" },
        NONE = { "KINGS", "WISDOM", "MIGHT" },
    },
}

P.FALLBACK = { "KINGS" }

local function copy(list)
    local out = {}
    for i = 1, #list do out[i] = list[i] end
    return out
end

-- the ranked list for a class/role, and where it came from. classRoleOverrides is { [CLASS] = { [ROLE] = list } }
function P.Resolve(class, role, classRoleOverrides)
    role = role or "NONE"
    local o = classRoleOverrides and class and classRoleOverrides[class]
    if o then
        if o[role] and #o[role] > 0 then return copy(o[role]), "CLASS_ROLE_OVERRIDE" end
        if o.NONE and #o.NONE > 0 and not (P.DEFAULTS[class] and P.DEFAULTS[class][role]) then
            return copy(o.NONE), "CLASS_ROLE_OVERRIDE"
        end
    end
    local d = class and P.DEFAULTS[class]
    if d then
        if d[role] then return copy(d[role]), "DEFAULT" end
        if d.NONE then return copy(d.NONE), "DEFAULT" end
    end
    return copy(P.FALLBACK), "FALLBACK"
end
