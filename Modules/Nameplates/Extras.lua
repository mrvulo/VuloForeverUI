-- VuloForeverUI / Modules / Nameplates / Extras
--
-- The four things a plate shows that are neither health, cast nor aura:
-- a marker on a quest mob, a glow when the target is low enough to finish,
-- the combo points on the plate of whatever you are hitting, and above it the
-- one spell to press now: a warrior's Overpower while the target's dodge allows
-- it, a druid's Rip or a rogue's Eviscerate with the points and energy for it.
--
-- Three of them look like they need a comparison and do not:
--
--   * the execute glow asks the CLIENT to turn health into a colour. A colour
--     curve is red below the threshold and black (nothing, under ADD) above it, and
--     UnitHealthPercent evaluates it for us -- so the decision "is this mob low
--     enough" is made in C on a number we never see.
--   * a combo point is one bar per pip, each scaled i-1 .. i and fed the secret
--     power. The third pip fills when the value passes 3. Geometry again.
--   * "Overpower can be pressed" is two answers of the client, each folded into
--     the alpha of a frame of its own; one sits in the other, so they multiply.
--     A finisher's two are "usable" (form, energy) and "enough combo points".
--
-- The quest scan is the exception: tooltip lines really are read, so every
-- field is checked for readability first. Its answer is cached per unit; one
-- that could not be read is tried once per fight and again after it.
local _, ns = ...
local NP = ns.NP

local Extras = {}
NP.Extras = Extras

local QUEST_ICON = "Interface\\GossipFrame\\AvailableQuestIcon"
NP.QUEST_ICON = QUEST_ICON

-- ---------------------------------------------------------------------------
-- Quest mobs
--
-- The client puts the quest on the unit's tooltip; there is no "is this a quest
-- mob" API. Scanning a tooltip is not cheap, so the answer is remembered per
-- unit and thrown away when the quest log changes.
--
-- Not in a fight: the log changes with every kill that counts, and a fresh
-- scan has to wait for the fight's end -- thrown away there, the marker went
-- missing for the rest of the fight. So the scan remembers WHICH quests mark
-- the unit, and a change in a fight only asks the log whether those are done:
-- a finished quest takes its marker off at once, the rest stand until the
-- fight's end rescans everything.
--
-- NOT CACHED AS "NO" TOO EARLY. A plate comes up before the client has the
-- unit's quest lines: the first tooltip is often bare, and a "no" cached from
-- it held until the next quest log change. The client says when a tooltip's
-- data fills in (TOOLTIP_DATA_UPDATE, by its dataInstanceID), and that unit is
-- scanned again right then. A scan that met an unreadable line answers
-- "unknown" rather than "no", so it is not kept and the next look tries again;
-- that is also what lets a plate that comes up mid-fight try at once instead
-- of waiting for the fight's end.
-- ---------------------------------------------------------------------------
local questCache = {}   -- unit -> false, or { [questID] = true }; 0 = a quest we could not name
local questStale = false
local questData  = {}   -- unit -> the dataInstanceID its last scan read
local triedBlind = {}   -- unit -> true: an unreadable scan in this fight, no retry until data changes
local questText  = {}   -- unit -> "3/8" or "40%": the first open objective's progress, plain text

-- The progress of an objective line, or nil. The line carries it as numbers
-- (numFulfilled, numRequired); an area objective shown as a percentage has
-- 0/1 there and its real progress only in the text, so a percent in the text
-- wins.
local function progressOf(line)
    local text = line.leftText
    if ns.CanRead(text) and type(text) == "string" then
        local pct = text:match("(%d+)%s*%%")
        if pct then return pct .. "%" end
    end
    local have, need = line.numFulfilled, line.numRequired
    if ns.CanRead(have) and ns.CanRead(need) and type(have) == "number" and type(need) == "number" then
        return have .. "/" .. need
    end
    if ns.CanRead(text) and type(text) == "string" then
        local done, total = text:match("(%d+)%s*/%s*(%d+)")
        if done then return done .. "/" .. total end
    end
    return nil
end

local function onQuest(id)
    local on = C_QuestLog.IsOnQuest and C_QuestLog.IsOnQuest(id)
    return ns.CanRead(on) and on == true
end

local function questDone(id)
    local done = C_QuestLog.IsComplete and C_QuestLog.IsComplete(id)
    return ns.CanRead(done) and done == true
end

-- A table of quest ids, false for "no quest", nil for "could not tell".
local function scanQuest(unit)
    local info = C_TooltipInfo and C_TooltipInfo.GetUnit and C_TooltipInfo.GetUnit(unit, true)
    if type(info) ~= "table" then return nil end
    local dataID = info.dataInstanceID
    questData[unit] = (ns.CanRead(dataID) and type(dataID) == "number") and dataID or nil
    local lines = info.lines
    if type(lines) ~= "table" then return nil end
    local types = Enum.TooltipDataLineType
    -- Only an OPEN objective marks the unit. A title alone does not: the
    -- client keeps a quest's title on the mob after its last kill or drop,
    -- and the marker stayed until the quest was handed in.
    local ids, current, skip, blind, progress = nil, nil, false, false, nil
    for _, line in ipairs(lines) do
        local kind = line.type
        if not ns.CanRead(kind) then
            blind = true
        else
            if kind == types.QuestTitle then
                -- our own quest, still open, not someone else's tooltip line;
                -- the objectives below a title belong to it
                local id = ns.Num(line.id, nil)
                current = id and onQuest(id) and not questDone(id) and id or nil
                -- a title we can read but that is not an open quest of ours:
                -- its objectives count for nothing
                skip = id ~= nil and current == nil
            elseif kind == types.QuestObjective and not skip then
                local done = line.completed
                if ns.CanRead(done) and done == false then
                    ids = ids or {}
                    ids[current or 0] = true
                    progress = progress or progressOf(line)
                end
            end
        end
    end
    if ids then questText[unit] = progress; return ids end
    if blind then return nil end
    questText[unit] = nil
    return false
end

-- The progress to show in place of the marker, when the unit is a quest mob
-- and its objective line carried one.
function Extras.QuestProgress(unit)
    return Extras.IsQuestMob(unit) and questText[unit] or nil
end

function Extras.IsQuestMob(unit)
    if not NP.db().questMobEnabled then return false end
    local cached = questCache[unit]
    if cached == nil then
        -- in a fight one try per unit; its data changing allows the next
        if triedBlind[unit] then return false end
        local ok, res = pcall(scanQuest, unit)
        if not ok then res = false end
        if res == nil then
            -- In a fight: once, then wait for the unit's data or the fight's
            -- end. Out of one: a "no" like any other, which the unit's data
            -- filling in still asks again -- not a scan on every redraw.
            if InCombatLockdown() then triedBlind[unit] = true; return false end
            res = false
        end
        cached = res
        questCache[unit] = cached
    end
    return cached ~= false
end

-- The client filled in a tooltip's data: the unit it belongs to is asked
-- again. nil means every tooltip changed. Only a "no" is asked again, and a
-- marked unit whose progress is still missing: a unit already marked loses its marker through
-- the quest log. And at most twice a second per unit, in case the scan itself
-- is what makes the client send the event.
local rescanAt = {}

function Extras.OnTooltipData(dataID)
    if not NP.db().questMobEnabled then return end
    local now = GetTime()
    for unit, id in pairs(questData) do
        -- a quest mob read before the client had its counts is asked again
        -- too, while its progress is missing
        local open = questCache[unit] == false or triedBlind[unit]
            or (questCache[unit] and not questText[unit] and NP.db().questObjectiveText)
        if open and (dataID == nil or id == dataID) and now - (rescanAt[unit] or 0) >= 0.5 then
            rescanAt[unit] = now
            questCache[unit], triedBlind[unit] = nil, nil
            local plate = NP.plates[unit]
            if plate then
                plate:UpdateClassification()
                NP.Colors.Apply(plate)       -- the quest mob colour asks the same question
            end
        end
    end
end

-- In a fight: drop the quests the log now calls finished (or no longer has).
-- A unit still marked is read again, so its progress counts up with every
-- kill; a read that comes back unreadable keeps what the unit had.
local function pruneFinished()
    for unit, ids in pairs(questCache) do
        if ids then
            for id in pairs(ids) do
                if id ~= 0 and (questDone(id) or not onQuest(id)) then ids[id] = nil end
            end
            if next(ids) == nil then
                questCache[unit], questText[unit] = false, nil
            else
                local ok, res = pcall(scanQuest, unit)
                if ok and type(res) ~= "nil" then questCache[unit] = res end
            end
        end
    end
end

function Extras.ForgetQuest(unit)
    if unit then
        questCache[unit], questData[unit], triedBlind[unit], rescanAt[unit] = nil, nil, nil, nil
        questText[unit] = nil
        return
    end
    if InCombatLockdown() then
        questStale = true
        pruneFinished()
        return
    end
    questStale = false
    wipe(questCache)
    wipe(triedBlind)
    wipe(questText)
end

-- The fight is over: what the log changed in it, and the plates that came up
-- in it unscanned, get their answer now.
function Extras.QuestAfterCombat()
    -- the units the fight could not read get their scan now, stale log or not
    wipe(triedBlind)
    if questStale then Extras.ForgetQuest() end
end

-- ---------------------------------------------------------------------------
-- Execute glow
--
-- The curve is the whole trick: two points, one just below the threshold and
-- one just above, so the client returns a lit colour for a mob in range and
-- BLACK for everything else. Only the colour changes, never the alpha: what
-- the curve does with alpha between its points is not to be relied on, and
-- black adds nothing under the edges' ADD blend, so it is invisible. We hand
-- the result straight to SetVertexColor without ever looking at it.
-- ---------------------------------------------------------------------------
local curve, curveKey

-- Always red: the glow says one thing, and a second colour setting for it
-- only made the row harder to read.
local EXECUTE_RED = { r = 1, g = 0, b = 0 }

local function executeCurve()
    local db = NP.db()
    local c = EXECUTE_RED
    local key = db.executeThreshold
    if curve and curveKey == key then return curve end
    if not (C_CurveUtil and C_CurveUtil.CreateColorCurve and CreateColor) then return nil end
    local ok, new = pcall(C_CurveUtil.CreateColorCurve)
    if not ok or not new then return nil end
    -- UnitHealthPercent hands the curve a FRACTION, so the threshold is /100
    local t = db.executeThreshold / 100
    new:AddPoint(0, CreateColor(c.r, c.g, c.b, 1))
    new:AddPoint(t, CreateColor(c.r, c.g, c.b, 1))
    new:AddPoint(math.min(t + 0.0001, 1), CreateColor(0, 0, 0, 1))
    new:AddPoint(1, CreateColor(0, 0, 0, 1))
    curve, curveKey = new, key
    return curve
end

function Extras.UpdateExecute(plate)
    local glow = plate.executeGlow
    if not glow then return end
    local db = NP.db()
    if not (db.executeEnabled and plate.unit) or plate.friendly then
        glow:Hide()
        return
    end
    local c = executeCurve()
    if not c then glow:Hide(); return end
    -- GetRGBA has to be inside the pcall: the colour comes out of a secret
    -- evaluation, and a throw here would fire once per plate per frame.
    local unit = plate.unit
    -- A dead unit sits at 0 % and would light up: black instead. Read before
    -- it is tested -- the flag may come back secret, and a test would throw.
    local dead = UnitIsDeadOrGhost(unit)
    if ns.CanRead(dead) and dead == true then
        for _, tex in ipairs(plate.executeEdges) do tex:SetVertexColor(0, 0, 0, 1) end
        glow:Show()
        return
    end
    local ok, r, g, b, a = pcall(function()
        return UnitHealthPercent(unit, true, c):GetRGBA()
    end)
    if not ok then glow:Hide(); return end
    for _, tex in ipairs(plate.executeEdges) do tex:SetVertexColor(r, g, b, a) end
    glow:Show()
end

-- ---------------------------------------------------------------------------
-- Combo points
--
-- Forever has exactly one secondary resource, and the player's own power is
-- secret even out of combat -- so a pip is a bar with the range i-1 .. i, and
-- the client decides how full it is.
-- ---------------------------------------------------------------------------
local MAX_PIPS = 10

local function comboMax()
    local max = ns.Num(UnitPowerMax("player", Enum.PowerType.ComboPoints), 0)
    if max <= 0 or max > MAX_PIPS then return 0 end
    return max
end

function Extras.UpdateCombo(plate)
    local bar = plate.comboBar
    if not bar then return end
    local db = NP.db()
    if not (db.comboEnabled and plate.isTarget and plate.unit) then
        bar:Hide()
        return
    end
    local max = comboMax()
    if max == 0 then bar:Hide(); return end

    local width = db.healthBarWidth
    local gap = db.comboGap
    local pipW = (width - gap * (max - 1)) / max
    local value = UnitPower("player", Enum.PowerType.ComboPoints)   -- secret
    local c = db.comboColor
    for i = 1, MAX_PIPS do
        local pip = plate.comboPips[i]
        if i <= max then
            pip:ClearAllPoints()
            pip:SetSize(pipW, db.comboHeight)
            pip:SetPoint("BOTTOMLEFT", bar, "BOTTOMLEFT", (i - 1) * (pipW + gap), 0)
            pip:SetStatusBarColor(c.r, c.g, c.b)
            pip:SetMinMaxValues(i - 1, i)
            pip:SetValue(value)
            pip:Show()
        else
            pip:Hide()
        end
    end
    bar:SetSize(width, db.comboHeight)
    bar:Show()
end

-- ---------------------------------------------------------------------------
-- Overpower
--
-- The client knows when the target has dodged: IsSpellUsable says yes to
-- Overpower only then (and in the right stance, with the rage for it). There
-- is no combat log to watch a dodge in, and here none is needed. The spell's own
-- cooldown is the second question; without the global one, or the icon would
-- blink on every other ability.
--
-- Asked ten times a second, only while the icon's plate is the target's: the
-- end of a cooldown has no event of its own.
-- ---------------------------------------------------------------------------
-- Which spell the icon stands for, by class. `key` is the prefix of its
-- settings; the ranks are listed highest first. `lasts`: the seconds its bleed
-- runs (every rank, whatever the points); while it does, there is no icon.
local OVERPOWER = { key = "overpower", icon = 7384, ranks = { 11585, 11584, 7887, 7384 } }
local ALERTS = {
    WARRIOR = OVERPOWER,
    DRUID = { key = "finisher", icon = 1079, lasts = 12,        -- Rip
        ranks = { 9896, 9894, 9752, 9493, 9492, 1079 } },
    ROGUE = { key = "finisher", icon = 2098,        -- Eviscerate
        ranks = { 31016, 11300, 11299, 8624, 8623, 6762, 6761, 6760, 2098 } },
}

local overpower, finisher           -- the rank this character has, or nil; never both
local alertPlate, alertTicker       -- the one plate that carries the icon now
local ensureAlert                   -- below, with the other building

-- This class's entry above, or nil: then there is no icon and no setting.
function Extras.AlertKind()
    return ALERTS[UnitClassBase("player")]
end

-- Its name in the settings.
function Extras.AlertLabel()
    local L, kind = ns.L, Extras.AlertKind()
    if kind == ALERTS.DRUID then return L["Rip Ready"] end
    if kind == ALERTS.ROGUE then return L["Eviscerate Ready"] end
    return L["Overpower Ready"]
end

local function alertOn(db)
    return (overpower and db.overpowerEnabled) or (finisher and db.finisherEnabled) or false
end

-- The other two stances. There the client answers "not usable" whatever the
-- target did, so the window has to be known another way: a dodge gives the
-- warrior a combo point, in any stance, and the point is the window -- up to
-- five seconds, gone when Overpower is used. A combo count that cannot be
-- read opens no window: then there is no cue, never a wrong one.
--
-- WHICH enemy dodged, the point does not say. UNIT_COMBAT names it, but for a
-- white swing up to 0.6 s late. No need to wait for that one: a white swing
-- only ever goes at the target. So the point alone settles it, unless
--   * an ability of ours went out just before: its report comes with the
--     point (0.1 s), and only Cleave and Whirlwind can mean somebody else;
--   * Sweeping Strikes may be up, or the target has just changed: then the
--     swing may have been at another enemy and the late report is waited for.
-- In those cases nothing is shown until it is known, or the wait is over.
local BATTLE_STANCE = 17            -- GetShapeshiftFormID
local WINDOW = 5
local REPORT_BEFORE, REPORT_AFTER = 0.25, 1     -- a report this far around the point is its own
local CAST_BEFORE = 0.25            -- a cast this close before the point may be what was dodged
local WAIT_CAST, WAIT_SWING = 0.15, 0.7
local SETTLE = 0.5                  -- "usable" may lag a new stance or target this long
local CUE_ALPHA = 0.6
local CLEAVE, WHIRLWIND, SWEEPING = 845, 1680, 12292    -- matched by name: every rank
local SWEEPING_TIME = 20            -- longer than it lasts; the buff is not readable in a fight

local points, gainedAt, windowEnds, waitUntil = 0, -math.huge, 0, 0
local dodger                        -- the plate the window belongs to
local gainTarget                    -- the target's plate when the point came
local named, certain                -- by a report; by a white swing, no report can change it
local dodgeAt, dodgePlate = -math.huge, nil
local castAt, spreadAt, sweepingUntil, targetAt = -math.huge, -math.huge, 0, -math.huge
local battle, battleAt = true, -math.huge

local function windowOn(plate)
    local now = GetTime()
    return dodger == plate and now < windowEnds and now >= waitUntil
end

-- Bright: press it now. Pale and still: the window is open, change stance.
local function styleAlert(plate, cue)
    if plate.alertCue == cue then return end
    plate.alertCue = cue
    plate.alertIcon:SetDesaturated(cue)
    plate.alertHalo:SetShown(not cue)
end

-- "At least that many combo points" as an alpha. A count that can be read is
-- compared; a secret one goes through a curve that is 0 below the mark and 1
-- from it on, so the client compares. Nil: neither way is open.
local pointsCurve, pointsCurveAt

local function pointsAlpha(need)
    local v = UnitPower("player", Enum.PowerType.ComboPoints)
    if ns.CanRead(v) then
        return type(v) == "number" and v >= need and 1 or 0
    end
    local max = comboMax()
    if max < need or not (UnitPowerPercent and C_CurveUtil and C_CurveUtil.CreateCurve) then return nil end
    local mark = (need - 0.5) / max         -- between two counts: no rounding decides
    if pointsCurveAt ~= mark then
        local new = C_CurveUtil.CreateCurve()
        new:AddPoint(0, 0)
        new:AddPoint(mark, 0)
        new:AddPoint(mark + 0.0001, 1)
        new:AddPoint(1, 1)
        pointsCurve, pointsCurveAt = new, mark
    end
    return UnitPowerPercent("player", Enum.PowerType.ComboPoints, false, pointsCurve)
end

-- The bleed still on the target. Its aura cannot be read in a fight, so its end
-- is counted from our own cast: per enemy where the GUID can be read, and on
-- the plate for as long as that stays with this enemy. In the last seconds the
-- icon may come back: time to put it on again.
local REFRESH = 2
local LANDED = 0.5                  -- the points go this close to a cast that landed
local dotEnds = {}                  -- [guid] = when it runs out
local spentAt = -math.huge          -- when the points last went down

local function readableGUID(unit)
    local guid = UnitGUID(unit)
    return ns.CanRead(guid) and type(guid) == "string" and guid or nil
end

local function dotRuns(plate)
    local guid = readableGUID(plate.unit)
    local ends = guid and dotEnds[guid] or plate.dotEnds
    return ends ~= nil and GetTime() < ends - REFRESH
end

local function dotCast(lasts)
    local at, plate, guid = GetTime(), alertPlate, readableGUID("target")
    for g, ends in pairs(dotEnds) do
        if ends <= at then dotEnds[g] = nil end
    end
    local ends = at + lasts
    local was = guid and dotEnds[guid] or plate and plate.dotEnds
    local function set(from, to)
        if guid and dotEnds[guid] == from then dotEnds[guid] = to end
        if plate and plate.dotEnds == from then plate.dotEnds = to end
    end
    if guid then dotEnds[guid] = ends end
    if plate then plate.dotEnds = ends end
    -- "Succeeded" also comes for a cast that was dodged or missed. That one
    -- keeps the points: then what was there before still counts.
    C_Timer.After(LANDED, function()
        local v = UnitPower("player", Enum.PowerType.ComboPoints)
        if ns.CanRead(v) and type(v) == "number" and v > 0 and spentAt < at - LANDED then
            set(ends, was)
        end
    end)
end

-- A finisher: usable (the form and the energy for it) and enough points. It has
-- no cooldown of its own, so the inner frame is free for the points.
local function paintFinisher(plate)
    local dead = UnitIsDeadOrGhost(plate.unit)
    dead = ns.CanRead(dead) and dead == true
    local usable = not dead and C_Spell.IsSpellUsable(finisher)
    if not ns.Exists(usable) then usable = false end
    if not ns.IsSecret(usable) and not usable then plate.alert:Hide(); return end
    if dotRuns(plate) then plate.alert:Hide(); return end
    local enough = pointsAlpha(NP.db().finisherPoints)
    if not ns.Exists(enough) or (ns.CanRead(enough) and enough == 0) then plate.alert:Hide(); return end
    styleAlert(plate, false)
    ns.AlphaFromBool(plate.alert, usable, 1, 0)
    plate.alertGate:SetAlpha(enough)
    plate.alert:Show()
end

local function paintAlert()
    local plate = alertPlate
    if not (plate and plate.unit and (overpower or finisher)) then
        ns:CancelTicker(alertTicker)
        alertTicker = nil
        return
    end
    if finisher then paintFinisher(plate); return end
    local form = GetShapeshiftFormID()
    -- a stance that cannot be read counts as the right one: no cue
    local now = not ns.CanRead(form) or type(form) ~= "number" or form == BATTLE_STANCE
    if now and not battle then battleAt = GetTime() end
    battle = now

    local dead = UnitIsDeadOrGhost(plate.unit)
    dead = ns.CanRead(dead) and dead == true
    local open = NP.db().overpowerAnyStance and not dead and windowOn(plate)
    -- Nearly always the answer is a plain "no": then the frame is hidden, which
    -- stops its pulse too, and the cooldown is not even asked for.
    if battle then
        local usable = not dead and C_Spell.IsSpellUsable(overpower)
        -- Both answers may be secret: "nothing" is found by type, the rest folded.
        if not ns.Exists(usable) then usable = false end
        -- just switched away from the enemy that dodged: the client may still
        -- say yes for a moment, but it means the other one
        if GetTime() - targetAt < SETTLE and GetTime() < windowEnds and dodger and dodger ~= plate then
            usable = false
        end
        -- just switched for it: the cue stands until the client has caught up
        local floor = (open and GetTime() - battleAt < SETTLE) and CUE_ALPHA or 0
        if floor == 0 and not ns.IsSecret(usable) and not usable then plate.alert:Hide(); return end
        styleAlert(plate, false)
        ns.AlphaFromBool(plate.alert, usable, 1, floor)
    else
        if not open then plate.alert:Hide(); return end
        styleAlert(plate, true)
        plate.alert:SetAlpha(CUE_ALPHA)
    end
    local ready = true
    local cd = C_Spell.GetSpellCooldownDuration(overpower, true)
    if ns.Exists(cd) then ready = cd:IsZero() end
    ns.AlphaFromBool(plate.alertGate, ready, 1, 0)
    plate.alert:Show()
end

-- The player's combo points changed: one more opens the window (or starts it
-- over), none left closes it.
-- For a finisher the count itself is the question: painted at once.
function Extras.OnComboPoint()
    local v = UnitPower("player", Enum.PowerType.ComboPoints)
    if finisher then
        local count = ns.CanRead(v) and type(v) == "number" and v or 0
        if count < points then spentAt = GetTime() end
        points = count
        if alertPlate then paintAlert() end
    end
    if not overpower then return end
    if not ns.CanRead(v) or type(v) ~= "number" then
        points, windowEnds = 0, 0
        return
    end
    local now = GetTime()
    if v > points then
        gainedAt, windowEnds, waitUntil = now, now + WINDOW, 0
        gainTarget, dodger = alertPlate, alertPlate
        local late = now < sweepingUntil or now - targetAt <= SETTLE
        certain = not late and now - castAt > CAST_BEFORE
        named = false
        if not certain then
            if dodgePlate and now - dodgeAt <= REPORT_BEFORE then
                dodger, named, dodgePlate = dodgePlate, true, nil       -- spent: not the next point's too
            elseif late then
                waitUntil = now + WAIT_SWING
            elseif now - spreadAt <= CAST_BEFORE then
                waitUntil = now + WAIT_CAST
            end
        end
    elseif v == 0 then
        windowEnds = 0
    end
    points = v
    if alertPlate then paintAlert() end
end

-- An enemy avoided something, anybody's: it only counts next to a new point.
function Extras.OnUnitCombat(_, unit, action)
    if not overpower or not ns.CanRead(action) or action ~= "DODGE" then return end
    if not ns.CanRead(unit) or type(unit) ~= "string" then return end
    local plate = NP.plates[unit] or (unit == "target" and alertPlate) or nil
    if not plate then return end
    local now = GetTime()
    -- In a group another enemy may dodge a friend's attack in the same moment:
    -- a report about the target outweighs one about anybody else.
    if not (plate ~= alertPlate and dodgePlate and dodgePlate == alertPlate and now - dodgeAt <= REPORT_BEFORE) then
        dodgeAt, dodgePlate = now, plate
    end
    if now >= windowEnds then return end
    if not certain and now - gainedAt <= REPORT_AFTER and (not named or plate == gainTarget) then
        dodger, named, waitUntil, dodgePlate = plate, true, 0, nil
    elseif plate ~= dodger and now > gainedAt
        and (now == castAt or (plate == alertPlate and now - targetAt > SETTLE and not IsInGroup())) then
        -- A second enemy dodging takes the window over, and the point stays at
        -- one: no event. Known to be ours in the frame of our own cast, or
        -- when nobody else is there to be dodged.
        dodger, certain, waitUntil = plate, true, 0
        gainedAt, windowEnds = now, now + WINDOW
    else
        return
    end
    if alertPlate then paintAlert() end
end

-- What the player cast last: whose dodge a point can be hangs on it, and for a
-- finisher that bleeds, until when it does.
function Extras.OnPlayerCast(_, unit, _, spellID)
    if not ns.CanRead(unit) or unit ~= "player" then return end
    if finisher then
        local lasts = Extras.AlertKind().lasts
        if lasts and ns.CanRead(spellID) and C_Spell.GetSpellName(spellID) == C_Spell.GetSpellName(finisher) then
            dotCast(lasts)
            if alertPlate then paintAlert() end
        end
        return
    end
    if not overpower then return end
    local now = GetTime()
    local name = ns.CanRead(spellID) and C_Spell.GetSpellName(spellID) or nil
    if name and name == C_Spell.GetSpellName(overpower) then return end     -- cannot be dodged
    castAt = now
    if not name or name == C_Spell.GetSpellName(CLEAVE) or name == C_Spell.GetSpellName(WHIRLWIND) then
        spreadAt = now
    elseif name == C_Spell.GetSpellName(SWEEPING) then
        sweepingUntil = now + SWEEPING_TIME
    end
    -- The point came first in the same frame and passed for a white swing's.
    if certain and now == gainedAt and spreadAt == now then
        certain = false
        if dodgePlate and now - dodgeAt <= REPORT_BEFORE then
            dodger, named, dodgePlate = dodgePlate, true, nil
        else
            waitUntil = now + WAIT_CAST
        end
        if alertPlate then paintAlert() end
    end
end

function Extras.OnTargetSwitch()
    targetAt = GetTime()
end

-- The plate goes back to the pool: the next enemy on it has dodged nothing.
function Extras.DropAlert(plate)
    Extras.HideAlert(plate)
    plate.dotEnds = nil
    if dodger == plate then dodger = nil end
    if dodgePlate == plate then dodgePlate = nil end
end

function Extras.HideAlert(plate)
    if alertPlate == plate then alertPlate = nil end
    if plate.alert then plate.alert:Hide() end
end

function Extras.UpdateAlert(plate)
    if not (alertOn(NP.db()) and plate.unit and plate.isTarget)
        or plate.friendly then
        Extras.HideAlert(plate)
        return
    end
    ensureAlert(plate)
    alertPlate = plate
    paintAlert()
    if not alertTicker then alertTicker = ns:AddTicker(0.1, paintAlert, nil, "nameplates") end
end

-- A new rank trained, a talent build swapped: which one is in the book.
function Extras.ResolveAlert()
    overpower, finisher = nil, nil
    local kind = Extras.AlertKind()
    for _, id in ipairs(kind and kind.ranks or {}) do
        if NP.Kick.Known(id) then
            if kind == OVERPOWER then overpower = id else finisher = id end
            break
        end
    end
    Extras.WatchAlert()
    for _, plate in pairs(NP.plates) do Extras.UpdateAlert(plate) end
end

-- The two events only the icon needs: what the player casts, and for Overpower
-- UNIT_COMBAT. That one comes for everybody around and often: a frame of its own
-- takes it on the shortest way, and only while there is an icon to show at all.
local watcher = CreateFrame("Frame")
watcher:SetScript("OnEvent", function(_, event, ...)
    if event == "UNIT_COMBAT" then Extras.OnUnitCombat(event, ...) else Extras.OnPlayerCast(event, ...) end
end)

function Extras.WatchAlert()
    local want = NP.mod.active and alertOn(NP.db()) and (overpower and "dodge" or "cast") or false
    if watcher.on == want then return end
    watcher.on = want
    watcher:UnregisterAllEvents()
    if want == "dodge" then watcher:RegisterEvent("UNIT_COMBAT") end
    if want then watcher:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player") end
end

-- How far above the health bar the icon starts: over the name line and over
-- whatever sits in the three slots up there, so it never covers any of it.
-- From the settings, never measured.
function Extras.AlertBase(db)
    local top = db.textSlots.Top
    local room = (top.element ~= "none") and (top.size + 4) or 2
    local reach = room
    for _, slot in ipairs({ "top", "topleft", "topright" }) do
        local what = NP.IconInSlot(slot)
        if what ~= "none" then
            local cfg, a = db.iconSlots[slot], db.auras[what]
            local high = cfg.size
            if a and a.grow == "up" then high = a.max * (cfg.size + a.spacing) end
            reach = math.max(reach, room + cfg.y + high + 4)
        end
    end
    return reach
end

-- The settings preview has no target to dodge or finish: the icon is shown as it
-- will stand. Returns how far it reaches above the bar, or nil without one.
function Extras.PreviewAlert(plate, db)
    local kind = Extras.AlertKind()
    if not (kind and db[kind.key .. "Enabled"]) then
        if plate.alert then plate.alert:Hide() end
        return nil
    end
    ensureAlert(plate)
    plate.alert:Show()
    return Extras.AlertBase(db) + db[kind.key .. "Y"] + db[kind.key .. "Size"] + 4
end

-- ---------------------------------------------------------------------------
-- Build and layout
-- ---------------------------------------------------------------------------
local WHITE = "Interface\\Buttons\\WHITE8X8"

-- The execute glow: one soft-edged rectangle laid around the health bar as a
-- nine-slice of soft-glow.tga. It reaches executeGlowSize past the bar, its
-- corners twice that, so the soft rim straddles the bar's edge -- half
-- outside, half on the bar -- and the centre lays a red wash over the bar
-- itself. Every piece is tinted with the colour the curve hands back, so they
-- stay secret-safe and, under ADD, invisible while the curve answers black.
local GLOW_TEX = "Interface\\AddOns\\VuloForeverUI\\Media\\textures\\soft-glow"
local ROUND_MASK = "Interface\\AddOns\\VuloForeverUI\\Media\\Masks\\csquare_mask.tga"
local ROUND_MARGIN = 10 / 108       -- the file leaves 10 of 128 px empty on each side
local ROUND_RADIUS = 0.14           -- its corner radius as a share of the shape, measured
-- the ready glow of the spell icon: the same art cut closer to its corners,
-- and no middle, the icon covers that
local HALO_CUT = 0.3
local HC1, HC2 = HALO_CUT, 1 - HALO_CUT
local HALO_PIECES = {
    tl     = { 0, HC1, 0, HC1 },
    tr     = { HC2, 1, 0, HC1 },
    bl     = { 0, HC1, HC2, 1 },
    br     = { HC2, 1, HC2, 1 },
    top    = { HC1, HC2, 0, HC1 },
    bottom = { HC1, HC2, HC2, 1 },
    left   = { 0, HC1, HC1, HC2 },
    right  = { HC2, 1, HC1, HC2 },
}
local GLOW_MARGIN = 0.48
local M1, M2 = GLOW_MARGIN, 1 - GLOW_MARGIN
local GLOW_PIECES = {
    -- key     texcoords (l, r, t, b)
    tl     = { 0, M1, 0, M1 },
    tr     = { M2, 1, 0, M1 },
    bl     = { 0, M1, M2, 1 },
    br     = { M2, 1, M2, 1 },
    top    = { M1, M2, 0, M1 },
    bottom = { M1, M2, M2, 1 },
    left   = { 0, M1, M1, M2 },
    right  = { M2, 1, M1, M2 },
    center = { M1, M2, M1, M2 },
}

function Extras.Build(plate)
    local glow = CreateFrame("Frame", nil, plate)
    glow:SetFrameLevel(math.max(plate.health:GetFrameLevel() - 1, 0))
    glow:Hide()
    plate.executeGlow = glow
    local all = {}
    plate.executeHalo = {}
    for key, tc in pairs(GLOW_PIECES) do
        local t = glow:CreateTexture(nil, "BACKGROUND")
        t:SetTexture(GLOW_TEX)
        t:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
        t:SetVertexColor(0, 0, 0, 1)   -- black: nothing under ADD until the first update
        t:SetBlendMode("ADD")
        plate.executeHalo[key] = t
        all[#all + 1] = t
    end
    plate.executeEdges = all
    -- the pulse runs on the frame; the gate is the textures' colour, so the
    -- two never fight
    local pulse = glow:CreateAnimationGroup()
    pulse:SetLooping("BOUNCE")
    local a = pulse:CreateAnimation("Alpha")
    a:SetFromAlpha(1); a:SetToAlpha(0.35); a:SetDuration(0.55)
    a:SetSmoothing("IN_OUT")
    plate.executePulse = pulse
    glow:SetScript("OnShow", function() pulse:Play() end)
    glow:SetScript("OnHide", function() pulse:Stop() end)

    local bar = CreateFrame("Frame", nil, plate)
    bar:Hide()
    plate.comboBar = bar
    plate.comboPips = {}
    for i = 1, MAX_PIPS do
        local pip = CreateFrame("StatusBar", nil, bar)
        pip:SetStatusBarTexture(WHITE)
        local bg = pip:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints(pip)
        bg:SetColorTexture(0.1, 0.1, 0.1, 0.8)
        plate.comboPips[i] = pip
    end
end

-- A region laid around `host`, `e` past it on every side.
local function around(region, host, e)
    region:ClearAllPoints()
    region:SetPoint("TOPLEFT", host, "TOPLEFT", -e, e)
    region:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", e, -e)
end

-- The pieces of a soft-glow rectangle on `frame`, corners `corner` wide.
local function layoutSlices(h, frame, corner)
    for _, t in pairs(h) do t:ClearAllPoints() end
    for _, key in ipairs({ "tl", "tr", "bl", "br" }) do h[key]:SetSize(corner, corner) end
    h.tl:SetPoint("TOPLEFT", frame, "TOPLEFT")
    h.tr:SetPoint("TOPRIGHT", frame, "TOPRIGHT")
    h.bl:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT")
    h.br:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT")
    h.top:SetPoint("TOPLEFT", h.tl, "TOPRIGHT"); h.top:SetPoint("BOTTOMRIGHT", h.tr, "BOTTOMLEFT")
    h.bottom:SetPoint("TOPLEFT", h.bl, "TOPRIGHT"); h.bottom:SetPoint("BOTTOMRIGHT", h.br, "BOTTOMLEFT")
    h.left:SetPoint("TOPLEFT", h.tl, "BOTTOMLEFT"); h.left:SetPoint("BOTTOMRIGHT", h.bl, "TOPRIGHT")
    h.right:SetPoint("TOPLEFT", h.tr, "BOTTOMLEFT"); h.right:SetPoint("BOTTOMRIGHT", h.br, "TOPRIGHT")
    if h.center then
        h.center:SetPoint("TOPLEFT", h.tl, "BOTTOMRIGHT"); h.center:SetPoint("BOTTOMRIGHT", h.br, "TOPLEFT")
    end
end

-- The spell icon. Built for a plate the first time it is needed: only the
-- target's plate ever shows it, and only for a class in ALERTS.
local function buildAlert(plate)
    -- Two frames for two questions (see Overpower above): the outer one is
    -- "usable", the inner one "off cooldown" or "enough combo points".
    local alert = CreateFrame("Frame", nil, plate.iconFrame)
    alert:Hide()
    local gate = CreateFrame("Frame", nil, alert)
    gate:SetAllPoints(alert)
    plate.alert, plate.alertGate = alert, gate
    local halo = CreateFrame("Frame", nil, gate)
    halo:SetFrameLevel(math.max(gate:GetFrameLevel() - 1, 0))       -- behind the icon, never over it
    plate.alertHalo, plate.alertHaloPieces = halo, {}
    for key, tc in pairs(HALO_PIECES) do
        local t = halo:CreateTexture(nil, "BACKGROUND")
        t:SetTexture(GLOW_TEX)
        t:SetTexCoord(tc[1], tc[2], tc[3], tc[4])
        t:SetBlendMode("ADD")
        plate.alertHaloPieces[key] = t
    end
    plate.alertIcon = gate:CreateTexture(nil, "ARTWORK")
    plate.alertIcon:SetAllPoints(gate)
    plate.alertIcon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    -- The black border is the icon's own shape, a pixel larger underneath it (no
    -- ring art, so it is even all round). Rounded = both under a mask, see
    -- layoutAlert; without the masks both are square.
    plate.alertBorder = gate:CreateTexture(nil, "BORDER")
    plate.alertBorder:SetColorTexture(0, 0, 0, 1)
    plate.alertRound = false
    plate.alertMask, plate.alertBorderMask = gate:CreateMaskTexture(), gate:CreateMaskTexture()
    for tex, mask in pairs({ [plate.alertIcon] = plate.alertMask, [plate.alertBorder] = plate.alertBorderMask }) do
        mask:SetTexture(ROUND_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        tex:SetSnapToPixelGrid(false)
        tex:SetTexelSnappingBias(0)
    end
    -- the pulse is the halo's own, so it never fights the two gates
    local beat = halo:CreateAnimationGroup()
    beat:SetLooping("BOUNCE")
    local b = beat:CreateAnimation("Alpha")
    b:SetFromAlpha(1); b:SetToAlpha(0.3); b:SetDuration(0.45)
    b:SetSmoothing("IN_OUT")
    alert:SetScript("OnShow", function() beat:Play() end)
    alert:SetScript("OnHide", function() beat:Stop() end)
end

local function layoutAlert(plate)
    local db, hp = NP.db(), plate.health
    local kind = Extras.AlertKind()
    local key = kind.key
    local alert, size = plate.alert, db[key .. "Size"]
    alert:ClearAllPoints()
    alert:SetSize(size, size)
    alert:SetPoint("BOTTOM", hp, "TOP", db[key .. "X"], Extras.AlertBase(db) + db[key .. "Y"])
    plate.alertIcon:SetTexture(C_Spell.GetSpellTexture(kind.icon))
    local round = db[key .. "Round"]
    -- The glow file fades out over 18 of its 64 pixels, in circles around the
    -- corners. Those circles start where the icon's own corner rounding does (at
    -- the very corner of a square one), so the glow is equally wide all round
    -- in either shape. A square one starts at full strength: toned down to match.
    local reach = size * 0.25
    around(plate.alertHalo, alert, reach)
    layoutSlices(plate.alertHaloPieces, plate.alertHalo,
        HALO_CUT * 64 / 18 * (reach + (round and size * ROUND_RADIUS or 0)))
    for _, t in pairs(plate.alertHaloPieces) do t:SetVertexColor(1, 0.82, 0.2, round and 1 or 0.6) end
    if plate.alertRound ~= round then
        plate.alertRound = round
        local fn = round and "AddMaskTexture" or "RemoveMaskTexture"
        plate.alertIcon[fn](plate.alertIcon, plate.alertMask)
        plate.alertBorder[fn](plate.alertBorder, plate.alertBorderMask)
    end
    local px = NP.Pixel(plate, 1)
    around(plate.alertBorder, alert, px)
    around(plate.alertMask, alert, size * ROUND_MARGIN)
    around(plate.alertBorderMask, alert, px + (size + 2 * px) * ROUND_MARGIN)
end

function ensureAlert(plate)
    if plate.alert then return end
    buildAlert(plate)
    layoutAlert(plate)
end

function Extras.ApplyAppearance(plate)
    local db = NP.db()
    local hp = plate.health
    local extend = NP.Pixel(plate, db.executeGlowSize)
    -- Corners twice the reach, but never more than half the glow's height:
    -- on a thin bar the top and bottom corners would otherwise overlap.
    local barH = ns.Num(hp:GetHeight(), db.healthBarHeight) or db.healthBarHeight
    local corner = math.min(extend * 2, (barH + extend * 2) / 2)
    local glow = plate.executeGlow
    glow:ClearAllPoints()
    glow:SetPoint("TOPLEFT", hp, "TOPLEFT", -extend, extend)
    glow:SetPoint("BOTTOMRIGHT", hp, "BOTTOMRIGHT", extend, -extend)
    layoutSlices(plate.executeHalo, glow, corner)

    plate.comboBar:ClearAllPoints()
    plate.comboBar:SetPoint("TOP", plate.cast, "BOTTOM", 0, -db.comboOffset)

    if plate.alert then layoutAlert(plate) end
end

function Extras.Update(plate)
    Extras.UpdateExecute(plate)
    Extras.UpdateCombo(plate)
    Extras.UpdateAlert(plate)
end

-- Every plate at once: the player's combo points changed.
function Extras.UpdateCombos()
    for _, plate in pairs(NP.plates) do Extras.UpdateCombo(plate) end
end
