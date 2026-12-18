-- VuloForeverUI / Modules / Skins / Core
--
-- Window skins: the client's character and inspect windows in one of two
-- looks, with marks on every equipment slot.
--
--   Standard  the client's own frame, the slots rounded and ringed in the
--             colour of their item's quality
--   Modern    flat dark panels with a thin edge -- title bar, the level line,
--             model ground, stat pane, tabs -- and the same rounded slots
--
--   Core.lua       module, settings, the shared pieces: art fading, panels,
--                  the slot ring and the slot texts
--   Character.lua  the character window
--   Stats.lua      the stat pane: section look, sections that fold
--   Inspect.lua    the inspect window (a load-on-demand addon of the client)
--   Friends.lua    the older friends window, Modern only
--   Social.lua     the social window Forever opens with O, Modern only
--   Merchant.lua   the merchant window: red over what you already have
--   MerchantSearch.lua  the merchant window: a search over all its pages
--   Options.lua    the options page
--
-- TAINT (docs/concepts.md, engine rules): nothing here hides, reparents or
-- moves a client frame. Client art is faded with SetAlpha(0) and remembered,
-- so switching back to Standard or turning the module off gives every piece
-- its own alpha back. Our panels and texts live on frames of our own. No
-- field is written on a client frame; per-frame state sits in weak tables.
-- None of these windows is protected, so all of it works in a fight too.
local _, ns = ...
local L = ns.L

local Skins = {}
ns.Skins = Skins

local mod = ns:RegisterModule("skins", {
    name        = "Skins",
    group       = "Unit Frames",
    description = "The character and inspect windows in the client's look or a flat Modern look, with rounded quality rings, item levels, enchants and durability on the slots.",
    defaults = {
        enabled = true,
        windows = {
            style        = "standard",   -- the character window: "standard" | "modern"
            inspectStyle = "standard",   -- the inspect window, on its own
            character    = true,
            inspect      = true,
            itemLevel    = true,
            avgItemLevel = true,         -- average in the level strip
            avgItemLevelColor  = "quality",   -- "quality" | "custom"
            avgItemLevelCustom = { r = 1, g = 0.82, b = 0 },
            inspectAvgItemLevel = true,       -- the same beside the inspected player's level
            enchants     = true,
            durability   = true,
            weaponDps    = true,
            statSections = true,
            collapsed    = {},           -- [section title] = true
            friends      = true,         -- the friends window (Friends.lua)
            friendsStyle = "modern",     -- it has no Standard of its own: "modern"
            merchantOwned = false,       -- merchant window: red over what you already have (Merchant.lua)
            merchantSearch = true,       -- merchant window: search field over all pages (MerchantSearch.lua)
        },
        -- the levelling-guide addon's windows (Guide.lua)
        guide = {
            enabled = true,
            style   = "standard",        -- "standard" | "modern"
        },
    },
})
Skins.mod = mod

function Skins.db() return mod.db.windows end

function Skins.Modern()
    return mod.active and Skins.db().style == "modern"
end

-- ---------------------------------------------------------------- art --

local faded = setmetatable({}, { __mode = "k" })   -- region -> its own alpha

-- Fade a piece of client art, once; Restore gives it back.
function Skins.Fade(region)
    if not region or not region.SetAlpha then return end
    if faded[region] == nil then faded[region] = region:GetAlpha() or 1 end
    region:SetAlpha(0)
end

function Skins.FadeRegions(frame)
    if not frame then return end
    for _, r in ipairs({ frame:GetRegions() }) do Skins.Fade(r) end
end

function Skins.RestoreAll()
    for region, a in pairs(faded) do region:SetAlpha(a) end
    wipe(faded)
end

-- ---------------------------------------------------------------- panels --

local BG     = { 0.055, 0.055, 0.065, 0.97 }
local STRIP  = { 0.09, 0.09, 0.105, 1 }
local EDGE   = { 0.22, 0.22, 0.26, 1 }
Skins.BG, Skins.STRIP, Skins.EDGE = BG, STRIP, EDGE

-- A flat panel with a one-pixel edge, ours, laid over `host` at its level.
-- `inset` grows (+) or shrinks (-) it on every side. `parent`: when the host
-- itself gets faded, the panel must hang elsewhere or it fades with it.
function Skins.Panel(host, color, inset, parent)
    local p = CreateFrame("Frame", nil, parent or host, "BackdropTemplate")
    inset = inset or 0
    p:SetPoint("TOPLEFT", host, "TOPLEFT", -inset, inset)
    p:SetPoint("BOTTOMRIGHT", host, "BOTTOMRIGHT", inset, -inset)
    p:SetFrameLevel(math.max(0, host:GetFrameLevel()))
    ns.PixelBackdrop(p, { fill = true })
    local c = color or BG
    p:SetBackdropColor(c[1], c[2], c[3], c[4])
    p:SetBackdropBorderColor(EDGE[1], EDGE[2], EDGE[3], EDGE[4])
    p:EnableMouse(false)
    p:Hide()
    return p
end

-- A window's ground: textures on the window ITSELF, in its lowest layer, so
-- every child (model, slots, stats) stays above it whatever its level. A
-- panel frame of ours at the window's level could end up over a child that
-- shares that level.
function Skins.Ground(frame, color)
    local g = { parts = {} }
    local c = color or BG
    local bg = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
    bg:SetAllPoints(frame)
    bg:SetColorTexture(c[1], c[2], c[3], c[4])
    g.parts[1] = bg
    local px = 1
    for _, side in ipairs({ "TOP", "BOTTOM", "LEFT", "RIGHT" }) do
        local t = frame:CreateTexture(nil, "BACKGROUND", nil, -7)
        t:SetColorTexture(EDGE[1], EDGE[2], EDGE[3], EDGE[4])
        if side == "TOP" or side == "BOTTOM" then
            t:SetPoint(side .. "LEFT", frame, side .. "LEFT", 0, 0)
            t:SetPoint(side .. "RIGHT", frame, side .. "RIGHT", 0, 0)
            t:SetHeight(px)
        else
            t:SetPoint("TOP" .. side, frame, "TOP" .. side, 0, 0)
            t:SetPoint("BOTTOM" .. side, frame, "BOTTOM" .. side, 0, 0)
            t:SetWidth(px)
        end
        g.parts[#g.parts + 1] = t
    end
    -- a title bar: a darker band the height of the client's title row
    local bar = frame:CreateTexture(nil, "BACKGROUND", nil, -6)
    bar:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
    bar:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -1)
    bar:SetHeight(24)
    bar:SetColorTexture(0, 0, 0, 0.5)
    g.parts[#g.parts + 1] = bar
    function g:SetShown(on)
        for _, t in ipairs(self.parts) do t:SetShown(on) end
    end
    g:SetShown(false)
    return g
end

-- The client's close button, flat: its own art faded, a thin cross of ours
-- over it. The button itself (and its click) stays the client's.
local closeX = setmetatable({}, { __mode = "k" })
function Skins.FlatClose(button, on)
    if not button then return end
    local x = closeX[button]
    if on then
        for _, t in ipairs({ button:GetNormalTexture(), button:GetPushedTexture(),
                             button:GetHighlightTexture(), button:GetDisabledTexture() }) do
            Skins.Fade(t)
        end
        if not x then
            local f = CreateFrame("Frame", nil, button)
            f:SetAllPoints(button)
            f:EnableMouse(false)
            local t = f:CreateTexture(nil, "OVERLAY")
            t:SetAtlas("uitools-icon-close")
            t:SetSize(14, 14)
            t:SetPoint("CENTER", button, "CENTER", -2, 0)
            t:SetVertexColor(1, 1, 1, 0.75)
            button:HookScript("OnEnter", function() if f:IsShown() then t:SetVertexColor(1, 1, 1, 1) end end)
            button:HookScript("OnLeave", function() t:SetVertexColor(1, 1, 1, 0.75) end)
            x = f
            closeX[button] = x
        end
        x:Show()
    elseif x then
        x:Hide()
    end
end

-- A client MinimalScrollBar, flat: track and thumb art faded, a thin bar of
-- ours on the thumb.
local thumbs = setmetatable({}, { __mode = "k" })
function Skins.FlatScrollBar(bar, on)
    local track = bar and bar.Track
    local thumb = track and track.Thumb
    if not thumb then return end
    if on then
        Skins.FadeRegions(track)
        Skins.FadeRegions(thumb)
        local t = thumbs[thumb]
        if not t then
            t = thumb:CreateTexture(nil, "OVERLAY")
            t:SetColorTexture(1, 1, 1, 0.3)
            t:SetPoint("TOP", thumb, "TOP", 0, 0)
            t:SetPoint("BOTTOM", thumb, "BOTTOM", 0, 0)
            t:SetWidth(4)
            thumbs[thumb] = t
        end
        t:Show()
    elseif thumbs[thumb] then
        thumbs[thumb]:Hide()
    end
end

-- An item whose data the client has not loaded yet answers "no enchant" and
-- "no level". Those answers must not be kept: ask for the item and say so,
-- and GET_ITEM_INFO_RECEIVED repaints (Character/Inspect).
local asked = {}       -- itemID -> times asked; an item that never comes is let go
function Skins.ItemReady(itemID)
    if type(itemID) ~= "number" then return true end
    if C_Item.IsItemDataCachedByID(itemID) then return true end
    asked[itemID] = (asked[itemID] or 0) + 1
    if asked[itemID] > 3 then return true end
    C_Item.RequestLoadItemDataByID(itemID)
    Skins.waiting = true
    return false
end

-- ---------------------------------------------------------------- slots --
--
-- Every equipment slot gets: a round mask on the client's icon (the square
-- slot art faded), our ring in the colour of the item's quality, and three
-- texts -- item level, durability, enchant -- on a frame of ours above it.

local MASK = "Interface\\AddOns\\VuloForeverUI\\Media\\Masks\\csquare_mask.tga"
local RING = "Interface\\AddOns\\VuloForeverUI\\Media\\Masks\\csquare_ring.tga"
local MARGIN = 10 / 108            -- the files leave 10 of 128 px empty per side
local EMPTY = { 0.32, 0.32, 0.36 }

local deco = setmetatable({}, { __mode = "k" })    -- client slot button -> ours

local function grow(t, anchor)
    local e = (anchor:GetWidth() or 37) * MARGIN
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", anchor, "TOPLEFT", -e, e)
    t:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", e, -e)
end

-- How far a side text starts from its slot: off the slot's edge, a little
-- into the model (the player's call, 2026-10-17).
local SIDE_GAP = 12

-- side: "left" (text to the right), "right" (text to the left), "above"
-- (text over the slot, centred), "none" (no enchant text: the ammo slot).
-- The weapon row sits 43 px apart, so its three slots each send their text
-- a different way: main hand left, off hand up, ranged right (past the ammo
-- slot while that is shown -- PaintSlot's `after`).
local function decorate(button, side)
    local d = deco[button]
    if d then return d end
    d = { side = side }
    d.mask = button:CreateMaskTexture()
    d.mask:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    d.over = CreateFrame("Frame", nil, button)
    d.over:SetAllPoints(button)
    d.over:SetFrameLevel(button:GetFrameLevel() + 3)
    d.over:EnableMouse(false)
    d.ring = d.over:CreateTexture(nil, "OVERLAY")
    d.ring:SetTexture(RING)
    d.level = d.over:CreateFontString(nil, "OVERLAY")
    d.level:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", -1, 2)
    d.dura = d.over:CreateFontString(nil, "OVERLAY")
    d.dura:SetPoint("TOPLEFT", button, "TOPLEFT", 2, -2)
    d.enchant = d.over:CreateFontString(nil, "OVERLAY")
    d.enchant:SetWordWrap(false)
    d.enchant:SetTextColor(0.35, 0.95, 0.35, 0.9)
    d.dps = d.over:CreateFontString(nil, "OVERLAY")
    d.dps:SetWordWrap(false)
    d.dps:SetTextColor(0.92, 0.92, 0.92)
    local justify = (side == "left" and "LEFT") or (side == "right" and "RIGHT") or "CENTER"
    d.enchant:SetJustifyH(justify)
    d.dps:SetJustifyH(justify)
    d.enchant:SetWidth(side == "above" and 110 or 115)
    deco[button] = d
    return d
end

local function setRound(button, d, on)
    local regions = { button.icon or button.Icon,
        button.GetHighlightTexture and button:GetHighlightTexture(),
        button.GetPushedTexture and button:GetPushedTexture() }
    if d.round ~= on then
        local fn = on and "AddMaskTexture" or "RemoveMaskTexture"
        for _, r in ipairs(regions) do
            if r and r[fn] then pcall(r[fn], r, d.mask) end
        end
        d.round = on
    end
    grow(d.mask, button)
    grow(d.ring, button)
end

-- The square art the client draws round a slot: the quality border, the
-- quick-slot frame, the gear-slot plate (on BorderFrame, or on the ammo slot
-- itself as "GearSlotSmall").
local function slotArt(button)
    local out = { button.IconBorder, button.GetNormalTexture and button:GetNormalTexture() }
    if button.BorderFrame then
        for _, r in ipairs({ button.BorderFrame:GetRegions() }) do out[#out + 1] = r end
    end
    for _, r in ipairs({ button:GetRegions() }) do
        local atlas = r.GetAtlas and r:GetAtlas()
        if type(atlas) == "string" and atlas:find("GearSlot", 1, true) then out[#out + 1] = r end
    end
    return out
end

local function fontFor(fs, size)
    ns.UI.FontFor("skins", fs, size, "OUTLINE")
end

-- info: { quality, level, dura (0..1 or nil), enchant (string or nil) }
-- or nil for an empty slot. Called after the client has drawn the slot.
-- off: this window is switched off -- the slot goes back to the client's.
-- after: a frame the "left" text starts behind instead of the slot.
function Skins.PaintSlot(button, side, info, off, after)
    local d = decorate(button, side)
    if not mod.active or off then
        if d.round then setRound(button, d, false) end
        d.over:Hide()
        return
    end
    local db = Skins.db()
    setRound(button, d, true)
    for _, r in ipairs(slotArt(button)) do Skins.Fade(r) end
    d.over:Show()

    local q = info and info.quality
    local r, g, b = EMPTY[1], EMPTY[2], EMPTY[3]
    if type(q) == "number" and q >= 0 then
        local qr, qg, qb = C_Item.GetItemQualityColor(q)
        if qr then r, g, b = qr, qg, qb end
    end
    d.ring:SetVertexColor(r, g, b, 1)

    fontFor(d.level, 11)
    if db.itemLevel and info and info.level and info.level > 1 then
        d.level:SetText(info.level)
        d.level:SetTextColor(r, g, b)
        d.level:Show()
    else
        d.level:Hide()
    end

    fontFor(d.dura, 9)
    local du = info and info.dura
    if db.durability and du then
        d.dura:SetText(("%d%%"):format(math.floor(du * 100 + 0.5)))
        if du < 0.2 then d.dura:SetTextColor(1, 0.25, 0.25)
        elseif du < 0.5 then d.dura:SetTextColor(1, 0.82, 0)
        else d.dura:SetTextColor(0.85, 0.85, 0.85) end
        d.dura:Show()
    else
        d.dura:Hide()
    end

    -- The text beside the slot: weapon DPS and the enchant, one line each;
    -- with both, DPS on top. "left" texts may start behind another frame.
    fontFor(d.enchant, 9)
    fontFor(d.dps, 10)
    local showE = db.enchants and d.side ~= "none" and info and info.enchant
    local showD = db.weaponDps and d.side ~= "none" and info and info.dps
    d.enchant:ClearAllPoints()
    d.dps:ClearAllPoints()
    if d.side == "above" then
        d.enchant:SetPoint("BOTTOM", button, "TOP", 0, 3)
        d.dps:SetPoint("BOTTOM", showE and d.enchant or button, "TOP", 0, showE and 1 or 3)
    elseif d.side ~= "none" then
        local from = (d.side == "left") and (after or button) or button
        local point, rel, x = "LEFT", "RIGHT", SIDE_GAP
        if d.side == "right" then point, rel, x = "RIGHT", "LEFT", -SIDE_GAP end
        d.dps:SetPoint(point, from, rel, x, showE and 6 or 0)
        d.enchant:SetPoint(point, from, rel, x, showD and -6 or 0)
    end
    if d.side == "left" or d.side == "right" then
        d.enchant:SetWidth(info and info.textWidth or 115)
    end
    if showE then d.enchant:SetText(info.enchant); d.enchant:Show() else d.enchant:Hide() end
    if showD then
        d.dps:SetText(L["%.1f DPS"]:format(info.dps))
        d.dps:Show()
    else
        d.dps:Hide()
    end
end

-- A weapon's damage per second from its link, or nil.
function Skins.WeaponDps(link)
    if type(link) ~= "string" or not ns.CanRead(link) then return nil end
    local ok, t = pcall(C_Item.GetItemStats, link)
    local v = ok and type(t) == "table" and t.ITEM_MOD_DAMAGE_PER_SECOND_SHORT
    if type(v) == "number" and v > 0 then return v end
end

-- ---------------------------------------------------------------- data --

-- "Enchanted: %s" in the client's language, as a pattern for the tooltip line.
local enchantPattern
local function stripEnchanted(text)
    if not enchantPattern then
        local fmt = _G.ENCHANTED_TOOLTIP_LINE or "Enchanted: %s"
        enchantPattern = "^" .. fmt:gsub("([%%%(%)%.%+%-%*%?%[%]%^%$])", "%%%1"):gsub("%%%%s", "(.+)") .. "$"
    end
    return text:match(enchantPattern) or text
end

-- Short forms for the enchant text beside a slot. The text is the CLIENT's
-- tooltip line, so this follows the client language (GetLocale), not the
-- addon's: a German client writes "Ausdauer +3 und Rüstung +10", which
-- becomes "Ausd +3, Rüst +10". Longest phrases first; whole words only, so
-- "Intelligenz" is not hit inside another word. A language without a table
-- keeps its text, and what is still too long ends in "..." at the column.
local SHORT = {
    deDE = {
        { "Schwache Temposteigerung", "Tempo" }, { "Schwache Tempo%-Steigerung", "Tempo" },
        { "Geringe Temposteigerung", "Tempo" }, { "Temposteigerung", "Tempo" },
        { "Alle Widerstandsarten", "Alle Wid" }, { "Alle Widerstände", "Alle Wid" },
        { "Angriffskraft", "AK" }, { "Zaubermacht", "ZM" }, { "Zauberschaden", "Zaub" },
        { "Waffenschaden", "Schaden" }, { "Kritische Trefferwertung", "Krit" }, { "Trefferwertung", "Treffer" },
        { "Beweglichkeit", "Bew" }, { "Ausdauer", "Ausd" }, { "Intelligenz", "Int" },
        { "Willenskraft", "Wil" }, { "Stärke", "Str" }, { "Rüstung", "Rüst" },
        { "Verteidigung", "Vert" }, { "Gesundheit", "Leben" }, { "Widerstand", "Wid" },
        { "Heilung", "Heil" }, { "alle 5 Sek%.", "/5s" }, { "pro 5 Sek%.", "/5s" },
        { "Erhöht ", "" }, { " und ", ", " },
    },
    enUS = {
        { "Minor Speed Increase", "Speed" }, { "Minor Movement Speed", "Speed" }, { "Movement Speed", "Speed" },
        { "All Resistances", "All Res" },
        { "Attack Power", "AP" }, { "Spell Power", "SP" }, { "Spell Damage", "SpDmg" },
        { "Weapon Damage", "Dmg" }, { "Critical Strike", "Crit" },
        { "Agility", "Agi" }, { "Stamina", "Sta" }, { "Intellect", "Int" }, { "Spirit", "Spi" },
        { "Strength", "Str" }, { "Armor", "Arm" }, { "Defense", "Def" }, { "Health", "HP" },
        { "Resistance", "Res" }, { "Healing", "Heal" }, { "every 5 sec%.", "/5s" }, { "per 5 sec%.", "/5s" },
        { "Increases ", "" }, { " and ", ", " },
    },
}
SHORT.enGB = SHORT.enUS

-- The rounded mean quality, as a colour, of what `unit` wears in the slots of
-- `buttons` (slot button -> anything) that carry an item level.
function Skins.MeanQualityColor(buttons, unit)
    local sum, n = 0, 0
    for button in pairs(buttons) do
        local slot = button:GetID()
        local q = not Skins.NO_LEVEL[slot] and GetInventoryItemID(unit, slot) and GetInventoryItemQuality(unit, slot)
        if type(q) == "number" and q >= 0 then sum, n = sum + q, n + 1 end
    end
    if n == 0 then return 1, 1, 1 end
    local r, g, b = C_Item.GetItemQualityColor(math.floor(sum / n + 0.5))
    if r then return r, g, b end
    return 1, 1, 1
end

local function shorten(text)
    local list = SHORT[GetLocale()]
    if not list then return text end
    for _, pair in ipairs(list) do
        text = text:gsub(pair[1], pair[2])
    end
    return (text:gsub("^%s+", ""):gsub("%s+$", ""):gsub("%s%s+", " "))
end

-- The permanent enchant line of a tooltip, shortened, or nil.
function Skins.EnchantFrom(data)
    if type(data) ~= "table" or not ns.CanRead(data) or type(data.lines) ~= "table" then return nil end
    local want = Enum.TooltipDataLineType and Enum.TooltipDataLineType.ItemEnchantmentPermanent
    for _, line in ipairs(data.lines) do
        if line.type == want and type(line.leftText) == "string" and ns.CanRead(line.leftText) then
            return shorten(stripEnchanted(line.leftText))
        end
    end
end

-- How wide a side text may run: half the room between the two slot columns
-- (the model), less a gap, so a left text and a right text on the same row
-- never meet. Before the window is laid out there is no room to measure.
function Skins.SideTextWidth(leftSlot, rightSlot)
    local l = leftSlot and leftSlot:GetRight()
    local r = rightSlot and rightSlot:GetLeft()
    if not (l and r) or r - l < 40 then return nil end
    return math.floor((r - l) / 2 - SIDE_GAP - 4)
end

-- ---------------------------------------------------------------- lifecycle --

Skins.parts = {}       -- Character, Stats, Inspect register { Apply = fn }

-- Everything faded comes back first; each part then fades again what the
-- current settings want gone. A switch to Standard or off is just that.
function Skins.Apply()
    Skins.RestoreAll()
    for _, part in ipairs(Skins.parts) do
        if part.Apply then part.Apply() end
    end
end

function mod:OnEnable()
    for _, part in ipairs(Skins.parts) do
        if part.Enable then part.Enable(self) end
    end
    Skins.Apply()
end

function mod:OnDisable()
    Skins.Apply()
end

mod.Refresh = function() Skins.Apply() end
