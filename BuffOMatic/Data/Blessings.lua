-- the blessing families on WoW Forever (client 1.60.1, interface 16001). no WoW API in here, the offline tests load it
-- sources are in RESEARCH.md. short version:
--   three families at launch (Nov 2026): Might, Wisdom, Kings, each with a Greater (class-wide) version
--   Light, Sanctuary, Salvation (and the beta's "Salvation"/"Mass Salvation"/"Revoke") were removed before launch. left
--   out on purpose so the addon can never pick them
--   single and Greater both last 60 minutes, Greater ones eat a Symbol of Kings (item 21177)
--   spell ids are the Classic ones (Wowhead Forever has them with Forever data)
local _, ns = ...
local B = {}
ns.Blessings = B

B.CLIENT_LABEL = "WoW Forever 1.60.1"
B.SYMBOL_OF_KINGS = 21177
B.DEFAULT_DURATION = 3600

-- Stable family identifiers (never localized). Rank lists are ascending (rank 1 first).
B.FAMILIES = {
    KINGS = {
        single = { 20217 },            -- trained at 20 on Forever (no longer a talent)
        greater = { 25898 },           -- level 60
        singleDuration = 3600,
        greaterDuration = 3600,
        requiresMana = false,
        threatReducing = false,
        maintenance = true,
    },
    MIGHT = {
        single = { 19740, 19834, 19835, 19836, 19837, 19838, 25291 }, -- ranks 1-7
        greater = { 25782, 25916 },                                    -- ranks 1-2
        singleDuration = 3600,
        greaterDuration = 3600,
        requiresMana = false,
        threatReducing = false,
        maintenance = true,
    },
    WISDOM = {
        single = { 19742, 19850, 19852, 19853, 19854, 25290 },        -- ranks 1-6
        greater = { 25894, 25918 },                                    -- ranks 1-2
        singleDuration = 3600,
        greaterDuration = 3600,
        requiresMana = true,   -- mp5 is useless to rage/energy-only classes
        threatReducing = false,
        maintenance = true,
    },
}

-- Display order for UI lists.
B.ORDER = { "KINGS", "MIGHT", "WISDOM" }

-- Classes whose base resource is mana (druids keep a mana pool in forms).
B.MANA_CLASSES = {
    PALADIN = true, PRIEST = true, MAGE = true, WARLOCK = true,
    DRUID = true, HUNTER = true, SHAMAN = true,
}

-- non-paladin effects that don't stack with a family. [spellID] = "FAMILY", counts as "supplied by another source"
-- empty for now: the only claims I found (campfire buffs not stacking with Kings/Might) are from fan guides without
-- spell ids
B.EQUIVALENT_EFFECTS = {}

-- Reverse lookup: spellID -> { family, rank, greater }
B.byID = {}
local function index()
    for key, f in pairs(B.FAMILIES) do
        f.key = key
        for rank, id in ipairs(f.single) do B.byID[id] = { family = key, rank = rank, greater = false } end
        for rank, id in ipairs(f.greater) do B.byID[id] = { family = key, rank = rank, greater = true } end
    end
    for id, fam in pairs(B.EQUIVALENT_EFFECTS) do
        if not B.byID[id] then B.byID[id] = { family = fam, rank = 0, greater = false, external = true } end
    end
end
B.Reindex = index
index()

function B.FamilyOf(spellID)
    local e = spellID and B.byID[spellID]
    if e then return e.family, e end
    return nil
end

-- Natural full duration for a family (used when the aura does not report one).
function B.FullDuration(family, greater)
    local f = B.FAMILIES[family]
    if not f then return nil end
    if greater then return f.greaterDuration or B.DEFAULT_DURATION end
    return f.singleDuration or B.DEFAULT_DURATION
end
