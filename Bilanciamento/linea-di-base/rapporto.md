# Rapporto di bilanciamento

Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). Codice al commit `1fd5b57`, valori 0.21.0, modalità a sciami. Piano: 11 profili per 200 semi per 10 anni nel tronco, 20 bivi; 14100 corse in tutto. Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.

Una «campagna» è un fronte dell'anno che si è combattuto: quelli che il giocatore apre e quelli in cui difende un territorio preso. Le percentuali delle campagne sono sul loro numero; quelle delle battaglie sulle battaglie concluse. «Decise» sono le campagne finite per presa o per annientamento; le giornate di una campagna vanno da quella con cui il fronte si apre a quella in cui si conclude. Le forze sono in atomi delle formazioni armate, le unità sono le formazioni armate.

## Come finiscono le campagne, per profilo

| profilo | campagne | vinte % | perse % | inverno % | richiamo % | vinte per presa % | perse per presa % | giornate (mediana) | giornate delle decise | ferme |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1970 | 63,4 | 23,1 | 13,5 | 0 | 28,5 | 11,3 | 23 | 22 | 0 |
| diretto | 2395 | 52,6 | 42,9 | 4,6 | 0 | 29,3 | 9,1 | 19 | 19 | 0 |
| attendista | 2000 | 0 | 34,7 | 65,3 | 0 | 0 | 34,7 | 90 | 22 | 0 |
| difensore | 2000 | 0 | 2 | 98 | 0 | 0 | 2 | 90 | 22 | 0 |
| aggiratore | 2905 | 46,3 | 49 | 4,8 | 0 | 28,3 | 12,6 | 19 | 19 | 0 |
| prudente | 2039 | 52,8 | 21,5 | 4 | 21,6 | 20,8 | 19,1 | 25 | 25 | 0 |
| manovriero | 1882 | 67,8 | 24,7 | 7,5 | 0 | 33,8 | 9,3 | 21 | 21 | 0 |
| principiante | 2131 | 44,7 | 51,1 | 4,2 | 0 | 22,7 | 32,7 | 27 | 26 | 0 |
| distratto | 2101 | 57,9 | 31 | 11,1 | 0 | 27 | 15,5 | 25 | 24 | 0 |
| ordini_per_dodici_giornate | 2000 | 0 | 0 | 100 | 0 | 0 | 0 | 90 | – | 0 |
| specchio | 2000 | 10 | 0 | 90 | 0 | 8 | 0 | 90 | 22 | 0 |

## Il mondo, per profilo

I fronti dell'anno sono quelli che il giocatore apre e quelli che l'avversario apre contro un territorio preso (il contrattacco). Le giornate di guerra sono le giornate dell'anno in cui almeno un fronte era aperto. Una corsa finisce quando il regno avversario è vinto: l'ultimo anno di una corsa è l'ultimo giocato.

| profilo | fronti per anno | anni con due fronti % | giornate di guerra (mediana) | fronti aperti dal giocatore | territorio preso % | presi senza difesa | contrattacchi ogni 100 anni | respinti % | senza difensori % | rapporto di forze nel contrattacco | chiamate ogni 100 fronti | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto (mediana) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1,28 | 35,5 | 40 | 1600 | 65,8 | 0 | 24,1 | 54,3 | 2,2 | 0,97 | 49,8 | 5 | 89 | 8 |
| diretto | 1,34 | 46,2 | 28 | 2077 | 53,1 | 0 | 17,8 | 49,4 | 39 | 0,52 | 13,8 | 5 | 85,5 | 9 |
| attendista | 1 | 0 | 90 | 2000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| difensore | 1 | 0 | 90 | 2000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| aggiratore | 1,69 | 74,1 | 23 | 2345 | 44 | 0 | 32,5 | 55,9 | 0,5 | 0,695 | 41,2 | 5 | 71 | 8 |
| prudente | 1,18 | 17,7 | 28 | 1733 | 60,1 | 0 | 17,7 | 11,8 | 52 | 0 | 52,4 | 5 | 84,5 | 8 |
| manovriero | 1,22 | 31,8 | 29 | 1553 | 70,8 | 0 | 21,3 | 55,6 | 5,2 | 0,88 | 39,7 | 5 | 97,5 | 8 |
| principiante | 1,12 | 25,5 | 29 | 1537 | 52,8 | 0 | 31,2 | 23,9 | 4,9 | 0,69 | 50,2 | 2 | 22 | 8 |
| distratto | 1,26 | 36 | 39 | 1688 | 63 | 0 | 24,7 | 38 | 2,4 | 0,83 | 50,7 | 5 | 79,5 | 8 |
| ordini_per_dodici_giornate | 1 | 0 | 90 | 2000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| specchio | 1 | 0 | 90 | 2000 | 10 | 0 | 0 | – | – | – | 0 | 1 | 0 | – |

## Le battaglie, per profilo

| profilo | battaglie per anno | anni senza battaglie % | vinte % | cercate dal giocatore % | cercate dall'avversario % | senza un colpo | senza un colpo % | non concluse | chiuse per stallo | giri (mediana) | perdite proprie | perdite avversarie |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 3,12 | 17 | 30,8 | 80,2 | 9 | 134 | 2,8 | 0 | 0 | 11 | 10,14 | 11,61 |
| diretto | 2,63 | 27,7 | 35,5 | 92,7 | 5,5 | 130 | 2,8 | 0 | 0 | 13 | 13,04 | 13,09 |
| attendista | 0,5 | 53,9 | 79,8 | 50,1 | 34 | 0 | 0 | 0 | 0 | 14 | 11,78 | 15,62 |
| difensore | 0,2 | 80 | 90 | 0 | 100 | 0 | 0 | 0 | 0 | 17 | 17,2 | 18,3 |
| aggiratore | 3,07 | 6,9 | 28,4 | 88,4 | 3,9 | 148 | 2,8 | 0 | 0 | 12 | 10,29 | 10,58 |
| prudente | 2,98 | 2,4 | 19,9 | 94,2 | 2,9 | 49 | 0,9 | 0 | 0 | 11 | 10,08 | 10,06 |
| manovriero | 2,42 | 16,5 | 51,1 | 80,2 | 7,7 | 140 | 3,7 | 0 | 0 | 14 | 13,05 | 14,71 |
| principiante | 4,02 | 17,3 | 12,6 | 91,3 | 4,7 | 110 | 1,4 | 0 | 0 | 10 | 7,86 | 7 |
| distratto | 3,04 | 17,2 | 28,3 | 80,8 | 10,6 | 138 | 2,7 | 0 | 0 | 11 | 9,82 | 11 |
| ordini_per_dodici_giornate | 0,3 | 78 | 13,3 | 0 | 0 | 0 | 0 | 0 | 0 | 11 | 9,53 | 11,73 |
| specchio | 0,7 | 62 | 42,9 | 42,9 | 11,4 | 0 | 0 | 0 | 0 | 12 | 11,09 | 12,29 |

## I quartieri generali, per profilo

| profilo | aperture col QG avversario scoperto | prese senza battaglia | occupazioni del proprio QG ogni 100 campagne | di cui respinte % | giornate col proprio QG scoperto | giornate accanto al QG avversario | attese | attese % delle campagne | attese senza battaglia % | attese finite con l'inverno % | giornate fronte a fronte |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 0 | 0 | 12,1 | 2,1 | 14,91 | 4,12 | 19 | 1 | 5,3 | 100 | 7,86 |
| diretto | 0 | 0 | 11,7 | 0 | 20,71 | 3,22 | 0 | 0 | – | – | 4,41 |
| attendista | 0 | 0 | 34,7 | 0 | 64,89 | 53,37 | 1306 | 65,3 | 80,2 | 100 | 54,78 |
| difensore | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | – | – | 0,98 |
| aggiratore | 0 | 0 | 14,6 | 1,7 | 19,48 | 2,63 | 0 | 0 | – | – | 4,56 |
| prudente | 0 | 0 | 20,3 | 1 | 17,6 | 6,24 | 0 | 0 | – | – | 8,1 |
| manovriero | 0 | 2 | 10,5 | 2 | 9,67 | 1,94 | 0 | 0 | – | – | 4,35 |
| principiante | 0 | 0 | 34,5 | 0 | 27,56 | 7,07 | 10 | 0,5 | 0 | 10 | 10,3 |
| distratto | 0 | 2 | 16,8 | 1,1 | 14,87 | 4,18 | 10 | 0,5 | 10 | 100 | 7,21 |
| ordini_per_dodici_giornate | 0 | 0 | 0 | – | 79,64 | 84,74 | 2000 | 100 | 86 | 100 | 85,44 |
| specchio | 0 | 0 | 0 | – | 0 | 0,5 | 0 | 0 | – | – | 13,12 |

Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale avversario, senza entrarvi, per almeno 30 chiusure di giornata. È «senza battaglia» se finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.

## I due regni dopo l'ultimo anno, per profilo

| profilo | forze proprie al primo anno | dopo l'ultimo | unità | forze avversarie al primo anno | dopo l'ultimo | unità | rapporto di forze sul fronte | reclutato per anno | anni con scioglimenti % | sciolto per anno | anni con scioglimenti avversari % | sciolto per anno (avversario) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 | 103 | 11 | 190 | 0 | 0 | 0,64 | 33,96 | 0 | 0 | 0,6 | 0,08 |
| diretto | 68 | 112 | 8 | 190 | 0 | 0 | 0,61 | 37,02 | 0 | 0 | 0,1 | 0,01 |
| attendista | 68 | 161,5 | 3 | 190 | 216 | 6 | 2,025 | 15,09 | 0 | 0 | 0 | 0 |
| difensore | 68 | 180 | 3 | 190 | 238 | 6 | 1,44 | 13,2 | 0 | 0 | 0 | 0 |
| aggiratore | 68 | 110 | 12 | 190 | 0 | 0 | 0,49 | 34,07 | 0 | 0 | 0,8 | 0,11 |
| prudente | 68 | 132 | 7 | 190 | 0 | 0 | 0,97 | 35,79 | 0 | 0 | 0,5 | 0,05 |
| manovriero | 68 | 82 | 5 | 190 | 0 | 0 | 0,66 | 33,17 | 0 | 0 | 0,3 | 0,02 |
| principiante | 68 | 77,5 | 8 | 190 | 123 | 7 | 0,65 | 31,65 | 0 | 0 | 0 | 0 |
| distratto | 68 | 97 | 12 | 190 | 0 | 0 | 0,64 | 31,11 | 0 | 0 | 0,2 | 0,02 |
| ordini_per_dodici_giornate | 68 | 169 | 13 | 190 | 234 | 6 | 1,455 | 12,84 | 0 | 0 | 0 | 0 |
| specchio | 68 | 170 | 7 | 190 | 187 | 4 | 1,42 | 17,28 | 0 | 0 | 2 | 0,36 |

Il rapporto di forze sul fronte è la mediana, sui fronti che il giocatore apre, degli atomi armati che vi manda — alla partenza e con le chiamate — divisi per quelli che il regno avversario vi ha e vi fa accorrere.

## La crescita delle forze, anno per anno

Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 / 190 | 37 / 149 | 63 / 155 | 58 / 122 | 64,5 / 106 | 70 / 91 | 81 / 78 | 90 / 65 | 89 / 72 | 90 / 82 |
| diretto | 68 / 190 | 32 / 152 | 58 / 158 | 50 / 127 | 53 / 115 | 61 / 104 | 66 / 84 | 85 / 81 | 90 / 50 | 97 / 46 |
| attendista | 68 / 190 | 88 / 202 | 85 / 188,5 | 99 / 199 | 113 / 203 | 123 / 204 | 133,5 / 209 | 140 / 209 | 148,5 / 212 | 155 / 215 |
| difensore | 68 / 190 | 88 / 202 | 108 / 208 | 120 / 220 | 138 / 226 | 144 / 226 | 156 / 232 | 162 / 232 | 168 / 238 | 174 / 238 |
| aggiratore | 68 / 190 | 35 / 160 | 58 / 162 | 63 / 150 | 68 / 147 | 73 / 131 | 78,5 / 116 | 91,5 / 108 | 94,5 / 93,5 | 95 / 96 |
| prudente | 68 / 190 | 62 / 155 | 63 / 144 | 75 / 132 | 84 / 122 | 93 / 111 | 91 / 99 | 94,5 / 86 | 117 / 79,5 | 123 / 71 |
| manovriero | 68 / 190 | 34 / 146 | 54 / 156 | 49 / 117 | 48 / 102 | 60 / 93 | 65 / 78,5 | 73 / 62,5 | 80 / 57 | 86,5 / 52 |
| principiante | 68 / 190 | 61,5 / 163 | 42,5 / 149 | 63 / 153,5 | 60 / 149 | 65 / 150 | 66 / 150 | 69 / 149,5 | 70 / 145 | 72 / 144 |
| distratto | 68 / 190 | 37 / 148,5 | 56,5 / 155 | 54 / 129,5 | 57,5 / 121 | 63 / 110 | 73 / 103,5 | 78 / 90,5 | 80 / 81 | 86,5 / 80,5 |
| ordini_per_dodici_giornate | 68 / 190 | 88 / 202 | 108 / 208 | 120 / 215 | 132 / 217 | 135 / 216 | 133 / 222 | 145 / 222 | 151 / 228 | 163 / 234 |
| specchio | 68 / 190 | 56 / 184 | 76 / 196 | 85 / 198 | 89 / 193 | 93 / 202 | 105 / 181 | 125 / 187 | 145 / 187 | 159 / 191 |

Campagne vinte e perse, per cento, anno per anno.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 49 / 43,2 | 33,9 / 46,4 | 70,3 / 9,6 | 51,9 / 22,9 | 66,9 / 20,7 | 66,7 / 21,9 | 73,5 / 16,3 | 80 / 8,1 | 78,4 / 11,4 | 77,8 / 16,7 |
| diretto | 46,5 / 53,5 | – / – | 23,8 / 40,6 | 36,5 / 63,5 | 40 / 59 | 55,4 / 44,6 | 67,7 / 32,3 | 75,9 / 24,1 | 79,9 / 20,1 | 79,8 / 20,2 |
| attendista | 0 / 54,5 | 0 / 48,5 | 0 / 41 | 0 / 26,5 | 0 / 29,5 | 0 / 41 | 0 / 24,5 | 0 / 21,5 | 0 / 26 | 0 / 34 |
| difensore | 0 / 20 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| aggiratore | 21,2 / 78,8 | 54,9 / 41,7 | 34,7 / 62,7 | 41,5 / 48,8 | 43,2 / 48,8 | 52,3 / 38,7 | 56,6 / 41,4 | 63,6 / 32,9 | 63,2 / 32,1 | 60,7 / 34 |
| prudente | 79,5 / 0,5 | 66 / 22,5 | 46,4 / 42,9 | 27,5 / 22,5 | 56,1 / 20,8 | 35,4 / 14,6 | 36,7 / 22,3 | 70,1 / 18,1 | 61,8 / 20,8 | 76,5 / 14,8 |
| manovriero | 50,1 / 45,5 | 2,4 / 53,7 | 87,7 / 5,7 | 41 / 41,5 | 70,2 / 21 | 75,2 / 20,7 | 79,7 / 16,6 | 87,8 / 6,1 | 93,9 / 1,2 | 89,5 / 10,5 |
| principiante | 89,5 / 10,5 | 42,1 / 57,9 | 42 / 54,5 | 35,7 / 62,7 | 30,1 / 60,6 | 33,6 / 62,1 | 43 / 50 | 41,6 / 52,2 | 48,3 / 45,4 | 44,3 / 50,2 |
| distratto | 45,5 / 48,3 | 46,2 / 50 | 59,1 / 23,6 | 50 / 31,9 | 51,9 / 32,1 | 60,2 / 27,7 | 65,7 / 25,3 | 71,6 / 20,9 | 70,4 / 23 | 74,4 / 16,7 |
| ordini_per_dodici_giornate | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| specchio | 0 / 0 | 0 / 0 | 0 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 0 / 0 | 0 / 0 |

## I fronti

### capitale

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 216 | 82,4 | 6,5 | 11,1 | 21 | 3,02 | 0,5 | 21,3 | 0,765 |
| diretto | 251 | 68,1 | 31,9 | 0 | 20 | 2,57 | 0 | 24,8 | 0,8 |
| aggiratore | 256 | 55,5 | 44,5 | 0 | 18 | 2,34 | 0 | 19,5 | 0,525 |
| prudente | 337 | 50,1 | 0 | 0 | 24 | 3,29 | 0 | 10,8 | 1,14 |
| manovriero | 221 | 88,2 | 9,5 | 2,3 | 20 | 2,2 | 0,5 | 40,7 | 0,73 |
| principiante | 97 | 45,4 | 53,6 | 1 | 38 | 6,67 | 0 | 2,9 | 0,61 |
| distratto | 214 | 74,3 | 15 | 10,7 | 27 | 3,21 | 0,9 | 18,2 | 0,73 |

### guado

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 408 | 61,8 | 27 | 11,3 | 26 | 2,45 | 0,7 | 40 | 1,07 |
| diretto | 257 | 83,3 | 16,3 | 0,4 | 17 | 1,36 | 0,4 | 72,2 | 1,08 |
| attendista | 1200 | 0 | 54,3 | 45,7 | 28 | 0,56 | 45,3 | 79,9 | 2,33 |
| difensore | 1560 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,41 |
| aggiratore | 841 | 44,6 | 54,9 | 0,5 | 19 | 1,73 | 5 | 34,3 | 0,41 |
| prudente | 351 | 63 | 31,3 | 0,6 | 27 | 2,37 | 8 | 26,7 | 1,1 |
| manovriero | 284 | 75 | 24,6 | 0,4 | 21 | 2,35 | 0,4 | 61,1 | 1,1 |
| principiante | 721 | 48,4 | 50,2 | 1,4 | 23 | 2,46 | 11,7 | 22,5 | 0,71 |
| distratto | 440 | 60,2 | 29,5 | 10,2 | 26 | 2,27 | 1,1 | 39,3 | 0,85 |
| ordini_per_dodici_giornate | 1200 | 0 | 0 | 100 | 90 | 0,3 | 83,3 | 0 | 1,91 |
| specchio | 960 | 0 | 0 | 100 | 90 | 0,58 | 66,7 | 21,4 | 1,24 |

### istmo

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 537 | 44,9 | 29,4 | 25,7 | 21 | 2,19 | 14,3 | 18,8 | 0,54 |
| diretto | 800 | 34,9 | 51,6 | 13,5 | 15 | 2,24 | 3,1 | 20,7 | 0,485 |
| attendista | 400 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,255 |
| difensore | 40 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |
| aggiratore | 677 | 33,2 | 48,2 | 18,6 | 13 | 1,61 | 14,2 | 15,7 | 0,58 |
| prudente | 478 | 42,1 | 8,8 | 14,9 | 22,5 | 2,68 | 5,6 | 10,3 | 0,94 |
| manovriero | 494 | 49,6 | 28,3 | 22,1 | 17 | 1,68 | 10,5 | 36,3 | 0,61 |
| principiante | 485 | 40,2 | 47,6 | 12,2 | 26 | 4,75 | 3,7 | 5,9 | 0,6 |
| distratto | 585 | 43,6 | 35,6 | 20,9 | 23 | 2,34 | 9,1 | 15,5 | 0,54 |
| ordini_per_dodici_giornate | 400 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,17 |
| specchio | 400 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,855 |

### pianura_lunga

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 411 | 71 | 15,3 | 13,6 | 22 | 2,42 | 2,4 | 39,1 | 0,5 |
| diretto | 600 | 57,2 | 42,8 | 0 | 19 | 1,68 | 14,7 | 49,8 | 0,55 |
| attendista | 400 | 0 | 10,5 | 89,5 | 90 | 0,83 | 33,2 | 79,5 | 2,75 |
| difensore | 400 | 0 | 10 | 90 | 90 | 1 | 0 | 90 | 1,58 |
| aggiratore | 633 | 47,7 | 50,9 | 1,4 | 21 | 1,9 | 6,5 | 29,9 | 0,42 |
| prudente | 551 | 48,6 | 36,1 | 1,3 | 23 | 2,03 | 22,9 | 29,2 | 0,73 |
| manovriero | 484 | 68,2 | 26,4 | 5,4 | 22 | 2,08 | 3,9 | 57,5 | 0,59 |
| principiante | 477 | 44,4 | 51,4 | 4,2 | 29 | 3,62 | 12,2 | 14,9 | 0,65 |
| distratto | 446 | 59,6 | 31,8 | 8,5 | 24 | 2,33 | 3,4 | 36,5 | 0,61 |
| ordini_per_dodici_giornate | 400 | 0 | 0 | 100 | 90 | 0,6 | 40 | 33,3 | 2,02 |
| specchio | 320 | 62,5 | 0 | 37,5 | 22 | 2,25 | 0 | 50 | 1,895 |

### selva

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 398 | 71,9 | 27,6 | 0,5 | 25 | 2,42 | 0,8 | 33,8 | 0,595 |
| diretto | 487 | 51,7 | 48,3 | 0 | 23 | 1,87 | 4,7 | 42,4 | 0,53 |
| aggiratore | 498 | 60,2 | 39,8 | 0 | 22 | 1,86 | 0,4 | 37,9 | 0,48 |
| prudente | 322 | 67,7 | 27,3 | 0,6 | 38 | 2,57 | 19,3 | 27,7 | 1 |
| manovriero | 399 | 73,4 | 26,6 | 0 | 24 | 1,86 | 2 | 56,7 | 0,56 |
| principiante | 351 | 43,6 | 56,4 | 0 | 31 | 3,39 | 8,3 | 12,9 | 0,64 |
| distratto | 416 | 65,1 | 33,4 | 1,4 | 26 | 2,4 | 1,9 | 33,3 | 0,685 |
| specchio | 320 | 0 | 0 | 100 | 90 | 0,38 | 62,5 | 100 | 3,04 |

## Lo specchio: i fronti a forze pari

Le stesse forze alle due parti. DAI DUE CAPI: il giocatore attacca col profilo di chi attacca — un gruppo solo, dritto sul quartier generale avversario — e l'avversario difende col suo stratega e con l'ufficiale di quel fronte, una volta sulla mappa com'è e una sulla mappa capovolta, dove il giocatore parte dal capo che nel gioco è dell'avversario. Dice se una mappa è vinta o persa in partenza da uno dei due capi. A CONDOTTA PARI: alle due parti lo stratega dell'avversario; dice quanto pesa stare dalla parte del giocatore, tolte l'abilità, le forze e la mappa.

| mappa | misura | campagne | vince la parte del giocatore % | vince la parte dell'avversario % | inverno % | senza battaglie % | giornate (mediana) | battaglie vinte dalla parte del giocatore % |
|---|---|---|---|---|---|---|---|---|
| fronte_guado | dal proprio capo | 300 | 85,3 | 14,7 | 0 | 9,7 | 15 | 95,9 |
| fronte_guado | dal capo avversario | 300 | 62,3 | 37,7 | 0 | 9,3 | 14 | 90,8 |
| fronte_guado | a condotta pari | 300 | 4,3 | 1 | 94,7 | 36 | 90 | 48,4 |
| fronte_istmo | dal proprio capo | 300 | 95 | 5 | 0 | 0 | 11 | 87,5 |
| fronte_istmo | dal capo avversario | 300 | 94 | 6 | 0 | 0 | 9 | 84,8 |
| fronte_istmo | a condotta pari | 300 | 7,7 | 3 | 89,3 | 36,3 | 90 | 36,1 |
| fronte_pianura_lunga | dal proprio capo | 300 | 84,7 | 15,3 | 0 | 0,3 | 17 | 94,7 |
| fronte_pianura_lunga | dal capo avversario | 300 | 87 | 13 | 0 | 0 | 17 | 95,7 |
| fronte_pianura_lunga | a condotta pari | 300 | 12 | 1,7 | 86,3 | 36 | 90 | 54,5 |
| fronte_selva | dal proprio capo | 300 | 65 | 35 | 0 | 9,3 | 21 | 86,9 |
| fronte_selva | dal capo avversario | 300 | 35,3 | 64,7 | 0 | 35,7 | 18 | 92,2 |
| fronte_selva | a condotta pari | 300 | 11 | 1 | 88 | 36,3 | 90 | 61,1 |
| fronte_capitale | dal proprio capo | 300 | 89,7 | 10,3 | 0 | 0 | 15 | 84,1 |
| fronte_capitale | dal capo avversario | 300 | 89,7 | 10,3 | 0 | 0 | 16 | 84,1 |
| fronte_capitale | a condotta pari | 300 | 13 | 1,7 | 85,3 | 36 | 90 | 53,9 |

## Chi gioca: quanto ordina e che cosa sbaglia

| profilo | ordini per campagna | giornate con marce | giornate chiuse col comando | gruppi dimenticati | marce sbagliate | riunioni | richiami impediti | giornate senza provviste | gruppi rientrati in patria ogni 100 campagne |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 98,26 | 16,95 | 0 | 0 | 0 | 0,45 | 0 | 8,3 | 65,5 |
| diretto | 58,86 | 10,7 | 0 | 0 | 0 | 0,85 | 0 | 5,59 | 40,5 |
| attendista | 256,31 | 11,43 | 0 | 0 | 0 | 1,03 | 0 | 27,73 | 0,1 |
| difensore | 265,72 | 0 | 0 | 0 | 0 | 1,06 | 0 | 0,52 | 0 |
| aggiratore | 54,71 | 12,81 | 0 | 0 | 0 | 0,38 | 0 | 5,3 | 54,7 |
| prudente | 104,87 | 15,81 | 0 | 0 | 0 | 1,2 | 1,89 | 8,95 | 16,1 |
| manovriero | 73,94 | 15,54 | 0 | 0 | 0 | 0,28 | 0 | 4,47 | 12,6 |
| principiante | 85 | 16,55 | 11,97 | 15,02 | 1,15 | 0 | 0 | 14,83 | 52,4 |
| distratto | 86,68 | 17,77 | 10,28 | 11,89 | 1,01 | 0,4 | 0 | 8,08 | 72,6 |
| ordini_per_dodici_giornate | 95,7 | 10,9 | 78 | 0 | 0 | 0 | 0 | 186,56 | 12 |
| specchio | 426,68 | 37,96 | 0 | 0 | 0 | 0 | 0 | 20,42 | 0 |

## Le notizie

Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.

| arrivo | notizie | contengono il vero % | ampiezza media | scarto medio dal vero | livello medio |
|---|---|---|---|---|---|
| 1 | 92583 | 89,9 | 15,14 | 5,01 | 1,22 |
| 2 | 92583 | 96,8 | 15 | 4,02 | 1,28 |
| 3 | 92583 | 99,3 | 11,28 | 3,34 | 2,21 |
| 4 | 92583 | 100 | 11,26 | 3,3 | 2,22 |
| 5 | 92583 | 100 | 7,61 | 1,38 | 3,2 |

Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.

| profilo | fronte davvero più debole % |
|---|---|
| metodico | 85,1 |
| diretto | 62,3 |
| attendista | 79,7 |
| difensore | 98 |
| aggiratore | 92 |
| prudente | 94,5 |
| manovriero | 90 |
| principiante | 47,8 |
| distratto | 76,6 |
| ordini_per_dodici_giornate | 80 |
| specchio | 46 |

## I bivi

Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.

### fronte_del_terzo_anno

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | guado | 63,3 | 23,8 | 12,8 | 3,16 | 15,7 | 30,9 | 104 | 0 | 80,6 | 0 | 36,9 | 40 | 59,2 | 5 | 92 | 8 |
| metodico | istmo | 62,9 | 23,5 | 13,6 | 3,15 | 17,6 | 31,3 | 103 | 0 | 79,1 | 0 | 37,3 | 41 | 61,3 | 5 | 87 | 8 |
| metodico | pianura_lunga | 63,4 | 23,3 | 13,3 | 3,06 | 14,1 | 31,8 | 103,5 | 0 | 87,3 | 0 | 39,9 | 37 | 60,3 | 5 | 85 | 8 |
| diretto | guado | 52,2 | 41,7 | 6,1 | 2,61 | 26,9 | 35,4 | 113 | 0 | 58,6 | 0 | 44,9 | 28 | 51,6 | 5 | 88 | 9 |
| diretto | istmo | 46,3 | 45 | 8,7 | 2,56 | 26,2 | 31,2 | 111 | 0 | 53,9 | 0 | 41,8 | 27 | 40 | 5 | 79 | 9 |
| diretto | pianura_lunga | 53,6 | 45,3 | 1,1 | 2,62 | 34,8 | 31,4 | 104,5 | 0 | 59,3 | 0 | 47,9 | 23 | 44,6 | 5 | 90 | 8 |

### notizie

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | sceglie_il_piu_debole | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | non_le_ascolta | 58,1 | 30,8 | 11 | 3,11 | 18,2 | 26,6 | 92 | 0 | 54,1 | 0 | 36,2 | 39 | 51,2 | 5 | 83 | 7 |
| metodico | sceglie_il_piu_forte | 52,3 | 35,1 | 12,6 | 3,08 | 22,6 | 24,5 | 90 | 0 | 33,4 | 0 | 36,1 | 37 | 42,7 | 5 | 68 | 7 |
| metodico | sempre_lo_stesso_fronte | 58,5 | 30 | 11,5 | 3,11 | 21,6 | 27,5 | 97,5 | 0 | 62,8 | 0 | 38,2 | 38 | 40,1 | 5 | 90 | 7 |
| diretto | sceglie_il_piu_debole | 54,6 | 43,5 | 1,9 | 2,57 | 40 | 34,5 | 120,5 | 0 | 94,6 | 0 | 50,2 | 30 | 49 | 5 | 87 | 9 |
| diretto | non_le_ascolta | 52,8 | 42,6 | 4,6 | 2,61 | 27,7 | 35,4 | 114 | 0 | 63,1 | 0 | 45,5 | 27 | 52,8 | 5 | 86 | 9 |
| diretto | sceglie_il_piu_forte | 42,4 | 49,1 | 8,5 | 2,58 | 30,3 | 30,7 | 91 | 0 | 18,4 | 0 | 40,8 | 29 | 30,7 | 5 | 57 | 9 |
| diretto | sempre_lo_stesso_fronte | 48,6 | 45,8 | 5,7 | 2,65 | 28,6 | 30 | 90,5 | 0 | 62,3 | 0 | 46,6 | 28 | 32,5 | 5 | 80 | 7,5 |
| aggiratore | sceglie_il_piu_debole | 46 | 49,4 | 4,7 | 3,07 | 6,3 | 28 | 107 | 0 | 92,3 | 0 | 73 | 23 | 55,2 | 5 | 72 | 8 |
| aggiratore | non_le_ascolta | 41,3 | 51,9 | 6,8 | 3,03 | 10,6 | 22,9 | 95,5 | 15,5 | 46,9 | 0 | 66,7 | 23 | 55,6 | 4,5 | 50 | 8 |
| aggiratore | sceglie_il_piu_forte | 30,5 | 58,4 | 11,1 | 2,8 | 13,5 | 19,4 | 85 | 105,5 | 14,9 | 0 | 59,3 | 24 | 45,4 | 2 | 20 | 9 |
| aggiratore | sempre_lo_stesso_fronte | 46,2 | 44,9 | 8,8 | 2,92 | 8,7 | 29,6 | 103 | 0 | 49 | 0 | 74,5 | 25 | 58,1 | 5 | 69 | 8 |

### chi_resta_in_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuno | 55,1 | 23 | 21,8 | 2,89 | 19,1 | 30,6 | 106,5 | 0 | 87 | 0 | 35,6 | 45 | 51 | 5 | 81 | 8 |
| metodico | non_armata | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | riserva | 55 | 29,1 | 15,8 | 2,98 | 6,4 | 28 | 103,5 | 0 | 92,7 | 0 | 35,7 | 40 | 63,7 | 5 | 76 | 8 |
| diretto | nessuno | 52,8 | 42,6 | 4,6 | 2,61 | 27,7 | 35,4 | 114 | 0 | 63,1 | 0 | 45,5 | 27 | 52,8 | 5 | 86 | 9 |
| diretto | non_armata | 52,4 | 47,6 | 0 | 2,63 | 22,9 | 39 | 105,5 | 0 | 65,9 | 0 | 46,7 | 23 | 50 | 5 | 78 | 8 |
| diretto | riserva | 50,8 | 44,5 | 4,7 | 2,59 | 27,5 | 34,5 | 114 | 0 | 60,9 | 0 | 45,5 | 28 | 49 | 5 | 84 | 9 |

### che_cosa_reclutare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tutte | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | leggere | 57,8 | 30,8 | 11,4 | 3,44 | 15,3 | 27,6 | 106 | 0 | 83,4 | 0 | 41,5 | 41 | 56,7 | 5 | 80 | 9 |
| metodico | pesanti | 58,2 | 30,6 | 11,3 | 2,62 | 13,2 | 35,9 | 83 | 0 | 86,5 | 0 | 29 | 28 | 46,7 | 5 | 71 | 9 |
| metodico | cavalleria | 24,3 | 63,2 | 12,5 | 1,94 | 21,5 | 16,5 | 39 | 169,5 | 89,3 | 0 | 18,6 | 22 | 21,2 | 1 | 5 | 9 |
| metodico | nessuna | 29,8 | 58,7 | 11,6 | 0,67 | 86,5 | 22,9 | 3 | 227 | 86,5 | 0 | 8,7 | 0 | 0 | 0 | 0 | – |
| diretto | tutte | 52,8 | 42,6 | 4,6 | 2,61 | 27,7 | 35,4 | 114 | 0 | 63,1 | 0 | 45,5 | 27 | 52,8 | 5 | 86 | 9 |
| diretto | leggere | 26,1 | 66,2 | 7,7 | 2,8 | 28,1 | 14,8 | 60 | 143 | 37,3 | 0 | 37,3 | 23 | 30,4 | 1 | 0 | – |
| diretto | pesanti | 27,5 | 67,6 | 4,9 | 1,98 | 22,6 | 25 | 54 | 108,5 | 41 | 0 | 36,3 | 19 | 14,4 | 2 | 20 | 10 |
| diretto | cavalleria | 13 | 87 | 0 | 1,96 | 13 | 9,2 | 34 | 186 | 36,3 | 0 | 17,2 | 16 | 15,2 | 1 | 0 | – |
| diretto | nessuna | 36 | 64 | 0 | 0,42 | 90 | 23,6 | 0 | 230 | 80 | 0 | 8 | 0 | 0 | 0 | 0 | – |

### quando_spendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | subito | 66,4 | 22,3 | 11,3 | 2,92 | 16,9 | 36,5 | 102,5 | 0 | 84,8 | 0 | 36,3 | 34 | 56,2 | 5 | 89 | 7 |
| metodico | distribuito | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | tardi | 61,7 | 29,7 | 8,5 | 2,93 | 14,1 | 32,8 | 115 | 0 | 87,2 | 0 | 34,5 | 37 | 62,4 | 5 | 90 | 8 |

### addestrare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | addestra | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | non_addestra | 65,8 | 22 | 12,2 | 3,23 | 15,9 | 30,6 | 113 | 0 | 84,5 | 0 | 38,3 | 42 | 59 | 5 | 95 | 7 |

### come_muoversi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | dritta | 65,3 | 25,5 | 9,3 | 3,07 | 12,5 | 30 | 106,5 | 0 | 89,9 | 0 | 35,3 | 31 | 56,8 | 5 | 92 | 8 |
| metodico | aggira | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | difende | 0 | 0 | 100 | 0 | 100 | – | 170 | 238 | 98 | 0 | 0 | 90 | – | 0 | 0 | – |

### entrare_o_attendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | entra | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | attende | 0 | 9,6 | 90,4 | 1,04 | 22 | 51,1 | 83,5 | 175 | 98 | 0 | 9,6 | 90 | – | 0 | 0 | – |
| diretto | entra | 52,8 | 42,6 | 4,6 | 2,61 | 27,7 | 35,4 | 114 | 0 | 63,1 | 0 | 45,5 | 27 | 52,8 | 5 | 86 | 9 |
| diretto | attende | 0 | 30 | 70 | 0,36 | 64,1 | 100 | 175 | 232 | 80 | 0 | 40,2 | 90 | – | 0 | 0 | – |

### guardia_al_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 70,8 | 22,1 | 7,1 | 3,48 | 16,8 | 30,5 | 101 | 0 | 93 | 0 | 41,8 | 31,5 | 72,6 | 5 | 96 | 8 |
| metodico | una | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | due | 50,2 | 19,5 | 30,3 | 2,63 | 9,7 | 33,1 | 97 | 0 | 96,4 | 0 | 33,3 | 61 | 54,5 | 5 | 66 | 8,5 |
| diretto | nessuna | 52,8 | 42,6 | 4,6 | 2,61 | 27,7 | 35,4 | 114 | 0 | 63,1 | 0 | 45,5 | 27 | 52,8 | 5 | 86 | 9 |
| diretto | una | 43 | 45,2 | 11,8 | 2,31 | 29,2 | 28,8 | 100 | 51,5 | 48,4 | 0 | 40,5 | 34 | 53,5 | 4 | 44 | 8 |
| diretto | due | 42,8 | 45,3 | 11,9 | 2,3 | 29,3 | 28,7 | 100 | 51,5 | 48,4 | 0 | 40,4 | 34 | 53,8 | 4 | 44 | 8 |

### riprendere_il_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | torna | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | non_torna | 63,8 | 23,3 | 12,9 | 3,14 | 17,3 | 31,7 | 102 | 0 | 85,4 | 0 | 36,5 | 39 | 58,8 | 5 | 86 | 8 |
| diretto | torna | 51,9 | 43,4 | 4,7 | 2,6 | 27,8 | 34,1 | 113 | 0 | 62,5 | 0 | 45,4 | 27 | 48,4 | 5 | 84 | 9 |
| diretto | non_torna | 52,8 | 42,6 | 4,6 | 2,61 | 27,7 | 35,4 | 114 | 0 | 63,1 | 0 | 45,5 | 27 | 52,8 | 5 | 86 | 9 |

### quanti_gruppi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_riunisce | 66,3 | 21,1 | 12,6 | 3,56 | 16,8 | 26,7 | 99,5 | 0 | 84,8 | 0 | 39,1 | 39,5 | 63 | 5 | 88 | 7 |
| metodico | uno | 55 | 37,1 | 7,9 | 1,9 | 29,6 | 48,7 | 101,5 | 0 | 93,3 | 0 | 38,7 | 30 | 31,5 | 5 | 82 | 7 |
| metodico | due | 64,2 | 28 | 7,8 | 2,58 | 14,4 | 39,7 | 105 | 0 | 92,9 | 0 | 40,1 | 41 | 69,1 | 5 | 96 | 7 |
| metodico | tre | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| diretto | non_riunisce | 53,3 | 40,1 | 6,6 | 3,88 | 27 | 24,9 | 108,5 | 0 | 55,4 | 0 | 51,1 | 33 | 54,5 | 5 | 74 | 8 |
| diretto | uno | 52,8 | 42,6 | 4,6 | 2,61 | 27,7 | 35,4 | 114 | 0 | 63,1 | 0 | 45,5 | 27 | 52,8 | 5 | 86 | 9 |
| diretto | due | 47,3 | 47,4 | 5,3 | 3,15 | 25,7 | 24,2 | 103 | 0 | 52,5 | 0 | 43,3 | 27 | 41,4 | 5 | 63 | 8 |
| diretto | tre | 52,7 | 40,7 | 6,6 | 3,82 | 27 | 25 | 107,5 | 0 | 54,4 | 0 | 51 | 33 | 53,6 | 5 | 72 | 8 |

### ritirarsi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | a_meta_delle_forze | 53,3 | 14,5 | 8,5 | 2,78 | 14,1 | 31,5 | 104,5 | 0 | 93,1 | 0 | 38,9 | 29 | 44,4 | 5 | 84 | 8 |
| metodico | a_tre_quarti | 36 | 7,8 | 15,1 | 2,09 | 24,5 | 29,9 | 100,5 | 62 | 94,6 | 0 | 34 | 29 | 28,6 | 3,5 | 46 | 9 |

### riordinare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | riordina | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | non_riordina | 56,2 | 31,4 | 12,4 | 3,04 | 17,2 | 26,8 | 103 | 0 | 95,1 | 0 | 32,6 | 36 | 46,3 | 5 | 75 | 8 |

### resa_in_battaglia

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | di_serie | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | mai | 68 | 25,2 | 6,8 | 2,46 | 16 | 53,9 | 84 | 0 | 84,1 | 0 | 32,4 | 28 | 57,2 | 5 | 98 | 7 |
| metodico | a_un_quarto_delle_perdite | 56,7 | 31,3 | 12 | 4,2 | 13,8 | 17,3 | 102,5 | 0 | 90,8 | 0 | 48,7 | 42 | 42,9 | 5 | 70 | 8 |
| diretto | di_serie | 52,8 | 42,6 | 4,6 | 2,61 | 27,7 | 35,4 | 114 | 0 | 63,1 | 0 | 45,5 | 27 | 52,8 | 5 | 86 | 9 |
| diretto | mai | 54,2 | 40,6 | 5,3 | 1,76 | 26,2 | 54 | 99,5 | 0 | 54,2 | 0 | 44,5 | 24,5 | 34,6 | 5 | 97 | 9 |
| diretto | a_un_quarto_delle_perdite | 43,4 | 51,8 | 4,8 | 3,55 | 33,6 | 20 | 96,5 | 0 | 50,7 | 0 | 45,6 | 36 | 38,8 | 5 | 51 | 8 |

### come_combattere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tattico | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | manovriero | 60,3 | 27 | 12,6 | 3,31 | 19,8 | 32,2 | 108,5 | 0 | 84,5 | 0 | 45,6 | 41 | 43 | 5 | 92 | 8 |

### secondo_fronte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 66,1 | 20,8 | 13,2 | 2,96 | 6 | 31,8 | 112 | 0 | 95 | 0 | 26 | 33 | 54,5 | 5 | 83 | 8 |
| metodico | insieme | 39 | 53,5 | 7,5 | 2,98 | 11,5 | 25 | 100 | 0 | 93,7 | 0 | 77,3 | 28 | 49,2 | 5 | 55 | 8 |
| metodico | dopo_comunque | 54,4 | 35,7 | 9,9 | 3,35 | 31 | 28,9 | 96 | 0 | 80,9 | 0 | 56,4 | 51 | 46 | 5 | 85 | 8 |
| metodico | dopo_se_alla_pari | 60 | 26,2 | 13,7 | 3,18 | 19,2 | 30,6 | 102,5 | 0 | 85,3 | 0 | 41,1 | 42 | 48,6 | 5 | 88 | 8 |
| metodico | dopo_se_in_forze | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | dopo_se_al_doppio | 64,4 | 22,4 | 13,2 | 3,06 | 16,3 | 31 | 104,5 | 0 | 86 | 0 | 33 | 37 | 57,7 | 5 | 84 | 8 |
| diretto | mai | 62,8 | 36,3 | 0,9 | 2,26 | 5,8 | 38,7 | 111,5 | 0 | 49,4 | 0 | 20 | 20 | 62,8 | 5 | 66 | 9 |
| diretto | insieme | 42,7 | 57,3 | 0 | 2,52 | 10,1 | 31,1 | 96 | 59,5 | 52,1 | 0 | 59,5 | 18 | 51,9 | 3 | 38 | 10 |
| diretto | dopo_comunque | 52,8 | 42,6 | 4,6 | 2,61 | 27,7 | 35,4 | 114 | 0 | 63,1 | 0 | 45,5 | 27 | 52,8 | 5 | 86 | 9 |
| diretto | dopo_se_alla_pari | 60,3 | 34,4 | 5,4 | 2,58 | 16,7 | 37,1 | 103 | 0 | 64,1 | 0 | 35,2 | 23 | 52,7 | 5 | 85 | 8 |
| diretto | dopo_se_in_forze | 61 | 33,7 | 5,3 | 2,52 | 16,6 | 36,5 | 110 | 0 | 64,1 | 0 | 32,4 | 22 | 57,5 | 5 | 82 | 9 |
| diretto | dopo_se_al_doppio | 62,1 | 32,1 | 5,8 | 2,41 | 15 | 36,9 | 113,5 | 0 | 64,3 | 0 | 28,4 | 21 | 57,3 | 5 | 84 | 9 |

### difesa_di_un_territorio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | con_tutto | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | con_la_riserva | 58,2 | 30,1 | 11,7 | 2,9 | 16,2 | 29,8 | 108 | 0 | 87,6 | 0 | 33,3 | 24 | 0 | 5 | 93 | 7 |
| metodico | non_difende | 58,2 | 30,1 | 11,7 | 2,9 | 16,2 | 29,8 | 108 | 0 | 87,6 | 0 | 33,3 | 24 | 0 | 5 | 93 | 7 |
| diretto | con_tutto | 52,8 | 42,6 | 4,6 | 2,61 | 27,7 | 35,4 | 114 | 0 | 63,1 | 0 | 45,5 | 27 | 52,8 | 5 | 86 | 9 |
| diretto | con_la_riserva | 48,3 | 47,3 | 4,4 | 2,57 | 27,5 | 32,5 | 106,5 | 0 | 61,6 | 0 | 51,8 | 27 | 0 | 5 | 90 | 8,5 |
| diretto | non_difende | 48,3 | 47,3 | 4,4 | 2,57 | 27,5 | 32,5 | 106,5 | 0 | 61,6 | 0 | 51,8 | 27 | 0 | 5 | 90 | 8,5 |

### chiamata_dalla_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| prudente | mai | 50,2 | 25,1 | 10,3 | 2,6 | 3,9 | 20,1 | 124,5 | 0 | 96,6 | 0 | 15,8 | 27 | 16,3 | 5 | 83 | 8 |
| prudente | subito | 50 | 25,2 | 7,6 | 2,52 | 3,9 | 21,5 | 113,5 | 0 | 96 | 0 | 15 | 27 | 5,3 | 5 | 84 | 9 |
| prudente | dopo_una_sconfitta | 52,2 | 21,4 | 3,7 | 2,98 | 2,1 | 19,8 | 132 | 0 | 94,5 | 0 | 17,6 | 27 | 11,7 | 5 | 87 | 8 |

### difficolta

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | facile | 73,6 | 16,8 | 9,6 | 3,01 | 16,3 | 33,2 | 101 | 0 | 86,3 | 0 | 25,4 | 25 | 68,9 | 5 | 100 | 6 |
| metodico | media | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | difficile | 49,7 | 39,1 | 11,2 | 2,9 | 18,6 | 23,2 | 87,5 | 0 | 95,1 | 0 | 37,1 | 38 | 32,4 | 5 | 51 | 8 |
| diretto | facile | 61,7 | 36,7 | 1,6 | 2,51 | 28,2 | 35,2 | 116 | 0 | 73,2 | 0 | 43,3 | 20 | 78,9 | 5 | 98 | 7 |
| diretto | media | 52,8 | 42,6 | 4,6 | 2,61 | 27,7 | 35,4 | 114 | 0 | 63,1 | 0 | 45,5 | 27 | 52,8 | 5 | 86 | 9 |
| diretto | difficile | 41,9 | 54,1 | 4 | 2,57 | 31 | 28,7 | 84 | 111 | 43,2 | 0 | 43,4 | 23 | 26,4 | 2 | 30 | 9 |
| manovriero | facile | 69,6 | 19,4 | 11,1 | 2,25 | 17 | 51,5 | 84 | 0 | 92 | 0 | 22,9 | 26 | 66,7 | 5 | 100 | 7 |
| manovriero | media | 68,9 | 23,2 | 7,9 | 2,42 | 16,4 | 51,5 | 80 | 0 | 90,1 | 0 | 31,8 | 29 | 58,8 | 5 | 99 | 8 |
| manovriero | difficile | 56,8 | 36 | 7,3 | 2,36 | 19,5 | 48,1 | 71 | 0 | 91 | 0 | 41,7 | 32 | 39,7 | 5 | 57 | 8 |
| principiante | facile | 59,5 | 37,5 | 3 | 4,16 | 14,9 | 17,7 | 105 | 0 | 52,7 | 0 | 21,2 | 30 | 35,7 | 5 | 70 | 8 |
| principiante | media | 45,8 | 49,9 | 4,3 | 4,07 | 16,3 | 13 | 80,5 | 112 | 50,5 | 0 | 25,7 | 30 | 20,2 | 2 | 25 | 8 |
| principiante | difficile | 36,3 | 59,5 | 4,1 | 3,99 | 21 | 10,2 | 63 | 206 | 48,2 | 0 | 24,1 | 28 | 23,5 | 1 | 8 | 7 |
| distratto | facile | 69,6 | 24,3 | 6,1 | 3,06 | 14,8 | 30,1 | 100 | 0 | 79,5 | 0 | 26 | 26 | 35,7 | 5 | 100 | 7 |
| distratto | media | 59,8 | 29,5 | 10,7 | 3,08 | 16,3 | 28,6 | 100 | 0 | 77 | 0 | 37,2 | 40 | 39,5 | 5 | 85 | 8 |
| distratto | difficile | 47,2 | 42,9 | 9,9 | 2,97 | 17,3 | 22,2 | 82 | 100 | 78,2 | 0 | 37,2 | 39 | 24 | 3 | 39 | 8 |

### guardia_in_difesa

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 66,2 | 19,9 | 14 | 3,18 | 17 | 29,8 | 101 | 0 | 85 | 0 | 38,1 | 40 | 74,5 | 5 | 92 | 8 |
| metodico | una | 63,8 | 22,7 | 13,6 | 3,11 | 16,9 | 31,3 | 104 | 0 | 85,3 | 0 | 35,9 | 40 | 58,4 | 5 | 87 | 8 |
| metodico | due | 63,6 | 22,8 | 13,6 | 3,13 | 16,1 | 30,9 | 100,5 | 0 | 85,4 | 0 | 34,5 | 40 | 55,7 | 5 | 90 | 8 |
| principiante | nessuna | 45,8 | 49,9 | 4,3 | 4,07 | 16,3 | 13 | 80,5 | 112 | 50,5 | 0 | 25,7 | 30 | 20,2 | 2 | 25 | 8 |
| principiante | una | 44,4 | 51,3 | 4,2 | 3,99 | 18,4 | 12,3 | 77 | 127,5 | 48,3 | 0 | 25,3 | 28 | 20,4 | 2 | 27 | 8 |
| principiante | due | 43,3 | 52,3 | 4,4 | 3,96 | 18,2 | 12,5 | 78 | 128,5 | 48,5 | 0 | 25,4 | 29 | 15,7 | 2 | 26 | 9 |

## Gli invarianti e le corse ferme

| profilo | anni con violazioni | campagne ferme | battaglie non concluse | proposte avversarie respinte |
|---|---|---|---|---|
| metodico | 0 | 0 | 0 | 0 |
| diretto | 0 | 0 | 0 | 0 |
| attendista | 0 | 0 | 0 | 0 |
| difensore | 0 | 0 | 0 | 0 |
| aggiratore | 0 | 0 | 0 | 0 |
| prudente | 0 | 0 | 0 | 0 |
| manovriero | 0 | 0 | 0 | 0 |
| principiante | 0 | 0 | 0 | 0 |
| distratto | 0 | 0 | 0 | 0 |
| ordini_per_dodici_giornate | 0 | 0 | 0 | 0 |
| specchio | 0 | 0 | 0 | 0 |

