-- VuloForeverUI / Modules / Reminder / Supplies
--
-- What the "Possible buffs" window recommends, per role. Item and spell IDs
-- and required levels are checked against the client's item and spell tables
-- (1.60.1.71619, 2026-12-28; `tools/check_supplies.py` does it again for a new
-- build); a wrong one would show the wrong name, so nothing here is typed from
-- memory. The order in a chain follows the effect the spell table gives.
--
-- A CHAIN is one buff in several ranks, best first, each { itemID, level }.
-- The window shows the best rank the character may use; a chain with no
-- usable rank is left out, so a level 20 character sees level 20 things.
-- Two marks on a rank:
--   bagOnly = true   never recommended unless you carry it: the tables know it,
--                    but not whether this client still hands it out
--   hyjal = true     its extra only works around Mount Hyjal
--
--   cat      weapon, flask, elixir, food, scroll, other, potion, vs
--   vs       only stronger against this kind of creature (cat "vs"), a key of
--            CreatureData.lua;  onWeapon: goes on the weapon, `enchant` = its ID
--   quiet    recommended in the window, never in the reminder row
--   roles    set of roles it is for; nil = every role
--   mana     only for a class that has mana
--   class    only for these classes;  noClass: never for these
--   without  never for a character who knows this spell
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

-- FOOD
--
-- One food buff at a time, so one list per role, the strongest first. Forever's
-- own foods give a single stat, spell damage, healing, attack power or crit for
-- 15 minutes; teas and smoothies count as food here (they leave "Well Fed").
-- Spell damage goes before intellect, 1% crit before 20 agility for a rogue or
-- a cat; a hunter gets two attack power per agility.
local FOOD = {
    caster = {
        { 13935, 45 }, { 13933, 45 },                                       -- 28 spell damage
        { 238639, 55, bagOnly = true },                                     -- 25, and stamina
        { 13931, 35 }, { 6887, 35 },                                        -- 22
        { 274971, 25 },                                                     -- 14
        { 250066, 45 }, { 250067, 45 }, { 250075, 45 },                     -- 20 intellect
        { 18254, 35 }, { 250076, 35 },                                      -- 15
        { 4457, 25 }, { 12216, 25 }, { 250073, 25 },                        -- 10
        { 21217, 30 },                                                      -- 7 spell damage
        { 12210, 15 },                                                      -- 5 intellect
        { 21072, 10 },                                                      -- 4 spell damage
        { 1082, 5 }, { 2683, 5 }, { 250077, 5 },                            -- 3 intellect
        { 5095, 5 },                                                        -- 1 spell damage
        { 2682, 1 }, { 5477, 1 }, { 12224, 1 }, { 250079, 1 },              -- 1 intellect
    },
    healer = {
        { 238639, 55, bagOnly = true },                                     -- 55 healing
        { 249870, 45 }, { 249869, 35 }, { 249868, 25 },                     -- 44, 33, 22
        { 249876, 45 }, { 249875, 35 },                                     -- 20, 15 spirit
        { 249867, 15 }, { 249874, 25 },                                     -- 11 healing, 10 spirit
        { 249866, 5 }, { 249873, 15 }, { 249872, 5 },                       -- 7 healing, 5, 3 spirit
        { 250066, 45 }, { 250067, 45 }, { 250075, 45 },                     -- 20 intellect
        { 18254, 35 }, { 250076, 35 },                                      -- 15
        { 249865, 1 }, { 249871, 1 },
        { 4457, 25 }, { 12216, 25 }, { 250073, 25 }, { 12210, 15 },         -- 10, 5
        { 1082, 5 }, { 2683, 5 }, { 250077, 5 },                            -- 3
        { 2682, 1 }, { 5477, 1 }, { 12224, 1 }, { 250079, 1 },
    },
    strength = {
        { 238637, 55, bagOnly = true },                                     -- 25 strength
        { 20452, 45 }, { 250070, 45 }, { 250071, 45 },                      -- 20
        { 13934, 45 }, { 13932, 35 },                                       -- 40 attack power
        { 250065, 35 }, { 13927, 35 },                                      -- 15 strength, 30 attack power
        { 250074, 25 }, { 274976, 25 }, { 8364, 25 },                       -- 10, 20
        { 2685, 15 }, { 5480, 15 }, { 4592, 5 },                            -- 5, 10
        { 724, 5 }, { 2687, 5 }, { 3220, 5 }, { 3726, 5 }, { 787, 1 },      -- 3, 6
        { 2681, 1 }, { 2888, 1 }, { 6890, 1 }, { 6290, 1 },
    },
    agility = {
        { 238638, 55, bagOnly = true },                                     -- 25 agility
        { 13928, 35 }, { 13929, 35 },                                       -- 1% crit
        { 250069, 45 }, { 250072, 45 },                                     -- 20 agility
        { 13934, 45 }, { 13932, 35 },                                       -- 40 attack power
        { 18045, 35 }, { 12212, 35 }, { 13927, 35 },                        -- 15, 30
        { 3728, 25 }, { 13851, 25 }, { 20074, 25 }, { 8364, 25 },           -- 10, 20
        { 3727, 15 }, { 1017, 15 }, { 3664, 15 }, { 12209, 15 }, { 4592, 5 },   -- 5, 10
        { 2684, 5 }, { 3662, 5 }, { 787, 1 }, { 2680, 1 }, { 6290, 1 },
    },
    ranged = {
        { 238638, 55, bagOnly = true },
        { 250069, 45 }, { 250072, 45 },
        { 13934, 45 }, { 13932, 35 }, { 13928, 35 }, { 13929, 35 },
        { 18045, 35 }, { 12212, 35 }, { 13927, 35 },
        { 3728, 25 }, { 13851, 25 }, { 20074, 25 }, { 8364, 25 },
        { 3727, 15 }, { 1017, 15 }, { 3664, 15 }, { 12209, 15 }, { 4592, 5 },
        { 2684, 5 }, { 3662, 5 }, { 787, 1 }, { 2680, 1 }, { 6290, 1 },
    },
    tank = {
        { 21023, 45 }, { 250068, 45 }, { 250081, 45 },                      -- 25, 20 stamina
        { 12218, 35 }, { 16766, 35 }, { 17222, 35 }, { 286152, 35 },        -- 15, 150 armor
        { 16971, 40 },                                                      -- 12 stamina and spirit
        { 6038, 25 }, { 12215, 25 }, { 250078, 25 },                        -- 10
        { 3665, 15 }, { 3666, 15 }, { 3729, 15 }, { 5527, 15 }, { 12214, 15 },  -- 5
        { 3663, 1 }, { 5479, 5 }, { 5526, 5 }, { 12213, 5 }, { 250080, 5 },     -- 3
        { 6888, 1 }, { 5472, 1 }, { 5474, 1 }, { 5525, 1 },
    },
}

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

    -- flasks: one at a time, whichever it is. The Natural ones are 30 stamina
    -- anywhere and 2% crit, hit, haste or expertise around Mount Hyjal.
    { cat = "flask", roles = set(M), items = {
        { 274274, 55, hyjal = true }, { 274273, 55, hyjal = true }, { 274276, 55, hyjal = true },
        { 274275, 55, hyjal = true }, { 13510, 50 } } },                   -- else Titans
    { cat = "flask", roles = set(RA), items = {
        { 274274, 55, hyjal = true }, { 274273, 55, hyjal = true }, { 274276, 55, hyjal = true },
        { 13510, 50 } } },                                                 -- expertise is for melee
    { cat = "flask", roles = set(T), items = { { 13510, 50 } } },          -- Titans
    { cat = "flask", roles = set(C), items = { { 13512, 50 } } },          -- Supreme Power
    { cat = "flask", roles = set(H), items = { { 13511, 50 } } },          -- Distilled Wisdom

    -- Elixirs. They all work side by side, so every elixir with an effect of
    -- its own is a chain of its own: Mongoose on you says nothing about
    -- Greater Agility. Only the ranks of one and the same elixir share one.
    -- attributes and crit
    { cat = "elixir", elixir = "stats", roles = set(M, RA, T), items = { { 13452, 46 } } },      -- Mongoose
    { cat = "elixir", elixir = "stats", roles = set(M, RA, T), items = {
        { 9187, 38 }, { 8949, 27 }, { 3390, 18 }, { 2457, 2 } } },                               -- agility
    { cat = "elixir", elixir = "stats", roles = set(M, RA, T, C, H), items = { { 250328, 55 } } },  -- Cunning (agility, intellect)
    { cat = "elixir", elixir = "stats", roles = set(M, T), items = { { 250351, 55 } } },         -- Grizzly (strength, crit)
    { cat = "elixir", elixir = "stats", roles = set(M, T), items = { { 250350, 55 } } },         -- Ferocity (strength, agility)
    { cat = "elixir", elixir = "stats", roles = set(M, T), items = { { 13453, 45 } } },          -- Brute Force (strength, stamina)
    { cat = "elixir", elixir = "stats", roles = set(M, T), items = {
        { 9206, 48 }, { 250349, 45 }, { 3391, 20 }, { 2454, 1 } } },                             -- strength
    { cat = "elixir", elixir = "stats", roles = set(C, H), mana = true, items = { { 250337, 55 } } },  -- Owl (intellect, crit)
    { cat = "elixir", elixir = "stats", roles = set(C, H), mana = true, items = {
        { 9179, 37 }, { 250354, 45 }, { 250353, 25 }, { 3383, 10 } } },                          -- intellect
    { cat = "elixir", elixir = "stats", roles = set(C, H), mana = true, items = { { 13447, 38 } } },   -- the Sages (intellect, spirit)
    { cat = "elixir", elixir = "stats", roles = set(C, H), mana = true, items = { { 250348, 55 } } },  -- Whale (spirit, crit)
    { cat = "elixir", elixir = "stats", roles = set(C, H), mana = true, items = { { 250338, 55 } } },  -- Sages (spirit, crit)
    { cat = "elixir", elixir = "stats", roles = set(C, H), mana = true, items = {
        { 250347, 55 }, { 250346, 45 }, { 250345, 25 }, { 250344, 5 } } },                       -- spirit

    -- armor and health
    { cat = "elixir", elixir = "defense", roles = set(T), items = {
        { 13445, 43 }, { 8951, 29 }, { 3389, 16 }, { 5997, 1 } } },                              -- armor
    { cat = "elixir", elixir = "defense", roles = set(T), items = { { 250329, 55 } } },          -- Phalanx (health, armor)
    { cat = "elixir", elixir = "defense", roles = set(T), items = {
        { 250335, 55 }, { 250334, 45 }, { 3825, 25 }, { 2458, 2 } } },                           -- health
    { cat = "elixir", elixir = "defense", roles = set(T), items = { { 9088, 38 } } },            -- Gift of Arthas

    -- elixirs by kind (F-102): one toggle per kind (Reminder options).
    -- Forever's item table, 1.60.1.71139 (2026-12-01).
    { cat = "elixir", elixir = "spell", roles = set(C), items = {
        { 13454, 47 }, { 9155, 37 }, { 250342, 25 }, { 217398, 28, bagOnly = true }, { 247754, 1 } } },     -- spell power
    { cat = "elixir", elixir = "mana", roles = set(C, H), mana = true, items = {
        { 250341, 55 }, { 20007, 40 }, { 250340, 25 }, { 250339, 5 } } },                    -- Mageblood
    { cat = "elixir", elixir = "health", roles = set(T), items = {
        { 20004, 53 }, { 3826, 26 }, { 3388, 15 }, { 3382, 1 } } },                          -- troll's blood
    { cat = "elixir", elixir = "health", roles = set(T), items = { { 250336, 55 } } },       -- Wicked Regeneration
    { cat = "elixir", elixir = "healing", roles = set(H), items = {
        { 250333, 55 }, { 250332, 45 }, { 250331, 25 }, { 250330, 5 } } },                   -- Cleric's
    { cat = "elixir", elixir = "attack", roles = set(M, T), items = {
        { 246948, 45 }, { 12820, 45 }, { 247755, 1 } } },                                    -- Firewater (melee only)
    { cat = "elixir", elixir = "school", roles = set(C), class = set("MAGE", "WARLOCK"), items = { { 6373, 18 } } },     -- fire
    { cat = "elixir", elixir = "school", roles = set(C), class = set("WARLOCK", "PRIEST"), items = { { 9264, 40 } } },  -- shadow
    { cat = "elixir", elixir = "school", roles = set(C), class = set("MAGE"), items = { { 17708, 28 } } },              -- frost
    { cat = "elixir", elixir = "school", roles = set(C), class = set("PRIEST", "PALADIN"), without = 15473,
      items = { { 21546, 40 } } },                                                           -- holy; not with Shadowform
    { cat = "elixir", elixir = "school", roles = set(C), class = set("DRUID", "SHAMAN"), items = { { 250343, 55 } } },  -- nature

    { cat = "food", roles = set(M), class = set("ROGUE", "DRUID"), items = FOOD.agility },
    { cat = "food", roles = set(M), noClass = set("ROGUE", "DRUID"), items = FOOD.strength },
    { cat = "food", roles = set(RA), items = FOOD.ranged },
    { cat = "food", roles = set(C), items = FOOD.caster },
    { cat = "food", roles = set(H), items = FOOD.healer },
    { cat = "food", roles = set(T), items = FOOD.tank },

    -- scrolls
    { cat = "scroll", roles = set(M, RA), items = { { 10309, 55 }, { 4425, 40 }, { 1477, 25 }, { 3012, 10 } } },  -- agility
    { cat = "scroll", roles = set(M, T), items = { { 10310, 55 }, { 4426, 40 }, { 2289, 25 }, { 954, 10 } } },    -- strength
    { cat = "scroll", roles = set(M, T), items = { { 10305, 45 }, { 4421, 30 }, { 1478, 15 }, { 3013, 1 } } },    -- protection
    { cat = "scroll", items = { { 10307, 50 }, { 4422, 35 }, { 1711, 20 }, { 1180, 5 } } },                       -- stamina
    { cat = "scroll", roles = set(C, H), items = { { 10308, 50 }, { 4419, 35 }, { 2290, 20 }, { 955, 5 } } },     -- intellect
    { cat = "scroll", roles = set(C, H), items = { { 10306, 45 }, { 4424, 30 }, { 1712, 15 }, { 1181, 1 } } },    -- spirit
    { cat = "scroll", roles = set(C), class = set("MAGE"), items = { { 277493, 25 }, { 277483, 16 }, { 275069, 5 } } },  -- familiars (intellect)

    -- other end-game consumables
    { cat = "other", from = 55, items = { { 20079, 55 } } },                                    -- Spirit of Zanza
    { cat = "other", from = 50, roles = set(M, T), quiet = true, items = { { 21151, 0 } } },                  -- Rumsey Rum Black Label
    { cat = "other", from = 50, roles = set(M, T), items = { { 12451, 0 } } },                  -- Juju Power
    { cat = "other", from = 50, roles = set(M, RA, T), items = { { 12460, 0 } } },              -- Juju Might
    { cat = "other", from = 50, roles = set(M, T), items = { { 8410, 0 } } },                   -- R.O.I.D.S.
    { cat = "other", from = 50, roles = set(M, RA), items = { { 8412, 0 } } },                  -- Ground Scorpok Assay
    { cat = "other", from = 50, roles = set(C, H), items = { { 8423, 0 } } },                   -- Cerebral Cortex Compound
    { cat = "other", from = 50, roles = set(H), items = { { 8424, 0 } } },                      -- Gizzard Gum
    { cat = "other", from = 50, roles = set(C, H), items = { { 12458, 0 } } },                  -- Juju Guile
    { cat = "other", from = 50, roles = set(T), items = { { 8411, 0 } } },                      -- Lung Juice Cocktail
    -- holiday treats, an hour each and beside the food buff
    { cat = "other", roles = set(C), items = { { 22238, 0, bagOnly = true }, { 23326, 1, bagOnly = true } } },  -- 23 spell damage
    { cat = "other", roles = set(H), items = { { 22239, 0, bagOnly = true }, { 23211, 1, bagOnly = true } } },  -- 44 healing
    { cat = "other", roles = set(T), items = { { 22236, 0, bagOnly = true }, { 23435, 1, bagOnly = true } } },  -- 13 defense

    -- against one kind of creature
    { cat = "vs", vs = "elemental", roles = set(C), items = { { 250954, 40 } } },               -- 105 spell damage, 5 min
    { cat = "vs", vs = "beast", roles = set(M, RA, T), items = { { 250955, 40 } } },            -- 180 attack power, 5 min
    { cat = "vs", vs = "demon", roles = set(M, RA, T), items = { { 9224, 40 } } },              -- 180 attack power, 5 min
    { cat = "vs", vs = "undead", roles = set(M, T), items = { { 20620, 0, bagOnly = true } } },  -- Holy Mightstone (melee, holy)
    { cat = "vs", vs = "undead", roles = set(C), class = set("PRIEST", "PALADIN"), without = 15473,
      items = { { 20620, 0, bagOnly = true } } },
    { cat = "vs", vs = "undead", roles = set(C), noClass = set("SHAMAN"), onWeapon = true, enchant = 2685, items = { { 23123, 50 } } },  -- 60 spell damage, 1 h
    { cat = "vs", vs = "undead", roles = set(M, T), noClass = set("ROGUE", "SHAMAN"), onWeapon = true, enchant = 2684,
      items = { { 23122, 50 } } },                                                               -- 100 attack power, 1 h

    -- potions
    { cat = "potion", kind = "heal", items = { { 13446, 45 }, { 3928, 35 }, { 1710, 21 }, { 929, 12 }, { 858, 3 }, { 118, 1 } } },  -- healing
    { cat = "potion", kind = "mana", mana = true, items = {
        { 13444, 49 }, { 13443, 41 }, { 6149, 31 }, { 3827, 22 }, { 3385, 14 }, { 2455, 5 } } },                    -- mana
    { cat = "potion", mana = true, items = { { 18253, 50 }, { 9144, 35 }, { 2456, 5 } } },                          -- rejuvenation
    { cat = "potion", roles = set(C), items = {
        { 250937, 55 }, { 250936, 45 }, { 250935, 35 }, { 250934, 25 }, { 250933, 15 }, { 250932, 5 } } },          -- Spellblasting
    { cat = "potion", roles = set(H), items = {
        { 250949, 55 }, { 250948, 45 }, { 250947, 35 }, { 250946, 25 }, { 250945, 15 }, { 250944, 5 } } },          -- Mender's
    { cat = "potion", roles = set(M, RA), items = {
        { 250943, 55 }, { 250942, 45 }, { 250941, 35 }, { 250940, 25 }, { 250939, 15 }, { 250938, 5 } } },          -- Frenzy
    { cat = "potion", class = set("WARRIOR"), items = { { 13442, 46 }, { 5633, 25 }, { 5631, 4 } } },                -- rage
    { cat = "potion", roles = set(T), items = { { 13455, 46 }, { 4623, 33 } } },                                    -- stoneshield
    { cat = "potion", mana = true, from = 50, items = { { 12662, 0 }, { 20520, 0 } } },                             -- Demonic and Dark Rune
}

-- What a campfire can give the role: things a profession lets you set up beside
-- it, for everyone sitting there, an hour each.
R.CAMP_ITEMS = {
    { item = 279979 },                                   -- Camp Chair: 2% crit
    { item = 279962, roles = set(C, H), mana = true },   -- Incense Candle: intellect
    { item = 279956, mana = true },                      -- Mana Well: mana regeneration
    { item = 279972, faction = "Horde", roles = set(C, H), mana = true },      -- Faction Banner: spirit
    { item = 279973, faction = "Alliance", roles = set(C, H), mana = true },
    { item = 279967 },                                   -- Fish Bowl: 8% attributes
    { item = 279976 },                                   -- Enchanted Lute: armor and attributes
    { item = 279960, roles = set(M, T) },                -- Lodestone: melee attack power
    { item = 279944, roles = set(M, T) },                -- Sharpening Wheel: strength
    { item = 279968 },                                   -- First Aid Kit: stamina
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
    { ids = { 22817 } },    -- Fengus' Ferocity: attack power, and spell damage and healing here
    { ids = { 22818 } },    -- Mol'dar's Moxie
    { ids = { 22820 } },    -- Slip'kik's Savvy: crit with spells and attacks here
    { ids = { 23768 }, roles = set(M, RA, C) },   -- Sayge's Dark Fortune of Damage
}

-- ---------------------------------------------------------------- role --

local function charDB()
    local c = _G.VuloForeverUICharDB
    return type(c) == "table" and c or nil
end

-- A spell only one talent tree gives: knowing it settles the guess for a class
-- that can fill more than one role.
local ROLE_SIGNS = {
    PRIEST  = { { 15473, C } },                                   -- Shadowform
    DRUID   = { { 24858, C }, { 18562, H }, { 17007, M } },       -- Moonkin Form, Swiftmend, Leader of the Pack
    SHAMAN  = { { 17364, M }, { 16190, H }, { 16166, C } },       -- Stormstrike, Mana Tide, Lightning Mastery
    PALADIN = { { 20925, T }, { 20066, M }, { 20473, H } },       -- Holy Shield, Repentance, Holy Shock
    WARRIOR = { { 23922, T } },                                   -- Shield Slam
}

-- The role picked on the options page or in the "Possible buffs" window, per
-- character; until the player picks one, what the talents say, else the class.
function R.Role()
    local c = charDB()
    local v = c and c.reminderRole
    for _, r in ipairs(R.ROLES) do if r.value == v then return v end end
    for _, sign in ipairs(ROLE_SIGNS[R.class] or {}) do
        if #R.KnownList({ sign[1] }) > 0 then return sign[2] end
    end
    return R.ROLE_DEFAULT[R.class] or "melee"
end

function R.SetRole(v)
    local c = charDB()
    if c then c.reminderRole = v end
    R.Queue()
    if R.RefreshCatalog then R.RefreshCatalog() end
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
    if e.without and #R.KnownList({ e.without }) > 0 then return false end
    if e.weapon and ctx.weapon and e.weapon ~= ctx.weapon then return false end
    return true
end

-- Around Mount Hyjal: the zone, Hyjal Summit and the Barrow Deeps.
local HYJAL_MAPS, HYJAL_AREA = { [2981] = true, [3052] = true }, 616
local function atHyjal()
    if HYJAL_MAPS[select(8, GetInstanceInfo())] then return true end
    local zone = C_Map.GetAreaInfo(HYJAL_AREA)
    return zone ~= nil and zone == GetRealZoneText()
end

local function carried(id) return (C_Item.GetItemCount(id) or 0) > 0 end

-- May this rank be used at this level, and does it do something here?
local function usable(it, level)
    return it[2] <= level and (not it.hyjal or atHyjal())
end

-- The best rank this level may use; nil when none.
function R.BestRank(items, level)
    for _, it in ipairs(items) do
        if usable(it, level) and (not it.bagOnly or carried(it[1])) then return it[1] end
    end
end

-- The best rank in the bags; nil when none.
local function carriedRank(items, level)
    for _, it in ipairs(items) do
        if usable(it, level) and carried(it[1]) then return it[1] end
    end
end

-- Is the instance we are in full of this kind? main: among its two most common
-- kinds -- enough for a five minute potion, while "some of them" is not. The
-- kind of a single creature is hidden from addons in there.
function R.KindHere(kind, main)
    local data = ns.CreatureData
    local kinds = data and data.INSTANCES[select(8, GetInstanceInfo())]
    for i, k in ipairs(kinds or {}) do
        if k == kind then return not main or i <= 2 end
    end
    return false
end

R.KIND_NAMES = { undead = "Undead", demon = "Demons", beast = "Beasts", elemental = "Elementals" }

-- ---------------------------------------------------------------- reminders --
--
-- The reminder row's consumables: per chain of the role (weapon items and
-- potions aside), an icon when none of its ranks is on you AND you carry one the level
-- allows. A click uses the best rank you carry. Elixirs also show when you
-- carry none (db.elixirsAbsent): grey, last in the row, nothing to click.
-- Food counts as on you while "Well Fed" is up, whatever was eaten.

local CONSUMABLE = { flask = "Flask", elixir = "Elixir", food = "Food", vs = "Other", other = "Other", scroll = "Scrolls" }

-- The elixir kinds with a toggle of their own, in the order the options list
-- them; db.elixirKinds[value] == false switches one off.
R.ELIXIR_KINDS = {
    { value = "spell",   text = "Spell power" },
    { value = "mana",    text = "Mana regeneration" },
    { value = "health",  text = "Health regeneration" },
    { value = "healing", text = "Healing done" },
    { value = "attack",  text = "Attack power" },
    { value = "school",  text = "School damage" },
    { value = "stats",   text = "Attributes and crit" },
    { value = "defense", text = "Armor and health" },
}

-- The same for whole categories (cat); off = not until switched on.
R.MORE_KINDS = {
    { value = "vs",     text = "Against the creatures here",
      tip = "In a dungeon or raid full of elementals, beasts, demons or undead: the potion, oil or stone from your bags that makes you stronger against them." },
    { value = "other",  text = "Juju, Zanza and the like" },
    { value = "scroll", text = "Scrolls", off = true },
}
local OFF = {}
for _, k in ipairs(R.MORE_KINDS) do OFF[k.value] = k.off end

function R.KindOn(key)
    local v = (R.mod.db.elixirKinds or {})[key]
    if type(v) == "nil" then return not OFF[key] end
    return v
end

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

-- Second value: a name is still loading, so "not on you" is not certain yet.
local function itemsLeft(items)
    local best, loading
    for _, it in ipairs(items) do
        local name = C_Item.GetItemSpell(it[1])
        if name then
            best = longer(best, auraLeft(name, true))
        else
            loading = true
            C_Item.RequestLoadItemDataByID(it[1])
        end
    end
    return best, loading
end

-- Only one flask works at a time, so any of them settles the flask reminder:
-- a click on another would throw the running one away.
local FLASKS = { { 13513, 50 } }        -- Chromatic Resistance, in no role's chain
for _, c in ipairs(R.SUPPLIES) do
    if c.cat == "flask" then
        for _, it in ipairs(c.items) do FLASKS[#FLASKS + 1] = it end
    end
end

-- Seconds left on this one enchant of the main hand, math.huge when nobody
-- knows for how long, nil when it is not on.
function R.EnchantIDLeft(enchant)
    local on, secs = ns.WeaponEnchant(Enum.WeaponSlot.MainHand, enchant)
    if on then return secs or math.huge end
end

-- The items of those chains: item -> kind of creature.
R.VS_WEAPON = {}
for _, c in ipairs(R.SUPPLIES) do
    if c.onWeapon then
        for _, it in ipairs(c.items) do R.VS_WEAPON[it[1]] = c.vs end
    end
end

-- Still cooling down (longer than the global cooldown)? The Blasted Lands
-- items share an hour, potions two minutes: a click would do nothing.
local function cooling(id)
    local start, duration = C_Item.GetItemCooldown(id)
    start, duration = ns.Num(start, 0), ns.Num(duration, 0)
    return start > 0 and duration > 2 and start + duration > GetTime()
end

-- The longest time left on any rank of the chain, nil when none is on you.
local function chainLeft(c)
    if c.cat == "food" then return fedLeftNow() end
    if c.cat == "flask" then return itemsLeft(FLASKS) end
    if c.onWeapon then return R.EnchantIDLeft(c.enchant) end
    return itemsLeft(c.items)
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
-- that does anything for the role: casters and healers share theirs, so do
-- the ones who hit things, and stamina is for everyone. "Last eaten" is learned, not guessed: a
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
    local now, n, only, known, buffs = GetTime(), 0, nil, nil, 0
    for id, t in pairs(dropped) do
        if now - t > FED_MATCH then
            dropped[id] = nil
        else
            n, only = n + 1, id
            if BUFF_FOOD[id] then known, buffs = id, buffs + 1 end
        end
    end
    if not left or n == 0 then return end
    if before and (left == math.huge or before == math.huge or left <= before + 60) then return end
    -- two buff foods at once: nobody knows which one it was
    local pick = (n == 1) and only or (buffs == 1 and known) or nil
    wipe(dropped)
    local c = _G.VuloForeverUICharDB
    if pick and type(c) == "table" then c.reminderLastFood = pick end
end

local SPELL_FOOD = { FOOD.caster, FOOD.healer, FOOD.tank }
local BLOW_FOOD = { FOOD.strength, FOOD.agility, FOOD.tank }

-- The best buff food in the bags this level may eat and this role gains by.
local function bestBagFood(level, role)
    local best, bestLevel
    for _, list in ipairs((role == C or role == H) and SPELL_FOOD or BLOW_FOOD) do
        for _, it in ipairs(list) do
            if it[2] <= level and (not bestLevel or it[2] > bestLevel) and carried(it[1]) then
                best, bestLevel = it[1], it[2]
            end
        end
    end
    return best
end

-- The best carried rank of the first food chain that fits the role.
local function roleFood(ctx, role)
    for _, c in ipairs(R.SUPPLIES) do
        if c.cat == "food" and R.SupplyFits(c, role, ctx) then return carriedRank(c.items, ctx.level) end
    end
end

function R.FoodToEat(ctx, role)
    return R.FoodChoice() or R.FoodLast() or roleFood(ctx, role) or bestBagFood(ctx.level, role)
end

-- all = the preview's question (every chain, due or not); aurasOk = the
-- auras may be read right now.
function R.ConsumableReminders(all, aurasOk, warn)
    local out = {}
    local role, ctx = R.Role(), R.SupplyContext()
    -- food can have a warn time of its own ("show below"); 0 = the general one
    local foodWarn = (R.mod.db.foodMinutes or 0) * 60
    local ownFood
    -- the row leaves out elixirs not in the bags: then the preview stands in
    -- one per kind, all of them would shrink it for nothing
    local wantAbsent = R.mod.db.elixirsAbsent
    local kindShown = {}
    for _, c in ipairs(R.SUPPLIES) do
        if CONSUMABLE[c.cat] and not c.quiet and R.SupplyFits(c, role, ctx) and R.KindOn(c.elixir or c.cat)
            and (not c.vs or R.KindHere(c.vs, true)) and (not c.onWeapon or R.IsWeapon(16)) then
            local limit = (c.cat == "food" and foodWarn > 0) and foodWarn or warn
            local pick = carriedRank(c.items, ctx.level)
            -- choice, last eaten, role, any buff food (one icon only)
            if c.cat == "food" and not ownFood then
                ownFood = true
                pick = R.FoodToEat(ctx, role)
            end
            local left, loading
            if aurasOk then left, loading = chainLeft(c) end
            local absent = c.elixir and wantAbsent and not pick and not left and not loading
            -- on you but none left in the bags: still shown (with a 0) to
            -- the row that keeps active ones, so the empty stock is seen
            -- only what the row was about before; juju and scrolls are not missed
            local stocked = c.cat ~= "other" and c.cat ~= "scroll" and c.cat ~= "vs"
            if c.elixir and not wantAbsent and kindShown[c.elixir] then stocked = false end
            local shown = pick or ((left or absent or (all and stocked)) and R.BestRank(c.items, ctx.level))
            if shown then
                if c.elixir then kindShown[c.elixir] = true end
                out[#out + 1] = {
                    key    = "cons:" .. c.items[1][1],
                    icon   = C_Item.GetItemIconByID(shown),
                    itemID = shown,
                    count  = C_Item.GetItemCount(shown) or 0,
                    short  = L[c.vs and R.KIND_NAMES[c.vs] or CONSUMABLE[c.cat]],
                    line   = left and L["Runs out soon"] or (absent and L["Not active · not in your bags"])
                        or L["Not active"],
                    hint   = pick and L["Left click: use"] or nil,
                    macro  = pick and ("/use item:" .. pick .. (c.onWeapon and "\n/use 16" or "")) or nil,
                    soon   = left ~= nil,
                    left   = left,
                    active = left ~= nil,
                    absent = absent or nil,
                    due    = aurasOk and (absent or (pick ~= nil and (not left or left < limit)
                        and not cooling(pick))) or false,
                    food   = c.cat == "food" or nil,     -- a right click picks another one
                }
            end
        end
    end
    return out
end
