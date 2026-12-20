# HKMultiplayer 0.60.1 — Hollow Knight DLC (`1.5.68.11808`) Migration Guide

This branch (`hk-1.5.68.11808-0.60.1`) builds **HKMultiplayer `0.60.1`** for **Hollow Knight `1.5.68.11808` (Unity `2020.2.2f1`)** with audited fixes from `DarthAmk97/HKMultiplayerMOD`.

- **Base upstream commit:** `09e8ae3` (`main`, `v0.60.1`) — preserved untouched for rollback (`1.5.12620`).
- **Stage 1 (Option 1 fixes):** `12d8381` (verified compiling on `1.5.12620` before migrating).
- **Stage 2 (1.5.68.11808 migration):** `5785fd3`.
- **Stage 3 (reflection link fixes found in live boot):** `06f957a`.

---

## 1. Audited Commits from `DarthAmk97/HKMultiplayerMOD`

| Commit | Change | Status in `0.60.1` | Action Taken |
| --- | --- | --- | --- |
| `4230948` | `IsStalled(playerId)` checking `SilenceReported` in `PickController` | Missing | **Ported** — hands enemy/boss control off stalled peers immediately. |
| `4230948` | `BossCalmWait = 12f` when `!currentOutside && CalmFsmOf(enemy) >= 0` | Missing | **Ported** — avoids cutting long boss attacks mid-attack. Kept upstream `BossSwitchInterval = 8f`. |
| `4230948` | `LinkedResolved = health == null` in `Track()` | Missing | **Ported** — skips pointless linked-object scans on projectiles. |
| `4230948` | Pooled spawn caps (`MaxPooledPuppetSpawnsPerPrefab = 16`, `MaxVisualSpawnsPerFrame = 12`) | Missing | **Ported** — prevents bursts/pool exhaustion after network hiccups or 4–8p fights. |
| `3c3b3e9` | `CouldRunEffect` filter + `SetParent { parent.Value: null }` in `RegisterFsm` | Missing | **Ported (adapted)** — eliminates useless reliable `EnemySound` sends on self-`SetPosition` / self-events; updated for `0.60.1`'s `SetPolygonCollider`. |
| `3c3b3e9` | Same-frame duplicate guard (`LastSentFrame` / `LastSentState`) in `OnFsmState` | Missing | **Ported**. |
| `3c3b3e9` | `SceneLoads.Version` + `sceneCount` cache invalidation & scratch lists in `Resolve`/`FindScenePath` | Missing | **Ported** — removes per-second full-scene `Transform` rescans on cache miss. |
| `3c3b3e9` | Forward `StringBuilder.Append` with reusable `Chain` list in `ScenePaths.Hash` | Missing | **Ported** — identical FNV-1a output, removes O(n²) `Insert(0, ...)`. |
| `bfadcb9` | Global `On.PersistentBoolItem.Start/SaveState` suppression for arena enemies | Superseded by `0.60.1` `KeepArenaRestartable` / `ArenaDeathsPending` | **Not copied raw** — `0.60.1` preserves saving deaths once an arena is won. |
| `bfadcb9` | Expanded arena detection (`sendKilledTo`, `sendKilledToObject`, ancestor `Battle Control`) + unwon semi-persistent load guard | Partial gap in `0.60.1` | **Adapted & ported** — added `FindArena(HealthManager)` used by `KeepArenaRestartable` & `AddEnemy`, plus targeted `On.PersistentBoolItem.Start` guard only while `ArenaUnwon(arena)`. |
| `9620069` | Filter `MenuOptionHorizontal` template to exact `typeof(MenuOptionHorizontal)` | Missing | **Ported** — prevents clicking mod options from changing game language on `1.5.68`. |

---

## 2. Hollow Knight `1.5.68.11808` (Unity `2020.2.2f1`) Compatibility Changes

- **Modding API:** Replaced `modding-api/` with the `1.5.68.11808` **Modding API v77** (`PrePatcher` + `Assembly-CSharp`) from `darthamk97/hk-1.5.68.11808`, using `override/mscorlib.{dll,xml}` from `hk-modding/api` `1.5.78.11833-77`.
- **Project references (`HKMultiplayer.csproj`):** Switched `com.rlabrecque.steamworks.net.dll` to `Assembly-CSharp-firstpass.dll` and removed Unity 6-only `TeamCherry.*` / `MMHOOK_TeamCherry.*`.
- **Unity 2020.2 & localization:** Replaced `TeamCherry.Localization` with `Language`, `FindObjectsByType` with `FindObjectsOfType`, `Rigidbody2D.linearVelocity` / `linearDamping` with `velocity` / `drag`, and `GetComponentInParent<T>(true)` with `UnityCompat.GetComponentInParentCompat<T>(true)` across 36 source files.
- **New `Util/UnityCompat.cs`:** Provides `SendHeroInPosition`, `StartInvulnerable` (`Invulnerable(float)` coroutine), `GetComponentInParentCompat`, and `IsQuitting` / `InstallQuitToMenuHook()` (wrapping `On.QuitToMenu.Start` to replace `QuitToMenu.IsQuitting`).
- **`0.60.1`-specific API adaptations:**
  - `PantheonTogether.cs`: `On.BossSequenceDoor.Start` instead of missing `IsEnteringFromGate`.
  - `ReviveAudio.cs`: `VibrationData?` + `global::PlayVibration`; `PlayPartnerDown` made a no-op (`HeroVibrationController` does not exist in `1.5.68`).
  - `SharedCutscenes.cs`: Removed missing `CinematicPlayer.OnCameraAspectChanged` reflection link (`KeepVideoInFront` repositions directly).
  - `SceneObjectSync.cs`: `EggColliderField` lookup now includes `BindingFlags.Public` (`JellyEgg.circleCollider` is public in `1.5.68`).
  - `CoopSaves.cs`: Removed `RegisterSkippable` / `DeregisterSkippable`; save version uses `Constants.GAME_VERSION`.
  - `PauseKeepsRunning.cs`: Uses `On.GameManager.SetTimeScale_float`, `On.HeroController.Pause`/`UnPause`, and `On.TransitionPoint.OnTriggerEnter2D`/`OnTriggerStay2D` instead of missing `SetPausedState`/`TryDoTransition`.
  - `PlayerEffects.cs`: 3-argument `On.HeroAudioController.PlaySound` hook.
  - `SessionMenu.cs` / `MultiplayerMenu.cs`: Replaced `.ToHashSet()` with `new HashSet<HostOption>(...)`.
  - `TestDriver.cs`: Updated `CinematicVideoPlayer`, `Camera.allCameras`, `On.GeoControl.Disable`, and `Language.currentEntrySheets` reflection for `langfind`.
  - `SteamworksPlatform.cs`: Kept `0.60.1`'s thread-safety locks (`_sendLock`, `_receiveLock`, `_expectedLock`) and `maxMembers` lobby parameter; switched transport from `SteamNetworkingMessages` to `SteamNetworking` P2P (`SendP2PPacket` / `ReadP2PPacket` / `P2PSessionRequest_t`) with safe non-Steam fallback.
  - `UpdateCheck.cs`: Disabled automatic upstream update check so players on `1.5.68.11808` cannot accidentally overwrite their install with a `1.5.12620` release.
  - `tools/`: Updated `setup-dev.sh`, `test-cycle.sh`, `package.sh`, `make-update.py` (`mscorlib.{dll,xml}` allow-listed for v77), `Common.cs`, `Installer.cs`, `README.txt`, and `LEEME.txt` to target `1.5.68.11808` / Unity `2020.2.`.

---

## 3. Installation & Playing With Friends

### Installing (Same Package for Host & All Friends)
1. Share **`out/package/HKMultiplayer-0.60.1.zip`** with your friends (all players must use the exact same build and game version `1.5.68.11808`).
2. Close Hollow Knight, extract the zip completely, and run **`HKMultiplayer Setup.exe`**.
3. Select your Hollow Knight `1.5.68.11808` folder (e.g. `D:\Games\Hollow Knight DLC`) and click **Install**.
   - CLI equivalent:
     ```powershell
     "HKMultiplayer Setup.exe" /install "D:\Games\Hollow Knight DLC"
     ```
   - The installer verifies `1.5.68.11808`, Unity `2020.2.x`, and `SHA256SUMS.txt`, and saves originals in `<game>\HKMultiplayer-backup\`.
4. To uninstall cleanly and restore vanilla files: run **`HKMultiplayer Setup.exe`** and click **Uninstall** (or pass `/uninstall "<game folder>"`).

### Connecting on the DLC / Non-Steam Build
Because `D:\Games\Hollow Knight DLC` uses emulated Steam (`Plugins\x86_64\steam_emu.ini`), **Steam lobbies/relays will not connect real Steam friends over the internet**. Use **direct IP**:
- **Same LAN:** Host selects *Multiplayer › Host a world*, shares local IP + port (`26950`) + game code (`ABCD-EFGH`).
- **Over the internet (recommended, no port forwarding):** All players join the same virtual LAN (**Radmin VPN**, **ZeroTier**, or **Tailscale**) and connect using the host's virtual LAN IP, port `26950`, and the game code.
- **Over the internet (direct):** Host forwards **UDP port `26950`** on their router and shares their public IP, port, and code.

---

## 4. Verification Summary

### Verified
- `HKMultiplayer.csproj` Release build on `1.5.12620` (after Stage 1 fixes): **0 errors**, 28 Unity 6 deprecation warnings.
- Modding API v77 build against `D:\Games\Hollow Knight DLC` (`tools/setup-dev.sh`): **succeeded**.
- `HKMultiplayer.csproj` Release build on `1.5.68.11808`: **0 warnings, 0 errors**.
- `tests/NetTests` simulated network/crypto/session/outage/desync/ownership/lobby suite: **all tests passed (`TODAS LAS PRUEBAS PASARON`)**.
- Distributable package (`tools/package.sh`): `out/package/HKMultiplayer-0.60.1.zip` (10,228 KB) built cleanly.
- Installer (`HKMultiplayer Setup.exe /install "D:\Games\Hollow Knight DLC"`): **exit code 0**, backup manifest created (`21` lines), mod DLL verified.
- Live boot test (`D:\Games\Hollow Knight DLC\hollow_knight.exe`, 25s): **did not crash**, **zero `[ERROR]` lines** in `ModLog.txt`:
  - `Modding API: 1.5.68.11808-77`
  - `HKMultiplayer : 0.60.1`
  - `Enlaces con el juego: los 81 encontrados`
  - Main menu and pause menu *Multiplayer* entries injected cleanly.

### Known Limitations & Not Yet Tested Live
- **Multi-PC live gameplay** (connecting 2+ real players, creating/joining a co-op world, player/enemy/boss sync, scene transitions, DLC/Godhome bosses, revive, pause-keeps-running, and `JellyEgg` bursting) has **not** yet been tested in-game with another player.
- **`PlayPartnerDown` controller vibration** is a no-op on `1.5.68.11808` (`HeroVibrationController` does not exist in this game version).
- **In-game auto-updater** is intentionally disabled on this build to prevent installing incompatible `1.5.12620` releases.
- **Selected skin warning in `ModLog.txt`:** Global settings carried over from `1.5.12620` referenced `Little Radiance (by HBKit)`, which is not present in the DLC install's skins folder; it safely falls back to the default knight skin.
- **`ModLog.txt` note:** `Steam disponible` logged because `steam_emu.ini` emulates a running Steam API — actual internet play should use direct IP / virtual LAN / UDP `26950`.
