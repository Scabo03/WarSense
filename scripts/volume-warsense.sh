#!/bin/zsh
# Il volume di UN simulatore di WarSense (richiesta del titolare del 2027-01-01): a zero, perché VoiceOver e i suoni del gioco
# non escano dagli altoparlanti del Mac. La voce resta accesa e continua a parlare: il pilota la raccoglie lo stesso.
#
# Come. `devicectl device settings audio --volume` cambia il volume di un apparecchio solo: non tocca il volume del Mac né
# quello degli altri simulatori, e non apre Device Hub, che chiudendosi li spegnerebbe tutti.
#
# I CANCELLI. Rifiuta un apparecchio che non si chiama «WarSense …», prima di qualunque comando su di lui; e dopo aver
# scritto il volume lo rilegge, e rifiuta se non è quello chiesto.
#
# Uso: scripts/volume-warsense.sh <UDID> [volume=0]     mette il volume, acceso l'apparecchio se era spento
#      scripts/volume-warsense.sh <UDID> leggi          lo stampa e basta
# Esce con 2 se l'apparecchio non è di WarSense, con 1 se il volume non è quello chiesto.
set -uo pipefail
UDID="${1:?manca l'UDID del simulatore}"; VOLUME="${2:-0}"
RIGA="$(xcrun simctl list devices | grep -F "($UDID)")"
case "$RIGA" in
  "    WarSense "*) ;;
  *) echo "RIFIUTATO: $UDID non è un simulatore di WarSense (${RIGA:-nessun apparecchio con quell'identificativo}): non lo tocco" >&2; exit 2 ;;
esac
leggi() { xcrun devicectl device info audio --device "$UDID" --timeout 30 2>/dev/null </dev/null | sed -n 's/^Volume: *//p' }
if [ "$VOLUME" = "leggi" ]; then leggi; exit 0; fi
if [[ "$VOLUME" != <0-100> ]]; then echo "RIFIUTATO: volume «$VOLUME», va da 0 a 100" >&2; exit 1; fi
if [[ "$RIGA" != *"(Booted)"* ]]; then
  xcrun simctl boot "$UDID" 2>/dev/null; xcrun simctl bootstatus "$UDID" -b >/dev/null 2>&1
fi
PRIMA="$(leggi)"
for prova in 1 2 3; do
  xcrun devicectl device settings audio --device "$UDID" --volume "$VOLUME" --timeout 30 >/dev/null 2>&1 </dev/null
  DOPO="$(leggi)"
  [ "$DOPO" = "$VOLUME" ] && { echo "  volume del simulatore $UDID: ${PRIMA:-?} → $DOPO"; exit 0; }
  sleep 1
done
echo "RIFIUTATO: il volume del simulatore $UDID è «${DOPO:-non leggibile}» e non $VOLUME" >&2
exit 1
