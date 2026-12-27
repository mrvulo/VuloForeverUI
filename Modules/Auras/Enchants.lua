-- VuloForeverUI / Modules / Auras / Enchants
--
-- Temporary weapon enchants -- a shaman's imbue, a poison, a sharpening stone.
--
-- They are not auras, so the engine's aura rows never show them: the client's
-- own buff row adds them by hand from C_Item.GetWeaponEnchantInfo
-- (Blizzard_BuffFrame/BuffFrame.lua:763), and the container's own
-- AddItemEnchantment slots draw nothing on this client. With our rows in
-- place of the client's they would simply be gone, so they are put back where
-- the client has them: the first places of the buff row, styled like the
-- buffs, which start that many places further in.
--
-- GetWeaponEnchantInfo stays readable in combat (measured, see
-- docs/forever-client-research.md); Core/WeaponEnchant.lua still checks every
-- value, so a client that hides one costs that button its text, nothing more.
local _, ns = ...
local A = ns.Auras

-- The client's own order: main hand, off hand, ranged, each with the inventory
-- slot whose item gives the icon and the tooltip.
local SLOTS = {
    { key = "MainHand", inv = 16 },
    { key = "OffHand",  inv = 17 },
    { key = "Ranged",   inv = 18 },
}

local bar                -- { holder = the buff block, buttons = {} }
local mod                -- the auras module, handed in by Build

-- ---------------------------------------------------------------------------
-- Buttons
-- ---------------------------------------------------------------------------

local function onEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_BOTTOMLEFT")
    GameTooltip:SetInventoryItem("player", self.inv)
    GameTooltip:Show()
end

local function onLeave() GameTooltip:Hide() end

-- Built anew whenever the settings change, like the engine's buttons are; the
-- old ones are only hidden and handed back to the pool below.
local function styleButton(button, db, holder)
    local px   = ns:Pixel(holder, 1)
    local size = math.max(px, ns:PixelSnap(db.iconSize, holder))
    local zoom = db.buffZoom / 100
    button:SetSize(size, size)

    button.icon:SetTexCoord(zoom, 1 - zoom, zoom, 1 - zoom)

    -- rounded like the buffs they stand with (Style.ROUND)
    local R = A.Style.ROUND
    local round = db.buffRound == true
    if button.round ~= round then
        if round then button.icon:AddMaskTexture(button.mask) else button.icon:RemoveMaskTexture(button.mask) end
        button.round = round
    end
    A.Style.LayoutShadow(button.shadow, button, db, "buffs", size, px)
    local e = size * R.MARGIN
    for _, t in ipairs({ button.mask, button.ring }) do
        t:ClearAllPoints()
        t:SetPoint("TOPLEFT", button, "TOPLEFT", -e, e)
        t:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", e, -e)
    end

    local bSize, c = db.buffBorderSize, db.buffBorderColor
    if bSize > 0 and round then
        for _, t in pairs(button.edges) do t:Hide() end
        button.ring:SetTexture(bSize >= 3 and R.RING_THICK or R.RING)
        button.ring:SetVertexColor(c.r, c.g, c.b, c.a or 1)
        button.ring:Show()
    elseif bSize > 0 then
        button.ring:Hide()
        ns.LayoutEdgesAt(button.edges, button, bSize * px, c.r, c.g, c.b, c.a or 1)
        for _, t in pairs(button.edges) do t:Show() end
    else
        button.ring:Hide()
        for _, t in pairs(button.edges) do t:Hide() end
    end

    local font = ns.ModuleFontPath("auras")
    button.duration:SetFont(font, db.durationSize, "OUTLINE")
    button.duration:SetTextColor(A.Style.TimeColor(db))
    A.Style.PlaceText(button.duration, db.durationPosition, db.durationX, db.durationY, button)
    button.count:SetFont(font, db.stackSize, "OUTLINE")
    A.Style.PlaceText(button.count, db.stackPosition, db.stackX, db.stackY, button)

    -- the client's own frame for them, 32 on a 30 icon as in its row
    local out = size / 30
    button.purple:ClearAllPoints()
    button.purple:SetPoint("TOPLEFT", button, "TOPLEFT", -out, out)
    button.purple:SetPoint("BOTTOMRIGHT", button, "BOTTOMRIGHT", out, -out)
    button.purple:SetShown(db.enchantBorder)
    button.duration:SetShown(db.showDuration)
    button.count:SetShown(db.showStacks)
end

local function newButton(holder, slot)
    local b = CreateFrame("Frame", nil, holder)
    b.inv = slot.inv
    b.slot = slot
    b.shadow = A.Style.NewShadow(b)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints(b)
    b.edges = ns.MakeEdges(b, "OVERLAY")
    b.mask = b:CreateMaskTexture()
    b.mask:SetTexture(A.Style.ROUND.MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    b.ring = b:CreateTexture(nil, "OVERLAY", nil, 1)
    b.ring:Hide()
    b.purple = b:CreateTexture(nil, "OVERLAY", nil, 2)
    b.purple:SetTexture("Interface\\Buttons\\UI-TempEnchant-Border")
    b.purple:Hide()
    for _, t in pairs(b.edges) do
        if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(false) end
        if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
    end
    b.duration = b:CreateFontString(nil, "OVERLAY")
    b.count = b:CreateFontString(nil, "OVERLAY")
    b:EnableMouse(true)
    b:SetScript("OnEnter", onEnter)
    b:SetScript("OnLeave", onLeave)
    b:Hide()
    return b
end

-- ---------------------------------------------------------------------------
-- Update
-- ---------------------------------------------------------------------------

local shown = 0          -- enchant buttons standing at the start of the buff row

-- How many places of the buff row the enchants take: Bars.lua asks this every
-- time it places the buff container.
function A.EnchantSlots()
    if not (bar and mod and mod.active and mod.db.weaponEnchants) then return 0 end
    return math.max(0, shown)
end

-- The shown buttons from the buff row's starting corner, on the pixel the
-- container's own corner was snapped to.
function A.PlaceEnchants()
    local b = bar and A.Bars.buffs
    if not (b and b.corner) then return end
    local db = mod.db
    local size = math.max(ns:Pixel(bar.holder, 1), ns:PixelSnap(db.iconSize, bar.holder))
    local step = size + ns:PixelSnap(db.paddingBuffs, bar.holder)
    if b.corner:find("RIGHT") then step = -step end
    local n = 0
    for _, button in ipairs(bar.buttons) do
        if button:IsShown() then
            button:ClearAllPoints()
            button:SetPoint(b.corner, bar.holder, b.corner, b.dx + n * step, b.dy)
            n = n + 1
        end
    end
end

local function update()
    if not (bar and mod and mod.active and mod.db.weaponEnchants) then return end
    local n = 0
    for _, b in ipairs(bar.buttons) do
        local on, secs, charges = ns.WeaponEnchant(Enum.WeaponSlot and Enum.WeaponSlot[b.slot.key])
        if not on then
            b:Hide()
        else
            b.icon:SetTexture(GetInventoryItemTexture("player", b.inv))
            if secs then
                b.duration:SetFormattedText(ns.AuraDurationWords(secs, mod.db.timeStyle))
            else
                b.duration:SetText("")
            end
            b.count:SetText(charges > 1 and charges or "")
            b:Show()
            n = n + 1
        end
    end
    -- The time left is not an event: it is read again as long as an enchant is
    -- shown, also one without a time. After a reload or a death the client
    -- names the time later than the enchant, and nothing tells us when.
    bar.ticking = n > 0
    if n ~= shown then
        -- one more or one fewer: the buffs move up or make room
        shown = n
        A.PlaceContainer("buffs")
    else
        A.PlaceEnchants()
    end
end

-- Only UNIT_INVENTORY_CHANGED names a unit; the others carry a slot number.
local function onEvent(event, unit)
    if event == "UNIT_INVENTORY_CHANGED" and unit ~= "player" then return end
    update()
end

local EVENTS = { "WEAPON_ENCHANT_CHANGED", "WEAPON_SLOT_CHANGED",
                 "PLAYER_EQUIPMENT_CHANGED", "UNIT_INVENTORY_CHANGED",
                 "PLAYER_ENTERING_WORLD" }

local function listen(on)
    for _, event in ipairs(EVENTS) do
        if on then ns:RegisterEvent(event, onEvent) else ns:UnregisterEvent(event, onEvent) end
    end
end

-- ---------------------------------------------------------------------------
-- Build / hide, called by Bars.lua right after the buff row is built
-- ---------------------------------------------------------------------------

function A.HideEnchants()
    if not bar then return end
    for _, b in ipairs(bar.buttons) do b:Hide() end
    bar.ticking = false
    shown = 0
    listen(false)
end

function A.BuildEnchants(m)
    mod = m
    local db = m.db
    local buffs = A.Bars.buffs
    if not (db.weaponEnchants and buffs) then
        A.HideEnchants()
        if buffs and buffs.container then A.PlaceContainer("buffs") end
        return
    end
    if not bar then
        -- the buttons live in the buff block itself: no box of their own
        bar = { holder = buffs.holder, buttons = {} }
        for i, slot in ipairs(SLOTS) do bar.buttons[i] = newButton(buffs.holder, slot) end
        local ticker = CreateFrame("Frame", nil, buffs.holder)
        local acc = 0
        ticker:SetScript("OnUpdate", function(_, elapsed)
            if not bar.ticking then return end
            acc = acc + elapsed
            if acc < 0.5 then return end
            acc = 0
            update()
        end)
    end
    for _, b in ipairs(bar.buttons) do styleButton(b, db, bar.holder) end
    listen(true)
    -- forces the buffs to be placed again with the room the enchants need
    shown = -1
    update()
end
