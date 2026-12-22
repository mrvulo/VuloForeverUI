-- VuloForeverUI / Modules / Minimap / Biome
--
-- The biomes you stand in, as a readout under the map, and on hover the gear
-- you wear or carry whose effects name a biome.
--
-- THERE IS NO BIOME API. On Forever a biome is an area group of the game data
-- (BiomeData.lua, generated from AreaGroupMember): a gear effect that says
-- "doubled in Snowy areas" requires the zone OR the subzone to be in that
-- group. The client has no question for "which group am I in", so the group
-- members are turned into the client's own localized area names once
-- (C_Map.GetAreaInfo) and the zone and subzone names are looked up in that.
-- Plain strings, readable in a fight: nothing here touches a secret.
--
-- CREATURES work the same way: gear can be stronger against Undead or Demons.
-- Inside an instance the client hides what kind a creature is, so the kinds a
-- place is full of come from a table by its map id (CreatureData.lua). They
-- are keys beside the biomes: what is "here" is biomes and kinds together.
local _, ns = ...
local L = ns.L

local MM = ns.MM
local DATA = ns.BiomeData
local CREATURES = ns.CreatureData
local Biome = {}
MM.Biome = Biome

local NAMES   -- built lazily: a locale key read at file scope bakes the language

function Biome.Name(key)
    if not NAMES then
        NAMES = {
            forest    = L["Forest and Grassland"],
            marsh     = L["Marsh and Swamp"],
            wasteland = L["Wasteland"],
            snowy     = L["Snowy"],
            mountain  = L["Mountainous"],
            desert    = L["Desert"],
            haunted   = L["Haunted"],
            volcanic  = L["Volcanic"],
            cavern    = L["Cavernous or Underground"],
            city      = L["Strongholds and Cities"],
            undead     = L["Undead"],
            demon      = L["Demons"],
            humanoid   = L["Humanoids"],
            beast      = L["Beasts"],
            dragonkin  = L["Dragonkin"],
            elemental  = L["Elementals"],
            giant      = L["Giants"],
            mechanical = L["Mechanicals"],
        }
    end
    return NAMES[key] or key
end

-- One colour per biome, picked to read as the land itself and to stay apart
-- from each other on a dark map edge. Hex for |c codes; the separator between
-- two names keeps the readout's own colour.
local COLORS = {
    forest    = "66cc55",   -- leaf green
    marsh     = "9cb35a",   -- olive bog
    wasteland = "c9a26b",   -- dusty ochre
    snowy     = "b8e6ff",   -- ice blue
    mountain  = "aab2bf",   -- stone grey
    desert    = "eed58f",   -- sand
    haunted   = "b98cff",   -- ghost violet
    volcanic  = "ff6a33",   -- ember
    cavern    = "7fb0aa",   -- damp slate
    city      = "ffd24a",   -- banner gold
}

function Biome.Colored(key)
    local hex = COLORS[key]
    if not hex then return Biome.Name(key) end
    return "|cff" .. hex .. Biome.Name(key) .. "|r"
end

-- Area name -> { biome = true }. Forever has twin area records under one name
-- (two Desolaces, two Blasted Lands); the name joins them, as it should.
local byName

local function nameMap()
    if byName then return byName end
    byName = {}
    for key, ids in pairs(DATA.AREAS) do
        for _, id in ipairs(ids) do
            local name = C_Map.GetAreaInfo(id)
            if type(name) == "string" and name ~= "" then
                byName[name] = byName[name] or {}
                byName[name][key] = true
            end
        end
    end
    return byName
end

local function addArea(set, name)
    if type(name) ~= "string" or name == "" then return end
    local hit = nameMap()[name]
    if hit then for key in pairs(hit) do set[key] = true end end
end

-- The zone's biomes and the subzone's together, the way the game checks them.
-- In an instance the real zone text is the instance's own name.
function Biome.Current()
    local set = {}
    addArea(set, GetRealZoneText())
    addArea(set, GetZoneText())
    addArea(set, GetSubZoneText())
    return set
end

function Biome.Text(colored)
    local set, parts = Biome.Current(), {}
    local name = colored and Biome.Colored or Biome.Name
    for _, key in ipairs(DATA.ORDER) do
        if set[key] then parts[#parts + 1] = name(key) end
    end
    if #parts == 0 then return nil end
    return table.concat(parts, " \194\183 ")
end

-- The kinds of creatures this instance is full of, the most common first; nil
-- outside of one, in one we know nothing about, and when switched off.
function Biome.Kinds()
    if MM.mod.db.biomeKinds == false then return nil end
    return CREATURES.INSTANCES[select(8, GetInstanceInfo())]
end

-- Everything an effect can ask for right here: biomes and kinds.
function Biome.Here()
    local set = Biome.Current()
    for _, kind in ipairs(Biome.Kinds() or {}) do set[kind] = true end
    return set
end

-- What an item's effects ask for: biomes, kinds, or nil. Kinds count only where
-- Biome.Kinds knows some: elsewhere gear against Undead is gear like any other.
-- Attack power or spell damage against a kind is a plain stat, read from the
-- item itself. Biome.waiting: an item had no data yet, so look again when it does.
local ofItem = {}
Biome.waiting = false

local function statKinds(link, into)
    local ok, stats = pcall(C_Item.GetItemStats, link)
    if not (ok and type(stats) == "table") then return false end
    for key in pairs(stats) do
        local kind = type(key) == "string" and key:match("_VS_(%u+)_SHORT$")
        if kind then into[kind:lower()] = true end
    end
    return true
end

function Biome.Of(id, link)
    if not Biome.Kinds() then return DATA.ITEMS[id] end
    local cached = ofItem[link or id]
    if cached ~= nil then return cached or nil end
    local set, keys = {}, {}
    for _, key in ipairs(CREATURES.ITEMS[id] or {}) do set[key] = true end
    -- an item the client has not loaded yet has no stats: ask again next time
    local known = C_Item.IsItemDataCachedByID(id)
        and (not C_Item.IsEquippableItem(id) or (link and statKinds(link, set)))
    for _, key in ipairs(DATA.ITEMS[id] or {}) do keys[#keys + 1] = key end
    for _, key in ipairs(CREATURES.ORDER) do
        if set[key] then keys[#keys + 1] = key end
    end
    if known then ofItem[link or id] = #keys > 0 and keys or false else Biome.waiting = true end
    return #keys > 0 and keys or nil
end

function Biome.OfWorn(slot)
    local id = GetInventoryItemID("player", slot)
    return id and Biome.Of(id, GetInventoryItemLink("player", slot))
end

-- The two halves of a list that hold right here: biomes, kinds.
function Biome.Split(keys, here)
    local isKind, places, kinds = {}, {}, {}
    for _, kind in ipairs(CREATURES.ORDER) do isKind[kind] = true end
    for _, key in ipairs(keys) do
        if here[key] then
            local list = isKind[key] and kinds or places
            list[#list + 1] = key
        end
    end
    return places, kinds
end

-- The keys of a list as one text, and whether one of them is here.
function Biome.Names(keys)
    local named = {}
    for _, key in ipairs(keys) do named[#named + 1] = Biome.Name(key) end
    return table.concat(named, ", ")
end

function Biome.IsHere(keys, here)
    for _, key in ipairs(keys) do
        if here[key] then return true end
    end
    return false
end

-- The worn sets whose bonus names a biome: { id, worn, need, biomes, slot },
-- slot being the first worn piece. The bonus counts from `need` pieces on.
local function addSets(out, sets)
    for id, set in pairs(sets) do
        local pieces = {}
        for _, item in ipairs(set.items) do pieces[item] = true end
        local worn, first = 0, nil
        for slot = 1, 19 do
            local item = GetInventoryItemID("player", slot)
            if item and pieces[item] then
                worn = worn + 1
                first = first or slot
            end
        end
        if worn > 0 then
            out[#out + 1] = { id = id, worn = worn, need = set.need, biomes = set.biomes, slot = first }
        end
    end
end

function Biome.Sets()
    local out = {}
    addSets(out, DATA.SETS)
    if Biome.Kinds() then addSets(out, CREATURES.SETS) end
    table.sort(out, function(a, b) return a.id < b.id end)
    return out
end

function Biome.SetName(set)
    local name = C_Item.GetItemSetInfo(set.id)
    if type(name) == "string" and name ~= "" then return name end
    return GetInventoryItemLink("player", set.slot) or ("#" .. set.id)
end

-- Worn first, then the bags, each item once per place it sits.
function Biome.Gear()
    local out = {}
    for slot = 1, 19 do
        local id = GetInventoryItemID("player", slot)
        local keys = Biome.OfWorn(slot)
        if keys then
            out[#out + 1] = { id = id, link = GetInventoryItemLink("player", slot), worn = true, keys = keys }
        end
    end
    for bag = 0, (NUM_BAG_SLOTS or 4) + 1 do
        for slot = 1, C_Container.GetContainerNumSlots(bag) or 0 do
            local info = C_Container.GetContainerItemInfo(bag, slot)
            local keys = info and Biome.Of(info.itemID, info.hyperlink)
            if keys then
                out[#out + 1] = { id = info.itemID, link = info.hyperlink, worn = false, keys = keys }
            end
        end
    end
    return out
end

-- The hover card: where you are, then every piece that names a biome, green
-- where it works right here. The heading line wears the biome colours; the
-- gear column keeps green / grey, which says "works here", not which biome.
function Biome.ShowTooltip(owner)
    local here, kinds = Biome.Here(), Biome.Kinds()
    GameTooltip:SetOwner(owner, "ANCHOR_BOTTOM")
    GameTooltip:SetText(L["Biome"])
    GameTooltip:AddLine(Biome.Text(true) or L["No biome here"], 1, 1, 1, true)
    if kinds then GameTooltip:AddLine(L["Creatures here: %s"]:format(Biome.Names(kinds)), 0.9, 0.7, 0.6, true) end
    GameTooltip:AddLine(" ")
    local gear, sets = Biome.Gear(), Biome.Sets()
    if #gear == 0 and #sets == 0 then
        GameTooltip:AddLine(kinds and L["None of your gear names a biome or a kind of creature."]
            or L["None of your gear names a biome."], 0.6, 0.6, 0.6, true)
    else
        GameTooltip:AddLine(kinds and L["Gear for biomes and creatures"] or L["Gear with biome effects"], 1, 0.82, 0)
        for _, g in ipairs(gear) do
            local biomes = g.keys
            local icon = C_Item.GetItemIconByID(g.id)
            local item = g.link or C_Item.GetItemNameByID(g.id) or ("#" .. g.id)
            local left = (icon and ("|T" .. icon .. ":14|t ") or "") .. item
            if not g.worn then left = left .. "  |cff888888" .. L["in your bags"] .. "|r" end
            local r, gg, b = 0.6, 0.6, 0.6
            if Biome.IsHere(biomes, here) then r, gg, b = 0.3, 1, 0.3 end
            GameTooltip:AddDoubleLine(left, Biome.Names(biomes), 1, 1, 1, r, gg, b)
        end
        for _, set in ipairs(sets) do
            local r, gg, b = 0.6, 0.6, 0.6
            if set.worn >= set.need and Biome.IsHere(set.biomes, here) then r, gg, b = 0.3, 1, 0.3 end
            GameTooltip:AddDoubleLine(("%s  |cff888888%d/%d|r"):format(Biome.SetName(set), math.min(set.worn, set.need), set.need),
                Biome.Names(set.biomes), 1, 1, 1, r, gg, b)
        end
    end
    GameTooltip:Show()
end
