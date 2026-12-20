<div align="center">

# HKMultiplayer

**Cooperative multiplayer for Hollow Knight `1.5.68.11808` (Unity `2020.2.2f1`), ported from upstream `v0.60.1`.**

![Version](https://img.shields.io/badge/version-0.60.1-7fb2ff?style=flat-square)
![Hollow Knight](https://img.shields.io/badge/Hollow%20Knight-1.5.68.11808-e8ecf3?style=flat-square)
![Unity](https://img.shields.io/badge/Unity-2020.2.2f1-57b3ff?style=flat-square)
![Platform](https://img.shields.io/badge/platform-Windows-2f5fb3?style=flat-square)
![License](https://img.shields.io/badge/license-MIT-7ddc8f?style=flat-square)

[Install](#install) · [Connect](#connect) · [Features](#features) · [Build](#build) · [Migration Notes](MIGRATION_1.5.68.md)

<br>

<img src="docs/media/coop-hornet.gif" alt="Two players fighting Hornet in co-op" width="900">

</div>

---

## About This Fork

This fork brings **`HKMultiplayer v0.60.1`** to **Hollow Knight `1.5.68.11808`** on Windows while keeping the upstream `1.5.12620` code intact on `main`.

- **Modding API v77 port** — full `0.60.1` feature set adapted for Unity `2020.2.2f1` and `1.5.68.11808` assemblies.
- **Audited stability & performance fixes** — incorporates reviewed improvements from [`DarthAmk97/HKMultiplayerMOD`](https://github.com/DarthAmk97/HKMultiplayerMOD) (`4230948`, `3c3b3e9`, adapted `bfadcb9` arena detection, and `9620069` menu fix).
- **Safe update guard** — upstream auto-updates are disabled so `1.5.68.11808` installs are never overwritten with `1.5.12620` builds.
- **Verified boot & network suite** — `0` errors on compilation, `81/81` game reflection links matched at boot, and all `tests/NetTests` checks passing. *(Live multi-PC playtesting on `1.5.68.11808` is still pending.)*

See [MIGRATION_1.5.68.md](MIGRATION_1.5.68.md) for the full commit audit, API adaptations, and technical notes.

---

## Install

> Every player must install the **exact same build** on **Hollow Knight `1.5.68.11808` (Windows)**.

1. Close Hollow Knight and extract **`HKMultiplayer-0.60.1.zip`**.
2. Run **`HKMultiplayer Setup.exe`**, select your Hollow Knight `1.5.68.11808` folder, and click **Install**.
3. Launch the game and open **Multiplayer** from the main menu.

<sub>CLI option: `"HKMultiplayer Setup.exe" /install "D:\Games\Hollow Knight DLC"`. Original files are backed up to `<game>\HKMultiplayer-backup\` for clean removal via **Uninstall**.</sub>

---

## Connect

Host from **Multiplayer › Host a world** and share the **game code** (`ABCD-EFGH`). All traffic is end-to-end encrypted (X25519 + HKDF-SHA256 + ChaCha20-Poly1305) with no external game servers.

| Method | Best For | Setup |
| --- | --- | --- |
| **LAN** | Same home network | Connect with host's local IP + port `26950` + code |
| **Virtual LAN** | Friends over the internet *(recommended)* | Join **Radmin VPN**, **ZeroTier**, or **Tailscale**, then use host's virtual IP |
| **Direct IP** | Public internet without VPN | Host forwards **UDP port `26950`** on their router |
| **Steam P2P** | Genuine Steam copies only | Uses legacy `SteamNetworking` P2P lobbies/invites *(unavailable on Steam-emulated installs)* |

---

## Features

- **Up to 8 players** *(4 recommended; 5–8 experimental)* with dedicated co-op worlds saved on the host.
- **Full game & all 4 DLCs** — main story, Hidden Dreams, The Grimm Troupe, Lifeblood, and Godmaster (Pantheons & Hall of Gods together).
- **Synchronized combat & world** — shared enemies, bosses, levers, doors, breakables, NPC quests, dreams, and cutscenes.
- **Individual progression** — separate inventories, health, soul, geo, charms, benches, and shared shades.
- **Co-op quality of life** — hold Focus to revive downed teammates, partner HUD & map pins, friendly duels, quick messages, chat, and cloak colors.
- **CustomKnight skins** — drop skin folders into `Mods/HKMultiplayer/Skins/` and partners download them automatically in the background.

---

## Build

Requires **Hollow Knight `1.5.68.11808`**, **.NET 8 SDK**, and **Git Bash** (Windows).

```bash
bash tools/setup-dev.sh "D:/Games/Hollow Knight DLC"   # Build Modding API v77 & populate lib/
dotnet build src/HKMultiplayer/HKMultiplayer.csproj -c Release
dotnet run --project tests/NetTests                    # Network, crypto & session tests
bash tools/package.sh                                  # Build out/package/HKMultiplayer-0.60.1.zip
```

---

## Credits & License

- Original mod by **[Yesid-Robayo/HKMultiplayerMOD](https://github.com/Yesid-Robayo/HKMultiplayerMOD)** (MIT).
- `1.5.68.11808` Modding API port & audited fixes from **[DarthAmk97/HKMultiplayerMOD](https://github.com/DarthAmk97/HKMultiplayerMOD)**.
- Built on **[Hollow Knight Modding API](https://github.com/hk-modding/api)** (MIT), MonoMod, PlayMaker, BouncyCastle, and Newtonsoft.Json (see [THIRD_PARTY_NOTICES.txt](THIRD_PARTY_NOTICES.txt)).
- *Hollow Knight* belongs to **Team Cherry**. Unofficial fan project, released under the **[MIT License](LICENSE)** — use at your own risk and back up your saves.
