#!/bin/zsh
# Il lotto delle varianti dell'incarico 35: tutte con LA STESSA copia di laboratorio (../laboratorio/), una dopo
# l'altra. È anche l'elenco delle varianti: il nome della cartella dei dati e le opzioni che la producono.
#
# Uso: lotto.sh <binario di StrumentoVerifica della copia di laboratorio>
# La variante «oggi» non è qui: la produce il binario del principale (`corri.sh <binario del principale> oggi`).
set -u
QUI="$(cd "$(dirname "$0")" && pwd)"
BINARIO="$1"
corri() { "$QUI/corri.sh" "$BINARIO" "$1" "${2:-}" || echo "FALLITA $1"; }

# Il gioco di oggi, con in più la condotta «in attesa» del tester dei due anni.
corri oggi-con-la-condotta-in-attesa
# Il gioco di oggi, col giocatore che sceglie il fronte in altro modo.
corri banco-fronte-stesso fronte=stesso
corri banco-fronte-debole fronte=debole

# LA CAMPAGNA: quando un gruppo avversario esce a cercare la battaglia.
corri campagna-sortita-1 sortita=1
corri campagna-sortita-3 sortita=3
corri campagna-sortita-3-con-guardia sortita=3,guardia=1
corri campagna-sortita-1-contro-chi-non-lo-supera sortita=1,sortita_forza=100
corri campagna-sortita-3-contro-chi-non-lo-supera sortita=3,sortita_forza=100
corri campagna-sortita-3-se-ha-una-volta-e-mezza-la-forza sortita=3,sortita_forza=150
corri campagna-sortita-3-se-non-vede-piu-formazioni-di-quante-ne-ha sortita=3,sortita_conta=1
corri campagna-presidio-sul-quartier-generale qg=1

# IL REGNO: dove stanno le forze.
corri regno-segue-la-minaccia distribuzione=minaccia
corri regno-segue-la-minaccia-fronte-stesso fronte=stesso,distribuzione=minaccia
corri regno-segue-la-minaccia-fronte-debole fronte=debole,distribuzione=minaccia
corri regno-segue-la-minaccia-e-sposta-fronte-stesso fronte=stesso,distribuzione=minaccia,sposta=1
corri regno-segue-la-minaccia-e-sposta-fronte-debole fronte=debole,distribuzione=minaccia,sposta=1
corri regno-riserva-subito distribuzione=riserva
corri regno-riserva-in-5-giornate distribuzione=riserva,riserva_giorni=5
corri regno-riserva-in-10-giornate distribuzione=riserva,riserva_giorni=10
corri regno-riserva-con-l-estate distribuzione=riserva,riserva_giorni=30
corri regno-riserva-in-5-giornate-fronte-debole fronte=debole,distribuzione=riserva,riserva_giorni=5
corri regno-riserva-meta-in-5-giornate distribuzione=riserva,riserva_meta=1,riserva_giorni=5
corri regno-accorre-in-5-giornate accorre=5
corri regno-accorre-in-10-giornate accorre=10
corri regno-accorre-con-l-estate accorre=30
corri regno-leve-tardive leve_tardive=1

# LE SCORTE DELLA TAPPA 4: il limite superiore, col giocatore che non patisce mai il taglio.
corri stima-scorte-senza-taglio senza_taglio=1

# I DUE LIVELLI INSIEME.
corri insieme-riserva distribuzione=riserva,riserva_giorni=5,leve_tardive=1,sortita=3,sortita_forza=100,qg=1
corri insieme-riserva-fronte-debole fronte=debole,distribuzione=riserva,riserva_giorni=5,leve_tardive=1,sortita=3,sortita_forza=100,qg=1
corri insieme-riserva-senza-conoscere-la-forza distribuzione=riserva,riserva_giorni=5,leve_tardive=1,sortita=3,sortita_conta=1,qg=1
corri insieme-accorre accorre=5,leve_tardive=1,sortita=3,sortita_forza=100,qg=1
corri insieme-accorre-fronte-debole fronte=debole,accorre=5,leve_tardive=1,sortita=3,sortita_forza=100,qg=1
# L'INSIEME COME LO RACCOMANDA LA PROPOSTA: riserva di metà in 5 giornate, reclute tardive, presidio sul quartier
# generale, sortita entro 3 caselle di chi non vede più formazioni di quante ne ha.
corri insieme-consigliato distribuzione=riserva,riserva_meta=1,riserva_giorni=5,leve_tardive=1,sortita=3,sortita_conta=1,qg=1
corri insieme-consigliato-fronte-debole fronte=debole,distribuzione=riserva,riserva_meta=1,riserva_giorni=5,leve_tardive=1,sortita=3,sortita_conta=1,qg=1
corri insieme-consigliato-fronte-stesso fronte=stesso,distribuzione=riserva,riserva_meta=1,riserva_giorni=5,leve_tardive=1,sortita=3,sortita_conta=1,qg=1
echo LOTTO FINITO
