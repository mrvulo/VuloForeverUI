-- VuloForeverUI / Modules / QoL / Tracking
--
-- Tracking spells on the minimap stay on. Two switches (professions.*):
--
--   gatherTracking  Find Herbs / Find Minerals are on whenever the character
--                   has them. Nothing needs to be switched on first.
--   keepTracking    any other tracking spell the player switched on (Track
--                   Beasts, Find Treasure, ...) comes back when it went off.
--
-- Only spells are looked after. The filters in the same menu (mailbox, inn,
-- flight master) are saved by the client itself.
--
-- WHAT THE PLAYER WANTS
--
-- The client's tracking button plays its whole list back through
-- C_Minimap.SetTracking at every login, SPELLS_CHANGED and tracking update,
-- so a call says nothing about the player by itself. Taking it for a click
-- overwrote the wish with "off" at each login. A call counts as the player's
-- only while the tracking menu is open: with it open the client plays nothing
-- back. What is on a moment after the click is the wish; a moment later,
-- because a tracking spell is a cast and may turn another one off on its way.
--
-- Switching Find Herbs off in the menu holds until the next login or reload,
-- then it is switched on again.
--
-- Kept per character in VuloForeverUICharDB: tracking (the wish) and
-- gatherTracking (which of the two gathering spells was on last), both sets
-- of "s<spellID>".
--
-- BRINGING IT BACK
--
-- Out of combat, alive and not in the middle of a cast (the fishing line!).
-- The client may ignore a call that does not come from a key press or a
-- click, without an error. So the first try is direct; when that leaves the
-- spell off, the next key the player presses brings it back (a keyboard frame
-- that passes every key on, armed only out of combat). One spell per try: two
-- at once would meet the global cooldown. After TRIES tries a spell rests until
-- the last one is REST seconds old. Every try and its outcome go to the diagnostics log (/vfdiag, kind
-- "tracking").
local _, ns = ...

local QoL = ns.QoL
local Tracking = QoL.RegisterPart("tracking", {})
QoL.Tracking = Tracking

local SETTLE = 1.5      -- seconds after the player's click before we look
local VERIFY = 1.7      -- seconds after a try before we look whether it worked
local TRIES  = 4        -- tries per spell until the next event or REST
local REST   = 60       -- seconds after the last try until the count starts over
local BUSY   = 5        -- seconds until we look again after a cast or a flight

-- Find Herbs and Find Minerals, both ranks the client knows
local GATHER = { "s2383", "s8387", "s2580", "s8388" }
local IS_GATHER = {}
for _, key in ipairs(GATHER) do IS_GATHER[key] = true end

local isSecret = ns.IsSecret

local function keepOn()   return QoL.mod.active and QoL.db().professions.keepTracking ~= false end
local function gatherOn() return QoL.mod.active and QoL.db().professions.gatherTracking ~= false end
local function on()       return keepOn() or gatherOn() end

local function note(text)
    if ns.Diag and ns.Diag.Note then ns.Diag.Note("tracking", text) end
end

-- One of the two saved sets. Older versions kept filters in the wish as well.
local function saved(name)
    local c = VuloForeverUICharDB
    if not c then return nil end
    if type(c[name]) ~= "table" then c[name] = {} end
    for key in pairs(c[name]) do
        if type(key) ~= "string" or key:sub(1, 1) ~= "s" then c[name][key] = nil end
    end
    return c[name]
end

-- "s<spellID>" for a tracking spell, nil for a filter
local function keyOf(index)
    local f = C_Minimap.GetTrackingFilter(index)
    local id = f and f.spellID
    if isSecret(id) or type(id) ~= "number" then return nil end
    return "s" .. id
end

-- The tracking spells this character has (key -> index) and which are on;
-- nil when anything is unreadable.
local function readAll()
    local n = C_Minimap.GetNumTrackingTypes()
    -- 0 early in a login: the list is not there yet, which is not "nothing on"
    if isSecret(n) or type(n) ~= "number" or n == 0 then return nil end
    local all, active = {}, {}
    for i = 1, n do
        local key = keyOf(i)
        local info = key and C_Minimap.GetTrackingInfo(i)
        if info then
            if isSecret(info.active) then return nil end
            all[key] = i
            if info.active then active[key] = true end
        end
    end
    return all, active
end

local function gatherOf(set)
    local found
    for _, key in ipairs(GATHER) do
        if set[key] then found = found or {}; found[key] = true end
    end
    return found
end

-- ------------------------------------------------------------ the wish --

local later
local settleAt, clicks, restoring = 0, 0, false
local offByHand = false     -- gathering switched off in the menu, this session
local clickedOff = false    -- the last click on a gathering spell was "off"

local function menuOpen()
    local cluster = _G.MinimapCluster
    local button = cluster and cluster.Tracking and cluster.Tracking.Button
    return button and button.IsMenuOpen and button:IsMenuOpen() or false
end

local function snapshot()
    if not VuloForeverUICharDB then return end
    local all, active = readAll()
    if not all then return end
    VuloForeverUICharDB.tracking = active
    local found = gatherOf(active)
    if found then VuloForeverUICharDB.gatherTracking = found end
    offByHand = not found and clickedOff
    note("wish: " .. ns.SetKey(active) .. (offByHand and " (gathering off by hand)" or ""))
    later(0.1)
end

local function noteClick()
    if not on() then return end
    settleAt = GetTime() + SETTLE
    clicks = clicks + 1
    local mine = clicks
    C_Timer.After(SETTLE + 0.05, function()
        if mine == clicks and on() then snapshot() end
    end)
end

hooksecurefunc(C_Minimap, "SetTracking", function(index, wanted)
    if restoring or not menuOpen() then return end
    local key = keyOf(index)
    if not key then return end                  -- a filter is not our business
    if IS_GATHER[key] then clickedOff = not wanted end
    noteClick()
end)
hooksecurefunc(C_Minimap, "ClearAllTracking", function()
    if restoring or not menuOpen() then return end
    clickedOff = true
    noteClick()
end)

-- Something on that we were not told about: the player switched it on some
-- other way -- a tracking spell from the action bar opens no menu. It joins
-- the wish and replaces the wished spells that are off: Find Minerals cast on
-- purpose must not be undone in favour of Find Herbs.
local function adopt(active)
    local wish, gather = saved("tracking"), saved("gatherTracking")
    local new, newGather = false, false
    for key in pairs(active) do
        if not wish[key] then wish[key] = true; new = true end
        if IS_GATHER[key] then
            offByHand = false
            if not gather[key] then newGather = true end
        end
    end
    if new then
        for key in pairs(wish) do
            if not active[key] then wish[key] = nil end
        end
    end
    if newGather then VuloForeverUICharDB.gatherTracking = gatherOf(active) end
end

-- --------------------------------------------------------- bring back --

local tries, direct = {}, {}    -- per spell: tries spent, the direct one spent
local triedAt = {}              -- per spell: when the last one was
local trying                    -- the spell of the last try, until looked at
local check, keys

-- One look at a time, the earliest one asked for wins.
local dueAt, dueToken = nil, 0
later = function(sec)
    local at = GetTime() + sec
    if dueAt and dueAt <= at then return end
    dueAt, dueToken = at, dueToken + 1
    local mine = dueToken
    C_Timer.After(sec, function()
        if mine ~= dueToken then return end
        dueAt = nil
        check()
    end)
end

-- An event tells when these end.
local function blocked()
    if InCombatLockdown() then return true end
    local dead = UnitIsDeadOrGhost("player")
    return isSecret(dead) or dead or false
end

-- Nothing tells when these end: look again a little later.
local function busy()
    if UnitOnTaxi("player") then return true end
    local cast, channel = UnitCastingInfo("player"), UnitChannelInfo("player")
    return type(cast) ~= "nil" or type(channel) ~= "nil"
end

-- The gathering spells that should be on: the ones that were on last, or the
-- first this character has. Another tracking spell that is on, or about to
-- come back, is the player's choice: gathering does not push it out.
local function gatherWish(all, active, list)
    if not gatherOn() or offByHand then return {} end
    for key in pairs(active) do if not IS_GATHER[key] then return {} end end
    for key in pairs(list) do if not IS_GATHER[key] then return {} end end
    local last = saved("gatherTracking")
    for key in pairs(last) do if all[key] then return last end end
    for _, key in ipairs(GATHER) do if all[key] then return { [key] = true } end end
    return {}
end

-- The spells that should be on and are not: key -> index, or nil.
local function missing()
    if not VuloForeverUICharDB then return nil end
    local all, active = readAll()
    if not all then return nil end
    adopt(active)
    local list = {}
    local function add(set)
        for key in pairs(set) do
            if all[key] and not active[key] then list[key] = all[key] end
        end
    end
    if keepOn() then add(saved("tracking")) end
    add(gatherWish(all, active, list))
    return next(list) and list or nil
end

local function try(key, index, how)
    tries[key] = (tries[key] or 0) + 1
    trying, triedAt[key] = key, GetTime()
    restoring = true
    C_Minimap.SetTracking(index, true)
    restoring = false
    note(how .. " try " .. tries[key] .. ": " .. key)
    later(VERIFY)
end

-- The spell to try next, in a fixed order.
local function pick(list, test)
    local best
    for key in pairs(list) do
        if test(key) and (not best or key < best) then best = key end
    end
    return best
end
local function hasTries(key)
    if triedAt[key] and GetTime() - triedAt[key] >= REST then
        tries[key], direct[key], triedAt[key] = nil, nil, nil
    end
    return (tries[key] or 0) < TRIES
end
local function hasDirect(key) return hasTries(key) and not direct[key] end

-- The key press. Never swallows a key: propagation is set once, out of
-- combat, and stays; only EnableKeyboard is switched.
keys = CreateFrame("Frame", nil, UIParent)
keys:EnableKeyboard(false)
keys:SetScript("OnKeyDown", function(self)
    self:EnableKeyboard(false)
    if not on() or blocked() then return end
    if busy() then later(BUSY); return end
    local list = missing()
    local key = list and pick(list, hasTries)
    if key then try(key, list[key], "key") end
end)

local propagating = false
local function arm(on_)
    if not on_ then keys:EnableKeyboard(false); return end
    if InCombatLockdown() then return end
    if not propagating then keys:SetPropagateKeyboardInput(true); propagating = true end
    keys:EnableKeyboard(true)
end

check = function()
    arm(false)
    if not on() or GetTime() < settleAt or blocked() then return end
    -- an event brought us here before the last try had time to work
    local wait = trying and VERIFY - (GetTime() - triedAt[trying]) or 0
    if wait > 0.05 then later(wait); return end
    local list = missing()
    if trying then
        note((list and list[trying] and "still off: " or "back on: ") .. trying)
        trying = nil
    end
    if not list then return end
    if busy() then later(BUSY); return end
    local key = pick(list, hasDirect)
    if key then
        direct[key] = true
        try(key, list[key], "direct")
    elseif pick(list, hasTries) then
        arm(true)
    else
        later(REST)
    end
end

-- A login, a resurrection or a fight's end is a new chance: the tries start
-- over. The other events do not -- our own try causes a tracking update.
local FRESH = { PLAYER_ENTERING_WORLD = true, PLAYER_ALIVE = true,
                PLAYER_UNGHOST = true, PLAYER_REGEN_ENABLED = true }

local function onEvent(event)
    if event == "PLAYER_REGEN_DISABLED" then arm(false); return end
    if FRESH[event] then wipe(tries); wipe(direct) end
    later(1)
end

local EVENTS = { "MINIMAP_UPDATE_TRACKING", "SPELLS_CHANGED", "PLAYER_ENTERING_WORLD",
                 "PLAYER_ALIVE", "PLAYER_UNGHOST", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED" }

function Tracking.Apply()
    local want = on()
    for _, e in ipairs(EVENTS) do QoL.SyncEvent(want, e, onEvent) end
    if want then later(1) else arm(false) end
end

-- Switched in the options: a fresh start, an "off" from the menu included.
function Tracking.Restart()
    offByHand = false
    wipe(tries); wipe(direct)
    Tracking.Apply()
end

function Tracking.Disable()
    for _, e in ipairs(EVENTS) do QoL.SyncEvent(false, e, onEvent) end
    arm(false)
end
