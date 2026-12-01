-- VuloForeverUI / Modules / Reminder / Supplies
--
-- What the "Possible buffs" window recommends, per role. Item and spell IDs
-- and required levels are checked against the client's item and spell tables
-- (2026-10-10); a wrong one would show the wrong name, so nothing here is
-- typed from memory.
--
-- A CHAIN is one buff in several ranks, best first, each { itemID, level }.
-- The window shows the best rank the character may use; a chain with no
-- usable rank is left out, so a level 20 character sees level 20 things.
--
--   cat      weapon, flask, elixir, food, scroll, other, potion
--   roles    set of roles it is for; nil = every role
--   mana     only for a class that has mana
--   class    only for these classes;  noClass: never for these
--   weapon   "edge" / "blunt": only for that kind of main-hand weapon
--   from     not before this character level (end-game items with no level)
--   kind     "heal" / "mana": the two potion chains the macro factory reads
--            (Modules/QoL/Macros.lua)
local _, ns = ...
local L = ns.L
local R = ns.Reminder

R.ROLES = {
    { value = "melee",  text = "Melee damage" },
    { value = "ranged", text = "Ranged damage" },
    { value = "caster", text = "Spell damage" },
    { value = "healer", text = "Healer" },
    { value = "tank",   text = "Tank" },
}

-- The guess before the player picks; Forever does not reliably name a spec.
R.ROLE_DEFAULT = {
    WARRIOR = "melee", ROGUE = "melee", HUNTER = "ranged", MAGE = "caster",
    WARLOCK = "caster", PRIEST = "healer", DRUID = "healer", SHAMAN = "healer",
    PALADIN = "healer",
}

local function set(...)
    local t = {}
    for _, k in ipairs({ ... }) do t[k] = true end
    return t
end

local M, RA, C, H, T = "melee", "ranged", "caster", "healer", "tank"

-- the generic Well Fed foods (stamina and spirit) a character finds while levelling
local FOOD_BASE = { { 18045, 40 }, { 12210, 25 }, { 3727, 15 }, { 6888, 1 } }
local FOOD_MANA = { { 13931, 35 }, { 21217, 30 }, { 21072, 10 } }

local function chain(best, rest)
    local t = { unpack(best) }
    for _, v in ipairs(rest) do t[#t + 1] = v end
    return t
end

R.SUPPLIES = {
    -- weapons: poisons for rogues, stones for blades and blunt weapons, oils
    { cat = "weapon", class = set("ROGUE"), items = {
        { 8928, 60 }, { 8927, 52 }, { 8926, 44 }, { 6950, 36 }, { 6949, 28 }, { 6947, 20 } } },  -- Instant Poison
    { cat = "weapon", class = set("ROGUE"), items = {
        { 20844, 60 }, { 8985, 54 }, { 8984, 46 }, { 2893, 38 }, { 2892, 30 } } },               -- Deadly Poison
    { cat = "weapon", roles = set(M, T), items = { { 18262, 50 } } },
    { cat = "weapon", roles = set(M, T), weapon = "edge", items = {
        { 12404, 35 }, { 7964, 25 }, { 2871, 15 }, { 2863, 5 }, { 2862, 1 } } },                 -- sharpening stones
    { cat = "weapon", roles = set(M, T), weapon = "blunt", items = {
        { 12643, 35 }, { 7965, 25 }, { 3241, 15 }, { 3240, 5 }, { 3239, 1 } } },                  -- weightstones
    { cat = "weapon", roles = set(C), items = { { 20749, 45 }, { 20750, 40 }, { 20746, 30 }, { 20744, 5 } } },  -- wizard oil
    { cat = "weapon", roles = set(H), items = { { 20748, 45 }, { 20747, 40 }, { 20745, 20 } } },               -- mana oil

    -- flasks
    { cat = "flask", roles = set(M, RA, T), items = { { 13510, 50 } } },   -- Titans
    { cat = "flask", roles = set(C), items = { { 13512, 50 } } },          -- Supreme Power
    { cat = "flask", roles = set(H), items = { { 13511, 50 } } },          -- Distilled Wisdom

    -- elixirs
    { cat = "elixir", roles = set(M, RA, T), items = {
        { 13452, 46 }, { 9187, 38 }, { 8949, 27 }, { 3390, 18 }, { 2457, 2 } } },               -- agility
    { cat = "elixir", roles = set(M, T), items = { { 9206, 38 }, { 3391, 20 }, { 2454, 1 } } }, -- strength
    { cat = "elixir", roles = set(T), items = { { 13445, 43 }, { 8951, 29 }, { 3389, 16 }, { 5997, 1 } } },  -- armor
    { cat = "elixir", roles = set(T), items = { { 3825, 25 }, { 2458, 2 } } },                  -- fortitude
    { cat = "elixir", roles = set(T), items = { { 9088, 38 } } },                               -- Gift of Arthas
    { cat = "elixir", roles = set(C, H), items = { { 13447, 44 }, { 9179, 37 }, { 3383, 10 } } },  -- intellect

    -- elixirs by kind (F-102): one toggle per kind (Reminder options).
    -- Forever's item table, 1.60.1.71139 (2026-12-01).
    { cat = "elixir", elixir = "spell", roles = set(C), items = {
        { 13454, 47 }, { 9155, 37 }, { 250342, 25 }, { 217398, 28 }, { 247754, 1 } } },     -- spell power
    { cat = "elixir", elixir = "mana", roles = set(C, H), mana = true, items = {
        { 250341, 55 }, { 20007, 40 }, { 250340, 25 }, { 250339, 5 } } },                    -- Mageblood
    { cat = "elixir", elixir = "health", roles = set(T), items = {
        { 20004, 53 }, { 250336, 55 }, { 3826, 26 }, { 3388, 15 }, { 3382, 1 } } },          -- troll's blood, Wicked Regeneration
    { cat = "elixir", elixir = "healing", roles = set(H), items = {
        { 250333, 55 }, { 250332, 45 }, { 250331, 25 }, { 250330, 5 } } },                   -- Cleric's
    { cat = "elixir", elixir = "attack", roles = set(M, RA, T), items = {
        { 246948, 45 }, { 12820, 45 } } },                                                    -- Firewater
    { cat = "elixir", elixir = "school", roles = set(C), class = set("MAGE", "WARLOCK"), items = { { 6373, 18 } } },     -- fire
    { cat = "elixir", elixir = "school", roles = set(C), class = set("WARLOCK", "PRIEST"), items = { { 9264, 40 } } },  -- shadow
    { cat = "elixir", elixir = "school", roles = set(C), class = set("MAGE"), items = { { 17708, 28 } } },              -- frost
    { cat = "elixir", elixir = "school", roles = set(C), class = set("PRIEST", "PALADIN"), items = { { 21546, 40 } } }, -- holy
    { cat = "elixir", elixir = "school", roles = set(C), class = set("DRUID", "SHAMAN"), items = { { 250343, 55 } } },  -- nature

    -- food: one Well Fed at a time, so one chain per role
    { cat = "food", roles = set(M), class = set("ROGUE", "DRUID"), items = chain({ { 13928, 35 } }, FOOD_BASE) },
    { cat = "food", roles = set(M), noClass = set("ROGUE", "DRUID"), items = chain({ { 20452, 45 } }, FOOD_BASE) },
    { cat = "food", roles = set(RA), items = chain({ { 13928, 35 } }, FOOD_BASE) },
    { cat = "food", roles = set(C), items = chain({ { 18254, 45 } }, FOOD_MANA) },
    { cat = "food", roles = set(H), items = FOOD_MANA },
    { cat = "food", roles = set(T), items = chain({ { 21023, 55 } }, FOOD_BASE) },

    -- scrolls
    { cat = "scroll", roles = set(M, RA), items = { { 10309, 55 }, { 4425, 40 }, { 1477, 25 }, { 3012, 10 } } },  -- agility
    { cat = "scroll", roles = set(M, T), items = { { 10310, 55 }, { 4426, 40 }, { 2289, 25 }, { 954, 10 } } },    -- strength
    { cat = "scroll", roles = set(M, T), items = { { 10305, 45 }, { 4421, 30 }, { 1478, 15 }, { 3013, 1 } } },    -- protection
    { cat = "scroll", items = { { 10307, 50 }, { 4422, 35 }, { 1711, 20 }, { 1180, 5 } } },                       -- stamina
    { cat = "scroll", roles = set(C, H), items = { { 10308, 50 }, { 4419, 35 }, { 2290, 20 }, { 955, 5 } } },     -- intellect
    { cat = "scroll", roles = set(C, H), items = { { 10306, 45 }, { 4424, 30 }, { 1712, 15 }, { 1181, 1 } } },    -- spirit

    -- other end-game consumables
    { cat = "other", from = 55, items = { { 20079, 55 } } },                                    -- Spirit of Zanza
    { cat = "other", from = 50, roles = set(M, T), items = { { 21151, 0 } } },                  -- Rumsey Rum Black Label
    { cat = "other", from = 50, roles = set(M, T), items = { { 12451, 0 } } },                  -- Juju Power
    { cat = "other", from = 50, roles = set(M, T), items = { { 12460, 0 } } },                  -- Juju Might
    { cat = "other", from = 50, roles = set(M, T), items = { { 8410, 0 } } },                   -- R.O.I.D.S.
    { cat = "other", from = 50, roles = set(M, RA), items = { { 8412, 0 } } },                  -- Ground Scorpok Assay
    { cat = "other", from = 50, roles = set(C, H), items = { { 8423, 0 } } },                   -- Cerebral Cortex Compound
    { cat = "other", from = 50, roles = set(T), items = { { 8411, 0 } } },                      -- Lung Juice Cocktail

    -- potions
    { cat = "potion", kind = "heal", items = { { 13446, 45 }, { 3928, 35 }, { 1710, 21 }, { 929, 12 }, { 858, 3 }, { 118, 1 } } },  -- healing
    { cat = "potion", kind = "mana", mana = true, items = {
        { 13444, 49 }, { 13443, 41 }, { 6149, 31 }, { 3827, 22 }, { 3385, 14 }, { 2455, 5 } } },                    -- mana
    { cat = "potion", class = set("WARRIOR"), items = { { 13442, 46 }, { 5633, 25 }, { 5631, 4 } } },                -- rage
    { cat = "potion", roles = set(T), items = { { 13455, 46 }, { 4623, 33 } } },                                    -- stoneshield
    { cat = "potion", mana = true, from = 50, items = { { 12662, 0 } } },                                           -- Demonic Rune
}

-- Buffs other classes give. Recognised by name like the class buffs, so the
-- group and greater versions count too. `giver` is the class that casts it --
-- NOT `class`, which R.SupplyFits reads as "only for these classes" (a set)
-- and which hid every one of these rows.
R.GROUP_BUFFS = {
    { giver = "DRUID",   ids = { 1126, 21849 } },                         -- Mark / Gift of the Wild
    { giver = "DRUID",   ids = { 467 }, roles = set(T) },                 -- Thorns
    { giver = "DRUID",   ids = { 17007, 24932 }, roles = set(M, RA) },    -- Leader of the Pack
    { giver = "DRUID",   ids = { 24907 }, roles = set(C, H) },            -- Moonkin Aura
    { giver = "PRIEST",  ids = { 1243, 21562 } },                         -- Fortitude
    { giver = "PRIEST",  ids = { 14752, 27681 }, mana = true },           -- Divine Spirit
    { giver = "PRIEST",  ids = { 976, 27683 } },                          -- Shadow Protection
    { giver = "MAGE",    ids = { 1459, 23028 }, mana = true },            -- Arcane Intellect
    { giver = "PALADIN", ids = { 20217, 25898 } },  -- Kings
    { giver = "PALADIN", ids = { 19740, 25782 }, roles = set(M, RA, T) },     -- Might
    { giver = "PALADIN", ids = { 19742, 25894 }, mana = true },               -- Wisdom
    { giver = "PALADIN", ids = { 1038, 25895 }, roles = set(M, RA, C, H) },   -- Salvation
    { giver = "PALADIN", ids = { 19977, 25890 }, roles = set(T) },            -- Light
    { giver = "PALADIN", ids = { 20911, 25899 }, roles = set(T) },            -- Sanctuary
    { giver = "PALADIN", ids = { 465 }, roles = set(M, T) },                  -- Devotion Aura
    { giver = "SHAMAN",  ids = { 8076 }, roles = set(M, T) },                    -- Strength of Earth
    { giver = "SHAMAN",  ids = { 8836 }, roles = set(M, RA, T) },                -- Grace of Air
    { giver = "SHAMAN",  ids = { 5677 }, mana = true },                          -- Mana Spring
    { giver = "WARRIOR", ids = { 6673 }, roles = set(M, T) },             -- Battle Shout
    { giver = "HUNTER",  ids = { 19506 }, roles = set(M, RA) },           -- Trueshot Aura
    { giver = "WARLOCK", ids = { 6307 } },                                -- Blood Pact (imp)
}

-- Buffs from the world, shown from level 55 on.
R.WORLD_BUFFS = {
    { ids = { 22888 } },    -- Rallying Cry of the Dragonslayer
    { ids = { 24425 } },    -- Spirit of Zandalar
    { ids = { 16609 }, faction = "Horde" },   -- Warchief's Blessing
    { ids = { 15366 } },    -- Songflower Serenade
    { ids = { 22817 }, roles = set(M, RA, T) },   -- Fengus' Ferocity
    { ids = { 22818 } },    -- Mol'dar's Moxie
    { ids = { 22820 }, roles = set(C, H) },       -- Slip'kik's Savvy
}

-- ---------------------------------------------------------------- role --

local function charDB()
    local c = _G.VuloForeverUICharDB
    return type(c) == "table" and c or nil
end

-- The role picked in the "Possible buffs" window, per character; the class
-- guess until the player picks one.
function R.Role()
    local c = charDB()
    local v = c and c.reminderRole
    for _, r in ipairs(R.ROLES) do if r.value == v then return v end end
    return R.ROLE_DEFAULT[R.class] or "melee"
end

function R.SetRole(v)
    local c = charDB()
    if c then c.reminderRole = v end
    R.Queue()
end

-- ---------------------------------------------------------------- matching --

local NO_MANA = { WARRIOR = true, ROGUE = true }

function R.MainHandKind()
    local id = GetInventoryItemID("player", 16)
    if not id then return nil end
    local _, _, _, _, _, classID, subID = C_Item.GetItemInfoInstant(id)
    if classID ~= Enum.ItemClass.Weapon then return nil end
    local WS = Enum.ItemWeaponSubclass
    if subID == WS.Mace1H or subID == WS.Mace2H or subID == WS.Staff then return "blunt" end
    return "edge"
end

function R.SupplyContext()
    return { level = UnitLevel("player") or 1, weapon = R.MainHandKind() }
end

-- Does an entry (supply chain, group buff) apply to this character and role?
function R.SupplyFits(e, role, ctx)
    if e.roles and not e.roles[role] then return false end
    if e.mana and NO_MANA[R.class] then return false end
    if e.class and not e.class[R.class] then return false end
    if e.noClass and e.noClass[R.class] then return false end
    if e.from and ctx.level < e.from then return false end
    if e.weapon and ctx.weapon and e.weapon ~= ctx.weapon then return false end
    return true
end

-- The best rank this level may use; nil when none.
function R.BestRank(items, level)
    for _, it in ipairs(items) do
        if it[2] <= level then return it[1] end
    end
end

-- ---------------------------------------------------------------- reminders --
--
-- The reminder row's consumables: per flask, elixir and food chain of the
-- role, an icon when none of its ranks is on you AND you carry one the level
-- allows -- a reminder about something not in the bags could not be acted
-- on. A click uses the best rank you carry. Food counts as on you while
-- "Well Fed" is up, whatever was eaten.

local CONSUMABLE = { flask = "Flask", elixir = "Elixir", food = "Food" }

-- The elixir kinds with a toggle of their own, in the order the options list
-- them; db.elixirKinds[value] == false switches one off.
R.ELIXIR_KINDS = {
    { value = "spell",   text = "Spell power" },
    { value = "mana",    text = "Mana regeneration" },
    { value = "health",  text = "Health regeneration" },
    { value = "healing", text = "Healing done" },
    { value = "attack",  text = "Attack power" },
    { value = "school",  text = "School damage" },
}

-- What food leaves on you. Most foods give "Well Fed"; the best ones give a
-- buff of their own name (spell table, 2026-10-10): Nightfin Soup "Mana
-- Regeneration", Grilled Squid "Increased Agility", Runn Tum Tuber Surprise
-- "Increased Intellect", Dirge's Chops "Increased Stamina".
R.FOOD_BUFFS = { 19705, 18194, 18192, 22730, 25661 }
-- Auras of a food buff's name that did not come from food (spell table,
-- 2026-11-27): Mageblood Potion leaves "Mana Regeneration" too.
R.NOT_FOOD = { [24363] = true }
local FOOD_BUFF_ID = {}
for _, id in ipairs(R.FOOD_BUFFS) do FOOD_BUFF_ID[id] = true end

-- Only called with readable auras (Core.lua checks); an aura that is secret
-- on its own counts as present, a false "missing" is the worse mistake.
-- notFood: an aura of the same name that came from food does not count --
-- Mageblood and Nightfin Soup both leave "Mana Regeneration".
-- onlyFood: the reverse, for the food buffs.
-- Seconds left on it, math.huge when it does not run out or cannot be read,
-- nil when it is not on you.
local function auraLeft(name, notFood, onlyFood)
    if not name then return nil end
    local aura = C_UnitAuras.GetAuraDataBySpellName("player", name, "HELPFUL")
    if type(aura) ~= "table" then return nil end
    if not ns.CanRead(aura) then return math.huge end
    if notFood and FOOD_BUFF_ID[aura.spellId] then return nil end
    if onlyFood and R.NOT_FOOD[aura.spellId] then return nil end
    local exp = aura.expirationTime
    if ns.CanRead(exp) and type(exp) == "number" and exp > 0 then return exp - GetTime() end
    return math.huge
end

local function longer(a, b)
    if not a then return b end
    if not b then return a end
    return math.max(a, b)
end

-- The longest time left on any food buff, nil when none is on you. A buff
-- that is secret on its own counts as there.
local function fedLeftNow()
    local best
    for _, id in ipairs(R.FOOD_BUFFS) do
        if ns.SpellAuraRestricted(id) then return math.huge end
        best = longer(best, auraLeft(R.SpellName(id), false, true))
    end
    return best
end

-- The longest time left on any rank of the chain, nil when none is on you.
local function chainLeft(c)
    local best
    if c.cat == "food" then return fedLeftNow() end
    for _, it in ipairs(c.items) do
        local name = C_Item.GetItemSpell(it[1])
        if name then
            best = longer(best, auraLeft(name, true))
        else
            C_Item.RequestLoadItemDataByID(it[1])
        end
    end
    return best
end

-- THE PLAYER'S OWN FOOD
--
-- The food reminder offers the best rank of the role's chain. A right click
-- on it lets the player name any food in the bags instead (per character):
-- while that one is carried it is what the icon shows and what a click
-- eats. Out of stock, the role's chain is back; restocked, the choice is.

local FOODDRINK = Enum.ItemConsumableSubclass and Enum.ItemConsumableSubclass.Fooddrink

-- The saved choice, carried or not; nil = automatic.
function R.FoodSaved()
    local c = _G.VuloForeverUICharDB
    local id = type(c) == "table" and c.reminderFood or nil
    if type(id) == "number" then return id end
end

-- The saved choice while it is in the bags.
function R.FoodChoice()
    local id = R.FoodSaved()
    if id and (C_Item.GetItemCount(id) or 0) > 0 then return id end
end

function R.SetFood(id)
    local c = _G.VuloForeverUICharDB
    if type(c) ~= "table" then return end
    c.reminderFood = id
    R.Queue()
end

-- Every usable food and drink in the bags, by name: { id, name, icon, count }.
-- The client files both under one subclass, so drinks are in the list too.
function R.BagFood()
    local seen, list = {}, {}
    if not FOODDRINK then return list end
    for bag = 0, 4 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local id = C_Container.GetContainerItemID(bag, slot)
            if id and not seen[id] then
                seen[id] = true
                local _, _, _, _, icon, classID, subID = C_Item.GetItemInfoInstant(id)
                if classID == Enum.ItemClass.Consumable and subID == FOODDRINK and C_Item.GetItemSpell(id) then
                    list[#list + 1] = { id = id, icon = icon, count = C_Item.GetItemCount(id) or 0,
                        name = C_Item.GetItemNameByID(id) or ("item:" .. id) }
                end
            end
        end
    end
    table.sort(list, function(a, b) return a.name < b.name end)
    return list
end

-- THE FOOD A CLICK EATS
--
-- In this order: the player's right-click choice, then the food last eaten
-- (while carried), then the best for the role, then the best known buff food
-- of any chain the level allows. "Last eaten" is learned, not guessed: a
-- food or drink went down in the bags and a food buff came up within
-- FED_MATCH seconds. Eating and drinking at once drop two different items;
-- then only a known buff food is learned, otherwise nothing.

local FED_MATCH = 60
local BUFF_FOOD = {}            -- every item of every food chain
for _, c in ipairs(R.SUPPLIES) do
    if c.cat == "food" then
        for _, it in ipairs(c.items) do BUFF_FOOD[it[1]] = it[2] end
    end
end

local dropped = {}              -- item id -> when its stack last went down
local fedLeft                   -- food buff time left at the last look

function R.FoodLast()
    local c = _G.VuloForeverUICharDB
    local id = type(c) == "table" and c.reminderLastFood or nil
    if type(id) == "number" and (C_Item.GetItemCount(id) or 0) > 0 then return id end
end

-- Core.lua's bag watch: this item's stack went down.
function R.NoteFoodDrop(id)
    if not FOODDRINK then return end
    local _, _, _, _, _, classID, subID = C_Item.GetItemInfoInstant(id)
    if classID ~= Enum.ItemClass.Consumable or subID ~= FOODDRINK then return end
    dropped[id] = GetTime()
end

-- Called on every look at the auras: a food buff that is new, or whose time
-- jumped up (eaten again), names the food that went down just before.
function R.WatchFood()
    if ns.AurasRestricted() then return end
    local left = fedLeftNow()
    local before = fedLeft
    fedLeft = left
    -- only what went down in the last FED_MATCH seconds, each item once
    local now, n, only, known = GetTime(), 0, nil, nil
    for id, t in pairs(dropped) do
        if now - t > FED_MATCH then
            dropped[id] = nil
        else
            n, only = n + 1, id
            if BUFF_FOOD[id] then known = id end
        end
    end
    if not left or n == 0 then return end
    if before and (left == math.huge or before == math.huge or left <= before + 60) then return end
    local pick = (n == 1) and only or known
    wipe(dropped)
    local c = _G.VuloForeverUICharDB
    if pick and type(c) == "table" then c.reminderLastFood = pick end
end

-- The best known buff food in the bags this level may eat.
local function bestBagFood(level)
    local best, bestLevel
    for id, need in pairs(BUFF_FOOD) do
        if need <= level and (not bestLevel or need > bestLevel) and (C_Item.GetItemCount(id) or 0) > 0 then
            best, bestLevel = id, need
        end
    end
    return best
end

-- The best carried rank of the first food chain that fits the role.
local function roleFood(ctx, role)
    for _, c in ipairs(R.SUPPLIES) do
        if c.cat == "food" and R.SupplyFits(c, role, ctx) then
            for _, it in ipairs(c.items) do
                if it[2] <= ctx.level and (C_Item.GetItemCount(it[1]) or 0) > 0 then return it[1] end
            end
            return nil
        end
    end
end

function R.FoodToEat(ctx, role)
    return R.FoodChoice() or R.FoodLast() or roleFood(ctx, role) or bestBagFood(ctx.level)
end

-- all = the preview's question (every chain, due or not); aurasOk = the
-- auras may be read right now.
function R.ConsumableReminders(all, aurasOk, warn)
    local out = {}
    local role, ctx = R.Role(), R.SupplyContext()
    -- food can have a warn time of its own ("show below"); 0 = the general one
    local foodWarn = (R.mod.db.foodMinutes or 0) * 60
    local ownFood
    local kinds = R.mod.db.elixirKinds or {}
    for _, c in ipairs(R.SUPPLIES) do
        if CONSUMABLE[c.cat] and R.SupplyFits(c, role, ctx) and not (c.elixir and kinds[c.elixir] == false) then
            local limit = (c.cat == "food" and foodWarn > 0) and foodWarn or warn
            local pick
            for _, it in ipairs(c.items) do
                if it[2] <= ctx.level and (C_Item.GetItemCount(it[1]) or 0) > 0 then pick = it[1]; break end
            end
            -- choice, last eaten, role, any buff food (one icon only)
            if c.cat == "food" and not ownFood then
                ownFood = true
                pick = R.FoodToEat(ctx, role)
            end
            local left = aurasOk and chainLeft(c) or nil
            -- on you but none left in the bags: still shown (with a 0) to
            -- the row that keeps active ones, so the empty stock is seen
            local shown = pick or ((all or left) and R.BestRank(c.items, ctx.level))
            if shown then
                out[#out + 1] = {
                    key    = "cons:" .. c.items[1][1],
                    icon   = C_Item.GetItemIconByID(shown),
                    itemID = shown,
                    count  = C_Item.GetItemCount(shown) or 0,
                    short  = L[CONSUMABLE[c.cat]],
                    line   = left and L["Runs out soon"] or L["Not active"],
                    hint   = pick and L["Left click: use"] or nil,
                    macro  = pick and ("/use item:" .. pick) or nil,
                    soon   = left ~= nil,
                    left   = left,
                    active = left ~= nil,
                    due    = aurasOk and pick ~= nil and (not left or left < limit),
                    food   = c.cat == "food" or nil,     -- a right click picks another one
                }
            end
        end
    end
    return out
end
