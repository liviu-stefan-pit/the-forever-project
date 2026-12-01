"""Build content/flight-paths/*.csv from client tables and QuestieDB.

  py -3 -I -X utf8 pipeline/flight_paths.py --tables <dir> --questie <combined foreverNpcDB.lua>

<dir> holds TaxiNodes, TaxiPath, UiMap and UiMapAssignment as CSV from one client build
(https://wago.tools/db2/TaxiNodes/csv?build=1.60.1.71139). See content/flight-paths/README.md.
"""
import argparse
import csv
import re
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "content" / "flight-paths"
FACTION = {1: "Alliance", 2: "Horde", 3: "Neutral"}
CONTINENT = {0: "Eastern Kingdoms", 1: "Kalimdor"}
AZEROTH_MAPS = {947, 1414, 1415, 1463, 1464}  # world and continent maps
# Nodes in the client that players cannot use: no faction flag and no flights.
PLACEHOLDERS = {3205, 3274, 3275}
DRUID = {62, 63}
# Positions overlap several zone maps; pick the one the player is on.
ZONE = {
    2: "Stormwind City", 6: "Ironforge", 10: "Silverpine Forest", 11: "Undercity", 22: "Thunder Bluff",
    23: "Orgrimmar", 49: "Moonglade", 69: "Moonglade", 62: "Moonglade", 63: "Moonglade",
    559: "Mount Hyjal", 3242: "Mount Hyjal", 3205: "Dun Morogh", 3203: "Riverglades", 3274: "Riverglades",
    3275: "Riverglades", 3276: "Riverglades",
}
SUFFIX = {
    "Arathi": "Arathi Highlands", "Hillsbrad": "Hillsbrad Foothills", "Stranglethorn": "Stranglethorn Vale",
    "Redridge": "Redridge Mountains",
}
NPC_SUB = re.compile(r"(Gryphon|Hippogryph|Flight|Wind Rider) Master$|Bat Handler$")
NEW = {559, 3242, 3203, 3276} | PLACEHOLDERS
NOTES = {
    559: "QuestieDB lists Fayran Elthas (npc 41861) at 68.71, 46.80; 2.7 points off the node, so not assigned.",
    3242: "No NPC recorded in QuestieDB.",
    3205: "Placeholder: no faction flag, no flights.",
    3274: "Placeholder: no faction flag, no flights (Horde mount set).",
    3275: "Placeholder: no faction flag, no flights (Alliance mount set).",
    62: "One way out; free.",
    63: "One way out; free.",
}


def rows(path):
    with open(path, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def write(name, header, data):
    with open(OUT / name, "w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(header)
        w.writerows(data)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tables", type=Path, required=True)
    ap.add_argument("--questie", type=Path, required=True)
    a = ap.parse_args()
    nodes = {int(r["ID"]): r for r in rows(a.tables / "TaxiNodes.csv")}
    paths = rows(a.tables / "TaxiPath.csv")
    maps = {int(r["ID"]): r["Name_lang"] for r in rows(a.tables / "UiMap.csv")}
    regions = rows(a.tables / "UiMapAssignment.csv")

    def place(nid):
        r = nodes[nid]
        px, py = float(r["Pos_0"]), float(r["Pos_1"])
        suffix = r["Name_lang"].rsplit(", ", 1)[-1]
        want = ZONE.get(nid) or SUFFIX.get(suffix, suffix)
        hits = []
        for g in regions:
            uid = int(g["UiMapID"])
            if g["MapID"] != r["ContinentID"] or uid in AZEROTH_MAPS or maps.get(uid) != want:
                continue
            x0, y0, x1, y1 = (float(g[f"Region_{i}"]) for i in (0, 1, 3, 4))
            if x0 <= px <= x1 and y0 <= py <= y1:
                hits.append((want, uid, round((y1 - py) / (y1 - y0) * 100, 1), round((x1 - px) / (x1 - x0) * 100, 1)))
        if len(hits) != 1:
            raise SystemExit(f"node {nid} {r['Name_lang']}: {len(hits)} zone maps match {want!r}")
        return hits[0]

    npcs = []
    for line in open(a.questie, encoding="utf-8"):
        m = re.match(r"npc\[(\d+)\]=\{(['\"])(.+?)\2,.*?\{\[(\d+)\]=\{\{([\d.]+),([\d.]+)\}", line)
        sub = re.search(r"'(A|H|AH)','([^']*)'", line)
        if m and sub and NPC_SUB.search(sub[2]):
            npcs.append((int(m[1]), m[3], float(m[5]), float(m[6]), sub[1], int(m[4])))

    # QuestieDB keys spawns by AreaTable id; the client map assignment holds both ids.
    area = {int(g["UiMapID"]): int(g["AreaID"]) for g in regions if int(g["AreaID"])}

    real = {i for i, r in nodes.items()
            if int(r["Flags"]) & 3 and int(r["ContinentID"]) in CONTINENT and not r["Name_lang"].startswith("zz")
            and any(int(p["FromTaxiNode"]) == i for p in paths) and not 84 <= i <= 87}
    flights = []
    for p in paths:
        f, t = int(p["FromTaxiNode"]), int(p["ToTaxiNode"])
        if f in real and t in real:
            flights.append((f, t, int(p["Cost"])))
    flights.sort()
    back = {(f, t) for f, t, _ in flights}

    out, taken = [], set()
    for i in sorted(real | PLACEHOLDERS, key=lambda n: (int(nodes[n]["ContinentID"]), place(n)[0], n)):
        r = nodes[i]
        zone, uid, x, y = place(i)
        fac = FACTION.get(int(r["Flags"]) & 3, "")
        want = {"Alliance": "A", "Horde": "H", "Neutral": "AH"}.get(fac)
        near = [n for n in npcs if n[5] == area.get(uid) and (n[4] == want or i in DRUID)
                and abs(n[2] - x) < 1 and abs(n[3] - y) < 1]
        near.sort(key=lambda n: abs(n[2] - x) + abs(n[3] - y))
        npc = near[0] if near else None
        if npc:
            if npc[0] in taken:
                raise SystemExit(f"npc {npc[0]} matched twice")
            taken.add(npc[0])
        usable = i in real
        to = [t for f, t, _ in flights if f == i]
        out.append([
            i, r["Name_lang"], zone, uid, CONTINENT[int(r["ContinentID"])], fac, x, y,
            *(npc[:4] if npc else ("", "", "", "")),
            "druid" if i in DRUID else "", "true" if i in NEW else "false",
            "usable" if usable else "placeholder", len(to), ";".join(map(str, to)),
            "true" if usable and npc and i not in DRUID else "false", NOTES.get(i, ""),
        ])
    write("flight_masters.csv",
          ["node_id", "name", "zone", "ui_map_id", "continent", "faction", "node_x", "node_y", "npc_id", "npc_name",
           "npc_x", "npc_y", "class_only", "new_in_forever", "status", "flight_count", "flies_to", "verified", "notes"],
          out)
    write("flight_connections.csv",
          ["from_id", "from_name", "to_id", "to_name", "faction", "cost_copper", "one_way"],
          [(f, nodes[f]["Name_lang"], t, nodes[t]["Name_lang"],
            FACTION[int(nodes[f]["Flags"]) & int(nodes[t]["Flags"]) & 3], c,
            "false" if (t, f) in back else "true") for f, t, c in flights])
    print(f"{len(real)} usable flight masters, {len(out) - len(real)} placeholders, {len(flights)} direct flights")


if __name__ == "__main__":
    main()
