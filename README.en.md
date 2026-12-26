<p align="center">
  <img src="logo/EL_Logo_512x512.png" width="256" alt="Efferdland logo: a sailing ship in front of a castle and a lighthouse">
</p>

# Efferdland – Mudlet package

[Deutsch](README.md) · **English**

**Efferdland** (formerly **AnderLand**) is a German-language fantasy MUD: a text-based online role-playing game where you explore a large world together with other players, solve quests, join guilds and go on adventures. This repository holds the official package for the MUD client [Mudlet](https://www.mudlet.org).

## How to connect

| | |
|---|---|
| Website | https://www.efferdland.de |
| Server | `efferdland.de` |
| Telnet port | `31415` |
| TLS port (encrypted) | `31416` |
| Discord | https://discord.gg/8YE3bb6Kz |
| Contact | mudgott@gmail.com |

In Mudlet, create a new profile with server `efferdland.de` and port `31415` (or `31416` with "Secure"). The game takes care of the rest.

## What the package gives you

On your first login with Mudlet the package installs itself and keeps itself up to date:

- **Gauges** for hit points, spell points and poison
- **A map** that draws itself as you walk. Mittwelt and up to ten rooms around your race's starting point are mapped from the start; the rest grows with your character's mapping skill. The whole world is one connected map; guilds hang directly off their entrance.
- **A channel window** with one tab per channel, so no conversation scrolls away in the game text
- **Your own arrangement**: the buttons above the map swap map and channels or pop either one out into its own window. Mudlet remembers your choice.
- **Room types** as on the in-game EL_Karte: k tavern (yellow), l shop (green), p post office (blue), g guild (red), h house (grey), a transport landing (teal). Upper case = seer gate (for seers).
- **Speedwalk**: double-click a room on the map and your character walks there

Already have your own interface? Type `gui aus` in the game to remove the package, `gui an` brings it back. `autokarte aus` turns off automatic mapping.

## What else Efferdland offers

- Configurable ANSI colours
- An in-game map for charting the world
- Discord bridge: one of the game's channels is mirrored to Discord
- Intermud 2 and 3: chat with players of other MUDs
- GMCP and TLS encryption

Please note: the game itself is in German.

## For developers

Package layout, building new versions and regenerating the newbie map: see [ENTWICKLUNG.md](ENTWICKLUNG.md) (German).

Licence: MIT, see [LICENSE](LICENSE).
