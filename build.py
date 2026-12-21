#!/usr/bin/env python3
"""Baut Efferdland.mpackage aus src/*.lua.

Aufruf: python3 build.py
Danach VERSION und EL_MUDLET_VERSION in EL_mudlib (sys/player/gmcp.h)
gleich halten, sonst aktualisiert Mudlet das Paket nicht.
"""
import pathlib
import zipfile
from xml.sax.saxutils import escape

ROOT = pathlib.Path(__file__).resolve().parent
NAME = "Efferdland"
VERSION = (ROOT / "VERSION").read_text().strip()


def script(name, code):
    return (
        '      <Script isActive="yes" isFolder="no">\n'
        f"        <name>{escape(name)}</name>\n"
        "        <packageName></packageName>\n"
        f"        <script>{escape(code)}</script>\n"
        "        <eventHandlerList />\n"
        "      </Script>\n"
    )


def main():
    parts = sorted((ROOT / "src").glob("*.lua"))
    body = "".join(script(p.stem, p.read_text(encoding="utf-8")) for p in parts)
    xml = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        "<!DOCTYPE MudletPackage>\n"
        '<MudletPackage version="1.001">\n'
        "  <ScriptPackage>\n"
        '    <ScriptGroup isActive="yes" isFolder="yes">\n'
        f"      <name>{NAME}</name>\n"
        "      <packageName></packageName>\n"
        "      <script></script>\n"
        "      <eventHandlerList />\n"
        f"{body}"
        "    </ScriptGroup>\n"
        "  </ScriptPackage>\n"
        "</MudletPackage>\n"
    )
    config = (
        f'mpackage = "{NAME}"\n'
        'author = "Efferdland"\n'
        'title = "Efferdland (frueher AnderLand)"\n'
        'description = "Oberflaeche fuer Efferdland: Balken, Karte, Ebenen-Reiter"\n'
        f'version = "{VERSION}"\n'
    )
    out = ROOT / f"{NAME}.mpackage"
    # feste Zeitstempel, damit gleiche Quellen ein gleiches Paket ergeben
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        for fname, data in (("config.lua", config), (f"{NAME}.xml", xml)):
            info = zipfile.ZipInfo(fname, date_time=(2026, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            z.writestr(info, data)
    print(f"{out.name} gebaut, Version {VERSION}, {len(parts)} Skripte")


if __name__ == "__main__":
    main()
