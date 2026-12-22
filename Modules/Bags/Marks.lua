-- VuloForeverUI / Modules / Bags / Marks
--
-- Two marks an item can carry: PINNED, which the player sets and which
-- survives a logout, and RECENT, which the bag notices by itself.
--
-- Recent is worked out per STACK, by the item's GUID, which the client keeps
-- for a stack as long as it exists: a potion stack that is used from, moved
-- or sorted is the same stack, and only a stack the bags have not held before
-- -- or one that grew -- is news. There is no event that says "this item is
-- new", only BAG_UPDATE_DELAYED, so the scan after it IS the mechanism. It
-- lives for the session only: an item that was new yesterday is not news
-- today, and writing it out would only make the saved variables grow.
local _, ns = ...
local Bags = ns.Bags

local Marks = {}
Bags.Marks = Marks

local known = {}       -- guid -> stack count at the last scan it was in (whole session)
local totals = {}      -- itemID -> count at the last scan
local bankTotals       -- the same for the bank, nil when the last scan could not see it
local slotGuid = {}    -- [bag][slot] -> guid, from the last scan
local fresh = {}       -- guid -> when it became new
local primed = false   -- the first scan only fills `known`
local quietUntil = 0   -- scans before this only fill `known`, too

-- ---------------------------------------------------------------- pinned --

local function store()
    local db = Bags.db()
    local t = db.pinned
    if type(t) ~= "table" then t = {}; db.pinned = t end
    return t
end

function Marks.IsPinned(itemID)
    if type(itemID) ~= "number" then return false end
    return store()[tostring(itemID)] == true
end

-- The key is a STRING. A saved variables table with number keys comes back
-- from the client as a mixed table, and a pin set on 6948 was then looked up
-- under "6948" and lost at the next login.
function Marks.TogglePin(itemID)
    if type(itemID) ~= "number" then return end
    local t = store()
    local key = tostring(itemID)
    t[key] = (t[key] == nil) and true or nil
    Bags.Refresh()
end

-- ---------------------------------------------------------------- recent --

-- How long something counts as new, in minutes, from the options. Hovering
-- the item ends it sooner: once the player has looked at it, it is not news.
local function window()
    return (tonumber(Bags.db().recentMinutes) or 5) * 60
end

local function guidAt(bag, slot)
    local t = slotGuid[bag]
    return t and t[slot]
end

function Marks.IsRecent(bag, slot)
    local guid = guidAt(bag, slot)
    local at = guid and fresh[guid]
    if not at then return false end
    if GetTime() - at > window() then
        fresh[guid] = nil
        return false
    end
    return true
end

-- The item under the mouse has been seen. Its border goes now; the shelf it
-- sits on follows at the next layout, not under the cursor.
function Marks.Acknowledge(bag, slot)
    local guid = guidAt(bag, slot)
    if not (guid and fresh[guid]) then return end
    fresh[guid] = nil
    Bags.Repaint()
end

-- A GUID we may use as a table key: a plain string, or nothing.
local function readGuid(loc)
    local guid = C_Item.GetItemGUID(loc)
    if ns.IsSecret(guid) or type(guid) ~= "string" or guid == "" then return nil end
    return guid
end

-- Scratch tables, reused by every scan: the counts and slots are double
-- buffered (the last scan's stay readable until the new one is complete),
-- the stacks are three parallel arrays instead of a table per stack.
local spareCounts, spareSlots = {}, {}
local stackGuid, stackId, stackCount = {}, {}, {}
local present, unread = {}, {}

-- What the character wears, the equipped bags included, is no news when it
-- comes off: it is learned here as if it lay in a bag, and counted with the
-- rest, so neither half of the test below sees a change of clothes.
local wornLoc

local function learnWorn(inv, counts)
    if wornLoc then wornLoc:SetEquipmentSlot(inv)
    else wornLoc = ItemLocation:CreateFromEquipmentSlot(inv) end
    if not C_Item.DoesItemExist(wornLoc) then return end
    local id = GetInventoryItemID("player", inv)
    if type(id) ~= "number" then return end
    local count = tonumber(C_Item.GetStackCount(wornLoc)) or 1
    counts[id] = (counts[id] or 0) + count
    local guid = readGuid(wornLoc)
    if guid then known[guid] = count end
end

local function scanWorn(counts)
    for inv = 1, 19 do learnWorn(inv, counts) end
    for bag = 1, (NUM_BAG_SLOTS or 4) do
        local ok, inv = pcall(C_Container.ContainerIDToInventoryID, bag)
        if ok and type(inv) == "number" then learnWorn(inv, counts) end
    end
end

-- The bank, while the player stands at it: what lies there is known, so taking
-- it out is no news either. Asked of the client, as Context.lua does. nil away
-- from the bank.
local PIT = Enum.PlayerInteractionType or {}

local function scanBank()
    local ask, open = C_PlayerInteractionManager.IsInteractingWithNpcOfType, false
    for _, t in ipairs({ PIT.Banker or false, PIT.CharacterBanker or false }) do
        if t and ask(t) then open = true end
    end
    if not open then return nil end
    local held = {}
    for _, bag in ipairs(Bags.BankBags()) do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local id = C_Container.GetContainerItemID(bag, slot)
            local loc = type(id) == "number" and ns.BagSlotLocation(bag, slot)
            if loc and C_Item.DoesItemExist(loc) then
                local count = tonumber(C_Item.GetStackCount(loc)) or 1
                held[id] = (held[id] or 0) + count
                local guid = readGuid(loc)
                if guid then known[guid] = count end
            end
        end
    end
    return held
end

-- One pass over the bags. A stack is new when the bags have not held it
-- before, or when it grew -- AND the player owns more of that item than at
-- the last pass. The second half keeps the bookkeeping quiet: a split makes a
-- stack with a new GUID, a merge makes one grow, a bag that drops out of one
-- pass comes back; none of them changes how many the player has.
-- The first pass after a login only primes, because otherwise every item a
-- player owns would be "just picked up".
function Marks.Scan()
    local now, counts, slots = GetTime(), spareCounts, spareSlots
    wipe(counts); wipe(unread)
    for _, t in pairs(slots) do wipe(t) end
    local n = 0
    for _, bag in ipairs(ns.CarriedBags()) do
        local inBag = slots[bag]
        if not inBag then inBag = {}; slots[bag] = inBag end
        -- Item ID and stack count straight from the slot, through the one
        -- shared location: the info table the client builds per slot was the
        -- rest of the garbage after the location objects were gone.
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local id = C_Container.GetContainerItemID(bag, slot)
            local loc = type(id) == "number" and ns.BagSlotLocation(bag, slot)
            if loc and C_Item.DoesItemExist(loc) then
                local count = tonumber(C_Item.GetStackCount(loc)) or 1
                counts[id] = (counts[id] or 0) + count
                local guid = readGuid(loc)
                if guid then
                    inBag[slot] = guid
                    n = n + 1
                    stackGuid[n], stackId[n], stackCount[n] = guid, id, count
                else
                    unread[id] = true
                end
            end
        end
    end

    -- An empty scan (at login, or bags reporting nothing for a moment) marks
    -- nothing and keeps the old snapshot: replacing it would make the next
    -- full scan mark everything the player owns.
    if next(counts) == nil then return end
    scanWorn(counts)

    -- Part of a bank stack comes out as a stack of its own or tops up one in
    -- the bags: only the sum over both tells it from loot. Compared only
    -- between two passes that both saw the bank.
    local held = scanBank()
    local both = held and bankTotals
    local function grew(id)
        local have, before = counts[id], totals[id] or 0
        if both then have, before = have + (held[id] or 0), before + (bankTotals[id] or 0) end
        return have > before
    end

    wipe(present)
    local judge = primed and now >= quietUntil
    for i = 1, n do
        local guid, id, count = stackGuid[i], stackId[i], stackCount[i]
        if judge then
            local before = known[guid]
            if (before == nil or count > before) and grew(id) then
                fresh[guid] = now
            end
        end
        known[guid] = count
        present[guid] = true
    end
    for guid in pairs(fresh) do
        if not present[guid] then fresh[guid] = nil end
    end

    -- An item with a stack whose GUID could not be read keeps the total it
    -- had: the stack is judged at the next pass that can see it, and against
    -- what the player had before, not against a total it already counted in.
    for id in pairs(unread) do counts[id] = totals[id] end
    spareCounts, spareSlots = totals, slotGuid
    totals, slotGuid = counts, slots
    bankTotals = held
    -- An empty scan primes nothing: at a fresh login the addon loads before
    -- the client has filled the bags, and a snapshot of nothing made every
    -- item the player owns "just picked up" at the first bag update.
    primed = true
end

-- The bags fill bag by bag after a loading screen, over several updates. For
-- a moment after one, a scan only learns what is there.
function Marks.Quiet(seconds)
    quietUntil = GetTime() + (seconds or 5)
end
