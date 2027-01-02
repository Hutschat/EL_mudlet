#!/usr/bin/env python3
"""Baut efferdland.tin aus el.tin (Webclient) und eigen.tin."""

import pathlib

ROOT = pathlib.Path(__file__).resolve().parent
VERBINDEN = "#session {Efferdland} efferdland.de 31415"


def main():
    version = (ROOT / "VERSION").read_text(encoding="utf-8").strip()
    web = (ROOT / "el.tin").read_text(encoding="utf-8").rstrip()
    eigen = (ROOT / "eigen.tin").read_text(encoding="utf-8").strip()
    if not web.endswith(VERBINDEN):
        raise SystemExit(f"el.tin endet nicht mit: {VERBINDEN}")
    web = web[:-len(VERBINDEN)].rstrip()

    # elupdate prüft die erste und die letzte Zeile, also nicht ändern
    text = "\n".join([
        "#NOP efferdland.tin Anfang",
        "#NOP Erzeugt von build.py, hier nichts ändern.",
        f"#VARIABLE {{el_version}} {{{version}}}",
        "",
        web,
        "",
        eigen,
        "",
        "#NOP efferdland.tin Ende",
        "",
    ])
    if text.count("{") != text.count("}"):
        raise SystemExit("Klammern { } gehen nicht auf.")
    (ROOT / "efferdland.tin").write_text(text, encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
