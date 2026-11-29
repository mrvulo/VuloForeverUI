-- VuloForeverUI / Modules / QoL / Tracking
--
-- Minimap tracking the player switched on stays on: after dying, after a
-- relog, after anything else that took it away.
--
-- WHAT THE PLAYER WANTS
--
-- Only the player's own clicks say what is wanted. The client's tracking menu
-- (and every other place that changes tracking) goes through
-- C_Minimap.SetTracking or C_Minimap.ClearAllTracking; a post-hook on both
-- notes that the player changed something, and the tracking that is active a
-- moment later is what they want. A moment later, because a tracking spell
-- (Find Herbs) is a cast and turns another one off on its way. A death or a
-- logout takes tracking away without either call, so the wish stays.
--
-- Kept per character (VuloForeverUICharDB.tracking): Find Herbs belongs to
-- the herbalist, not to the profile.
--
-- BRINGING IT BACK
--
-- Out of combat, alive, and not more often than every RETRY seconds per
-- entry, so a cast the client turns down cannot become a loop. A few tries,
-- then it waits for the next event to start again.
local _, ns = ...

local QoL = ns.QoL
local Tracking = QoL.RegisterPart("tracking", {})
QoL.Tracking = Tracking

local SETTLE = 1.5      -- seconds after the player's click before we look
local RETRY  = 10       -- seconds between two tries for the same entry
local TRIES  = 4        -- tries per entry until the next event

local isSecret = ns.IsSecret

local function on()
    return QoL.mod.active and QoL.db().professions.keepTracking ~= false
end

local function store() return VuloForeverUICharDB end

-- spell tracking by spell, the rest by filter, the name as a last resort
local function keyOf(index)
    local f = C_Minimap.GetTrackingFilter(index)
    if f and type(f.spellID) == "number" and not isSecret(f.spellID) then return "s" .. f.spellID end
    if f and type(f.filterID) == "number" and not isSecret(f.filterID) then return "f" .. f.filterID end
    local info = C_Minimap.GetTrackingInfo(index)
    local name = info and info.name
    if type(name) == "string" and not isSecret(name) then return "n" .. name end
    return nil
end

-- key -> index for every entry, and which are on; nil when anything is unreadable
local function readAll()
    local n = C_Minimap.GetNumTrackingTypes()
    -- 0 early in a login: the list is not there yet, which is not "nothing on"
    if type(n) ~= "number" or isSecret(n) or n == 0 then return nil end
    local all, active = {}, {}
    for i = 1, n do
        local info = C_Minimap.GetTrackingInfo(i)
        if info then
            if isSecret(info.active) then return nil end
            local key = keyOf(i)
            if key then
                all[key] = i
                if info.active then active[key] = true end
            end
        end
    end
    return all, active
end

-- ------------------------------------------------------------ the wish --

local settleAt, restoring = 0, false

local function snapshot()
    local c = store()
    if not c then return end
    local _, active = readAll()
    if active then c.tracking = active end
end

local function noteClick()
    if restoring or not on() then return end
    settleAt = GetTime() + SETTLE
    C_Timer.After(SETTLE + 0.05, function()
        if GetTime() >= settleAt and on() then snapshot() end
    end)
end

hooksecurefunc(C_Minimap, "SetTracking", noteClick)
hooksecurefunc(C_Minimap, "ClearAllTracking", noteClick)

-- --------------------------------------------------------- bring back --

local lastTry, tries = {}, {}
local queued = false
local check

local function blocked()
    if InCombatLockdown() then return true end
    local dead = UnitIsDeadOrGhost("player")
    if isSecret(dead) or dead then return true end
    return false
end

local function later(sec)
    if queued then return end
    queued = true
    C_Timer.After(sec, function() queued = false; check() end)
end

-- Something on that we were not told about: the player switched it on some
-- other way -- a tracking spell from the action bar does not pass the hook.
-- It joins the wish. A new tracking spell replaces the wished ones that are
-- off: the client runs one tracking spell at a time, and Find Minerals cast
-- on purpose must not be undone in favour of Find Herbs.
local function adopt(wish, active)
    local newSpell = false
    for key in pairs(active) do
        if not wish[key] then
            wish[key] = true
            if key:sub(1, 1) == "s" then newSpell = true end
        end
    end
    if not newSpell then return end
    for key in pairs(wish) do
        if key:sub(1, 1) == "s" and not active[key] then wish[key] = nil end
    end
end

check = function()
    if not on() or GetTime() < settleAt then return end
    local c = store()
    if not c then return end
    if c.tracking == nil then snapshot(); return end   -- first run: what is on now
    if blocked() then return end
    local all, active = readAll()
    if not all then return end
    adopt(c.tracking, active)
    local now, waiting = GetTime(), false
    for key in pairs(c.tracking) do
        local index = all[key]
        if index and not active[key] then
            tries[key] = tries[key] or 0
            if tries[key] < TRIES then
                if now - (lastTry[key] or 0) >= RETRY then
                    lastTry[key], tries[key] = now, tries[key] + 1
                    restoring = true
                    C_Minimap.SetTracking(index, true)
                    restoring = false
                end
                waiting = true
            end
        elseif active[key] then
            tries[key] = nil
        end
    end
    if waiting then later(RETRY + 0.5) end
end

-- A login, a resurrection or a fight's end is a new chance: the tries start
-- over. A tracking update does not -- our own try causes one.
local function onEvent(event)
    if event ~= "MINIMAP_UPDATE_TRACKING" then wipe(tries) end
    later(1)
end

local EVENTS = { "MINIMAP_UPDATE_TRACKING", "PLAYER_ENTERING_WORLD", "PLAYER_ALIVE",
                 "PLAYER_UNGHOST", "PLAYER_REGEN_ENABLED" }

function Tracking.Apply()
    local want = on()
    for _, e in ipairs(EVENTS) do QoL.SyncEvent(want, e, onEvent) end
    if want then later(1) end
end

function Tracking.Disable()
    for _, e in ipairs(EVENTS) do QoL.SyncEvent(false, e, onEvent) end
end
