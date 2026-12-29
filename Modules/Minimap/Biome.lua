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
-- A NAME IS NOT A PLACE. The ground before a dungeon's door is often called like
-- the dungeon and has none of its biomes, so a zone's name counts for zones and
-- a subzone's only inside the zone it belongs to (HOMES). A dungeon, raid or
-- battleground goes by its map id (INSTANCES), whatever its name reads.
--
-- DAY AND NIGHT are keys beside the biomes too ("doubled at Night"): not part of
-- the readout, but of what is "here" (Biome.Here).
--
-- CREATURES work the same way: gear can be stronger against Undead or Demons.
-- Inside an instance the client hides what kind a creature is, so the kinds a
-- place is full of come from a table by its map id (CreatureData.lua). They
-- are keys beside the biomes: what is "here" is biomes and kinds together.
-- The enemy you targeted last adds its kind, wherever the client lets us read it.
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
            day       = L["Day"],
            night     = L["Night"],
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

-- One word per biome, for a line that stays short.
local SHORT

function Biome.Short(key)
    if not SHORT then
        SHORT = {
            forest    = L["Forest"],
            marsh     = L["Swamp"],
            wasteland = L["Wastes"],
            snowy     = L["Snow"],
            mountain  = L["Mountains"],
            desert    = L["Desert"],
            haunted   = L["Haunts"],
            volcanic  = L["Volcano"],
            cavern    = L["Cave"],
            city      = L["City"],
        }
    end
    return SHORT[key] or Biome.Name(key)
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
    day       = "ffe9a0",   -- pale sun
    night     = "8f9fe8",   -- moonlit blue
}

local SEPARATOR = " \194\183 "
local CAPTION = "|cffa0a0a0%s|r"      -- the grey words "Biome" and "Target"

local function tinted(key, name)
    local hex = COLORS[key]
    return hex and "|cff" .. hex .. name .. "|r" or name
end

function Biome.Colored(key) return tinted(key, Biome.Name(key)) end

-- How the line reads (the setting biomeLook). `symbol` is the height of the
-- round symbol against the text size; nil means the look has none.
local LOOKS = {
    names        = { name = Biome.Name },
    short        = { name = Biome.Short },
    symbolsNames = { name = Biome.Name, symbol = 1.45 },
    symbolsShort = { name = Biome.Short, symbol = 1.45 },
    symbols      = { symbol = 1.9 },
}

-- In the client's own units, whole ones: a texture inside a text takes no
-- fractions. 0 for a look without symbols.
function Biome.SymbolSize(look, size)
    local symbol = LOOKS[look] and LOOKS[look].symbol
    return symbol and math.floor(size * symbol + 0.5) or 0
end

-- The symbols lie on two sheets (tools/gen_biomeicons.py), four by four cells
-- in the order of DATA.ORDER. The large one from where the small one would have
-- to be stretched. `px`: one screen pixel in the units of `side`.
local ART = "Interface\\AddOns\\" .. ns.NAME .. "\\Media\\Masks\\biomes"

local function symbol(key, side, px)
    local cell = side / (px or 1) > 32 and 64 or 32
    for i, k in ipairs(DATA.ORDER) do
        if k == key then
            local x, y = (i - 1) % 4 * cell, math.floor((i - 1) / 4) * cell
            return ("|T%s%d:%d:%d:0:0:%d:%d:%d:%d:%d:%d|t"):format(ART, cell, side, side,
                cell * 4, cell * 4, x, x + cell, y, y + cell)
        end
    end
    return ""
end

-- zones: zone name -> { biome = true }. Forever has twin area records under one
-- name (two Desolaces, two Blasted Lands); the name joins them, as it should.
-- parts: subzone name -> { [the zone it is in] = { biome = true } }
local zones, parts

local function areaName(id)
    local name = C_Map.GetAreaInfo(id)
    return type(name) == "string" and name ~= "" and name or nil
end

local function learn()
    zones, parts = {}, {}
    for key, ids in pairs(DATA.AREAS) do
        for _, id in ipairs(ids) do
            local name, home = areaName(id), DATA.HOMES[id]
            if name then
                local into, at = zones, name
                if home then
                    parts[name] = parts[name] or {}
                    into, at = parts[name], home
                end
                into[at] = into[at] or {}
                into[at][key] = true
            end
        end
    end
end

local function add(set, more)
    if more then for key in pairs(more) do set[key] = true end end
end

local function read(real, zone, sub, map)
    if not zones then learn() end
    local set = {}
    local instance = DATA.INSTANCES[map]
    if instance then
        for key, ids in pairs(DATA.AREAS) do
            for _, id in ipairs(ids) do
                if id == instance then set[key] = true end
            end
        end
    else
        add(set, zones[real])
        add(set, zones[zone])
    end
    local inside = instance and areaName(instance)
    for home, more in pairs(parts[sub] or {}) do
        local name = areaName(home)
        if name and (name == real or name == zone or name == inside) then add(set, more) end
    end
    return set
end

-- The zone's biomes and the subzone's together, the way the game checks them.
-- Asked every second, answered from memory until the place changes. The table
-- is that memory: read it, never write to it.
local place = {}

function Biome.Current()
    local real, zone, sub = GetRealZoneText() or "", GetZoneText() or "", GetSubZoneText() or ""
    local map = select(8, GetInstanceInfo()) or 0
    if not place.set or real ~= place.real or zone ~= place.zone or sub ~= place.sub or map ~= place.map then
        place = { real = real, zone = zone, sub = sub, map = map, set = read(real, zone, sub, map) }
    end
    return place.set
end

-- The line itself, nil where there is no biome. look: a key of LOOKS, "names"
-- when it is none; size and px only matter to a look with symbols; caption: the
-- word "Biome" in front. The last answer is kept for as long as nothing asked
-- for changes.
local line = {}

function Biome.Text(colored, look, size, px, caption)
    local set = Biome.Current()
    if line.set ~= set or line.colored ~= colored or line.look ~= look or line.size ~= size or line.px ~= px
        or line.caption ~= caption then
        local how, side = LOOKS[look] or LOOKS.names, Biome.SymbolSize(look, size or 12)
        local words = {}
        for _, key in ipairs(DATA.ORDER) do
            if set[key] then
                local name = how.name and how.name(key)
                if name and colored then name = tinted(key, name) end
                if how.symbol then name = symbol(key, side, px) .. (name and " " .. name or "") end
                words[#words + 1] = name
            end
        end
        -- a symbol already sets one biome apart from the next: no dot needed
        local between = not how.symbol and SEPARATOR or how.name and "   " or " "
        local front = caption and CAPTION:format(L["Biome"]) .. "  " or ""
        line = { set = set, colored = colored, look = look, size = size, px = px, caption = caption,
                 text = #words > 0 and front .. table.concat(words, between) or nil }
    end
    return line.text
end

-- What kind of creature the target is, beside the biomes in the same box.
--
-- Inside an instance the client may hand out the kind as a secret: it can be
-- shown, not read, and a text that shows one has no width we could ask for. So
-- it is a text of its own, nothing is anchored to it, and the room for it is as
-- wide as the widest kind there is. That also keeps the biomes where they are
-- when the target changes.
local TARGET_GAP, WORD_GAP = 14, 4
local KINDS = 9        -- Beast to Mechanical; beyond are "Not specified" and pets

-- After the box's own text has its font. box.targetWidth: the room it takes, or nil.
function Biome.SetUpTarget(box, on)
    box.targetWidth = nil
    if not box.target and not on then return end
    if not box.target then
        box.targetCaption = box:CreateFontString(nil, "OVERLAY")
        box.target = box:CreateFontString(nil, "OVERLAY")
    end
    local caption, target = box.targetCaption, box.target
    caption:SetShown(on)
    target:SetShown(on)
    if not on then return end
    local face, size, flags = box.text:GetFont()
    local object = box.text:GetFontObject()       -- carries the shadow, if there is one
    for _, fs in ipairs({ caption, target }) do
        if object then fs:SetFontObject(object) end
        fs:SetFont(face, size, flags)
    end
    local widest = 0
    for id = 1, KINDS do
        local info = C_CreatureInfo.GetCreatureTypeInfo(id)
        if info then
            caption:SetText(info.name)
            widest = math.max(widest, caption:GetStringWidth())
        end
    end
    caption:SetText(CAPTION:format(L["Target"]))
    local word = caption:GetStringWidth() + WORD_GAP
    box.targetWidth = TARGET_GAP + word + widest
    caption:ClearAllPoints()
    caption:SetPoint("LEFT", box, "RIGHT", -word - widest, 0)
    target:ClearAllPoints()
    target:SetPoint("LEFT", box, "RIGHT", -widest, 0)
    Biome.ShowTarget(box)
end

function Biome.ShowTarget(box)
    if not (box and box.targetWidth) then return end
    local kind
    if UnitExists("target") then kind = UnitCreatureType("target") end
    if type(kind) == "nil" then kind = "-" end      -- the one question a secret answers
    box.target:SetText(kind)
end

function Biome.Time()
    return C_DateAndTime.IsDayTime() and "day" or "night"
end

-- The kind of the last enemy targeted, kept without a target too: gear can only
-- be changed between two fights, and that is when the target is gone. Another
-- kind of enemy replaces it, another zone forgets it.
local ENEMY = { "beast", "dragonkin", "demon", "elemental", "giant", "undead", "humanoid", [9] = "mechanical" }
local enemy = {}       -- kind, real, map: what and where; base, list: the answer of Biome.Kinds

-- After a change of target. True when what counts here may have changed.
function Biome.NoteEnemy()
    if not (UnitExists("target") and UnitCanAttack("player", "target")) then return false end
    local _, id = UnitCreatureType("target")
    -- inside an instance the kind may be a secret: then only the table counts
    if type(id) ~= "number" or not ns.CanRead(id) then return false end
    local kind = ENEMY[id]
    if not kind then return false end          -- a critter says nothing
    Biome.Current()
    if enemy.kind == kind and enemy.real == place.real and enemy.map == place.map then return false end
    enemy = { kind = kind, real = place.real, map = place.map }
    return true
end

-- The kinds of creatures that count here: those this instance is full of, the
-- most common first, then the last enemy's. nil when there are none and when
-- switched off.
function Biome.Kinds()
    if MM.mod.db.biomeKinds == false then return nil end
    local base = CREATURES.INSTANCES[select(8, GetInstanceInfo())]
    if not enemy.kind then return base end
    Biome.Current()
    if enemy.real ~= place.real or enemy.map ~= place.map then
        enemy = {}
        return base
    end
    if not enemy.list or enemy.base ~= base then
        local list, known = {}, false
        for i, kind in ipairs(base or {}) do
            list[i] = kind
            known = known or kind == enemy.kind
        end
        if not known then list[#list + 1] = enemy.kind end
        enemy.base, enemy.list = base, list
    end
    return enemy.list
end

-- Everything an effect can ask for right here and now: biomes, kinds, day or night.
function Biome.Here()
    local set = { [Biome.Time()] = true }
    add(set, Biome.Current())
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
-- slot being the first worn piece. The bonus counts from `need` pieces on. A set
-- with one bonus for a kind and one for the night is in there twice.
local wornAt = {}     -- item id -> the first slot it is worn in, filled by Biome.Sets

local function addSets(out, sets)
    for id, set in pairs(sets) do
        local worn, first = 0, nil
        for _, item in ipairs(set.items) do
            local slot = wornAt[item]
            if slot then
                worn = worn + 1
                if not first or slot < first then first = slot end
            end
        end
        if worn > 0 then
            out[#out + 1] = { id = id, worn = worn, need = set.need, biomes = set.biomes, slot = first }
        end
    end
end

function Biome.Sets()
    local out = {}
    wipe(wornAt)
    for slot = 19, 1, -1 do
        local item = GetInventoryItemID("player", slot)
        if item then wornAt[item] = slot end
    end
    addSets(out, DATA.SETS)
    if Biome.Kinds() then addSets(out, CREATURES.SETS) end
    table.sort(out, function(a, b)
        if a.id ~= b.id then return a.id < b.id end
        return a.need < b.need
    end)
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
    -- symbols in the line: the heading says which one is which
    local look = Biome.SymbolSize(MM.mod.db.biomeLook, 1) > 0 and "symbolsNames" or "names"
    GameTooltip:AddLine((Biome.Text(true, look, 12, ns:Pixel(owner, 1)) or L["No biome here"]) .. SEPARATOR .. Biome.Colored(Biome.Time()), 1, 1, 1, true)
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
