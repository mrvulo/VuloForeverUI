# Features: Stand und Abnahme

Jedes Feature hat eine ID, einen Status und seine **Abnahmekriterien** — die
Prüfschritte im Spiel, nach denen es als fertig gilt. Claude führt diese Liste
bei jeder Änderung nach (siehe CLAUDE.md, „Arbeitsweise“). Wie ein Modul
gedacht ist und welche Regeln nie brechen dürfen, steht in
[../concepts.md](../concepts.md).

**Status:** `geplant` → `gebaut` (Checker grün, im Spiel ungetestet) →
`bestätigt` (vom Spieler im Spiel abgenommen). Ein Fehler setzt zurück auf
`gebaut`, mit einer Zeile unter „Offen“.

Abnahmekriterien in der Form **Angenommen … / Wenn … / Dann …**, damit sie
jemand ohne den Code prüfen kann.

---

## Übersicht

| ID | Feature | Modul | Status | Seit |
|---|---|---|---|---|
| F-01 | XP-Leiste (Overlay auf Client-Leiste, eigene Leiste) | Ressourcenleisten | bestätigt | 0.11.0 |
| F-02 | XP-Tempo über 15 Minuten | Ressourcenleisten | gebaut | – |
| F-03 | XP-Texte seitlich verschiebbar | Ressourcenleisten | gebaut | 0.12.0 |
| F-04 | Taschen-Stil Standard / Modern | Taschen | bestätigt | 0.12.0 |
| F-05 | Suchfeld mit Lupe, Platzhalter, Rand | Taschen | bestätigt | 0.12.0 |
| F-06 | Kategorien-Leiste: Pfeil, Symbole, Raster | Taschen | gebaut | – |
| F-07 | Berufstaschen-Farben, runde Ringe in beiden Stilen | Taschen | bestätigt | – |
| F-08 | Bank-Ansicht unterwegs im Standard-Stil | Taschen | gebaut | – |
| F-09 | Client-Taschen ohne Taint (Bankfach, Bearbeitungsmodus) | Taschen | gebaut | – |
| F-10 | Reagenzientaschen-Tutorial ausblenden | Taschen | gebaut | – |
| F-11 | Tooltip blinkt nicht über Taschenplätzen | Taschen | gebaut | – |
| F-12 | Neue Zauberränge ersetzen den alten | Aktionsleisten | gebaut | 0.12.0 |
| F-13 | Leisten über dem klassischen Band anheben | Aktionsleisten | bestätigt | 0.12.0 |
| F-14 | Freie Taschenplätze am Rucksack | Aktionsleisten | gebaut | 0.12.0 |
| F-15 | Nächster-Schlag-Fähigkeiten leuchten | Cooldown Manager | gebaut | – |
| F-16 | Schrift der Schadenszahlen | Globale Einstellungen | bestätigt | 0.12.0 |
| F-17 | Schnellplündern ohne aufblitzendes Fenster | Komfort | gebaut | 0.12.0 |
| F-18 | Sechs Sprachen, alle Namen übersetzt | Sprachen | gebaut | 0.12.0 |
| F-19 | Einrichtungs-Vorlagen mit echten Modulen | Einrichtung | gebaut | – |
| F-20 | Chat-Tabs ohne Fehler im Kampf | Chat | gebaut | 0.11.0 |
| F-21 | Gelbes „!“ auf Gegenständen, die eine Quest starten | Taschen | gebaut | – |
| F-22 | „Chat kopieren“ zeigt den Text | Chat | gebaut | – |
| F-23 | Fenster „Mögliche Buffs“ mit Empfehlungen pro Rolle | Erinnerungen | gebaut | – |
| F-24 | Eigene DoTs auf Namensplaketten, auch ohne Plakettenkennung (PvP und PvE) | Namensplaketten | gebaut | – |
| F-25 | Mögliche Buffs: wer in der Gruppe den Buff geben kann | Erinnerungen | gebaut | – |
| F-26 | Erinnerung an Fläschchen, Elixier und Essen aus den Taschen; Vorrat-Zahl, läuft bald ab, Aktive mit Haken | Erinnerungen | gebaut | – |
| F-27 | Mögliche Buffs anklickbar (wirken / benutzen) | Erinnerungen | gebaut | – |
| F-28 | Fenster-Skins: Charakter- und Betrachten-Fenster, Standard / Modern | Skins | gebaut | – |
| F-31 | Goldprüfung: zuverlässige Abfrage, fehlend ≠ null, mehr Zähler, aus dem Betrachten-Fenster | Komfort | gebaut | – |
| F-30 | Levelführer-Skin (Standard / Modern / Karten) | Skins | gebaut | – |
| F-29 | Schmuckstücke: Auswahl-Raster beim Drüberfahren, Vormerken im Kampf, Warteschlange respektiert Handwahl, Vorrang kehrt zurück, Shift-Klick-Listen, Listen je Talentverteilung | Komfort | gebaut | – |
| F-32 | Bedrohung in Prozent am Ziel- und Fokusrahmen (Classic / Standard) | Einheitenfenster | gebaut | – |
| F-33 | Buffs und Debuffs abgerundet, Spirale und Ring in derselben Form | Auren | gebaut | – |
| F-34 | Goldprüfung aus dem Rechtsklick-Menü auf einen Spieler | Komfort | gebaut | – |
| F-35 | Durchschnittliche Gegenstandsstufe im Charakterfenster, Farbe wählbar | Skins | gebaut | – |
| F-36 | Taschen-voll-Helfer: Vorschlag zum Löschen und Plündern mit einem Klick | Taschen | gebaut | – |
| F-37 | Erinnerungen: Hinweis auf den Zweck und Knopf zur Buffs-Leiste des Cooldown Managers | Erinnerungen | gebaut | – |
| F-38 | Beim Händler mehrere Stapel kaufen, „Max“ = ein voller Stapel, Shift+„Max“ = bezahlbar und passt in die Taschen | Komfort | gebaut | – |
| F-39 | Schadensmesser: Umrandung und Schatten für alle Texte | Schadensmesser | gebaut | – |
| F-40 | Durchschnittliche Gegenstandsstufe im Betrachten-Fenster | Skins | gebaut | – |
| F-41 | Verzauberungstexte gekürzt und auf den Modellbereich begrenzt | Skins | gebaut | – |
| F-42 | Ausgelieferte Standards = Profil des Spielers (Werkzeug ship_profile.py) | Global | gebaut | – |
| F-43 | Classic-Spielerrahmen: Prozent links, Wert rechts wie beim Ziel | Einheitenfenster | gebaut | – |
| F-44 | Angeltaste: Angel, Köder, Auswerfen, Einholen mit einer Taste; Doppelklick, Schwimmer-Markierung | Komfort | gebaut | – |
| F-45 | Tägliches Wort: Wortspiel im Flug, /vfword | Komfort | gebaut | – |
| F-46 | DoT-Leisten am Ziel mit Stärke beim Neuwirken | Ressourcenleisten | gebaut | – |
| F-47 | Fensterplätze aus unserem Bearbeitungsmodus auch im Blizzard-Layout | Bearbeitungsmodus | verworfen | – |
| F-48 | Berufe-Tab: Symbol über Erzen und Kräutern | Komfort | gebaut | – |
| F-49 | DoT-Restzeit auf dem Symbol, grün wenn Nachwirken nichts abschneidet | Cooldown Manager | gebaut | – |
| F-50 | Funkeln auf dem nächsten Erz oder Kraut | Komfort | gebaut | – |
| F-51 | Freundesliste im dunklen Stil (Modern) | Skins | gebaut | – |
| F-52 | Neuer Zauberrang erscheint nicht doppelt in der Vorschau | Cooldown Manager | gebaut | – |
| F-53 | Talentbedingungen pro Symbol | Cooldown Manager | gebaut | – |
| F-54 | Menge im Teilen-Fenster eintippen | Komfort | gebaut | – |
| F-55 | Bannbare Buffs am feindlichen Ziel leuchten in der Farbe ihrer Art (Magie blau, Wutanfall rot) | Unit Frames | gebaut | – |
| F-56 | Schlüsselbund als einklappbarer Abschnitt im Taschenfenster | Taschen | gebaut | – |
| F-57 | Chat-Eingabezeile: Kanalname und Text in einer Schrift, Textcursor am Textende | Chat | gebaut | – |
| F-58 | Chat-Links treffen genau: Zeitstempel schreibt das Spiel | Chat | gebaut | – |
| F-59 | Klassen-Modul mit Tab je Klasse; Priester: Schild-Bogen und Bogen für Inneres Feuer | Klassen | gebaut | – |
| F-60 | Erinnerungen: eigene Vorwarnzeit für Essen und Lagerfeuer-Buff, Countdown auf ablaufenden Symbolen | Erinnerungen | gebaut | – |
| F-70 | Chat-Verlauf: Spielername in einer zurückgeholten Zeile anklicken und anflüstern | Chat | gebaut | – |
| F-71 | Angeln leichter skillen: Taste im Fenster festlegen, Skill-Anzeige, Stufen-Hinweis, Auto-Beute, Schwimmer hören, Waffen zurück | Komfort | gebaut | – |
| F-72 | Flugleiste: genaue Flugzeit aus den Flugpfaden des Clients, auch beim ersten Flug | Komfort | gebaut | – |
| F-73 | Zeilen mit älterem Zauberrang zeigen den höchsten bekannten Rang | Cooldown Manager | gebaut | – |
| F-74 | Angeln: schnell neu auswerfen mit Strg + Angeltaste | Komfort | gebaut | – |
| F-75 | Angeln: ganze Angelausrüstung anlegen, Angel nach Angelbonus | Komfort | gebaut | – |
| F-76 | Angeln: Ton, wenn der Fisch entkommt, und Erinnerung zum Neuauswerfen | Komfort | gebaut | – |
| F-77 | Angeln: Sitzungsstatistik | Komfort | gebaut | – |
| F-78 | Angeln: kurze Fangübersicht nach dem Einholen | Komfort | gebaut | – |
| F-79 | Taschen: „Am Rucksack anzeigen“ aus dem Währungsfenster zeigt die Währung in der Taschen-Kopfzeile | Taschen | gebaut | – |
| F-80 | Angeln: Mausrad (auch mit Shift/Strg/Alt) als Angeltaste | Komfort | gebaut | – |
| F-81 | Würfelliste: Gruppenbeute-Würfe als eine kompakte, verschiebbare Liste statt der Spiel-Fenster | Komfort | gebaut | – |
| F-82 | Erinnerungen: Klick auf die Essens-Erinnerung isst deine Wahl, sonst das zuletzt gegessene, sonst das beste Essen | Erinnerungen | gebaut | – |
| F-83 | Cooldown Manager: Leuchten bei vollen Ladungen; Proc-Leuchten auch für per ID hinzugefügte Zauber und gleich nach dem Hinzufügen | Cooldown Manager | gebaut | – |
| F-84 | Cooldown Manager: Symbol nur zeigen, solange der Zauber wirkbar ist | Cooldown Manager | gebaut | – |
| F-85 | Flugkarte: Tooltip eines Ziels nennt die Flugzeit, nach einem Flug die echte | Komfort | gebaut | – |
| F-86 | Cooldown Manager: Buff-Phase auch im Kampf | Cooldown Manager | gebaut | – |
| F-87 | Cooldown Manager: rot außer Reichweite, blau ohne genug Kraft | Cooldown Manager | gebaut | – |
| F-88 | Cooldown Manager: Tasten von Haltungs-, Gestalt- und Verstohlenheitsleisten | Cooldown Manager | gebaut | – |
| F-89 | Cooldown Manager: Restzeit-Farbe unter der Schwelle auch im Kampf | Cooldown Manager | gebaut | – |
| F-90 | Cooldown Manager: Gesundheitsstein und Seelenstein als eine Zeile, fehlende Gegenstände ausblenden | Cooldown Manager | gebaut | – |
| F-91 | Beutefenster im Look der anderen Fenster: Rahmen mit rundem Porträt, Namensschilder | Komfort | gebaut | – |
| F-92 | Chat-Seitenleiste: wer online ist (Favoriten, Gilde, Freunde) im Tooltip | Chat | gebaut | – |
| F-93 | Cooldown Manager: eine Seite „Leisten“ statt sechs Reiter, Einstellungen in Abschnitten | Cooldown Manager | gebaut | – |
| F-94 | Cooldown Manager: Rechtsklick-Menü mit Wischart, GCD ausblenden, eigenem Symbol, mehr Leuchtarten | Cooldown Manager | gebaut | – |
| F-95 | Cooldown Manager: Buff-Leiste – Zustand ohne Buff, Buff-Liste des Clients im Plus-Menü, nur Zahlen, Leistenhintergrund | Cooldown Manager | gebaut | – |
| F-96 | Cooldown Manager: Leistenleuchten – ein Buff lässt einen Zauber leuchten, auf der Leiste und am Aktionsknopf | Cooldown Manager | gebaut | – |
| F-97 | SpellID-Schild unter dem Buff-Tooltip der eigenen Aura-Zeilen | Auras / Tooltip IDs | gebaut | – |
| F-98 | Andere Suchzauber der Minimap (Wildtiere aufspüren, Schatzsucher …) bleiben an: nach Tod, Einloggen oder wenn sie ausgingen | Komfort | gebaut | – |
| F-99 | Automatischer Screenshot bei Stufenaufstieg (jede/5./10. Stufe), Bosskill, Erfolg und Schlachtfeldsieg | Komfort | gebaut | – |
| F-100 | Würfelfenster des Spiels: Zähler unter Bedarf/Gier/Transmog/Passen, Namen beim Drüberfahren | Komfort | gebaut | – |
| F-101 | Würfelfenster des Spiels: „BoP“ (rot) bzw. „BoE“ (grün) auf dem Symbol, je nach Bindung | Komfort | gebaut | – |
| F-102 | Elixier-Erinnerung nach Art: Zaubermacht, Manaregeneration, Gesundheitsregeneration, Heilung, Angriffskraft, Schulschaden – je ein Schalter | Erinnerungen | gebaut | – |
| F-103 | Schattenschutz-Erinnerung prüft auch die Gruppe; Klick wirkt Gebet oder Einzelzauber auf den, dem er fehlt | Erinnerungen | gebaut | – |
| F-104 | Flaggenträger im Schlachtfeld als eigene Rahmen: im Edit Mode verschiebbar, im Modern-Look, Klick nimmt ins Ziel | Einheitenrahmen | gebaut | – |
| F-105 | Countdown im Beitrittsfenster des Schlachtfelds: wie lange man noch Zeit zum Betreten hat | Komfort | gebaut | – |
| F-109 | Rote Fehlermeldungen ausblenden: nur Abklingzeit/Ressourcen/Reichweite oder alle | Komfort | gebaut | – |
| F-121 | Ressourcenleisten: der Funke bleibt im Balken, volle und leere Leisten sind gleich lang | Ressourcenleisten | gebaut | – |
| F-122 | Schwungtimer: Symbol des vorgemerkten Angriffs (Heldenhafter Stoß, Spalten, Zermalmen, Raptorstoß) auf der Waffenhand-Leiste | Ressourcenleisten | gebaut | – |
| F-123 | Cooldown Manager: Feuernova ohne Feuertotem nach dem Einloggen und nach einem Totem, das außerhalb des Kampfes endet, richtig als nicht benutzbar | Cooldown Manager | gebaut | – |
| F-124 | Cooldown Manager: „Leuchten, sobald bereit“ nur wenn wirkbar (Haltung, Gestalt, Ressource); Option „In jeder Haltung oder Gestalt leuchten“ | Cooldown Manager | gebaut | – |
| F-125 | Minimap: Zeile mit den Biomen, in denen du stehst; Maus darüber zeigt Ausrüstung, deren Effekte ein Biom nennen | Minimap | gebaut | – |
| F-126 | Minimap: jedes Biom in der Biom-Zeile in eigener Farbe, abschaltbar | Minimap | gebaut | – |
| F-127 | Haltbarkeitswarnung nennt dieselbe Prozentzahl wie die Plätze im Charakterfenster (gerundet) | QoL | gebaut | – |
| F-128 | Haltbarkeitswarnung per Mittelklick für 5 Minuten (oder bis zum Neuladen) ausblenden | QoL | gebaut | – |
| F-129 | Minimap: Schriftart, Umrandung (auch monochrom), Schatten mit Abstand und Farbe für jeden Minimap-Text einzeln | Minimap | gebaut | – |
| F-152 | Zauberleisten der Gruppe: neben jedem Gruppenrahmen des Spiels, was dieses Mitglied gerade zaubert; nur in der Gruppe | Einheitenrahmen | gebaut | – |
| F-151 | Cooldown Manager: alle Tränke im Menü „Tränke & Gesundheitsstein“, nach Art sortiert, auch ohne sie dabeizuhaben | Cooldown Manager | gebaut | – |
| F-155 | Kräuter- und Erzsuche immer an: geprüft bei jedem Einloggen und Neuladen, nach dem Tod und wann immer sie ausgeht | Komfort | gebaut | – |
| F-154 | Erinnerungen: alle stärkenden Verbrauchsgüter aus den Spieldaten je Rolle, Tränke/Öle gegen Elementare, Wildtiere, Dämonen und Untote, Lagerfeuer, Rolle nach Talenten | Erinnerungen | gebaut | – |
| F-157 | Minimap: Ausrüstung gegen die Art des zuletzt anvisierten Gegners (Dämonen, Untote …) auch in der offenen Welt in der Symbolreihe | Minimap | gebaut | – |
| F-153 | Minimap: Kreaturenart des Ziels neben den Biomen, auf Wunsch „Biom“ davor | Minimap | bestätigt | – |
| F-150 | Minimap: Biome wahlweise mit kurzen Namen, mit runden Symbolen und Namen oder nur als Symbole | Minimap | bestätigt | – |
| F-149 | Auren: dunkler Rand mit weichem Schatten um die Symbole | Auren | gebaut | – |
| F-148 | Auren: Aussehen wie die Reihe des Spiels auf Knopfdruck; Zeit unter dem Symbol, Zeitfarbe und Zeitformat | Auren | gebaut | – |
| F-156 | Namensplaketten: Symbol von Zerfetzen (Druide) oder Ausweiden (Schurke) über der Plakette des Ziels ab 3 Kombopunkten und mit genug Energie | Namensplaketten | bestätigt | 0.40.0 |
| F-147 | Namensplaketten: Symbol von Überwältigen über der Plakette des Ziels, sobald es einsetzbar ist | Namensplaketten | gebaut | – |
| F-146 | Eintrag in den Optionen des Spiels unter AddOns, mit Knopf zu den Einstellungen | Oberfläche | gebaut | – |
| F-145 | Namensplaketten zusätzlich als eigenes Addon VuloPlates; neben VuloForeverUI hält es still | Namensplaketten | gebaut | – |
| F-144 | Ziele der Gruppe: Spalte mit den Zielen der Gruppenmitglieder, Klick nimmt den Gegner auch im Kampf ins Ziel | Einheitenrahmen | gebaut | – |
| F-137 | Taschen und Bank: Fenster und Suchfeld mit abgerundeten Ecken, einschaltbar | Taschen | gebaut | – |
| F-136 | Taschen: die Hilfe am Suchfeld steht neben dem Fenster und verdeckt keine Gegenstände | Taschen | gebaut | – |
| F-140 | Upgrade-Pfeil in Taschen und Bank fragt den Ausrüstungsplaner, wenn er installiert ist | Taschen | gebaut | – |
| F-135 | Chat: „Nachricht anzeigen“ bei einer zurückgehaltenen Nachricht zeigt ihren Text | Chat | gebaut | – |
| F-134 | Schadensmesser: bei „Erlittener Schaden (Gegner)“ steht im Tooltip, welcher Spieler wie viel Schaden auf den Gegner gemacht hat | Schadensmesser | gebaut | – |
| F-139 | Minimap: Ausrüstung, deren Effekt bei Tag oder bei Nacht stärker ist, erscheint zur passenden Zeit in der Biom-Reihe | Minimap | gebaut | – |
| F-138 | Minimap: Biome stimmen auch vor Dungeon-Eingängen, in Schlachtzugsflügeln und in jedem Dungeon; zwei übersehene Sumpf-Boni | Minimap | gebaut | – |
| F-133 | Minimap: in Dungeons und Raids zeigen Symbolreihe und Tooltip der Biom-Zeile auch Ausrüstung mit Bonus gegen die Gegnerarten dort (Untote, Dämonen …) | Minimap | gebaut | – |
| F-132 | Minimap: neben dem eigenen kleinen Addon VuloBiom zeigt immer VuloForeverUI die Biome, VuloBiom hält still | Minimap | gebaut | – |
| F-131 | Taschen: ausgezogene Ausrüstung, abgelegte Taschen und aus der Bank Geholtes gelten nicht als neu | Taschen | gebaut | – |
| F-130 | Minimap: Biom-Ausrüstung als Symbolreihe unter der Biom-Zeile (angelegt, in den Taschen, vorher getragen), Anlegen und Zurücktauschen per Klick; Set-Boni mit Biom | Minimap | gebaut | – |
| F-120 | Upgrade-Pfeil richtet sich bei jeder Klasse nach der Spezialisierung | Taschen | gebaut | – |
| F-119 | Sammel-Symbol, Funkeln und Schwimmer: ein anderes Addon, das Objekte markiert, hat Vortritt | Komfort | gebaut | – |
| F-114 | Taschen: Suche findet große Umlaute, Stapelteilen trifft nur den angeklickten Stapel, Gegenstände auf Bankfach-Knöpfe ziehen, markierter Schrott in der Kategorie Schrott | Taschen | gebaut | – |
| F-118 | Cooldown Manager: Rahmen passt bei runden Symbolformen, „Rahmenstärke“ wirkt in jeder Form | Cooldown Manager | gebaut | – |
| F-117 | Cooldown Manager: Knopf „Leiste im Spiel verschieben“; Hinweis, dass die Vorschau nur die Reihenfolge ändert | Cooldown Manager | gebaut | – |
| F-116 | Cooldown Manager: Restzeit steht auf den Symbolen; kein Grauwerden durch die globale Abklingzeit; leere Ausrüstungsplätze, Platznamen und Überlauf berichtigt | Cooldown Manager | gebaut | – |
| F-115 | Cooldown Manager: Buffs-Leiste zeigt nur aktive Buffs, zusammengerückt und aus der Mitte wachsend, auch im Kampf; Kannibalismus, Blutrausch und Verschwinden werden als Buff erkannt | Cooldown Manager | gebaut | – |
| F-112 | Ehre in der Taschen-Kopfzeile; Überfahren von Ehre, Währung oder Gold zeigt den Stand aller Charaktere | Taschen | gebaut | – |
| F-113 | Herkunftshinweis im Chat, wenn der Code unter einem anderen Ordnernamen läuft; Vergleichswerkzeug für fremde Addons | Kern | gebaut | – |
| F-111 | Kampfuhr zählt genau die eigene Zeit im Kampf, auch über ein Neuladen hinweg | Schadensmesser | gebaut | – |
| F-110 | Upgrade-Pfeil bewertet Ausrüstung für Schattenpriester; Zauberstäbe am Distanzplatz verglichen | Taschen | gebaut | – |
| F-106 | Goldprüfung: Verbrauchsgüter und Ruhestein in der Spielspur, Kleingedrucktes unter den Kacheln, eigene Charaktere | Komfort | gebaut | – |
| F-107 | Händlerfenster: Suchfeld über alle Seiten, Treffer als eigene Liste, aus der man kauft wie aus den Zellen des Spiels | Skins | gebaut | – |
| F-108 | Schadensmesser: ein neues Fenster kommt an einen freien Platz neben den anderen, nie über eines | Schadensmesser | gebaut | – |
| F-69 | Fenster des Spiels an der Titelleiste verschieben, Position bleibt gemerkt | Komfort | bestätigt | – |
| F-68 | Chat-Verlauf je Reiter: Flüstern kommt nach dem Einloggen im eigenen Reiter zurück | Chat | gebaut | – |
| F-67 | Handwerkstaschen als eigene, einklappbare Abschnitte im Taschenfenster | Taschen | gebaut | – |
| F-66 | Gold-Tooltip der Taschen: Tagesbilanz ist Verdient minus Ausgegeben, Charakterliste stimmt ab dem Einloggen | Taschen / Komfort | gebaut | – |
| F-65 | Makro-Fabrik: Essen, Trinken, Gesundheitsstein, Tränke, Seelen-, Zauber- und Feuerstein, Manaedelstein als Makros, die Stufe und Taschen folgen | Komfort | gebaut | – |
| F-64 | Erinnerungen: Essen per Rechtsklick aus den Taschen wählen | Erinnerungen | gebaut | – |
| F-63 | Goldprüfung: zwei Charaktere nebeneinander vergleichen | Komfort | gebaut | – |
| F-62 | Reit-Schmuckstück: beim Aufsitzen anlegen, beim Absitzen das vorherige zurück | Komfort | gebaut | – |
| F-61 | Händlerfenster: Gegenstände, die man schon hat (bekannte Rezepte, Reittiere, Haustiere, Spielzeuge), rot getönt | Skins | gebaut | – |

---

## Abnahmekriterien

### F-02 XP-Tempo über 15 Minuten
- Angenommen du hast eine Weile gequestet, **wenn** du 20 Minuten Pause machst und weiterspielst, **dann** springen „EP/h“ und „Stufe in …“ nach wenigen Kills auf das aktuelle Tempo.
- Angenommen du hast gerade `/reload` gemacht, **dann** zeigt die Leiste den Sitzungsschnitt, bis neue Erfahrung kommt.

### F-06 Kategorien-Leiste
- Angenommen die Leiste ist zu, **dann** zeigt der Pfeil nach links; **wenn** du klickst, klappt sie auf und der Pfeil zeigt nach rechts.
- **Dann** sind alle Symbole 22 px, eckig, gleich gerahmt; nicht gewählte grau, gewählte farbig mit Goldrand und Goldbalken; Hover macht farbig.
- **Dann** stößt nichts an den Rahmen, zwischen Leiste und Plätzen liegt eine feine Linie.
- **Wenn** du eine neue Kategorie anlegst, **dann** zeigt sie das Symbol ihres ersten Gegenstands.
- **Wenn** du eine Kategorie anklickst, **dann** bleibt der Knopf „Frei“ in der Leiste und ist anklickbar.
- Angenommen eine Kategorie ist gewählt, **wenn** ihr letzter Gegenstand geht, **dann** zeigt das Fenster wieder alle Gegenstände.

### F-07 Berufstaschen-Farben
- Angenommen eine Reagenzien- oder Berufstasche steckt, **dann** haben ihre Plätze den Farbrand der Taschenart — leer wie belegt, in jeder Ansicht und Kategorie, in beiden Stilen.
- Angenommen eine Leder-Reagenzientasche steckt, **dann** sind ihre Plätze **braun** wie Lederverarbeitung (nicht grün).
- **Dann** steht oben neben den freien Plätzen eine zweite Zahl für die Berufs-/Reagenzientasche (z. B. „6/6“), in derselben Farbe wie ihre Ränder; die normalen Plätze zählen sie nicht mit. *(Zahl wieder da: bestätigt 2026-10-08.)*
- **Wenn** „Abgerundete Plätze“ an ist, **dann** sind die Plätze auch im Standard-Stil rund mit rundem Ring (Qualität vor Taschenfarbe).

### F-08 Bank-Ansicht unterwegs
- Angenommen Stil Standard, **wenn** du im Taschenfenster den Münzknopf drückst, **dann** öffnet sich die Bank-Ansicht im Blizzard-Rahmen mit Bank-Porträt und „vom …“ rechts unter der Titelleiste.
- Angenommen die Bank-Ansicht ist offen, **wenn** du Stil, Größe oder Plätze änderst, **dann** ändert sie sich sofort mit; schaltest du das Taschen-Modul ab, geht sie zu.

### F-09 Client-Taschen ohne Taint
- **Wenn** du an der Bank ein Item aus den Taschen per Rechtsklick benutzt oder einlagerst, **dann** kommt kein `ADDON_ACTION_FORBIDDEN … UNKNOWN()`, auch nicht später in derselben Sitzung.
- Angenommen das erste Bankfach ist noch nicht gekauft, **dann** kauft es der Kaufknopf im Bankfenster ohne Fehler, und das Spiel kauft es nicht mehr von selbst.
- **Wenn** du das Bankfenster mit X oder Escape schließt, **dann** ist der Bankbesuch beendet; ein erneuter Klick auf den Bankier öffnet es wieder, und ein Rechtsklick in den Taschen lagert nichts mehr ein.
- Angenommen du öffnest und schließt die Taschen mehrmals und gehst zur Bank, **dann** kommt kein `ADDON_ACTION_FORBIDDEN … PurchaseBankTab()`.
- **Wenn** du danach den Bearbeitungsmodus öffnest und schließt, **dann** kommt kein Fehler aus `CompactUnitFrame`.
- **Dann** steht nach einigen Sitzungen kein Eintrag `taint` im Diagnoseprotokoll (Claude prüft den Rückkanal).

### F-10 Reagenzientaschen-Tutorial
- Angenommen eine Reagenzientasche liegt in den Taschen oder wurde gerade angelegt, **dann** steht kein gelber Kasten „Ihr habt eine Reagenzientasche erhalten!“ auf dem Bildschirm.

### F-11 Tooltip über Taschenplätzen
- **Wenn** du über einen Gegenstand fährst und stehen bleibst, **dann** bleibt der Tooltip stehen und verschwindet nicht kurz.
- **Dann** steht kein Eintrag `bags … hover lost` im Diagnoseprotokoll.

### F-12 Neue Zauberränge
- **Wenn** du beim Lehrer einen neuen Rang lernst, **dann** liegt er sofort auf jedem Platz, auf dem der bisher höchste Rang lag.
- Angenommen ein niedriger Rang liegt absichtlich auf einem anderen Platz, **dann** bleibt er dort.

### F-14 Freie Taschenplätze
- Angenommen die normalen Taschen sind voll, **dann** zeigt der Rucksack 0, auch wenn Köcher oder Berufstaschen leer sind.

### F-15 Nächster-Schlag-Fähigkeiten
- **Wenn** du Heldenhafter Stoß / Zermalmen / Raptorstoß einreihst, **dann** leuchtet das Symbol im Cooldown Manager gleichzeitig mit dem Aktionsleisten-Knopf und erlischt nach dem Schlag oder beim Abbrechen.

### F-17 Schnellplündern
- **Wenn** du mehrere Gegner hintereinander plünderst, **dann** blitzt kein Plünderfenster auf.
- Angenommen die Taschen sind voll, **dann** bleibt das Fenster in normaler Größe am gewohnten Platz stehen.

### F-18 Sprachen
- **Dann** zeigt die Seitenleiste des Optionsfensters „Globale Einstellungen“, „Komfort“, „Ressourcenleisten“, „Einheitenfenster“, „Profile“; die Reiter „Schriften“, „Stile“. *(Befehlsliste `/vfui help` auf Deutsch: bestätigt.)*
- **Wenn** du Français oder Русский wählst und neu lädst, **dann** erscheint die Oberfläche in der Sprache, kyrillisch ohne Kästchen.

### F-19 Einrichtungs-Vorlagen
- **Wenn** du `/vfui setup` mit „Minimal“ abschließt, **dann** sind Aktionsleisten, Auren, Cooldown Manager, Schadensmesser, Namensplaketten, Erinnerungen, Ressourcenleisten aus.
- **Wenn** du „Heiler“ wählst, **dann** öffnet der Schadensmesser auf Heilung.

### F-20 Chat-Tabs im Kampf
- **Wenn** du im Kampf `/reload` machst, **dann** kommt kein `ADDON_ACTION_BLOCKED` aus `Chat/Tabs.lua`.

### F-21 Quest-Starter markieren
- Angenommen ein Gegenstand startet eine Quest (z. B. Owatankas Schwanzstachel), **dann** trägt sein Platz das gelbe „!“ des Spiels, in beiden Stilen und jeder Platzgröße.
- **Wenn** du die Quest annimmst, **dann** verschwindet das „!“ sofort.
- **Wenn** du „Gegenstände markieren, die eine Quest starten“ ausschaltest, **dann** ist kein „!“ mehr da.

### F-22 Chat kopieren
- **Wenn** du in der Chat-Seitenleiste „Chat kopieren“ klickst, **dann** steht der Verlauf so da wie im Chat: Umlaute, Chinesisch, Koreanisch und Russisch zugleich lesbar, farbig, neueste Zeilen unten; Mausrad scrollt.
- **Dann** haben beide Ansichten („Lesen“ und „Text markieren“) dieselbe kleine Schrift und die Farben des Chats (Beute grün, Systemmeldungen gelb, Kanäle in ihrer Farbe); „|4Spieler:Spieler;“ steht als „Spieler“ da.
- **Wenn** du sofort Strg+C drückst, **dann** ist der ganze Verlauf in der Zwischenablage.
- **Wenn** du „Text markieren“ klickst, **dann** kannst du mit der Maus einen Teil markieren und mit Strg+C kopieren (Chinesisch/Koreanisch dort als Kästchen, kopiert werden die echten Zeichen); „Lesen“ schaltet zurück.

### F-23 Mögliche Buffs
- **Wenn** du unter Erinnerungen „Mögliche Buffs zeigen“ klickst, **dann** öffnet sich rechts neben dem Optionsfenster eine Liste: „Deine Zauber“, „Waffen“ (jede Waffenhand mit Restzeit, Gifte/Öle/Steine aus den Taschen), danach Fläschchen, Elixiere, Tränke, Rollen, Essen — jeweils mit Anzahl.
- Angenommen ein Buff ist auf dir (z. B. ein Elixier, „Satt“, Arkane Intelligenz), **dann** steht darunter grün „Aktiv · 25 Min.“; sonst grau „Nicht aktiv“. Trinkst du etwas, solange das Fenster offen ist, wechselt die Zeile von selbst.
- **Dann** zeigt Maus drüber den Tooltip; Escape oder das X schließt; das Fenster lässt sich ziehen.
- **Wenn** du oben die Rolle wechselst (Nahkampf-, Fernkampf-, Zauberschaden, Heiler, Tank), **dann** wechseln sofort die Empfehlungen: je Kategorie der beste Rang, den deine Stufe erlaubt (Stufe 20 sieht Stufe-20-Sachen), gold „Empfohlen · in den Taschen“ oder grau „nicht in den Taschen“.
- **Dann** stehen unter „Von anderen Klassen“ die Gruppenbuffs für deine Rolle mit Klassennamen in Klassenfarbe — Ausdauer, Mal der Wildnis, Könige, Macht usw., für beide Fraktionen; ab Stufe 55 kommen die Weltbuffs dazu.
- Angenommen ein Schurke, **dann** werden Sofort- und Tödliches Gift empfohlen. Jede Nahkampf- und Tankrolle (auch Schamane) bekommt Elementarwetzstein und Wetzstein, mit Streitkolben oder Stab Gewichtsstein statt Wetzstein.

### F-24 Eigene DoTs auf Namensplaketten
- Angenommen „Alle eigenen Debuffs“ ist an (Standard), **wenn** du einem gegnerischen Spieler (Schlachtfeld, Duell, Weltkampf) oder einem NPC deinen DoT gibst, **dann** erscheint er sofort auf seiner Plakette mit Restzeit und verschwindet, wenn er ausläuft.
- **Dann** stehen die DoTs anderer Spieler dort nicht (außer „Alle Debuffs anzeigen“ ist an).
- **Wenn** du „Alle eigenen Debuffs“ ausschaltest, **dann** zeigt die Plakette nur noch die Debuffs, die das Spiel für Plaketten markiert.

### F-25 Wer kann mir das geben
- Angenommen du bist in einer Gruppe, **dann** stehen unter „Von anderen Klassen“ zuerst die Buffs, die jemand in der Gruppe geben kann; die übrigen stehen unten, blass, mit „Niemand in deiner Gruppe“. Allein ist nichts blass.
- **Wenn** jemand der Gruppe beitritt oder sie verlässt, **dann** ordnet sich die Liste sofort neu.

### F-26 Erinnerung an Verbrauchsgüter
- **Wenn** unter Erinnerungen „Stil“ auf Standard steht, **dann** tragen die Symbole den Aktionsknopf-Rahmen des Spiels; Modern zeigt unseren Rand in der Farbe des Zustands (rot fehlt, gold läuft ab), mit „Abgerundete Symbole“ abgerundet wie die Taschen — in der Leiste und in der Vorschau gleich.
- Angenommen du bist in einem Dungeon, hast ein für deine Rolle passendes Elixier in den Taschen und keins aktiv, **dann** zeigt die Erinnerungsleiste dessen Symbol; ein Linksklick trinkt es, danach verschwindet das Symbol.
- Angenommen du hast nur Essen ohne „Satt“-Wirkung oder gar nichts Passendes dabei, **dann** erscheint kein Symbol.
- **Wenn** „Nur in Dungeons und Schlachtzügen“ aus ist, **dann** gilt das auch in der offenen Welt.
- **Dann** zeigt jedes Symbol, das ein Gegenstand aus den Taschen ist (Fläschchen, Elixier, Essen, Gift/Öl/Stein), unten rechts, wie viele du davon hast; liegt die Zahl bei oder unter „Wenig Vorrat ab“ (Standard 3), ist sie rot. 0 schaltet die Warnung ab.
- Angenommen „Warnen, bevor es ausläuft“ steht auf 5 Minuten, **wenn** dein Fläschchen, Elixier oder „Satt“ noch weniger als 5 Minuten hat, **dann** erscheint sein Symbol mit goldenem Rand („Läuft bald ab“), ein Linksklick erneuert es.
- Angenommen „Aktive mit Haken zeigen“ ist an, **dann** bleiben Buffs, Waffenverzauberungen und Verbrauchsgüter, die gerade auf dir sind, in der Leiste: grau, mit grünem Haken und grünem Rand, ohne Pulsieren; ein Linksklick tut nichts. Läuft eins bald ab oder fehlt es, wird es wieder farbig und anklickbar. Ein aktives Verbrauchsgut, von dem nichts mehr in den Taschen ist, zeigt eine rote 0.
- **Dann** zeigt die Vorschau auf der Optionsseite Haken und Zahl genauso.

### F-27 Mögliche Buffs anklickbar
- **Wenn** du außerhalb des Kampfs im Fenster auf deinen eigenen Zauber klickst, **dann** wirkst du ihn; auf ein Elixier, Essen, einen Trank oder eine Rolle in den Taschen, **dann** wird es benutzt.
- **Wenn** du auf Gift, Öl oder Stein klickst, **dann** kommt es links auf die Waffenhand, rechts auf die Schildhand.
- Angenommen du bist im Kampf, **dann** tut ein Klick nichts und es kommt kein Fehler.

### F-28 Fenster-Skins
- Angenommen „Skins → Fenster-Skins → Stil“ steht auf **Standard**, **wenn** du das Charakterfenster (C) öffnest, **dann** bleibt der Blizzard-Rahmen, aber jeder Ausrüstungsplatz ist abgerundet und trägt einen Ring in der Qualitätsfarbe seines Gegenstands (leer: neutral).
- Angenommen **Modern**, **dann** ist das Fenster flach dunkel mit dünnem Rand: Titel, die Leiste „Stufe 5, Jäger“, Modellhintergrund, Werte-Bereich und Reiter in derselben dunklen Farbe; die Plätze ebenfalls abgerundet in Qualitätsfarbe. Nichts Helles oder Goldenes bleibt stehen.
- **Wenn** du jemanden betrachtest, **dann** sieht das Betrachten-Fenster im gewählten Stil genauso aus.
- **Wenn** „Gegenstandsstufe“ an ist, **dann** steht auf jedem belegten Platz die Stufe (auch beim Betrachten).
- **Wenn** „Verzauberungen als Text“ an ist, **dann** steht neben dem Platz der Name der Verzauberung bzw. von Öl/Gift/Stein auf der Waffe: Waffenhand links, Schildhand darüber, Fernkampf rechts hinter dem Munitionsplatz; nichts liegt auf einem anderen Platz.
- **Wenn** „Waffen-DPS“ an ist, **dann** steht neben Waffenhand, Schildhand (wenn Waffe) und Fernkampf „x.x DPS“, über der Verzauberung, wie im Original links der Waffenhand und rechts hinter dem Munitionsplatz.
- **Wenn** „Haltbarkeit“ an ist, **dann** zeigt jeder Platz mit Haltbarkeit seinen Prozentwert, gelb unter 50 %, rot unter 20 %.
- **Wenn** „Werte-Abschnitte“ an ist, **dann** lassen sich die Abschnitte rechts per Klick auf den Titel ein- und ausklappen, und der Zustand bleibt nach /reload.
- **Dann** wechselt jede Einstellung sofort im offenen Fenster, und im Kampf kommt kein Fehler (Einklappen wartet bis nach dem Kampf).
- **Dann** zeigt die Optionsseite unter „Fenster-Skins“ je eine Karte für Charakterfenster, Betrachten-Fenster und Levelführer: Symbol, Titel, Beschreibung, rechts Aus/Standard/Modern, ein Pfeil klappt die Einstellungen der Karte auf.

### F-29 Schmuckstück-Raster
- **Wenn** du mit der Maus auf einen Schmuck-Platz fährst, **dann** klappt an genau diesem Platz (mittig darüber bzw. darunter, bei gestapelten Plätzen daneben) ein Raster mit allen Schmuckstücken aus den Taschen auf, jedes mit seiner Abklingzeit; fährst du auf den anderen Platz, wandert das Raster mit; es schließt, sobald die Maus Platz und Raster verlässt.
- **Wenn** du im Raster links klickst, **dann** kommt das Schmuckstück in den Platz, an dem das Raster hängt; ein Rechtsklick legt es in den anderen Platz.
- Angenommen du bist im Kampf, **wenn** du klickst, **dann** wird es vorgemerkt (kleines Symbol unten rechts im Platz) und nach dem Kampf angelegt; ein zweiter Klick auf dasselbe hebt die Vormerkung auf.
- **Wenn** du Alt-Klick auf ein Schmuckstück im Raster machst, **dann** verschwindet es aus dem Raster; mit gedrückter Alt-Taste erscheinen ausgeblendete grau und lassen sich per Alt-Klick zurückholen.
- **Wenn** „Stil“ auf Standard steht, **dann** tragen beide Plätze den Aktionsknopf-Rahmen des Spiels (Bronzering, leer die offene Fassung) und sind so groß wie deine Aktionsknöpfe.
- Angenommen Stil Standard, **wenn** ein Schmuckstück Abklingzeit hat, **dann** hat die dunkle Fläche genau die Form des Symbols mit seinen runden Ecken, liegt unter dem Rahmen und ragt nirgends darüber hinaus; kein Stil zeigt den hellen Strich an der laufenden Kante.
- **Wenn** du den Stil bei laufender Abklingzeit umstellst (auch „Abgerundete Plätze“), **dann** passt sich die Fläche sofort der neuen Form an.
- Angenommen Stil Modern und „Abgerundete Plätze“ an (Standard), **dann** sind beide Plätze und jedes Feld im Raster abgerundet wie die Taschen, mit Ring in der Qualitätsfarbe; die Abklingzeit-Spirale folgt der runden Form; eine Vormerkung im Raster hat einen goldenen Ring.
- Angenommen die Warteschlange eines Platzes ist an, **wenn** du von Hand ein passives oder nicht gelistetes Schmuckstück anlegst (z. B. Reitgerte), **dann** bleibt es liegen; der Pfeil wird grau, bis du es wieder ablegst.
- Angenommen die Warteschlange eines Platzes ist an und im Platz steckt ein bereites Schmuckstück von Rang 2, **wenn** das Schmuckstück von Rang 1 in der Tasche wieder bereit ist (höchstens 30 s Abklingzeit), **dann** kommt es außerhalb des Kampfes zurück in den Platz; ein Schmuckstück, das du in den letzten 20 s benutzt hast, bleibt bis dahin stecken, eines, das du selbst angelegt hast, bis es verbraucht ist.
- **Wenn** du im Raster Shift-Linksklick auf ein Schmuckstück machst, **dann** kommt es in die Liste des Platzes, an dem das Raster hängt (über die Stoppmarke), bzw. fliegt wieder heraus; Shift-Rechtsklick tut dasselbe für den anderen Platz. Die Optionsseite zeigt die Änderung sofort.
- **Dann** trägt jedes Feld im Raster, das in einer Liste steht, links oben seinen Rang in der oberen Liste (gold) und links unten den in der unteren (blau); unter der Stoppmarke grau.
- Angenommen du hast die Doppelspezialisierung, **wenn** du die Talentverteilung wechselst, **dann** gelten die Listen (und ihr An/Aus) dieser Verteilung; die Optionsseite nennt, welche gerade bearbeitet wird. Beim ersten Start mit dieser Version bekommen beide Verteilungen eine Kopie der bisherigen Listen.

### F-30 Levelführer-Skin
- Angenommen das Levelführer-Addon ist geladen und die Karte „Levelführer“ steht auf Standard oder Modern, **dann** haben Guide-Fenster (Kopf, Schrittliste, Fußzeile) und die Kästen mit dem aktuellen Schritt samt „Step N“-Reiter den Tooltip-Rahmen des Spiels (Standard) bzw. flach dunkle Flächen mit dünnem Rand (Modern); keine hellen runden Rahmen mehr.
- **Dann** ist der Scrollbalken im Standard-Stil der des Spiels, im Modern-Stil der schmale Balken unserer Fenster.
- **Dann** ist der Wegpfeil gold (Standard) bzw. in der Akzentfarbe (Modern), und das Fenster „Active Targets“ samt Titel-Reiter hat denselben Rahmen; im Kampf neu geöffnet bekommt es ihn nach dem Kampf.
- **Wenn** du über einen Schritt in der Liste fährst, **dann** hellt er sich leicht auf und wird beim Verlassen wieder dunkel.
- **Wenn** du den Stil wechselst oder der Guide einen neuen Abschnitt lädt, **dann** sitzt der Skin sofort richtig; ausschalten wirkt nach /reload.
- Angenommen Stil „Karten“ (nach einem Neustart des Spiels, wegen der neuen Texturen), **dann** ist jeder Schritt der Liste und jeder Kasten mit dem aktuellen Schritt samt Nummer eine eigene abgerundete, dunkle schieferblaue Karte mit hellerem dünnem Rand; das Zonenbild im Kopf bleibt sichtbar, Scrollbalken und Wegpfeil wie bei Modern.

### F-31 Goldprüfung
- **Dann** überlappt in den Spalten nichts: lange Bezeichnungen enden in „…“, Beträge bleiben ganz lesbar.
- Angenommen ein Charakter unter Stufe 10 oder mit unter 10 Gold Höchststand, **dann** heißt das Urteil „Zu wenig Verlauf zum Urteilen“ (grau), nicht rot.
- Angenommen sehr viele Auktionen (≥ 500) und kaum Quests/Kills, **dann** heißt es „Wahrscheinlich ein Bank- oder Handelscharakter“ (blau).
- Angenommen eine Einkommensquelle wird nicht gemeldet, **dann** steht „Teilweise Daten“ bzw. eine Beobachtung „Nicht gemeldet: …“, und das Urteil ist höchstens gelb.
- **Wenn** du unten „Spieler“ klickst, **dann** erscheinen alle geprüften Charaktere mit Suche und sortierbaren Spalten (Name, Stufe, Höchststand, Urteil, letzter Scan); ein Klick öffnet ihre letzte Prüfung.
- **Wenn** du „Verlauf“ klickst, **dann** stehen die gespeicherten Scans des angezeigten Spielers mit Höchststand, Gesamteinkommen und Zuwachs.
- **Wenn** du jemanden betrachtest, **dann** steht unter dem Betrachten-Fenster ein Knopf „Goldprüfung“; ein Klick öffnet die Prüfung daneben und liest die Statistiken. Mit „Gold beim Betrachten prüfen“ passiert das bei jedem Betrachten von selbst.
- **Wenn** du zweimal kurz hintereinander prüfst, **dann** steht „Kurz warten …“ und die zweite Abfrage geht nach wenigen Sekunden von selbst raus.
- Angenommen der Spieler ist zu weit weg, du bist im Kampf oder der Erfolgsvergleich ist offen, **dann** sagt die Prüfung genau das statt nur „keine Statistiken“.
- **Dann** stehen Werte, die das Spiel nicht liefert, als „--“ da, und oben rechts „x / y Zähler lesbar“; neu sind „Durchschnittlich verdient pro Tag“, „Talentumverteilungen“, „Ehrenhafte Siege“; „Mich prüfen“ zeigt die eigenen Zahlen.
- **Angenommen** ein anderer Spieler wird angezeigt, **dann** sieht das Fenster aus wie ein Charakterbogen: oben Porträt (Klassenwappen, wenn er nicht mehr dein Ziel ist), Name in Klassenfarbe, „Stufe 60 Gnom Krieger - <Gilde>“, darunter die Reiter Übersicht · Spieler · Verlauf · Vergleich und rechts in derselben Zeile „Mich prüfen“, „Ziel scannen“, „Bericht kopieren“.
- **Dann** folgen das Urteil mit dem grün/roten Balken, vier große Kacheln mit Symbol (Kreaturen getötet, Quests, Tode, Höchststand Gold) je mit „Du: …“ darunter, und Abschnitte mit Symbol und goldener Überschrift: Einkommen, Ausgaben, Auktionen, Spielweise, Berufe (Balken bis 300), euer Verlauf, Beobachtungen.
- **Dann** steht in Einkommen, Ausgaben, Auktionen und Spielweise rechts neben jedem Wert gedämpft dein eigener (Spalte „Du“); bei „Mich prüfen“ fehlt diese Spalte. Nichts überlappt, lange Bezeichnungen enden in „…“.

### F-32 Bedrohung in Prozent
- Angenommen Stil Classic oder Standard, **wenn** du unter Einheitenfenster „Bedrohung in Prozent“ einschaltest und einen Gegner angreifst, **dann** steht über dem Zielrahmen ein Kästchen mit deiner Bedrohung in Prozent, gefärbt gelb → orange → rot.
- **Dann** überdeckt das Kästchen im Classic-Stil weder Namen noch Porträt; ohne Bedrohung (außer Kampf) ist es weg.
- **Wenn** du den Schalter ausmachst, **dann** verschwindet das Kästchen beim nächsten Bedrohungswechsel; das rote Aggro-Leuchten bleibt.

### F-33 Auren abgerundet
- Angenommen „Abgerundete Symbole“ ist bei Buffs an, **dann** sind Symbol, Rand-Ring und Waffenverzauberungen abgerundet wie die Taschen.
- **Wenn** ein Buff abläuft, **dann** deckt die dunkle Spirale das Symbol bis an den Ring ab; zwischen Spirale und Ring bleibt kein heller Streifen (gilt ebenso für die runden Schmuck-Plätze unter Komfort).
- **Dann** blitzt am Ende der Laufzeit nichts Eckiges über die runden Ecken.

### F-34 Goldprüfung aus dem Rechtsklick-Menü
- Angenommen die Goldprüfung ist an, **wenn** du einen Spieler im Ziel- oder Gruppenrahmen rechts anklickst, **dann** steht unten im Menü „Goldprüfung“; ein Klick scannt ihn und öffnet das Fenster mit dem Ergebnis.
- **Wenn** du danach „Fokus setzen“ aus demselben Menü wählst, **dann** klappt das ohne Fehlermeldung über eine blockierte Aktion.
- Angenommen ein Name im Chat, **dann** gibt es den Eintrag nur, wenn der Spieler gerade Ziel, Fokus oder in deiner Gruppe ist; bei dir selbst und bei NPCs fehlt er.

### F-35 Durchschnittliche Gegenstandsstufe im Charakterfenster
- Angenommen der Charakterfenster-Skin ist an (Standard oder Modern), **wenn** du das Charakterfenster öffnest, **dann** steht in der Stufen-Leiste zwischen „Stufe 24, Schamanin“ und dem Pfeil-Knopf mittig „iLvL 22“ (Durchschnitt der angelegten Ausrüstung, abgerundet wie in den Werten).
- Angenommen Farbe „Nach Qualität“, **dann** hat der Text die Farbe der durchschnittlichen Qualität deiner Teile (meist grün); mit „Eigene Farbe“ die gewählte Farbe, sofort beim Ändern.
- **Wenn** du ein Teil wechselst, **dann** ändert sich der Wert gleich; mit dem Schalter aus oder dem Skin auf „Aus“ ist der Text weg.

### F-36 Taschen-voll-Helfer
- Angenommen die allgemeinen Taschen sind voll, **wenn** du plünderst und „Inventar ist voll“ kommt, **dann** erscheint unter dem Beutefenster eine Leiste „Taschen voll“ mit Symbol, Name und Händlerwert eines Stapels.
- **Dann** ist der Vorschlag Schrott (grau oder markiert), solange es welchen gibt, sonst der billigste andere Stapel; „Anderer“ blättert durch die übrigen Vorschläge.
- **Nie** vorgeschlagen werden Quest-Gegenstände, Berufswerkzeuge (Spitzhacke, Kürschnermesser, Schmiedehammer, Runenrute …), Klassenreagenzien, Munition, Köcher, Taschen, Schlüssel, Gegenstände ohne Verkaufswert, angepinnte Gegenstände, Rüstung/Waffen über Grau und alles ab Selten (blau). Nichts davon → „Nichts in deinen Taschen kann gefahrlos weg.“
- **Wenn** du „Löschen & plündern“ klickst, **dann** verschwindet der Stapel (Chatzeile „Taschen voll: … zerstört“) und die liegengebliebene Beute landet in den Taschen; passt danach noch etwas nicht, kommt der nächste Vorschlag.
- Angenommen die Beute passt auf einen angefangenen Stapel oder ein Platz ist frei, **dann** erscheint keine Leiste; beim Schließen des Beutefensters geht sie weg.

### F-37 Erinnerungen: Zweck und Verweis auf die Buffs-Leiste
- **Wenn** du die Erinnerungen-Seite öffnest, **dann** steht ganz oben grau: für Buffs und Verbrauchsgüter außerhalb des Kampfes; Buffs und Procs im Kampf gehören in die Buffs-Leiste des Cooldown Managers.
- **Wenn** du „Buffs-Leiste öffnen“ klickst, **dann** springt das Fenster zum Cooldown Manager, Reiter „Zauber“, mit der Leiste „Buffs“ ausgewählt; gibt es keine Buffs-Leiste, steht die erste Leiste da (mit „Neue Stärkungszauberleiste hinzufügen“).

### F-38 Beim Händler mehrere Stapel kaufen
- Angenommen genug Gold und freie Plätze, **wenn** du beim Händler Shift auf Wasser klickst, **dann** geht Blizzards Fenster über 20 hinaus, und „Max“ trägt genau einen vollen Stapel ein (Wasser: 20).
- **Wenn** du mit Shift auf „Max“ klickst, **dann** trägt es so viele ein, wie in deine Taschen passen (freie Plätze plus angefangene Stapel), höchstens was dein Gold hergibt und der Händler vorrätig hat.
- **Wenn** du „Okay“ klickst, **dann** kauft das Addon Stapel für Stapel (kurz hintereinander), und im Chat steht „N x … gekauft.“; schließt du den Händler mittendrin, hört es auf.
- Angenommen eine Menge bis zu einem Stapel, **dann** kauft das Spiel wie gewohnt selbst. Waren, die mit Gegenständen bezahlt werden, behalten die Grenze des Spiels.

### F-39 Schadensmesser: Umrandung und Schatten
- **Wenn** du im Reiter „Text“ die Umrandung auf „Dicke Umrandung“ stellst, **dann** bekommen sofort alle Texte des Messers (Namen, Zahlen, Kopfzeile, Aufschlüsselung) den Rand; „Aus den Schrifteinstellungen“ nimmt wieder den aus Globale Einstellungen → Schriften.
- **Wenn** du „Schatten“ einschaltest, **dann** liegt unter jedem Text ein dunkler Schatten (1 px nach rechts unten), sofort sichtbar; aus = kein Schatten.
- Angenommen „Glatte Umrandung“ ist an und der Client kann es, **dann** hat die Umrandung weiche, gleichmäßige Kanten statt Pixelstufen; kann der Client es nicht, ist der Schalter grau.
- Angenommen Timer oder Bedrohungsmesser haben eine eigene Umrandung gewählt, **dann** behalten sie diese; auf „Aus den Schrifteinstellungen“ folgen sie dem Messer.

### F-40 Durchschnittliche Gegenstandsstufe im Betrachten-Fenster
- Angenommen der Betrachten-Skin ist an, **wenn** du einen Spieler betrachtest, **dann** steht rechts neben „Stufe 30, Jäger“ „iLvL …“ (der Wert des Spiels für diesen Spieler), sobald seine Daten da sind.
- **Dann** hat der Text dieselbe Farbregel wie dein Charakterfenster (nach Qualität seiner Teile oder deine eigene Farbe) und überlappt weder den Stufentext noch den Rahmen.
- **Wenn** du „Durchschnittliche Gegenstandsstufe anzeigen“ in der Karte Betrachten-Fenster ausschaltest, **dann** ist der Text weg.

### F-41 Verzauberungstexte gekürzt
- **Wenn** du Charakter- oder Betrachten-Fenster öffnest, **dann** stehen Verzauberungen kurz da: „Ausdauer +3 und Rüstung +10“ → „Ausd +3, Rüst +10“, „Beweglichkeit +5“ → „Bew +5“, „Schwache Tempo-Steigerung“ → „Tempo“.
- **Dann** bleiben die Texte im Modellbereich zwischen den Platz-Spalten: jede Seite höchstens bis zur Mitte, linke und rechte Texte derselben Zeile berühren sich nie; was trotzdem zu lang ist, endet in „…“.
- Angenommen ein englischer Client, **dann** gilt dasselbe mit „Sta“, „Agi“, „Arm“ usw.; andere Sprachen behalten den Text und werden nur begrenzt.
- **Wenn** ein angelegtes Teil eine Verzauberung bekommt (selbst oder über das Handelsfenster), **dann** steht sie sofort neben dem Platz, ohne `/reload` und ohne das Teil neu anzulegen.

### F-42 Ausgelieferte Standards aus dem Spielerprofil
- Angenommen ein neuer Charakter ohne eigene Einstellungen (oder „Modul zurücksetzen“), **dann** sieht alles aus wie auf Vulo: Classic-Einheitenfenster, abgerundete Auren, Taschen mit BoE und Positionen, Schadensmesser mit Umrandung, Ressourcenleisten, Schrift Expressway auch für Spieltext.
- **Dann** sind alle Module an außer dem Cooldown Manager.
- Angenommen ein Spieler hat etwas selbst eingestellt, **dann** bleibt sein Wert; nur nie geänderte Einstellungen bekommen den neuen Standard.
- Angenommen ein Krieger mit eigener Cooldown-Manager-Leiste, **dann** stehen dort keine Schamanen-Zauber.

### F-43 Classic-Spielerrahmen: Statustext wie beim Ziel
- Angenommen Stil Classic und „Statustext auf den Balken“ an, **dann** zeigt der Spielerrahmen „100%“ links und „594“ rechts auf dem Lebensbalken, beim Mana „100%“ und „796“ — in Höhe und Schrift genau wie der Zielrahmen daneben; kein mittiges „594 / 594“ mehr.
- **Wenn** du Schaden nimmst oder Mana verbrauchst, auch im Kampf, **dann** laufen Prozent und Wert mit.
- Angenommen Wut oder Energie, **dann** steht nur der Wert (wie bei Blizzard). Tot, als Geist oder im Fahrzeug zeigt der Rahmen wieder Blizzards eigenen Text.
- **Wenn** du „Statustext auf den Balken“ ausschaltest, **dann** sind unsere Texte weg und Blizzards Anzeige ist zurück.
- **Dann** sitzen bei Spieler, Ziel und Fokus alle Balkentexte auf den sichtbaren Balken: in der Höhe mittig, links und rechts mit demselben Abstand (3 px) zum Balkenrand, Leben und Mana gleich.
- **Wenn** du im Kampf ein neues Ziel nimmst, **dann** bleibt dessen HP-Wert rechts im Lebensbalken und springt nicht neben das Porträt.
- **Wenn** du Schaden bekommst (deutscher Client), **dann** steht die Schadenszahl mittig auf deinem Porträt, nicht nach links versetzt.

### F-44 Angeltaste
- Angenommen eine Taste ist unter Tastenbelegung → AddOns → „VuloForeverUI: Angeln“ belegt und eine Waffe in der Hand, **wenn** du die Taste drückst, **dann** legt sie die Angel aus den Taschen an; nächster Druck: der beste Köder, den dein Angelskill erlaubt (wenn keiner drauf ist); nächster Druck: Auswerfen.
- **Wenn** der Schwimmer draußen ist und anbeißt, **dann** holt dieselbe Taste ihn ein (Beute öffnet sich); über dem Schwimmer sitzt das Interaktionssymbol des Spiels.
- **Dann** sind deine Soft-Target-Einstellungen ein paar Sekunden nach dem Angeln wieder wie vorher — auch nach Kampf oder `/reload` mitten im Angeln.
- Angenommen „Mit Doppel-Rechtsklick auswerfen“ ist an, **wenn** du mit der Angel in der Hand schnell zweimal rechts in die Welt klickst, **dann** wirft sie aus; einfacher Rechtsklick dreht weiter die Kamera, und im Kampf verhält sich Rechtsklick ganz normal.
- **Wenn** „Angeltaste“ aus ist, **dann** tut die belegte Taste nichts.

### F-71 Angeln leichter skillen
- Angenommen `/vfui → Komfort → Angeln` ist offen, **wenn** du „Taste festlegen“ klickst und eine Taste drückst (auch mit Shift, Strg oder Alt, oder Maustaste 3 bis 5 über dem kleinen Fenster), **dann** ist sie die Angeltaste, „Aktuelle Taste“ zeigt sie, und der Chat sagt, was vorher auf ihr lag. Eine vorher belegte Angeltaste ist danach frei. Esc bricht ab; ein Kampf schließt das Fenster.
- **Wenn** du „Taste entfernen“ klickst, **dann** ist keine Angeltaste mehr belegt und der rote Hinweis steht wieder da.
- Unter „Skillen“ steht „Angelskill: 215 / 225“ (ohne Angeln: ein roter Hinweis).
- Angenommen „Melden, wenn eine Stufe voll ist“ ist an, **wenn** der Skill das Maximum seiner Stufe erreicht (75/75, 150/150, 225/225), **dann** sagt eine Zeile im Chat, dass die nächste Stufe beim Angellehrer wartet — einmal je Stufe, auch nicht wieder nach `/reload`.
- Angenommen „Beute beim Angeln automatisch aufheben“ ist an und das automatische Plündern des Spiels aus, **wenn** du einholst, **dann** landet der Fang ohne Klick in der Tasche; ein paar Sekunden nach dem Angeln ist das Spiel wieder auf deiner Einstellung.
- Angenommen „Schwimmer besser hören“ ist an, **wenn** die Leine draußen ist, **dann** sind Effekte voll und ohne Dämpfung über die Entfernung, Musik, Umgebung, Stimmen und Nebengeräusche (Begleiter, Emotes, Rüstungsrascheln, Fehlerstimme) stumm, auch mit dem Spiel im Hintergrund — der Platscher hebt sich deutlich ab; ein paar Sekunden nach dem Angeln sind deine Lautstärken zurück.
- Angenommen „Waffen beim Aufsitzen zurück“ ist an und die Angeltaste hat die Angel angelegt, **wenn** du aufsitzt, **dann** liegen die Waffen von vorher wieder in den Händen. Hast du inzwischen selbst etwas anderes angelegt, passiert nichts.

### F-72 Genaue Flugzeit beim ersten Flug
- Angenommen eine Route ist noch nie geflogen (z. B. Burg Cenarius → Gadgetzan), **wenn** du abfliegst, **dann** zeigt die Flugleiste die Gesamtzeit ohne „~“, und du landest höchstens ein paar Sekunden neben ihr.
- **Dann** stehen auch die Zeiten bis zu den Zwischenstopps im Streifen unter der Leiste ohne „~“ und stimmen auf wenige Sekunden.
- **Wenn** eine Route schon geflogen ist, **dann** gilt die gemessene Zeit wie bisher.
- **Wenn** dieselben zwei Orte über andere Zwischenstopps geflogen werden als beim letzten Mal (z. B. nach einem neu gelernten Flugpunkt), **dann** gilt die alte Zeit nicht: Die Leiste rechnet neu und merkt sich die Zeit für diese Stopps eigens. Gemeldet am 2026-12-08: 4:00 geflogen gegen gemerkte 3:26.
- **Wenn** eine Zeit abläuft, während du noch in der Luft bist, **dann** steht im Streifen „gleich“ statt „~0:00“.

### F-73 Höchster bekannter Rang
- Angenommen ein Zauber mit Abklingzeit steht mit Rang 1 auf einer Leiste, **wenn** du Rang 2 lernst, **dann** bleibt das Symbol an seinem Platz, der Tooltip zeigt Rang 2, und nach dem Wirken von Rang 2 läuft die Abklingzeit auf dem Symbol.
- Angenommen ein Buff steht mit „Aktive Phase anzeigen“ und einer älteren Rang-ID auf der Leiste (auch per ID hinzugefügt), **wenn** du den höchsten Rang wirkst, **dann** zeigt das Symbol außerhalb des Kampfes die ablaufende Buffdauer.
- Angenommen eine Zeile hat eigene Einstellungen (z. B. Glühen), **wenn** du den neuen Rang über „+“ noch einmal auf dieselbe Leiste setzt, **dann** bleibt die Zeile an ihrem Platz und behält ihre Einstellungen; auf eine andere Leiste wandert sie mit ihren Einstellungen ans Ende.

### F-74 Schnell neu auswerfen
- Angenommen „Schnell neu auswerfen mit Strg“ ist an und die Leine ist draußen, **wenn** du Strg + Angeltaste drückst, **dann** bricht der Wurf ab und die Angel wirft sofort neu aus, ohne Angel oder Köder anzufassen.
- **Wenn** die Leine nicht draußen ist, **dann** macht Strg + Angeltaste das, was du selbst darauf gelegt hast.
- Angenommen die Angeltaste trägt schon Strg, **dann** gibt es keinen schnellen Neuwurf.

### F-75 Angelausrüstung
- Angenommen „Angelausrüstung anlegen“ ist an und in der Tasche liegt gebundene Ausrüstung mit Angelbonus (z. B. ein Angelhut, Stiefel, Handschuhe mit Angel-Verzauberung), **wenn** du die Angeltaste drückst, **dann** wird sie angelegt, wo sie mehr Angelbonus bringt als das Getragene.
- **Dann** nimmt die Angeltaste die Angel mit dem höchsten Angelbonus aus der Tasche, nicht die mit der höchsten Gegenstandsstufe.
- Angenommen „Waffen und Ausrüstung beim Aufsitzen zurück“ ist an, **wenn** du aufsitzt, **dann** liegen Waffen und die vorher getragenen Teile wieder an. Was du inzwischen selbst getauscht hast, bleibt.
- Ungebundene Teile werden nicht angefasst (kein Bindungsfenster).
- Teile und Angeln, für die dein Angelskill noch zu niedrig ist, werden übergangen (keine rote Fehlermeldung bei jedem Druck).

### F-76 Entkommen und Neuwurf
- Angenommen „Ton, wenn der Fisch entkommt“ ist an, **wenn** der Fisch entkommt oder du klickst, bevor etwas angebissen hat, **dann** spielt der gewählte Warnton.
- Angenommen „Erinnern, neu auszuwerfen“ ist an, **wenn** du nach dem Einholen still stehst und die eingestellten Sekunden nicht neu auswirfst, **dann** spielt der Warnton einmal. Wer läuft, reitet oder kämpft, hört nichts.
- Unter „Warnton“ stehen „Bereitschaftscheck“, „Schlachtzugswarnung“ und die Töne geteilter Medien; die Wahl spielt sofort zur Probe.

### F-77 Sitzungsstatistik
- **Wenn** du angelst, **dann** steht unter `/vfui → Komfort → Angeln → Sitzung` „Würfe, Fänge (Quote), pro Stunde, Angelzeit“ und zählt mit; auch nach `/reload`.
- **Wenn** du 30 Minuten nicht angelst, **dann** beginnt der nächste Wurf eine neue Sitzung; „Sitzung zurücksetzen“ beginnt sofort eine.

### F-78 Fangübersicht
- Angenommen „Fang kurz zeigen“ ist an, **wenn** du einholst, **dann** zeigt sich über der Bildschirmmitte ein paar Sekunden Symbol, Menge und Name jedes Fangs in Qualitätsfarbe, darunter grau die Fänge der Sitzung und pro Stunde; danach blendet es aus.
- **Dann** verdeckt es keine Klicks (die Maus geht hindurch).

### F-79 Rucksack-Währungen in den Taschen
- Angenommen „Am Rucksack angezeigte Währungen“ ist an, **wenn** du im Währungsfenster des Spiels bei einer Währung (z. B. Händlergunst) „Am Rucksack anzeigen“ ankreuzt, **dann** steht sie mit Symbol und Menge sofort in der Kopfzeile der offenen Taschen, vor dem Gold.
- **Wenn** du das Häkchen wieder entfernst, **dann** verschwindet sie, außer sie ist auch unter „Aktivierte Währungen“ gewählt; doppelt steht keine Währung da.
- **Wenn** sich die Menge ändert, **dann** zieht die Zahl mit.


### F-80 Mausrad als Angeltaste
- **Wenn** du unter Komfort → Angeln „Taste festlegen“ drückst und über dem Fenster das Mausrad drehst (gern mit Shift, Strg oder Alt), **dann** ist „Mausrad hoch“ bzw. „Mausrad runter“ mit diesem Zusatz die Angeltaste, und die Seite zeigt sie an.
- **Wenn** du mit der Angel in der Hand einmal am Rad drehst, **dann** wirfst du genau einmal aus — die restlichen Rasten desselben Drehs holen die Leine nicht gleich wieder ein und werfen nicht neu aus.
- **Wenn** der Schwimmer anbeißt und du am Rad drehst, **dann** holst du ein wie mit einer Taste; Strg + Rad wirft bei draußener Leine sofort neu aus (wenn „Schnell neu auswerfen“ an ist).
- Bekannte Grenze: Rund eine Sekunde nach dem Auswerfen holt das Rad noch nicht ein; vorher beißt ohnehin nichts.

### F-86 Cooldown Manager: Buff-Phase im Kampf
- **Angenommen** eine Leiste „Stärkungszauber“ (Buffs), **dann** ist dort „Aktivphase zeigen“ von Anfang an an, auch bei einer schon bestehenden Leiste; andere Leisten bleiben aus (Symbole → Reichweite und Kraft, oder pro Zauber).
- **Wenn** du im Kampf einen Buff bekommst, den eine solche Zeile beobachtet (z. B. Schlachtruf, Todeswunsch, ein Proc), **dann** zeigt das Symbol sofort den Buff: sein Symbol, einen umgekehrten Wischer, die Restzeit in der Mitte, Stapel unten links und einen Rand in der Farbe der aktiven Phase.
- **Wenn** der Buff abläuft, **dann** zeigt das Symbol wieder die Abklingzeit des Zaubers; die Taste oben rechts bleibt die ganze Zeit sichtbar.
- **Wenn** du pro Zauber „Aktivphase zeigen“ auf „Nein“ stellst, **dann** zeigt diese Zeile nur noch die Abklingzeit, auch auf der Buffs-Leiste.

### F-87 Cooldown Manager: Reichweite und Kraft
- **Angenommen** ein feindliches Ziel außer Reichweite eines Zaubers auf der Leiste, **dann** ist dessen Symbol rot getönt, auch im Kampf; gehst du näher heran, verschwindet das Rot.
- **Wenn** dir Mana, Wut oder Energie für einen Zauber fehlt, **dann** ist sein Symbol blau; mit genug Kraft wieder normal.
- **Dann** lassen sich beide Farben unter Symbole → Reichweite und Kraft abschalten; ohne Ziel bleibt nichts rot.

### F-88 Cooldown Manager: Tasten in Haltungen
- **Angenommen** „Taste zeigen“ ist an und ein Krieger hat Abfangen nur auf der Leiste der Berserkerhaltung (Taste 3), **dann** steht auf dem Symbol „3“; ebenso bei Druiden-Gestalten und der Verstohlenheitsleiste des Schurken.
- **Dann** gewinnt eine Taste der normalen Hauptleiste, wenn der Zauber auf beiden liegt.

### F-89 Cooldown Manager: Restzeit-Farbe im Kampf
- **Angenommen** pro Zauber ist eine Schwelle von 5 Sekunden eingestellt, **wenn** die Abklingzeit im Kampf unter 5 Sekunden fällt, **dann** wird die Zahl in der Schwellenfarbe gefärbt und darüber wieder in der normalen Farbe.

### F-90 Cooldown Manager: Gesundheitsstein und Seelenstein
- **Wenn** du über „Zauber hinzufügen“ → Tränke & Gesundheitsstein „Gesundheitsstein (bester in den Taschen)“ wählst, **dann** steht eine Zeile, die immer den besten Gesundheitsstein zeigt, den du dabeihast (auch verbesserte), mit seiner Abklingzeit; ebenso „Seelenstein (bester in den Taschen)“.
- **Angenommen** Symbole → „Gegenstände ausblenden, die du nicht dabeihast“ ist an, **wenn** du den letzten Stein benutzt, **dann** verschwindet das Symbol und die Leiste schließt die Lücke (im Kampf erst nach dem Kampf, bis dahin zeigt es die Abklingzeit); mit einem neuen Stein kommt es zurück.

### F-91 Beutefenster im Look der anderen Fenster

- Standard: aus – das Beutefenster ist das des Spiels (seit 29.11.2026).
- Angenommen „Rahmen wie die anderen Fenster“ ist an, **wenn** du eine Leiche plünderst, **dann** steht das Beutefenster im Metallrahmen des Spiels mit Steinhintergrund, Titel „Gegenstände“ und rundem Porträt oben links (das tote Ziel, beim Angeln das Angel-Symbol, sonst ein Beutel); jeder Gegenstand hat ein Namensschild hinter dem Namen in Qualitätsfarbe.
- **Wenn** du mit der Maus über eine Zeile fährst, **dann** leuchtet ihr Schild auf und der Tooltip kommt; Klicken, Würfeln, Bestätigen und das Schließen-Kreuz oben rechts verhalten sich wie beim Spiel-Fenster.
- **Wenn** du den Schalter ausmachst, **dann** ist sofort wieder die flache Liste des Spiels da, ohne /reload. Schnell plündern und die Position aus dem Bearbeitungsmodus bleiben in beiden Looks gleich.

### F-92 Wer online ist, im Tooltip der Chat-Seitenleiste
- **Wenn** du mit der Maus über den Freunde-Knopf neben dem Chat fährst, **dann** zeigt der Tooltip unter „Favoriten“, „Gilde“ und „Freunde“ jeden, der online ist, mit der Anzahl hinter der Überschrift: Name in Klassenfarbe, bei Battle.net-Freunden der Accountname in Klammern, dahinter die Stufe, rechts das Gebiet; sortiert nach Gebiet.
- **Wenn** du über den Gilde-Knopf fährst, **dann** steht dort der Gildenname und nur die Gildenliste.
- **Dann** ist ein Gebiet, in dem du selbst gerade bist, grün; ein Battle.net-Freund in einem anderen Spiel steht mit Accountname und dem, was er dort tut.
- **Wenn** niemand online ist, **dann** steht „Niemand ist online.“; mehr als 40 in einer Liste enden mit „… und N weitere“.

### F-85 Flugzeit im Tooltip der Flugkarte
- **Angenommen** du hast eine Route schon einmal ganz geflogen, **wenn** du beim Flugmeister mit der Maus auf dieses Ziel fährst, **dann** steht unter dem Preis „Flugzeit“ mit der gemessenen Zeit in Weiß, z. B. „2:31“ — dieselbe, mit der die Flugleiste dann herunterzählt.
- **Angenommen** die Route ist noch nie geflogen, **dann** steht dort die aus den Flugpfaden berechnete Zeit etwas blasser; fehlt ein Flugpfad in den Daten, eine Schätzung mit „~“.
- **Wenn** du ganz geflogen bist und die Karte beim nächsten Flugmeister wieder öffnest, **dann** zeigt die Gegenrichtung weiter ihre eigene Zeit (Hin und Zurück sind zwei Routen).
- **Dann** steht bei deinem eigenen Standort, bei nicht erreichbaren Zielen und mit „Flugzeit im Tooltip der Flugkarte“ aus keine Zeile.
- Bekannte Grenze: Gelernt wird nur ein Flug bis zum Ziel; wer früher landet, lehrt nichts. Die Zeiten gelten für alle Charaktere des Accounts.

### F-83 Cooldown Manager: Leuchten bei Ladungen und Procs
- **Angenommen** ein Zauber mit Ladungen steht in einer Leiste und „Leuchten bei vollen Ladungen“ ist an, **dann** leuchtet sein Symbol, solange alle Ladungen da sind, und erlischt, sobald eine verbraucht ist — auch im Kampf.
- **Angenommen** du hast einen Zauber über „Eigene Zauber-ID“ hinzugefügt und „Leuchten bei einem Proc“ ist an, **wenn** der Zauber aufleuchtet (wie am Aktionsknopf), **dann** leuchtet auch sein Symbol.
- **Wenn** du einen Zauber hinzufügst, während er schon aufleuchtet, **dann** leuchtet er sofort, nicht erst beim nächsten Proc.
- **Wenn** sich die Reihenfolge der Symbole ändert, **dann** bleibt kein Proc-Leuchten auf dem falschen Symbol stehen.
- **Dann** steht im Rechtsklick-Menü eines Symbols unter „Ladungen“ der Punkt „Leuchten bei vollen Ladungen“ (Von der Leiste / Ja / Nein); „Leuchten bei einem Proc“ steht weiter im Menü selbst.
- Bekannte Grenze: Endet ein Proc im Kampf mit verdeckter Zauber-ID, kann das Leuchten bis Kampfende stehen bleiben.

### F-84 Cooldown Manager: Nur wenn wirkbar
- **Angenommen** „Nur wenn wirkbar“ ist für einen Zauber an, **dann** ist sein Symbol nur zu sehen, solange er benutzbar ist, keine Abklingzeit läuft und die Ressource reicht; sonst ist sein Platz leer.
- **Wenn** dir Mana, Wut oder Energie für den Zauber fehlt, **dann** verschwindet das Symbol und kommt wieder, sobald es reicht — auch im Kampf.
- **Dann** gilt das auch für per ID hinzugefügte Zauber; Gegenstände und Ausrüstungsplätze zeigt die Einstellung immer.
- **Wenn** du die Einstellungen offen hast, **dann** zeigt die Vorschau solche Symbole blass statt gar nicht.
- Bekannte Grenzen: Der Platz in der Leiste bleibt frei (die Leiste rückt nicht zusammen, das ließe der Kampf nicht zu). Das globale Abklingen zählt nicht mit. Ein unsichtbares Symbol zeigt beim Drüberfahren trotzdem seinen Tooltip.

### F-82 Essens-Erinnerung: was ein Klick isst
- **Angenommen** du hast per Rechtsklick ein Essen gewählt und trägst es, **wenn** du die Essens-Erinnerung links anklickst, **dann** isst du genau dieses.
- **Angenommen** „Automatisch“ ist gewählt und du hast zuletzt ein Essen gegessen, das dich satt gemacht hat, **wenn** die Erinnerung wiederkommt, **dann** zeigt sie dieses Essen mit Anzahl, und ein Klick isst es wieder — auch wenn es nicht das Rollen-Essen ist.
- **Angenommen** davon ist nichts mehr in den Taschen, **dann** zeigt sie das beste Essen deiner Rolle; fehlt auch das, das beste bekannte Buff-Essen, das deine Stufe essen darf.
- **Wenn** du im Fenster „Mögliche Buffs“ auf die Zeile „Satt“ fährst, **dann** nennt der Tooltip „Linksklick: <Essen> essen“, und ein Klick isst nach derselben Reihenfolge.
- **Wenn** du nur trinkst, **dann** merkt sich die Erinnerung das Getränk nicht; isst und trinkst du gleichzeitig, merkt sie sich nur ein bekanntes Buff-Essen.
- Bekannte Grenze: „Zuletzt gegessen“ zählt erst, wenn binnen 60 Sekunden nach dem Essen ein bekannter Essens-Buff kommt, und nur bei eingeschalteten Erinnerungen. Gilt pro Charakter.

### F-81 Würfelliste
- **Angenommen** „Würfelliste“ ist an (Standard: aus), **wenn** in der Gruppe ein Gegenstand ausgewürfelt wird, **dann** erscheinen nicht mehr die Würfelfenster des Spiels, sondern eine Zeile in unserer Liste: Symbol mit Anzahl, Name in Qualitätsfarbe, „BoE“ bei Gegenständen, die beim Anlegen binden, ein Zeitbalken in Qualitätsfarbe mit Restzeit, rechts Bedarf, Gier (bzw. Transmog), Entzaubern (nur wenn möglich) und Passen.
- **Wenn** du auf einen der Knöpfe klickst, **dann** würfelst du genau so wie im Spiel-Fenster; ein Seelengebunden-Gegenstand fragt wie gewohnt nach. Ein Knopf, den du nicht nehmen darfst, ist grau, und sein Tooltip nennt den Grund.
- **Dann** steht unter jedem Knopf, wie viele diese Wahl schon getroffen haben; über der Zeile zeigt ein Tooltip alle Spieler in Klassenfarbe mit ihrer Wahl („?“ = noch offen) und nach dem Ende die Wurfzahlen. Über dem Symbol zeigt der Tooltip den Gegenstand.
- **Angenommen** „Namen unter dem Wurf“ ist an (Standard), **dann** hängt unter jeder Zeile ein schmaler Streifen: je Wahl das Symbol (Bedarf, Transmog, Gier, Passen) und dahinter die Spieler in Klassenfarbe, nach dem Ende mit Wurfzahl; solange keiner gewählt hat, „Noch hat niemand gewählt“. Wer noch überlegt, steht nur im Tooltip. Viele Namen werden am Rand mit „…“ abgeschnitten. Aus: die Zeilen sind wieder so hoch wie vorher. Das Umschalten zeigt sich sofort, auch bei „Testwürfe zeigen“.
- **Wenn** du gewürfelt hast oder der Wurf zu Ende ist, **dann** bleibt die Zeile so viele Sekunden stehen, wie „Ergebnis zeigen“ sagt (Standard 3, bei 0 sofort weg), mit dem Gewinner im Balken, falls er schon feststeht, und verschwindet dann.
- **Wenn** du auf das Uhr-Symbol in der Kopfleiste oder in den Optionen auf „Beuteverlauf zeigen“ klickst, **dann** klappt auf der anderen Seite der Kopfleiste der Beuteverlauf der Sitzung auf: die letzten 15 Würfe, neueste oben, mit Symbol, Name in Qualitätsfarbe, deiner Wahl und dem Gewinner in Klassenfarbe mit Wurfzahl („Alle haben gepasst“ / „noch kein Ergebnis“). Ein Gewinner, der erst nach dem Verschwinden der Zeile feststeht, erscheint dort nachträglich. Über einem Eintrag zeigt der Tooltip den Gegenstand und alle Spieler; Shift-Klick verlinkt ihn.
- **Angenommen** „Abgerundet“ ist an (Standard), **dann** haben Zeilen und Kopfleiste runde Ecken mit dünnem Rand und das Symbol ist abgerundet wie in den Taschen, mit Ring in Qualitätsfarbe; aus: eckig wie bisher. Das Umschalten zeigt sich sofort.
- **Wenn** du die Liste an ihrer Kopfleiste ziehst, **dann** bleibt sie dort, wo du sie loslässt, auch nach `/reload` (ein Klick ohne Ziehen klappt sie ein). **Wenn** du sie im Bearbeitungsmodus verschiebst oder Breite, Höhe (Zeilenhöhe), Schriftgröße, Abstand, Wachstumsrichtung oder Balkentextur änderst, **dann** sieht man das sofort; „Testwürfe zeigen“ füllt die Liste mit Beispielen.
- **Wenn** du die Würfelliste ausschaltest, **dann** fragt ein Fenster „Jetzt neu laden?“; bis zum `/reload` arbeitet die Liste weiter (laufende Würfe lassen sich noch beantworten), danach sind die Würfelfenster des Spiels zurück. War die Liste seit dem Einloggen nie an, ist aus sofort aus.
- **Angenommen** die Gamepad-Oberfläche ist an, **dann** bleibt die Würfelliste leer und das Spiel zeigt seine eigenen Würfe.
- **Dann** steht über der Liste (bei „Nach oben“ darunter) eine Kopfleiste „Würfe (Anzahl)“ mit „-“ und einem roten X. **Wenn** du auf „-“ oder die Kopfleiste klickst, **dann** klappen die Zeilen weg und nur die Kopfleiste bleibt („+“ klappt sie wieder auf). **Wenn** du auf das X klickst, **dann** verschwindet die Liste, bis der nächste Wurf beginnt; offene Würfe laufen weiter und zählen bei Ablauf als Passen. Beides gilt bis zum nächsten Einloggen bzw. `/reload`; „Testwürfe zeigen“ öffnet die Liste wieder.
- Bekannte Grenze: Zähler, Spielerliste und Gewinner kommen aus dem Beuteverlauf des Spiels. Kennt der Verlauf einen Wurf nicht oder liegt derselbe Gegenstand zweimal in der Liste, bleiben sie leer; würfeln geht trotzdem. Läuft ein Wurf über einen Ladebildschirm, öffnet das Spiel ihn danach zusätzlich in seinem eigenen Fenster.

### F-45 Tägliches Wort
- Angenommen die Flugleiste ist an, **wenn** du fliegst, **dann** sitzt rechts neben der Leiste ein Knopf „Wort“; ein Klick öffnet „Tägliches Wort #N“ mit 6 × 5 Feldern, QWERTZ-Tastatur, „Nächstes Wort in …“ und der Statistik.
- **Wenn** du ein Wort tippst (Tastatur oder Klick) und Enter drückst, **dann** färben sich die Felder: grün richtig, gelb an anderer Stelle, grau nicht im Wort; die Tastatur färbt die Buchstaben mit. Unbekannte Wörter: „Nicht in der Wortliste.“
- **Wenn** du landest, **dann** schließt sich das Fenster; `/vfword` öffnet es wieder mit deinem Stand, auch auf einem anderen Charakter.
- Angenommen gelöst oder sechs Fehlversuche, **dann** steht „Gelöst in N.“ bzw. „Das Wort war …“, und Gespielt/Gewonnen/Serie/Beste zählen weiter; am nächsten Tag kommt ein neues Wort.

### F-46 DoT-Leisten
- Angenommen ein Klassen-Charakter mit DoTs (z. B. Hexenmeister, Priester, Schamane) und ein feindliches Ziel, **dann** steht über dem Zielrahmen pro bekanntem DoT eine Zeile mit Symbol; ist der DoT nicht auf dem Ziel, ist die Zeile grau.
- **Dann** schließt der Balken direkt an das Symbol an; zwischen Symbol und Balken scheint kein Streifen der Spielwelt durch.
- **Wenn** du den DoT wirkst, **dann** füllt sich die Leiste mit der Restzeit, das Symbol wird farbig und rechts steht die Zeit – auch im Kampf.
- **Dann** hat jeder DoT seine eigene Balkenfarbe (rot, lila, orange, blau, gelb in Zeilenreihenfolge), je Zauber unter „Verfolgte Zauber“ änderbar.
- **Wenn** du danach einen Buff bekommst, der den DoT stärker macht, **dann** wird der Balken grün und links steht z. B. „+13%“; ohne Gewinn (gleich oder schwächer) steht nichts und der Balken behält seine Farbe.
- **Wenn** du im Bearbeitungsmodus die DoT-Leisten anklickst und im Fensterpanel den Regler „Breite“ ziehst, **dann** werden die Leisten und ihr Kasten nach kurzem Loslassen so breit; derselbe Wert steht danach unter Ressourcenleisten → Dots → „Breite“.
- **Wenn** du das Ziel wechselst, **dann** zeigen die Leisten sofort die DoTs des neuen Ziels.
- **Dann** lassen sich Position (Bearbeitungsmodus), Breite, Höhe, Abstand, Textur, Farben und die verfolgten Zauber einstellen, sichtbar nach kurzer Pause.

### F-47 Fensterplätze auch im Blizzard-Layout
Verworfen am 05.11.2026: das Schreiben ins Blizzard-Layout (`C_EditMode.SaveLayouts`) hat die Gruppen- und Schlachtzugsrahmen des Clients mit unserem Taint neu aufgebaut, mit tausendfachen Fehlern. Was bleibt:
- Angenommen ein Fenster ist an Spieler- oder Zielrahmen geheftet („Fenster folgen“, z. B. die DoT-Leisten am Ziel), **wenn** du dich neu einloggst oder `/reload` machst, **dann** steht es am selben Platz am Rahmen wie vorher.
- **Wenn** du „Diesen Rahmen zurücksetzen“ drückst, **dann** geht der Rahmen an den Platz aus Blizzards Layout zurück (nicht in die Bildschirmmitte).
- **Wenn** du in einer Gruppe Blizzards Bearbeitungsmodus öffnest und schließt, auch nachdem du in unserem Rahmen verschoben hast, **dann** zeigt BugGrabber keine Fehler aus `UnitFrame.lua` oder `CompactUnitFrame.lua`.

### F-48 Berufe-Tab: Symbol über Erzen und Kräutern
- Angenommen der Charakter kann Bergbau oder Kräuterkunde und „Erze und Kräuter markieren“ ist an, **wenn** du auf ein Erzvorkommen oder Kraut zuläufst, **dann** steht schon aus größerer Entfernung (Regler „Reichweite“, Standard 40 Meter) das Spitzhacken- bzw. Kräutersymbol des Spiels darüber; mit der Interaktionstaste baust du es ab.
- **Wenn** du den Schalter ausschaltest oder ein Charakter ohne Sammelberuf eingeloggt ist, **dann** gelten wieder deine eigenen Einstellungen für weiches Anvisieren (Symbol, Reichweite).
- **Wenn** du mit der Angeltaste angelst, während der Schalter an ist, **dann** bleibt nach dem Angeln das Symbol über Erzen und Kräutern erhalten.
- **Dann** zeigt der Tab, ob der Charakter einen Sammelberuf kennt.

---

### F-49 DoT-Restzeit auf dem Symbol
- Angenommen eine Zeile mit einem DoT (z. B. Verderbnis, Schattenwort: Schmerz) und „Restzeit auf dem Ziel zeigen“ an, **wenn** du den DoT auf ein feindliches Ziel wirkst, **dann** steht mitten auf dem Symbol seine Restzeit, auch im Kampf.
- **Dann** wird die Zahl grün, sobald nur noch Wirkzeit + Vorlauf übrig sind (Sofortzauber mit Vorlauf 1: bei 1 Sekunde); vorher hat sie die Farbe der Abklingzahl der Leiste.
- **Wenn** du das Ziel wechselst, **dann** zeigt das Symbol sofort die Zeit auf dem neuen Ziel, oder nichts, wenn der DoT dort nicht läuft.
- **Wenn** du „Vorlauf in Sekunden“ oder „Farbe zum Nachwirken“ änderst, **dann** zeigt das Symbol es sofort, auch bei einem laufenden DoT.

---

### F-50 Funkeln auf dem nächsten Erz oder Kraut
- Angenommen „Erze und Kräuter markieren“ und „Funkeln auf Erz und Kräutern“ sind an und der Charakter kann Kräuterkunde, **wenn** du auf ein Kraut zuläufst, **dann** funkelt es golden (Schein, aufsteigende Funken, aufblitzende Sterne), sobald es das nächste nutzbare Objekt vor dir ist.
- Angenommen der Charakter kann nur Kräuterkunde, **wenn** du vor einer Erzader stehst, **dann** funkelt sie nicht (und umgekehrt mit Bergbau).
- **Wenn** das nächste Objekt ein Briefkasten, eine Truhe oder ein NPC ist, **dann** funkelt nichts und es erscheint keine zusätzliche Namensplakette.
- **Wenn** du weggehst oder ein anderes Objekt näher ist, **dann** verschwindet das Funkeln bzw. springt auf das neue Kraut/Erz.
- **Wenn** du die Farbe änderst, **dann** funkelt das nächste Vorkommen in der neuen Farbe.
- **Wenn** du den Schalter ausschaltest, **dann** gelten wieder deine eigenen Einstellungen für Namensplaketten von Objekten.
- Angenommen ein Controller ist angeschlossen, **dann** bleibt das Funkeln aus und es kommt kein Fehler `SetPreferredGamepadInteractTarget`.

### F-51 Freundesliste im dunklen Stil
- Angenommen die Karte „Freundesliste“ steht auf **Modern**, **wenn** du mit O das Freundesfenster öffnest, **dann** ist es fast schwarz mit dünnem Rand, ohne Porträt und Rahmenkunst; Status-Auswahl, Menü-Knopf, Suchfeld und Filter sind flach und dunkel, BattleTag und Kopier-Symbol bleiben.
- **Dann** ist jeder Freund eine flache dunkle Zeile mit feiner Trennlinie; Gruppenköpfe sind flache Streifen; Einladen- und Beschwören-Knopf sind kleine flache Quadrate; „Freund hinzufügen“ ist flach, die Scrollleiste schmal.
- **Wenn** du einen Freund anklickst, **dann** trägt seine Zeile links einen goldenen Balken; ein zweiter Klick nimmt ihn wieder weg.
- **Wenn** du suchst, filterst, eine Gruppe ein- oder ausklappst, über eine Zeile fährst oder sie rechtsklickst, **dann** funktioniert alles wie ohne Skin (Tooltip, Menü, Einladen, Kopieren, Status).
- **Wenn** du die Karte auf **Aus** stellst, **dann** sieht das offene Fenster sofort wieder aus wie das des Spiels.
- Schaltet das Spiel das neue Freundesfenster ab und zeigt die alte Freundesliste, **dann** ist auch diese dunkel (Klassenfarbe, Kopier-Knopf, flache Zeilen).

---

### F-52 Neuer Zauberrang nicht doppelt
- Angenommen ein Zauber steht mit Rang 1 auf einer Leiste, **wenn** du Rang 2 lernst, **dann** steht er in der Vorschau nur einmal (kein zweites, halb durchsichtiges Symbol mit Rang 2).
- **Dann** zeigt das „+“-Menü den Zauber mit dem Namen der Leiste dahinter; ihn dort zu wählen ersetzt die alte Zeile, statt eine zweite anzulegen.
- **Dann** zeigt das Symbol die Tastenbelegung des Aktionsleisten-Knopfs, auf dem jetzt Rang 2 liegt.

---

### F-53 Talentbedingungen pro Symbol
- **Wenn** du in der Vorschau mit der rechten Maustaste auf ein Symbol klickst, **dann** öffnet sich „Talentbedingungen“ mit deinen drei Bäumen; jeder Baum klappt seine Talente mit Symbol auf.
- **Wenn** du ein Talent anklickst, **dann** wechselt es zwischen „(mit)“ grün, „(ohne)“ rot und keiner Bedingung; das Menü bleibt offen.
- Angenommen „(mit)“ auf einem Talent, das du nicht gewählt hast, **dann** verschwindet das Symbol von der Leiste im Spiel, die Leiste rückt zusammen; in der Vorschau bleibt es halb durchsichtig stehen.
- **Wenn** du das Talent lernst oder umskillst, **dann** erscheint oder verschwindet das Symbol sofort, ohne /reload.
- **Dann** steht derselbe Eintrag auch im Linksklick-Menü des Symbols, mit der Zahl der gesetzten Bedingungen; „Talentbedingungen löschen“ nimmt alle zurück.

---

### F-54 Menge eintippen
- **Wenn** du im Teilen-Fenster (Händler mit Shift-Klick, Tasche mit Shift-Klick) auf die Zahl klickst, **dann** erscheint dort ein Eingabefeld mit der Menge markiert; der Tooltip über der Zahl sagt das.
- **Wenn** du 45 tippst und Enter drückst, **dann** kauft bzw. teilt es genau 45; tippst du mehr als möglich, springt das Feld auf die Grenze.
- **Wenn** du Escape drückst, **dann** bleibt die alte Menge; klickst du daneben, bleibt die getippte Menge stehen, ohne zu kaufen.
- **Wenn** das Fenster offen ist, aber du nicht auf die Zahl geklickt hast, **dann** laufen WASD und andere Tasten wie gewohnt.

### F-55 Bannbare Buffs am feindlichen Ziel leuchten
- **Angenommen** du spielst einen Charakter, der einem Feind Buffs nehmen kann — Magie (Priester mit Magiebannung, Schamane mit Reinigen, Hexenmeister mit lebendem Teufelsjäger, Krieger mit Schildschlag und angelegtem Schild) oder Wutanfälle (Jäger mit Einlullendem Schuss und angelegter Distanzwaffe), Stil Standard oder Classic, und „Bannbare Buffs leuchten“ ist an.
- **Wenn** du einen Feind anvisierst (Monster, Tier oder gegnerischer Spieler im PvP), **dann** stehen unter dem Zielrahmen (unter den Debuffs) weiter alle seine Buffs; die Buffs, die du mit diesem Charakter bannen kannst, stehen vorn, sind größer als die übrigen und tragen einen umlaufenden Schein in der Farbe ihrer Art: Magie blau, Wutanfall rot. Alle anderen leuchten nicht.
- **Wenn** am Feind Debuffs dazukommen oder auslaufen (auch im Kampf), **dann** rutscht die Buff-Reihe mit und steht immer direkt unter der letzten Debuff-Zeile, ohne sie zu überdecken; ohne Debuffs rückt sie an deren Stelle.
- **Angenommen** im Bearbeitungsmodus sind die Buffs des Ziels oben, **dann** steht die Reihe über den Debuffs und wächst nach oben.
- **Wenn** das Ziel des Ziels zu sehen ist, **dann** ragt die Reihe nicht hinein.
- **Wenn** du in einer Gruppe bist, **dann** leuchtet nichts, was nur ein Mitspieler bannen könnte.
- **Wenn** du unter Unit Frames → Buffs am Ziel die Farbe „Magie“ oder „Wutanfall“ änderst, **dann** leuchten die Buffs sofort in der neuen Farbe (im Kampf gleich danach).
- **Wenn** du unter Buffs am Ziel den Regler „Größe“ ziehst, **dann** ändern sich außerhalb des Kampfes sofort nur die leuchtenden Buffs; mehrere leuchtende überlappen sich nicht.
- **Wenn** du das Schild bzw. die Distanzwaffe ablegst oder dein Teufelsjäger stirbt, **dann** zeigt das Ziel wieder Blizzards eigene Reihe ohne Leuchten.
- **Wenn** das Ziel freundlich ist, **dann** ist die Buff-Anzeige genau wie ohne das Addon (Blizzards eigene Reihe, nichts leuchtet).
- **Angenommen** du spielst einen Jäger mit Einlullendem Schuss und angelegter Distanzwaffe, **wenn** du einen Feind mit einem Wutanfall anvisierst, **dann** steht der Wutanfall vorn und leuchtet; bei Namensplaketten zeigt „Nur entfernbare“ ihn ebenfalls.
- **Wenn** du im Kampf das Ziel wechselst oder ein Buff ausläuft, **dann** folgt die Reihe sofort; nie stehen zwei Buff-Reihen untereinander.
- **Wenn** du die Einstellung ausschaltest oder einen Charakter ohne Bannzauber spielst (auch Druide: Tier besänftigen nimmt in Forever keinen Wutanfall), **dann** zeigt bei jedem Ziel Blizzards eigene Buff-Reihe alles wie gewohnt.

### F-56 Schlüsselbund im Taschenfenster
- **Angenommen** du hast mindestens einen Schlüssel am Schlüsselbund und „Schlüsselbund anzeigen“ ist an, **dann** steht in der Werkzeugzeile des Taschenfensters ein Schlüssel-Knopf und ganz unten im Fenster der Abschnitt „Schlüsselbund (Anzahl)“ mit deinen Schlüsseln und den freien Plätzen der angefangenen Viererreihe — in jeder Ansicht (Kategorien, alle Taschen, pro Tasche).
- **Wenn** du den Schlüssel-Knopf drückst, **dann** klappt der Abschnitt sofort ein bzw. aus; der Knopf ist golden, solange er offen ist, und der Zustand bleibt nach `/reload` erhalten.
- **Wenn** du einen Schlüssel im Abschnitt rechtsklickst, aufnimmst oder auf einen freien Platz dort legst, **dann** verhält er sich wie jeder andere Taschenplatz (auch im Kampf, ohne „Aktion blockiert“).
- **Wenn** du Blizzards Schlüsselbund-Knopf an der Taschenleiste drückst, **dann** öffnet sich unser Taschenfenster mit ausgeklapptem Schlüsselbund; ein zweiter Klick klappt ihn wieder ein.
- **Angenommen** der Schlüsselbund ist leer oder die Einstellung ist aus, **dann** gibt es weder Knopf noch Abschnitt.
- **Dann** zählen die Schlüsselbund-Plätze nicht bei den freien Taschenplätzen mit, und Sortieren, Müllverkauf und der Taschen-voll-Helfer fassen den Schlüsselbund nicht an.

### F-57 Chat-Eingabezeile in einer Schrift
- **Wenn** du Enter drückst und eine lange Zeile tippst (z. B. im Gildenchat), **dann** steht der blinkende Textcursor direkt hinter dem letzten Buchstaben, nicht ein Stück rechts davon.
- **Dann** haben der Kanalname davor („Gilde:“, „Sagen:“, „Flüstern an …:“) und der getippte Text dieselbe Schrift und dieselbe Größe; „Textgröße der Eingabezeile“ ändert beide sofort.
- **Dann** behält die Zeile die Farbe des Kanals, auch direkt nach `/reload` und nach einer Änderung in den Chat-Optionen.
- **Wenn** du das Chat-Modul ausschaltest, **dann** sieht die Eingabezeile wieder aus wie bei Blizzard.

### F-58 Chat-Links treffen genau
- **Angenommen** das Chat-Modul ist an und „Zeitstempel zeigen“ ist an, **wenn** jemand im Chat schreibt, **dann** steht vor der Zeile die Uhrzeit im gewählten Format und in der gewählten Farbe.
- **Wenn** du einen Spielernamen, einen Kanalnamen („[Gruppe]“, „[2. Handel]“) oder einen Gegenstand im Chat anklickst — an jeder Stelle des Links, auch ganz rechts, auch in einer umgebrochenen Zeile —, **dann** reagiert genau dieser Link (Flüstern öffnet sich, der Kanal wird gewählt, der Gegenstand zeigt seinen Tooltip).
- **Wenn** du Beute aufhebst oder eine Systemmeldung kommt, **dann** steht dort kein Zeitstempel; der Gegenstand in der Beutezeile ist trotzdem genau anklickbar.
- **Wenn** du Format oder Farbe änderst oder den Zeitstempel ausschaltest, **dann** gilt das für neue Zeilen; alte behalten, was sie haben.
- **Wenn** du das Chat-Modul ausschaltest, **dann** gilt wieder die Zeitstempel-Einstellung, die das Spiel vorher hatte.
- Bekannte Grenze: Zeilen aus der letzten Sitzung (nach `/reload`, grau) haben keine anklickbaren Links.

### F-59 Klassen: Priester-Bögen
- **Angenommen** du spielst einen Priester und das Modul Klassen ist an, **wenn** du dir Machtwort: Schild gibst, **dann** füllt sich rechts vom Charakter ein Bogen aus Segmenten von unten bis oben; darunter stehen die Absorption als Zahl und die Restzeit (30 s).
- **Wenn** du Schaden nimmst (auch im Kampf), **dann** gehen die Segmente von oben nach unten aus, die Zahl zählt mit, und bei leerem Schild sind Bogen und Zahl weg.
- **Wenn** der Schild unter ein Viertel fällt, **dann** wird das unterste Viertel des Bogens rot-orange; ein ganz geschluckter Treffer lässt den Bogen kurz weiß aufblitzen.
- **Wenn** du Inneres Feuer wirkst, **dann** steht links vom Charakter ein gespiegelter, orangefarbener Bogen mit allen Segmenten; jeder körperliche Treffer, der durchkommt, nimmt eine Aufladung weg (kurzes weißes Aufblitzen), außerhalb des Kampfes stimmt er mit dem Buff überein.
- **Wenn** du im Edit Mode bist oder „Vorschau zeigen“ einschaltest, **dann** sind beide Bögen voll zu sehen und lassen sich zusammen verschieben und skalieren; jede Einstellung (Segmente, Größe, Abstand, Höhe, Krümmung, Farben) zeigt sich sofort.
- **Angenommen** du spielst keine Priester-Klasse, **dann** zeigt der Tab „Priester“ den Hinweis, dass die Einstellungen nur für diese Klasse gelten, und auf dem Bildschirm erscheint nichts.
- Bekannte Grenze: Wirkst du im Kampf einen Schild auf einen anderen Spieler, nimmt der eigene Bogen dessen Größe an und die Restzeit läuft neu, bis der Kampf endet.

### F-60 Erinnerungen: „Anzeigen unter (Minuten)“ und Countdown
- **Angenommen** unter Erinnerungen → Verbrauchsgüter steht „Satt: anzeigen unter (Minuten)“ auf 10, du hast passendes Essen in den Taschen und der Essens-Buff hat noch 9 Minuten, **dann** steht das Essen golden in der Leiste und auf dem Symbol läuft die Restzeit als „8:59“ herunter; ein Klick isst neu.
- **Wenn** der Regler auf 0 steht (Standard), **dann** gilt für das Essen wie bisher „Vor dem Ablaufen warnen“.
- **Angenommen** der Lagerfeuer-Buff ist unter „Verfolgte Zauber“ an und sein Regler „anzeigen unter (Minuten)“ steht auf 5, **wenn** der Buff unter 5 Minuten fällt, **dann** erscheint sein Symbol golden mit Countdown; auf 0 (Standard) erscheint es wie bisher nur, wenn der Buff fehlt.
- **Wenn** irgendeine Erinnerung wegen „läuft bald ab“ in der Leiste steht (Buff, Waffenverzauberung, Fläschchen), **dann** zeigt auch sie den Countdown; fehlende Buffs zeigen keinen.
- **Wenn** du einen der Regler bewegst, **dann** zeigt die Vorschau über der Seite den Zustand sofort, Countdown eingeschlossen.
- Bekannte Grenze: Die Leiste schaut alle 5 Sekunden nach, ein Symbol kann also bis zu 5 Sekunden nach der Schwelle erscheinen. Essen wird in der Grundeinstellung nur in Dungeons und Schlachtzügen erinnert.

### F-61 Händlerfenster: schon Vorhandenes rot
- **Angenommen** unter Skins → Fenster-Skins → Händlerfenster ist „Gegenstände, die du schon hast, rot tönen“ an, **wenn** du bei einem Rezepthändler stehst, **dann** sind die Rezepte, die du schon kannst (Tooltip: „Bereits bekannt“), rot wie etwas, das du nicht benutzen kannst; alle anderen sehen aus wie immer.
- **Wenn** du ein Rezept kaufst und lernst, **dann** wird seine Zelle ohne Schließen des Fensters rot.
- **Wenn** du blätterst oder den Händlerfilter umstellst, **dann** stimmt die Tönung auf jeder Seite; auf dem Reiter „Rückkauf“ wird nichts getönt.
- **Wenn** du den Schalter bei offenem Händlerfenster ausschaltest, **dann** haben die Zellen sofort wieder die Farben des Spiels. Standard: aus.
- **Wenn** du danach kaufst, verkaufst oder reparierst, **dann** geht alles wie vorher und es kommt keine „Aktion blockiert“-Meldung.
- Bekannte Grenze: Was als vorhanden zählt, sagt der Tooltip des Spiels („Bereits bekannt“, bei Haustieren „Gesammelt (1/…)“). Ein Reittier, das nur als Gegenstand in der Tasche liegt, zählt nicht.
- Nicht gebaut: das Ausblenden dieser Gegenstände. Die Händlerliste gehört dem Spiel und blättert nach festen Nummern; Ausblenden ohne Lücken bräuchte eine eigene Händlerliste. Entscheidung des Spielers (2026-11-14): die Tönung reicht, kein Ausblenden.

### F-107 Händlerfenster: Suchfeld
- **Angenommen** unter Skins → Fenster-Skins → Händlerfenster ist „Suchfeld“ an (Standard), **wenn** du einen Händler ansprichst, **dann** steht rechts neben dem Porträt ein Feld mit Lupe und grauem „Suche“.
- **Wenn** du dort z. B. „kugel“ tippst, **dann** liegt über den Zellen eine Liste mit jedem passenden Gegenstand aller Seiten (Symbol, Name in Qualitätsfarbe, Preis, Vorrat) und oben „N Treffer“; mehrere Wörter müssen alle im Namen vorkommen, Groß/Klein egal.
- **Wenn** du auf einen Treffer rechtsklickst, **dann** wird er gekauft wie aus der Zelle des Spiels, mit denselben Rückfragen bei teuren oder nicht erstattbaren Gegenständen; Shift-Klick öffnet das Mengenfenster, Shift-Klick bei offenem Chat verlinkt, Drüberfahren zeigt den Tooltip des Spiels.
- **Wenn** es mehr Treffer gibt, als hineinpassen, **dann** blättert das Mausrad die Liste (nicht die Seiten des Händlers), und oben steht, welche gerade zu sehen sind.
- **Wenn** du Esc drückst, auf das X im Feld klickst, zum Reiter „Rückkauf“ wechselst oder den Händler schließt, **dann** ist das Feld leer und die Seiten des Händlers sind wieder da.
- Kein Treffer: „Kein Gegenstand dieses Händlers passt.“ Rot sind wie in den Zellen Dinge, die du nicht benutzen kannst, und mit F-61 auch, was du schon hast.
- Kauf und Verkauf laufen auch im Kampf ohne „Aktion blockiert“-Meldung.
- **Wenn** die Trefferliste offen ist, **dann** scheint von den Zellen und Seitenknöpfen des Händlers nichts durch; leerst du das Feld, sind sie wieder voll zu sehen.
- **Wenn** du einen Treffer wie „Schmiedehammer“ rechtsklickst oder ihn mit Linksklick in die Tasche ziehst, **dann** wird er gekauft (ggf. nach derselben Rückfrage wie aus der Zelle), ohne Lua-Fehler.
- **Wenn** du mit der Maus von einem Treffer weggehst, **dann** wird der Mauszeiger wieder normal und behält nicht das Kauf- oder Lupensymbol.

### F-108 Schadensmesser: neues Fenster an freiem Platz
- Angenommen mehrere Schadensmesser-Fenster stehen übereinander am rechten Bildschirmrand, **wenn** du über „+“ oder den Regler „Anzahl der Fenster“ eines dazunimmst, **dann** steht es mit kleinem Abstand über, unter, links oder rechts neben einem vorhandenen Fenster, ganz auf dem Bildschirm und über keinem anderen.
- **Wenn** oben und unten kein Platz mehr ist, **dann** kommt es links daneben in eine eigene Spalte.
- Nur wenn nirgends mehr Platz ist, liegt es versetzt über dem Fenster, von dem es kam, so dass seine Kopfzeile zu sehen ist.
- Gemeldet am 2026-12-10: neue Fenster lagen übereinander, weil der Platz unter dem untersten Fenster aus dem Bildschirm lief und das Fenster zurück auf die anderen geschoben wurde.

### F-62 Reit-Schmuckstück
- **Angenommen** das Schmuckstück-Fenster ist an und unter „Reit-Schmuckstück“ ist die Karotte für den unteren Platz gewählt, **wenn** du außerhalb des Kampfes aufsitzt, **dann** liegt nach etwa einer Sekunde die Karotte im unteren Platz.
- **Wenn** du absitzt, **dann** kommt das Schmuckstück zurück, das vorher im Platz lag; war es von Hand angelegt, gilt es wieder als deine Wahl (die Warteschlange lässt es liegen).
- **Angenommen** du wirst im Kampf vom Reittier geholt, **dann** bleibt die Karotte bis zum Kampfende und wird dann getauscht.
- **Angenommen** die Karotte liegt im Platz, du sitzt nicht auf und nichts ist zum Zurücklegen gemerkt (z. B. von Hand angelegt), **dann** holt die Warteschlange des Platzes, wenn sie an ist, ihr erstes bereites Schmuckstück; ist sie aus, bleibt die Karotte.
- **Wenn** du auf dem Reittier von Hand ein anderes Schmuckstück in den Reit-Platz legst, **dann** bleibt es bis zum nächsten Aufsitzen.
- **Wenn** du auf dem Reittier `/reload` machst oder ausloggst und danach absitzt, **dann** kommt das vorherige Schmuckstück trotzdem zurück.
- **Wenn** „Kein Reit-Schmuckstück“ gewählt ist (Standard), **dann** wechselt nichts beim Auf- und Absitzen.
- **Angenommen** „Nicht in Dungeons und Schlachtzügen“ ist an (Standard), **wenn** du in einer Instanz aufsitzt, **dann** bleibt das Schmuckstück im Platz; reitest du mit der Karotte in die Instanz hinein, kommt nach dem Laden das vorherige Schmuckstück zurück.
- **Wenn** du den Haken abnimmst, **dann** wird auch in Instanzen getauscht wie draußen.
- Bekannte Grenze: Ein benutzbares Schmuckstück, das zurückkommt, hat die 30 Sekunden Abklingzeit des Spiels nach dem Anlegen.

### F-106 Goldprüfung: Spielspur, Kleingedrucktes, eigene Charaktere
- **Wenn** du jemanden scannst, **dann** steht unter den Kacheln klein „… Kleintiere“, „… abgebrochen“, „… in Instanzen“ und unter dem Höchststand „… verdient“; meldet das Spiel einen Zähler nicht, bleibt die Zeile leer.
- **Dann** hat „Spielspur“ zusätzlich „Ruhestein benutzt“ und „Beschwörungen angenommen“, und rechts daneben steht „Verbraucht“ mit Essen, Getränken, Heiltränken und Verbänden, jeweils mit deiner Spalte „Du“. Im Vergleich stehen dieselben sechs Zeilen.
- **Angenommen** der Charakter ist ab Stufe 20 und alle vier Verbrauchszähler sind gemeldet, **dann** steht unter „Beobachtungen“ gelb „Kaum etwas verbraucht …“, wenn es weniger als seine Stufe sind, sonst grün „Nutzt Verbrauchsgüter …“.
- **Wenn** du dich einloggst (nach etwa 10 Sekunden) oder ausloggst, **dann** speichert die Goldprüfung deinen eigenen Charakter ohne Klick. In „Spieler“ steht er mit „(eigener)“, und der Knopf „Meine Charaktere“ zeigt nur deine eigenen; einer davon lässt sich im Vergleich neben den angezeigten stellen.

### F-63 Goldprüfung: Vergleich
- **Angenommen** in der Goldprüfung wird ein Charakter angezeigt und es gibt mindestens einen weiteren gespeicherten, **wenn** du unten „Vergleichen“ klickst, **dann** öffnet sich die Spielerliste mit der Zeile „Wähle, mit wem … verglichen wird“ (ohne den angezeigten Charakter, mit Suche und Sortierung).
- **Wenn** du dort einen Charakter anklickst, **dann** stehen beide nebeneinander: links der angezeigte, rechts der gewählte, je mit Name in Klassenfarbe, Stufe, Klasse und Gilde; darunter Zeile für Zeile Urteil, Stufe, Höchststand, erklärt/unerklärt, alle Einkommensquellen, Reisen, Porto, Auktionen, Quests, Kills, Dungeons, Tode, Flugrouten, ehrenhafte Siege und letzter Scan.
- **Dann** ist bei zwei bekannten Zahlen die höhere weiß und die niedrigere gedämpft; was das Spiel nicht geliefert hat, steht als „--“ und zählt nie als 0.
- **Wenn** du dich mit jemandem vergleichen willst, **dann** klickst du erst „Mich prüfen“ und dann „Vergleichen“; für zwei andere öffnest du den ersten über „Spieler“ und wählst den zweiten über „Vergleichen“.
- **Wenn** du „Anderer Charakter“ klickst, **dann** kommt die Auswahlliste wieder; der Reiter „Übersicht“ schließt die Ansicht, ein späterer Klick auf „Vergleich“ öffnet sie mit demselben Partner.
- **Wenn** während des Vergleichs ein neuer Scan fertig wird, **dann** zeigt die linke Seite den neuen Charakter.
- Bekannte Grenze: Die rechte Seite ist immer der letzte gespeicherte Scan dieses Charakters, kein frischer.

### F-64 Erinnerungen: eigenes Essen wählen
- **Angenommen** die Essens-Erinnerung steht in der Leiste, **wenn** du sie rechts anklickst, **dann** öffnet sich ein Menü mit „Automatisch: zuletzt gegessen, sonst das Beste“ und allen Speisen und Getränken aus deinen Taschen, je mit Symbol und Anzahl; die aktuelle Wahl hat einen Haken.
- **Wenn** du ein Essen wählst, **dann** zeigt die Erinnerung sofort dessen Symbol und Anzahl, und ein Linksklick isst genau dieses.
- **Angenommen** das gewählte Essen ist aufgebraucht, **dann** zeigt die Erinnerung wieder das Essen der Rolle; kaufst du nach, gilt deine Wahl wieder.
- **Wenn** du „Automatisch“ wählst, **dann** gilt wieder die Reihenfolge aus F-82. Die Wahl gilt pro Charakter.
- **Dann** nennt der Tooltip der Essens-Erinnerung den Rechtsklick; ein Rechtsklick auf andere Erinnerungen tut nichts.
- Bekannte Grenze: Das Spiel führt Speisen und Getränke in einer Gruppe, im Menü stehen deshalb auch Getränke. Als satt gilt weiterhin nur ein Essens-Buff, den die Erinnerung kennt (Satt und die vier benannten); nach anderem Essen bleibt das Symbol stehen.

### F-65 Makro-Fabrik
- **Angenommen** Komfort ist an, **wenn** du unter Komfort → Makros einen Haken setzt (z. B. „Essen“), **dann** steht in der Makroliste deines Charakters ein Makro „VF Food“ (weitere: VF Drink, VF Stone, VF Heal, VF Mana, VF Soul, VF Spell, VF Fire, VF Gem); der Knopf daneben legt es auf den Mauszeiger, ein Klick auf einen Leistenplatz legt es ab.
- **Angenommen** das Makro liegt auf einer Leiste, **dann** zeigt der Knopf Symbol, Anzahl und Tooltip des besten Gegenstands seiner Art, der in den Taschen liegt und den deine Stufe erlaubt, und ein Klick benutzt ihn.
- **Wenn** du etwas Besseres kaufst, den Stapel aufbrauchst oder eine Stufe aufsteigst, **dann** wechselt der Knopf außerhalb des Kampfes von selbst auf den nun besten Gegenstand; im Kampf erst nach dem Kampf.
- **Angenommen** nichts Passendes ist mehr in den Taschen, **dann** zeigt der Knopf weiter den letzten Gegenstand mit Anzahl 0.
- **Angenommen** du hast Buff-Essen („Nahrhaftes Essen“) und gewöhnliches Essen dabei, **dann** isst „Essen“ das gewöhnliche; das Buff-Essen erst, wenn sonst nichts da ist. Dasselbe gilt für „Trinken“ und Buff-Getränke.
- **Angenommen** du bist Hexenmeister mit einem Zauberstein (Feuerstein) in den Taschen, **wenn** du „VF Spell“ („VF Fire“) drückst, **dann** liegt die Verzauberung auf der Waffenhand; ohne Stein stellt derselbe Knopf einen her.
- **Angenommen** du bist Hexenmeister ohne Gesundheitsstein (Seelenstein) bzw. Magier ohne Manaedelstein, **dann** wirkt derselbe Knopf den besten Herstellungszauber, den du kannst, und wird wieder zu „benutzen“, sobald der Stein in den Taschen liegt.
- **Dann** sieht ein Krieger oder Schurke weder „Trinken“ noch „Manatrank“, nur ein Hexenmeister „Seelenstein“, „Zauberstein“ und „Feuerstein“, nur ein Magier „Manaedelstein“.
- **Wenn** du den Haken entfernst, **dann** ist das Makro gelöscht (auch von der Leiste). Modul aus oder Profilwechsel löscht nichts.
- **Angenommen** alle 30 Charakter-Makroplätze sind belegt, **dann** meldet der Chat das einmal und es wird nichts angelegt.
- Bekannte Grenzen: Alle IDs und Effektnamen sind aus den Tabellen dieses Clients gelesen (Build 1.60.1.70938), im Spiel aber nicht ausprobiert. Offen ist vor allem, ob der Zauber- und Feuerstein nach „/use“ noch den Klick auf die Waffenhand braucht (das Makro schickt ihn mit, wie die Gift-Erinnerung) und ob „/cast Gesundheitsstein herstellen“ den höchsten Rang wirkt. Der Magier-Knopf beschwört nur, wenn gar kein Edelstein da ist.

### F-66 Gold-Tooltip: Bilanz und Charakterliste
- **Angenommen** „Gold des Tages verfolgen“ ist an, **wenn** du über die Geldzeile der Taschen fährst, **dann** ist „Bilanz“ genau „Verdient“ minus „Ausgegeben“ (grün mit Plus, rot mit Minus) und nie der ganze Geldbeutel.
- **Wenn** du dich neu einloggst oder `/reload` machst, **dann** bleiben Verdient, Ausgegeben und Bilanz stehen; der erste Login eines neuen Kalendertages beginnt bei null.
- **Angenommen** du loggst auf einen anderen Charakter ein und bewegst kein Geld, **wenn** du zurückwechselst und den Tooltip öffnest, **dann** steht dieser Charakter mit seinem echten Geldbetrag in der Liste, und „Gesamt“ zählt ihn mit.
- **Wenn** du über Gold, Ehre oder eine Währung in der Taschen-Kopfzeile fährst, **dann** steht jeder Charakter mit vollem Namen und Server da („Vulo Hopeful - EU5 Realm 6 PvP“), der Name in seiner Klassenfarbe, der Server grau; vor dem eingeloggten steht ein goldenes „»“. Zwei Charaktere mit gleichem Vornamen sind zwei Zeilen. Der Server steht genau da („EU4 Realm 5 PvE“), nur ohne das „CAMWOW“ davor.
- **Angenommen** der Client meldet den Realm-Namen leer (seit Ende Nov. 2026), **dann** gilt der zuletzt gemeldete Name derselben Servernummer (aus der GUID), sonst der hinterlegte (6939 „EU4 Realm 5 PvE“, 6948 „EU5 Realm 6 PvP“), sonst gar keiner — nie der Name eines anderen Servers.
- **Angenommen** in der Liste steht noch ein alter Eintrag „Vorname - Realm“, **wenn** du einen Charakter mit diesem Vornamen einloggst, **dann** verschwindet der alte Eintrag und der volle Name steht da; „Gesamt“ zählt nichts doppelt.
- **Angenommen** in der Liste steht ein alter Eintrag ohne Nachnamen („Durathan - EU4 Realm 5 PvE“) und das Spiel nennt genau einen Charakter mit diesem Vornamen, **wenn** du über das Gold fährst, **dann** heißt die Zeile „Durathan Jr - EU4 Realm 5 PvE“ mit demselben Betrag, ohne Einloggen. Gibt es mehrere mit dem Vornamen, verschwindet der alte Eintrag.
- **Angenommen** dein Account hat Charaktere, die mit dem Addon noch nie eingeloggt waren, **wenn** du über das Gold fährst, **dann** stehen sie grau unter „Noch nicht eingeloggt, Gold unbekannt:“ (höchstens 8, dann „… und X weitere“); nach dem ersten Einloggen wandern sie mit Betrag nach oben. Offen: ob das Spiel auch die Charaktere anderer Server nennt.
- **Wenn** du im Postfenster die Namensliste öffnest, **dann** stehst du selbst nicht unter „Meine Charaktere“, und dort steht kein bloßer Vorname.
- Bekannte Grenze: Das Spiel gibt einem Addon nur den Geldbeutel des eingeloggten Charakters. Ein Charakter erscheint in der Liste, sobald er einmal mit dem Addon (Taschen-Modul an) eingeloggt war, und zeigt den Stand seines letzten Logins.

### F-67 Handwerkstaschen als eigene Abschnitte
- **Angenommen** du trägst eine Handwerkstasche (Reagenzientasche im eigenen Platz, Kräuter-, Verzauberer-, Bergbautasche, Köcher, Seelentasche) und „Handwerkstaschen als eigene Abschnitte“ ist an, **wenn** du das Taschenfenster in der Kategorien-Ansicht oder in „Alle Taschen“ öffnest, **dann** stehen ihre Plätze nicht mehr in den Kategorien, nicht unter „Frei“ und nicht im großen Block, sondern darunter als eigener Abschnitt „Taschenname (frei/gesamt)“: volle und freie Plätze nebeneinander in Platzreihenfolge, über dem Schlüsselbund.
- **Dann** tragen die Plätze dort dieselben Farben und Rahmen wie überall (Familienfarbe der Tasche, Qualitätsring), und das Fenster ist so breit wie vorher.
- **Wenn** du den Taschen-Knopf in der Werkzeugzeile drückst (Symbol der Handwerkstasche), **dann** klappen die Abschnitte sofort ein bzw. aus; der Knopf ist golden, solange sie offen sind, und der Zustand bleibt nach `/reload`.
- **Angenommen** die Abschnitte sind eingeklappt, **wenn** du etwas ins Suchfeld tippst, **dann** sind sie für die Dauer der Suche sichtbar, Treffer darin eingeschlossen.
- **Wenn** du die Einstellung ausschaltest, **dann** liegen die Gegenstände sofort wieder in den Kategorien und der Knopf ist weg. Ohne Handwerkstasche gibt es weder Knopf noch Abschnitt.
- **Dann** bleiben „Pro Tasche“ und das Bankfenster unverändert; Sortieren, die Zahl freier Plätze in der Kopfzeile und der Taschen-voll-Helfer rechnen wie bisher.

### F-68 Chat-Verlauf je Reiter
- **Angenommen** „Letzte Zeilen über ein Neuladen retten“ ist an und du hast einen eigenen Reiter für Flüstern (z. B. „DMs“), **wenn** du dort Flüsternachrichten bekommst oder schreibst und dann neu einloggst oder `/reload` machst, **dann** stehen diese Zeilen grau unter „--- vorherige Sitzung ---“ wieder in genau diesem Reiter, darunter „--- diese Sitzung ---“ und die neuen Zeilen.
- **Dann** bekommt jeder Reiter nur seine eigenen Zeilen zurück; eine Zeile, die zwei Reiter gezeigt haben, steht in beiden.
- **Angenommen** im Handelschat laufen nach dem Flüstern hunderte Zeilen durch, **dann** sind die Flüsternachrichten im eigenen Reiter nach dem Relog trotzdem da: „Wie viele Zeilen je Reiter“ zählt für jeden Reiter einzeln.
- **Wenn** du danach eine Chat-Einstellung änderst, **dann** bleiben die zurückgeholten Zeilen stehen.
- **Wenn** du „Gespeicherte Zeilen vergessen“ drückst, **dann** sind sie sofort aus allen Reitern weg.
- Bekannte Grenzen: Battle.net-Flüstern und alles aus Instanzen, Raids und Schlachtfeldern wird nie gespeichert; Links in zurückgeholten Zeilen sind Text. Ein umbenannter Reiter beginnt mit leerem Verlauf. Zeilen aus der Zeit vor diesem Umbau stehen einmalig noch im ersten Reiter.

### F-70 Name in alter Chat-Zeile anklicken
- **Angenommen** „Letzte Zeilen über ein Neuladen retten“ ist an und in einem Reiter stehen nach `/reload` graue Zeilen der vorherigen Sitzung, **wenn** du dort mit links auf einen Spielernamen in eckigen Klammern klickst (z. B. `[Abunazir Jr]` in „… flüstert:“ oder „Zu …:“), **dann** öffnet sich die Eingabezeile mit einem Flüstern an genau diesen Spieler.
- **Wenn** du neben den Namen klickst (Zeitstempel, Text, leere Fläche), **dann** passiert nichts.
- **Dann** verhalten sich Namen und Links in den Zeilen der laufenden Sitzung (unter „--- diese Sitzung ---“) wie bisher, auch mit Shift und Rechtsklick.
- **Wenn** ein anderes Fenster über dem Chat liegt, du die Maus beim Klick ziehst oder Shift/Strg/Alt hältst, **dann** öffnet sich kein Flüstern.
- **Angenommen** der Spieler ist offline, **dann** öffnet sich die Eingabezeile trotzdem; ob er da ist, sagt erst das Spiel beim Abschicken.
- Bekannte Grenzen: nur Linksklick, kein Rechtsklick-Menü; Gegenstands- und andere Links in alten Zeilen bleiben Text; die Maus zeigt über dem Namen keine Hand.

### F-69 Fenster des Spiels verschieben
- **Angenommen** „Fenster des Spiels verschieben“ ist an, **wenn** du ein Fenster des Spiels (Charakter, Zauberbuch/Talente, Berufe, Karte, Händler, Post, Handel, Auktionshaus, Lehrer, Freunde, Gilde, Sammlungen, Erfolge, Kalender, Betrachten, Anprobe, Makros, Addon-Liste u. a.) an der Titelleiste mit der linken Maustaste ziehst, **dann** folgt es der Maus und bleibt beim Loslassen dort stehen; es lässt sich nicht aus dem Bildschirm schieben.
- **Wenn** du das Fenster schließt und wieder öffnest, ein zweites Fenster daneben öffnest oder schließt, oder `/reload` machst, **dann** steht es wieder an deinem Platz.
- **Dann** funktionieren Schließen-Knopf, Minimieren/Maximieren und alles im Fenster wie vorher; beim Erfolgsfenster ist die Punkte-Plakette über dem Fenster der Griff.
- **Angenommen** du bist im Kampf, **wenn** du ein geschütztes Fenster ziehen willst oder es sich öffnet, **dann** passiert kein Fehler („Aktion blockiert“): Es lässt sich nicht ziehen und steht an Blizzards Platz, nach dem Kampf wieder an deinem.
- **Angenommen** die Weltkarte ist maximiert, **dann** bleibt sie unberührt; verkleinert steht sie an deinem Platz.
- **Wenn** du „Fensterpositionen zurücksetzen“ drückst, **dann** steht im Chat die Bestätigung, und jedes Fenster ist beim nächsten Öffnen wieder an Blizzards Platz. Schaltest du die Einstellung aus, gilt dasselbe, die gemerkten Plätze bleiben aber gespeichert.
- Bekannte Grenzen: nicht verschiebbar sind Beutefenster (Edit Mode), Spielmenü, Einstellungen, Vollbild-Szenen und das Lesefenster der Post (hängt am Postfenster). Welche Fenster im Kampf als geschützt gelten, entscheidet das Spiel.

### F-118 Cooldown Manager: Rahmen der Symbolformen
- Angenommen „Symbolform“ steht auf „Abgerundet“, „Rund“ oder „Sechseckig“, **dann** ist das Symbol so breit wie ein eckiges, und der Rahmen liegt ohne Lücke außen um seine Form.
- **Wenn** du „Rahmenstärke“ änderst, **dann** wird der Rahmen in jeder Form entsprechend breiter oder schmaler; bei 0 ist er weg.
- **Dann** folgen auch der dunkle Wischer, das Rot außer Reichweite und der atmende Rand der Form.
- **Wenn** ein Buff aktiv wird, **dann** liegt sein Symbol deckungsgleich auf dem der Leiste; nichts schaut darunter hervor.
- **Dann** zeigt die Vorschau auch Zeilen, die ohne Buff ausgeblendet sind, in voller Stärke mit ihrem Rahmen.

### F-117 Cooldown Manager: Leiste vom Einstellungsfenster aus verschieben
- **Wenn** du unter Leisten auf „Leiste im Spiel verschieben“ klickst, **dann** schließt das Fenster, der Edit Mode öffnet sich, und der Kasten der gewählten Leiste ist ausgewählt und liegt über allen anderen.
- **Dann** sagt der Text darüber, dass Ziehen in der Vorschau nur die Reihenfolge ändert.

### F-93 Cooldown Manager: eine Seite
- **Wenn** du /vfui → HUD → Cooldown Manager öffnest, **dann** gibt es drei Reiter: „Leisten“, „Pro Zauber“, „Leistenleuchten“. Oben stehen immer die Leistenauswahl und die Symbolleiste mit dem Plus.
- **Dann** steht unter „Leisten“ alles einer Leiste auf einer Seite, im Zwei-Spalten-Raster, in Abschnitten: Leiste, Größe und Überlauf, Symbolanzeige, Rahmen, Text, Leuchten, Sichtbarkeit, Extras (Spezialisierung kopieren, Leiste entfernen).
- **Dann** gibt es keine Liste „Reihenfolge“ und kein Feld „Zauber hinzufügen“ mehr: Ziehen in der Symbolleiste ordnet, das Plus fügt hinzu (auch eigene Zauber- und Gegenstands-IDs).

### F-94 Cooldown Manager: Rechtsklick-Menü
- **Wenn** du in der Symbolleiste auf ein Symbol klickst, **dann** hat das Menü 18 Zeilen, keines der Untermenüs muss scrollen; es zeigt u. a. „Wischer und GCD“, „Leuchten“, „Eigenes Symbol …“. „Restzeit zeigen“ steht unter „Schwelle in Sekunden“, „Aktivphase zeigen“ lässt sich im Untermenü „Aktivphase“ direkt umstellen.
- **Wenn** du unter „Wischer und GCD“ die Wischart „Nur Kante“ wählst, **dann** dreht sich statt der dunklen Fläche nur eine helle Kante; „Hell“ zeigt eine helle Fläche.
- **Wenn** „GCD ausblenden“ an ist (Leiste oder Zauber), **dann** zeigt das Symbol beim Wirken eines anderen Zaubers keinen kurzen Wischer mehr, nur die eigene Abklingzeit.
- **Wenn** du „Eigenes Symbol…“ wählst und eine Symbol-ID (z. B. 136243) eingibst, **dann** zeigt die Zeile dieses Bild; leer lassen bringt das Zaubersymbol zurück.
- **Dann** gibt es zwei weitere Leuchtarten: „Funkelnde Ecken“ (Funken laufen am Rand um) und „Weicher Schein“ (pulsierender Schein um das Symbol).
- **Wenn** „Während der Abklingzeit ausblenden“ an ist, **dann** ist das Symbol weg, solange der Zauber abklingt (ohne GCD), der Platz bleibt frei.

### F-95 Cooldown Manager: Buff-Leiste
- **Wenn** du auf einer Buffs-Leiste das Plus klickst, **dann** stehen oben „Eigene Zauber-ID“, darunter die Buffs, die der Cooldown Manager des Spiels verfolgt (mit Symbol), und ganz unten „Fehlen Buffs? Im Cooldown Manager des Spiels hinzufügen“, das dessen Fenster öffnet.
- **Wenn** du unter Leisten → Symbolanzeige „Ohne Buff“ auf „Ausblenden, Platz bleibt frei“ stellst, **dann** ist ein Buff-Symbol nur zu sehen, solange der Buff auf dir ist, auch im Kampf; „Grau“ zeigt es grau und blass. Der Platz bleibt immer an derselben Stelle.
- **Wenn** „Nur Zahlen (kein Symbol)“ an ist, **dann** stehen nur Restzeit, Ladungen und Stapel da, ohne Bild, Rand und Wischer.
- **Wenn** „Ladungen bei 0 ausblenden“ an ist, **dann** verschwindet die Ladungszahl, sobald keine Ladung mehr da ist.
- **Wenn** „Leistenhintergrund“ an ist, **dann** liegt hinter der ganzen Leiste eine Fläche in der gewählten Farbe.

### F-96 Cooldown Manager: Leistenleuchten
- **Wenn** du im Reiter „Leistenleuchten“ auf ein Symbol klickst, **dann** kommt eine Liste mit „Leuchten, wenn bereit“ (Von der Leiste / Ja / Nein), den Buffs deiner Buffs-Leisten und des Spiel-Cooldown-Managers zum Abhaken und „Eigene Buff-ID…“.
- **Angenommen** bei Schattenwort: Schmerz ist „Dunkles Opfer“ abgehakt, **wenn** Dunkles Opfer auf dir ist (auch im Kampf), **dann** leuchtet Schattenwort: Schmerz auf der Leiste und – mit „Auch am Aktionsknopf“ – auf jedem Aktionsknopf, auf dem der Zauber liegt; läuft der Buff aus, erlischt das Leuchten.
- **Dann** listet die Seite jede Zuordnung „Zauber ← Buffs“ und lässt Leuchtart und Farbe dafür wählen.
- **Wenn** du außerhalb des Kampfes die Haltung oder Gestalt wechselst, **dann** wandert das Knopf-Leuchten mit dem Zauber auf den neuen Knopf.
- Bekannte Grenze: Wechselt im Kampf die Haltungs- oder Gestaltleiste, folgt das Knopf-Leuchten erst nach dem Kampf.

### F-97 SpellID-Schild am Buff-Tooltip
- **Angenommen** Auras ist an (eigene Zeilen) und unter Tooltip IDs ist „SpellID“ an, **wenn** du außerhalb des Kampfes mit der Maus über einen deiner Buffs oder Debuffs fährst, **dann** hängt direkt unter dem Symbol ein kleines Schild mit dem Symbol des Buffs und „SpellID 12345“, und der Tooltip des Spiels steht darunter, ohne es zu verdecken.
- **Dann** zeigt das Symbol auf dem Schild denselben Buff wie das Symbol unter der Maus; über einer Waffenverzauberung oder einer Lücke erscheint kein Schild.
- **Wenn** du im Kampf drüberfährst, **dann** steht auf dem Schild „SpellID im Kampf verborgen“.
- **Wenn** „Zeigen“ bei Tooltip IDs auf eine Taste steht, **dann** kommt das Schild nur, solange die Taste gedrückt ist. Schaltest du „SpellID“ oder Tooltip IDs ab, **dann** sitzt der Tooltip nach einem Moment wieder direkt am Symbol.
- **Wenn** ein Fenster über den Buffs liegt oder du mit gedrückter Maustaste die Kamera drehst, **dann** erscheint kein Schild.
- Bekannte Grenzen: Die Spiel-eigene Buffleiste (Auras aus) braucht das Schild nicht, dort steht die SpellID als Zeile im Tooltip. Mit „Zeigen“ auf einer Taste bleibt zwischen Symbol und Tooltip die Lücke für das Schild, auch ohne Taste. Private Auren (für Addons unsichtbar) verschieben die Zuordnung; dann zeigt das Schild ein anderes Symbol als der Buff darunter.

### F-98 Andere Suchzauber der Minimap bleiben an
- **Angenommen** Komfort ist an und unter Berufe ist „Verfolgung eingeschaltet lassen“ an (Standard), und du hast einen anderen Suchzauber als Kräuter-/Mineraliensuche an (z. B. Wildtiere aufspüren), **wenn** du stirbst, dich neu einloggst oder er sonst ausgeht, **dann** ist er kurz danach wieder an, spätestens beim nächsten Tastendruck.
- **Wenn** du ihn im Verfolgungsmenü selbst ausschaltest, **dann** bleibt er aus, auch nach dem Einloggen. „Alle abwählen“ zählt genauso.
- Die Filter im selben Menü (Briefkasten, Gastwirt …) speichert das Spiel selbst; das Addon fasst sie nicht an.
- Kräuter- und Mineraliensuche: siehe F-155.

### F-155 Kräuter- und Erzsuche immer an
- **Angenommen** du kannst Kräuterkunde oder Bergbau und „Kräuter- und Erzsuche immer an“ ist an (Standard), **wenn** du die Suche per Rechtsklick auf den Buff wegklickst, dich neu einloggst oder `/reload` machst, **dann** ist sie nach etwa einer Sekunde wieder an, spätestens beim nächsten Tastendruck (z. B. W), ohne dass du sie je selbst eingeschaltet haben musst.
- **Wenn** du stirbst und wiederbelebt wirst, **dann** ist sie danach wieder an. Im Kampf passiert nichts, erst danach.
- **Wenn** du angelst oder etwas wirkst, **dann** wartet das Addon, bis das fertig ist.
- **Wenn** du sie im Verfolgungsmenü der Minimap ausschaltest, **dann** bleibt sie bis zum nächsten Einloggen oder `/reload` aus.
- **Angenommen** du hast beide Berufe, **dann** gilt die zuletzt benutzte Suche; die andere von der Aktionsleiste zu wirken schaltet um.
- **Wenn** ein anderer Suchzauber an ist (Wildtiere aufspüren), **dann** verdrängt die Kräuter-/Erzsuche ihn nicht.
- Jeder Versuch steht im Diagnoseprotokoll (Art „tracking“: Versuch direkt/Taste, „back on“ oder „still off“).
- 2026-12-28, Fehler behoben: Der Client spielt beim Einloggen seine ganze Verfolgungsliste selbst wieder ein. Das galt als Klick des Spielers, und „Kräutersuche aus“ wurde als Wunsch gespeichert; darum kam sie nie zurück.

### F-99 Screenshots zu besonderen Momenten
- **Angenommen** Komfort ist an und unter Allgemein → Screenshots ist „Beim Stufenaufstieg“ an mit „Alle 10 Stufen“ (Standard), **wenn** du Stufe 10, 20, 30 … erreichst, **dann** macht das Spiel etwa eine Sekunde danach einen Screenshot (oben erscheint die Meldung des Spiels, das Bild liegt im Screenshots-Ordner); auf Stufe 11 nicht. „Jede Stufe“ und „Alle 5 Stufen“ wirken entsprechend.
- **Wenn** „Beim Bosskill“ an ist und ein Dungeon- oder Schlachtzugsboss stirbt, **dann** kommt etwa 1,5 Sekunden danach ein Screenshot.
- **Wenn** „Bei einem Erfolg“ an ist und du einen Erfolg bekommst, **dann** kommt ein Screenshot mit der Erfolgsmeldung. Stufenaufstieg und Erfolg zugleich geben ein Bild, nicht zwei.
- **Wenn** „Bei einem Schlachtfeldsieg“ an ist und deine Seite ein Schlachtfeld gewinnt, **dann** kommt etwa 2 Sekunden danach ein Screenshot, auf dem die Punkteliste des Spiels (Schaden, Heilung, Todesstöße) offen ist. Eine Niederlage oder ein Unentschieden gibt kein Bild. Kommt mit dem Sieg ein Erfolg, gibt es ein Bild mit der Liste.
- **Wenn** ein Schalter aus ist, **dann** gibt es dafür keinen Screenshot.

### F-100 Zähler und Namen am Würfelfenster des Spiels
- **Angenommen** die Würfelliste ist aus (nach `/reload`) und „Zähler am Würfelfenster des Spiels“ ist an (Standard), **wenn** in der Gruppe gewürfelt wird, **dann** ist das Würfelfenster das des Spiels, und unter Bedarf, Gier (bzw. Transmog) und Passen steht, wie viele diese Wahl schon getroffen haben; noch keiner: keine Zahl.
- **Wenn** du über einen der Knöpfe fährst, **dann** steht im Tooltip unter dem Text des Spiels jeder Spieler, der diese Wahl getroffen hat, in Klassenfarbe, rechts die Wurfzahl, sobald sie feststeht.
- **Wenn** ein anderer würfelt, während das Fenster offen ist, **dann** zählt die Zahl gleich hoch.
- Bekannte Grenzen: Liegt derselbe Gegenstand zweimal zum Würfeln aus, bleiben beide ohne Zahlen. Einen Entzaubern-Wurf bietet Forever nicht an. Nach deiner eigenen Wahl schließt das Spiel das Fenster; den Rest zeigt der Beuteverlauf des Spiels.

### F-101 Bindung am Würfelfenster des Spiels
- **Angenommen** die Würfelliste ist aus (nach `/reload`) und „Bindung am Würfelfenster des Spiels“ ist an (Standard), **wenn** um einen Gegenstand gewürfelt wird, der sich beim Aufheben bindet, **dann** steht oben links auf seinem Symbol in Rot „BoP“; die Stapelzahl des Spiels unten rechts bleibt frei.
- **Wenn** der Gegenstand beim Anlegen bindet, **dann** steht dort in Grün „BoE“ – auch wenn das Spiel den Gegenstand erst nachladen muss, kommt das Etikett kurz danach.
- **Wenn** der Gegenstand gar nicht bindet (Handwerksmaterial …), **dann** steht dort nichts.
- **Wenn** der Schalter aus ist, **dann** verschwindet das Etikett sofort von offenen Fenstern.

### F-102 Elixier-Erinnerung nach Art
- **Dann** stehen unter Erinnerungen → Verbrauchsgüter → „Elixiere“ Schalter je Art (Standard an): Zaubermacht, Manaregeneration, Gesundheitsregeneration, Heilung, Angriffskraft, Schulschaden (und seit F-154 zwei weitere).
- Angenommen deine Rolle ist Heiler und du hast ein Elixier, das die Heilung erhöht („Cleric's Elixir“ in allen Rängen), in den Taschen, aber nicht aktiv, **dann** zeigt die Erinnerungsleiste sein Symbol; ein Linksklick trinkt es. Dasselbe gilt für Manaregeneration (Mageblood-Elixiere, Zauber und Heiler).
- Angenommen deine Rolle ist Nahkampf oder Tank (nicht Fernkampf: es hebt nur die Nahkampf-Angriffskraft) und du hast „Winterfall Firewater“ oder „Distilled Firewater“ dabei, **dann** erinnert das Symbol „Angriffskraft“ daran.
- Angenommen du bist Zauberschaden-Magier, **dann** erinnern Elixiere der Feuer- und Frostmacht; Hexenmeister Feuer und Schatten, Priester Schatten und (ohne Schattengestalt) Heilig, Paladin Heilig, Druide und Schamane Natur.
- Angenommen deine Rolle ist Tank, **dann** erinnern die Trollblut-Elixiere und „Elixir of Wicked Regeneration“ an Gesundheitsregeneration.
- **Wenn** du einen Schalter ausmachst, **dann** verschwindet das Symbol dieser Art sofort aus Leiste und Vorschau; „Mögliche Buffs“ listet die Elixiere weiter.

### F-103 Schattenschutz für die Gruppe
- Angenommen du bist Priester und „Schattenschutz“ ist unter Erinnerungen → Buffs an (Standard aus), **wenn** du in einer Gruppe bist und einem Mitglied in Sichtweite der Schattenschutz fehlt, **dann** erscheint das Symbol mit „Fehlt 1 in deiner Gruppe“; ein Linksklick wirkt Schattenschutz auf genau dieses Mitglied.
- **Wenn** er zwei oder mehr fehlt (du mitgezählt) und du das Gebet des Schattenschutzes kannst, **dann** wirkt der Klick das Gebet.
- **Wenn** er dir selbst fehlt und sonst niemandem, **dann** wirkt der Klick ihn auf dich.
- Angenommen du bist im Schlachtzug, **dann** zählt nur deine eigene Untergruppe; getrennte, tote und weit entfernte Mitglieder zählen nicht.
- **Wenn** jemand den Buff bekommt oder die Gruppe wechselt, **dann** verschwindet bzw. aktualisiert sich das Symbol sofort.

### F-104 Flaggenträger-Rahmen
- Angenommen „Flaggenträger“ ist an (Standard), **wenn** im Schlachtfeld jemand eine Flagge trägt, **dann** erscheint statt des Rahmens des Spiels rechts unser eigener. Mit „Aussehen: Wie im Spiel“ (Standard) sieht er aus wie der des Spiels: Rahmengrafik des Spiels mit den Balken in ihren Fenstern (die Trennleiste und der Rand liegen über den Balken, nichts ragt heraus), Name in Gold darüber, grüner Lebensbalken und Mana/Energie/Wut darunter, rechts das runde Klassensymbol im Ring, daneben das Fraktionswappen; auch bei Gegnern, deren Klasse der Client vor Addons verbirgt, steht dort ihr Klassensymbol (rund, unter dem Ring); das Fragezeichen-Porträt steht nur, solange der Client selbst die Klasse nicht kennt, nie ein leerer Ring; „Lebensprozent auf dem Balken“ schreibt die Prozent in den Lebensbalken (Standard aus). Mit „Aussehen: Modern“ ist er flach: Name in Klassenfarbe, Leben, Mana/Energie, Prozent, Klassensymbol daneben, mit allen Einstellungen des Modern-Rahmens. Der Rahmen des Spiels ist nicht mehr zu sehen und nicht mehr anklickbar.
- Angenommen der Träger ist außer Sicht (z. B. in seiner Basis), **dann** bleibt sein Rahmen stehen – bei „Wie im Spiel“ mit grauen Balken wie beim Spiel, bei „Modern“ halb durchsichtig; Klassensymbol und Wappen bleiben. Kommt er in Sicht, ist er wieder farbig bzw. voll da. Das gilt auch mitten im Kampf, ebenso ein neuer Träger, der im Kampf die Flagge aufnimmt. Wird die Flagge abgegeben oder fallen gelassen, verschwindet der Rahmen.
- **Wenn** du auf unseren Rahmen klickst, **dann** hast du den Träger im Ziel – auch im Kampf; Rechtsklick öffnet sein Menü.
- **Wenn** du den Edit Mode öffnest, **dann** steht dort „FLAG CARRIERS“ mit fünf Platzhaltern „Flaggenträger“; ziehen verschiebt die Spalte, die Stelle bleibt nach /reload.
- **Dann** gilt das in jedem Rahmenstil (Standard, Classic, Modern). Unter Einheitenrahmen stehen bei Standard und Classic unten „Flaggenträger (Schlachtfelder)“ mit allen Einstellungen des Modern-Rahmens (Größe, Farben, Texte, Richtung, Abstand, Skalierung); bei Modern ist es ein Eintrag in der Einheitenauswahl.
- **Wenn** du „Aktivieren“ dort ausschaltest, **dann** ist sofort wieder der Rahmen des Spiels da, ohne Neuladen (im Kampf nach dem Kampf).

### F-105 Countdown im Beitrittsfenster
- Angenommen „Countdown im Beitrittsfenster“ ist an (Standard), **wenn** dein Schlachtfeld bereit ist, **dann** steht im Fenster „Euer Schlachtfeld ist bereit!“ unter „Betreten“/„Abbrechen“ in Gold „Noch 1:25 zum Betreten“ und zählt jede Sekunde herunter.
- **Dann** wird die Zeit ab 30 Sekunden orange, ab 10 Sekunden rot.
- **Dann** steht die Zeile hell über dem dunklen Boden des Fensters, nicht abgedunkelt darunter.
- **Wenn** du das Fenster minimierst und über das Symbol an der Minikarte wieder öffnest, **dann** steht dort die richtige Restzeit.
- **Wenn** du den Schalter ausmachst, **dann** verschwindet die Zeile sofort, auch aus einem offenen Fenster; sonst ändert sich am Fenster nichts.

### F-109 Rote Fehlermeldungen ausblenden
- Angenommen „Rote Fehlermeldungen“ steht auf „Abklingzeit und Ressourcen ausblenden“, **wenn** du eine Fähigkeit auf Abklingzeit drückst, ohne genug Wut/Mana/Energie zauberst oder ein Ziel außer Reichweite angreifst, **dann** erscheint keine rote Zeile in der Bildschirmmitte und keine Fehlerstimme.
- **Dann** erscheinen andere rote Fehler (z. B. „Ihr müsst Euch dem Ziel zuwenden“, „Taschen sind voll“) weiter.
- Angenommen der Schalter steht auf „Alle ausblenden“, **dann** erscheint keine rote Fehlerzeile mehr; gelber Questfortschritt („Wolfsfell: 3/8“) erscheint weiter.
- **Wenn** du zurück auf „Alle anzeigen“ stellst, **dann** erscheinen alle Meldungen sofort wieder, ohne /reload.

### F-152 Zauberleisten der Gruppe
- **Angenommen** „Zauberleisten der Gruppe“ ist an (Standard: aus) und du bist in einer Gruppe, **wenn** ein Mitspieler zaubert oder kanalisiert, **dann** erscheint neben seinem Gruppenrahmen eine Leiste mit Symbol, Zaubername und Restzeit, auch im Kampf und im Dungeon. Endet der Zauber oder wird er unterbrochen, ist sie sofort weg.
- **Dann** gilt das für beide Gruppenrahmen des Spiels, den normalen und den im Schlachtzugsstil, und jede Leiste steht beim richtigen Spieler, auch wenn das Spiel die Gruppe sortiert oder jemand dazukommt oder geht.
- **Angenommen** du bist im Schlachtzug oder allein, **dann** gibt es keine Leisten.
- **Wenn** du „Beispielleisten zeigen/ausblenden“ klickst, **dann** stehen 15 Sekunden lang Beispiele an den Gruppenrahmen, allein an Platzhaltern links im Bild; jede Einstellung wirkt sofort darauf.
- **Wenn** du „Auch eigene Zauber zeigen“ einschaltest, **dann** hat im Schlachtzugsstil auch dein eigener Rahmen eine Leiste; im normalen Stil gibt es dort keinen Rahmen für dich.
- **Dann** kommt durch die Leisten keine Meldung über eine blockierte Aktion und kein neuer Fehler aus `CompactUnitFrame.lua`.
- Bekannte Grenze: Bei weit entfernten Mitspielern meldet der Client Zauber vermutlich nicht. Gemessen ist das alles bisher nur bei Gegnern.

### F-151 Cooldown Manager: alle Tränke als Symbole
- **Wenn** du in `/vfui → Cooldown Manager → Leisten` auf das Plus neben der
  Vorschau klickst und auf „Tränke & Gesundheitsstein“ zeigst, **dann** stehen
  dort die beiden Steine, „In deinen Taschen“ und zehn Gruppen: Heiltränke,
  Manatränke, Gesundheit und Mana, Wuttränke, Schutztränke, Tränke des
  Zauberschlags, der Raserei und des Heilers, Schaden und Schlächter, Andere
  Tränke.
- **Wenn** du auf eine Gruppe zeigst, **dann** öffnet sich daneben eine dritte
  Spalte mit jedem Trank der Gruppe, Name in der Sprache des Spiels und Symbol,
  der stärkste zuerst; am Bildschirmrand öffnet sie sich nach links.
- **Wenn** du einen Trank anklickst, den du nicht dabeihast, **dann** steht sein
  Symbol mit einer 0 auf der Leiste; hast du welche dabei, mit Anzahl (bei
  genau einem ohne Zahl) und nach dem Trinken mit Abklingzeit, falls der Trank
  eine hat. Die 0 gilt für alle Gegenstandszeilen, auch die beiden Steine.
- **Angenommen** ein Trank ist schon auf einer Leiste, **dann** steht ihr Name
  grau hinter ihm, und ein Klick holt ihn auf diese Leiste.
- **Angenommen** „Gegenstände ausblenden, die du nicht dabeihast“ ist an,
  **dann** nimmt ein Trank ohne Vorrat keinen Platz ein.
- Bekannte Grenze: IDs aus den Spieldaten (Build 1.60.1.71619). Seelengebundene
  Kopien mit gleichem Namen fehlen in den Gruppen und stehen nur unter „In
  deinen Taschen“, wenn du sie trägst.

### F-154 Stärkende Verbrauchsgüter je Rolle und Gegnerart
- Angenommen du bist Priester, kannst Schattengestalt und hast noch nie eine Rolle gewählt, **dann** steht unter Erinnerungen → Verbrauchsgüter → „Rolle“ von selbst „Zauberschaden“. **Wenn** du dort oder in „Mögliche Buffs“ eine andere wählst, **dann** wechseln Leiste, Vorschau und Fenster sofort mit, und deine Wahl bleibt.
- **Dann** empfiehlt „Mögliche Buffs“ einem Schattenpriester der Stufe 60 unter anderem: Elixier der Eule, des Wals, der Schattenmacht, Großes Arkanelixier, Großes Magierblutelixier, Gebackenen Lachs (28 Zauberschaden) und den Major Spellblasting Potion; das Elixier der Heiligmacht nicht.
- **Dann** steht dort ein Abschnitt „Gegen bestimmte Kreaturen“: für Zauberschaden der Potion of Elemental Purging und das Gesegnete Zauberöl, für Nahkampf, Fernkampf und Tank die Tränke gegen Wildtiere und Dämonen. In einer Instanz mit dieser Art ist die Zeile gold und sagt „hier vertreten“.
- Angenommen du hast den Potion of Elemental Purging in den Taschen und bist im Geschmolzenen Kern, **dann** erinnert die Leiste mit dem Text „Elementare“ daran; in Stratholme nicht, dort stattdessen „Untote“ für das Gesegnete Zauberöl, und ein Klick streicht es auf die Waffenhand. Erinnert wird nur an die zwei häufigsten Arten einer Instanz.
- Angenommen du hast R.O.I.D.S. und Ground Scorpok Assay dabei und benutzt eins, **dann** erinnert die Leiste nicht an das andere, solange die gemeinsame Abklingzeit läuft.
- Angenommen irgendein Fläschchen wirkt schon, **dann** erinnert die Leiste an kein anderes (nur eins wirkt zugleich).
- Angenommen du bist in einem Dungeon oder Schlachtzug, deine Rolle ist Nahkampf und du hast das Elixier des Mungos, das Elixier der großen Beweglichkeit und das Elixier der Gerissenheit in den Taschen, **dann** zeigt die Leiste alle drei. **Wenn** du eins trinkst, **dann** verschwindet nur dieses, die anderen bleiben, bis auch sie wirken. Nur Ränge desselben Elixiers (z. B. Beweglichkeit und Große Beweglichkeit) zählen als eins.
- Angenommen „Auch Elixiere zeigen, die nicht in den Taschen sind“ ist an (Standard) und dir fehlt ein Elixier deiner Rolle, von dem du keins dabeihast, **dann** steht es im Dungeon oder Schlachtzug grau mit einer 0 am Ende der Leiste, ohne Pulsieren; ein Linksklick tut nichts, ein Mittelklick blendet es bis zum nächsten Ladebildschirm aus. **Wenn** du den Schalter ausmachst, **dann** bleiben nur die Elixiere aus den Taschen.
- **Dann** steht in „Mögliche Buffs“ unter „Elixiere“ jedes verschiedene Elixier deiner Rolle in einer eigenen Zeile mit eigenem Stand; was du nicht dabeihast, steht dort grau „nicht in den Taschen“.
- **Dann** stehen unter „Weitere Verbrauchsgüter“ drei Schalter: „Gegen die Kreaturen hier“ und „Juju, Zanza und Ähnliches“ (an), „Rollen“ (aus); unter „Elixiere“ kommen „Attribute und kritische Treffer“ und „Rüstung und Gesundheit“ dazu (an).
- **Dann** zeigt das Fenster „Am Lagerfeuer“ den Lagerfeuer-Buff und, was Berufe daneben aufstellen können (Campingstuhl 2% kritisch, Räucherkerze Intelligenz …).
- Angenommen du kannst Schattengestalt und bist nicht darin, **dann** erinnert die Leiste daran (abschaltbar unter Buffs); Schattenwache gibt es dort auch, Standard aus.
- Bekannte Grenzen: Verbrauchsgüter, die nur in einem Biom wirken, gibt es in den Spieldaten nicht, nur Ausrüstung (Biomleiste). In der offenen Welt erinnert nichts an Tränke gegen eine Kreaturenart. Dass alle Elixiere nebeneinander wirken, ist Angabe des Spielers (28.12.2026); in den Tabellen steht dazu nichts. Ob auch zwei Ränge desselben Elixiers zugleich wirken, ist offen: sie zählen als eins.

### F-157 Ausrüstung gegen die Art des letzten Gegners
- Angenommen eine Brust mit Zauberschaden gegen Dämonen liegt in der Tasche,
  **wenn** du in der offenen Welt einen angreifbaren Dämon anvisierst, **dann**
  steht sie mit goldenem Rand in der Symbolreihe; ein Klick außerhalb des
  Kampfes legt sie an, danach ist der Rand grün.
- **Wenn** das Ziel stirbt oder du es abwählst, **dann** bleibt das Symbol.
- **Wenn** du einen Gegner anderer Art anvisierst oder die Zone verlässt,
  **dann** steht die vorige Brust mit blauem Rand zum Zurücktauschen da.
- Freundliche Ziele und Kleintiere ändern nichts.
- **Wenn** „Ausrüstung gegen die Gegner hier“ aus ist, **dann** zählt auch der
  letzte Gegner nicht.
- Bekannte Grenze: hält das Spiel in einer Instanz die Art geheim, zählen dort
  nur die hinterlegten Gegnerarten (F-133).

### F-153 Art des Ziels neben den Biomen
- **Wenn** du unter `/vfui → Minimap → Biom` „Art des Ziels anzeigen“
  einschaltest, **dann** steht rechts neben den Biomen in Grau „Ziel“ und
  dahinter die Kreaturenart deines Ziels, etwa „Untoter“, in der offenen Welt
  wie in Dungeons und im Kampf.
- **Wenn** du das Ziel wechselst, **dann** ändert sich nur dieses Wort, sofort;
  die Biome bleiben, wo sie sind. Ohne Ziel steht dort „-“.
- **Wenn** du „„Biom“ davor schreiben“ einschaltest, **dann** steht in Grau
  „Biom“ vor der Zeile.
- **Dann** ragt die Zeile an der Minimap in der Bildschirmecke nicht aus dem
  Bild, und im Edit Mode lässt sie sich frei verschieben, etwa oben in die Mitte.
- Beides ist von Anfang an aus. VuloBiom hat dieselben Schalter.

### F-150 Biome als Symbole oder kurze Namen
- Angenommen du öffnest `/vfui → Minimap → Biom`, **dann** steht dort „Biome
  als“ mit fünf Möglichkeiten: Volle Namen (Standard, wie bisher), Kurze Namen,
  Symbole und volle Namen, Symbole und kurze Namen, Nur Symbole.
- **Wenn** du „Kurze Namen“ wählst, **dann** steht je Biom ein Wort da, etwa
  „Wald · Schnee · Berge“, nach höchstens einer Sekunde und in den Farben der
  Biome.
- **Wenn** du eine Wahl mit Symbolen triffst, **dann** hat jedes Biom ein
  rundes Bild im Goldring, eine kleine Landschaft (Tannen, Schilf am Wasser,
  kahler Baum, verschneite Tanne, Gipfel, Kaktus, Geist vor dem Mond, Vulkan,
  Kristallhöhle, Burg), auf Höhe des Textes und scharf; nichts überlappt die
  Uhr darüber oder die Ausrüstungsreihe darunter.
- **Wenn** du „Größe“ änderst, **dann** wachsen die Symbole mit.
- **Wenn** du mit Symbolen über die Zeile fährst, **dann** steht im Tooltip
  jedes Symbol neben seinem vollen Namen.
- Die Symbole erscheinen erst nach einem vollständigen Neustart des Spiels.
- VuloBiom hat dieselbe Wahl unter `/vulobiom`.

### F-149 Schatten um die Auren
- **Dann** haben Buffs, Debuffs und Waffenverzauberungen rundum einen dunklen Rand, der nach zwei bis drei Pixeln weich ausläuft, von Anfang an und in beiden Formen (rund und eckig), auch in der Vorschau.
- **Wenn** du „Weicher Schatten“ änderst, **dann** folgt die Vorschau sofort; bei 0 % ist er ganz weg.
- **Dann** liegt der Schatten nie auf dem Nachbarsymbol, auch bei kleinem Abstand; bei Abstand 0 gibt es keinen.

### F-148 Auren wie im Spiel
- **Wenn** du bei den Auren „Aussehen wie im Spiel“ drückst, **dann** zeigen Vorschau und Reihen sofort ganze Symbole ohne Rand und ohne Wischer, darunter die Zeit in Gold als „22 m“, „63 m“; Waffenverzauberungen haben einen lila Rand.
- **Dann** heißt derselbe Knopf „Zurück zu meinem Look“; ein Druck stellt Größe, Rand, Wischer und Zeit wie vorher wieder her, auch nach /reload.
- **Dann** bleiben Platz, Richtung und Zahl der Symbole unverändert.
- **Angenommen** die Zeit steht „Unter dem Symbol“ und die Buffs füllen zwei Reihen, **dann** verdeckt keine Zeit die Symbole der nächsten Reihe, auch wenn die Reihen nach oben wachsen, und der Kasten im Edit Mode umschließt die Zeiten.
- **Dann** laufen die Zeiten auch im Kampf weiter, und das SpellID-Schild trifft weiter das richtige Symbol, auch in der zweiten Reihe.
- „Position der Zeit“, „Zeitformat“ und „Farbe der Zeit“ lassen sich einzeln einstellen.

### F-156 Zerfetzen / Ausweiden bereit
- **Angenommen** du spielst einen Druiden in Katzengestalt, kennst Zerfetzen und hast einen Gegner im Ziel, **wenn** du 3 oder mehr Kombopunkte und genug Energie hast, **dann** erscheint über seiner Plakette das Symbol von Zerfetzen, in Form, Rand und pulsierendem goldenem Schein wie bei Überwältigen (F-147).
- **Wenn** du nur 2 Kombopunkte hast oder die Energie nicht reicht, **dann** bleibt es aus; **wenn** die Energie nachgeladen ist, **dann** erscheint es von selbst.
- **Wenn** du Zerfetzen oder einen anderen Finisher benutzt oder die Katzengestalt verlässt, **dann** verschwindet es. All das gilt im Kampf genauso.
- **Angenommen** dein Zerfetzen läuft noch auf dem Ziel, **wenn** du wieder genug Kombopunkte und Energie hast, **dann** bleibt das Symbol aus, bis es weniger als 2 Sekunden läuft; ab da erscheint es.
- **Wenn** du auf einen anderen Gegner ohne dein Zerfetzen wechselst, **dann** erscheint es dort sofort; zurück beim ersten bleibt es aus, solange Zerfetzen dort läuft.
- **Wenn** der Gegner deinem Zerfetzen ausweicht und du die Kombopunkte behältst, **dann** ist das Symbol nach einer halben Sekunde wieder da.
- **Angenommen** du spielst einen Schurken, **dann** gilt dasselbe mit dem Symbol von Ausweiden, ohne die Wartezeit, denn Ausweiden hinterlässt keine Blutung.
- **Dann** erscheint es nur beim Ziel und verdeckt weder Name noch Symbole darüber.
- **Wenn** du im Zahnrad „Nötige Kombopunkte“, „Abgerundet“, Größe oder Versatz änderst, **dann** gilt es sofort, Form und Platz auch in der Vorschau. Andere Klassen sehen den Schalter nicht.

### F-147 Überwältigen bereit
- **Angenommen** du spielst einen Krieger in Kampfhaltung mit genug Wut und hast einen Gegner im Ziel, **wenn** er einem deiner Angriffe ausweicht, **dann** erscheint über seiner Plakette das Symbol von Überwältigen mit abgerundeten Ecken und pulsierendem goldenem Schein.
- **Wenn** du Überwältigen benutzt oder das Zeitfenster abläuft, **dann** verschwindet das Symbol; ohne Ausweichen erscheint es nie.
- **Dann** erscheint es nur beim Ziel, nie bei anderen Gegnern, und verdeckt weder Name noch Schlachtzugssymbol, Stärkungszauber oder Elite-Symbol.
- **Wenn** dein Ziel ausweicht, während du in Berserker- oder Verteidigungshaltung bist, **dann** erscheint das Symbol blass und ohne Schein; **wenn** du in die Kampfhaltung wechselst und genug Wut hast, **dann** wird es farbig und pulsiert.
- **Wenn** du im Zahnrad „Abgerundet“ ausschaltest, **dann** ist das Symbol in der Vorschau und an der Plakette sofort eckig, eingeschaltet wieder rund. Der goldene Schein liegt in beiden Formen rundum gleich breit an.
- **Wenn** du im Zahnrad „Auch in anderen Haltungen“ ausschaltest, **dann** erscheint es nur noch in Kampfhaltung.
- Trifft Spalten oder Wirbelwind zwei Gegner und der andere weicht aus, bleibt das Symbol am eigenen Ziel aus, ohne aufzublitzen.
- **Wenn** dein Ziel einem weißen Schlag ausweicht, **dann** kommt das blasse Symbol sofort, ohne halbe Sekunde Wartezeit.
- **Wenn** du nach dem Ausweichen das Ziel wechselst, **dann** leuchtet das neue Ziel nicht; zurück beim alten ist das Symbol wieder da, solange das Zeitfenster läuft.
- In Kampfhaltung ohne genug Wut bleibt es aus, während der globalen Abklingzeit blinkt es nicht.
- **Wenn** du unter Namensplaketten, Allgemein, Extras die Größe oder den Versatz änderst, **dann** folgt die Vorschau sofort. Andere Klassen sehen den Schalter nicht.

### F-146 Eintrag in den Optionen des Spiels
- **Wenn** du Escape → Optionen → Addons öffnest, **dann** steht links „VuloForeverUI“ in der Liste; die Seite nennt die Version und hat den Knopf „Einstellungen öffnen“.
- **Wenn** du ihn drückst, **dann** liegt unser Fenster vor den Optionen, ohne Meldung über eine blockierte Aktion.
- **Dann** steht im Spielmenü (Escape) weiter der Knopf „VuloForeverUI“ unter „Makros“.
- Mit VuloPlates allein steht an beiden Stellen „VuloPlates“; sind beide aktiv, erscheint nur VuloForeverUI.

### F-145 VuloPlates
- **Angenommen** nur VuloPlates ist aktiv, **dann** sehen Gegner aus wie mit VuloForeverUI, und `/vuloplates` öffnet ein Fenster mit „Namensplaketten“ und „Einstellungen“ (Schrift, Sprache, Profile).
- **Dann** bleiben alle Schriften des Spiels, wie sie sind.
- **Angenommen** beide sind aktiv, **dann** zeigt VuloForeverUI die Plaketten, nichts erscheint doppelt, und `/vuloplates` sagt, dass VuloForeverUI übernimmt.
- **Angenommen** du warst einmal mit beiden Addons eingeloggt, **wenn** du VuloForeverUI ausschaltest und VuloPlates zum ersten Mal allein startest, **dann** sind alle Profile samt Klassenzuordnung da, der Chat nennt ihre Zahl, und die Plaketten sehen aus wie vorher.
- **Wenn** du später unter „Einstellungen → Allgemein → Profile aus VuloForeverUI“ ein Profil wählst und „Übernehmen“ drückst, **dann** wird es übernommen; gibt es den Namen schon, fragt es vorher.
- **Wenn** du eine Profil-Zeichenkette aus VuloForeverUI in VuloPlates einfügst (oder umgekehrt), **dann** kommen nur die Plaketten-Einstellungen an, alles andere bleibt.
- **Wenn** in VuloForeverUI etwas an den Plaketten geändert und committet wird, **dann** hat VuloPlates dieselbe Änderung ohne Handarbeit.

### F-144 Ziele der Gruppe
- **Angenommen** „Ziele der Gruppe“ ist aktiviert (Standard: aus) und du bist in einer Gruppe, **wenn** ein Mitspieler einen Gegner im Ziel hat, **dann** erscheint eine Zeile mit Name und Leben des Gegners, darunter der Mitspieler in Klassenfarbe. Wechselt er das Ziel, wechselt die Zeile sofort mit, auch im Kampf.
- **Wenn** du im Kampf auf eine Zeile klickst, **dann** hast du diesen Gegner im Ziel, ohne Meldung über eine blockierte Aktion. Mittelklick macht ihn zu deinem Fokus.
- **Dann** trägt die Zeile deines eigenen Ziels einen goldenen Rand, und das Schlachtzugssymbol steht links neben der Zeile. Verweigert der Client im Dungeon den Vergleich, fehlt dort nur der goldene Rand.
- **Angenommen** „Nur Gegner“ ist an (Standard), **wenn** ein Heiler einen Mitspieler im Ziel hat oder ein Gegner stirbt, **dann** gibt es dafür keine Zeile. Beantwortet der Client diese Bedingung nicht, erscheinen nach dem Kampf alle Ziele, und im Diagnoseprotokoll steht ein Vermerk.
- **Dann** gilt das in jedem Rahmenstil. Bei Standard und Classic steht sie direkt unter dem Rahmenstil als Karte „Ziele der Gruppe“ mit An/Aus, darunter die Karte der Flaggenträger. Ein Klick auf eine Karte klappt ihre Einstellungen unter beiden Karten auf, die andere bleibt stehen und klappt zu. Karten und Einstellungszeilen haben rundum denselben dünnen Rand, bei jeder UI-Größe. Bei Modern wählst du sie oben in der Einheitenauswahl mit Vorschau.
- **Wenn** du den Edit Mode öffnest, **dann** steht dort „GROUP TARGETS“ mit vier Platzhaltern „Ziel der Gruppe“; die Stelle bleibt nach /reload.
- **Wenn** du „Aktivieren“ ausschaltest, **dann** ist die Spalte sofort weg, ohne Neuladen (im Kampf nach dem Kampf).
- **Angenommen** du bist im Schlachtfeld, **wenn** der Client das Leben eines gegnerischen Spielers nicht herausgibt, **dann** ist der Balken grau und ohne Zahl, der Rest der Zeile stimmt, und es gibt keine Fehlermeldungen.
- Bekannte Grenze: Greifen zwei Mitspieler denselben Gegner an, steht er in zwei Zeilen; ob es derselbe ist, verrät der Client im Dungeon nicht.

### F-137 Abgerundete Fenster
- **Angenommen** der Stil ist „Modern“ und du hast „Abgerundete Fenster“ eingeschaltet (Standard: aus, eckig), **wenn** du Taschen, Bank oder die Bank von unterwegs öffnest, **dann** haben Fenster und Suchfeld runde Ecken; Hintergrund, Randfarbe und Randstärke gelten weiter.
- **Wenn** du ins Suchfeld klickst, **dann** wird sein runder Rand golden, beim Verlassen wieder grau.
- **Wenn** du „Abgerundete Fenster“ ausschaltest, **dann** sind Fenster und Suchfeld sofort wieder eckig, ohne /reload.
- **Angenommen** der Stil ist „Standard“, **dann** bleibt der Rahmen der des Spiels und nur das Suchfeld ist rund.

### F-136 Hilfe am Suchfeld
- **Wenn** du in den Taschen oder in der Bank über das Suchfeld fährst, **dann** steht die Hilfe links oder rechts neben dem Fenster (wo mehr Platz ist), oben bündig, und verdeckt keinen Platz dieses Fensters.
- Bekannte Grenze: Liegen Bank und Taschen direkt nebeneinander, kann sie das andere Fenster überdecken.

### F-140 Upgrade-Pfeil vom Ausrüstungsplaner
- **Angenommen** der Ausrüstungsplaner ist installiert und „Ausrüstung bewerten für“ steht auf „Automatisch“ (Standard), **wenn** ein Gegenstand laut Tooltip „Upgrade für dich“ ist, **dann** trägt er in Taschen und Bank den Pfeil, sonst nicht.
- **Wenn** du Ausrüstung oder Talente wechselst, **dann** stimmen die Pfeile nach etwa einer Sekunde wieder, ohne zu flackern.
- **Wenn** du für deine Klasse selbst eine Rolle oder „Aus“ wählst, oder der Planer fehlt, **dann** gelten die Regeln aus F-120.

### F-135 Zurückgehaltene Nachricht anzeigen
- **Angenommen** im Chat steht „Die Nachricht von … ist möglicherweise anstößig. [Nachricht anzeigen]“, **wenn** du auf „[Nachricht anzeigen]“ klickst, **dann** steht an derselben Stelle sofort der echte Text, in jedem Fenster, in dem die Zeile steht.
- **Dann** bleiben die übrigen Zeilen und die Zeilen der letzten Sitzung stehen, und der Link zum Melden dahinter lässt sich anklicken.

### F-134 Wer hat den Gegner getroffen
- **Angenommen** ein Schadensmesser-Fenster zeigt den erlittenen Schaden der Gegner und der Kampf ist vorbei, **wenn** du über einen Gegner fährst oder ihn anklickst, **dann** steht je Spieler sein Schaden auf diesen Gegner mit Anteil in Prozent, der meiste zuerst, mit Balken.
- **Dann** ergeben die Beträge zusammen etwa die Zahl in der Zeile des Gegners.
- Im Kampf bleiben die Angaben geheim, dort steht der bekannte Hinweis.

### F-139 Ausrüstung für Tag und Nacht
- Angenommen in deinen Taschen liegt ein Teil, dessen Effekt „bei Nacht“
  verdoppelt ist, **wenn** es im Spiel Nacht wird, **dann** erscheint es ohne
  Ortswechsel mit goldenem Rand in der Symbolreihe; getragen ist der Rand
  grün. Am Tag ist es weg.
- **Wenn** du über das Symbol fährst, **dann** steht dort „Wirkt hier: Nacht“.
- **Wenn** du über die Biom-Zeile fährst, **dann** steht hinter den Biomen
  „Tag“ oder „Nacht“; in der Zeile selbst stehen nur die Biome.
- Ein Set mit Nacht-Bonus zählt ab der nötigen Teilezahl.

### F-138 Biome stimmen vor Dungeon-Eingängen
- Angenommen du stehst vor Zul'Gurub im Schlingendorntal (Unterzone
  Zul'Gurub), **dann** nennt die Zeile nur Wald und Grünland und Berge; drinnen
  kommen Heimgesucht und Festungen und Städte dazu, die Berge fallen weg.
  Ebenso vor Stratholme, Gnomeregan, Uldaman und Zul'Farrak.
- In den Hügelgräbertiefen (The Barrow Deeps) steht Heimgesucht nur in dem
  Raum, der selbst so heißt.
- Im Versunkenen Tempel, in den Todesminen und im Verlies nennt die Zeile die
  Biome des Dungeons.
- In Beutebucht, Gadgetzan und Ewige Warte kommt Festungen und Städte zu den
  Biomen der Zone dazu.
- Das Set der Defias-Vollstrecker (5 Teile) und der Schild mit „in Sümpfen
  verdoppelt“ zählen in Marschen und Sümpfen.

### F-133 Ausrüstung gegen die Gegner im Dungeon
- Angenommen du bist in Stratholme und trägst etwas mit Bonus gegen Untote
  (etwa Siegel der Morgendämmerung), **dann** steht sein Symbol mit grünem
  Rand unter der Biom-Zeile; liegt es in der Tasche, mit goldenem Rand, und
  ein Klick legt es an.
- **Wenn** du mit der Maus über das Symbol fährst, **dann** steht dort „Bonus
  gegen Gegner hier: Untote“; der Tooltip der Biom-Zeile nennt „Gegner hier:
  Untote, Humanoide“, die häufigste Art zuerst.
- **Wenn** du die Instanz verlässt, **dann** verschwinden diese Symbole; hast
  du dort etwas angelegt, steht dein voriges Teil mit blauem Rand da.
- Das gilt auch für Angriffskraft oder Zauberschaden gegen eine Art als Wert
  auf dem Teil und für Sets ab der nötigen Teilezahl.
- In der offenen Welt zählt statt einer festen Liste der zuletzt anvisierte
  Gegner (F-157). Ein Zweihänder wird nur angeboten,
  wenn die Schildhand leer ist, auch als blaues Symbol; Schilde und
  Nebenhand-Teile nur ohne Zweihänder.
- Ohne Gegnerdaten sind noch Archimonde's Fall und Manor Mistmantle: dort
  gelten nur Biome.
- **Wenn** du unter Minimap, Biom „Ausrüstung gegen die Gegner hier“
  ausschaltest, **dann** zählen sofort nur noch Biome.

### F-132 VuloForeverUI geht vor VuloBiom
- Angenommen VuloBiom und VuloForeverUI sind beide an, **dann** gibt es genau
  eine Biom-Zeile und eine Symbolreihe, die von VuloForeverUI mit den
  Einstellungen unter Minimap, Biom; ist sie dort versteckt, bleibt sie es.
- **Wenn** du dann `/vulobiom` eingibst, **dann** sagt der Chat, dass
  VuloForeverUI die Biome zeigt und wo die Einstellungen stehen.
- **Wenn** du VuloForeverUI ausschaltest und neu lädst, **dann** zeigt VuloBiom
  die Biome.
- **Wenn** hier etwas an den Biomen geändert und committet wird, **dann** hat
  VuloBiom dieselbe Änderung, ohne dass jemand daran denken muss.

### F-131 Was dir schon gehört, ist nicht neu
- **Wenn** du ein angelegtes Teil ausziehst oder gegen eines aus der Tasche
  tauschst, auch gleich nach dem Einloggen und mehrmals hin und her, **dann**
  bekommt es in der Tasche keinen hellblauen „Neu“-Rand und landet nicht im
  Fach „Neu“.
- **Wenn** du etwas plünderst, kaufst oder als Questbelohnung bekommst,
  **dann** ist es weiter als neu markiert; auch ein zweites Exemplar von
  etwas, das du trägst.
- **Wenn** du an der Bank etwas herausnimmst, einen ganzen Stapel, einen Teil
  davon oder auf einen Stapel in der Tasche, **dann** ist es nicht als neu
  markiert; was du nach dem Schließen der Bank plünderst, schon.
- Der dunklere blaue Rand der Seltenheit „Selten“ bleibt, wo er hingehört.

### F-130 Biom-Ausrüstung als Symbolreihe
- Angenommen du trägst ein Teil, dessen Effekt hier wirkt (etwa Rune der
  Pflicht im Wald), **dann** steht unter der Biom-Zeile sein abgerundetes
  Symbol mit dünnem grünem Rand, auf allen vier Seiten gleich dick und mit
  glatten Ecken, in jeder „Symbolgröße“, ohne dass du mit der Maus darüberfährst.
- Angenommen ein solches Teil liegt in deinen Taschen und du kannst es tragen,
  **dann** steht sein Symbol dort mit goldenem Rand; der Tooltip nennt das
  Biom und das Teil, das es ersetzt.
- **Wenn** du auf ein goldenes Symbol klickst, **dann** ist das Teil angelegt
  und sein Rand grün. Bei Ringen und Schmuckstücken weicht zuerst ein leerer
  Platz, dann ein Biom-Teil, das hier nichts bringt, sonst das mit der
  niedrigeren Gegenstandsstufe.
- **Wenn** du danach in ein Biom wechselst, in dem es nicht wirkt, **dann**
  steht dein vorheriges Teil mit blauem Rand da; ein Klick legt es wieder an.
  Das gilt auch nach /reload. Hast du den Platz selbst neu belegt, kommt kein
  Angebot.
- **Wenn** du im Kampf bist, **dann** sind goldene und blaue Symbole grau und
  ein Klick bewirkt nichts.
- Angenommen du trägst 4 Teile von Rotmender's Raiment (Heimgesucht, Ödland),
  Krol'dok Battlegear oder Violet Sorcerer's Vestments (Städte), **dann**
  zählt der Set-Bonus als ein Symbol, und der Tooltip der Biom-Zeile nennt das
  Set mit „4/4“.
- **Wenn** du unter Minimap, Biom „Biom-Ausrüstung als Symbole zeigen“
  ausschaltest, **dann** ist die Reihe sofort weg; „Symbolgröße“ ändert sie
  sofort.
- Ohne deinen Klick wird nie etwas getauscht.

### F-129 Schrift der Minimap-Texte
- Angenommen du öffnest `/vfui → Minimap → Biom`, **dann** stehen dort unter
  „Größe“ neu „Schriftart“ (Standard: Modulschrift), „Umrandung“ (Standard:
  Umrandung) und „Schatten“ (Standard: aus); ebenso bei Koordinaten, Zone,
  Uhr, Bildrate und Instanzschwierigkeit.
- **Wenn** du eine andere Schriftart, „Keine“ Umrandung oder den Schatten
  wählst, **dann** ändert sich nur dieser eine Text sofort; die Biom-Farben
  bleiben.
- **Wenn** „Schatten“ an ist, **dann** lassen sich „Schattenabstand“ (1–4)
  und „Schattenfarbe“ (mit Deckkraft) einstellen; ausgeschaltet sind beide
  grau.
- **Wenn** du bei „Umrandung“ eine monochrome Variante wählst, **dann** hat
  die Schrift harte, ungeglättete Pixelkanten.
- Ohne etwas umzustellen sehen alle Texte aus wie vorher.

### F-128 Haltbarkeitswarnung wegklicken
- Angenommen die Warnung „Niedrige Haltbarkeit“ steht im Bild, **wenn** du
  mit der mittleren Maustaste darauf klickst, **dann** ist sie sofort weg und
  kommt frühestens nach 5 Minuten wieder, sofern dann noch nicht repariert ist.
- **Wenn** du vorher `/reload` machst oder reparierst, **dann** gilt das
  Wegklicken nicht mehr: nach dem Neuladen steht die Warnung gleich wieder da,
  nach einer Reparatur erst beim nächsten Absinken unter die Schwelle.
- Linke und rechte Maustaste auf der Warnung tun nichts Besonderes; mit der
  Maus darüber erscheint kein Tooltip.

### F-127 Haltbarkeitswarnung rundet wie das Charakterfenster
- Angenommen dein schlechtestes Teil steht bei 28,6 %, **dann** zeigt sein
  Platz im Charakterfenster 29 % und die Warnung „Niedrige Haltbarkeit
  (29%)“, nicht 28 %.
- **Wenn** das schlechteste Teil gerundet genau auf der Schwelle liegt
  (Schwelle 30, Teil 29,7 % → 30 %), **dann** erscheint keine Warnung.

### F-126 Biome in eigener Farbe
- Angenommen „Jedes Biom einfärben“ ist an (Standard), **dann** steht jedes
  Biom in der Zeile unter der Minimap in seiner Farbe: Wald grün, Marschen
  oliv, Ödland ocker, Schnee eisblau, Berge steingrau, Wüste sandgelb,
  Heimgesucht violett, Vulkanisch glutorange, Höhle schiefergrün, Städte gold;
  der Punkt dazwischen bleibt in der Textfarbe.
- **Wenn** du mit der Maus über die Zeile fährst, **dann** trägt die erste
  Zeile des Tooltips dieselben Farben; die Ausrüstungsliste bleibt grün/grau.
- **Wenn** du unter Minimap, Biom „Jedes Biom einfärben“ ausschaltest,
  **dann** ist die Zeile sofort wieder einfarbig.

### F-125 Biom unter der Minimap
- Angenommen du stehst in Dun Morogh, **dann** steht unter der Minimap (unter
  der Uhr) „Wald und Grünland · Schneereich · Berge“, in jedem Minimap-Stil.
- **Wenn** du in eine Unterzone oder Instanz wechselst, die zu einem anderen
  Biom gehört (etwa Molten Core: Vulkanisch, Höhle oder Untergrund),
  **dann** ändert sich die Zeile innerhalb einer Sekunde; ohne Biom ist sie
  leer.
- **Wenn** du mit der Maus über die Zeile fährst, **dann** listet ein Tooltip
  deine getragene und eingepackte Ausrüstung, deren Effekte ein Biom nennen
  (etwa Rune der Pflicht: Wald und Grünland), mit Symbol und Biom; grün,
  was hier wirkt, grau der Rest, „in den Taschen“ für Eingepacktes.
- **Wenn** du unter Minimap, Biom „Versteckt“ wählst, **dann** ist die Zeile
  weg; Position, Größe und Versatz wirken wie bei der Uhr, im Bearbeitungsmodus
  ist sie verschiebbar.
- Auf deutschem, spanischem, französischem, portugiesischem und russischem
  Client werden die Zonen ebenso erkannt.

### F-124 Leuchten nur wenn wirkbar, wahlweise in jeder Haltung
- Angenommen ein Krieger hat Überwältigen mit „Leuchten, sobald bereit“ im
  Cooldown Manager, **wenn** die Abklingzeit vorbei ist und du in
  Kampfhaltung mit genug Wut stehst, **dann** leuchtet das Symbol.
- **Wenn** du in Verteidigungshaltung wechselst oder die Wut nicht reicht,
  **dann** erlischt das Leuchten und kommt in Kampfhaltung mit genug Wut
  wieder.
- **Wenn** „In jeder Haltung oder Gestalt leuchten“ an ist (Leiste unter
  Leuchten oder je Zauber), **dann** leuchtet es nach der Abklingzeit in jeder
  Haltung und auch ohne genug Wut.
- Ein Druide in Bärengestalt sieht dasselbe für Katzen-Fähigkeiten.
- Die globale Abklingzeit löscht das Leuchten weiterhin nicht.

### F-122 Symbol des vorgemerkten Angriffs
- Angenommen ein Krieger mit Heldenhafter Stoß, „Symbol des vorgemerkten
  Angriffs“ steht auf „In der Mitte“, **wenn** du im Kampf Heldenhafter Stoß
  drückst, **dann** erscheint sein Symbol mitten auf der Waffenhand-Leiste,
  so hoch wie die Leiste, und verschwindet mit dem Schlag, der ihn auslöst.
- **Wenn** du „Am rechten Ende“ wählst, **dann** sitzt das Symbol am rechten
  Ende und die Restzeit rückt um eine Symbolbreite nach links.
- Dasselbe für Spalten, Zermalmen (Bärengestalt) und Raptorstoß, in jedem
  Rang, auch einem niedrigen von der Aktionsleiste.
- **Wenn** „Aus“ gewählt ist oder die Klasse keinen solchen Angriff kennt,
  **dann** gibt es kein Symbol und die Restzeit steht am üblichen Platz.

### F-123 Feuernova ohne Feuertotem
- Angenommen Feuernova liegt im Cooldown Manager mit „Nur wenn wirkbar“,
  **wenn** du dich ohne Feuertotem einloggst, **dann** ist das Symbol nach
  spätestens zwei Sekunden ausgeblendet.
- **Wenn** ein Feuertotem außerhalb des Kampfes abläuft, **dann** verschwindet
  das Symbol gleich mit dem Totem und kommt mit dem nächsten Feuertotem wieder.

### F-121 Funke bleibt im Balken
- Angenommen Manaleiste und Schwungtimer haben dieselbe Breite und Höhe und
  „Funke anzeigen“ ist an, **wenn** das Mana voll ist und der Schwungtimer
  läuft, **dann** enden beide Leisten rechts am selben Pixel; der Funke steht
  weder rechts noch oben oder unten über den Rahmen.
- **Wenn** die Leiste nicht voll ist, **dann** sitzt der Funke wie bisher am
  Ende der Füllung, in voller Leistenhöhe.
- **Dann** bleiben Text und Kostenstreifen der Manaleiste über dem Funken
  lesbar.

### F-120 Upgrade-Pfeil nach Spezialisierung
- Angenommen du spielst einen Druiden mit den meisten Punkten in Wilder Kampf und „Ausrüstung bewerten für“ steht auf „Automatisch“ (Standard), **wenn** Handschuhe mit Zaubermacht in der Tasche liegen und du welche mit Stärke und Beweglichkeit trägst, **dann** haben sie keinen grünen Pfeil.
- **Wenn** ein Teil mit mehr Stärke, Beweglichkeit oder Angriffskraft in der Tasche liegt als das angelegte, **dann** trägt es den Pfeil.
- **Wenn** du umskillst oder die Talentverteilung wechselst, **dann** stimmen die Pfeile sofort für den neuen Baum.
- **Wenn** du „Bärengestalt“ wählst, **dann** zählen Ausdauer und Rüstung mehr; die Wahl gilt nur für diese Klasse.
- **Dann** zählen die Werte passend zu deiner Stufe: beim Leveln andere als auf Stufe 60 (z. B. Intelligenz für Magier beim Leveln deutlich mehr).
- Angenommen du spielst einen Priester in Disziplin oder Heilig, **dann** bewertet „Automatisch“ für Heilung; „Schaden“ lässt sich wählen.
- **Dann** gelten vor dem ersten Talentpunkt und bei „Aus“ die allgemeinen Regeln (Werte und Gegenstandsstufe); ein leerer Platz bekommt immer den Pfeil.

### F-110 Upgrade-Pfeil für Schattenpriester
- Angenommen du spielst einen Priester mit den meisten Talentpunkten in Schatten und „Ausrüstung bewerten für“ steht auf „Automatisch“ (Standard), **wenn** ein Teil mit mehr Zaubermacht, Schattenschaden oder Treffer in der Tasche liegt als das angelegte, **dann** trägt es den grünen Pfeil, auch bei niedrigerer Gegenstandsstufe.
- **Dann** bekommt ein Teil mit reiner Heilung keinen Pfeil gegen ein Teil mit Schattenschaden, auch bei höherer Gegenstandsstufe.
- **Wenn** ein Zauberstab in der Tasche liegt, **dann** wird er mit dem angelegten Zauberstab verglichen, nicht mit der Waffenhand (gilt für jede Klasse und jede Distanzwaffe).
- **Wenn** du auf „Aus“ stellst, **dann** gelten sofort wieder die allgemeinen Regeln.

### F-111 Kampfuhr: eigene Zeit im Kampf
- Angenommen die Kampfuhr ist an, **wenn** du in den Kampf kommst, **dann** erscheint sie bei 0:00 und zählt gleichmäßig jede Sekunde; verlässt du den Kampf, verschwindet sie, auch wenn deine Gruppe noch kämpft.
- Angenommen „Außerhalb des Kampfes sichtbar lassen“ ist an, **dann** bleibt danach die Länge deines letzten Kampfes stehen.
- **Wenn** du im Kampf `/reload` machst, **dann** zählt sie weiter, statt bei 0 zu beginnen.
- **Wenn** „Nur meine eigene Zeit im Kampf“ aus ist, **dann** zeigt sie dieselbe Dauer wie Fenster 1 des Schadensmessers.

### F-119 Anderen Addons das Markieren überlassen

Anlass (2026-12-19, Bild des Spielers): ein anderes Addon meldete im Chat, dass VuloForeverUI
`SoftTargetIconInteract` ebenfalls verwaltet, und gab auf. Wunsch des Spielers: ist so ein Addon
an, macht immer das andere die Arbeit.

- **Angenommen** ein anderes Addon, das Erze, Kräuter oder den Schwimmer markiert, ist an,
  **wenn** du dich nach dem zweiten `/reload` anmeldest, sammelst und mehrmals angelst, **dann**
  kommt keine Konfliktmeldung, und nur das andere Addon markiert.
- **Wenn** du in diesem Zustand Komfort → Berufe öffnest, **dann** steht dort, welches Addon das
  Markieren übernimmt.
- **Angenommen** das andere Addon ist ausgeschaltet, **wenn** du dich neu anmeldest, **dann**
  erscheinen Symbol und Funkeln von VuloForeverUI wieder von selbst.
- **Wenn** du „Anderen Addons überlassen“ ausschaltest, **dann** markiert VuloForeverUI auch
  neben dem anderen Addon.
- Einholen mit der Angeltaste geht in jedem dieser Fälle.

### F-116 Cooldown Manager: Fehler aus der Prüfung vom 2026-12-19
- **Wenn** du einen Zauber mit Abklingzeit von einer Leiste wirkst, **dann** steht die Restzeit in der Mitte des Symbols, auch im Kampf (Minuten als „2m“), und verschwindet, sobald er bereit ist.
- **Wenn** du irgendeinen Zauber wirkst, **dann** werden die übrigen, bereiten Symbole nicht mehr kurz grau.
- Angenommen ein Schmuck-Platz steht auf der Leiste, **wenn** du das Schmuckstück ablegst, **dann** zeigt das Symbol den leeren Platz, die Leiste wird ohne Fehler weiter gezeichnet, und im Menü heißt die Zeile „Schmuckstück“.
- Angenommen Leiste A gibt überzählige Symbole an B und B an C, **dann** erscheint jedes Symbol nur einmal.
- **Wenn** du die Leiste entfernst, die den Überlauf aufnimmt, **dann** stehen die überzähligen Symbole wieder auf ihrer eigenen Leiste (oder auf der, an die die entfernte selbst weitergab).

### F-115 Cooldown Manager: Buffs-Leiste rückt zusammen
- Angenommen auf einer Buffs-Leiste steht „Ohne Buff“ auf „Ausblenden und zusammenrücken“ und „Wachstum“ auf „Aus der Mitte“, **wenn** ein Buff kommt, **dann** steht sein Symbol genau in der Mitte der Leiste; mit jedem weiteren Buff wächst die Reihe gleichmäßig nach links und rechts, auch im Kampf.
- **Wenn** ein Buff abläuft, **dann** verschwindet sein Symbol und die übrigen rücken wieder in die Mitte; ohne Buff ist die Leiste leer.
- **Wenn** „Symbolform“ auf „Abgerundet“ steht, **dann** sind die Buff-Symbole samt Rand abgerundet.
- **Dann** zeigt die Vorschau in den Einstellungen weiter jede Zeile, damit man sie anklicken und verschieben kann.
- Angenommen „Kannibalismus“ steht auf der Leiste, **wenn** ein Untoter ihn wirkt, **dann** erscheint das Symbol mit Restzeit, solange er frisst.

### F-114 Taschen: Fehler aus der Prüfung vom 2026-12-19
- **Wenn** du „öl“ in die Suche tippst, **dann** bleiben auch Gegenstände hell, deren Name mit „Öl“ beginnt; ebenso ä/Ä und ü/Ü.
- Angenommen das Mengenfenster vom Werkzeug „Stapel teilen“ ist offen, **wenn** sich die Plätze verschieben (z. B. durch Beute) und du „Okay“ drückst, **dann** wird nur der angeklickte Stapel geteilt; liegt er nicht mehr an seinem Platz, passiert nichts.
- **Wenn** du an der Bank einen Gegenstand auf den Knopf eines Bankfachs ziehst, **dann** landet er auf dem ersten freien Platz dieses Fachs; eine Tasche wird weiterhin in das Fach eingesetzt.
- **Wenn** du einen Gegenstand von Hand als Schrott markierst, **dann** steht er in der Kategorie „Schrott“, nicht nur mit „C“ in seiner alten.

### F-112 Ehre und Währungen aller Charaktere in der Taschen-Kopfzeile
- Angenommen „Deine Ehre zeigen“ ist an und einer deiner Charaktere hat Ehre, **wenn** du die Taschen öffnest, **dann** stehen deine Ehrenpunkte mit dem Symbol deiner Fraktion in der Kopfzeile, hinter den freien Plätzen und vor den übrigen Währungen; bekommst du Ehre, zieht die Zahl sofort mit.
- **Wenn** du über die Ehre oder eine Währung fährst, **dann** zeigt der Tooltip ihren Namen, jeden Charakter, der etwas davon hat (meiste zuerst, du selbst in Gold), und bei mehreren „Gesamt“. Über dem Gold steht wie bisher die Goldliste, über den freien Plätzen nichts.
- **Wenn** „Goldverfolgung und Verlauf“ aus ist, **dann** kommt keiner dieser Tooltips.
- Bekannte Grenze: Das Spiel nennt nur die Währungen des eingeloggten Charakters. Ein Charakter erscheint, sobald er einmal mit dieser Version eingeloggt war, mit dem Stand seines letzten Logins.

### F-113 Herkunft erkennen
- **Angenommen** das Addon liegt wie üblich im Ordner `VuloForeverUI`, **wenn** du dich einloggst, **dann** steht im Chat nur die gewohnte Zeile „geladen“, kein Herkunftshinweis.
- **Angenommen** du kopierst den Ordner unter einem anderen Namen (Ordner und `.toc` umbenannt, das Original aus), **wenn** du dich einloggst, **dann** steht im Chat einmal „Basiert auf VuloForeverUI von Vulo“ mit dem GitHub-Link.
- **Wenn** du auf dem N100 `node tools/findcopy.js <Ordner oder Zip>` aufrufst, **dann** nennt es je fremder Datei die ähnlichste eigene Datei und einen Anteil, auch wenn Kommentare gelöscht und Namen geändert wurden, und am Ende ein Urteil.

## Offen

- 2026-12-18 (Prüfung des ganzen Addons): rund 50 Fehler behoben, nur am Code geprüft, im Spiel
  NICHT bestätigt. Zuerst zu prüfen:
  - **Leisten-Setups:** **wenn** du ein Setup neu speicherst und lädst, **dann** bleiben Makros liegen,
    die gerade einen Zauber zeigen, und Leisten 6 bis 8 kommen mit. Vor dem 2026-12-18 gespeicherte
    Setups haben diese Makros verloren: neu speichern.
  - **Taschen:** **wenn** du sie selbst öffnest und dann einen Händler ansprichst und schließt, **dann**
    bleiben sie offen; hat der Händler sie geöffnet, gehen sie mit ihm zu.
  - **Cooldown Manager:** **wenn** eine Zeile einen Bereit-Ton hat, **dann** klingt er nur am Ende des
    eigenen Cooldowns, nicht nach jedem globalen; Schmuckstücke zeigen eine Zahl.
  - **Standard-Einheitenfenster:** **wenn** du von Spieler zu Spieler wechselst, **dann** behält der
    Lebensbalken die Klassenfarbe; bei Kreaturen ist er grün.
  - **Chat:** **wenn** du nach einem Neuladen ganz nach oben rollst, **dann** erreichst du alle
    Zeilen der letzten Sitzung.
  - **Sammel-Symbol, Angeln, Namensplaketten:** **wenn** du auf einen Charakter ohne die Funktion
    wechselst, **dann** gelten dort deine eigenen Spieleinstellungen.
- Offen gelassen: Cooldown Manager „Nur Zahlen“ mit aktiver Phase zeichnet zwei Zahlen
  übereinander; Deckkraft der Balken in den modernen Einheitenfenstern (Regler auf 30 % prüfen).

- 2026-12-13 (Auren, Waffenverzauberung): Nach Tod oder `/reload` stand am Öl-Symbol keine Zeit
  mehr (Bild des Spielers). Ursache nach Code: Nannte der Client beim ersten Lesen keine Restzeit,
  wurde nie wieder nachgelesen. Jetzt wird gelesen, solange das Symbol da ist, und das Ende ist je
  Waffe gemerkt (`Core/WeaponEnchant.lua`, auch für die Erinnerungen). Zu prüfen: **Angenommen**
  Öl ist auf der Waffe, **wenn** du `/reload` machst oder stirbst und wiederkommst, **dann** steht
  die Restzeit nach höchstens einer Sekunde wieder am Symbol. Im Spiel noch NICHT bestätigt.

- 2026-12-13 (Schadensmesser): „13 (0.4642857142…)“ bei Werten unter 1 pro Sekunde kam im
  Kampf wieder (Bild des Spielers), der Fix vom 2026-11-07 griff nicht. Vermutung: der Client
  lehnt eine Stufe ab 0 in `CreateAbbreviateConfig` ab. Jetzt rundet in dem Fall
  `C_StringUtil.RoundToNearestString`, das auch geheime Werte annimmt; ab 1000 pro Sekunde
  steht dann im Kampf „1234“ statt „1.2K“. Zu prüfen: **Wenn** du im Kampf nur wenig heilst oder
  Schaden machst, **dann** steht in der Klammer eine ganze Zahl. Im Spiel noch NICHT bestätigt.

- 2026-12-12 (Komfort, Sammel-Symbol): Ein anderes Addon meldete im Chat, dass VuloForeverUI
  `SoftTargetInteractArc` ebenfalls setzt (Bild des Spielers). Wir schreiben den Wert nicht mehr;
  ein früher gemerkter Wert geht beim nächsten Laden einmal zurück. Zu prüfen: **Wenn** du nach
  dem zweiten `/reload` angelst oder sammelst, **dann** kommt die Meldung nicht mehr, und das
  Symbol über Erzen und Kräutern erscheint weiterhin. Im Spiel noch NICHT bestätigt.

- 2026-12-12 (Einheitenrahmen, klassischer Stil): Combopunkte schwebten rechts oben neben dem
  Ziel-Porträt (Bild des Spielers). Ursache: fester Eckpunkt statt Porträtmitte; der Client legt
  die Punkte als Kreisbogen um einen 1 x 1 großen Rahmen. Zu prüfen: **Angenommen** der
  klassische Stil ist an, **wenn** du Combopunkte auf dem Ziel hast, **dann** liegen alle fünf
  als Bogen direkt am rechten oberen Rand des Porträtrings. Im Spiel noch NICHT bestätigt.

- 2026-12-12 (Erinnerungen): „Omen“ stand beim Druiden dauerhaft als fehlend in der Leiste
  (Bild des Spielers). Ursache: Omen der Klarsicht ist in Forever passiv (Spieldaten Build
  71346). Eintrag entfernt. Zu prüfen: **Angenommen** du spielst einen Druiden mit Omen der
  Klarsicht, **dann** steht es weder in der Leiste noch in den Optionen noch unter „Mögliche
  Buffs“; Mal der Wildnis und Dornen erinnern wie bisher. Im Spiel noch NICHT bestätigt.

- 2026-12-12 (F-104 Flaggenträger): Fragezeichen statt Klassensymbol bei einem
  gegnerischen Träger (Bild des Spielers). Ursache nach Clientquellcode: `UnitClass` ist
  für Gegner geheim, der Name im PvP nicht. Behoben über den geheimen Atlasnamen,
  im Spiel noch NICHT bestätigt.

- 2026-11-13 (Namensplaketten): fix built, NOT confirmed. Three screenshots
  -- a solid white block around the target's bar, debuff icons standing 14
  pixels apart, debuff icons with a four-pixel black frame -- "sometimes",
  no Lua error. All three are one fault: sizes meant as "n physical pixels"
  were computed from a live `GetEffectiveScale` inside the nameplate tree,
  and that scale is tiny for a moment (inferred from the pictures: two of
  them give the same factor, about 0.0145; never measured -- `/vfnpsnap`
  gets no geometry out of a plate, every rect comes back unreadable). The
  white block was our own target border, 46 pixels thick. Now every such
  size comes from `NP.Pixel`, which no longer measures. To confirm: play a
  few sessions; none of the three pictures may come back.

- 2026-11-05 (F-09): `PurchaseBankTab()` forbidden came back. The return
  channel has logged a `taint` note "bagsShown … after bag toggle" in EVERY
  session since 2026-10-07, so the fixes did not hold. Mechanism (client
  source): `ContainerFrameSettingsManager:GetBagsShown()` refills the cache
  only after a `MarkBagsShownDirty()`, and whoever reads it first writes it.
  Under the park the client's bags never become visible, so their
  OnShow/OnHide never dirty the cache securely and one tainted write stays
  for the whole session. Candidates for the tainted first read:
  `UpdateContainerFrameAnchors` via `UIParent_ManageFramePositions`,
  triggered synchronously from our code (CVar or bar or Edit Mode calls).
  Stash instead of park is on HOLD: every secure client open already runs
  `ContainerFrame_GenerateFrame` (dirty, then `UpdateContainerFrameAnchors`
  rebuilding the cache securely), even under the park. That makes a lasting
  taint through a missing heal unlikely, and the writer is still unknown.
  Follow-up error the same day: right-click on a bag item gives
  `ADDON_ACTION_FORBIDDEN UNKNOWN()` from `UseContainerItem`. Same cause,
  very likely: `ContainerFrameItemButton_OnClick` reads
  `BankFrame:GetActiveBankType()`, which returns `BankPanel.bankType`. The
  tainted bank open (its `SetTab`) wrote that field, so every item use that
  needs a protected action fails for the rest of the session. We do not touch
  `BankPanel` anywhere. `/reload` clears it.
  Next step: `/console taintLog 1`, get the error at the banker, then read
  `Logs/taint.log` on the PC (it names the variable and the file:line that
  wrote it).
  2026-11-20: the note came back under 0.25.0 (session 480). New lead from
  the client source, NOT measured: `UpdateContainerFrameAnchors` starts with
  `GetContainerScale` -> `EditModeUtil:GetRightActionBarWidth`, which asks
  `MultiBarLeft` / `MultiBarRight` (when visible) `IsInitialized()` and
  `IsInDefaultPosition()` -- both read `bar.systemInfo`. If that field is
  tainted, every rebuild of `bagsShown` runs tainted, the secure ones
  included, which fits "every session" and explains why no change in the bag
  code ever helped. Also: `ManageFramePositions` ends in
  `UpdateContainerFrameAnchors` and is reached through a plain `SetAttribute`,
  so it carries the caller's taint. `Bags.CheckTaint` now adds a second note
  ("bars read before the bag list: ...") naming which bar is visible and which
  of those fields is tainted by whom. Read it from the return channel after
  the next session with a bag toggle.
  Measured the same evening (sessions 483-488): the bar fields are clean, so
  that lead was wrong. The call stack of the first tainted rebuild is a plain
  click on a bag button with only client files in it, and the scan shows
  nothing tainted BEFORE that run -- everything it wrote is tainted, from
  `isUsingCombinedBags` on. So the run reads something tainted that is not a
  field: the list behind `ContainerFrameUtil_EnumerateContainerFrames`, which
  the client builds on the first call and keeps. `Modules/QoL/Junk.lua` made
  that first call at every login (since 2026-10-03, the day before the first
  bank error). FIX BUILT, not confirmed: the junk mark walks the frames by
  name, `check.js` refuses the call.
  Session 490 (35 minutes, first one on the fix): "bag list clean after bag
  toggle", no tainted anchor pass, no error -- the list is the client's own
  again. Still to confirm by the player: a bank tab purchase and a right-click
  item use after a bank visit. `Bags.TraceAnchors` stays as the guard: any
  tainted rebuild is noted with its call stack and a scan of what is tainted.
  The error only comes while the free first bank tab is still unbought; after
  buying it with the buy button in our bank window it stops.
  2026-11-06: cause found in the client source (Camelot BankFrame.lua): the
  frame's OnShow -> SetTab -> PurchaseFirstSlot buys the free tab and writes
  `BankPanel.bankType`, which `GetActiveBankType` in the item click reads.
  The park left that OnShow running. Fix: the frame is retired (scripts nil,
  hidden parent; concepts.md, Bags). Waiting for the in-game check; the
  taint log is now only needed for the party frames.

- 2026-11-05: Blizzard party frames run tainted after a setting change in
  the client's Edit Mode. Bug grabber, session 7: dragging a party frame
  slider (MinimalSlider -> EditModeDialogs OnSettingValueChanged ->
  UpdateSystemSettingFrameHeight -> CompactRaidFrameContainer:ApplyMultipleToFrames
  -> CompactUnitFrame_UpdateAll) is already tainted by us when
  `CompactUnitFrame_UpdateHealthColor` compares the secret bar colour (3x).
  In that tainted run `CompactUnitFrame_CheckNeedsUpdate` sets the OnUpdate
  script, so every later `CompactUnitFrame_UpdateHealPrediction` runs
  tainted too (202x, `maxHealth` compare) until `/reload`. The value we
  wrote that the chain reads is unknown: no code of ours names a compact
  frame, the Edit Mode dialog or `RAID_CLASS_COLORS` (write removed
  2026-08-11). Same next step as F-09: change the slider with
  `/console taintLog 1` and read `Logs/taint.log`.

- 2026-10-09: schwarzer Balken links an der Namensplakette des Ziels, nach dem
  Schrifttest (`/vfdiag fonts`) und den Kopierfenster-Umbauten; nach einem
  Neustart des Clients weg. Ursache unbekannt. Taucht er wieder auf: Maus
  drauf, `/vfdiag mouse`, `/reload`, dann Rückkanal lesen.
- 2026-11-10: Textcursor der Chat-Eingabezeile stand bei einer langen Zeile
  rund ein Fünftel zu weit rechts, der Kanalname war größer als der Text
  (F-57). Vermutete Ursache, im Spiel nicht gemessen: SetFont auf dem Feld
  über dem Schriftobjekt des Clients. Bleibt der Cursor falsch, liegt es
  woanders -- dann `/vfdiag fonts` und die Zeile im Rückkanal ansehen.
- 2026-11-16: „Bilanz“ im Gold-Tooltip zeigte den ganzen Geldbeutel statt
  Verdient minus Ausgegeben (F-66). Ursache: Der Tag begann bei ADDON_LOADED
  mit einem Geldbeutel von 0. Behoben, im Spiel noch zu bestätigen.
- 2026-11-20: Flüsternachrichten aus einem eigenen Reiter waren nach dem
  Relog weg (F-68). Ursache: ein gemeinsamer Verlauf für alle Reiter, nur in
  den ersten zurückgeschrieben. Umgebaut auf einen Verlauf je Reiter, im
  Spiel noch zu bestätigen.
- 2026-11-28: Gruppenrahmen des Spiels werfen `outOfRange`-Fehler „execution
  tainted by VuloForeverUI“ (CompactUnitFrame.lua:1065, bei UNIT_FLAGS, nach
  dem Edit Mode des Spiels). Ursache offen; `Core/TaintTrace.lua` schreibt
  beim ersten verunreinigten Feld Aufrufstapel und Feldliste in den
  Rückkanal (`kind = "taint"`).
