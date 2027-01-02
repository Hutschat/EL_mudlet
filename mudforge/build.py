#!/usr/bin/env python3
"""Baut das MudForge-Paket und das serverseitige GMCP-Angebot."""

import hashlib
import json
import pathlib
import re
import zipfile

ROOT = pathlib.Path(__file__).resolve().parent
NAME = "Efferdland"
PLUGIN_ID = "efferdland"
DESCRIPTION = "Status, Knopfleiste und Ebenen fuer Efferdland"


def widget_id(name):
    """Kennung, die MudForge dem Fenster `name` dieses Plugins gibt."""
    number = 0
    for letter in f"{PLUGIN_ID}-{name}":
        number = (number * 31 + ord(letter)) & 0xFFFFFFFF
    if number >= 1 << 31:
        number = (1 << 32) - number
    return f"plugin-widget-{number:x}"


def layout():
    """Anordnung wie im Mudlet-Paket, in Kacheln eines Fensters mit 1600 x 814.

    Das Format ist nicht dokumentiert, Vorbild ist das Paket von StickMUD.
    """
    def tile(name, cell, column, order, wide, high, x, y, w, h, shown=True):
        return {
            "id": name, "x": x, "y": y, "width": w, "height": h,
            "isVisible": shown, "userHidden": not shown, "zIndex": 1,
            "tile": {"cell": cell, "column": column, "order": order,
                     "colShare": wide, "rowShare": high},
        }

    return {
        "widgetPositions": [
            tile(widget_id("status"), "left-top", 0, 0, 0.68, 0.06, 0, 0, 1086, 48),
            tile("terminal", "left-top", 0, 1, 0.68, 0.88, 0, 52, 1086, 710),
            tile(widget_id("knoepfe"), "left-bottom", 0, 2, 0.68, 0.06, 0, 766, 1086, 48),
            tile("map", "right-top", 1, 0, 0.32, 0.6, 1090, 0, 510, 486),
            tile(widget_id("ebenen"), "right-bottom", 1, 1, 0.32, 0.4, 1090, 490, 510, 324),
            # MudForges eigene Fenster, das Paket zeigt dasselbe
            tile("status", "left-bottom", 0, 3, 0.68, 0.06, 60, 60, 350, 100, False),
            tile("chat", "right-bottom", 1, 2, 0.32, 0.3, 60, 60, 350, 300, False),
            tile("group", "right-bottom", 1, 3, 0.32, 0.3, 60, 60, 350, 300, False),
        ],
        "mobileWidgetPositions": [], "widgetSettings": {}, "layoutPresets": [],
    }


def plugin_script():
    """efferdland.lua mit der eingesetzten Seite der Fenster."""
    script = (ROOT / "efferdland.lua").read_text(encoding="utf-8")
    page = (ROOT / "seite.html").read_text(encoding="utf-8")
    if "]==]" in page or script.count('"@SEITE@"') != 1:
        raise SystemExit("seite.html laesst sich nicht in efferdland.lua einsetzen.")
    return script.replace('"@SEITE@"', f"[==[{page}]==]")


def main():
    version = (ROOT / "VERSION").read_text(encoding="utf-8").strip()
    if not re.fullmatch(r"\d+\.\d+\.\d+", version):
        raise SystemExit("VERSION muss aus drei durch Punkte getrennten Zahlen bestehen.")

    script = plugin_script()
    if not re.search(r'^\s*version\s*=\s*"' + re.escape(version) + r'"\s*,', script, re.M):
        raise SystemExit("Die Plugin-Version in efferdland.lua stimmt nicht mit VERSION ueberein.")

    package = {
        "formatVersion": 1,
        "packageId": "pkg:efferdland",
        "name": NAME,
        "version": version,
        "description": DESCRIPTION,
        "author": NAME,
        "homepage": "https://www.efferdland.de",
        "contents": ["plugins", "layout", "settings"],
        "plugins": [PLUGIN_ID],
    }
    manifest = [{
        "id": PLUGIN_ID,
        "name": NAME,
        "version": version,
        "author": NAME,
        "description": DESCRIPTION,
        "files": [],
    }]
    entries = {
        "package.json": json.dumps(package, ensure_ascii=False, indent=2) + "\n",
        "plugins/manifest.json": json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        f"plugins/{PLUGIN_ID}.lua": script,
        "layout.json": json.dumps(layout(), indent=2) + "\n",
        # Anordnung an die Fenstergroesse anpassen
        "settings.json": json.dumps(
            {"appSettings": {"dynamicWidgetLayout": True}}, indent=2) + "\n",
    }
    path = ROOT / f"{NAME}.mfp"
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as bundle:
        for name, text in sorted(entries.items()):
            info = zipfile.ZipInfo(name, (2026, 1, 1, 0, 0, 0))
            info.compress_type = zipfile.ZIP_DEFLATED
            bundle.writestr(info, text.encode("utf-8"))

    offer = {
        "client": "MudForge",
        "name": NAME,
        "version": version,
        "url": f"https://raw.githubusercontent.com/Efferdland/EL_clients/"
               f"paket-mudforge-v{version}/mudforge/{NAME}.mfp",
        "sha256": hashlib.sha256(path.read_bytes()).hexdigest(),
        "description": DESCRIPTION,
    }
    (ROOT / "offer.json").write_text(
        json.dumps(offer, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(f"{path.name} gebaut, Version {version}, SHA-256 {offer['sha256']}")


if __name__ == "__main__":
    main()
