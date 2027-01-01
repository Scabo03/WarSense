#!/bin/zsh
# UNA SESSIONE DEL TESTER CON VOICEOVER (incarico 36): accende un simulatore di WarSense, vi installa l'app da
# zero, accende il pilota (`Applicazione/Esplorazione/SessioneInterattivaTest.swift`), fa giocare al tester
# (`scripts/tester.py`) una partita intera, spegne VoiceOver, ferma il pilota, controlla che VoiceOver sia spento
# e spegne il simulatore se l'aveva acceso lui. È il lanciatore degli incarichi 33 e 34, reso permanente: fino
# all'incarico 34 ogni incarico ne teneva una copia fra i propri prodotti.
#
# Compila l'app e il pilota da una COPIA dell'albero di lavoro, presa nel momento in cui parte, dentro
# `Applicazione/build-interattivo/pilota/` (fuori da `Applicazione/build`, che il caricamento cancella): il progetto
# Xcode del repo non si rigenera e il collaudo, che lavora in `Applicazione/build/collaudo`, non si tocca.
#
# Uso:
#   scripts/sessione-da-tester.sh tester <iphone|ipad> <istanza> <nome> [opzioni di scripts/tester.py…]
#       una partita del tester sull'apparecchio indicato; prodotti in $TESTER_PRODOTTI/<tipo>/<nome>/
#   scripts/sessione-da-tester.sh compila
#       soltanto la copia e la compilazione (le altre la fanno da sé, una volta per codice)
#   scripts/sessione-da-tester.sh pilota <iphone|ipad> <istanza> <nome>   accende il pilota e stampa la sua cartella,
#   scripts/sessione-da-tester.sh chiudi <iphone|ipad> <istanza> <nome>   per i passi a mano con scripts/interattivo.py
#
#   TESTER_PRODOTTI   dove vanno i prodotti in testo (predefinito Applicazione/build-interattivo/tester-prodotti)
#   TESTER_LAVORO     la cartella di lavoro (predefinita Applicazione/build-interattivo/pilota)
#   TESTER_PROCESSI   quanti processi dare alla compilazione (incarico 38): una compilazione a pieno carico,
#                     mentre un'altra partita gira, le toglie il simulatore — e il tester non sente più
#   TESTER_VOLUME     il volume del simulatore, da 0 a 100 (predefinito 0: muto). Serve soltanto a confrontare
#   TESTER_PREPARA    uno script Python che riceve la cartella dei valori dell'app (Documenti/Valori) e li cambia
#                     prima che la partita cominci (incarico 39): per far nascere una situazione rara
#
# Convivenza: soltanto i simulatori di WarSense, e MAI il primo iPhone né il primo iPad, che sono del collaudo:
# l'istanza 1 è rifiutata. Nessun comando agisce su tutti i simulatori; si spegne soltanto ciò che questo script ha
# acceso (lo annota in `accesi-da-me.txt`).
set -uo pipefail
RADICE="$(cd "$(dirname "$0")/.." && pwd)"
LAVORO="${TESTER_LAVORO:-$RADICE/Applicazione/build-interattivo/pilota}"
PRODOTTI="${TESTER_PRODOTTI:-$RADICE/Applicazione/build-interattivo/tester-prodotti}"
ALBERO="$LAVORO/albero"
DERIVATI="$LAVORO/derivati"
APP="com.scabo.warsense"
# Ciò da cui dipendono l'app e il pilota: se cambia, si ricompila.
SORGENTI=(Applicazione/Sorgenti Applicazione/Risorse Applicazione/Esplorazione Applicazione/project.yml Codice/Sources Codice/Package.swift)

ora() { date +%s }

rifiuta_il_primo() {  # $1 istanza
  if [[ "$1" != <2-> ]]; then
    echo "RIFIUTATO: istanza «$1». Il primo iPhone e il primo iPad di WarSense sono del collaudo: qui si usa dal secondo in su."
    return 1
  fi
}

udid_di() { "$RADICE/scripts/simulatore-warsense.sh" "$1" "$2" 2>/dev/null }

# L'impronta di ciò da cui dipendono app e pilota: il CONTENUTO di quei percorsi (i file tracciati
# con la loro impronta, più ciò che l'albero di lavoro vi cambia), non il commit. Un commit che tocca
# soltanto documenti o prodotti non fa ricompilare, e non sostituisce i prodotti di compilazione sotto
# i piloti che stanno girando.
firma() {
  ( cd "$RADICE" && { git ls-files -s -- $SORGENTI; git status --porcelain -- $SORGENTI; git diff HEAD -- $SORGENTI; } \
      | shasum -a 256 | cut -d' ' -f1 )
}

# La copia dell'albero e la compilazione, una volta per codice. Chi arriva mentre un altro compila
# aspetta, e trova poi la compilazione già fatta.
compila() {
  mkdir -p "$LAVORO"
  local atteso=0
  until mkdir "$LAVORO/.compilazione-in-corso" 2>/dev/null; do
    sleep 2; atteso=$(( atteso + 2 ))
    if [ $atteso -gt 1200 ]; then
      echo "RIFIUTATO: un'altra compilazione tiene $LAVORO/.compilazione-in-corso da più di 1200 s"; return 1
    fi
  done
  local esito=0 nuova="$(firma)"
  if [ -f "$LAVORO/firma.txt" ] && [ "$(cat "$LAVORO/firma.txt")" = "$nuova" ] \
     && ls "$DERIVATI"/Build/Products/*.xctestrun >/dev/null 2>&1; then
    echo "== compilazione già fatta per questo codice: $(head -1 "$LAVORO/compilazione.txt")"
    # Il commit può essere avanzato senza toccare ciò da cui dipendono app e pilota: lo si annota.
    local adesso="$(git -C "$RADICE" rev-parse --short HEAD)"
    if ! grep -q "commit $adesso" "$LAVORO/compilazione.txt"; then
      echo "anche al commit $adesso ($(date '+%Y-%m-%d %H:%M:%S')) ciò da cui dipendono app e pilota ha la stessa impronta: nessuna ricompilazione" >> "$LAVORO/compilazione.txt"
    fi
  else
    echo "== copia dell'albero di lavoro e compilazione (app e pilota) =="
    local t0=$(ora)
    mkdir -p "$ALBERO/Applicazione" "$ALBERO/Codice"
    rsync -a --delete --exclude '.build' "$RADICE/Codice/" "$ALBERO/Codice/" || esito=1
    for d in Sorgenti Risorse Esplorazione ProveInterfaccia ProveOspitate; do
      rsync -a --delete "$RADICE/Applicazione/$d/" "$ALBERO/Applicazione/$d/" || esito=1
    done
    cp "$RADICE/Applicazione/project.yml" "$ALBERO/Applicazione/project.yml" || esito=1
    local commit="$(git -C "$RADICE" rev-parse --short HEAD)" ramo="$(git -C "$RADICE" branch --show-current)"
    local stato="$(git -C "$RADICE" status --short)"
    if [ $esito -eq 0 ]; then ( cd "$ALBERO/Applicazione" && xcodegen generate --quiet ) || esito=1; fi
    if [ $esito -eq 0 ]; then
      # zsh non divide in parole un'espansione: il limite dei processi va dato come due argomenti.
      local limite=()
      [ -n "${TESTER_PROCESSI:-}" ] && limite=(-jobs "$TESTER_PROCESSI")
      xcodebuild build-for-testing -project "$ALBERO/Applicazione/WarSense.xcodeproj" -scheme WarSenseEsplorazione \
        -destination "id=$(udid_di iphone 2)" -derivedDataPath "$DERIVATI" "${limite[@]}" -quiet > "$LAVORO/compilazione.log" 2>&1 || esito=1
    fi
    if [ $esito -eq 0 ]; then
      echo "$nuova" > "$LAVORO/firma.txt"
      {
        echo "commit $commit, ramo $ramo, righe di «git status --short»: $(print -r -- "$stato" | grep -c .), compilato in $(( $(ora) - t0 )) s (date +%s) il $(date '+%Y-%m-%d %H:%M:%S')"
        echo "«git status --short» al momento della copia:"
        print -r -- "$stato"
        echo "impronta di ciò da cui dipendono app e pilota ($SORGENTI): $nuova"
        echo "$(xcodebuild -version | tr '\n' ' ')"
      } > "$LAVORO/compilazione.txt"
      echo "== compilato: $(head -1 "$LAVORO/compilazione.txt")"
    else
      echo "COMPILAZIONE FALLITA: $LAVORO/compilazione.log"; tail -30 "$LAVORO/compilazione.log" 2>/dev/null
    fi
  fi
  rmdir "$LAVORO/.compilazione-in-corso"
  return $esito
}

acceso() { xcrun simctl list devices | grep "$1" | grep -q "(Booted)" }

accendi() {  # $1 udid
  if ! acceso "$1"; then
    xcrun simctl boot "$1" && echo "$1" >> "$LAVORO/accesi-da-me.txt"
  fi
  xcrun simctl bootstatus "$1" -b >/dev/null 2>&1
  "$RADICE/scripts/volume-warsense.sh" "$1" "${TESTER_VOLUME:-0}"
}

# MUTO (richiesta del titolare del 2027-01-01): VoiceOver parla e il pilota lo raccoglie, ma dagli altoparlanti del Mac non
# esce nulla. Si fa quando il pilota è pronto, subito prima di accendere VoiceOver, perché un simulatore appena acceso legge 0
# e poco dopo si rimette da sé al volume predefinito; e si rilegge dopo. Chi non è muto non gioca.
accendi_la_voce() {  # $1 udid, $2 cartella
  local chiesto="${TESTER_VOLUME:-0}"
  # Acceso da mezzo minuto, lo zero che si legge qui è quello vero: se c'è già non si riscrive.
  [ "$("$RADICE/scripts/volume-warsense.sh" "$1" leggi)" = "$chiesto" ] \
    || "$RADICE/scripts/volume-warsense.sh" "$1" "$chiesto" || return 1
  python3 "$RADICE/scripts/interattivo.py" "$2" '{"azione": "vo_accendi", "ascolto": 1}' 120 >/dev/null
  local letto="$("$RADICE/scripts/volume-warsense.sh" "$1" leggi)"
  [ "$letto" = "$chiesto" ] && return 0
  echo "RIFIUTATO: accesa la voce, il volume del simulatore è «$letto» e non $chiesto"; return 1
}

spegni() {  # $1 udid: soltanto se l'ha acceso questo script
  if [ "${PILOTA_TIENI_ACCESO:-0}" = "1" ]; then return 0; fi
  if [ -f "$LAVORO/accesi-da-me.txt" ] && grep -q "$1" "$LAVORO/accesi-da-me.txt"; then
    xcrun simctl shutdown "$1" 2>/dev/null
    grep -v "$1" "$LAVORO/accesi-da-me.txt" > "$LAVORO/accesi-da-me.tmp"; mv "$LAVORO/accesi-da-me.tmp" "$LAVORO/accesi-da-me.txt"
    echo "  simulatore $1 spento"
  else
    echo "  simulatore $1 lasciato com'era: non l'aveva acceso questo script"
  fi
}

# Accende il pilota su un simulatore, con l'app installata da zero (nessun regno di corse precedenti).
pilota_su() {  # $1 udid, $2 cartella
  local udid="$1" cartella="$2"
  mkdir -p "$cartella"
  rm -f "$cartella/comandi.jsonl" "$cartella/esiti.jsonl"; rm -rf "$cartella/pilota.xcresult"
  xcrun simctl uninstall "$udid" "$APP" >/dev/null 2>&1
  xcrun simctl ui "$udid" content_size large >/dev/null 2>&1
  TEST_RUNNER_INTERATTIVO_CARTELLA="$cartella" TEST_RUNNER_INTERATTIVO_INERZIA="${PILOTA_INERZIA:-1800}" \
  nohup xcodebuild test-without-building -project "$ALBERO/Applicazione/WarSense.xcodeproj" -scheme WarSenseEsplorazione \
    -destination "id=$udid" -derivedDataPath "$DERIVATI" -resultBundlePath "$cartella/pilota.xcresult" \
    -only-testing:WarSenseEsplorazione/SessioneInterattivaTest/test_sessione_da_tester > "$cartella/pilota.log" 2>&1 &
  echo $! > "$cartella/pilota.pid"
  python3 "$RADICE/scripts/interattivo.py" "$cartella" --pronto "${PILOTA_ATTESA:-420}" || return 1
  # Il servitore degli appunti: dà al pilota la pronuncia INTERA di VoiceOver, che il servizio delle
  # prove tronca a 64 caratteri. Finisce da sé col pilota; chiudi_pilota lo ferma comunque.
  rm -rf "$cartella/appunti"
  nohup python3 "$RADICE/scripts/interattivo.py" "$cartella" --appunti "$udid" > "$cartella/appunti.log" 2>&1 &
  echo $! > "$cartella/appunti.pid"
}

# Spegne VoiceOver, ferma il pilota, riporta il testo alla dimensione predefinita e l'apparecchio in
# verticale, e controlla col cancello che VoiceOver sia spento. Se il pilota era caduto lasciandolo
# acceso, lo riaccende per il tempo di spegnerlo.
chiudi_pilota() {  # $1 udid, $2 cartella
  local udid="$1" cartella="$2" pid n=0
  pid="$(cat "$cartella/pilota.pid" 2>/dev/null)"
  if [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null; then
    python3 "$RADICE/scripts/interattivo.py" "$cartella" '{"azione": "orientamento", "verso": "verticale", "ascolto": 0.2}' 60 >/dev/null
    python3 "$RADICE/scripts/interattivo.py" "$cartella" '{"azione": "vo_spegni", "ascolto": 0.2}' 60 >/dev/null
    python3 "$RADICE/scripts/interattivo.py" "$cartella" '{"azione": "termina", "ascolto": 0.2}' 60 >/dev/null
    python3 "$RADICE/scripts/interattivo.py" "$cartella" '{"azione": "fine"}' 60 >/dev/null
    while kill -0 "$pid" 2>/dev/null && [ $n -lt 120 ]; do sleep 1; n=$(( n + 1 )); done
  fi
  local servitore="$(cat "$cartella/appunti.pid" 2>/dev/null)"
  if [ -n "$servitore" ] && kill -0 "$servitore" 2>/dev/null; then
    sleep 5; kill -0 "$servitore" 2>/dev/null && kill "$servitore" 2>/dev/null
  fi
  xcrun simctl ui "$udid" content_size large >/dev/null 2>&1
  if ! "$RADICE/scripts/controlla-voiceover-spento.sh" "$udid"; then
    echo "  VoiceOver era rimasto acceso: si riaccende il pilota per spegnerlo"
    local rimedio="$cartella-rimedio"
    pilota_su "$udid" "$rimedio" >/dev/null
    python3 "$RADICE/scripts/interattivo.py" "$rimedio" '{"azione": "vo_accendi", "ascolto": 0.5}' 90 >/dev/null
    python3 "$RADICE/scripts/interattivo.py" "$rimedio" '{"azione": "vo_spegni", "ascolto": 0.2}' 60 >/dev/null
    python3 "$RADICE/scripts/interattivo.py" "$rimedio" '{"azione": "fine"}' 60 >/dev/null
    sleep 8
    "$RADICE/scripts/controlla-voiceover-spento.sh" "$udid"
  fi
}

consegna() {  # $1 cartella del pilota, $2 cartella dei prodotti
  mkdir -p "$2"
  # I comandi e gli esiti del pilota in una partita intera sono decine di megabyte: restano nella cartella di
  # lavoro, e fra i prodotti vanno il diario del tester, i tempi e le schermate.
  [ -d "$1/schermate" ] && rsync -a "$1/schermate/" "$2/schermate/"
  [ -f "$1/comandi.jsonl" ] && wc -l < "$1/comandi.jsonl" | awk '{print "comandi dati al pilota: " $1}' > "$2/pilota.txt"
  [ -f "$1/esiti.jsonl" ] && wc -c < "$1/esiti.jsonl" | awk '{print "byte degli esiti del pilota: " $1}' >> "$2/pilota.txt"
  return 0
}

case "${1:-}" in
  compila)
    compila ;;

  tester)
    tipo="${2:?manca l'apparecchio}"; istanza="${3:?manca l'istanza}"; nome="${4:?manca il nome della corsa}"; shift 4
    rifiuta_il_primo "$istanza" || exit 2
    t0=$(ora)
    compila || exit 1
    udid="$(udid_di "$tipo" "$istanza")"
    [ -n "$udid" ] || { echo "RIFIUTATO: nessun simulatore di WarSense «$tipo» $istanza"; exit 2; }
    cartella="$LAVORO/corse/$tipo-$istanza-$nome"; prodotti="$PRODOTTI/$tipo/$nome"
    echo "== tester «$nome» su $tipo $istanza ($udid): $@ =="
    accendi "$udid"
    pilota_su "$udid" "$cartella" || { echo "il pilota non è partito: $cartella/pilota.log"; tail -20 "$cartella/pilota.log"; exit 1; }
    # Il diario si scrive DIRETTAMENTE fra i prodotti, una riga alla volta, perché un'interruzione non lo perda.
    mkdir -p "$prodotti"
    rm -f "$prodotti/diario.jsonl"
    python3 "$RADICE/scripts/interattivo.py" "$cartella" '{"azione": "avvia", "ascolto": 2}' 120 >/dev/null
    if [ -n "${TESTER_PREPARA:-}" ]; then
      # LA PARTITA PREPARATA (incarico 39): il primo avvio ha copiato i valori del gioco nella cartella Documenti
      # dell'app; la si chiude, lo script indicato li cambia lì — la via che il gioco dà a chi li mette a punto
      # (00 §15.4) —, e la si riavvia coi valori cambiati. Serve a far nascere una situazione rara, per esempio
      # un contrattacco al secondo anno; il diario e la nota della partita dichiarano che è preparata.
      python3 "$RADICE/scripts/interattivo.py" "$cartella" '{"azione": "termina", "ascolto": 1}' 60 >/dev/null
      dati="$(xcrun simctl get_app_container "$udid" "$APP" data 2>/dev/null)"
      if [ -z "$dati" ] || ! python3 "$TESTER_PREPARA" "$dati/Documents/Valori" > "$prodotti/preparazione.txt" 2>&1; then
        echo "RIFIUTATO: la preparazione «$TESTER_PREPARA» non è riuscita"; cat "$prodotti/preparazione.txt" 2>/dev/null
        chiudi_pilota "$udid" "$cartella"; spegni "$udid"; exit 1
      fi
      echo "== partita preparata con $TESTER_PREPARA: $(cat "$prodotti/preparazione.txt")"
      python3 "$RADICE/scripts/interattivo.py" "$cartella" '{"azione": "avvia", "ascolto": 2}' 120 >/dev/null
    fi
    accendi_la_voce "$udid" "$cartella" || { chiudi_pilota "$udid" "$cartella"; spegni "$udid"; exit 1; }
    cp "$LAVORO/compilazione.txt" "$prodotti/compilazione.txt"
    t1=$(ora)
    TESTER_UDID="$udid" TESTER_DIARIO="$prodotti/diario.jsonl" python3 "$RADICE/scripts/tester.py" "$cartella" "$@" 2>&1 | tee "$prodotti/tester.log"
    t2=$(ora)
    volume="$("$RADICE/scripts/volume-warsense.sh" "$udid" leggi)"
    chiudi_pilota "$udid" "$cartella"; vo=$?
    spegni "$udid"
    consegna "$cartella" "$prodotti"
    echo "$(date '+%Y-%m-%d %H:%M:%S') tester «$nome» $tipo $istanza ($udid), argomenti «$*»: avvio $(( t1 - t0 )) s, partita $(( t2 - t1 )) s, chiusura $(( $(ora) - t2 )) s (date +%s); VoiceOver spento: $([ $vo -eq 0 ] && echo sì || echo NO); volume alla fine: ${volume:-non letto}" \
      | tee -a "$prodotti/tempi.txt"
    ;;

  pilota)
    tipo="${2:?manca l'apparecchio}"; istanza="${3:?manca l'istanza}"; nome="${4:?manca il nome}"
    rifiuta_il_primo "$istanza" || exit 2
    compila || exit 1
    udid="$(udid_di "$tipo" "$istanza")"
    cartella="$LAVORO/corse/$tipo-$istanza-$nome"
    accendi "$udid"
    pilota_su "$udid" "$cartella" || { tail -20 "$cartella/pilota.log"; exit 1; }
    echo "cartella del pilota: $cartella"
    echo "simulatore: $udid"
    ;;

  chiudi)
    tipo="${2:?manca l'apparecchio}"; istanza="${3:?manca l'istanza}"; nome="${4:?manca il nome}"
    rifiuta_il_primo "$istanza" || exit 2
    udid="$(udid_di "$tipo" "$istanza")"
    chiudi_pilota "$udid" "$LAVORO/corse/$tipo-$istanza-$nome"
    spegni "$udid"
    ;;

  *)
    sed -n '2,27p' "$0"; exit 2 ;;
esac
