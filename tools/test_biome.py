#!/usr/bin/env python3
"""Run Modules/Minimap/Biome.lua against a stand-in client: which biomes a place has.

    python3 tools/test_biome.py        (needs: pip install lupa)

The area names below are the client's (AreaTable, 1.60.1.71619). A place is
zone text, subzone text and the map id of GetInstanceInfo.
"""
import os, sys
from lupa import lua51

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NAMES = {
    139: "Eastern Plaguelands", 2017: "Stratholme", 33: "Stranglethorn Vale", 1977: "Zul'Gurub", 35: "Booty Bay",
    1: "Dun Morogh", 721: "Gnomeregan", 440: "Tanaris", 1176: "Zul'Farrak", 976: "Gadgetzan", 618: "Winterspring",
    2255: "Everlook", 16871: "The Barrow Deeps", 17180: "The Barrow Deeps", 17187: "Silken Hollow",
    17179: "Shimmering Cavern", 1477: "The Temple of Atal'Hakkar", 1581: "The Deadmines", 717: "The Stockade",
    1583: "Blackrock Spire", 25: "Blackrock Mountain", 46: "Burning Steppes", 51: "Searing Gorge",
    16597: "Hyjal Summit", 16805: "The Undergrove", 16587: "Southern Peaks", 616: "Mount Hyjal",
    16544: "City of Dalaran", 16560: "City of Dalaran", 16558: "Dalaran", 36: "Alterac Mountains",
    357: "Feralas", 489: "Thalanaar", 2557: "Dire Maul", 85: "Tirisfal Glades", 16611: "Ruins of Lordaeron",
}
# (zone, subzone, map id) -> the biomes the game's area groups give it
CASES = [
    ("a dungeon's name out in the world", "Eastern Plaguelands", "Stratholme", 0, "forest wasteland haunted"),
    ("the same", "Stranglethorn Vale", "Zul'Gurub", 0, "forest mountain"),
    ("the same", "Dun Morogh", "Gnomeregan", 0, "forest snowy mountain"),
    ("the same", "Tanaris", "Zul'Farrak", 1, "wasteland desert"),
    ("the same", "Alterac Mountains", "Dalaran", 0, "snowy mountain"),
    ("the same", "Tirisfal Glades", "Ruins of Lordaeron", 0, "forest wasteland haunted"),
    ("the same", "Burning Steppes", "Blackrock Mountain", 0, "wasteland mountain volcanic"),
    ("a zone of that name", "Blackrock Mountain", "", 0, "mountain volcanic city"),
    ("inside the dungeon", "Stratholme", "", 329, "wasteland haunted city"),
    ("a town adds to its zone", "Winterspring", "Everlook", 1, "forest snowy mountain city"),
    ("the same", "Tanaris", "Gadgetzan", 1, "wasteland desert city"),
    ("the same", "Stranglethorn Vale", "Booty Bay", 0, "forest mountain city"),
    ("a raid", "The Barrow Deeps", "", 3052, "cavern"),
    ("its room of the same name", "The Barrow Deeps", "The Barrow Deeps", 3052, "haunted cavern"),
    ("another of its rooms", "The Barrow Deeps", "Silken Hollow", 3052, "marsh cavern"),
    ("a wing", "Hyjal Summit", "The Undergrove", 2981, "forest marsh mountain haunted cavern"),
    ("a subzone of an instance", "City of Dalaran", "Dalaran", 2959, "city"),
    ("known by the map, whatever it is called", "Sunken Temple", "", 109, "marsh haunted city"),
    ("the same", "Deadmines", "", 36, "cavern city"),
    ("the same", "Stormwind Stockade", "", 34, "cavern city"),
    ("the same", "Blackrock Spire", "", 229, "volcanic cavern city"),
    ("the map of a dungeon the data does not know", "Stratholme", "", 9999, "wasteland haunted city"),
    ("nowhere", "", "", 0, ""),
]

lua = lua51.LuaRuntime(unpack_returned_tuples=True)
lua.globals().areaName = lambda i: NAMES.get(int(i))
lua.execute("""
zone, sub, map, worn, asked, sun = "", "", 0, {}, 0, true
C_DateAndTime = { IsDayTime = function() return sun end }
C_Map = { GetAreaInfo = function(i) return areaName(i) end }
function GetRealZoneText() return zone end
function GetZoneText() return zone end
function GetSubZoneText() return sub end
function GetInstanceInfo() return "", "none", 0, "", 0, 0, false, map end
function GetInventoryItemID(_, slot) asked = asked + 1 return worn[slot] end
function GetInventoryItemLink(_, slot) return worn[slot] and "item:" .. worn[slot] end
attackable, foe = true, nil
function UnitExists() return foe ~= nil end
function UnitCanAttack() return attackable end
function UnitCreatureType() return "?", foe end
wipe = function(t) for k in pairs(t) do t[k] = nil end return t end
C_Item = { GetItemSetInfo = function() end, IsItemDataCachedByID = function() return true end,
           IsEquippableItem = function() return true end, GetItemStats = function() return {} end }
ns = { NAME = "VuloForeverUI", L = setmetatable({}, { __index = function(_, k) return k end }), MM = { mod = { db = {} } },
       CanRead = function(v) return v ~= 99 end }
""")
for f in ("BiomeData", "CreatureData", "Biome"):
    text = open(os.path.join(ROOT, "Modules", "Minimap", f + ".lua"), encoding="utf8").read()
    lua.eval("function(s, n) assert(loadstring(s, '@' .. n))('VuloForeverUI', ns) end")(text, f + ".lua")

failed = 0


def check(what, got, want):
    global failed
    if got != want:
        failed += 1
        print(f"  FAIL {what}: {got!r}, not {want!r}")


here = lua.eval("""function(z, s, m)
    zone, sub, map = z, s, m
    local set, out = ns.MM.Biome.Current(), {}
    for _, key in ipairs(ns.BiomeData.ORDER) do if set[key] then out[#out + 1] = key end end
    return table.concat(out, " ")
end""")
for what, z, s, m, want in CASES:
    check(f"{what} ({z} / {s or '-'} / {m})", here(z, s, m), want)

# what Here() adds for an instance must not leak into what Current() says
here("Stratholme", "", 329)
lua.execute("ns.MM.Biome.Here()")
check("kinds stay out of the biomes", lua.eval("ns.MM.Biome.Current().undead == nil"), True)
check("the line", (here("Winterspring", "Everlook", 1), lua.eval("ns.MM.Biome.Text(false)"))[1],
      "Forest and Grassland \u00b7 Snowy \u00b7 Mountainous \u00b7 Strongholds and Cities")
check("no line", (here("", "", 0), lua.eval("ns.MM.Biome.Text(false)"))[1], None)


# the enemy targeted last: 3 demon, 7 humanoid, 8 critter, 99 stands for a secret
def foe(kind, attackable=True):
    lua.globals().foe, lua.globals().attackable = kind, attackable
    return lua.eval("ns.MM.Biome.NoteEnemy()")


def kinds():
    return lua.eval("table.concat(ns.MM.Biome.Kinds() or {}, ' ')")


here("Winterspring", "", 1)
check("no enemy yet", kinds(), "")
check("a friendly demon", (foe(3, False), kinds()), (False, ""))
check("a demon", (foe(3), kinds()), (True, "demon"))
check("another demon is nothing new", foe(3), False)
check("the target gone", (foe(None), kinds()), (False, "demon"))
check("a critter", (foe(8), kinds()), (False, "demon"))
check("a secret kind", (foe(99), kinds()), (False, "demon"))
check("gear against it counts", lua.eval("ns.MM.Biome.IsHere(ns.MM.Biome.Of(278969), ns.MM.Biome.Here())"), True)
here("Winterspring", "Everlook", 1)
check("a subzone keeps it", kinds(), "demon")
check("another kind", (foe(7), kinds()), (True, "humanoid"))
here("Tanaris", "", 1)
check("another zone forgets it", kinds(), "")
here("Stratholme", "", 329)
check("an instance keeps its own", (foe(6), kinds()), (True, "undead humanoid"))
check("and takes one more", (foe(3), kinds()), (True, "undead humanoid demon"))
check("the table is left alone", lua.eval("#ns.CreatureData.INSTANCES[329]"), 2)
lua.execute("ns.MM.mod.db.biomeKinds = false")
check("switched off", kinds(), "")
lua.execute("ns.MM.mod.db.biomeKinds = nil")
here("", "", 0)
kinds()

# the looks: one word per biome, symbols off the sheets in the order of the data
def looks(look, size=11, px=1.0):
    return lua.eval("function(l, s, p) return ns.MM.Biome.Text(false, l, s, p) end")(look, size, px)


def mark(col, row, side, cell=32):
    x, y, all_ = col * cell, row * cell, cell * 4
    return (f"|TInterface\\AddOns\\VuloForeverUI\\Media\\Masks\\biomes{cell}:{side}:{side}:0:0:{all_}:{all_}"
            f":{x}:{x + cell}:{y}:{y + cell}|t")


here("Tanaris", "Gadgetzan", 1)     # wasteland 3rd, desert 6th, city 10th
check("short names", looks("short"), "Wastes \u00b7 Desert \u00b7 City")
check("symbols and short names", looks("symbolsShort"),
      f"{mark(2, 0, 16)} Wastes   {mark(1, 1, 16)} Desert   {mark(1, 2, 16)} City")
check("only symbols", looks("symbols"), f"{mark(2, 0, 21)} {mark(1, 1, 21)} {mark(1, 2, 21)}")
check("the large sheet on many pixels", looks("symbols", 11, 0.5),
      f"{mark(2, 0, 21, 64)} {mark(1, 1, 21, 64)} {mark(1, 2, 21, 64)}")
check("an unknown look is the full names", looks("nonsense"), "Wasteland \u00b7 Desert \u00b7 Strongholds and Cities")
check("a coloured short name", lua.eval("ns.MM.Biome.Text(true, 'short')").split(" ")[0], "|cffc9a26bWastes|r")
here("", "", 0)
check("no symbols nowhere", looks("symbols"), None)
check("every biome has a short name", lua.eval("""(function() for _, k in ipairs(ns.BiomeData.ORDER) do
    if ns.MM.Biome.Short(k) == k then return k end end end)()"""), None)

# the word in front
here("Tanaris", "Gadgetzan", 1)
check("the caption", lua.eval("ns.MM.Biome.Text(false, 'short', 11, 1, true)"),
      "|cffa0a0a0Biome|r  Wastes \u00b7 Desert \u00b7 City")

# the target: ten units wide per letter; a secret is a table here, so whatever
# joins, compares or measures it goes wrong
lua.execute("""
target, SECRET = nil, setmetatable({}, { __concat = error, __len = error, __lt = error })
local kinds = { "Beast", "Dragonkin", "Demon", "Elemental", "Giant", "Undead", "Humanoid", "Critter", "Mechanical" }
C_CreatureInfo = { GetCreatureTypeInfo = function(i) return kinds[i] and { id = i, name = kinds[i] } end }
function UnitExists() return target ~= nil end
function UnitCreatureType() if target ~= "unknown" then return target end end
local function text()
    local fs = { shown = true }
    function fs:SetText(s) self.s = s end
    function fs:GetStringWidth()
        assert(type(self.s) == "string", "measured a secret")
        return #self.s:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "") * 10
    end
    function fs:SetShown(on) assert(type(on) == "boolean") self.shown = on end
    function fs:GetFont() return "face", 11, "OUTLINE" end
    function fs:GetFontObject() end
    function fs:SetFont(face, size, flags) self.font = face .. size .. flags end
    function fs:ClearAllPoints() self.at = nil end
    function fs:SetPoint(_, _, _, x) self.at = x end
    return fs
end
box = { text = text(), CreateFontString = text }
function show(t) target = t ns.MM.Biome.ShowTarget(box) return box.target and box.target.s end
""")
lua.execute("ns.MM.Biome.SetUpTarget(box, false)")
check("switched off nothing is made", lua.eval("box.target == nil and box.targetWidth == nil and show('Undead') == nil"), True)
lua.execute("target = nil ns.MM.Biome.SetUpTarget(box, true)")
check("room for the widest kind", lua.eval("box.targetWidth"), 14 + 60 + 4 + 100)
check("where the two texts begin", lua.eval("box.targetCaption.at .. ' ' .. box.target.at"), "-164 -100")
check("the font of the line", lua.eval("box.target.font"), "face11OUTLINE")
check("no target", lua.eval("box.target.s"), "-")
check("a target", lua.eval("show('Undead')"), "Undead")
check("a secret one is only shown", lua.eval("show(SECRET) == SECRET"), True)
check("the room stays as it was", lua.eval("box.targetWidth"), 178)
check("a target without a kind", lua.eval("show('unknown')"), "-")
lua.execute("ns.MM.Biome.SetUpTarget(box, false)")
check("switched off again", lua.eval("box.targetWidth == nil and not box.target.shown and not box.targetCaption.shown"), True)

# standing still costs no memory
here("Winterspring", "Everlook", 1)
grown = lua.eval("""function()
    ns.MM.Biome.Text(true); collectgarbage(); collectgarbage("stop")
    local before = collectgarbage("count")
    for _ = 1, 1000 do ns.MM.Biome.Text(true) end
    local after = collectgarbage("count"); collectgarbage("restart")
    return after - before
end""")()
check("memory per 1000 looks at the same place is under 1 KB", grown < 1, True)

# sets: counted in one walk over the slots, the first worn piece names the slot
lua.execute("worn = { [1] = 271214, [5] = 271207, [7] = 286978, [8] = 286979 }; map = 0; asked = 0")
check("a worn set", lua.eval("""(function() local s = ns.MM.Biome.Sets()
    return #s .. ":" .. s[1].id .. " " .. s[1].worn .. "/" .. s[1].need .. " slot " .. s[1].slot end)()"""), "1:2133 4/4 slot 1")
check("slots asked for all sets, at most", lua.eval("asked") <= 19, True)
check("a lowercase biome in a set bonus", lua.eval("ns.BiomeData.SETS[2136] and ns.BiomeData.SETS[2136].need"), 5)
check("a lowercase biome on an item", lua.eval("ns.BiomeData.ITEMS[286982] and ns.BiomeData.ITEMS[286982][1]"), "marsh")


# day and night: part of what is here, not of the line, and never both
for sun, now, other in ((True, "day", "night"), (False, "night", "day")):
    lua.globals().sun = sun
    check(f"{now} is here", lua.eval(f"ns.MM.Biome.Here().{now}"), True)
    check(f"{other} is not", lua.eval(f"ns.MM.Biome.Here().{other}"), None)
check("night stays out of the biomes", lua.eval("ns.MM.Biome.Current().night"), None)
check("gear for the night", lua.eval("table.concat(ns.MM.Biome.Of(278203), ' ')"), "night")
check("gear for the day", lua.eval("table.concat(ns.MM.Biome.Of(278545), ' ')"), "day")
# one set, a bonus against humanoids from 2 pieces and one at night from 3
lua.execute("worn = { [16] = 18202, [17] = 18203, [10] = 18204 }; map = 34")
check("a set with two such bonuses", lua.eval("""(function() local out = {}
    for _, s in ipairs(ns.MM.Biome.Sets()) do out[#out + 1] = s.id .. ":" .. s.worn .. "/" .. s.need .. " " .. s.biomes[1] end
    return table.concat(out, ", ") end)()"""), "261:3/2 humanoid, 261:3/3 night")

print(f"test_biome: {len(CASES) + 51} checks, {failed} failed")
sys.exit(1 if failed else 0)
