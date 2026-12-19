# Architektur

**Doku-Regel:** Veraltete Doku gilt als Fehler — die Doku muss immer aktuell
gehalten werden ([README.md](README.md) §Doku-Regeln).

## 1. Solution-Struktur

`EmpyrionScripting.sln` (VS 17, Format 12.00), 9 Projekte:

| Projekt | Pfad | Framework | Hinweis |
|---|---|---|---|
| EmpyrionScripting | `EmpyrionScripting\EmpyrionScripting.csproj` | net48 | Haupt-Mod |
| EmpyrionScripting.Interface | `EmpyrionScripting.Interface\` | net48 | Öffentliche Script-API |
| EmpyrionScripting.Examples | `EmpyrionScripting.Examples\` | net48 | Beispiel-Skripte |
| EmpyrionScripting.UnitTests | `EmpyrionScripting.UnitTests\` | net48 | Unit-Tests |
| EcfParser | `EcfParser\` | net48 | `.ecf`-Parser |
| EcfParser.UnitTests | `EcfParser.UnitTests\` | net48 | Unit-Tests |
| CsCompiler | `CsCompiler\` | net48 | Facade für C#-Scripting |
| RoslynCsCompiler | `RoslynCsCompiler\` | net48 | ILMerged Roslyn 4.1.0 |
| WpfExtractCustomIcons | `WpfExtractCustomIcons\` | WPF | Dev-Tool |

Build: `PostBuildEvent` kopiert nach `..\..\..\..\Empyrion - Galactic Survival\Mods\EmpyrionScripting`.
Abhängigkeiten liegen in `dependencies\` (Handlebars.dll, Mif.dll, ModApi.dll, UnityEngine.CoreModule.dll).

## 2. Mod-Lifecycle

Hauptklasse: `EmpyrionScripting\EmpyrionScripting.cs`

```csharp
// L30
public sealed partial class EmpyrionScripting : ModInterface, IMod, IDisposable
{
    public class DediLegacyModBase : EmpyrionModBase { } // L39 (Dedi)
}
```

Der Mod implementiert **neue API (`IMod`)** und **Legacy-API (`ModInterface` für Dedi)** parallel.

```
Game-Start
  ├─ IMod.Init(IModApi)          L91   → ModApi speichern, Events registrieren
  └─ Legacy: Game_Start(ModGameAPI) L545 (nur Dedi, via DediLegacyModBase)
  └─ OnPlayfieldLoaded           → PlayfieldScriptData pro Playfield (AddEntity L58-65)

Jeder Tick (20 Ticks = 1 Sekunde):
  Game_Update (legacy, L1061-1082)
    ├─ Throttling: UseEveryNthGameUpdateCycle (L1067-1069)
    ├─ Auto-Restart nach >120 s Inaktivität (L1073)
    ├─ ScriptExecQueue.Exec(...) (L1077)
    └─ ConveyorHelpers.HandleMoveLostItems(PF) (L1080-1081)

Legacy Dedi-Events:
  Game_Event(CmdId, ...)         L1094-1098 (z. B. Teleport-Anfragen)

Game-Ende:
  ├─ Game_Exit()                 L1041-1059 (Events detach, Skripte stoppen)
  ├─ IMod.Shutdown()             L359
  └─ Dispose() (IDisposable)     L1100-1103
```

Hinweis: Der Mod nutzt das **Legacy `Game_Update`** statt der neueren
`IApplication.Update`/`FixedUpdate` — siehe [04-API-Mapping.md](04-API-Mapping.md) §2.

## 3. Script-Pipeline

```
Game_Update (20/s, getrottelt)
  └─ ScriptExecQueue.Exec(playfieldScriptData)
       ├─ Zeitkritische Skripte zuerst
       ├─ Time-Limiter: ScriptsSyncTimeLimiterMS / ScriptLoopBackgroundTimeLimiterMS
       ├─ Modus: BackgroundWorker | ThreadPool | Direct
       └─ ExecScript(scriptInfo)
            ├─ Priorität-Gate (alle N Zyklen)
            ├─ Interlocked-Konkurrenzguard (_RunningInstances)
            └─ ProcessScript<T>
                 ├─ PauseScripts-Check
                 ├─ Handlebar  → LcdCompileCache + Handlebars.Compile + Render
                 ├─ C#         → CsCompiler.GetExec → Func<IScriptRootData,string>
                 └─ DLL        → Reflection Main() (Action/Func/Task)
                 └─ LCD-Ausgabe (Größe/Farbe/Font/Prepend-Append)
```

## 4. Script-Registrierung

- `SaveGamesScripts.cs`: Dateiscan + `FileSystemWatcher` (L20) für Hot-Reload
- Sprache pro Datei (`EmpyrionScripting.cs:822-859`):
  - `.dll` → `CompiledDll` (nur Savegame-Scripts, `PreCompiledScript` L15-18)
  - `.cs` → `Cs`
  - sonst → `Handlebar`
- Zeile 1 der Datei: `TargetsKeyword` → auf welche Entities das Skript läuft (L905-909)
- `AddTargetsAndDisplayType` (L865-882): `[N]`/`[+N]`-Präfixe, `GetUniqueNames`

## 5. Script-Ausführung (ScriptExecQueue.cs, 259 Zeilen)

| Methode | Zeilen | Funktion |
|---|---|---|
| `Add` | 64-65 | `TryAdd` → Enqueue, sonst `AddOrUpdate` (pro Entity) |
| `CheckForEmergencyRestart` | 68-84 | ThreadPool-Statistik, `WaitForExec.Clear()` |
| `ExecNext(maxCount)` | 86-132 | Zeitkritische zuerst, Main-Thread-Skripte neu in Queue, Time-Limiter |
| `ExecNext(data)` | 134-169 | Ausführen: BackgroundWorker (147-152), ThreadPool (154-162), Direct (164-169) |
| `ExecScript` | 191-236 | Priorität-Gate, `Interlocked _RunningInstances`, Min. 1 s Intervall (`LastIterationUpdate`), `ScriptRunInfo` |

Wichtige Designpunkte:
- `ScriptNeedsMainThread`-Skripte werden nicht im Background ausgeführt, sondern zurückgesteuert (L86-132)
- `ScriptRunInfo` hält `Count`, `LastStart`, `ExecTime` pro Skript

## 6. ProcessScript (Dispatch)

`ProcessScript<T>` (`EmpyrionScripting.cs:884-971`):

1. `PauseScripts`-Check (L888)
2. Dispatch nach `ScriptLanguage` (L893-901)
3. LCD-Formatierung: `[size]` im LCD-Namen (L928-938), Prepend/Append, color/bgcolor/fontsize (L940-953)
4. Fehlerpfad: `ScriptTrackingError`-Datei + LCD-Fehlermeldung (L958-970)

Executors:
- `ExecuteHandlebarScript` (L1017-1026): `LcdCompileCache` (Key = Skripttext) + `Handlebars.Compile`
- `ExecuteCsScript` (L1028-1039): `CsCompiler.GetExec(Configuration.Current.CsScriptsAllowedFor, data, script)`
- `ExecuteMainMethodScript` (L973-1015): Reflection, erwartet `Action`/`Func`/`Task`/`ToString`

## 7. DataWrapper-Layer (`DataWrapper\`, 19 Dateien)

```
ScriptRootData (196)
├─ E: EntityData (Lazy, L33)
├─ CultureInfo via LCD "CultureInfo" (L66-95)
└─ ScriptInfos, PersistendData (via PlayfieldScriptData)

EntityData (147)
├─ WeakReference<IEntity> + WeakReference<IPlayfield> (L11-12, 25-26)
├─ LastKnownType / LastKnownName Fallback (L13-14, 41-53)
├─ Null-safe Properties (L34-64)
├─ MoveForward/MoveTo/MoveStop mit Deduplizierung via PersistendData (L66-98)
├─ IsElevated gecacht, basiert auf Configuration.ElevatedGroups (L103-112)
└─ S: StructureData (Lazy, L19)

StructureData (162)
├─ AllCustomDeviceNames: Lazy (L18)  ⚠ teuer, siehe 03-Performance §2.1
├─ ControlPanelSignals / BlockSignals: Lazy (L31-32)
├─ Docked-Structures (L24)
└─ Tanks (StructureTank)

BlockData (187): Get/Set, Texture/Color pro Face, Damage, SwitchState
PlayerData (156): Vitals, Teleport (L87-100), Dedi-Fallback (L117-155)
ItemsData / ContainerData / ContainerSource: Item-Zugriff
SignalData (25): Signalzustand pro Instanz gecacht (L23)
SignalEvent / SignalEventElevated: Trigger-Quellen (LimitedPlayerData vs PlayerData)
EventStore (45): pro Entity, SignalChanged (L17), begrenzt (L32-37), Dispose unsubscribes (L40-43)
PlayfieldData (87): playfield.yaml (L65-76), Terrain, Spieler
TeleporterData (39): Format "DeviceName@Target:Playfield[@SolarSystem][#Origin]"
StructureTank (41): AllowedItems aus Config
ItemTokenAccess (28): TokenId = ItemId + Ammo × 100000
```

Designprinzipien:
- **WeakReference**: Wrapper überlebt Entity-Zerstörung / Playfield-Unload; `GetCurrent()` → null (L115)
- **SafeGet-Pattern**: Property-Access loggt statt zu werfen
- **Deduplizierung**: `Move*` ruft die API nur auf, wenn sich der Wert geändert hat (L66-98)
- **Elevated**: privilegierte Skripte werden separat behandelt (`IsElevated`, `ElevatedGroups`)

## 8. Konfiguration

- `Configuration.cs` (321): `ConfigurationManager`-basiert
  - Default-Werte (L62-83): z. B. `UseEveryNthGameUpdateCycle`, `ScriptsParallelExecution`, `CsScriptsAllowedFor`
  - ID-Listen (L103-145)
  - DB-Abfragen (L191-306), `AllDBQueries`/`DBQuery` (L309-320)
- `ConfigEcfAccess.cs` (395):
  - `ReadConfigEcf` (L38-117): Spieleconfig via EcfParser lesen
  - Name↔ID-Mappings (binäre Mapping-Datei + `blocksmap.dat`)
  - Harvest-Data (L125-175), Templates (L336-365), Flache-Configs (L177-194)
- `CsCompilerConfiguration.json` (pro Savegame) + `DefaultCsCompilerConfiguration.json` (252 Zeilen, Whitelist)
- `EmpyrionScripting_Info.yaml`: v11.4.1, `ModTargets: PfServer,Dedi,Client`

## 9. C#-Compilierungs-Pipeline

```
.cs-Skript
  → CsCompiler.GetExec (CsCompiler\CsCompiler\CsCompiler.cs:254-467)
      ├─ Permission-Check (CsModPermission: None < SaveGame < Admin, L256-257)
      ├─ Roslyn CSharpScript (ILMerged RoslynCsCompiler 4.1.0)
      │    └─ WhitelistDiagnosticAnalyzer (Roslyn-Analyzer, L305)
      ├─ CompileAsync(...).GetAwaiter().GetResult() (L312)  ⚠ blocking
      ├─ InteractiveAssemblyLoader (L269)  ⚠ kein Unloading
      ├─ "ModMain"-Type → Emit → ReflectionOnlyLoad → Load → Main() (L350-396)
      └─ liefert Func<IScriptRootData,string> (Runtime-Permission-Check L413-417)

  Custom Assemblies: Assembly.LoadFile (L150-170), 3-Stufen-Suche (L191-230)
  Compile-Cache: LcdCompileCache (Key = Skripttext)
```

## 10. ECF-Parsing (EcfParser)

- `Parse.cs` (259):
  - `Deserialize` (L11-56): Zeilen-Loop, Kommentare `#` / `/* */`
  - `ReadBlock` (L110-179): rekursive Blöcke
  - `ReadAttribute` (L181-248): `name value` / `name:value`
  - `ReadBlockMapping` (L58-77): binäre ID-Mappings
  - `ReplaceWithMappedIds` (L79-108): Name → ID
- `Merge.cs` (134): `EcfFile.MergeWith` (L7-44), `EcfBlock.MergeWith` (L45-121), Source gewinnt
- **Zweck:** eigenständiges Config-Parsing → funktioniert auch auf Dedi, wo
  `IApplication.GetBlockAndItemMapping()` nicht verfügbar ist

## 11. Datenbank

- `SqlDbAccess.cs` (145): `global.db` read-only/shared (L46-57), `ReadData` (L71-143),
  SQL-Injection-Guard (L90)
- Vordefinierte Queries in `Configuration.cs` (L191-306)

## 12. Netzwerk / Dedi

- Legacy CmdId (Dedi): `Game_Event` (EmpyrionScripting.cs:1094-1098)
- Player-Teleport: `SendToDedicatedServer("EmpyrionScripting", TeleportPlayerData, playfield)`
  → `Request_Entity_Teleport` (PlayerData.cs:117-155)
- `INetwork` (neue API): Byte-Pakete zwischen Mods

## 13. Build & Deployment

- net48, LangVersion 8.0, PostBuild-xcopy ins Spiele-Mods-Verzeichnis
- `dependencies\`: Handlebars.dll, Mif.dll, ModApi.dll, UnityEngine.CoreModule.dll
- **`RoslynCsCompiler` wird von der Solution bewusst nie gebaut** (sln L64-65: nur
  `ActiveCfg`, kein `Build.0`): ILMerge-Build ist sehr aufwendig/zeitintensiv und
  das Projekt ändert sich sehr selten. `CsCompiler.csproj` referenziert
  `..\RoslynCsCompiler\bin\Debug\RoslynCsCompiler.dll`
  → **RoslynCsCompiler nur bei Bedarf manuell (Debug) bauen**; die DLL liegt unter
  `RoslynCsCompiler\bin\Debug` und wird vom Mod-Build verwendet
- `.github\`: nur `ISSUE_TEMPLATE`, keine CI-Workflows

## 14. Tests

- `EmpyrionScripting.UnitTests`:
  - `UnitTestcs` (11 Tests), `UnitTestHandlebar` (~40 Tests), `UnitTestConfig` (4),
    `IdListsTests` (6), `MockDeviceLock`
- `EcfParser.UnitTests`: `ParseTests` (431 Zeilen), `MergeTests` (182 Zeilen)
- ⚠ Hardgecodete Pfade (`C:\steamcmd`, `C:\SteamGames`) → Tests nur auf einer Maschine lauffähig
