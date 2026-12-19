# Empyrion API Mapping

**Quelle:** Offizielle Modding-API-Doku (Doxygen-HTML, `[WIP] 2021-06-14`,
`...\Content\Extras\Modding Doc`) + Mod-Quellcode.
Die Doku beschreibt die **neue API** (`Eleon.Modding.IMod`/`IModApi`); die
**Legacy-`ModInterface`/`ModGameAPI`** (Dedi) funktioniert weiterhin.

**Doku-Regel:** Veraltete Doku gilt als Fehler — die Doku muss immer aktuell
gehalten werden ([README.md](README.md) §Doku-Regeln).

## 1. Überblick

- Der Mod implementiert **neue API** (`IMod`) **und Legacy-`ModInterface`** (Dedi)
  parallel: `EmpyrionScripting.cs:30`
  (`public sealed partial class EmpyrionScripting : ModInterface, IMod, IDisposable`)
- `ModTargets: PfServer, Dedi, Client` (`EmpyrionScripting_Info.yaml`) —
  ohne `ModTarget` wird das Mod nicht geladen!
- **Ticks:** 20 Ticks = 1 Realzeit-Sekunde (`IApplication.GameTicks`)
- **`ModConsts`:** `InvalidEntityId = -1`, `ItemBaseId = 4096` (ID ≥ 4096 = Item)

## 2. Lifecycle-Mapping

| API | Mod-Implementierung | Hinweis |
|---|---|---|
| `IMod.Init(IModApi)` | `Init` (EmpyrionScripting.cs:91) | speichert `ModApi`, registriert Events |
| `IMod.Shutdown()` | `Shutdown` (EmpyrionScripting.cs:359) | vor Prozessende |
| `IDisposable.Dispose` | `Dispose` (EmpyrionScripting.cs:1100-1103) | |
| `IApplication.Update`/`FixedUpdate` | ⚠️ **nicht genutzt** — stattdessen Legacy `Game_Update` (EmpyrionScripting.cs:1061-1082) | **Empfehlung:** migrieren (PfServer/Client), Legacy für Dedi behalten |
| Legacy `ModInterface.Game_Start` | `Game_Start` (EmpyrionScripting.cs:545) | Dedi, via `DediLegacyModBase : EmpyrionModBase` (L39) |
| Legacy `ModInterface.Game_Event(CmdId, ...)` | `Game_Event` (EmpyrionScripting.cs:1094-1098) | Dedi: CmdId-System |
| Legacy `ModInterface.Game_Exit` | `Game_Exit` (EmpyrionScripting.cs:1041-1059) | Events detach, Skripte stoppen |
| `IApplication.OnPlayfieldLoaded/Unloading` | `PlayfieldScriptData` (AddEntity:58-65 / RemoveEntity:51-56) | + EventStore pro Entity |
| `IPlayfield.OnEntityLoaded/Unloaded` | `PlayfieldScriptData` + `EventStore` | |

## 3. Data-Model-Mapping (DataWrapper ↔ API)

| Mod-Wrapper (Zeilen) | API-Typ | Abgleich |
|---|---|---|
| `ScriptRootData` (196) | Script-Root-Objekt | ✔ |
| `EntityData` (147) | `IEntity` | ✔ WeakReference + null-sicher; `IsProxy` default true (L58) |
| `StructureData` (162) | `IStructure` | ⚠ `GetAllCustomDeviceNames` pro Lauf — Performance §2.1 |
| `BlockData` (187) | `IBlock` | ✔ Get/Set, Damage, Texture/Color pro Face; Shape/Rotation nur bei `IsElevated \|\| !IsDamaged` (L89-92) |
| `ContainerData` (19) | `IContainer` | ✔ `GetContent`, `VolumeCapacity`, `DecayFactor` (API hat keine Count/Lock-Methoden — Locking via `IPlayfield`) |
| `PlayerData` (156) | `IPlayer` | ✔ Vitals, Bag/Toolbar; Teleport (L87-100) + Dedi-Fallback (L117-155) |
| `SignalData` (25) | `SenderSignal` | ✔ State-Cache pro Instanz (L23) |
| `SignalEvent`/`Elevated` (16/17) | `SignalChanged` | ✔ nicht-privilegiert vs. privilegiert (LimitedPlayerData vs. PlayerData) |
| `TeleporterData` (39) | `ITeleporter`/`TeleporterData` | ✔ Format `DeviceName@Target:Playfield[@SolarSystem][#Origin]` |
| `StructureTank` (41) | `IStructureTank` | ✔ `AllowedItems` aus Config; `AddContent` ist `[Network]` |
| `ItemTokenAccess` (28) | `ItemStack` (id, ammo) | ✔ TokenId = ItemId + Ammo × 100000 |
| `EventStore` (45) | `SignalChanged` | ✔ begrenzt (`MaxStoredEventsPerSignal`), Dispose unsubscribes |
| `PlayfieldData` (87) | `IPlayfield`/Descendants | ✔ `GetTerrainHeightAt` (L81), Spieler als `LimitedPlayerData` |

## 4. Prozess-spezifische Hinweise (aus API-Doku)

| Funktion | Client | PfServer | Dedi |
|---|---|---|---|
| `IApplication.GetBlockAndItemMapping()` | ✔ | ✔ | ✖ |
| `SendChatMessage` (vollständig) | nur lokal | ✔ | ✔ |
| `IApplication.GameEntered` | ✔ | ✔ | ✖ (→ `Event_Player_Connected`) |
| `IModApi.ClientPlayfield` | ✔ | – | – |

**Kernentscheidung des Mods:** Statt `GetBlockAndItemMapping()` (auf Dedi
nicht verfügbar) eigener **EcfParser** mit Name↔ID-Mappings (Spieleconfig +
binäre Mapping-Dateien) → **funktioniert in allen drei Prozessen**.
✔ (`ConfigEcfAccess.cs:38-117`)

## 5. Container-Locking

- **API-Regel:** Vor Container-Zugriff immer
  `IPlayfield.LockStructureDevice(structureId, pos, true, callback)`;
  auf Client ist das eine Netzwerk-Anfrage (Callback kann synchron kommen)
- **Mod:**
  - `DeviceLock.cs` (84): harte Locks mit 10 s Timeout
  - `WeakDeviceLock.cs` (41): `IsStructureDeviceLocked`-State-Check (kein Warten)
  - Throttling: `DeviceLockOnlyAllowedEveryXCycles` (`PlayfieldScriptData`)
  - Elevated-Scripts: `DeviceLockAllowed => true` (`ScriptSaveGameRootData.cs:36`)
- **Check:** Alle `GetContent`/`SetContent`-Pfade in `ConveyorHelpers` laufen
  über Locks (verifiziert: `CreateWeakDeviceLock` in `ConveyorHelpers.cs:1229, 1350`) ✔

## 6. Netzwerk-Methoden (`[Network]`)

Siehe Performance §3 — Wichtigstes:
**`IBlock.SetTextures`/`SetColors` = 1 Paket pro Face.**

## 7. Events

| System | Nutzung |
|---|---|
| `IModApi.GameEvent` (neu, bis 5 Argumente) | verfügbar, Mod kann subscriben |
| Legacy `Game_Event(CmdId, seqNr, data)` + `Game_Request` | **genutzt** für Dedi (Teleport: `Request_Entity_Teleport`, Player-Infos) |
| `IStructure.SignalChanged` | **genutzt** → EventStore → `signalevents`/`stopwatch`-Helper |

## 8. Wichtige API-Fakten (Referenz)

- 20 Ticks = 1 s
- `EntityType`: Player=1, BA=2, CV=3, SV=4, HV=5, AstRes=6, AstVoxel=7, …, Proxy=26
- `ApplicationMode`: SinglePlayer, Client, DedicatedServer, PlayfieldServer
- `DeviceTypeName`: AmmoCntr, Container, Fridge, HarvestCntr, LCD, Light, Portal, Teleporter
- **Keine Device-Interfaces** für Conveyor/Reactor → nur via `IBlock`/`GetDevice`/
  Signale (die `ConveyorHelpers` des Mods arbeiten genau so)
- `IStructure.GetAllCustomDeviceNames()` ist **teuer** → Performance §2.1
- `IContainer.GetContent()` liefert nur nicht-leere Slots
- `IContainer.SetContent(List<ItemStack>)` ist ungeprüft — „use responsibly"
- `IContainer.AddItems`/`RemoveItems` geben die Anzahl der **nicht**
  gepassten/entfernten Items zurück
- Mod-Info: `<ModName>_Info.yaml` neben der DLL

## 9. Abweichungen von der Doku / Empfehlungen

| # | Abweichung | Empfehlung |
|---|---|---|
| 1 | Legacy `Game_Update` statt `IApplication.Update`/`FixedUpdate` | Migrieren (PfServer/Client), Legacy für Dedi behalten |
| 2 | `GetAllCustomDeviceNames` pro Skriptlauf | Zentraler Cache (Performance §2.1) |
| 3 | Texture-Updates pro Face | Batchen/Limitieren (Performance §3) |
| 4 | – | `AddItems`/`RemoveItems`-Rückgabewerte auswerten (in `ConveyorHelpers` prüfen) |
