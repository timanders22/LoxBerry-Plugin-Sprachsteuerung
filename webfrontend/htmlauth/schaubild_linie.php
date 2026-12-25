<?php
/** Schaubild der Linie: was gezeigt und bedient wird. Zeichnen, Pruefen und Senden macht schaubild.php. */
if (!function_exists('sp_config')) {
    foreach (array(dirname(__DIR__, 3) . '/html/plugins/' . basename(__DIR__), dirname(__DIR__) . '/html') as $sp_ord) {
        if (is_file($sp_ord . '/sp_lib.php')) { require_once $sp_ord . '/sp_lib.php'; break; }
    }
}
if (PHP_SAPI !== 'cli' && realpath((string) $_SERVER['SCRIPT_FILENAME']) === realpath(__FILE__)) { http_response_code(403); exit; }

if (!function_exists('sp_schaubild')) {

function sp_schaubild_feld($e, $k, $laenge = 90)
{
    $w = is_array($e) && isset($e[$k]) && is_scalar($e[$k]) ? trim((string) $e[$k]) : '';
    return sp_zeichen($w) > $laenge ? preg_replace('/^(.{' . ($laenge - 1) . '}).*\z/us', '$1…', $w) : $w;
}

/** array(Lage der Karte, Farbe der Zeitleiste, Satz) zu einem Eintrag des Verlaufs. */
function sp_schaubild_ergebnis(array $e)
{
    $g = sp_schaubild_feld($e, 'grund', 40);
    if (!empty($e['ok'])) {
        $warten = array('rueckfrage' => 'E_RUECKFRAGE', 'vorgemerkt' => 'E_VORGEMERKT');
        if (isset($warten[$g])) { return array('warn', 'warn', sp_t('BILD.' . $warten[$g])); }
        return array('an', 'gut', sp_t($g === 'abgebrochen' ? 'BILD.E_ABGEBROCHEN' : 'BILD.E_AUSGEFUEHRT'));
    }
    $gruppen = array('E_ZIEL' => array('ziel_unbekannt', 'vorgabeziel_unbekannt', 'ziel_fehlt'), 'E_ANGABE' => array('dauer_unklar', 'dauer_zu_lang', 'wert_unklar', 'wert_bereich'),
        'E_KEIN_SATZ' => array('kein_muster', 'keine_regeln', 'unbekannt'), 'E_VERNEINT' => array('verneint'), 'E_MEHRTEILIG' => array('mehrteilig'),
        'E_MODELL' => array('llm_fehler', 'llm_ungueltig'), 'E_ISTWERT' => array('istwert_fehlt'), 'E_NICHT_GESENDET' => array('nicht_gesendet'),
        'E_TIMER' => array('timer_keiner', 'timer_mehrere'), 'E_INTERN' => array('interner_fehler', 'muster_fehler'));
    foreach ($gruppen as $k => $l) {
        if (in_array($g, $l, true)) { return array('fehler', $k === 'E_KEIN_SATZ' ? 'ernst' : 'schlecht', sp_t('BILD.' . $k)); }
    }
    return array('fehler', 'schlecht', sp_t('BILD.E_ANDERS') . ($g !== '' ? ' (' . $g . ')' : ''));
}

function sp_schaubild_wann($ts) { return $ts >= strtotime('today') ? sprintf(sp_t('BILD.UM'), date('H:i', $ts)) : date('d.m. H:i', $ts); }

function sp_schaubild()
{
    $cfg = sp_config();
    $abbild = sp_loxone();
    $jetzt = time();
    $von = $jetzt - 86400;
    $heute = strtotime('today');
    $karten = array();
    $spuren = array();
    $zahl = array(0, 0);
    foreach (sp_verlauf() as $e) {
        $ts = is_array($e) && isset($e['ts']) && is_numeric($e['ts']) ? (int) $e['ts'] : 0;
        if ($ts <= 0 || $ts > $jetzt + 60) { continue; }
        list($lage, $farbe, $ergebnis) = sp_schaubild_ergebnis($e);
        $satz = sp_schaubild_feld($e, 'satz', 80);
        $mikro = sp_schaubild_feld($e, 'mikrofon', 40);
        $timer = sp_schaubild_feld($e, 'quelle') === 'timer';
        $name = $satz !== '' ? '„' . $satz . '“' : sp_t($timer ? 'BILD.ERINNERUNG' : 'BILD.OHNE_SATZ');
        $ort = $timer && $mikro === '' ? sp_t('BILD.VORGEMERKTE') : ($mikro !== '' ? $mikro : sp_t('BILD.OHNE_MIKROFON'));
        if ($ts >= $heute) { $zahl[empty($e['ok']) ? 1 : 0]++; }
        if ($ts > $von) { $spuren[$ort][] = array('von' => $ts, 'bis' => $ts, 'art' => $farbe, 'text' => $name . ' – ' . $ergebnis); }
        if (count($karten) >= 8) { continue; }
        $absicht = trim(sp_schaubild_feld($e, 'absicht', 30) . ' / ' . sp_schaubild_feld($e, 'aktion', 30), ' /');
        $ziel = sp_schaubild_feld($e, 'zielname', 50);
        if ($ziel === '') { $ziel = sp_schaubild_feld($e, 'ziel', 50); }
        if ($ziel !== '' && sp_schaubild_feld($e, 'wert') !== '') { $ziel .= ': ' . sp_schaubild_feld($e, 'wert', 20); }
        $werte = array(array(sp_t('BILD.W_VERSTANDEN'), $absicht === '' ? '–' : $absicht . (sp_schaubild_feld($e, 'quelle') === 'llm' ? ' ' . sp_t('BILD.PER_MODELL') : '')),
            array(sp_t('BILD.W_ZIEL'), $ziel === '' ? '–' : $ziel), array(sp_t('BILD.W_ERGEBNIS'), $ergebnis));
        if (sp_schaubild_feld($e, 'antwort') !== '') { $werte[] = array(sp_t('BILD.W_ANTWORT'), sp_schaubild_feld($e, 'antwort')); }
        $karten[] = array('name' => $name, 'lage' => $lage, 'text' => sp_schaubild_wann($ts) . ' · ' . $ort, 'werte' => $werte);
    }
    ksort($spuren);
    $zeilen = array();
    foreach (array_slice($spuren, 0, 10, true) as $n => $s) { $zeilen[] = array('name' => (string) $n, 'strecken' => $s); }

    $ts = isset($abbild['ts']) && is_numeric($abbild['ts']) ? (int) $abbild['ts'] : null;
    $laeuft = sp_dienst_pid() > 0;
    $still = !empty(sp_json_lesen(sp_paths()['datadir'] . '/ruhe.json')['still']);
    list($ruhe, ) = sp_ruhe_aktiv($cfg);
    $offen = (int) $cfg['endpunkt_ein'] === 1 && $cfg['aktionstoken'] !== '';
    $regler = array(array('id' => 'ruhe', 'befehl' => 'ruhe', 'name' => sp_t('BEFEHL.K_RUHE'), 'wert' => $still ? 1 : 0, 'hilfe' => sp_t('BILD.H_RUHE'),
        'http' => $offen ? sp_lb_adresse() . '/plugins/' . sp_paths()['plugin'] . '/index.php?token=' . rawurlencode((string) $cfg['aktionstoken']) . '&aktion=ruhe&wert={w}' : ''));
    $geraete = array(
        array('name' => sp_t('BILD.K_DIENST'), 'lage' => $laeuft ? 'an' : 'fehler', 'text' => sp_t($laeuft ? 'BILD.LAEUFT' : 'BILD.STEHT'),
            'werte' => array(array(sp_t('BILD.W_HEUTE_OK'), $zahl[0]), array(sp_t('BILD.W_HEUTE_FEHL'), $zahl[1]), array(sp_t('BILD.W_REGELN'), isset($abbild['anzahl_regeln']) ? (int) $abbild['anzahl_regeln'] : null))),
        array('name' => sp_t('BILD.K_ANSAGEN'), 'lage' => $ruhe ? 'warn' : ($cfg['tts']['mode'] === 'aus' ? 'aus' : 'an'), 'text' => sp_t($still ? 'BILD.A_STILL' : ($ruhe ? 'BILD.A_RUHEZEIT' : ($cfg['tts']['mode'] === 'aus' ? 'BILD.A_AUS' : 'BILD.A_FREI'))),
            'werte' => array(array(sp_t('BILD.W_RUHEZEIT'), empty($cfg['ruhe']['ein']) ? sp_t('BILD.KEINE') : $cfg['ruhe']['von'] . '–' . $cfg['ruhe']['bis'])), 'regler' => array('ruhe')),
    );
    $lagen = array('getrennt' => array('weg', 'M_GETRENNT'), 'verbunden' => array('an', 'M_VERBUNDEN'), 'wartet' => array('an', 'M_BEREIT'), 'wartet_weckwort' => array('an', 'M_BEREIT'),
        'hoert' => array('an', 'M_HOERT'), 'verarbeitet' => array('an', 'M_VERARBEITET'));
    foreach (array_slice(sp_satelliten(), 0, 10, true) as $n => $s) {
        $z = sp_schaubild_feld($s, 'zustand');
        $l = $laeuft && isset($lagen[$z]) ? $lagen[$z] : array('weg', 'M_UNBEKANNT');
        $geraete[] = array('name' => (string) $n, 'lage' => $l[0], 'text' => sp_t('BILD.' . $l[1]),
            'werte' => array(array(sp_t('BILD.W_RAUM'), sp_schaubild_feld($s, 'raum', 40) === '' ? '–' : sp_schaubild_feld($s, 'raum', 40)), array(sp_t('BILD.W_ART'), sp_schaubild_feld($s, 'art', 20) === 'esphome' ? 'ESPHome' : 'Wyoming')));
    }
    return array('stand' => $ts, 'alt_ab' => max(180, 3 * (int) $cfg['herzschlag_s']), 'hinweis' => sp_upgrade_marke_liegt() ? sp_t('BILD.G_AKTUALISIERUNG') : '', 'regler' => $regler, 'teile' => array(
        array('art' => 'karten', 'id' => 'saetze', 'titel' => sp_t('BILD.T_SAETZE'), 'text' => sp_t('BILD.X_SAETZE'), 'karten' => $karten, 'leer' => sp_t('BILD.LEER_SAETZE')),
        array('art' => 'zeitleiste', 'id' => 'tag', 'titel' => sp_t('BILD.T_TAG'), 'text' => sprintf(sp_t('BILD.X_TAG'), (int) $cfg['verlauf_zeilen']), 'von' => $von, 'bis' => $jetzt, 'spuren' => $zeilen, 'leer' => sp_t('BILD.LEER_TAG'),
            'legende' => array('gut' => sp_t('BILD.E_AUSGEFUEHRT'), 'warn' => sp_t('BILD.L_WARTET'), 'ernst' => sp_t('BILD.E_KEIN_SATZ'), 'schlecht' => sp_t('BILD.L_FEHL'))),
        array('art' => 'karten', 'id' => 'geraete', 'titel' => sp_t('BILD.T_GERAETE'), 'karten' => $geraete)));
}

function sp_schaubild_sperre($befehl)
{
    if (sp_upgrade_marke_liegt()) { return sp_t('BILD.G_AKTUALISIERUNG'); }
    return sp_dienst_pid() > 0 ? '' : sp_t('BILD.G_DIENST');
}

function sp_schaubild_linie()
{
    static $L = null;
    if ($L !== null) { return $L; }
    $L = array(
        't' => 'sp_t',
        'titel' => 'Sprachsteuerung',
        'bild' => 'sp_schaubild',
        'cfg' => 'sp_config',
        'speichern' => function ($block) {
            $c = sp_config();
            $c['schaubild'] = $block;
            return sp_config_speichern($c) ? true : sprintf(sp_t('EINST.FEHLER_SPEICHERN'), sp_paths()['config']);
        },
        'befehle' => function () {
            $z = require (basename(dirname(__DIR__)) === 'plugins' ? dirname(__DIR__, 4) . '/bin/plugins/' . basename(__DIR__) : dirname(__DIR__, 2) . '/bin') . '/befehle_zuordnung.php';
            $z['befehle'] = array('ruhe' => $z['befehle']['ruhe']);
            $z['befehle']['ruhe']['tun'] = function ($w) {
                $r = sp_steuern('ruhe', function ($f) use ($w) { return $f === 'wert' ? (string) $w : ''; }, 'web', 5);
                return array($r['code'] !== 0, $r['code'] !== 0 ? '' : ($r['meldung'] !== '' ? $r['meldung'] : sp_t('BILD.G_DIENST')));
            };
            return $z;
        },
        'sperre' => 'sp_schaubild_sperre',
    );
    return $L;
}

}
return sp_schaubild_linie();
