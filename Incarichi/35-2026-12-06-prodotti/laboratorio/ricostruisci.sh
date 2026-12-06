#!/bin/zsh
# Rifà la copia di laboratorio dell'incarico 35 e la compila.
#
# Uso: ricostruisci.sh [cartella di destinazione]
#   predefinita: Applicazione/build-interattivo/lab35-ricostruita (esclusa da .gitignore)
#
# Prende `Codice/` dal commit scritto in base.txt (git archive: l'albero di lavoro non si tocca), vi applica
# differenza.diff e compila StrumentoVerifica in release. Il binario è poi
#   <destinazione>/Codice/.build/release/StrumentoVerifica
# e si usa con ../misure/corri.sh.
set -euo pipefail
QUI="$(cd "$(dirname "$0")" && pwd)"
RADICE="$(cd "$QUI/../../.." && pwd)"
DESTINAZIONE="${1:-$RADICE/Applicazione/build-interattivo/lab35-ricostruita}"
BASE="$(cat "$QUI/base.txt")"
if [ -e "$DESTINAZIONE" ]; then
  echo "RIFIUTATO: $DESTINAZIONE esiste già. Indicare una cartella nuova."; exit 1
fi
mkdir -p "$DESTINAZIONE"
git -C "$RADICE" archive "$BASE" Codice | tar -x -C "$DESTINAZIONE"
( cd "$DESTINAZIONE" && patch -p1 -s < "$QUI/differenza.diff" )
( cd "$DESTINAZIONE/Codice" && swift build -c release --product StrumentoVerifica 2>&1 | tail -1 )
echo "copia ricostruita da $BASE in $DESTINAZIONE"
