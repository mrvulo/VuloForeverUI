-- VuloForeverUI / Modules / Nameplates
--
-- Enemy nameplates built from our own frames. Blizzard's plate stays alive but
-- invisible (Suppress.lua): it keeps click selection, the widget container and
-- the soft-target icon working, and we never have to fight CompactUnitFrame for
-- the layout of a frame it re-lays out on every update.
--
-- The rules every file in this folder follows (docs/superpowers/specs/
-- 2026-09-20-nameplates-design.md has the evidence):
--   * a secret only ever travels into a widget setter;
--   * a two-way choice on a secret boolean is folded by the client
--     (ns.FoldColor, ns.AlphaFromBool), never branched on;
--   * "is there a value" is ns.Exists(v), nothing else;
--   * branches hang on OUR plain state (plate.isCasting, plate.isTarget);
--   * nothing is written onto a Blizzard frame -- weak tables hold that state.
--
-- This file: the module, its defaults, the pool, the manager events, CVars and
-- the clickable area. It loads first and calls into the other files only from
-- OnEnable and event handlers, when all of them exist.
local _, ns = ...

local NP = {
    plates  = {},   -- unit token -> our plate
    byNameplate = setmetatable({}, { __mode = "k" }),   -- base plate -> our plate
    pending = {},   -- unit token -> true: has a Blizzard plate we left alone (not attackable)
    gen     = 1,    -- appearance generation; a plate restyles when its own is older
    ctx     = { inGroup = false, isTank = false, inInstance = false },
}
ns.NP = NP

local function c(r, g, b, a) return { r = r, g = g, b = b, a = a } end

-- Which unit a base plate is showing. The field is unitToken and the getter is
-- GetUnit -- the retail name namePlateUnitToken does NOT exist on 1.60.1
-- (proven in the client 2026-09-20: reading it gave nil and UnitIsUnit threw).
function NP.UnitOf(nameplate)
    if not nameplate then return nil end
    local unit = (nameplate.GetUnit and nameplate:GetUnit()) or nameplate.unitToken
    return type(unit) == "string" and unit or nil
end

local M = ns:RegisterModule("nameplates", {
    name        = "Nameplates",
    group       = "HUD",
    description = "Enemy nameplates with health, cast bar, threat colours and target effects.",
    defaults = {
        enabled = true,

        -- style
        showBorder = true, borderSize = 1, borderColor = c(0, 0, 0),
        -- the border wears the bar's colour (hostile red, neutral yellow, the
        -- threat colours) instead of the fixed one above
        borderBarColor = false,
        wrapBorderCastbar = true,
        bgColor = c(.031, .031, .031), bgAlpha = .8,
        absorbStyle = "blizzard", absorbColor = c(.694, .643, .537), absorbAlpha = 90,
        healthBarTexture = "Atrocity", castBarTexture = "Atrocity",
        healthBarWidth = 220, healthBarHeight = 27,

        -- text slots: what each one shows and how. A name element can sit in
        -- one slot only (NP.AssignTextSlot keeps that true).
        textSlots = {
            Top    = { element = "none",          size = 10, color = c(1, 1, 1), x = 0, y = 0, decimal = false },
            Right  = { element = "healthNumPct",  size = 13, color = c(1, 1, 1), x = 0, y = 0, decimal = false },
            Left   = { element = "enemyName",     size = 13, color = c(1, 1, 1), x = 0, y = 0, decimal = false },
            Center = { element = "none",          size = 13, color = c(1, 1, 1), x = -42, y = 0, decimal = false },
        },
        enemyNameWidthPct = 100, enemyNameWrap = false,
        levelDifficultyColor = true,

        -- icon slots
        raidMarkerPos = "top", classificationSlot = "topright",
        classificationShowInInstances = false,
        iconSlots = {
            top     = { size = 22, x = 0, y = -10 }, bottom   = { size = 26, x = 0, y = 0 },
            left    = { size = 27, x = 1, y = 0 },   right    = { size = 27, x = -1, y = 0 },
            topleft = { size = 28, x = 0, y = 0 },   topright = { size = 24, x = -4, y = -2 },
        },
        nameRaidMarkerEnabled = false, nameRaidMarkerSize = 14,

        -- auras: the engine shows them, we only say where and how many
        debuffSlot = "left", buffSlot = "topleft", ccSlot = "right",
        auras = {
            debuffs = { max = 5, spacing = 1, crop = true, cropPct = 10, hideBorder = false, grow = "auto",
                        borderSize = 1, borderColor = c(0, 0, 0) },
            buffs   = { max = 4, spacing = 1, crop = true, cropPct = 10, hideBorder = false, grow = "auto",
                        borderSize = 1, borderColor = c(0, 0, 0) },
            cc      = { max = 2, spacing = 1, crop = true, cropPct = 10, hideBorder = false, grow = "auto",
                        borderSize = 1, borderColor = c(0, 0, 0) },
        },
        auraText = {
            duration = { position = "centre",      size = 14, color = c(1, 1, 1), x = 1, y = 0 },
            stacks   = { position = "bottomright", size = 11, color = c(1, 1, 1), x = 0, y = 5 },
        },
        debuffIncludeCC = false, showAllDebuffs = false, allOwnDebuffs = true,
        enemyBuffFilter = "important",

        -- colours: enemy types
        neutral = c(.851, .816, .588), tapped = c(.5, .5, .5),
        enemyInCombat = c(.635, .22, .22), caster = c(.78, .78, .78),
        miniboss = c(.455, .443, .765), boss = c(.451, .506, 1),
        mobTypesInInstancesOnly = true,
        darkenEnemiesOOC = false, darkenOOCRecolor = false, darkenOOCColor = c(.5, .5, .5),
        enemyNameTextReactionColor = false,
        enemyNameHostileColor = c(.39, .11, .09), enemyNameNeutralColor = c(.81, .72, .19),

        -- colours: threat
        tankHasAggro = c(.05, .82, .62), tankHasAggroEnabled = false,
        tankHasAggroOverrideMobType = false, tankHasAggroOverrideBoss = true,
        classicTankAggro = false,
        tankLosingAggro = c(1, .773, .427), tankNoAggro = c(1, .655, .2),
        offTankAggro = c(.392, .514, .635), offTankAggroEnabled = true,
        dpsHasAggro = c(1, .655, .2), dpsNearAggro = c(1, .773, .427),
        dpsNoAggro = c(.35, .75, .35), dpsNoAggroEnabled = false,
        dpsNoAggroOverrideMiniBoss = false, dpsNoAggroOverrideCaster = false,
        dpsNoAggroOverrideBoss = true,
        assumeTank = false,

        -- target, focus, hover
        target = c(.459, .89, .58), targetColorEnabled = false,
        focus = c(.051, .82, .62), focusColorEnabled = false,
        targetGlow = false, targetGlowBorderColor = true, targetGlowHighlight = false,
        targetGlowBorderSize = false, targetBorderSizeValue = 1,
        targetBorderColor = c(1, 1, 1), targetGlowColor = c(.451, .506, 1), targetGlowAlpha = 1,
        targetHighlightColor = c(1, 1, 1), targetHighlightAlpha = .2,
        targetOverlayTexture = "none", targetOverlayColor = c(1, 1, 1), targetOverlayAlpha = .4,
        targetOverlayFullBgAlpha = false, targetOverlayNoTint = false,
        focusOverlayTexture = "none", focusOverlayColor = c(1, 1, 1), focusOverlayAlpha = 1,
        focusOverlayFullBgAlpha = false, focusOverlayNoTint = false,
        hoverOverlayTexture = "none", hoverOverlayFullBgAlpha = false,
        hoverGlow = false, hoverGlowBorderColor = false, hoverGlowHighlight = true,
        hoverGlowBorderSize = false, hoverBorderSizeValue = 2,
        hoverBorderColor = c(1, 1, 1), hoverGlowColor = c(.4117, .6667, 1), hoverGlowAlpha = 1,
        hoverColor = c(1, 1, 1), hoverAlpha = .3,
        showTargetArrows = false, targetArrowScale = 1,
        targetArrowColor = c(1, 1, 1), targetArrowClassColor = false,
        targetScale = 100, nonTargetAlpha = 70, nonTargetKeepFocus = true,
        hashLineEnabled = false, hashLinePercent = 20, hashLineColor = c(1, 1, 1),
        focusLetterEnabled = false, focusLetterAnchor = "CENTER",
        focusLetterX = 0, focusLetterY = 0, focusLetterSize = 18,
        focusCastHeight = 100,

        -- cast bar
        castBarHeight = 20, castBarOffsetY = -4,
        castBar = c(.624, .749, 1), castBarUninterruptible = c(.486, .486, .486),
        interruptReady = c(.78, .78, .78),
        interruptMidCastEnabled = false, interruptMidCastColor = c(.318, .82, .357),
        kickTickEnabled = true, kickTickColor = c(1, 1, 1),
        castBarImportant = c(1, .2, .2), importantCastColorEnabled = false,
        importantCastGlow = false, importantCastGlowColor = c(1, 1, 1),
        castBarShieldEnabled = false, castBarSparkEnabled = false,
        interruptedFlashEnabled = true, interruptedFlashColor = c(.102, .8, .102),
        castScale = 100,
        castBgColor = c(.031, .031, .031), castBgAlpha = .8,
        castBorderSize = 1, castBorderColor = c(0, 0, 0),
        showCastIcon = true, castIconScale = 1, castIconOffsetX = 0, castIconOffsetY = 0,
        castbarIconInWidth = true, castIconOnRight = false, castIconFullSize = false,
        castIconTargetBorder = false, hideCastIconBorder = false,
        castNameSide = "left", castNameSize = 13, castNameColor = c(1, 1, 1),
        castNameOffsetX = 0, castNameOffsetY = 0, castNameWidthPct = 100, castNameWrap = false,
        castCombineNameTarget = false,
        castTargetSide = "right", castTargetSize = 12, castTargetColor = c(1, 1, 1),
        castTargetClassColor = true, castTargetOffsetX = 32, castTargetOffsetY = -16,
        castTargetWidthPct = 42, castTargetWrap = false, castTargetFirstName = false,
        showCastTimer = true, castTimerSide = "right", castTimerSize = 13,
        castTimerColor = c(1, 1, 1), castTimerOffsetX = 0, castTimerOffsetY = 0,
        hideEnemyNameWhileCasting = false,

        -- extras
        questMobEnabled = true, questMobColorEnabled = true,
        -- the first open objective's progress ("3/8") on the marker's spot
        questObjectiveText = true, questObjectiveTextSize = 13,
        questMobColor = c(.451, .506, 1),
        executeEnabled = true, executeThreshold = 20,
        executeGlowSize = 6,
        comboEnabled = false, comboColor = c(1, .84, .3),
        comboHeight = 5, comboGap = 2, comboOffset = 2,
        -- warriors: the icon above the target's plate while Overpower can be pressed
        overpowerEnabled = true, overpowerAnyStance = true, overpowerRound = true,
        overpowerSize = 32, overpowerX = 0, overpowerY = 0,
        -- druids and rogues: the same for Rip / Eviscerate from this many points on
        finisherEnabled = true, finisherPoints = 3, finisherRound = true,
        finisherSize = 32, finisherX = 0, finisherY = 0,

        -- friendly plates
        showFriendlyPlayers = true, friendlyNameOnly = true, showFriendlyNPCs = false,
        friendlyNameSize = 14, classColorFriendly = true,
        friendlyBarColor = c(.314, .8, .408), friendlyNPCColor = c(0, 1, 0),
        friendlyClickThrough = true,

        -- spacing and behaviour
        stackingEnabled = true, stackSpacingScale = 70,
        hitboxScaleX = 100, hitboxScaleY = 115,
        showEnemyPets = false, hideEnemyPlatesOOC = false,
    },
})
NP.mod = M

function NP.db() return M.db end

-- A settings change: every live plate restyles once, new ones pick it up from
-- the generation stamp.
function NP.Bump()
    NP.gen = NP.gen + 1
    -- The settings preview is our own frame, not a plate on a unit: it follows
    -- every setting even while the module itself is switched off.
    if NP.Preview then NP.Preview.Refresh() end
    if not M.active then return end
    NP.Extras.WatchAlert()
    for _, plate in pairs(NP.plates) do
        plate:ApplyAppearance()
        plate:Refresh()
    end
end

-- One physical pixel in a plate's own units.
--
-- NEVER from a live GetEffectiveScale of anything inside the nameplate tree.
-- The client scales a base plate itself, and a plate that has just come up
-- starts tiny and grows: a size measured in that moment came out thirty to
-- seventy times too large and stayed -- a target border as thick as the bar
-- is high (a white block around the bar), aura icons spread apart, aura
-- borders four pixels thick (the player's screenshots, 2026-11-11 and -13).
-- A plate at rest has the interface scale (measured with /vfnpsnap) times the
-- scale we give it ourselves, and both of those are ours to know.
-- The settings preview is a plain frame in our window; it is measured.
function NP.Pixel(plate, n)
    if plate and plate.isPreview then return ns:Pixel(plate, n) end
    local es = UIParent:GetEffectiveScale()
    if not es or es <= 0 then es = 1 end
    local own = plate and plate.scaleGoal
    if type(own) ~= "number" or own <= 0 then own = 1 end
    local _, physH = GetPhysicalScreenSize()
    if not physH or physH <= 0 then physH = 1080 end
    return (n or 1) * (768 / physH) / (es * own)
end

-- ns.LayoutEdges for a region on a plate: the same four edges, n physical
-- pixels thick, by the plate's pixel above instead of a measured one.
function NP.LayoutEdges(plate, edges, anchor, n, r, g, b, a)
    if not edges then return end
    if n <= 0 then for _, t in pairs(edges) do t:Hide() end; return end
    ns.LayoutEdgesAt(edges, anchor, NP.Pixel(plate, n), r, g, b, a, 0)
end

-- ---------------------------------------------------------------------------
-- Pool
-- ---------------------------------------------------------------------------
-- A plain stack of our own. The client's frame pools hand tainted code a
-- proxied "secure" pool whose behaviour is not ours to rely on; this needs
-- nothing but a table.
local free = {}

function NP.Acquire()
    local plate = table.remove(free)
    if not plate then
        plate = CreateFrame("Frame", nil, UIParent)
        Mixin(plate, NP.Plate)
        plate:Hide()
        plate:Build()
    end
    return plate
end

function NP.Release(plate)
    plate:Clear()
    free[#free + 1] = plate
end

-- Building a plate is a few dozen regions; twenty of them on the first pull is
-- a visible hitch. Spread them out while nothing is happening.
local function prewarm()
    local made, handle = 0, nil
    handle = ns:AddTicker(0.1, function()
        if not M.active or made >= 20 then
            ns:CancelTicker(handle)
            if NP._warm then
                for _, plate in ipairs(NP._warm) do NP.Release(plate) end
                NP._warm = nil
            end
            return
        end
        made = made + 1
        -- One new plate per tick: hold the ones taken so far, give all back at the end.
        NP._warm = NP._warm or {}
        NP._warm[made] = NP.Acquire()
        if made >= 20 then
            for i = 1, made do NP.Release(NP._warm[i]) end
            NP._warm = nil
        end
    end, nil, "nameplates")
end

-- ---------------------------------------------------------------------------
-- Plates coming and going
-- ---------------------------------------------------------------------------
-- Attackable is the line between "ours" and "Blizzard's" in this stage. A plain
-- true only: a secret or nil answer leaves the plate with Blizzard.
local function isEnemy(unit)
    local can = UnitCanAttack("player", unit)
    return not ns.IsSecret(can) and can == true
end

local function attach(unit)
    local have = NP.plates[unit]
    if have then
        -- Our event can arrive before the driver has put its unit frame on the
        -- plate; then there was nothing to suppress yet. The driver hook calls
        -- in again right after, and this is where that frame is taken over.
        if not have.blizz and have.nameplate then have.blizz = NP.Suppress(have.nameplate) end
        return
    end
    local nameplate = C_NamePlate.GetNamePlateForUnit(unit)
    if not nameplate then return end            -- forbidden plate: not ours to touch
    -- An object's plate (soft interact: the herb or ore the sparkle sits on,
    -- QoL/NodeSparkle.lua) is the client's; a health bar on a herb is nonsense.
    local object = UnitIsGameObject(unit)
    if ns.CanRead(object) and object == true then return end
    local isSelf = UnitIsUnit(unit, "player")
    if not ns.IsSecret(isSelf) and isSelf then return end
    if not isEnemy(unit) then
        -- Not an enemy: ours only when the friendly side asks for a real plate.
        -- In name-only mode the client's own plate is left completely alone.
        if not NP.Friendly.WantsOwnPlate(unit) then
            -- "Attackable" can still read false on a unit's very first frame.
            if not NP.pending[unit] then
                NP.pending[unit] = true
                C_Timer.After(0.1, function()
                    if NP.pending[unit] and NP.mod.active then NP.Attach(unit) end
                end)
            end
            return
        end
    end
    NP.pending[unit] = nil
    local blizz = NP.Suppress(nameplate)
    local plate = NP.Acquire()
    NP.plates[unit] = plate
    plate.blizz = blizz
    plate.friendly = not isEnemy(unit)
    plate:SetUnit(unit, nameplate)
end

local function detach(unit)
    NP.pending[unit] = nil
    local plate = NP.plates[unit]
    if not plate then return end
    NP.plates[unit] = nil
    local blizz = plate.blizz
    plate.blizz = nil
    NP.Release(plate)
    NP.Restore(blizz)
end
NP.Attach, NP.Detach = attach, detach

-- A duel starting or ending, a faction flip: the unit keeps its plate and its
-- token, only the answer to "attackable" changes.
local function recheck(_, unit)
    if type(unit) ~= "string" then return end
    if NP.pending[unit] then
        attach(unit)
    elseif NP.plates[unit] then
        local plate = NP.plates[unit]
        if not isEnemy(unit) and not NP.Friendly.WantsOwnPlate(unit) then
            detach(unit)
            NP.pending[unit] = true
        elseif plate.friendly ~= not isEnemy(unit) then
            -- a duel started or ended under a plate we keep: the side changed,
            -- and with it the whole colour chain
            plate.friendly = not isEnemy(unit)
            -- the rows are a matter of the side too: an enemy has them, a
            -- friend does not
            NP.Auras.Detach(plate)
            NP.Auras.Attach(plate)
            NP.Colors.Apply(plate)
            NP.Extras.Update(plate)
        else
            -- same side, other flags: a tag by another player is one of them
            NP.Colors.Apply(plate)
        end
    end
end

-- ---------------------------------------------------------------------------
-- CVars. The client scales and fades plates on its own; we own both, so its
-- share is set to neutral. Every write: the CVar exists, the value differs,
-- out of combat, in a pcall. The values found are kept once and given back
-- when the module is switched off.
-- ---------------------------------------------------------------------------
local CVARS = {
    nameplateMinScale = "1", nameplateMaxScale = "1", nameplateSelectedScale = "1",
    nameplateMaxAlpha = "1", nameplateMinAlpha = "0.6",
    nameplateMaxAlphaDistance = "40", nameplateMinAlphaDistance = "-100000",
    nameplateOverlapH = "1",
    nameplateShowAll = "1",
    -- the class colour of enemy players is read off Blizzard's hidden bar.
    -- (ShowClassColorInNameplate, the retail sibling, does not exist here.)
    nameplateShowClassColor = "1",
}

local showEnemies

local function getCVar(name)
    local ok, v = pcall(C_CVar.GetCVar, name)
    if ok then return v end
end

-- Of the stacking CVar only one bit is ours: kept as a boolean under the CVar's
-- name, and restoreCVars writes it back its own way.
local STACKING = "nameplateStackingTypes"
local function held()
    local t = ns.HeldCVars("nameplates", M.db)
    if M.db.savedStacking ~= nil then
        if t:Get(STACKING) == nil then t:Set(STACKING, M.db.savedStacking) end
        M.db.savedStacking = nil
    end
    return t
end

local function setCVar(name, value)
    local cur = getCVar(name)
    if cur == nil or cur == value then return end
    local saved = held()
    if saved:Get(name) == nil then saved:Set(name, cur) end
    pcall(C_CVar.SetCVar, name, value)
end
NP.SetCVar = setCVar

-- Hands one CVar back: the value it had before we first wrote it, and it is
-- the client's again. A CVar we never wrote is left alone.
function NP.ReleaseCVar(name)
    local saved = held()
    local was = saved:Get(name)
    if was == nil then return end
    pcall(C_CVar.SetCVar, name, was)
    saved:Set(name, nil)
end

local function applyCVars()
    if not M.active then return end      -- queued in a fight the module was switched off in
    for name, value in pairs(CVARS) do setCVar(name, value) end
    setCVar("nameplateShowEnemyPets", M.db.showEnemyPets and "1" or "0")
    if Enum.NamePlateStackType and getCVar("nameplateStackingTypes") ~= nil then
        local bit = Enum.NamePlateStackType.Enemy
        local saved = held()
        if saved:Get(STACKING) == nil and C_CVar.GetCVarBitfield then
            local ok, was = pcall(C_CVar.GetCVarBitfield, "nameplateStackingTypes", bit)
            if ok then saved:Set(STACKING, was and true or false) end
        end
        pcall(C_CVar.SetCVarBitfield, "nameplateStackingTypes", bit, M.db.stackingEnabled and true or false)
    end
end

local function restoreCVars()
    if M.db.hideEnemyPlatesOOC then pcall(C_CVar.SetCVar, "nameplateShowEnemies", "1") end
    local saved = held()
    for name, value in pairs(saved:All()) do
        if name ~= STACKING then
            pcall(C_CVar.SetCVar, name, value)
        elseif Enum.NamePlateStackType then
            pcall(C_CVar.SetCVarBitfield, STACKING, Enum.NamePlateStackType.Enemy, value)
        end
    end
    saved:Clear()
end
ns.OwnsCVars("nameplates", function() return M.active end, restoreCVars)

function NP.ApplyCVars()
    ns:RunOutOfCombatOnce("np-cvars", applyCVars)
end

-- ---------------------------------------------------------------------------
-- Clickable area. The base plate is what the client hit-tests; it is sized to
-- the health bar, and the insets are pushed far out so the client clamps them
-- to exactly that plate. Both setters are PROTECTED: out of combat only, and a
-- change asked for during a fight lands when the fight ends.
-- ---------------------------------------------------------------------------
-- PROTECTED, proven in the client 2026-09-20: called in combat, the client
-- fires ADDON_ACTION_BLOCKED and does nothing -- without raising a Lua error,
-- so the pcall below would report success for a call that was refused. Every
-- caller already goes through RunOutOfCombatOnce; this guard is here so a
-- future one cannot slip past it silently.
local function applyHitbox()
    if not M.active or InCombatLockdown() then return end
    local db = M.db
    if not NP.oldSize then
        local ok, ow, oh = pcall(C_NamePlate.GetNamePlateSize)
        if ok and ns.Num(ow) and ns.Num(oh) then NP.oldSize = { ow, oh } end
    end
    local w = db.healthBarWidth * db.hitboxScaleX / 100
    local h = db.healthBarHeight * db.hitboxScaleY / 100
    pcall(C_NamePlate.SetNamePlateSize, w, h)
    local mgr = C_NamePlateManager
    if mgr and mgr.SetNamePlateHitTestInsets and Enum.NamePlateType then
        local enemy = Enum.NamePlateType.Enemy
        if not NP.oldInsets then
            local ok, l, r, t, b = pcall(mgr.GetNamePlateHitTestInsets, enemy)
            if ok and ns.Num(l) then NP.oldInsets = { l, r, t, b } end
        end
        pcall(mgr.SetNamePlateHitTestInsets, enemy, -10000, -10000, -10000, -10000)
    end
end

-- Switching the module off: insets and plate size as found. The driver is NOT
-- asked to push its size again -- that function writes Blizzard's shared option
-- tables, and written from here they would be tainted for every plate after.
local function restoreHitbox()
    if InCombatLockdown() then return end     -- protected, see applyHitbox
    local old = NP.oldInsets
    if old then
        pcall(C_NamePlateManager.SetNamePlateHitTestInsets, Enum.NamePlateType.Enemy,
            old[1], old[2], old[3], old[4])
    end
    local size = NP.oldSize
    if size then pcall(C_NamePlate.SetNamePlateSize, size[1], size[2]) end
end

function NP.ApplyHitbox()
    if not M.active then return end
    ns:RunOutOfCombatOnce("np-hitbox", applyHitbox)
end

-- "Hide enemy nameplates out of combat": the same CVar the client's own
-- show-enemy-plates key binding flips, so writing it at the combat edges is
-- allowed. Read before write -- an unchanged write still fires CVAR_UPDATE.
function showEnemies(inCombat)
    if not M.db.hideEnemyPlatesOOC then return end
    local want = inCombat and "1" or "0"
    if getCVar("nameplateShowEnemies") ~= want then pcall(C_CVar.SetCVar, "nameplateShowEnemies", want) end
end

-- Leaving the option: enemy plates come back for good.
function NP.ApplyShowEnemies()
    if M.db.hideEnemyPlatesOOC then
        showEnemies(InCombatLockdown())
    elseif getCVar("nameplateShowEnemies") ~= "1" then
        pcall(C_CVar.SetCVar, "nameplateShowEnemies", "1")
    end
end

-- ---------------------------------------------------------------------------
-- Enable / disable
-- ---------------------------------------------------------------------------
local hooksInstalled

function M:OnEnable()
    if not hooksInstalled then
        hooksInstalled = true
        NP.InstallDriverHook()
        -- The driver pushes its own plate size whenever its options change.
        if NamePlateDriverFrame and NamePlateDriverFrame.UpdateNamePlateOptions then
            hooksecurefunc(NamePlateDriverFrame, "UpdateNamePlateOptions", NP.ApplyHitbox)
        end
    end

    self:RegisterEvent("NAME_PLATE_UNIT_ADDED", function(_, unit) attach(unit) end)
    self:RegisterEvent("NAME_PLATE_UNIT_REMOVED", function(_, unit) detach(unit) end)
    self:RegisterEvent("UNIT_FLAGS", recheck)
    self:RegisterEvent("UNIT_FACTION", recheck)
    self:RegisterEvent("DISPLAY_SIZE_CHANGED", NP.ApplyHitbox)
    self:RegisterEvent("UI_SCALE_CHANGED", NP.ApplyHitbox)

    self:RegisterEvent("PLAYER_TARGET_CHANGED", NP.Target.OnTargetChanged)
    self:RegisterEvent("PLAYER_FOCUS_CHANGED", NP.Target.OnFocusChanged)
    self:RegisterEvent("UPDATE_MOUSEOVER_UNIT", NP.Target.OnMouseover)
    self:RegisterEvent("RAID_TARGET_UPDATE", function()
        for _, plate in pairs(NP.plates) do plate:UpdateRaidMarker() end
    end)
    self:RegisterEvent("QUEST_LOG_UPDATE", function()
        NP.Extras.ForgetQuest()
        for _, plate in pairs(NP.plates) do
            plate:UpdateClassification()
            NP.Colors.Apply(plate)
        end
    end)
    self:RegisterEvent("TOOLTIP_DATA_UPDATE", function(_, dataID)
        -- nil is "every tooltip"; anything else must be a readable id
        if type(dataID) == "nil" then
            NP.Extras.OnTooltipData(nil)
        elseif ns.CanRead(dataID) and type(dataID) == "number" then
            NP.Extras.OnTooltipData(dataID)
        end
    end)
    self:RegisterEvent("UNIT_POWER_UPDATE", function(_, unit, powerType)
        if unit == "player" and (powerType == nil or powerType == "COMBO_POINTS") then
            NP.Extras.UpdateCombos()
            NP.Extras.OnComboPoint()
        end
    end)
    self:RegisterEvent("UNIT_MAXPOWER", function(_, unit)
        if unit == "player" then NP.Extras.UpdateCombos() end
    end)

    -- combat edges: the out-of-combat dim, and the "only in combat" switch
    self:RegisterEvent("PLAYER_REGEN_DISABLED", function() NP.Colors.RefreshAll(); showEnemies(true) end)
    self:RegisterEvent("PLAYER_REGEN_ENABLED", function()
        NP.Extras.QuestAfterCombat()
        for _, plate in pairs(NP.plates) do plate:UpdateClassification() end
        NP.Colors.RefreshAll(); showEnemies(false)
    end)
    for _, event in ipairs({ "PLAYER_ENTERING_WORLD", "GROUP_ROSTER_UPDATE",
                             "ZONE_CHANGED_NEW_AREA", "PLAYER_ROLES_ASSIGNED" }) do
        self:RegisterEvent(event, NP.Colors.RefreshAll)
    end
    self:RegisterEvent("SPELLS_CHANGED", function()
        NP.Kick.Resolve()
        NP.Extras.ResolveAlert()
        NP.AuraStyle.RefreshDispel()
    end)
    self:RegisterEvent("UNIT_PET", NP.Kick.Resolve)

    NP.Colors.RefreshContext()
    NP.Kick.Resolve()
    NP.Extras.ResolveAlert()
    NP.AuraStyle.RefreshDispel()
    NP.Friendly.Apply()
    NP.Target.OnTargetChanged()
    showEnemies(InCombatLockdown())

    NP.ApplyCVars()
    NP.ApplyHitbox()

    -- Plates that were up before we were (a /reload in a pack).
    for _, nameplate in ipairs(C_NamePlate.GetNamePlates()) do
        local unit = NP.UnitOf(nameplate)
        if unit then attach(unit) end
    end

    C_Timer.After(2, function() if M.active then prewarm() end end)
end

function M:OnDisable()
    local units = {}
    for unit in pairs(NP.plates) do units[#units + 1] = unit end
    for _, unit in ipairs(units) do detach(unit) end
    wipe(NP.pending)
    NP.Extras.WatchAlert()
    NP.Friendly.Restore()
    ns:RunOutOfCombatOnce("np-cvars-off", restoreCVars)
    ns:RunOutOfCombatOnce("np-hitbox-off", restoreHitbox)
end
