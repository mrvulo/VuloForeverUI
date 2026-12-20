-- VuloForeverUI / Modules / Bags / SpecGear
--
-- What a piece of gear is worth to the talent tree the character plays, for
-- the upgrade arrow. Without it every value counts the same: gloves with spell
-- power beat gloves with strength for a druid in cat form (2026-12-20).
--
-- A score: the client's stat list (C_Item.GetItemStats) times weights per point
-- of each stat. Only the order of two pieces matters, so every role has a
-- scale of its own.
--
-- Where the weights come from: WoWSims for WoW Forever
-- (github.com/wowsims/forever, MIT), simulated raid fights at level 60 -- cat
-- and bear from commit a7ab36f97, everything else from 3b9c125a9b. It has none
-- for mage, warlock, protection paladin and the healers of paladin, shaman and
-- druid: those are ours, estimated from their nearest relative, and marked so.
-- Below 60 the same numbers hold for who hits things: what a point of rating
-- is worth and what it turns into both grow with the level. Who casts runs out
-- of mana while levelling and uses a wand, so `lvl` replaces part of the table
-- there, after the player's own shadow weights (ShadowGear.lua, which rates
-- the shadow tree itself).
local _, ns = ...

local Bags = ns.Bags
local Spec = {}
Bags.Spec = Spec

local LEVEL_CAP, FIRST_TALENT = 60, 10
local ARMOR = "RESISTANCE0_NAME"
local DPS = { "ITEM_MOD_DAMAGE_PER_SECOND_SHORT", "ITEM_MOD_DAMAGE_PER_SECOND" }

-- Our short names -> the client's, which come with _SHORT and without.
local STATS = {
    str = { "STRENGTH" }, agi = { "AGILITY" }, int = { "INTELLECT" },
    spi = { "SPIRIT" }, sta = { "STAMINA" }, health = { "HEALTH" },
    ap = { "ATTACK_POWER", "MELEE_ATTACK_POWER" }, rap = { "RANGED_ATTACK_POWER" },
    fap = { "FERAL_ATTACK_POWER" },
    hit = { "HIT_RATING" }, crit = { "CRIT_RATING" }, haste = { "HASTE_RATING" },
    exp = { "EXPERTISE_RATING" }, arp = { "ARMOR_PENETRATION_RATING" },
    phys = { "PHYSICAL_DAMAGE_DONE" },
    def = { "DEFENSE_SKILL_RATING" }, dodge = { "DODGE_RATING" },
    parry = { "PARRY_RATING" }, block = { "BLOCK_VALUE" },
    sp = { "SPELL_POWER" }, sdmg = { "SPELL_DAMAGE_DONE" }, heal = { "SPELL_HEALING_DONE" },
    arcane = { "ARCANE_DAMAGE_DONE" }, fire = { "FIRE_DAMAGE_DONE" },
    frost = { "FROST_DAMAGE_DONE" }, holy = { "HOLY_DAMAGE_DONE" },
    nature = { "NATURE_DAMAGE_DONE" }, shadow = { "SHADOW_DAMAGE_DONE" },
    pen = { "SPELL_PENETRATION" }, mp5 = { "MANA_REGENERATION", "POWER_REGEN0" },
}
-- A rating for one kind of attack counts for who attacks that way.
local KIND = { hit = "HIT_%s_RATING", crit = "CRIT_%s_RATING", haste = "HASTE_%s_RATING" }

-- Not stats: kind = melee | ranged | spell; main = what its main stat is worth,
-- the yardstick for stamina; dps / off / ranged = a weapon's damage per second
-- in the main hand, the off hand, the ranged slot.
local ROLES = {
    cat = { kind = "melee", main = 0.68, str = 0.598, agi = 0.677, int = 0.051, spi = 0.021,
        ap = 0.245, fap = 0.245, hit = 0.575, crit = 0.530, haste = 0.207, exp = 0.550,
        arp = 0.083, mp5 = 0.072, phys = 1.884, dps = 2.168 },
    bear = { kind = "melee", main = 1.11, str = 0.459, agi = 0.440, sta = 1.111, health = 0.052,
        ap = 0.209, fap = 0.209, hit = 0.733, crit = 0.345, haste = 0.149, exp = 2.149,
        arp = 0.073, def = 1.871, dodge = 0.223, armor = 0.202, phys = 1.047, dps = 2.923 },
    arms = { kind = "melee", main = 2.2, str = 2.2, agi = 1.76, ap = 1, arp = 0.46, hit = 5.03,
        haste = 1.29, crit = 2.32, exp = 1.57, dps = 16.71, off = 0 },
    fury = { kind = "melee", main = 2.2, str = 2.2, agi = 1.7, ap = 1, arp = 0.39, hit = 1.69,
        haste = 1.76, crit = 2.26, exp = 2.35, dps = 12.59, off = 2.66 },
    warriorTank = { kind = "melee", main = 1.15, sta = 1.15, str = 0.62, agi = 0.56, ap = 0.27,
        hit = 0.06, crit = 0.43, haste = 0.29, exp = 3.07, arp = 0.12, def = 0.45,
        block = 0.63, dodge = 0.23, parry = 0.22, armor = 0.05, dps = 1.45 },
    ret = { kind = "melee", main = 2.4, str = 2.4, agi = 1.91, int = 1.77, sp = 2.47, sdmg = 2.47,
        holy = 2.06, pen = 0.84, ap = 1, hit = 7.23, crit = 3, haste = 2.73, arp = 0.22,
        exp = 4.81, mp5 = 0.01, dps = 14.02 },
    enh = { kind = "melee", main = 2.2, str = 2.2, agi = 1.32, int = 1.99, ap = 1, hit = 5.2,
        crit = 2.42, haste = 2.81, exp = 3.5, arp = 0.37, sp = 1.27, sdmg = 1.27,
        nature = 0.72, pen = 2.52, dps = 14.18 },
    assassination = { kind = "melee", main = 2.06, agi = 2.06, str = 1.1, crit = 2.02, haste = 1.93,
        hit = 2.8, exp = 2.77, arp = 0.4, ap = 1, phys = 10.55, dps = 8.44, off = 4.16 },
    combat = { kind = "melee", main = 1.96, agi = 1.96, str = 1.1, crit = 1.7, haste = 1.72,
        hit = 2.42, exp = 2.55, arp = 0.41, ap = 1, phys = 7.97, dps = 10.57, off = 2.93 },
    subtlety = { kind = "melee", main = 1.93, agi = 1.93, str = 1.1, crit = 1.63, haste = 1.43,
        hit = 2.12, exp = 2.42, arp = 0.33, ap = 1, phys = 6.83, dps = 10.47, off = 2.27 },
    hunterRanged = { kind = "ranged", main = 1, agi = 1, int = 0.64, ap = 0.34, rap = 0.34, hit = 1.26,
        crit = 0.87, haste = 0.75, mp5 = 0.41, dps = 0.1, ranged = 3.29 },
    hunterMelee = { kind = "melee", main = 1, agi = 1, str = 0.41, int = 0.7, ap = 0.37, rap = 0.15,
        hit = 2.48, crit = 1, haste = 0.91, mp5 = 0.23, dps = 4.86, off = 1.18, ranged = 0.27 },
    balance = { kind = "spell", main = 1, int = 0.23, spi = 0.02, sp = 1, sdmg = 1, arcane = 0.62,
        nature = 0.38, hit = 1.15, crit = 0.72, haste = 1, mp5 = 0.08,
        lvl = { int = 1.2, spi = 0.4, mp5 = 1.5, hit = 1.35, crit = 0.5, haste = 0.5 } },
    elemental = { kind = "spell", main = 1, int = 0.19, spi = 0.02, sp = 1, sdmg = 1, fire = 0.31,
        nature = 0.69, pen = 1.81, hit = 1.18, crit = 0.61, haste = 1.23, mp5 = 0.04,
        lvl = { int = 1.2, spi = 0.3, mp5 = 1.5, hit = 1.35, crit = 0.5, haste = 0.5 } },
    healerPriest = { kind = "spell", main = 1, heal = 1, sp = 1, int = 0.3, spi = 0.25, mp5 = 0.6,
        crit = 0.23, haste = 0.48,
        lvl = { int = 0.8, spi = 0.6, mp5 = 1.5, crit = 0.3, ranged = 0.8 } },

    -- ours, estimated
    paladinTank = { kind = "melee", main = 1.15, sta = 1.15, str = 0.6, agi = 0.5, int = 0.3, ap = 0.25,
        sp = 0.6, sdmg = 0.6, holy = 0.6, hit = 0.1, crit = 0.3, haste = 0.2, exp = 1.5,
        def = 0.45, block = 0.63, dodge = 0.23, parry = 0.22, armor = 0.05, dps = 1.2 },
    healerPaladin = { kind = "spell", main = 1, heal = 1, sp = 1, int = 0.35, mp5 = 0.6, crit = 0.4,
        haste = 0.4, lvl = { int = 0.8, mp5 = 1.5 } },
    healerShaman = { kind = "spell", main = 1, heal = 1, sp = 1, int = 0.3, spi = 0.1, mp5 = 0.6,
        crit = 0.25, haste = 0.45, lvl = { int = 0.8, spi = 0.4, mp5 = 1.5 } },
    healerDruid = { kind = "spell", main = 1, heal = 1, sp = 1, int = 0.3, spi = 0.25, mp5 = 0.6,
        crit = 0.2, haste = 0.4, lvl = { int = 0.8, spi = 0.6, mp5 = 1.5 } },
}

-- Ours too: mage and warlock, one shape with the schools each tree casts.
local function caster(spirit, schools)
    local r = { kind = "spell", main = 1, int = 0.25, spi = 0.02, sp = 1, sdmg = 1, pen = 1.8,
        hit = 1.2, crit = 0.7, haste = 1, mp5 = 0.05,
        lvl = { int = 1.2, spi = spirit, mp5 = 1.5, hit = 1.35, crit = 0.5, haste = 0.5, ranged = 0.8 } }
    for school, w in pairs(schools) do r[school] = w end
    return r
end
ROLES.arcane      = caster(0.5, { arcane = 1 })
ROLES.fire        = caster(0.5, { fire = 1 })
ROLES.frost       = caster(0.5, { frost = 1 })
ROLES.affliction  = caster(0.2, { shadow = 1 })
ROLES.demonology  = caster(0.2, { shadow = 0.8, fire = 0.2 })
ROLES.destruction = caster(0.2, { shadow = 0.7, fire = 0.3 })

-- The roles of each tree, in the client's order of the trees. "Automatic"
-- takes the first one: a tree cannot say whether a druid means cat or bear.
local TREES = {
    WARRIOR = { { "arms" }, { "fury" }, { "warriorTank" } },
    PALADIN = { { "healerPaladin" }, { "paladinTank" }, { "ret" } },
    HUNTER  = { { "hunterRanged" }, { "hunterRanged" }, { "hunterRanged", "hunterMelee" } },
    ROGUE   = { { "assassination" }, { "combat" }, { "subtlety" } },
    PRIEST  = { { "healerPriest" }, { "healerPriest" }, { "shadow" } },
    SHAMAN  = { { "elemental" }, { "enh" }, { "healerShaman" } },
    MAGE    = { { "arcane" }, { "fire" }, { "frost" } },
    WARLOCK = { { "affliction" }, { "demonology" }, { "destruction" } },
    DRUID   = { { "balance" }, { "cat", "bear" }, { "healerDruid" } },
}

-- --------------------------------------------------------------- the spec --

local function num(v)
    return type(v) == "number" and ns.CanRead(v) and v or nil
end

-- The three trees with their points, the way the client's talent frame counts
-- them (ClassTalentsFrameMixin:RefreshTreeHeaders): node groups of the active
-- combat config, each with a currency of its own. nil while it cannot say.
local function readTrees()
    local ok, group = pcall(C_SpecializationInfo.GetActiveSpecGroup)
    if not (ok and num(group)) then return nil end
    local okC, cfg = pcall(C_SpecializationInfo.GetCombatConfigIDForSpecGroup, group)
    if not (okC and num(cfg)) then return nil end
    local okI, config = pcall(C_Traits.GetConfigInfo, cfg)
    local treeID = okI and type(config) == "table" and type(config.treeIDs) == "table"
        and num(config.treeIDs[1])
    if not treeID then return nil end
    local okG, groups = pcall(C_Traits.GetGroupDisplayInfoByTreeID, treeID)
    if not (okG and type(groups) == "table" and #groups > 0) then return nil end
    table.sort(groups, function(a, b) return (a.orderIndex or 0) < (b.orderIndex or 0) end)
    local ids, trees, byGroup = {}, {}, {}
    for i, g in ipairs(groups) do
        ids[i] = g.groupID
        trees[i] = { name = g.displayName, points = 0 }
        byGroup[g.groupID] = trees[i]
    end
    local okP, spent = pcall(C_Traits.GetGroupCurrencyInfo, cfg, ids)
    if okP and type(spent) == "table" then
        for _, info in ipairs(spent) do
            local tree = byGroup[info.traitNodeGroupID]
            local first = type(info.currencyInfos) == "table" and info.currencyInfos[1]
            if tree and first then tree.points = num(first.spent) or 0 end
        end
    end
    return trees
end

local playerClass
local function class()
    if not playerClass then playerClass = select(2, UnitClass("player")) end
    return playerClass
end

local treeNow                           -- nil = ask again

function Spec.Forget() treeNow = nil end

-- The tree with the most points. No points, or talents that are not loaded
-- yet, is no answer to keep.
local function mainTree()
    if treeNow then return treeNow end
    if UnitLevel("player") < FIRST_TALENT then return nil end
    local best, at = 0, nil
    for i, tree in ipairs(readTrees() or {}) do
        if tree.points > best then best, at = tree.points, i end
    end
    treeNow = at
    return at
end

-- ------------------------------------------------------------ the setting --
--
-- Kept per class, because a profile can be shared by characters of several:
-- "auto", "off", or tree and role as "2:1" (second tree, its first role).

local function chosen()
    local db = Bags.db()
    local own = type(db.upgradeSpec) == "table" and db.upgradeSpec[class()]
    if own then return own end
    -- until 2026-12-20 only shadow priests had a choice
    if class() == "PRIEST" then
        if db.upgradeShadow == "always" then return "3:1" end
        if db.upgradeShadow == "off" then return "off" end
    end
    return "auto"
end
Spec.Chosen = chosen

function Spec.Choose(value)
    local db = Bags.db()
    if type(db.upgradeSpec) ~= "table" then db.upgradeSpec = {} end
    db.upgradeSpec[class()] = value
end

-- The choices for this class. The trees carry the client's own names.
function Spec.Values()
    local L = ns.L
    local extra = {
        cat = L["Cat form"], bear = L["Bear form"],
        hunterRanged = L["Ranged damage"], hunterMelee = L["Melee damage"],
    }
    local out = { { value = "auto", text = L["Automatic"] } }
    local names = readTrees() or {}
    for i, roles in ipairs(TREES[class()] or {}) do
        local name = names[i] and names[i].name
        if type(name) ~= "string" or name == "" then name = L["Specialisation"] .. " " .. i end
        for j, role in ipairs(roles) do
            local text = #roles > 1 and extra[role] and (name .. " (" .. extra[role] .. ")") or name
            out[#out + 1] = { value = i .. ":" .. j, text = text }
        end
    end
    out[#out + 1] = { value = "off", text = L["Off"] }
    return out
end

-- The role the arrow weighs for right now, or nil for the general rule.
function Spec.Role()
    local trees = TREES[class()]
    local pick = chosen()
    if not trees or pick == "off" then return nil end
    local tree, role = pick:match("^(%d):(%d)$")
    tree, role = tonumber(tree), tonumber(role)
    if not tree then tree, role = mainTree(), 1 end
    return tree and trees[tree] and trees[tree][role] or nil
end

-- -------------------------------------------------------------- the score --

-- Each role as the client's stat name -> weight, made once per role and half
-- (levelling or at the cap).
local flat = {}

local function weights(role, capped)
    local key = role .. (capped and "+" or "-")
    local w = flat[key]
    if w then return w end
    local r = ROLES[role]
    if not r then return nil end
    local function value(stat)
        local over = not capped and r.lvl and r.lvl[stat]
        return over or r[stat]
    end
    w = { stats = {}, dps = value("dps") or 0.1, off = value("off") or 0,
          ranged = value("ranged") or 0 }
    local function put(name, v)
        w.stats["ITEM_MOD_" .. name .. "_SHORT"] = v
        w.stats["ITEM_MOD_" .. name] = v
    end
    for stat, names in pairs(STATS) do
        local v = value(stat)
        -- who does not live off stamina still likes it better than nothing
        if not v and stat == "sta" then v = r.main * (capped and 0.02 or 0.12) end
        if v then
            for _, name in ipairs(names) do put(name, v) end
            if KIND[stat] then put(KIND[stat]:format(r.kind:upper()), v) end
        end
    end
    if r.armor then w.stats[ARMOR] = r.armor end
    flat[key] = w
    return w
end

-- hand: "dps", "off" or "ranged", where the weapon would sit.
local function score(t, w, hand)
    local n = 0
    for key, v in pairs(t) do
        local per = w.stats[key]
        if per and type(v) == "number" then n = n + v * per end
    end
    for _, key in ipairs(DPS) do
        if type(t[key]) == "number" then n = n + t[key] * w[hand] end
    end
    return n
end

-- Does the client name any value of this piece? Then a score of nothing is an
-- answer; a trinket that is all effect is not.
local function known(t)
    for key, v in pairs(t) do
        if type(key) == "string" and key:sub(1, 9) == "ITEM_MOD_" and type(v) == "number" and v > 0 then
            return true
        end
    end
    return false
end

-- Is `new` better than what comes off for it? Lists of stats: `old` is the
-- worn piece, `old2` the off hand a two-hander takes away too (or nil).
-- true / false, or nil when there is nothing to say: no spec to weigh for, or
-- no value the client names.
function Spec.Better(new, old, old2, hand, trinket)
    if not (new and old) then return nil end
    local role = Spec.Role()
    if not role then return nil end
    if role == "shadow" then
        return Bags.Shadow.Better(new, old, old2, hand == "ranged", trinket)
    end
    local w = weights(role, UnitLevel("player") >= LEVEL_CAP)
    if not w then return nil end
    local a, b = score(new, w, hand), score(old, w, hand)
    if trinket and ((a == 0 and not known(new)) or (b == 0 and not known(old))) then return nil end
    if old2 then b = b + score(old2, w, "off") end
    if a == 0 and b == 0 and not (known(new) or known(old)) then return nil end
    if math.abs(a - b) <= 0.05 then
        return not old2 and (new[ARMOR] or 0) > (old[ARMOR] or 0)
    end
    return a > b
end
