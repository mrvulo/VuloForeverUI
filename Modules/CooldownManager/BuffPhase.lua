-- VuloForeverUI / Modules / CooldownManager / BuffPhase
--
-- The active phase in a fight. While the buff a row watches is on you, the
-- icon shows the BUFF: its own icon, a reverse swipe, the time it has left and
-- its stacks -- and once it is gone, the spell's cooldown underneath again.
--
-- HOW, WITH AURAS CLOSED IN COMBAT
--
-- Player auras throw at addon code in combat on this client, so nothing here
-- reads one. Each such icon carries a client aura container on "player"
-- (filter HELPFUL, candidate filter = the buff's spell ids), the same route
-- as the dot time on the target (AntiClip.lua). The client finds the aura and
-- makes one button over the icon; we only hand it the regions to drive.
-- Out of combat Bar.lua still reads the aura for what the button cannot say
-- (the border in the active colour, the stack glow); the button covers the
-- icon either way, so both show the same thing.
--
-- The client fixes a button's look when it makes it: any change of size,
-- shape, fonts or colours means a fresh container; the old one is let go
-- (unit "none", hidden).
local _, ns = ...
local CM = ns.CM
local UI = ns.UI

local BuffPhase = {}
CM.BuffPhase = BuffPhase

local F = AuraUtil and AuraUtil.AuraFilters or {}
local FILTER = F.Helpful or "HELPFUL"
local REBUILD_DELAY = 0.5

-- ---------------------------------------------------------------- ids --

-- The buff a spell puts on you is not always the spell's own id: a talent's
-- proc or a cooldown's effect has an id of its own. The client's cooldown
-- viewer links them (linkedSpellIDs), so every spell it knows brings its
-- buffs along. Built out of combat, by spell NAME (every rank shares it),
-- and dropped when the spellbook changes.
local linked, stale

local function addId(set, id)
    if type(id) == "number" and ns.CanRead(id) then set[id] = true end
end

local function buildLinked()
    linked = {}
    local CV = _G.C_CooldownViewer
    local cats = Enum.CooldownViewerCategory
    if not (CV and CV.GetCooldownViewerCategorySet and CV.GetCooldownViewerCooldownInfo and cats) then return end
    for _, cat in pairs(cats) do
        local ok, ids = pcall(CV.GetCooldownViewerCategorySet, cat, false)
        if ok and type(ids) == "table" then
            for _, cid in ipairs(ids) do
                local okInfo, info = pcall(CV.GetCooldownViewerCooldownInfo, cid)
                if okInfo and type(info) == "table" then
                    local set = {}
                    addId(set, info.spellID)
                    addId(set, info.overrideSpellID)
                    if type(info.linkedSpellIDs) == "table" then
                        for _, lid in ipairs(info.linkedSpellIDs) do addId(set, lid) end
                    end
                    for id in pairs(set) do
                        local name = C_Spell.GetSpellName(id)
                        if type(name) == "string" and name ~= "" then
                            linked[name] = linked[name] or {}
                            for other in pairs(set) do linked[name][other] = true end
                        end
                    end
                end
            end
        end
    end
end

-- Buffs the viewer says nothing about: the spell one casts and the buff it
-- leaves are two spells with nothing between them the client could be asked
-- for. From Forever's own spell data (build 71542), not from a Classic list.
local OWN_BUFF = {
    [20577] = { 20578 },    -- Cannibalize: a script starts the channel's own spell
    [2687]  = { 29131 },    -- Bloodrage: the rage over time
    [1856]  = { 11327 },    -- Vanish, rank 1
    [1857]  = { 11329 },    -- Vanish, rank 2
}

local function addOwnBuff(set, id)
    for _, buff in ipairs(OWN_BUFF[id] or {}) do set[buff] = true end
end

-- Kept until it can be built again: in a fight the old links beat none.
function BuffPhase.Invalidate() stale = true end

local function idSet(entry, rid)
    local set = {}
    addId(set, entry.id)
    addId(set, rid)
    addOwnBuff(set, entry.id)
    addOwnBuff(set, rid)
    if (not linked or stale) and not ns:InCombat() then buildLinked(); stale = nil end
    local name = C_Spell.GetSpellName(rid or entry.id)
    local more = linked and type(name) == "string" and linked[name]
    if more then for id in pairs(more) do set[id] = true end end
    return set
end

-- The ids a list of chosen buffs answers to, linked ones included (BuffGlow).
function BuffPhase.IdsFor(ids)
    local set = {}
    if (not linked or stale) and not ns:InCombat() then buildLinked(); stale = nil end
    for id in pairs(ids) do
        addId(set, id)
        addOwnBuff(set, id)
        local name = C_Spell.GetSpellName(id)
        local more = linked and type(name) == "string" and linked[name]
        if more then for other in pairs(more) do set[other] = true end end
    end
    return set
end

-- ---------------------------------------------------------------- button --

-- What the client registers on the one button it makes. Fonts go on BEFORE
-- the engine is told about a string: an unstyled one makes it throw.
local function initializer(o)
    return function(button)
        button:SetSize(o.size, o.size)

        local tex = button:CreateTexture(nil, "ARTWORK")
        tex:SetAllPoints(button)
        tex:SetTexCoord(o.zoom, 1 - o.zoom, o.zoom, 1 - o.zoom)
        pcall(button.SetIcon, button, tex)
        if o.textOnly then tex:SetAlpha(0) end

        local cd = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
        cd:SetAllPoints(button)
        cd:SetReverse(true)
        cd:SetHideCountdownNumbers(true)
        cd:SetDrawEdge(false)
        cd:SetDrawSwipe(o.swipe)
        local c = o.border
        if o.shape.mask then
            -- The same build as the bar's own icon (CM.LayoutShape): the border
            -- is the shape filled with its colour, the icon lies on top.
            local function mask(t)
                local m = button:CreateMaskTexture()
                m:SetTexture(o.shape.mask, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
                pcall(t.AddMaskTexture, t, m)
                CM.NoSnap(t)
                return m
            end
            local fill = button:CreateTexture(nil, "BACKGROUND")
            fill:SetColorTexture(1, 1, 1, 1)
            CM.LayoutShape({ iconMask = mask(tex), swipe = cd, fill = fill, fillMask = mask(fill) },
                button, o.size, o.shape, o.edge)
            fill:SetVertexColor(c.r, c.g, c.b, c.a or 1)
            fill:SetShown(o.edge > 0 and not o.textOnly)
            -- the swipe in the icon's shape, without the square flash at the end
            cd:SetSwipeTexture(o.shape.mask)
            cd:SetDrawBling(false)
        end
        cd:SetSwipeColor(0, 0, 0, o.swipeAlpha)
        pcall(button.SetDurationCooldown, button, cd)

        -- the texts ride above the swipe
        local top = CreateFrame("Frame", nil, button)
        top:SetAllPoints(button)
        top:SetFrameLevel((cd:GetFrameLevel() or 1) + 2)
        if o.countdown then
            local text = top:CreateFontString(nil, "OVERLAY")
            UI.FontFor("cooldownmanager", text, o.countdownSize, "OUTLINE")
            text:SetPoint("CENTER", button, "CENTER", 0, 0)
            text:SetTextColor(o.countdownColor.r, o.countdownColor.g, o.countdownColor.b)
            local f = ns.AuraDurationFormatter and ns.AuraDurationFormatter() or nil
            if not (f and pcall(button.SetDurationText, button, text, { textFormatter = f })) then
                pcall(button.SetDurationText, button, text, {})
            end
        end
        if o.count then
            local stacks = top:CreateFontString(nil, "OVERLAY")
            UI.FontFor("cooldownmanager", stacks, o.countSize, "OUTLINE")
            stacks:SetPoint("BOTTOMLEFT", button, "BOTTOMLEFT", 2, 2)
            stacks:SetTextColor(o.countColor.r, o.countColor.g, o.countColor.b)
            pcall(button.SetApplicationCount, button, stacks, {})
        end

        -- the border in the active colour: the phase reads at a glance
        if o.textOnly or o.shape.mask then
            -- numbers only, or drawn with the shape above
        elseif o.media then
            local edge = math.max(2, o.borderSize * 4)
            local frame = CreateFrame("Frame", nil, top, "BackdropTemplate")
            frame:SetPoint("TOPLEFT", button, "TOPLEFT", -o.inset - edge / 4, o.inset + edge / 4)
            frame:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", o.inset + edge / 4, -o.inset - edge / 4)
            frame:SetBackdrop({ edgeFile = o.media, edgeSize = edge })
            frame:SetBackdropBorderColor(c.r, c.g, c.b, c.a or 1)
        elseif o.borderSize > 0 then
            local edges = ns.MakeEdges(top, "OVERLAY")
            ns.LayoutEdges(edges, button, o.borderSize, c.r, c.g, c.b, c.a or 1, o.inset)
        end

        if o.glow then CM.Glow.Set({ button = button, shape = o.shape }, "main", o.glowType, o.glowColor, true) end

        pcall(button.SetMouseClickEnabled, button, false)
        pcall(button.SetMouseMotionEnabled, button, false)
    end
end

-- ---------------------------------------------------------------- life --

local build

local function release(icon)
    if icon.buffTimer then icon.buffTimer:Cancel(); icon.buffTimer = nil end
    CM.Container.Release(icon.buff)
    icon.buff, icon.buffKey = nil, nil
end

-- What a row's button looks like, the buff ids it answers to, and a key that
-- changes whenever either does. `host` is a frame at the button's scale: the
-- button itself has none yet when the border is cut to whole pixels.
-- `own`: the border colour on a bar where every button is an active buff
-- (BuffFlow.lua) -- the active colour says nothing there, so the bar's own
-- border stays unless the row was given a colour.
function BuffPhase.Look(bar, entry, size, host, own)
    local rid = CM.Resolve(entry)
    local set = idSet(entry, rid)
    local ac = entry.activeColor or { r = 0.2, g = 0.9, b = 0.4 }
    local o = {
        size = size,
        zoom = bar.iconZoom or 0,
        shape = CM.SHAPES[bar.iconShape or "square"] or CM.SHAPES.square,
        swipe = CM.Val(bar, entry, "showSwipe") ~= false and not bar.textOnly,
        textOnly = bar.textOnly and true or false,
        swipeAlpha = CM.Val(bar, entry, "swipeAlpha") or 0.7,
        countdown = CM.Val(bar, entry, "showCountdown") ~= false
            -- the dot's time sits there instead; a bar that closes up has none
            and (own ~= nil or not entry.antiClip),
        countdownSize = bar.countdownSize or 12,
        countdownColor = bar.countdownColor or { r = 1, g = 1, b = 1 },
        count = CM.Val(bar, entry, "showCount") ~= false,
        countSize = bar.countSize or 11,
        countColor = bar.countColor or { r = 1, g = 1, b = 1 },
        border = (own and not entry.activeColor) and own
            or { r = ac.r, g = ac.g, b = ac.b, a = (bar.borderColor and bar.borderColor.a) or 1 },
        borderSize = own and (bar.borderSize or 1) or math.max(1, bar.borderSize or 1),
        media = own and ns.MediaBorder(bar.borderTexture) or nil,
        inset = tonumber(bar.borderInset) or 0,
        glow = entry.activeGlow and true or false,
        glowType = CM.Val(bar, entry, "glowType") or "pixel",
        glowColor = ac,
    }
    o.edge = ns:Pixel(host, o.borderSize)
    local key = table.concat({ o.size, o.zoom, tostring(o.shape.key), o.edge,
        tostring(o.swipe), o.swipeAlpha, tostring(o.countdown), o.countdownSize,
        o.countdownColor.r, o.countdownColor.g, o.countdownColor.b, tostring(o.count), o.countSize,
        o.countColor.r, o.countColor.g, o.countColor.b, ac.r, ac.g, ac.b,
        o.border.r, o.border.g, o.border.b, o.border.a or 1, o.borderSize, tostring(o.media), o.inset,
        tostring(o.glow), o.glowType, tostring(o.textOnly), ns.SetKey(set) }, ":")
    return o, set, key
end

-- From CM.StyleFrame, after the icon's own look is set. entry nil = the icon
-- left the bar.
function BuffPhase.Style(icon, bar, entry, size)
    if not (entry and bar and entry.kind == "spell" and CM.Val(bar, entry, "activePhase")) then
        release(icon)
        return
    end
    local o, set, key = BuffPhase.Look(bar, entry, size, icon.button)
    if icon.buffTimer then icon.buffTimer:Cancel(); icon.buffTimer = nil end
    if icon.buff and icon.buffKey == key then return end
    -- A container is a frame for good: dragging a slider would leave one per
    -- step. A change waits until the dragging stops.
    if icon.buff then
        icon.buffTimer = C_Timer.NewTimer(REBUILD_DELAY, function()
            icon.buffTimer = nil
            build(icon, o, set, key)
        end)
        return
    end
    build(icon, o, set, key)
end

build = function(icon, o, set, key)
    release(icon)
    -- over the icon's own swipe and the dot time, under the corner texts
    local c = CM.Container.Cover(icon.button, o.size, (icon.cooldown:GetFrameLevel() or 1) + 3,
        "player", FILTER, set, initializer(o))
    if not c then return end
    icon.buff, icon.buffKey = c, key
end

function BuffPhase.Release(icon) release(icon) end
BuffPhase.Initializer, BuffPhase.FILTER = initializer, FILTER
BuffPhase.SetKey = function(set) return ns.SetKey(set) end
