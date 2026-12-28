-- VuloForeverUI / Modules / CooldownManager / Preview
--
-- The live preview that sits at the top of the settings page.
--
-- It is not a drawing of a bar, and not a second implementation of one: it is
-- a frame that goes through CM.StyleFrame and CM.PaintFrame, the very same two
-- passes the real bars go through. Whatever a setting does on screen it does
-- here, including the parts we do not control -- the engine's swipe, the
-- engine's countdown, a glow's animation -- because they are the same widgets.
--
-- Two things it does differently, both on purpose:
--   * it borrows spells when the bar is empty, so a bar someone is still
--     filling still shows its size, its spacing and its border
--   * it scales itself down when the bar is wider than the page, so a 24 icon
--     row is visible rather than cut off, with the scale written out
--
-- It works while the module is switched OFF, which is the point: the module
-- ships off, and nobody should have to turn something on to see what it is.
--
-- It is also where a bar is EDITED. An icon is dragged to the place it should
-- have, and the plus button beside it opens the picker -- because the order on
-- screen is what somebody is actually deciding, and deciding it in a list of
-- names one panel further down is deciding it blind.
local _, ns = ...
local L  = ns.L
local CM = ns.CM

local PREVIEW_ROWS = 5      -- how many stand-ins an empty bar borrows

local panel       -- the header's stage the bar is drawn on
local previewBar  -- the frame the two passes run on
local ghost       -- the icon that follows the cursor while one is dragged
local dragFrom    -- which row is being dragged, nil when none is
local marker      -- the line that says where it would land

-- Forward: the slow tick drives the drop marker, and the tick is defined
-- above the drag code that owns it.
local dragTick

-- The bar the panel falls back to when nothing was chosen yet. The module can
-- be OFF while this page is open, so the bars are ensured here rather than
-- assumed to exist.
local function firstBar()
    CM.EnsureBars()
    local db = CM.db()
    local key = db and db.barOrder and db.barOrder[1]
    return key and CM.Bar(key) or nil
end

-- The KEY of the bar the panel is showing. The panel itself only ever needed
-- the bar; everything that CHANGES one needs its key.
local function currentKey()
    CM.EnsureBars()
    local db = CM.db()
    if CM.previewKey and CM.Bar(CM.previewKey) then return CM.previewKey end
    return db and db.barOrder and db.barOrder[1] or nil
end

-- The preview shows LIVE cooldowns, and it has to do that while the module is
-- switched off, when no event of ours runs at all. So it keeps its own slow
-- tick: four times a second, the paint pass only, never the layout. A hidden
-- frame gets no OnUpdate, so a closed settings window costs nothing.
local function tick(self, elapsed)
    self.wait = (self.wait or 0) + elapsed
    if self.wait < 0.25 then return end
    self.wait = 0
    local bar = CM.Bar(CM.previewKey or "") or firstBar()
    if not (bar and previewBar) then return end
    local own = CM.Own(bar, true)
    CM.PaintFrame(previewBar, bar, CM.PreviewFill(own, PREVIEW_ROWS), #own)
end


-- ---------------------------------------------------------------- drag --
--
-- Reordering by dragging the icon itself. The preview's icons are OUR frames,
-- not secure buttons, so a drag here costs nothing and takes nothing away --
-- the tooltip script the bar put on them is hooked, never replaced.
--
-- Only the rows the bar OWNS can move. The stand-ins a short bar borrows are
-- drawn at half strength and belong to no list; dropping one would ask the
-- module to move a row that does not exist.

local function ensureGhost()
    if ghost then return ghost end
    ghost = CreateFrame("Frame", nil, UIParent)
    ghost:SetFrameStrata("TOOLTIP")
    ghost:SetSize(32, 32)
    ghost:Hide()
    local tex = ghost:CreateTexture(nil, "ARTWORK")
    tex:SetAllPoints(ghost)
    tex:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    ghost.texture = tex
    ghost:SetScript("OnUpdate", function(self)
        local x, y = GetCursorPosition()
        local scale = UIParent:GetEffectiveScale() or 1
        self:ClearAllPoints()
        self:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / scale, y / scale)
        -- The drop marker rides along here rather than on the panel's own
        -- tick: that one runs four times a second, and a marker that lags a
        -- quarter of a second behind the cursor points at the wrong gap.
        dragTick()
    end)
    return ghost
end

local function ensureMarker()
    if marker then return marker end
    marker = previewBar:CreateTexture(nil, "OVERLAY")
    marker:SetColorTexture(ns.COLORS.accent.r, ns.COLORS.accent.g, ns.COLORS.accent.b, 1)
    marker:Hide()
    return marker
end

-- Which icon the cursor is over, and on which side of it. The side is what
-- turns "over the third icon" into "before it" or "after it", which is the
-- difference between dropping at 3 and dropping at 4.
local function dropTarget(owned)
    for i = 1, math.min(owned, #previewBar.icons) do
        local b = previewBar.icons[i].button
        if b:IsShown() and b:IsMouseOver() then
            -- The cursor comes back in raw screen pixels and the button's own
            -- left edge in the BUTTON's coordinates. The preview is scaled
            -- down whenever a bar is wider than the page, so dividing by
            -- UIParent's scale compared two different rulers and every drop
            -- on a scaled preview landed on the wrong side of the icon.
            local scale = b:GetEffectiveScale() or 1
            local left, width = b:GetLeft(), b:GetWidth() or 1
            local x = GetCursorPosition() / scale
            local after = left and (x > left + width / 2)
            return i, after and true or false
        end
    end
    return nil
end

local function showMarker(index, after)
    local m = ensureMarker()
    local b = previewBar.icons[index] and previewBar.icons[index].button
    if not b then m:Hide(); return end
    m:ClearAllPoints()
    m:SetWidth(2)
    m:SetPoint("TOP", b, after and "TOPRIGHT" or "TOPLEFT", 0, 2)
    m:SetPoint("BOTTOM", b, after and "BOTTOMRIGHT" or "BOTTOMLEFT", 0, -2)
    m:Show()
end

local function stopDrag()
    dragFrom = nil
    if ghost then ghost:Hide() end
    if marker then marker:Hide() end
end

-- The index the row ends up at. Moving something DOWN the list shifts the rows
-- it passes, so the naive "the index I dropped on" is one too far -- the old
-- draft dropped icon 1 onto icon 3 and it landed at 2.
local function landingIndex(from, over, after)
    local to = after and (over + 1) or over
    if from < to then to = to - 1 end
    return math.max(1, to)
end

local function wireDrag(index, icon)
    local b = icon.button
    if b.vfDragWired then b.vfIndex = index; return end
    b.vfDragWired = true
    b.vfIndex = index
    b:RegisterForDrag("LeftButton")

    b:SetScript("OnDragStart", function(self)
        local owned = previewBar.ownedCount or 0
        if (self.vfIndex or 0) > owned then return end
        dragFrom = self.vfIndex
        local g = ensureGhost()
        g.texture:SetTexture(icon.texture:GetTexture())
        g:Show()
    end)

    -- A left-click (a drag never becomes one) opens the row's own settings,
    -- a right-click its talent conditions. Borrowed icons belong to no row
    -- and have neither.
    b:SetScript("OnClick", function(self, button)
        if dragFrom then return end
        if (self.vfIndex or 0) > (previewBar.ownedCount or 0) then return end
        local key = currentKey()
        if not key then return end
        -- Two owners for two menus: the menu toggles by owner, and with one
        -- owner a right-click on an icon whose row menu is open only closed it.
        -- The texture covers the button, so the outside-click test still
        -- spares a click on the icon.
        local menu, owner
        if button == "RightButton" then
            menu = CM.TalentMenu and CM.TalentMenu(key, self.vfIndex)
            owner = icon.texture
        elseif button == "LeftButton" then
            -- On the bar glows tab a click picks the buffs that light it up.
            if ns.UI.currentTab == "glows" then
                menu = CM.GlowMenu and CM.GlowMenu(key, self.vfIndex)
            else
                menu = CM.RowMenu and CM.RowMenu(key, self.vfIndex)
            end
            owner = self
        end
        if menu then ns:ShowPopupMenu(menu, self, owner, true) end
    end)

    b:SetScript("OnDragStop", function()
        if not dragFrom then stopDrag(); return end
        local owned = previewBar.ownedCount or 0
        local over, after = dropTarget(owned)
        local from = dragFrom
        stopDrag()
        if not over then return end
        local to = landingIndex(from, over, after)
        if to == from then return end
        local key = currentKey()
        if not key then return end
        CM.MoveSpell(key, from, to)
        CM.RefreshPreview()
        if CM.RebuildOptions then CM.RebuildOptions("spells") end
    end)

    -- Hooked, not set: the bar gave these buttons their tooltip scripts, and a
    -- drag hint is an addition to that tooltip, not a replacement for it.
    b:HookScript("OnEnter", function(self)
        if not dragFrom then
            -- What the mouse does here, under the spell's own tooltip.
            if (self.vfIndex or 0) <= (previewBar.ownedCount or 0) and GameTooltip:IsOwned(self) then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine(ns.UI.currentTab == "glows"
                    and L["Left-click: the buffs that make it glow. Drag: change the order."]
                    or L["Left-click: settings. Right-click: talent conditions. Drag: change the order."],
                    0.6, 0.6, 0.6, true)
                GameTooltip:Show()
            end
            return
        end
        local owned = previewBar.ownedCount or 0
        if (self.vfIndex or 0) > owned then return end
        local over, after = dropTarget(owned)
        if over then showMarker(over, after) end
    end)
    b:HookScript("OnLeave", function()
        if marker and not dragFrom then marker:Hide() end
    end)
end

-- The marker has to follow the cursor WHILE a drag is on, not only when it
-- crosses into a new icon: an icon the cursor never leaves still has two sides.
dragTick = function()
    if not dragFrom then return end
    local owned = previewBar.ownedCount or 0
    local over, after = dropTarget(owned)
    if over then showMarker(over, after) elseif marker then marker:Hide() end
end

-- ---------------------------------------------------------------- plus --

-- The plus sits in the row, as the slot after the last icon: it is a child of
-- the preview bar, so it takes the bar's scale, its icon size and its spacing
-- without being told any of them twice.
local function ensurePlus()
    if panel.plus then return panel.plus end
    local b = CreateFrame("Button", nil, previewBar)
    b:SetSize(22, 22)
    b:SetPoint("TOPLEFT", previewBar, "TOPLEFT", 0, 0)
    local text = b:CreateFontString(nil, "OVERLAY")
    ns.UI.FontFor("cooldownmanager", text, 16, nil)
    text:SetPoint("CENTER", b, "CENTER", 0, 0)
    b.text = text
    text:SetText("+")
    text:SetTextColor(ns.COLORS.accent.r, ns.COLORS.accent.g, ns.COLORS.accent.b)
    b.edges = ns.MakeEdges(b, "OVERLAY")
    ns.LayoutEdges(b.edges, b, 1, 1, 1, 1, 0.15, 0)
    b:SetScript("OnEnter", function(self)
        ns.UI:ShowTooltip(self, { title = L["Add to this bar"], accent = true,
            lines = { L["Spells, items, equipment slots and your own ids."] } })
    end)
    b:SetScript("OnLeave", function() ns.UI:HideTooltip() end)
    b:SetScript("OnClick", function(self)
        local key = currentKey()
        if key then ns:ShowPopupMenu(CM.Picker.Menu(key), self, self) end
    end)
    panel.plus = b
    CM.LoadPotionNames()
    return b
end

-- Where the next icon would go. Not the geometry of the bar recomputed by
-- hand, but the last icon that is actually drawn plus one gap -- so a wrapped,
-- split or upright bar puts the plus where the eye already is.
local function placePlus(bar)
    local b = panel and panel.plus
    if not b then return end

    local size = previewBar.iconSize or 22
    local gap  = ns:PixelSnap(bar.spacing or 0, previewBar)

    local last
    for i = 1, #previewBar.icons do
        local icon = previewBar.icons[i]
        if icon.button:IsShown() then last = icon.button end
    end

    b:SetSize(size, size)
    ns.UI.FontFor("cooldownmanager", b.text, math.max(8, math.floor(size * 0.6)), nil)
    ns.LayoutEdges(b.edges, b, 1, 1, 1, 1, 0.15, 0)
    b:ClearAllPoints()
    if not last then
        b:SetPoint("TOPLEFT", previewBar, "TOPLEFT", 0, 0)
    elseif bar.vertical then
        b:SetPoint("TOPLEFT", last, "BOTTOMLEFT", 0, -gap)
    else
        b:SetPoint("TOPLEFT", last, "TOPRIGHT", gap, 0)
    end
end

-- ---------------------------------------------------------------- build --

local header

-- Pinned above every tab, with the bar picker on top of it. `control` is the
-- picker's dropdown config, which the options page owns (Options.lua).
function CM.BuildPreviewHeader(host, control)
    if not header then
        -- The icons are the click targets here -- a click opens the row's
        -- menu, a drag reorders -- so the header adds none of its own.
        header = ns.UI:CreatePreviewHeader({ key = "cooldownmanager", hint = false })
        panel = header.stage
        -- The preview bar is a plain frame with no mover, no anchor and no
        -- visibility rules -- everything that makes a bar a bar lives in the
        -- two passes, not in the frame.
        previewBar = CreateFrame("Frame", nil, panel)
        previewBar:SetPoint("CENTER", panel, "CENTER", 0, 0)
        previewBar.icons = {}
        previewBar.barKey = "__preview"
        previewBar.showAll = true
        panel.bar = previewBar
        local ticker = CreateFrame("Frame", nil, panel)
        ticker:SetScript("OnUpdate", tick)
        ensurePlus()
    end
    header:Mount(host, { control = control })
    return CM.RefreshPreview(true) or 0
end

-- ---------------------------------------------------------------- draw --

-- Which bar the preview shows. Set by the options page when the bar selector
-- changes; falls back to the first bar so the panel is never empty.
function CM.SetPreviewBar(key)
    CM.previewKey = key
    CM.RefreshPreview()
end

-- `force`: the page build, before the header is on screen.
function CM.RefreshPreview(force)
    if not header then return end
    if not force and not header:IsLive() then return end
    local bar = CM.Bar(CM.previewKey or "") or firstBar()
    if not bar then return end

    -- The rows the bar owns, topped up with borrowed ones so an empty or
    -- nearly empty bar still shows its layout. The borrowed ones are drawn at
    -- half strength by the paint pass, exactly as they are on screen.
    local own = CM.Own(bar, true)
    local list = CM.PreviewFill(own, PREVIEW_ROWS)

    previewBar:SetScale(1)
    CM.StyleFrame(previewBar, bar, list, #own)

    -- Wired after the style pass, because that is what creates the icons. The
    -- index travels with the button: the pool hands the same button out for a
    -- different row on the next draw.
    for i = 1, #previewBar.icons do
        wireDrag(i, previewBar.icons[i])
    end

    placePlus(bar)

    -- Real size; only a bar wider (or taller) than the page is shrunk. The
    -- plus is a slot the bar does not know about, so the fit adds it back in
    -- -- otherwise the button is the part that hangs off the stage.
    local w, h = previewBar:GetWidth() or 1, previewBar:GetHeight() or 1
    local slot = (previewBar.iconSize or 0) + (bar.spacing or 0)
    if bar.vertical then h = h + slot else w = w + slot end
    local scale, real = header:Fit(w, h)
    previewBar:SetScale(scale)

    -- Centred with the plus counted in, so the icons do not sit half a slot to
    -- the right of the middle.
    local shift = slot / 2
    previewBar:ClearAllPoints()
    if bar.vertical then
        previewBar:SetPoint("CENTER", panel, "CENTER", 0, shift)
    else
        previewBar:SetPoint("CENTER", panel, "CENTER", -shift, 0)
    end

    -- Said only when the drawing is not the real size: "this is not everything".
    header:SetNote(not real and string.format("%s  (%d%%)", L["Live preview"],
        math.floor(scale / header:RealScale() * 100 + 0.5)) or nil)
    return header:SetStageHeight(h * scale)
end
