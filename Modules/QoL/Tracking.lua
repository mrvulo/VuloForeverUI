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
-- Out of combat and alive. A tracking spell is a cast, and the client may
-- only cast it inside a key press or a click -- a call from an event or a
-- timer then does nothing, without an error. So the first try is direct;
-- when that leaves the entry off, the next key the player presses brings it
-- back (a keyboard frame that passes every key on, armed only out of combat).
-- At most TRIES tries per entry until a login, a resurrection or the end of a
-- fight; a tracking update never resets them, since our own try causes one.
-- Every try and its outcome go to the diagnostics log (/vfdiag, kind
-- "tracking").
local _, ns = ...

local QoL = ns.QoL
local Tracking = QoL.RegisterPart("tracking", {})
QoL.Tracking = Tracking

local SETTLE = 1.5      -- seconds after the player's click before we look
local VERIFY = 1.5      -- seconds after a try before we look whether it worked
local TRIES  = 4        -- tries per entry until the next event

local isSecret = ns.IsSecret

local function on()
    return QoL.mod.active and QoL.db().professions.keepTracking ~= false
end

local function store() return VuloForeverUICharDB end

local function note(text)
    if ns.Diag and ns.Diag.Note then ns.Diag.Note("tracking", text) end
end

local function keyList(set)
    local t = {}
    for k in pairs(set) do t[#t + 1] = k end
    table.sort(t)
    return table.concat(t, ",")
end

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
    if active then
        c.tracking = active
        note("wish: " .. keyList(active))
    end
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

local tries = {}
local direct = false        -- the direct try of this round is spent
local pendingVerify = false
local queued = false
local check, keys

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

-- Wished entries that are off and still have tries left: key -> index.
local function missing()
    local c = store()
    if not (c and c.tracking) then return nil end
    local all, active = readAll()
    if not all then return nil end
    adopt(c.tracking, active)
    local list, any = {}, false
    for key in pairs(c.tracking) do
        local index = all[key]
        if index and not active[key] then
            if (tries[key] or 0) < TRIES then list[key] = index; any = true end
        elseif active[key] then
            tries[key] = nil
        end
    end
    return any and list or nil
end

local function tryAll(list, how)
    restoring = true
    for key, index in pairs(list) do
        tries[key] = (tries[key] or 0) + 1
        C_Minimap.SetTracking(index, true)
    end
    restoring = false
    note(how .. " try: " .. keyList(list))
    pendingVerify = true
    later(VERIFY)
end

-- The key press. Never swallows a key: propagation is set once, out of
-- combat, and stays; only EnableKeyboard is switched.
keys = CreateFrame("Frame", nil, UIParent)
keys:EnableKeyboard(false)
keys:SetScript("OnKeyDown", function(self)
    self:EnableKeyboard(false)
    if blocked() or not on() then return end
    local list = missing()
    if list then tryAll(list, "key") end
end)

local propagating = false
local function arm(on_)
    if not on_ then keys:EnableKeyboard(false); return end
    if InCombatLockdown() then return end
    if not propagating then keys:SetPropagateKeyboardInput(true); propagating = true end
    keys:EnableKeyboard(true)
end

check = function()
    if not on() or GetTime() < settleAt then arm(false); return end
    local c = store()
    if not c then return end
    if c.tracking == nil then snapshot(); return end   -- first run: what is on now
    if blocked() then arm(false); return end
    local list = missing()
    if pendingVerify then
        pendingVerify = false
        note(list and ("still off: " .. keyList(list)) or "back on")
    end
    if not list then arm(false); return end
    if not direct then
        direct = true
        tryAll(list, "direct")
        return
    end
    arm(true)
end

-- A login, a resurrection or a fight's end is a new chance: the tries start
-- over. A tracking update does not -- our own try causes one.
local function onEvent(event)
    if event == "PLAYER_REGEN_DISABLED" then arm(false); return end
    if event ~= "MINIMAP_UPDATE_TRACKING" then wipe(tries); direct = false end
    later(1)
end

local EVENTS = { "MINIMAP_UPDATE_TRACKING", "PLAYER_ENTERING_WORLD", "PLAYER_ALIVE",
                 "PLAYER_UNGHOST", "PLAYER_REGEN_ENABLED", "PLAYER_REGEN_DISABLED" }

function Tracking.Apply()
    local want = on()
    for _, e in ipairs(EVENTS) do QoL.SyncEvent(want, e, onEvent) end
    if want then later(1) else arm(false) end
end

function Tracking.Disable()
    for _, e in ipairs(EVENTS) do QoL.SyncEvent(false, e, onEvent) end
    arm(false)
end
