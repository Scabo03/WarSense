# Rapporto di bilanciamento

Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). Codice al commit `61861bf`, valori 0.22.0, modalità a sciami. Piano: 11 profili per 200 semi per 10 anni nel tronco, 22 bivi; 15100 corse in tutto. Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.

Una «campagna» è un fronte dell'anno che si è combattuto: quelli che il giocatore apre e quelli in cui difende un territorio preso. Le percentuali delle campagne sono sul loro numero; quelle delle battaglie sulle battaglie concluse. «Decise» sono le campagne finite per presa o per annientamento; le giornate di una campagna vanno da quella con cui il fronte si apre a quella in cui si conclude. Le forze sono in atomi delle formazioni armate, le unità sono le formazioni armate.

## Come finiscono le campagne, per profilo

| profilo | campagne | vinte % | perse % | inverno % | richiamo % | vinte per presa % | perse per presa % | giornate (mediana) | giornate delle decise | ferme |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 2073 | 62,7 | 24,3 | 13,1 | 0 | 30 | 10,5 | 23 | 22 | 0 |
| diretto | 2739 | 45,8 | 54,2 | 0 | 0 | 27 | 2 | 16 | 16 | 0 |
| attendista | 2001 | 3,8 | 34,6 | 61,5 | 0 | 0 | 34,6 | 90 | 20 | 0 |
| difensore | 2000 | 0 | 2 | 98 | 0 | 0 | 2 | 90 | 20 | 0 |
| aggiratore | 3238 | 47,8 | 45,3 | 6,9 | 0 | 30,1 | 8,6 | 18 | 17 | 0 |
| prudente | 2109 | 47,6 | 24,6 | 3,1 | 24,8 | 18,3 | 21,3 | 23 | 23 | 0 |
| manovriero | 2051 | 61,8 | 31,1 | 7,2 | 0 | 30,6 | 8,5 | 21 | 20 | 0 |
| principiante | 2509 | 44 | 54,4 | 1,6 | 0 | 23,2 | 26,7 | 25 | 25 | 0 |
| distratto | 2305 | 54,8 | 34,3 | 10,9 | 0 | 26,1 | 16 | 24 | 23 | 0 |
| ordini_per_dodici_giornate | 2000 | 0 | 0 | 100 | 0 | 0 | 0 | 90 | – | 0 |
| specchio | 2000 | 10 | 0 | 90 | 0 | 10 | 0 | 90 | 15 | 0 |

## Il mondo, per profilo

I fronti dell'anno sono quelli che il giocatore apre e quelli che l'avversario apre contro un territorio preso (il contrattacco). Le giornate di guerra sono le giornate dell'anno in cui almeno un fronte era aperto. Una corsa finisce quando il regno avversario è vinto: l'ultimo anno di una corsa è l'ultimo giocato.

| profilo | fronti per anno | anni con due fronti % | giornate di guerra (mediana) | fronti aperti dal giocatore | territorio preso % | presi senza difesa | contrattacchi ogni 100 anni | respinti % | senza difensori % | rapporto di forze nel contrattacco | chiamate ogni 100 fronti | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto (mediana) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1,36 | 34,6 | 41 | 1688 | 61,6 | 0 | 25,2 | 67,8 | 0 | 1,53 | 64,2 | 5 | 90,5 | 7 |
| diretto | 1,55 | 44,3 | 20 | 2435 | 42,2 | 0 | 17,2 | 75 | 0 | 0,765 | 18,5 | 5 | 86 | 9 |
| attendista | 1 | 0,1 | 90 | 2000 | 3,9 | 0 | 0,1 | 0 | 0 | 2,17 | 0,2 | 0 | 0 | – |
| difensore | 1 | 0 | 90 | 2000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| aggiratore | 1,87 | 87,4 | 26 | 2538 | 40,7 | 0 | 40,5 | 73,4 | 0 | 1,185 | 62,4 | 5 | 76,5 | 9 |
| prudente | 1,15 | 14,8 | 24 | 1837 | 52,3 | 0 | 14,8 | 15,8 | 26,1 | 0,13 | 53,4 | 5 | 71 | 9 |
| manovriero | 1,28 | 29 | 28 | 1726 | 60,3 | 0 | 20,2 | 72,3 | 0 | 1,48 | 50,6 | 5 | 92 | 8 |
| principiante | 1,32 | 31,9 | 30 | 1874 | 40,5 | 0 | 33,4 | 54,2 | 0 | 1,46 | 63,2 | 2,5 | 29,5 | 9 |
| distratto | 1,35 | 36,5 | 41 | 1868 | 54,6 | 0 | 25,6 | 56,3 | 0 | 1,25 | 63,3 | 5 | 75 | 8 |
| ordini_per_dodici_giornate | 1 | 0 | 90 | 2000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| specchio | 1 | 0 | 90 | 2000 | 10 | 0 | 0 | – | – | – | 0 | 1 | 0 | – |

## Le battaglie, per profilo

| profilo | battaglie per anno | anni senza battaglie % | vinte % | cercate dal giocatore % | cercate dall'avversario % | senza un colpo | senza un colpo % | non concluse | chiuse per stallo | giri (mediana) | perdite proprie | perdite avversarie |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 3,25 | 7,3 | 30,9 | 79,8 | 9,6 | 144 | 2,9 | 0 | 0 | 11 | 10,01 | 11,31 |
| diretto | 2,98 | 0 | 27,4 | 94,8 | 3,9 | 163 | 3,1 | 0 | 0 | 13 | 11,73 | 12,61 |
| attendista | 0,72 | 43,2 | 54,8 | 28,7 | 59,6 | 0 | 0 | 0 | 0 | 14 | 18,22 | 16,88 |
| difensore | 0,2 | 80 | 90 | 0 | 100 | 0 | 0 | 0 | 0 | 17 | 17,2 | 18,3 |
| aggiratore | 3,23 | 0,9 | 31,4 | 87,3 | 4,4 | 172 | 3,1 | 0 | 0 | 12 | 10,09 | 10,51 |
| prudente | 2,52 | 4,8 | 23,4 | 88,3 | 7,2 | 51 | 1,1 | 0 | 0 | 12 | 10,86 | 10,87 |
| manovriero | 2,47 | 6,6 | 51,5 | 78,8 | 9,2 | 135 | 3,4 | 0 | 0 | 14 | 12,77 | 13,93 |
| principiante | 4,44 | 4,5 | 14,4 | 89 | 7 | 161 | 1,9 | 0 | 0 | 10 | 7,71 | 7,03 |
| distratto | 3,13 | 8,3 | 28,1 | 77,1 | 14 | 160 | 3 | 0 | 0 | 11 | 9,69 | 10,93 |
| ordini_per_dodici_giornate | 0,32 | 74 | 12,5 | 0 | 12,5 | 0 | 0 | 0 | 0 | 11 | 10,56 | 12,75 |
| specchio | 0,62 | 56 | 61,3 | 38,7 | 16,1 | 0 | 0 | 0 | 0 | 11 | 10,39 | 12,74 |

## I quartieri generali, per profilo

| profilo | aperture col QG avversario scoperto | prese senza battaglia | occupazioni del proprio QG ogni 100 campagne | di cui respinte % | giornate col proprio QG scoperto | giornate accanto al QG avversario | attese | attese % delle campagne | attese senza battaglia % | attese finite con l'inverno % | giornate fronte a fronte |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 0 | 5 | 11,7 | 2,5 | 15,71 | 3,32 | 21 | 1 | 14,3 | 100 | 7,79 |
| diretto | 0 | 0 | 3,9 | 0 | 14,83 | 1,97 | 0 | 0 | – | – | 3,22 |
| attendista | 0 | 0 | 34,6 | 0 | 62,16 | 51,66 | 1227 | 61,3 | 57 | 99,9 | 52,48 |
| difensore | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | – | – | 0,74 |
| aggiratore | 0 | 4 | 10,3 | 0,6 | 19,8 | 1,8 | 0 | 0 | – | – | 3,95 |
| prudente | 0 | 4 | 22,5 | 2,1 | 15,91 | 3,2 | 0 | 0 | – | – | 4,76 |
| manovriero | 0 | 8 | 9,1 | 4,3 | 10,39 | 1,9 | 1 | 0 | 100 | 100 | 4,12 |
| principiante | 0 | 5 | 27,7 | 0 | 24,5 | 5,25 | 0 | 0 | – | – | 8 |
| distratto | 0 | 11 | 16,8 | 1,3 | 15,33 | 3,28 | 9 | 0,4 | 11,1 | 100 | 6,28 |
| ordini_per_dodici_giornate | 0 | 0 | 0 | – | 78,06 | 84,84 | 2000 | 100 | 80 | 100 | 85,4 |
| specchio | 0 | 0 | 0 | – | 0 | 0,38 | 0 | 0 | – | – | 10,14 |

Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale avversario, senza entrarvi, per almeno 30 chiusure di giornata. È «senza battaglia» se finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.

## I due regni dopo l'ultimo anno, per profilo

| profilo | forze proprie al primo anno | dopo l'ultimo | unità | forze avversarie al primo anno | dopo l'ultimo | unità | rapporto di forze sul fronte | reclutato per anno | anni con scioglimenti % | sciolto per anno | anni con scioglimenti avversari % | sciolto per anno (avversario) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 | 104,5 | 10 | 190 | 0 | 0 | 0,73 | 34,96 | 0 | 0 | 0,3 | 0,03 |
| diretto | 68 | 108 | 10 | 190 | 0 | 0 | 0,38 | 37 | 0 | 0 | 1 | 0,1 |
| attendista | 68 | 127 | 3 | 190 | 196,5 | 6 | 1,41 | 18,27 | 0 | 0 | 0,1 | 0,01 |
| difensore | 68 | 180 | 3 | 190 | 238 | 6 | 1,44 | 13,2 | 0 | 0 | 0 | 0 |
| aggiratore | 68 | 111 | 12 | 190 | 0 | 0 | 0,68 | 35,36 | 0 | 0 | 0,5 | 0,08 |
| prudente | 68 | 124,5 | 7 | 190 | 0 | 0 | 1,11 | 32,31 | 0 | 0 | 0,2 | 0,01 |
| manovriero | 68 | 84 | 5 | 190 | 0 | 0 | 0,67 | 33,28 | 0 | 0 | 0,2 | 0,02 |
| principiante | 68 | 71 | 8 | 190 | 97 | 6 | 0,78 | 33,43 | 0 | 0 | 0,2 | 0,03 |
| distratto | 68 | 98 | 12 | 190 | 0 | 0 | 0,65 | 31,39 | 0 | 0 | 0,1 | 0,01 |
| ordini_per_dodici_giornate | 68 | 159 | 13 | 190 | 232 | 6 | 1,275 | 12,84 | 0 | 0 | 0 | 0 |
| specchio | 68 | 174 | 7 | 190 | 196 | 4 | 1,515 | 16,36 | 0 | 0 | 6 | 0,6 |

Il rapporto di forze sul fronte è la mediana, sui fronti che il giocatore apre, degli atomi armati che vi manda — alla partenza e con le chiamate — divisi per quelli che il regno avversario vi ha e vi fa accorrere.

## La crescita delle forze, anno per anno

Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 / 190 | 41 / 149 | 50,5 / 139,5 | 64 / 126 | 66 / 107 | 73 / 90,5 | 77 / 76 | 85 / 67 | 87,5 / 76 | 84,5 / 69,5 |
| diretto | 68 / 190 | 32 / 152 | 39 / 147 | 38 / 130 | 49 / 124 | 56 / 107 | 60 / 84 | 74 / 62 | 80 / 55,5 | 86 / 56 |
| attendista | 68 / 190 | 88 / 202 | 85 / 187,5 | 99 / 197 | 111,5 / 201 | 113,5 / 196 | 115 / 198 | 120 / 198 | 120 / 200 | 124 / 199 |
| difensore | 68 / 190 | 88 / 202 | 108 / 208 | 120 / 220 | 138 / 226 | 144 / 226 | 156 / 232 | 162 / 232 | 168 / 238 | 174 / 238 |
| aggiratore | 68 / 190 | 41 / 158 | 56 / 157 | 52,5 / 146 | 68 / 133,5 | 73 / 124 | 82 / 111,5 | 87 / 101,5 | 94 / 82,5 | 99,5 / 78 |
| prudente | 68 / 190 | 65 / 174 | 66,5 / 170 | 81 / 167,5 | 88 / 159 | 92 / 139 | 93 / 125,5 | 98 / 110 | 105 / 96 | 112 / 84 |
| manovriero | 68 / 190 | 34 / 146 | 41,5 / 148 | 49 / 118 | 50 / 109 | 56,5 / 97 | 62,5 / 81,5 | 65 / 62 | 72 / 57 | 72 / 53 |
| principiante | 68 / 190 | 74 / 178 | 51 / 145,5 | 45 / 142 | 44 / 139 | 45 / 134 | 51 / 131 | 52 / 127 | 55,5 / 125,5 | 56 / 125 |
| distratto | 68 / 190 | 36 / 147 | 49 / 148 | 52,5 / 132 | 53 / 121 | 59 / 108 | 66 / 96 | 75 / 86 | 83 / 84,5 | 80 / 81 |
| ordini_per_dodici_giornate | 68 / 190 | 88 / 202 | 108 / 208 | 120 / 215 | 132 / 217 | 138 / 221 | 135 / 227 | 147 / 229 | 159 / 233 | 165 / 235 |
| specchio | 68 / 190 | 57 / 173 | 77 / 185 | 85 / 194 | 86 / 198 | 101 / 200 | 112 / 189 | 135 / 186 | 149 / 190 | 163 / 196 |

Campagne vinte e perse, per cento, anno per anno.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 54,5 / 36 | 33 / 44,5 | 61,4 / 23,2 | 64,5 / 25,3 | 58,5 / 20 | 70,1 / 18,5 | 72,6 / 16,3 | 77,8 / 12 | 82,6 / 14 | 83 / 10,6 |
| diretto | 50 / 50 | 0 / 100 | 16,1 / 83,9 | 41,2 / 58,8 | 32,2 / 67,8 | 50 / 50 | 57,6 / 42,4 | 71,8 / 28,2 | 74,6 / 25,4 | 78,3 / 21,7 |
| attendista | 0 / 50,5 | 0 / 49,5 | 1,5 / 38 | 1 / 31 | 4 / 30,5 | 3 / 30,5 | 5 / 32,5 | 9 / 27,9 | 7 / 28,5 | 8 / 27,5 |
| difensore | 0 / 20 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| aggiratore | 21 / 79 | 46,5 / 47,8 | 30,5 / 61 | 50,9 / 36,7 | 46,8 / 38,2 | 54,4 / 35 | 58,8 / 36,2 | 58,5 / 39,3 | 67,4 / 30,4 | 72,3 / 27,7 |
| prudente | 35,5 / 35 | 13,4 / 35,8 | 52,2 / 28,5 | 54,3 / 30,1 | 55,1 / 28,5 | 41,8 / 16 | 45,9 / 20,2 | 55,8 / 13,6 | 60,3 / 16,1 | 66,7 / 16,7 |
| manovriero | 42,9 / 51,7 | 29 / 60,8 | 69,5 / 23 | 56,9 / 33,8 | 63,3 / 29,8 | 71,2 / 23,7 | 75,2 / 16,7 | 78,8 / 14,7 | 82,2 / 10,9 | 80 / 12 |
| principiante | 91,5 / 8,5 | 54,2 / 45,2 | 33,5 / 64 | 33,7 / 65,2 | 29,7 / 68,1 | 33,1 / 65 | 33,8 / 62,8 | 45,1 / 53,3 | 45,9 / 52,4 | 49,1 / 50 |
| distratto | 41,7 / 48,2 | 39,7 / 54,3 | 48,7 / 34,6 | 48,3 / 35,1 | 51,4 / 36,3 | 56,3 / 33,7 | 64 / 25,2 | 74,4 / 18,4 | 68 / 21,5 | 75,5 / 21,7 |
| ordini_per_dodici_giornate | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| specchio | 0 / 0 | 0 / 0 | 0 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 0 / 0 | 0 / 0 |

## I fronti

### capitale

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 239 | 75,7 | 18,4 | 5,9 | 21 | 3,16 | 0,4 | 19,6 | 0,95 |
| diretto | 292 | 58,9 | 41,1 | 0 | 16 | 2,21 | 0 | 19,8 | 0,61 |
| attendista | 3 | 0 | 0 | 100 | 90 | 1 | 0 | 33,3 | 2,89 |
| aggiratore | 293 | 52,2 | 47,8 | 0 | 16 | 2,4 | 0 | 18,9 | 0,87 |
| prudente | 237 | 59,9 | 0 | 0 | 22 | 3,38 | 0 | 10,1 | 1,33 |
| manovriero | 245 | 75,1 | 17,1 | 7,8 | 23 | 2,11 | 2,4 | 42,6 | 0,86 |
| principiante | 160 | 36,9 | 63,1 | 0 | 32 | 5,54 | 0 | 2,7 | 0,89 |
| distratto | 211 | 71,1 | 17,5 | 11,4 | 25 | 2,93 | 5,2 | 20,7 | 0,93 |

### guado

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 428 | 60,7 | 31,5 | 7,7 | 24 | 2,43 | 0,7 | 37,3 | 0,85 |
| diretto | 255 | 78,8 | 21,2 | 0 | 14 | 1,29 | 0 | 61,3 | 0,9 |
| attendista | 1121 | 4,1 | 60,2 | 35,7 | 23 | 0,73 | 42,4 | 67,5 | 1,75 |
| difensore | 1560 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,41 |
| aggiratore | 892 | 49,3 | 50,7 | 0 | 18 | 1,88 | 5,7 | 35,1 | 0,65 |
| prudente | 601 | 36,9 | 45,6 | 4,2 | 23 | 1,64 | 14,3 | 24,4 | 1,1 |
| manovriero | 418 | 54,5 | 42,6 | 2,9 | 19 | 2,13 | 0 | 55,8 | 0,87 |
| principiante | 611 | 55,8 | 43,7 | 0,5 | 22 | 2,57 | 9 | 23,5 | 0,85 |
| distratto | 482 | 58,5 | 33,2 | 8,3 | 23 | 2,16 | 1,5 | 35,8 | 0,84 |
| ordini_per_dodici_giornate | 1200 | 0 | 0 | 100 | 90 | 0,27 | 83,3 | 0 | 1,31 |
| specchio | 960 | 0 | 0 | 100 | 90 | 0,33 | 66,7 | 50 | 1,19 |

### istmo

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 531 | 45,4 | 20,5 | 34,1 | 21 | 1,98 | 16,6 | 22,1 | 0,67 |
| diretto | 1019 | 25,1 | 74,9 | 0 | 12 | 2,15 | 0 | 15,2 | 0,31 |
| attendista | 441 | 0 | 0 | 100 | 90 | 0,35 | 65,5 | 0 | 0,94 |
| difensore | 40 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |
| aggiratore | 856 | 29,4 | 44,7 | 25,8 | 13 | 1,4 | 25,2 | 18,3 | 0,72 |
| prudente | 371 | 42,6 | 5,4 | 9,2 | 16 | 2,55 | 3,2 | 14,1 | 1,16 |
| manovriero | 504 | 45,6 | 33,1 | 21,2 | 16 | 1,63 | 11,3 | 37,4 | 0,61 |
| principiante | 645 | 38,8 | 57,4 | 3,9 | 22 | 4,16 | 0,5 | 8,5 | 0,72 |
| distratto | 638 | 40,9 | 36,4 | 22,7 | 22 | 2,22 | 8,5 | 17 | 0,57 |
| ordini_per_dodici_giornate | 400 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,13 |
| specchio | 400 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,895 |

### pianura_lunga

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 464 | 64,9 | 25,9 | 9,3 | 21 | 2,39 | 1,5 | 36,6 | 0,61 |
| diretto | 544 | 70,2 | 29,8 | 0 | 18 | 1,75 | 0,4 | 45,1 | 0,27 |
| attendista | 396 | 7,1 | 1,8 | 91,2 | 90 | 1,11 | 23 | 48,9 | 2,24 |
| difensore | 400 | 0 | 10 | 90 | 90 | 1 | 0 | 90 | 1,58 |
| aggiratore | 657 | 60,9 | 38,5 | 0,6 | 19 | 1,53 | 8,2 | 43,1 | 0,68 |
| prudente | 528 | 50,9 | 21,6 | 0,4 | 22 | 1,97 | 8,5 | 32,4 | 0,93 |
| manovriero | 504 | 70 | 28,2 | 1,8 | 21 | 1,89 | 0,8 | 60,7 | 0,515 |
| principiante | 582 | 46,9 | 51,2 | 1,9 | 27 | 3,07 | 12,2 | 19,1 | 0,71 |
| distratto | 543 | 55,8 | 36,8 | 7,4 | 24 | 2,24 | 2,8 | 35 | 0,61 |
| ordini_per_dodici_giornate | 400 | 0 | 0 | 100 | 90 | 0,8 | 20 | 25 | 1,5 |
| specchio | 320 | 62,5 | 0 | 37,5 | 20 | 1,75 | 0 | 57,1 | 2,29 |

### selva

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 411 | 76,9 | 23,1 | 0 | 24 | 2,43 | 0,2 | 35,7 | 0,67 |
| diretto | 629 | 38,8 | 61,2 | 0 | 21 | 1,82 | 0,8 | 30,6 | 0,45 |
| attendista | 40 | 7,5 | 27,5 | 65 | 90 | 0,78 | 25 | 74,2 | 1,23 |
| aggiratore | 540 | 55,9 | 44,1 | 0 | 21 | 1,85 | 0,9 | 37,8 | 0,69 |
| prudente | 372 | 57 | 29,6 | 1,1 | 29 | 2,29 | 19,6 | 33,9 | 1,535 |
| manovriero | 380 | 71,6 | 28,4 | 0 | 25 | 2,06 | 0,3 | 56,2 | 0,605 |
| principiante | 511 | 35,2 | 64,4 | 0,4 | 28 | 2,98 | 11,7 | 16,7 | 0,865 |
| distratto | 431 | 61,9 | 37,4 | 0,7 | 27 | 2,42 | 1,4 | 32,1 | 0,68 |
| specchio | 320 | 0 | 0 | 100 | 90 | 1,12 | 25 | 77,8 | 3,73 |

## Lo specchio: i fronti a forze pari

Le stesse forze alle due parti. DAI DUE CAPI: il giocatore attacca col profilo di chi attacca — un gruppo solo, dritto sul quartier generale avversario — e l'avversario difende col suo stratega e con l'ufficiale di quel fronte, una volta sulla mappa com'è e una sulla mappa capovolta, dove il giocatore parte dal capo che nel gioco è dell'avversario. Dice se una mappa è vinta o persa in partenza da uno dei due capi. A CONDOTTA PARI: alle due parti lo stratega dell'avversario; dice quanto pesa stare dalla parte del giocatore, tolte l'abilità, le forze e la mappa.

| mappa | misura | campagne | vince la parte del giocatore % | vince la parte dell'avversario % | inverno % | senza battaglie % | giornate (mediana) | battaglie vinte dalla parte del giocatore % |
|---|---|---|---|---|---|---|---|---|
| fronte_guado | dal proprio capo | 300 | 86,7 | 13,3 | 0 | 9,3 | 13 | 96,2 |
| fronte_guado | dal capo avversario | 300 | 66 | 34 | 0 | 9,7 | 13 | 90,8 |
| fronte_guado | a condotta pari | 300 | 9,3 | 0,3 | 90,3 | 36 | 90 | 50,5 |
| fronte_istmo | dal proprio capo | 300 | 93,7 | 6,3 | 0 | 0 | 10 | 85 |
| fronte_istmo | dal capo avversario | 300 | 94,7 | 5,3 | 0 | 0 | 9 | 85,7 |
| fronte_istmo | a condotta pari | 300 | 7,3 | 2,3 | 90,3 | 36,3 | 90 | 39 |
| fronte_pianura_lunga | dal proprio capo | 300 | 86,3 | 13,7 | 0 | 0,3 | 15 | 96 |
| fronte_pianura_lunga | dal capo avversario | 300 | 86,7 | 13,3 | 0 | 0,3 | 15 | 95,6 |
| fronte_pianura_lunga | a condotta pari | 300 | 14 | 10,7 | 75,3 | 36 | 90 | 51,6 |
| fronte_selva | dal proprio capo | 300 | 67,3 | 32,7 | 0 | 9,3 | 18 | 86,1 |
| fronte_selva | dal capo avversario | 300 | 35,3 | 64,7 | 0 | 35,7 | 18 | 92,2 |
| fronte_selva | a condotta pari | 300 | 11,3 | 1 | 87,7 | 36,3 | 90 | 61,7 |
| fronte_capitale | dal proprio capo | 300 | 88,7 | 11,3 | 0 | 0 | 15 | 82,7 |
| fronte_capitale | dal capo avversario | 300 | 88 | 12 | 0 | 0 | 15 | 82,6 |
| fronte_capitale | a condotta pari | 300 | 15,3 | 0,3 | 84,3 | 36 | 90 | 57,4 |

## Chi gioca: quanto ordina e che cosa sbaglia

| profilo | ordini per campagna | giornate con marce | giornate chiuse col comando | gruppi dimenticati | marce sbagliate | riunioni | richiami impediti | giornate senza provviste | gruppi rientrati in patria ogni 100 campagne |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 97,28 | 16,6 | 0 | 0 | 0 | 0,43 | 0 | 5,35 | 62,5 |
| diretto | 39,34 | 10,27 | 0 | 0 | 0 | 0,58 | 0 | 0,31 | 47,2 |
| attendista | 247,21 | 11,86 | 0 | 0 | 0 | 1,15 | 0 | 17,23 | 0,7 |
| difensore | 265,6 | 0 | 0 | 0 | 0 | 1,06 | 0 | 0,52 | 0 |
| aggiratore | 54,88 | 12,42 | 0 | 0 | 0 | 0,34 | 0 | 2,51 | 49,4 |
| prudente | 89,02 | 13,8 | 0 | 0 | 0 | 1,22 | 0,85 | 2,26 | 11,4 |
| manovriero | 69,99 | 15,21 | 0 | 0 | 0 | 0,24 | 0 | 2,33 | 13,6 |
| principiante | 70,19 | 15,19 | 10,2 | 12,4 | 1,06 | 0 | 0 | 5,45 | 48,3 |
| distratto | 82,76 | 17,14 | 9,83 | 11,27 | 0,93 | 0,35 | 0 | 4,76 | 69,5 |
| ordini_per_dodici_giornate | 96,22 | 10,68 | 78 | 0 | 0 | 0 | 0 | 192,56 | 12 |
| specchio | 448,42 | 40,74 | 0 | 0 | 0 | 0 | 0 | 17,74 | 6 |

## Le notizie

Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.

| arrivo | notizie | contengono il vero % | ampiezza media | scarto medio dal vero | livello medio |
|---|---|---|---|---|---|
| 1 | 92936 | 88,9 | 15,04 | 5,15 | 1,24 |
| 2 | 92936 | 96,4 | 14,9 | 4,05 | 1,3 |
| 3 | 92936 | 99,1 | 11,21 | 3,37 | 2,24 |
| 4 | 92936 | 100 | 11,18 | 3,32 | 2,25 |
| 5 | 92936 | 100 | 7,57 | 1,33 | 3,21 |

Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.

| profilo | fronte davvero più debole % |
|---|---|
| metodico | 92,6 |
| diretto | 48,6 |
| attendista | 59,2 |
| difensore | 98 |
| aggiratore | 94,6 |
| prudente | 96,1 |
| manovriero | 92,9 |
| principiante | 49,6 |
| distratto | 80,9 |
| ordini_per_dodici_giornate | 80 |
| specchio | 46 |

## I bivi

Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.

### fronte_del_terzo_anno

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | guado | 62,1 | 25,6 | 12,2 | 3,25 | 6,7 | 30,7 | 101,5 | 0 | 84,6 | 0 | 37,7 | 41 | 70,3 | 5 | 92 | 8 |
| metodico | istmo | 61,2 | 24,7 | 14,1 | 3,23 | 8,9 | 30,1 | 100 | 0 | 85,4 | 0 | 38,5 | 43 | 72,1 | 5 | 91 | 8 |
| metodico | pianura_lunga | 61,1 | 26,2 | 12,7 | 3,25 | 5,6 | 30,9 | 105 | 0 | 89,5 | 0 | 37,7 | 40 | 63,6 | 5 | 87 | 8 |
| diretto | guado | 45 | 55 | 0 | 2,94 | 0 | 28,9 | 102,5 | 0 | 42 | 0 | 43,3 | 20 | 78,1 | 5 | 79 | 9 |
| diretto | istmo | 45,6 | 54,4 | 0 | 2,96 | 0 | 29,7 | 108,5 | 0 | 45,4 | 0 | 44,6 | 20 | 77,1 | 5 | 82 | 9 |
| diretto | pianura_lunga | 41,9 | 58,1 | 0 | 2,78 | 0 | 25,7 | 99 | 0 | 57,2 | 0 | 47,5 | 21 | 71,7 | 5 | 86 | 8 |

### notizie

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | sceglie_il_piu_debole | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | non_le_ascolta | 52 | 36 | 12 | 3,16 | 10,6 | 26,6 | 97 | 0 | 50,3 | 0 | 38,4 | 42 | 63,6 | 5 | 71 | 8 |
| metodico | sceglie_il_piu_forte | 46,7 | 41,3 | 12 | 3,13 | 12 | 23,6 | 86 | 41,5 | 23,4 | 0 | 40,8 | 44 | 58 | 4 | 48 | 7,5 |
| metodico | sempre_lo_stesso_fronte | 57,8 | 31 | 11,2 | 3,2 | 10,3 | 28,2 | 94,5 | 0 | 65,3 | 0 | 39,5 | 42 | 60,6 | 5 | 91 | 7 |
| diretto | sceglie_il_piu_debole | 44,3 | 55,7 | 0 | 3,13 | 0,1 | 24,6 | 98,5 | 0 | 95,5 | 0 | 60,3 | 28 | 75,9 | 5 | 83 | 9 |
| diretto | non_le_ascolta | 45,2 | 54,8 | 0 | 2,96 | 0 | 27,2 | 108,5 | 0 | 48,8 | 0 | 43,4 | 20 | 72,2 | 5 | 82 | 9 |
| diretto | sceglie_il_piu_forte | 43,1 | 56,9 | 0 | 2,94 | 0 | 25,2 | 104 | 0 | 21,5 | 0 | 44,9 | 21 | 66 | 5 | 80 | 9 |
| diretto | sempre_lo_stesso_fronte | 41,8 | 58,2 | 0 | 2,98 | 0,4 | 26,8 | 95 | 0 | 72,7 | 0 | 49,2 | 23 | 75,8 | 5 | 78 | 8 |
| aggiratore | sceglie_il_piu_debole | 48,1 | 44,7 | 7,2 | 3,23 | 0,9 | 31,6 | 111,5 | 0 | 94,5 | 0 | 87,8 | 27 | 75,6 | 5 | 77 | 9 |
| aggiratore | non_le_ascolta | 43,1 | 51,7 | 5,1 | 3,27 | 2 | 27,1 | 104,5 | 0 | 52 | 0 | 86,7 | 24 | 71 | 5 | 68 | 8 |
| aggiratore | sceglie_il_piu_forte | 33,5 | 62 | 4,5 | 3,04 | 9,5 | 21,4 | 85 | 78,5 | 16,6 | 0 | 83,8 | 22 | 68 | 2 | 35 | 8 |
| aggiratore | sempre_lo_stesso_fronte | 43,4 | 50,2 | 6,3 | 3,14 | 4,7 | 28 | 103 | 0 | 51,5 | 0 | 86,8 | 25 | 72,5 | 5 | 71 | 9 |

### chi_resta_in_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuno | 58,3 | 26,1 | 15,6 | 3,04 | 8,9 | 30,7 | 106 | 0 | 92,1 | 0 | 35,6 | 42 | 65,9 | 5 | 86 | 8 |
| metodico | non_armata | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | riserva | 55,9 | 20,9 | 23,2 | 2,9 | 2,1 | 30,4 | 107,5 | 0 | 96,5 | 0 | 25,3 | 41 | 62,6 | 5 | 89 | 8 |
| diretto | nessuno | 45,2 | 54,8 | 0 | 2,96 | 0 | 27,2 | 108,5 | 0 | 48,8 | 0 | 43,4 | 20 | 72,2 | 5 | 82 | 9 |
| diretto | non_armata | 44,4 | 55,6 | 0 | 2,98 | 0 | 28,2 | 102 | 0 | 45,6 | 0 | 43 | 19 | 76,6 | 5 | 84 | 9 |
| diretto | riserva | 44,7 | 55,3 | 0 | 3,02 | 0 | 26,8 | 109 | 0 | 49,5 | 0 | 46,1 | 21 | 76,5 | 5 | 84 | 9 |

### che_cosa_reclutare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tutte | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | leggere | 57,9 | 26,8 | 15,3 | 3,47 | 9,8 | 27,5 | 112,5 | 0 | 90,9 | 0 | 39 | 44 | 61,5 | 5 | 89 | 9 |
| metodico | pesanti | 60,6 | 28,8 | 10,5 | 2,75 | 9,3 | 37,6 | 90 | 0 | 93,4 | 0 | 30,2 | 30 | 71,6 | 5 | 79 | 8 |
| metodico | cavalleria | 24,3 | 62,3 | 13,3 | 1,99 | 19 | 16,6 | 36,5 | 175,5 | 93,3 | 0 | 18,3 | 24 | 15,9 | 1 | 4 | 10 |
| metodico | nessuna | 28,3 | 58 | 13,7 | 0,65 | 84,6 | 21,8 | 3 | 227 | 88,8 | 0 | 6,5 | 0 | 2,2 | 0 | 0 | – |
| diretto | tutte | 45,2 | 54,8 | 0 | 2,96 | 0 | 27,2 | 108,5 | 0 | 48,8 | 0 | 43,4 | 20 | 72,2 | 5 | 82 | 9 |
| diretto | leggere | 26,1 | 73,9 | 0 | 2,95 | 0 | 14,2 | 65 | 121 | 42,3 | 0 | 31,8 | 17 | 57,5 | 2 | 0 | – |
| diretto | pesanti | 28 | 72 | 0 | 2,02 | 0 | 23,8 | 50 | 98,5 | 36,9 | 0 | 33,5 | 15 | 58,3 | 2 | 21 | 10 |
| diretto | cavalleria | 14,1 | 85,9 | 0 | 2,01 | 10,8 | 9,6 | 35 | 192 | 35,6 | 0 | 13,1 | 14 | 24,7 | 0 | 0 | – |
| diretto | nessuna | 38,5 | 61,5 | 0 | 0,42 | 90 | 23,8 | 0 | 230 | 80 | 0 | 8 | 0 | 0 | 0 | 0 | – |

### quando_spendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | subito | 64,6 | 22,6 | 12,8 | 3,23 | 5,6 | 35,6 | 102,5 | 0 | 92 | 0 | 36,6 | 35 | 69,1 | 5 | 94 | 7 |
| metodico | distribuito | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | tardi | 60,1 | 32,2 | 7,8 | 2,89 | 12,5 | 30,6 | 117 | 0 | 91,7 | 0 | 34 | 37 | 64 | 5 | 81 | 8 |

### addestrare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | addestra | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | non_addestra | 65,8 | 19,3 | 14,9 | 3,2 | 11,5 | 33,1 | 116 | 0 | 92,1 | 0 | 37,4 | 43 | 73,7 | 5 | 94 | 7 |

### come_muoversi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | dritta | 65 | 27,8 | 7,2 | 3,36 | 1,8 | 31,6 | 104,5 | 0 | 91,9 | 0 | 42,7 | 32 | 66,1 | 5 | 98 | 7 |
| metodico | aggira | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | difende | 0 | 0 | 100 | 0 | 100 | – | 170 | 238 | 98 | 0 | 0 | 90 | – | 0 | 0 | – |

### entrare_o_attendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | entra | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | attende | 15 | 30,9 | 54,1 | 2,26 | 17,8 | 24,4 | 74 | 149,5 | 97,5 | 0 | 8,3 | 90 | 20,5 | 1 | 1 | 10 |
| diretto | entra | 45,2 | 54,8 | 0 | 2,96 | 0 | 27,2 | 108,5 | 0 | 48,8 | 0 | 43,4 | 20 | 72,2 | 5 | 82 | 9 |
| diretto | attende | 4,5 | 29,6 | 65,9 | 1,21 | 18,6 | 35,4 | 63,5 | 157 | 45,9 | 0 | 46,3 | 90 | – | 1 | 0 | – |

### guardia_al_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 70,6 | 23,2 | 6,2 | 3,66 | 8,3 | 31,9 | 102 | 0 | 91,5 | 0 | 44 | 29 | 83,3 | 5 | 100 | 7 |
| metodico | una | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | due | 43,2 | 18,2 | 38,5 | 2,4 | 2 | 35,8 | 94 | 0 | 97 | 0 | 26,2 | 85 | 57,7 | 5 | 59 | 8 |
| diretto | nessuna | 45,2 | 54,8 | 0 | 2,96 | 0 | 27,2 | 108,5 | 0 | 48,8 | 0 | 43,4 | 20 | 72,2 | 5 | 82 | 9 |
| diretto | una | 44,8 | 55,2 | 0 | 2,94 | 0,1 | 27,7 | 102 | 0 | 47,1 | 0 | 43,5 | 22 | 79,6 | 5 | 82 | 9 |
| diretto | due | 44,8 | 55,2 | 0 | 2,94 | 0,1 | 27,7 | 102 | 0 | 47,1 | 0 | 43,5 | 22 | 79,6 | 5 | 82 | 9 |

### riprendere_il_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | torna | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | non_torna | 62,6 | 25,2 | 12,2 | 3,3 | 7 | 30,2 | 104,5 | 0 | 93,1 | 0 | 36 | 41 | 69,5 | 5 | 91 | 7 |
| diretto | torna | 45 | 55 | 0 | 2,94 | 0 | 27,7 | 106,5 | 0 | 47,8 | 0 | 43,1 | 20 | 70,6 | 5 | 82 | 8,5 |
| diretto | non_torna | 45,2 | 54,8 | 0 | 2,96 | 0 | 27,2 | 108,5 | 0 | 48,8 | 0 | 43,4 | 20 | 72,2 | 5 | 82 | 9 |

### quanti_gruppi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_riunisce | 65,5 | 20,8 | 13,7 | 3,65 | 8,1 | 27,5 | 100,5 | 0 | 91,9 | 0 | 38,8 | 41 | 77 | 5 | 91 | 7 |
| metodico | uno | 59,7 | 35,3 | 5 | 2,07 | 14,4 | 48,4 | 100 | 0 | 92,8 | 0 | 34,2 | 24 | 20,3 | 5 | 100 | 7 |
| metodico | due | 57,1 | 26,5 | 16,4 | 2,47 | 0,9 | 39,1 | 99,5 | 0 | 96,4 | 0 | 22,3 | 38 | 63,6 | 5 | 100 | 7 |
| metodico | tre | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| diretto | non_riunisce | 45,5 | 54 | 0,5 | 3,85 | 0 | 21,1 | 96 | 0 | 49,1 | 0 | 51,9 | 25 | 77,1 | 5 | 65 | 8 |
| diretto | uno | 45,2 | 54,8 | 0 | 2,96 | 0 | 27,2 | 108,5 | 0 | 48,8 | 0 | 43,4 | 20 | 72,2 | 5 | 82 | 9 |
| diretto | due | 42,2 | 57,8 | 0 | 3,74 | 0 | 19,6 | 89,5 | 0 | 44,8 | 0 | 50,6 | 24 | 71,1 | 5 | 55 | 8 |
| diretto | tre | 45,5 | 54 | 0,5 | 3,84 | 0 | 21,1 | 96 | 0 | 49,1 | 0 | 51,9 | 25 | 77,1 | 5 | 65 | 8 |

### ritirarsi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | a_meta_delle_forze | 53,1 | 7,9 | 9,7 | 2,88 | 6,2 | 34,3 | 109 | 0 | 92,9 | 0 | 33 | 23 | 66,3 | 5 | 79 | 8 |
| metodico | a_tre_quarti | 30,5 | 5,3 | 12,9 | 2,14 | 16,2 | 34,2 | 98,5 | 77,5 | 95,1 | 0 | 40,3 | 28 | 33,3 | 3 | 23 | 10 |

### riordinare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | riordina | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | non_riordina | 56,1 | 30,4 | 13,5 | 3,32 | 5,4 | 27,3 | 100 | 0 | 93,2 | 0 | 35,7 | 41 | 69,1 | 5 | 76 | 8 |

### resa_in_battaglia

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | di_serie | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | mai | 62,4 | 30,7 | 6,9 | 2,52 | 6,5 | 52,1 | 81,5 | 0 | 90,8 | 0 | 28,9 | 29 | 68,6 | 5 | 88 | 8 |
| metodico | a_un_quarto_delle_perdite | 58,6 | 31 | 10,4 | 4,54 | 7,8 | 18,9 | 99,5 | 0 | 93,2 | 0 | 53,9 | 43 | 56,7 | 5 | 80 | 8 |
| diretto | di_serie | 45,2 | 54,8 | 0 | 2,96 | 0 | 27,2 | 108,5 | 0 | 48,8 | 0 | 43,4 | 20 | 72,2 | 5 | 82 | 9 |
| diretto | mai | 46,9 | 53,1 | 0 | 1,9 | 0,1 | 54,9 | 90 | 0 | 52,6 | 0 | 45 | 18 | 59,1 | 5 | 71 | 8 |
| diretto | a_un_quarto_delle_perdite | 30,9 | 69,1 | 0 | 3,92 | 0 | 12,7 | 71 | 110 | 38,8 | 0 | 36,8 | 19 | 66,3 | 2 | 21 | 8 |

### come_combattere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tattico | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | manovriero | 63,5 | 23,4 | 13,1 | 3,39 | 5,8 | 31,4 | 108,5 | 0 | 93,4 | 0 | 39,6 | 41 | 63,9 | 5 | 94 | 7 |

### secondo_fronte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 67,4 | 20,2 | 12,4 | 3,12 | 3,2 | 32 | 100 | 0 | 95,7 | 0 | 26,4 | 32 | 68,9 | 5 | 90 | 7 |
| metodico | insieme | 43,2 | 50,6 | 6,3 | 3,26 | 0,6 | 29,3 | 105 | 0 | 93,1 | 0 | 86,9 | 26 | 55,4 | 5 | 72 | 8 |
| metodico | dopo_comunque | 46,3 | 42,1 | 11,7 | 3,61 | 10,9 | 27 | 98 | 0 | 92,8 | 0 | 59,1 | 55 | 51,9 | 5 | 90 | 7 |
| metodico | dopo_se_alla_pari | 60,7 | 27 | 12,3 | 3,41 | 7,5 | 29,2 | 99 | 0 | 92,5 | 0 | 39,6 | 44 | 69 | 5 | 92 | 7 |
| metodico | dopo_se_in_forze | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | dopo_se_al_doppio | 62,5 | 25,4 | 12,1 | 3,23 | 6,8 | 31 | 106 | 0 | 92,1 | 0 | 34,5 | 39 | 67,3 | 5 | 87 | 7 |
| diretto | mai | 60,6 | 39,2 | 0,2 | 2,43 | 1 | 37,3 | 106 | 0 | 48,2 | 0 | 20,7 | 17 | 77,3 | 5 | 72 | 9 |
| diretto | insieme | 29,3 | 70,7 | 0 | 3 | 0 | 21 | 80 | 74 | 40,7 | 0 | 82,7 | 17 | 56,8 | 3 | 20 | 10 |
| diretto | dopo_comunque | 45,2 | 54,8 | 0 | 2,96 | 0 | 27,2 | 108,5 | 0 | 48,8 | 0 | 43,4 | 20 | 72,2 | 5 | 82 | 9 |
| diretto | dopo_se_alla_pari | 51,8 | 48,2 | 0 | 2,76 | 0,2 | 29,9 | 102 | 0 | 47 | 0 | 32,2 | 18 | 73,5 | 5 | 85 | 8 |
| diretto | dopo_se_in_forze | 52,2 | 47,8 | 0 | 2,68 | 0,1 | 30,8 | 106 | 0 | 48,2 | 0 | 28,1 | 18 | 74,8 | 5 | 83 | 8 |
| diretto | dopo_se_al_doppio | 52,7 | 47,3 | 0 | 2,6 | 0,1 | 31,2 | 106 | 0 | 46 | 0 | 25,7 | 17 | 75 | 5 | 73 | 8 |

### difesa_di_un_territorio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | con_tutto | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | con_la_riserva | 55,7 | 30,3 | 14 | 2,89 | 8,5 | 30 | 107 | 0 | 92,3 | 0 | 30,9 | 25 | 0 | 5 | 92 | 7 |
| metodico | non_difende | 55,7 | 30,3 | 14 | 2,89 | 8,5 | 30 | 107 | 0 | 92,3 | 0 | 30,9 | 25 | 0 | 5 | 92 | 7 |
| diretto | con_tutto | 45,2 | 54,8 | 0 | 2,96 | 0 | 27,2 | 108,5 | 0 | 48,8 | 0 | 43,4 | 20 | 72,2 | 5 | 82 | 9 |
| diretto | con_la_riserva | 40,5 | 59,5 | 0 | 2,84 | 0 | 26,1 | 111 | 0 | 48,8 | 0 | 52,4 | 20 | 0 | 5 | 90 | 9 |
| diretto | non_difende | 40,5 | 59,5 | 0 | 2,84 | 0 | 26,1 | 111 | 0 | 48,8 | 0 | 52,4 | 20 | 0 | 5 | 90 | 9 |

### chiamata_dalla_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| prudente | mai | 50,7 | 24,9 | 7,9 | 2,52 | 3,4 | 23,4 | 125 | 0 | 97,1 | 0 | 17,5 | 25 | 30,2 | 5 | 84 | 9 |
| prudente | subito | 45,7 | 24,4 | 8,8 | 2,46 | 1,8 | 23,6 | 116,5 | 0 | 97 | 0 | 13,1 | 24 | 14 | 5 | 72 | 9 |
| prudente | dopo_una_sconfitta | 47,3 | 23,9 | 3,5 | 2,54 | 4 | 23,2 | 128 | 0 | 96 | 0 | 15,4 | 24 | 16,8 | 5 | 66 | 9 |

### difficolta

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | facile | 67,9 | 18,6 | 13,4 | 3,07 | 8,3 | 33,2 | 108 | 0 | 93,5 | 0 | 25,2 | 32 | 79,5 | 5 | 100 | 6 |
| metodico | media | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | difficile | 54,8 | 31,2 | 14 | 3,2 | 8,7 | 28 | 95,5 | 0 | 94,4 | 0 | 44,3 | 43 | 59,2 | 5 | 67 | 8 |
| diretto | facile | 55,4 | 44,6 | 0 | 2,77 | 0 | 34,9 | 110,5 | 0 | 59,8 | 0 | 45,4 | 20 | 93,7 | 5 | 100 | 7 |
| diretto | media | 45,2 | 54,8 | 0 | 2,96 | 0 | 27,2 | 108,5 | 0 | 48,8 | 0 | 43,4 | 20 | 72,2 | 5 | 82 | 9 |
| diretto | difficile | 45 | 55 | 0 | 3,03 | 0,1 | 30 | 95 | 11,5 | 45,5 | 0 | 49,7 | 24 | 73,4 | 4,5 | 50 | 9 |
| manovriero | facile | 67,2 | 24,1 | 8,7 | 2,34 | 6,7 | 50,3 | 86 | 0 | 93,1 | 0 | 15,1 | 23 | 79,2 | 5 | 100 | 7 |
| manovriero | media | 61,7 | 30,8 | 7,5 | 2,45 | 6,5 | 51 | 84 | 0 | 92,8 | 0 | 29,4 | 28 | 69,9 | 5 | 95 | 8 |
| manovriero | difficile | 51,1 | 39,1 | 9,8 | 2,41 | 9,5 | 47,3 | 74 | 0 | 90,4 | 0 | 38,5 | 32 | 58 | 5 | 54 | 8 |
| principiante | facile | 55,9 | 43,2 | 0,9 | 4,41 | 4,4 | 16,5 | 93 | 0 | 57,5 | 0 | 20,4 | 29 | 61,2 | 5 | 71 | 7 |
| principiante | media | 43,5 | 54,1 | 2,3 | 4,42 | 4,6 | 14,3 | 69,5 | 99 | 50,6 | 0 | 31,5 | 30 | 54,5 | 2,5 | 29 | 9 |
| principiante | difficile | 33,3 | 65,5 | 1,2 | 4,26 | 4,7 | 10,9 | 44,5 | 190 | 48,4 | 0 | 28,6 | 29 | 46,8 | 1 | 9 | 8 |
| distratto | facile | 62,8 | 27,1 | 10,1 | 3,18 | 6,1 | 29,5 | 97 | 0 | 84,2 | 0 | 25,6 | 34 | 61,1 | 5 | 99 | 7 |
| distratto | media | 55 | 33,8 | 11,2 | 3,15 | 8,3 | 28,8 | 102,5 | 0 | 80,3 | 0 | 36,2 | 41 | 55,7 | 5 | 80 | 8 |
| distratto | difficile | 46,7 | 42,1 | 11,2 | 3,17 | 9,6 | 23,8 | 80,5 | 74,5 | 81 | 0 | 44 | 44 | 46,3 | 3 | 44 | 8,5 |

### guardia_in_difesa

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 65,2 | 22 | 12,8 | 3,27 | 7,1 | 30,5 | 104 | 0 | 92,8 | 0 | 38,7 | 41 | 81 | 5 | 91 | 7 |
| metodico | una | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | due | 63,5 | 22,9 | 13,6 | 3,24 | 6,9 | 30,6 | 104 | 0 | 92,9 | 0 | 34,5 | 41 | 71,7 | 5 | 91 | 7 |
| principiante | nessuna | 43,5 | 54,1 | 2,3 | 4,42 | 4,6 | 14,3 | 69,5 | 99 | 50,6 | 0 | 31,5 | 30 | 54,5 | 2,5 | 29 | 9 |
| principiante | una | 42,4 | 55,1 | 2,5 | 4,33 | 5,5 | 14,2 | 70 | 99,5 | 52 | 0 | 30,1 | 30 | 39,7 | 2 | 27 | 7 |
| principiante | due | 38,1 | 58,9 | 3,1 | 4,33 | 5,4 | 12,4 | 66 | 111 | 47,7 | 0 | 27 | 30 | 32 | 2 | 24 | 8 |

### con_le_reclute

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | apre | 60,5 | 26,5 | 13 | 3,25 | 5 | 30,3 | 100 | 0 | 92,3 | 0 | 35,8 | 41 | 67,8 | 5 | 87 | 7 |
| metodico | in_forze | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | attende | 64,8 | 22 | 13,2 | 3,17 | 15,7 | 32 | 101 | 0 | 90 | 0 | 37,2 | 41 | 69,2 | 5 | 89 | 8 |
| diretto | apre | 45,2 | 54,8 | 0 | 2,96 | 0 | 27,2 | 108,5 | 0 | 48,8 | 0 | 43,4 | 20 | 72,2 | 5 | 82 | 9 |
| diretto | in_forze | 53 | 41,8 | 5,2 | 2,78 | 13,8 | 32 | 111 | 0 | 65,5 | 0 | 46,5 | 25 | 78,9 | 5 | 95 | 8 |
| diretto | attende | 54,3 | 40,6 | 5,1 | 2,74 | 17,2 | 33,4 | 115 | 0 | 63,5 | 0 | 48 | 26 | 80,5 | 5 | 92 | 9 |

### senza_viveri

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | raccoglie | 62,5 | 25,3 | 12,3 | 3,3 | 6,9 | 30,1 | 104,5 | 0 | 92,2 | 0 | 35,2 | 41 | 67,7 | 5 | 91 | 7 |
| metodico | prosegue | 59,8 | 25,1 | 15 | 3,2 | 6,2 | 30,7 | 105 | 0 | 92,7 | 0 | 35,9 | 39 | 65,1 | 5 | 82 | 8 |
| attendista | raccoglie | 4,3 | 33,1 | 62,6 | 0,74 | 42,2 | 55,1 | 125 | 193 | 59,4 | 0 | 0 | 90 | – | 0 | 0 | – |
| attendista | prosegue | 4,3 | 35,1 | 60,6 | 0,77 | 42,8 | 51 | 111 | 193 | 52,3 | 0 | 0 | 90 | 100 | 0 | 0 | – |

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

