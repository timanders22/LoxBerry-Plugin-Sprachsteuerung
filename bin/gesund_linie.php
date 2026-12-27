<?php
/* Angaben fuer den Healthcheck (bin/healthcheck, gesund.php). */
return array(
    'name' => 'Sprachsteuerung lokal',
    'bibliothek' => 'html/sp_lib.php',
    'lage' => 'sp_gesund_lage',
    'takt' => array('cron.01min'),
    'konfig' => array('sprachsteuerung.json' => '.backup.sprachsteuerung.json', 'saetze.json' => '.backup.saetze.json'),
);
