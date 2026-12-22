-- VuloForeverUI / Modules / Minimap / BiomeBar
--
-- A row of item icons at the biome readout: what works in the biome you stand
-- in, seen without hovering anything.
--
-- VuloBiom, the small addon with nothing but the biomes, carries a copy of this
-- file, Biome.lua and BiomeData.lua (its tools/sync.py): change them here, and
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
local DATA = ns.BiomeData
local Bar = {}
MM.BiomeBar = Bar

local GAP = 6
local MASK = "Interface\\AddOns\\" .. ns.NAME .. "\\Media\\Masks\\csquare_mask.tga"
local MARGIN = 10 / 108    -- the mask leaves 10 of its 128 px empty on every side
local MAX = 10
local EQUIP_WAIT = 60      -- a click may sit in the client's bind question

local EDGE = {
    worn = { 0.30, 1.00, 0.30 },
    bag  = { 1.00, 0.82, 0.00 },
    back = { 0.45, 0.75, 1.00 },
}

-- Two-handers are left out on purpose: they take the off hand off as well, and
-- one click could not put both back. No biome item is one so far.
local SLOTS = {
    INVTYPE_HEAD = { 1 }, INVTYPE_NECK = { 2 }, INVTYPE_SHOULDER = { 3 },
    INVTYPE_CHEST = { 5 }, INVTYPE_ROBE = { 5 }, INVTYPE_WAIST = { 6 },
    INVTYPE_LEGS = { 7 }, INVTYPE_FEET = { 8 }, INVTYPE_WRIST = { 9 },
    INVTYPE_HAND = { 10 }, INVTYPE_FINGER = { 11, 12 }, INVTYPE_TRINKET = { 13, 14 },
    INVTYPE_CLOAK = { 15 }, INVTYPE_WEAPON = { 16 }, INVTYPE_WEAPONMAINHAND = { 16 },
}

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
            local biomes = id and DATA.ITEMS[id]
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
    local here = Biome.Current()
    local out, worn = {}, {}
    settle()

    for inv = 1, 19 do
        local id = GetInventoryItemID("player", inv)
        if id then
            worn[id] = true
            local biomes = DATA.ITEMS[id]
            if biomes and Biome.IsHere(biomes, here) then
                out[#out + 1] = { kind = "worn", id = id, inv = inv, biomes = biomes }
            end
        end
    end
    for _, set in ipairs(Biome.Sets()) do
        if set.worn >= set.need and Biome.IsHere(set.biomes, here) then
            out[#out + 1] = { kind = "worn", id = GetInventoryItemID("player", set.slot), inv = set.slot,
                              biomes = set.biomes, set = set }
        end
    end

    -- One walk through the bags for both: the pieces that would work here, and
    -- the ones waiting to go back. A link carries the player's level, so after
    -- a level-up only the item id still matches.
    local wanted = {}
    for inv, note in pairs(notes()) do
        local biomes = DATA.ITEMS[note.on]
        if GetInventoryItemID("player", inv) == note.on and not (biomes and Biome.IsHere(biomes, here)) then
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
                local biomes = DATA.ITEMS[id]
                if biomes and id ~= parked and not worn[id] and not listed[id]
                    and Biome.IsHere(biomes, here) and usable(id) then
                    local slots = SLOTS[select(4, C_Item.GetItemInfoInstant(id)) or ""]
                    local inv = slots and targetSlot(slots, here, id)
                    if inv then
                        listed[id] = true
                        out[#out + 1] = { kind = "bag", id = id, inv = inv, biomes = biomes, bag = bag, slot = slot,
                                          link = C_Container.GetContainerItemLink(bag, slot) }
                    end
                end
                for _, w in ipairs(wanted) do
                    if w.id == id and not w.exact then
                        local link = C_Container.GetContainerItemLink(bag, slot)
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
    if e.set then
        GameTooltip:AddLine(L["Set bonus works here: %s"]:format(Biome.Names(e.biomes)), 0.3, 1, 0.3, true)
    elseif e.biomes then
        GameTooltip:AddLine(L["Works here: %s"]:format(Biome.Names(e.biomes)), 0.3, 1, 0.3, true)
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

local function grow(t, f, by)
    t:ClearAllPoints()
    t:SetPoint("TOPLEFT", f, "TOPLEFT", -by, by)
    t:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", by, -by)
end

local function button(i)
    local b = buttons[i]
    if b then return b end
    b = CreateFrame("Button", nil, row)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    -- Rounded, with a thin edge: the coloured shape lies behind the icon and
    -- looks out by one pixel. The ring texture the bags use has a thickness of
    -- its own and all but vanishes at this size.
    b.rim = b:CreateTexture(nil, "BACKGROUND")
    b.rim:SetTexture(MASK)
    b.mask = b:CreateMaskTexture()
    b.mask:SetTexture(MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
    b.icon:AddMaskTexture(b.mask)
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
local function anchor(box)
    local d = db()
    local pos = d.biomePosition or "BOTTOM"
    local above = pos:find("TOP") ~= nil
    if d.biomeMode == "inside" then above = pos:find("BOTTOM") ~= nil end
    local side = pos:find("LEFT") and "LEFT" or pos:find("RIGHT") and "RIGHT" or ""
    row:ClearAllPoints()
    if above then
        row:SetPoint("BOTTOM" .. side, box, "TOP" .. side, 0, GAP)
    else
        row:SetPoint("TOP" .. side, box, "BOTTOM" .. side, 0, -GAP)
    end
end

local function paint(box, force)
    local n = math.min(#entries, MAX)
    local parts = {}
    for i = 1, n do
        local e = entries[i]
        parts[i] = e.kind .. e.id .. ":" .. e.inv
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
    end
    local size = db().biomeGearSize or 20
    if not same then
        anchor(box)
        row:SetSize(n * size + (n - 1) * GAP, size)
    end
    for i = 1, n do
        local b, e = button(i), entries[i]
        b.entry = e
        if not same then
            -- only on a change: re-anchoring under the mouse makes the tooltip blink
            b:SetSize(size, size)
            b:ClearAllPoints()
            b:SetPoint("LEFT", row, "LEFT", (i - 1) * (size + GAP), 0)
            b.icon:SetTexture(C_Item.GetItemIconByID(e.id))
            local c = EDGE[e.kind]
            b.rim:SetVertexColor(c[1], c[2], c[3], 1)
            ns.PixelLayout(b, function(f)
                local px = ns:Pixel(f, 1)
                local side = f:GetWidth()
                grow(f.mask, f, side * MARGIN)
                grow(f.rim, f, (side + 2 * px) * MARGIN + px)
            end, "edges")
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
    fighting = InCombatLockdown()
    for _, event in ipairs({ "PLAYER_EQUIPMENT_CHANGED", "BAG_UPDATE_DELAYED", "PLAYER_LEVEL_UP",
                             "PLAYER_ENTERING_WORLD" }) do
        mod:RegisterEvent(event, Bar.Queue)
    end
    -- the state comes from the event: the lockdown itself starts a moment later
    mod:RegisterEvent("PLAYER_REGEN_DISABLED", function() fighting = true; Bar.Queue() end)
    mod:RegisterEvent("PLAYER_REGEN_ENABLED", function() fighting = false; Bar.Queue() end)
end
