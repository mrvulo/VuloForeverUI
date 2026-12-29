-- VuloForeverUI / Modules / Minimap / BiomeBar
--
-- A row of item icons at the biome readout: what works in the biome you stand
-- in and at this time of day, and what is stronger against the creatures of an
-- instance or against the enemy you targeted last, seen without hovering anything.
--
-- VuloBiom, the small addon with nothing but the biomes, carries a copy of this
-- file, Biome.lua and the two data files (its tools/sync.py): change them here, and
-- keep them to ns, MM.mod.db, MM.Elements.Box and the helpers used below.
--
--   green edge   worn, and its effect works here (a set counts as one icon)
--   gold edge    in the bags and would work here; a click puts it on
--   blue edge    what a click took off, once the piece it made room for no
--                longer works here; a click puts it back
--
-- Nothing is ever swapped without a click: a biome effect that works here is
-- not the same as the better item, and only the player knows which one is.
--
-- Equipping is refused in a fight, so the icons go grey for its length. What
-- came off is kept per character (<addon>CharDB.biomeBack, slot ->
-- { was = link, on = item id }), so a /reload loses nothing.
local _, ns = ...
local L = ns.L

local MM = ns.MM
local Biome = MM.Biome
local Bar = {}
MM.BiomeBar = Bar

local GAP = 6
local ART = "Interface\\AddOns\\" .. ns.NAME .. "\\Media\\Masks\\"
local SHEET, RING_MIN, RING_MAX = 256, 12, 48     -- tools/gen_iconring.py
local MASK_MARGIN = 2 / 60                        -- 2 of 64 px empty on every side
local MAX = 10
local EQUIP_WAIT = 60      -- a click may sit in the client's bind question

local EDGE = {
    worn = { 0.30, 1.00, 0.30 },
    bag  = { 1.00, 0.82, 0.00 },
    back = { 0.45, 0.75, 1.00 },
}

-- A two-hander is offered only while the off hand is empty: it takes that one
-- off as well, and one click could not put both back.
local SLOTS = {
    INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 },
    INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 },
    INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 },
    INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 },
    INVTYPE_CLOAK = { 15 }, INVTYPE_WEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 },
}
local RANGED = { INVTYPE_RANGED = true, INVTYPE_RANGEDRIGHT = true, INVTYPE_THROWN = true, INVTYPE_RELIC = true }

local OFFHAND = { INVTYPE_SHIELD = true, INVTYPE_HOLDABLE = true, INVTYPE_WEAPONOFFHAND = true }

local function isTwoHander(id)
    local _, _, _, loc = C_Item.GetItemInfoInstant(id)
    return loc == "INVTYPE_2HWEAPON"
end

local function slotsFor(id)
    local _, _, _, loc = C_Item.GetItemInfoInstant(id)
    if loc == "INVTYPE_2HWEAPON" then return not GetInventoryItemID("player", 17) and { 16 } or nil end
    if loc and OFFHAND[loc] then
        local main = GetInventoryItemID("player", 16)
        return not (main and isTwoHander(main)) and { 17 } or nil
    end
    if loc and RANGED[loc] then return C_PaperDollInfo.IsRangedSlotShown() and { 18 } or nil end
    return loc and SLOTS[loc]
end

local row, buttons = nil, {}
local entries = {}
local waiting = {}         -- slot -> { was, on, at }: clicked, not worn yet
local fighting = false
local queued = false
local lastText, signature

local function db() return MM.mod.db end

local function notes()
    local c = _G[ns.NAME .. "CharDB"]
    if type(c) ~= "table" then return {} end
    if type(c.biomeBack) ~= "table" then c.biomeBack = {} end
    return c.biomeBack
end

-- ---------------------------------------------------------------------------
-- What to show
-- ---------------------------------------------------------------------------

-- A slot another helper of ours has borrowed: the riding trinket on a mount,
-- the fishing outfit, the fishing pole. Its own piece comes back by itself, so
-- we neither take that slot nor read its item as the player's choice.
local function rideBack()
    local QoL = ns.QoL
    local ride = QoL and QoL.Trinkets and QoL.Trinkets.Ride()
    if not (ride and ride.back) then return nil end
    local inv = ride.slot == "top" and 13 or 14
    if GetInventoryItemID("player", inv) == ride.item then return ride.back, inv end
end

local function borrowed(inv, id)
    local _, rideInv = rideBack()
    if inv == rideInv then return true end
    local Fish = ns.QoL and ns.QoL.Fishing
    if not Fish then return false end
    local c = Fish.CharDB()
    if inv == 16 and type(c.weaponsBack) == "table" and Fish.PoleInHand() then return true end
    local note = type(c.gearBack) == "table" and c.gearBack[inv]
    return type(note) == "table" and note.put == id
end

-- Confirm the clicks that went through, forget the notes the player overruled.
local function settle()
    local back = notes()
    for inv, w in pairs(waiting) do
        if GetInventoryItemID("player", inv) == w.on then
            back[inv] = { was = w.was, on = w.on }
            waiting[inv] = nil
        elseif GetTime() - w.at > EQUIP_WAIT then
            waiting[inv] = nil
        end
    end
    for inv, note in pairs(back) do
        local id = GetInventoryItemID("player", inv)
        -- no item at all can also mean "not known yet" while logging in, and a
        -- locked slot is in the middle of a swap: the outfit on its way out
        if id and id ~= note.on and not IsInventoryItemLocked(inv) and not borrowed(inv, id) then
            back[inv] = nil
        end
    end
end

local function usable(id)
    if not C_Item.IsEquippableItem(id) then return false end
    if C_PlayerInfo.CanUseItem and not C_PlayerInfo.CanUseItem(id) then return false end
    local level = select(5, C_Item.GetItemInfo(id))
    return not (type(level) == "number" and level > UnitLevel("player"))
end

local function wornLevel(inv)
    local ok, level = pcall(C_Item.GetCurrentItemLevel, ItemLocation:CreateFromEquipmentSlot(inv))
    return ok and type(level) == "number" and level or 0
end

-- The family of which only one may be worn (the runes, the seals), or nil.
local function family(id)
    local _, _, count, category = C_Item.GetItemUniquenessByID(id)
    if count == 1 then return category end
end

-- Which slot a piece from the bags goes into: the one with a piece of its own
-- family, since the client refuses it next to that one; else an empty one,
-- then one whose biome item does nothing here, then the lower item level; a
-- piece that works here only when there is no other.
local function targetSlot(slots, here, new)
    local best, bestRank, bestLevel
    local fam = #slots > 1 and family(new)
    if fam then
        for _, inv in ipairs(slots) do
            local id = GetInventoryItemID("player", inv)
            if id and family(id) == fam then return not borrowed(inv, id) and inv or nil end
        end
    end
    for _, inv in ipairs(slots) do
        local id = GetInventoryItemID("player", inv)
        if not (id and borrowed(inv, id)) then
            local biomes = Biome.OfWorn(inv)
            local rank = not id and 0 or not biomes and 2 or Biome.IsHere(biomes, here) and 3 or 1
            local level = id and wornLevel(inv) or 0
            if not best or rank < bestRank or (rank == bestRank and level < bestLevel) then
                best, bestRank, bestLevel = inv, rank, level
            end
        end
    end
    return best
end

local function idOf(link)
    return type(link) == "string" and tonumber(link:match("item:(%d+)")) or nil
end

local function collect()
    local here = Biome.Here()
    local out, worn = {}, {}
    settle()

    for inv = 1, 19 do
        local id = GetInventoryItemID("player", inv)
        if id then
            worn[id] = true
            local biomes = Biome.OfWorn(inv)
            if biomes and Biome.IsHere(biomes, here) then
                out[#out + 1] = { kind = "worn", id = id, inv = inv, biomes = biomes }
            end
        end
    end
    for _, set in ipairs(Biome.Sets()) do
        if set.worn >= set.need and Biome.IsHere(set.biomes, here) then
            -- one icon per piece: the set goes onto the one its first piece has
            local entry
            for _, e in ipairs(out) do if e.inv == set.slot then entry = e end end
            if not entry then
                entry = { kind = "worn", id = GetInventoryItemID("player", set.slot), inv = set.slot }
                out[#out + 1] = entry
            end
            entry.sets = entry.sets or {}
            entry.sets[#entry.sets + 1] = set
        end
    end

    -- One walk through the bags for both: the pieces that would work here, and
    -- the ones waiting to go back. A link carries the player's level, so after
    -- a level-up only the item id still matches.
    local wanted = {}
    for inv, note in pairs(notes()) do
        local biomes = Biome.OfWorn(inv)
        if GetInventoryItemID("player", inv) == note.on and not (biomes and Biome.IsHere(biomes, here))
            -- a two-hander would take off what came into the off hand since
            and not (inv == 16 and GetInventoryItemID("player", 17) and isTwoHander(idOf(note.was))) then
            wanted[#wanted + 1] = { inv = inv, link = note.was, id = idOf(note.was) }
        end
    end
    table.sort(wanted, function(a, b) return a.inv < b.inv end)
    local listed = {}
    local parked = rideBack()       -- goes back on by itself when dismounting
    for _, bag in ipairs(ns.CarriedBags()) do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local id = C_Container.GetContainerItemID(bag, slot)
            if id then
                local link = C_Item.IsEquippableItem(id) and C_Container.GetContainerItemLink(bag, slot)
                local biomes = link and Biome.Of(id, link)
                if biomes and id ~= parked and not worn[id] and not listed[id]
                    and Biome.IsHere(biomes, here) and usable(id) then
                    local slots = slotsFor(id)
                    local inv = slots and targetSlot(slots, here, id)
                    if inv then
                        listed[id] = true
                        out[#out + 1] = { kind = "bag", id = id, inv = inv, biomes = biomes, bag = bag, slot = slot,
                                          link = link }
                    end
                end
                for _, w in ipairs(wanted) do
                    if w.id == id and not w.exact then
                        w.exact = link == w.link
                        if w.exact or not w.bag then w.bag, w.slot, w.found = bag, slot, link end
                    end
                end
            end
        end
    end
    for _, w in ipairs(wanted) do
        if w.bag and not listed[w.id] then
            out[#out + 1] = { kind = "back", id = w.id, inv = w.inv, bag = w.bag, slot = w.slot, link = w.found }
        end
    end
    return out
end

-- ---------------------------------------------------------------------------
-- The click
-- ---------------------------------------------------------------------------
local function put(e)
    if not e or e.kind == "worn" then return end
    if fighting or InCombatLockdown() or UnitIsDeadOrGhost("player") or CursorHasItem() then return end
    if IsInventoryItemLocked(e.inv) then return end
    -- the bags may have moved since the icon was drawn
    if not e.link or C_Container.GetContainerItemLink(e.bag, e.slot) ~= e.link then Bar.Queue(); return end
    if e.kind == "bag" then
        local id, note = GetInventoryItemID("player", e.inv), notes()[e.inv]
        -- one biome piece for another: what goes back is still the piece from before both
        local was = note and note.on == id and note.was or GetInventoryItemLink("player", e.inv)
        waiting[e.inv] = was and idOf(was) ~= e.id and { was = was, on = e.id, at = GetTime() } or nil
    end
    C_Item.EquipItemByName(e.link, e.inv)
end

-- ---------------------------------------------------------------------------
-- The icons
-- ---------------------------------------------------------------------------
local function showTooltip(b)
    local e = b.entry
    if not e then return end
    GameTooltip:SetOwner(b, "ANCHOR_BOTTOM")
    if e.kind == "worn" then
        GameTooltip:SetInventoryItem("player", e.inv)
    else
        GameTooltip:SetBagItem(e.bag, e.slot)
    end
    GameTooltip:AddLine(" ")
    if e.kind ~= "back" then
        local function says(keys, place, creature)
            local places, kinds = Biome.Split(keys, Biome.Here())
            if #places > 0 then GameTooltip:AddLine(place:format(Biome.Names(places)), 0.3, 1, 0.3, true) end
            if #kinds > 0 then GameTooltip:AddLine(creature:format(Biome.Names(kinds)), 0.3, 1, 0.3, true) end
        end
        if e.biomes then says(e.biomes, L["Works here: %s"], L["Bonus against creatures here: %s"]) end
        for _, set in ipairs(e.sets or {}) do
            says(set.biomes, L["Set bonus works here: %s"], L["Set bonus against creatures here: %s"])
        end
    else
        GameTooltip:AddLine(L["You wore this before."], 0.45, 0.75, 1, true)
    end
    if e.kind ~= "worn" then
        local link = GetInventoryItemLink("player", e.inv)
        if link then GameTooltip:AddLine(L["Takes the place of %s"]:format(link), 1, 1, 1, true) end
        if fighting then
            GameTooltip:AddLine(L["Not possible in a fight."], 1, 0.3, 0.3, true)
        else
            GameTooltip:AddLine(L["Click to put it on."], 1, 0.82, 0, true)
        end
    end
    GameTooltip:Show()
end

-- One ring per size in screen pixels lies on the sheet, in order. Shown one
-- texel per pixel it is not scaled at all: the edge is as thick on the right as
-- on the left and the corners are smooth. Beyond the largest that one grows.
local ringCoords

local function setRing(tex, side)
    if not ringCoords then
        ringCoords = {}
        local x, y = 0, 0
        for n = RING_MIN, RING_MAX do
            if x + n + 2 > SHEET then x, y = 0, y + n + 1 end
            ringCoords[n] = { (x + 1) / SHEET, (x + 1 + n) / SHEET, (y + 1) / SHEET, (y + 1 + n) / SHEET }
            x = x + n + 2
        end
    end
    local c = ringCoords[math.max(RING_MIN, math.min(RING_MAX, side))]
    tex:SetTexCoord(c[1], c[2], c[3], c[4])
end

-- Placed by us to the pixel: the client's own rounding moved single edges.
local function exact(tex)
    if tex.SetSnapToPixelGrid then tex:SetSnapToPixelGrid(false) end
    if tex.SetTexelSnappingBias then tex:SetTexelSnappingBias(0) end
end

local function button(i)
    local b = buttons[i]
    if b then return b end
    b = CreateFrame("Button", nil, row)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    -- Rounded by a mask whose edge runs under the ring.
    b.ring = b:CreateTexture(nil, "OVERLAY")
    b.ring:SetTexture(ART .. "iconring.tga")
    b.ring:SetAllPoints()
    b.mask = b:CreateMaskTexture()
    b.mask:SetTexture(ART .. "iconmask.tga", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    b.icon:AddMaskTexture(b.mask)
    exact(b.icon); exact(b.ring); exact(b.mask)
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b:GetHighlightTexture():AddMaskTexture(b.mask)
    b:RegisterForClicks("LeftButtonUp")
    b:SetScript("OnClick", function(self) put(self.entry) end)
    b:SetScript("OnEnter", showTooltip)
    b.UpdateTooltip = showTooltip   -- the client redraws its own lines when item data arrives
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)
    b:SetScript("OnHide", function(self) if GameTooltip:IsOwned(self) then GameTooltip:Hide() end end)
    buttons[i] = b
    return b
end

-- Outside the map the row continues away from it, on the map it stays on it.
-- shiftX, shiftY: the step onto whole screen pixels, see settlePixels.
local shiftX, shiftY = 0, 0

local function anchor(box)
    local d = db()
    local pos = d.biomePosition or "BOTTOM"
    local above = pos:find("TOP") ~= nil
    if d.biomeMode == "inside" then above = pos:find("BOTTOM") ~= nil end
    local side = pos:find("LEFT") and "LEFT" or pos:find("RIGHT") and "RIGHT" or ""
    row:ClearAllPoints()
    if above then
        row:SetPoint("BOTTOM" .. side, box, "TOP" .. side, shiftX, GAP + shiftY)
    else
        row:SetPoint("TOP" .. side, box, "BOTTOM" .. side, shiftX, shiftY - GAP)
    end
end

-- The readout is as wide as its text and hangs centred, so the row under it
-- begins somewhere inside a pixel. Measured and pushed onto the next whole one.
local function settlePixels(box)
    local px = ns:Pixel(row, 1)
    local x, y = row:GetLeft(), row:GetBottom()
    if not (x and y) or px <= 0 then return end
    local dx = math.floor(x / px + 0.5) * px - x
    local dy = math.floor(y / px + 0.5) * px - y
    if math.abs(dx) < px * 0.02 and math.abs(dy) < px * 0.02 then return end
    shiftX, shiftY = shiftX + dx, shiftY + dy
    -- each push is under a pixel; what piled up over many texts goes again
    shiftX, shiftY = math.fmod(shiftX, px), math.fmod(shiftY, px)
    anchor(box)
end

-- Sizes and gaps in whole screen pixels. Again after a change of scale.
local function layout()
    local n = math.min(#entries, MAX)
    if n == 0 or not row.box then return end
    local px = ns:Pixel(row, 1)
    local side = math.max(RING_MIN, math.floor((db().biomeGearSize or 20) / px + 0.5))
    local gap = math.floor(GAP / px + 0.5)
    anchor(row.box)
    row:SetSize((n * side + (n - 1) * gap) * px, side * px)
    for i = 1, n do
        local b = buttons[i]
        if b then
            b:SetSize(side * px, side * px)
            b:ClearAllPoints()
            b:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", (i - 1) * (side + gap) * px, 0)
            setRing(b.ring, side)
            local out = (side - 1) * px * MASK_MARGIN - px / 2     -- the mask's edge half a pixel under the ring
            b.mask:ClearAllPoints()
            b.mask:SetPoint("TOPLEFT", b, "TOPLEFT", -out, out)
            b.mask:SetPoint("BOTTOMRIGHT", b, "BOTTOMRIGHT", out, -out)
        end
    end
    settlePixels(row.box)
end

local function paint(box, force)
    local n = math.min(#entries, MAX)
    local parts = {}
    for i = 1, n do
        local e = entries[i]
        parts[i] = e.kind .. e.id .. ":" .. e.inv .. (e.sets and "s" .. #e.sets or "")
    end
    local sig = table.concat(parts, " ")
    local same = sig == signature and not force
    signature = sig

    if n == 0 then
        if row then row:Hide() end
        return
    end
    if not row then
        row = CreateFrame("Frame", nil, box)
        row:EnableMouse(false)
        row.box = box
        ns.PixelLayout(row, layout)
    end
    for i = 1, n do
        local b, e = button(i), entries[i]
        b.entry = e
        if not same then
            b.icon:SetTexture(C_Item.GetItemIconByID(e.id))
            local c = EDGE[e.kind]
            b.ring:SetVertexColor(c[1], c[2], c[3], 1)
        end
        local off = fighting and e.kind ~= "worn"
        b.icon:SetDesaturated(off)
        b:SetAlpha(off and 0.5 or 1)
        b:GetHighlightTexture():SetAlpha((off or e.kind == "worn") and 0 or 1)
        b:Show()
        if (not same or b.off ~= off) and GameTooltip:IsOwned(b) then showTooltip(b) end
        b.off = off
    end
    for i = n + 1, #buttons do
        buttons[i].entry = nil
        buttons[i]:Hide()
    end
    row:Show()
    -- only on a change: re-anchoring under the mouse makes the tooltip blink.
    -- Otherwise the text above may still have changed its width.
    if same then settlePixels(box) else layout() end
end

-- ---------------------------------------------------------------------------
-- When to look again
-- ---------------------------------------------------------------------------
function Bar.Refresh(force)
    queued = false
    local box = MM.Elements.Box("biome")
    if not (MM.mod.active and db().biomeGear and box and box:IsShown()) then
        if row then row:Hide() end
        signature = nil
        return
    end
    entries = collect()
    paint(box, force)
end

-- Bag and equipment events come in bursts; one look at the end of the frame.
function Bar.Queue()
    if queued then return end
    queued = true
    ns.NextFrame(function() Bar.Refresh() end)
end

-- The readout's own ticker says when the biome changed.
function Bar.Note(text)
    if text ~= lastText then
        lastText = text
        Bar.Queue()
    end
end

function Bar.Enable(mod)
    -- comes in bursts, so only while an item was seen without its data
    mod:RegisterEvent("GET_ITEM_INFO_RECEIVED", function()
        if Biome.waiting then
            Biome.waiting = false
            Bar.Queue()
        end
    end)
    for _, event in ipairs({ "PLAYER_TARGET_CHANGED", "PLAYER_ENTERING_WORLD" }) do
        mod:RegisterEvent(event, function() Biome.ShowTarget(MM.Elements.Box("biome")) end)
    end
    mod:RegisterEvent("PLAYER_TARGET_CHANGED", function()
        if Biome.NoteEnemy() then Bar.Queue() end
    end)
    fighting = InCombatLockdown()
    for _, event in ipairs({ "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_DELAYED", "PLAYER_LEVEL_UP",
                             "PLAYER_ENTERING_WORLD", "ZONE_CHANGED_NEW_AREA", "DIEL_CYCLE_CHANGED" }) do
        mod:RegisterEvent(event, Bar.Queue)
    end
    -- the state comes from the event: the lockdown itself starts a moment later
    mod:RegisterEvent("PLAYER_REGEN_DISABLED", function() fighting = true; Bar.Queue() end)
    mod:RegisterEvent("PLAYER_REGEN_ENABLED", function() fighting = false; Bar.Queue() end)
end
