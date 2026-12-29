#!/bin/zsh
# S35J COL PILOTA (incarico 38): accende il pilota su un simulatore di WarSense, apre l'app con VoiceOver, fa
# giocare lo scontro di prova a una versione del tester (`scontro-col-tester.py`), spegne VoiceOver e il simulatore
# che ha acceso. Usa `scripts/sessione-da-tester.sh pilota|chiudi`, e quindi soltanto i simulatori di WarSense dal
# secondo in su.
#
# Uso: corri.sh <iphone|ipad> <istanza> <nome> <tester.py da usare> [opzioni del tester…]
set -uo pipefail
QUI="$(cd "$(dirname "$0")" && pwd)"
RADICE="$(cd "$QUI/../../.." && pwd)"
tipo="$1"; istanza="$2"; nome="$3"; programma="$4"; shift 4
LAVORO="${TESTER_LAVORO:-$RADICE/Applicazione/build-interattivo/pilota}"
cartella="$LAVORO/corse/$tipo-$istanza-$nome"
prodotti="$QUI/$tipo-$nome"
mkdir -p "$prodotti"; rm -f "$prodotti/diario.jsonl"
t0=$(date +%s)
"$RADICE/scripts/sessione-da-tester.sh" pilota "$tipo" "$istanza" "$nome" || exit 1
python3 "$RADICE/scripts/interattivo.py" "$cartella" '{"azione": "avvia", "ascolto": 2}' 120 >/dev/null
python3 "$RADICE/scripts/interattivo.py" "$cartella" '{"azione": "vo_accendi", "ascolto": 1}' 120 >/dev/null
cp "$LAVORO/compilazione.txt" "$prodotti/compilazione.txt"
t1=$(date +%s)
TESTER_DIARIO="$prodotti/diario.jsonl" python3 "$QUI/scontro-col-tester.py" "$cartella" "$programma" "$@" 2>&1 | tee "$prodotti/tester.log"
t2=$(date +%s)
"$RADICE/scripts/sessione-da-tester.sh" chiudi "$tipo" "$istanza" "$nome"
[ -d "$cartella/schermate" ] && rsync -a "$cartella/schermate/" "$prodotti/schermate/"
echo "$(date '+%Y-%m-%d %H:%M:%S') scontro di prova «$nome» su $tipo $istanza col tester $(basename "$programma"): avvio $(( t1 - t0 )) s, scontro $(( t2 - t1 )) s, chiusura $(( $(date +%s) - t2 )) s (date +%s)" | tee -a "$prodotti/tempi.txt"
