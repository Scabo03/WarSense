#!/bin/zsh
# La misura degli annunci delle notizie d'inverno (incarico 34, terza parte): UN COMANDO PER APPARECCHIO.
#
# Copia l'albero di lavoro in `Applicazione/build-interattivo/annunci-34/` (ignorata da git), vi applica `strumenta.sh` —
# il solo registro delle pubblicazioni e delle conclusioni degli annunci, che non cambia ciò che il gioco fa e non entra
# nel gioco: è lo strumento dell'incarico 32 —, compila l'app e il pilota strumentati, accende il simulatore, vi installa
# l'app da zero, avvia il pilota e lancia `misura-annunci.py` coi blocchi «notizie» e «notizie_veloce». Poi spegne
# VoiceOver, ferma il pilota, controlla che VoiceOver sia spento e spegne il simulatore se l'aveva acceso lui.
#
# Uso: corri.sh <iphone|ipad> [istanza, dal secondo in su: 2 se non si dice] [blocchi…]
#      corri.sh compila
set -uo pipefail
QUI="$(cd "$(dirname "$0")" && pwd)"
RADICE="$(cd "$QUI/../../.." && pwd)"
LAB="$RADICE/Applicazione/build-interattivo/annunci-34"
APP="com.scabo.warsense"
ora() { date +%s }

compila() {
  if [ -f "$LAB/compilata.txt" ]; then cat "$LAB/compilata.txt"; return 0; fi
  local t0=$(ora)
  rm -rf "$LAB/albero"; mkdir -p "$LAB/albero/Applicazione" "$LAB/albero/Codice"
  rsync -a --delete --exclude '.build' "$RADICE/Codice/" "$LAB/albero/Codice/" || return 1
  for d in Sorgenti Risorse Esplorazione ProveInterfaccia ProveOspitate; do
    rsync -a --delete "$RADICE/Applicazione/$d/" "$LAB/albero/Applicazione/$d/" || return 1
  done
  cp "$RADICE/Applicazione/project.yml" "$LAB/albero/Applicazione/project.yml"
  zsh "$QUI/strumenta.sh" "$LAB/albero" || return 1
  ( cd "$LAB/albero/Applicazione" && xcodegen generate --quiet ) || return 1
  xcodebuild build-for-testing -project "$LAB/albero/Applicazione/WarSense.xcodeproj" -scheme WarSenseEsplorazione \
    -destination "id=$("$RADICE/scripts/simulatore-warsense.sh" iphone 2)" -derivedDataPath "$LAB/derivati" -quiet \
    > "$LAB/compilazione.log" 2>&1 || { echo "COMPILAZIONE FALLITA: $LAB/compilazione.log"; tail -20 "$LAB/compilazione.log"; return 1; }
  echo "copia strumentata del commit $(git -C "$RADICE" rev-parse --short HEAD) (righe di «git status --short»: $(git -C "$RADICE" status --short | grep -c .)), compilata in $(( $(ora) - t0 )) s il $(date '+%Y-%m-%d %H:%M:%S'); $(xcodebuild -version | tr '\n' ' ')" > "$LAB/compilata.txt"
  cat "$LAB/compilata.txt"
}

if [ "${1:-}" = "compila" ]; then compila; exit $?; fi
TIPO="${1:?manca l'apparecchio: iphone o ipad}"; ISTANZA="${2:-2}"; shift; [ $# -gt 0 ] && shift
[[ "$ISTANZA" == <2-> ]] || { echo "RIFIUTATO: istanza $ISTANZA, il primo apparecchio è del collaudo"; exit 2; }
UDID="$("$RADICE/scripts/simulatore-warsense.sh" "$TIPO" "$ISTANZA" 2>/dev/null)"
[ -n "$UDID" ] || { echo "RIFIUTATO: nessun simulatore di WarSense $TIPO $ISTANZA"; exit 2; }
compila || exit 1
t0=$(ora)
ACCESO=0
if ! xcrun simctl list devices | grep "$UDID" | grep -q "(Booted)"; then xcrun simctl boot "$UDID" && ACCESO=1; fi
xcrun simctl bootstatus "$UDID" -b >/dev/null 2>&1
CARTELLA="$LAB/corse/$TIPO-$ISTANZA"
mkdir -p "$CARTELLA" "$QUI/misure-grezze"; rm -f "$CARTELLA/comandi.jsonl" "$CARTELLA/esiti.jsonl"; rm -rf "$CARTELLA/pilota.xcresult"
xcrun simctl uninstall "$UDID" "$APP" >/dev/null 2>&1
xcrun simctl ui "$UDID" content_size large >/dev/null 2>&1
TEST_RUNNER_INTERATTIVO_CARTELLA="$CARTELLA" TEST_RUNNER_INTERATTIVO_INERZIA=1800 \
nohup xcodebuild test-without-building -project "$LAB/albero/Applicazione/WarSense.xcodeproj" -scheme WarSenseEsplorazione \
  -destination "id=$UDID" -derivedDataPath "$LAB/derivati" -resultBundlePath "$CARTELLA/pilota.xcresult" \
  -only-testing:WarSenseEsplorazione/SessioneInterattivaTest/test_sessione_da_tester > "$CARTELLA/pilota.log" 2>&1 &
PID=$!
python3 "$RADICE/scripts/interattivo.py" "$CARTELLA" --pronto 420 || { tail -20 "$CARTELLA/pilota.log"; exit 1; }
t1=$(ora)
cp "$LAB/compilata.txt" "$QUI/misure-grezze/compilazione.txt"
blocchi=("$@"); [ ${#blocchi[@]} -eq 0 ] && blocchi=(notizie notizie_veloce)
echo "== $(date '+%Y-%m-%d %H:%M:%S') misura su $TIPO $ISTANZA ($UDID), versione ${MISURA_VERSIONE:-dopo}, blocchi ${blocchi[*]}" >> "$QUI/misure-grezze/$TIPO.log"
python3 "$QUI/misura-annunci.py" "$CARTELLA" "$UDID" "$TIPO" "${MISURA_VERSIONE:-dopo}" "$QUI/misure-grezze/$TIPO-${MISURA_VERSIONE:-dopo}.jsonl" "${blocchi[@]}" 2>&1 \
  | tee -a "$QUI/misure-grezze/$TIPO.log"
t2=$(ora)
python3 "$RADICE/scripts/interattivo.py" "$CARTELLA" '{"azione": "vo_spegni", "ascolto": 0.2}' 60 >/dev/null
python3 "$RADICE/scripts/interattivo.py" "$CARTELLA" '{"azione": "termina", "ascolto": 0.2}' 60 >/dev/null
python3 "$RADICE/scripts/interattivo.py" "$CARTELLA" '{"azione": "fine"}' 60 >/dev/null
n=0; while kill -0 "$PID" 2>/dev/null && [ $n -lt 120 ]; do sleep 1; n=$(( n + 1 )); done
"$RADICE/scripts/controlla-voiceover-spento.sh" "$UDID"; vo=$?
xcrun simctl ui "$UDID" content_size large >/dev/null 2>&1
[ $ACCESO -eq 1 ] && xcrun simctl shutdown "$UDID" 2>/dev/null
echo "$(date '+%Y-%m-%d %H:%M:%S') annunci $TIPO $ISTANZA ($UDID): avvio del pilota $(( t1 - t0 )) s, misura $(( t2 - t1 )) s (date +%s); VoiceOver spento: $([ $vo -eq 0 ] && echo sì || echo NO)" | tee -a "$QUI/misure-grezze/tempi.txt"
