-- VuloForeverUI / Modules / ResourceBars / Swing
--
-- Three swing timers: main hand, off hand, ranged, each its own bar.
--
-- THIS EXISTS BECAUSE THE COMBAT LOG DOES NOT
--
-- On every other client a swing timer is built from COMBAT_LOG_EVENT_UNFILTERED.
-- Here that event is restricted and CombatLogGetCurrentEventInfo is nil, so the
-- usual design is not merely worse, it is impossible. The client replaces it
-- with an event of its own: PLAYER_SWING(swingDuration, swingType), plus
-- PLAYER_SWING_RANGE_UPDATE(swingType, isInRange, checksRange) for the reach.
--
-- The duration arrives as the client's argument and is handed straight to
-- StatusBar:SetTimerDuration when it is an object -- the same route the cast
-- bar takes. Should it arrive as a plain NUMBER instead, it is used as one,
-- but only while it is readable; a secret number cannot even be compared with
-- zero, let alone counted down.
local _, ns = ...
local RB = ns.RB
local L  = ns.L

local Swing = {}
RB.Swing = Swing

local ELAPSED   = Enum.StatusBarTimerDirection and Enum.StatusBarTimerDirection.ElapsedTime or 0
local IMMEDIATE = Enum.StatusBarInterpolation and Enum.StatusBarInterpolation.Immediate or 0

local ST = Enum.PlayerSwingType
local BY_TYPE = {
    [(ST and ST.MainHand) or 0] = "swingMain",
    [(ST and ST.OffHand)  or 1] = "swingOff",
    [(ST and ST.Ranged)   or 2] = "swingRanged",
}

local LABELS   -- built lazily: a locale key read at file scope bakes the language

local function labelFor(key)
    if not LABELS then
        LABELS = {
            swingMain   = L["Main hand"],
            swingOff    = L["Off hand"],
            swingRanged = L["Ranged"],
        }
    end
    return LABELS[key]
end

-- ---------------------------------------------------------------- one swing --

local function hideLater(key, duration)
    local frame = RB.frames[key]
    if not frame then return end
    -- A readable length lets the bar take itself off screen when the swing is
    -- over. An unreadable one does not, and rather than guess a length the bar
    -- stays until the next swing or the end of the fight -- which is when a
    -- swing timer stops being interesting anyway.
    frame.hideToken = (frame.hideToken or 0) + 1
    local token = frame.hideToken

    local seconds
    if ns.CanRead(duration) and type(duration) == "number" then
        seconds = duration
    elseif type(duration) == "table" and duration.GetRemainingDuration then
        -- The object drives the fill without ever being read, but the LENGTH
        -- of a swing is not combat data the client hides, so asking is allowed
        -- -- and it is the only thing that takes the bar off screen again
        -- between the last swing of a fight and the end of that fight.
        local ok, rem = pcall(duration.GetRemainingDuration, duration)
        if ok and ns.CanRead(rem) and type(rem) == "number" then seconds = rem end
    end
    if not (seconds and seconds > 0) then return end

    C_Timer.After(seconds, function()
        if frame.hideToken == token then RB.SetActive(key, false) end
    end)
end

function Swing.Start(swingType, duration)
    local key = BY_TYPE[swingType]
    if not key then return end
    local frame, bar = RB.frames[key], RB.Bar(key)
    if not (frame and bar and bar.enabled) then return end

    if type(duration) == "table" and frame.fill.SetTimerDuration then
        -- A duration object: the client runs the fill and we never see a time.
        -- Any hand-run fill from an earlier swing is dropped first, or the two
        -- would write the same bar every frame.
        frame:SetScript("OnUpdate", nil)
        frame.fill:SetTimerDuration(duration, IMMEDIATE, ELAPSED)
        if bar.rightText == "time" then
            ns:DurationText(frame, frame.right, duration)
        end
    elseif ns.CanRead(duration) and type(duration) == "number" and duration > 0 then
        frame.fill:SetMinMaxValues(0, duration)
        frame.fill:SetValue(0)
        frame.swingStart, frame.swingLength = GetTime(), duration
        frame:SetScript("OnUpdate", function(self)
            local done = GetTime() - (self.swingStart or 0)
            self.fill:SetValue(math.min(done, self.swingLength or 1))
            if self.right and RB.Bar(key).rightText == "time" then
                self.right:SetFormattedText("%.1f", math.max(0, (self.swingLength or 0) - done))
            end
        end)
    else
        -- Neither shape: show the bar full rather than a bar that lies about a
        -- time we do not have.
        frame.fill:SetMinMaxValues(0, 1)
        frame.fill:SetValue(1)
    end

    RB.SetLeftText(key, nil, labelFor(key))
    Swing.ApplyRangeColor(key)
    if key == "swingMain" then Swing.PaintQueued() end
    RB.SetActive(key, true)
    hideLater(key, duration)
end

-- ---------------------------------------------------------------- range --

-- Whether the target is within reach of this weapon. Both answers may be
-- secret, so both go through a fold: the colour is picked by the engine.
local range = {}

function Swing.SetRange(swingType, isInRange, checksRange)
    local key = BY_TYPE[swingType]
    if not key then return end
    range[key] = { inRange = isInRange, checks = checksRange }
    Swing.ApplyRangeColor(key)
end

function Swing.ApplyRangeColor(key)
    local frame, bar = RB.frames[key], RB.Bar(key)
    if not (frame and bar) then return end
    local fc = bar.fillColor
    local state = range[key]

    if not (bar.showRange and state and ns.Exists(state.inRange)) then
        frame.fill:SetStatusBarColor(fc.r, fc.g, fc.b)
        return
    end
    -- A weapon that does not check range is never out of it.
    if ns.CanRead(state.checks) and state.checks == false then
        frame.fill:SetStatusBarColor(fc.r, fc.g, fc.b)
        return
    end
    local oc = bar.outOfRangeColor
    frame.fill:SetStatusBarColor(ns.FoldColor(state.inRange, fc.r, fc.g, fc.b, oc.r, oc.g, oc.b))
end

-- The client only sends the range event for a swing type somebody asked about.
-- The switch is one for everybody: the client's own swing timer uses it too and
-- turns it off when it hides, so ours is asked again at every fight, and never
-- turned off -- that would take the client's away.
function Swing.WatchRange()
    if not (C_SwingTimer and C_SwingTimer.EnableRangeCheck) then return end
    for swingType, key in pairs(BY_TYPE) do
        local bar = RB.Bar(key)
        if bar and bar.enabled and bar.showRange then
            pcall(C_SwingTimer.EnableRangeCheck, swingType, true)
        end
    end
end

-- ---------------------------------------------------------------- queued --

-- The attack that waits for the next swing, as an icon on the main hand bar.
-- Every rank of the four next-swing attacks, from Forever's own spell table
-- (SpellName, product wowf). The client answers "is this one queued" per
-- spell id, and that answer may be secret, so each known rank gets its own
-- texture and the engine folds its alpha from the answer: no OR of two
-- secrets is ever needed, and only one attack can wait at a time anyway.
local QUEUED_SPELLS = {
    { 78, 284, 285, 1608, 11564, 11565, 11566, 11567, 25286 },  -- Heroic Strike
    { 845, 7369, 11608, 11609, 20569 },                          -- Cleave
    { 6807, 6808, 6809, 8972, 9745, 9880, 9881 },                -- Maul
    { 2973, 14260, 14261, 14262, 14263, 14264, 14265, 14266 },   -- Raptor Strike
}

local queuedKnown   -- the ranks this character knows, dropped on SPELLS_CHANGED

-- The book keeps only the top rank, and a lower one placed on a bar can still
-- be queued -- so a family the character knows at all brings every rank.
-- Asking about a rank it does not have only ever answers "not queued".
local function familyKnown(ids)
    local isKnown = C_SpellBook and C_SpellBook.IsSpellKnown
    for _, id in ipairs(ids) do
        if isKnown then
            local ok, known = pcall(isKnown, id)
            if ok and ns.CanRead(known) and known == true then return true end
        end
    end
    local name = C_Spell.GetSpellName(ids[1])
    return type(name) == "string" and ns.CanRead(name) and C_Spell.GetSpellInfo(name) ~= nil
end

local function knownQueued()
    if queuedKnown then return queuedKnown end
    local out = {}
    for _, ids in ipairs(QUEUED_SPELLS) do
        if familyKnown(ids) then
            for _, id in ipairs(ids) do out[#out + 1] = id end
        end
    end
    queuedKnown = out
    return out
end

local function queuedHolder(frame)
    if frame.queuedHolder then return frame.queuedHolder end
    local holder = CreateFrame("Frame", nil, frame)
    holder.tex = {}
    frame.queuedHolder = holder
    return holder
end

function Swing.PaintQueued()
    local frame = RB.frames.swingMain
    local holder = frame and frame.queuedHolder
    if not (holder and holder:IsShown() and C_Spell.IsCurrentSpell) then return end
    for _, tex in ipairs(holder.tex) do
        if tex.spellID then ns.AlphaFromBool(tex, C_Spell.IsCurrentSpell(tex.spellID)) end
    end
end

-- Place and size: in the middle or at the right end, as tall as the bar. At
-- the right end the time moves left by one icon, so the two never overlap.
function Swing.LayoutQueued()
    local frame, bar = RB.frames.swingMain, RB.Bar("swingMain")
    if not (frame and bar) then return end
    local where = bar.queuedIcon or "middle"
    local ids = (where ~= "off") and knownQueued() or {}
    local size = bar.height
    local holder = queuedHolder(frame)
    -- Above the spark (fill + 3), level with the texts, which it never covers.
    holder:SetFrameLevel(frame.fill:GetFrameLevel() + 4)
    holder:ClearAllPoints()
    holder:SetSize(size, size)
    if where == "right" then
        holder:SetPoint("RIGHT", frame, "RIGHT", 0, 0)
    else
        holder:SetPoint("CENTER", frame, "CENTER", 0, 0)
    end
    holder:SetShown(#ids > 0)

    frame.right:ClearAllPoints()
    frame.right:SetPoint("RIGHT", frame, "RIGHT", (where == "right" and #ids > 0) and -(size + 4) or -4, 0)

    for i, id in ipairs(ids) do
        local tex = holder.tex[i]
        if not tex then
            tex = holder:CreateTexture(nil, "ARTWORK")
            tex:SetAllPoints(holder)
            tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
            holder.tex[i] = tex
        end
        tex:SetTexture(C_Spell.GetSpellTexture(id))
        tex.spellID = id
        tex:SetAlpha(0)
        tex:Show()
    end
    for i = #ids + 1, #holder.tex do
        holder.tex[i].spellID = nil
        holder.tex[i]:Hide()
    end
    Swing.PaintQueued()
end

-- ---------------------------------------------------------------- events --

function Swing.UpdateAll()
    for _, key in pairs(BY_TYPE) do
        local frame = RB.frames[key]
        if frame then
            RB.SetLeftText(key, nil, labelFor(key))
            Swing.ApplyRangeColor(key)
        end
    end
end

function Swing.Stop()
    for _, key in pairs(BY_TYPE) do
        local frame = RB.frames[key]
        if frame then
            ns:DurationText(frame, frame.right, nil)
        end
        RB.SetActive(key, false)
    end
end

function Swing.RegisterEvents(mod)
    mod:RegisterEvent("PLAYER_SWING", function(_, duration, swingType)
        Swing.Start(swingType, duration)
    end)
    mod:RegisterEvent("PLAYER_SWING_RANGE_UPDATE", function(_, swingType, isInRange, checksRange)
        Swing.SetRange(swingType, isInRange, checksRange)
    end)
    mod:RegisterEvent("PLAYER_REGEN_DISABLED", Swing.WatchRange)
    mod:RegisterEvent("CURRENT_SPELL_CAST_CHANGED", function() Swing.PaintQueued() end)
    mod:RegisterEvent("SPELLS_CHANGED", function()
        queuedKnown = nil
        Swing.LayoutQueued()
    end)
    -- Out of combat nothing swings, so the three bars go away together --
    -- which is also the fallback for a duration we could not read a length
    -- from and therefore could not schedule a hide for.
    mod:RegisterEvent("PLAYER_REGEN_ENABLED", function() Swing.Stop() end)
end
