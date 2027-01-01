#!/bin/zsh
# L'INTERO collaudo del progetto, in un solo comando e in un solo posto.
#
# Perché esiste. Fino al 2026-08-05 il collaudo era eseguito da due luoghi
# (`.github/workflows/collaudo.yml` e `scripts/carica-testflight.sh`) e in
# entrambi si fermava a `swift test`, cioè alle prove del pacchetto: le prove
# ospitate e quelle d'interfaccia non erano cancello per nulla, né in
# integrazione continua né prima di un caricamento. Sono precisamente le prove
# che vivono al livello in cui i difetti riferiti dal titolare si sono
# manifestati (esame-critico.md §3.4). 05 §14.1 prescrive che TUTTO giri a ogni
# modifica; questo script è la sola sede in cui quel «tutto» è definito, e i due
# chiamanti lo invocano invece di elencare i propri passi.
#
# Si ferma al primo fallimento e restituisce un codice diverso da zero.
# Uso: ./scripts/collaudo-completo.sh
set -euo pipefail

RADICE="$(cd "$(dirname "$0")/.." && pwd)"

echo "== 0/3 Cancello dei simboli d'archetipo (biiezione archetipi <-> simboli, RDA-97) =="
# Rifiuta prima di ogni altra cosa un archetipo senza simbolo o un simbolo orfano:
# è più economico del collaudo intero e coglie il disallineamento alla radice.
"$RADICE/scripts/verifica-simboli.sh"

echo "== 0b/3 Cancello delle impronte dei Contenuti (RDA-105) =="
# Rifiuta PRIMA delle prove del pacchetto un file di Contenuti cambiato senza
# rigenerare il manifest: senza questo cancello la discordanza faceva fallire in
# massa prove che sembravano regressioni, e la causa restava opaca. Qui il
# fallimento dichiara la causa e il comando in una riga sola, in due secondi.
python3 "$RADICE/scripts/rigenera-impronte.py" --verifica

echo "== 0c/3 Cancello: VoiceOver spento sul simulatore delle prove d'interfaccia (incarico 30) =="
# Rifiuta in pochi secondi, prima dei minuti del collaudo, un simulatore su cui una sessione del
# pilota ha lasciato VoiceOver acceso: le prove d'interfaccia vi fallirebbero tutte, e il fallimento
# sembrerebbe un difetto dell'app. Il simulatore è quello RISERVATO a WarSense (incarico 27).
UDID=$("$RADICE/scripts/simulatore-warsense.sh" iphone)
"$RADICE/scripts/controlla-voiceover-spento.sh" "$UDID"
# I suoni del gioco non escono dagli altoparlanti del Mac. Non riuscirci non ferma il collaudo: non prova nulla del gioco.
"$RADICE/scripts/volume-warsense.sh" "$UDID" || echo "  il simulatore resta col volume che ha"

echo "== 0d/3 Cancello delle deleghe: nessun documento che prescrive lascia una scelta al titolare (incarico 36) =="
# La regola «Chi decide» di CLAUDE.md: ciò che il titolare non ha fissato lo decide la sessione, e lo
# scrive. Rifiuta le formule che rimandano una scelta a lui nei documenti che prescrivono.
python3 "$RADICE/scripts/controlla-deleghe.py"

echo "== 0e/3 Cancello dei traguardi: la linea di base del bilanciamento sta nelle fasce dichiarate (incarico 37) =="
# I traguardi dei cantieri del progetto d'insieme (`Bilanciamento/traguardi.json`), letti sulle metriche della
# linea di base committata: rifiuta il traguardo dichiarato raggiunto che è fuori dalla fascia e quello
# dichiarato da raggiungere che vi è dentro. Non fa correre nulla: legge un file, in meno di un secondo.
python3 "$RADICE/scripts/bilanciamento.py" traguardi --senza-compilare

echo "== 1/3 Collaudo del pacchetto (Motore, Dati, Sessione, Segnali, Verifica, Confini) =="
# Nessuna pipe: con `set -o pipefail` il fallimento si propaga comunque, ma senza
# pipe l'uscita del collaudo arriva intera a chi legge.
( cd "$RADICE/Codice" && swift test )

echo "== 2/3 Generazione del progetto applicativo dalla sua sorgente di verità =="
# `project.yml` è la sorgente di verità (memoria-infrastruttura, «Progetto
# applicativo»): il collaudo gira su ciò che quel file descrive, non su un
# `.xcodeproj` eventualmente andato alla deriva.
( cd "$RADICE/Applicazione" && xcodegen generate )

echo "== 3/3 Prove ospitate e d'interfaccia sul simulatore =="
# Il simulatore è quello RISERVATO a WarSense (incarico 27), scelto al passo 0c:
# l'iPhone dedicato, creato da sé se manca, sul runtime iOS più recente. Fino
# all'incarico 26 si prendeva «il primo iPhone disponibile», che poteva essere lo
# stesso usato da un altro progetto. `WARSENSE_SIMULATORE` permette ancora di imporne uno.
DESTINAZIONE="id=$UDID"

# Il fascio di risultati serve al conteggio delle prove dall'ESECUTORE (sessione
# 06): i numeri riportati nei resoconti venivano da uno scanner Python, perché
# `-quiet` sopprime le righe per bersaglio. Il fascio conserva il conteggio vero,
# che `scripts/conta-prove.sh` legge con xcresulttool.
RISULTATI="${WARSENSE_RISULTATI:-$RADICE/Applicazione/build/collaudo-risultati.xcresult}"
rm -rf "$RISULTATI"
# Le 144 sessioni complete per l'interfaccia (test_00_3_9) sono ESCLUSE: costano
# venti minuti e cinquanta e girano nella sola corsa separata (RDA-83, S11). Resta
# test_00_3_1, il sottoinsieme di 24. L'esclusione è per NOME e non per variabile
# d'ambiente, perché xcodebuild non propaga l'ambiente della shell al simulatore.
xcodebuild test \
  -project "$RADICE/Applicazione/WarSense.xcodeproj" \
  -scheme WarSense \
  -destination "$DESTINAZIONE" \
  -derivedDataPath "${WARSENSE_DERIVATI:-$RADICE/Applicazione/build/collaudo}" \
  -resultBundlePath "$RISULTATI" \
  -skip-testing:WarSenseTest/SessioniPerInterfacciaTest/test_00_3_9_ogni_configurazione_completa_giocata_al_dito \
  -quiet

echo "== Conteggio delle prove ospitate e d'interfaccia, dall'esecutore =="
# Non si sopprime più il conteggio: viene dal fascio di risultati dell'esecutore,
# non da uno scanner. Non fatale: un conteggio non estratto non ferma il collaudo.
"$RADICE/scripts/conta-prove.sh" "$RISULTATI" || echo "  (conteggio non estratto)"

echo "== Collaudo completo: tutto verde =="
