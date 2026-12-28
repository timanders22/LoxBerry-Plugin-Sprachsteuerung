# LoxBerry-Plugin: Sprachsteuerung lokal

Version 0.12.29

Eine **vollständig lokale Sprachsteuerung für Loxone**. Mikrofone verschiedener
Hersteller, Spracherkennung, Deutung und gesprochene Antwort — alles auf dem
LoxBerry. Kein Konto, kein Anbieter, kein Home Assistant, kein Node-RED.

> **Weiterhin 0.x — ungeprüft an echter Hardware.** Gebaut ohne Mikrofon;
> geprüft wurde die ganze Kette gegen Attrappen, die das **Originalpaket** des
> Wyoming-Protokolls benutzen. Was Raumakustik, Nachhall und Nebengeräusche
> daraus machen, entscheidet sich erst bei Ihnen.

---

## Neu in 0.12.29

- **Meldung „Von 2 Sprachdiensten antworten nur 0“ berichtigt:** Sie kam täglich und nach jeder Aktualisierung auch dann, wenn noch gar kein Mikrofon eingetragen war. Jetzt meldet das Plugin stumme Sprachdienste wie der Healthcheck nur mit eingetragenem Mikrofon und erst, wenn sie fünf Minuten am Stück fehlen. Ein Neustart des LoxBerry löst damit keine Meldung mehr aus.
- Ein Mikrofon gilt ebenso erst nach fünf Minuten ohne Verbindung als ausgefallen. Bisher reichten drei Versuche in rund 15 Sekunden, etwa während das WLAN nach einem Stromausfall noch anläuft.
- Einzelne Abrisse, nach denen ein Mikrofon gleich wieder verbunden ist, werden nicht mehr über Tage zusammengezählt und lösen keine Meldung mehr aus. War ein Mikrofon nach einem gemeldeten Ausfall wenigstens fünf Minuten wieder verbunden und fällt es später erneut aus, wird auch dieser Ausfall gemeldet. Für die Sprachdienste gilt dasselbe.
- **ESPHome-Mikrofone:** Fällt ein ESPHome-Mikrofon länger als fünf Minuten aus, kommt jetzt dieselbe Meldung wie bei den Wyoming-Mikrofonen, im Benachrichtigungsbereich und, wenn eingeschaltet, über SignalBot. Bisher nannte es nur der Healthcheck. Fehlt das Paket `aioesphomeapi`, wird das ebenso gemeldet; nach dem Nachinstallieren verbindet sich das Mikrofon ohne Neustart des Dienstes.
- Fällt ein Mikrofon aus oder antworten die Sprachdienste nicht, kommt je Ausfall genau eine Meldung, gleich wie lange er dauert; bisher kam sie bei den Sprachdiensten täglich neu. Das gilt auch über Neustart und Aktualisierung hinweg und auch, wenn die Speicherkarte voll oder schreibgeschützt ist. Wer den Dienst im Plugin anhält und wieder startet, bekommt einen Ausfall, der noch besteht, noch einmal gemeldet. Dasselbe gilt für ein ausgefallenes Mikrofon, das umbenannt wird oder eine andere Adresse bekommt. Andere Fehler meldet das Plugin höchstens einmal am Tag.
- **Ansagen und SignalBot:** Tritt dieselbe Störung bald nach ihrem Ende wieder ein und hält an, kommt die zweite Meldung, sobald die eingestellte Sperre („Dieselbe Meldung frühestens wieder nach“) vorbei ist; bisher blieb sie aus. Ist der MQTT-Broker gerade nicht erreichbar, geht die Meldung an SignalBot hinaus, sobald er wieder da ist; bisher ging sie verloren.
- **Zwei Mikrofone mit demselben Namen:** Fallen beide aus, wird jetzt jedes gemeldet; bisher kam nur eine Meldung für beide.
- Gleiche Namen vermischen außerdem Raum, Zone und Zustand der Mikrofone, auch in Loxone. Einen neuen Namen, den schon ein anderes Mikrofon trägt, nimmt das Plugin wie bisher nicht an; das gilt jetzt auch, wenn sich beide nur durch Leer- oder Sonderzeichen unterscheiden, etwa „Bad 1“ und „Bad_1“. Stehen gleiche Namen schon in der Konfiguration oder in einer Sicherung, lässt sich die Liste jetzt trotzdem speichern und zurückspielen, und der Reiter *Mikrofone* weist auf die gleichen Namen hin.
- **Healthcheck bei voller oder gesperrter Speicherkarte:** Lassen sich Daten- oder Konfigurationsordner des Plugins nicht beschreiben, nennt der Healthcheck das jetzt als Warnung.
- **LoxBerry-Benachrichtigung geht nicht mehr verloren:** Nimmt der Webserver des LoxBerry sie gerade nicht an, etwa kurz nach einem Stromausfall, versucht es das Plugin eine Stunde lang erneut, auch nach einem Neustart. Ist die Störung inzwischen vorbei, kommt keine verspätete Meldung mehr.

## Neu in 0.12.28

- **Neu – Zustand im Healthcheck des LoxBerry:** Das Plugin meldet dem LoxBerry selbst, ob es arbeitet. Geprüft wird: ob der Dienst läuft und Lebenszeichen gibt, ob Spracherkennung und Sprachausgabe erreichbar und die eingetragenen Mikrofone verbunden sind, ob Satzmuster und Ziele vorhanden sind, ob die letzte zusätzliche Ansage gelang und ob die Haken im MQTT-Gateway V2 gesetzt sind. Zu sehen ist das in LoxBerry unter *Healthcheck*.
- Fehlt in der `general.json` die Angabe, ob das MQTT-Gateway von selbst startet (LoxBerry 3.0), gilt es jetzt wie bei LoxBerry selbst als eingeschaltet. Bisher meldete das Plugin dort zu Unrecht, das Gateway sei aus.
- Lässt sich der Dienst nicht starten, meldet der Healthcheck das als Fehler und nicht als „angehalten“.
- Geht die Datei mit den Sätzen und Zielen verloren, meldet der Healthcheck das als Fehler und nennt die Abhilfe: Das Öffnen der Plugin-Seite holt sie aus der Zweitschrift zurück.
- Während einer Aktualisierung fassen „Starten“ und „Neu starten“ den Dienst nicht an und sagen es. Die Installation startet ihn am Ende selbst, wenn er vorher lief; „Anhalten“ wirkt weiterhin und gilt auch danach.
- Wird eine abgebrochene Aktualisierung wiederholt, etwa nach einem Stromausfall, kommen Einstellungen und Daten auf den Stand davor zurück.
- Springt die Uhr des LoxBerry während einer Aktualisierung zurück, ruht der Hintergrundlauf trotzdem bis zu ihrem Ende. Bisher konnte er mitten in der Aktualisierung anlaufen.

## Neu in 0.12.27

- **Berichtigt – Einstellungen zurückspielen mit Wyoming-Mikrofonen:** Eine Sicherung mit einem Mikrofon der Bauart Wyoming wurde als unvollständig abgewiesen, weil ein Schlüssel verlangt wurde, den nur ESPHome-Mikrofone haben. Sie wird jetzt angenommen; bei ESPHome bleibt der Schlüssel Pflicht.
- Die beiden Knöpfe im Reiter *Sätze* heißen jetzt „Einstellungen sichern“ und „Einstellungen zurückspielen“ wie in den übrigen Plugins; sie tun dasselbe wie bisher.
- **Reiter „Schaubild“:** Er zeigt den Weg der letzten acht Sätze als Karten – gehört, verstanden, Ziel, Ergebnis, Antwort –, die letzten 24 Stunden je Mikrofon als Zeitleiste und den Zustand von Dienst, Ansagen und Mikrofonen. Alles kommt aus dem vorhandenen Verlauf; es wird nichts zusätzlich gespeichert oder abgefragt. Die Ansagen lassen sich dort stilllegen; ab Werk ist nur das Ansehen und Probieren an, gesendet wird erst mit dem Haken im Reiter.
- **Berichtigt – vorgemerkte Befehle:** Lässt sich ein fälliger vorgemerkter Befehl nicht aus dem Ordner entfernen, wird er nicht mehr ausgeführt, sondern im Protokoll gemeldet. Bisher wäre er immer wieder ausgeführt worden.
- Das Entfernungsskript und das Dienstskript erkennen das LoxBerry-Verzeichnis nur noch an, wenn darin `config/system/general.json` liegt.
- **Neu – Zertifikat des Miniservers:** Für Adressen mit `ms://` und für den Loxone-Import prüft das Plugin jetzt das Zertifikat des Miniservers, wenn LoxBerry ihn mit https führt: anerkannte Stelle und Loxone-Name des Miniservers. Lässt es sich nicht prüfen, verbindet das Plugin wie bisher und meldet es im Protokoll und im Reiter *Test*. Wer das nicht will, setzt unter *Einstellungen* den Haken „Nur mit geprüftem Zertifikat mit dem Miniserver verbinden“ (ab Werk aus); dann verbindet das Plugin in diesem Fall nicht.
- Beschriftungen sind mit ihrem Eingabefeld verbunden: Ein Klick auf den Text setzt den Cursor in das Feld, und ein Vorleseprogramm nennt es.
- Kommt ein Eingabewert als Liste statt als Text, antwortet das Plugin mit „400“ und einer Erklärung statt mit einer PHP-Meldung.
- Reiter *Test*: Ist ein Eintrag der Sprachausgabe ungültig, nennt die Prüfzeile ihn samt Grund. Bisher stand dort nur, dass die Ansage aus ist.

## Neu in 0.12.26

- Gemeinsames Sprachmodul 1.5.1 (Beitrag von Liver64, AWM-Abfuhr PR #4): Ist das Plugin Sonos4Lox auf demselben LoxBerry installiert und sind dort Zonen eingerichtet, wird die Sonos-Zone (Sprachausgabe und weitere Ausgabeziele) aus einer Liste gewählt statt von Hand eingetippt. Ohne Sonos4Lox bleibt das Eingabefeld. Ein gespeicherter Zonenname, den Sonos4Lox nicht mehr kennt, bleibt erhalten und wählbar.
- In der Oberfläche fehlte an einzelnen Stellen das Leerzeichen zwischen zwei Angaben, weil PHP den Zeilenumbruch hinter `?>` verschluckt (etwa „Zustandaus“ statt „Zustand aus“); berichtigt.

## Neu in 0.12.25

- **Themen-Präfix auf einem gemeinsamen Bereich (Entscheidung des Hausherrn 23.11.2026 „Nur gemeinsame Bereiche“):** Ein MQTT-Präfix, das einer der gemeinsamen Bereiche unter `haus/` ist oder darin beginnt (`haus/<bereich>` bzw. `haus/<bereich>/…` für abfahrt, abfuhr, alarm, ansage, anwesenheit, energie, fahrzeug, kalender, klima, pv, raumklima, sonne, speicher, strompreis, szene, tag, tuer, usv, wetter), weisen Speichern im Reiter *MQTT* und das Zurückspielen einer Sicherung jetzt mit Namen ab: Dort liefern die Plugins einander Zustände ohne eigenes Präfix. `haus` allein und andere Präfixe unter `haus/` (etwa `haus/fenster`) bleiben erlaubt; Groß und Klein zählen wie bei MQTT. Ist ein solches Präfix schon gespeichert, ändert sich am Betrieb nichts – das Plugin sendet weiter darunter, nennt es einmal im Protokoll, und der Reiter *Test* zeigt die Zeile „Liegt das Themen-Präfix außerhalb der gemeinsamen Bereiche unter haus/?“ rot. Liste und Texte kommen aus dem gemeinsamen Modul `haus_bereiche.php` bzw. `haus_bereiche.py` im Dienst.
- **Gespeicherte Einstellungen, die beim Laden nicht gelten (Entscheidung des Hausherrn 23./24.11.2026, Regeln/05 „Lade-Beanstandungen“):** Trägt die Konfigurationsdatei einen ungültigen Wert (von Hand bearbeitet oder aus einer alten Fassung), arbeitet das Plugin weiter mit einem gültigen, sagt es aber jetzt. Ein gelber Kasten über den Reitern nennt jetzt jedes Feld mit gespeichertem und verwendetem Wert, die Selbstprüfung im Reiter *Test* zeigt die Zeile „Gelten die gespeicherten Einstellungen beim Laden so, wie sie gespeichert sind?“ rot, und das Protokoll nennt die Namen einmal je Änderung. Bis 0.12.24 geschah das still – ein Sprechtoken falscher Form wurde geleert, das MQTT-Präfix um Zeichen gekürzt. Speichern behält bei einem genannten Feld, das Sie nicht ändern, den gespeicherten Wert, und die angezeigten Werte übernimmt nur der Knopf „Angezeigte Werte übernehmen“ mit gesetztem Haken. Token und Zugangsdaten erscheinen in keiner Meldung mit ihrem Wert, das Protokoll nennt keinen Wert. Gemeinsames Sicherungsmodul 1.3.0.
- **Statusmeldungen an SignalBot (Entscheidung des Hausherrn 24.11.2026), ab Werk aus:** Im Reiter Einstellungen, Formular Ansagen, gibt es den Block „Meldungen an SignalBot“. Eingeschaltet geht jede Störung, die der Dienst in den Benachrichtigungsbereich des LoxBerry schreibt, zusätzlich unter `haus/meldung/sprachsteuerung` an das Plugin SignalBot (Dienst → Brücke `sp_ansage.php` → gemeinsames Modul `meldung.php`), je Störung abwählbar: zu wenige Sprachdienste, Spracherkennung, Sprachausgabe, Wortwecker, Sprachmodell, Mikrofon, Container, Ansage, Miniserver-Aufruf, Konfiguration. Wie die Benachrichtigung höchstens einmal je Störung und Tag (Container: je Stunde); dazu die Sperrzeit des Blocks (ab Werk 60 Minuten) und höchstens 10 Meldungen je Stunde. Eine Meldung „wieder in Ordnung“ gibt es hier nicht. Nötig ist SignalBot ab 0.9.44 mit „Meldungen unter haus/meldung annehmen“; der Knopf „Testmeldung senden“ prüft den Weg.
- **Dienst und Oberfläche lesen die Einstellungen gleich (Entscheidung des Hausherrn 24.11.2026):** Oberfläche und Sprachdienst bereinigen gespeicherte Einstellungen jetzt nach denselben Regeln. Ein Schalter gilt auf beiden Seiten nur bei „1“, „true“, „yes“ oder „on“ als an – bisher galt zum Beispiel die Ruhezeit mit dem Wert „0“ im Dienst als eingeschaltet, in der Oberfläche als aus, und vier Schalter wurden in der Oberfläche gar nicht bereinigt. Eine Ruhezeit wie „25:00“ gilt auf beiden Seiten als ungültig, es gilt dann die Vorgabe. Die Textfelder der Sprachausgabe werden auf beiden Seiten gleich gelesen; das Sprachkürzel hat höchstens fünf Buchstaben. Wer seine Einstellungen über das Formular gespeichert hat, merkt keine Änderung.

## Neu in 0.12.24

- Gemeinsames Sprachmodul auf 1.5.0 nachgezogen (Einheitlichkeit aller Linien, Entscheidung des Hausherrn 22.11.2026: Nachtruhe an Nicht-Schultagen). Die Linie trägt die Abschrift, spricht aber nicht nach den Regeln des Moduls. An ihrem Verhalten ändert sich deshalb nichts.

## Neu in 0.12.23

- **Geändert – keine fest eingetragene Fassungsnummer mehr (Entscheidung des Hausherrn 22.11.2026):** Beim Abruf der Strukturdatei vom Miniserver die Kennung beim Abruf (`User-Agent`) nennt jetzt die installierte Fassung aus demselben gemeinsamen Stück wie die Kopfzeile (`fassung.php`); ist keine Fassung feststellbar, steht dort nur der Name. Bis 0.12.22 stand dort fest die gekürzte Nummer 0.12. Dafür liegt die Abschrift `fassung.php` jetzt auch in `webfrontend/html/`.
- **Berichtigt – unverändertes Speichern legt keinen Stand der Satzdatei mehr an:** Vor dem Speichern der Ziele und Sätze behält das Plugin die letzten fünf Stände der Satzdatei. Bis 0.12.22 entstand bei jedem Speichern ein Stand, auch wenn sich nichts geändert hatte; fünf solche Speichervorgänge verdrängten den letzten echten Vorstand aus dem Verlauf. Jetzt entsteht ein Stand nur, wenn sich der Inhalt ändert, und keiner, wenn der bisherige Inhalt schon als jüngster Stand daliegt. Gemessen auf dem Arbeitsrechner (PHP 7.4 und 8.4); am Gerät nicht gemessen.

## Neu in 0.12.22

- Die Kopfzeile zeigt jetzt die installierte Fassung in derselben Form wie alle Plugins (bisher über eine eigene Fassungsfunktion, die LoxBerry ohne Ordnernamen fragte).

## Neu in 0.12.21

- **Behoben – Takt lief während des Updates:** Während einer Aktualisierung ruht jetzt der Minutentakt, bevor irgendetwas angelegt wird. Bis 0.12.20 lief er in der Lücke zwischen dem Löschen der alten Fassung und `postinstall.sh` und legte im Datenordner `../sprachsteuerung.startsperre`, `befehle/` neu an. Ist die Marke eine Stunde oder älter, liegt sie in der Zukunft oder enthält sie keine Unixzeit, gilt sie nicht, damit eine abgebrochene Aktualisierung den Takt nicht dauerhaft stilllegt. Alle Plugins dieser Reihe fragen die Marke mit demselben Block ab. Es wirkt schon beim Update auf diese Fassung, denn der Installer legt die Takte der neuen Fassung vor der Lücke an, und das `preupgrade.sh` der neuen Fassung legt die Marke an. Gemessen in einer Nachstellung des Update-Ablaufs auf dem Arbeitsrechner (WSL); am Gerät nicht gemessen.
- **Geändert – Befehlsbrücke 1.0.3:** Während einer Aktualisierung legen Wächter und Start der Befehlsbrücke nichts mehr an. Bis 1.0.2 entstanden in der Lücke `befehle/`, die Optionsdateien und die Sperrdatei, bevor die Marke den Start abwies. Gemessen in einer Nachstellung auf dem Arbeitsrechner (WSL); am Gerät nicht gemessen.
- **Gemeinsames Sprachmodul 1.4.4:** Das Modul bringt einen gemeinsamen Weg mit, die Einstellungen der Sprachausgabe in der Konfiguration zu prüfen: unbekannte Einträge verwerfen, jeden ungültigen Eintrag einzeln nennen und alles mit denselben Sätzen melden. Dieses Plugin ruft diesen Weg nicht auf; an seinem Verhalten ändert sich dadurch nichts. Gemessen auf dem Arbeitsrechner: Abschrift byte-gleich mit der Stammfassung 1.4.4, die Sprachdateien führen keinen Abschnitt [ANSAGE] und bleiben unberührt, Syntax unter PHP 7.4 und 8.4; am Gerät nicht gemessen.

## Neu in 0.12.20

- **Einstellungen sichern und zurückspielen mit dem gemeinsamen Sicherungsmodul 1.2.11 statt 1.2.9:** Neu in 1.2.10 ist, dass ein leerer Wert auch in einem Teil der Sicherung, der nur aus einem einzelnen Wert besteht (etwa einem Zugangsschlüssel in einer eigenen Datei), einen gesetzten Wert nicht mehr überschreibt; er bleibt stehen und wird in der Meldung genannt. Dieses Plugin führt keinen solchen Teil; an seinem Verhalten ändert sich dadurch nichts. Gemessen mit dem Prüfstand auf dem Arbeitsrechner unter PHP 7.4 und 8.4 (4 Vorfassungen zurückgespielt). Am Gerät nicht gemessen.
- **Sicherungsmodul 1.2.11:** Wandelt ein Plugin beim Zurückspielen eine Sicherung aus einer Textdatei um, sagt die Meldung das jetzt mit einem gemeinsamen Satz, und Mängel darin werden in allen Plugins mit denselben Bezeichnungen genannt. Dieses Plugin wandelt keine Textdateien um; an seinem Verhalten ändert sich dadurch nichts. Gemessen mit dem Prüfstand auf dem Arbeitsrechner unter PHP 7.4 und 8.4. Am Gerät nicht gemessen.

## Neu in 0.12.19

- **Verhalten geändert – widersprüchliche Token werden abgewiesen:** Der Endpunkt nimmt das Token weiter im Kopf `X-Token`, als POST-Feld `token` oder als `?token=` an. Steht es mehrfach in einer Anfrage und unterscheiden sich die Angaben, antwortet er jetzt mit HTTP 403 und `FEHLER;OK=0;GRUND=TOKEN_WIDERSPRUCH` (beim Selbsttest `SELFTEST;OK=0;ERR=TOKEN_WIDERSPRUCH`), auch wenn eine der Angaben stimmt. Bis 0.12.18 galt still die erste vorhandene (Kopf vor POST-Feld vor Adresse), die übrigen wurden nicht angesehen.
  - Eine leere Angabe zählt mit: eine leere Kopfzeile `X-Token:` neben einem richtigen `?token=` wird abgewiesen; bis 0.12.18 wurde die leere Kopfzeile übergangen.
  - `?token[]=…` als Liste wird jetzt mit HTTP 400 (`GRUND=PARAMETER`) abgewiesen, auch wenn daneben eine richtige Kopfzeile steht; bis 0.12.18 wurde die Adresse dann gar nicht angesehen.
  - Ein Aufruf mit nur einer Angabe oder mit gleichen Angaben verhält sich wie bisher. Loxone sendet nur `?token=` und ist nicht betroffen.
  - Dieselbe Regel gilt für das Stromkennwort der ACTi Kamera (seit 1.9.43). Reiter *Einbindung* (Prüftabelle) und Hilfe nennen den neuen Fall.
- **Gemeinsames Sicherungsmodul 1.2.9 statt 1.2.7:** Die Neuerungen von 1.2.8 und 1.2.9 betreffen Pflichtangaben in Blöcken und Übergangsregeln, die dieses Plugin nicht verwendet; für Einstellungen sichern und zurückspielen ändert sich nichts. Gemessen mit allen Vorfassungen unter PHP 7.4 und 8.4.

## Neu in 0.12.18

- **„Sicherung herunterladen“ und „Sicherung einspielen“ laufen über das gemeinsame Sicherungsmodul** (Fassung 1.2.7), wie in den übrigen Plugins dieses Autors. Was sich ändert:
  - **Haken vor dem Einspielen:** Der Knopf *Sicherung einspielen* im Reiter *Sätze* wirkt nur, wenn der Haken „Ja, die geltenden Einstellungen durch die Sicherung ersetzen“ unmittelbar davor gesetzt ist. Ohne Haken wird die Datei nicht gelesen und nichts geändert; die Meldung sagt es.
  - **Neue Form der Datei:** Der Kopf trägt `_hinweis`, `_plugin` = `LoxBerry-Plugin-Sprachsteuerung`, `_fassung` (die Fassung des Plugins) und `_stand`; die Einstellungen stehen oben in der Datei statt unter `config`, daneben wie bisher die Satzdatei unter `saetze`. Inhalt wie bisher: alle Einstellungen samt Aktionstoken, Miniserver-Adresse und den Schlüsseln der ESPHome-Mikrofone; die Sprechtoken für Alexa-NG und Chromecast 4 Lox NG stehen nie darin. Die Datei bitte wie ein Kennwort behandeln. Eine Datei eines anderen Plugins wird als Ganzes abgewiesen.
  - **Ohne Satzdatei** (Entscheidung des Hausherrn vom 16.11.2026): Gibt es weder die Satzdatei noch ihre Zweitschrift, trägt die Sicherung eine leere Satzdatei (`{"regeln": [], "ziele": {}}`, wie sie die Installation anlegt); beim Einspielen entsteht dann eine leere Satzdatei. Bis 0.12.17 stand dort `[]`, und das Einspielen wies die eigene Sicherung ab.
  - **Ältere Sicherungen werden angenommen:** Eine Sicherung aus 0.10.0 bis 0.12.17 (Kopf `art`, `fassung`, `erzeugt`, `hinweis`) erkennt das Plugin und spielt sie ein; die Meldung sagt „ältere Sicherung erkannt“. Gemessen mit den Sicherungen aller 39 Fassungen 0.10.0 bis 0.12.18: vorher und nachher 39 angenommen. Einstellungen, die die Fassung der Datei noch nicht kannte, behalten ihren geltenden Wert, und die Meldung nennt sie. Im Block der Sprachausgabe galt das bisher nur für SonoX (Raum, Lautstärke, Sprache); die übrigen später hinzugekommenen Felder (Chromecast-Präfix und -Ziel, Alexa- und Google-Gerät samt Lautstärke, Sonos-Zone und -Lautstärke) fielen bisher still auf die Werkseinstellung.
  - **Unbekannte Einstellung in der Datei:** wird wie bisher nicht übernommen und mit Namen genannt; der Rest wird eingespielt.
  - **Unbekannte Einstellung in der geltenden Konfiguration** (etwa von Hand eingetragen): fällt beim Einspielen weg und wird mit Namen genannt, nie mit Wert. Bisher blieb sie stehen, ohne genannt zu werden.
  - **Leerer Wert in der Datei:** überschreibt keine bestehende Einstellung; sie bleibt und wird genannt. Bisher galt das nur für Aktionstoken, Miniserver-Adresse und Mikrofon-Schlüssel.
  - **Aktionstoken in einer Sicherung der ersten Form:** Trägt eine solche Datei ein Aktionstoken (etwa von Hand eingetragen), wird es jetzt übernommen, wie jede andere Einstellung. Bisher blieb dann das geltende Token.
  - **Ein Block der Sprachausgabe, der kein Block ist,** wird abgewiesen; bisher galt dann still der geltende.
  - **Beanstandungen** nennen jetzt den Namen der Einstellung vor dem Text des Formulars, alle in einer Meldung.
  - **Wie bisher:** dieselben Regeln wie im Formular; eine Datei mit Sprechtoken wird abgewiesen, die eingetragenen bleiben; eine Sicherung ab 0.12.17 muss Aktionstoken, Miniserver-Adresse und je Mikrofon den Schlüssel tragen; ein leer gesicherter Mikrofon-Schlüssel lässt den hier eingetragenen desselben Mikrofons stehen; weicht das Aktionstoken der Sicherung ab, warnt die Meldung vor HTTP 403 im Miniserver; die Satzdatei braucht `regeln` und `ziele`, wird ohne Steuerzeichen gespeichert, und ihr Stand vor dem Einspielen bleibt unter den früheren Ständen; ist ein Wert unzulässig, ändert sich nichts, auch nicht an der Satzdatei; höchstens 2 MB.
  - **Zurück auf eine ältere Fassung:** Eine mit 0.12.18 erstellte Sicherung lässt sich in 0.12.17 und älter nicht einspielen.
- **Konfiguration vervollständigen:** Nach dem Speichern eines Formulars und beim Start des Dienstes nennt die Protokollzeile jetzt auch Einstellungen, die das Plugin nicht kennt, mit Namen und ohne Wert; sie bleiben stehen (Entscheidung des Hausherrn vom 15.11.2026). Zwei neue Prüfzeilen im Reiter *Test* messen das an Probedateien im temporären Ordner, nicht an der echten Konfiguration; der Dienst hat dafür den Aufruf `--vervollstaendigen-probe`.
- **Update:** Ein Update trägt jetzt den ganzen Datenordner über die Installation (gemeinsamer Baustein `upgrade_daten.sh` 1.1.0). Bisher gingen dabei unter anderem die früheren Stände der Satzdatei (`saetze_staende/`), vorgemerkte Befehle (`timer/`), `loxone.json` und das Formulargeheimnis verloren; jetzt bleiben sie erhalten. Ausgenommen sind die Warteschlange und die Brückendateien in `befehle/` samt dem Kennwort des Brokers sowie `antworten/`, die nach dem Update neu entstehen, und die Modelle, die wie bisher ohne Kopie umziehen. Scheitert das Sichern, bricht das Update ab, und die bisherige Fassung bleibt mit Modellen und Python-Umgebung lauffähig installiert.
- **Dokumentation:** `plugin.cfg` nennt die Adresse des Repositorys; LoxBerry zeigt sie bei der Installation als Knopf „Dokumentation“.
- Gemessen auf dem Arbeitsrechner (Prüfstand für Sichern und Einspielen unter PHP 7.4 und 8.4, nachgestellte Aktualisierung in WSL); am Gerät nicht gemessen.

## Neu in 0.12.17

- **Die Sicherung trägt jetzt die Zugangsdaten** (Entscheidung des Hausherrn vom 12.11.2026): „Sicherung herunterladen“ im Reiter *Sätze* schreibt das Aktionstoken, die Miniserver-Adresse samt einer Anmeldung darin und die Schlüssel der ESPHome-Mikrofone mit in die Datei. Bis 0.12.16 blieben alle drei draußen; nach einem Umzug auf einen zweiten LoxBerry bekam dann jede Adresse im Miniserver HTTP 403, und die Mikrofone mussten neu eingerichtet werden. Die Datei ist damit wie ein Kennwort zu behandeln. Die Sprechtoken für Alexa-NG und Chromecast 4 Lox NG stehen weiterhin nicht darin.
- **Zurückspielen:** Eine Sicherung ab 0.12.17 (Sicherungsfassung 2) muss alle drei tragen. Fehlt eines, oder hat das Token keine zulässige Form (16 bis 64 Zeichen aus Buchstaben, Ziffern, `_`, `.` und `-`; unter 16 Zeichen nimmt der Endpunkt kein Token an), wird die Datei als Ganzes abgewiesen und nichts geändert; die Meldung nennt die Namen, nie die Werte. Weicht das Token der Sicherung vom bisherigen ab, sagt die Meldung das: Adressen im Miniserver mit dem bisherigen Token bekommen dann HTTP 403. Beim Zurückspielen wird kein Token neu erzeugt.
- **Ein leerer Wert überschreibt keinen bestehenden** (Entscheidung des Hausherrn vom 12.11.2026): Trägt die Sicherung das Aktionstoken, die Miniserver-Adresse oder den Schlüssel eines Mikrofons leer, heißt das „nicht gesichert“. Ein hier eingetragener Wert bleibt dann stehen, und die Erfolgsmeldung nennt ihn beim Namen, etwa „Die Miniserver-Adresse blieb, die Sicherung trug sie leer“ oder das Mikrofon mit seinem Namen; den Wert nennt sie nie. Ist er hier ebenfalls leer, bleibt er leer, ohne Meldung. Geleert wird ein Wert nur im Formular.
- **Unbekannte Einstellungen werden nicht übernommen** (Entscheidung des Hausherrn vom 12.11.2026): Trägt eine Sicherung dieses Plugins Einstellungen, die diese Fassung nicht kennt (nicht in `templates/vorgaben.json` und den übrigen Vorgaben, ebenso in den Blöcken der Sprachausgabe, der Ruhezeit und je Mikrofon), wird die Datei trotzdem zurückgespielt, diese Einstellungen aber nicht. Erfolgsmeldung und Protokoll nennen sie mit Namen, nie mit Wert („Nicht übernommen, weil dieser Fassung unbekannt: …“). Bis 0.12.16 kamen sie still in die Konfiguration. Eine Sicherung eines anderen Plugins wird weiter als Ganzes abgewiesen. Sind die Vorgaben selbst nicht lesbar, wird abgewiesen.
- **Ältere Sicherungen:** Eine Datei bis 0.12.16 bleibt zurückspielbar. Aktionstoken und Miniserver-Adresse bleiben dann, wie sie sind, die Mikrofon-Schlüssel werden wie bisher nach Rechner und Port aus der geltenden Einstellung übernommen; die Erfolgsmeldung sagt das. Eine Datei mit unbekannter Sicherungsfassung wird abgewiesen.
- Der Dienst liest die Einstellungen jede Sekunde neu; nach dem Zurückspielen ist kein Neustart nötig. Das Protokoll nennt, woher das Aktionstoken stammt, nie seinen Wert.
- Gemessen mit einem Prüfstand unter PHP 7.4 und 8.4 auf dem Arbeitsrechner (gültige, halb gültige, fremde und ältere Sicherung); am Gerät nicht gemessen.

## Neu in 0.12.16

- **Sprachmodul 1.4.3:** Als LoxBerry-Wurzel aus `LBHOMEDIR` gilt für die Sprachausgabe nur noch ein Ordner mit `config/plugins`, `data/plugins` und `config/system/general.json`; bis 1.4.2 genügte `config/system`, und ein Prüfstand oder Rest mit diesem Ordner wurde wie ein LoxBerry gelesen. Auf einem LoxBerry ändert sich nichts.

## Neu in 0.12.15

- **Reiter MQTT:** Wird das Formular beanstandet – etwa weil „Befehle über MQTT annehmen“ angehakt ist und das Präfix dafür nicht passt –, stehen die drei Befehls-Haken danach so da, wie sie abgeschickt wurden. Bisher kam der gespeicherte Stand zurück. Gespeichert wurde in beiden Fällen nichts.

## Neu in 0.12.14

- **Kein Ausweichen, wenn Google oder Alexa bewusst schweigen.** Chromecast 4 Lox NG ab 1.3.31 und Alexa-NG ab 1.0.12 melden ehrlich, wenn sie eine Ansage absichtlich nicht sprechen: derselbe Text lief eben (`429 GRUND=DOPPELT`), die Sperre aus Loxone ist gesetzt (`409 GRUND=GESPERRT`) oder in Alexa-NG gilt die Ruhezeit (`409 GRUND=RUHEZEIT`). Die Sprachsteuerung wertet das wie ihre eigene Ruhezeit bzw. Wiederholungsbremse: Bei Antwortweg „nur Loxone“ sprechen dann nicht ersatzweise die Lautsprecher der Sprachgeräte. Echte Ausfälle (Plugin antwortet nicht, Token falsch, kein Lautsprecher verbunden, Stundengrenze) weichen weiter aus.
- **Sprachmodul 1.4.2:** Wird eine Ansage bewusst nicht gesprochen (gerade schon gesagt, Sperre aus Loxone, Ruhezeit), steht das im Protokoll nicht mehr als Fehler, sondern als „nicht gesprochen“ mit Grund – und kein anderer Lautsprecher springt ein.

## Neu in 0.12.13

Ohne echtes Mikrofon und ohne echten Broker gebaut; gegen einen Prüf-Broker und mit dem echten Dienstcode gefahren.

- **Wetterfragen** (Reiter MQTT, Haken „Wetterfragen beantworten“, ab Werk aus): „Wie warm ist es draußen?“, „Wie ist das Wetter?“, „Wie wird das Wetter heute/morgen?“, „Regnet es heute noch?“, „Brauche ich einen Schirm?“, „Gibt es eine Wetterwarnung?“, „Wie ist der Pollenflug?“, „Wie windig ist es?“ – auf Deutsch und Englisch. Antworten kurz, Zahlen gerundet, Einheiten ausgesprochen („Draußen sind es 7 Grad, gefühlt 4 Grad.“), eine Warnung nur mit Stufe und kurzem Namen.
- **Woher:** zuerst die Wetterübersicht `haus/wetter/…` von Weatherdata (ab 0.9.8, dort Reiter MQTT „Wetter an andere Plugins geben“). Fehlt sie oder ist sie zu alt, die eigenen Werte von Weatherdata unter `weatherdata/…`. Ist beides nicht da: „Wetterdaten sind nicht verfügbar“ – die Anlage rät nie.
- **So geht es:** 1. Weatherdata installieren, dort im Reiter MQTT „Wetter an andere Plugins geben“ anhaken. 2. Hier im Reiter MQTT „Wetterfragen beantworten“ anhaken und speichern. 3. Nach höchstens zwei Minuten fragen. Der Reiter Test zeigt die Zeile „Wetterfragen“.
- Eine Wetterfrage ist kein Befehl: an Loxone gehen nur antwort, ok und grund (`grund` beginnt mit „wetter“). Eine eigene Regel der Satzdatei geht vor.

## Neu in 0.12.12

- **Update:** Scheitert die Sicherung oder die Marke, bricht das Update ab und die bisherige Fassung bleibt.
- **Ehrliche Ansage:** Geht ein Befehl auf keinem Weg hinaus (kein MQTT-Port, keine Adresse, Miniserver nicht erreichbar), sagt die Sprachsteuerung das jetzt, statt den Erfolg anzusagen.

## Neu in 0.12.11

- Vor einem Download wird jeder offene Ausgabepuffer geleert: PHP-Warnungen oder Reste landen nicht mehr in der heruntergeladenen Datei.

## Neu in 0.12.10

* **Dieses Plugin sagt weiter wie bisher an:** Es nimmt die Regeln und die neuen Ziele Dashboard-Tafel und Apple HomePod nicht. Nur die gemeinsame Sprachausgabe ist neu.
* **Gemeinsame Sprachausgabe 1.4.0.** Einstellungen und ein gespeichertes Aus bleiben, wie sie sind; am Gerät ist nichts einzurichten.

## Neu in 0.12.9

Pflegefassung der Nachtwelle (29.10.2026), ohne neue Funktion und ohne Änderung am Verhalten:

* **Gemeinsame Module:** Befehlsbrücke 1.0.2 und Sprachausgabe 1.2.1 (Stammfassungen). Hier ändert sich nichts
  Sichtbares: Die Vorlage „MQTT-Befehle“ hatte schon Windows-Zeilenenden (CRLF), und mehrere Ausgabeziele
  gleichzeitig bietet die Sprachsteuerung nicht an – die Ansage geht weiter an das eine eingestellte Ziel.

## Neu in 0.12.8

* **Kalenderfragen** („Ist morgen schulfrei?“, „Ist heute ein Feiertag?“, „Wann sind die nächsten Ferien?“,
  „Wie lange dauern die Ferien noch?“, „Wann ist der nächste Feiertag?“ – auch englisch). Haken „Kalenderfragen
  beantworten“ im Reiter MQTT, ab Werk aus. Die Zahlen kommen vom Plugin „Ferien und Feiertage“ (ab 1.2.28) unter
  `haus/kalender/…` (dort „Kalendertage an andere Plugins geben“ anhaken); gelesen werden nur neun Themen, nie Namen,
  nie Urlaub. Die Werte gelten nur, solange sich `haus/kalender/zaehler` binnen 120 s ändert und `datum` heute ist –
  sonst „keine Kalenderdaten“. Der Dienst liest über eine eigene Leseverbindung (ohne Letzten Willen, ohne `online`).
  Neue Prüfzeile im Reiter Test, Fälle im Selbsttest.
* **SonoX** als neue Ausgabeart (Sprachausgabe 1.1.4): Sonos-Raum, Lautstärke, Sprache. Hinweis: SonoX erzeugt die
  Sprache ab Werk über Google – jeder Ansagetext geht ins Internet. Die Prüfzeile für Sonos4Lox und SonoX kommt jetzt
  aus der gemeinsamen Sprachausgabe (Installation, Zonen- bzw. Raumabgleich, SonoX nur bei offenem Reiter Test).
* **Gemeinsame Module:** Sprachausgabe 1.1.4, Befehlsbrücke 1.0.1 (Ordner `befehle/` 0700, Wurzelprüfung).
* **Sicherung:** prüft `kalender_fragen_ein` und `tts.sonox_*`; eine Sicherung bis 0.12.7 behält einen eingestellten
  SonoX-Raum.
* **Alter Befehlsweg** `<präfix>/cmd/…` gilt nur mit „befehle_cmd_ein“ UND der dauerhaften Verbindung.

## Neu in 0.12.7

* **Werte und Befehle über MQTT** (Gruppe 11 der Umstellung). Der Zustand der Anlage kommt mit dem Herzschlag
  über das MQTT-Gateway als Virtuelle Eingänge in Loxone an – neu mit dem Lebenszeichen `status/zaehler`
  (0–999, je Herzschlag eins weiter, nie zurückbehalten); es erkennt auch einen hängenden Dienst. Ansagen,
  Sätze und die Stilllegung schickt Loxone als `publish <präfix>/befehl/sprechen|alarm|satz|ruhe …` an die
  gemeinsame **Befehlsbrücke**; sie prüft wie der HTTP-Endpunkt (EINE Prüfung, `sp_steuern()`), reiht in die
  Warteschlange des Dienstes und quittiert unter `…/quittung`. Zwei Haken im Reiter MQTT, ab Werk aus:
  „Befehle über MQTT annehmen“ (genügt für `ruhe`) und „Ansagen und Sätze über MQTT zulassen“ (`sprechen`,
  `alarm` – dringend –, `satz`). Neu `bin/befehlsbruecke.php/.sh` (Stammfassung) und `bin/befehle_zuordnung.php`,
  Paket `mosquitto-clients`.
* **HTTP-Endpunkt hinter einem Haken.** „HTTP-Endpunkt für Loxone annehmen“ (Reiter Einbindung, zugeklappt
  unter „Bestehende Anlagen“) sperrt den ganzen Endpunkt; ohne ihn 403 `ENDPUNKT_AUS`. Beim Update ist er an,
  wenn ein Token gesetzt war; neu installiert aus. Die Vorlagen „Sprachsteuerung lokal“ bleiben byte-gleich.
* **Alter Befehlsweg `<präfix>/cmd/…`** hinter dem Haken „befehle_cmd_ein“ (Reiter MQTT); beim Update wie
  bisher (= dauerhafte Verbindung), neu aus.
* **Reiter Einbindung** nach dem Musterprojekt (Seite „Sprachsteuerung“ 25 statt 26 Zeilen, Gateway-Eingänge,
  Befehle „Sprachsteuerung: …“), Namenstabelle mit V2-Haken, Vorlage „MQTT-Befehle“; Vorlage-Knöpfe grau
  (Regeln/04). Neue Prüfzeilen im Reiter Test (Befehlsbrücke, Präfix, Warteschlange, Lebenszeichen, Namen,
  Abo-Datei, Vorlage).
* **Korrekturen:** der Dienst wird auch über eine Verweis-Wurzel erkannt (S13); `dienst.sh` findet Waisen ohne
  PID-Datei (S5) und sperrt auf eine eigene Datei neben dem Datenordner, „belegt“ ist kein Erfolg mehr (S6);
  Ansage-Adresse mit Webport, Adressrückfall nicht mehr festgehalten (S7); das Rücksetzen der Aktion liest die
  Einstellungen frisch (S8); die Abo-Datei legen postinstall und der Dienststart an, nicht mehr ein Seitenaufruf
  (S19); Wortwecker ohne Wyoming-Mikrofon grau, ein fremder Dienst auf dem Port rot (S14, S15); englische
  Beispielsätze: Heizung 5–30 °C (S24, nur bei Neuinstallation); Texte S16, S20–S23; Sperrhinweis neben
  „Vorschläge holen“ (E2); weitere kleine Schranken (S3, S9–S11). Sprachmodul 1.1.3.
* Am Gerät noch ungemessen: Befehle über UDP 11884 → Brücke → Dienst, Umlaute in der Nutzlast, die Statusformen
  des Musterprojekts nach dem Anordnen.


## Neu in 0.12.6

* **Die Stilllegung aus Loxone übersteht ein Plugin-Update.** Legt Loxone die Ansagen über den Befehl
  „Sprachsteuerung Ruhe“ still, steht das in `ruhe.json` im Datenordner – und den räumt LoxBerry bei jedem
  Update ab. Bis 0.12.5 sprach das Plugin nach einem Update deshalb wieder, bis Schalter oder Schaltuhr in
  Loxone das nächste Mal wechselten. Jetzt sichert `preupgrade.sh` die Datei neben dem Plugin-Ordner (wie
  Verlauf, Messreihe und Ansagezeiten), und `postinstall.sh` spielt sie zurück, bevor der Dienst wieder
  startet. Der Hinweis auf Seite „Sprachsteuerung Ansagen“ (Reiter Loxone, Schritt 4) ist angepasst.

## Neu in 0.12.5

Einbindung in Loxone in Vollausstattung: drei Seiten aus dem LoxBerry-Plugins Musterprojekt mit drei Bildern
und je einer Schritt-für-Schritt-Anleitung („So übernehmen Sie diese Seite“). Sie ersetzen die Baustein-Liste
mit 17 Zeilen.

* **Seite „Sprachsteuerung“** (26 Zeilen, Reiter Schritt 2): Störung aus „Dienst gestoppt“, „Sprachdienst
  fehlt“ (Whisper, Piper oder Sprachmodell antworten nicht) und „Lebenszeichen fehlt“ (Analogwertvalidierung am
  neuen `ZAEHLER`, Tmc 180 s) mit 600 s Bestätigung; eigene Meldung „Mikrofon seit einer Stunde getrennt“; zwei
  Status.
* **Seite „Sprachsteuerung Befehle“** (14 Zeilen, Schritt 3): Sprachbefehl → Loxone über das MQTT-Gateway –
  Wohnzimmerlicht ein/aus als saubere Impulse, Helligkeit und Solltemperatur als Zahl, der letzte Satz mit
  Ergebnis und Grund im Klartext. Schritt 3 nennt die Gateway-Namen für jedes eingetragene Ziel.
* **Seite „Sprachsteuerung Ansagen“** (22 Zeilen, Schritt 4): Türklingel, Garagentor seit einer Stunde offen,
  Wasseralarm trotz Ruhezeit, ein Taster schickt einen Satz; Nachtruhe, Schalter oder „niemand zu Hause“ legen
  die Ansagen still; Rückmeldung der Ansage.
* **Berichtigt – wer nach der bisherigen Liste gebaut hat, bitte ansehen:** die Gateway-Eingänge heißen in
  Config „Virtueller Texteingang“ und müssen genau den Namen tragen, den das Gateway vergibt (Präfix und Thema mit
  „_“) – unter dem Vorschlagsnamen legte das Gateway einen zweiten Eingang an. „Vergleicher (Text)“ und
  „Beleuchtungssteuerung AI/AUS“ gibt es in Config nicht (Textvergleich jetzt im Status). Die Ausfallmeldung las
  nur OK und ALTER und meldete bei stehendem LoxBerry nie.
* **Statuszeile:** zwei neue Felder hinten – `ZAEHLER` (Lebenszeichen 0–999, ändert sich mindestens alle 15 s,
  -1 = noch nie) und `DIENSTE_GESAMT` (geprüfte Sprachdienste, der Nenner zu `DIENSTE`). `LETZTER` und `ALTER`
  reichen bis ein Jahr (bisher kippte `LETZTER` nach 30 Tagen auf 0); `LETZTER` gilt für den Zeitpunkt der
  Abfrage. Die Zustandsvorlage trägt `<v.0>` statt `<v.1>`. Vorhandene Befehle bleiben gültig; die zwei neuen
  ergänzt man von Hand (Befehlserkennung in Schritt 2) oder importiert die Vorlage neu.
* **Befehlsvorlage (Ausgang):** neu „Sprachsteuerung Ansage Türklingel“ und „Sprachsteuerung Alarm“ (dringend –
  spricht auch in der Ruhezeit); Beispieltext „Das Garagentor steht seit einer Stunde offen“; die Kommentare
  kommen aus der Sprachdatei (deutsch und englisch). Wirkt nach neuem Import der Vorlage.
* **Verhalten:** `<thema>/aktion` geht 2 Sekunden nach jedem Befehl flüchtig auf `-` zurück – derselbe Befehl
  wirkt so auch zweimal hintereinander (das Gateway schickt nur Änderungen). Ein neuer Befehl für dasselbe Ziel
  innerhalb der 2 Sekunden wird nicht gelöscht. Der Dienst schreibt sein Abbild (`loxone.json`) nur noch bei
  echter Änderung und sonst alle 15 Sekunden – bisher nach dem ersten verstandenen Satz jede Sekunde (86 400
  Schreibvorgänge am Tag auf die SD-Karte).
* Reiter Einbindung neu geordnet: 1 MQTT, 2 Zustand, 3 Sprachbefehle, 4 Loxone spricht, 5 Token,
  6 Gegenprobe. Reiter MQTT: Zielthema und Empfehlung angepasst; der Noncached-Hinweis ist überholt.
* Englische Oberfläche: die Bausteinnamen stehen deutsch wie im Musterprojekt.
* Gerendert unter PHP 7.4, 8.4 und 8.5; Rücksetzen und Abbild gegen Attrappen geprüft, nicht am Gerät.

## Neu in 0.12.4

Baustein-Liste in der Schreibweise des Leitungswerkzeugs, gemeinsame Sprachausgabe 1.1.2.

* **Baustein-Liste (Reiter Einbindung in Loxone):** Die Spalte „Eingänge verbinden mit“ nennt die
  Quellen in fester Form: `#13` statt „I ← #13“, `I1 = #6, I2 = #4` statt „I1 ← #6, I2 ← #4“,
  an der Beleuchtungssteuerung `AI = #8, AUS = #9`. Was aus der eigenen Anlage kommt (das Ereignis,
  der Nachtmerker), bleibt in Worten. Gleiche Bausteine, gleiche Verbindungen.
* **Sprachausgabe 1.1.2:** gemeinsames Modul in der Fassung 1.1.2. Die Sprachsteuerung benutzt daraus
  nur Funktionen ohne Sätze (Webport, Gerätenamen, Aufrufe, Prüfungen) und führt ihre Texte selbst;
  neu ist für sie nur die Zeichenzahl bei kaputtem UTF-8 (jetzt in Zeichen). Der eigene Rückfall auf
  die Lautsprecher der Sprachgeräte bleibt, wie er ist.
* Gerendert unter PHP 7.4, 8.4 und 8.5, nicht am Gerät angesehen.

## Neu in 0.12.3

Kopf wie alle Hausplugins: Statusübersicht über den Reitern, Zusammenfassung oben im ersten Reiter.

* Die **Zusammenfassung** oben im Reiter Einstellungen („Alles bleibt im Haus …“) steht jetzt in einem
  grünen Kasten statt in einem gelben – Gelb bleibt Warnungen vorbehalten. Text unverändert.
* Die Statusübersicht über den Reitern gab es schon; sie bleibt, wie sie ist.
* Nur Oberfläche; gerendert unter PHP 7.4, 8.4 und 8.5, nicht am Gerät angesehen.

## Neu in 0.12.2

Gemeinsames Sprachmodul 1.1.1 statt 1.1.0 (rein ergänzend). Gemessen unter PHP 7.4 und 8.5 und mit Python
gegen Attrappen; nicht am Gerät.

* **Music Server nur im Heimnetz – schon beim Speichern.** Eine Adresse außerhalb des Heimnetzes (etwa
  `8.8.8.8` oder `ms.example.org`) oder eine Adressvorlage, die zu einem fremden Rechner führt (etwa
  `http://example.com/{text}`), wird beim Speichern beanstandet und das Feld markiert; gespeichert wird
  dann nichts. Dieselbe Regel gilt beim Zurückspielen einer Sicherung. Bis 0.12.1 ließ sich eine solche
  Adresse speichern, abgewiesen wurde erst die Ansage. Ein leeres Feld bleibt erlaubt.
* **Adressen auf `.intern` gelten als Heimnetz** (etwa `ms.intern` für den Music Server) – beim Senden der
  Ansage und beim Lesen der Lautstärke für „Musik leiser“. Bis 0.12.1 ließ sich eine solche Adresse
  speichern, die Ansage über den Music Server wurde aber vor dem Senden abgewiesen.
* Eine leere Zonenliste wird von der Sprachausgabe wieder als „keine Angabe“ gelesen (wie vor 1.1.0); die
  Oberfläche prüft das Feld weiter selbst.
* Der befristete Mitschnitt nennt bei der Loxone-Audioausgabe die Adresse mit `{text}` an Stelle des
  Ansagetexts und dessen Länge (seit 0.12.0, für 0.12.2 nachgemessen).

**In Loxone:** nichts zu tun.

## Neu in 0.12.1

Nur die Fassungsnummer ist berichtigt. Das Paket 0.12.0 trug in `plugin.cfg` und in dieser README
versehentlich schon die Nummer 0.12.1; am LoxBerry stand deshalb 0.12.1, obwohl 0.12.0 installiert war.
Der Inhalt ist gleich 0.12.0, am Verhalten ändert sich nichts.

## Neu in 0.12.0

Durchgang über das ganze Plugin: alle Befunde der Prüfung vom 03.10.2026 behoben, dazu
Erweiterungen im Zusammenspiel mit anderen Plugins. Gemessen gegen Attrappen mit den
Originalpaketen (wyoming 1.10.2, wyoming-satellite 1.0.0, aioesphomeapi 46.6.0, ESPHome-Firmware
2026.6.5 im Quelltext), einen echten MQTT-Broker (amqtt), den Installer-Ablauf aus
`plugininstall.pl` und unter PHP 8.3; **nicht am Gerät**, nicht unter PHP 7.4/8.5.

### Mikrofone: beide Wege konnten keinen Satz verarbeiten

* **ESPHome:** Die Verbindung brach alle ~5 s ab (`klient.connected` gibt es in aioesphomeapi
  nicht), und jedes Audio wurde als „Abbruch“ verworfen (die Firmware meldet das reguläre Ende
  über `handle_stop(True)`). Beides behoben; der Puffer ist auf 30 s begrenzt.
* **Sprachende auf dem Server:** wyoming-satellite schickt kein `AudioStop` und wartet auf ein
  `Transcript`, Weckwort-Geräte wie Voice PE auf `STT_VAD_END`. Der Dienst erkennt das Ende des
  Sprechens jetzt selbst (Pegel, 0,8 s Stille, höchstens 15 s), schickt die Abschrift zurück und
  kehrt zum Weckwort zurück. Bisher streamte ein Satellit nach dem ersten Weckwort endlos.
* Der Wortwecker auf dem Server wurde nie angesprochen (Vergleich mit `PipelineStage` war nie
  wahr). Das Weckwort `ok_nabu` heißt in openWakeWord 2.x `okay_nabu` – beide gelten.
* Kein Abbau mehr alle 90 s im Leerlauf (wyoming-satellite antwortet nicht auf `ping`;
  stattdessen TCP-Keepalive), 24/32 Bit und Stereo werden umgerechnet, Stille und bekannte
  Whisper-Halluzinationen („Untertitel im Auftrag des ZDF“) lösen nichts aus.
* Rückfrage (Bestätigung) ohne neues Weckwort; ESPHome-Geräte mit Timer-Anzeige zeigen Timer.
* **Probehören einer Stimme** scheiterte immer (doppelt definierte Funktion) – behoben.

### Deutung

* Ziele treffen nur als ganzes Wort: „mach den Motor an“ schaltete bisher das Garagentor
  (Alias „tor“), „mach das Wohnzimmer klein“ schaltete ein. **Zusammengesetzte Wörter wie
  „Wohnzimmerlampe“ brauchen jetzt einen Alias.**
* Zeitangaben werden nie mehr verschluckt: „in eineinhalb Stunden“, „in einer halben Stunde“,
  „in 2 Stunden und 30 Minuten“, „um 22 Uhr“, „morgen um 7“, „schalte in 10 Minuten das
  Wohnzimmer aus“ werden vorgemerkt; eine Zeitangabe, die keine Regel trägt, wird nachgefragt
  statt sofort geschaltet. Bisher lief der Befehl in all diesen Fällen sofort.
* „Mach das Licht an“ nimmt den Raum des Mikrofons; Verneinung („nicht“) wird abgewiesen;
  Dezimalzahlen („21,5“), Zahlwörter bis 999, Grad-Regel, Grenzen je Ziel (`min`/`max`).
* **Neu:** mehrere Befehle in einem Satz („mach die Küche aus und das Wohnzimmer an“), wenn
  jeder Teil eindeutig ist; relative Befehle („heller“, „zwei Grad wärmer“; Ziel-Feld `schritt`);
  Timer-Verwaltung („welche Timer laufen“, „Timer abbrechen“) und Erinnerungen („erinnere mich
  in 10 Minuten an …“). Diese Regeln sind eingebaut und gelten auch mit einer älteren Satzdatei.
* Eine Frage („wie warm ist es …“) schaltet nichts mehr; die Antwort des Sprachmodells wird
  gegen feste Listen und die Zielliste geprüft (Schema, Zeitgrenze 20 s) und hält die übrigen
  Mikrofone nicht mehr auf.

### Miniserver und Loxone

* `http://benutzer:kennwort@…` funktionierte nie (urllib) – jetzt als Basic-Anmeldung; Umlaute
  und Leerzeichen in Namen virtueller Eingänge werden kodiert. **Neu:** `ms://1/dev/sps/io/…`
  nimmt Adresse und Zugangsdaten des Miniservers aus der LoxBerry-Konfiguration; der
  Loxone-Import wählt den Miniserver ebenfalls aus LoxBerry und übernimmt UUID und Lesepfad.
* Istwerte aus Loxone-JSON, Fehlercodes werden erkannt (bisher „1,0 Grad“ aus dem XML-Kopf).
* Die Zielvorlage ist jetzt `VIU_Sprachsteuerung_Ziele.xml` (virtueller UDP-Eingang passend zum
  MQTT-Gateway); die alte HTTP-Vorlage bekam nie einen Wert. Vorlagen nennen die LAN-Adresse
  des LoxBerry statt der Adresse, über die der Browser die Seite geöffnet hat.
* Endpunkt-Probe und Loxone-Import scheiterten unter PHP < 8.4 immer (Statuscode 0) – behoben.

### Zusammenspiel mit anderen Plugins

* **Neue Ausgabeart Sonos4Lox** (Zone, Lautstärke; `dringend` wird als `urgent` weitergereicht).
* **Ausgabe je Raum:** je Mikrofon eigenes Alexa-Gerät, Google-Gerät, Chromecast4lox-Ziel oder
  Sonos-Zone – die Antwort kommt im Raum, in dem gefragt wurde.
* **Neu, ab Werk aus: dauerhafte MQTT-Verbindung** – Befehle über `<präfix>/cmd/sprechen`,
  `/cmd/satz`, `/cmd/ruhe`; Zustand je Mikrofon, Ergebnis jeder Ansage, Letzter Wille
  `<präfix>/online`; Werte lesen über `url_lesen: "mqtt:<thema>"`. Das MQTT-Gateway (Fassung 1)
  bekommt das Abo `<präfix>/#` über `mqtt_subscriptions.cfg`.
* **Neu, ab Werk aus:** Musik am Loxone Music Server leiser drehen, solange zugehört wird, und
  per Sprache steuern („lauter“, „Pause“, „nächster Titel“). MusicServer4Home kennt diese
  Schnittstelle nicht.
* Alexa-NG und Chromecast 4 Lox NG: Ordner und Fassung über die Plugin-Datenbank, `dringend`
  wird weitergereicht, strenge Erfolgsprüfung (`SPRECHEN;OK=1`), Umleitung auf https-Loopback.
* Docker NG: Container mit Ressourcengrenzen (CPU, Speicher, Prozesse), Protokoll höchstens
  2 × 10 MB, feste Abbild-Fassungen, eigener Port je Dienst, Erkennung fremder Dienste auf dem
  Port; **neu, ab Werk aus:** eigenen Container nach drei Fehlschlägen neu starten.
* Die **Wiederholungsbremse** gilt nur noch für Ansagen aus Loxone, nicht für Antworten im
  Gespräch; scheitert eine externe Ausgabe, sprechen in jedem Modus die Sprachgeräte.

### Installation, Betrieb, Sicherheit

* Die venv übersteht jedes Update (bisher bei jedem Autoupdate neu von PyPI – ohne Netz blieb
  der Dienst danach aus); Paketfassungen fest (`bin/requirements*.txt`).
* **Die Deinstallation entfernt jetzt Modelle und Abbilder** (bisher blieben mehrere GB als
  root liegen). Wer zur Reparatur deinstalliert und neu installiert, lädt sie neu.
* Wächter läuft auch ohne Log-Ordner; `start.log` wird gekappt; ein abgebrochenes Update lässt
  sich wiederholen, ohne Verlauf und Sollzustand zu verlieren; Dienst mit niedrigerer Priorität.
* Eine kaputte Konfiguration (Komma, BOM) wird nicht mehr mit Vorgaben überschrieben.
* Formularmerkmal aus eigenem Geheimnis statt aus dem Aktionstoken; Endpunkt nimmt das Token
  auch per POST-Feld `token` oder Kopf `X-Token`; Heimnetz-Prüfung der Ansage-Adressen dicht;
  eingespielte Sicherungen werden wie das Formular geprüft.
* Oberfläche: Speichern der Ziele verliert keine Felder mehr, „Probehören“ speichert nicht mit,
  Eingaben kommen nach jeder Beanstandung zurück, Verlauf im Reiter Test lädt live nach, die
  letzten fünf Stände der Satzdatei lassen sich zurückholen.

**In Loxone:** Wer die Zielvorlage verwendet, importiert `VIU_Sprachsteuerung_Ziele.xml` neu.
Sonst nichts zu tun.

## Neu in 0.11.15

Gemeinsame Sprachausgabe (Entscheidung 40, Stufe 1).
Gemessen in WSL (echter Dienst, echter Chromecast-Endpunkt, Attrappen) und unter PHP 7.4/8.5 (Oberfläche); nicht am
Gerät, nicht an einem echten Lautsprecher.

* **Der Ansagetext steht nicht mehr im Protokoll** – „Ansage gesendet (29 Zeichen).“ statt des Satzes.
* Die Antwort auf `aktion=sprechen` nennt zusätzlich die Länge des Texts: `SET;OK=1;AKTION=sprechen;TEXTLAENGE=16;MELDUNG=…`
  (wie bei allen Plugins dieses Hauses; der Text selbst stand dort nie).
* **Alexa-NG wird auf dem Port des LoxBerry-Webservers angesprochen** (bisher fest Port 80) – auf einem LoxBerry mit
  anderem Webport kommen Ansagen über Alexa-NG jetzt an.
* Ansagen an Alexa-NG, Chromecast 4 Lox NG und den Music Server laufen über die gemeinsame Sprachausgabe der Plugins
  dieses Hauses (`sprachausgabe.php`, angesprochen über `bin/sp_ansage.php`): ohne Proxy, ohne Umleitung; beim Music
  Server und bei einer eigenen Vorlage gilt eine Ansage nur bei HTTP 2xx als gesendet (eine Umleitung wird gemeldet).
  Einstellungen, Felder, Testansage, Reiter Test, Sicherungen und der Rückfall auf die Lautsprecher der Sprachgeräte
  bleiben gleich.

**In Loxone:** nichts zu tun.

## Neu in 0.11.14

Neuinstallation ohne Altlast, Aktualisierung ohne Stundengrenze (Nachzug B: X-1, Entscheidung 1).
Gemessen im Installer-Prüfstand (WSL, ohne Netz); nicht am Gerät.

* **Neu: `preinstall.sh`.** Bei einer Neuinstallation ohne Upgrade-Marke legt es vor dem Kopieren drei Dinge einer früheren Installation nach `.alt` und meldet das einmal: die Zweitschriften der Einstellungen und Sätze, eine liegengebliebene Sicherung der Langzeitwerte und den Startmerker. Bisher holte `postinstall.sh` bei jeder Installation Aktionstoken, Miniserver-Zugang und Sätze aus einer liegengebliebenen Zweitschrift zurück, auch bei einer Neuinstallation.
* **Zurückgespielt wird nur bei einer Aktualisierung,** erkannt allein an der Upgrade-Marke, ohne Altersvergleich. Bisher galt eine Aktualisierung, die länger als eine Stunde brauchte, als „nicht aus diesem Vorgang“. Verlauf, Messreihe und Ansagezeiten kamen dann nicht zurück. Ab dieser Fassung entscheidet die Marke; die Angaben zu „höchstens eine Stunde alt“ unter 0.11.7 beschreiben das frühere Verhalten.
* **Dienst startet nicht ungefragt:** Der Merker „der Dienst lief vor dem Update“ zählt nur noch bei einer Aktualisierung. Bisher startete ein liegengebliebener Merker den Dienst nach einer Neuinstallation ungefragt. Dasselbe geschah nach einer Aktualisierung, vor der der Dienst gar nicht lief. `preupgrade.sh` entfernt einen alten Merker und legt eine alte Sicherung der Langzeitwerte nach `.alt`.
* **Deinstallation** räumt die `.alt`-Dateien und den Merker mit ab.
* Die heruntergeladenen Sprachmodelle werden bei einer Neuinstallation weiter benutzt (seit 0.12.0 entfernt die Deinstallation sie).

## Neu in 0.11.13

Ansage-3: Ausgabe über Google-Lautsprecher. Gemessen an einer Attrappe und am echten Endpunkt von Chromecast 4 Lox NG 1.3.15 (Lautsprecher-Attrappe) unter PHP 7.4 und 8.5; Alexa NG und alle übrigen Ausgabearten messen vorher = nachher gleich. Nicht am Gerät, nicht an echten Lautsprechern.

* **Neue Ausgabeart „Google-Lautsprecher (Chromecast 4 Lox NG)“**, ab Werk nicht gewählt; braucht Chromecast 4 Lox NG ab 1.3.15 mit eingeschalteter „Sprachausgabe für andere Plugins“. Eigenes Sprechtoken (getrennt vom Alexa-NG-Token), Gerät (leer = Standardgerät) und Lautstärke (leer = Ansagelautstärke).
* Als gesendet gilt nur `HTTP 200` mit `SPRECHEN;OK=1`. Nimmt das Chromecast-Plugin die Ansage nicht an, sprechen wie bisher die Lautsprecher der Sprachgeräte – nie ein anderer Google-Lautsprecher; Protokoll, Benachrichtigung und Reiter Test nennen HTTP-Code und GRUND.
* Die Testansage im Reiter Test nennt die Antwortzeile von Chromecast 4 Lox NG, auch wenn der bisherige Weg einspringt.
* Das Sprechtoken wird wie ein Kennwort behandelt: nie in Adresse, Protokoll oder „Einstellungen sichern“; eine Sicherung mit Google-Sprechtoken wird abgewiesen. „Einstellungen sichern“ warnt, wenn ein gespeicherter Google-Wert ungültig ist.

## Neu in 0.11.12

Verbesserungen aus dem Durchgang (Verbesserungsliste
`Pruefung-Durchgang-2026-09-29/VERBESSERUNGEN_OFFEN.md`, Entscheidungen 16 und 19). Gemessen an
Attrappen (Broker, Chromecast4lox, Alexa-NG, Music Server) unter PHP 7.4, 8.3 und
8.5; nicht am Gerät.

* **Startsperre:** Zwei gleichzeitige Starts (etwa wenn Cron nach einem Uhrsprung
  Minuten nachholt) ergeben nur noch einen Dienst.
* **Neu, ab Werk aus: Ansagen zusätzlich über ein anderes Gerät** – Loxone Music
  Server, MusicServer4Home, Original-Audioserver (Text für Loxone), Chromecast4lox
  (über MQTT), Alexa-NG oder eine eigene URL-Vorlage. Fällt das Ziel aus, spricht
  der Lautsprecher des Sprachgeräts, und eine Benachrichtigung nennt den Grund.
* **Einstellungen mit Umleitung nach dem Speichern (PRG):** Nach einer
  Beanstandung stehen die eingetippten Werte markiert wieder im Formular;
  gespeichert wird nichts, auch leere Pflichtfelder werden beanstandet statt still
  den alten Wert zu behalten.
* „Einstellungen sichern“ warnt, wenn das Zurückspielen die Datei abweisen würde;
  die Sicherung enthält das Sprechtoken von Alexa-NG nicht.

## Neu in 0.11.11

**Die Sprachdienste auf Knopfdruck einrichten.** Bisher gab es im Reiter
*Dienste* je Dienst sieben Einzelknöpfe, und „Abbild holen“ lief im
Seitenaufruf: bei mehreren Gigabyte wartete die Seite, bis Apache aufgab, und
man sah nichts. Jetzt:

* **Ein Knopf „Sprachdienste einrichten“** holt fehlende Abbilder, legt die
  Container passend zur Hardware-Empfehlung an und startet angehaltene. Er
  läuft im Hintergrund; die Seite zeigt „Schritt x von y, seit N s“ und lädt
  sich selbst neu. Ein zweiter Start während des Vorgangs wird abgewiesen, ein
  abgebrochener Vorgang als solcher erkannt.
* **Ampel je Dienst:** Abbild da, Container läuft, Port antwortet — und eine
  Gesamtzeile in Worten, auch im Reiter *Test*.
* **Das Sprachmodell** wird nur angelegt, wenn es in den Einstellungen
  eingeschaltet ist; sonst erscheint es grau als „ausgeschaltet“ und kostet
  keinen Download. Von Hand geht es unter *Einzeln verwalten* weiterhin.
* **Nur eigene Container:** neu angelegte tragen das Label des Plugins.
  Angehalten, gestartet, entfernt oder eingerichtet wird nur, was das Label
  trägt oder als Altbestand genau `sprachsteuerung-<dienst>` heißt und aus dem
  erwarteten Abbild stammt. Bis 0.11.10 hielt das Plugin einen fremden
  Container gleichen Namens an und löschte ihn.
* **Zeitgrenzen an jedem docker-Aufruf.** Hing Docker, hing bisher die Seite;
  jetzt kommt nach spätestens 10 s eine Meldung.
* **Deinstallation:** entfernt jetzt die eigenen Container. Bis 0.11.10 liefen
  sie danach weiter und hielten ihre Ports.
* **Fehlt Docker,** verweist die Seite auf das Plugin Docker NG und nennt zuerst
  den Neustart des LoxBerry, den Befehl für die Gruppe erst zuletzt.

Gemessen gegen eine docker-Attrappe unter PHP 7.4, 8.3 und 8.5; an echtem
Docker und an einem LoxBerry steht die erste Einrichtung noch aus.

## Neu in 0.11.10

- **Die Kachel „MQTT" zeigt jetzt, ob dieses Plugin veröffentlicht.** Bis 0.11.9
  stand dort als großer Wert der Autostart des MQTT-Gateways von LoxBerry, und
  „MQTT ein" las sich, als sende das Plugin — auch wenn es im Reiter MQTT
  ausgeschaltet war. Der Autostart des Gateways steht jetzt klein darunter;
  fehlt der MQTT-Abschnitt in der LoxBerry-Konfiguration, heißt er dort
  „nicht feststellbar" statt „aus".
- **Das Ergebnis des letzten Satzes, der Zustand der Verbindungen und die
  Befehle an die Ziele bleiben nicht mehr im Broker stehen.** `ok`, `grund` und
  `antwort` (das Ergebnis des letzten Satzes), `bereit` (Mikrofone mit
  Verbindung zum Dienst), `dienste_ok` (Sprachdienste, die der Dienst erreicht)
  und `ruhe` gingen seit 0.11.5 mit `retain` hinaus. Das sind Aussagen des
  Dienstes über sich selbst — bei `ok=0` auch Ausfälle der eigenen Kette, etwa
  ein Sprachmodell, das nicht antwortet — und `ruhe` wechselt mit der Ruhezeit
  allein durch die Uhr. Stirbt der Dienst, stünde der letzte Wert für immer im
  Broker. Ebenso flüchtig gehen jetzt `<thema>/aktion` und `<thema>/wert` jedes
  Ziels: ein Befehl soll nach einem Neustart von Broker oder Gateway nicht noch
  einmal ankommen (Entscheidung wie beim Stellbefehl der Einspeisebremse).
  **Wer in Loxone Config einen virtuellen Eingang an diese Themen gehängt hat,
  bekommt nach einem Neustart des Miniservers dort erst beim nächsten Wert
  wieder etwas.** In der Anlage des Hausherrn hängt kein Baustein daran
  (Projektdatei vom 11.09.2026 durchsucht).
  Den alten Wert löscht der Dienst mit einer leeren Nutzlast unmittelbar vor dem
  gültigen Wert. **Ob noch etwas zu löschen ist, fragt er den Broker** (mit den
  Zugangsdaten aus der LoxBerry-Konfiguration); erst wenn der Broker bestätigt,
  dass keiner der alten Werte mehr dasteht, legt er den Merker
  `data/plugins/<ordner>/retain_altlast` an. **Grenze:** ist der Broker nicht zu
  fragen (kein Port, Anmeldung abgewiesen, Abonnement abgelehnt), gibt es keinen
  Merker, und jede Sendung löscht unmittelbar vor dem Wert — der UDP-Eingang des
  Gateways bestätigt nichts und verwirft unter Last Datagramme.
  Zurückbehalten bleiben der letzte ausgeführte Satz samt `zeit` und die
  Zählungen aus der Konfiguration (`mikrofone`, `dienste_gesamt`, `regeln`,
  `ziele`).
- **Die Deinstallation räumt die zurückbehaltenen Themen ab und liest nach.**
  Bis 0.11.9 stand in `uninstall/uninstall`, MQTT müsse nicht aufgeräumt
  werden — seit 0.11.5 stimmte das nicht mehr. Jetzt fragt
  `sprachsteuerung_dienst.py --mqtt-leeren` den Broker, welche Themen der Linie
  noch zurückbehalten stehen, löscht genau diese und fragt nach jeder Runde
  wieder, höchstens dreimal; das Protokoll der Deinstallation sagt, was der
  Broker bestätigt hat. Ist er nicht zu fragen, gehen alle Themen dreimal
  hinaus, und das Protokoll sagt, dass nicht nachgelesen wurde. Nur das
  **aktuelle** Präfix ist bekannt; wer es früher geändert hat, löscht die alten
  Themen von Hand. Der Aufruf endet spätestens nach 65 s (`timeout -k 5 60`).
- **Ein Archiv neben der Installation fasst die Anlage nicht mehr an.** Die
  Bibliothek, `bin/dienst.sh`, der Dienst und `hardware.py` arbeiten nur dann
  auf der Anlage, wenn sie dort installiert liegen oder `LBHOMEDIR` **und**
  `LBPPLUGINDIR` gesetzt sind. Gemessen am 25.09.2026 in WSL: aus einem
  ausgepackten Archiv unter der LoxBerry-Wurzel schrieben `--satz` und
  `hardware.py --messen` Protokoll, Verlauf und Messwerte in die Anlage, und mit
  `LBPPLUGINDIR` allein hielten `dienst.sh stop` und der Knopf „Anhalten" den
  Dienst der Anlage an. Knöpfe für Dienst und Container verweigern aus einem
  Archiv heraus.
- **Ein Selbsttest gilt nicht mehr als laufender Dienst.** `dienst.sh`,
  `preupgrade.sh`, `postinstall.sh`, `uninstall/uninstall` und die Oberfläche
  erkennen den Dienst jetzt an **genau zwei** Argumenten. Bis 0.11.9 meldete
  `dienst.sh status` einen `--selbsttest` aus dem Reiter Test als laufenden
  Dienst, und `stop`, `preupgrade.sh`, `postinstall.sh` und `uninstall`
  beendeten ihn.
- **Liegengebliebene Aufträge werden beim Dienststart verworfen.** Ein Befehl
  aus der Warteschlange, der älter als 60 s ist, und ein vorgemerkter Befehl,
  der seit mehr als 60 s fällig ist, stammen aus einer Zeit, in der der Dienst
  nicht lief. Bis 0.11.9 führte der nächste Start sie aus — eine Ansage aus dem
  Nichts oder ein „Licht aus" Stunden später. Das Protokoll nennt, was
  verworfen wurde.
- **Die Zweitschrift wird nach Inhalt behandelt.** `preupgrade.sh` erneuert sie
  nur mit einer Konfiguration, die das Aktionstoken trägt (bis 0.11.9
  überschrieb eine leere Konfiguration die gute Zweitschrift), und
  `postinstall.sh` spielt nur eine Zweitschrift mit Inhalt zurück und meldet
  eine leere nicht mehr als „wiederhergestellt". Eine Konfiguration `{ }` mit
  Leerzeichen gilt jetzt als leer.
- **Die Hakenskripte suchen die Wurzel wie die übrigen Teile.** `postinstall.sh`
  und `postupgrade.sh` fielen ohne Wurzel auf „zwei Ebenen über dem eigenen
  Ablageort" zurück, `uninstall/uninstall` hielt jeden Baum mit
  `config/plugins` und `webfrontend` für eine Wurzel. Jetzt zählt nur ein
  Verzeichnis mit `config/system/general.json`, sonst wird gewarnt und nichts
  getan. `sp_t()` liest ohne Wurzel keine Sprachdatei mehr ab `/`, und
  `htmlauth/index.php` bindet nur noch die eigene Bibliothek ein.

## Neu in 0.11.9

- **Ein bloßes `dienst.sh status` legt keine Ordner mehr an, und die gesetzte
  Umgebung gilt wieder.** `bin/dienst.sh` rechnete die LoxBerry-Wurzel als
  „drei Ebenen über dem eigenen Ablageort" aus, nahm den Ordnernamen aus dem
  Verzeichnisnamen und überschrieb dabei ein gesetztes `$LBHOMEDIR`; gleich
  danach legte es Daten- und Protokollordner an — bei **jedem** Aufruf.
  **Gemessen am 18.09.2026** in WSL mit einem Platzhalter als Dienst: aus
  einem Prüfarchiv unter `<LoxBerry-Wurzel>/pruefung/sprachsteuerung/bin`
  legte `status` in der laufenden Installation `data/plugins/bin` und
  `log/plugins/bin` an; aus einem ausgepackten Archiv heraus, mit `LBHOMEDIR`
  und `LBPPLUGINDIR` auf die Installation gesetzt, meldete es „gestoppt",
  obwohl der Dienst lief; und in der Lücke eines Updates legten `status`, ein
  wegen der Marke abgewiesener Start und der Minutentakt den abgeräumten
  Datenordner wieder an.
  Jetzt kommt die Wurzel zuerst aus `$LBHOMEDIR`, sonst aus einer Suche
  aufwärts nach `config/plugins`, `data/plugins` **und**
  `config/system/general.json`; der Ordnername aus `$LBPPLUGINDIR`, sonst aus
  dem Ablageort. Liegt `dienst.sh` weder in `<LoxBerry-Wurzel>/bin/plugins/<ordner>`
  noch benennt der Aufruf ein eingerichtetes Plugin, endet es mit einer
  Fehlermeldung und legt nichts an. Dienstskript und virtuelle Umgebung kommen
  aus der gelesenen Wurzel. Angelegt wird nur noch beim Start (nach allen
  Abweisungen) und im Minutentakt — dort in der Lücke nur der
  Protokollordner.
- **Dieselbe Rechnung stand in `bin/sprachsteuerung_dienst.py` und
  `bin/hardware.py`.** Beide nahmen die Wurzel drei Ebenen über `bin/`,
  sobald dort eine lag, und fragten `$LBHOMEDIR` erst danach — aus einem
  Prüfarchiv unter der Wurzel arbeiteten sie damit auf der laufenden
  Installation, auch wenn `$LBHOMEDIR` woandershin zeigte (gemessen). Jetzt
  gilt zuerst `$LBHOMEDIR`, wenn es eine Wurzel bezeichnet.
- **Ohne lesbare Uhr startet der Dienst während eines Updates nicht mehr.**
  `dienst.sh` rechnete das Alter der Update-Marke mit der Ausgabe von `date`,
  ohne sie zu prüfen. Lieferte `date` nichts, galt die Marke nicht — der
  Dienst startete mitten in der Aktualisierung, per `start` wie per
  Minutentakt (gemessen am 18.09.2026 in WSL: je **1** Dienst; eine Ausgabe
  der Form `a[$(befehl)]` führte die Schale sogar aus). Jetzt wird die Uhr
  vor der Rechnung als Zahl geprüft, und ohne lesbare Uhr gilt eine liegende
  Marke — die Prüfung fällt geschlossen aus (nachher je **0** Dienste). Ohne
  Marke ändert eine fehlende Uhr nichts. Der Markeninhalt wurde schon vorher
  als Zahl geprüft, der Vorlauf von 300 s galt schon; beides hat jetzt eigene
  Fälle (290 s aus der Zukunft sperrt, 310 s nicht).
- **Dasselbe in `postinstall.sh`.** Dort entscheidet die Marke, ob ein Dienst
  ohne PID-Datei während der Installation angehalten wird; ohne lesbare Uhr
  galt sie nicht, und der Dienst lief weiter (gemessen: der Köder überlebte
  bei leerer Uhr, bei `x` und bei unlesbarer Marke ohne Uhr). Jetzt wird die
  Uhr auch hier zuerst geprüft, und ohne sie gilt die Marke.
- **Die Python-Dateien erkennen eine LoxBerry-Wurzel nur noch mit
  `config/system/general.json` und raten sonst nicht mehr.**
  `sprachsteuerung_dienst.py`, `hardware.py` und `verstehen.py` hielten jedes
  Verzeichnis mit `config/plugins` und `webfrontend` für eine Wurzel, und
  ohne Fund nahmen die beiden ersten zuletzt doch wieder „drei Ebenen über
  `bin/`". Gemessen am 18.09.2026: `--selbsttest` aus einem fremden Baum legte
  dort `log/plugins/sprachsteuerung/` an, `verstehen.py` las dessen
  Satzdatei, und der Selbsttest des Freigabetors schrieb in einer Kopie auf
  dem Bau-Rechner ein Protokoll neben den Prüfling. Jetzt enden alle drei
  ohne Wurzel mit einer Fehlermeldung und Rückgabe 1 und legen nichts an;
  `verstehen.py` fragt im Direktaufruf zuerst `$LBHOMEDIR`. Auf einem
  LoxBerry ändert sich nichts — dort liegt `general.json` immer.
- **Dasselbe in der Oberfläche und in `bin/sp_notify.php`.** Die Bibliothek
  `sp_lib.php` suchte die Wurzel ebenfalls ohne `general.json`, nahm jedes
  gesetzte `LBHOMEDIR`, sobald es ein Verzeichnis war (ein nicht vorhandenes
  blieb sogar stehen), und fiel zuletzt fest auf `/home/loxberry/loxberry`
  zurück. Gemessen am 18.09.2026 in WSL: aus einem ausgepackten Archiv las sie
  die Konfiguration eines fremden Baums, schrieb dort aus dessen Zweitschrift
  eine `sprachsteuerung.json` und lud dessen Sprachdatei; `sp_notify.php` band
  aus einem Archiv unter einem Prüfstand-Rest dessen LoxBerry-Bibliotheken
  ein. Jetzt gilt `LBHOMEDIR` nur, wenn darunter `config/plugins` liegt, die
  Suche verlangt `general.json`, und ohne Wurzel arbeitet die Oberfläche wie
  bisher im Archivmodus auf dem eigenen Ordner; `sp_notify.php` bricht ab.

Gegenproben, vorher wie nachher grün: aus der Installation heraus, aus `/`,
mit und ohne `LBHOMEDIR`, über einen Verweis auf die Wurzel, Neuinstallation,
Minutentakt ohne Protokollordner, die Upgrade-Marke mit ihren 300 s Vorlauf.
Nicht am Gerät gemessen.

## Neu in 0.11.8

- **Ein Update beendet keinen fremden Prozess mehr.** `preupgrade.sh` schickte
  bis 0.11.7 beide Signale — erst das weiche, zwei Sekunden später das harte —
  ungeprüft an die Zahl aus `dienst.pid`. Prozessnummern werden aber
  wiederverwendet: liegt die Datei von einem früheren Lauf herum und trägt ihre
  Zahl inzwischen ein anderes Programm, traf es genau dieses.
  **Gemessen am 18.09.2026** in WSL (Wegwerfbaum unter `/tmp`): ein Prozess
  `sleep 600`, der mit dem Plugin nichts zu tun hat, seine Nummer in
  `dienst.pid` — das Hakenskript meldete `<INFO> Laufender Dienst angehalten.`
  und der fremde Prozess war tot.
  Seit 0.11.8 wird vor **jedem** Signal argumentweise geprüft, wem die Nummer
  gehört: `argv[0]` muss ein Python sein und `argv[1]` genau der eigene
  Dienstpfad. Gehört sie einem anderen, wird nichts beendet, die PID-Datei
  aufgeräumt und das im Protokoll gesagt. Auch vor dem harten Signal wird
  erneut nachgesehen — in den Sekunden davor kann der Dienst enden und seine
  Nummer weitergehen.

- **Dieselbe Prüfung an allen Stellen der Linie.** `uninstall/uninstall`
  verglich nur `argv[1]`; ein `vim <dienstpfad>` oder ein Sicherungslauf mit
  dem Pfad als erstem Argument wäre damit als „der Dienst" durchgegangen.
  `postinstall.sh` suchte mit `pgrep -f` über die **ganze** Befehlszeile —
  gemessen hat das ein `tail -f <dienstpfad>` desselben Benutzers getroffen und
  beendet. Und die Oberfläche entschied mit einem `strpos` über den Dateinamen;
  sie meldete denselben `tail`-Prozess als laufenden Dienst, und mit ihr die
  Statuszeile, der Reiter *Test* und der Endpunkt (`OK=1`). Alle drei prüfen
  jetzt argumentweise. `bin/dienst.sh` tat das schon vorher und ist unverändert.

- **Ein Dienst ohne PID-Datei geht beim Update mit.** Er kann von Hand
  gestartet worden sein oder die Datei verloren haben; bis 0.11.7 lief er durch
  das ganze Update weiter und schrieb in den Datenordner, den der Installer
  gerade abräumt (nachgestellt: hinterher lief noch einer). `preupgrade.sh`
  sucht ihn jetzt über `/proc`, pfadgenau und nur beim Benutzer des Dienstes,
  und meldet, wenn es einen gab. `postinstall.sh` hat diesen Durchgang seit
  0.11.7 — zwischen beiden liegt rund eine Minute, in der bisher nichts prüfte.

Der Prüfstand dazu steht unter `Pruefung-Sprachsteuerung-0.11.8/`: 20 Fälle,
vorher 16 rot, nachher 0 rot, jede Korrektur einzeln zurückgebaut.

## Neu in 0.11.7

- **Verlauf, Messreihe und Ansagezeiten überstehen ein Update jetzt auch dann,
  wenn der Dienst mitten in der Installation schon läuft.** Der LoxBerry legt
  die Cron-Datei des Plugins an, bevor `postinstall.sh` läuft (am Gerät an
  einem anderen Plugin 52 s vorher gemessen). Startet der minütliche Wächter
  in dieser Lücke den Dienst und verarbeitet der einen Satz, legt er
  `verlauf.json` selbst an. Bis 0.11.6 holte `postinstall.sh` eine gesicherte
  Datei nur zurück, wenn die Zieldatei fehlte oder leer war — sie sprang dann
  nicht an, löschte die Sicherung trotzdem, und der Verlauf war fort. In WSL
  nachgestellt (17.09.2026). Seit dieser Fassung verhindert die Sperrmarke
  (nächster Punkt) den Start in der Lücke überhaupt; die bedingungslose
  Rückholung bleibt als zweite Sicherung.
- **Während einer Installation startet der Dienst nicht mehr.** `preupgrade.sh`
  legt als Erstes die Marke `data/plugins/<ordner>.upgrade_laeuft` mit der
  Unixzeit neben den Datenordner. Solange sie gilt, beenden sich
  `bin/dienst.sh start` und der minütliche Wächter ohne Start;
  `postinstall.sh` hält bei liegender Marke auch einen Dienst an, der keine
  PID-Datei mehr hat (die löscht der Installer mit dem Datenordner), und
  entfernt die Marke, bevor der Wächter wieder starten darf — auch dann, wenn
  die Installation vorher mit einem Fehler abbricht. Älter als eine Stunde
  oder unlesbar gilt sie nicht: eine abgebrochene Installation darf das Plugin
  nicht dauerhaft stilllegen. `uninstall` räumt sie weg. Nachgestellt
  (17.09.2026): ohne Marke liefen nach einem Update zwei Dienste, mit Marke
  genau einer, und ein in der Lücke gesprochener Befehl bleibt in der
  Warteschlange und wird nach der Installation verarbeitet, statt verloren zu
  gehen.
- **`preupgrade.sh` schreibt den Zeitpunkt in die Sicherung.** Ist er höchstens
  eine Stunde alt, stammt die Sicherung aus diesem Vorgang, und
  `postinstall.sh` holt jede Datei daraus zurück, ohne nach dem Inhalt der
  Zieldatei zu fragen.
- **Eine liegengebliebene Sicherung spielt nichts mehr ein.** Fehlt der
  Zeitpunkt, ist er älter als eine Stunde oder liegt er in der Zukunft, stammt
  die Sicherung nicht aus diesem Vorgang — sie kann von einer Deinstallation
  übrig sein, die nicht aufgeräumt hat, oder von einem Update vor Monaten.
  Bis 0.11.6 füllte sie damit noch, was im Datenordner fehlte oder leer war;
  das legte alten Verlauf über eine frische Installation. Jetzt wird daraus
  nichts eingespielt: sie bleibt unberührt liegen, und das
  Installationsprotokoll nennt sie einmal mit `<WARNING>` samt Ablageort.
  `uninstall` entfernt sie, damit sie gar nicht erst liegenbleibt.
- **Die Sicherung bleibt liegen, wenn eine Rückholung scheitert.** Bis 0.11.6
  wurde sie auch dann gelöscht; jetzt nennt das Protokoll die Datei mit
  `<WARNING>` und den Ort der Sicherung, von dem sie sich von Hand
  zurückkopieren lässt.
- **Die Selbstheilung der Einstellungen entscheidet nach Inhalt.** Bis 0.11.6
  sprang sie nur an, wenn `sprachsteuerung.json` fehlte, leer war oder `{}`
  enthielt. Eine abgeschnittene Datei — nicht leer, aber unlesbar — ging daran
  vorbei: die Oberfläche las die blanken Vorgaben, würfelte ein **neues
  Aktionstoken** und schrieb es samt Zweitschrift; das alte Token war weg, und
  jeder virtuelle Eingang im Miniserver bekam HTTP 403. Jetzt gilt eine
  Konfiguration als leer, wenn sie sich nicht als Objekt lesen lässt **oder
  kein Aktionstoken trägt**; geheilt wird nur aus einer Zweitschrift, die
  selbst eines hat, und der vorherige Inhalt bleibt als
  `sprachsteuerung.json.kaputt` (0600) daneben liegen. Dasselbe gilt für die
  Satzdatei: eine Datei ohne `regeln` und ohne `ziele` wird aus der
  Zweitschrift geholt, ein bewusst geleerter Regelsatz bleibt stehen.
- **Die Zweitschrift wird nie durch einen Stand ohne Inhalt ersetzt.**
  Speichern die Einstellungen oder die Sätze einen Stand, dem das
  Aktionstoken beziehungsweise `regeln`/`ziele` fehlt, während die
  Zweitschrift sie führt, wird die Zweitschrift nicht erneuert; gespeichert
  wird trotzdem, und das Protokoll sagt, warum der Rückweg stehen geblieben
  ist. Bauart wie Intercom 2.2.11 und GardenaSmartSystem 1.2.9.

Unverändert bleibt die Rückholung der Einstellungen und der Satzdatei: die
Oberfläche holt beide in der Lücke aus derselben Zweitschrift, die auch
`postinstall.sh` benutzt; nachgestellt ging dabei nichts verloren — weder beim
bloßen Öffnen der Seite noch beim Speichern. Die Seite bleibt deshalb während
einer Installation bedienbar; ein Vergleich mit Intercom, wo sie in derselben
Lage gesperrt wird, ist gemessen und fiel hier anders aus.

## Neu in 0.11.5

- **Zustände bleiben jetzt im Broker stehen (`retain`).** Bis 0.11.4 ging
  jedes Thema flüchtig hinaus. Nach einem Neustart des Miniservers oder des
  MQTT-Gateways standen die virtuellen Eingänge in Loxone deshalb leer, bis
  der nächste Herzschlag kam. Das entspricht nicht dem Hausstandard und war
  auch nicht nötig: **am Gerät gemessen (13.09.2026)** nimmt der UDP-Eingang
  des Gateways das Befehlswort `retain` an — die so gesendeten Themen lagen
  danach zurückbehalten im Broker, die mit `publish` gesendeten nicht.
- **Die Entscheidung fällt je Thema, nicht je Sendevorgang.** Der Herzschlag
  schickt Lebenszeichen *und* Zustände in einem Aufruf; wer am Aufruf
  entscheidet, macht entweder das Lebenszeichen zurückbehalten (falsch) oder
  die Zustände flüchtig (auch falsch). Die Tabelle steht in
  `templates/vorgaben.json` — **einmal** für den Dienst und die Oberfläche,
  aus demselben Grund wie die Vorgabenliste selbst.
  - *zurückbehalten:* der zuletzt verstandene Satz samt Zeitstempel
    (`satz`, `absicht`, `aktion`, `ziel`, `wert`, `einheit`, `quelle`,
    `mikrofon`, `zeit`), sein Ergebnis (`antwort`, `ok`, `grund`), die
    Themen des Ziels (`<Thema>/aktion`, `<Thema>/wert`) und der Zustand der
    Anlage (`mikrofone`, `bereit`, `dienste_ok`, `dienste_gesamt`, `regeln`,
    `ziele`, `ruhe`).
  - *flüchtig:* das Lebenszeichen (`online`, `ts`) — zurückbehalten stünde es
    für immer auf „lebt"; der Messwert `letzter_satz_alter`; und die `ansage`,
    weil der Textgenerator in Loxone sie sonst nach jedem Neuverbinden noch
    einmal vorlesen würde.
  - Ein Thema **ohne** Eintrag geht flüchtig, und ein **leerer** Wert geht
    immer flüchtig: eine leere Nutzlast löscht ein zurückbehaltenes Thema im
    Broker.
- **Die Thementabelle im Reiter MQTT hat eine dritte Spalte „zurückbehalten".**
  Damit steht beim Anlegen eines virtuellen Eingangs daneben, ob der Wert nach
  einem Neustart sofort da ist. Der Vorbehalt „ob das Gateway die Werte behält,
  ist nicht gemessen" ist damit hinfällig und durch das Messergebnis ersetzt.
- **Drei verschluckte Fehlermeldungen im Installationsskript.** Scheiterte der
  Ladeversuch von `wyoming` oder `aioesphomeapi`, stand im Installations-
  protokoll, *dass* es nicht geht — nirgends *warum*; Pythons Meldung ging nach
  `/dev/null`. Sie wird jetzt eingefangen und eingerückt ausgegeben. Dasselbe
  gilt für eine virtuelle Umgebung, die nicht mehr antwortet und deshalb neu
  angelegt wird. Zusätzlich nennt jede geglückte Prüfung, **woher** geladen
  wurde, und die Fassungen aller Pakete stehen am Ende im Protokoll.

Kein Verhalten geändert hat sich für jemanden, der MQTT abgeschaltet hat.

## Neu in 0.11.3

- **Der Reiter Test sagt jetzt, ob die MQTT-Veröffentlichung dieses Plugins
  eingeschaltet ist.** Bis 0.11.2 stand dort nur der Zustand des MQTT-Gateways
  von LoxBerry — das ist eine Aussage über den LoxBerry, nicht über dieses
  Plugin. Wer die Veröffentlichung ausgeschaltet hatte, sah trotzdem einen
  grünen Haken und konnte am Reiter nicht erkennen, dass nichts an den Broker
  geht. Die neue Zeile steht vor der Gateway-Zeile und ist **grau**, wenn
  ausgeschaltet — das ist eine Entscheidung, kein Fehler. Anlass: derselbe
  Befund an BatterieBMS 0.9.17, dort am Gerät gemessen (`Regeln/04`).

Zwei Wörter in den erzeugten Loxone-Vorlagen: „fuer" und „ueber" heißen jetzt
„für" und „über". Der Paketname `aioesphomeapi` in der Hilfe bleibt, wie er
ist — das ist kein deutsches Wort, sondern der Name eines Python-Pakets.

### Der Dienst konnte sein Protokoll verlieren, ohne dass es auffiel

`log/plugins` liegt auf einer Ramdisk (`/dev/zram0`). Wird sie geleert — beim
Neustart, durch LoxBerrys `log_maint`, oder von Hand —, ist die Datei fort. Ein
`RotatingFileHandler`, der sie beim Start **einmal** geöffnet hat, schreibt
danach bis zum nächsten Neustart in einen gelöschten Inode: keine
Fehlermeldung, keine Datei, kein Hinweis. Auch die Rotation greift dann nicht
mehr.

Diese Fassung benutzt deshalb `WachsameRotation` in `bin/sprachsteuerung_dienst.py` — einen
umlaufenden Handler, der vor jeder Zeile Gerätenummer und Inode vergleicht und
nötigenfalls neu öffnet. Die Standardbibliothek hat für den einen Fall den
`WatchedFileHandler` und für den anderen den `RotatingFileHandler`, aber
nichts, was beides kann; deshalb die eigene Klasse.

Auf dem LoxBerry geeicht, vier Prüfungen und in beide Richtungen: schreiben,
nach dem Löschen weiterschreiben, Umlauf bei Überlänge, nach dem Umlauf erneut
löschen. Mit dem alten Handler ist die Zeile nach dem Löschen verloren und
bleibt es, mit dem neuen steht sie in der wieder angelegten Datei. Auf einem
Windows-Arbeitsplatz lässt sich das nicht messen — dort kann eine offene Datei
gar nicht gelöscht werden.

Aufgefallen ist die Bauart am Heimkino-Plugin, dessen Dienst sieben Stunden
ohne Protokolldatei lief, und am laufenden Gerät belegt: der
Midea2Lox-Dienst hielt `midea2lox.log (deleted)` offen, während unter
demselben Namen längst eine neue Datei fortgeschrieben wurde — von außen sah
das Plugin gesund aus. Elf Linien tragen dieselbe Bauart; alle elf sind am
06.09.2026 nachgezogen worden.


## Neu in 0.11.2

Vier Punkte an der ESPHome-Anbindung, alle an den Quellen nachgemessen.
Drei davon haben dieselbe Form: **das Gerät sagt es selbst, und das Plugin
hat angenommen.**

* **Das Tor sperrte ein Gerät aus, für das der Weg gebaut ist.**
  `get_feature_flags()` setzt `SPEAKER` bei einem Lautsprecher und
  `ANNOUNCE` bei einem Media Player — zwei **unabhängige** Bedingungen. Ein
  Gerät mit bloßem Media Player meldet `ANNOUNCE` ohne `SPEAKER` und wurde
  abgewiesen, obwohl der Media-Player-Zweig neunzehn Zeilen tiefer für es
  gearbeitet hätte. An der zweiten Stelle stand außerdem die nackte `2`
  statt `VF.SPEAKER`.
* **Die WAV war auf 16 kHz festgenagelt.** Das ist `SAMPLE_RATE_HZ` der
  Firmware und gilt für den **API-Strom**, nicht für den Media Player. Der
  meldet selbst, was er annimmt: `MediaPlayerInfo.supported_formats` mit
  `format`, `sample_rate`, `num_channels`, `sample_bytes` und `purpose`
  (`ANNOUNCEMENT` oder `DEFAULT`) — die einzige Nachricht im ganzen API mit
  einem Ratenfeld. Das Plugin liest sie jetzt und schreibt die Datei damit;
  meldet das Gerät nur Formate, die sich hier nicht erzeugen lassen, sagt
  es das, statt eine Datei hinzulegen, die niemand lesen kann.
* **Der Media-Player-Weg meldete Erfolg, ohne einen zu haben.** „Die Adresse
  ist rausgegangen" ist keine Auskunft darüber, ob sie gespielt wurde — das
  ist der grüne Haken von 0.9.11, eine Ebene tiefer. Die Firmware sagt es:
  `VoiceAssistantAnnounceFinished`, gesendet aus dem
  `STREAMING_RESPONSE`-Zweig und aus `start_playback_timeout_()`. Der
  zugehörige Rückruf fehlte im `subscribe`-Aufruf; er ist jetzt da, und der
  Weg wartet die Dauer der Antwort plus Zuschlag darauf.
  *Ebenfalls gemessen:* `success` steht an **beiden** Sendestellen fest auf
  `true` — der Wert trägt also keine Auskunft. Das **Ankommen** trägt sie.
* **Die unaufgeforderte Ansage ist besser begründet, als der Kommentar
  sagte.** Der `TTS_END`-Zweig prüft den Zustand **nicht**: er setzt bei
  `local_output_` bedingungslos `STREAMING_RESPONSE`, gleich aus welchem
  Zustand heraus — und `local_output_` wird sowohl von `set_speaker()` als
  auch von `set_media_player()` gesetzt. Ein ruhendes Gerät sollte den Strom
  also annehmen. Gemessen ist das nicht, aber es ist kein blinder Versuch
  mehr.

## Neu in 0.11.1

0.11.0 hat den ESPHome-Weg gegen das **Klientenpaket** gemessen. Das war
die halbe Quelle. Die andere Hälfte liegt in der **Firmware**
(`esphome/components/voice_assistant/voice_assistant.cpp`, gemessen an
2026.8.2) — und dort steht, dass jedes Ereignis bestimmte Werte trägt und
die Firmware bei einem leeren Wert **aussteigt**:

```
STT_END   ohne "text"  -> return
TTS_START ohne "text"  -> return  VOR  speaker_->start()
TTS_END   ohne "url"   -> return  VOR  set_state_(STREAMING_RESPONSE)
```

`STREAMING_RESPONSE` ist der einzige Zustand, in dem der Lautsprecherpuffer
geleert wird. In 0.11.0 gingen die Ereignisse **ohne** Daten hinaus — mit
der Begründung, die Schlüsselnamen seien nicht nachlesbar. Sie sind es, nur
im anderen Haus. Die Folge: das Audio kam an, landete im Puffer, und nichts
davon erreichte je den Lautsprecher.

Drei Dinge sind daran berichtigt:

* **Die Ereignisse tragen ihre Werte** — `text` in `STT_END` und
  `TTS_START`, `url` in `TTS_END`, `conversation_id` in `INTENT_END`,
  `code`/`message` in `ERROR`.
* **Die Reihenfolge ist umgedreht:** `TTS_START` → `TTS_END` → Audio.
  Der Zustandswechsel muss **vor** die Blöcke, sonst füllt sich ein Puffer,
  den niemand leert.
* **Das Audio wird getaktet.** Der Lautsprecherpuffer der Firmware ist
  `16 * RECEIVE_SIZE` = 16384 Byte, bei 16 kHz Mono 16 Bit also 0,512
  Sekunden. Eine ganze Antwort ohne Pause hinterherzuschicken ergibt
  „Cannot receive audio, buffer is full" — man hörte den Anfang eines
  Satzes. Getaktet wird gegen eine Uhr mit festem Vorlauf; damit ist die
  Puffermenge unabhängig von der Länge der Antwort begrenzt. Gemessen:
  höchstens **9017** statt **158842** Byte.

Dazu die Unterscheidung, die das Gerät selbst meldet: `ANNOUNCE` wird genau
dann gesetzt, wenn ein **Media Player** am `voice_assistant` hängt. Dann
holt sich das Gerät die Antwort über die Adresse aus `TTS_END`, und das
Plugin streamt **nicht** zusätzlich — sonst hörte man sie zweimal. Für
diesen Fall legt der Dienst die Antwort als WAV unter
`webfrontend/html/plugins/<ordner>/ansagen/<zufall>.wav` ab; der Name ist
nicht zu erraten, und die Datei wird nach fünf Minuten abgeräumt.
Geschrieben wird sie vom **Dienst** — der unangemeldete Endpunkt schreibt
weiterhin nichts.

**Zum Wyoming-Weg:** die Satelliten*implementierung* `wyoming-satellite`
ist seit dem 27.01.2026 archiviert, das **Protokoll** und die Dienste
(Whisper, Piper, openWakeWord) sind es nicht. Der Wyoming-Weg bleibt
deshalb unangetastet; er wird nur keine neuen Satelliten mehr bekommen.

## Neu in 0.11.0

**Der ESPHome-Weg ist fertig gebaut** — und der Anlass dafür war ein
Befund, der schwerer wiegt als die Lücke, die gesucht wurde. Gemessen am
03.09.2026 gegen das Originalpaket `aioesphomeapi` 46.3.0:

* **Von 0.10.0 bis 0.10.2 konnte dieser Weg überhaupt nichts tun.**
  `subscribe_voice_assistant` reicht das Ergebnis der drei Rückrufe an
  `create_eager_task()` weiter — die verlangt eine Koroutine. Gemessen:
  `create_eager_task(0)` endet mit `TypeError: a coroutine was expected,
  got 0`. Die Rückrufe waren gewöhnliche Funktionen. Dazu nahm `hoeren()`
  ein Argument, während die Bibliothek zwei übergibt. Der Fehler fiel
  *innerhalb* des Nachrichtenrückrufs an, das Gerät bekam nicht einmal die
  Fehlerantwort. Ein eingetragenes Gerät bekam einen grünen Haken, weil sein
  Port offen war.
* **Es ging kein einziges Ereignis zurück.** Ein ESPHome-Gerät erwartet
  nach dem Weckwort `run_start`, `stt_start`, `stt_end`, `intent_start`,
  `intent_end`, `tts_start`, `tts_end`, `run_end`. Ohne sie hält es sich für
  dauerhaft mitten in einer Anfrage: der Leuchtring dreht weiter, und es
  kommt nicht in den Ruhezustand zurück. Das `run_end` steht jetzt im
  `finally` — auch ein Abbruch und ein Fehler beenden den Lauf sauber.
* **Die Antwort kam nicht aus dem Gerät.** `ansage_ausgeben()` kannte nur
  die Wyoming-Satelliten; ein Gerät mit Lautsprecher bekam nie einen Ton.
  Jetzt geht die Antwort über `tts_stream_start` → Audio →
  `tts_stream_end` auf den Lautsprecher des Geräts, in das hineingesprochen
  wurde — und eine Ansage von außen erreicht es ebenso.
* **Ob das Gerät einen Lautsprecher hat, wird gelesen, nicht angenommen:**
  aus `voice_assistant_feature_flags_compat()`. Meldet es keinen, sagt das
  Plugin das, statt ins Leere zu senden.

Dazu die zwei Befunde, die für 0.10.3 vorbereitet waren und hier mit
einfließen: der **lautlose Ausfall des Weckworts** (ein abgebrochener
Lesevorgang ließ den Wyoming-Strom entgleisen) und die **Blockade der
Ereignisschleife** während der Satzverarbeitung. Beides steht unten.

**Was weiterhin niemand gemessen hat:** ob eine echte Voice PE die
Ereignisfolge so annimmt, ob sie den zurückgeschickten Ton abspielt, und ob
16 kHz die Rate ist, die ihre Firmware erwartet. Für die Datenfelder der
Ereignisse gibt es im Paket keine einzige festgelegte Bezeichnung — sie
gehen deshalb **ohne** Daten hinaus; aus dem Wartezustand holt das Gerät die
Reihenfolge, nicht der Inhalt.

## Neu in 0.10.3 (in 0.11.0 enthalten, nie einzeln veröffentlicht)

Zwei Befunde, die 0.10.2 bewusst offen gelassen hatte, weil sie hier nicht
messbar waren. Seit dem 03.09.2026 sind sie es — das Originalpaket
`wyoming` liegt jetzt in einer eigenen Prüf-venv, und damit lassen sich
beide Fälle nachstellen, ohne dass ein Mikrofon im Raum steht.

* **Das Weckwort konnte lautlos ausfallen.** `Wortwecker.fuettern()` sah
  nach jedem Audioblock mit einer Frist von einer Millisekunde nach, ob
  schon ein Treffer dasteht. `async_read_event` liest ein Ereignis aber in
  bis zu **drei** Zügen (Kopfzeile, `data`, `payload`) — gemessen am
  Quelltext von wyoming 1.10.2. Fiel der Abbruch dazwischen, war die
  Kopfzeile aus dem Puffer verbraucht und der Rumpf stand noch darin: der
  nächste Lesevorgang begann mittendrin, `async_read_event` schluckte den
  Fehler und lieferte `None`, und daraus wurde ein stilles `return False`.
  Das Weckwort war ab diesem Augenblick tot, das Mikrofon speiste weiter
  Audio hinein, und gemeldet wurde nichts. Gegen einen Wortwecker aus
  Attrappe, der das Ereignis geteilt schickt, wird es in 0.10.2 **nie**
  erkannt und in 0.10.3 immer. Der Lesevorgang läuft jetzt durch und wird
  nur angesehen; bricht die Gegenstelle ab, wird die Verbindung neu
  aufgebaut statt wirkungslos offen gehalten.
* **Die Ereignisschleife blockierte während der Satzverarbeitung.** Die
  Kette unter `satz_verarbeiten` ist restlos synchron — mit `ast` über 28
  erreichte Funktionen nachgemessen — und enthält vier Netzabrufe mit
  zusammen bis zu rund 153 Sekunden Zeitschranke. Solange ein Satz lief,
  wurde kein anderes Mikrofon bedient, keine Warteschlange gelesen und kein
  Herzschlag geschickt; die Lesefrist der übrigen Satelliten steht auf 30 s.
  Die Verarbeitung läuft jetzt in einem Arbeitsfaden, unter einer Sperre,
  die die bisherige Reihenfolge erhält: weiterhin genau ein Satz zur Zeit.
  Gemessen mit einem mitzählenden Herzschlag — vorher 0 Schläge während
  der Verarbeitung, nachher 35 von 40.

Beide Prüfstücke liegen unter `Pruefung-Sprachsteuerung-0.10.3/` und sind
gegen 0.10.2 geeicht.

## Neu in 0.10.2

Eine Durchsicht Zeile für Zeile, mit vier kritischen Zuarbeiten. Das
Freigabetor war vorher grün (14 Prüfungen, 0 Beanstandungen) — grün heißt
nicht fehlerfrei. Die schwersten vier standen dort, wo kein Werkzeug
hinsieht:

* **Der Reiter Einstellungen speicherte gar nichts.** Er führt zwei
  Formulare, beide mit demselben Merkmal `speichern`; der Speichern-Knopf
  sitzt im zweiten. Die Felder des ersten kamen nie mit, der Handler
  behandelte „fehlt" wie „leer" und wies neun davon ab — und weil er nur
  speichert, wenn die Beanstandungsliste leer ist, blieb **alles** stehen.
  Jedes Formular trägt jetzt ein Kennzeichen, und der Handler fasst nur an,
  was wirklich mitgeschickt wurde.
* **Die Reiterumschaltung ohne Neuladen war tot.** Der Reitername ging
  maskiert in den Skriptblock; in einem `<script>`-Element löst der Browser
  keine Entitäten auf. Das war ein Syntaxfehler, und er nahm den einzigen
  Skriptblock der Seite mit. Aufgefallen ist es nie, weil der Server
  `sm-active` selbst setzt und die Seite deshalb bedienbar blieb.
* **Die Satzmuster und Ziele überlebten kein Update.** Die Zweitschrift lag
  richtig neben dem Plugin-Ordner — nur legte `postinstall.sh` die Vorlage
  an, *bevor* es zurückspielte, und danach war die Datei weder leer noch
  `{}`. Ebenso verloren gingen der Sollmerker (der Dienst blieb nach jedem
  Update stehen, ohne dass irgendetwas es meldete) und die
  heruntergeladenen Modelle, mehrere Gigabyte.
* **Der Reiter Test brach unter PHP 8 mitten in der Tabelle ab.** Ein
  `sprintf` bekam ein Argument zu wenig; unter PHP 7.4 stand dort ein Haken
  ohne Text, unter PHP 8 ein `ArgumentCountError`.

Dazu drei Prüfzeilen, die auf jeder Installation ein Kreuz zeigten, ohne
dass etwas falsch war; ein Steuerzeichen in `postinstall.sh`, das die
englischen Beispielsätze unerreichbar machte; ein Platzhalter, der den an
Loxone gesendeten Befehl überschreiben konnte; und die Baustein-Liste, die
das MQTT-Präfix als festen Text führte, obwohl es einstellbar ist.

Die Prüfstücke dazu liegen unter `Pruefung-Sprachsteuerung-0.10.2/` und
sind gegen den kaputten Stand geeicht: jedes wird rot, wenn man die
Korrektur zurückbaut.

## Neu in 0.10.1

Kein eigener Durchgang, sondern der hausweite vom 31.08.2026: `bin/dienst.sh`
steigt selbst von root ab (kein `sudo` mehr in der Anleitung), und der Text
zum MQTT-Abo unterscheidet jetzt Gateway V1 und V2, statt den V1-Satz
unbedingt hinzuschreiben.

## Neu in 0.10.0

0.10.0 ist zum größeren Teil **keine Erweiterung, sondern das Fertigbauen von
Dingen, die schon versprochen waren.** Vier davon meldeten Erfolg und taten
nichts — die unangenehmste Sorte Lücke.

### Was versprochen war und jetzt wirkt

**`aktion=sprechen` erzeugt keine Stille mehr.** Bis 0.9.11 rief die
Warteschlange Piper auf, rechnete aus der Antwort die Audiodauer aus — und warf
die Audioblöcke weg. Es ging weder etwas an einen Satelliten noch an den Music
Server. Loxone bekam `SET;OK=1;…Sprachausgabe erzeugt: 1,80 s Audio`, und im
Haus blieb es still. Die Ansage geht jetzt über den eingestellten Antwortweg
hinaus, wahlweise in eine bestimmte Zone (`&zone=4`) oder an ein bestimmtes
Mikrofon (`&mikrofon=Küche`).

**Der Wortwecker wird angesprochen.** Der Container wurde angelegt, gestartet,
im Selbsttest geprüft und mit `--preload-model` versorgt — und nie befragt. Wer
ein Mikrofon ohne eigenen Wortwecker anschloss, bekam einen grünen Haken und ein
Mikrofon, das nicht reagiert. Verlangt ein Satellit die Verarbeitung ab der
Stufe `wake`, läuft sein Audio jetzt durch openWakeWord, und erst ein Treffer
startet die Aufnahme. Antwortet der Wortwecker nicht, wird ohne Weckwort
aufgenommen **und das gesagt** — ein stummes Mikrofon wäre die schlechtere
Antwort.

**ESPHome-Mikrofone haben einen Audioweg.** Bis 0.9.11 wurde verbunden,
`device_info()` geholt und dann in einer Schleife eine Sekunde geschlafen. Kein
Rückruf, kein Audio, kein Satz. Jetzt werden die Rückrufe der
Voice-Assistant-Schnittstelle bedient. **Ob der Audioweg an einem echten Gerät
trägt, ist mangels Gerät nicht gemessen** — der Selbsttest sagt das jetzt auch
so, statt einen grünen Haken zu zeigen, weil ein Port offen ist.

**Die Anlage kann Fragen beantworten.** Die mitgelieferte Regel „wie warm ist es
im …" trug einen **leeren** Antworttext; auf die Frage blieb die Anlage stumm,
und zwar ohne Fehlermeldung. Gleichzeitig las `miniserver_rufen()` die Antwort
des Miniservers bereits ein und warf sie weg. Ein Ziel kann jetzt ein Feld
`url_lesen` tragen; was dort steht, setzt der Platzhalter `{istwert}` in den
Antworttext ein.

**`{rest}` kommt an, `neu_laden` tut etwas.** Der Platzhalter war an drei
Stellen angekündigt, wurde vom Ausdruck aufgesammelt und dann verworfen — ein
Muster wie `sag mir {rest}` griff und kam leer an. Jetzt wird **jede** benannte
Gruppe durchgereicht und steht im Antworttext zur Verfügung. Die
Warteschlangen-Aktion `neu_laden` meldete „wird beim nächsten Satz neu gelesen"
und tat nichts; niemand setzte sie ab. Jetzt lädt sie wirklich neu und nennt die
Beanstandungen. Die Datei `zustand.json` wurde bei jedem Satz geschrieben und
von niemandem gelesen — sie ist entfallen.

**Der Modus „Originaler Loxone Audioserver" ist keine Sackgasse mehr.** Er hatte
keinen Ausgabeweg; wer ihn wählte, hatte den Loxone-Antwortweg faktisch
abgeschaltet. Der Text geht jetzt über das Thema `<präfix>/ansage` hinaus, das
in Loxone Config am Textgenerator hängt.

### Die Wache vor der Stimme

**Ruhezeit.** Das Ansageverfahren dieses Plugins ist die feldgleiche Übernahme
aus dem Abfuhrkalender — übernommen wurde der Adressbau, **nicht die Wache
davor.** Ohne sie konnte jeder Loxone-Baustein um drei Uhr nachts das Haus reden
lassen. Es gibt jetzt ein Nachtfenster, das auch für den Lautsprecher des
Mikrofons gilt; ein Alarm übergeht es mit `&dringend=1`, und Loxone kann die
Ansagen über `aktion=ruhe&wert=1` jederzeit stilllegen.

**Wiederholungsbremse.** Ein Loxone-Baustein in einer Schleife erzeugte beliebig
viele Ansagen hintereinander; die einzige Grenze war die Textlänge. Jetzt gibt
es einen Mindestabstand und eine Tagesgrenze.

**Formular-Merkmal.** `htmlauth/` schützt gegen den unangemeldeten Aufruf, nicht
dagegen, dass der Browser eines angemeldeten Bedieners ein Formular abschickt,
das auf einer fremden Seite steht. Dieses Plugin hat genau die Knöpfe, an denen
das bei Docker NG zugeschlagen hat — *Token neu würfeln* und *Logdatei leeren* —
und hatte den Schutz nicht.

### Was dazugekommen ist

**Der Raum, in dem gesprochen wurde.** Ein Mikrofon kann einen *Raum* (ein
Vorgabeziel) und eine *Zone* tragen. Damit wird aus „mach das Licht im
Wohnzimmer an" schlicht **„mach an"**, gesprochen im Wohnzimmer — und die
Antwort kommt in dem Raum an, in dem gefragt wurde, statt im ganzen Haus. Wer
zugehört hat, steht außerdem in `<präfix>/mikrofon`.

**Kontext über zwei Sätze.** „Licht im Wohnzimmer an" — „heller" — „aus". Ein
genanntes Ziel gilt für eine einstellbare Zeit weiter.

**Verzögerte Befehle.** `mach das Licht in zehn Minuten aus`. Der Befehl wird
vorgemerkt und später ausgeführt.

**Rückfrage bei heiklen Zielen.** Ein Ziel mit `bestaetigen` wird nicht sofort
geschaltet — die Anlage fragt zurück, und erst ein „ja" löst aus. Gedacht für
Tore, Schlösser und alles, was man nicht versehentlich auslöst.

**Zahlwörter und Einheiten.** „auf fünfzig Prozent" trifft jetzt genauso wie
„auf 50". Übersetzt wird nur dort, wo das Muster eine Zahl erwartet — beim
ersten Anlauf wurde global übersetzt, und damit war „schalte das Licht **ein**"
zu „schalte das Licht **1**" geworden.

**Meldungen im Benachrichtigungsbereich.** Störungen gingen ausschließlich in
die eigene Logdatei — auf der Ramdisk, wo niemand hinsieht, solange das Haus noch
reagiert. Ein toter Container fiel erst auf, wenn jemand davorstand und redete.

**Herzschlag.** Über MQTT ging bis 0.9.11 nur etwas hinaus, wenn jemand sprach.
Wer der Hausempfehlung folgt und MQTT als Regelweg nimmt, verlor damit die
komplette Ausfallerkennung: ein totes Mikrofon war von einem stillen Haus nicht
zu unterscheiden.

**Trockenlauf.** *Nur deuten, nicht schalten* — zeigt, welche Regel greift,
welches Ziel getroffen wäre und welche MQTT-Themen geschrieben würden, ohne dass
das Licht angeht. Er braucht keinen laufenden Dienst.

**Sichern und zurückspielen.** Die Satzdatei ist der eigentliche Wert dieses
Plugins und war die einzige Datei ohne Rückfallebene: `sp_saetze()` griff — im
Gegensatz zu `sp_config()` — nie auf die Zweitschrift zurück, obwohl sie brav
angelegt wurde. Dazu ein Herunterladen und Einspielen als Datei; Token,
Miniserver-Adresse und Mikrofon-Schlüssel bleiben absichtlich draußen.

**Ziele aus Loxone übernehmen.** Der Miniserver kennt die Geräteliste
bereits — jeden Baustein mit Raum und Anzeigenamen. Statt sie abzutippen, holt
das Plugin die Strukturdatei einmal ab und legt eine Vorschlagsliste zum
Anhaken vor. Drei Dinge dazu, und sie stehen auch in der Oberfläche: es bleibt
ein *Vorschlag*; die Zugangsdaten werden **einmal benutzt und nicht
gespeichert**; und die Satzmuster bleiben unberührt — es kommen nur Ziele dazu.

**Eine Stimme probehören**, ohne einen Container anzulegen: das Plugin lässt
Piper einen Satz sprechen und liefert das Ergebnis als WAV-Datei aus.

**Englische Beispielsätze.** `templates/saetze_en.json` liegt bei, und
`postinstall.sh` wählt nach der Oberflächensprache des LoxBerry. Zahlwörter
versteht die Deutung jetzt in beiden Sprachen, einschließlich der englischen
Zweiwortform („seventy five"). Die Oberfläche war seit jeher zweisprachig, das
Verstehen nicht.

**Eine Maske für die Ziele.** Bis 0.9.11 war der Inhalt, den man am häufigsten
anfasst, ein einziges JSON-Textfeld. Der Rohtext bleibt als Expertenweg
darunter stehen.

**Was regelmäßig nicht verstanden wird**, steht jetzt als gezählte Liste im
Reiter Test — mit einem Knopf, der die gehörte Bezeichnung als Alias beim
gewählten Ziel nachträgt.

**Ein befristeter Mitschnitt.** Fünf Gegenstellen, und bei einem verlorenen Satz
zeigte das Protokoll nur das Ergebnis, nicht den Weg. Als Frist, nicht als
Schalter: er schaltet sich selbst ab, weil `log/plugins` auf einer Ramdisk liegt.

**Auswahllisten statt Freitext** für Whisper-Modell, Piper-Stimme, Sprachmodell
und Weckwort. Ein Vertipper wurde bisher gespeichert und schlug erst als
Docker-Fehler auf. Der Knopf *Dienste befragen* zeigt, welche Modelle,
Stimmen und Weckwörter die Container **wirklich** geladen haben.

### Loxone-Anbindung

**`?selftest=1`.** Ein Token muss sich prüfen lassen, **ohne dass etwas
passiert** — bei diesem Plugin wäre die Alternative, das Haus zum Reden zu
bringen oder das Licht zu schalten.

**`?aktion=diag`** liefert einen Klartextbefund samt nummerierten Handgriffen.

**Drei Importdateien statt einer.** Neu sind die Vorlage für den virtuellen
**Ausgang** (Ansage, Satz, Ruhe) und eine Vorlage mit **einem Texteingang je
Ziel**. Bisher standen die Ausgangsbefehle nur zum Abtippen da — die längsten
und fehleranfälligsten Zeichenketten der ganzen Oberfläche.

**Statuszeile und Vorlage haben eine Quelle.** `sp_status_felder()` kannte vier
Felder, die Zeile lieferte sechs: `REGELN` und `ZIELE` kamen in Loxone nie an.
Jetzt sind es neun Felder, und Zeile, Tabelle und Vorlage entstehen aus
derselben Liste. Dazu **realistische Grenzen** je Feld statt pauschal
±2147483647, `MinVal="-1"` überall dort, wo −1 „nicht bekannt" heißt, und die
Attribute, die Loxone Config selbst schreibt: `HintText`, `<Info templateType…>`
und `Unit`.

**Suchmuster mit Semikolon** (`\i;NAME=\i\v`), aus einer Funktion — Loxone nimmt
die erste Fundstelle, und ein Feldname, der Endstück eines anderen ist, würde
sonst vom längeren getroffen.

**Der MQTT-Reiter ist vollständig**: Gateway-Zustand, das einzutragende Abo und
die gesamte Themenliste stehen jetzt dort und nicht mehr verstreut. Und der Satz
„Ohne diesen Eintrag kommt am Miniserver nichts an" hängt an
`Mqtt.Gatewayversion` — unter Gateway V2 gibt es das Eingabefeld nicht mehr, und
der unbedingte Satz schickte jeden V2-Anwender zu einem Feld, das es nicht gibt.

### Kleinigkeiten mit Biss

* **Lebenszeichen zum Satelliten.** Die Lesefrist lag bei 3600 Sekunden. Bricht
  ein WLAN-Mikrofon weg, ohne dass TCP es meldet, zeigte die Oberfläche bis zu
  einer **Stunde** „verbunden". Jetzt 30 Sekunden plus Ping.
* **Nach einem Verbindungsabbruch galten wieder die alten Sätze.** Die Zusage
  „der Dienst liest die Datei von selbst neu" galt nur bis zum ersten Wackler.
* **Mikrofone werden ohne Neustart übernommen.**
* **`OK` und `BEREIT` sind zwei Dinge.** `OK` stand auf „irgendein Mikrofon ist
  verbunden" — eine Anlage ohne Mikrofon, die es geben darf, meldete damit
  dauerhaft Störung.
* **Das Feld „Wartezeit" ging bis 120 und wirkte bis 12.** Die Grenze steht
  jetzt an einer Stelle und im Formular.
* **Die Miniserver-Adresse wird maskiert angezeigt**, und ein versehentlich
  geleertes Feld löscht sie nicht mehr.
* **`{ziel}` fing auch ein reines Leerzeichen.** „mach an" traf damit das Muster
  mit `ziel=" "`, und die Anlage antwortete „Ich kenne kein Gerät mit der
  Bezeichnung .".
* **`hardware.py` misst jetzt alle vier Dienste** und behält die Messreihe —
  ohne sie ließ sich nach einem Modellwechsel nicht sagen, ob es schneller wurde.
* **`templates/modelle.json` beschrieb die eigene Schwelle falsch** („freier"
  statt gesamter Speicher, „unterschritten" statt erreicht).
* **Die Selbstprüfung lief bei jedem Seitenaufbau mit.** Gemessen unter PHP 8.4
  gegen die SDK-Attrappe: **6,36 s je Seite, jetzt 0,08 s.** Die Prüfungen
  laufen nur noch, wenn ihr Reiter offen ist — dort dann vollständig.

### Eine Datei für die Vorgaben

Die Vorgabewerte standen zweimal: als `VORGABEN` im Dienst und als
`sp_vorgaben()` in der Oberfläche. Die Oberfläche kannte 22 Schlüssel, der
Dienst 19. Über die Sprachgrenze hinweg gibt es keine gemeinsame Funktion —
also eine gemeinsame **Datei**, `templates/vorgaben.json`. Der Reiter Test zählt
beide Seiten gegeneinander, und beim Speichern wird die Konfiguration
**vervollständigt**: danach heißt „fehlt" nie mehr „gilt als Vorgabewert".

---

## Der Weg eines Satzes

    Mikrofon ──Wyoming/ESPHome──> Sprachdienst (dieses Plugin)
                                        │
                                  Wortwecker (nur wenn der Satellit keinen hat)
                                        │
                                  Whisper (Container)   „schalte das Licht
                                        │                im Wohnzimmer ein"
                                  Satzmuster ──> Sprachmodell (nur als Auffanglinie)
                                        │
                                  MQTT / HTTP ──> Miniserver
                                        │
                                  Piper (Container) ──> Antwort ins Mikrofon
                                                   └──> Ansage über Music Server

Das Plugin **entscheidet nichts**. Es sagt Loxone, WAS gemeint war —
`aktion=ein`, `ziel=wohnzimmer/licht`. Was daraus wird, macht der Miniserver.
So bleibt die Logik dort, wo sie hingehört, und die Sprachsteuerung ist
austauschbar.

## Was das Plugin an Containern verwaltet

| Container | Abbild | Port | nötig? |
|---|---|---|---|
| Spracherkennung | `rhasspy/wyoming-whisper:3.8.1` | 10300 | ja |
| Sprachausgabe | `rhasspy/wyoming-piper:2.5.2` | 10200 | für Antworten |
| Wortwecker | `rhasspy/wyoming-openwakeword:2.1.0` | 10400 | nur für Mikrofone ohne eigenen |
| Sprachmodell | `ghcr.io/ggml-org/llama.cpp:server-b11371` | 8080 | nein |

Die Fassungen stehen fest in `templates/modelle.json` und ändern sich nur mit
einer Fassung des Plugins. Der Port außen ist der in den Einstellungen; jeder
Container hat Grenzen für CPU, Speicher und Prozesse und höchstens 2 × 10 MB
Protokoll.

Im Reiter *Dienste* richtet **ein Knopf** alles ein: „Sprachdienste
einrichten“ holt die Abbilder, legt die Container passend zur Hardware an und
startet sie — im Hintergrund, die Seite zeigt Schritt und Dauer und je Dienst
eine Ampel (Abbild da / Container läuft / der richtige Dienst antwortet – ein
fremder Dienst auf dem Port wird erkannt). Das Sprachmodell
wird nur angelegt, wenn es in den Einstellungen eingeschaltet ist. Anhalten,
Starten, Entfernen und das Protokoll je Container stehen unter *Einzeln
verwalten*. Die Container werden **ohne** `--network=host` angelegt und binden
ihren Port ausdrücklich auf `127.0.0.1` — sie sind damit aus dem Heimnetz nicht
erreichbar. Sie tragen das Label des Plugins; fremde Container fasst das Plugin
nicht an, auch nicht bei der Deinstallation.

**Docker muss vorhanden sein.** Das Plugin installiert es nicht. Am
einfachsten richtet es das Plugin
[Docker NG](https://github.com/timanders22/LoxBerry-Plugin-Docker-NG) ein;
danach einmal den LoxBerry neu starten. Fehlt Docker, sagen `postinstall.sh`
und der Reiter *Dienste* es, statt später stillschweigend zu scheitern.

## Welches Modell auf welche Hardware

`bin/hardware.py` liest Architektur, Kerne, Arbeitsspeicher und Grafikkarte aus
und schlägt vier Stufen vor (`templates/modelle.json`):

| Stufe | ab RAM | Whisper | Piper | Sprachmodell |
|---|---|---|---|---|
| groß | 15 GB | `small-int8` | `de_DE-thorsten-medium` | Qwen2.5 7B (4,7 GB) |
| mittel | 7 GB | `base-int8` | `de_DE-thorsten-medium` | Qwen2.5 3B (2,0 GB) |
| klein | 3,5 GB | `base-int8` | `de_DE-thorsten-low` | Qwen2.5 1.5B (1,1 GB) |
| winzig | darunter | `tiny-int8` | `de_DE-thorsten-low` | **keins** |

Maßgeblich ist `templates/modelle.json`, nicht diese Tabelle — sie ist eine
Abschrift. Weichen beide ab, gilt die Datei. Gemeint ist der **gesamte**
Arbeitsspeicher, und es gilt die erste Stufe, deren Schwelle **erreicht** ist.

Eine erkannte Grafikkarte wird angezeigt, hebt die Stufe aber nicht: die
Container sind CPU-Fassungen. Kerne und Speicher werden mit den Grenzen eines
Containers bzw. LXC gelesen. Ohne 64-Bit-Userland gibt es keine Container,
mit weniger als zwei Kernen keine Empfehlung für ein Sprachmodell.

### Die Dienste auf einem anderen Rechner betreiben

Das lohnt sich, sobald das Sprachmodell mitspielen soll: auf einem Raspberry
Pi rechnet es auf der CPU, auf einem x86-Rechner mit NVIDIA-Karte nicht.

Das Plugin bleibt dabei auf dem LoxBerry, nur die Container ziehen um. Vier
Felder im Reiter *Einstellungen* entscheiden darüber — `whisper_host`,
`piper_host`, `wake_host`, `llm_host`. Steht dort etwas anderes als
`127.0.0.1`, gilt der Dienst als ausgelagert, und das Plugin

* fasst ihn **nicht** mit Docker an (der Befehl träfe sonst den LoxBerry),
* zeigt statt des Containerzustands, ob unter der Adresse jemand antwortet,
* zeigt die passende Aufrufzeile für den anderen Rechner an,
* und misst mit *Jetzt messen* gegen diese Adresse.

Auf dem anderen Rechner brauchen Sie nur Docker. Wichtig ist die
Portbindung: die hiesigen Container binden bewusst auf `127.0.0.1` und sind
darum von außen unerreichbar — die angezeigte Zeile für den ausgelagerten
Betrieb bindet deshalb ans Netz. Sichern Sie diesen Rechner entsprechend ab;
die Wyoming-Dienste kennen keine Anmeldung.

**Wie schnell die Modelle auf Ihrer Maschine laufen, steht nirgends** — weder
in der Oberfläche noch hier. Solche Zahlen hängen an CPU, Takt, Kühlung und
Speicherbandbreite und wären ohne Ihre Hardware geraten. Der Knopf *Messen*
im Reiter *Dienste* misst stattdessen und behält die letzten zwanzig
Messungen. (Die Zahlen, die weiter oben stehen, sind etwas anderes: sie
messen die Oberfläche gegen die Prüfattrappe, nicht die Sprachdienste.)

## Mikrofone

Zwei Familien, gemischt und gleichzeitig, acht Zeilen in der Tabelle:

- **Wyoming-Satelliten** — das offene Protokoll hinter Home Assistant Voice.
  Alles, was einen Satelliten spricht: die Voice-PE-Hardware, ein Raspberry Pi
  mit `wyoming-satellite`, ein selbstgebautes Mikrofon. Adresse und Port
  genügen.
- **ESPHome-Mikrofone** — direkt über die native API (Port 6053) mit
  Verschlüsselungsschlüssel.

Der ESPHome-Weg ist der **am wenigsten erprobte** Teil. Er läuft deshalb
getrennt, damit ein Fehler dort die Wyoming-Mikrofone nicht mitreißt.

**Raum und Zone lohnen sich.** Im Feld *Raum* steht ein Ziel aus der Zielliste;
es gilt, wenn der Satz selbst keines nennt. Im Feld *Zone* steht die
Music-Server-Zone dieses Raums.

## Wie gedeutet wird

Zuerst Muster (`templates/saetze_de.json`):

    [schalte|mach] {ziel} [an|ein]
    [dimme|stelle] {ziel} auf {wert} [prozent|]
    [schalte|mach] {ziel} in {dauer} [aus|ab]

Eckige Klammern = Alternativen (eine leere Alternative heißt: darf fehlen),
geschweifte Klammern = Platzhalter: `{ziel}` wird gegen die Zielliste samt
Aliasnamen aufgelöst und **darf fehlen** (dann gilt der Raum des Mikrofons),
`{wert}` nimmt eine Zahl als Ziffern oder als Wort, `{dauer}` eine Zeitangabe,
`{rest}` beliebigen Text. Der längste passende Zielname gewinnt, damit
„wohnzimmer" nicht „wohnzimmer decke" verdrängt. Umlaute, Groß-/Kleinschreibung
und Satzzeichen sind egal.

**Die Reihenfolge entscheidet:** es gilt die erste Regel, die passt. Genauere
Muster gehören nach oben — `[schalte|mach] {ziel} [aus|ab]` passt auch auf „mach
das Wohnzimmer in 10 Minuten aus", und der Befehl wäre dann sofort ausgeführt
statt vorgemerkt. Der Selbsttest prüft das und nennt die verdeckte Regel beim
Namen.

Seit 0.12.0 treffen Zielnamen und feste Wörter nur als **ganzes Wort**
(„Motor“ trifft das Ziel „tor“ nicht mehr; „Wohnzimmerlampe“ braucht einen
Alias). Steht eine Zeitangabe im Satz, die keine Regel mit `{dauer}` aufnimmt,
fragt die Anlage nach, statt sofort zu schalten. Verneinungen werden
abgewiesen. Ziele dürfen `min`, `max` und `schritt` tragen; Adressen dürfen
`ms://<nr>/…` (Miniserver aus LoxBerry) und `url_lesen` zusätzlich
`mqtt:<thema>` sein. Timer-Verwaltung, Erinnerungen, relative Befehle und
mehrere Befehle in einem Satz sind eingebaut und brauchen keine Regel in der
Satzdatei.

Passt kein Muster **und** ist das Sprachmodell eingeschaltet, wird es gefragt.
Es muss reines JSON antworten und darf nur Ziele nennen, die in der Liste
stehen — erfundene werden verworfen. Die Muster gehen immer vor: sie sind
schneller und liefern immer dasselbe Ergebnis.

## Loxone spricht auch zurück

Ein virtueller Ausgang kann die Anlage etwas ansagen lassen
(`aktion=sprechen`), ihr einen Satz unterschieben, als hätte ihn jemand
gesprochen (`aktion=satz`), oder die Ansagen stilllegen (`aktion=ruhe`). Die
Vorlage im Reiter *Einbindung in Loxone* baut den Ausgang fertig.

**Fertig verbunden im Musterprojekt.** Die Bausteine der drei Baustein-Listen im Reiter
*Einbindung in Loxone* stehen fertig verbunden auf den Seiten „Sprachsteuerung“ (Zustand),
„Sprachsteuerung Befehle“ (Sprachbefehl → Loxone) und „Sprachsteuerung Ansagen“ (Loxone spricht) im
[LoxBerry-Plugins Musterprojekt](https://github.com/timanders22/LoxBerry-Plugins-Musterprojekt),
einer gemeinsamen Projektdatei mit allen Plugin-Seiten und Vorlagen. Das Musterprojekt nutzt die Vorlagen
„Zustand (Eingang)“ und „Befehle (Ausgang)“; die Sprachbefehle kommen über das MQTT-Gateway.

## Ansagen zusätzlich über ein anderes Gerät (ab Werk aus)

Die Antwort spricht der Lautsprecher des Sprachgeräts, das gefragt wurde.
Im Reiter *Einstellungen* wählt **Art der Audioausgabe** ein weiteres Gerät,
über das Antworten und Ansagen (`aktion=sprechen`) zusätzlich laufen:

| Auswahl | Weg | Einstellung |
|---|---|---|
| aus (ab Werk) | nur die Lautsprecher der Sprachgeräte | – |
| Loxone Music Server (klassisch) | `http://<ip>:7091/audio/grouped/tts/<zonen>/<text>` | Adresse, Port, Zonen, Lautstärke, Sprache |
| MusicServer4Home / Audioserver4Home | URL-Vorlage (ohne Eintrag die MS4H-Vorlage) | wie oben, dazu die Vorlage |
| Originaler Loxone Audioserver | nur der Text im MQTT-Thema `<präfix>/ansage`; die Ausgabe baut man in Loxone Config (Textgenerator am TTS-Eingang) | – |
| Chromecast4lox | MQTT `<cc-präfix>/<lautsprecher>/cmd/tts`, QoS 1, nicht zurückbehalten, Nutzlast = Text | Themenpräfix (ab Werk `chromecast4lox`), Ziel-Lautsprecher oder `alle`; die Lautstärke stellt Chromecast4lox ein |
| Alexa-NG (eigenes Plugin) | `POST http://127.0.0.1:<Webport>/plugins/alexang/index.php`, `aktion=sprechen` | Gerät (leer = Standardgerät), Sprechtoken, Lautstärke (leer = unverändert) |
| Google-Lautsprecher (Chromecast 4 Lox NG) | `POST http://127.0.0.1:<Webport>/plugins/chromecast-4lox-ng/index.php`, `aktion=sprechen` (ab Chromecast 4 Lox NG 1.3.15) | Gerät (leer = Standardgerät), eigenes Sprechtoken, Lautstärke (leer = Ansagelautstärke) |
| Sonos4Lox (eigenes Plugin) | `GET http://127.0.0.1:<Webport>/plugins/sonos4lox/index.php?zone=…&action=say&text=…` | Zone, Lautstärke (leer = unverändert) |
| Eigene Vorlage | URL mit `{ip} {port} {zones} {vol} {lang} {text}` – darüber auch eine vorhandene Alexa-Brücke (Home Assistant, Node-RED) | Vorlage |

**Fällt das Ziel aus, bleibt der bisherige Weg.** Chromecast4lox gilt als da,
wenn `<cc-präfix>/server/online` am Broker `1` ist und es den Lautsprecher
unter `<cc-präfix>/+/type` kennt; die Ansage gilt als angekommen, wenn dort
binnen 10 s `…/tts_active` auf `1` geht. Alexa-NG muss mit `SPRECHEN;OK=1`
antworten. Sonst sprechen die Lautsprecher der Sprachgeräte – auch beim
Antwortweg *nur Loxone* –, das Plugin-Protokoll und eine Benachrichtigung
nennen den Grund, und der Reiter *Test* zeigt die Zeile *Zusätzliche
Ansage* samt Ergebnis der letzten Ansage. Die Ruhezeit gilt für alle Wege,
die Wiederholungsbremse seit 0.12.0 nur für Ansagen aus Loxone; beide sind
kein Ausfall. Sonos4Lox antwortet erst nach der Wiedergabe und meldet keinen
Erfolg; dauert es länger als 30 s, gilt die Ansage als „gesendet, Ausgang
unklar“ – ohne Rückfall, sonst käme sie doppelt.

Je Mikrofon lassen sich Alexa-Gerät, Google-Gerät, Chromecast4lox-Ziel und
Sonos-Zone überschreiben (*Mikrofone* → *Ausgabe dieses Raums*); Antworten
gehen dann dorthin, wo gefragt wurde.

Über Chromecast4lox geht die Ansage absichtlich **nicht** über dessen
UDP-Eingang: der trennt an `;`, und ein Lautsprechername mit Leerzeichen
scheitert. Das **Sprechtoken** von Alexa-NG wird wie ein Kennwort behandelt:
es wird nie angezeigt, steht nicht in der Sicherung und in keiner Adresse
(der Aufruf geht per POST). **Alexa selbst** ist nicht eingebaut – es gibt
keine offizielle lokale Schnittstelle, nur inoffizielle mit
Amazon-Anmeldecookies.

Wer vor dieser Fassung eine Ausgabe eingerichtet hatte, behält sie: ein
gespeicherter Block ohne Angabe der Art gilt weiter als Music Server.

### Google-Lautsprecher über Chromecast 4 Lox NG (ab Werk nicht gewählt)

Die Ansage geht per POST an den Sprech-Endpunkt des Chromecast-Plugins auf
demselben LoxBerry (`127.0.0.1` und der Port des LoxBerry-Webservers; der
Endpunkt nimmt nur Aufrufe von diesem LoxBerry an). Das Sprechtoken steht nur
im Körper der Anfrage, nie in einer Adresse, im Protokoll (dort nur die
Länge des Textes), in der Sicherung oder in einer Benachrichtigung.

- **Einrichten im Chromecast-Plugin** (Reiter *Einstellungen*, Abschnitt
  *Sprachausgabe für andere Plugins*): Haken setzen, Sprechtoken festlegen,
  wahlweise ein Standardgerät. Ruhezeit, Lautstärke-Obergrenze und Gong von
  dort gelten auch für diese Ansagen.
- **Hier:** *Art der Audioausgabe* = Google-Lautsprecher, dazu Gerät (leer =
  Standardgerät; Namen wie in dessen Geräteliste, Kommaliste, `gruppe:<Name>`
  oder `alle`), das Sprechtoken (ein anderes als das von Alexa-NG) und
  wahlweise eine Lautstärke nur für die Ansage.
- **Als gesendet gilt** eine Ansage nur bei HTTP 200 und `SPRECHEN;OK=1` –
  das heißt „dort eingereiht“, nicht „gesprochen“. Gleicher Text binnen 30 s
  (`UNVERAENDERT`) gilt als gesendet; wiederholt wird nichts.
- **Bei Ausfall** (Plugin fehlt oder ist älter als 1.3.15, Token falsch,
  Sprachausgabe dort aus, Dienst läuft nicht, kein Lautsprecher verbunden,
  Gerät unbekannt, Stundengrenze) sprechen die Lautsprecher der Sprachgeräte
  wie bisher. Auf einen anderen Google-Lautsprecher wird nie ausgewichen.
  Protokoll, Benachrichtigung und der Reiter *Test* nennen HTTP-Code und
  `GRUND`. Die Zeile *Zusätzliche Ansage* im Reiter *Test* prüft mit
  `selftest=1` nur das Token und löst nichts aus.
- Anders als *Chromecast4lox (über MQTT)* braucht dieser Weg keinen Broker
  und trägt eine Lautstärke je Ansage; beide Wege sprechen mit demselben
  Plugin.

## Aufbau

    bin/sprachsteuerung_dienst.py  Sprachdienst: Wyoming-Client, Wortwecker,
                              Pipeline, ESPHome, MQTT, Warteschlange, Timer,
                              Selbsttest
    bin/hardware.py           Hardware erkennen, empfehlen, messen
                              (läuft ohne venv)
    bin/verstehen.py          Satzmuster: Deutung und Prüfung
    bin/sp_notify.php         Meldung in den Benachrichtigungsbereich
    bin/dienst.sh             Start, Stopp, Wächter (unter einer Startsperre:
                              zwei gleichzeitige Aufrufe starten einen Dienst)
    cron/cron.01min           minütlicher Wächter
    templates/vorgaben.json   Vorgabewerte und Grenzen — EINE Datei für
                              Dienst und Oberfläche
    templates/modelle.json    Stufen und Container — EINE Datei für
                              Dienst und Oberfläche
    templates/saetze_de.json  Satzmuster und Ziele, deutsch
    templates/saetze_en.json  dasselbe auf englisch - postinstall.sh waehlt
                              nach der Oberflaechensprache
    bin/requirements.txt      feste Paketfassungen der venv (dazu
                              requirements-esphome.txt, freiwillig)
    dpkg/apt                  python3-venv
    webfrontend/htmlauth/     Oberfläche (acht Reiter)
    webfrontend/html/         Endpunkt für den Miniserver, Bibliothek,
                              sp_pruefen.php (Feldregeln für Formular und
                              Sicherung), sprachausgabe.php (gemeinsame
                              Sprachausgabe)

Beide Sprachdateien werden direkt gepflegt; jeder Schlüssel steht in beiden.

Im venv liegen zwei Pakete: **`wyoming`** (Pflicht — das offizielle Paket,
nicht nachgebaut) und `aioesphomeapi` (freiwillig, nur für ESPHome-Mikrofone).

**Zu den Python-Fassungen**, nachgesehen am 06.08.2026: `wyoming` verlangt 3.8
oder neuer, `aioesphomeapi` dagegen **3.11 oder neuer**. Das Plugin selbst
begnügt sich mit 3.9. Auf einem älteren System installiert sich deshalb der
Wyoming-Teil sauber und der ESPHome-Teil nicht — `postinstall.sh` fängt genau
diesen Fall ab und meldet ihn, statt die Installation scheitern zu lassen. In
der Praxis tritt er kaum auf: LoxBerry 3 setzt Debian 12 voraus, und das
liefert 3.11.

## Sicherheit

- Zugangsdaten stehen in einer Konfiguration mit **0600** und werden in der
  Oberfläche **maskiert** angezeigt — Länge zeigen, Inhalt nicht.
- Keine Zugangsdaten auf der Kommandozeile — sie stünden in der Prozessliste.
- Der Endpunkt im unangemeldeten Bereich hat eine **Positivliste** erlaubter
  Aktionen; das Token wird mit `hash_equals` verglichen, und `?selftest=1`
  beantwortet die Tokenfrage, ohne etwas auszulösen. Seit 0.12.0 nimmt er das
  Token auch per POST-Feld `token` oder Kopf `X-Token` (dann steht es in keinem
  Zugriffsprotokoll) und antwortet mit `Cache-Control: no-store`. Seit 0.12.19
  weist er eine Anfrage ab, die das Token mehrfach mit verschiedenen Werten
  trägt (`GRUND=TOKEN_WIDERSPRUCH`).
- **Der Endpunkt schreibt nichts.** Auch ein abgewiesener Aufruf legt keine
  Datei an; alles Schreibende macht der Dienst über die Warteschlange.
- Jedes Formular der Oberfläche trägt ein **Merkmal gegen fremde Absender**,
  seit 0.12.0 abgeleitet aus einem eigenen Geheimnis (`formgeheimnis`, 0600),
  nicht mehr allein aus dem Aktionstoken, das im LAN mitlesbar ist. Eine Prüfzeile im Reiter Test zählt nach, ob
  wirklich jedes es hat.
- Eingaben, die nicht zum Muster passen, werden **abgelehnt und benannt**, nie
  stillschweigend zurechtgebogen.
- Die Container-Ports hören nur auf `127.0.0.1`.
- Die Sicherungsdatei enthält seit 0.12.17 **das Aktionstoken, die
  Miniserver-Adresse und die Mikrofon-Schlüssel** und ist wie ein Kennwort zu
  behandeln. Die **Sprechtoken für Alexa-NG und Chromecast 4 Lox NG** stehen
  nicht darin; eine Sicherung, die eines trägt, wird abgewiesen. Jede
  eingespielte Sicherung wird mit denselben Regeln geprüft wie das Formular.
- Ansage-Adressen gehen nur ins Heimnetz: Benutzerdaten in der Adresse und
  Zahlformen wie `134744072` (= 8.8.8.8) werden abgewiesen, auch auf dem Weg
  des Dienstes über die Brücke.

## Was ungeprüft bleibt

Ob ein bestimmtes Mikrofon Audio liefert, das Whisper versteht; ob das Weckwort
in Ihrem Raum anspricht; ob ESPHome-Mikrofone den Audioweg tragen. Das zeigt
nur echte Hardware. Alles davor — Wyoming-Aufbau, Pipeline, Satzdeutung,
Oberfläche, Endpunkt — ist gemessen, nicht behauptet.

Der Wortwecker-Weg (1.2) und der ESPHome-Audioweg (1.3) sind in 0.10.0 **neu
gebaut und nicht an Gerät gemessen.** Sie sind gegen das Protokoll geschrieben,
nicht gegen eine Erinnerung — aber ein Protokoll richtig zu lesen und ein Gerät
zu bedienen sind zweierlei. In 0.10.2 hat sich daran nichts geändert: hier
steht weiterhin kein Mikrofon und kein Container.

**Ebenfalls ungemessen, und zwar ausdrücklich:**

* **Das Mithören fremder Themen am Broker.** Das Plugin abonniert nichts
  dauerhaft (nur für eine Ansage über Chromecast4lox kurz dessen Themen
  `server/online`, `+/type`, `+/tts_active` und `+/last_error`);
  gemessen ist das nicht.
* **Die Blockade der Ereignisschleife ist in 0.10.3 behoben** und gemessen
  (siehe oben). Was bleibt: `dienste_erreichbar()` baut alle 30 Sekunden
  bis zu drei TCP-Verbindungen mit je 2 s Zeitschranke auf und tut das
  weiterhin in der Schleife. Das sind höchstens rund 6 Sekunden alle 30,
  und nur dann, wenn ein Sprachdienst nicht antwortet — in diesem Zustand
  kann das Plugin ohnehin nicht arbeiten. Bewusst nicht mit umgebaut: ein
  zweiter Faden für eine gedeckelte Wartezeit wäre ein zweites Risiko ohne
  zweiten Nutzen.

* **Die Ansage über Chromecast4lox und Alexa-NG.** Gemessen gegen einen
  Prüfbroker mit dem Dienst von Chromecast4lox und einer Attrappe von
  Alexa-NG, nicht an echten Lautsprechern und nicht an einem echten
  Alexa-Gerät.
* **Die Ansage über Google-Lautsprecher (Chromecast 4 Lox NG).** Gemessen
  gegen eine Attrappe des Endpunkts und gegen dessen echten Endpunkt mit dem
  Dienst gegen eine Lautsprecher-Attrappe, nicht an echten Lautsprechern.

* **Neu in 0.12.0 und nur gegen Attrappen gemessen:** die Schwellen der
  Sprachende-Erkennung (Pegel, 0,8 s Stille) an einem echten Mikrofon im Raum;
  Sonos4Lox und der Loxone Music Server (Pfade nach Doku und Nachbauten, kein
  echter Server); ESPHome-Timer an echter Firmware; der Container-Neustart an
  echtem Docker; die Dauerverbindung an mosquitto (gemessen mit amqtt); der
  Import von `VIU_Sprachsteuerung_Ziele.xml` in Loxone Config; PHP 7.4 und 8.5.

**Seit 0.11.5 nicht mehr auf dieser Liste:** `retain` am laufenden
MQTT-Gateway. Am Gerät gemessen am 13.09.2026 — der UDP-Eingang nimmt das
Befehlswort `retain` an, die so gesendeten Themen lagen danach zurückbehalten
im Broker, die mit `publish` gesendeten nicht. Gemessen wurde am Gateway
**Version 1**; für Version 2 liegt keine eigene Messung vor.

## Grundlage

Wyoming-Protokoll und Container-Abbilder aus dem Rhasspy-Projekt (MIT),
Sprachmodell aus llama.cpp (MIT), ESPHome-Anbindung über `aioesphomeapi`
(MIT). Die Protokollangaben wurden gegen das veröffentlichte Paket `wyoming`
gemessen.
