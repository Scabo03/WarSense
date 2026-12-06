#!/bin/zsh
# La prova dal vivo dei salvataggi della build 34 (incarico 34, terza parte): UN COMANDO.
#
# 1. Copia il codice del commit 08125a2 — quello da cui la build 34 è stata compilata — in una cartella di laboratorio
#    fuori dal repo versionato (`Applicazione/build-interattivo/salvataggi-34/`, ignorata da git), ne genera il progetto
#    e compila l'app e il pilota (`SessioneInterattivaTest`) di allora.
# 2. Sul TERZO iPhone di WarSense (il primo è del collaudo, il secondo del tester) toglie l'app, avvia il pilota della
#    build 34 e con `salvataggi-build-34.py scrivi` comincia un regno, una campagna di prova e uno scontro.
# 3. Compila, se non lo è già, l'app e il pilota del codice di oggi col lanciatore del tester (`../tester/corri.sh
#    compila`), e li avvia SENZA togliere l'app: l'app nuova si installa sopra quella vecchia, come per chi aggiorna.
#    Con `salvataggi-build-34.py rileggi` riprende i tre salvataggi.
# 4. Spegne VoiceOver, ferma il pilota, controlla che VoiceOver sia spento e spegne il simulatore se l'aveva acceso lui.
#
# Convivenza: soltanto i simulatori di WarSense, e MAI il primo iPhone; nessun comando agisce su tutti i simulatori.
set -uo pipefail
QUI="$(cd "$(dirname "$0")" && pwd)"
RADICE="$(cd "$QUI/../../.." && pwd)"
LAB="$RADICE/Applicazione/build-interattivo/salvataggi-34"
APP="com.scabo.warsense"
ISTANZA="${PILOTA_ISTANZA:-3}"
[[ "$ISTANZA" == <2-> ]] || { echo "RIFIUTATO: istanza $ISTANZA, il primo iPhone è del collaudo"; exit 2; }
UDID="$("$RADICE/scripts/simulatore-warsense.sh" iphone "$ISTANZA" 2>/dev/null)"
[ -n "$UDID" ] || { echo "RIFIUTATO: nessun simulatore di WarSense iphone $ISTANZA"; exit 2; }
ora() { date +%s }
t0=$(ora)

echo "== 1. la copia del commit 08125a2 e la compilazione dell'app della build 34 =="
if [ ! -f "$LAB/compilata.txt" ]; then
  rm -rf "$LAB"; mkdir -p "$LAB/albero"
  git -C "$RADICE" archive 08125a2 Applicazione Codice | tar -x -C "$LAB/albero" || exit 1
  ( cd "$LAB/albero/Applicazione" && xcodegen generate --quiet ) || exit 1
  xcodebuild build-for-testing -project "$LAB/albero/Applicazione/WarSense.xcodeproj" -scheme WarSenseEsplorazione \
    -destination "id=$UDID" -derivedDataPath "$LAB/derivati" -quiet > "$LAB/compilazione.log" 2>&1 \
    || { echo "COMPILAZIONE FALLITA: $LAB/compilazione.log"; tail -20 "$LAB/compilazione.log"; exit 1; }
  echo "commit 08125a2 compilato il $(date '+%Y-%m-%d %H:%M:%S') in $(( $(ora) - t0 )) s; $(xcodebuild -version | tr '\n' ' ')" > "$LAB/compilata.txt"
fi
cat "$LAB/compilata.txt"
t1=$(ora)

accendi() {
  if ! xcrun simctl list devices | grep "$UDID" | grep -q "(Booted)"; then
    xcrun simctl boot "$UDID" && echo "$UDID" > "$LAB/acceso-da-me.txt"
  fi
  xcrun simctl bootstatus "$UDID" -b >/dev/null 2>&1
}

pilota() {  # $1 cartella, $2 derivati, $3 progetto
  local cartella="$1"
  mkdir -p "$cartella"; rm -f "$cartella/comandi.jsonl" "$cartella/esiti.jsonl"; rm -rf "$cartella/pilota.xcresult"
  xcrun simctl ui "$UDID" content_size large >/dev/null 2>&1
  TEST_RUNNER_INTERATTIVO_CARTELLA="$cartella" TEST_RUNNER_INTERATTIVO_INERZIA=1800 \
  nohup xcodebuild test-without-building -project "$3" -scheme WarSenseEsplorazione \
    -destination "id=$UDID" -derivedDataPath "$2" -resultBundlePath "$cartella/pilota.xcresult" \
    -only-testing:WarSenseEsplorazione/SessioneInterattivaTest/test_sessione_da_tester > "$cartella/pilota.log" 2>&1 &
  echo $! > "$cartella/pilota.pid"
  python3 "$RADICE/scripts/interattivo.py" "$cartella" --pronto 420 || { tail -20 "$cartella/pilota.log"; return 1; }
}

ferma() {  # $1 cartella
  local cartella="$1" pid n=0
  pid="$(cat "$cartella/pilota.pid" 2>/dev/null)"
  python3 "$RADICE/scripts/interattivo.py" "$cartella" '{"azione": "vo_spegni", "ascolto": 0.2}' 60 >/dev/null
  python3 "$RADICE/scripts/interattivo.py" "$cartella" '{"azione": "termina", "ascolto": 0.2}' 60 >/dev/null
  python3 "$RADICE/scripts/interattivo.py" "$cartella" '{"azione": "fine"}' 60 >/dev/null
  while [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null && [ $n -lt 120 ]; do sleep 1; n=$(( n + 1 )); done
}

echo "== 2. con l'app della build 34: un regno, una campagna, uno scontro =="
accendi
xcrun simctl uninstall "$UDID" "$APP" >/dev/null 2>&1
CARTELLA_VECCHIA="$LAB/corse/vecchia"
pilota "$CARTELLA_VECCHIA" "$LAB/derivati" "$LAB/albero/Applicazione/WarSense.xcodeproj" || exit 1
python3 "$QUI/salvataggi-build-34.py" "$CARTELLA_VECCHIA" "$UDID" scrivi "$QUI/stato-scritto.json" "$QUI/diario.jsonl" 2>&1 | tee "$QUI/uscita-scrivi.txt"
ferma "$CARTELLA_VECCHIA"
t2=$(ora)

echo "== 3. l'app di oggi, installata sopra senza togliere quella della build 34 =="
"$RADICE/Incarichi/34-2026-12-06-prodotti/tester/corri.sh" compila || exit 1
NUOVI="$RADICE/Applicazione/build/pilota-34"
cp "$NUOVI/compilazione.txt" "$QUI/compilazione-dell-app-nuova.txt"
CARTELLA_NUOVA="$LAB/corse/nuova"
pilota "$CARTELLA_NUOVA" "$NUOVI/derivati" "$NUOVI/albero/Applicazione/WarSense.xcodeproj" || exit 1
python3 "$QUI/salvataggi-build-34.py" "$CARTELLA_NUOVA" "$UDID" rileggi "$QUI/stato-scritto.json" "$QUI/diario.jsonl" 2>&1 | tee "$QUI/uscita-rileggi.txt"
ferma "$CARTELLA_NUOVA"
t3=$(ora)

echo "== 4. VoiceOver spento, simulatore =="
"$RADICE/scripts/controlla-voiceover-spento.sh" "$UDID"; vo=$?
xcrun simctl ui "$UDID" content_size large >/dev/null 2>&1
if [ -f "$LAB/acceso-da-me.txt" ]; then xcrun simctl shutdown "$UDID" 2>/dev/null; rm -f "$LAB/acceso-da-me.txt"; echo "simulatore $UDID spento"; fi
echo "$(date '+%Y-%m-%d %H:%M:%S') salvataggi della build 34 su iphone $ISTANZA ($UDID): compilazione dell'app della build 34 $(( t1 - t0 )) s, scrittura $(( t2 - t1 )) s, app nuova e rilettura $(( t3 - t2 )) s (date +%s); VoiceOver spento: $([ $vo -eq 0 ] && echo sì || echo NO)" | tee -a "$QUI/tempi.txt"
