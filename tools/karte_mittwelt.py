#!/usr/bin/env python3
"""Erzeugt mudlet/src/04_karte.lua (Anfaengergebiet Mittwelt) aus EL_mittwelt.

Aufruf: python3 tools/karte_mittwelt.py <Pfad zu EL_mittwelt>

Liest die Ausgaenge (AddExit/AddQuestExit) aus den Raeumen von Park,
Waeldchen, Entenweiler, Weizenfeld und Vogthaus. Raumnummern wie der Server sie in
Room.Info sendet: die ersten 7 Hexziffern des MD5 des Objektnamens.
"""
import hashlib
import pathlib
import re
import sys

BASE = "/d/mittwelt/"
AREA = "Mittwelt"
# Park hat keine Koordinaten im Namen: 4 Reihen zu 4 Raeumen, park_11
# liegt noerdlich von Waeldchen [+08-01]
PARK_POS = {f"park_{i:02d}": (5 + i % 4, 2 - i // 4, 0) for i in range(12)}

MACROS = {
    "WAELDCHEN_PARK": BASE + "park/room/park_11",
    "PARK_WAELDCHEN": BASE + "waeldchen/room/[+08-01+00:O]",
    "WAELDCHEN_ENTENWEILER": BASE + "entenweiler/room/[+07-02+00:O]",
    "ENTENWEILER__WAELDCHEN": BASE + "waeldchen/room/[+08-01+00:O]",
    "ENTENWEILER_WEIZENFELD": BASE + "weizenfeld/room/[+05-03+00:O]",
    "WEIZENFELD_ENTENWEILER": BASE + "entenweiler/room/[+05-02+00:O]",
    "ENTENWEILER_VOGTEI": BASE + "vogtei/room/[-02+01+00:O]",
    "VOGTEI_ENTENWEILER": BASE + "entenweiler/room/[-02+00+00:O]",
    "ENTENWEILER_GILDE": "/gilden/abenteurer/gilde:entenweiler",
    "WAELDCHEN_EBENE_OSTWEG": "/d/ebene/ostweg/room/ost_lichtg_1",
    "WAELDCHEN_EBENE_OLLENHYAN": "/d/ebene/ollenhayn/room/[+0+0+0]",
}

# Raeume aus EL_gilden, die in der Mittwelt stehen: (Name, Platz, Ausgaenge)
EXTRA = {
    "/gilden/abenteurer/gilde:entenweiler": (
        "Die Zweigstelle der Abenteurergilde in Entenweiler", (3, -1, 0),
        {"westen": BASE + "entenweiler/room/[+02-01+00:O]"}),
}

UML = {"ä": "ae", "ö": "oe", "ü": "ue", "ß": "ss"}

EXIT_RE = re.compile(
    r'(?:Add(?:Quest|Guarded)?Exit|NewDoor)\(\s*"([^"]+)"\s*,\s*'
    r'(?:\(\[\s*EX_DEST\s*:\s*)?'
    r'(ROOM\s*"[^"]+"|"[^"]+"|[A-Z_][A-Z0-9_]*)')
SHORT_RE = re.compile(r'SetProp\(\s*P_INT_SHORT\s*,\s*"((?:[^"\\]|\\.)*)"')
INHERIT_RE = re.compile(r'^\s*inherit\s+[^";]*"([^"]+)"', re.M)
COORD_RE = re.compile(r"\[([+-]\d+)([+-]\d+)([+-]\d+):[IO]\]")


def num(objname):
    return int(hashlib.md5(objname.encode("utf-8")).hexdigest()[:7], 16)


def ascii_dir(d):
    for k, v in UML.items():
        d = d.replace(k, v)
    return d.lower()


def resolve(dest, prefix, macros):
    dest = dest.strip()
    if dest.startswith("ROOM"):
        return prefix + re.search(r'"([^"]+)"', dest).group(1)
    if dest.startswith('"'):
        d = dest.strip('"')
        return d if d.startswith("/") else prefix + d
    return macros.get(dest)


def read_macros(root):
    macros = dict(MACROS)
    for h in root.glob("*/sys/*.h"):
        prefix = BASE + h.parts[-3] + "/room/"
        for name, path in re.findall(r'#define\s+(RAUM_\w+)\s+ROOM\s+"([^"]+)"',
                                     h.read_text(encoding="latin-1")):
            macros[name] = prefix + path
    return macros


def std_short(root, gebiet, stdname, seen=0):
    f = root / gebiet / "room" / (stdname + ".c")
    if not f.exists() or seen > 3:
        return ""
    text = f.read_text(encoding="latin-1")
    m = SHORT_RE.search(text)
    if m and m.group(1) not in ("Ein Raum", "Draussen"):
        return unescape(m.group(1))
    inh = INHERIT_RE.search(text)
    if inh:
        return std_short(root, gebiet, "std/" + pathlib.Path(inh.group(1)).name, seen + 1)
    return m.group(1) if m else ""


def vc_area(root, gebiet, macros, rooms):
    prefix = BASE + gebiet + "/room/"
    vc = (root / gebiet / "sys" / "vc.h").read_text(encoding="latin-1")
    rl = dict(re.findall(r'"(\[[^"]+\])"\s*:\s*ROOM\s*"([^"]+)"', vc))
    text = (root / gebiet / "room" / "dmaker.c").read_text(encoding="utf-8",
                                                           errors="replace")
    blocks = re.split(r'\n\s*case\s+"(\[[^"]+\])"\s*:', text)
    data = {blocks[i]: blocks[i + 1] for i in range(1, len(blocks) - 1, 2)}
    for name, std in rl.items():
        body = data.get(name, "")
        x, y, z = (int(v) for v in COORD_RE.match(name).groups())
        m = SHORT_RE.search(body)
        short = unescape(m.group(1)) if m else std_short(root, gebiet, std)
        exits = {}
        for d, dest in EXIT_RE.findall(body):
            target = resolve(dest, prefix, macros)
            if target:
                exits[ascii_dir(d)] = target
        rooms[prefix + name] = (short, (x, y, z), exits)


def park(root, macros, rooms):
    prefix = BASE + "park/room/"
    for f in sorted((root / "park" / "room").glob("park_*.c")):
        text = f.read_text(encoding="latin-1")
        m = SHORT_RE.search(text)
        exits = {}
        for d, dest in EXIT_RE.findall(text):
            target = resolve(dest, prefix, macros)
            if target:
                exits[ascii_dir(d)] = target
        rooms[prefix + f.stem] = (unescape(m.group(1)) if m else "In einem Park",
                                  PARK_POS[f.stem], exits)


def unescape(s):
    return s.replace('\\"', '"').replace("\\\\", "\\")


def lua_str(s):
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def main():
    root = pathlib.Path(sys.argv[1])
    macros = read_macros(root)
    rooms = {}
    park(root, macros, rooms)
    vc_area(root, "waeldchen", macros, rooms)
    vc_area(root, "entenweiler", macros, rooms)
    vc_area(root, "weizenfeld", macros, rooms)
    vc_area(root, "vogtei", macros, rooms)
    rooms.update(EXTRA)

    out = ["-- Erzeugt von tools/karte_mittwelt.py, nicht von Hand aendern.",
           "-- Anfaengergebiet Mittwelt: Park, Waeldchen, Entenweiler, Weizenfeld, Vogthaus.",
           "EL.karte = {",
           f"  area = {lua_str(AREA)},",
           "  rooms = {"]
    for obj in sorted(rooms):
        short, (x, y, z), exits = rooms[obj]
        ex = ", ".join(f"[{lua_str(d)}] = {num(t)}" for d, t in sorted(exits.items()))
        out.append(f"    {{ num = {num(obj)}, name = {lua_str(short)}, "
                   f"x = {x}, y = {y}, z = {z}, exits = {{ {ex} }} }}, -- {obj.removeprefix(BASE)}")
    out += ["  },", "}", ""]
    dst = pathlib.Path(__file__).resolve().parent.parent / "mudlet" / "src" / "04_karte.lua"
    dst.write_text("\n".join(out), encoding="utf-8")
    print(f"{dst.name}: {len(rooms)} Raeume, "
          f"{sum(len(r[2]) for r in rooms.values())} Ausgaenge")


if __name__ == "__main__":
    main()
