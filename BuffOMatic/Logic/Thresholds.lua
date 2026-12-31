-- when to refresh (under 10 min) and warn (under 5 min). no WoW API
-- short blessings use a percentage instead, else they'd be due again right away. just a safety net, all last 60 min now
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
