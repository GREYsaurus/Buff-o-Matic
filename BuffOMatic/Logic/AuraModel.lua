-- turns raw aura entries into what each member is covered by. no WoW API
-- in (from Auras.lua, already checked for secret values):
--   { spellId = number|nil, casterKind = "me"|"other"|"unknown", casterName = string|nil,
--     expirationTime = number|nil, duration = number|nil, unreadable = bool }
-- out:
--   { mine = auraOrNil, others = { [FAMILY] = aura }, unreadable = bool }
--   aura = { family, rank, greater, casterKind, casterName, expirationTime, duration }
-- normal and Greater of a family share one key, they're one buff slot per caster
local _, ns = ...
local A = {}
ns.AuraModel = A
local B = ns.Blessings

local function better(a, b)
    -- Prefer the entry with known, later expiration; then higher rank.
    if not a then return b end
    if not b then return a end
    local ea, eb = a.expirationTime or -1, b.expirationTime or -1
    if ea ~= eb then return (ea > eb) and a or b end
    return ((a.rank or 0) >= (b.rank or 0)) and a or b
end

function A.Build(entries)
    local cov = { mine = nil, others = {}, unreadable = false }
    for i = 1, #entries do
        local e = entries[i]
        if e.unreadable then
            cov.unreadable = true
        else
            local fam, info = B.FamilyOf(e.spellId)
            if fam then
                local aura = {
                    family = fam,
                    rank = info.rank,
                    greater = info.greater,
                    external = info.external,
                    casterKind = info.external and "other" or e.casterKind,
                    casterName = e.casterName,
                    expirationTime = e.expirationTime,
                    duration = e.duration,
                }
                if aura.casterKind == "me" then
                    cov.mine = better(cov.mine, aura)
                else
                    local prev = cov.others[fam]
                    -- An "unknown" caster must never be hidden behind a known one.
                    if prev and prev.casterKind == "unknown" then
                        -- keep unknown
                    elseif aura.casterKind == "unknown" then
                        cov.others[fam] = aura
                    else
                        cov.others[fam] = better(prev, aura)
                    end
                end
            end
        end
    end
    return cov
end

function A.Remaining(aura, now)
    if not aura or not aura.expirationTime then return nil end
    return aura.expirationTime - now
end
