#!/bin/bash
# Sprachsteuerung lokal - preupgrade
# command <TEMPFOLDER-KENNUNG> <NAME> <FOLDER> <VERSION> <WORKDIR>
# ($1 ist eine zehnstellige Zufallskennung, KEIN Pfad - REGELN_2)
#
# Die Container werden NICHT angefasst. Ihr Einhaengepunkt allerdings schon:
# data/plugins/<x>/modelle - und genau den loescht purge_installation bei
# JEDEM Upgrade. Bis 0.10.1 stand hier, die Modelle blieben erhalten; sie
# waren nach jedem Update fort und wurden neu geladen (mehrere Gigabyte).
# Deshalb wandert der Ordner weiter unten NEBEN den Plugin-Ordner.
# [upgrade_daten] Argumente des Installers festhalten - unten sichert der gemeinsame Baustein
# [upgrade_daten] upgrade_daten.sh (neben diesem Skript) den ganzen Datenordner.
UPGD_ORDNER="$3"; UPGD_WURZEL="$5"
[ -f "$(dirname "$0")/upgrade_daten.sh" ] || { echo "<FAIL> Der Baustein upgrade_daten.sh fehlt neben $(basename "$0") - das Paket ist unvollstaendig, nichts angefasst."; exit 2; }
# [upgrade_daten] Einstellungen und Dienstmerker festhalten; nach einem abgebrochenen Update zuerst dessen Stand herstellen.
. "$(dirname "$0")/upgrade_daten.sh" && upgrade_daten_anfang "$UPGD_ORDNER" "$UPGD_WURZEL" "$(dirname "$0")"

ARGV3=$3
ARGV5=$5
PFOLDER="${ARGV3:-sprachsteuerung}"
BASE="${ARGV5:-$LBHOMEDIR}"
# Ohne diese Probe liefe das Skript bei leerem $5 und leerem LBHOMEDIR
# gegen /config/plugins/... - und ein 'cp' ins Leere sieht aus wie Erfolg.
if [ -z "$BASE" ] || [ ! -d "$BASE/config/plugins" ]; then
    echo "<INFO> preupgrade: LoxBerry-Wurzel nicht ermittelbar - nichts gesichert."
    exit 2
fi
# Der Ordnername darf keinen Pfadtrenner tragen - weiter unten wird mit ihm
# verschoben und geloescht (dieselbe Pruefung wie in preinstall.sh).
case "$PFOLDER" in
    ''|*/*|*..*) echo "<INFO> preupgrade: unzulaessiger Ordnername '$PFOLDER' - nichts gesichert."; exit 2 ;;
esac

# ---------- Ist das die Wiederholung eines abgebrochenen Updates? ----------
# Geprueft, BEVOR die Marke neu geschrieben wird (0.12.0). Bricht ein Update
# nach preupgrade.sh ab, bleiben die Marke und die Sicherung der Langzeitwerte
# liegen, waehrend purge_installation den Datenordner schon geloescht hat
# (oder der Installer ihn leer neu angelegt hat). Bis 0.11.15 hielt die
# Wiederholung die Sicherung fuer "aus einem frueheren Vorgang", legte sie nach
# .alt und sicherte danach den LEEREN Datenordner - Verlauf, Messreihe und
# Ansagezeiten lagen dann nur noch unter .alt. Ebenso wurde der Sollmerker
# geloescht, und der Dienst blieb nach dem Update aus.
# Eine Wiederholung ist es, wenn die Marke schon liegt UND der Datenordner
# fehlt oder die Sicherung Inhalt traegt. Dann bleiben Sicherung und
# Sollmerker, wie sie sind.
SP_WIEDERHOLUNG=""
if [ -f "$BASE/data/plugins/$PFOLDER.upgrade_laeuft" ]; then
    if [ ! -d "$BASE/data/plugins/$PFOLDER" ]; then
        SP_WIEDERHOLUNG=ja
    else
        for LANG_F in verlauf.json messwerte.json ansagen.json ruhe.json gemeldet.json; do
            [ -f "$BASE/data/plugins/$PFOLDER.upgrade_sicherung/$LANG_F" ] && SP_WIEDERHOLUNG=ja
        done
    fi
fi
[ -n "$SP_WIEDERHOLUNG" ] \
    && echo "<INFO> Ein frueheres Update wurde nicht zu Ende gefuehrt - seine Sicherung wird weiterverwendet."

# ---------- Die Marke "Aktualisierung laeuft" ZUERST ----------
# Der Installer legt die Cron-Datei rund eine Minute VOR postinstall.sh neu
# an (am Geraet 08.09.2026 gemessen: 03:31:32 gegen 03:32:24, Regeln/06).
# Faellt der Minutentakt in diese Luecke, startet der Waechter den neuen
# Dienst mit leerem Datenordner - und was er dort anlegt, steht der
# Rueckholung in postinstall.sh im Weg. Deshalb als ERSTES eine Marke mit
# der Unixzeit: dienst.sh startet nicht, solange sie juenger als 3600 s ist.
# Sie liegt NEBEN dem Datenordner - purge_installation loescht den Ordner
# selbst bedingungslos (plugininstall.pl :886 -> :1631).
# Aelter als eine Stunde oder unlesbar gilt sie nicht: eine abgebrochene
# Installation darf den Dienst nicht fuer immer stilllegen.
mkdir -p "$BASE/data/plugins" 2>/dev/null
date +%s > "$BASE/data/plugins/$PFOLDER.upgrade_laeuft" 2>/dev/null
# Die Wirkung pruefen, nicht den Rueckgabewert: eine leere Datei waere keine
# Marke (dienst.sh laesst eine unlesbare nicht gelten).
#
# Ohne Marke wird abgebrochen, mit Rueckgabewert 2 (0.12.0): der Installer
# bricht dann VOR purge_installation ab (plugininstall.pl, preupgrade mit
# exitcode > 1 -> &fail), und das alte Plugin bleibt mit Daten und laufendem
# Dienst stehen. Bis 0.11.15 lief es ohne Marke weiter: preinstall.sh hielt
# das Update fuer eine Neuinstallation und legte Zweitschriften, Sicherung und
# Sollmerker nach .alt, und postinstall.sh spielte nichts zurueck.
if [ -s "$BASE/data/plugins/$PFOLDER.upgrade_laeuft" ]; then
    echo "<OK> Dienststart bis zum Ende der Installation gesperrt."
else
    echo "<FAIL> Die Marke $BASE/data/plugins/$PFOLDER.upgrade_laeuft liess sich nicht schreiben - das Update wird abgebrochen."
    echo "<INFO> Ohne sie gingen Einstellungen und Langzeitwerte beim Update verloren. Das bisherige"
    echo "<INFO> Plugin bleibt unveraendert. Bitte Rechte und freien Platz unter $BASE/data/plugins pruefen."
    exit 2
fi
# ---------- Update-Schutz (05.11.2026, Bauart Govee 0.9.34) ----------
# plugininstall.pl bricht nur bei Rueckgabewert >1 vor purge_installation ab. Die Kopie entsteht als <Ziel>.neu.<pid>, traegt 0600,
# BEVOR Inhalt hineinkommt, wird mit cmp verglichen und erst dann per mv an ihren Platz gestellt: eine heile Sicherung bleibt heil.
ZS_FEHL=""
zs_hinlegen() {   # $1 Quelle, $2 Ziel
    [ -d "$2" ] && return 1
    zs_neu="$2.neu.$$"
    rm -f "$zs_neu" 2>/dev/null
    if { : > "$zs_neu"; } 2>/dev/null && chmod 600 "$zs_neu" 2>/dev/null \
       && cp "$1" "$zs_neu" 2>/dev/null && cmp -s "$1" "$zs_neu" \
       && mv -f "$zs_neu" "$2" 2>/dev/null; then
        return 0
    fi
    rm -f "$zs_neu" 2>/dev/null
    return 1
}
zs_sichere() {   # $1 Quelle, $2 Ziel: fehlt die Datei oder ist sie leer, ist ein Fehlschlag keiner
    [ -f "$1" ] || return 0
    zs_hinlegen "$1" "$2" && return 0
    [ -s "$1" ] || return 1
    echo "<WARNING> $(basename "$1") liess sich nicht sichern ($2)."
    ZS_FEHL="$ZS_FEHL $(basename "$1")"
    return 1
}
zs_schluss() {   # Fehlschlag gesammelt: Marke weg, Abbruch vor purge_installation
    [ -n "$ZS_FEHL" ] || return 0
    echo "<FAIL> Nicht gesichert:$ZS_FEHL - die Aktualisierung wird abgebrochen, damit der Purge die Originale nicht loescht."
    echo "<FAIL> Die bisherige Fassung bleibt installiert. Bitte Platz und Rechte unter config/plugins und data/plugins pruefen."
    [ -n "$SP_WIEDERHOLUNG" ] || rm -f "$BASE/data/plugins/$PFOLDER.upgrade_laeuft" 2>/dev/null
    exit 2
}

# ---------- Die Befehlsbruecke anhalten (seit 0.12.7, Gruppe 11) ----------
# NACH der Marke: befehlsbruecke.sh start und der Waechter pruefen dieselbe Marke und starten nicht, solange sie
# liegt. Beim Umstieg von 0.12.6 und aelter gibt es die Bruecke noch nicht - dann nichts. Den Neustart besorgt der
# Waechter in cron.01min binnen einer Minute nach dem Update (nur mit "Befehle ueber MQTT annehmen").
SP_BB="$BASE/bin/plugins/$PFOLDER/befehlsbruecke.sh"
if [ -f "$SP_BB" ] && command -v bash >/dev/null 2>&1; then
    SP_BB_AUS=$(timeout 40 bash "$SP_BB" stop 2>&1 | head -n 1)
    echo "<INFO> Befehlsbruecke: ${SP_BB_AUS:-angehalten}"
fi

# ---------- Den laufenden Dienst anhalten ----------
# Bis 0.11.7 gingen BEIDE Signale - das weiche und das harte - ungeprueft an
# die Nummer aus der PID-Datei. Prozessnummern werden aber wiederverwendet:
# liegt eine alte Datei herum und traegt ihre Zahl inzwischen ein fremder
# Vorgang, beendet das erste Signal genau den. In WSL gemessen (18.09.2026,
# Bestand-2026-09-18/klasse-F, Messung 2): Koeder "sleep 600", seine Nummer
# in dienst.pid, danach "<INFO> Laufender Dienst angehalten." und
# "Koeder 1781 IST TOT".
#
# Geprueft wird deshalb ARGUMENTWEISE und vor JEDEM Signal, auch vor dem
# harten: argv[0] ist ein Python, argv[1] ist genau der eigene Dienstpfad.
# /proc/<pid>/cmdline trennt die Argumente mit Nullbytes; eine Suche nach der
# Zeichenkette "sprachsteuerung_dienst.py" ueber die ganze Zeile traefe auch
# einen Editor mit der Datei offen oder ein "tail -f" darauf - gemessen im
# Fall preupgrade_pfadkoeder. Bauweise aus LoxBerry-Plugin-APC-UPS-1.2.11
# (apc_ist_dienst), dem Vorbild der Befundliste.
sp_ist_dienst() {   # $1 Prozessnummer, $2 Dienstpfad
    [ -r "/proc/$1/cmdline" ] || return 1
    tr '\0' '\n' 2>/dev/null < "/proc/$1/cmdline" | {
        IFS= read -r a0 || exit 1
        IFS= read -r a1 || exit 1
        # Ein drittes Argument (auch ein leeres) heisst Einmallauf wie
        # --selbsttest, kein Dienst. Bis 0.11.9 fehlte diese Zeile (gemessen
        # am 25.09.2026 in WSL, Pruefung-Sprachsteuerung-0.11.10, Fall D3).
        IFS= read -r a2 && exit 1
        case "${a0##*/}" in python|python3|python3.*) ;; *) exit 1 ;; esac
        # Gegen den Pfad, wie er hier zusammengesetzt ist, UND gegen den
        # physischen (0.12.0): bin/dienst.sh startet den Dienst mit dem
        # Pfad aus 'pwd -P'. Ist die Wurzel ein Verweis (so auf vielen Anlagen),
        # unterschieden sich beide, und der Dienst wurde bis 0.11.15 hier
        # nicht gefunden - er lief durch das ganze Update weiter.
        [ "$a1" = "$2" ] || { [ -n "$SP_DIENST_P" ] && [ "$a1" = "$SP_DIENST_P" ]; }
    }
}
# Alle eigenen Dienste mit Skript $1, die dem Benutzer $2 gehoeren. Der
# Benutzerfilter ist keine Zierde: bin/dienst.sh steigt vor allem anderen auf
# loxberry ab (Zeile 41), der Dienst gehoert also immer diesem Benutzer.
sp_dienste_suchen() {  # $1 Dienstpfad, $2 Benutzernummer
    for d in /proc/[0-9]*; do
        [ "$(stat -c %u "$d" 2>/dev/null)" = "$2" ] || continue
        sp_ist_dienst "${d#/proc/}" "$1" && echo "${d#/proc/}"
    done
    return 0
}
# Beendet sie - zehn Sekunden Zeit, dann hart - und gibt die Nummern aus.
# Vor dem harten Signal wird neu gesucht, nicht die alte Liste benutzt.
sp_dienste_beenden() {  # $1 Dienstpfad, $2 Benutzernummer
    ZIEL=$(sp_dienste_suchen "$1" "$2")
    [ -n "$ZIEL" ] || return 0
    kill $ZIEL 2>/dev/null
    i=0
    while [ $i -lt 10 ] && [ -n "$(sp_dienste_suchen "$1" "$2")" ]; do
        sleep 1
        i=$((i + 1))
    done
    REST=$(sp_dienste_suchen "$1" "$2")
    [ -n "$REST" ] && kill -9 $REST 2>/dev/null
    echo $ZIEL
}
SP_DIENST="$BASE/bin/plugins/$PFOLDER/sprachsteuerung_dienst.py"
# Derselbe Pfad physisch, wie ihn bin/dienst.sh (Zeile 145, 'pwd -P') dem
# Dienst mitgibt. Leer, wenn es den Ordner nicht gibt.
SP_PBIN_P=$(cd "$BASE/bin/plugins/$PFOLDER" 2>/dev/null && pwd -P)
SP_DIENST_P="${SP_PBIN_P:+$SP_PBIN_P/sprachsteuerung_dienst.py}"
SP_UID=$(id -u loxberry 2>/dev/null || id -u)

PID="$BASE/data/plugins/$PFOLDER/dienst.pid"
if [ -f "$PID" ]; then
    SP_P=$(cat "$PID" 2>/dev/null)
    if [ -n "$SP_P" ] && kill -0 "$SP_P" 2>/dev/null && sp_ist_dienst "$SP_P" "$SP_DIENST"; then
        kill "$SP_P" 2>/dev/null
        SP_I=0
        while [ "$SP_I" -lt 10 ] && kill -0 "$SP_P" 2>/dev/null; do
            sleep 1
            SP_I=$((SP_I + 1))
        done
        # Hart nur, wenn die Nummer NOCH IMMER unserem Dienst gehoert. In den
        # zehn Sekunden kann der Dienst enden und seine Nummer an einen
        # fremden Vorgang gehen (im Prueflauf mit einem Dienst nachgestellt,
        # der auf das weiche Signal hin die Gestalt wechselt: Fall
        # preupgrade_wechselt).
        if kill -0 "$SP_P" 2>/dev/null && sp_ist_dienst "$SP_P" "$SP_DIENST"; then
            kill -9 "$SP_P" 2>/dev/null
        fi
        # Nur HIER gemeldet: eine liegengebliebene PID-Datei allein ist kein
        # laufender Dienst, und ein fremder Vorgang erst recht nicht.
        echo "<INFO> Laufender Dienst angehalten."
    elif [ -n "$SP_P" ] && kill -0 "$SP_P" 2>/dev/null; then
        echo "<INFO> Die Nummer $SP_P aus der PID-Datei gehoert einem fremden"
        echo "<INFO> Vorgang - es wurde nichts beendet, die Datei wird entfernt."
    else
        echo "<INFO> Der Dienst lief nicht - es war nichts anzuhalten."
    fi
    rm -f "$PID"
fi

# Dazu jeder eigene Dienst OHNE PID-Datei. Ohne diesen Durchgang laeuft ein
# von Hand gestarteter Dienst durch das ganze Upgrade weiter und schreibt in
# den Datenordner, den der Installer gleich abraeumt (gemessen 18.09.2026,
# Fall preupgrade_waise: nachher lief noch einer). postinstall.sh hat den
# Durchgang seit 0.11.7; er gehoert auch hierher, weil zwischen preupgrade
# und postinstall rund eine Minute liegt (Regeln/06).
SP_WAISEN=$(sp_dienste_beenden "$SP_DIENST" "$SP_UID")
[ -n "$SP_WAISEN" ] && echo "<INFO> Ein Dienst ohne PID-Datei lief und wurde beendet (PID $SP_WAISEN)."

# Die Zweitschrift wird nur mit einem Stand erneuert, der INHALT traegt -
# dieselbe Regel wie sp_config_hat_inhalt() und sp_saetze() in sp_lib.php:
# die Konfiguration mit Aktionstoken, die Satzdatei mit 'regeln' oder
# 'ziele'. Bis 0.11.9 stand hier ein blankes 'cp -p': eine Konfiguration
# ohne Token (etwa '{}') ueberschrieb die gute Zweitschrift, und das Token,
# an dem jede Loxone-Adresse haengt, war nach dem Update fort (gemessen am
# 25.09.2026 in WSL, Pruefung-Sprachsteuerung-0.11.10, Fall Z1).
sp_hat_inhalt() {   # $1 Datei, $2 aktionstoken | saetze
    [ -s "$1" ] || return 1
    python3 -c 'import json, sys
try:
    d = json.load(open(sys.argv[1], encoding="utf-8"))
except Exception:
    sys.exit(1)
if not isinstance(d, dict) or not d:
    sys.exit(1)
if sys.argv[2] == "saetze":
    sys.exit(0 if ("regeln" in d or "ziele" in d) else 1)
sys.exit(0 if str(d.get("aktionstoken") or "").strip() else 1)' "$1" "$2" 2>/dev/null
}
for f in sprachsteuerung.json saetze.json; do
    CF="$BASE/config/plugins/$PFOLDER/$f"
    BK="$BASE/config/plugins/$PFOLDER.backup.$f"
    [ -f "$CF" ] || continue
    MERKMAL=aktionstoken
    [ "$f" = saetze.json ] && MERKMAL=saetze
    if sp_hat_inhalt "$CF" "$MERKMAL"; then
        zs_sichere "$CF" "$BK"
    elif [ -f "$BK" ]; then
        echo "<WARNING> $f traegt keinen Inhalt - die vorhandene Zweitschrift bleibt unveraendert:"
        echo "<WARNING> $BK"
    else
        echo "<WARNING> $f traegt keinen Inhalt - es wurde keine Zweitschrift angelegt."
    fi
done
CF=""
chmod 600 "$BASE/config/plugins/$PFOLDER.backup.sprachsteuerung.json" 2>/dev/null
echo "<OK> preupgrade abgeschlossen. Die Container bleiben unberuehrt."

# ---------- Langzeitwerte retten ----------
# der Verlauf der erkannten Befehle, die Messreihe und die Ansagezeiten.
# Die Messreihe ist seit 0.10.0 dabei: ohne sie laesst sich nach einem
# Modellwechsel nicht mehr sagen, ob es schneller geworden ist - und genau
# dafuer misst man.
# Dazu seit 0.12.6 die Stilllegung durch Loxone (ruhe.json, Befehl "Ruhe"). Bis
# 0.12.5 fehlte sie hier: nach jedem Update sprach das Plugin wieder, obwohl
# Loxone es stillgelegt hatte - bis Schalter oder Schaltuhr in Loxone das
# naechste Mal wechselten (Welle Bild 18, offene Frage 3).
# Der Installer loescht data/plugins/<x>/ bei JEDEM Update - gemessen an
# sbin/plugininstall.pl (Zweig master, 23.08.2026): &purge_installation steht
# im Upgrade-Zweig (:886), und ihr Rumpf loescht ohne Bedingung (:1631).
# Deshalb NEBEN den Ordner: "rm -rf .../<x>/" trifft den Nachbarn mit dem
# Punkt nicht. postinstall.sh holt ihn zurueck und raeumt ihn weg.
LANG_SICHER="$BASE/data/plugins/$PFOLDER.upgrade_sicherung"
# Liegt hier schon eine Sicherung, stammt sie aus einem FRUEHEREN Vorgang (ein
# abgebrochenes Update, eine Deinstallation, die nicht aufgeraeumt hat). Sie
# geht nach .alt, BEVOR die neue angelegt wird - postinstall.sh spielt seit
# dem Nachzug G1 (02.10.2026, Entscheidung 1) an der Marke zurueck, ohne
# Altersvergleich, und darf deshalb nie einen alten Bestand einspielen. Ein
# vorhandenes .alt geht vorher weg; die Deinstallation raeumt .alt ab.
# Ausnahme seit 0.12.0: die Wiederholung eines abgebrochenen Updates (siehe
# SP_WIEDERHOLUNG oben). Dann IST die liegende Sicherung die aus diesem
# Vorgang, und sie bleibt.
if [ -z "$SP_WIEDERHOLUNG" ] && { [ -e "$LANG_SICHER" ] || [ -L "$LANG_SICHER" ]; }; then
    if [ -L "$LANG_SICHER.alt" ]; then
        rm -f "$LANG_SICHER.alt"
    elif [ -e "$LANG_SICHER.alt" ]; then
        rm -rf "${LANG_SICHER:?}.alt"
    fi
    if mv -f "$LANG_SICHER" "$LANG_SICHER.alt" 2>/dev/null; then
        echo "<WARNING> Eine Sicherung der Langzeitwerte aus einem frueheren Vorgang wurde nicht wiederverwendet, sondern beiseitegelegt: $LANG_SICHER.alt"
    else
        echo "<WARNING> Eine Sicherung der Langzeitwerte aus einem frueheren Vorgang liess sich nicht beiseitelegen: $LANG_SICHER"
    fi
fi
mkdir -p "$LANG_SICHER" 2>/dev/null
chmod 0700 "$LANG_SICHER" 2>/dev/null
# Der Zeitpunkt ist seit dem Nachzug G1 nur noch eine Auskunft: wann diese
# Sicherung angelegt wurde. Ob sie zurueckkommt, entscheidet postinstall.sh an
# der Marke. Bis 0.11.14 blieb eine Datei aus einem frueheren, abgebrochenen
# Update hier liegen und kam mit zurueck; seither liegt sie unter .alt (oben)
# und wird von Hand geholt, wenn sie gebraucht wird.
# Bei einer Wiederholung bleibt der Zeitpunkt des ersten Versuchs stehen, und
# eine schon gesicherte Datei wird NICHT ueberschrieben: im Datenordner liegt
# nach dem abgebrochenen Versuch hoechstens ein leerer oder neu begonnener
# Stand. Ergaenzt wird nur, was in der Sicherung noch fehlt.
[ -n "$SP_WIEDERHOLUNG" ] && [ -f "$LANG_SICHER/angelegt" ] \
    || date +%s > "$LANG_SICHER/angelegt" 2>/dev/null
for LANG_F in verlauf.json messwerte.json ansagen.json ruhe.json gemeldet.json; do
    [ -n "$SP_WIEDERHOLUNG" ] && [ -f "$LANG_SICHER/$LANG_F" ] && continue
    zs_sichere "$BASE/data/plugins/$PFOLDER/$LANG_F" "$LANG_SICHER/$LANG_F"
done
# Die Wirkung pruefen, nicht den Rueckgabewert: liegt hinterher etwas da?
# Gezaehlt werden die drei Langzeitdateien - der Zeitpunkt allein ist keine
# Sicherung, und ruhe.json bekommt eine eigene Zeile.
LANG_DA=0
for LANG_F in verlauf.json messwerte.json ansagen.json; do
    [ -f "$LANG_SICHER/$LANG_F" ] && LANG_DA=$((LANG_DA + 1))
done
if [ "$LANG_DA" -gt 0 ]; then
    echo "<OK> Langzeitwerte gesichert."
fi
if [ -f "$LANG_SICHER/ruhe.json" ]; then
    echo "<OK> Stilllegung durch Loxone gesichert."
fi

# ---------- Der Sollmerker ----------
# Er sagt, ob der Dienst laufen SOLL, und liegt im Datenordner - also in
# dem, den der Installer gleich abraeumt. Ohne ihn startet der Waechter
# nach dem Update nichts mehr, und das faellt niemandem auf.
# Ein Merker NEBEN dem Datenordner stammt aus einem frueheren Vorgang (F3;
# Entscheidung 1, Nachzug G1 02.10.2026): er geht weg, bevor ueber den neuen
# entschieden wird. Sonst startete diese Aktualisierung einen Dienst, der vorher
# nicht lief. Er ist eine leere Datei; es geht nichts verloren.
# Bei einer Wiederholung (0.12.0) stammt er aus dem abgebrochenen Versuch
# DIESES Updates - der Datenordner mit dem eigentlichen Merker ist dann schon
# fort, und ohne den Nachbarn bliebe der Dienst nach dem Update aus.
zs_schluss
[ -n "$SP_WIEDERHOLUNG" ] || rm -f "$BASE/data/plugins/$PFOLDER.soll_laufen" 2>/dev/null
if [ -e "$BASE/data/plugins/$PFOLDER/soll_laufen" ]; then
    touch "$BASE/data/plugins/$PFOLDER.soll_laufen" 2>/dev/null \
        && echo "<OK> Der Dienst lief - er wird nach dem Update wieder gestartet."
fi

# ---------- Die heruntergeladenen Modelle ----------
# Kein Kopieren: 'mv' auf demselben Dateisystem benennt nur um und laesst
# den Inhalt (mehrere Gigabyte) liegen, wo er ist. Die laufenden Container
# haben ihren Einhaengepunkt bereits geoeffnet und behalten ihn dabei.
# postinstall.sh schiebt den Ordner zurueck.
if [ -d "$BASE/data/plugins/$PFOLDER/modelle" ] \
   && [ ! -e "$BASE/data/plugins/$PFOLDER.modelle_umzug" ]; then
    if mv "$BASE/data/plugins/$PFOLDER/modelle" \
          "$BASE/data/plugins/$PFOLDER.modelle_umzug" 2>/dev/null; then
        echo "<OK> Die heruntergeladenen Modelle sind vor dem Update in Sicherheit."
    else
        echo "<INFO> Der Modellordner liess sich nicht beiseite schieben - die"
        echo "<INFO> Modelle werden nach dem Update neu geladen."
    fi
fi

# ---------- Die virtuelle Python-Umgebung ----------
# Sie liegt unter bin/plugins/<x>/venv, und purge_installation loescht
# bin/plugins/<x>/ bei JEDEM Update (plugininstall.pl, purge_installation:
# "rm -rfv $lbhomedir/bin/plugins/$pfolder/"). Bis 0.11.15 holte postinstall.sh
# deshalb nach jedem Update - auch jeder Selbstaktualisierung - wyoming und
# aioesphomeapi neu aus dem Netz. Ohne Netz scheiterte pip, postinstall.sh
# endete mit exit 1, und der Dienst starb danach am fehlenden Paket.
#
# Deshalb wie die Modelle NEBEN den Datenordner: mv auf demselben
# Dateisystem, ohne zu kopieren. postinstall.sh holt sie an GENAU denselben
# Pfad zurueck - die Skripte in venv/bin tragen ihn als Shebang, und nur am
# alten Ort bleiben sie gueltig. Ob sie danach noch taugt, prueft
# postinstall.sh (Ladeprobe, Pruefsumme von bin/requirements.txt).
#
# Liegt schon eine beiseitegelegte venv (abgebrochenes Update), und gibt es
# daneben eine im Plugin-Ordner, gilt die im Plugin-Ordner: mit ihr lief das
# Plugin bis eben. Die alte geht weg - eine venv laesst sich neu anlegen, sie
# traegt keine Daten. Fehlt die im Plugin-Ordner (Wiederholung nach dem
# Abraeumen), bleibt die beiseitegelegte unberuehrt.
SP_VENV="$BASE/bin/plugins/$PFOLDER/venv"
SP_VENV_UMZUG="$BASE/data/plugins/$PFOLDER.venv_umzug"
if [ -d "$SP_VENV" ] && [ ! -L "$SP_VENV" ]; then
    if [ -L "$SP_VENV_UMZUG" ]; then
        rm -f "$SP_VENV_UMZUG" 2>/dev/null
    elif [ -e "$SP_VENV_UMZUG" ]; then
        rm -rf "${SP_VENV_UMZUG:?}" 2>/dev/null
    fi
    if [ ! -e "$SP_VENV_UMZUG" ] && mv "$SP_VENV" "$SP_VENV_UMZUG" 2>/dev/null; then
        echo "<OK> Die virtuelle Python-Umgebung ist vor dem Update in Sicherheit."
    else
        echo "<INFO> Die virtuelle Python-Umgebung liess sich nicht beiseite schieben - sie"
        echo "<INFO> wird nach dem Update neu angelegt (dafuer braucht es eine Internetverbindung)."
    fi
fi
# 0.12.18: Was das Update bewusst NICHT ueberlebt (Baustein 1.1.0, Angabe UPGD_OHNE; Entscheidung des Hausherrn
# 15.11.2026, "Einheitlich ausnehmen", Regeln/06):
#   befehle    die Warteschlange des Dienstes (Auftraege, die er beim Start ab 60 s Alter ohnehin verwirft) und der
#              Ordner der Befehlsbruecke - darin die Mosquitto-Optionsdateien mit dem Broker-Kennwort, zustand.json,
#              waechter.json und die Sperrdatei. Damit liegt das Kennwort in keiner Update-Sicherung.
#   antworten  Antworten des Dienstes an eine wartende Seite, nur Sekunden gueltig.
#   modelle    kommt wie bisher per Umzug (oben, ohne zu kopieren) ueber das Update. Liegt der Ordner hier noch
#              (Umzug nicht moeglich, etwa wegen eines liegengebliebenen .modelle_umzug), werden die Gigabyte nicht
#              kopiert; es bleibt beim Verhalten bis 0.12.17.
# postinstall.sh legt befehle/ und antworten/ leer neu an; die Bruecke legt befehle/ (0700) samt Optionsdateien (0600,
# Kennwort aus config/system/general.json) beim ersten Start durch den Waechter selbst neu an (nachgestellt in WSL
# 16.11.2026, Pruefung-Sprachsteuerung-0.12.18/update_nachgestellt/).
UPGD_OHNE="befehle antworten modelle"
# Der Fehlerweg (Baustein 1.1.0): scheitert das Sichern, bricht der Installer ab, und die bisherige Fassung bleibt
# installiert. Modelle und virtuelle Umgebung liegen dann aber schon neben ihren Ordnern (oben verschoben) - ohne
# diesen Rueckweg fehlte der weiter installierten Fassung die venv, und der Dienst startete nicht.
upgd_bei_fehler() {
    upgd_bf_rc=0
    if [ -d "$BASE/data/plugins/$PFOLDER.modelle_umzug" ] && [ -d "$BASE/data/plugins/$PFOLDER" ] \
       && [ ! -e "$BASE/data/plugins/$PFOLDER/modelle" ] && [ ! -L "$BASE/data/plugins/$PFOLDER/modelle" ]; then
        if mv "$BASE/data/plugins/$PFOLDER.modelle_umzug" "$BASE/data/plugins/$PFOLDER/modelle" 2>/dev/null; then
            echo "<INFO> Die heruntergeladenen Modelle liegen wieder an ihrem Platz."
        else
            echo "<WARNING> Die Modelle liegen weiter unter $BASE/data/plugins/$PFOLDER.modelle_umzug."
            upgd_bf_rc=1
        fi
    fi
    if [ -d "$SP_VENV_UMZUG" ] && [ ! -L "$SP_VENV_UMZUG" ] && [ ! -e "$SP_VENV" ] && [ ! -L "$SP_VENV" ]; then
        if mv "$SP_VENV_UMZUG" "$SP_VENV" 2>/dev/null; then
            echo "<INFO> Die virtuelle Python-Umgebung liegt wieder an ihrem Platz."
        else
            echo "<WARNING> Die virtuelle Python-Umgebung liegt weiter unter $SP_VENV_UMZUG."
            upgd_bf_rc=1
        fi
    fi
    return $upgd_bf_rc
}
# [upgrade_daten] Gemeinsamer Baustein (Werkzeuge/gemeinsam/upgrade_daten.sh): den ganzen Datenordner
# [upgrade_daten] neben den Ordner sichern; misslingt das, bricht die Aktualisierung mit Rueckgabe 2 ab.
if [ -f "$(dirname "$0")/upgrade_daten.sh" ] && . "$(dirname "$0")/upgrade_daten.sh"; then
    upgrade_daten_sichern "$UPGD_ORDNER" "$UPGD_WURZEL" || exit 2
else
    echo "<FAIL> Der Baustein upgrade_daten.sh fehlt neben $(basename "$0") - die Aktualisierung wird abgebrochen,"
    echo "<FAIL> die bisherige Fassung bleibt installiert."
    exit 2
fi
exit 0
