# EmpyrionScripting – Projektdokumentation

Dieser Ordner ist die dauerhafte Doku-Memory des EmpyrionScripting-Mods:
Architektur, Code Review, Performance-Empfehlungen und API-Mapping.

**Stand:** 2026-09-03 — Mod-Version **11.4.1** (ASTIC/TC). Alle 3 P0-Bugs,
Encoding (UTF-8) und Typos fixiert — buildverifiziert (0 Warnungen, 0 Fehler).
`WpfExtractCustomIcons` baut nur in Visual Studio (vorbestehende
dotnet-CLI/XAML-Beschränkung, s. 02-CodeReview §2).
Alle `Datei:Zeile`-Referenzen wurden gegen den Quellcode verifiziert.

## Doku-Regeln

- **Veraltete Doku ist ein Fehler.** Jede Code-Änderung, die Doku-Behauptungen
  betrifft (Zeilenreferenzen, Verhalten, Architektur, Build), muss die betroffene
  Doku im selben Change aktualisieren.
- Die Doku wird **immer aktuell** gehalten; `Datei:Zeile`-Referenzen gelten als
  Teil des Supports und müssen nach Umbauten geprüft werden.
- Bewusste Design-Entscheidungen (z. B. manueller RoslynCsCompiler-Build) werden
  als solche dokumentiert — nicht als offener Befund.

## Inhaltsverzeichnis

| Datei | Inhalt |
|---|---|
| [01-Architektur.md](01-Architektur.md) | Solution-Struktur, Lifecycle, Script-Pipeline, DataWrapper, Konfiguration, C#-Compiler, EcfParser |
| [02-CodeReview.md](02-CodeReview.md) | Review-Befunde: 3 P0-Bugs, Encoding, Typos (✅ fixiert 2026-09-03), Build, Tests, Sicherheit, Positive-Befunde |
| [03-Performance.md](03-Performance.md) | Hot-Paths, API-Kosten, Compilierung/Memory, priorisierte Verbesserungsvorschläge |
| [04-API-Mapping.md](04-API-Mapping.md) | Mapping der offiziellen Empyrion-Modding-API zur Mod-Implementierung |

## Projekt-Quick-Reference

- **Zielprozesse:** `PfServer, Dedi, Client` (`EmpyrionScripting\EmpyrionScripting_Info.yaml`)
- **Framework:** .NET Framework 4.8 (`net48`), LangVersion 8.0
- **Solution:** `EmpyrionScripting.sln` (VS 17), 9 Projekte

| Projekt | Rolle |
|---|---|
| `EmpyrionScripting` | Haupt-Mod (Hauptdatei 1106 Zeilen + ca. 68 C#-Dateien) |
| `EmpyrionScripting.Interface` | Öffentliche Script-API (`IScriptModData` & Co., 30 Dateien) |
| `EmpyrionScripting.Examples` | Beispielskripte (`Examples.cs`, `CargoTeleporter.cs`) |
| `EmpyrionScripting.UnitTests` | Unit-Tests (C#-Scripting, Handlebars, Config, IdLists) |
| `EcfParser` | Parser für `.ecf`-Spieleconfig-Dateien (+ binäre ID-Mappings) |
| `EcfParser.UnitTests` | Tests für EcfParser |
| `CsCompiler` | C#-Scripting-Facade (Whitelist, Permission-Level) |
| `RoslynCsCompiler` | ILMerged Roslyn-Runtime (Microsoft.CodeAnalysis 4.1.0) — **bewusst nur manueller Build** (sehr aufwendig, ändert sich selten) |
| `WpfExtractCustomIcons` | WPF-Tool zum Extrahieren von Custom Icons |

## Script-Sprachen

| Sprache | Dateityp | Ausführung |
|---|---|---|
| Handlebar (Default) | `.txt` / jeder Text | Handlebars.Net-Template, kompiliert + gecacht (`LcdCompileCache`) |
| C# | `.cs` | Roslyn-Runtime-Compilierung, Whitelist + Permission-Level (None/SaveGame/Admin) |
| Compilierte DLL | `.dll` | Precompiled Assembly mit `Main`-Methode (nur Savegame-Scripts) |

## Wo finde ich was?

| Thema | Ort |
|---|---|
| Mod-Entry / Lifecycle | `EmpyrionScripting\EmpyrionScripting.cs` |
| Script-Ausführungsqueue | `EmpyrionScripting\ScriptExecQueue.cs` |
| Handlebar-Helfer | `EmpyrionScripting\CustomHelpers\` (18 Dateien) |
| C#-Script-API | `EmpyrionScripting\CsHelper\` + `EmpyrionScripting.Interface\` |
| Datenmodell | `EmpyrionScripting\DataWrapper\` (19 Dateien) |
| Konfiguration | `EmpyrionScripting\Configuration.cs`, `ConfigEcfAccess.cs` |
| C#-Compiler | `CsCompiler\CsCompiler\CsCompiler.cs` |
| ECF-Parsing | `EcfParser\Parse.cs`, `Merge.cs` |
| Benutzerdokumentation | `README.md` (deutsch L1–1830, englisch L1831–3609) |
