-- VuloForeverUI / Modules / Bags / ShadowGear
--
-- What a piece of gear is worth to a shadow priest, for the upgrade arrow.
-- Without it the arrow knows no spec: a healing ring with more points beats a
-- shadow damage ring, and hit counts no more than stamina.
--
-- A score in points of spell damage: the client's stat list
-- (C_Item.GetItemStats; on this client's gear spell power, shadow damage, hit
-- and crit all stand in it) times the weights below. The weights change with
-- the level: while levelling mana is short and the wand counts, at the level
-- cap hit and crit do. Below 60 our own weights, derived from the game's
-- formulas and not measured in play. At 60 the shadow stat weights of WoWSims
-- for WoW Forever (github.com/wowsims/forever, MIT, commit 3b9c125a9b), a
-- simulated raid fight.
--
-- Hit, crit and haste are weighed per PERCENT; hit only up to what a target
-- can still resist, counted without the piece that would come off.
local _, ns = ...

local Bags = ns.Bags
local Shadow = {}
Bags.Shadow = Shadow

-- upper level, then per point: intellect, spirit, mana per 5 sec; per percent:
-- hit, crit, haste; per point: wand damage per second. Spell power and shadow
-- damage are 1. Optional: sta, dps (melee weapon), pen (spell penetration).
local WEIGHTS = {
    {  9, int = 1.14, spi = 0.95, mp5 = 3.04, hit =  2.06, crit = 0.92, haste =  0.97, wand = 2.76 },
    { 14, int = 0.99, spi = 0.74, mp5 = 2.36, hit =  2.38, crit = 1.07, haste =  1.12, wand = 2.03 },
    { 19, int = 1.00, spi = 0.58, mp5 = 1.87, hit =  2.82, crit = 1.27, haste =  1.33, wand = 1.61 },
    { 24, int = 1.00, spi = 0.52, mp5 = 1.67, hit =  3.37, crit = 1.53, haste =  1.59, wand = 0.90 },
    { 29, int = 1.10, spi = 0.51, mp5 = 1.62, hit =  4.27, crit = 1.93, haste =  2.00, wand = 0.90 },
    { 34, int = 1.09, spi = 0.48, mp5 = 1.53, hit =  5.08, crit = 2.30, haste =  2.39, wand = 0.90 },
    { 39, int = 1.20, spi = 0.47, mp5 = 1.51, hit =  6.05, crit = 2.75, haste =  2.84, wand = 0.90 },
    { 44, int = 1.27, spi = 0.47, mp5 = 1.49, hit =  7.00, crit = 3.21, haste =  3.34, wand = 0.53 },
    { 49, int = 1.44, spi = 0.46, mp5 = 1.48, hit =  8.44, crit = 3.85, haste =  3.99, wand = 0.54 },
    { 54, int = 1.53, spi = 0.46, mp5 = 1.49, hit =  9.63, crit = 4.54, haste =  4.69, wand = 0.52 },
    { 59, int = 1.60, spi = 0.44, mp5 = 1.41, hit = 10.84, crit = 5.25, haste =  5.42, wand = 0.51 },
    -- the level cap, simulated: per point of rating hit 1.2 and crit 0.99, here
    -- times the rating for one percent. Haste came out at -0.09, so it counts
    -- nothing. Stamina did not count either; a trace of it only splits a tie.
    { 60, int = 0.26, spi = 0, mp5 = 0.01, hit = 9.6, crit = 13.86, haste = 0, wand = 0,
          pen = 2.49, sta = 0.02, dps = 0 },
}
local STAMINA, WEAPON_DPS = 0.12, 0.1

-- Rating for one percent at 60; below it a point of rating is worth more.
local HIT_60, CRIT_60, HASTE_60 = 8, 14, 10
-- Percent of spells a target resists: two levels above while levelling, a boss.
local MISS_LEVELLING, MISS_BOSS = 6, 16
local LEVEL_CAP = 60
local CR_SPELL_HIT = 8                  -- the client's CR_HIT_SPELL
local SHADOW_TREE, TREES = 3, 3

-- The client writes some stat names with _SHORT and some without.
local function names(...)
    local out = {}
    for _, n in ipairs({ ... }) do
        out[#out + 1] = "ITEM_MOD_" .. n .. "_SHORT"
        out[#out + 1] = "ITEM_MOD_" .. n
    end
    return out
end
local POWER = names("SPELL_POWER", "SPELL_DAMAGE_DONE", "SHADOW_DAMAGE_DONE")
local INT, SPI, STA = names("INTELLECT"), names("SPIRIT"), names("STAMINA")
local MP5   = names("MANA_REGENERATION", "POWER_REGEN0")
local HIT   = names("HIT_RATING", "HIT_SPELL_RATING")
local CRIT  = names("CRIT_RATING", "CRIT_SPELL_RATING")
local HASTE = names("HASTE_RATING", "HASTE_SPELL_RATING")
local DPS   = names("DAMAGE_PER_SECOND")
local PEN   = names("SPELL_PENETRATION")

local function sum(t, keys)
    local n = 0
    for i = 1, #keys do
        local v = t[keys[i]]
        if type(v) == "number" then n = n + v end
    end
    return n
end

local function percent(rating, per60, level)
    if rating == 0 then return 0 end
    local scale = level <= 10 and 2 / 52 or (math.min(level, LEVEL_CAP) - 8) / 52
    return rating / (per60 * scale)
end

-- The character's own spell hit in percent, or nil when the client keeps it.
local function ownHit()
    local rating, bonus = GetCombatRatingBonus(CR_SPELL_HIT), GetSpellHitModifier()
    if not (ns.CanRead(rating) and ns.CanRead(bonus)) then return nil end
    if type(rating) ~= "number" then return nil end
    return rating + (type(bonus) == "number" and bonus or 0)
end

-- room: the percent of hit that still helps, nil = all of it.
local function score(t, w, level, ranged, room)
    local hit = percent(sum(t, HIT), HIT_60, level)
    if room and hit > room then hit = room end
    return sum(t, POWER)
        + sum(t, INT) * w.int + sum(t, SPI) * w.spi + sum(t, STA) * (w.sta or STAMINA)
        + sum(t, MP5) * w.mp5
        + hit * w.hit
        + percent(sum(t, CRIT), CRIT_60, level) * w.crit
        + percent(sum(t, HASTE), HASTE_60, level) * w.haste
        + sum(t, PEN) * (w.pen or 0)
        + sum(t, DPS) * (ranged and w.wand or w.dps or WEAPON_DPS)
end

local function weights(level)
    for i = 1, #WEIGHTS do
        if level <= WEIGHTS[i][1] then return WEIGHTS[i] end
    end
    return WEIGHTS[#WEIGHTS]
end

-- Is `new` better than what comes off for it? Lists of stats: `old` is the
-- worn piece, `old2` the off hand a two-hander takes away too (or nil).
-- true / false, or nil when the score has nothing to say: no caster value on
-- either side, or a trinket whose worth is an effect no stat list holds.
function Shadow.Better(new, old, old2, ranged, trinket)
    if not (new and old) then return nil end
    local level = UnitLevel("player")
    local w = weights(level)
    local room
    local oldHit = sum(old, HIT) + (old2 and sum(old2, HIT) or 0)
    if oldHit > 0 or sum(new, HIT) > 0 then
        local own = ownHit()
        if own then
            local cap = level >= LEVEL_CAP and MISS_BOSS or MISS_LEVELLING
            room = math.max(0, cap - (own - percent(oldHit, HIT_60, level)))
        end
    end
    local a = score(new, w, level, ranged, room)
    local b = score(old, w, level, ranged, room)
    if old2 then b = b + score(old2, w, level, false, room) end
    if a == 0 and b == 0 then return nil end
    if trinket and (a == 0 or b == 0) then return nil end
    return a - b > 0.05
end

-- --------------------------------------------------------------- the spec --

local inShadow                          -- nil = ask again

function Shadow.ForgetSpec() inShadow = nil end

local function mostlyShadow()
    if inShadow ~= nil then return inShadow end
    local best, at, total = 0, nil, 0
    for i = 1, TREES do
        local ok, _, _, _, _, _, _, points = pcall(C_SpecializationInfo.GetSpecializationInfo, i)
        points = ok and type(points) == "number" and ns.CanRead(points) and points or 0
        total = total + points
        if points > best then best, at = points, i end
    end
    -- no points yet, or the talents are not loaded: no answer to keep
    if total == 0 then return false end
    inShadow = at == SHADOW_TREE
    return inShadow
end

function Shadow.IsPriest()
    local _, class = UnitClass("player")
    return class == "PRIEST"
end

-- Does the arrow weigh for shadow right now?
function Shadow.Active()
    local mode = Bags.db().upgradeShadow
    if mode == "off" or not Shadow.IsPriest() then return false end
    return mode == "always" or mostlyShadow()
end
