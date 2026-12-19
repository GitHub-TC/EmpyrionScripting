# Code Review

**Umfang:** alle 9 Projekte (~134 C#-Dateien), statische Analyse + Abgleich mit der
offiziellen Empyrion-Modding-API-Doku.
**Methode:** Alle Befunde gegen den Quellcode verifiziert
(`Datei:Zeile`-Referenzen, Stand 2026-09-03).
**Status (2026-09-03):** Alle 3 P0-Bugs, Encoding (§2.2) und Typos (§5) fixiert
und buildverifiziert (0 Warnungen, 0 Fehler). `WpfExtractCustomIcons` kann mit
der dotnet-CLI nicht gebaut werden (vorbestehende WPF/XAML-Beschränkung des
Legacy-csproj; baut in Visual Studio) — unabhängig von den Fixes.
**Status (2026-12-19):** Helper-Audit aller 145 Handlebars-Tags abgeschlossen und in
der README dokumentiert; dabei gefundene Auffälligkeiten sind in §9 gesammelt
(rein dokumentarisch, keine Code-Änderungen).

## Gesamtbewertung

Der Code ist **gut strukturiert** und zeigt für einen Game-Mod ein hohes
Ingenieursniveau:

- Null-sichere Wrapper via **WeakReference** + `LastKnown*`-Fallback
  (`EntityData.cs:11-14, 115`)
- **Thread-sichere** Queues/Dictionarys wo nötig (`ConcurrentQueue` MoveLostItems,
  `ConcurrentDictionary` für StopWatch-/PersistendData/ExternalData)
- **Deduplizierung** von Netzwerkaufrufen (`EntityData.cs:66-98`)
- **Sicherheit** via Whitelist + Permission-Level für C#-Skripte, SQL-Injection-Guard
- Try/Catch pro Helper mit LCD-Fehlermeldung (kein Crash, Fehler sichtbar im Spiel)

Gefunden: **3 verifizierte Bugs** (P0) sowie Build- und Test-Probleme (P1).
Die P0-Bugs, das Encoding und die Typos sind fixiert (2026-09-03). Details unten.

## 1. Verifizierte Bugs (P0)

### 1.1 `EntitiesById(params int[])` liefert immer leer

`CsHelper\EntityAccessHelpers.cs:13`

```csharp
public IEnumerable<IEntityData> EntitiesById(params int[] ids)
    => EntitiesByName(string.Join(";", ids.ToString()));   // ❌
```

`ids` ist ein `int[]` → `ids.ToString()` liefert `"System.Int32[]"` → Suche nach diesem
„Namen" → immer 0 Ergebnisse.

**Fix:**

```csharp
=> EntitiesById(string.Join(";", ids.Select(I => I.ToString())));
```

**Auswirkung:** Alle C#-Skripte, die `EntitiesById(123, 456)` aufrufen, bekommen
stille Leerlisten.

**✅ Fixiert (2026-09-03):** `=> EntitiesById(string.Join(";", ids));`
(ruft jetzt den ID-Overload auf).

### 1.2 `{{teleportplayer}}` liest Playfield bei manchen Argument-Formen am falschen Index

`CustomHelpers\TeleporterHelpers.cs:150-151` (Ursprungszustand)

```csharp
var toPos         = arguments.Get(1) as Vector3?;
var playfieldName = arguments.Get(toPos.HasValue ? 2 : 4)?.ToString();
```

`arguments[1]` kann drei Formen haben: `IBlockData` (Block-Form), ein boxed `Vector3`
(Block-Kontext `this` aus `{{#vector}}` – `MathHelpers.cs:24` – oder eine `Vector3`-
Eigenschaft wie `IEntityData.Pos`) oder die x-Koordinate (x/y/z-Form).
Empirisch mit Handlebars-Harness verifiziert: `arguments[1] as Vector3?` unboxt bei
`Vector3`-Argumenten korrekt (`HasValue == true`).

| Aufrufform | Playfield-Position | Original gelesen aus | Original | Fix 2026-09-03 (`toBlock != null ? 2 : 4`) |
|---|---|---|---|---|
| `(player, block)` | – | 4 (null) | OK | OK |
| `(player, block, playfield)` | **2** | 4 | ❌ Playfield ignoriert | OK |
| `(player, Vector3, playfield)` | **2** | 2 | OK | ❌ Playfield ignoriert (Regression) |
| `(player, x, y, z)` | – | 4 (null) | OK | OK |
| `(player, x, y, z, playfield)` | 4 | 4 | OK | OK |

**Korrektur (2026-12-19):** beide Discriminatoren prüfen:

```csharp
var playfieldName = arguments.Get(toBlock != null || toPos.HasValue ? 2 : 4)?.ToString();
```

**✅ Fixiert (2026-09-03, am 2026-12-19 korrigiert):** Der erste Fix behob nur die
Block-Form und erzeugte bei der Vector3-Form eine Regression; die korrigierte Fassung
deckt alle fünf Aufrufformen ab (Build verifiziert: 0 Warnungen, 0 Fehler).

### 1.3 `Bar()`: kein `Math.Abs`, kein `max == min`-Guard

`CsHelper\FormatHelpers.cs:19`

```csharp
var len = (int)(length / (max - min) * data);
```

- `max < min` → negative Länge → Balken invertiert/leer
- `max == min` → `±Infinity` → `(int)`-Cast → `int.MinValue` → Balken immer leer

Die Handlebars-Variante nutzt `Math.Abs` (`CustomHelpers\FormatHelpers.cs:115`).

**Fix:**

```csharp
var len = max == min ? 0 : (int)(length / Math.Abs(max - min) * data);
```

**✅ Fixiert (2026-09-03):** wie oben.

## 2. Build (P1)

### 2.1 RoslynCsCompiler wird vom Solution-Build nicht gebaut (bewusste Entscheidung)

`EmpyrionScripting.sln:64-65`: Für `RoslynCsCompiler` sind nur `ActiveCfg`
(Debug und Release) gesetzt, **kein `Build.0`** — das Projekt wird in keinem
Solution-Build kompiliert.

Aber `CsCompiler\CsCompiler.csproj` referenziert
`..\RoslynCsCompiler\bin\Debug\RoslynCsCompiler.dll`.

→ Ein (Release-)Build des Mods setzt einen **manuell vorher gebauten Debug-Build**
von RoslynCsCompiler voraus.

**Bewusste Entscheidung (2026-09-03, Maintainer):** RoslynCsCompiler wird nur bei
Bedarf manuell gebaut — der ILMerge-Build ist sehr aufwendig und dauert lange,
das Projekt ändert sich sehr selten. Der Zustand ist daher kein offener Befund,
sondern dokumentiertes Vorgehen (siehe 01-Architektur.md §13).

### 2.2 Encoding (✅ fixiert 2026-09-03)

`EmpyrionScripting\GlobalSuppressions.cs` war **UTF-16 LE mit BOM** (`FF FE`),
alle anderen Quelldateien UTF-8. → Am 2026-09-03 nach UTF-8 ohne BOM konvertiert.

### 2.3 Keine CI

`.github\` enthält nur `ISSUE_TEMPLATE` (keine Workflows) → kein automatischer
Build/Test.
**Fix:** GitHub Actions (msbuild + vstest), inkl. Vor-Build von RoslynCsCompiler.

## 3. Tests (P1)

### 3.1 Hardgecodete lokale Pfade

Die Tests laufen nur auf einer Maschine:

| Datei | Zeilen |
|---|---|
| `EmpyrionScripting.UnitTests\UnitTestConfig.cs` | 21, 78, 88, 95 (`C:\steamcmd\...`) |
| `EmpyrionScripting.UnitTests\UnitTestcs.cs` | 370 |
| `EmpyrionScripting.UnitTests\UnitTestHandlebar.cs` | 324-325, 532, 557 |
| `EcfParser.UnitTests\ParseTests.cs` | 341 (`C:\SteamGames\...`) |

**Fix:** Via Umgebungsvariable parametrisieren (z. B. `EMPYRION_CONTENT_DIR`),
Test überspringen falls nicht vorhanden.

### 3.2 Abdeckungslücken

Abgedeckt: C#-Scripting (11 Tests), Handlebar-Helfer (~40), Config (4),
IdLists (6), EcfParser (Parse/Merge).

**Fehlend:**
- `ConveyorHelpers` (1468 Zeilen — komplexeste Logik, `HandleMoveLostItems`)
- `SqlDbAccess`, `DeviceLock`/`WeakDeviceLock`, `EventStore`
- `CsCompiler`-Whitelist/Permission-Logik
- `TeleporterHelpers`, `DialogHelpers`

## 4. Sicherheit (Bewertung)

**Gut (verifiziert):**
- C#-Scripting: Roslyn `WhitelistDiagnosticAnalyzer` + 3 Permission-Level
  (`None < SaveGame < Admin`), `DefaultCsCompilerConfiguration.json` (252 Zeilen)
- SQL-Injection-Guard (`SqlDbAccess.cs:90`)
- Elevated-Script-Trennung (`IsElevated`, `Configuration.ElevatedGroups`)
- Precompiled DLLs nur für Savegame-Scripts
- `DeviceLock`/`WeakDeviceLock` mit aussagekräftigen Fehlermeldungen
  (`DeviceLock.cs:71`, `WeakDeviceLock.cs:32`)

**Risiken (dokumentieren, bewusst akzeptiert):**
- `Assembly.LoadFile` für Custom Assemblies (`CsCompiler.cs:150-170`): Wer Config
  editieren kann, lädt beliebigen Code → für lokalen Mod akzeptabel, für Admins
  dokumentieren
- `Assembly.Load` von kompilierten Bytes (`CsCompiler.cs:373`): nur nach
  Whitelist-Check — OK

## 5. Naming / Typos (P2) — ✅ alle fixiert (2026-09-03)

| Datei:Zeile | Problem |
|---|---|
| `DataWrapper\ItemTokenAccess.cs:17` | `TokenIdSeperator` → `TokenIdSeparator` (verwendet in `ConfigEcfAccess.cs:81,103`, `ItemsData.cs:11-13`, `WpfExtractCustomIcons\MainWindow.xaml.cs:16,38`) |
| `CsCompiler\CsCompiler\CsCompiler.cs:256` | „is deactivate" → „is deactivated" |
| `Localization.cs:77` | „Fallback Engisch" → „Englisch" |
| `CustomHelpers\ConveyorHelpers.cs:1102` | „conatiner" → „container" (Log-Nachricht) |
| `CustomHelpers\ConveyorHelpers.cs:177` | „conatiner" → „container" (Handlebars-Fehlermeldung) — *bei Fix-Arbeit neu gefunden* |
| `CustomHelpers\ConveyorHelpers.cs:1097` | „enougth" → „enough" (Log-Nachricht) — *bei Fix-Arbeit neu gefunden* |
| `UnitTests\UnitTestConfig.cs:10` | Namespace `EmpyrionLCDInfo.UnitTests` (Überbleibsel älterer Projekt) |
| `UnitTests\UnitTestcs.cs:342` | `TestMethodCsAssemlbyReturn` → `Assembly` |

**Fix-Notizen (2026-09-03):**
- `TokenIdSeperator` ist Teil der öffentlichen API (`public static int`):
  Umbenannt in `TokenIdSeparator`; `ItemTokenAccess` behält einen
  `[Obsolete]`-Read-only-Alias `TokenIdSeperator => TokenIdSeparator` für
  Abwärtskompatibilität (auch für bereits kompilierte Nutzer-Skripte).
- Der Namespace-Fix erforderte eine Folgeschänderung: Die doppelqualifizierte
  Referenz `EmpyrionScripting.EmpyrionScripting.X` in `UnitTestConfig.cs`
  (5×) löste sich im neuen Namespace auf die *Klasse* statt den Namespace auf
  (CS0117) → vereinfacht zu `EmpyrionScripting.X` (statische Mitglieder der
  Mod-Klasse, vgl. `EmpyrionScripting.cs:49`).

## 6. Code-Qualitäts-Details (P2)

### 6.1 `root.E` in Helfern

Viele Helfer greifen direkt auf `root.E` zu (z. B. `EntityAccessHelpers.cs:32-241`,
`ConveyorHelpers.cs:960-1350`, `ExternalDataHelpers.cs:610`). Wird die Entity während
der Ausführung zerstört, kann ein NRE entstehen — gefangen vom try/catch des Helfers
(Fehlermeldung auf LCD), aber schwer zu lokalisieren.

**Empfehlung:** Für kritische Pfade `GetCurrent()`-Nullchecks / SafeGet-Pattern
verwenden (wie in `EntityData.cs:115` vorgesehen).

### 6.2 Toter Code

`CsCompiler\CsCompiler\CsCompiler.cs:358-359`: `destDllPath` + `Directory.CreateDirectory`
werden nie genutzt (Emit geht in einen `MemoryStream`, Laden aus Bytes). → Entfernen.

**Neu (2026-12-19, Helper-Audit):** `CustomHelpers\ExternalDataHelpers.cs:23-36`
deklariert die `gameticks`-Methode (`DateTimeHelper` mit `[HandlebarTag("gameticks")]`)
mit **3 Parametern** (`output, rootObject, arguments`); die Registry versucht aber
nur 4-Param- (Inline) und 5-Param- (Block) Delegate
(`HandlebarsHelpers.cs:36-46`, fehlgeschlagene `CreateDelegate`-Versuche werden
still gefangen) → `{{gameticks}}` wird **nie als Helper registriert**. Es
funktioniert allein als Datenwert des Root-Kontexts (`GameTicks` im Datenmodell),
nicht als Helper. → Methode entfernen oder auf 4-Param-Signatur bringen.
*(Korrektur eines früheren Audit-Eintrags, der fälschlich
`HandlebarsHelpers.cs:1275-1282` / `GameTicksBlockHelper` nannte – so eine Methode
existiert nicht.)*

### 6.3 Große Dateien

- `ConveyorHelpers.cs`: 1468 Zeilen → aufteilen (z. B. Item-Transfer vs.
  Lost-Item-Wiederherstellung vs. Ressourcen-Routing)
- `EmpyrionScripting.cs`: 1106 Zeilen → Lifecycle und Script-Dispatch trennen

## 7. Positive Befunde (beibehalten)

| Muster | Ort |
|---|---|
| WeakReference + LastKnown-Fallback | `EntityData.cs:11-14, 25-26, 115` |
| Deduplizierung von Netzwerkaufrufen (Move*) | `EntityData.cs:66-98` |
| `ConcurrentQueue` für Lost Items pro Playfield | `PlayfieldScriptData.cs`, `ConveyorHelpers.cs:330, 378-484` |
| `ConcurrentDictionary` pro Skript in PersistendData | `SignalHelpers.cs:266` |
| Gecachte ExternalData-Modul-Fabrik | `ExternalDataHelpers.cs:557` |
| EventStore begrenzt + Dispose unsubscribes | `EventStore.cs:32-37, 40-43` |
| Try/Catch pro Helper mit LCD-Fehlermeldung | alle `CustomHelpers\` |
| EcfParser statt `GetBlockAndItemMapping()` (Dedi-kompatibel) | `ConfigEcfAccess.cs:38-117` |

## 8. Top-Empfehlungen (priorisiert)

1. ✅ (2026-09-03) Die 3 P0-Bugs fixen (§1) — jeweils 1-2 Zeilen
2. Build: `Build.0` für RoslynCsCompiler in der sln (§2.1) — bewusst nicht
   umgesetzt: manueller Build bei Bedarf (Maintainer-Entscheidung 2026-09-03)
3. CI: GitHub Actions Build + Test (§2.3)
4. Tests: Pfade parametrisieren (§3.1), `ConveyorHelpers`-Tests ergänzen (§3.2)
5. ✅ (2026-09-03) Typo-Fixes (§5) — `TokenIdSeperator` mit Abwärtskompatibilität
6. `ConveyorHelpers.cs` aufteilen (§6.3)
7. Helper-Audit-Befunde (§9): Fehlermeldungen/Arg-Guards korrigieren — jeweils 1 Zeile,
   geringes Risiko; `gameticks`-Methode bereinigen (§6.2)

## 9. Helper-Audit 2026-12-19 (README-Pflege, unverändert geblieben)

Anlässlich der README-Vollständigkeitsprüfung (alle 145 Handlebars-Tags) gefundene
und gegen den Quellcode verifizierte Auffälligkeiten. **Rein dokumentarisch —
keine Code-Änderungen;** die README dokumentiert das jeweilige Verhalten.

### 9.1 Fehlermeldungen mit falscher Argumentzahl / Tippfehlern

| Helper | Ort | Problem |
|---|---|---|
| `entitiesbyname` | `CustomHelpers\EntityAccessHelpers.cs:46` | Guard `Length < 1 && Length > 3` ist logisch unmöglich → greift nie; Meldung sagt „one or two argument", erlaubt sind 1–3 |
| `movestop` | `EntityAccessHelpers.cs:185` | wirft bei *jedem* Argument; Meldung `{{movestop}} have no arguments)` mit überzähligem `)` |
| `moveforward` | `EntityAccessHelpers.cs:234` | Meldung „(speed)" ohne schließende Klammer |
| `moveto` | `EntityAccessHelpers.cs:215-216` | 1-Argument-Aufruf ohne Vector-Datensatz liest `arguments[1]`/`[2]` ohne Längencheck → `IndexOutOfRangeException` (erscheint als `moveto error …` auf dem LCD) |
| `removeitem` | `ExternalDataHelpers.cs:181` | Meldung „must have **three** argument", verlangt werden genau 2 |
| `filelist` | `SaveGameScriptHelpers.cs:33` | Meldung „at least **three** arguments", erlaubt sind 2 oder 3 |
| `dialog` | `DialogHelpers.cs:23` | `Length <= 3` → 4 Argumente nötig, Meldung sagt „at least three" |
| `dialogbox` | `DialogHelpers.cs:134` | `Length <= 1` → 2 Argumente nötig (1. + Enter-Button-Nr.), Meldung sagt „at least one"; Tagname in der Meldung ist `{{dialog}}` |
| `chatbysignal` | `DialogHelpers.cs:250` | Meldung „must have **three** argument: sender", verlangt werden genau 2 |
| `chat` | `DialogHelpers.cs:302` | Tippfehler in Meldung: `{{char sender text}}` (Tag heißt `chat`) |
| `stopwatch` | `SignalHelpers.cs:257` | Meldung „at least **three** argument", erlaubt sind 2 (Reset optional) |

### 9.2 Catch-Meldungen mit falschem Helper-Namen

| Helper | Ort | Meldung lautet |
|---|---|---|
| `configid` | `ItemAccessHelpers.cs:65` | `{{configattrbyname}} error …` |
| `configbyid` | `ItemAccessHelpers.cs:82` | `{{configattr}} error …` |
| `toname` | `FormatHelpers.cs:82` | `{{toid}} error …` |
| `tojson` | `ExternalDataHelpers.cs:409` | `{{trim}} error …` |

### 9.3 Logik-Verhalten (README dokumentiert, Code unverändert)

- **`gameticks` nicht registriert** — Details und Korrektur in §6.2.
- **`steps`** (`LoopHelpers.cs:31-33`): Ausgabe per Ganzzahldivision
  `(1 + i·Step)/Delay`; der Startwert beeinflusst aufsteigende Läufe nicht, der
  letzte Wert überschreitet `End` um bis zu einen Schritt (`0 100 10 2` →
  `0, 5, 10 … 105`).
- **`startswith`/`endsswith`** (`ExternalDataHelpers.cs:506/524`): `ignoreCase`
  wird aus `arguments[1]` (dem Suchbegriff) statt `arguments[2]` gelesen →
  drittes Argument wird ignoriert; verglichen wird praktisch immer
  case-insensitive (außer der Suchbegriff parst als `false`). Zusätzlich
  unbalancierte Quotes in der startswith-Fehlermeldung (`text='{…} starts='…'`,
  `:512`).
- **`concat`** (`ExternalDataHelpers.cs:442`): ein `string[]`-Argument verschluckt
  das **nächste** Argument als Trennzeichen (`arguments[++i]`).
- **`selectlines`** (`EffectHelpers.cs:96`): drittes Argument ist die Anzahl
  (`Skip(from).Take(to)`), nicht der End-Index; README dokumentiert
  `MaxZeilen Start Anzahl`.
- **`bar`** (`CustomHelpers\FormatHelpers.cs:115`): `min` wird nicht abgezogen
  und nicht geklemmt — Werte < `min` → leerer Balken, Werte > `max` →
  Überlauf; `max == min` → Division durch 0 → Fehlerausgabe.
- **`not`** (`LogicHelpers.cs:23-25`): nicht-numerischer, nicht-boolschen Text
  → stille Leerausgabe (weder Negation noch Fehlermeldung).
- **`triggerifsignalgoes`** (`SignalHelpers.cs:60-83`): `{{else}}` nur wenn gar
  kein Signalname matcht; bei passendem Signal ohne Flanke wird nichts gerendert.
- **`setswitch`** (`SignalHelpers.cs:146`): in `SinglePlayer` stiller `return`
  (No-Op ohne Ausgabe).
- **`entitybyname`/`entitiesbyname`/`entitybyid`** (`EntityAccessHelpers.cs:47, 106`):
  bei `EntityAccessMaxDistance == 0` stiller `return` ohne Ausgabe und ohne
  `{{else}}`; `entitybyid` überspringt nicht-numerische IDs ebenfalls still
  (`:109`); das `types`-Argument von `entitybyname` ist Elevated-only (`:53`).
- **`setcolor` doppelt registriert** (Block- und LCD-Variante; die letzte
  Registrierung gewinnt — aktuell die Block-Variante mit numerischer Farb-ID,
  Registry-Regel `HandlebarsHelpers.cs:36-46`). README empfiehlt Format-Codes /
  `{{color 'rrggbb'}}`.
- **Typo**: Tag-Name `endsswith` (mit doppeltem „s") und Methodenname
  `RremoveKeyValueHelper` (`ExternalDataHelpers.cs:148`) — Tag-Name ist
  öffentlich dokumentiert, würde bei Fix bestehende Scripts brechen.
