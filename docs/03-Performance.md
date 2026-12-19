# Performance

**Doku-Regel:** Veraltete Doku gilt als Fehler — die Doku muss immer aktuell
gehalten werden ([README.md](README.md) §Doku-Regeln).

## 1. Wo die Zeit hingeht

- `Game_Update` jeden Tick (20 Ticks = 1 s) → `ScriptExecQueue.Exec` → alle aktiven
  Skripte (`EmpyrionScripting.cs:1077`)
- Jeder Skriptlauf: Handlebar-Rendering / C#-Delegate / DLL-`Main` + Helper-Aufrufe
- Helfer rufen die Spiel-API direkt auf — einzelne Aufrufe sind teuer (siehe §3)

**Bestehende Gegenmaßnahmen (verifiziert):**

| Maßnahme | Ort |
|---|---|
| Throttling `UseEveryNthGameUpdateCycle` | `EmpyrionScripting.cs:1067-1069` |
| Prioritäts-Gate pro Skript (alle N Zyklen) | `ScriptExecQueue.cs:191-236` |
| Sync/Background-Time-Limiter | `ScriptExecQueue.cs:86-132` |
| Zeitkritische Skripte zuerst | `ScriptExecQueue.cs:86-132` |
| Mindest-1-s-Intervall pro Skript | `ScriptExecQueue.cs` (`LastIterationUpdate`) |
| Handlebar-Template-Cache (`LcdCompileCache`) | `EmpyrionScripting.cs:1017-1026` |
| C#-Compile-Cache (Key = Skripttext) | `EmpyrionScripting.cs:1028-1039` |
| Netzwerk-Deduplizierung (Move*) | `EntityData.cs:66-98` |

## 2. Verifizierte Hot-Paths

### 2.1 `GetAllCustomDeviceNames()` pro Skriptzyklus — größter Hebel

- **API-Doku:** „expensive — do not call every frame/update"
- Aktuell: `StructureData.cs:18` — `Lazy<string[]>`-Cache
- Problem: `StructureData` entsteht erst pro `EntityData` (`EntityData.cs:19`),
  und `EntityData` wird pro Helper-Aufruf neu erzeugt (z. B.
  `EntityAccessHelpers.cs:35, 72, 94, 116`; `CsHelper\EntityAccessHelpers.cs:12, 14`)
  → der Cache lebt nur eine Skript-Ausführung lang → **teurer Aufruf wiederholt sich
  pro Zykls, pro Entity**
- **Empfehlung (P0):** Zentraler Cache in `PlayfieldScriptData`:

```csharp
public ConcurrentDictionary<int, (string[] Names, int Tick)> DeviceNamesCache
    = new ConcurrentDictionary<int, (string[], int)>();

public string[] GetDeviceNames(IStructure s)   // TTL: 200 Ticks = 10 s
{
    if (!DeviceNamesCache.TryGetValue(s.Id, out var entry) ||
        (int)ModApi.Application.GameTicks - entry.Tick > 200)
        DeviceNamesCache[s.Id] = (s.GetAllCustomDeviceNames(), (int)ModApi.Application.GameTicks);
    return DeviceNamesCache[s.Id].Names;
}
```

### 2.2 `IContainer.GetContent()` im Conveyor-Pfad

- Aufrufstellen: `ConveyorHelpers.cs:261, 315, 443, 541` + `StructureData.cs:104`
- Jeder Aufruf: neue `List<ItemStack>`-Allokation + Container-Lese-API
- **Empfehlung (P0):** Pro-Zyklus-Cache in `PlayfieldScriptData`
  (pro Tick leeren) oder mindestens einmal pro Container pro Skriptlauf

### 2.3 `HandleMoveLostItems` bei jedem `Game_Update`

- Wird bedingungslos pro Playfield aufgerufen: `EmpyrionScripting.cs:1080-1081`
- Implementierung: `ConveyorHelpers.cs:378-484` (`ConcurrentQueue`, `TryDequeue`) —
  bereits thread-sicher
- **Empfehlung (P1):** Budget: maximal N (z. B. 10) Items pro Zyklus verarbeiten
  (der `tryCounter` existiert bereits, L380 — nur begrenzen), Rest im nächsten Zyklus

### 2.4 Signal-State

- `BlockData.cs:86` (`SignalState`): `GetSignalState` pro Property-Access
- `SignalData.cs:23`: Cache nur pro Instanz
- `EventStore` abonniert bereits `IStructure.SignalChanged` (`EventStore.cs:17`)
- **Empfehlung (P1):** Zentraler Signal-State-Cache (Structure + Signal),
  invalidiert über die bestehende `SignalChanged`-Abonnierung

### 2.5 Entity-Abfragen

- `CsHelper\EntityAccessHelpers.cs:12-14`: LINQ-`Where` über alle Entities pro
  Aufruf + `new EntityData` pro Treffer
- **Empfehlung (P2):** Name→Entity-Index in `PlayfieldScriptData`, gepflegt über
  `OnEntityLoaded`/`OnEntityUnloaded` (bereits vorhanden)

### 2.6 C#-Compilierung und Memory

- `CompileAsync<T>(...).GetAwaiter().GetResult()` (`CsCompiler.cs:312`):
  **blocking Warte**
- `InteractiveAssemblyLoader` (`CsCompiler.cs:269`): Assemblies werden
  **nie entladen** → Memory-Wachstum bei langen Sessions (neue Assembly pro
  Skript-Änderung)
- `LcdCompileCache`: **keine Größenbegrenzung**, Key = vollständiger Skripttext
- **Empfehlungen (P1):**
  1. C#-Skripte beim Datei-Ändern (Background) vorkompilieren
     (`FileSystemWatcher` existiert bereits: `SaveGamesScripts.cs:20`)
  2. `LcdCompileCache` LRU-begrenzen (z. B. 200 Einträge) + Key = Hash des Texts

### 2.7 Kleinere Punkte

| # | Änderung | Ort |
|---|---|---|
| 1 | Bar-Helper: `StringBuilder` statt `string.Concat(Enumerable.Repeat(...))` | `CustomHelpers\FormatHelpers.cs:119-124`, `CsHelper\FormatHelpers.cs:21-22` |
| 2 | `DeviceNames`: `Enum.GetNames` pro Access → Array cachen | `EntityData.cs:32` |
| 3 | `SqlDbAccess`: zwei Provider (Microsoft.Data.Sqlite + System.Data.SQLite) vereinheitlichen | `SqlDbAccess.cs` |
| 4 | `PlayfieldData`: playfield.yaml pro Instanz neu gelesen → cachen | `PlayfieldData.cs:65-76` |

## 3. Netzwerk-Kosten (aus API-Doku)

Methoden mit `[Network]` senden Pakete — nicht in engen Loops aufrufen:

| Methode | Paketkosten | Nutzung im Mod |
|---|---|---|
| `IBlock.SetTextures` / `SetColors` | **1 Paket pro Face!** | `BlockData.cs:117-129, 153-176` |
| `IStructureTank.AddContent` | pro Aufruf | `StructureTank.cs:28-32` |
| `IPlayfield.LockStructureDevice` | auf Client | `DeviceLock.cs` |
| `IPlayer.Teleport` | pro Aufruf | `PlayerData.cs:87-100` |

**Empfehlungen (P1):**
- Texturen: nur tatsächlich geänderte Faces setzen; Massenänderungen auf
  max. 1 Block pro Zyklus verteilen
- Tanks: `AddContent` nur aufrufen, wenn Delta über einem Schwellwert liegt
- Teleport: bereits dedupliziert (nur bei geändertem Ziel)

## 4. Priorisierte Übersicht

| # | Änderung | Impact | Aufwand | Priorität |
|---|---|---|---|---|
| 1 | Zentraler `GetAllCustomDeviceNames`-Cache (§2.1) | **Hoch** | gering | **P0** |
| 2 | `GetContent`-Cache pro Zyklus (§2.2) | **Hoch** | gering | **P0** |
| 3 | `HandleMoveLostItems`-Budget (§2.3) | mittel | gering | P1 |
| 4 | Signal-State-Cache + Invalidierung (§2.4) | mittel | mittel | P1 |
| 5 | C#-Vorkompilierung im Background (§2.6) | mittel (Startup) | mittel | P1 |
| 6 | `LcdCompileCache` LRU + Hash-Key (§2.6) | mittel (Memory) | gering | P1 |
| 7 | Texturen/Tanks limitieren (§3) | mittel | gering | P1 |
| 8 | Name→Entity-Index (§2.5) | niedrig-mittel | mittel | P2 |
| 9 | Kleinere Punkte (§2.7) | niedrig | gering | P2 |

## 5. Messen / Profiling

- `ScriptInfo` erfasst bereits `Count`, `LastStart`, `ExecTime`
  → erweitern: mittlere Laufzeit pro Skript + Top-10-Ausgabe im Info-LCD
- `CheckForEmergencyRestart` (`ScriptExecQueue.cs:68-84`) loggt bereits
  ThreadPool-Statistiken
- **Empfehlung:** `Stopwatch`-Profiling (nur DEBUG) für `HandleMoveLostItems`
  und die Conveyor-Helfer
