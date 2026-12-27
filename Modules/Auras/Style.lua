-- VuloForeverUI / Modules / Auras / Style
--
-- How one engine-made aura button looks.
--
-- The engine creates its own buttons and hands each one to us ONCE, in the
-- initialiser below. That callback is the only moment a button may be touched:
-- afterwards it belongs to the engine, and while auras are secret our writes
-- to it are refused. So everything -- regions, fonts, the formatter, the dispel
-- strips -- happens here, and a settings change REBUILDS the containers rather
-- than reaching into live buttons.
--
-- Not one aura is read. The duration text comes out of a formatter the client
-- runs against a time we never see, and the dispel colour is the engine's
-- decision against a dispel type we never see either.
local _, ns = ...
ns.Auras = ns.Auras or {}
local A = ns.Auras

local Style = {}
A.Style = Style

-- Every engine call is wrapped: a refusal must cost us that one feature, not
-- the whole batch of buttons the engine is building.
local function register(button, method, ...)
    local f = button[method]
    if not f then return false end
    return (pcall(f, button, ...))
end

local ANCHORS = {
    TOPLEFT     = { "TOPLEFT",      1, -1 },
    TOP         = { "TOP",          0, -1 },
    TOPRIGHT    = { "TOPRIGHT",    -1, -1 },
    LEFT        = { "LEFT",         1,  0 },
    CENTER      = { "CENTER",       0,  0 },
    RIGHT       = { "RIGHT",       -1,  0 },
    BOTTOMLEFT  = { "BOTTOMLEFT",   1,  1 },
    BOTTOM      = { "BOTTOM",       0,  1 },
    BOTTOMRIGHT = { "BOTTOMRIGHT", -1,  1 },
    -- under the icon, not on it; the rows make room for it (Style.TextRoom)
    BELOW       = { "TOP",          0, -2, "BOTTOM" },
}

-- Shared with the weapon enchants and the preview, so a text sits in the same
-- place on all three.
local function placeText(fs, point, x, y, button)
    local a = ANCHORS[point] or ANCHORS.CENTER
    fs:ClearAllPoints()
    fs:SetPoint(a[1], button, a[4] or a[1], a[2] + x, a[3] + y)
end
Style.PlaceText = placeText

-- The height a time under the icon needs below every row of icons; 0 while the
-- time stands on the icon. Bars.lua and the preview add it to the row step.
function Style.TextRoom(db)
    if not (db.showDuration and db.durationPosition == "BELOW") then return 0 end
    return math.max(0, db.durationSize + 3 - math.min(0, db.durationY))
end

function Style.TimeColor(db)
    local c = db.durationColor
    return c.r, c.g, c.b
end

-- ---------------------------------------------------------------------------
-- The dispel palette.
--
-- A debuff's dispel type is aura data, so it is secret and we never ask for it.
-- Instead the engine is handed textures plus a colour PER TYPE NAME, and it
-- decides in C which button gets which colour. "None" is the engine's key for
-- a debuff without a type, which the client's own row paints red.
-- ---------------------------------------------------------------------------
local DISPEL_KEYS = {
    { token = "Magic",   key = "dispelMagic" },
    { token = "Curse",   key = "dispelCurse" },
    { token = "Disease", key = "dispelDisease" },
    { token = "Poison",  key = "dispelPoison" },
    { token = "Bleed",   key = "dispelBleed" },
    { token = "None",    key = "dispelNone" },
}

local function dispelColorMap(db)
    if not CreateColor then return nil end
    local map = {}
    for _, d in ipairs(DISPEL_KEYS) do
        local c = db[d.key]
        if c then map[d.token] = CreateColor(c.r, c.g, c.b, 1) end
    end
    return map
end

-- PreserveAsset means "keep the texture I gave you and only tint it"; the
-- legacy build calls the same thing Color on another enum.
local function dispelStyle()
    return Enum.CustomAuraButtonDispelTypeTextureStyle.PreserveAsset
end

-- FOUR SOLID STRIPS, not one ring-shaped texture: the engine applies the
-- options, the visibility and the tint per REGISTERED TEXTURE, so a four-piece
-- ring is as legal as a one-piece one -- and a cropped band goes sub-texel at
-- large icon sizes, where it fades to alpha < 1 and lets the static border
-- bleed through the tint. Solid strips never sample.
-- Pixel-exact edges: placed on whole physical pixels, and the client must not
-- round them a second time -- its own snapping is what turns a one-pixel line
-- into a two-pixel or a missing one on some sides.
local function noSnap(edges)
    for _, t in pairs(edges) do
        if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
        if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
    end
end

-- ---------------------------------------------------------------------------
-- The rounded look (per kind, buffRound / debuffRound): the bags' rounded
-- square. The mask files leave 10 of 128 px empty per side, so they are
-- stretched past the button by that much. A ring is one texture instead of
-- four strips: it is a whole file, not a cropped band, so it never goes
-- sub-texel; the engine tints it per dispel type the same way.
-- ---------------------------------------------------------------------------
local MASK       = "Interface\\AddOns\\VuloForeverUI\\Media\\Masks\\csquare_mask.tga"
local RING_THIN  = "Interface\\AddOns\\VuloForeverUI\\Media\\Masks\\csquare_ring.tga"
local RING_THICK = "Interface\\AddOns\\VuloForeverUI\\Media\\Buttons\\csquare_border.tga"
local MARGIN = 10 / 108
Style.ROUND = { MASK = MASK, RING = RING_THIN, RING_THICK = RING_THICK, MARGIN = MARGIN }

local function grown(tex, button, size)
    local e = size * MARGIN
    tex:ClearAllPoints()
    tex:SetPoint("TOPLEFT", button, "TOPLEFT", -e, e)
    tex:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", e, -e)
end

-- ---------------------------------------------------------------------------
-- The shadow: a dark edge right around the icon that fades out behind it. Three
-- copies of the icon's own shape, one step larger each, the inner one darkest:
-- on whole pixels that is as soft as a drawn blur, and it fits the rounded and
-- the straight icon alike. Never wider than the gap to the next icon, or it
-- would lie on its neighbour.
-- ---------------------------------------------------------------------------
local SHADE = { 0.65, 0.20, 0.12 }     -- opacity of each copy at full strength
local STEP  = 0.035                    -- of the icon size, at least one pixel

function Style.NewShadow(button)
    local set = {}
    for i = 1, #SHADE do set[i] = button:CreateTexture(nil, "BACKGROUND", nil, -i) end
    return set
end

function Style.LayoutShadow(set, button, db, kind, size, px)
    local gap = kind == "buffs" and db.paddingBuffs or db.paddingDebuffs
    local round = db[kind == "buffs" and "buffRound" or "debuffRound"]
    local step = math.max(1, math.floor(size * STEP / px + 0.5)) * px
    for i, t in ipairs(set) do
        local e = i * step
        local shown = db.shadow > 0 and e <= gap + px / 2
        t:SetShown(shown)
        if shown then
            t:SetTexture(round and MASK or "Interface\\Buttons\\WHITE8X8")
            t:SetVertexColor(0, 0, 0, SHADE[i] * db.shadow)
            if round then e = e + (size + 2 * e) * MARGIN end
            t:ClearAllPoints()
            t:SetPoint("TOPLEFT", button, "TOPLEFT", -e, e)
            t:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", e, -e)
        end
    end
end

local function addDispelRing(button, db, size)
    local add = button.AddDispelTypeTexture
    local st  = dispelStyle()
    local map = dispelColorMap(db)
    if not (add and st ~= nil and map) then return end
    local ring = button:CreateTexture(nil, "OVERLAY", nil, 2)
    ring:SetTexture(db.dispelBorderSize >= 3 and RING_THICK or RING_THIN)
    grown(ring, button, size)
    ring:Hide()
    local opts = { style = st, showWhenHarmful = true, showWhenHelpful = false,
        showWithoutDispelType = true, customDispelColorMap = map }
    if not pcall(add, button, ring, opts) and button.ClearDispelTypeTextures then
        pcall(button.ClearDispelTypeTextures, button)
    end
end

local function addDispelStrips(button, db, px)
    local add = button.AddDispelTypeTexture
    local st  = dispelStyle()
    local map = dispelColorMap(db)
    if not (add and st ~= nil and map) then return end
    local strips = ns.MakeEdges(button, "OVERLAY")
    if not strips then return end
    ns.LayoutEdgesAt(strips, button, db.dispelBorderSize * px, 1, 1, 1, 1)
    noSnap(strips)
    -- HIDDEN until the engine shows them. A texture is shown by default and
    -- LayoutEdges shows it white; if a registration below is refused, an
    -- unhidden set would sit on the icon as a plain white ring for the rest of
    -- the session.
    for _, t in pairs(strips) do t:Hide() end

    local opts = {
        style            = st,
        showWhenHarmful  = true,
        showWhenHelpful  = false,
        showWithoutDispelType = true,
        customDispelColorMap = map,
    }
    for _, t in pairs(strips) do
        if not pcall(add, button, t, opts) then
            -- All or nothing: a half-registered ring is worse than none, so
            -- the engine is told to forget the set and the strips stay hidden.
            if button.ClearDispelTypeTextures then
                pcall(button.ClearDispelTypeTextures, button)
            end
            return
        end
    end
end

-- ---------------------------------------------------------------------------
-- The initialiser. `kind` is "buffs" or "debuffs"; `db` is the module's whole
-- settings table, read HERE and only here, because the container carries the
-- callback and a changed setting means a new container.
-- ---------------------------------------------------------------------------
function Style.Initializer(kind, db, holder)
    local buffs = (kind == "buffs")

    return function(button)
        -- EVERY setting is read here, at the moment the engine hands us the
        -- button -- never captured when the container was built. The engine
        -- creates its buttons in batches, so a later batch would otherwise
        -- come out half in the old style and half in the new one.
        -- One physical pixel in the holder's units. Measured on the holder,
        -- not the button: the engine may hand the button over before it sits
        -- in the container, and its own scale would then be UIParent's.
        local px     = ns:Pixel(holder or button, 1)
        local size   = math.max(px, ns:PixelSnap(db.iconSize, holder or button))
        local zoom   = (buffs and db.buffZoom or db.debuffZoom) / 100
        local bSize  = buffs and db.buffBorderSize or db.debuffBorderSize
        local bColor = buffs and db.buffBorderColor or db.debuffBorderColor
        local wantDispel = (not buffs) and db.dispelColors
        local round = buffs and db.buffRound or (not buffs and db.debuffRound)

        -- The AuraButton intrinsic carries no size of its own, and the flow
        -- layout only ANCHORS its elements -- layout.elementWidth feeds the
        -- spacing arithmetic and never reaches the frame. Without this the
        -- button stays 0x0 and nothing is ever visible, while every call
        -- involved reports success.
        button:SetSize(size, size)

        -- Right click takes a buff off, as on the client's own row. The click
        -- itself runs inside the button, in the client's code (AuraButton's
        -- OnClick_Intrinsic, Blizzard_AuraContainer/Blizzard_AuraButton.lua:90):
        -- we only name the mouse button, the cancel never passes through us.
        if buffs and button.SetCancelAuraButtons then
            pcall(button.SetCancelAuraButtons, button, "RightButtonUp")
        end

        if db.shadow > 0 then
            Style.LayoutShadow(Style.NewShadow(button), button, db, kind, size, px)
        end

        local icon = button:CreateTexture(nil, "ARTWORK")
        icon:SetAllPoints(button)
        icon:SetTexCoord(zoom, 1 - zoom, zoom, 1 - zoom)
        if round then
            local mask = button:CreateMaskTexture()
            mask:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
            grown(mask, button, size)
            icon:AddMaskTexture(mask)
        end

        -- The swipe: "reverse" (the default -- the dark part is the time
        -- already gone), "normal" (the dark part is the time left) or "none".
        -- The engine still drives the cooldown either way; "none" only stops
        -- the swipe from being drawn, the duration text is untouched.
        local swipe = db.swipeStyle or "reverse"
        local cd = CreateFrame("Cooldown", nil, button, "CooldownFrameTemplate")
        cd:SetAllPoints(button)
        cd:SetReverse(swipe == "reverse")
        cd:SetDrawSwipe(swipe ~= "none")
        cd:SetDrawEdge(false)
        -- no swipe, no flash at its end either
        if swipe == "none" and cd.SetDrawBling then cd:SetDrawBling(false) end
        cd:SetHideCountdownNumbers(true)
        if round then
            -- the swipe in the rounded shape too, grown like the icon's mask:
            -- the file's empty margin would otherwise leave a bright rim of
            -- icon between the swipe and the ring
            grown(cd, button, size)
            cd:SetSwipeTexture(MASK)
            cd:SetSwipeColor(0, 0, 0, 0.8)
            -- the square flash at the end would show past the rounded corners
            if cd.SetDrawBling then cd:SetDrawBling(false) end
        end

        if bSize > 0 then
            if round then
                local ring = button:CreateTexture(nil, "OVERLAY", nil, 1)
                ring:SetTexture(bSize >= 3 and RING_THICK or RING_THIN)
                grown(ring, button, size)
                ring:SetVertexColor(bColor.r, bColor.g, bColor.b, bColor.a or 1)
            else
                local edges = ns.MakeEdges(button, "OVERLAY")
                ns.LayoutEdgesAt(edges, button, bSize * px, bColor.r, bColor.g, bColor.b, bColor.a or 1)
                noSnap(edges)
            end
        end
        -- after the static border, so the tinted ring draws over it
        if wantDispel then
            if round then addDispelRing(button, db, size) else addDispelStrips(button, db, px) end
        end

        local font = ns.ModuleFontPath("auras")

        -- Fonts BEFORE the engine is told about the strings: an unstyled
        -- FontString has no font assigned and the engine errors on it.
        local stacks = button:CreateFontString(nil, "OVERLAY")
        stacks:SetFont(font, db.stackSize, "OUTLINE")
        placeText(stacks, db.stackPosition, db.stackX, db.stackY, button)

        local duration = button:CreateFontString(nil, "OVERLAY")
        duration:SetFont(font, db.durationSize, "OUTLINE")
        duration:SetTextColor(Style.TimeColor(db))
        placeText(duration, db.durationPosition, db.durationX, db.durationY, button)

        register(button, "SetIcon", icon)
        register(button, "SetDurationCooldown", cd)
        if db.showStacks then register(button, "SetApplicationCount", stacks, {}) end

        if db.showDuration then
            local f = ns.AuraDurationFormatter(db.timeStyle)
            if not (f and register(button, "SetDurationText", duration, { textFormatter = f })) then
                -- no formatter on this client: better the client's wording
                -- than none at all
                register(button, "SetDurationText", duration, {})
            end
        end

        -- Hover on: the engine shows the aura's tooltip from its own OnEnter
        -- (Blizzard_AuraButton.lua:80), in and out of combat. Clicks only on
        -- buffs, for the right-click cancel above; a debuff lets a click fall
        -- through to the world. Both calls are refused on a restricted button,
        -- and this callback is the one moment when it is not restricted yet.
        pcall(button.SetMouseClickEnabled, button, buffs and true or false)
        pcall(button.SetMouseMotionEnabled, button, true)

        -- The engine's tooltip is closed to addons (HoverID.lua). With the
        -- SpellID sign on, the tooltip opens one sign lower, and the sign
        -- fills the gap between the icon and the tooltip.
        if A.HoverIDOffset and button.SetTooltipAnchorPoint then
            local offset = A.HoverIDOffset()
            if offset > 0 then
                pcall(button.SetTooltipAnchorPoint, button, "ANCHOR_BOTTOMLEFT", 0, -offset)
            end
        end
    end
end
