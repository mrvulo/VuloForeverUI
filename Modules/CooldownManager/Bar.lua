-- VuloForeverUI / Modules / CooldownManager / Bar
--
-- One bar: a frame the mover owns, a pool of icons, and the paint pass that
-- hands each icon its spell's duration object.
--
-- Nothing in the paint pass reads a cooldown. The places where a decision
-- would normally be made are all pushed into the engine:
--   ready or not   Cooldown:SetCooldownFromDurationObject clears itself at
--                  zero, so nothing has to ask
--   dimming        ns.FoldValue turns the secret "is zero" into a number
--   glow           CM.Glow folds the same boolean into an alpha
--   ready sound    the widget's own OnCooldownDone script, which the engine
--                  fires when the swipe runs out -- we never watch the clock
--
-- The threshold colour needs "is less than five seconds left", and that is a
-- COMPARISON. It is handed over as a colour curve the client evaluates.
local _, ns = ...
local L  = ns.L
local CM = ns.CM
local UI = ns.UI

CM.frames = CM.frames or {}

local WHITE = CM.WHITE
local DU = _G.C_DurationUtil

-- THE COUNTDOWN, AND WHY THERE ARE TWO WAYS TO WRITE IT
--
-- The engine-side binding below is the nice one: the client writes the text
-- itself and nothing ticks in Lua. Should the client not give us one, a second
-- route stands behind it, the one Modules/Nameplates/CastBar has been running
-- on: format the object's own getter. The number stays secret and
-- string.format on a secret is allowed.
--
-- The fallback is ONE ticker for every icon on every bar, not an OnUpdate per
-- icon: a full set of bars is two dozen icons, and two dozen handlers for one
-- line of text each is how a countdown becomes a frame-rate problem.
local timed, timedCount, ticker = {}, 0, nil

local function tickTimed()
    for icon, dur in pairs(timed) do
        if icon.button:IsShown() and icon.countdown:IsShown() then
            if not pcall(icon.countdown.SetFormattedText, icon.countdown, "%.1f", dur:GetRemainingDuration()) then
                icon.countdown:SetText("")
                timed[icon] = nil
                timedCount = timedCount - 1
            elseif icon.colorCurve then
                -- the client evaluates the curve; nothing here compares
                pcall(function()
                    local c = dur:EvaluateRemainingDuration(icon.colorCurve)
                    icon.countdown:SetTextColor(c:GetRGB())
                end)
            end
        end
    end
    if timedCount <= 0 and ticker then
        ns:CancelTicker(ticker)
        ticker = nil
    end
end

local function driveText(icon, duration)
    if type(duration) == "nil" then
        if timed[icon] then timed[icon] = nil; timedCount = timedCount - 1 end
        icon.countdown:SetText("")
        return
    end
    if not timed[icon] then timedCount = timedCount + 1 end
    timed[icon] = duration
    if not ticker then ticker = ns:AddTicker(0.05, tickTimed, nil, "cooldownmanager.countdown") end
end

-- The binding needs to be told in which words to write: without a formatter it
-- has nothing to say and leaves the string empty, with no error anywhere -- the
-- countdown that never showed (measured 2026-09-20, cause found 2026-12-19).
local function ensureBinding(icon)
    if icon.binding ~= nil then return icon.binding end
    icon.binding = false
    local formatter = ns.AuraDurationFormatter()
    if formatter and DU and DU.CreateDurationTextBinding then
        local ok, binding = pcall(DU.CreateDurationTextBinding)
        if ok and binding then
            binding:SetFontString(icon.countdown)
            binding:SetFormatter(formatter)
            -- Nothing to say while the spell is ready; the swipe is gone then
            -- as well, so an empty icon stays empty.
            binding:SetZeroDurationText("")
            icon.binding = binding
        end
    end
    return icon.binding
end

-- ---------------------------------------------------------------- threshold --

-- "Is there less than n seconds left?" as a colour curve over the remaining
-- seconds, which the CLIENT evaluates -- in combat too, since no comparison is
-- ever made in Lua (the player's call, 2026-11-28). The low colour up to the
-- threshold, the normal one above it. Cached per colours and seconds: one curve
-- serves every icon that asks the same.
local curves = {}

function CM.StepColorCurve(seconds, low, normal)
    if not (C_CurveUtil and C_CurveUtil.CreateColorCurve and CreateColor) then return nil end
    local key = table.concat({ seconds, low.r, low.g, low.b, normal.r, normal.g, normal.b }, ":")
    if curves[key] ~= nil then return curves[key] or nil end
    local ok, curve = pcall(C_CurveUtil.CreateColorCurve)
    if not ok or not curve then curves[key] = false; return nil end
    local l = CreateColor(low.r, low.g, low.b, 1)
    local n = CreateColor(normal.r, normal.g, normal.b, 1)
    curve:AddPoint(0, l)
    curve:AddPoint(seconds, l)
    curve:AddPoint(seconds + 0.01, n)
    curve:AddPoint(86400, n)
    curves[key] = curve
    return curve
end

local TEXT_PROP = Enum.DurationTextBindingProperty and Enum.DurationTextBindingProperty.RemainingDuration

-- The file behind a sound name, from shared media. An unknown name plays
-- nothing rather than the wrong thing.
CM.SoundPath = ns.MediaSoundPath

-- ---------------------------------------------------------------- icons --

-- The ready sound rings when the spell's OWN cooldown runs out. The visible
-- swipe also turns for the global cooldown and for a running buff, and every
-- cast made every ready spell ring; which of them ran is secret in a fight.
-- So an unseen swipe of its own carries only the spell's cooldown, and only on
-- rows that have a sound. nil = nothing runs.
local function soundSwipe(icon, duration)
    local file = icon.readySound
    local cd = icon.soundSwipe
    if type(file) ~= "string" or file == "" then
        if cd then cd:Clear() end
        return
    end
    if not cd then
        cd = CreateFrame("Cooldown", nil, icon.button, "CooldownFrameTemplate")
        cd:SetAllPoints(icon.button)
        cd:SetAlpha(0)
        cd:SetHideCountdownNumbers(true)
        pcall(cd.SetScript, cd, "OnCooldownDone", function()
            local sound = icon.readySound
            if type(sound) == "string" and sound ~= "" then pcall(PlaySoundFile, sound, "SFX") end
        end)
        icon.soundSwipe = cd
    end
    if type(duration) ~= "nil" then
        pcall(cd.SetCooldownFromDurationObject, cd, duration)
    else
        cd:Clear()
    end
end

-- The border of one icon in another colour, whichever kind it wears.
local function tintBorder(icon, bar, r, g, b, a)
    if icon.shape and icon.shape.mask then
        icon.shaped:SetVertexColor(r, g, b, a)
    elseif icon.media:IsShown() then
        if icon.media.SetBackdropBorderColor then icon.media:SetBackdropBorderColor(r, g, b, a) end
    else
        ns.LayoutEdges(icon.edges, icon.button, bar.borderSize or 0, r, g, b, a, tonumber(bar.borderInset) or 0)
    end
end

-- What an icon holds of the client's: glows and aura containers.
function CM.ReleaseIcon(icon)
    CM.Glow.Clear(icon)
    CM.AntiClip.Release(icon)
    CM.BuffPhase.Release(icon)
    CM.BuffGlow.Release(icon)
end

local function makeIcon(parent, index)
    local icon = {}
    -- The gate sits between the bar and the button and only ever carries an
    -- alpha. "Only while castable" needs two secret answers at once (usable,
    -- off cooldown); they cannot be combined in Lua, but a parent's alpha
    -- multiplies into its child's, so each frame folds one of them.
    local gate = CreateFrame("Frame", nil, parent)
    gate:SetAllPoints(parent)
    icon.gate = gate
    local b = CreateFrame("Button", nil, gate)
    b:RegisterForClicks("AnyUp")
    icon.button = b

    local tex = b:CreateTexture(nil, "ARTWORK")
    tex:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
    tex:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", 0, 0)
    icon.texture = tex

    local bg = b:CreateTexture(nil, "BACKGROUND", nil, 1)
    bg:SetAllPoints(tex)
    bg:SetTexture(WHITE)
    icon.bg = bg

    -- Three border kinds share one icon: the flat edges, the filled shape under
    -- a shaped icon (CM.LayoutShape), and a shared-media frame. Only one is ever
    -- shown, and each is created once so switching between them costs nothing.
    icon.edges = ns.MakeEdges(b, "OVERLAY")

    local shaped = b:CreateTexture(nil, "BACKGROUND", nil, 0)
    shaped:SetTexture(WHITE)
    shaped:Hide()
    icon.shaped = shaped

    local media = CreateFrame("Frame", nil, b, BackdropTemplateMixin and "BackdropTemplate")
    media:SetFrameLevel((b:GetFrameLevel() or 1) + 1)
    media:Hide()
    icon.media = media

    -- Our own cooldown frame, never one of Blizzard's: the setters are
    -- protected functions on this client, and a frame we created ourselves is
    -- the one place they are ours to call.
    local cd = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    cd:SetAllPoints(b)
    cd:SetHideCountdownNumbers(true)   -- our own font string does the text
    cd:SetDrawEdge(false)
    icon.cooldown = cd

    -- The engine fires this when the swipe runs out, which is the one moment
    -- "the spell is ready again" is knowable without a clock and without
    -- reading anything. (The ready sound has a swipe of its own: soundSwipe.)
    -- pcall, because a script element a client does not know is a throw and
    -- not a nil: on a build without this one the icon simply stays silent.
    -- The client sends no event when a cooldown runs out, so this is also
    -- where dimming, the ready glow and "only while castable" are asked again
    -- (coalesced; the client's own viewer refreshes from the same script).
    pcall(cd.SetScript, cd, "OnCooldownDone", function()
        if CM.mod.active then CM.RequestRefresh() end
    end)

    local text = b:CreateFontString(nil, "OVERLAY")
    text:SetPoint("CENTER", b, "CENTER", 0, 0)
    icon.countdown = text

    -- The key and the charges ride on a layer above everything else on the
    -- icon, the buff phase button included (BuffPhase.lua): a running buff
    -- must not hide which key casts the spell.
    local top = CreateFrame("Frame", nil, b)
    top:SetAllPoints(b)
    top:SetFrameLevel((cd:GetFrameLevel() or 1) + 6)
    icon.top = top

    local charges = top:CreateFontString(nil, "OVERLAY")
    charges:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", -2, 2)
    icon.charges = charges

    -- Top left is the key that casts it, bottom left the number of them you
    -- carry or the stacks you have. Neither is ever about the fight.
    local keybind = top:CreateFontString(nil, "OVERLAY")
    keybind:SetPoint("TOPRIGHT", b, "TOPRIGHT", -2, -2)
    icon.keybind = keybind

    local count = b:CreateFontString(nil, "OVERLAY")
    count:SetPoint("BOTTOMLEFT", b, "BOTTOMLEFT", 2, 2)
    icon.count = count

    -- A one pixel highlight along the top edge. Cheap, and it stops a row of
    -- dark squares from reading as one flat block.
    local sheen = b:CreateTexture(nil, "OVERLAY", nil, 1)
    sheen:SetPoint("TOPLEFT", b, "TOPLEFT", 0, 0)
    sheen:SetPoint("TOPRIGHT", b, "TOPRIGHT", 0, 0)
    sheen:SetTexture(WHITE)
    sheen:SetColorTexture(1, 1, 1, 0.14)
    icon.sheen = sheen

    -- Queued for the next swing (Heroic Strike, Cleave, Maul, Raptor Strike):
    -- the same light the action bars put on such a button.
    local queued = b:CreateTexture(nil, "OVERLAY", nil, 3)
    queued:SetTexture("Interface\\Buttons\\CheckButtonHilight")
    queued:SetBlendMode("ADD")
    queued:SetAllPoints(b)
    queued:Hide()
    icon.queued = queued

    b:SetScript("OnEnter", function(self)
        if not self._spellID then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if self._kind == "item" then
            GameTooltip:SetItemByID(self._spellID)
        else
            GameTooltip:SetSpellByID(self._spellID)
        end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)

    icon.index = index
    return icon
end

-- The shape: masks on the icon, its ground, the border's fill and the
-- next-swing light, and the swipe cut the same way. Switched only when the
-- shape changes; where it all sits is CM.LayoutShape's, on every style pass.
local function applyShape(icon, shapeName)
    local shape = CM.SHAPES[shapeName] or CM.SHAPES.square
    if icon.shape == shape then return shape end
    local was = icon.shape
    icon.shape = shape

    local masked = { { icon.texture, "mask" }, { icon.bg, "mask" }, { icon.shaped, "fillMask" }, { icon.queued, "mask" } }
    if shape.mask then
        for _, key in ipairs({ "mask", "fillMask" }) do
            icon[key] = icon[key] or icon.button:CreateMaskTexture()
            icon[key]:SetTexture(shape.mask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        end
        if not (was and was.mask) then
            for _, m in ipairs(masked) do
                pcall(m[1].AddMaskTexture, m[1], icon[m[2]])
                CM.NoSnap(m[1])
            end
        end
        -- the swipe in the same shape, without the square flash at its end
        icon.cooldown:SetSwipeTexture(shape.mask)
        icon.cooldown:SetDrawBling(false)
    elseif was and was.mask then
        for _, m in ipairs(masked) do pcall(m[1].RemoveMaskTexture, m[1], icon[m[2]]) end
        icon.cooldown:SetSwipeTexture(WHITE)
        icon.cooldown:SetDrawBling(true)
        icon.cooldown:SetAllPoints(icon.button)
    end
    return shape
end

-- ---------------------------------------------------------------- build --

function CM.BuildBar(key)
    if CM.frames[key] then return CM.frames[key] end
    local bar = CM.Bar(key)
    if not bar then return nil end

    local frame = CreateFrame("Frame", "VuloForeverUICooldownBar" .. key, UIParent)
    frame:SetSize(200, 42)
    frame:SetFrameStrata("MEDIUM")
    frame.icons = {}
    frame.barKey = key
    CM.frames[key] = frame

    frame.mover = ns:CreateMover(frame, {
        key      = "cooldownbar_" .. key,
        noFade   = true,        -- the bar has its own opacity and out-of-combat fade
        label    = bar.name,
        db       = bar,
        module   = "cooldownmanager",
        width    = 200,
        height   = 42,
        scalable = true,
        -- The anchor point keeps one edge still while icons come and go;
        -- growAnchor writes it into the bar before every apply.
        anchorable = true,
    })
    ns:ApplyMover(frame.mover)

    CM.Restyle(key)
    CM.BuffFlow.Watch(frame, key)
    return frame
end

-- ---------------------------------------------------------------- layout --

-- The size an icon on this bar actually gets. iconSize is what was asked for;
-- a bar with a width limit shrinks its icons to fit, and stops at minIconSize
-- rather than turning the row into a line of dots.
local function iconSizeFor(bar, count)
    local size = bar.iconSize or 32
    local maxW = tonumber(bar.maxWidth) or 0
    if maxW > 0 and count > 0 then
        local rows   = math.max(1, bar.rows or 1)
        local perRow = math.max(1, math.ceil(count / rows))
        local gap    = bar.spacing or 0
        local fit    = (maxW - math.max(0, perRow - 1) * gap) / perRow
        if fit < size then size = math.max(fit, bar.minIconSize or 20) end
    end
    return math.max(8, math.floor(size + 0.5))
end

-- Where icon number i sits, always measured from the frame's top left corner.
--
-- The grow direction is deliberately NOT in this maths. The frame is sized to
-- its content and the mover pins it by one point, so "grows to the right"
-- means "keep the left edge still" -- that is what an anchor point is for,
-- and the house mover already does it (see growAnchor below). Doing it here
-- as well once put half the icons outside the frame the mover was showing.
local function place(frame, bar, icon, i, count, size)
    local gap  = ns:PixelSnap(bar.spacing, frame)
    local rows = math.max(1, bar.rows)
    local perRow = math.max(1, math.ceil(count / rows))

    local col = (i - 1) % perRow
    local row = math.floor((i - 1) / perRow)

    -- The split: every row after the first is pushed out by an extra gap, so
    -- a double row reads as two rows instead of a block.
    local extra = 0
    if bar.splitRows and row > 0 then extra = (bar.splitGap or 0) * row end

    local x, y
    if bar.vertical then
        x, y = row * (size + gap) + extra, -(col * (size + gap))
    else
        x, y = col * (size + gap), -(row * (size + gap) + extra)
    end

    icon.button:ClearAllPoints()
    icon.button:SetPoint("TOPLEFT", frame, "TOPLEFT", x, y)
    icon.button:SetSize(size, size)
end

-- Which edge stays still while the bar grows and shrinks.
local function growAnchor(bar)
    if bar.grow == "RIGHT" then return bar.vertical and "TOP" or "LEFT" end
    if bar.grow == "LEFT"  then return bar.vertical and "BOTTOM" or "RIGHT" end
    return "CENTER"
end

local function barSize(bar, count, size)
    local gap  = bar.spacing
    local rows = math.max(1, bar.rows)
    local perRow = math.max(1, math.ceil(math.max(count, 1) / rows))
    local usedRows = math.max(1, math.ceil(math.max(count, 1) / perRow))
    local split = (bar.splitRows and math.max(0, usedRows - 1) * (bar.splitGap or 0)) or 0
    local w = perRow * size + math.max(0, perRow - 1) * gap
    local h = usedRows * size + math.max(0, usedRows - 1) * gap + split
    -- Upright: the rows run sideways, so what was the height is the width
    -- and the split is already inside it.
    if bar.vertical then return h, w end
    return w, h
end

-- ---------------------------------------------------------------- overflow --

-- The rows handed to a bar: what its feeders could not fit. Only their OWN
-- rows -- what a feeder was handed itself it shows itself, so in a chain of
-- three bars no row is drawn twice.
local function collectOverflow(targetKey)
    local out = {}
    local db = CM.db()
    for _, key in ipairs(db.barOrder or {}) do
        local other = db.bars[key]
        local cap = other and tonumber(other.maxIcons) or 0
        if key ~= targetKey and cap > 0 and other.overflowInto == targetKey then
            local list = CM.Shown(other)
            for i = cap + 1, #list do out[#out + 1] = list[i] end
        end
    end
    return out
end

-- The rows whose talent conditions the current build meets. A row that steps
-- aside takes no slot: the bar closes up, and the cap counts what is shown.
-- An item row (a healthstone too) you carry none of takes no place when the
-- bar says so. Bag contents are our own data, never secret.
local function carried(entry)
    if entry.kind ~= "item" and entry.kind ~= "preset" then return true end
    local rid = CM.Resolve(entry)
    if type(rid) ~= "number" then return false end
    local ok, n = pcall(C_Item.GetItemCount, rid)
    return not (ok and ns.CanRead(n) and type(n) == "number" and n <= 0)
end

function CM.Shown(bar)
    local list = CM.Spells(bar)
    local talents = CM.Talents and CM.Talents.Pass
    local hide = bar.hideMissing
    if not talents and not hide then return list end
    local function pass(e)
        if talents and not talents(e) then return false end
        return not hide or carried(e)
    end
    local out
    for i = 1, #list do
        if not pass(list[i]) then
            if not out then
                out = {}
                for j = 1, i - 1 do out[j] = list[j] end
            end
        elseif out then
            out[#out + 1] = list[i]
        end
    end
    return out or list
end

-- `all`: every saved row, conditions or not. The settings preview wants that,
-- because its icon INDEX is the row's index -- a drag, a click and a menu all
-- go by it, and a row hidden by its talents must stay reachable there.
function CM.Own(bar, all)
    local list = all and CM.Spells(bar) or CM.Shown(bar)
    local cap = tonumber(bar.maxIcons) or 0
    if cap <= 0 or #list <= cap then return list end
    -- The preview's cap counts what the real bar shows: a resting row rides
    -- along without taking one of the slots.
    if all and CM.Talents then
        local out, shown = {}, 0
        for i = 1, #list do
            if shown >= cap then break end
            out[i] = list[i]
            if CM.Talents.Pass(list[i]) then shown = shown + 1 end
        end
        return out
    end
    local out = {}
    for i = 1, cap do out[i] = list[i] end
    return out
end

-- ---------------------------------------------------------------- style --

-- What this bar draws right now: its own rows, the rows handed to it by the
-- bars that overflow into it, and -- while the settings page is open -- enough
-- borrowed ones to make the layout visible.
local PREVIEW_MIN = 5

function CM.Display(bar, key)
    local out = CM.Own(bar)
    if key then
        local extra = collectOverflow(key)
        if #extra > 0 then
            local merged = {}
            for i = 1, #out do merged[i] = out[i] end
            for i = 1, #extra do merged[#merged + 1] = extra[i] end
            out = merged
        end
    end
    local owned = #out
    if CM.optionsOpen then return CM.PreviewFill(out, PREVIEW_MIN), owned end
    return out, owned
end

-- Lay a list of rows out on a frame and paint them. Everything the settings
-- decide lives here and nothing about WHERE the frame is, which is what lets
-- the settings preview run the very same pass on a frame of its own: what the
-- page shows is the display code itself, not a drawing of it.
function CM.StyleFrame(frame, bar, list, owned)
    frame.icons = frame.icons or {}
    local count = math.min(#list, CM.MAX_ICONS)
    frame.ownedCount = owned or count
    -- For CM.Refresh in a fight; not the stand-ins of the open settings page.
    frame.styledList, frame.styledOwned = not CM.optionsOpen and list or nil, owned
    local size = iconSizeFor(bar, count)
    frame.iconSize = size
    local w, h = barSize(bar, count, size)
    frame:SetSize(math.max(w, size), math.max(h, size))

    -- A plate behind the whole bar, under every icon (they sit on child
    -- frames), reaching one gap past the outer icons.
    -- A bar that closes up has none: how far its buffs reach is the client's.
    local flows = CM.Flows(bar) and not frame.showAll
    if bar.barBg and not flows then
        if not frame.plate then frame.plate = frame:CreateTexture(nil, "BACKGROUND", nil, -8) end
        local pad = math.max(ns:Pixel(frame, 2), ns:PixelSnap(bar.spacing or 0, frame))
        local c = bar.barBgColor or { r = 0, g = 0, b = 0, a = 0.5 }
        frame.plate:ClearAllPoints()
        frame.plate:SetPoint("TOPLEFT", frame, "TOPLEFT", -pad, pad)
        frame.plate:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", pad, -pad)
        frame.plate:SetColorTexture(c.r, c.g, c.b, c.a or 0.5)
        frame.plate:Show()
    elseif frame.plate then
        frame.plate:Hide()
    end

    local br, bg, bb = bar.borderColor.r, bar.borderColor.g, bar.borderColor.b
    if bar.borderClassColor then
        local _, class = UnitClass("player")
        local c = ns.ClassColor(class)
        if c then br, bg, bb = c.r, c.g, c.b end
    end
    local ba = bar.borderColor.a or 1
    local inset = tonumber(bar.borderInset) or 0
    local mediaBorder = ns.MediaBorder(bar.borderTexture)

    -- Only the buffs that are on, laid out by the client (BuffFlow.lua). The
    -- settings preview keeps an icon per row: rows are edited there.
    frame.flows = flows
    if flows then
        for _, icon in ipairs(frame.icons) do
            icon.button:Hide()
            CM.ReleaseIcon(icon)
        end
        CM.BuffFlow.Style(frame, bar, list, math.min(frame.ownedCount, count), size,
            { r = br, g = bg, b = bb, a = ba })
        return
    end
    CM.BuffFlow.Release(frame)

    local zoom = bar.iconZoom or 0
    for i = 1, count do
        local icon = frame.icons[i]
        if not icon then
            icon = makeIcon(frame, i)
            frame.icons[i] = icon
        end
        local entry = list[i]
        -- the proc ring belongs to a spell, not to a slot: an icon that now
        -- shows another spell drops it (only the event would ever clear it)
        local id = entry and entry.id
        if icon.procFor ~= id then CM.Glow.Clear(icon, "proc"); icon.procFor = id end
        place(frame, bar, icon, i, count, size)
        local shape = applyShape(icon, bar.iconShape or "square")
        icon.texture:SetTexCoord(zoom, 1 - zoom, zoom, 1 - zoom)
        icon.bg:SetColorTexture(bar.bgColor.r, bar.bgColor.g, bar.bgColor.b, bar.bgColor.a)
        icon.sheen:SetHeight(ns:Pixel(frame, 1))
        icon.sheen:SetShown(not shape.mask)

        -- One border kind at a time: the filled shape under a shaped icon, a
        -- shared-media frame when one is chosen, the flat edges otherwise.
        icon.borderColor = { r = br, g = bg, b = bb, a = ba }
        if shape.mask then
            ns.LayoutEdges(icon.edges, icon.button, 0, br, bg, bb, ba, 0)
            icon.media:Hide()
            local edge = ns:Pixel(frame, bar.borderSize or 0)
            CM.LayoutShape({ iconMask = icon.mask, swipe = icon.cooldown, fill = icon.shaped,
                fillMask = icon.fillMask }, icon.button, size, shape, edge)
            icon.shaped:SetVertexColor(br, bg, bb, ba)
            icon.shaped:SetShown(edge > 0)
        elseif mediaBorder then
            ns.LayoutEdges(icon.edges, icon.button, 0, br, bg, bb, ba, 0)
            icon.shaped:Hide()
            icon.media:Show()
            icon.media:ClearAllPoints()
            local edge = math.max(2, (bar.borderSize or 1) * 4)
            icon.media:SetPoint("TOPLEFT", icon.button, "TOPLEFT", -inset - edge / 4, inset + edge / 4)
            icon.media:SetPoint("BOTTOMRIGHT", icon.button, "BOTTOMRIGHT", inset + edge / 4, -inset - edge / 4)
            if icon.media.SetBackdrop then
                icon.media:SetBackdrop({ edgeFile = mediaBorder, edgeSize = edge })
                icon.media:SetBackdropBorderColor(br, bg, bb, ba)
            end
        else
            icon.shaped:Hide()
            icon.media:Hide()
            ns.LayoutEdges(icon.edges, icon.button, bar.borderSize or 0, br, bg, bb, ba, inset)
        end

        -- The swipe: a dark or a light sheet, or only the turning edge.
        -- Numbers only draws none of it.
        local swipe = CM.Val(bar, entry, "showSwipe") ~= false and not bar.textOnly
        local style = CM.Val(bar, entry, "swipeStyle") or "dark"
        local sa = CM.Val(bar, entry, "swipeAlpha") or 0.7
        icon.cooldown:SetDrawSwipe(swipe and style ~= "edge")
        icon.cooldown:SetDrawEdge(swipe and style == "edge")
        if style == "light" then
            icon.cooldown:SetSwipeColor(1, 1, 1, sa * 0.5)
        else
            icon.cooldown:SetSwipeColor(0, 0, 0, sa)
        end

        UI.FontFor("cooldownmanager", icon.countdown, bar.countdownSize or 12, "OUTLINE")
        icon.countdown:SetShown(CM.Val(bar, entry, "showCountdown") ~= false)
        UI.FontFor("cooldownmanager", icon.charges, bar.chargeSize or 11, "OUTLINE")
        UI.FontFor("cooldownmanager", icon.keybind, bar.keybindSize or 10, "OUTLINE")
        icon.keybind:SetTextColor(bar.keybindColor.r, bar.keybindColor.g, bar.keybindColor.b)
        icon.keybind:SetShown(CM.Val(bar, entry, "showKeybind") == true)
        UI.FontFor("cooldownmanager", icon.count, bar.countSize or 11, "OUTLINE")
        icon.count:SetTextColor(bar.countColor.r, bar.countColor.g, bar.countColor.b)
        icon.count:SetShown(CM.Val(bar, entry, "showCount") ~= false)
        -- A dot row's time on the target (AntiClip.lua), last: it may take
        -- the countdown's place.
        local px = math.floor((icon.button:GetWidth() or size) + 0.5)
        CM.AntiClip.Style(icon, bar, entry, px > 0 and px or size)
        CM.BuffPhase.Style(icon, bar, entry, px > 0 and px or size)
        CM.BuffGlow.Style(icon, bar, entry, px > 0 and px or size)
    end
    for i = count + 1, #frame.icons do
        frame.icons[i].button:Hide()
        CM.ReleaseIcon(frame.icons[i])
    end

    CM.PaintFrame(frame, bar, list, frame.ownedCount)
end

-- How strong the bar is right now: its opacity, or the faded one out of combat.
-- While it is being set up it is shown as it looks in a fight.
local function barAlpha(bar)
    if bar.oocFade and not (ns:InCombat() or ns:IsEditModeActive() or CM.optionsOpen) then
        return bar.oocAlpha or 0.4
    end
    return bar.opacity or 1
end

-- Everything the settings decide, for one of OUR bars: the layout above, plus
-- the mover and the anchor, which a preview frame has neither of.
function CM.Restyle(key)
    local frame = CM.frames[key]
    local bar = CM.Bar(key)
    if not frame or not bar then return end

    local list, owned = CM.Display(bar, key)
    CM.StyleFrame(frame, bar, list, owned)
    frame:SetAlpha(barAlpha(bar))

    if frame.mover then
        -- Only ours to write while it still holds what we last wrote: a
        -- player who re-anchored the bar in Edit Mode keeps that.
        local want = growAnchor(bar)
        if bar.anchor == nil or bar.anchor == bar._growAnchor then
            bar.anchor, bar._growAnchor = want, want
        end
        frame.mover.opts.label = bar.name
        frame.mover.opts.db = bar
        frame.mover.opts.width, frame.mover.opts.height = frame:GetWidth(), frame:GetHeight()
        ns:RefreshMoverGeometry(frame.mover)
        ns:ApplyMover(frame.mover)
    end
    -- No paint here: CM.StyleFrame already did one, and painting twice for
    -- one settings change is a second walk over every icon for nothing.
    CM.ApplyAnchor(key)
    CM.BuffFlow.Place(frame, bar)       -- last: on the pixel grid where the bar is now
end

-- ---------------------------------------------------------------- anchors --

-- What a bar can hang off besides the screen. Ours first, the client's frame
-- second: someone running our unit frames should get ours, and someone who
-- turned them off still gets a bar under the portrait.
local ANCHORS = {
    player = function() return (ns.UF and ns.UF.Frames and ns.UF.Frames.player) or _G.PlayerFrame end,
    target = function() return (ns.UF and ns.UF.Frames and ns.UF.Frames.target) or _G.TargetFrame end,
    focus  = function() return (ns.UF and ns.UF.Frames and ns.UF.Frames.focus) or _G.FocusFrame end,
}

local function followCursor(frame, elapsed)
    frame._cursorWait = (frame._cursorWait or 0) + elapsed
    if frame._cursorWait < 0.02 then return end
    frame._cursorWait = 0
    local bar = CM.Bar(frame.barKey)
    if not bar then return end
    local x, y = GetCursorPosition()
    local s = frame:GetEffectiveScale()
    if not (x and s and s > 0) then return end
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / s + (bar.x or 0), y / s + (bar.y or 0))
end

function CM.ApplyAnchor(key)
    local frame = CM.frames[key]
    local bar = CM.Bar(key)
    if not (frame and bar) then return end
    local to = bar.anchorTo or "screen"

    if to ~= "cursor" then frame:SetScript("OnUpdate", nil) end

    if to == "screen" then
        ns:ApplyMover(frame.mover)
        return
    end
    if to == "cursor" then
        frame:SetScript("OnUpdate", followCursor)
        return
    end

    local get = ANCHORS[to]
    local target = get and get()
    if not target then
        -- The frame this bar wanted is not on screen -- the target frame with
        -- no target, our unit frames switched off. Falling back to the screen
        -- keeps the bar somewhere findable instead of nowhere.
        ns:ApplyMover(frame.mover)
        return
    end
    if bar.scale then frame:SetScale(bar.scale) end
    frame:ClearAllPoints()
    frame:SetPoint("CENTER", target, "CENTER", bar.ax or 0, bar.ay or 0)
end

-- A drop, a nudge, an Edit Mode move. The mover writes a SCREEN position; an
-- attached bar wants the same place written as an offset from the thing it
-- hangs off, so the two are one point in two coordinate systems and the
-- conversion happens here.
--
-- Called only when the player moved the bar -- never from a plain re-apply,
-- which would read a screen position the attached bar is not at and walk it
-- across the screen one settings change at a time.
function CM.OnMoved(key)
    local frame = CM.frames[key]
    local bar = CM.Bar(key)
    if not (frame and bar) then return end
    local to = bar.anchorTo or "screen"
    if to == "screen" then return end
    local x, y = bar.x or 0, bar.y or 0
    if to == "cursor" then
        -- Offsets from the cursor are exactly what x and y already are once
        -- the cursor is the origin; the follow script adds them every frame.
        return
    end
    local get = ANCHORS[to]
    local target = get and get()
    if not target then return end
    local tx, ty = target:GetCenter()
    local ux, uy = UIParent:GetCenter()
    if not (tx and ux) then return end
    local ts = (target:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1)
    local fs = frame:GetScale() or 1
    if fs <= 0 then fs = 1 end
    bar.ax = ((ux + x) - tx * ts) / fs
    bar.ay = ((uy + y) - ty * ts) / fs
    CM.ApplyAnchor(key)
end

-- ---------------------------------------------------------------- paint --

-- The active phase: while the buff this row watches is on the player, the icon
-- shows the BUFF running out, not the cooldown coming back. Auras are closed
-- to addon code in combat on this client (they throw rather than come back
-- secret), so this is asked only when they are open -- in a fight the icon
-- falls back to its cooldown, which is the honest thing to show.
local function activeAura(spellID)
    if ns.AurasRestricted() then return nil end
    if not (C_UnitAuras and C_UnitAuras.GetPlayerAuraBySpellID) then return nil end
    local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
    if not ok or type(aura) ~= "table" then return nil end
    local duration
    if C_UnitAuras.GetAuraDuration and type(aura.auraInstanceID) ~= "nil" then
        local okd, d = pcall(C_UnitAuras.GetAuraDuration, "player", aura.auraInstanceID)
        if okd then duration = d end
    end
    return aura, duration
end

-- The cooldown of one row, spell or item, as a duration object. The client has
-- none for an item, only a start and a length; one is made from them, so an
-- item row gets its number, its dimming and its ready glow like a spell.
local function cooldownOf(icon, entry, ignoreGCD)
    -- A slot row answers with the item worn in it; from here on it IS an item.
    local rid, rkind = CM.Resolve(entry)
    -- An empty slot has no cooldown; its number is not a spell's id.
    if not rid then return nil end
    -- A spell row answers with the rank the spellbook holds now.
    if rkind ~= entry.kind or rid ~= entry.id then entry = { id = rid, kind = rkind } end
    if entry.kind == "item" then
        local getter = C_Item and C_Item.GetItemCooldown
        if getter then
            local ok, start, dur = pcall(getter, entry.id)
            if ok and ns.CanRead(start) and ns.CanRead(dur)
                and type(start) == "number" and type(dur) == "number" then
                local made = icon.itemDuration
                if not (made and made.start == start and made.dur == dur) then
                    made = { start = start, dur = dur, object = C_DurationUtil.CreateDuration() }
                    made.object:SetTimeFromStart(start, dur)
                    icon.itemDuration = made
                end
                return made.object
            end
        end
        return nil
    end
    return C_Spell.GetSpellCooldownDuration(entry.id, ignoreGCD and true or false)
end

-- The texts in the corners. All three are plain data about our own character
-- and our own bags, and the one that is not -- an aura's stack count -- is
-- formatted by the engine rather than read.
local function paintTexts(bar, icon, entry, aura)
    if CM.Val(bar, entry, "showKeybind") == true then
        icon.keybind:SetText(CM.Bindings.For(entry) or "")
    else
        icon.keybind:SetText("")
    end

    if CM.Val(bar, entry, "showCount") ~= false then
        local rid, rkind = CM.Resolve(entry)
        if rkind == "item" and entry.kind ~= "slot" and type(rid) == "number" then
            local ok, n = pcall(C_Item.GetItemCount, rid)
            local readable = ok and ns.CanRead(n) and type(n) == "number"
            -- none left says 0: the menu offers potions nobody carries yet
            icon.count:SetText((readable and n ~= 1) and tostring(n) or "")
        elseif type(aura) == "table" then
            local ok = pcall(function()
                icon.count:SetFormattedText("%d", aura.applications)
            end)
            if not ok then icon.count:SetText("") end
        else
            icon.count:SetText("")
        end
    else
        icon.count:SetText("")
    end
end

-- One icon's live state. Every value here may be secret and none is read.
-- "Is this spell waiting for the next swing?" -- the client's own answer,
-- the one its action bars light a button from. Shown through the alpha the
-- engine folds from the boolean, so a secret answer is never read.
local function paintQueued(icon)
    local b = icon.button
    local id = b._spellID
    if b._kind ~= "item" and type(id) == "number" and C_Spell.IsCurrentSpell then
        icon.queued:Show()
        ns.AlphaFromBool(icon.queued, C_Spell.IsCurrentSpell(id))
    else
        icon.queued:Hide()
    end
end

function CM.UpdateQueued()
    local db = CM.db()
    for _, key in ipairs(db and db.barOrder or {}) do
        local frame = CM.frames[key]
        for _, icon in ipairs(frame and frame.icons or {}) do
            if icon.button:IsShown() then paintQueued(icon) end
        end
    end
end

local function paintIcon(bar, icon, entry)
    local b = icon.button
    -- The tooltip, the texture and the cooldown all want what the row POINTS
    -- AT, which for an equipment slot is whatever is worn in it right now.
    local rid, rkind = CM.Resolve(entry)
    b._spellID = rid
    b._kind = rkind
    paintQueued(icon)
    b:Show()

    local tex
    if rid == nil then
        tex = nil
    elseif rkind == "item" then
        tex = C_Item.GetItemIconByID and C_Item.GetItemIconByID(rid)
    else
        tex = C_Spell.GetSpellTexture(rid)
    end
    -- An empty equipment slot draws the slot's own empty art rather than the
    -- last item that was in it.
    if rid == nil and entry.kind == "slot" then
        icon.texture:SetTexture("Interface\\PaperDoll\\UI-PaperDoll-Slot-Trinket")
    elseif type(tex) ~= "nil" then
        icon.texture:SetTexture(tex)
    end
    -- A picture of the player's own choosing (a file id or a path).
    if entry.icon ~= nil and entry.icon ~= "" then icon.texture:SetTexture(entry.icon) end

    icon.readySound = CM.SoundPath(CM.Val(bar, entry, "readySound"))

    -- The active phase wins over the cooldown: a buff that is running is what
    -- the row is about while it lasts.
    local aura, auraDuration
    -- The buff on the player is the rank that was cast: the current one.
    if CM.Val(bar, entry, "activePhase") and rkind == "spell" then aura, auraDuration = activeAura(rid) end
    local active = type(auraDuration) ~= "nil"

    local duration = auraDuration
    if not active then duration = cooldownOf(icon, entry, CM.Val(bar, entry, "ignoreGCD")) end
    soundSwipe(icon, icon.readySound and cooldownOf(icon, entry, true) or nil)
    local isZero
    do
        local secs = entry.thresholdTime
        icon.colorCurve = (type(secs) == "number" and secs > 0)
            and CM.StepColorCurve(secs, entry.thresholdColor or { r = 1, g = 0.3, b = 0.3 }, bar.countdownColor)
            or nil
    end

    if type(duration) ~= "nil" and icon.cooldown.SetCooldownFromDurationObject then
        -- Protected function on this client. On our own frame it should be
        -- ours to call, but "should" is not "does": a refusal must not take
        -- the rest of the icon down with it.
        pcall(icon.cooldown.SetReverse, icon.cooldown, active and true or false)
        pcall(icon.cooldown.SetCooldownFromDurationObject, icon.cooldown, duration)
        local binding = ensureBinding(icon)
        if binding then
            binding:SetDuration(duration)
            binding:SetEnabled(true)
            if binding.SetTextColorCurve and icon.colorCurve and TEXT_PROP then
                pcall(binding.SetTextColorCurve, binding, icon.colorCurve, TEXT_PROP)
            elseif binding.ClearTextColorCurve then
                pcall(binding.ClearTextColorCurve, binding)
            end
        else
            driveText(icon, duration)
        end
        isZero = duration.IsZero and duration:IsZero()
    else
        pcall(icon.cooldown.Clear, icon.cooldown)
        if icon.binding then
            icon.binding:SetEnabled(false)      -- it takes no nil for a duration
            icon.countdown:SetText("")
        else
            driveText(icon, nil)
        end
    end

    -- Dimming and the ready glow go by the spell's OWN cooldown. With the
    -- global one counted in, every icon blinked grey on every cast (the
    -- player's call, 2026-12-19).
    if rkind == "spell" and not active then
        local own = C_Spell.GetSpellCooldownDuration(rid, true)
        if type(own) ~= "nil" and own.IsZero then isZero = own:IsZero() end
    end

    -- Dim while it runs. IsZero is a secret boolean; FoldValue picks a
    -- number from it without ever looking, and SetDesaturation takes the
    -- result. Ready is 0, running is 1.
    -- A watched buff row without its buff: dim, hide or as it is. The
    -- client's aura button covers the slot while the buff is up, in combat
    -- too (BuffPhase.lua), so the row's own art is only ever the "without".
    local phase = rkind == "spell" and CM.Val(bar, entry, "activePhase")
    local inactive = phase and CM.Val(bar, entry, "inactive") or "show"
    icon.artAlpha, icon.bodyAlpha = 1, 1
    if inactive == "hide" or inactive == "close" then icon.artAlpha, icon.bodyAlpha = 0, 0
    elseif inactive == "dim" then icon.artAlpha = 0.45 end
    if bar.textOnly then icon.artAlpha = 0 end

    if inactive == "hide" or inactive == "close" then
        icon.texture:SetDesaturation(0)         -- only the preview shows it: as with the buff up
    elseif inactive == "dim" then
        icon.texture:SetDesaturation(1)
    elseif type(isZero) ~= "nil" and CM.Val(bar, entry, "desaturateOnCooldown") and not active then
        icon.texture:SetDesaturation(ns.FoldValue(isZero, 0, 1))
    else
        icon.texture:SetDesaturation(0)
    end

    -- The plain countdown colour; under the threshold the client repaints it
    -- (the curve on the binding, or the ticker's).
    local cc = bar.countdownColor
    icon.countdown:SetTextColor(cc.r, cc.g, cc.b)
    -- The border takes the active colour while the buff runs, so the phase is
    -- readable at a glance and not only from the swipe direction.
    -- And its own colour back afterwards.
    local own = icon.borderColor
    if active and entry.activeColor and own then
        local ac = entry.activeColor
        tintBorder(icon, bar, ac.r, ac.g, ac.b, own.a)
        icon.borderTinted = true
    elseif icon.borderTinted then
        icon.borderTinted = nil
        if own then tintBorder(icon, bar, own.r, own.g, own.b, own.a) end
    end

    -- Glows. The main slot answers, in this order, to the active phase, to a
    -- stack count and to being ready; the proc slot is the client's own event
    -- and is set from there, never here.
    local glowType = CM.Val(bar, entry, "glowType") or "pixel"
    local glowColor = entry.glowColor or bar.glowColor
    local stackGlow = tonumber(CM.Val(bar, entry, "stackGlow")) or 0
    -- Full charges: the recharge's duration object is zero exactly then. Only
    -- for a spell the client answers charges for at all (a table, secret or
    -- not; type() is safe on either).
    local full
    if rkind == "spell" and CM.Val(bar, entry, "chargeGlow") and C_Spell.GetSpellChargeDuration
        and type(C_Spell.GetSpellCharges(rid)) == "table" then
        local d = C_Spell.GetSpellChargeDuration(rid)
        if type(d) ~= "nil" and d.IsZero then full = d:IsZero() end
    end
    if active and entry.activeGlow then
        CM.Glow.Set(icon, "main", glowType, entry.activeColor or glowColor, true)
    elseif stackGlow > 0 and type(aura) == "table" then
        -- A stack count is readable exactly when the aura was, which is the
        -- same gate activeAura already passed -- so this comparison is safe.
        local ok, n = pcall(function() return aura.applications end)
        local readable = ok and ns.CanRead(n) and type(n) == "number"
        CM.Glow.Set(icon, "main", glowType, glowColor, (readable and n >= stackGlow) or false)
    elseif type(full) ~= "nil" then
        CM.Glow.Set(icon, "main", glowType, glowColor, full)
    elseif CM.Val(bar, entry, "readyGlow") and type(isZero) ~= "nil" then
        CM.Glow.Set(icon, "main", glowType, glowColor, isZero)
        -- Ready means castable too: in the right stance or form and with the
        -- power for it. "In any stance" leaves that out, as a cue to switch.
        if rkind == "spell" and not CM.Val(bar, entry, "readyGlowAnyForm") then
            local usable = C_Spell.IsSpellUsable(rid)
            if type(usable) == "nil" then usable = false end
            CM.Glow.Gate(icon, "main", usable)
        end
    else
        CM.Glow.Set(icon, "main", "none")
    end

    -- The proc slot. The client's event fills CM.procs; the overlay question
    -- covers a row added or redrawn while its spell is already lit. Set on
    -- every paint, so a glow never stays behind on an icon whose row moved.
    if rkind == "spell" and CM.Val(bar, entry, "procGlow") then
        local lit = CM.procs[C_Spell.GetSpellName(rid) or ""]
        if not lit and C_SpellActivationOverlay and C_SpellActivationOverlay.IsSpellOverlayed then
            lit = C_SpellActivationOverlay.IsSpellOverlayed(rid)
        end
        if type(lit) == "nil" then lit = false end
        CM.Glow.Set(icon, "proc", "proc", glowColor, lit)
    else
        CM.Glow.Set(icon, "proc", "none")
    end

    -- Charges. The count is secret in combat, and a font string takes one as
    -- long as the engine does the formatting.
    local chargeMode = entry.chargeMode or (CM.Val(bar, entry, "showCharges") ~= false and "count" or "none")
    icon.charges:SetShown(chargeMode ~= "none")
    -- Charges are a SPELL thing. An item row has none, and a slot row is an
    -- item once it is resolved -- asking the client for the charges of the
    -- number 13 is a question about nothing.
    if chargeMode ~= "none" and entry.kind == "spell" then
        -- In combat this comes back as a SECRET TABLE, and reading a field of
        -- one throws -- type() says "table" either way, so the guard has to be
        -- the pcall, not the type check.
        icon.charges:SetText("")        -- a spell without charges answers nothing
        local ok = pcall(function()
            local charges = C_Spell.GetSpellCharges(rid)
            if type(charges) ~= "table" then return end
            icon.charges:SetFormattedText("%d", charges.currentCharges)
        end)
        if not ok then icon.charges:SetText("") end
        -- No charge left is exactly when the spell's own cooldown (without
        -- the global one) runs: with a charge in hand it answers zero.
        local zeroGone
        if CM.Val(bar, entry, "hideZeroCharges") then
            local own = C_Spell.GetSpellCooldownDuration(rid, true)
            if type(own) ~= "nil" and own.IsZero then zeroGone = own:IsZero() end
        end
        if type(zeroGone) ~= "nil" then
            ns.AlphaFromBool(icon.charges, zeroGone, 1, 0)
        else
            icon.charges:SetAlpha(1)
        end
    else
        icon.charges:SetText("")
    end

    paintTexts(bar, icon, entry, aura)
    CM.Range.Paint(bar, icon, entry, rid, rkind)
    icon.ready = isZero
    icon.usable = nil
    local castable = CM.Val(bar, entry, "castableOnly")
    -- "Hidden while on cooldown" is the second half of "only while castable"
    -- on its own: the gate folds the cooldown, the button stays as it is.
    if rkind == "spell" and (castable or CM.Val(bar, entry, "cdHide")) then
        if castable then
            icon.usable = C_Spell.IsSpellUsable(rid)
            if type(icon.usable) == "nil" then icon.usable = false end
        else
            icon.usable = true
        end
        -- The spell's own cooldown without the global one (else every icon
        -- would blink out on each cast) and without the active phase.
        local own = C_Spell.GetSpellCooldownDuration(rid, true)
        icon.ready = true
        if type(own) ~= "nil" and own.IsZero then icon.ready = own:IsZero() end
    end
end

-- The live half: what each row shows right now. Takes any frame that went
-- through CM.StyleFrame, so the preview ticks along with the real bars.
function CM.PaintFrame(frame, bar, list, owned)
    if frame.flows then return end          -- no icons of ours (BuffFlow.lua)
    local count = math.min(#list, CM.MAX_ICONS)
    owned = owned or count
    frame.ownedCount = owned

    for i = 1, count do
        local icon = frame.icons[i]
        if icon then
            paintIcon(bar, icon, list[i])
            -- A borrowed icon is a stand-in, not a setting: half strength, and
            -- it answers no mouse.
            local borrowed = i > owned
            -- The preview keeps a row its talents hide, faded, so it can be
            -- found and its conditions changed.
            local resting = not borrowed and frame.showAll and CM.Talents
                and not CM.Talents.Pass(list[i])
            local base = (borrowed or resting) and 0.45 or 1
            if type(icon.usable) ~= "nil" then
                -- Only while castable: the button folds "usable with the
                -- power you have", the gate "off cooldown". The settings
                -- preview fades instead of hiding, so the row stays findable.
                local off = frame.showAll and 0.45 or 0
                ns.AlphaFromBool(icon.button, icon.usable, base, base * off)
                ns.AlphaFromBool(icon.gate, icon.ready, 1, frame.showAll and 1 or 0)
            else
                icon.button:SetAlpha(base)
                icon.gate:SetAlpha(1)
            end
            icon.button:EnableMouse(not borrowed)
            -- The row's own art and body (see paintIcon). The preview shows a
            -- row that hides without its buff the way it looks WITH it: whole,
            -- and without the cooldown such a row never shows. (Faded part by
            -- part, the icon shone through its own border.)
            local art, body = icon.artAlpha or 1, icon.bodyAlpha or 1
            if frame.showAll and body == 0 then
                if bar.textOnly then body = 0.45 else art = 1 end
            end
            icon.texture:SetAlpha(art)
            icon.bg:SetAlpha(art)
            icon.sheen:SetAlpha(art)
            icon.shaped:SetAlpha(art)
            icon.media:SetAlpha(art)
            for _, t in pairs(icon.edges) do t:SetAlpha(art) end
            icon.cooldown:SetAlpha(body)
            icon.countdown:SetAlpha(body)
            icon.count:SetAlpha(body)
            icon.top:SetAlpha(body)
        end
    end
    for i = count + 1, #frame.icons do
        frame.icons[i].button:Hide()
        frame.icons[i].button._spellID = nil
    end
end

function CM.Refresh(key)
    local frame = CM.frames[key]
    local bar = CM.Bar(key)
    if not frame or not bar then return end
    local list, owned
    -- In a fight the rows stay where the last restyle put them: the buff
    -- containers hang on the icons, and a last healthstone used up would move
    -- every row behind it under another row's buff.
    if ns:InCombat() and frame.styledList and not CM.optionsOpen then
        list, owned = frame.styledList, frame.styledOwned
    else
        list, owned = CM.Display(bar, key)
    end
    CM.PaintFrame(frame, bar, list, owned)
end

-- ---------------------------------------------------------------- procs --

-- The client tells us which spell lit up. The id it hands over may itself be
-- secret in a fight, and a secret cannot be compared with anything -- so a
-- proc we cannot place is a proc we ignore, rather than one we guess at.
-- Kept by NAME, like every row: a spell added by id at another rank, or an
-- override the event names instead of the base spell, still finds its row.
CM.procs = {}
function CM.SetProc(spellID, on)
    if not ns.CanRead(spellID) or type(spellID) ~= "number" then return end
    local name = C_Spell.GetSpellName(spellID)
    if type(name) ~= "string" or name == "" then return end
    CM.procs[name] = on and true or nil
    CM.RequestRefresh()
end

-- ---------------------------------------------------------------- visible --

-- The extra conditions. Every one that is switched on must hold, so "in an
-- instance" plus "no target" means both at once, which is what a list of
-- checkboxes reads as.
CM.CONDS = {
    { key = "instance", test = function() return (IsInInstance()) end },
    { key = "raid", test = function() return IsInRaid() end },
    { key = "group", test = function() return IsInGroup() end },
    { key = "solo", test = function() return not IsInGroup() end },
    { key = "mounted", test = function() return IsMounted() end },
    { key = "target", test = function() return UnitExists("target") end },
    { key = "notarget", test = function() return not UnitExists("target") end },
    { key = "resting", test = function() return IsResting() end },
}

-- A condition the client will not answer must not hide the bar: an unanswered
-- question is not a "no".
local function condHolds(cond)
    local ok, res = pcall(cond.test)
    if not ok or ns.IsSecret(res) then return true end
    return res and true or false
end

function CM.CondsPass(bar)
    local conds = bar.conds
    if type(conds) ~= "table" then return true end
    for _, cond in ipairs(CM.CONDS) do
        if conds[cond.key] and not condHolds(cond) then return false end
    end
    return true
end

function CM.UpdateVisibility(key)
    local frame = CM.frames[key]
    local bar = CM.Bar(key)
    if not frame or not bar then return end
    -- a switched-off module keeps its frames, and nothing drives them
    if not CM.mod.active and not CM.optionsOpen then frame:Hide(); return end
    if ns:IsEditModeActive() or CM.optionsOpen then
        frame:Show()
        frame:SetAlpha(barAlpha(bar))
        return
    end
    if not bar.enabled then frame:Hide(); return end

    local vis = bar.visibility or "always"
    local shown = true
    if vis == "hidden" then shown = false
    elseif vis == "combat" then shown = ns:InCombat()
    elseif vis == "noncombat" then shown = not ns:InCombat() end
    if shown then shown = CM.CondsPass(bar) end
    frame:SetShown(shown)

    if shown then frame:SetAlpha(barAlpha(bar)) end
end

-- The label used by the options and by Edit Mode for a bar that is attached to
-- something. Kept here because the anchor table is here.
function CM.AnchorValues()
    return {
        { value = "screen", text = L["The screen"] },
        { value = "player", text = L["The player frame"] },
        { value = "target", text = L["The target frame"] },
        { value = "focus",  text = L["The focus frame"] },
        { value = "cursor", text = L["The mouse cursor"] },
    }
end
