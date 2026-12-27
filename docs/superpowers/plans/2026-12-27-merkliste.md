# Merkliste: mehrere Gegner im Blick (Plan, 2026-12-27)

**Status:** Entwurf, wartet auf Freigabe. Noch kein Code, noch kein Eintrag in
`docs/features/index.md`.

**Ziel:** Du merkst dir per Taste mehrere Gegner. Jeder bekommt eine eigene
Zeile mit Name, Leben und Zauberleiste, an einem festen Platz auf dem
Bildschirm. Das ersetzt mehrere Fokusziele, soweit der Client es zulässt.

**Modul:** `watchlist`, Ordner `Modules/Watchlist/`, Gruppe HUD, in der
Seitenleiste „Merkliste“ (Schlüssel `L["Watch List"]`).

---

## 1. Was geht und was nicht

| Punkt | Stand | Folge für den Entwurf |
|---|---|---|
| Mehrere echte Fokusziele | gibt es nicht, nur die Einheit `focus` | eigene Liste auf Basis der Namensplaketten |
| Klick auf eine Zeile nimmt den Gegner ins Ziel | der direkte Weg über `nameplateN` geht nicht: der Client übergeht ihn ohne Fehler (Testprotokolle anderer Entwickler, Nov./Dez. 2026, und die Wiki-Seite zu Einheiten). Umwege sind noch ungeprüft | **wird versucht**, siehe Abschnitt 1a. Bis dahin trägt der Gegner dieselbe **Nummer** an seiner Plakette, und ein Klick lässt sie aufleuchten |
| Leben, Zaubername, Zauberzeit | geheim, aber anzeigbar | Werte nur in Widgets geben, wie bei den Namensplaketten |
| Name im Dungeon | geheim, aber anzeigbar | direkt in `SetText`, nie vergleichen |
| Gegner nach Verlust der Plakette wiedererkennen | nur wenn `UnitGUID` lesbar ist. Offene Welt: vermutlich ja. Dungeon: laut fremder Messung nein | zwei Betriebsarten, siehe 3.2. **Wird in Etappe 0 gemessen** |
| Gegner ohne Plakette (zu weit weg, Plaketten aus) | keine Daten | Zeile wird grau, „außer Sicht“ |
| Zeilen im Kampf ein- und ausblenden, umsortieren | geht, solange nichts daran geschützt ist | **keine** sicheren Knöpfe in der Liste |

Der letzte Punkt ist die wichtigste Entscheidung: Die Grundliste verzichtet
ganz auf geschützte Rahmen. Dadurch kannst du auch mitten im Kampf Gegner
hinzufügen und entfernen. Ein Weg zum Anvisieren kommt, falls sich einer
findet, als eigene Schicht darüber (Etappe 5).

---

## 1a. Anvisieren per Klick: welche Wege noch offen sind

Vorgabe des Spielers: beides, die Liste **und** der Versuch, dass ein Klick den
Gegner ins Ziel nimmt. Aus dem Client-Quelltext (1.60.1, Stand 2026-12-22)
bleiben diese Wege. `/vfsecrets click` probiert alle im Spiel aus.

| Weg | Aussicht | Wenn er geht |
|---|---|---|
| Fokus auf die Plakette setzen, dann `/target focus` | offen, dazu gibt es keinen fremden Test; `FocusUnit` trägt im Quelltext dieselbe Beschränkung wie `TargetUnit` | ein Klick je Zeile, überschreibt aber deinen Fokus |
| Begleiter angreifen lassen, dann `/target pettarget` | offen, `pettarget` selbst ist erlaubt | nur Jäger und Hexenmeister, schickt den Begleiter los |
| Über die Markierung (Totenkopf usw.) | sehr gering: im Quelltext gibt es weder eine Einheit noch eine Makro-Bedingung für Markierungen. **Setzen** per Klick geht | – |
| Mit der Maus auf einen Einheitenknopf, dann `/target mouseover` | gering: ein fremder Test scheiterte, ein anderer Entwickler behauptet das Gegenteil | ein Klick je Zeile, ohne Nebenwirkung |
| Klickfläche der Plakette unter die Zeile legen | gering: mit sehr großen Plaketten laut Quelle seit dem Start gesperrt, mittlere Größen sind ungeprüft | ein Klick je Zeile, aber nur in einem Umkreis der Plakette |
| Ziel des Ziels der Plakette | gering | nur wenn jemand den Gegner im Ziel hat |
| `/startattack [@nameplateN]` | offen: laut Wiki nimmt der Befehl eine Einheit „ins Visier“; ob er das Ziel wechselt, sagt keine Quelle. Ein Forenbeitrag meint nein | ein Klick je Zeile, beginnt aber anzugreifen |
| Schrittweise: `/targetenemy`, bis der richtige erreicht ist | gut, weil jeder Druck ein normaler Zielwechsel ist. Die Liste erkennt den richtigen und meldet ihn mit Ton und Leuchten | hilft auch bei gleichen Namen, braucht aber mehrere Drücke |
| `/targetexact Name` | geht, ist aber ungenau: bei gleichen Namen wählt das Spiel | Rückfallweg für Gegner mit eindeutigem Namen, Zuweisung nur außerhalb des Kampfes |

**Feste Einheiten, der Weg der Boss-Rahmen.** Boss-Rahmen sind anklickbar,
weil der Client selbst `boss1` bis `boss5` vergibt. Ein Addon kann keinen
gewöhnlichen Gegner dazu machen, aber es gibt weitere solche Einheiten:

| Einheit | Zeigt auf | Nutzen |
|---|---|---|
| `focus` | dein Fokus | der eine echte Merkplatz |
| `party1target` bis `party4target` | die Ziele deiner Gruppe | in Dungeons oft genau die Gegner, um die es geht |
| `boss1` bis `boss5` | Bosse | mehrere Bosse gleichzeitig |
| `pettarget` | das Ziel deines Begleiters | zweiter Merkplatz für Jäger und Hexenmeister |
| `arena1` bis `arena5` | Flaggenträger im Schlachtfeld | haben wir schon (F-104) |

Daraus wird eine zweite, kleine Gruppe **anklickbarer Plätze** unter der
Merkliste. Sie hängt fest an diesen Einheiten, braucht im Kampf keine Änderung
und hängt nicht davon ab, ob einer der Umwege oben klappt.

**Was wir von Boss-Rahmen übernehmen** (geprüft 2026-12-27):

- **Der Rahmen bleibt, die Einheit wechselt.** Jeder Rahmen gehört für immer
  zu einer Einheit; wer dahinter steckt, tauscht der Client aus. Deshalb muss
  im Kampf nichts Geschütztes geändert werden.
- **Das haben wir schon.** `Modules/UnitFrames/Engine.lua` baut so die Spalten
  für `boss1` bis `boss5` und `arena1` bis `arena5`, mit Halter, Mover,
  Aussehen und Optionen. Eine Spalte für die Ziele der Gruppe kommt als
  weitere Einheitenart dazu, statt neu gebaut zu werden.
- **Abgeleitete Einheiten** wie `party1target` melden sich nicht selbst. Der
  Motor fragt `targettarget` und `focustarget` schon regelmäßig ab (`POLLED`);
  dieselbe Abfrage gilt für die Ziele der Gruppe.
- **Lücken schließen im Kampf** geht mit den sicheren Handlern des Clients:
  Rahmen melden ihr Erscheinen, ein sicherer Halter vergibt den freien Platz.
- **Grenze:** Greifen zwei Mitspieler denselben Gegner an, steht er zweimal da.
  Der Vergleich zweier Gruppenziele ist im Dungeon meist geheim.

**Nicht verfolgt:** Tricks, die Informationen am Schutz des Clients vorbei in
sicheren Code schmuggeln. Das wäre ein Umgehen der Sperre und kann mit jedem
Patch oder für das Konto Folgen haben.

---

## 2. So fühlt es sich an

```
┌──────────────────────────────────────┐
│ 1  Defias-Magier               84 %  │  Leben, Farbe nach Gesinnung
│    ▣ Feuerball ▓▓▓▓▓░░░░░░░    1.2   │  Zauberleiste, ihr Platz bleibt frei
├──────────────────────────────────────┤
│ 2  Defias-Räuber              100 %  │
│                                      │
├──────────────────────────────────────┤
│ 3  Murlocseher           außer Sicht │  grau und gedimmt
│                                      │
└──────────────────────────────────────┘
```

- **Merken:** Taste „Gegner merken“. Es gilt der Gegner unter der Maus, sonst
  dein Ziel. Dieselbe Taste auf einem gemerkten Gegner entfernt ihn.
- **Nummer:** Jeder Gegner bekommt die kleinste freie Nummer und behält sie.
  Sie steht in der Zeile und an der Namensplakette.
- **Linksklick auf eine Zeile:** die Nummer an der Plakette leuchtet zwei
  Sekunden auf. Den Gegner klickst du dann selbst an.
- **Rechtsklick auf eine Zeile:** entfernt den Gegner.
- **Dein Ziel und dein Fokus** sind in der Liste umrandet.
- **Tot:** Zeile zeigt „Tot“ und verschwindet nach 3 Sekunden.
- **Leer:** nichts ist zu sehen.

### Festgelegte Regeln

| Frage | Regel | Warum |
|---|---|---|
| Liste voll? | Meldung im Chat, nichts wird verdrängt. Nur eine Zeile „außer Sicht“ darf ersetzt werden, die älteste zuerst | ein gemerkter Gegner verschwindet nie unbemerkt |
| Außer Sicht? | bleibt 30 Sekunden (einstellbar) stehen | kurzes Wegdrehen kostet nichts |
| Lücke in der Mitte? | Zeilen rücken auf, die Nummer bleibt | keine Löcher, trotzdem eindeutig |
| Kampfende? | Liste bleibt (Schalter „Nach dem Kampf leeren“, Standard aus) | Merken vor dem Pull soll halten |
| Ladebildschirm? | Liste wird geleert | alle Plaketten sind neu vergeben |
| Verbündete? | werden nicht angenommen, mit Meldung | erste Version nur für Gegner |

---

## 3. Technik

### 3.1 Dateien

```
Modules/Watchlist/Core.lua      Modul, Standardwerte, ns.WL, Ereignisse, Taste, Befehl
Modules/Watchlist/List.lua      Gedächtnis: merken, entfernen, binden, verlieren (ohne Rahmen)
Modules/Watchlist/Row.lua       eine Zeile: Aufbau, Aussehen, Leben, Zustände
Modules/Watchlist/Cast.lua      Zauberleiste einer Zeile
Modules/Watchlist/Badge.lua     Nummer an der Namensplakette, Aufleuchten
Modules/Watchlist/Options.lua   Optionsseite und Beispielzeilen
```

In der `.toc` direkt nach dem Block `Modules\Nameplates\`, weil `ns.NP.UnitOf`
und `ns.NP.Kick` gebraucht werden. Beide Dateien laden immer; das Modul
Namensplaketten darf ausgeschaltet sein.

### 3.2 Gedächtnis (`List.lua`)

Ein Eintrag:

```lua
{ num = 1, unit = "nameplate7" | nil, guid = "Creature-..." | nil,
  state = "live" | "lost" | "dead", lostAt = 123.4 }
```

- `byUnit[token]` findet den Eintrag zu einer Plakette. Der Token stammt aus
  dem Ereignis und ist nie geheim.
- `guid` wird nur gespeichert, wenn `ns.CanRead(UnitGUID(unit))` ja sagt. Ein
  geheimer Wert wird nie Tabellenschlüssel, nie verglichen, nie gespeichert.
- **Plakette weg** (`NAME_PLATE_UNIT_REMOVED`): `unit = nil`, Zustand `lost`,
  Ereignisse der Zeile sofort abmelden. Der Client vergibt den Token neu; ohne
  diesen Schritt zeigte die Zeile einen fremden Gegner.
- **Plakette da** (`NAME_PLATE_UNIT_ADDED`): nur wenn es verlorene Einträge mit
  `guid` gibt, die GUID lesen und vergleichen. Treffer: wieder `live`.
- **Ohne lesbare GUID** (Dungeon): kein Wiederfinden. Merkst du einen Gegner
  neu, übernimmt er Zeile und Nummer des ältesten verlorenen Eintrags.

**Einheit finden beim Merken**

1. `mouseover`, wenn vorhanden und angreifbar, sonst `target`.
2. `C_NamePlate.GetNamePlateForUnit(...)`, dann `NP.UnitOf(plate)`.
3. Nimmt der Client `mouseover` dort nicht an: die sichtbaren Plaketten mit
   `UnitIsUnit(token, "mouseover")` durchgehen, jede Antwort erst durch
   `ns.CanRead`.
4. Keine Plakette: Meldung „Dieser Gegner hat keine Namensplakette.“

### 3.3 Rahmen

- Ein **Halter** mit fester Größe (Platz für die eingestellte Höchstzahl), an
  dem der Mover hängt. Er bleibt immer eingeblendet und ändert im Kampf weder
  Größe noch Ort. Grund: Hängt der Spieler einen geschützten Rahmen an ihn,
  gilt der Halter selbst als geschützt.
- Die **Zeilen** liegen darin und sind gewöhnliche `Button`-Rahmen. Alle
  werden beim Einschalten gebaut, im Kampf entsteht nichts Neues.
- Mover: `ns:CreateMover(holder, { key = "watchlist", label = L["Watch List"], ... })`
  mit `editPreview`, das Beispielzeilen zeigt.
- Eine Zeile wird nur neu verankert, wenn sich ihr Platz ändert (Regel
  „Re-anchoring under the mouse“ in `docs/concepts.md`).
- Dünne Ränder über `ns.MakeEdges` und `ns.LayoutEdges`, nie `edgeSize = 1`.

### 3.4 Leben

- `ns:SetHealthFill(bar, unit)`; Prozent über `UnitHealthPercent` mit
  `CurveConstants.ScaleTo100` als Formatargument in `SetFormattedText`.
- Ereignisse je Zeile mit `RegisterUnitEvent`: `UNIT_HEALTH`,
  `UNIT_MAXHEALTH`, `UNIT_NAME_UPDATE`, `UNIT_FACTION`. Leben wird höchstens
  alle 0,1 s gezeichnet, kein `OnUpdate`.
- Farbe nach `UnitReaction` und `UnitIsTapDenied`, beide nur nach
  `ns.CanRead`, sonst Standardrot.
- Tod über `UnitIsDead(unit)`, ebenfalls erst nach `ns.CanRead`.

### 3.5 Zauberleiste

Derselbe Weg, der bei den Namensplaketten im Client bestätigt ist:

- `UnitCastingDuration` / `UnitChannelDuration` in `SetTimerDuration`, der
  Client füllt den Balken. Zeit über `ns:DurationText`.
- Name und Symbol unbesehen in `SetText` / `SetTexture`.
- „Nicht unterbrechbar“ über `ns.FoldColor`, Schild über `ns.AlphaFromBool`.
- Unterbrechung bereit: `NP.Kick.Duration()`. Das Modul ruft `NP.Kick.Resolve`
  selbst beim Einschalten und bei `SPELLS_CHANGED` auf.
- `castBarID` steht bei Zaubern an Stelle 10, bei Kanalisierungen an 11. Ein
  Stopp, der zu einem anderen Zauber gehört, darf den Balken nicht schließen.
- Der Farbabgleich (0,1 s) läuft nur, solange jemand zaubert.

`NP.Cast` wird **nicht** direkt benutzt: Es liest die Einstellungen der
Plaketten und fasst deren Rand, Texte und Skalierung an.

### 3.6 Nummer an der Plakette (`Badge.lua`)

- Eigener kleiner Rahmen je Eintrag, an die Basisplakette gehängt. Auf den
  Rahmen des Clients wird nichts geschrieben.
- Größen über `NP.Pixel`-Regel, nie aus einer gemessenen Skalierung.
- Platz: links neben dem Balken, einstellbar links / rechts / oben. Mit unseren
  Plaketten außerhalb von Zielpfeil und Symbolplätzen, damit nichts überlappt.
- Verbotene Plaketten (`IsForbidden`) werden ausgelassen, jeder Zugriff auf
  die Plakette liegt in `pcall`.

### 3.7 Taste und Befehl

- `Bindings.xml`: `CLICK VuloForeverUIWatchButton:LeftButton`. Der Knopf ist
  ein gewöhnlicher, kein sicherer; er funktioniert deshalb auch im Kampf.
- Name der Taste in `ns.OnLocaleReady`, wie bei der Angeltaste.
- `/vfwatch` merkt oder entfernt, `/vfwatch clear` leert, `/vfwatch test` zeigt
  Beispielzeilen. Der Befehl ist im Addon noch frei (geprüft 2026-12-27).

### 3.8 Plaketten außerhalb des Bildes

Die Client-Einstellung `nameplateShowOffscreen` lässt Gegnern im Kampf ihre
Plakette, auch wenn sie nicht im Bild sind. Das ist die beste Hilfe gegen
„außer Sicht“. Schalter „Gegner außerhalb des Bildes behalten“, **Standard
aus**, weil er auch die normalen Plaketten verändert. Der eigene Wert des
Spielers wird mit `ns.HeldCVars` bewahrt und beim Ausschalten zurückgegeben;
`ns.OwnsCVars` für Charaktere, bei denen das Modul aus ist.

---

## 4. Einstellungen

`/vfui → Merkliste`, eine Seite, Zeilen aus `ns.OptionRows`.

| Bereich | Einstellung | Standard |
|---|---|---|
| Allgemein | Höchstzahl Gegner (1 bis 8) | 5 |
| | Verlorene Gegner entfernen nach (5 bis 120 s) | 30 |
| | Nach dem Kampf leeren | aus |
| | Gegner außerhalb des Bildes behalten | aus |
| | Wachsrichtung (nach unten / nach oben) | nach unten |
| Aussehen | Breite, Zeilenhöhe, Abstand | 220 / 22 / 4 |
| | Balkentextur, Schrift, Größe, Umrandung | wie Modulstandard |
| | Hintergrund-Deckkraft, Rand (`ns.BorderRows`) | 60 %, 1 Pixel |
| | Lebenstext (Prozent / aus) | Prozent |
| Zauberleiste | anzeigen, Höhe, Symbol, Zeit | an, 14, an, an |
| | Farben: normal, nicht unterbrechbar, Unterbrechung bereit | wie Namensplaketten |
| Nummer | an der Plakette zeigen, Platz, Größe | an, links, 14 |

Das Modul ist ab Werk eingeschaltet. Solange nichts gemerkt ist, ist nichts zu
sehen und es läuft nichts mit.

---

## 5. Etappen

Jede Etappe endet mit `cd tools && node check.js` = `RESULT: OK` und einem
eigenen Commit.

### Etappe 0: Messen, bevor gebaut wird

**Gebaut 2026-12-27, noch nicht im Spiel gelaufen:** `/vfsecrets click`
(`Modules/Nameplates/TargetProbe.lua`), gegen einen nachgebauten Client
geprüft. Ergebnisse stehen im Chat und nach
`/reload` im Diagnoseprotokoll auf dem N100.

- [ ] Alle Wege aus Abschnitt 1a, außerhalb des Kampfes und im Kampf

- [ ] `UnitGUID` von Ziel und Plakette: lesbar in der offenen Welt außerhalb
      des Kampfes, im Kampf und im Dungeon?
- [ ] Ist die GUID dieselbe, nachdem die Plakette weg war und wiederkam?
- [ ] Nimmt `GetNamePlateForUnit` `target` und `mouseover` an?
- [ ] `UnitIsUnit(nameplateN, "mouseover")`: lesbar?
- [ ] Zauber eines Gegners, der **nicht** dein Ziel ist: kommt `UNIT_SPELLCAST_START`
      für `nameplateN`, und liefert `UnitCastingDuration` ein Objekt?
- [ ] `nameplateShowOffscreen`: vorhanden, im Kampf änderbar, und bleibt die
      Plakette beim Wegdrehen?

**Entscheidung danach:** GUID in der offenen Welt lesbar → Plan wie
beschrieben. Nicht lesbar → Wiederfinden entfällt überall, Etappe 1 wird
kleiner, und der Schalter aus 3.8 wird wichtiger. Ein Weg aus 1a antwortet mit
„YES“ → Etappe 5 wird geplant.

### Etappe 1: Liste mit Leben (F-141)

- [ ] Zeile F-141 und Abnahmekriterien in `docs/features/index.md`, Abschnitt
      „Watch List“ in `docs/concepts.md`
- [ ] `Core.lua`: Modul, Standardwerte, `ns.WL`, Ereignisse
- [ ] `List.lua`: merken, entfernen, binden, verlieren, aufräumen
- [ ] `Row.lua`: Halter, Zeilen, Leben, Zustände, Ziel- und Fokusrand
- [ ] Mover mit Beispielzeilen
- [ ] Taste und `/vfwatch`
- [ ] Texte in allen Sprachdateien (deDE, frFR, esES, ruRU, ptBR)
- [ ] `.toc`; `"watchlist"` in die `off`-Liste der Vorlage „Minimal“
      (`UI/Setup.lua`), die alle HUD-Module ausschaltet

### Etappe 2: Zauberleiste (F-141)

- [ ] `Cast.lua` mit Start, Stopp, Abbruch, Kanalisierung
- [ ] Zeile, die mitten im Zauber gebunden wird, zeigt ihn sofort
- [ ] Farben für „nicht unterbrechbar“ und „Unterbrechung bereit“

### Etappe 3: Nummer an der Plakette (F-141)

- [ ] `Badge.lua`, mit unseren und mit den Plaketten des Clients
- [ ] Aufleuchten bei Linksklick
- [ ] Schalter „Gegner außerhalb des Bildes behalten“

### Etappe 4: Optionen und Abschluss (F-141)

- [ ] `Options.lua`, alles wirkt sofort
- [ ] Skill `adversarial-review` über das ganze Modul, Funde beheben
- [ ] Abnahme im Spiel (Abschnitt 6)

### Etappe 5: Klick zum Anvisieren

- [ ] Anklickbare Plätze: Ziele der Gruppe als neue Spalte im Motor der
      Einheitenfenster, dazu Begleiterziel; Fokus und Bosse gibt es dort schon.
      Jeder einzeln abschaltbar. Vorher in Etappe 0 bestätigt, dass der Klick greift
- [ ] Schrittweise Suche als Taste „Zum gemerkten Gegner“, mit Ton beim Treffer

Nur wenn Etappe 0 einen direkten Weg findet:


- [ ] Sichere Knöpfe als eigene Schicht, außerhalb des Kampfes gebaut, damit
      Merken und Entfernen im Kampf frei bleiben
- [ ] Nebenwirkung des gefundenen Wegs (Fokus, Begleiter) als Schalter, ab Werk aus
- [ ] Kein Weg gefunden: Rückfallweg über eindeutige Namen anbieten oder lassen,
      Entscheidung des Spielers

### Später, eigene Entscheidungen

- **F-142 Kontrolleffekte und eigene Debuffs je Zeile** über den
  `AuraContainer` des Clients, Bausteine aus `Modules/Nameplates/Auras.lua`.
  Container nur außerhalb des Kampfes bauen.
- **F-143 „Merken und markieren“** als zweite Taste, die zugleich ein
  Schlachtzugssymbol setzt. Braucht einen sicheren Knopf, deshalb getrennt von
  der Liste.
- **Bosse** über `boss1` bis `boss5` binden: Diese Einheiten bleiben auch ohne
  Plakette gültig.

---

## 6. Abnahme im Spiel (Entwurf für F-141)

- **Angenommen** du hast einen Gegner im Ziel, **wenn** du die Taste „Gegner
  merken“ drückst, **dann** erscheint eine Zeile mit Nummer, Name und Leben,
  und dieselbe Nummer steht an seiner Plakette.
- **Wenn** du mitten im Kampf zwei weitere Gegner per Maus darüber merkst,
  **dann** kommen sie sofort dazu, ohne Meldung über eine blockierte Aktion.
- **Wenn** ein gemerkter Gegner zaubert, der nicht dein Ziel ist, **dann** läuft
  seine Zauberleiste mit Name, Symbol und Zeit und endet bei Abbruch sofort.
- **Angenommen** du bist in der offenen Welt, **wenn** ein Gegner kurz außer
  Sicht gerät und wiederkommt, **dann** wird seine Zeile grau und danach mit
  derselben Nummer wieder normal.
- **Wenn** eine Plakette verschwindet und ein anderer Gegner auftaucht, **dann**
  zeigt die Zeile nie dessen Leben.
- **Angenommen** du bist im Dungeon, **wenn** du einen verlorenen Gegner neu
  merkst, **dann** übernimmt er die graue Zeile, statt eine zweite zu öffnen.
- **Wenn** drei Gegner denselben Namen tragen, **dann** sind sie an der Nummer
  zu unterscheiden, und der Linksklick lässt den richtigen aufleuchten.
- **Wenn** ein Gegner stirbt, **dann** steht dort „Tot“, und die Zeile
  verschwindet nach 3 Sekunden.
- **Wenn** die Liste voll ist, **dann** sagt es eine Meldung, und kein sichtbarer
  Gegner wird verdrängt.
- **Wenn** du im Bearbeitungsmodus bist, **dann** stehen Beispielzeilen da, und
  der Platz bleibt nach `/reload` erhalten.

---

## 7. Risiken

| Risiko | Gegenmittel |
|---|---|
| Token wird neu vergeben, Zeile zeigt den falschen Gegner | Bindung allein über Hinzufügen/Entfernen der Plakette, Ereignisse sofort abmelden, eigenes Abnahmekriterium |
| Geheimer Wert wird verglichen und wirft im Kampf | `ns.CanRead` vor jeder Entscheidung, `secretlint`, Test mit `/vfsecrets force` |
| Halter wird über eine Mover-Verknüpfung geschützt | Halter bleibt im Kampf unverändert, nur die Zeilen bewegen sich |
| Nummer überdeckt Teile der Plakette | Platz wählbar, Prüfung mit beiden Plaketten-Arten |
| Erwartung „wie ein echter Fokus“ | Beschreibung im Modul sagt klar, was ein Klick tut und was nicht |
| Zwei Arbeiten in denselben Dateien | im Arbeitsbaum liegen offene Taschen-Änderungen in Sprachdateien, `concepts.md` und `features/index.md`; sie werden vor Etappe 1 getrennt committet |

---

## 8. Offene Entscheidungen

Ohne Einspruch gilt der Vorschlag.

1. **Name:** „Merkliste“.
2. **Höchstzahl:** 5 ab Werk, bis 8 einstellbar.
3. **Vorrang beim Merken:** Maus vor Ziel.
4. **„Gegner außerhalb des Bildes behalten“:** aus ab Werk.
