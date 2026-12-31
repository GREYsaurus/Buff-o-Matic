-- default blessing priorities. change them in game with /bfm classprio, /bfm prio, /bfm assign (see README)
-- these are my judgment calls, not verified. what is verified (RESEARCH.md):
--   Kings  = +10% all stats (Forever: trained at 20, 60 min)
--   Might  = +133 attack power at max rank (Forever value, 60 min)
--   Wisdom = 40 mana per 5 sec at max rank (Forever value, 60 min)
--   one blessing per paladin per target, different paladins' blessings stack
-- why these defaults:
--   Kings first when the role is unknown, it helps everyone so it's the safest guess
--   physical damage (rogue, DPS warrior, ret/enhancement): Might first, the usual Classic way. Kings is close behind
--   healers: Wisdom, then Kings
--   pure casters never get Might
--   hunters: Might only adds melee AP in Classic. not checked on Forever, so it's last
--   tanks: Kings, then Might for threat. paladin tanks also want Wisdom
--   Wisdom gets filtered out for classes without mana, even if it's listed
--   nothing on Forever lowers threat right now (Salvation is gone). the engine's threatReducing flag is there in case one
--   comes back, so a tank never gets it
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

-- the ranked list for a class/role
-- classRoleOverrides: optional { [CLASS] = { [ROLE] = list } } from the saved settings
-- gives list, sourceCode ("CLASS_ROLE_OVERRIDE" | "DEFAULT" | "FALLBACK")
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
