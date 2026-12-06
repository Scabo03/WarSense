#!/bin/zsh
# Le misure dell'incarico 35: UNA VARIANTE PER CHIAMATA, quattro corse — il banco del regno e la misura della
# frequenza, ciascuno col tattico di serie e col tattico pari.
#
# Uso:
#   corri.sh <binario di StrumentoVerifica> <nome della variante> [opzioni di laboratorio]
#
#   <binario>   Codice/.build/release/StrumentoVerifica per il codice del principale («oggi»); quello della copia
#               di laboratorio per le varianti (vedi laboratorio/LEGGIMI.md)
#   <nome>      la cartella dei dati, accanto a questo script
#   [opzioni]   ciò che segue «--lab» nella copia di laboratorio, per esempio «sortita=1,guardia=1»
#
# Dimensioni: banco del regno 200 partite di 5 anni per condotta (mille anni per condotta); frequenza 200
# partite per mappa e per condotta, 730 giornate al più. Sono quelle degli incarichi 33 e 34.
# I dati grezzi (una riga JSON per anno o per partita) si scrivono compressi (.jsonl.gz), perché i prodotti
# dell'incarico stiano nei venti megabyte; i rapporti in testo dello strumento restano accanto.
set -euo pipefail
QUI="$(cd "$(dirname "$0")" && pwd)"
BINARIO="$1"; NOME="$2"; LAB="${3:-}"
USCITA="$QUI/$NOME"
rm -rf "$USCITA"; mkdir -p "$USCITA"
lab=()
[ -n "$LAB" ] && lab=(--lab "$LAB")
inizio=$(date +%s)
"$BINARIO" --regno 200 --anni 5 $lab --uscita "$USCITA/regno" > /dev/null
"$BINARIO" --regno 200 --anni 5 --tattico-pari $lab --uscita "$USCITA/regno-tattico-pari" > /dev/null
"$BINARIO" --frequenza-battaglie 200 --giornate-massime 730 $lab --uscita "$USCITA/frequenza" > /dev/null
"$BINARIO" --frequenza-battaglie 200 --giornate-massime 730 --tattico-pari $lab --uscita "$USCITA/frequenza-tattico-pari" > /dev/null
fine=$(date +%s)
rm -f "$USCITA"/regno*/notizie-campione.jsonl
gzip -9 -n "$USCITA"/*/*.jsonl
echo "variante=$NOME opzioni=${LAB:-nessuna} binario=$BINARIO secondi=$(( fine - inizio )) quando=$(date '+%Y-%m-%d %H:%M:%S')" > "$USCITA/corsa.txt"
cat "$USCITA/corsa.txt"
