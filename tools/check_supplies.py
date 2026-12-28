#!/usr/bin/env python3
"""Check Modules/Reminder/Supplies.lua against Forever's own item tables.

    python3 -I tools/check_supplies.py <csv-dir>            # tables already there
    python3 -I tools/check_supplies.py <csv-dir> --fetch    # download them first

Every { itemID, level } has to be an item of this client with a use effect and
that required level. Then it lists the consumables nobody recommends although
their text names a stat, so a new build shows what it brought.
"""
import csv, json, os, re, sys, urllib.request, collections

csv.field_size_limit(10 ** 9)
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "Modules", "Reminder", "Supplies.lua")
TABLES = ["Item", "ItemSparse", "ItemEffect", "ItemXItemEffect", "Spell"]
STAT = re.compile(r"[Ii]ncreas\w+ .*(Strength|Agility|Intellect|Spirit|Attack Power|[Ss]pell [Dd]amage|[Hh]ealing|"
                  r"Haste|[Cc]rit)|mana (every|per) 5|become well fed", re.S)


def fetch(d):
    build = json.load(urllib.request.urlopen("https://wago.tools/api/builds"))["wowf"][0]["version"]
    os.makedirs(d, exist_ok=True)
    for t in TABLES:
        urllib.request.urlretrieve(f"https://wago.tools/db2/{t}/csv?build={build}", os.path.join(d, t + ".csv"))
    print("build", build)


def main():
    d = sys.argv[1]
    if "--fetch" in sys.argv:
        fetch(d)

    def table(name):
        with open(os.path.join(d, name + ".csv"), encoding="utf8") as f:
            return list(csv.DictReader(f))

    items = {r["ID"]: r for r in table("ItemSparse")}
    kind = {r["ID"]: r for r in table("Item")}
    effects = {r["ID"]: r for r in table("ItemEffect")}
    use = collections.defaultdict(list)
    for r in table("ItemXItemEffect"):
        e = effects.get(r["ItemEffectID"])
        if e and e["TriggerType"] == "0":
            use[r["ItemID"]].append(e["SpellID"])
    text = {r["ID"]: r["Description_lang"] for r in table("Spell")}

    lua = open(SRC, encoding="utf8").read()
    lua = re.sub(r"--[^\n]*", "", lua[lua.index("local FOOD = {"):lua.index("R.GROUP_BUFFS")])
    ours, bad = set(), 0
    for item, level in re.findall(r"\{ (\d+), (\d+)", lua):
        ours.add(item)
        if item not in items:
            why = "not an item of this client"
        elif not use[item]:
            why = "has no use effect"
        elif items[item]["RequiredLevel"] != level:
            why = f"needs level {items[item]['RequiredLevel']}, not {level}"
        else:
            continue
        bad += 1
        print(f"  FAIL {item} {items.get(item, {}).get('Display_lang', '')}: {why}")
    for item in re.findall(r"item = (\d+)", lua):
        ours.add(item)
        if item not in items or not use[item]:
            bad += 1
            print(f"  FAIL {item}: no usable item of this client")

    print("not recommended to anyone:")
    for item in sorted(items, key=int):
        k = kind.get(item)
        if k and k["ClassID"] == "0" and item not in ours:
            for spell in use[item]:
                t = text.get(spell, "")
                if STAT.search(t):
                    print(f"  {item} {items[item]['Display_lang']}: {' '.join(t.split())[:110]}")
    print(f"{len(ours)} items checked, {bad} wrong")
    return 1 if bad else 0


sys.exit(main())
