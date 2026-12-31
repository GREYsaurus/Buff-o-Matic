-- when to refresh and when to warn. no WoW API
--   refresh when remaining < refreshThreshold (600 s), so exactly 10:00 doesn't count
--   "Rebuff soon" when remaining < warnThreshold (300 s), so exactly 5:00 doesn't warn
-- a blessing that lasts no longer than refreshThreshold would be due again right away (rebuff loop), so for those:
--   refresh = min(refreshThreshold, full * shortRefreshPct)   (default 20%)
--   warn    = min(warnThreshold,    full * shortWarnPct)      (default 10%)
-- everything lasts 60 min on Forever, so that's only a safety net
local _, ns = ...
local T = {}
ns.Thresholds = T

function T.Effective(fullDuration, s)
    local refresh = s.refreshThreshold
    local warn = s.warnThreshold
    local short = false
    if fullDuration and fullDuration > 0 and fullDuration <= s.refreshThreshold then
        short = true
        refresh = math.min(refresh, fullDuration * s.shortRefreshPct)
        warn = math.min(warn, fullDuration * s.shortWarnPct)
    end
    return { refresh = refresh, warn = warn, short = short, full = fullDuration }
end

function T.NeedsRefresh(remaining, eff)
    return remaining ~= nil and remaining < eff.refresh
end

function T.ShouldWarn(remaining, eff)
    return remaining ~= nil and remaining < eff.warn
end
