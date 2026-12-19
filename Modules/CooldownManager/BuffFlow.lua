-- VuloForeverUI / Modules / CooldownManager / BuffFlow
--
-- A Buffs bar that closes up: only the buffs that are on you, side by side.
-- With "Grow: from the centre" the first one stands in the middle and every
-- further one pushes the row out to both sides ("Without the buff: hide and
-- close up").
--
-- HOW, WHEN WHICH BUFF IS UP IS SECRET IN A FIGHT
--
-- Our own icons cannot move together: moving them would mean knowing which
-- ones are empty. So the bar has no icons of ours here at all, but ONE client
-- aura container with a group per row -- the row's buff ids, its own look, its
-- place in the order. The client lays out the buttons that have an aura, and
-- sizes the container to them in its own secure code. Pinned to the bar by its
-- centre, the container therefore grows to both sides by itself, in combat too.
--
-- The bar's frame keeps the size it has with every row in it, so the box in
-- the edit mode stays something one can grab.
--
-- What the client draws on its buttons is all there is here: icon, swipe, time,
-- stacks, the active glow. A row that watches no buff (an item, a spell with
-- its active phase off) has nothing to show.
local _, ns = ...
local CM = ns.CM

local BuffFlow = {}
CM.BuffFlow = BuffFlow

local REBUILD_DELAY = 0.5

-- Does this bar close up? Only with the active phase on: without it no row
-- watches a buff and the bar would be empty for good.
function CM.Flows(bar)
    return bar.inactive == "close" and bar.activePhase == true
end

-- Where the container hangs on the bar: the edge "Grow" keeps still. The
-- buttons always run left to right (top to bottom on an upright bar), so the
-- order is the one the settings show, whichever way the row grows.
local function anchorOf(bar)
    if bar.grow == "LEFT" then return bar.vertical and "BOTTOM" or "RIGHT" end
    if bar.grow == "RIGHT" then return bar.vertical and "TOP" or "LEFT" end
    return "CENTER"
end

-- Whole pixels, and an even number of them: the row is centred on a pixel
-- line, and an odd width would put every icon half a pixel off it -- with one
-- buff up, but not with two.
local function even(value, frame)
    local step = ns:Pixel(frame, 1) * 2
    if step <= 0 then return value end
    return math.floor(value / step + 0.5) * step
end

-- The container's place, moved by the fraction of a pixel that puts it on the
-- grid: the bar sits wherever the mover put it. In a fight only a container
-- made just now is placed; without an anchor it would show nothing at all.
function BuffFlow.Place(frame, bar, fresh)
    local c = frame.flow
    if not c or (ns:InCombat() and not fresh) then return end
    local point = anchorOf(bar)
    local px = ns:Pixel(frame, 1)
    local x, y = frame:GetCenter()
    if point == "LEFT" then x = frame:GetLeft() elseif point == "RIGHT" then x = frame:GetRight() end
    if point == "TOP" then y = frame:GetTop() elseif point == "BOTTOM" then y = frame:GetBottom() end
    local dx, dy = 0, 0
    if x and y and px > 0 then
        dx = math.floor(x / px + 0.5) * px - x
        dy = math.floor(y / px + 0.5) * px - y
    end
    c:ClearAllPoints()
    c:SetPoint(point, frame, point, dx, dy)
end

-- The bar's scale changed (its own, the interface's): size, gap and place were
-- cut to the old pixels. A frame later, once the mover has put the bar back.
function BuffFlow.Watch(frame, key)
    ns.PixelLayout(frame, function()
        if not frame.flows or frame.flowRestyle then return end
        frame.flowRestyle = true
        ns.NextFrame(function()
            frame.flowRestyle = nil
            if frame.flows and CM.frames[key] == frame then CM.Restyle(key) end
        end)
    end, "flow")
end

local function cancel(frame)
    if frame.flowTimer then frame.flowTimer:Cancel(); frame.flowTimer = nil end
end

function BuffFlow.Release(frame)
    cancel(frame)
    CM.Container.Release(frame.flow)
    frame.flow, frame.flowKey = nil, nil
end

local function build(frame, bar, plan)
    BuffFlow.Release(frame)
    local c = CM.Container.New(frame)
    if not c then return end
    local axis = AnchorUtil.FlowLayoutAxis
    pcall(c.SetFlowLayoutAxis, c, bar.vertical and axis.Vertical or axis.Horizontal)
    pcall(c.SetFlowLayoutAnchorPoint, c, "TOPLEFT")      -- and on to the right and down, as by default
    pcall(c.SetFlowLayoutMaximumLineSize, c, plan.line)
    -- The groups go in BEFORE the unit: a group added after the first parse
    -- renders nothing (Auras/Bars.lua). One aura each, so a row stays a row.
    for i, row in ipairs(plan.rows) do
        pcall(c.AddAuraGroup, c, "row" .. i, CM.BuffPhase.FILTER, {
            maxFrameCount = 1,
            candidateFilters = { includeSpellIDs = row.set },
            initializeFrame = CM.BuffPhase.Initializer(row.look),
            layout = {
                elementWidth = plan.size, elementHeight = plan.size,
                elementSpacing = plan.gap, lineSpacing = plan.gap, layoutIndex = i,
            },
        })
    end
    frame.flow, frame.flowKey = c, plan.key
    BuffFlow.Place(frame, bar, true)
    pcall(c.SetUnit, c, "player")
end

-- From CM.StyleFrame, in place of the icons. `count` rows of `list` are the
-- bar's own; `border` is the bar's border colour.
function BuffFlow.Style(frame, bar, list, count, size, shape, border)
    local plan = { rows = {}, size = math.max(even(size, frame), ns:Pixel(frame, 2)), gap = even(bar.spacing or 0, frame) }
    local keys = {}
    for i = 1, count do
        local entry = list[i]
        if entry.kind == "spell" and CM.Val(bar, entry, "activePhase") then
            local look, set, key = CM.BuffPhase.Look(bar, entry, plan.size, shape, border)
            plan.rows[#plan.rows + 1] = { look = look, set = set }
            keys[#keys + 1] = key
        end
    end
    -- Half an icon of slack: the client adds up widths and wraps once the sum
    -- passes this, and float rounding would wrap one icon early.
    local perRow = math.max(1, math.ceil(#plan.rows / math.max(1, bar.rows or 1)))
    plan.line = perRow * (plan.size + plan.gap) - plan.gap + plan.size / 2
    plan.key = table.concat({ plan.size, plan.gap, plan.line, tostring(bar.grow),
        tostring(bar.vertical), table.concat(keys, "|") }, "/")

    cancel(frame)
    if frame.flow and frame.flowKey == plan.key then BuffFlow.Place(frame, bar); return end
    -- A container is a frame for good, so a change waits until a slider stops
    -- being dragged (BuffPhase.lua).
    if frame.flow then
        frame.flowTimer = C_Timer.NewTimer(REBUILD_DELAY, function()
            frame.flowTimer = nil
            build(frame, bar, plan)
        end)
        return
    end
    build(frame, bar, plan)
end
