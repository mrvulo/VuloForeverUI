-- VuloForeverUI / Modules / QoL / SoftTarget
--
-- Who marks the object in front of the player: us, or another addon.
--
-- The gathering icon (Professions.lua), the sparkle (NodeSparkle.lua) and the
-- marked bobber (Fishing.lua) all rest on the client's soft-interact CVars, and
-- so does every other addon that lights up herbs, ore, chests or the bobber.
-- The values exist once. Two addons that each want their own rewrite them
-- against each other, until one gives up and says so in chat. So whenever such
-- an addon is loaded, it is the one that does the marking and we write nothing.
--
-- HOW IT IS RECOGNISED
--
-- Not by name: by what it does. Every CVar write is seen by a hook, and the call
-- stack says whose file it came from. Some of these CVars are also put back by
-- nameplate addons that mark nothing (NOT_TELLING); a write to one of the others
-- is an addon that marks objects. It is remembered for the account, so from the
-- next login on we stand back before the first write, not after a quarrel.
-- What the hook cannot see is a writer that copied C_CVar.SetCVar into a local
-- before this file loaded.
local _, ns = ...

local QoL = ns.QoL
local Soft = {}
QoL.SoftTarget = Soft

local TELLING, NOT_TELLING = true, false
local FAMILY = {
    softtargeticoninteract        = TELLING,
    softtargetinteractrange       = TELLING,
    softtargetinteractarc         = TELLING,
    softtargetinteractonlyinrange = TELLING,
    softtargetinteractrangeishard = TELLING,
    softtargetinteract             = NOT_TELLING,
    softtargeticongameobject       = NOT_TELLING,
    softtargetnameplateinteract    = NOT_TELLING,
    nameplategameobjectmaxdistance = NOT_TELLING,
}
local OURS = "VuloForeverUI"
local THIS_FILE = "SoftTarget%.lua"
local SETTLE = 1        -- seconds for the other addon to finish its own writes

local wrote = {}        -- addon folder -> { lower-case CVar = true }, this session
local marks = {}        -- addon folder -> true: wrote a telling one, this session
local ourIcon           -- what we last wrote to SoftTargetIconInteract

-- The addon whose code made the write: the topmost file of the stack that is
-- neither the client's own nor this one. nil = the client or the console.
local function writer()
    local stack = debugstack(2)
    if not ns.CanRead(stack) or type(stack) ~= "string" then return nil end
    for line in stack:gmatch("[^\n]+") do
        local folder, file = line:match("[Aa]dd[Oo]ns[/\\]([^/\\]+)[/\\]([^:%]\"]+)")
        if folder and not folder:find("^Blizzard_")
            and not (folder == OURS and file:find(THIS_FILE)) then
            return folder
        end
    end
end

-- Account-wide, written as soon as the saved settings are there: the first
-- writes come while addons are still loading.
local function remembered()
    local g = ns.db and ns.db.global
    if not g then return nil end
    if type(g.softTargetAddons) ~= "table" then g.softTargetAddons = {} end
    for folder in pairs(marks) do
        local known = g.softTargetAddons[folder]
        if type(known) ~= "table" then known = {}; g.softTargetAddons[folder] = known end
        for name in pairs(wrote[folder]) do known[name] = true end
    end
    return g.softTargetAddons
end

-- The folder name of a loaded addon that does the marking, or nil when it is
-- ours to do.
function Soft.Owner()
    if not QoL.db().professions.giveWay then return nil end
    for folder in pairs(remembered() or marks) do
        if C_AddOns.IsAddOnLoaded(folder) then return folder end
    end
end

function Soft.OwnerTitle()
    local folder = Soft.Owner()
    return folder and (C_AddOns.GetAddOnMetadata(folder, "Title") or folder)
end

-- Is this CVar in the hands of such an addon? Then not even the player's own
-- value is put back over it; the kept value waits until the addon is gone.
function Soft.Claimed(name)
    if not QoL.db().professions.giveWay then return false end
    name = name:lower()
    for folder, names in pairs(remembered() or {}) do
        if names[name] and C_AddOns.IsAddOnLoaded(folder) then return true end
    end
    return false
end

local pending
local function standBack()
    pending = nil
    if QoL.mod.active then QoL.Professions.Refresh() end
end

-- With a fishing pole in hand a write proves little: fishing addons borrow the
-- same CVars for a cast and mark no ore. Only switching off the icon we have
-- just switched on counts then.
local function telling(name, value)
    if FAMILY[name] ~= TELLING then return false end
    if not QoL.Fishing.PoleInHand() then return true end
    return name == "softtargeticoninteract" and ourIcon == 1 and tonumber(value) == 0
end

local function noted(name, value)
    if not ns.CanRead(name) or type(name) ~= "string" then return end
    name = name:lower()
    if FAMILY[name] == nil then return end
    if not ns.CanRead(value) then value = nil end
    local by = writer()
    if by == OURS then
        if name == "softtargeticoninteract" then ourIcon = tonumber(value) end
        return
    end
    if not by then return end
    wrote[by] = wrote[by] or {}
    wrote[by][name] = true
    if marks[by] or not telling(name, value) then return end
    marks[by] = true
    if not pending then
        pending = true
        C_Timer.After(SETTLE, standBack)
    end
end

-- The global SetCVar is Lua in this client and ends up here as well.
hooksecurefunc(C_CVar, "SetCVar", noted)
