# Empyrion Scripting

[English version below](#-english-version) | [Workshop Demo](https://steamcommunity.com/workshop/filedetails/?id=1751409371) | [Releases](https://github.com/GitHub-TC/EmpyrionScripting/releases)

![Demo Ship Screen](Screenshots/DemoShipScreen.png)

---

# 🇩🇪 Deutsch

## Inhaltsverzeichnis

- [Was ist EmpyrionScripting?](#was-ist-empyrionscripting)
- [🚀 Quickstart: Dein erstes Script in 5 Minuten](#-quickstart-dein-erstes-script-in-5-minuten)
- [Installation](#installation)
- [Grundkonzepte](#grundkonzepte)
- [Sprache & Zeitzone](#sprache--zeitzone)
- [Inventar & Container](#inventar--container)
- [Items filtern & suchen](#items-filtern--suchen)
- [Bedingungen & Logik](#bedingungen--logik)
- [Anzeige-Features](#anzeige-features)
- [Berechnungen](#berechnungen)
- [Automatisierung: Verschieben & Befüllen](#automatisierung-verschieben--befüllen)
- [Lichter steuern](#lichter-steuern)
- [Geräte steuern](#geräte-steuern)
- [Entitätszugriff](#entitätszugriff)
- [Signale](#signale)
- [Teleporter-Steuerung](#teleporter-steuerung)
- [Chat & Teleport](#chat--teleport)
- [Dialoge](#dialoge)
- [JSON & Datenstrukturen](#json--datenstrukturen)
- [Fliegen](#fliegen)
- [Datenbankzugriff](#datenbankzugriff)
- [Externe Daten (AddOn DLLs)](#externe-daten-addon-dlls)
- [SaveGame-Scripte](#savegame-scripte)
- [Elevated Scripte](#elevated-scripte)
- [Script-Priorisierung](#script-priorisierung)
- [C# Scripting Interface](#c-scripting-interface)
- [Konfiguration & Performance](#konfiguration--performance)
- [Vordefinierte ID-Listen](#vordefinierte-id-listen)
- [Erz- und Barren-IDs](#erz--und-barren-ids)
- [Technische Referenz](#technische-referenz)
- [Helper-Referenz (vollständig)](#helper-referenz-vollständig)

---

## Was ist EmpyrionScripting?

EmpyrionScripting ist eine Mod für **Empyrion: Galactic Survival**, die es ermöglicht, Echtzeit-Spielinformationen dynamisch auf LCD-Bildschirmen in Schiffen und Basen anzuzeigen. Das System nutzt die [Handlebars](http://handlebarsjs.com/)-Template-Sprache.

**Was ist möglich?**

- 📦 Inventar aller Container live anzeigen
- ⚠️ Warnungen anzeigen wenn Ressourcen ausgehen
- 💡 Lichter automatisch ein-/ausschalten
- 🔄 Items zwischen Containern automatisch verschieben
- ⛽ Treibstoff- und O2-Tanks automatisch befüllen
- 📡 Signale auslösen und überwachen
- 💬 Chat-Nachrichten senden
- 🤖 Autonomes Fliegen (ohne Pilot)
- Und vieles mehr…

**Tutorials & Videos:**

| Link | Beschreibung |
|------|-------------|
| [YouTube (Olly)](https://youtu.be/8nEpEygHBu8) | Einführungsvideo |
| [YouTube](https://youtu.be/8MzjdeYlzPU) | Tutorial 2 |
| [YouTube](https://youtu.be/gPp5CGJusr4) | Tutorial 3 |
| [YouTube (A11)](https://youtu.be/hxvKs5U1I6I) | Änderungen in A11 |
| [YouTube](https://youtu.be/V1w2A3LAZCs) | Tutorial 5 |
| [YouTube](https://youtu.be/O89NQJjbQuw) | Tutorial 6 |
| [YouTube](https://youtu.be/IbVuzFf_ywI) | Tutorial 7 |
| [Workshop Sephrajin](https://steamcommunity.com/sharedfiles/filedetails/?id=2863240303) | DSEV LCD Script Tutorial |
| [Workshop Noob](https://steamcommunity.com/sharedfiles/filedetails/?id=2817433272) | Scripting Tutorial Ship |
| [Workshop ASTIC](https://steamcommunity.com/sharedfiles/filedetails/?id=2227639387) | Vega AI Beispielschiff |
| [Beginners Guide](https://steamcommunity.com/workshop/filedetails/discussion/1751409371/3191368095147121750/) | Einsteiger-Anleitung (englisch) |

---

## 🚀 Quickstart: Dein erstes Script in 5 Minuten

### Schritt 1: Mod installieren

1. [EmpyrionScripting.zip](https://github.com/GitHub-TC/EmpyrionScripting/releases) herunterladen
2. ZIP in das Verzeichnis `[Empyrion]\Content\Mods\` entpacken
3. **Wichtig für Singleplayer:** Das Spiel **ohne EAC** starten (im Steam-Launcher „Start without EAC" wählen)
   - ⚠️ **Custom Scenario (z.B. ReforgedEden):** Bei Verwendung eines benutzerdefinierten     Szenarios muss in der Konfigurationsdatei `[SaveGame]\Mods\EmpyrionScripting\Configuration.json` der Pfad zum Szenario angegeben werden:
> ```json
> "OverrideScenarioPath": "[Steam]\\steamapps\\workshop\\content\\383120\\3143225812"
> ```

### Schritt 2: LCD-Bildschirme vorbereiten

Du benötigst **mindestens 2 LCD-Bildschirme** auf deinem Schiff oder deiner Basis:

| LCD | Name im Control Panel | Zweck |
|-----|----------------------|-------|
| **Script-LCD** (Eingabe) | Muss mit `Script:` beginnen, z.B. `Script:MeinScript` | Enthält den Script-Code |
| **Ausgabe-LCD** (Anzeige) | Beliebiger eindeutiger Name, z.B. `LCD Inventar` | Zeigt das Ergebnis an |

> 💡 **Tipp:** Das Script-LCD kann unsichtbar gemacht werden (Schriftfarbe auf transparent setzen). Es muss nicht sichtbar sein.

### Schritt 3: Script schreiben

Öffne das **Script-LCD** (Rechtsklick → Manage → Text) und gib ein:

```
Targets:LCD Inventar
=== Mein Inventar ===
{{#items E.S 'Mein Container'}}
{{Count}}x {{i18n Key}}
{{/items}}
```

| Element | Bedeutung |
|---------|-----------|
| `Targets:LCD Inventar` | Ergebnis wird auf dem LCD „LCD Inventar" angezeigt |
| `{{#items E.S 'Mein Container'}}` | Liest Inhalt des Containers „Mein Container" |
| `{{Count}}x {{i18n Key}}` | Gibt Anzahl und lokalisierten Item-Namen aus |
| `{{/items}}` | Ende des Blocks |

### Schritt 4: Container benennen

Klicke auf den Container im Control Panel und gib ihm den exakten Namen `Mein Container`.

### Schritt 5: Fertig!

Das Ausgabe-LCD „LCD Inventar" zeigt nun automatisch den Inhalt des Containers und aktualisiert sich periodisch.

### Häufige Anfängerfehler

| Problem | Lösung |
|---------|--------|
| LCD zeigt nichts | Script-LCD-Name muss mit `Script:` beginnen |
| Container nicht gefunden | Name muss **exakt** übereinstimmen (Groß-/Kleinschreibung!) |
| Kein Update | Struktur braucht Strom und muss eingeschaltet sein |
| Alter Inhalt | Script-LCD muss eingeschaltet sein (oder Priorität ≥ 1 verwenden) |

### Komplettbeispiel: Erz-Inventar auf einer Basis

**Vorbereitung:**
- Container benennen: `Erzlager`
- Script-LCD benennen: `Script:ErzAnzeige`
- Ausgabe-LCD benennen: `LCD Erze`

**Script-Inhalt (ins Script-LCD):**

```
Targets:LCD Erze
=== Erze im Lager ===
{{#items E.S 'Erzlager'}}
{{Count}}x {{i18n Key}}
{{/items}}
```

---

## Installation

### Multiplayer / Dedicated Server

1. [EmpyrionScripting.zip](https://github.com/GitHub-TC/EmpyrionScripting/releases) herunterladen
2. ZIP in das Verzeichnis `[Empyrion]\Content\Mods\` entpacken

### Singleplayer

1. [EmpyrionScripting.zip](https://github.com/GitHub-TC/EmpyrionScripting/releases) herunterladen
2. ZIP in das Verzeichnis `[Empyrion]\Content\Mods\` entpacken
3. Spiel **ohne EAC** starten (Steam-Launcher)

> ⚠️ **Custom Scenario (z.B. ReforgedEden):** Bei Verwendung eines benutzerdefinierten Szenarios muss in der Konfigurationsdatei `[SaveGame]\Mods\EmpyrionScripting\Configuration.json` der Pfad zum Szenario angegeben werden:
> ```json
> "OverrideScenarioPath": "[Steam]\\steamapps\\workshop\\content\\383120\\3143225812"
> ```

---

## Grundkonzepte

### Script-LCD und Ausgabe-LCD

Das System trennt Logik (Script-LCD) und Anzeige (Ausgabe-LCD):

- **Script-LCD:** Name beginnt zwingend mit `Script:`. Enthält den Handlebars-Template-Code.
- **Ausgabe-LCD:** Beliebiger Name. Wird in `Targets:` referenziert.

```
Script-LCD Name:    Script:TankStatus
Ausgabe-LCD Name:   LCD Tanks
```

### Targets: – Ausgabeziele festlegen

Die erste Zeile eines Scripts definiert die Ausgabe-LCDs:

```
Targets:LCD Ausgabe               ← Ein einzelnes LCD
Targets:LCD Eins;LCD Zwei         ← Mehrere LCDs (durch ; getrennt)
Targets:LCD Ausgabe*              ← Alle LCDs, deren Name mit "LCD Ausgabe" beginnt (Wildcard *)
Script:LCD Ausgabe*               ← Zielname wird direkt aus dem Script-LCD-Namen entnommen
```

> 💡 **Kurzform ohne `Targets:`-Zeile:** Wenn das Script-LCD selbst den Namen `Script:Targetpattern` trägt, wird der Teil nach `Script:` automatisch als Zielpattern verwendet – eine separate `Targets:`-Zeile ist dann nicht nötig. Wildcards (`*`) werden dabei vollständig unterstützt, sodass z.B. ein Script-LCD namens `Script:Anzeige*` alle LCDs adressiert, deren Name mit `Anzeige` beginnt.

### Wichtige Kontext-Variablen

| Variable | Beschreibung |
|----------|-------------|
| `E.S` | Die aktuelle Struktur (Schiff/Basis), auf der das Script läuft |
| `E.S.Items` | Alle Items aller Container der aktuellen Struktur |
| `E.S.Pilot` | Der aktuelle Pilot der Struktur |
| `E.Faction` | Die Fraktion der Struktur |
| `P.Players` | Alle Spieler die gerade auf der Struktur aktiv sind |
| `@root` | Zugriff auf den Root-Kontext (z.B. `@root.Ids.Ore`) |

### Handlebars-Syntax Grundlagen

EmpyrionScripting nutzt [Handlebars.Net](https://github.com/rexm/Handlebars.Net):

| Syntax | Bedeutung |
|--------|-----------| 
| `{{Variable}}` | Gibt den Wert einer Variable aus |
| `{{#if cond}}...{{else}}...{{/if}}` | Handlebars-Builtin: Bedingung |
| `{{#each list}}...{{/each}}` | Handlebars-Builtin: Schleife |
| `{{helper arg1 arg2}}` | Inline-Helper mit Parametern |
| `{{#helper arg1 arg2}}...{{else}}...{{/helper}}` | Block-Helper mit Alternativ-Zweig |
| `{{#block E.S x y z}}...{{/block}}` | EmpyrionScripting-Helper: Block an Strukturposition (x,y,z) lesen; der Body wird mit dem BlockData als Kontext gerendert |
| `@root.Data.key` | Auf gespeicherte Daten zugreifen |

> ⚠️ **Wichtig – Inline- vs. Block-Helfer:** Block-Helfer müssen immer mit Abschluss-Tag geschrieben werden (`{{#helfer …}}…{{/helfer}}`) und können **nicht** in Subexpressions `( … )` verwendet werden (Compile-Fehler). Inline-Helfer werden ohne Abschluss geschrieben und sind in `( … )` verwendbar.

---

## Sprache & Zeitzone

Erstelle ein LCD mit dem Namen **`CultureInfo`** und gib folgenden JSON-Inhalt ein:

```json
{
  "LanguageTag": "de-DE",
  "i18nDefault": "Deutsch",
  "UTCplusTimezone": 1
}
```

| Parameter | Beschreibung | Beispiel |
|-----------|-------------|---------|
| `LanguageTag` | Sprachcode nach [LCID-Standard](https://docs.microsoft.com/en-us/openspecs/windows_protocols/ms-lcid/a9eac961-e77d-41a6-90a5-ce1a8b0cdb9c) | `"de-DE"`, `"en-US"` |
| `i18nDefault` | Standard-Sprache für Item-Namen | `"Deutsch"`, `"English"` |
| `UTCplusTimezone` | Zeitzone als UTC-Offset | `1` für MEZ, `2` für MESZ |

> Fehler bei der Konfiguration werden in einem LCD namens `CultureInfoDebug` angezeigt.

---

## Inventar & Container

### Container-Inhalt anzeigen: `items`

Zeigt Inhalt eines oder mehrerer Container an:

```
Targets:LCD Inventar
=== Container-Inhalt ===
{{#items E.S 'MeinContainer'}}
{{Count}}x {{i18n Key}}
{{/items}}
```

**Mehrere Container oder Wildcards:**

```
{{#items E.S 'Kiste1;Kiste2;Kühlschrank*'}}
{{Count}}x {{i18n Key}}
{{/items}}
```

### Alle Items der Struktur: `each E.S.Items`

```
Targets:LCD Alle Items
Alle Items auf dem Schiff:
{{#each E.S.Items}}
 - {{Count}}x {{i18n Key}} (ID: {{Id}})
{{/each}}
```

### Items abrufen und weiterverarbeiten: `getitems`

`getitems` übergibt alle gefundenen Items als **Array** an den Block – wie bei `itemlistarray` werden sie mit `{{#each this}}` iteriert:

```
{{#getitems E.S 'Lager1;Lager2'}}
{{#each this}}
{{Count}}x {{i18n Key}}
{{/each}}
{{/getitems}}
```

---

## Items filtern & suchen

### Nach ID filtern: `itemlist`

Zeigt nur Items mit bestimmten IDs an. Nicht vorhandene Items erscheinen mit Anzahl 0:

```
Targets:LCD Erze
Meine Erze:
{{#itemlist E.S.Items '4297,4298,4299'}}
{{Count}}x {{i18n Key}}
{{/itemlist}}
```

**Mit vordefinierten Listen** (empfohlen):

```
Targets:LCD Alle Erze
{{#itemlist E.S.Items @root.Ids.Ore}}
{{Count}}x {{i18n Key}}
{{/itemlist}}
```

**Listen kombinieren mit `concat`:**

```
{{#itemlist E.S.Items (concat @root.Ids.WeaponSV @root.Ids.WeaponHV)}}
{{Count}}x {{i18n Key}}
{{/itemlist}}
```

### Items sortieren: `orderedeach`

```
Targets:LCD Inventar sortiert
{{#orderedeach E.S.Items '-Count'}}
{{Count}}x {{i18n Key}}
{{/orderedeach}}
```

> `-Count` = absteigend, `+Count` = aufsteigend. Mehrere Felder: `'-Count,+Key'` (mit `;` oder `,` trennen). Bei `orderedeach` ist das Vorzeichen **Pflicht** – ein Feld ohne Vorzeichen wird nicht gefunden, stattdessen läuft der `{{else}}`-Block. Ein optionales drittes Argument wird ignoriert – die Richtung immer über das Vorzeichen angeben.

### Sortieren mit `sortedeach`, `sort` und `order`

| Helper | Kontext im Block | Sortierung |
|--------|------------------|------------|
| `sortedeach` | ein Element nach dem anderen | ein oder mehrere Felder (`'+Feld'`/`'-Feld'`, Vorzeichen optional) |
| `sort` | das gesamte sortierte Array | ein oder mehrere Felder (Vorzeichen optional) |
| `orderedeach` | ein Element nach dem anderen | mehrere Felder (Vorzeichen Pflicht) |
| `order` | das gesamte sortierte Array | mehrere Felder (Vorzeichen Pflicht) |

```
{{#sortedeach E.S.Items '-Count'}}         ← pro Element, absteigend nach Menge
{{Count}}x {{i18n Key}}
{{/sortedeach}}

{{#sort E.S.Items 'Key'}}                  ← Array auf einmal, aufsteigend nach Name
{{#each this}}
{{Count}}x {{i18n Key}}
{{/each}}
{{/sort}}

{{#order E.S.Items '-Count,+Key'}}         ← erst Menge absteigend, dann Name
{{#each this}}
{{Count}}x {{i18n Key}}
{{/each}}
{{/order}}
```

> Leere Listen oder ein nicht vorhandenes Sortierfeld führen zum `{{else}}`-Block. `sortedeach`/`sort` sortieren nach einem oder mehreren Feldern (Felder ohne Vorzeichen werden aufsteigend sortiert; ein drittes Argument `true` kehrt die Reihenfolge vorzeichenloser Felder um). Für die Sortierung nach Item-ID-Listen ist `orderbylist` die bessere Wahl.

### Items nach ID sortieren: `orderbylist`

`orderbylist` sortiert eine Liste nach einer vorgegebenen ID-Reihenfolge (Bereiche wie `4296-4302` möglich) und übergibt sie als **Array** – die Einzelitems sind mit `{{#each this}}` erreichbar:

```
{{#orderbylist E.S.Items '4297;4298;4299'}}
{{#each this}}
{{Count}}x {{i18n Key}}
{{/each}}
{{/orderbylist}}
```

Items ohne Treffer in der ID-Liste rutschen ans Ende; ist die Liste leer, läuft der `{{else}}`-Block.

### Items als Array filtern: `itemlistarray`

`itemlistarray` verhält sich wie `itemlist`, übergibt aber das gefilterte Ergebnis als **Array** an den inneren Block — damit können weitere Verarbeitungen (z.B. mit `orderedeach`) darauf angewendet werden:

```
{{#itemlistarray E.S.Items '4297;4298;4299'}}
{{#orderedeach this '-Count'}}
{{Count}}x {{i18n Key}}
{{/orderedeach}}
{{/itemlistarray}}
```

> Unterschied zu `itemlist`: `itemlist` iteriert direkt über Items (Element für Element), `itemlistarray` liefert das gesamte Array auf einmal für weitere Verarbeitung.

### Item-Namen zu IDs konvertieren: `maptoid`

Wandelt eine Semikolon- oder Komma-getrennte Liste von Item-Namen in ihre numerischen IDs um:

```
{{maptoid 'IronOre;CopperOre;GoldOre'}}
```
**Ausgabe:** `4297;4298;4299`

**Kombination mit `itemlist`:**

```
Targets:LCD Meine Items
{{#itemlist E.S.Items (maptoid 'IronOre;CopperOre')}}
{{Count}}x {{i18n Key}}
{{/itemlist}}
```

> `maptoid` nutzt das gleiche Name-zu-ID-Mapping wie die vordefinierten Listen (`@root.Ids.*`). Nicht gefundene Namen werden still ignoriert.

---

## Bedingungen & Logik

### Vergleiche: `test`

```
{{#test Count geq 100}}
Mehr als 100 vorhanden!
{{else}}
Weniger als 100 vorhanden.
{{/test}}
```

| Operator | Bedeutung | Beispiel |
|----------|-----------|---------|
| `eq` | Gleich | `{{#test Name eq 'IronOre'}}` |
| `neq` | Ungleich | `{{#test Count neq 0}}` |
| `leq` | Kleiner oder gleich | `{{#test Count leq 1000}}` |
| `le` | Kleiner (strikt) | `{{#test Count le 100}}` |
| `geq` | Größer oder gleich | `{{#test Count geq 500}}` |
| `ge` | Größer (strikt) | `{{#test TankFuel ge 50}}` |
| `in` | In einer Liste (Trenner `, ; # +`; Bereiche wie `4296-4302`) | `{{#test Id in '4297,4298'}}` |

> ⚠️ Verwende nur die Wortformen: Quotierte Symbole (`'=='`, `'!='`, `'<='`, `'>='`, `'<'`, `'>'`) werden von `test` akzeptiert, unquotierte Symbole wie `=`, `!=`, `<=`, `>=`, `<` oder `>` dagegen vom Handlebars-Parser nicht korrekt verarbeitet (Compile-Fehler oder falsche Argumente). Operatoren bei `math`/`calc` müssen dagegen immer **quotiert** werden (z.B. `'*'`).

**Bereichsprüfung mit `in`:**

```
{{#test Id in '4296-4302'}}
Erz-ID zwischen 4296 und 4302
{{/test}}
```

**Erze die weniger als 500 Stück vorhanden sind:**

```
Targets:LCD Warnung
Niedrige Bestände:
{{#itemlist E.S.Items @root.Ids.Ore}}
{{#test Count le 500}}
⚠️ {{Count}}x {{i18n Key}}
{{/test}}
{{/itemlist}}
```

**Leere Erze anzeigen:**

```
{{#itemlist E.S.Items @root.Ids.Ore}}
{{#test Count leq 0}}
❌ {{i18n Key}} – LEER!
{{/test}}
{{/itemlist}}
```

### `if` und `ok`

`if` und `ok` sind identisch (Alias-Namen): Bei einem „wahren“ Wert wird der Block ausgeführt; leere Werte, `false` und die Zahl `0` lösen `{{else}}` aus. Sie nehmen genau **ein** Argument an; jeder andere nicht-leere Text zählt als wahr.

```
{{#if E.S.Pilot.Id}}
Pilot: {{E.S.Pilot.Name}}
{{else}}
Kein Pilot an Bord
{{/if}}

{{#ok E.S.Pilot.Id}}
Pilot: {{E.S.Pilot.Name}}
{{else}}
Kein Pilot an Bord
{{/ok}}
```

### Negation: `not`

```
{{#if (not E.S.Pilot.Id)}}
Kein Pilot an Bord
{{/if}}
```

> `not` ist ein Inline-Helper und funktioniert nur bei boolschen Werten und Zahlen (`0` → `True`, `1` → `False`, leer → `True`). Andere, nicht-nummerische Texte führen zu **leerer Ausgabe** (ohne Fehlermeldung); `{{#not}}…{{/not}}` als Block gibt es nicht.

### Reguläre Ausdrücke: `regex`

```
{{#regex Name 'Iron.*'}}
Gefunden: {{.}}
{{else}}
Kein Treffer
{{/regex}}
```

> `regex` nimmt genau zwei Argumente an (Text, Muster). Der Kontext in **beiden** Zweigen ist das Match-Objekt: `{{.}}` bzw. `{{Value}}` = der gefundenen Text, `{{Index}}` = Fundstelle. `{{else}}` läuft bei fehlendem Treffer. Der Zugriff auf Gruppen (`{{Groups}}`) ist im Template nicht möglich (der Template-Engine unterstützt keine Indexer-Properties).

---

## Anzeige-Features

### Datum & Uhrzeit: `datetime`

```
Targets:LCD Zeit
Aktuelle Zeit:
{{datetime}}                        ← Datum und Uhrzeit (Standard)
{{datetime 'HH:mm'}}                ← Nur Uhrzeit (z.B. 14:30)
{{datetime 'dd.MM.yyyy'}}           ← Nur Datum (z.B. 24.12.2024)
{{datetime 'dd MMM HH:mm:ss'}}      ← Kombiniert (z.B. 24 Dez 14:30:00)
{{datetime 'HH:mm' '+2'}}           ← Mit +2 Stunden Offset
```

[DateTime Format-Strings Dokumentation](https://docs.microsoft.com/en-us/dotnet/api/system.datetime.tostring?view=netframework-4.8)

### Scrollen: `scroll`

Wenn zu viele Items gleichzeitig auf einem LCD nicht passen:

```
Targets:LCD Inventar
{{#scroll 8 3}}
{{#items E.S 'Grosses Lager'}}
{{Count}}x {{i18n Key}}
{{/items}}
{{/scroll}}
```

Parameter: `{{#scroll AnzahlZeilen VerzögerungZyklen [SchrittweiteZeilen]}}`

```
{{#scroll 5 2 2}}    ← 5 sichtbare Zeilen, 2 Zyklen Pause, 2 Zeilen pro Schritt
```

> `scroll` rollt nur, wenn der Block mehr Zeilen liefert als `AnzahlZeilen`.

### Intervalle: `intervall`

Wechselt zwischen Inhalten nach einer festen Anzahl **Skript-Zyklen** (kein Zeitwert – bei InGame-Skripten dauert ein Zyklus ca. 1 Sekunde, bei SaveGame-Skripten ca. 10 Sekunden):

```
Targets:LCD Status
{{#intervall 5}}
Inhalt A (5 Zyklen lang)
{{else}}
Inhalt B (5 Zyklen lang)
{{/intervall}}
```

**Zwei Container abwechselnd anzeigen:**

```
Targets:LCD Kühlschränke
{{#intervall 3}}
Kühlschrank 1:
{{#items E.S 'Kühlschrank 1'}}
{{Count}}x {{i18n Key}}
{{/items}}
{{else}}
Kühlschrank 2:
{{#items E.S 'Kühlschrank 2'}}
{{Count}}x {{i18n Key}}
{{/items}}
{{/intervall}}
```

### Schriftfarbe: `color`

```
{{color 'ff0000'}}    ← Rot
{{color '00ff00'}}    ← Grün
{{color '0000ff'}}    ← Blau
{{color 'ffffff'}}    ← Weiß
{{color 'ffff00'}}    ← Gelb
```

### Hintergrundfarbe: `bgcolor`

```
{{bgcolor '000000'}}    ← Schwarz
{{bgcolor '1a1a1a'}}    ← Dunkelgrau
```

### Schriftgröße: `fontsize`

```
{{fontsize 8}}     ← Klein
{{fontsize 15}}    ← Mittel
{{fontsize 25}}    ← Groß
```

> `fontsize` nimmt genau ein Argument an und wirkt auf das gesamte folgende Script; ein Standardwert wird vom Mod nicht gesetzt (ohne Aufruf gilt die Standardgröße des Spiels).

### Fortschrittsbalken: `bar`

```
{{bar TankFuel 0 1000 20}}              ← Einfacher Balken (20 Zeichen breit)
{{bar TankFuel 0 1000 20 '█' '░'}}     ← Mit eigenen Füll-/Hintergrundzeichen
{{bar Count 0 500 15 '|' '-' 'r'}}     ← Rechtsbündig ('r')
```

> ⚠️ `min` wird nicht als Nullpunkt behandelt: Die Füllmenge berechnet sich aus dem Wert geteilt durch die Spanne `max-min` – `{{bar Value 10 20 10}}` füllt einen 10-Zeichen-Balken bei `Value = 15` komplett, und Werte außerhalb `min..max` ergeben einen leeren bzw. vollen Balken. Standardzeichen: `█` (Füllung) und `░` (Hintergrund).

### Praxisbeispiel: Blinkalarm bei niedrigem Treibstoff

```
Targets:LCD Alarm
{{#test TankFuel le 20}}
{{#intervall 1}}
{{color 'ff0000'}}⚠️ TREIBSTOFF KRITISCH!
{{else}}
{{color 'ffff00'}}⚠️ TREIBSTOFF KRITISCH!
{{/intervall}}
{{else}}
{{color '00ff00'}}✓ Treibstoff OK
{{/test}}
```

### Schrittweise Anzeige: `steps`

`steps` ist keine Schleife: Pro Skript-Zyklus wird genau **ein** Wert ausgegeben (`{{this}}`), danach wandert der Zähler weiter – nach allen Zyklen beginnt die Folge wieder von vorn. `Schritt` und `Verzögerung` sind optional: `{{#steps Start Ende}}` (1 Schritt pro Zyklus) oder `{{#steps Start Ende Schritt VerzögerungZyklen}}` – die Schrittweite pro Zyklus ist `Schritt`/`VerzögerungZyklen`.

> ⚠️ Die Ausgabe erfolgt durch Ganzzahldivision: `(1 + i·Schritt)/VerzögerungZyklen` (aufsteigend, `i` = 0, 1, 2 …). Bei aufsteigenden Läufen beeinflusst der Startwert die Ausgabe nicht, und der letzte Wert kann `Ende` um bis zu einen Schritt überschreiten – das Beispiel `0 100 10 2` liefert daher `0, 5, 10 … 105`.

```
{{#steps 0 100 10 2}}
Fortschritt: {{this}}%
{{/steps}}
```

### Zufallswerte: `random`

Gibt pro Zyklus eine zufällige ganze Zahl im Bereich `Start` (einschließlich) bis `Ende` (ausschließlich). Für ein Würfelergebnis daher `1 7` verwenden:

```
{{#random 1 7}}
Würfelergebnis: {{this}}
{{/random}}
```

---

## Berechnungen

### Grundrechenarten: `math` und `calc`

`math` ist ein **Block-Helper**: Das Ergebnis liegt im Block-Kontext und wird dort mit `{{.}}` ausgegeben. `calc` ist ein Inline-Helper, der das Ergebnis direkt schreibt und in Subexpressions `( … )` verwendet werden kann. **Operatoren müssen immer quotiert werden** – `*`, `/` und `%` ohne Anführungszeichen verschwinden im Handlebars-Parser. Pro Aufruf ist genau **ein Operator** möglich; für mehrere Rechen schritte die Aufrufe verschachteln.

```
{{#math Count '*' 5}}{{.}}{{/math}}                    ← Ergebnis als Text
{{#math TankFuel '/' TankFuelMax 2}}{{.}}{{/math}}     ← Division, 2 Nachkommastellen
{{bar (calc (calc TankFuel '/' TankMax 4) '*' 100) 0 100 20}}   ← zwei calc-Aufrufe verschachtelt
```

| Operator | Bedeutung |
|----------|-----------|
| `'+'` | Addition |
| `'-'` | Subtraktion |
| `'*'` | Multiplikation |
| `'/'` | Division |
| `'%'` | Modulo |

> ⚠️ Zahlenausgaben folgen der eingestellten Systemkultur (z.B. `0,25` bei de-DE). Liest ein Helper das Ergebnis einer Subexpression (z.B. `(calc …)` in `math`), wird das Dezimaltrennzeichen ignoriert – `0,25` wird zu `25`. Verwende für Zwischenwerte eine höhere `calc`-Genauigkeit (z.B. 4 Nachkommastellen).

### Weitere Mathematik-Funktionen

```
{{min A B}}       ← Kleinerer Wert der beiden
{{max A B}}       ← Größerer Wert der beiden
{{abs Value}}     ← Absoluter Wert
{{int Value}}     ← Ganzzahliger Anteil (Richtung Null gerundet)
```

### Distanz: `distance`

```
{{distance PosA PosB}}              ← Distanz zwischen zwei Vektoren
{{distance PosA PosB '{0:0.0}'}}    ← Mit Formatstring (muß {0} enthalten; eine Nachkommastelle)
```

### Vektoren: `vector`

`vector` ist ein Block-Helper und braucht genau drei Zahlen als Argumente. Der Vektor liegt im Block-Kontext und wird dort über `{{x}}`, `{{y}}` und `{{z}}` (Groß-/Kleinschreibung gleichgültig) ausgegeben:

```
{{#vector 100 200 300}}
Mein Vektor: {{x}} / {{y}} / {{z}}
{{/vector}}
```

### Spielzeit: `gameticks`

`gameticks` ist kein Function-Helper, sondern ein Datenwert des Script-Kontexts (`root.GameTicks`) – er gibt die Spieldauer in Ticks aus (20 Ticks = 1 Sekunde):

```
Spielzeit: {{gameticks}} Ticks
= {{#math gameticks '/' 20 0}}{{.}}{{/math}} Sekunden
= {{#math gameticks '/' 1200 1}}{{.}}{{/math}} Minuten
```

---

## Automatisierung: Verschieben & Befüllen

### Items verschieben: `move`

Verschiebt Items von einem Container in einen anderen (innerhalb oder zwischen Strukturen):

```
{{#move Item @root.E.S 'Ziellager'}}
{{Count}}x Item {{Id}}: {{Source}} → {{Destination}}
{{/move}}

{{#move Item @root.E.S 'Ziellager' 500}}{{/move}}   ← Maximal 500 im Zielcontainer lassen
```

`move` ist ein Block-Helper: Der Block wird pro ausgeführter Verschiebung einmal gerendert und liefert die Move-Info (`Count`, `Id`, `Source`, `Destination`). `{{else}}` läuft, wenn nichts verschoben wurde.

### Tanks befüllen: `fill`

Füllt Treibstoff-, O2- oder Pentaxid-Tanks auf:

```
{{#fill Item @root.E.S 'Fuel'}}{{/fill}}          ← Auf 100% auffüllen
{{#fill Item @root.E.S 'Fuel' 80}}{{/fill}}       ← Maximal auf 80% auffüllen
```

> Gültige Tanktypen: `'Oxygen'`, `'Fuel'` oder `'Pentaxid'`. Der 4. Parameter (Füllstandsgrenze 0–100) ist optional. Im Block liegt pro Auffüllung die Move-Info als Kontext.

**Praxisbeispiel: Automatische Treibstoff-Auffüllung**

```
Targets:LCD Tankstatus
=== Tankstatus ===
{{#items E.S 'Versorgungscontainer'}}
{{#test Key eq 'EnergyCell'}}
{{#fill this @root.E.S 'Fuel'}}{{/fill}}
Treibstoff wird nachgefüllt…
{{/test}}
{{/items}}
```

### Struktur abbauen: `deconstruct`

Baut eine **fremde** Struktur blockweise ab und legt die Teile in Container der eigenen Struktur:

```
{{#entitybyname 'Zielstruktur'}}
{{#deconstruct this 'Schrottlager'}}
Bearbeitet: {{CheckedBlocks}} / {{TotalBlocks}} Blöcke – Entfernt: {{RemovedBlocks}}
{{/deconstruct}}
{{/entitybyname}}
```

- `Entity`: Entity-Daten der Zielstruktur (z.B. aus `{{#entitybyname}}` oder `{{#entitiesbyid}}`) – die eigene Struktur wird nie abgebaut
- `Zielcontainer`: Ziel-Container der **eigenen** Struktur (Wildcards und mehrere Namen erlaubt)
- Optional 3. Parameter: alternativer Kern-Präfix (Standard `Core-Destruct`; in Elevated Scripts stattdessen eine numerische Entity-ID – sie muss der Entity-ID der Zielstruktur entsprechen, dann ist kein benannter Kern nötig)
- Optional 4. Parameter: Item-IDs, die ersatzlos entfernt statt eingelagert werden (`'4297,4298-4302'`)

> ⚠️ Der Kern der Zielstruktur muss `Core-Destruct-[ID]` heißen (ID = Entity-ID der Zielstruktur) und in `HarvestCoreTypes` (Configuration.json) gelistet sein.  
> Kosten: Standard 10 Geldkarten pro 10 Blöcke (`DeconstructSalary` in Configuration.json); das Gehalt wird aus dem **ersten Zielcontainer** bezahlt.  
> Im Block liegt `ProcessBlockData` als Kontext an (`Name`, `TotalBlocks`, `CheckedBlocks`, `RemovedBlocks`, `MinPos`/`MaxPos`); der Block wird pro bearbeitetem Block-Abschnitt (zeitbegrenzt über mehrere Zyklen) gerendert. Fehlt der Zielcontainer, der Kern oder das Gehalt, läuft der `{{else}}`-Block.

### Recycling: `recycle`

Wie `deconstruct`, gibt aber Rohstoffe laut Rezepten zurück:

```
{{#entitybyname 'Zielstruktur'}}
{{#recycle this 'Recyclinglager'}}
Bearbeitet: {{CheckedBlocks}} / {{TotalBlocks}} Blöcke – Entfernt: {{RemovedBlocks}}
{{/recycle}}
{{/entitybyname}}
```

> ⚠️ Kern muss `Core-Recycle-[ID]` heißen (alternativer Präfix als 3. Parameter möglich). Kosten: Standard 20 Geldkarten pro 10 Blöcke (`RecycleSalary` in Configuration.json). Kontext (`ProcessBlockData`) und `{{else}}`-Verhalten wie bei `deconstruct`. Optional 4. Parameter: Item-IDs, die ersatzlos entfernt werden (`'4297,4298-4302'`).

### Container leeren: `trashcontainer`

Löscht **unwiderruflich** alle Items in einem Container:

```
{{trashcontainer E.S 'Müll'}}
```

> ⚠️ Keine Wildcards erlaubt. Exakter Container-Name erforderlich!

### Pflanzen ernten: `harvest`

`harvest` ist ein **Block-Helper**: Der Body wird pro gefundener Pflanze mit den Ernte-Informationen der Konfiguration (`{{Name}}`, `{{DropOnHarvestId}}`, `{{DropOnHarvestCount}}`) als Kontext gerendert:

```
{{#devices E.S 'Planter*'}}
{{#harvest E.S this 'Zielcontainer' gx gy gz true}}
{{Name}} geerntet
{{else}}
Kein Ernteergebnis oder zu wenig Gärtner-Gehalt
{{/harvest}}
{{/devices}}
```

Parameter: `struktur` – `Pflanz-Gerätenamen` (Wildcards erlaubt) – **`Zielcontainer` (Pflicht)** – Gärtner-Position `gx gy gz` – optional `true` (tote Pflanzen ebenfalls entfernen, Gehalt ×100).

> An der Position `gx gy gz` muss ein Block eines Gärtner-Geräts stehen; zusätzlich Geld im Zielcontainer als Bezahlung nötig (Standard 10 Geldkarten je Ernte, `GardenerSalary` in Configuration.json). Fehlende Geräte, Gärtner oder Container werden als Fehlertext ausgegeben; `{{else}}` läuft bei zu wenig Gehalt oder fehlendem Ernteergebnis.

### Pflanzen aufnehmen & wieder einpflanzen

```
{{#pickupplants E.S Device 'Zielcontainer' gx gy gz}}   ← Pflanzen aufnehmen (Gehalt ×10)
{{Name}} aufgenommen
{{/pickupplants}}

{{#replantplants E.S 'Zielcontainer'}}                  ← Wieder einpflanzen (nutzt den Pick-up-Cache; nur ohne Playfield-Wechsel!)
{{Id}} an {{X}}/{{Y}}/{{Z}} neu eingepflanzt
{{else}}
Kein Pick-up-Cache aus einem vorherigen pickupplants
{{/replantplants}}
```

---

## Lichter steuern

### Lichter auswählen: `lights`

```
{{#lights E.S 'AlarmLicht*'}}
  {{lightcolor this 'ff0000'}}
{{/lights}}
```

### Licht-Einstellungen im Überblick

| Befehl | Beschreibung |
|--------|-------------|
| `{{lightcolor light 'ff0000'}}` | Farbe setzen (RGB Hex) |
| `{{lightblink light 1 0.5 0}}` | Blinken: Intervall(s), Länge(s), Offset(s) |
| `{{lightintensity light 1.5}}` | Helligkeit setzen |
| `{{lightrange light 10}}` | Reichweite setzen |
| `{{lightspotangle light 45}}` | Spotwinkel setzen |
| `{{lighttype light 'Spot'}}` | Typ: `Spot`, `Directional`, `Point`, `Area`, `Rectangle`, `Disc` |

### Praxisbeispiel: Alarm-Beleuchtung

```
Targets:LCD LichtStatus
{{#test TankFuel le 100}}
{{#lights E.S 'AlarmLicht*'}}
{{lightcolor this 'ff0000'}}
{{lightblink this 1 0.5 0}}
{{/lights}}
⚠️ Treibstoff niedrig!
{{else}}
{{#lights E.S 'AlarmLicht*'}}
{{lightcolor this '00ff00'}}
{{lightblink this 0 0 0}}
{{/lights}}
✓ Alles OK
{{/test}}
```

---

## Geräte steuern

### Geräte nach Namen auswählen: `devices`

```
{{#devices E.S 'Generator*'}}
{{setactive this true}}
{{/devices}}
```

### Geräte nach Typ: `devicesoftype`

Gültige Gerätetypen: `Container`, `AmmoCntr`, `Fridge`, `HarvestCntr`, `LCD`, `Light`, `Portal`, `Teleporter` (mehrere: `'Container;Fridge'`):

```
{{#devicesoftype E.S 'Light'}}
{{lightcolor this 'ff0000'}}
{{/devicesoftype}}
```

### Gerät ein-/ausschalten: `setactive`

```
{{setactive Device true}}     ← Einschalten
{{setactive Device false}}    ← Ausschalten
```

### Sperrstatus prüfen: `islocked`

Prüft, ob ein Gerät an einer Strukturposition durch ein anderes Skript blockiert ist. Als zweites Argument wird eine **Position (x y z)** oder ein Block-Datensatz akzeptiert (z.B. `this` aus `{{#block}}` oder `{{#devices}}`) – kein Gerätename:

```
{{#islocked E.S 2 6 0}}
Gerät ist gesperrt
{{else}}
Gerät ist frei
{{/islocked}}
```

---

## Entitätszugriff

Fremde Strukturen (und andere Entitäten des Playfields) auffinden – alle vier Helfer sind Block-Helfer und liefern `EntityData` (`Id`, `Name`, `Distance`, `Position`, …).

### Entität beim Namen suchen: `entitybyname`

```
Targets:LCD Nachbarschiff
{{#entitybyname 'Bergungsschiff'}}
Gefunden: {{Name}} ({{Id}}), Entfernung {{Distance}}
{{else}}
Keine Struktur mit exakt diesem Namen in Reichweite
{{/entitybyname}}
```

Parameter: `{{#entitybyname Name [MaxEntfernung]}}`
- Exakter Name (keine Wildcards). Für Wildcards `entitiesbyname` verwenden.
- `MaxEntfernung` optional: kann den Konfigurationswert `EntityAccessMaxDistance` (Standard 500) nur unterschreiten.
- Ohne `MaxEntfernung`: Elevated-Scripts ohne Limit, alle anderen bis `EntityAccessMaxDistance`.
- `EntityAccessMaxDistance = 0` deaktiviert die Entitäts-Tags vollständig (weder Block noch `{{else}}`).
- Im Block ist der Kontext die gefundene Entität.

### Entitäten suchen (Wildcards): `entitiesbyname`

```
{{#entitiesbyname 'Basis*'}}
{{#each this}}
{{Name}} ({{Id}}) – {{Distance}}
{{/each}}
{{/entitiesbyname}}
```

Parameter: `{{#entitiesbyname Namen [MaxEntfernung] [Typen]}}`
- Wildcards: `*`, `Basis*`, `*station*`, Liste mit `;` oder `,` (`'Basis*;Festung*'`), Groß-/Kleinschreibung egal.
- Kontext ist ein **Array** → mit `{{#each this}}` oder `{{#sortedeach this 'Distance'}}` verarbeiten.
- `MaxEntfernung`: ohne Elevated max. `EntityAccessMaxDistance`; mit Elevated unbegrenzt.
- `Typen` (z.B. `'BA;SV'`) ist **nur in Elevated-Scripts** erlaubt und durchsucht alle Entitäten des Playfields.

### Entität nach ID: `entitybyid`

```
{{#entitybyid 4297}}
{{Name}} ({{Id}}) – {{Distance}}
{{else}}
Nicht gefunden
{{/entitybyid}}
```

Parameter: `{{#entitybyid ID}}` – genau ein Argument (numerisch). Kein Entfernungslimit.

> ⚠️ Ein nicht-numerisches Argument überspringt den Tag komplett – weder Block noch `{{else}}` wird ausgeführt.

### Entitäten nach ID: `entitiesbyid`

```
{{#entitiesbyid '4297;4299'}}
{{#each this}}{{Name}} ({{Id}}) – {{Distance}}{{/each}}
{{else}}
Keine dieser Entitäten gefunden
{{/entitiesbyid}}
```

Parameter: `{{#entitiesbyid IDs}}` – genau ein Argument, IDs mit `;` oder `,` getrennt, Wildcards möglich (`'429*'`). Kein Entfernungslimit.

**Positionen umrechnen:** `{{#structtoglobalpos E.S x y z}}` (Struktur → Welt) und `{{#globaltostructpos E.S wx wy wz}}` (Welt → Struktur, vier Argumente) arbeiten mit denselben Entitäts-/Strukturdaten – siehe [Positions-Funktionen](#positions-funktionen).

---

## Signale

### Alle Signale einer Struktur: `signals`

```
{{#signals E.S 'Signal*'}}
{{#each this}}
Signal: {{Name}} - Status: {{State}}
{{/each}}
{{/signals}}
```

Gibt alle Signale (ControlPanel + Block-Signale) zurück, die dem Namensmuster entsprechen, **sortiert nach Name**. Der Block-Kontext ist die Liste der Signale – die einzelnen Signale sind über `{{#each this}}` erreichbar und haben die Eigenschaften `Name`, `State`, `Index` und `BlockPos`. Gibt es keine Treffer, läuft der `{{else}}`-Block.

> ⚠️ **Hinweis zum Namen:** Bei Block-Signalen liefert `Name` den intern vollständigen Signalnamen – ohne den Anzeigename-Präfix (Basisname), den das Spiel anzeigt. Der im LCD angezeigte Name kann daher vom im Spiel gesetzten Namen abweichen.

### Signalstatus lesen: `getsignal`

```
{{#getsignal E.S 'MeinSignal'}}
Signal Status: {{.}}
{{/getsignal}}
```

Der Kontext ist der Signalstatus (`True`/`False`), der Block wird immer gerendert – auch bei unbekanntem Signalnamen (dann mit leerem Wert, ohne `{{else}}`).

### Schalter lesen/setzen

`getswitch` übergibt **einen einzelnen** Block-Datensatz, `getswitches` eine **Liste** (mit `{{#each this}}`) – jeweils mit den Eigenschaften `SwitchState`, `CustomName` und `Position` (`{{Position.X}}`/`{{Position.Y}}`/`{{Position.Z}}`); `setswitch` ist ein Inline-Helper:

```
{{#getswitch E.S 'MeinSchalter'}}
Schalter: {{CustomName}} = {{SwitchState}}
{{else}}
Schalter nicht gefunden
{{/getswitch}}

{{#getswitches E.S 'Schalter*'}}
{{#each this}}
{{CustomName}} = {{SwitchState}}
{{/each}}
{{/getswitches}}

{{setswitch E.S 'MeinSchalter' true}}     ← Schalter setzen
{{setswitch E.S 'MeinSchalter' false}}
```

> `setswitch` sucht Geräte-Namen **und** Block-Signalnamen; alles außer `true` wird als `false` gesetzt. ⚠️ In SinglePlayer-Skripten ist `setswitch` ein No-Op (ohne Ausgabe).

### Signal-Events abfragen: `signalevents`

```
{{#signalevents 'Signal1;Signal2'}}
{{#each this}}
Signal {{Name}} ausgelöst von {{TriggeredByPlayer.Name}} um {{TimeStamp}}
{{/each}}
{{else}}
Keine Events seit dem letzten Aufruf
{{/signalevents}}
```

Der Block läuft pro gefundenem Signalnamen, der Kontext ist die Liste der Ereignisse dieses Signals (neuestes zuerst) – die Ereignisse selbst über `{{#each this}}` ansprechen (`Name`, `State`, `TimeStamp`, `TriggeredByPlayer`, `TriggeredByEntityId`). Ohne Elevated-Script ist `TriggeredByPlayer` auf `Id` und `Name` beschränkt; der Pro-Signal-Speicher fasst max. 10 Events.

### Trigger wenn Signal wechselt: `triggerifsignalgoes`

```
{{#triggerifsignalgoes 'Türsensor' true}}
Tür wurde geöffnet von {{TriggeredByPlayer.Name}}!
{{/triggerifsignalgoes}}
```

`triggerifsignalgoes` nimmt genau zwei Argumente an (Signalname, gewünschter Zustand) und ist ein **Flankenauslöser**: der Block wird nur gerendert, wenn der Signalzustand sich seit dem letzten Skript-Zyklus geändert hat – höchstens ein Event pro Zyklus (Kontext = das Signal-Event, Eigenschaften wie bei `signalevents`). Ein `{{else}}` läuft nur, wenn gar kein Signalname übereinstimmt; bei passendem Signal ohne Zustandswechsel wird nichts gerendert.

### Stoppuhr: `stopwatch`

```
Targets:LCD Rennzeit
{{#stopwatch 'RennStart' 'RennZiel' 'Reset'}}
{{Pos}}. {{Name}} — {{TimeTaken}}
{{/stopwatch}}
```

`stopwatch` erwartet Start-, Stopp- (und optional Reset-)Signalnamen. Start-/Stopp-/Reset-Events werden beim Auslesen **verbraucht** (jedes Event zählt nur einmal). Der Block läuft pro Eintrag des Rankings; Kontext: `Pos`, `Name`, `Start`, `Stop`, `TimeTaken`, `BestTimeTaken`. Laufende Messungen laufen bis zur aktuellen Zeit weiter; ist das Ranking leer, läuft `{{else}}`.

---

## Teleporter-Steuerung

Teleporter-Geräte können per Script ausgelesen und konfiguriert werden.

> ⚠️ Alle `set*`-Teleporter-Befehle sind nur in **Elevated Scripts** erlaubt!

### Teleporter auflisten: `teleporters`

```
{{#teleporters E.S 'Teleporter*'}}
Name: {{DeviceName}}
Ziel: {{Destination}}
Playfield: {{Playfield}}
{{/teleporters}}
```

Jedes Teleporter-Objekt hat folgende Eigenschaften aus `ITeleporterData`:

| Eigenschaft | Beschreibung |
|-------------|-------------|
| `DeviceName` | Name des Teleporter-Geräts |
| `Destination` | Zielname |
| `Target` | Ziel-Entity-Name |
| `Playfield` | Ziel-Playfield |
| `SolarSystemName` | Ziel-Sonnensystem |
| `Origin` | Herkunfts-Byte |

### Teleporter konfigurieren (nur Elevated)

```
{{setteleporter E.S 'Teleporter1' 'ZielName'}}
{{setteleporterdevicename E.S 'Teleporter1' 'NeuerGeräteName'}}
{{setteleportertarget E.S 'Teleporter1' 'ZielEntity'}}
{{setteleporterplayfield E.S 'Teleporter1' 'Akua'}}
{{setteleporterorigin E.S 'Teleporter1' 3}}
```

| Befehl | Argumente | Beschreibung |
|--------|-----------|-------------|
| `setteleporter` | structure name destination | Teleporter-Ziel setzen |
| `setteleporterdevicename` | structure name devicename | Gerätename ändern |
| `setteleportertarget` | structure name target | Ziel-Entity setzen |
| `setteleporterplayfield` | structure name playfield | Ziel-Playfield setzen |
| `setteleporterorigin` | structure name origin | Origin-Byte setzen |

---

## Chat & Teleport

### Chat-Nachricht an Fraktion/Eigentümer

```
{{chat 'Server' 'Dein Treibstoff ist fast leer!'}}
```

Parameter: `{{chat sender text}}` – genau zwei Argumente. Die Nachricht geht an die Fraktion der Struktur (bzw. bei Spielern ohne Fraktion an den Eigentümer).

### Chat bei Signal: `chatbysignal`

> ⚠️ Setzt ein aktuelles Signal-Event voraus: die Nachricht geht an den Spieler, der das Signal zuletzt ausgelöst hat – ohne passendes Event passiert nichts.

```
{{#chatbysignal 'EintrittsSensor' 'Basis'}}
Willkommen auf unserer Basis, {{Name}}!
{{/chatbysignal}}
```

Parameter: `{{#chatbysignal SignalName sender}}` – genau zwei Argumente; der Block-Inhalt (mit umgebrochenen Zeilen) ist die Nachricht. Der Block-Kontext ist der ausgelöste Spieler, allerdings nur mit eingeschränkten Daten (`Name`, `Id`).

### Admin-Chat (nur Elevated/Admin-Scripte)

```
{{chatglobal 'Servermeldung' 'Wartung in 10 Minuten!'}}
{{chatserver 'System' 'Server läuft normal'}}
{{chatplayer PlayerId 'System' 'Private Nachricht'}}
{{chatfaction FactionId 'System' 'Fraktionsmeldung'}}
```

### Spieler teleportieren: `teleportplayer`

```
{{#devices E.S 'TeleportPad'}}
{{teleportplayer Player this}}                     ← Zu einem Device auf der Struktur
{{/devices}}

{{#vector 100 200 -500}}
{{teleportplayer Player this 'PlayfieldName'}}    ← Koordinaten als Vector3 (nur Elevated!)
{{/vector}}

{{teleportplayer Player 100 200 -500}}             ← Zu Weltkoordinaten (nur Elevated!)
```

Zwei Argumente sind Pflicht (Spieler, Ziel). Ziel: ein Block-Datensatz (z.B. `this` aus `{{#devices}}`) ohne Elevated erlaubt; `Vector3` (`this` aus `{{#vector}}` oder Eigenschaften wie `{{Pos}}`) und `x y z`-Weltkoordinaten nur in Elevated Scripts. Playfield-Name: direkt nach Block- oder `Vector3`-Ziel (3. Argument) oder nach `x y z` (5. Argument) – nur in Elevated Scripts.

---

## Dialoge

### Einfacher Dialog: `dialog`

```
{{#dialog Player 'Titel' 'Nachricht' 'OK;Abbrechen'}}
{{Player.Name}} hat Button {{ButtonIdx}} gewählt
{{/dialog}}
```

Parameter: `{{#dialog Spieler|SpielerId|SignalName Titel Nachricht Schaltflächen [EnterButtonNr] [EscButtonNr] [MaxZeichen] [Vorlage] [SchliessenBeiLink] [DialogDaten] [Platzhalter]}}` – Titel, Nachricht und Schaltflächen sind Pflicht (mindestens vier Argumente). Die Schaltflächen werden mit **Semikolon** getrennt. Als 1. Argument geht ein Spieler-Datensatz, eine Spieler-ID oder ein Signalname (Dialog erscheint beim Spieler, der das Signal ausgelöst hat). Der Block wird erst gerendert, sobald das Ergebnis vorliegt (im Folgezyklus; Kontext: `ButtonIdx`, `Link`, `PlayerInput`, `Player`, `DialogData`).

### Dialog mit Inhalt aus dem Block: `dialogbox`

```
{{#dialogbox 'TürSignal' 0}}
{{Player.Name}} hat Button {{ButtonIdx}} gewählt
{{else}}
Bitte wählen
Möchtest du eintreten?
Ja;Nein;Abbrechen
{{/dialogbox}}
```

Hier kommt der Dialog-Inhalt aus dem `{{else}}`-Block (Kontext dort: der Spieler-Datensatz): erste Zeile = Titel, letzte Zeile = Schaltflächen (mit `;` getrennt), Zeilen dazwischen = Text. Der Haupt-Block rendert das Ergebnis (Kontext: `ButtonIdx`, `Link`, `PlayerInput`, `Player`, `DialogData`). Parameter: `{{#dialogbox Spieler|SpielerId|SignalName EnterButtonNr [EscButtonNr] [MaxZeichen] [Vorlage] [DialogDaten] [Platzhalter] [SchliessenBeiLink]}}` – nach dem 1. Argument ist die Enter-Button-Nummer Pflicht (`0` = keine Verknüpfung); `SchliessenBeiLink` ist standardmäßig `true`.

---

## JSON & Datenstrukturen

```
{{#fromjson '{"name":"Test","value":42}'}}
Name: {{name}}, Wert: {{value}}
{{/fromjson}}

{{tojson SomeObject}}         ← Objekt als JSON-String ausgeben (Inline-Helper)

{{#jsontodictionary jsonStr}}
{{#each this}}
{{Key}}: {{Value}}
{{/each}}
{{/jsontodictionary}}
```

`fromjson` und `jsontodictionary` sind Block-Helfer: Das geparste Objekt wird zum Block-Kontext.

### Daten zwischenspeichern

```
{{set 'meinKey' SomeData}}                ← Temporär (aktueller Script-Durchlauf)
{{#use @root.Data.meinKey}}...{{/use}}    ← Abrufen

{{setcache 'meinKey' SomeData}}           ← Persistiert zwischen Aufrufen
{{#use @root.CacheData.meinKey}}...{{/use}}       ← Abrufen
```

**Block-Inhalt als Datenwert speichern:**

```
{{#setblock 'meinKey'}}
Berechneter Inhalt: {{#math TankFuel '/' TankFuelMax 1}}{{.}}{{/math}}%
{{/setblock}}
{{#use @root.Data.meinKey}}...{{/use}}

{{#setcacheblock 'meinKey'}}
{{i18n Key}}
{{/setcacheblock}}
{{#use @root.CacheData.meinKey}}...{{/use}}
```

`setblock` und `setcacheblock` sind wie `set`/`setcache`, speichern aber den **gerenderten Inhalt** des inneren Blocks statt eines übergbenen Werts.

### Arrays und Dictionaries

```
{{#createarray}}
{{set this 'Wert1'}}
{{set this 'Wert2'}}
Erster Wert: {{lookup this 0}}
{{/createarray}}

{{#createdictionary}}
{{set this 'schlüssel' 'wert'}}
{{/createdictionary}}

{{#concatarrays Array1 Array2}}   ← Arrays (oder Dictionaries) kombinieren, Ergebnis im Block
{{#each this}}{{this}} {{/each}}
{{/concatarrays}}

{{#loop Array}}...{{/loop}}       ← Über Array/Dictionary iterieren
```

`createarray` und `createdictionary` sind Block-Helfer: Das neue Array bzw. Dictionary ist der Block-Kontext (`this`) und kann im Block mit `set` befüllt werden. `concatarrays` ist ebenfalls ein Block-Helper – das kombinierte Ergebnis liegt im Block; Arrays und Dictionaries lassen sich nicht mischen. Ist das Ergebnis leer, läuft der `{{else}}`-Block.

### Eintrag entfernen: `removeitem` und `removekey`

```
{{#createarray}}
{{set this 'Alpha'}}
{{set this 'Beta'}}
{{removeitem this 'Alpha'}}       ← Wert 'Alpha' aus der Liste entfernen
{{#each this}}{{this}} {{/each}}
{{/createarray}}

{{removekey Dictionary 'schlüssel' 0}}   ← Schlüssel aus einem Dictionary entfernen
```

`removeitem` erwartet genau zwei Argumente (Liste, Wert) und wirkt auf `List<object>` (z.B. aus `createarray`). `removekey` erwartet drei Argumente (Dictionary, Schlüssel, Wert) – der dritte wird nicht ausgewertet, muss aber übergeben werden. Als Dictionary ist nur ein echtes `Dictionary<string, object>` (z.B. aus externen Daten) kompatibel – die von `createdictionary` und `jsontodictionary` erzeugten Dictionaries verwenden andere Typen und führen bei `removekey` zu einer Fehlermeldung.

### Array-Eintrag abrufen: `lookupblock`

`lookupblock` ist wie `lookup`, übergibt aber den Eintrag als Objekt in einen Template-Block. Es werden Arrays, Listen, Match-Gruppen und Dictionaries (Schlüssel-Zugriff) unterstützt; existiert der Eintrag nicht, läuft der `{{else}}`-Block:

```
{{#createarray}}
{{set this 'Alpha'}}
{{set this 'Beta'}}
{{#lookupblock this 0}}
Erster Eintrag: {{.}}
{{/lookupblock}}
{{/createarray}}
```

---

## Fliegen

> ⚠️ Spielverhalten: Bewegung nur, wenn **kein Pilot** das Schiff steuert und die **Triebwerke eingeschaltet** sind.

```
{{moveto 1000 200 -500}}    ← In Richtung/Vektor (X Y Z) fliegen
{{moveforward 10}}          ← Mit Geschwindigkeit 10 vorwärts fliegen
{{movestop}}                ← Bewegung stoppen
```

> Die Tags geben zusätzlich einen Steuer-Text auf dem LCD aus (z.B. `move to (…)`). `moveto` akzeptiert entweder drei Zahlen (X Y Z) oder einen Vektor-Datensatz als einzelnes Argument.

---

## Datenbankzugriff

Zugriff auf die `global.db` SQLite-Datenbank des Savegames:

```
{{#db 'Entities' 5 '+name'}}
{{#each this}}
{{Entities.name}} ({{Entities.entityid}})
{{/each}}
{{/db}}
```

> Der Block-Kontext von `db` ist die **Liste** aller Ergebniszeilen – die Zeilen werden erst durch `{{#each this}}` einzeln erreichbar. Jede Zeile ist nach Tabellennamen gruppiert, Spalten werden daher über `{{Tabellenname.Spaltenname}}` angesprochen (z.B. `{{Entities.name}}`). `Top` ist standardmäßig 100; liefert die Query keine Zeilen, läuft der `{{else}}`-Block.

**Syntax:** `{{#db QueryName [Top] [OrderBy] [AdditionalWhereAnd] [Parameter]}}` – `OrderBy` als `'+Spalte'` oder `'-Spalte'`; weitere `[Parameter]`-Argumente stehen im SQL als `@1`, `@2`, … zur Verfügung.

**Vordefinierte Abfragen** (nicht-elevated Skripte können nur die Player-Queries nutzen; in Elevated Scripts ist `Entities` zusätzlich als erweiterte Fassung verfügbar):

| Query | Inhalt |
|-------|--------|
| `Entities` | Eigene Strukturen |
| `DiscoveredPOIs` | Entdeckte POIs |
| `TerrainPlaceables` | Platzierte Terrain-Objekte |
| `TerrainPlaceablesRes` | Terrain-Objekte mit Ressourcen |
| `Playfields` | Bekannte Playfields |
| `PlayfieldResources` | Ressourcen auf Playfields |
| `PlayerData` | Spieler-Daten |
| `Bookmarks` | Lesezeichen |

**Standard-Parameter in Queries:**

| Parameter | Wert |
|-----------|------|
| `@PlayerId` | ID des Piloten |
| `@FactionId` | Fraktions-ID |
| `@FactionGroup` | Fraktionsgruppe (int) |
| `@EntityId` | Struktur-ID |

Zum Erkunden der `global.db` empfiehlt sich der [SQLiteBrowser](https://sqlitebrowser.org/); eigene Queries werden in die Konfiguration eingetragen.

### Beispiele vordefinierter Queries

In der Konfigurationsdatei sind eigene SQL-Queries konfigurierbar; zwei vordefinierte Beispiele der Spieler-Stufe:

**Entities:**

```sql
SELECT * FROM Structures 
JOIN Entities ON Structures.entityid = Entities.entityid
JOIN Playfields ON Entities.pfid = Playfields.pfid
JOIN SolarSystems ON SolarSystems.ssid = Playfields.ssid
WHERE (isremoved = 0 AND (facgroup = 0 OR facgroup = 1) AND (facid = @PlayerId OR facid = @FactionId)) {additionalWhereAnd}
```

**PlayerData:**

```sql
SELECT * FROM PlayerData 
JOIN Entities ON Entities.entityid = PlayerData.entityid
JOIN Playfields ON Playfields.pfid = PlayerData.pfid
JOIN SolarSystems ON SolarSystems.ssid = Playfields.ssid
WHERE ((Entities.facgroup = 0 OR Entities.facgroup = 1 OR facgroup = 0 OR facgroup = 1)
  AND (Entities.facid = @PlayerId OR facid = @PlayerId OR Entities.facid = @FactionId OR facid = @FactionId))
  {additionalWhereAnd}
```

---

## Externe Daten (AddOn DLLs)

Externe Daten aus anderen Mods oder DLLs abrufen:

```
{{#external 'MaxWarp'}}
Maximale Sprungreichweite: {{.}}
{{/external}}
```

### DLL bereitstellen

Die DLL muss das `IMod`-Interface mit einem `ScriptExternalDataAccess`-Property implementieren:

```csharp
public class ExternalDataAccess : IMod
{
    public IDictionary<string, Func<IEntity, object[], object>> ScriptExternalDataAccess { get; }

    public ExternalDataAccess()
    {
        ScriptExternalDataAccess = new Dictionary<string, Func<IEntity, object[], object>>()
        {
            ["Navigation"] = (entity, args) => entity?.Structure?.Pilot?.Id > 0 ? Navigation(entity) : null,
            ["MaxWarp"   ] = (entity, args) => entity?.Structure?.Pilot?.Id > 0 ? (object)MaxWarp(entity) : null,
        };
    }
}
```

DLL-Pfad in der Konfigurationsdatei registrieren (Basispfad = Mod-Verzeichnis im Savegame):

```json
"AddOnAssemblies": [
    "..\\EmpyrionGalaxyNavigator\\EmpyrionGalaxyNavigatorDataAccess.dll"
]
```

![](Screenshots/AddOnAssembly.png)

---

## SaveGame-Scripte

Scripte können direkt im SaveGame-Verzeichnis hinterlegt werden:

`[SaveGame]\Mods\EmpyrionScripting\Scripts\`

Dieser Pfad ist über `@root.MainScriptPath` abrufbar.

**Script-Auflösung nach Priorität:**

1. `EntityId` (z.B. `12345.hbs`)
2. `PlayfieldName\EntityName` (z.B. `Akua\MeinSchiff.hbs`)
3. `PlayfieldName\EntityType` (z.B. `Akua\CV.hbs`)
4. `EntityName` (z.B. `MeinSchiff.hbs`)
5. `EntityType` (z.B. `BA.hbs`)
6. `PlayfieldName` (z.B. `Akua.hbs`)
7. Direkt im Verzeichnis

> EntityType: `BA` (Base), `CV` (Capital Vessel), `SV` (Small Vessel), `HV` (Hover Vessel)

### Datei-Operationen (nur SaveGame-Scripte)

```
{{#readfile @root.MainScriptPath 'config.txt'}}
Zeile 1: {{lookup this 0}}
{{else}}
Datei nicht gefunden
{{/readfile}}

{{#writefile @root.MainScriptPath 'ausgabe.txt'}}
Inhalt der Datei
{{/writefile}}

{{#writefile @root.MainScriptPath 'protokoll.txt' true}}
Appenden (Datei wird angehängt statt überschrieben)
{{/writefile}}

{{#fileexists @root.MainScriptPath 'config.txt'}}
Datei existiert!
{{/fileexists}}

{{#filelist @root.MainScriptPath '*.hbs' true}}
{{#each this}}
{{this}}
{{/each}}
{{/filelist}}
```

Parameter: `{{#writefile dir filename [append]}}` – `append` (Standard `false`) hängt den Inhalt an die Datei an. `filelist` übergibt die Dateinamens-Liste als Block-Kontext (Zugriff über `{{#each this}}`); das dritte Argument aktiviert die rekursive Suche.

### Nachricht an Spieler senden: `sendmessagetoplayer`

Sendet eine Server-Chatnachricht direkt an einen einzelnen Spieler (nur SaveGame-Scripte):

```
{{#sendmessagetoplayer PlayerId}}
Hallo, dein Schiff ist in einer Gefahrenzone!
{{/sendmessagetoplayer}}
```

Der innere Block wird als Nachrichtentext gerendert. `PlayerId` ist die numerische Entity-ID des Spielers.

### Block-Eigenschaften ändern (nur SaveGame-Scripte)

```
{{setdamage Block 100}}     ← Schaden eines Blocks auf 100 setzen
{{settype Block 4297}}      ← Block-Typ-ID ändern
```

---

## Elevated Scripte

Erweiterte Berechtigungen für Scripte in SaveGame-Verzeichnissen oder auf Admin-Strukturen:

```
{{#lockdevice E.S 2 6 0}}             ← Gerät sperren (Block-Helper; x y z oder Block-Datensatz)
Gerät ist gesperrt
{{else}}
Anderes Script hält das Gerät gesperrt
{{/lockdevice}}

{{#devices E.S 'Container*'}}
{{additems this 4297 100}}            ← 100x IronOre hinzufügen (this = Block des Containers)
{{removeitems this 4297 50}}          ← 50x IronOre entfernen
{{/devices}}

{{#replaceblocks Entity '4297' 0}}    ← Blöcke mit Item-ID 4297 durch Block 0 ersetzen (= löschen)
{{CheckedBlocks}} / {{TotalBlocks}} Blöcke verarbeitet
{{/replaceblocks}}

{{settype Block TypeId}}              ← Block-Typ ändern (nur SaveGame)
{{setdamage Block 100}}               ← Schaden setzen (nur SaveGame)
```

> `lockdevice` sperrt nur alle `DeviceLockOnlyAllowedEveryXCycles` Zyklen wirksam. Bei `additems`/`removeitems` muss der Container ein Block-Datensatz sein (z.B. `this` aus `{{#devices}}` oder `{{#block}}`). `replaceblocks` braucht die Entity-Daten der Zielstruktur (Elevated).

---

## Script-Priorisierung

Wenn viele Scripte auf einer Struktur laufen, kann die Ausführungshäufigkeit gesteuert werden:

```
Script:MeinScript         ← Jeder Zyklus (nur wenn LCD eingeschaltet)
0Script:MeinScript        ← Wie oben
1Script:MeinScript        ← Jeder Zyklus (auch wenn LCD ausgeschaltet!)
3Script:MeinScript        ← Jeden 3. Zyklus
5Script:MeinScript        ← Jeden 5. Zyklus
```

**Ausführungsreihenfolge mit Prioritäten 1, 3, 4:**

```
Zyklus 1: Script(1), Script(3), Script(4) — alle laufen
Zyklus 2: Script(1)
Zyklus 3: Script(1), Script(3)
Zyklus 4: Script(1), Script(4)
Zyklus 5: Script(1)
Zyklus 6: Script(1), Script(3)
...
```

| Priorität | Ausführung | LCD muss eingeschaltet sein |
|-----------|-----------|--------------------------|
| 0 oder keine | Jeden Zyklus | **Ja** |
| 1–9 | Jeden N-ten Zyklus | **Nein** |

---

## C# Scripting Interface

Neben Handlebars-Templates können Scripte auch in **C#** geschrieben werden. Dafür muss die Dateiendung `.cs` statt `.hbs` verwendet werden.

### Script-Typen

| Dateiendung | Sprache | Beschreibung |
|-------------|---------|-------------|
| `.hbs` | Handlebars-Template | Standard-Scripting |
| `.cs` | C# (Roslyn-kompiliert) | Vollständige C#-Logik |
| `.dll` | Kompilierte Assembly | Vorkompilierte DLL |

> 💡 **Vorteil von C#-Scripten:** Komplexe Logik, Schleifen, eigene Klassen, Typ-Sicherheit. **Nachteil:** Benötigt Grundkenntnisse in C#.

### C#-Script Grundstruktur

Ein C#-Script implementiert eine `Run`-Methode, die von der Mod aufgerufen wird:

```csharp
using EmpyrionScripting.Interface;

public class MyScript
{
    public static void Run(IScriptModData root)
    {
        var csRoot = root.CsRoot;

        // Alle Items im Container lesen
        var items = csRoot.Items(root.E.S, "MeinContainer");

        // Ausgabe auf LCD
        var output = new System.Text.StringBuilder();
        foreach (var item in items)
            output.AppendLine($"{item.Count}x {item.Name}");

        // Auf allen LCD-Panels mit passendem Namen anzeigen
        var displays = csRoot.Devices(root.E.S, "LCD*");
        foreach (var lcd in csRoot.GetDevices<Eleon.Modding.ILcd>(displays))
            lcd.SetText(output.ToString());
    }
}
```

### `IScriptModData` — Der Root-Context (`@root`)

Jedes C#-Script erhält ein `IScriptModData`-Objekt als Einstiegspunkt:

| Eigenschaft | Typ | Beschreibung |
|-------------|-----|-------------|
| `E` | `IEntityData` | Die aktuelle Entität (Schiff/Basis) |
| `P` | `IPlayfieldData` | Das aktuelle Playfield |
| `CsRoot` | `ICsScriptFunctions` | C#-Hilfsfunktionen (Äquivalent zu Handlebars-Helfern) |
| `Data` | `ConcurrentDictionary<string,object>` | Temporärer Datenspeicher (wie `{{set}}`) |
| `CacheData` | `ConcurrentDictionary<string,object>` | Persistenter Cache (wie `{{setcache}}`) |
| `Ids` | `Dictionary<string,string>` | Vordefinierte ID-Listen |
| `GameTicks` | `ulong` | Aktuelle Spielzeit in Ticks |
| `CycleCounter` | `int` | Script-Ausführungszähler |
| `IsElevatedScript` | `bool` | Ob das Script Elevated-Rechte hat |
| `ConfigEcfAccess` | `IConfigEcfAccess` | Zugriff auf ECF-Konfiguration |
| `GameOptionsYamlSettings` | `IDictionary<string,object>` | Spieloptionen aus YAML |
| `DateTimeNow` | `DateTime` | Aktuelle Datum/Uhrzeit |
| `Version` | `string` | Mod-Version |
| `Console` | `IConsoleMock` | Konsolenausgabe für Debugging |
| `SignalEventStore` | `IEventStore` | Signal-Event-Speicher |

### `IEntityData` — Entitäts-Daten (`root.E`)

| Eigenschaft | Beschreibung |
|-------------|-------------|
| `Id` | Entity-ID |
| `Name` | Name der Entität |
| `EntityType` | Typ (BA, CV, SV, HV, …) |
| `Faction` | Fraktionsdaten |
| `Pos` | Position im Weltkoordinatensystem |
| `Forward` | Vorwärtsvektor |
| `S` | `IStructureData` — Strukturdaten |
| `IsLocal` / `IsPoi` / `IsProxy` | Entitäts-Flags |
| `BelongsTo` | ID der übergeordneten Entität |
| `DockedTo` | ID der Dock-Zielstruktur |
| `ScriptInfos` | Informationen über laufende Scripte |
| `IsElevated` | Ob Elevated-Rechte vorhanden |

Methoden: `MoveForward(speed)`, `MoveTo(direction)`, `MoveStop()`, `GetCurrent()`, `GetCurrentPlayfield()`

### `IStructureData` — Strukturdaten (`root.E.S`)

| Eigenschaft | Beschreibung |
|-------------|-------------|
| `AllCustomDeviceNames` | Alle benutzerdefinierten Gerätenamen |
| `Items` | Alle Item-Stacks (alle Container) |
| `ControlPanelSignals` | Signale aus dem Control Panel |
| `BlockSignals` | Block-Signale |
| `Passengers` | Alle Passagiere |
| `Pilot` | Aktueller Pilot |
| `Players` | Alle Spieler auf der Struktur |
| `DockedE` | Angedockte Entitäten |
| `OxygenTank` / `FuelTank` / `PentaxidTank` | Tank-Wrapper |
| `DamageLevel` | Schadensgrad (0–1) |
| `IsPowerd` | Ist die Struktur mit Strom versorgt? |
| `IsReady` | Ist die Struktur bereit? |
| `IsShieldActive` / `ShieldLevel` | Schildstatus |
| `BlockCount` / `TriangleCount` / `LightCount` | Statistiken |
| `TotalMass` | Gesamtmasse |
| `HasLandClaimDevice` | Hat ein Land Claim Device? |
| `MinPos` / `MaxPos` | Begrenzungsquader |
| `SizeClass` | Größenklasse |
| `LastVisitedTicks` | Letzte Besucher-Zeit |
| `PlayerCreatedSteamId` | SteamID des Erstellers |

Methoden: `GlobalToStructPos(pos)`, `StructToGlobalPos(pos)`, `GetCurrent()`

### `IPlayerData` — Spieler-Daten

| Eigenschaft | Beschreibung |
|-------------|-------------|
| `Id` | Spieler-ID |
| `Name` | Spielername |
| `Health` / `HealthMax` | Gesundheit |
| `Oxygen` / `OxygenMax` | Sauerstoff |
| `Stamina` / `StaminaMax` | Ausdauer |
| `Food` / `FoodMax` | Nahrung |
| `BodyTemp` | Körpertemperatur |
| `Radiation` | Strahlungslevel |
| `Credits` | Guthaben |
| `ExperiencePoints` | Erfahrungspunkte |
| `Kills` / `Died` | Statistiken |
| `FactionData` / `FactionRole` | Fraktionsdaten |
| `Origin` | Herkunfts-Byte |
| `Bag` / `Toolbar` | Inventar (ItemStack-Liste) |
| `IsPilot` | Ist gerade Pilot? |
| `DrivingEntity` / `CurrentStructure` | Aktuelle Entität |
| `SteamId` / `SteamOwnerId` | Steam-IDs |
| `HomeBaseId` | Heimatbasis-ID |
| `Ping` | Ping in ms |
| `UpgradePoints` | Upgrade-Punkte |

Methoden: `Teleport(pos)`, `Teleport(playfieldName, pos, rot)`

### `ICsScriptFunctions` — C#-Hilfsfunktionen (`root.CsRoot`)

| Methode | Beschreibung |
|---------|-------------|
| `Items(structure, names)` | Items aus Containern lesen |
| `Move(item, structure, names, maxLimit?)` | Items verschieben |
| `Fill(item, structure, type, maxLimit?)` | Tank befüllen |
| `Devices(structure, names)` | Geräte nach Namen suchen |
| `DevicesOfType(structure, type)` | Geräte nach Typ suchen |
| `GetDevices<T>(block[])` | Geräte als typisiertes Interface |
| `GetBlockDevices<T>(structure, names)` | Block+Gerät-Tupel liefern |
| `Block(structure, x, y, z)` | Einzelnen Block abrufen |
| `EntitiesById(ids)` | Entitäten nach IDs suchen |
| `EntitiesByName(names)` | Entitäten nach Namen suchen |
| `Scroll(content, lines, delay, step?)` | Scroll-Puffer berechnen |
| `Bar(data, min, max, length, barChar?, bgChar?)` | Fortschrittsbalken erzeugen |
| `Format(data, format)` | Wert formatieren |
| `I18n(id)` / `I18n(id, language)` | Item-Name übersetzen |
| `ToId(names)` | Item-Namen → IDs |
| `ToName(ids)` | IDs → Item-Namen |
| `ConfigById(id)` | ECF-Block nach ID |
| `ConfigByName(name)` | ECF-Block nach Name |
| `ConfigFindAttribute(id, name)` | ECF-Attribut abrufen |
| `ResourcesForBlockById(id)` | Rezept-Ressourcen für Item |
| `ShowDialog(playerId, config, handler, value)` | Dialog anzeigen |
| `WithLockedDevice(structure, block, action, lockFailed?)` | Mit gegesperrtem Gerät arbeiten |
| `IsLocked(structure, block)` | Gerät gesperrt? |
| `FunctionNeedsMainThread(error)` | Main-Thread prüfen |
| `I18nDefaultLanguage` | Standard-Übersetzungssprache |

### SaveGame C#-Scripte: `IScriptSaveGameRootData`

SaveGame-Scripte (in `[SaveGame]\Mods\EmpyrionScripting\Scripts\`) verwenden `IScriptSaveGameRootData` (erweitert `IScriptModData`):

| Eigenschaft | Beschreibung |
|-------------|-------------|
| `MainScriptPath` | Pfad zum Script-Verzeichnis |
| `ModApi` | Zugriff auf die Mod-API |
| `ScriptPath` | Pfad des aktuellen Scripts |

```csharp
using EmpyrionScripting.Interface;

public class MySaveGameScript
{
    public static void Run(IScriptSaveGameRootData root)
    {
        // Spieler-Liste aus der Datenbank abrufen ist hier möglich
        var modApi = root.ModApi;
        // ... erweiterte Funktionen
    }
}
```

### Beispiel: Vollständiges C#-Script

```csharp
using EmpyrionScripting.Interface;
using System.Text;

public class FuelMonitor
{
    public static void Run(IScriptModData root)
    {
        var csRoot = root.CsRoot;
        var structure = root.E.S;

        // Treibstoff-Items suchen
        var items = csRoot.Items(structure, "Treibstoffcontainer");
        var sb = new StringBuilder();
        sb.AppendLine("=== Treibstoffstatus ===");

        foreach (var item in items)
        {
            if (item.Key == "EnergyCell")
            {
                sb.AppendLine($"Treibstoff: {item.Count} Zellen");

                // Warnung bei weniger als 100
                if (item.Count < 100)
                    sb.AppendLine("⚠️ TREIBSTOFF KRITISCH!");
            }
        }

        // Auf LCD ausgeben
        var lcds = csRoot.GetDevices<Eleon.Modding.ILcd>(
            csRoot.Devices(structure, "LCD Status"));
        foreach (var lcd in lcds)
            lcd.SetText(sb.ToString());
    }
}
```

---

## Konfiguration & Performance

Konfigurationsdatei: `[SaveGame]\Mods\EmpyrionScripting\Configuration.json`

### Performance & Ausführung

| Einstellung | Standard | Beschreibung |
|-------------|---------|-------------|
| `InGameScriptsIntervallMS` | 1000 | Scriptausführungsintervall in Millisekunden |
| `SaveGameScriptsIntervallMS` | 10000 | Intervall für SaveGame-Scripte (ms) |
| `UseEveryNthGameUpdateCycle` | 10 | Nur jeden N-ten GameUpdate-Aufruf verarbeiten |
| `ScriptsSyncExecution` | 2 | Scripte pro Zyklus (synchron im Spielthread) |
| `ScriptsParallelExecution` | 2 | Scripte pro Zyklus (parallel im Hintergrund) |
| `ScriptLoopSyncTimeLimiterMS` | 200 | Maximale Laufzeit pro Zyklus für synchrone Scripte (ms) |
| `ScriptLoopBackgroundTimeLimiterMS` | 2000 | Maximale Laufzeit pro Zyklus für Hintergrund-Scripte (ms) |
| `DeviceLockOnlyAllowedEveryXCycles` | 10 | DeviceLock-Scripte nur alle X Zyklen ausführen |
| `ProcessMaxBlocksPerCycle` | 200 | Maximale Blöcke pro Zyklus |
| `ExecMethod` | `ThreadPool` | Ausführungsmethode: `None`, `ThreadPool`, `Direct`, `BackgroundWorker` |
| `DelayStartForNSecondsOnPlayfieldLoad` | 30 | Verzögerung beim Spielfeldladen in Sekunden |

> 💡 **Tipp:** Die Standardwerte sind sehr konservativ. Werte verdoppeln (und `SaveGameScriptsIntervallMS` halbieren) für flüssigere Script-Ausführung — kann jedoch zu Micro-Rucklern führen.

### Diagnose & Debugging

| Einstellung | Standard | Beschreibung |
|-------------|---------|-------------|
| `LogLevel` | `Message` | Log-Level: `None`, `Message`, `Debug` |
| `ScriptTracking` | `false` | Script-Ausführungszeiten tracken (Ausgabe in `ScriptTrackingDebug`-LCD) |
| `ScriptTrackingError` | `false` | Fehler-Tracking für Scripte aktivieren |
| `DetailedScriptsInfoData` | `false` | Detaillierte Script-Infodaten erfassen |

### Zugriff & Sicherheit

| Einstellung | Standard | Beschreibung |
|-------------|---------|-------------|
| `CsScriptsAllowedFor` | `Player` | Wer C#-Scripte ausführen darf: `Player`, `Moderator`, `GameMaster`, `Admin` |
| `EntityAccessMaxDistance` | 500 | Maximale Entfernung (in Blöcken) für den Zugriff auf andere Strukturen |

### Signale & Events

| Einstellung | Standard | Beschreibung |
|-------------|---------|-------------|
| `MaxStoredEventsPerSignal` | 10 | Maximale Anzahl gespeicherter Events pro Signal |

### Szenario & Erweiterungen

| Einstellung | Standard | Beschreibung |
|-------------|---------|-------------|
| `OverrideScenarioPath` | _(leer)_ | Pfad zum Szenario-Verzeichnis (erforderlich für Custom Scenarios im Singleplayer, z.B. ReforgedEden) |
| `AddOnAssemblies` | `[]` | Liste von zusätzlichen DLL-Pfaden (relativ zum Mod-Verzeichnis im Savegame) |

### Wirtschaft / Gehälter

| Einstellung | Standard | Beschreibung |
|-------------|---------|-------------|
| `GardenerSalary` | 10× `MoneyCard` | Bezahlung pro Gardener-Aktion |
| `DeconstructSalary` | 10× `MoneyCard` | Bezahlung pro Dekonstruktions-Aktion |
| `RecycleSalary` | 20× `MoneyCard` | Bezahlung pro Recycling-Aktion |
| `AmountPerNumberOfBlocks` | 10 | Anzahl der Blöcke pro Gehaltseinheit |
| `DeconstructBlockSubstitutions` | _(Liste)_ | Blöcke, die beim Dekonstruieren durch 0 ersetzt werden (z.B. Alien-Container) |

### Anzeige

| Einstellung | Standard | Beschreibung |
|-------------|---------|-------------|
| `NumberSpaceReplace` | `" "` | Zeichen als Leerzeichen-Ersatz in Zahlenausgaben |
| `BarStandardValueSign` | `█` | Zeichen für den gefüllten Teil eines Balkens |
| `BarStandardSpaceSign` | `░` | Zeichen für den leeren Teil eines Balkens |

### Tanks (`StructureTank`)

Definiert welche Items in Struktur-Tanks gefüllt werden können und in welchen Mengen:

```json
"StructureTank": {
    "Oxygen":   [{ "ItemName": "OxygenBottleLarge",  "Amount": 250, "EcfAmountTag": "O2Value"   }],
    "Fuel":     [{ "ItemName": "FusionCell",          "Amount": 300, "EcfAmountTag": "FuelValue" },
                 { "ItemName": "EnergyCellLarge",     "Amount": 150, "EcfAmountTag": "FuelValue" },
                 { "ItemName": "EnergyCell",           "Amount":  30, "EcfAmountTag": "FuelValue" }],
    "Pentaxid": [{ "ItemName": "PentaxidCrystal",     "Amount":   1 }]
}
```

### Automatische Mengenanpassung (`EcfAmountTag`)

Für Treibstoff, O2 etc. kann die Menge automatisch aus der ECF-Konfiguration des Szenarios ermittelt werden:

```json
{
    "ItemName": "EnergyCellLarge",
    "Amount": 250,
    "EcfAmountTag": "FuelValue"
},
{
    "ItemName": "OxygenBottleLarge",
    "Amount": 250,
    "EcfAmountTag": "O2Value"
}
```

Automatische Ermittlung deaktivieren: `"EcfAmountTag": ""`

---

## Vordefinierte ID-Listen

Diese Listen können in Scripts über `@root.Ids.ListenName` verwendet werden.

Konfigurationspfad: `[SaveGame]\Mods\EmpyrionScripting\Configuration.json` (Abschnitt `"Ids"`)

> **Hinweis:** Abschnitt `"Ids"` aus der Configuration.json löschen, um Originalzustand wiederherzustellen.

**Verwendung in Scripts:**

```
{{#itemlist E.S.Items @root.Ids.Ore}}
{{Count}}x {{i18n Key}}
{{/itemlist}}

{{#itemlist E.S.Items (concat @root.Ids.WeaponSV @root.Ids.WeaponHV)}}
{{Count}}x {{i18n Key}}
{{/itemlist}}
```

| Liste | Inhalt |
|-------|--------|
| `Ore` | Alle Erze |
| `Ingot` | Alle Barren / Verarbeitete Erze |
| `Components` | Baukomponenten (Vanilla) |
| `EdenComponents` | Eden-Mod Komponenten |
| `Medic` | Medizinische Items |
| `Food` | Lebensmittel |
| `Ingredient` | Zutaten (alle) |
| `IngredientBasic` | Basis-Zutaten |
| `IngredientExtra` | Extra-Zutaten |
| `IngredientExtraMod` | Zusätzliche Mod-Zutaten |
| `Tools` | Werkzeuge |
| `Armor` | Rüstungen |
| `ArmorMod` | Rüstungsmodifikationen |
| `Sprout` | Setzlinge / Pflanzensamen |
| `BlockL` | Große Blöcke (CV/BA) |
| `BlockS` | Kleine Blöcke (SV/HV) |
| `DeviceL` | Geräte (CV/BA) |
| `DeviceS` | Geräte (SV/HV) |
| `WeaponPlayer` | Spieler-Waffen |
| `WeaponHV` | HV-Waffen |
| `WeaponSV` | SV-Waffen |
| `WeaponCV` | CV-Waffen |
| `WeaponBA` | BA-Waffen |
| `WeaponPlayerUpgrades` | Waffen-Upgrades |
| `WeaponPlayerEpic` | Epic-Waffen |
| `AmmoPlayer` | Spieler-Munition |
| `AmmoHV` | HV-Munition |
| `AmmoSV` | SV-Munition |
| `AmmoCV` | CV-Munition |
| `AmmoBA` | BA-Munition |
| `AmmoAllEnergy` | Alle Energie-Munition |
| `AmmoAllProjectile` | Alle Projektil-Munition |
| `AmmoAllRocket` | Alle Raketen |
| `Deco` | Dekorations-Blöcke |
| `DataPads` | Data Pads / Chips |
| `Oxygen` | Sauerstoffflaschen |
| `Fuel` | Treibstoffzellen |
| `Pentaxid` | Pentaxid-Kristalle |
| `OreFurnace` | Im Ofen schmelzbare Erze |
| `Deconstruct` | Für Dekonstruktion vorgesehene Blöcke |
| `Gardeners` | Gärtner-NPC |

**Für das Deconstruct-Script zu löschende Blöcke:**

```
"RemoveBlocks" = ",ContainerUltraRare,AlienContainer,AlienContainerRare,..."
```

Die Listen beginnen und enden mit einem Komma, damit sie mit `concat` kombiniert werden können:

```
(concat @root.Ids.WeaponHV @root.Ids.WeaponSV @root.Ids.WeaponCV)
(concat '1234,5568' @root.Ids.ArmorMod)
```

---

## Erz- und Barren-IDs

### Erze (`@root.Ids.Ore`)

| ID | Interner Name | Deutsch |
|----|--------------|---------|
| 4296 | MagnesiumOre | Magnesiumerz |
| 4297 | IronOre | Eisenerz |
| 4298 | CobaltOre | Kobalterz |
| 4299 | SiliconOre | Siliziumerz |
| 4300 | NeodymiumOre | Neodymiumerz |
| 4301 | CopperOre | Kupfererz |
| 4302 | PromethiumOre | Promethiumerz |
| 4317 | ErestrumOre | Erestrumerz |
| 4318 | ZascosiumOre | Zascosiumerz |
| 4332 | SathiumOre | Sathiumerz |
| 4341 | PentaxidOre | Pentaxiderz |
| 4345 | GoldOre | Golderz |
| 4359 | TitaniumOre | Titanerz |

### Barren (`@root.Ids.Ingot`)

| ID | Interner Name | Deutsch |
|----|--------------|---------|
| 4319 | MagnesiumPowder | Magnesiumpulver |
| 4320 | IronIngot | Eisenbarren |
| 4321 | CobaltIngot | Kobaltbarren |
| 4322 | SiliconIngot | Siliziumbarren |
| 4323 | NeodymiumIngot | Neodymiumbarren |
| 4324 | CopperIngot | Kupferbarren |
| 4325 | PromethiumPellets | Promethium-Pellets |
| 4326 | ErestrumIngot | Erestrumbarren |
| 4327 | ZascosiumIngot | Zascosiumbarren |
| 4328 | CrushedStone | Zerkleinerter Stein |
| 4329 | RockDust | Steinstaub |
| 4333 | SathiumIngot | Sathiumbarren |
| 4342 | PentaxidCrystal | Pentaxid-Kristalle |
| 4346 | GoldIngot | Goldbarren |
| 4360 | TitaniumRods | Titanstäbe |

---

## Technische Referenz

### Syntax-Dokumentation

- [Handlebars.js Guide](http://handlebarsjs.com/guide/)
- [Handlebars Cookbook](https://zordius.github.io/HandlebarsCookbook/index.html)
- [Handlebars.Net](https://github.com/rexm/Handlebars.Net)

### Item-Eigenschaften

| Eigenschaft | Beschreibung |
|-------------|-------------|
| `Id` | Eindeutige ID (Token: `TokenId * 100000 + ItemId`) |
| `IsToken` | `true` wenn Token |
| `ItemId` | Token-unabhängiger Teil der ID |
| `TokenId` | Token-ID (falls zutreffend) |
| `Count` | Anzahl |
| `Key` | Interner Item-Name |
| `Name` | Anzeigename |

### String-Funktionen

| Funktion | Beschreibung |
|----------|-------------|
| `{{concat a b c}}` | Werte zusammenfügen; wird ein Array übergeben, verwendet der Helper das **nächste** Argument als Trennzeichen |
| `{{substring text 0 10}}` | Teilstring ab Index 0, max. 10 Zeichen |
| `{{replace text 'alt' 'neu'}}` | Text ersetzen |
| `{{trim text}}` | Leerzeichen/Zeichen am Rand entfernen |
| `{{startswith text 'abc'}}` | Beginnt mit 'abc'? (Parameter `[ignoreCase]` wird vom Helper ignoriert) |
| `{{endsswith text 'xyz'}}` | Endet mit 'xyz'? (Hinweis: doppeltes 's' ist korrekt) |
| `{{#split text ',' true}}…{{/split}}` | Text aufteilen (Block-Helper, Array im Block-Kontext) |
| `{{#chararray text}}…{{/chararray}}` | Text als Zeichen-Array (Block-Helper) |
| `{{#selectlines MaxZeilen Start Anzahl}}…{{/selectlines}}` | Block-Ausgabe beschneiden: nur wenn der Block mehr als `MaxZeilen` Zeilen liefert, werden ab Zeile `Start` genau `Anzahl` Zeilen ausgegeben |
| `{{format data '0.00'}}` | Formatierte Ausgabe |
| `{{i18n Key 'English'}}` | Item-Name in Sprache |

### Positions-Funktionen

Beide Helfer sind Block-Helfer – das Ergebnis liegt im Block-Kontext (`{{.}}` bzw. `{{x}}` `{{y}}` `{{z}}`):

```
{{#structtoglobalpos E.S 10 0 5}}{{.}}{{/structtoglobalpos}}           ← Strukturposition → Weltkoordinaten
{{#globaltostructpos E.S 100 200 -500}}{{.}}{{/globaltostructpos}}    ← Weltkoordinaten → Strukturposition
{{#globaltostructpos E.S 100 200 -500}}{{x}}|{{y}}|{{z}}{{/globaltostructpos}}
```

`globaltostructpos` erwartet vier Argumente (Struktur und drei Welt-Koordinaten).

### Block-/Textur-Funktionen

```
{{#block E.S 10 0 5}}
  Block an Position 10/0/5: {{Type}}
{{/block}}

{{#gettexture Block 'T'}}{{.}}{{/gettexture}}      ← Textur der Oberseite lesen (T=Top, B=Bottom, N/S/W/E)
{{settexture Block 123 'T,B'}}                     ← Textur von Ober- und Unterseite setzen
{{#getcolor Block 'T'}}{{.}}{{/getcolor}}           ← Farb-ID der Oberseite lesen
{{setcolor Block 5 'N,S'}}                          ← Farb-ID von Nord- und Südseite setzen

{{setlockcode Block 1234}}           ← Sperr-Code eines Containers/Geräts setzen

{{#blocks E.S 0 0 0 10 10 10}}       ← Alle Blöcke im Bereich (0,0,0) bis (10,10,10)
{{/blocks}}
```

> `gettexture` und `getcolor` sind Block-Helfer (Ergebnis im Block-Kontext), `settexture` und `setcolor` sind Inline-Helfer. `setcolor` setzt die **Farb-ID** des Blocks – für LCD-Textfarben siehe den nächsten Abschnitt.

### LCD direkt steuern

Alle Tags dieses Abschnitts erwarten als ersten Argument den **Block-Datensatz** des LCD (z.B. `this` aus `{{#devices}}`):

```
{{#devices E.S 'AnzeigePanel'}}
{{settext this 'Hallo Welt!'}}
{{setbgcolor this '000000'}}
{{setfontsize this 20}}
{{/devices}}

{{#gettext LcdBlock}}{{.}}{{/gettext}}        ← Text eines LCD lesen (Block-Helper)
{{settext LcdBlock 'Text'}}                   ← Text setzen
{{#settextblock LcdBlock}}Text aus dem Block direkt auf das LCD{{/settextblock}}
{{setbgcolor LcdBlock '000000'}}              ← Hintergrundfarbe setzen (RGB Hex)
{{setfontsize LcdBlock 20}}                   ← Schriftgröße direkt setzen
```

Im Text von `settext`/`settextblock` sind Format-Codes erlaubt: `[c][ff0000]…[-][/c]` (Textfarbe), `[b]`/`[/b]` (fett), `[i]`/`[/i]` (kursiv), `[u]`/`[/u]` (unterstrichen).

> ⚠️ `setcolor` ist doppelt registriert (Blöcke und LCDs) – derzeit gewinnt die Block-Variante, die eine numerische **Farb-ID** setzt. Für LCD-Textfarben daher die Format-Codes oder die `{{color 'rrggbb'}}`-Tags im Scriptinhalt verwenden.

### Item-ID Konvertierung

```
{{toid 'IronOre;CobaltOre'}}           ← Namen → IDs (';' oder ',' getrennt)
{{toname '4297;4298'}}                 ← IDs → Namen

{{configid 'IronOre'}}                 ← Konfigurations-ID für Item-Name
{{configattr 4297 'Mass'}}             ← Attribut-Wert für Item-ID
{{configattrbyname 'IronOre' 'Mass'}}  ← Attribut-Wert für Item-Name
```

Alle fünf sind Inline-Helfer. Nicht gefundene Namen/IDs werden still ausgelassen.

**Konfigurations-Datensatz im Block:** `configbyid` und `configbyname` übergeben den kompletten Config-Eintrag (ECF-Attribute) als Block-Kontext:

```
{{#configbyname 'IronOre'}}
ECF-Block: {{Name}}
{{#each Attr}}
{{Name}} = {{Value}}
{{/each}}
{{else}}
Name nicht gefunden
{{/configbyname}}

{{#configbyid 4297}}
{{Name}} – Masse {{Values.Mass}}
{{else}}
ID nicht gefunden
{{/configbyid}}
```

Der Block-Kontext ist der ECF-Block: `{{Name}}` (ECF-Blockname), `{{Attr}}` (Liste aller Attribute mit `Name`/`Value`, z.B. über `{{#each Attr}}`) und `{{Values.Attributname}}` (Direktzugriff auf einen Attributwert).

`resourcesforid` ist ein Block-Helper und liefert das Rezept (siehe Abschnitt darunter).

### Rezept-Ressourcen: `resourcesforid`

Der Helper `resourcesforid` liefert die für einen Block/Item benötigten Ressourcen (Rezept) als Key/Value-Collection (ID => Menge). Er nimmt eine einzelne ID als Argument und erlaubt, im Inneren des Blocks mit den gefundenen Ressourcen zu arbeiten. Beispiel:

```
Targets:LCD Rezepte
Rezept für {{configattr 4297 'Name'}}:
{{#resourcesforid 4297}}
{{#each this}}
- {{Value}}x {{configattr Key 'Name'}} (ID: {{Key}})
{{/each}}
{{else}}
Keine Rohstoffe gefunden.
{{/resourcesforid}}
```

Hinweise:
- Die Menge ist vom Typ Zahl (double) und kann Bruchteile enthalten (z.B. bei Komponenten, die pro Output anteilig berechnet werden).
- Innerhalb des Blocks ist der Kontext das Dictionary `Ressourcen-ID => Menge`; mit `{{#each this}}` wird über die Einträge iteriert, wobei `{{Key}}` die Ressourcen-ID und `{{Value}}` die Menge ist.

---

### Helper-Referenz (vollständig)

Alle 145 Handlebars-Tags auf einen Blick (144 eindeutige Namen – `setcolor` ist doppelt registriert; `gameticks` ist ein Datenwert, kein registrierter Helper). **Typ:** Block-Helfer werden als `{{#tag}}…{{/tag}}` aufgerufen, Inline-Helfer als `{{tag …}}`. **Elevated ✅:** funktioniert nur in Elevated-Scripten (sonst Fehlerausgabe); ⚠️ = nur mit Einschränkungen nutzbar (Details im jeweiligen Abschnitt); SaveGame = nur in SaveGame-Scripten verfügbar.

### Blöcke & Geräte

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `devices` | Block |  | `{{#devices structure names}}` |
| `devicesoftype` | Block |  | `{{#devicesoftype structure types}}` |
| `block` | Block |  | `{{#block structure x y z}}` |
| `blocks` | Block |  | `{{#blocks structure fromX fromY fromZ toX toY toZ}}` |
| `setactive` | Inline |  | `{{setactive block\|device active}}` |
| `setlockcode` | Inline |  | `{{setlockcode block\|device code}}` |
| `gettexture` | Block |  | `{{#gettexture block 'T\|B\|N\|S\|W\|E'}}` |
| `settexture` | Inline |  | `{{settexture block textureid [pos]}}` |
| `getcolor` | Block |  | `{{#getcolor block 'T\|B\|N\|S\|W\|E'}}` |
| `setcolor` | Inline |  | `{{setcolor block colorid [pos]}}` |

### Automatisierung

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `islocked` | Block |  | `{{#islocked structure device\|x y z}}` |
| `lockdevice` | Block | ✅ | `{{#lockdevice structure device\|x y z}}` |
| `additems` | Inline | ✅ | `{{additems container itemid count}}` |
| `removeitems` | Inline | ✅ | `{{removeitems container itemid maxcount}}` |
| `trashcontainer` | Inline |  | `{{trashcontainer structure containername}}` |
| `move` | Block |  | `{{#move item structure names [max]}}` |
| `harvest` | Block |  | `{{#harvest structure devices target gx gy gz [removeDeadPlants]}}` |
| `pickupplants` | Block |  | `{{#pickupplants structure devices target gx gy gz [removeDeadPlants]}}` |
| `replantplants` | Block |  | `{{#replantplants structure target}}` |
| `fill` | Block |  | `{{#fill item structure 'Oxygen\|Fuel\|Pentaxid' [max]}}` |
| `deconstruct` | Block |  | `{{#deconstruct entity containers [corePrefix] [removeItemIds]}}` |
| `recycle` | Block |  | `{{#recycle entity containers [corePrefix] [removeItemIds]}}` |
| `replaceblocks` | Block | ✅ | `{{#replaceblocks entity removeItemIds replaceId}}` |

### Anzeige

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `intervall` | Block |  | `{{#intervall cycles}}` |
| `scroll` | Block |  | `{{#scroll lines delay [step]}}` |
| `selectlines` | Block |  | `{{#selectlines lines from [to]}}` |
| `color` | Inline |  | `{{color 'rrggbb'}}` |
| `bgcolor` | Inline |  | `{{bgcolor 'rrggbb'}}` |
| `fontsize` | Inline |  | `{{fontsize size}}` |

### Entitätszugriff

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `entitybyname` | Block | ⚠️ | `{{#entitybyname name [maxdistance]}}` |
| `entitiesbyname` | Block | ⚠️ | `{{#entitiesbyname 'name;name*' [maxdistance] [types]}}` |
| `entitiesbyid` | Block |  | `{{#entitiesbyid 'id1;id2'}}` |
| `entitybyid` | Block |  | `{{#entitybyid id}}` |
| `globaltostructpos` | Block |  | `{{#globaltostructpos structure vector\|x y z}}` |
| `structtoglobalpos` | Block |  | `{{#structtoglobalpos structure vector\|x y z}}` |
| `movestop` | Inline |  | `{{movestop}}` |
| `moveto` | Inline |  | `{{moveto vector}}` / `{{moveto x y z}}` |
| `moveforward` | Inline |  | `{{moveforward speed}}` |

### Items & Config

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `configattr` | Inline |  | `{{configattr id attrname}}` |
| `configattrbyname` | Inline |  | `{{configattrbyname name attrname}}` |
| `configid` | Inline |  | `{{configid name}}` |
| `configbyid` | Block |  | `{{#configbyid id}}` |
| `configbyname` | Block |  | `{{#configbyname name}}` |
| `resourcesforid` | Block |  | `{{#resourcesforid id}}` |
| `items` | Block |  | `{{#items structure names}}` |
| `getitems` | Block |  | `{{#getitems structure names}}` |
| `itemlist` | Block |  | `{{#itemlist list ids}}` |
| `itemlistarray` | Block |  | `{{#itemlistarray list ids}}` |
| `maptoid` | Inline |  | `{{maptoid names}}` |
| `orderbylist` | Block |  | `{{#orderbylist list ids}}` |

### LCD

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `settext` | Inline |  | `{{settext lcdBlock text}}` |
| `settextblock` | Block |  | `{{#settextblock lcdBlock}}` |
| `gettext` | Block |  | `{{#gettext lcdBlock}}` |
| `setfontsize` | Inline |  | `{{setfontsize lcdBlock size}}` |
| `setcolor` | Inline |  | `{{setcolor lcdBlock 'rrggbb'}}` – doppelt registriert, Block-Variante gewinnt |
| `setbgcolor` | Inline |  | `{{setbgcolor lcdBlock 'rrggbb'}}` |

### Lichter

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `lights` | Block |  | `{{#lights structure names}}` |
| `lightcolor` | Inline |  | `{{lightcolor light 'rrggbb'}}` |
| `lightblink` | Inline |  | `{{lightblink light interval length offset}}` |
| `lightintensity` | Inline |  | `{{lightintensity light intensity}}` |
| `lightrange` | Inline |  | `{{lightrange light range}}` |
| `lightspotangle` | Inline |  | `{{lightspotangle light spotangle}}` |
| `lighttype` | Inline |  | `{{lighttype light type}}` |

### Signale

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `signalevents` | Block |  | `{{#signalevents 'name1;name2'}}` |
| `triggerifsignalgoes` | Block |  | `{{#triggerifsignalgoes 'name1;name2' state}}` |
| `signals` | Block |  | `{{#signals structure names}}` |
| `getsignal` | Block |  | `{{#getsignal structure name}}` |
| `setswitch` | Inline |  | `{{setswitch structure name state}}` |
| `getswitch` | Block |  | `{{#getswitch structure name}}` |
| `getswitches` | Block |  | `{{#getswitches structure 'name1;name2'}}` |
| `stopwatch` | Block |  | `{{#stopwatch startsignal stopsignal [resetsignal]}}` |

### Teleporter

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `teleporters` | Block |  | `{{#teleporters structure names}}` |
| `setteleporter` | Inline | ✅ | `{{setteleporter structure name destination}}` |
| `setteleporterdevicename` | Inline | ✅ | `{{setteleporterdevicename structure name devicename}}` |
| `setteleportertarget` | Inline | ✅ | `{{setteleportertarget structure name target}}` |
| `setteleporterplayfield` | Inline | ✅ | `{{setteleporterplayfield structure name playfield}}` |
| `setteleporterorigin` | Inline | ✅ | `{{setteleporterorigin structure name origin}}` |
| `teleportplayer` | Inline | ⚠️ | `{{teleportplayer player device\|toPos\|x y z [playfieldName]}}` |

### Dialog & Chat

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `dialog` | Block |  | `{{#dialog player\|id\|signal title body buttons [...]}}` |
| `dialogbox` | Block |  | `{{#dialogbox player\|id\|signal}}…{{else}}title/body/buttons{{/dialogbox}}` |
| `chatbysignal` | Block |  | `{{#chatbysignal signalname sender}}` |
| `chat` | Inline |  | `{{chat sender text}}` |
| `chatglobal` | Inline | ✅ | `{{chatglobal sender text}}` |
| `chatserver` | Inline | ✅ | `{{chatserver sender text}}` |
| `chatplayer` | Inline | ✅ | `{{chatplayer playerId sender text}}` |
| `chatfaction` | Inline | ✅ | `{{chatfaction factionId sender text}}` |

### Logik

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `if` | Block |  | `{{#if value}}…{{else}}…{{/if}}` |
| `ok` | Block |  | `{{#ok value}}…{{else}}…{{/ok}}` (Alias von `if`) |
| `not` | Inline |  | `{{not value}}` |
| `test` | Block |  | `{{#test value 'eq\|neq\|le\|leq\|ge\|geq\|in' compare}}` |
| `regex` | Block |  | `{{#regex value pattern}}` |

### Schleifen & Sortierung

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `steps` | Block |  | `{{#steps start end [step] [delay]}}` |
| `loop` | Block |  | `{{#loop array/dictionary}}` |
| `sortedeach` | Block |  | `{{#sortedeach array '[+/-f1,+f2]' [reverse]}}` |
| `sort` | Block |  | `{{#sort array '[+/-f1,+f2]' [reverse]}}` |
| `orderedeach` | Block |  | `{{#orderedeach array '+/-f1,-f2'}}` |
| `order` | Block |  | `{{#order array '+/-f1,-f2'}}` |

### Mathematik

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `vector` | Block |  | `{{#vector x y z}}` |
| `math` | Block |  | `{{#math lvalue op rvalue [digits]}}` |
| `calc` | Inline |  | `{{calc lvalue op rvalue [digits]}}` |
| `min` | Inline |  | `{{min a b}}` |
| `max` | Inline |  | `{{max a b}}` |
| `int` | Inline |  | `{{int value}}` |
| `abs` | Inline |  | `{{abs value}}` |
| `distance` | Inline |  | `{{distance vectorA vectorB [format]}}` |

### Daten & JSON

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `gameticks` | - |  | `{{gameticks}}` Datenwert (nur Root-Kontext), kein registrierter Helper |
| `datetime` | Inline |  | `{{datetime [format] [utcoffset]}}` |
| `random` | Block |  | `{{#random start end}}` |
| `use` | Block |  | `{{#use data}}` |
| `set` | Inline |  | `{{set key data}}` / `{{set array value}}` / `{{set dict key value}}` |
| `setcache` | Inline |  | `{{setcache key data}}` |
| `createdictionary` | Block |  | `{{#createdictionary}}` |
| `removekey` | Inline |  | `{{removekey dictionary key value}}` |
| `createarray` | Block |  | `{{#createarray}}` |
| `removeitem` | Inline |  | `{{removeitem list value}}` |
| `lookup` | Inline |  | `{{lookup array/dictionary index/key}}` |
| `lookupblock` | Block |  | `{{#lookupblock array index}}` |
| `concatarrays` | Block |  | `{{#concatarrays array1 [array2 …]}}` |
| `setblock` | Block |  | `{{#setblock key}}` / `{{#setblock array}}` / `{{#setblock dict key}}` |
| `setcacheblock` | Block |  | `{{#setcacheblock key}}` |
| `split` | Block |  | `{{#split string separator [removeEmpty] [trimChars]}}` |
| `jsontodictionary` | Block |  | `{{#jsontodictionary string}}` |
| `fromjson` | Block |  | `{{#fromjson string}}` |
| `tojson` | Inline |  | `{{tojson object}}` |
| `trim` | Inline |  | `{{trim string [trimChars]}}` |
| `concat` | Inline |  | `{{concat a1 a2 …}}` |
| `substring` | Inline |  | `{{substring text startIndex [length]}}` |
| `replace` | Inline |  | `{{replace text find replaceTo}}` |
| `startswith` | Inline |  | `{{startswith text starts [ignoreCase]}}` |
| `endsswith` | Inline |  | `{{endsswith text ends [ignoreCase]}}` (Name mit doppeltem „s“) |
| `chararray` | Block |  | `{{#chararray text}}` |
| `external` | Block |  | `{{#external data [args]}}` |

### Formatierung

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `i18n` | Inline |  | `{{i18n key\|id [language]}}` |
| `toid` | Inline |  | `{{toid 'name;name2'}}` |
| `toname` | Inline |  | `{{toname 'id;id2'}}` |
| `format` | Inline |  | `{{format data 'format'}}` |
| `bar` | Inline |  | `{{bar data min max length [char] [bgchar] 'l\|r'}}` |

### Datenbank

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `db` | Block |  | `{{#db queryname [top] [orderBy] [additionalWhereAnd] [parameters]}}` |

### SaveGame-Scripte

| Helper | Typ | Elevated | Signatur |
|---|---|---|---|
| `fileexists` | Block | SaveGame | `{{#fileexists dir filename}}` |
| `filelist` | Block | SaveGame | `{{#filelist dir filename [recursive]}}` |
| `readfile` | Block | SaveGame | `{{#readfile dir filename}}` |
| `writefile` | Block | SaveGame | `{{#writefile dir filename [append]}}` |
| `sendmessagetoplayer` | Block | SaveGame | `{{#sendmessagetoplayer playerId}}` |
| `setdamage` | Inline | SaveGame | `{{setdamage block damage}}` |
| `settype` | Inline | SaveGame | `{{settype block typeid}}` |

---

***

<a name="-english-version"></a>

# 🇬🇧 English Version

[Deutsche Version oben](#empyrion-scripting) | [Workshop Demo](https://steamcommunity.com/workshop/filedetails/?id=1751409371) | [Releases](https://github.com/GitHub-TC/EmpyrionScripting/releases)

## Table of Contents

- [What is EmpyrionScripting?](#what-is-empyrionscripting)
- [🚀 Quickstart: Your first script in 5 minutes](#-quickstart-your-first-script-in-5-minutes)
- [Installation](#installation-1)
- [Core Concepts](#core-concepts)
- [Language & Timezone](#language--timezone)
- [Inventory & Containers](#inventory--containers)
- [Filtering & Searching Items](#filtering--searching-items)
- [Conditions & Logic](#conditions--logic)
- [Display Features](#display-features)
- [Math & Calculations](#math--calculations)
- [Automation: Moving & Filling](#automation-moving--filling)
- [Controlling Lights](#controlling-lights)
- [Controlling Devices](#controlling-devices)
- [Entity access](#entity-access)
- [Signals](#signals-1)
- [Teleporter Control](#teleporter-control)
- [Chat & Teleport](#chat--teleport-1)
- [Dialogs](#dialogs)
- [JSON & Data Structures](#json--data-structures)
- [Flying](#flying)
- [Database Access](#database-access)
- [External Data (AddOn DLLs)](#external-data-addon-dlls)
- [SaveGame Scripts](#savegame-scripts)
- [Elevated Scripts](#elevated-scripts)
- [Script Prioritization](#script-prioritization)
- [C# Scripting Interface](#c-scripting-interface-1)
- [Configuration & Performance](#configuration--performance)
- [Predefined ID Lists](#predefined-id-lists)
- [Ore and Ingot IDs](#ore-and-ingot-ids)
- [Technical Reference](#technical-reference)
- [Helper Reference (complete)](#helper-reference-complete)

---

## What is EmpyrionScripting?

EmpyrionScripting is a mod for **Empyrion: Galactic Survival** that allows displaying real-time game information dynamically on LCD screens in ships and bases. It uses the [Handlebars](http://handlebarsjs.com/) template language.

**What is possible?**

- 📦 Display live inventory of all containers
- ⚠️ Show warnings when resources run low
- 💡 Automatically switch lights on/off
- 🔄 Automatically move items between containers
- ⛽ Automatically fill fuel and O2 tanks
- 📡 Trigger and monitor signals
- 💬 Send chat messages
- 🤖 Autonomous flight (no pilot required)
- And much more…

**Tutorials & Videos:**

| Link | Description |
|------|-------------|
| [YouTube (Olly)](https://youtu.be/Wm_09Q-cvh0) | Introductory video |
| [YouTube](https://youtu.be/8MzjdeYlzPU) | Tutorial 2 |
| [YouTube](https://youtu.be/gPp5CGJusr4) | Tutorial 3 |
| [YouTube (A11 changes)](https://youtu.be/hxvKs5U1I6I) | What's new in A11 |
| [YouTube](https://youtu.be/V1w2A3LAZCs) | Tutorial 5 |
| [YouTube](https://youtu.be/O89NQJjbQuw) | Tutorial 6 |
| [Workshop Sephrajin](https://steamcommunity.com/sharedfiles/filedetails/?id=2863240303) | DSEV LCD Script Tutorial |
| [Workshop Noob](https://steamcommunity.com/sharedfiles/filedetails/?id=2817433272) | Scripting Tutorial Ship |
| [Workshop ASTIC](https://steamcommunity.com/sharedfiles/filedetails/?id=2227639387) | Vega AI example ship |
| [Beginners Guide](https://steamcommunity.com/workshop/filedetails/discussion/1751409371/3191368095147121750/) | Beginners guide |
| [Beginners Guide Video](https://youtu.be/IjJTNp_ZYUI) | Beginners guide video |

---

## 🚀 Quickstart: Your first script in 5 minutes

### Step 1: Install the Mod

1. Download [EmpyrionScripting.zip](https://github.com/GitHub-TC/EmpyrionScripting/releases)
2. Extract to `[Empyrion]\Content\Mods\`
3. **Important for Singleplayer:** Start the game **without EAC** (select "Start without EAC" in the Steam launcher)
   - ⚠️ **Custom Scenario (e.g. ReforgedEden):** When using a custom scenario, you must set the scenario path in `[SaveGame]\Mods\EmpyrionScripting\Configuration.json`:
> ```json
> "OverrideScenarioPath": "[Steam]\\steamapps\\workshop\\content\\383120\\3143225812"
> ```

### Step 2: Prepare the LCD screens

You need **at least 2 LCD screens** on your ship or base:

| LCD | Name in Control Panel | Purpose |
|-----|----------------------|---------|
| **Script LCD** (Input) | Must start with `Script:`, e.g. `Script:MyScript` | Contains the script code |
| **Output LCD** (Display) | Any unique name, e.g. `LCD Inventory` | Shows the result |

> 💡 **Tip:** The Script LCD can be made invisible (set font color to transparent). It doesn't need to be visible.

### Step 3: Write your first script

Open the **Script LCD** (right-click → Manage → Text) and enter:

```
Targets:LCD Inventory
=== My Inventory ===
{{#items E.S 'My Container'}}
{{Count}}x {{i18n Key}}
{{/items}}
```

| Element | Meaning |
|---------|---------|
| `Targets:LCD Inventory` | Result is displayed on the LCD named "LCD Inventory" |
| `{{#items E.S 'My Container'}}` | Reads the contents of the container "My Container" |
| `{{Count}}x {{i18n Key}}` | Outputs count and localized item name |
| `{{/items}}` | End of block |

### Step 4: Name the container

Click on the container in the Control Panel and give it the exact name `My Container`.

### Step 5: Done!

The "LCD Inventory" output LCD will now automatically display the container contents and update periodically.

### Common Beginner Mistakes

| Problem | Solution |
|---------|----------|
| LCD shows nothing | Script LCD name must start with `Script:` |
| Container not found | Name must match **exactly** (case-sensitive!) |
| No updates | Structure needs power and must be switched on |
| Stale content | Script LCD must be switched on (or use priority ≥ 1) |

### Complete Example: Ore Inventory on a Base

**Preparation:**
- Name a container: `Ore Storage`
- Name a Script LCD: `Script:OreDisplay`
- Name an Output LCD: `LCD Ores`

**Script content (into the Script LCD):**

```
Targets:LCD Ores
=== Ores in Storage ===
{{#items E.S 'Ore Storage'}}
{{Count}}x {{i18n Key}}
{{/items}}
```

---

## Installation

### Multiplayer / Dedicated Server

1. Download [EmpyrionScripting.zip](https://github.com/GitHub-TC/EmpyrionScripting/releases)
2. Extract to `[Empyrion]\Content\Mods\`

### Singleplayer

1. Download [EmpyrionScripting.zip](https://github.com/GitHub-TC/EmpyrionScripting/releases)
2. Extract to `[Empyrion]\Content\Mods\`
3. Start the game **without EAC** (Steam launcher)

> ⚠️ **Custom Scenario (e.g. ReforgedEden):** When using a custom scenario, you must set the scenario path in `[SaveGame]\Mods\EmpyrionScripting\Configuration.json`:
> ```json
> "OverrideScenarioPath": "[Steam]\\steamapps\\workshop\\content\\383120\\3143225812"
> ```

---

## Core Concepts

### Script LCD and Output LCD

The system separates logic (Script LCD) from display (Output LCD):

- **Script LCD:** Name must begin with `Script:`. Contains the Handlebars template code.
- **Output LCD:** Any unique name. Referenced in `Targets:`.

```
Script LCD name:    Script:TankStatus
Output LCD name:    LCD Tanks
```

### Targets: — Defining output destinations

The first line of a script defines which LCDs receive the output:

```
Targets:LCD Output              ← A single LCD
Targets:LCD One;LCD Two         ← Multiple LCDs (separated by ;)
Targets:LCD Output*             ← All LCDs whose name starts with "LCD Output" (wildcard *)
Script:LCD Output*              ← Target name taken from the Script LCD name
```

> 💡 **Shorthand without a `Targets:` line:** If the Script LCD itself is named `Script:Targetpattern`, the part after `Script:` is automatically used as the target pattern — no separate `Targets:` line needed. Wildcards (`*`) are fully supported, so a Script LCD named `Script:Display*` will address all LCDs whose name starts with `Display`.

### Important context variables

| Variable | Description |
|----------|-------------|
| `E.S` | The current structure (ship/base) the script runs on |
| `E.S.Items` | All items from all containers of the current structure |
| `E.S.Pilot` | The current pilot of the structure |
| `E.Faction` | The faction of the structure |
| `P.Players` | All players currently active on the structure |
| `@root` | Access to the root context (e.g. `@root.Ids.Ore`) |

### Handlebars syntax basics

EmpyrionScripting uses [Handlebars.Net](https://github.com/rexm/Handlebars.Net):

| Syntax | Meaning |
|--------|---------| 
| `{{Variable}}` | Outputs a variable's value |
| `{{#if cond}}...{{else}}...{{/if}}` | Handlebars builtin: condition |
| `{{#each list}}...{{/each}}` | Handlebars builtin: loop |
| `{{helper arg1 arg2}}` | Inline helper with parameters |
| `{{#helper arg1 arg2}}...{{else}}...{{/helper}}` | Block helper with alternative branch |
| `{{#block E.S x y z}}...{{/block}}` | EmpyrionScripting helper: read the block at structure position (x,y,z); the body renders with the block data as context |
| `@root.Data.key` | Access stored data |

> ⚠️ **Important – inline vs. block helpers:** block helpers must always be written with a closing tag (`{{#helper …}}…{{/helper}}`) and **cannot** be used inside subexpressions `( … )` (compile error). Inline helpers are written without a closing tag and can be used in `( … )`.

---

## Language & Timezone

Create an LCD named **`CultureInfo`** and enter the following JSON content:

```json
{
  "LanguageTag": "en-US",
  "i18nDefault": "English",
  "UTCplusTimezone": 0
}
```

| Parameter | Description | Example |
|-----------|-------------|---------|
| `LanguageTag` | Language code per [LCID standard](https://docs.microsoft.com/en-us/openspecs/windows_protocols/ms-lcid/a9eac961-e77d-41a6-90a5-ce1a8b0cdb9c) | `"en-US"`, `"de-DE"` |
| `i18nDefault` | Default language for item names | `"English"`, `"Deutsch"` |
| `UTCplusTimezone` | Timezone as UTC offset in hours | `0` for UTC, `-5` for EST |

> Errors in the configuration are displayed in an LCD named `CultureInfoDebug`.

---

## Inventory & Containers

### Display container contents: `items`

```
Targets:LCD Inventory
=== Container Contents ===
{{#items E.S 'MyContainer'}}
{{Count}}x {{i18n Key}}
{{/items}}
```

**Multiple containers or wildcards:**

```
{{#items E.S 'Box1;Box2;Fridge*'}}
{{Count}}x {{i18n Key}}
{{/items}}
```

### All items in the structure: `each E.S.Items`

```
Targets:LCD All Items
All items on the ship:
{{#each E.S.Items}}
 - {{Count}}x {{i18n Key}} (ID: {{Id}})
{{/each}}
```

### Retrieve items and process further: `getitems`

`getitems` passes all found items to the block as an **array** – as with `itemlistarray`, they are iterated with `{{#each this}}`:

```
{{#getitems E.S 'Storage1;Storage2'}}
{{#each this}}
{{Count}}x {{i18n Key}}
{{/each}}
{{/getitems}}
```

---

## Filtering & Searching Items

### Filter by ID: `itemlist`

Shows only items with specific IDs. Missing items appear with count 0:

```
Targets:LCD Ores
My Ores:
{{#itemlist E.S.Items '4297,4298,4299'}}
{{Count}}x {{i18n Key}}
{{/itemlist}}
```

**With predefined lists** (recommended):

```
Targets:LCD All Ores
{{#itemlist E.S.Items @root.Ids.Ore}}
{{Count}}x {{i18n Key}}
{{/itemlist}}
```

**Combining lists with `concat`:**

```
{{#itemlist E.S.Items (concat @root.Ids.WeaponSV @root.Ids.WeaponHV)}}
{{Count}}x {{i18n Key}}
{{/itemlist}}
```

### Sort items: `orderedeach`

```
Targets:LCD Sorted Inventory
{{#orderedeach E.S.Items '-Count'}}
{{Count}}x {{i18n Key}}
{{/orderedeach}}
```

> `-Count` = descending, `+Count` = ascending. Multiple fields: `'-Count,+Key'` (separate with `;` or `,`). For `orderedeach` the sign is **required** – a field without a sign is not found and the `{{else}}` block runs instead. An optional third argument is ignored – always set the direction via the sign.

### Sorting with `sortedeach`, `sort` and `order`

| Helper | Context in the block | Sorting |
|--------|----------------------|---------|
| `sortedeach` | one element at a time | one or more fields (`'+Field'`/`'-Field'`, sign optional) |
| `sort` | the whole sorted array | one or more fields (sign optional) |
| `orderedeach` | one element at a time | multiple fields (sign required) |
| `order` | the whole sorted array | multiple fields (sign required) |

```
{{#sortedeach E.S.Items '-Count'}}         ← per element, descending by amount
{{Count}}x {{i18n Key}}
{{/sortedeach}}

{{#sort E.S.Items 'Key'}}                  ← whole array at once, ascending by name
{{#each this}}
{{Count}}x {{i18n Key}}
{{/each}}
{{/sort}}

{{#order E.S.Items '-Count,+Key'}}         ← first amount descending, then name
{{#each this}}
{{Count}}x {{i18n Key}}
{{/each}}
{{/order}}
```

> Empty lists or a missing sort field trigger the `{{else}}` block. `sortedeach`/`sort` sort by one or more fields (fields without a sign are sorted ascending; an optional third argument `true` reverses the order of unsigned fields); for sorting by item-ID lists `orderbylist` is the better choice.

### Sort items by ID list: `orderbylist`

`orderbylist` sorts a list according to a given ID order (ranges like `4296-4302` are supported) and passes it as an **array** – the individual items are accessible with `{{#each this}}`:

```
{{#orderbylist E.S.Items '4297;4298;4299'}}
{{#each this}}
{{Count}}x {{i18n Key}}
{{/each}}
{{/orderbylist}}
```

Items without a match in the ID list are moved to the end; if the list is empty, the `{{else}}` block runs.

### Filter items as array: `itemlistarray`

`itemlistarray` works like `itemlist` but passes the filtered result as an **array** to the inner block — allowing further processing (e.g. with `orderedeach`):

```
{{#itemlistarray E.S.Items '4297;4298;4299'}}
{{#orderedeach this '-Count'}}
{{Count}}x {{i18n Key}}
{{/orderedeach}}
{{/itemlistarray}}
```

> Difference from `itemlist`: `itemlist` iterates directly over items one-by-one, `itemlistarray` delivers the whole array at once for further processing.

### Convert item names to IDs: `maptoid`

Converts a semicolon- or comma-separated list of item names into their numeric IDs:

```
{{maptoid 'IronOre;CopperOre;GoldOre'}}
```
**Output:** `4297;4298;4299`

**Combined with `itemlist`:**

```
Targets:LCD My Items
{{#itemlist E.S.Items (maptoid 'IronOre;CopperOre')}}
{{Count}}x {{i18n Key}}
{{/itemlist}}
```

> `maptoid` uses the same name-to-ID mapping as predefined lists (`@root.Ids.*`). Unknown names are silently ignored.

---

## Conditions & Logic

### Comparisons: `test`

```
{{#test Count geq 100}}
More than 100 available!
{{else}}
Less than 100 available.
{{/test}}
```

| Operator | Meaning | Example |
|----------|---------|---------|
| `eq` | Equal | `{{#test Name eq 'IronOre'}}` |
| `neq` | Not equal | `{{#test Count neq 0}}` |
| `leq` | Less than or equal | `{{#test Count leq 1000}}` |
| `le` | Less than (strict) | `{{#test Count le 100}}` |
| `geq` | Greater than or equal | `{{#test Count geq 500}}` |
| `ge` | Greater than (strict) | `{{#test TankFuel ge 50}}` |
| `in` | In a list (separators `, ; # +`; ranges like `4296-4302`) | `{{#test Id in '4297,4298'}}` |

> ⚠️ Use only the word forms: quoted symbols (`'=='`, `'!='`, `'<='`, `'>='`, `'<'`, `'>'`) are accepted by `test`, but unquoted symbols like `=`, `!=`, `<=`, `>=`, `<` or `>` are not processed correctly by the Handlebars parser (compile errors or wrong arguments). Operators for `math`/`calc`, on the other hand, must always be **quoted** (e.g. `'*'`).

**Range check with `in`:**

```
{{#test Id in '4296-4302'}}
Ore ID is between 4296 and 4302
{{/test}}
```

**Ores below 500 units:**

```
Targets:LCD Warnings
Low stock:
{{#itemlist E.S.Items @root.Ids.Ore}}
{{#test Count le 500}}
⚠️ {{Count}}x {{i18n Key}}
{{/test}}
{{/itemlist}}
```

**Show depleted ores:**

```
{{#itemlist E.S.Items @root.Ids.Ore}}
{{#test Count leq 0}}
❌ {{i18n Key}} – EMPTY!
{{/test}}
{{/itemlist}}
```

### `if` and `ok`

`if` and `ok` are identical (alias names): a "true" value runs the block; empty values, `false` and the number `0` trigger `{{else}}`. They accept exactly **one** argument; any other non-empty text counts as true.

```
{{#if E.S.Pilot.Id}}
Pilot: {{E.S.Pilot.Name}}
{{else}}
No pilot on board
{{/if}}

{{#ok E.S.Pilot.Id}}
Pilot: {{E.S.Pilot.Name}}
{{else}}
No pilot on board
{{/ok}}
```

### Negation: `not`

```
{{#if (not E.S.Pilot.Id)}}
No pilot on board
{{/if}}
```

> `not` is an inline helper and only works on boolean values and numbers (`0` → `True`, `1` → `False`, empty → `True`). Plain text is output unchanged; there is no `{{#not}}…{{/not}}` block form.

### Regular expressions: `regex`

```
{{#regex Name 'Iron.*'}}
Found: {{.}}
{{else}}
No match
{{/regex}}
```

> `regex` takes exactly two arguments (text, pattern). The context in **both** branches is the match object: `{{.}}` or `{{Value}}` = the matched text, `{{Index}}` = match position. `{{else}}` runs when no match is found. Groups (`{{Groups}}`) cannot be accessed from the template (the template engine does not support indexer properties).

---

## Display Features

### Date & Time: `datetime`

```
Targets:LCD Time
Current time:
{{datetime}}                        ← Date and time (default)
{{datetime 'HH:mm'}}                ← Time only (e.g. 14:30)
{{datetime 'MM/dd/yyyy'}}           ← Date only (e.g. 12/24/2024)
{{datetime 'dd MMM HH:mm:ss'}}      ← Combined (e.g. 24 Dec 14:30:00)
{{datetime 'HH:mm' '+2'}}           ← With +2 hours offset
```

[DateTime format strings documentation](https://docs.microsoft.com/en-us/dotnet/api/system.datetime.tostring?view=netframework-4.8)

### Scrolling: `scroll`

When too many items don't fit on the LCD at once:

```
Targets:LCD Inventory
{{#scroll 8 3}}
{{#items E.S 'Large Storage'}}
{{Count}}x {{i18n Key}}
{{/items}}
{{/scroll}}
```

Parameters: `{{#scroll Lines DelayCycles [StepSize]}}`

```
{{#scroll 5 2 2}}    ← 5 visible lines, 2 cycles pause, 2 lines per step
```

> `scroll` only scrolls when the block delivers more lines than `Lines`.

### Intervals: `intervall`

Alternates between content after a fixed number of **script cycles** (not a time value – in InGame scripts one cycle takes about 1 second, in SaveGame scripts about 10 seconds):

```
Targets:LCD Status
{{#intervall 5}}
Content A (for 5 cycles)
{{else}}
Content B (for 5 cycles)
{{/intervall}}
```

**Alternating two containers:**

```
Targets:LCD Fridges
{{#intervall 3}}
Fridge 1:
{{#items E.S 'Fridge 1'}}
{{Count}}x {{i18n Key}}
{{/items}}
{{else}}
Fridge 2:
{{#items E.S 'Fridge 2'}}
{{Count}}x {{i18n Key}}
{{/items}}
{{/intervall}}
```

### Font color: `color`

```
{{color 'ff0000'}}    ← Red
{{color '00ff00'}}    ← Green
{{color '0000ff'}}    ← Blue
{{color 'ffffff'}}    ← White
{{color 'ffff00'}}    ← Yellow
```

### Background color: `bgcolor`

```
{{bgcolor '000000'}}    ← Black
{{bgcolor '1a1a1a'}}    ← Dark gray
```

### Font size: `fontsize`

```
{{fontsize 8}}     ← Small
{{fontsize 15}}    ← Medium
{{fontsize 25}}    ← Large
```

> `fontsize` takes exactly one argument and affects the entire following script; the mod does not set a default value (without a call, the game's default size applies).

### Progress bar: `bar`

```
{{bar TankFuel 0 1000 20}}              ← Simple bar (20 chars wide)
{{bar TankFuel 0 1000 20 '█' '░'}}     ← Custom fill/background chars
{{bar Count 0 500 15 '|' '-' 'r'}}     ← Right-aligned ('r')
```

> ⚠️ `min` is not treated as a zero point: the fill amount is the value divided by the span `max-min` – `{{bar Value 10 20 10}}` completely fills a 10-character bar at `Value = 15`, and values outside `min..max` produce an empty or overfull bar. Standard characters: `█` (fill) and `░` (background).

### Alarm display example (Red/Green)

```
Targets:LCD Alarm
{{#test TankFuel le 20}}
{{#intervall 1}}
{{color 'ff0000'}}⚠️ FUEL CRITICAL!
{{else}}
{{color 'ffff00'}}⚠️ FUEL CRITICAL!
{{/intervall}}
{{else}}
{{color '00ff00'}}✓ Fuel OK
{{/test}}
```

### Stepped display: `steps`

`steps` is not a loop: each script cycle outputs exactly **one** value (`{{this}}`), then the counter advances – after all cycles the sequence starts again from the beginning. `Step` and `Delay` are optional: `{{#steps Start End}}` (1 step per cycle) or `{{#steps Start End Step DelayCycles}}` – the step size per cycle is `Step`/`DelayCycles`.

> ⚠️ The output is produced by integer division: `(1 + i·Step)/DelayCycles` (ascending, `i` = 0, 1, 2 …). In ascending runs the start value does not affect the output, and the last value can overshoot `End` by up to one step – the example `0 100 10 2` therefore yields `0, 5, 10 … 105`.

```
{{#steps 0 100 10 2}}
Progress: {{this}}%
{{/steps}}
```

### Random values: `random`

Outputs one random integer per cycle in the range `Start` (inclusive) to `End` (exclusive) – for a dice roll use `1 7`:

```
{{#random 1 7}}
Dice roll: {{this}}
{{/random}}
```

---

## Math & Calculations

### Basic arithmetic: `math` and `calc`

`math` is a **block helper**: the result is available in the block context and printed there with `{{.}}`. `calc` is an inline helper that writes the result directly and can be used in subexpressions `( … )`. **Operators must always be quoted** – `*`, `/` and `%` without quotes disappear in the Handlebars parser. Exactly **one operator** per call is possible; for multiple calculation steps, nest the calls.

```
{{#math Count '*' 5}}{{.}}{{/math}}                    ← result as text
{{#math TankFuel '/' TankFuelMax 2}}{{.}}{{/math}}     ← division, 2 decimal places
{{bar (calc (calc TankFuel '/' TankMax 4) '*' 100) 0 100 20}}   ← two calc calls nested
```

| Operator | Meaning |
|----------|---------|
| `'+'` | Addition |
| `'-'` | Subtraction |
| `'*'` | Multiplication |
| `'/'` | Division |
| `'%'` | Modulo |

> ⚠️ Numeric output follows the configured system culture (e.g. `0,25` with de-DE). If a helper reads the result of a subexpression (e.g. `(calc …)` inside `math`), the decimal separator is ignored – `0,25` becomes `25`. Use a higher `calc` precision (e.g. 4 decimal places) for intermediate values.

### Other math functions

```
{{min A B}}       ← Smaller of the two values
{{max A B}}       ← Larger of the two values
{{abs Value}}     ← Absolute value
{{int Value}}     ← Integer part (rounded toward zero)
```

### Distance: `distance`

```
{{distance PosA PosB}}              ← Distance between two vectors
{{distance PosA PosB '{0:0.0}'}}    ← With format string (must contain {0}; one decimal place)
```

### Vectors: `vector`

`vector` is a block helper and needs exactly three numbers as arguments. The vector is available in the block context and printed there via `{{x}}`, `{{y}}` and `{{z}}` (case-insensitive):

```
{{#vector 100 200 300}}
My vector: {{x}} / {{y}} / {{z}}
{{/vector}}
```

### Game ticks: `gameticks`

`gameticks` is not a function helper but a data value of the script context (`root.GameTicks`) – it outputs the game runtime in ticks (20 ticks = 1 second):

```
Game time: {{gameticks}} ticks
= {{#math gameticks '/' 20 0}}{{.}}{{/math}} seconds
= {{#math gameticks '/' 1200 1}}{{.}}{{/math}} minutes
```

---

## Automation: Moving & Filling

### Move items: `move`

Moves items from one container to another (within or between structures):

```
{{#move Item @root.E.S 'TargetStorage'}}
{{Count}}x item {{Id}}: {{Source}} → {{Destination}}
{{/move}}

{{#move Item @root.E.S 'TargetStorage' 500}}{{/move}}   ← keep a maximum of 500 items in the target container
```

`move` is a block helper: the block is rendered once per executed move and provides the move info (`Count`, `Id`, `Source`, `Destination`). `{{else}}` runs when nothing was moved.

### Fill tanks: `fill`

Fills fuel, O2, or pentaxid tanks:

```
{{#fill Item @root.E.S 'Fuel'}}{{/fill}}          ← fill to 100%
{{#fill Item @root.E.S 'Fuel' 80}}{{/fill}}       ← fill to maximum 80%
```

> Valid tank types: `'Oxygen'`, `'Fuel'` or `'Pentaxid'`. The 4th parameter (fill limit 0–100) is optional. Inside the block the move info is available per refill operation.

**Practical example: Automatic fuel refilling**

```
Targets:LCD Tank Status
=== Tank Status ===
{{#items E.S 'Supply Container'}}
{{#test Key eq 'EnergyCell'}}
{{#fill this @root.E.S 'Fuel'}}{{/fill}}
Filling fuel…
{{/test}}
{{/items}}
```

### Deconstruct a structure: `deconstruct`

Dismantles a **foreign** structure block by block and stores the parts in containers of your own structure:

```
{{#entitybyname 'TargetStructure'}}
{{#deconstruct this 'ScrapStorage'}}
Processed: {{CheckedBlocks}} / {{TotalBlocks}} blocks – Removed: {{RemovedBlocks}}
{{/deconstruct}}
{{/entitybyname}}
```

- `Entity`: entity data of the target structure (e.g. from `{{#entitybyname}}` or `{{#entitiesbyid}}`) – your own structure is never deconstructed
- `TargetContainer`: target container of your **own** structure (wildcards and multiple names allowed)
- Optional 3rd parameter: alternative core prefix (default `Core-Destruct`; in elevated scripts a numeric entity ID instead – it must equal the entity ID of the target structure, then no named core is required)
- Optional 4th parameter: item IDs that are deleted outright instead of being stored (`'4297,4298-4302'`)

> ⚠️ The core of the target structure must be named `Core-Destruct-[ID]` (ID = entity ID of the target structure) and be listed in `HarvestCoreTypes` (Configuration.json).  
> Costs: default 10 currency cards per 10 blocks (`DeconstructSalary` in Configuration.json); the salary is paid from the **first target container**.  
> Inside the block the context is `ProcessBlockData` (`Name`, `TotalBlocks`, `CheckedBlocks`, `RemovedBlocks`, `MinPos`/`MaxPos`); the block is rendered per processed block section (time-limited across several cycles). If the target container, core or salary is missing, the `{{else}}` block runs.

### Recycling: `recycle`

Like `deconstruct`, but returns raw materials based on recipes:

```
{{#entitybyname 'TargetStructure'}}
{{#recycle this 'RecycleStorage'}}
Processed: {{CheckedBlocks}} / {{TotalBlocks}} blocks – Removed: {{RemovedBlocks}}
{{/recycle}}
{{/entitybyname}}
```

> ⚠️ Core must be named `Core-Recycle-[ID]` (alternative prefix as 3rd parameter possible). Costs: default 20 currency cards per 10 blocks (`RecycleSalary` in Configuration.json). Context (`ProcessBlockData`) and `{{else}}` behavior as with `deconstruct`. Optional 4th parameter: item IDs that are deleted outright (`'4297,4298-4302'`).

### Empty container: `trashcontainer`

**Permanently** deletes all items in a container:

```
{{trashcontainer E.S 'Trash'}}
```

> ⚠️ No wildcards allowed. Exact container name required!

### Harvest plants: `harvest`

`harvest` is a **block helper**: the body is rendered per found plant with the harvest information from the configuration (`{{Name}}`, `{{DropOnHarvestId}}`, `{{DropOnHarvestCount}}`) as context:

```
{{#devices E.S 'Planter*'}}
{{#harvest E.S this 'TargetContainer' gx gy gz true}}
{{Name}} harvested
{{else}}
No harvest result or not enough gardener salary
{{/harvest}}
{{/devices}}
```

Parameters: `structure` – `planter device names` (wildcards allowed) – **`target container` (required)** – gardener position `gx gy gz` – optional `true` (also removes dead plants, salary ×100).

> A gardener device block must stand at position `gx gy gz`; money in the target container is required as payment (default 10 currency cards per harvest, `GardenerSalary` in Configuration.json). Missing devices, gardeners or containers are printed as error text; `{{else}}` runs on insufficient salary or a missing harvest result.

### Pick up and replant

```
{{#pickupplants E.S Device 'TargetContainer' gx gy gz}}   ← pick up plants (salary ×10)
{{Name}} picked up
{{/pickupplants}}

{{#replantplants E.S 'TargetContainer'}}                   ← replant (uses the pick-up cache; only without playfield change!)
{{Id}} replanted at {{X}}/{{Y}}/{{Z}}
{{else}}
No pick-up cache from a previous pickupplants
{{/replantplants}}
```

---

## Controlling Lights

### Select lights: `lights`

```
{{#lights E.S 'AlarmLight*'}}
  {{lightcolor this 'ff0000'}}
{{/lights}}
```

### Light settings overview

| Command | Description |
|---------|-------------|
| `{{lightcolor light 'ff0000'}}` | Set color (RGB hex) |
| `{{lightblink light 1 0.5 0}}` | Blink: interval(s), length(s), offset(s) |
| `{{lightintensity light 1.5}}` | Set brightness |
| `{{lightrange light 10}}` | Set range |
| `{{lightspotangle light 45}}` | Set spot angle |
| `{{lighttype light 'Spot'}}` | Type: `Spot`, `Directional`, `Point`, `Area`, `Rectangle`, `Disc` |

### Practical example: Alarm lighting

```
Targets:LCD Light Status
{{#test TankFuel le 100}}
{{#lights E.S 'AlarmLight*'}}
{{lightcolor this 'ff0000'}}
{{lightblink this 1 0.5 0}}
{{/lights}}
⚠️ Fuel low!
{{else}}
{{#lights E.S 'AlarmLight*'}}
{{lightcolor this '00ff00'}}
{{lightblink this 0 0 0}}
{{/lights}}
✓ All OK
{{/test}}
```

---

## Controlling Devices

### Select devices by name: `devices`

```
{{#devices E.S 'Generator*'}}
{{setactive this true}}
{{/devices}}
```

### Devices by type: `devicesoftype`

Valid device types: `Container`, `AmmoCntr`, `Fridge`, `HarvestCntr`, `LCD`, `Light`, `Portal`, `Teleporter` (multiple: `'Container;Fridge'`):

```
{{#devicesoftype E.S 'Light'}}
{{lightcolor this 'ff0000'}}
{{/devicesoftype}}
```

### Activate/deactivate device: `setactive`

```
{{setactive Device true}}     ← Turn on
{{setactive Device false}}    ← Turn off
```

### Check if device is locked: `islocked`

Checks whether a device at a structure position is blocked by another script. The second argument accepts a **position (x y z)** or a block data record (e.g. `this` from `{{#block}}` or `{{#devices}}`) – not a device name:

```
{{#islocked E.S 2 6 0}}
Device is locked
{{else}}
Device is free
{{/islocked}}
```

---

## Entity access

Find foreign structures (and other entities of the playfield) – all four helpers are block helpers and return `EntityData` (`Id`, `Name`, `Distance`, `Position`, …).

### Find an entity by name: `entitybyname`

```
Targets:LCD Neighbor Ship
{{#entitybyname 'Salvage Ship'}}
Found: {{Name}} ({{Id}}), distance {{Distance}}
{{else}}
No structure with exactly this name within range
{{/entitybyname}}
```

Parameters: `{{#entitybyname Name [MaxDistance]}}`
- Exact name (no wildcards). For wildcards use `entitiesbyname`.
- `MaxDistance` optional: can only lower the configuration value `EntityAccessMaxDistance` (default 500).
- Without `MaxDistance`: elevated scripts without limit, all others up to `EntityAccessMaxDistance`.
- `EntityAccessMaxDistance = 0` disables the entity tags completely (neither block nor `{{else}}`).
- Inside the block the context is the found entity.

### Find entities with wildcards: `entitiesbyname`

```
{{#entitiesbyname 'Base*'}}
{{#each this}}
{{Name}} ({{Id}}) – {{Distance}}
{{/each}}
{{/entitiesbyname}}
```

Parameters: `{{#entitiesbyname Names [MaxDistance] [Types]}}`
- Wildcards: `*`, `Base*`, `*station*`, list separated with `;` or `,` (`'Base*;Fortress*'`), case-insensitive.
- Context is an **array** → process with `{{#each this}}` or `{{#sortedeach this 'Distance'}}`.
- `MaxDistance`: without elevated max `EntityAccessMaxDistance`; with elevated unlimited.
- `Types` (e.g. `'BA;SV'`) is **only allowed in elevated scripts** and searches all entities of the playfield.

### Find an entity by id: `entitybyid`

```
{{#entitybyid 4297}}
{{Name}} ({{Id}}) – {{Distance}}
{{else}}
Not found
{{/entitybyid}}
```

Parameters: `{{#entitybyid ID}}` – exactly one argument (numeric). No distance limit.

> ⚠️ A non-numeric argument skips the tag completely – neither the block nor `{{else}}` runs.

### Find entities by id: `entitiesbyid`

```
{{#entitiesbyid '4297;4299'}}
{{#each this}}{{Name}} ({{Id}}) – {{Distance}}{{/each}}
{{else}}
None of these entities found
{{/entitiesbyid}}
```

Parameters: `{{#entitiesbyid IDs}}` – exactly one argument, IDs separated with `;` or `,`, wildcards possible (`'429*'`). No distance limit.

**Converting positions:** `{{#structtoglobalpos E.S x y z}}` (structure → world) and `{{#globaltostructpos E.S wx wy wz}}` (world → structure, four arguments) work with the same entity/structure data – see [Position functions](#position-functions).

---

## Signals

### List all signals of a structure: `signals`

```
{{#signals E.S 'Signal*'}}
{{#each this}}
Signal: {{Name}} - State: {{State}}
{{/each}}
{{/signals}}
```

Returns all signals (ControlPanel + block signals) matching the name pattern, **sorted by name**. The block context is the list of signals – the individual signals are reachable via `{{#each this}}` and have the properties `Name`, `State`, `Index` and `BlockPos`. If there are no matches, the `{{else}}` block runs.

> ⚠️ **Note on names:** for block signals, `Name` returns the internal complete signal name – without the display-name prefix (base name) that the game shows. The name shown on the LCD may therefore differ from the name set in the game.

### Read signal state: `getsignal`

```
{{#getsignal E.S 'MySignal'}}
Signal state: {{.}}
{{/getsignal}}
```

The context is the signal state (`True`/`False`), the block is always rendered – also for an unknown signal name (then with an empty value, without `{{else}}`).

### Read/set switches

`getswitch` passes **one single** block data record, `getswitches` a **list** (with `{{#each this}}`) – each with the properties `SwitchState`, `CustomName` and `Position` (`{{Position.X}}`/`{{Position.Y}}`/`{{Position.Z}}`); `setswitch` is an inline helper:

```
{{#getswitch E.S 'MySwitch'}}
Switch: {{CustomName}} = {{SwitchState}}
{{else}}
Switch not found
{{/getswitch}}

{{#getswitches E.S 'Switch*'}}
{{#each this}}
{{CustomName}} = {{SwitchState}}
{{/each}}
{{/getswitches}}

{{setswitch E.S 'MySwitch' true}}     ← set the switch
{{setswitch E.S 'MySwitch' false}}
```

> `setswitch` searches device names **and** block signal names; anything other than `true` is set to `false`. ⚠️ In SinglePlayer scripts `setswitch` is a no-op (without output).

### Query signal events: `signalevents`

```
{{#signalevents 'Signal1;Signal2'}}
{{#each this}}
Signal {{Name}} triggered by {{TriggeredByPlayer.Name}} at {{TimeStamp}}
{{/each}}
{{else}}
No events since the last call
{{/signalevents}}
```

The block runs per found signal name, the context is the list of that signal's events (newest first) – address the events themselves via `{{#each this}}` (`Name`, `State`, `TimeStamp`, `TriggeredByPlayer`, `TriggeredByEntityId`). Without an elevated script `TriggeredByPlayer` is limited to `Id` and `Name`; the per-signal storage holds max. 10 events.

### Trigger when signal changes: `triggerifsignalgoes`

```
{{#triggerifsignalgoes 'DoorSensor' true}}
Door was opened by {{TriggeredByPlayer.Name}}!
{{/triggerifsignalgoes}}
```

`triggerifsignalgoes` takes exactly two arguments (signal name, desired state) and is an **edge trigger**: the block is rendered only if the signal state changed since the last script cycle – at most one event per cycle (context = the signal event, properties as with `signalevents`). An `{{else}}` runs only if no signal name matches; for a matching signal without a state change nothing is rendered.

### Stopwatch: `stopwatch`

```
Targets:LCD Race Time
{{#stopwatch 'RaceStart' 'RaceFinish' 'Reset'}}
{{Pos}}. {{Name}} — {{TimeTaken}}
{{/stopwatch}}
```

`stopwatch` expects start, stop (and optional reset) signal names. Start/stop/reset events are **consumed** when read (each event counts only once). The block runs per ranking entry; context: `Pos`, `Name`, `Start`, `Stop`, `TimeTaken`, `BestTimeTaken`. Running measurements continue until the current time; if the ranking is empty, `{{else}}` runs.

---

## Teleporter Control

Teleporter devices can be read and configured via script.

> ⚠️ All `set*` teleporter commands require **Elevated Scripts**!

### List teleporters: `teleporters`

```
{{#teleporters E.S 'Teleporter*'}}
Name: {{DeviceName}}
Destination: {{Destination}}
Playfield: {{Playfield}}
{{/teleporters}}
```

Each teleporter object exposes the following `ITeleporterData` properties:

| Property | Description |
|----------|-------------|
| `DeviceName` | Device name of the teleporter |
| `Destination` | Destination name |
| `Target` | Target entity name |
| `Playfield` | Target playfield |
| `SolarSystemName` | Target solar system |
| `Origin` | Origin byte |

### Configure teleporters (Elevated only)

```
{{setteleporter E.S 'Teleporter1' 'TargetName'}}
{{setteleporterdevicename E.S 'Teleporter1' 'NewDeviceName'}}
{{setteleportertarget E.S 'Teleporter1' 'TargetEntity'}}
{{setteleporterplayfield E.S 'Teleporter1' 'Akua'}}
{{setteleporterorigin E.S 'Teleporter1' 3}}
```

| Command | Arguments | Description |
|---------|-----------|-------------|
| `setteleporter` | structure name destination | Set teleporter destination |
| `setteleporterdevicename` | structure name devicename | Change device name |
| `setteleportertarget` | structure name target | Set target entity |
| `setteleporterplayfield` | structure name playfield | Set target playfield |
| `setteleporterorigin` | structure name origin | Set origin byte |

---

## Chat & Teleport

### Chat message to faction/owner

```
{{chat 'Server' 'Your fuel is almost empty!'}}
```

Parameters: `{{chat sender text}}` – exactly two arguments. The message goes to the structure's faction (or to the owner for players without a faction).

### Chat on signal: `chatbysignal`

> ⚠️ Requires a current signal event: the message goes to the player who last triggered the signal – nothing happens without a matching event.

```
{{#chatbysignal 'EntrySensor' 'Base'}}
Welcome to our base, {{Name}}!
{{/chatbysignal}}
```

Parameters: `{{#chatbysignal SignalName sender}}` – exactly two arguments; the block content (with line breaks) is the message. The block context is the triggered player, but only with limited data (`Name`, `Id`).

### Admin chat (elevated/admin scripts only)

```
{{chatglobal 'ServerMsg' 'Maintenance in 10 minutes!'}}
{{chatserver 'System' 'Server is running normally'}}
{{chatplayer PlayerId 'System' 'Private message'}}
{{chatfaction FactionId 'System' 'Faction message'}}
```

### Teleport player: `teleportplayer`

```
{{#devices E.S 'TeleportPad'}}
{{teleportplayer Player this}}                     ← To a device on the structure
{{/devices}}

{{#vector 100 200 -500}}
{{teleportplayer Player this 'PlayfieldName'}}    ← Coordinates as Vector3 (elevated only!)
{{/vector}}

{{teleportplayer Player 100 200 -500}}             ← To world coordinates (elevated only!)
```

Two arguments are required (player, target). Target: a block data record (e.g. `this` from `{{#devices}}`) is allowed without elevated; `Vector3` (`this` from `{{#vector}}` or properties like `{{Pos}}`) and `x y z` world coordinates only in elevated scripts. Playfield name: directly after a block or `Vector3` target (3rd argument) or after `x y z` (5th argument) – elevated scripts only.

---

## Dialogs

### Simple dialog: `dialog`

```
{{#dialog Player 'Title' 'Message' 'OK;Cancel'}}
{{Player.Name}} chose button {{ButtonIdx}}
{{/dialog}}
```

Parameters: `{{#dialog Player|PlayerId|SignalName Title Message Buttons [EnterButtonNr] [EscButtonNr] [MaxChars] [Template] [CloseOnLink] [DialogData] [Placeholders]}}` – title, message and buttons are required (at least four arguments). The buttons are separated with a **semicolon**. The first argument can be a player data record, a player ID or a signal name (the dialog appears at the player who triggered the signal). The block is rendered once the result is available (in the following cycle; context: `ButtonIdx`, `Link`, `PlayerInput`, `Player`, `DialogData`).

### Dialog with content from the block: `dialogbox`

```
{{#dialogbox 'DoorSignal' 0}}
{{Player.Name}} chose button {{ButtonIdx}}
{{else}}
Please choose
Do you want to enter?
Yes;No;Cancel
{{/dialogbox}}
```

Here the dialog content comes from the `{{else}}` block (context there: the player data record): first line = title, last line = buttons (separated with `;`), lines in between = text. The main block renders the result (context: `ButtonIdx`, `Link`, `PlayerInput`, `Player`, `DialogData`). Parameters: `{{#dialogbox Player|PlayerId|SignalName EnterButtonNr [EscButtonNr] [MaxChars] [Template] [DialogData] [Placeholders] [CloseOnLink]}}` – after the first argument the enter button number is required (`0` = no binding); `CloseOnLink` defaults to `true`.

---

## JSON & Data Structures

```
{{#fromjson '{"name":"Test","value":42}'}}
Name: {{name}}, Value: {{value}}
{{/fromjson}}

{{tojson SomeObject}}         ← output object as JSON string (inline helper)

{{#jsontodictionary jsonStr}}
{{#each this}}
{{Key}}: {{Value}}
{{/each}}
{{/jsontodictionary}}
```

`fromjson` and `jsontodictionary` are block helpers: the parsed object becomes the block context.

### Caching data

```
{{set 'myKey' SomeData}}                  ← Temporary (current script run)
{{#use @root.Data.myKey}}...{{/use}}      ← Retrieve

{{setcache 'myKey' SomeData}}             ← Persists between script runs
{{#use @root.CacheData.myKey}}...{{/use}}      ← Retrieve
```

**Store rendered block content as data value:**

```
{{#setblock 'myKey'}}
Calculated: {{#math TankFuel '/' TankFuelMax 1}}{{.}}{{/math}}%
{{/setblock}}
{{#use @root.Data.myKey}}...{{/use}}

{{#setcacheblock 'myKey'}}
{{i18n Key}}
{{/setcacheblock}}
{{#use @root.CacheData.myKey}}...{{/use}}
```

`setblock` and `setcacheblock` are like `set`/`setcache` but store the **rendered content** of the inner block instead of a passed value.

### Arrays and Dictionaries

```
{{#createarray}}
{{set this 'Value1'}}
{{set this 'Value2'}}
First value: {{lookup this 0}}
{{/createarray}}

{{#createdictionary}}
{{set this 'key' 'value'}}
{{/createdictionary}}

{{#concatarrays Array1 Array2}}   ← combine arrays (or dictionaries), result in the block
{{#each this}}{{this}} {{/each}}
{{/concatarrays}}

{{#loop Array}}...{{/loop}}       ← iterate over an array/dictionary
```

`createarray` and `createdictionary` are block helpers: the new array or dictionary is the block context (`this`) and can be filled inside the block with `set`. `concatarrays` is also a block helper – the combined result is available in the block; arrays and dictionaries cannot be mixed. If the result is empty, the `{{else}}` block runs.

### Removing entries: `removeitem` and `removekey`

```
{{#createarray}}
{{set this 'Alpha'}}
{{set this 'Beta'}}
{{removeitem this 'Alpha'}}       ← remove value 'Alpha' from the list
{{#each this}}{{this}} {{/each}}
{{/createarray}}

{{removekey Dictionary 'mykey' 0}}   ← remove a key from a dictionary
```

`removeitem` expects exactly two arguments (list, value) and works on `List<object>` (e.g. from `createarray`). `removekey` expects three arguments (dictionary, key, value) – the third is not evaluated, but must be passed. Only a real `Dictionary<string, object>` (e.g. from external data) is compatible – the dictionaries produced by `createdictionary` and `jsontodictionary` use other types and cause an error message with `removekey`.

### Retrieve array entry as block: `lookupblock`

`lookupblock` is like `lookup` but passes the entry as an object into a template block. It supports arrays, lists, match groups and dictionaries (key access); if the entry does not exist, the `{{else}}` block runs:

```
{{#createarray}}
{{set this 'Alpha'}}
{{set this 'Beta'}}
{{#lookupblock this 0}}
First entry: {{.}}
{{/lookupblock}}
{{/createarray}}
```

---

## Flying

> ⚠️ Game behavior: movement only when **no pilot** is controlling the ship and the **engines are switched on**.

```
{{moveto 1000 200 -500}}    ← Fly toward direction/vector (X Y Z)
{{moveforward 10}}          ← Fly forward at speed 10
{{movestop}}                ← Stop movement
```

> The tags additionally output a control text on the LCD (e.g. `move to (…)`). `moveto` accepts either three numbers (X Y Z) or a vector data record as a single argument.

---

## Database Access

Access the savegame's `global.db` SQLite database:

```
{{#db 'Entities' 5 '+name'}}
{{#each this}}
{{Entities.name}} ({{Entities.entityid}})
{{/each}}
{{/db}}
```

> The block context of `db` is the **list** of all result rows – the rows only become individually reachable through `{{#each this}}`. Each row is grouped by table name, so columns are addressed as `{{TableName.ColumnName}}` (e.g. `{{Entities.name}}`). `Top` defaults to 100; if the query returns no rows, the `{{else}}` block runs.

**Syntax:** `{{#db QueryName [Top] [OrderBy] [AdditionalWhereAnd] [Parameter]}}` – `OrderBy` as `'+Column'` or `'-Column'`; further `[Parameter]` arguments are available in the SQL as `@1`, `@2`, …

**Predefined queries** (non-elevated scripts can only use the player queries; in elevated scripts `Entities` is additionally available as an extended version):

| Query | Contents |
|-------|---------|
| `Entities` | Own structures |
| `DiscoveredPOIs` | Discovered POIs |
| `TerrainPlaceables` | Placed terrain objects |
| `TerrainPlaceablesRes` | Terrain objects with resources |
| `Playfields` | Known playfields |
| `PlayfieldResources` | Resources on playfields |
| `PlayerData` | Player data |
| `Bookmarks` | Bookmarks |

**Default query parameters:**

| Parameter | Value |
|-----------|-------|
| `@PlayerId` | Pilot ID |
| `@FactionId` | Faction ID |
| `@FactionGroup` | Faction group (int) |
| `@EntityId` | Structure ID |

Use [SQLiteBrowser](https://sqlitebrowser.org/) to explore the `global.db` and add custom queries to the configuration.

### Example predefined queries

**Entities:**

```sql
SELECT * FROM Structures 
JOIN Entities ON Structures.entityid = Entities.entityid
JOIN Playfields ON Entities.pfid = Playfields.pfid
JOIN SolarSystems ON SolarSystems.ssid = Playfields.ssid
WHERE (isremoved = 0 AND (facgroup = 0 OR facgroup = 1) AND (facid = @PlayerId OR facid = @FactionId)) {additionalWhereAnd}
```

**PlayerData:**

```sql
SELECT * FROM PlayerData 
JOIN Entities ON Entities.entityid = PlayerData.entityid
JOIN Playfields ON Playfields.pfid = PlayerData.pfid
JOIN SolarSystems ON SolarSystems.ssid = Playfields.ssid
WHERE ((Entities.facgroup = 0 OR Entities.facgroup = 1 OR facgroup = 0 OR facgroup = 1)
  AND (Entities.facid = @PlayerId OR facid = @PlayerId OR Entities.facid = @FactionId OR facid = @FactionId))
  {additionalWhereAnd}
```

---

## External Data (AddOn DLLs)

Retrieve external data from other mods or DLLs:

```
{{#external 'MaxWarp'}}
Maximum jump range: {{.}}
{{/external}}
```

### Providing a DLL for external data

The DLL must implement the `IMod` interface with a `ScriptExternalDataAccess` property:

```csharp
public class ExternalDataAccess : IMod
{
    public IDictionary<string, Func<IEntity, object[], object>> ScriptExternalDataAccess { get; }

    public ExternalDataAccess()
    {
        ScriptExternalDataAccess = new Dictionary<string, Func<IEntity, object[], object>>()
        {
            ["Navigation"] = (entity, args) => entity?.Structure?.Pilot?.Id > 0 ? Navigation(entity) : null,
            ["MaxWarp"   ] = (entity, args) => entity?.Structure?.Pilot?.Id > 0 ? (object)MaxWarp(entity) : null,
        };
    }
}
```

Register the DLL path in the EmpyrionScripting configuration file (base path = mod directory in savegame):

```json
"AddOnAssemblies": [
    "..\\EmpyrionGalaxyNavigator\\EmpyrionGalaxyNavigatorDataAccess.dll"
]
```

![](Screenshots/AddOnAssembly.png)

The DLL can be found in `EmpyrionGalaxyNavigatorDataAccess.zip` included in the ModLoader package, or downloaded from [EmpyrionGalaxyNavigator releases](https://github.com/GitHub-TC/EmpyrionGalaxyNavigator/releases).

---

## SaveGame Scripts

Scripts can also be stored directly in the SaveGame directory:

`[SaveGame]\Mods\EmpyrionScripting\Scripts\`

This path is accessible via `@root.MainScriptPath`.

**Script resolution priority:**

1. `EntityId` (e.g. `12345.hbs`)
2. `PlayfieldName\EntityName` (e.g. `Akua\MyShip.hbs`)
3. `PlayfieldName\EntityType` (e.g. `Akua\CV.hbs`)
4. `EntityName` (e.g. `MyShip.hbs`)
5. `EntityType` (e.g. `BA.hbs`)
6. `PlayfieldName` (e.g. `Akua.hbs`)
7. In the directory itself

> EntityType: `BA` (Base), `CV` (Capital Vessel), `SV` (Small Vessel), `HV` (Hover Vessel)

### File operations (SaveGame scripts only)

```
{{#readfile @root.MainScriptPath 'config.txt'}}
Line 1: {{lookup this 0}}
{{else}}
File not found
{{/readfile}}

{{#writefile @root.MainScriptPath 'output.txt'}}
File content
{{/writefile}}

{{#writefile @root.MainScriptPath 'protocol.txt' true}}
Append (content is appended instead of overwriting)
{{/writefile}}

{{#fileexists @root.MainScriptPath 'config.txt'}}
File exists!
{{/fileexists}}

{{#filelist @root.MainScriptPath '*.hbs' true}}
{{#each this}}
{{this}}
{{/each}}
{{/filelist}}
```

Parameters: `{{#writefile dir filename [append]}}` – `append` (default `false`) appends the content to the file. `filelist` passes the list of file names as the block context (access via `{{#each this}}`); the third argument enables the recursive search.

### Send message to player: `sendmessagetoplayer`

Sends a server chat message directly to a single player (SaveGame scripts only):

```
{{#sendmessagetoplayer PlayerId}}
Hello, your ship is in a danger zone!
{{/sendmessagetoplayer}}
```

The inner block is rendered as the message text. `PlayerId` is the numeric entity ID of the player.

### Change block properties (SaveGame scripts only)

```
{{setdamage Block 100}}     ← Set damage of a block to 100
{{settype Block 4297}}      ← Change block type ID
```

---

## Elevated Scripts

Extended permissions for scripts running in SaveGame directories or on admin structures:

```
{{#lockdevice E.S 2 6 0}}             ← lock a device (block helper; x y z or block data record)
Device is locked
{{else}}
Another script holds the device lock
{{/lockdevice}}

{{#devices E.S 'Container*'}}
{{additems this 4297 100}}            ← add 100x IronOre (this = block of the container)
{{removeitems this 4297 50}}          ← remove 50x IronOre
{{/devices}}

{{#replaceblocks Entity '4297' 0}}    ← replace blocks with item ID 4297 by block 0 (= delete)
{{CheckedBlocks}} / {{TotalBlocks}} blocks processed
{{/replaceblocks}}

{{settype Block TypeId}}              ← change block type (SaveGame only)
{{setdamage Block 100}}               ← set damage (SaveGame only)
```

> `lockdevice` only takes effect every `DeviceLockOnlyAllowedEveryXCycles` cycles. For `additems`/`removeitems` the container must be a block data record (e.g. `this` from `{{#devices}}` or `{{#block}}`). `replaceblocks` needs the entity data of the target structure (elevated).

---

## Script Prioritization

When many scripts run on a structure, control execution frequency:

```
Script:MyScript         ← Every cycle (only when LCD is on)
0Script:MyScript        ← Same as above
1Script:MyScript        ← Every cycle (even when LCD is off!)
3Script:MyScript        ← Every 3rd cycle
5Script:MyScript        ← Every 5th cycle
```

**Execution order with priorities 1, 3, 4:**

```
Cycle 1: Script(1), Script(3), Script(4) — all run
Cycle 2: Script(1)
Cycle 3: Script(1), Script(3)
Cycle 4: Script(1), Script(4)
Cycle 5: Script(1)
Cycle 6: Script(1), Script(3)
...
```

| Priority | Execution | LCD must be on |
|----------|-----------|----------------|
| 0 or none | Every cycle | **Yes** |
| 1–9 | Every Nth cycle | **No** |

---

## C# Scripting Interface

In addition to Handlebars templates, scripts can be written in **C#**. Use the `.cs` extension instead of `.hbs`.

### Script Types

| Extension | Language | Description |
|-----------|----------|-------------|
| `.hbs` | Handlebars template | Standard scripting |
| `.cs` | C# (Roslyn-compiled) | Full C# logic |
| `.dll` | Compiled assembly | Pre-compiled DLL |

> 💡 **Advantage of C# scripts:** Complex logic, loops, custom classes, type safety. **Disadvantage:** Requires basic C# knowledge.

### C# Script Structure

A C# script implements a `Run` method called by the mod:

```csharp
using EmpyrionScripting.Interface;

public class MyScript
{
    public static void Run(IScriptModData root)
    {
        var csRoot = root.CsRoot;

        // Read all items in a container
        var items = csRoot.Items(root.E.S, "MyContainer");

        // Build output
        var output = new System.Text.StringBuilder();
        foreach (var item in items)
            output.AppendLine($"{item.Count}x {item.Name}");

        // Display on all LCDs with matching name
        var displays = csRoot.Devices(root.E.S, "LCD*");
        foreach (var lcd in csRoot.GetDevices<Eleon.Modding.ILcd>(displays))
            lcd.SetText(output.ToString());
    }
}
```

### `IScriptModData` — Root Context (`@root` equivalent)

Every C# script receives an `IScriptModData` object as entry point:

| Property | Type | Description |
|----------|------|-------------|
| `E` | `IEntityData` | The current entity (ship/base) |
| `P` | `IPlayfieldData` | The current playfield |
| `CsRoot` | `ICsScriptFunctions` | C# helper functions |
| `Data` | `ConcurrentDictionary<string,object>` | Temp data store (like `{{set}}`) |
| `CacheData` | `ConcurrentDictionary<string,object>` | Persistent cache (like `{{setcache}}`) |
| `Ids` | `Dictionary<string,string>` | Predefined ID lists |
| `GameTicks` | `ulong` | Current game time in ticks |
| `CycleCounter` | `int` | Script execution counter |
| `IsElevatedScript` | `bool` | Whether script has elevated rights |
| `ConfigEcfAccess` | `IConfigEcfAccess` | Access to ECF configuration |
| `GameOptionsYamlSettings` | `IDictionary<string,object>` | Game options from YAML |
| `DateTimeNow` | `DateTime` | Current date/time |
| `Version` | `string` | Mod version |
| `Console` | `IConsoleMock` | Console output for debugging |
| `SignalEventStore` | `IEventStore` | Signal event storage |

### `IEntityData` — Entity Data (`root.E`)

| Property | Description |
|----------|-------------|
| `Id` | Entity ID |
| `Name` | Entity name |
| `EntityType` | Type (BA, CV, SV, HV, …) |
| `Faction` | Faction data |
| `Pos` | World coordinate position |
| `Forward` | Forward vector |
| `S` | `IStructureData` — structure data |
| `IsLocal` / `IsPoi` / `IsProxy` | Entity flags |
| `BelongsTo` | Parent entity ID |
| `DockedTo` | Docked-to structure ID |
| `ScriptInfos` | Running scripts info |
| `IsElevated` | Whether elevated rights are active |

Methods: `MoveForward(speed)`, `MoveTo(direction)`, `MoveStop()`, `GetCurrent()`, `GetCurrentPlayfield()`

### `IStructureData` — Structure Data (`root.E.S`)

| Property | Description |
|----------|-------------|
| `AllCustomDeviceNames` | All custom device names |
| `Items` | All item stacks (all containers) |
| `ControlPanelSignals` | Control panel signals |
| `BlockSignals` | Block signals |
| `Passengers` | All passengers |
| `Pilot` | Current pilot |
| `Players` | All players on structure |
| `DockedE` | Docked entities |
| `OxygenTank` / `FuelTank` / `PentaxidTank` | Tank wrappers |
| `DamageLevel` | Damage level (0–1) |
| `IsPowerd` | Is structure powered? |
| `IsReady` | Is structure ready? |
| `IsShieldActive` / `ShieldLevel` | Shield status |
| `BlockCount` / `TriangleCount` / `LightCount` | Statistics |
| `TotalMass` | Total mass |
| `HasLandClaimDevice` | Has a land claim device? |
| `MinPos` / `MaxPos` | Bounding box |
| `SizeClass` | Size class |
| `LastVisitedTicks` | Last visitor time |
| `PlayerCreatedSteamId` | Creator's Steam ID |

Methods: `GlobalToStructPos(pos)`, `StructToGlobalPos(pos)`, `GetCurrent()`

### `IPlayerData` - Player Data

| Property | Description |
|----------|-------------|
| `Id` | Player ID |
| `Name` | Player name |
| `Health` / `HealthMax` | Health |
| `Oxygen` / `OxygenMax` | Oxygen |
| `Stamina` / `StaminaMax` | Stamina |
| `Food` / `FoodMax` | Food |
| `BodyTemp` | Body temperature |
| `Radiation` | Radiation level |
| `Credits` | Credits |
| `ExperiencePoints` | Experience points |
| `Kills` / `Died` | Statistics |
| `FactionData` / `FactionRole` | Faction data |
| `Origin` | Origin byte |
| `Bag` / `Toolbar` | Inventory (list of item stacks) |
| `IsPilot` | Currently pilot? |
| `DrivingEntity` / `CurrentStructure` | Current entity |
| `SteamId` / `SteamOwnerId` | Steam IDs |
| `HomeBaseId` | Home base ID |
| `Ping` | Ping in ms |
| `UpgradePoints` | Upgrade points |

Methods: `Teleport(pos)`, `Teleport(playfieldName, pos, rot)`

### `ICsScriptFunctions` - C# Helper Functions (`root.CsRoot`)

| Method | Description |
|--------|-------------|
| `Items(structure, names)` | Read items from containers |
| `Move(item, structure, names, maxLimit?)` | Move items |
| `Fill(item, structure, type, maxLimit?)` | Fill a tank |
| `Devices(structure, names)` | Find devices by name |
| `DevicesOfType(structure, type)` | Find devices by type |
| `GetDevices<T>(block[])` | Get devices as typed interface |
| `GetBlockDevices<T>(structure, names)` | Get block+device tuples |
| `Block(structure, x, y, z)` | Get a single block |
| `EntitiesById(ids)` | Find entities by IDs |
| `EntitiesByName(names)` | Find entities by name |
| `Scroll(content, lines, delay, step?)` | Calculate scroll buffer |
| `Bar(data, min, max, length, barChar?, bgChar?)` | Create progress bar string |
| `Format(data, format)` | Format a value |
| `I18n(id)` / `I18n(id, language)` | Translate item name |
| `ToId(names)` | Item names → IDs |
| `ToName(ids)` | IDs → item names |
| `ConfigById(id)` | ECF block by ID |
| `ConfigByName(name)` | ECF block by name |
| `ConfigFindAttribute(id, name)` | Get ECF attribute |
| `ResourcesForBlockById(id)` | Recipe resources for item |
| `ShowDialog(playerId, config, handler, value)` | Show dialog |
| `WithLockedDevice(structure, block, action, lockFailed?)` | Work with locked device |
| `IsLocked(structure, block)` | Is device locked? |
| `FunctionNeedsMainThread(error)` | Check if main thread required |
| `I18nDefaultLanguage` | Default translation language |

### SaveGame C# Scripts: `IScriptSaveGameRootData`

SaveGame scripts (in `[SaveGame]\Mods\EmpyrionScripting\Scripts\`) use `IScriptSaveGameRootData` (extends `IScriptModData`):

| Property | Description |
|----------|-------------|
| `MainScriptPath` | Path to the scripts directory |
| `ModApi` | Access to the Mod API |
| `ScriptPath` | Path of the current script |

```csharp
using EmpyrionScripting.Interface;

public class MySaveGameScript
{
    public static void Run(IScriptSaveGameRootData root)
    {
        // Fetching the player list from the database is possible here
        var modApi = root.ModApi;
        // ... extended functions
    }
}
```

### Complete C# Script Example

```csharp
using EmpyrionScripting.Interface;
using System.Text;

public class FuelMonitor
{
    public static void Run(IScriptModData root)
    {
        var csRoot = root.CsRoot;
        var structure = root.E.S;

        // Find fuel items
        var items = csRoot.Items(structure, "FuelContainer");
        var sb = new StringBuilder();
        sb.AppendLine("=== Fuel Status ===");

        foreach (var item in items)
        {
            if (item.Key == "EnergyCell")
            {
                sb.AppendLine($"Fuel: {item.Count} cells");

                if (item.Count < 100)
                    sb.AppendLine("⚠️ FUEL CRITICAL!");
            }
        }

        // Write to LCD
        var lcds = csRoot.GetDevices<Eleon.Modding.ILcd>(
            csRoot.Devices(structure, "LCD Status"));
        foreach (var lcd in lcds)
            lcd.SetText(sb.ToString());
    }
}
```

---

## Configuration & Performance

Configuration file: `[SaveGame]\Mods\EmpyrionScripting\Configuration.json`

### Performance & Execution

| Setting | Default | Description |
|---------|---------|-------------|
| `InGameScriptsIntervallMS` | 1000 | Script execution interval in milliseconds |
| `SaveGameScriptsIntervallMS` | 10000 | Interval for SaveGame scripts (ms) |
| `UseEveryNthGameUpdateCycle` | 10 | Only process every Nth GameUpdate call |
| `ScriptsSyncExecution` | 2 | Scripts per cycle (synchronous in game thread) |
| `ScriptsParallelExecution` | 2 | Scripts per cycle (parallel in background) |
| `ScriptLoopSyncTimeLimiterMS` | 200 | Maximum runtime per cycle for synchronous scripts (ms) |
| `ScriptLoopBackgroundTimeLimiterMS` | 2000 | Maximum runtime per cycle for background scripts (ms) |
| `DeviceLockOnlyAllowedEveryXCycles` | 10 | DeviceLock scripts only run every X cycles |
| `ProcessMaxBlocksPerCycle` | 200 | Maximum blocks processed per cycle |
| `ExecMethod` | `ThreadPool` | Execution method: `None`, `ThreadPool`, `Direct`, `BackgroundWorker` |
| `DelayStartForNSecondsOnPlayfieldLoad` | 30 | Delay on playfield load in seconds |

> 💡 **Tip:** Default values are very conservative. Doubling them (and halving `SaveGameScriptsIntervallMS`) makes scripts run more smoothly — but may cause micro-stutters.

### Diagnostics & Debugging

| Setting | Default | Description |
|---------|---------|-------------|
| `LogLevel` | `Message` | Log level: `None`, `Message`, `Debug` |
| `ScriptTracking` | `false` | Track script execution times (output in `ScriptTrackingDebug` LCD) |
| `ScriptTrackingError` | `false` | Enable error tracking for scripts |
| `DetailedScriptsInfoData` | `false` | Collect detailed script info data |

### Access & Security

| Setting | Default | Description |
|---------|---------|-------------|
| `CsScriptsAllowedFor` | `Player` | Who may run C# scripts: `Player`, `Moderator`, `GameMaster`, `Admin` |
| `EntityAccessMaxDistance` | 500 | Maximum distance (in blocks) for accessing other structures |

### Signals & Events

| Setting | Default | Description |
|---------|---------|-------------|
| `MaxStoredEventsPerSignal` | 10 | Maximum number of stored events per signal |

### Scenario & Extensions

| Setting | Default | Description |
|---------|---------|-------------|
| `OverrideScenarioPath` | _(empty)_ | Path to the scenario directory (required for custom scenarios in singleplayer, e.g. ReforgedEden) |
| `AddOnAssemblies` | `[]` | List of additional DLL paths (relative to the mod directory in the savegame) |

### Economy / Salaries

| Setting | Default | Description |
|---------|---------|-------------|
| `GardenerSalary` | 10× `MoneyCard` | Payment per Gardener action |
| `DeconstructSalary` | 10× `MoneyCard` | Payment per deconstruct action |
| `RecycleSalary` | 20× `MoneyCard` | Payment per recycle action |
| `AmountPerNumberOfBlocks` | 10 | Number of blocks per salary unit |
| `DeconstructBlockSubstitutions` | _(list)_ | Blocks replaced by 0 during deconstruction (e.g. alien containers) |

### Display

| Setting | Default | Description |
|---------|---------|-------------|
| `NumberSpaceReplace` | `" "` | Character used as space replacement in number output |
| `BarStandardValueSign` | `█` | Character for the filled part of a progress bar |
| `BarStandardSpaceSign` | `░` | Character for the empty part of a progress bar |

### Tanks (`StructureTank`)

Defines which items can be used to fill structure tanks and in what quantities:

```json
"StructureTank": {
    "Oxygen":   [{ "ItemName": "OxygenBottleLarge",  "Amount": 250, "EcfAmountTag": "O2Value"   }],
    "Fuel":     [{ "ItemName": "FusionCell",          "Amount": 300, "EcfAmountTag": "FuelValue" },
                 { "ItemName": "EnergyCellLarge",     "Amount": 150, "EcfAmountTag": "FuelValue" },
                 { "ItemName": "EnergyCell",           "Amount":  30, "EcfAmountTag": "FuelValue" }],
    "Pentaxid": [{ "ItemName": "PentaxidCrystal",     "Amount":   1 }]
}
```

### Automatic Amount Adjustment (`EcfAmountTag`)

For fuel, O2, etc., the amount can be automatically determined from the ECF configuration of the scenario:

```json
{
    "ItemName": "EnergyCellLarge",
    "Amount": 250,
    "EcfAmountTag": "FuelValue"
},
{
    "ItemName": "OxygenBottleLarge",
    "Amount": 250,
    "EcfAmountTag": "O2Value"
}
```

Disable automatic determination: `"EcfAmountTag": ""`

---

## Predefined ID Lists

These lists can be used in scripts via `@root.Ids.ListName`.

Configuration path: `[SaveGame]\Mods\EmpyrionScripting\Configuration.json` (section `"Ids"`)

> **Note:** Delete the `"Ids"` section from Configuration.json to restore the original lists.

**Usage in scripts:**

```
{{#itemlist E.S.Items @root.Ids.Ore}}
{{Count}}x {{i18n Key}}
{{/itemlist}}

{{#itemlist E.S.Items (concat @root.Ids.WeaponSV @root.Ids.WeaponHV)}}
{{Count}}x {{i18n Key}}
{{/itemlist}}
```

| List | Contents |
|------|---------|
| `Ore` | All ores |
| `Ingot` | All ingots / processed ores |
| `Components` | Crafting components (vanilla) |
| `EdenComponents` | Eden mod components |
| `Medic` | Medical items |
| `Food` | Food items |
| `Ingredient` | Ingredients (all) |
| `IngredientBasic` | Basic ingredients |
| `IngredientExtra` | Extra ingredients |
| `IngredientExtraMod` | Additional mod ingredients |
| `Tools` | Tools |
| `Armor` | Armor sets |
| `ArmorMod` | Armor modifications |
| `Sprout` | Seedlings / plant seeds |
| `BlockL` | Large blocks (CV/BA) |
| `BlockS` | Small blocks (SV/HV) |
| `DeviceL` | Devices (CV/BA) |
| `DeviceS` | Devices (SV/HV) |
| `WeaponPlayer` | Player weapons |
| `WeaponHV` | HV weapons |
| `WeaponSV` | SV weapons |
| `WeaponCV` | CV weapons |
| `WeaponBA` | BA weapons |
| `WeaponPlayerUpgrades` | Weapon upgrade kits |
| `WeaponPlayerEpic` | Epic weapons |
| `AmmoPlayer` | Player ammo |
| `AmmoHV` | HV ammo |
| `AmmoSV` | SV ammo |
| `AmmoCV` | CV ammo |
| `AmmoBA` | BA ammo |
| `AmmoAllEnergy` | All energy ammo |
| `AmmoAllProjectile` | All projectile ammo |
| `AmmoAllRocket` | All rockets |
| `Deco` | Decoration blocks |
| `DataPads` | Data pads / chips |
| `Oxygen` | Oxygen bottles |
| `Fuel` | Fuel cells |
| `Pentaxid` | Pentaxid crystals |
| `OreFurnace` | Ores that can be smelted |
| `Deconstruct` | Blocks designated for deconstruction |
| `Gardeners` | Gardener NPCs |

**Blocks to delete for the Deconstruct script:**

```
"RemoveBlocks" = ",ContainerUltraRare,AlienContainer,AlienContainerRare,..."
```

Lists begin and end with a comma so they can be combined with `concat`:

```
(concat @root.Ids.WeaponHV @root.Ids.WeaponSV @root.Ids.WeaponCV)
(concat '1234,5568' @root.Ids.ArmorMod)
```

---

## Ore and Ingot IDs

### Ores (`@root.Ids.Ore`)

| ID | Internal Name | English |
|----|--------------|---------|
| 4296 | MagnesiumOre | Magnesium Ore |
| 4297 | IronOre | Iron Ore |
| 4298 | CobaltOre | Cobalt Ore |
| 4299 | SiliconOre | Silicon Ore |
| 4300 | NeodymiumOre | Neodymium Ore |
| 4301 | CopperOre | Copper Ore |
| 4302 | PromethiumOre | Promethium Ore |
| 4317 | ErestrumOre | Erestrum Ore |
| 4318 | ZascosiumOre | Zascosium Ore |
| 4332 | SathiumOre | Sathium Ore |
| 4341 | PentaxidOre | Pentaxid Ore |
| 4345 | GoldOre | Gold Ore |
| 4359 | TitaniumOre | Titanium Ore |

### Ingots (`@root.Ids.Ingot`)

| ID | Internal Name | English |
|----|--------------|---------|
| 4319 | MagnesiumPowder | Magnesium Powder |
| 4320 | IronIngot | Iron Ingot |
| 4321 | CobaltIngot | Cobalt Ingot |
| 4322 | SiliconIngot | Silicon Ingot |
| 4323 | NeodymiumIngot | Neodymium Ingot |
| 4324 | CopperIngot | Copper Ingot |
| 4325 | PromethiumPellets | Promethium Pellets |
| 4326 | ErestrumIngot | Erestrum Ingot |
| 4327 | ZascosiumIngot | Zascosium Ingot |
| 4328 | CrushedStone | Crushed Stone |
| 4329 | RockDust | Rock Dust |
| 4333 | SathiumIngot | Sathium Ingot |
| 4342 | PentaxidCrystal | Pentaxid Crystal |
| 4346 | GoldIngot | Gold Ingot |
| 4360 | TitaniumRods | Titanium Rods |

---

## Technical Reference

### Syntax documentation

- [Handlebars.js Guide](http://handlebarsjs.com/guide/)
- [Handlebars Cookbook](https://zordius.github.io/HandlebarsCookbook/index.html)
- [Handlebars.Net](https://github.com/rexm/Handlebars.Net)

### Item properties

| Property | Description |
|----------|-------------|
| `Id` | Unique ID (tokens: `TokenId * 100000 + ItemId`) |
| `IsToken` | `true` if it's a token |
| `ItemId` | Token-independent part of the ID |
| `TokenId` | Token ID (if applicable) |
| `Count` | Quantity |
| `Key` | Internal item name |
| `Name` | Display name |

### String functions

| Function | Description |
|----------|-------------|
| `{{concat a b c}}` | Concatenate values; when an array is passed, the helper uses the **next** argument as the separator |
| `{{substring text 0 10}}` | Substring from index 0, max 10 chars |
| `{{replace text 'old' 'new'}}` | Replace text |
| `{{trim text}}` | Remove whitespace/chars from edges |
| `{{startswith text 'abc'}}` | Does text start with 'abc'? (the `[ignoreCase]` parameter is ignored by the helper) |
| `{{endsswith text 'xyz'}}` | Does text end with 'xyz'? (note: double 's' is intentional) |
| `{{#split text ',' true}}…{{/split}}` | Split text (block helper, array in the block context) |
| `{{#chararray text}}…{{/chararray}}` | Text as character array (block helper) |
| `{{#selectlines MaxLines Start Count}}.{{/selectlines}}` | Trim block output: only if the block delivers more than `MaxLines` lines, exactly `Count` lines starting from line `Start` are output |
| `{{format data '0.00'}}` | Formatted output |
| `{{i18n Key 'English'}}` | Item name in specified language |

### Position functions

Both helpers are block helpers – the result is available in the block context (`{{.}}` or `{{x}}` `{{y}}` `{{z}}`):

```
{{#structtoglobalpos E.S 10 0 5}}{{.}}{{/structtoglobalpos}}           ← structure position → world coordinates
{{#globaltostructpos E.S 100 200 -500}}{{.}}{{/globaltostructpos}}    ← world coordinates → structure position
{{#globaltostructpos E.S 100 200 -500}}{{x}}|{{y}}|{{z}}{{/globaltostructpos}}
```

`globaltostructpos` expects four arguments (structure and three world coordinates).

### Block and texture functions

```
{{#block E.S 10 0 5}}
  Block at position 10/0/5: {{Type}}
{{/block}}

{{#gettexture Block 'T'}}{{.}}{{/gettexture}}      ← read texture ID of top face (T=Top, B=Bottom, N/S/W/E)
{{settexture Block 123 'T,B'}}                     ← set texture on top and bottom face
{{#getcolor Block 'T'}}{{.}}{{/getcolor}}           ← read color ID of top face
{{setcolor Block 5 'N,S'}}                          ← set color ID on north and south face

{{setlockcode Block 1234}}           ← Set lock code on a container/device

{{#blocks E.S 0 0 0 10 10 10}}       ← All blocks in range (0,0,0) to (10,10,10)
{{/blocks}}
```

> `gettexture` and `getcolor` are block helpers (result in the block context), `settexture` and `setcolor` are inline helpers. `setcolor` sets the **color ID** of the block – for LCD text colors see the next section.

### Directly control LCDs

All tags in this section expect the **block data record** of the LCD as first argument (e.g. `this` from `{{#devices}}`):

```
{{#devices E.S 'DisplayPanel'}}
{{settext this 'Hello World!'}}
{{setbgcolor this '000000'}}
{{setfontsize this 20}}
{{/devices}}

{{#gettext LcdBlock}}{{.}}{{/gettext}}        ← read text of an LCD (block helper)
{{settext LcdBlock 'Text'}}                   ← set text
{{#settextblock LcdBlock}}Text from the block directly onto the LCD{{/settextblock}}
{{setbgcolor LcdBlock '000000'}}              ← set background color (RGB hex)
{{setfontsize LcdBlock 20}}                   ← set font size directly
```

In the text of `settext`/`settextblock` format codes are allowed: `[c][ff0000]…[-][/c]` (text color), `[b]`/`[/b]` (bold), `[i]`/`[/i]` (italic), `[u]`/`[/u]` (underlined).

> ⚠️ `setcolor` is registered twice (blocks and LCDs) – currently the block variant wins, which sets a numeric **color ID**. For LCD text colors use the format codes or the `{{color 'rrggbb'}}` tags in the script content instead.

### Item ID conversion

```
{{toid 'IronOre;CobaltOre'}}           ← Names → IDs (separated by ';' or ',')
{{toname '4297;4298'}}                 ← IDs → Names

{{configid 'IronOre'}}                 ← Config ID for item name
{{configattr 4297 'Mass'}}             ← Attribute value for item ID
{{configattrbyname 'IronOre' 'Mass'}}  ← Attribute value for item name
```

All five are inline helpers. Unknown names/IDs are silently skipped.

**Configuration data record in a block:** `configbyid` and `configbyname` provide the complete config entry (ECF attributes) as block context:

```
{{#configbyname 'IronOre'}}
ECF block: {{Name}}
{{#each Attr}}
{{Name}} = {{Value}}
{{/each}}
{{else}}
Name not found
{{/configbyname}}

{{#configbyid 4297}}
{{Name}} – mass {{Values.Mass}}
{{else}}
ID not found
{{/configbyid}}
```

The block context is the ECF block: `{{Name}}` (ECF block name), `{{Attr}}` (list of all attributes with `Name`/`Value`, e.g. via `{{#each Attr}}`) and `{{Values.AttributeName}}` (direct access to an attribute value).

`resourcesforid` is a block helper and returns the recipe (see section below).

### Recipe resources: `resourcesforid`

The `resourcesforid` helper returns the required resources (recipe) for a block/item as a Key/Value collection (ID => amount). It accepts a single ID as argument and allows you to work with the found resources inside the block. Example:

```
Targets:LCD Recipes
Recipe for {{configattr 4297 'Name'}}:
{{#resourcesforid 4297}}
{{#each this}}
- {{Value}}x {{configattr Key 'Name'}} (ID: {{Key}})
{{/each}}
{{else}}
No resources found.
{{/resourcesforid}}
```

Notes:
- Amounts are numeric (double) and may contain fractions (for components calculated per output).
- Inside the block the context is the dictionary `resource-ID => amount`; `{{#each this}}` iterates the entries, where `{{Key}}` is the resource ID and `{{Value}}` the amount.

---

### Helper Reference (complete)

All 145 Handlebars tags at a glance (144 unique names – `setcolor` is registered twice; `gameticks` is a data value, not a registered helper). **Type:** block helpers are called as `{{#tag}}…{{/tag}}`, inline helpers as `{{tag …}}`. **Elevated ✅:** only works in elevated scripts (otherwise an error is output); ⚠️ = only usable with restrictions (details in the respective section); SaveGame = only available in SaveGame scripts.

### Blocks & devices

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `devices` | Block |  | `{{#devices structure names}}` |
| `devicesoftype` | Block |  | `{{#devicesoftype structure types}}` |
| `block` | Block |  | `{{#block structure x y z}}` |
| `blocks` | Block |  | `{{#blocks structure fromX fromY fromZ toX toY toZ}}` |
| `setactive` | Inline |  | `{{setactive block\|device active}}` |
| `setlockcode` | Inline |  | `{{setlockcode block\|device code}}` |
| `gettexture` | Block |  | `{{#gettexture block 'T\|B\|N\|S\|W\|E'}}` |
| `settexture` | Inline |  | `{{settexture block textureid [pos]}}` |
| `getcolor` | Block |  | `{{#getcolor block 'T\|B\|N\|S\|W\|E'}}` |
| `setcolor` | Inline |  | `{{setcolor block colorid [pos]}}` |

### Automation

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `islocked` | Block |  | `{{#islocked structure device\|x y z}}` |
| `lockdevice` | Block | ✅ | `{{#lockdevice structure device\|x y z}}` |
| `additems` | Inline | ✅ | `{{additems container itemid count}}` |
| `removeitems` | Inline | ✅ | `{{removeitems container itemid maxcount}}` |
| `trashcontainer` | Inline |  | `{{trashcontainer structure containername}}` |
| `move` | Block |  | `{{#move item structure names [max]}}` |
| `harvest` | Block |  | `{{#harvest structure devices target gx gy gz [removeDeadPlants]}}` |
| `pickupplants` | Block |  | `{{#pickupplants structure devices target gx gy gz [removeDeadPlants]}}` |
| `replantplants` | Block |  | `{{#replantplants structure target}}` |
| `fill` | Block |  | `{{#fill item structure 'Oxygen\|Fuel\|Pentaxid' [max]}}` |
| `deconstruct` | Block |  | `{{#deconstruct entity containers [corePrefix] [removeItemIds]}}` |
| `recycle` | Block |  | `{{#recycle entity containers [corePrefix] [removeItemIds]}}` |
| `replaceblocks` | Block | ✅ | `{{#replaceblocks entity removeItemIds replaceId}}` |

### Display

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `intervall` | Block |  | `{{#intervall cycles}}` |
| `scroll` | Block |  | `{{#scroll lines delay [step]}}` |
| `selectlines` | Block |  | `{{#selectlines lines from [to]}}` |
| `color` | Inline |  | `{{color 'rrggbb'}}` |
| `bgcolor` | Inline |  | `{{bgcolor 'rrggbb'}}` |
| `fontsize` | Inline |  | `{{fontsize size}}` |

### Entity access

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `entitybyname` | Block | ⚠️ | `{{#entitybyname name [maxdistance]}}` |
| `entitiesbyname` | Block | ⚠️ | `{{#entitiesbyname 'name;name*' [maxdistance] [types]}}` |
| `entitiesbyid` | Block |  | `{{#entitiesbyid 'id1;id2'}}` |
| `entitybyid` | Block |  | `{{#entitybyid id}}` |
| `globaltostructpos` | Block |  | `{{#globaltostructpos structure vector\|x y z}}` |
| `structtoglobalpos` | Block |  | `{{#structtoglobalpos structure vector\|x y z}}` |
| `movestop` | Inline |  | `{{movestop}}` |
| `moveto` | Inline |  | `{{moveto vector}}` / `{{moveto x y z}}` |
| `moveforward` | Inline |  | `{{moveforward speed}}` |

### Items & config

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `configattr` | Inline |  | `{{configattr id attrname}}` |
| `configattrbyname` | Inline |  | `{{configattrbyname name attrname}}` |
| `configid` | Inline |  | `{{configid name}}` |
| `configbyid` | Block |  | `{{#configbyid id}}` |
| `configbyname` | Block |  | `{{#configbyname name}}` |
| `resourcesforid` | Block |  | `{{#resourcesforid id}}` |
| `items` | Block |  | `{{#items structure names}}` |
| `getitems` | Block |  | `{{#getitems structure names}}` |
| `itemlist` | Block |  | `{{#itemlist list ids}}` |
| `itemlistarray` | Block |  | `{{#itemlistarray list ids}}` |
| `maptoid` | Inline |  | `{{maptoid names}}` |
| `orderbylist` | Block |  | `{{#orderbylist list ids}}` |

### LCD

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `settext` | Inline |  | `{{settext lcdBlock text}}` |
| `settextblock` | Block |  | `{{#settextblock lcdBlock}}` |
| `gettext` | Block |  | `{{#gettext lcdBlock}}` |
| `setfontsize` | Inline |  | `{{setfontsize lcdBlock size}}` |
| `setcolor` | Inline |  | `{{setcolor lcdBlock 'rrggbb'}}` – registered twice - the block variant currently wins |
| `setbgcolor` | Inline |  | `{{setbgcolor lcdBlock 'rrggbb'}}` |

### Lights

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `lights` | Block |  | `{{#lights structure names}}` |
| `lightcolor` | Inline |  | `{{lightcolor light 'rrggbb'}}` |
| `lightblink` | Inline |  | `{{lightblink light interval length offset}}` |
| `lightintensity` | Inline |  | `{{lightintensity light intensity}}` |
| `lightrange` | Inline |  | `{{lightrange light range}}` |
| `lightspotangle` | Inline |  | `{{lightspotangle light spotangle}}` |
| `lighttype` | Inline |  | `{{lighttype light type}}` |

### Signals

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `signalevents` | Block |  | `{{#signalevents 'name1;name2'}}` |
| `triggerifsignalgoes` | Block |  | `{{#triggerifsignalgoes 'name1;name2' state}}` |
| `signals` | Block |  | `{{#signals structure names}}` |
| `getsignal` | Block |  | `{{#getsignal structure name}}` |
| `setswitch` | Inline |  | `{{setswitch structure name state}}` |
| `getswitch` | Block |  | `{{#getswitch structure name}}` |
| `getswitches` | Block |  | `{{#getswitches structure 'name1;name2'}}` |
| `stopwatch` | Block |  | `{{#stopwatch startsignal stopsignal [resetsignal]}}` |

### Teleporters

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `teleporters` | Block |  | `{{#teleporters structure names}}` |
| `setteleporter` | Inline | ✅ | `{{setteleporter structure name destination}}` |
| `setteleporterdevicename` | Inline | ✅ | `{{setteleporterdevicename structure name devicename}}` |
| `setteleportertarget` | Inline | ✅ | `{{setteleportertarget structure name target}}` |
| `setteleporterplayfield` | Inline | ✅ | `{{setteleporterplayfield structure name playfield}}` |
| `setteleporterorigin` | Inline | ✅ | `{{setteleporterorigin structure name origin}}` |
| `teleportplayer` | Inline | ⚠️ | `{{teleportplayer player device\|toPos\|x y z [playfieldName]}}` |

### Dialog & chat

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `dialog` | Block |  | `{{#dialog player\|id\|signal title body buttons [...]}}` |
| `dialogbox` | Block |  | `{{#dialogbox player\|id\|signal}}…{{else}}title/body/buttons{{/dialogbox}}` |
| `chatbysignal` | Block |  | `{{#chatbysignal signalname sender}}` |
| `chat` | Inline |  | `{{chat sender text}}` |
| `chatglobal` | Inline | ✅ | `{{chatglobal sender text}}` |
| `chatserver` | Inline | ✅ | `{{chatserver sender text}}` |
| `chatplayer` | Inline | ✅ | `{{chatplayer playerId sender text}}` |
| `chatfaction` | Inline | ✅ | `{{chatfaction factionId sender text}}` |

### Logic

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `if` | Block |  | `{{#if value}}…{{else}}…{{/if}}` |
| `ok` | Block |  | `{{#ok value}}…{{else}}…{{/ok}}` (alias of `if`) |
| `not` | Inline |  | `{{not value}}` |
| `test` | Block |  | `{{#test value 'eq\|neq\|le\|leq\|ge\|geq\|in' compare}}` |
| `regex` | Block |  | `{{#regex value pattern}}` |

### Loops & sorting

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `steps` | Block |  | `{{#steps start end [step] [delay]}}` |
| `loop` | Block |  | `{{#loop array/dictionary}}` |
| `sortedeach` | Block |  | `{{#sortedeach array '[+/-f1,+f2]' [reverse]}}` |
| `sort` | Block |  | `{{#sort array '[+/-f1,+f2]' [reverse]}}` |
| `orderedeach` | Block |  | `{{#orderedeach array '+/-f1,-f2'}}` |
| `order` | Block |  | `{{#order array '+/-f1,-f2'}}` |

### Math

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `vector` | Block |  | `{{#vector x y z}}` |
| `math` | Block |  | `{{#math lvalue op rvalue [digits]}}` |
| `calc` | Inline |  | `{{calc lvalue op rvalue [digits]}}` |
| `min` | Inline |  | `{{min a b}}` |
| `max` | Inline |  | `{{max a b}}` |
| `int` | Inline |  | `{{int value}}` |
| `abs` | Inline |  | `{{abs value}}` |
| `distance` | Inline |  | `{{distance vectorA vectorB [format]}}` |

### Data & JSON

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `gameticks` | - |  | `{{gameticks}}` data value (root context only), not a registered helper |
| `datetime` | Inline |  | `{{datetime [format] [utcoffset]}}` |
| `random` | Block |  | `{{#random start end}}` |
| `use` | Block |  | `{{#use data}}` |
| `set` | Inline |  | `{{set key data}}` / `{{set array value}}` / `{{set dict key value}}` |
| `setcache` | Inline |  | `{{setcache key data}}` |
| `createdictionary` | Block |  | `{{#createdictionary}}` |
| `removekey` | Inline |  | `{{removekey dictionary key value}}` |
| `createarray` | Block |  | `{{#createarray}}` |
| `removeitem` | Inline |  | `{{removeitem list value}}` |
| `lookup` | Inline |  | `{{lookup array/dictionary index/key}}` |
| `lookupblock` | Block |  | `{{#lookupblock array index}}` |
| `concatarrays` | Block |  | `{{#concatarrays array1 [array2 …]}}` |
| `setblock` | Block |  | `{{#setblock key}}` / `{{#setblock array}}` / `{{#setblock dict key}}` |
| `setcacheblock` | Block |  | `{{#setcacheblock key}}` |
| `split` | Block |  | `{{#split string separator [removeEmpty] [trimChars]}}` |
| `jsontodictionary` | Block |  | `{{#jsontodictionary string}}` |
| `fromjson` | Block |  | `{{#fromjson string}}` |
| `tojson` | Inline |  | `{{tojson object}}` |
| `trim` | Inline |  | `{{trim string [trimChars]}}` |
| `concat` | Inline |  | `{{concat a1 a2 …}}` |
| `substring` | Inline |  | `{{substring text startIndex [length]}}` |
| `replace` | Inline |  | `{{replace text find replaceTo}}` |
| `startswith` | Inline |  | `{{startswith text starts [ignoreCase]}}` |
| `endsswith` | Inline |  | `{{endsswith text ends [ignoreCase]}}` (name with a doubled "s") |
| `chararray` | Block |  | `{{#chararray text}}` |
| `external` | Block |  | `{{#external data [args]}}` |

### Formatting

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `i18n` | Inline |  | `{{i18n key\|id [language]}}` |
| `toid` | Inline |  | `{{toid 'name;name2'}}` |
| `toname` | Inline |  | `{{toname 'id;id2'}}` |
| `format` | Inline |  | `{{format data 'format'}}` |
| `bar` | Inline |  | `{{bar data min max length [char] [bgchar] 'l\|r'}}` |

### Database

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `db` | Block |  | `{{#db queryname [top] [orderBy] [additionalWhereAnd] [parameters]}}` |

### SaveGame scripts

| Helper | Type | Elevated | Signature |
|---|---|---|---|
| `fileexists` | Block | SaveGame | `{{#fileexists dir filename}}` |
| `filelist` | Block | SaveGame | `{{#filelist dir filename [recursive]}}` |
| `readfile` | Block | SaveGame | `{{#readfile dir filename}}` |
| `writefile` | Block | SaveGame | `{{#writefile dir filename [append]}}` |
| `sendmessagetoplayer` | Block | SaveGame | `{{#sendmessagetoplayer playerId}}` |
| `setdamage` | Inline | SaveGame | `{{setdamage block damage}}` |
| `settype` | Inline | SaveGame | `{{settype block typeid}}` |

---

ASTIC/TC
