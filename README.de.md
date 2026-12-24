![Fury's Account Sync](docs/images/banner.png)

# Fury's Account Sync

[English](README.md) | **Deutsch** | [Français](README.fr.md) | [Español](README.es.md) | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

*Maschinelle Übersetzung des englischen README. Bei Abweichungen gilt das englische Original. Das Addon zeigt seine Texte in der Sprache deines Spielclients.*

**KI-Hinweis:** Der Code dieses Addons wurde mit Hilfe eines KI-Programmierassistenten (Claude von Anthropic) nach meinen Entwürfen und Anweisungen geschrieben. Ich teste jede Version im Spiel mit meinen eigenen Accounts, bevor sie erscheint, und ich pflege sie. Bitte melde jedes Problem in den Kommentaren.

<!-- md-only -->
**Richte einen Account ein. Deine anderen kopieren ihn.**
<!-- /md-only -->

Du hast mehr als einen Account auf diesem PC? Jeden davon gleich einzurichten dauert ewig. Account Sync erledigt das für dich. Du richtest einen Account so ein, wie du ihn magst. Deine anderen Accounts kopieren ihn: Spieleinstellungen, Tastenbelegung, Chat-Aussehen, Addon-Einstellungen und wo deine Fenster sitzen. Du wählst aus, was. Auf keinem Account ändert sich etwas, bis du es dort sagst.

## Was du brauchst

Du brauchst zwei kleine Bibliotheken. Sie sind kostenlos, und ohne sie lädt das Addon nicht. Suche in Minion nach jeder einzelnen und installiere sie.

- [LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu.html) (Version 43 oder neuer). Sie erstellt die Einstellungsseite.
- [LibFury](https://www.esoui.com/downloads/info5161-LibFury.html) (2026.12.21.07 oder neuer). Sie enthält den Look, die Pop-ups und Einstellungsfenster, die alle Fury-Addons teilen.

Das Addon ist für Tastatur und Maus gemacht. Für den Gamepad-Modus ist es weder gebaut noch getestet.

## Deine ersten zehn Minuten

1. Installiere das Addon und die zwei Bibliotheken auf diesem PC. Jeder Account auf diesem PC nutzt denselben Addon-Ordner, also machst du das nur einmal.
2. Logge dich auf deinem **Hauptaccount** ein: dem, dem die anderen gleichen sollen.
3. Gib `/fas` ein und drücke Enter. Das Fenster öffnet sich, und beim ersten Mal öffnet sich auch die Anleitung **Hier starten**. Folge ihr.
4. Drücke **Diesen Account zum Hauptaccount machen**, dann **Schnappschuss erstellen**. Ein Schnappschuss ist eine gespeicherte Kopie des Setups des Hauptaccounts.
5. Logge dich aus. Logge dich auf einem anderen Account ein und gib `/fas` ein. Das Fenster listet genau auf, was sich ändern würde (**Änderungen zeigen** berechnet die Liste neu). Noch hat sich nichts geändert.
6. Zufrieden mit der Liste? Drücke **Auf Charakter anwenden**.

Das ist alles. Damit spätere Änderungen von selbst folgen, klicke auf diesem Account auf **Beim Login**, bis dort **Nachfragen** oder **Automatisch** steht.

## Die Anleitung Hier starten

Hier starten ist eine kurze Tour, die dich Schritt für Schritt durch das Addon führt. Jeder Schritt hat eine Idee und ein paar Zeilen zum Lesen. Die meisten Schritte haben echte Schalter und Knöpfe, sodass du unterwegs Dinge ausprobieren kannst. Was du in der Anleitung einstellst, ist wirklich eingestellt.

- Sie öffnet sich von selbst, wenn du das `/fas`-Fenster zum ersten Mal öffnest.
- Du kannst jederzeit **Zurück**, **Weiter** oder **Überspringen** wählen.
- Auf keinem Account ändert sich etwas, bis du es dort sagst. Der automatische Schnappschuss ist als guter erster Versuch mit **(empfohlen)** markiert; er bleibt aus, bis du ihn anklickst. Zu Beginn sind nur die Dinge angekreuzt, die sich sicher kopieren lassen: die Seiten der Spieleinstellungen, die Tastenbelegung und das Chat-Aussehen.
- Der letzte Schritt sagt dir, was du auf dem Account, auf dem du gerade bist, als Nächstes tun sollst, und listet auf, was zum Kopieren angekreuzt ist und was nicht.
- Noch einmal? Klicke auf **Hier starten** in der Titelleiste des Fensters, oder gib `/fas start` ein.

Die 10 Schritte:

1. **Willkommen bei Fury's Account Sync.** Die ganze Idee in drei Zeilen: ein Hauptaccount, ein Schnappschuss, deine anderen Accounts kopieren ihn.
2. **Wähle deinen Hauptaccount.** Ein Knopf: **Zum Hauptaccount machen**.
3. **Erstelle einen Schnappschuss.** Ein Knopf **Schnappschuss erstellen** und der automatische Schnappschuss (empfohlen).
4. **Was kopiert wird: das Sichere.** Die Einstellungsseiten des Spiels, die Tastenbelegung und das Chat-Aussehen. Kein Neuladen, kein Addon wird angefasst.
5. **Was kopiert wird: mit Vorsicht.** Addon-Einstellungen und Fensterpositionen. Beide starten ohne Häkchen und enden mit einem Neuladen. Der Schritt zeigt, wie viele Addons angekreuzt sind, und hat einen Knopf für das Starter-Set.
6. **Deine anderen Accounts.** Was dort beim Login passiert: aus, nachfragen oder automatisch.
7. **Erst ansehen, dann kopieren.** Öffne das Fenster, lies, was sich ändern würde, und drücke **Auf Charakter anwenden**.
8. **Dasselbe Setup auf allen deinen Charakteren (optional).** Die drei Schalter, mit denen die anderen Charaktere deines Hauptaccounts deinem Hauptcharakter folgen.
9. **Wenn etwas schiefgeht.** Addon-Kopien rückgängig machen und eine Berichtszeile erstellen, gleich dort als Knöpfe.
10. **Alles bereit.** Was als Nächstes zu tun ist, was angekreuzt ist und was nicht.

## So funktioniert es

Jeder Account auf demselben PC teilt die Speicherdatei dieses Addons. Dein Hauptaccount erstellt einen Schnappschuss seines Setups. Deine anderen Accounts kopieren ihn, wenn sie sich einloggen.

- Auf dem Hauptaccount sagt dir das Fenster, wenn sich seit dem letzten Schnappschuss etwas geändert hat, damit du weißt, wann du einen neuen erstellen solltest. Oder schalte **Schnappschuss automatisch erstellen** ein und vergiss es. Es erstellt jedes Mal einen frischen, wenn du dich ausloggst, neu lädst oder die Zone wechselst.
- Auf dem Hauptaccount listet das Fenster außerdem deine anderen Accounts auf und ob sie den neuesten Schnappschuss haben.
- Das Spiel speichert Einstellungen, Tastenbelegung und Chatfarben **pro Charakter**. Deshalb kopiert jeder Charakter einmal. Mit **Automatisch** passiert das von selbst, wenn sich jeder Charakter nach einem neuen Schnappschuss zum ersten Mal einloggt.
- Nach dem Kopieren listet das Fenster auf, was kopiert wurde, und alles, was das Spiel nicht angenommen hat.
- Auf einem anderen Account listet das Fenster genau auf, was **Anwenden** auf dem Charakter ändern würde, auf dem du bist. **Änderungen zeigen** berechnet diese Liste neu. Erst ansehen, dann kopieren.
- Ist der Tarnmodus an (ein Schalter für alle Fury-Addons, in Fury's Command Center), steht bei Accounts, die du verbergen willst, im Fenster „Verborgen“.

**Beim Login** (auf jedem deiner anderen Accounts):

- **Aus:** Nichts passiert von selbst. Öffne `/fas` und drücke Anwenden, wann du willst.
- **Nachfragen:** Beim Login öffnet sich das Fenster, zeigt, was sich ändern würde, und wartet auf dich.
- **Automatisch:** Beim Login kopiert es von selbst, einmal für jeden Charakter.

## Was es kopieren kann

Kreuze in Account Sync-Einstellungen > 3. Was kopiert wird an, was kopiert werden soll.

- **Die Einstellungsseiten des Spiels:** Spielablauf, Kamera, Benutzeroberfläche, Namensanzeigen, Soziales, Kampf und Barrierefreiheit. Jede Seite kann einzeln angekreuzt werden.
- **Tastenbelegung**, einschließlich der Tastenbelegung von Addons. Die Tastenbelegung eines Addons wird kopiert, sobald dieses Addon für den Account eingeschaltet ist.
- **Chat-Aussehen:** Chatfarben, Textgröße im Chat und wie weit das Chatfenster ausblendet.
- **Addon-Einstellungen** (startet aus): die Einstellungen des Hauptaccounts für jedes angekreuzte Addon, das für den Account eingeschaltet ist. Dinge wie Optionen, Farben und Fensterpositionen. Statistiken, Protokolle und gesammelte Daten eines Addons bleiben so, wie jeder Account sie hat. Addons, die nur Daten enthalten (Inventare, Wissen, Gildenverlauf und Ähnliches), werden nie angefasst.
- **Chatfenster, Anzeigen, Questverfolgung und HUD** (startet aus): wo das Chatfenster des Spiels, die Bildraten- und Latenzanzeige und die Questverfolgung sitzen, und die HUD-Fenster, die du im HUD-Editor des Spiels verschoben hast (die Fähigkeitenleiste, Lebensbalken, Verbesserungen, Gruppenrahmen und Ähnliches).

Grafik und Ton werden nicht kopiert, weil alle Accounts auf demselben PC sie schon teilen.

Das Kopieren von Addon-Einstellungen oder Fensterpositionen endet mit einem Neuladen der UI. Dadurch laden die Addons sie. Ein Pop-up fragt vorher. Wenn du Abbrechen drückst, werden sie bei deinem nächsten Neuladen oder Login geladen.

**HarvestMap** wird auch kopiert: welche Markierungen angezeigt werden, die Filter, Größen und Farben. Dafür müssen in HarvestMap auf dem Hauptaccount die "account-wide settings" eingeschaltet sein. Die gesammelten Fundorte werden nicht angefasst.

## Vorsicht mit Addon-Einstellungen

**Das Kopieren von Addon-Einstellungen kann ein Addon kaputt machen.** Manche Addons speichern Dinge, die zu einem Account oder einem Charakter gehören, zusammen mit ihren Einstellungen. Geh also langsam vor:

1. Kreuze in Account Sync-Einstellungen > 4. Welche Addons ein Addon an.
2. Kopiere es und prüfe dann dieses Addon im Spiel.
3. Alles in Ordnung? Kreuze das nächste an.

Zu Beginn ist nur ein kleiner Satz bekannter Addons angekreuzt. **Nur Startsatz ankreuzen** stellt das wieder her. **Alle abwählen** wählt alles ab.

Ein Addon, das nicht auf der Liste steht, wird in Ruhe gelassen. Unter Account Sync-Einstellungen > **Addons, die nicht auf der Liste stehen** kannst du eines über den Namen hinzufügen, unter dem es seine Einstellungen speichert. Dann wird alles kopiert, was es für den ganzen Account speichert, einschließlich Daten, also füge nur Addons hinzu, die Einstellungen enthalten.

**Fury's Guild Toolset** steht auf der Liste (als FuryGMT_SV) und ist von Anfang an angekreuzt. Seine Einstellungen werden kopiert: Schalter, Anzeigen, Nachrichten, Grenzen und Fensterplätze. Jeder Account behält seine eigenen Gildendaten (Verlauf, Verlosungen, Bewerbungen, Bankwarnungen) und seine eigene Wahl für alles, was von selbst handelt: automatisches Degradieren, automatisch gesendete Bestätigungsnachrichten für Verlosungen und Willkommensnachrichten ohne Klick. Fury's andere Addons brauchen keine Kopie: Sie haben schon eine Einstellung für alle Accounts auf dem PC. Nur die Kopie im Spiel macht das; das Windows-Tool lässt Fury's Addons in Ruhe.

## Die Charaktere deines Hauptaccounts

Das Spiel speichert Tastenbelegung, Spieleinstellungen und die Position des Chatfensters für jeden Charakter getrennt. Eine Taste oder Einstellung, die du auf einem Charakter änderst, fehlt also auf deinen anderen. Drei Schalter in Account Sync-Einstellungen > 1. Hauptaccount beheben das auf deinem Hauptaccount. Alle starten aus. Sie helfen auch, wenn du nur einen Account hast: Mach ihn zum Hauptaccount und erstelle zuerst einen Schnappschuss.

- **Gleiche Tastenbelegung auf allen Charakteren dieses Accounts:** Jeder andere Charakter auf dem Hauptaccount übernimmt beim Einloggen die Tastenbelegung des Hauptcharakters, für Spiel und Addons gleichermaßen. Lege deine Tasten auf dem Hauptcharakter fest. `/fas keys` kopiert sie sofort.
- **Gleiche Chat- und Anzeigenpositionen auf allen Charakteren:** Jeder andere Charakter auf dem Hauptaccount übernimmt beim Einloggen Position und Größe des Chatfensters, die Bildraten- und Latenzanzeige und die Questverfolgung des Hauptcharakters. Ein Pop-up fragt, ob die UI neu geladen werden soll, damit sie erscheinen. `/fas windows` kopiert sie sofort.
- **Gleiche Spieleinstellungen auf allen Charakteren dieses Accounts:** Jeder andere Charakter auf dem Hauptaccount übernimmt beim Einloggen die Spieleinstellungen sowie Chatfarben, Textgröße und Ausblenden des Hauptcharakters (zum Beispiel den Beuteverlauf). Es richtet sich nach den Seiten, die unter 3. Was kopiert wird angekreuzt sind. Kein Neuladen nötig. Der Knopf **Einstellungen hierher kopieren** oder `/fas game` kopiert sie sofort.

Der Hauptcharakter ist der, auf dem du zuletzt **Schnappschuss erstellen** gedrückt hast. Automatische Schnappschüsse kommen nur von ihm.

## Wenn etwas schiefgeht

- **Addon-Kopien rückgängig machen** (Account Sync-Einstellungen, oder `/fas undo`) stellt die Addon-Einstellungen und Fensterpositionen wieder her, die dieser Account vor seinem ersten Kopieren hatte. Das funktioniert eine Woche lang nach diesem ersten Kopieren.
- **Ein Addon rückgängig machen:** Gib seinen Namen an derselben Stelle in die Box ein, oder `/fas undo NAME`. Nur dieses Addon wird zurückgesetzt, und es wird abgewählt.
- **Berichtszeile erzeugen** (Account Sync-Einstellungen > Wenn etwas schiefgeht, oder `/fas report`): eine Zeile zum Kopieren und Einfügen in einen Kommentar auf ESOUI, zusammen mit dem, was schiefgegangen ist. Sie enthält keine Account- oder Charakternamen.
- Das **Windows-Tool** kann ebenfalls eine Sicherung wiederherstellen.

## Wenn du schon ein Addon zum Synchronisieren von Einstellungen nutzt

Hast du ein anderes Addon, das Einstellungen zwischen Accounts synchronisiert? Schalte es aus, damit sich die beiden nicht in die Quere kommen.

**Hinweis zur Kompatibilität.** Wenn du ein anderes Addon hast, das Account-Einstellungen synchronisiert, schalte es aus oder schalte seine Synchronisierung aus. So ein Addon stellt nach jedem Login seine eigenen gespeicherten Einstellungen und Tastenbelegungen wieder her. Auf dem Hauptaccount kann das eine Änderung löschen, bevor der Schnappschuss erstellt wird, und dieses Addon warnt dich dort. Auf einem Account, der den Hauptaccount kopiert, macht es die Kopie rückgängig, deshalb kopiert dieses Addon dort nichts, solange es an ist, und sagt das auch.

## Charakter-Builds (ziehen um zu Fury's Armory Toolset)

Charakter-Builds ziehen um zu [Fury's Armory Toolset](https://www.esoui.com/downloads/info5236-FurysArmory.html), das Builds besser kann. Ist Fury's Armory Toolset an, werden deine Builds als geteilte Builds dorthin übernommen, und dieser Teil tritt zurück. Deine hier gespeicherten Builds werden nie geändert.

Ohne Fury's Armory Toolset schalte **Charakter-Builds** in den Account Sync-Einstellungen ein, um in `/fas` einen Bereich für Builds zu bekommen:

- **Build speichern** speichert die vordere und hintere Fähigkeitenleiste, die Championsterne, das Schnellzugriffsrad und die getragene Ausrüstung dieses Charakters unter einem Namen.
- **Build laden** legt einen gespeicherten Build außerhalb des Kampfes auf den Charakter, auf dem du gerade bist. Jeder Account auf diesem PC kann ihn laden.
- Kästchen wählen aus, was geladen wird: Fähigkeitenleisten, Championsterne, Schnellzugriff, Ausrüstung. Ausrüstung startet aus. Sie wird aus dem Inventar des Charakters angelegt. Ein Teil mit demselben Gegenstand, derselben Eigenschaft und derselben Qualität zählt.
- **Als Text zeigen** macht aus einem Build eine Textzeile zum Kopieren mit Strg+C. **Aus Text hinzufügen** fügt einen Build hinzu, der in dieselbe Box eingefügt wurde.
- Alles, was nicht passt, wird übersprungen und aufgelistet: Fertigkeiten einer anderen Klasse, noch nicht freigeschaltete Fertigkeiten, nicht freigeschaltete Championsterne, Gegenstände, die nicht im Inventar sind, Andenken oder Reittiere, die nicht im Besitz sind. Hat der Charakter eine andere Veränderung einer Fertigkeit, wird seine eigene Veränderung eingesetzt. In Fertigkeiten und Championbäume investierte Punkte werden nicht geändert.

## Das Windows-Tool (optional)

Ein separates Windows-Tool kopiert Addon-Einstellungen bei geschlossenem Spiel. Nutze es für Addons, die für einen Account nicht eingeschaltet sind oder nicht auf der Liste dieses Addons stehen, und wenn du zuerst eine vollständige Sicherung willst. Du bekommst es über **Windows-Tools holen** in Account Sync-Einstellungen > Windows-Tools oder über den Link auf der ESOUI-Seite. Es erstellt zuerst eine Sicherung, zeigt genau, was sich ändern wird, kopiert nie Addon-Daten (Inventare, Wissen, Gildenverlauf und Ähnliches) und kann rückgängig machen.

## Es ändert nur, was du ihm sagst

Das Kopieren von Addon-Einstellungen startet aus. Sobald du es einschaltest, kopiert es, wenn du **Anwenden** drückst, oder von selbst beim Login nur auf einem Account, auf dem du **Beim Login** selbst auf **Automatisch** gestellt hast. Es ändert immer nur die gespeicherten Einstellungen anderer Addons, nie ihren Code. Das Windows-Tool tut nichts, solange du es nicht ausführst.

## Einstellungen

Öffne sie mit dem Zahnrad im Fenster, unter Einstellungen > Erweiterungen > Fury's Account Sync oder mit `/fas settings`. Jeder Teil hat seine eigene Box. Klicke auf eine Box, um sie zu öffnen. Die ersten vier stehen in der Reihenfolge, in der du sie einrichtest.

- **1. Hauptaccount:** diesen Account zum Hauptaccount machen, automatischer Schnappschuss, gleiche Tastenbelegung, gleiche Chat- und Anzeigenpositionen und gleiche Spieleinstellungen auf allen Charakteren.
- **2. Dieser Account:** was beim Login passiert, wenn der Hauptaccount einen neueren Schnappschuss hat.
- **3. Was kopiert wird:** Seiten der Spieleinstellungen, Tastenbelegung, Chat-Aussehen, Addon-Einstellungen, Fensterpositionen.
- **4. Welche Addons:** ein Kästchen für jedes Addon, dessen Einstellungen kopiert werden können.
- **Addon-Kopien rückgängig machen**, **Addons, die nicht auf der Liste stehen**, **Charakter-Builds**, **Wenn etwas schiefgeht**, **Windows-Tools**, **Chatnachrichten** und **Design** (Fury-Design oder ESO-Design).

## Befehle

- `/fas` das Fenster öffnen
- `/fas start` die Anleitung Hier starten
- `/fas guide` wie es funktioniert, auf einer Seite
- `/fas snapshot` einen Schnappschuss erstellen (Hauptaccount)
- `/fas apply` den Schnappschuss des Hauptaccounts auf diesen Charakter kopieren
- `/fas keys` auf dem Hauptaccount: diesem Charakter die Tastenbelegung des Hauptcharakters geben
- `/fas windows` auf dem Hauptaccount: diesem Charakter die Positionen von Chatfenster und Anzeigen des Hauptcharakters geben
- `/fas game` auf dem Hauptaccount: diesem Charakter die Spieleinstellungen und das Chat-Aussehen des Hauptcharakters geben
- `/fas undo` die Addon-Einstellungen und Fensterpositionen wiederherstellen, die der Account vor dem Kopieren hatte
- `/fas undo NAME` die Einstellungen eines Addons wiederherstellen und es abwählen
- `/fas report` eine Zeile zum Einfügen in einen Kommentar, wenn etwas schiefgeht
- `/fas settings` oder `/fassettings` die Einstellungen öffnen
- `/fas help` die Befehle auflisten

**Taste:** Drücke Esc, klicke auf **Steuerung**, dann auf **Fury's Account Sync**. Dort kannst du eine Taste zum Öffnen des Fensters festlegen. Sie startet ohne Belegung.

## Optional: Fury's Command Center

Ist [Fury's Command Center](https://www.esoui.com/downloads/info5131.html) installiert, fügt dieses Addon der Leiste des Command Center zwei Kacheln hinzu: Accounts nicht synchron (von Anfang an an) und wann du zuletzt abgeglichen hast.

## Gespeicherte Daten

`SavedVariables\FurysAccountSync.lua`. Eine Datei, die alle Accounts auf diesem PC teilen. Nichts verlässt deinen PC.

## Mehr von Fury

- [Fury's Armory Toolset](https://www.esoui.com/downloads/info5236-FurysArmory.html): Mehr Zusammenstellungen, als das Arsenal Plätze hat: unbegrenzt viele Varianten von Fertigkeiten, Leisten, Attributen, Ausrüstung und Championpunkten, geladen mit einer Schritt-für-Schritt-Checkliste.
- [Fury's Character Toolset](https://www.esoui.com/downloads/info5078.html): Jeder Charakter auf einer Tafel: Fertigkeitslinien, Handwerk, Analyse, tägliche Schriebe, Geldbörse und Ausrüstung.
- [Fury's Command Center](https://www.esoui.com/downloads/info5131.html): eine kleine Leiste mit Live-Zählern aus all deinen Fury-Addons (Bewerbungen, Bankwarnungen, Schriebe, Inventarplatz und mehr) und ein Fenster mit einer Karte für jedes.
- [Fury's Guild Toolset](https://www.esoui.com/downloads/info5063.html): Ein Werkzeugkasten für Offiziere: Bankwarnungen, Mitglieder- und Inaktivitätsberichte, Händler-Wochensummen, Verlosungen, Event-Anmeldungen und Anwerbung.
- [Fury's Inventory Toolset](https://www.esoui.com/downloads/info5099.html): Jeder Gegenstand, den du besitzt, in einer Liste, über alle Charaktere, die Bank und deine Häuser, mit Export nach Excel.
- [Fury's Quality of Life](https://www.esoui.com/downloads/info5115.html): Kleine Annehmlichkeiten für jeden Tag: Alles auswählen beim Verwerten, ein Anbiss-Alarm beim Angeln mit dem richtigen Köder, ein Warteschlangen-Alarm und eine Sperre für alles, was du trägst.
- [Fury's Tank Toolset](https://www.esoui.com/downloads/info5134-FurysTankTools.html): Für Tanks: eine Warnung, wenn dein Ziel nicht verspottet ist, eine Spott-Liste mit Timern, ein Messgerät, eine Seite mit deiner Schadensminderung gegen die Obergrenzen und eine vollständige Auswertung jedes Kampfes, die du speichern kannst.

Alle kostenlos auf ESOUI und in Minion.

## Lizenz

Lizenz: kostenlos zu nutzen und zu teilen für nichtkommerzielle Zwecke unter der [PolyForm Noncommercial License 1.0.0](LICENSE). Verkauf oder jede andere kommerzielle Nutzung braucht eine eigene Lizenz von mir: Eröffne hier auf GitHub ein Issue oder schick mir eine private Nachricht auf ESOUI.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
