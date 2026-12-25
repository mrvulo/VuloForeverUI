#!/usr/bin/env python3
"""Generate Modules/Minimap/BiomeData.lua from Forever's own game tables.

Forever has no biome API. Its biomes are area groups (AreaGroupMember): the
hidden half of a gear effect requires the player to stand in one of them
(SpellCastingRequirements.RequiredAreasID), and the visible half says so in
its tooltip ("... doubled in Snowy areas"). Some effects are checked on the
server only and carry the text alone, so both are read.

    python3 -I tools/gen_biomes.py <csv-dir>            # tables already there
    python3 -I tools/gen_biomes.py <csv-dir> --fetch    # download them first

Tables (wago.tools, product wowf, newest build): AreaGroupMember, AreaTable,
Map, SpellCastingRequirements, Spell, ItemEffect, ItemXItemEffect, ItemSet,
ItemSetSpell. A set bonus that names a biome goes into SETS with the number of
pieces it needs; its pieces say nothing on their own and are not in ITEMS.

"Doubled at Night" is no place, but asks for something of the moment in the
same way: day and night are keys beside the biomes.

tools/test_biome.py checks the result.
"""
import csv, json, os, re, sys, urllib.request, collections

csv.field_size_limit(10 ** 9)
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "Modules", "Minimap", "BiomeData.lua")
TABLES = ["AreaGroupMember", "AreaTable", "Map", "SpellCastingRequirements", "Spell", "ItemEffect", "ItemXItemEffect",
          "ItemSet", "ItemSetSpell"]

# area group -> our key, in the order the line names them. 9203 is not used by
# any requirement yet; its zones (Burning Steppes, Searing Gorge, Blackrock,
# Molten Core) and the text "doubled in Volcanic areas" make it the volcanic one.
BIOMES = [
    (9161, "forest"), (9162, "marsh"), (9163, "wasteland"), (9164, "snowy"),
    (9165, "mountain"), (9097, "desert"), (9202, "haunted"), (9203, "volcanic"),
    (9324, "cavern"), (9326, "city"),
]
WORDS = [("Forest", "forest"), ("Grassland", "forest"), ("Marsh", "marsh"), ("Swamp", "marsh"),
         ("Wasteland", "wasteland"), ("Snowy", "snowy"), ("Mountainous", "mountain"),
         ("Desert", "desert"), ("Haunted", "haunted"), ("Volcanic", "volcanic"),
         ("Cavernous", "cavern"), ("Underground", "cavern"),
         ("Strongholds?", "city"), ("Cities", "city")]
# a few texts write it small and alone: "Damage is doubled in swamps."
SMALL = re.compile(r"\bin (forest|grassland|marshe|swamp|wasteland|desert|cavern|stronghold|citie)s\b")
SMALL_KEY = {"forest": "forest", "grassland": "forest", "marshe": "marsh", "swamp": "marsh", "wasteland": "wasteland",
             "desert": "desert", "cavern": "cavern", "stronghold": "city", "citie": "city"}
TIME = re.compile(r"\b(?:at|during the) ([Dd]ay|[Nn]ight)\b")
TIMES = ["day", "night"]
# Season maps with a piece of the old world on them: nothing says which zone you
# are in but its name, so they get no entry of their own.
NO_INSTANCE = {"2832", "2853"}
PHRASE = re.compile(r"\b[Ii]n (?:a |an )?((?:[A-Z][a-z']+)(?:(?: and | or |, )(?:[A-Z][a-z']+))*)(?: (areas?))?\b")


def fetch(d):
    builds = json.load(urllib.request.urlopen("https://wago.tools/api/builds"))
    build = builds["wowf"][0]["version"]
    os.makedirs(d, exist_ok=True)
    for t in TABLES:
        url = f"https://wago.tools/db2/{t}/csv?build={build}"
        with urllib.request.urlopen(url) as r, open(os.path.join(d, t + ".csv"), "wb") as f:
            f.write(r.read())
    return build


def main():
    d = sys.argv[1]
    build = fetch(d) if "--fetch" in sys.argv else "local tables"
    rows = lambda t: csv.DictReader(open(os.path.join(d, t + ".csv"), encoding="utf8"))
    key_of = {str(g): k for g, k in BIOMES}

    areas = collections.defaultdict(list)
    for r in rows("AreaGroupMember"):
        if r["AreaGroupID"] in key_of:
            areas[key_of[r["AreaGroupID"]]].append(int(r["AreaID"]))

    by_spell = collections.defaultdict(set)
    for r in rows("SpellCastingRequirements"):
        if r["RequiredAreasID"] in key_of:
            by_spell[r["SpellID"]].add(key_of[r["RequiredAreasID"]])
    for r in rows("Spell"):
        text = (r.get("Description_lang") or "") + " " + (r.get("AuraDescription_lang") or "")
        for m in PHRASE.finditer(text):
            if m.group(2) or re.search(r"Strongholds?|Cities", m.group(1)):
                for w, k in WORDS:
                    if re.search(r"\b" + w + r"\b", m.group(1)):
                        by_spell[r["ID"]].add(k)
        for m in SMALL.finditer(text):
            by_spell[r["ID"]].add(SMALL_KEY[m.group(1)])
        for m in TIME.finditer(text):
            by_spell[r["ID"]].add(m.group(1).lower())

    # An area inside a zone counts only there: a dungeon and the ground before
    # its door carry one name. A dungeon is known by its map as well, since the
    # name inside can be the map's ("Sunken Temple") and not the area's.
    area = {r["ID"]: r for r in rows("AreaTable")}
    member = {str(i) for ids in areas.values() for i in ids}

    def zone_of(i):
        while area[i]["ParentAreaID"] != "0":
            i = area[i]["ParentAreaID"]
        return i

    homes = {int(i): int(zone_of(i)) for i in member if area[i]["ParentAreaID"] != "0"}
    instances = {}
    for r in rows("Map"):
        if r["InstanceType"] not in ("1", "2", "3") or r["ID"] in NO_INSTANCE:
            continue
        own = [r["AreaTableID"]] if r["AreaTableID"] in member else sorted(
            (i for i in member if area[i]["ContinentID"] == r["ID"] and int(i) not in homes), key=int)
        if own:
            of = lambda i: {k for k, ids in areas.items() if int(i) in ids}
            if any(of(i) != of(own[0]) for i in own):
                sys.exit(f"map {r['ID']} has zones with different biomes: {own}")
            instances[int(r["ID"])] = int(own[0])

    effects = {r["ID"]: r["SpellID"] for r in rows("ItemEffect")}
    items = collections.defaultdict(set)
    for r in rows("ItemXItemEffect"):
        sid = effects.get(r["ItemEffectID"])
        if sid in by_spell:
            items[int(r["ItemID"])] |= by_spell[sid]

    sets = {}
    for r in rows("ItemSetSpell"):
        if r["SpellID"] in by_spell:
            s = sets.setdefault(r["ItemSetID"], {"need": 99, "biomes": set(), "items": []})
            s["need"] = min(s["need"], int(r["Threshold"]))
            s["biomes"] |= by_spell[r["SpellID"]]
    for r in rows("ItemSet"):
        if r["ID"] in sets:
            sets[r["ID"]]["items"] = sorted(int(v) for k, v in r.items() if k.startswith("ItemID") and v != "0")

    order = [k for _, k in BIOMES]
    out = ["-- GENERATED by tools/gen_biomes.py from Forever's game tables (" + build + ").",
           "-- Do not edit by hand: run the generator again after a patch.",
           "--",
           "-- AREAS: biome -> area ids (AreaGroupMember). HOMES: the ones of them that are",
           "-- part of a zone -> that zone. INSTANCES: map id -> the area of that dungeon,",
           "-- raid or battleground. ITEMS: item id -> the biomes its effects name (the area",
           "-- requirement or the tooltip text), or the time of day. SETS: set id -> the",
           "-- pieces its biome bonus needs, the biomes, the pieces.",
           "local _, ns = ...",
           "",
           "ns.BiomeData = {",
           "    ORDER = { " + ", ".join(f'"{k}"' for k in order) + " },",
           "    AREAS = {"]
    for k in order:
        ids = [str(i) for i in sorted(set(areas.get(k, [])))]
        out.append(f"        {k} = {{")
        for i in range(0, len(ids), 12):
            out.append("            " + ", ".join(ids[i:i + 12]) + ",")
        out.append("        },")
    out.append("    },")
    for name, pairs in (("HOMES", homes), ("INSTANCES", instances)):
        text = [f"[{a}] = {pairs[a]}" for a in sorted(pairs)]
        out.append(f"    {name} = {{")
        for i in range(0, len(text), 6):
            out.append("        " + ", ".join(text[i:i + 6]) + ",")
        out.append("    },")
    order += TIMES
    out.append("    ITEMS = {")
    for it in sorted(items):
        ks = [k for k in order if k in items[it]]
        out.append(f"        [{it}] = {{ " + ", ".join(f'"{k}"' for k in ks) + " },")
    out.append("    },")
    out.append("    SETS = {")
    for sid in sorted(sets, key=int):
        s = sets[sid]
        ks = ", ".join(f'"{k}"' for k in order if k in s["biomes"])
        out.append(f"        [{sid}] = {{ need = {s['need']}, biomes = {{ {ks} }}, items = {{ {', '.join(map(str, s['items']))} }} }},")
    out.append("    },")
    out.append("}")
    open(OUT, "w", encoding="utf8", newline="\n").write("\n".join(out) + "\n")
    print(f"BiomeData.lua: {sum(len(set(v)) for v in areas.values())} areas, {len(homes)} of them parts of a zone, "
          f"{len(instances)} instances, {len(items)} items, {len(sets)} sets")


if __name__ == "__main__":
    main()
