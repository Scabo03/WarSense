#!/bin/zsh
# lab.sh <albero strumentato> <nome> <giornate> [iphone|ipad] [marcia|fermo|misto] [ascolto]: il pilota, il regno di un gruppo solo, l'andirivieni, il registro dell'app
A=$1; n=$2; D0=${4:-iphone}; G=${5:-marcia}; Q=${6:-14}; W=/Users/lucascabini/Developer/WarSense; P=$W/Incarichi/43-2027-01-01-prodotti/annunci; S=${0:A:h}
export TESTER_PROCESSI=5
$A/scripts/sessione-da-tester.sh pilota $D0 2 $n | tail -3
C=$A/Applicazione/build-interattivo/pilota/corse/$D0-2-$n; U=$($A/scripts/simulatore-warsense.sh $D0 2 2>/dev/null)
i() { python3 $A/scripts/interattivo.py $C "$1" 120 > /dev/null }
i '{"azione":"avvia","ascolto":2}'; i '{"azione":"termina","ascolto":1}'
D=$(xcrun simctl get_app_container $U com.scabo.warsense data); python3 $P/un-gruppo-solo.py $D/Documents/Valori | cut -c1-200
rm -f $D/Documents/lab.log; i '{"azione":"avvia","ascolto":2}'; i '{"azione":"vo_accendi","ascolto":1}'
python3 $P/andirivieni.py $C $3 $Q $G > $S/lab-$n.txt 2>&1; tail -1 $S/lab-$n.txt
cp $D/Documents/lab.log $S/lab-$n.log
$A/scripts/sessione-da-tester.sh chiudi $D0 2 $n | tail -2
