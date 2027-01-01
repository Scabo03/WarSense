# Rapporto di bilanciamento

Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). Codice al commit `389e235`, valori 0.26.0, modalità a sciami. Piano: 12 profili per 1000 semi per 10 anni nel tronco, 33 bivi; 49600 corse in tutto. Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.

Una «campagna» è un fronte dell'anno che si è combattuto: quelli che il giocatore apre e quelli in cui difende un territorio preso. Le percentuali delle campagne sono sul loro numero; quelle delle battaglie sulle battaglie concluse. «Decise» sono le campagne finite per presa, per annientamento o perché l'avversario ha ritirato un contrattacco battuto; «richiamo» è la ritirata del giocatore. Le giornate di una campagna vanno da quella con cui il fronte si apre a quella in cui si conclude. Le forze sono in atomi delle formazioni armate, le unità sono le formazioni armate.

## Come finiscono le campagne, per profilo

| profilo | campagne | vinte % | perse % | inverno % | richiamo % | vinte per presa % | perse per presa % | giornate (mediana) | giornate delle decise | ferme |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 12571 | 66,1 | 23,9 | 10 | 0 | 36,6 | 6,8 | 23 | 21 | 0 |
| diretto | 16626 | 44,9 | 55,1 | 0 | 0 | 22,9 | 15,8 | 14 | 14 | 0 |
| attendista | 14585 | 8,3 | 87,6 | 4,1 | 0 | 0 | 52 | 25 | 24 | 0 |
| difensore | 10000 | 0 | 2 | 98 | 0 | 0 | 2 | 90 | 20 | 0 |
| aggiratore | 16762 | 52,1 | 43,8 | 4,1 | 0 | 26,6 | 5,7 | 17 | 16 | 0 |
| prudente | 12285 | 48,1 | 28,2 | 5,1 | 18,5 | 22,9 | 21,8 | 20 | 19 | 0 |
| manovriero | 10966 | 69,1 | 21,8 | 9,1 | 0 | 39,8 | 5,6 | 20 | 19 | 0 |
| principiante | 13420 | 50,3 | 47,7 | 2 | 0 | 23 | 27,8 | 24 | 24 | 0 |
| distratto | 12807 | 60,6 | 31,3 | 8,1 | 0 | 32,6 | 14,5 | 25 | 24 | 0 |
| difende_fermo | 12493 | 63,4 | 27,2 | 9,3 | 0 | 29,9 | 9,8 | 24 | 22 | 0 |
| ordini_per_dodici_giornate | 14097 | 7,8 | 37,6 | 54,6 | 0 | 0,1 | 37,5 | 64 | 24 | 0 |
| specchio | 11290 | 20,2 | 0 | 79,8 | 0 | 8,8 | 0 | 90 | 15 | 0 |

## Il mondo, per profilo

I fronti dell'anno sono quelli che il giocatore apre e quelli che l'avversario apre contro un territorio preso (il contrattacco). Le giornate di guerra sono le giornate dell'anno in cui almeno un fronte era aperto. Una corsa finisce quando il regno avversario è vinto: l'ultimo anno di una corsa è l'ultimo giocato.

| profilo | fronti per anno | anni con due fronti % | giornate di guerra (mediana) | fronti aperti dal giocatore | territorio preso % | presi senza difesa | contrattacchi ogni 100 anni | respinti % | senza difensori % | rapporto di forze nel contrattacco | chiamate ogni 100 fronti | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto (mediana) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1,73 | 62,2 | 48 | 9032 | 56 | 0 | 48,3 | 91,9 | 0 | 1,29 | 89,8 | 5 | 93 | 7 |
| diretto | 1,95 | 78,3 | 27 | 13299 | 34,5 | 0 | 38,7 | 86,4 | 0 | 1,34 | 45,2 | 5 | 59,9 | 7 |
| attendista | 1,46 | 45,9 | 44 | 9961 | 9,1 | 0 | 5,2 | 37,3 | 0 | 1,65 | 66,3 | 0 | 0 | – |
| difensore | 1 | 0 | 90 | 10000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| aggiratore | 1,92 | 92,5 | 28 | 12372 | 37,6 | 0 | 45,5 | 92,8 | 0 | 1,29 | 76,6 | 5 | 67 | 8 |
| prudente | 1,34 | 34,1 | 23 | 9163 | 52,8 | 0 | 23,1 | 39,4 | 19,5 | 0,12 | 47,2 | 5 | 51,9 | 8 |
| manovriero | 1,59 | 54,2 | 40 | 8201 | 60,2 | 0 | 39,8 | 95,5 | 0 | 1,32 | 82,2 | 5 | 98,1 | 7 |
| principiante | 1,48 | 48,2 | 37 | 9040 | 45,2 | 0 | 40,2 | 63,6 | 0 | 1,63 | 87,6 | 3 | 41,5 | 8 |
| distratto | 1,61 | 55,6 | 50 | 9450 | 54,7 | 0 | 41,5 | 77,2 | 0 | 1,19 | 80,5 | 5 | 83,7 | 8 |
| difende_fermo | 1,64 | 55,1 | 46 | 9301 | 56,9 | 0 | 41,2 | 83,5 | 0 | 1,38 | 78,9 | 5 | 93 | 7 |
| ordini_per_dodici_giornate | 1,41 | 41 | 90 | 9996 | 3,9 | 0 | 0,4 | 2,8 | 0 | 1,79 | 131,3 | 0 | 0 | – |
| specchio | 1,13 | 12,9 | 90 | 10000 | 9,9 | 0 | 3,4 | 100 | 0 | 2,08 | 38,8 | 1 | 0 | – |

## Le battaglie, per profilo

| profilo | battaglie per anno | anni senza battaglie % | vinte % | cercate dal giocatore % | cercate dall'avversario % | senza un colpo | senza un colpo % | non concluse | chiuse per stallo | giri (mediana) | perdite proprie | perdite avversarie |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 3,96 | 1,9 | 45,2 | 71,9 | 18,6 | 1211 | 4,2 | 0 | 0 | 11 | 9,34 | 10,17 |
| diretto | 3,28 | 0,2 | 48,5 | 89,6 | 7,1 | 578 | 2,1 | 0 | 0 | 12 | 10,91 | 11,43 |
| attendista | 2,71 | 9,1 | 19,7 | 1,5 | 90 | 74 | 0,3 | 0 | 0 | 10 | 10,38 | 8,6 |
| difensore | 1,1 | 8 | 98,2 | 0 | 100 | 0 | 0 | 0 | 0 | 14 | 11,58 | 17,22 |
| aggiratore | 3,72 | 0,5 | 39,6 | 86 | 5,4 | 1824 | 5,6 | 0 | 0 | 11 | 9,46 | 9,72 |
| prudente | 2,85 | 3,6 | 35,7 | 82,5 | 12,7 | 877 | 3,4 | 0 | 0 | 11 | 9,68 | 9,21 |
| manovriero | 3,09 | 2 | 62,6 | 72,7 | 17,1 | 725 | 3,4 | 0 | 0 | 13 | 11,56 | 12,52 |
| principiante | 5,3 | 2 | 20 | 74,7 | 19,8 | 1215 | 2,5 | 0 | 0 | 9 | 7,35 | 6,39 |
| distratto | 3,91 | 4,9 | 41,2 | 68,3 | 23 | 1208 | 3,9 | 0 | 0 | 11 | 9,07 | 9,67 |
| difende_fermo | 3,9 | 2,4 | 43,8 | 62,3 | 31 | 389 | 1,3 | 0 | 0 | 11 | 9,25 | 10,6 |
| ordini_per_dodici_giornate | 2,26 | 6,9 | 17,3 | 2,4 | 75,3 | 53 | 0,2 | 0 | 0 | 10 | 10,47 | 8,6 |
| specchio | 1,06 | 37,3 | 62,4 | 34,8 | 15,6 | 216 | 2 | 0 | 0 | 11 | 9,79 | 11,64 |

## I quartieri generali, per profilo

| profilo | aperture col QG avversario scoperto | prese senza battaglia | occupazioni del proprio QG ogni 100 campagne | di cui respinte % | giornate col proprio QG scoperto | giornate accanto al QG avversario | attese | attese % delle campagne | attese senza battaglia % | attese finite con l'inverno % | giornate fronte a fronte |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 0 | 48 | 8 | 3,9 | 14,03 | 2,27 | 11 | 0,1 | 36,4 | 100 | 5,8 |
| diretto | 0 | 0 | 16,9 | 0 | 14,11 | 1,33 | 0 | 0 | – | – | 2,83 |
| attendista | 0 | 0 | 52,6 | 0 | 27,56 | 16,43 | 2285 | 15,7 | 0,6 | 14,5 | 15,57 |
| difensore | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | – | – | 1,96 |
| aggiratore | 0 | 20 | 7,6 | 2,9 | 17,28 | 1,67 | 0 | 0 | – | – | 3,79 |
| prudente | 0 | 4 | 23 | 2,8 | 17,57 | 2,46 | 0 | 0 | – | – | 4,37 |
| manovriero | 0 | 8 | 6,4 | 2,8 | 10,79 | 1,8 | 9 | 0,1 | 88,9 | 100 | 4,96 |
| principiante | 0 | 71 | 30,5 | 0 | 23,32 | 4,27 | 0 | 0 | – | – | 7,61 |
| distratto | 0 | 68 | 16,4 | 1,8 | 14,58 | 2,72 | 9 | 0,1 | 22,2 | 44,4 | 6,04 |
| difende_fermo | 0 | 46 | 11,4 | 10,5 | 13,5 | 1,97 | 10 | 0,1 | 30 | 100 | 5,6 |
| ordini_per_dodici_giornate | 0 | 0 | 37,6 | 0 | 43,62 | 17,48 | 1633 | 11,6 | 43,9 | 95 | 25,6 |
| specchio | 0 | 1 | 0 | – | 0,12 | 0,41 | 0 | 0 | – | – | 8,54 |

Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale avversario, senza entrarvi, per almeno 30 chiusure di giornata. È «senza battaglia» se finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.

## Lo stratega avversario, per profilo

Che cosa decide chi presidia il quartier generale avversario in ogni giornata in cui un gruppo armato del giocatore gli sta accanto, in per cento di quelle giornate; quante marce avversarie disfano la precedente, e quante sono il secondo ritorno dello stesso gruppo in dodici giornate (l'andirivieni); e i contrattacchi in cui chi difende ha vinto almeno una battaglia: quanti restano aperti fino all'inverno, e quante giornate passano dall'ultima battaglia alla conclusione.

| profilo | giornate d'assedio | altre minacce % | casella sbarrata % | esce % | nessun presidio % | nessuno in vista % | presidio senza provviste % | troppo lontano % | tutti sazi % | marce avversarie | disfano la precedente % | andirivieni % | difese con una battaglia vinta | aperte fino all'inverno % | giornate dopo l'ultima battaglia |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 32650 | 0,3 | 0,3 | 3,4 | 4,4 | 0,7 | 0,5 | 0 | 90,5 | 89989 | 5,8 | 0 | 3161 | 0 | 1,44 |
| diretto | 26843 | 0 | 0,3 | 2,3 | 1,4 | 0 | 0,6 | 0 | 95,4 | 78155 | 3,1 | 0 | 2735 | 0 | 1,08 |
| attendista | 220320 | 0,1 | 0,5 | 10 | 14,9 | 0 | 0 | 0 | 74,5 | 165845 | 6,6 | 0,4 | 160 | 0 | 2,28 |
| difensore | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 126690 | 2,5 | 0 | 0 | – | – |
| aggiratore | 33926 | 0 | 0 | 0,9 | 2,6 | 0 | 0,2 | 0 | 96,3 | 83696 | 5,5 | 0 | 3549 | 0 | 1,41 |
| prudente | 38203 | 0 | 0,7 | 5,7 | 3,8 | 0 | 1,8 | 0 | 88 | 82311 | 3,8 | 0 | 832 | 0 | 1,2 |
| manovriero | 19354 | 0,5 | 0 | 0,8 | 2,6 | 0,8 | 0,1 | 0 | 95,1 | 68517 | 5,2 | 0 | 2640 | 0 | 1,29 |
| principiante | 68161 | 1,4 | 2,5 | 13,1 | 4,4 | 0 | 7,7 | 0 | 71 | 119730 | 3,1 | 0 | 2165 | 0 | 1,49 |
| distratto | 38583 | 0,3 | 0,4 | 4,5 | 4,2 | 0,5 | 0,8 | 0 | 89,2 | 111498 | 5,5 | 0 | 2497 | 0 | 1,34 |
| difende_fermo | 28399 | 0,3 | 0,3 | 3,1 | 2,8 | 0,7 | 0,4 | 0 | 92,4 | 93000 | 5,8 | 0 | 2390 | 0 | 1,06 |
| ordini_per_dodici_giornate | 232892 | 28,7 | 1,2 | 8,7 | 9 | 0 | 0 | 0,1 | 52,3 | 164818 | 8,2 | 0,3 | 0 | – | – |
| specchio | 4541 | 0 | 0,4 | 1,4 | 3,7 | 0 | 0 | 0 | 94,5 | 271595 | 10,3 | 0 | 343 | 0 | 1,43 |

## I due regni dopo l'ultimo anno, per profilo

| profilo | forze proprie al primo anno | dopo l'ultimo | unità | forze avversarie al primo anno | dopo l'ultimo | unità | rapporto di forze sul fronte | reclutato per anno | anni con scioglimenti % | sciolto per anno | anni con scioglimenti avversari % | sciolto per anno (avversario) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 | 109 | 8 | 186 | 261 | 8 | 0,7 | 37,49 | 0 | 0 | 0,4 | 0,1 |
| diretto | 68 | 120 | 8 | 186 | 261 | 8 | 0,46 | 38,42 | 0 | 0 | 0 | 0 |
| attendista | 68 | 61 | 12 | 186 | 179 | 9 | 0,45 | 24,73 | 0 | 0 | 0 | 0 |
| difensore | 68 | 136 | 3 | 186 | 165 | 7 | 2,015 | 20,24 | 0 | 0 | 0 | 0 |
| aggiratore | 68 | 114 | 9 | 186 | 261 | 8 | 0,67 | 35,43 | 0 | 0 | 0,1 | 0,01 |
| prudente | 68 | 133 | 6 | 186 | 261 | 8 | 1,14 | 31,84 | 0 | 0 | 0,6 | 0,07 |
| manovriero | 68 | 104 | 8 | 186 | 261 | 8 | 0,71 | 37,69 | 0 | 0 | 0,7 | 0,14 |
| principiante | 68 | 80 | 5 | 186 | 188 | 8 | 0,88 | 35,51 | 0 | 0 | 0 | 0 |
| distratto | 68 | 101,5 | 8 | 186 | 261 | 8 | 0,69 | 34,08 | 0 | 0 | 0,1 | 0,02 |
| difende_fermo | 68 | 110 | 8 | 186 | 261 | 8 | 0,72 | 35,98 | 0 | 0 | 0,1 | 0,01 |
| ordini_per_dodici_giornate | 68 | 84 | 6 | 186 | 186 | 8 | 1,12 | 21,54 | 0 | 0 | 0 | 0 |
| specchio | 68 | 158 | 6 | 186 | 194 | 6 | 1,43 | 17,66 | 0 | 0 | 0,1 | 0,01 |

Il rapporto di forze sul fronte è la mediana, sui fronti che il giocatore apre, degli atomi armati che vi manda — alla partenza e con le chiamate — divisi per quelli che il regno avversario vi ha e vi fa accorrere.

## La crescita delle forze, anno per anno

Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 / 186 | 41 / 132 | 55 / 127 | 61,5 / 112 | 70 / 98 | 75 / 84 | 84 / 72 | 91 / 70 | 88 / 68 | 92 / 69 |
| diretto | 68 / 186 | 34 / 138 | 35 / 129 | 46 / 122 | 55 / 110 | 63 / 95 | 75 / 90 | 89,5 / 87 | 108 / 84 | 130,5 / 83 |
| attendista | 68 / 186 | 30 / 159 | 36 / 159 | 40 / 163 | 43 / 168 | 46 / 171 | 51 / 173 | 52 / 170 | 55 / 174 | 59 / 176 |
| difensore | 68 / 186 | 82 / 198 | 80 / 170 | 91 / 176 | 98 / 176 | 105 / 171 | 113 / 172 | 120 / 165 | 129 / 165 | 129 / 167 |
| aggiratore | 68 / 186 | 43 / 150 | 39 / 149 | 54,5 / 134 | 60 / 131 | 69 / 125 | 79 / 113 | 89 / 103 | 99 / 92 | 106 / 83 |
| prudente | 68 / 186 | 56 / 158 | 63 / 161 | 77 / 155,5 | 86 / 143 | 92 / 139 | 103 / 135,5 | 108 / 124 | 112 / 133 | 123 / 144,5 |
| manovriero | 68 / 186 | 35 / 131 | 50 / 129 | 62 / 116 | 68 / 101 | 76 / 77 | 80,5 / 62,5 | 84 / 49 | 88 / 55 | 90,5 / 56,5 |
| principiante | 68 / 186 | 69 / 160,5 | 61 / 138,5 | 58 / 133 | 60 / 129 | 59,5 / 126 | 63 / 123 | 62 / 121 | 63 / 124,5 | 62,5 / 128 |
| distratto | 68 / 186 | 37 / 134 | 46 / 128 | 50,5 / 119 | 58 / 110 | 65 / 99,5 | 72 / 92 | 78 / 83 | 83 / 77 | 85 / 73 |
| difende_fermo | 68 / 186 | 38 / 132 | 48 / 128 | 49 / 110 | 60 / 99 | 73 / 87 | 82 / 67 | 86 / 57 | 89 / 54 | 86 / 65 |
| ordini_per_dodici_giornate | 68 / 186 | 67 / 187 | 75 / 187 | 78 / 177 | 75 / 175 | 74 / 176 | 76 / 177 | 79 / 179 | 82 / 181 | 84 / 183 |
| specchio | 68 / 186 | 62 / 172 | 72 / 180 | 86 / 179 | 92 / 184 | 98 / 185 | 111 / 186 | 122 / 191 | 133 / 188 | 145 / 192 |

Campagne vinte e perse, per cento, anno per anno.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 54 / 39 | 63,5 / 28,9 | 67,4 / 17,4 | 68,2 / 21 | 66,4 / 23 | 71 / 19,6 | 74,4 / 14,6 | 77,8 / 12,9 | 74 / 15,6 | 77,4 / 11,1 |
| diretto | 39,9 / 60,1 | 22,6 / 77,4 | 34,1 / 65,9 | 41,9 / 58,1 | 53,5 / 46,5 | 53,9 / 46,1 | 53,7 / 46,3 | 51,6 / 48,3 | 54,8 / 45,2 | 56,3 / 43,7 |
| attendista | 23,2 / 72,9 | 7,2 / 91,6 | 8 / 89,7 | 7,7 / 86,6 | 5,5 / 87,2 | 3,5 / 93,8 | 5,6 / 88 | 10,8 / 86,7 | 7 / 89 | 9,3 / 86,6 |
| difensore | 0 / 20 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| aggiratore | 30,9 / 69,2 | 32,3 / 60,9 | 48,3 / 48,5 | 48,8 / 43,4 | 49,4 / 43,2 | 56,6 / 39 | 66,8 / 30,1 | 70,9 / 27,1 | 71,1 / 27,1 | 73,7 / 24,7 |
| prudente | 44,1 / 1,4 | 46 / 20,7 | 46,4 / 44,5 | 53,4 / 27,2 | 49,1 / 26,1 | 46 / 26,9 | 49,3 / 29,8 | 47,1 / 32,7 | 50,7 / 31,8 | 47,5 / 34,7 |
| manovriero | 55,8 / 37,8 | 62,9 / 31,2 | 67,3 / 26,2 | 68,4 / 20,3 | 77,1 / 14,4 | 75,6 / 11,8 | 76 / 9,7 | 84 / 7,1 | 83,8 / 5,8 | 84,9 / 7 |
| principiante | 88,7 / 11,3 | 63,3 / 36,7 | 47,4 / 49,7 | 43,4 / 52,9 | 43,4 / 53,9 | 42,7 / 54,6 | 42,9 / 54,7 | 46,4 / 52 | 46,3 / 51,7 | 49,4 / 48,8 |
| distratto | 54,9 / 35,8 | 53 / 39,8 | 59 / 32,9 | 55,6 / 37,5 | 59,4 / 34,1 | 65,1 / 26,5 | 68,1 / 24 | 70,5 / 20,5 | 72,7 / 18,8 | 70,4 / 17,2 |
| difende_fermo | 54 / 39 | 48,7 / 45 | 57,9 / 29,9 | 59,2 / 27,5 | 69,2 / 21,8 | 73,9 / 16,2 | 74,1 / 16 | 79,3 / 12,6 | 76,7 / 14 | 75,4 / 15,7 |
| ordini_per_dodici_giornate | 0 / 24,6 | 0 / 16 | 10,7 / 44,4 | 11,3 / 38,5 | 11,5 / 34,3 | 10,4 / 38 | 8,6 / 40,8 | 7,7 / 42,2 | 7 / 42,3 | 5,2 / 42,9 |
| specchio | 9,5 / 0 | 8,7 / 0 | 18,5 / 0 | 21,3 / 0 | 30,2 / 0 | 25,6 / 0 | 32,3 / 0 | 28,8 / 0 | 15,7 / 0 | 6,8 / 0 |

## I fronti

### capitale

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 1704 | 54,6 | 30,8 | 14,6 | 36 | 3,99 | 0,7 | 41,4 | 0,83 |
| diretto | 868 | 69 | 31 | 0 | 23 | 3,49 | 0 | 53,2 | 0,86 |
| attendista | 6 | 0 | 0 | 100 | 90 | 1 | 0 | 100 | 1,695 |
| aggiratore | 1244 | 53,9 | 46,1 | 0 | 19 | 3,82 | 0 | 39,6 | 0,8 |
| prudente | 1113 | 46,6 | 0 | 0,2 | 22 | 4,26 | 0 | 33,9 | 1,42 |
| manovriero | 1585 | 61,9 | 15,1 | 23 | 35 | 2,93 | 0,3 | 67,7 | 0,89 |
| principiante | 1016 | 40,8 | 59,1 | 0,1 | 33,5 | 6,99 | 0 | 15,5 | 0,95 |
| distratto | 1578 | 53 | 32,5 | 14,4 | 42 | 4,04 | 0,4 | 40,4 | 0,84 |
| difende_fermo | 1592 | 58,4 | 24,8 | 16,8 | 35 | 3,88 | 0 | 44,9 | 1,03 |

### guado

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 1765 | 76 | 19,4 | 4,6 | 25 | 2,31 | 0,5 | 50,6 | 1,1 |
| diretto | 1577 | 69,2 | 30,8 | 0 | 16 | 1,93 | 1 | 54,5 | 0,95 |
| attendista | 5087 | 7,6 | 91,3 | 1,1 | 27 | 2,29 | 19,4 | 21,3 | 0,46 |
| difensore | 600 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,1 |
| aggiratore | 4369 | 49 | 51 | 0 | 17 | 1,87 | 2 | 36,5 | 0,67 |
| prudente | 2359 | 57,2 | 25,3 | 8,5 | 20 | 1,81 | 8,1 | 43,9 | 1,1 |
| manovriero | 1582 | 80,9 | 16,4 | 2,7 | 19 | 2,22 | 0,1 | 65,9 | 1,09 |
| principiante | 2857 | 55 | 44,5 | 0,5 | 22 | 2,81 | 7,2 | 24,4 | 0,91 |
| distratto | 2270 | 65,7 | 28,1 | 6,2 | 23 | 2,15 | 2 | 43,1 | 0,95 |
| difende_fermo | 1940 | 72 | 21 | 7 | 26 | 2,35 | 0,3 | 48,9 | 1,09 |
| ordini_per_dodici_giornate | 5574 | 6,6 | 20,6 | 72,8 | 71 | 1,82 | 5,5 | 24,4 | 1,27 |
| specchio | 4863 | 0 | 0 | 100 | 90 | 1,06 | 29,1 | 55,2 | 1,37 |

### istmo

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 3207 | 57,1 | 16,8 | 26,1 | 16 | 1,69 | 14,9 | 35,8 | 0,69 |
| diretto | 5622 | 43,5 | 56,4 | 0 | 11 | 1,56 | 1,4 | 29,9 | 0,38 |
| attendista | 2410 | 14,9 | 71,4 | 13,8 | 37 | 3,2 | 1,2 | 7,5 | 0,46 |
| difensore | 200 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |
| aggiratore | 5234 | 35,5 | 51,5 | 13 | 12 | 1,56 | 12,7 | 23,3 | 0,59 |
| prudente | 2351 | 47 | 10 | 10,8 | 15 | 2,54 | 2,2 | 18,1 | 1,09 |
| manovriero | 2998 | 53,4 | 27,1 | 19,5 | 16 | 1,5 | 8,3 | 43,8 | 0,67 |
| principiante | 3251 | 52,4 | 41 | 6,6 | 22 | 4,1 | 0,8 | 10,8 | 0,69 |
| distratto | 2886 | 57,4 | 25,2 | 17,4 | 19 | 2,07 | 5,3 | 29,4 | 0,65 |
| difende_fermo | 3584 | 56,1 | 24,6 | 19,3 | 15 | 1,93 | 6,2 | 32 | 0,67 |
| ordini_per_dodici_giornate | 2340 | 0 | 0,1 | 99,9 | 90 | 1,98 | 19,2 | 3 | 0,91 |
| specchio | 2000 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,995 |

### patria

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 37 | 91,9 | 8,1 | 0 | 13 | 1,81 | 0 | 49,3 | – |
| diretto | 32 | 93,8 | 6,2 | 0 | 11 | 1,28 | 0 | 73,2 | – |
| attendista | 4106 | 2,7 | 97,3 | 0 | 19 | 0,18 | 83,4 | 4,5 | – |
| aggiratore | 426 | 93,9 | 6,1 | 0 | 13 | 1,46 | 0 | 64,4 | – |
| prudente | 1003 | 23,3 | 76,7 | 0 | 15 | 0,42 | 60,1 | 56,3 | – |
| manovriero | 12 | 100 | 0 | 0 | 12 | 1,08 | 0 | 100 | – |
| principiante | 741 | 47 | 52,5 | 0,5 | 16 | 1,16 | 23,5 | 43,1 | – |
| distratto | 64 | 81,2 | 18,8 | 0 | 14 | 1,45 | 0 | 54,8 | – |
| difende_fermo | 62 | 35,5 | 64,5 | 0 | 15 | 1,08 | 0 | 19,4 | – |
| ordini_per_dodici_giornate | 4065 | 17,4 | 82,5 | 0,1 | 21 | 0,95 | 27,5 | 11,9 | – |
| specchio | 947 | 100 | 0 | 0 | 12 | 1,49 | 0 | 79,1 | – |

### pianura_lunga

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 3197 | 70,8 | 27,1 | 2,1 | 20 | 1,64 | 0,3 | 50,8 | 0,54 |
| diretto | 3650 | 58,6 | 41,4 | 0 | 16 | 1,18 | 5,1 | 53,8 | 0,37 |
| attendista | 2066 | 17,1 | 81,3 | 1,6 | 27 | 2,8 | 7 | 24,5 | 0,35 |
| difensore | 9200 | 0 | 2,2 | 97,8 | 90 | 1,2 | 0 | 98,2 | 2,11 |
| aggiratore | 2738 | 74,7 | 25,3 | 0,1 | 18,5 | 1,4 | 2,7 | 51,4 | 0,72 |
| prudente | 2993 | 55,4 | 24,3 | 4,6 | 21 | 1,76 | 9,7 | 38,5 | 0,94 |
| manovriero | 2159 | 86,3 | 13,6 | 0,1 | 19 | 1,24 | 0,3 | 78 | 0,65 |
| principiante | 2882 | 51,9 | 46,8 | 1,3 | 25 | 3,04 | 12 | 22,8 | 0,87 |
| distratto | 3187 | 62,4 | 33,9 | 3,7 | 22 | 1,82 | 2,7 | 43,2 | 0,6 |
| difende_fermo | 2734 | 64,1 | 34,3 | 1,6 | 21 | 1,9 | 0,4 | 44,1 | 0,63 |
| ordini_per_dodici_giornate | 2003 | 1,3 | 35,6 | 63 | 90 | 1,9 | 14,4 | 18,8 | 1,17 |
| specchio | 1996 | 66,7 | 0 | 33,3 | 20 | 1,78 | 0 | 65,4 | 2,03 |

### selva

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 2661 | 71,8 | 27,4 | 0,8 | 26 | 2,68 | 0,2 | 48,8 | 0,73 |
| diretto | 4877 | 23,9 | 76,1 | 0 | 16 | 1,8 | 9 | 60,8 | 0,56 |
| attendista | 910 | 0,1 | 80,4 | 19,5 | 24 | 1,28 | 7,3 | 69,8 | 0,56 |
| aggiratore | 2751 | 58,9 | 41,1 | 0 | 20 | 2,52 | 1,3 | 53,7 | 0,74 |
| prudente | 2466 | 42,4 | 46,2 | 1,4 | 24 | 2,19 | 13,1 | 45,8 | 1,37 |
| manovriero | 2630 | 70,1 | 29,8 | 0,1 | 25 | 2,29 | 0,2 | 63,7 | 0,62 |
| principiante | 2673 | 45,4 | 54,4 | 0,1 | 26 | 3,72 | 3,2 | 27,5 | 1,03 |
| distratto | 2822 | 61,7 | 36,6 | 1,7 | 29 | 2,79 | 0,6 | 47,9 | 0,69 |
| difende_fermo | 2581 | 70,4 | 28,7 | 1 | 27 | 2,62 | 0 | 51,7 | 0,78 |
| ordini_per_dodici_giornate | 115 | 0 | 68,7 | 31,3 | 25 | 1,06 | 0 | 92,6 | 1,3 |
| specchio | 1484 | 0 | 0 | 100 | 90 | 0,36 | 73 | 68,1 | 2,085 |

## Lo specchio: i fronti a forze pari

Le stesse forze alle due parti. DAI DUE CAPI: il giocatore attacca col profilo di chi attacca — un gruppo solo, dritto sul quartier generale avversario — e l'avversario difende col suo stratega e con l'ufficiale di quel fronte, una volta sulla mappa com'è e una sulla mappa capovolta, dove il giocatore parte dal capo che nel gioco è dell'avversario. Dice se una mappa è vinta o persa in partenza da uno dei due capi. A CONDOTTA PARI: alle due parti lo stratega dell'avversario; dice quanto pesa stare dalla parte del giocatore, tolte l'abilità, le forze e la mappa.

| mappa | misura | campagne | vince la parte del giocatore % | vince la parte dell'avversario % | inverno % | senza battaglie % | giornate (mediana) | battaglie vinte dalla parte del giocatore % |
|---|---|---|---|---|---|---|---|---|
| fronte_guado | dal proprio capo | 600 | 76 | 24 | 0 | 18,2 | 15 | 94,9 |
| fronte_guado | dal capo avversario | 600 | 63,7 | 36,3 | 0 | 23,8 | 13 | 94,7 |
| fronte_guado | a condotta pari | 600 | 14,2 | 4,2 | 81,7 | 34,2 | 90 | 54,2 |
| fronte_istmo | dal proprio capo | 600 | 94 | 6 | 0 | 0 | 11 | 84,5 |
| fronte_istmo | dal capo avversario | 600 | 94,5 | 5,5 | 0 | 0 | 11 | 84,1 |
| fronte_istmo | a condotta pari | 600 | 12 | 1 | 87 | 36,8 | 90 | 50,6 |
| fronte_pianura_lunga | dal proprio capo | 600 | 70,2 | 29,8 | 0 | 5,2 | 17 | 89,4 |
| fronte_pianura_lunga | dal capo avversario | 600 | 74,2 | 25,8 | 0 | 2,5 | 17 | 89,5 |
| fronte_pianura_lunga | a condotta pari | 600 | 16,7 | 5,3 | 78 | 34,2 | 90 | 58,9 |
| fronte_selva | dal proprio capo | 600 | 47,2 | 52,8 | 0 | 21,5 | 21 | 94 |
| fronte_selva | dal capo avversario | 600 | 37 | 63 | 0 | 36,2 | 18 | 91,7 |
| fronte_selva | a condotta pari | 600 | 14 | 5 | 81 | 36,8 | 90 | 57,9 |
| fronte_capitale | dal proprio capo | 600 | 95,8 | 4,2 | 0 | 0 | 17 | 86,8 |
| fronte_capitale | dal capo avversario | 600 | 95,8 | 4,2 | 0 | 0 | 17 | 86,6 |
| fronte_capitale | a condotta pari | 600 | 23,7 | 4,7 | 71,7 | 34,2 | 90 | 55,5 |
| fronte_colline | dal proprio capo | 600 | 59,7 | 40,3 | 0 | 3,8 | 13 | 95,9 |
| fronte_colline | dal capo avversario | 600 | 70,8 | 29,2 | 0 | 25,7 | 12 | 93,4 |
| fronte_colline | a condotta pari | 600 | 4,3 | 3,8 | 91,8 | 34,2 | 90 | 59,8 |
| fronte_delta | dal proprio capo | 600 | 95,5 | 4,5 | 0 | 0 | 14 | 85,1 |
| fronte_delta | dal capo avversario | 600 | 95,3 | 4,7 | 0 | 0 | 14 | 85,8 |
| fronte_delta | a condotta pari | 600 | 8,8 | 0,2 | 91 | 64,7 | 90 | 53,7 |
| fronte_altopiano | dal proprio capo | 600 | 70,3 | 29,7 | 0 | 21,8 | 12 | 87,2 |
| fronte_altopiano | dal capo avversario | 600 | 72,3 | 27,7 | 0 | 3,2 | 12 | 89 |
| fronte_altopiano | a condotta pari | 600 | 14,2 | 6,2 | 79,7 | 34,2 | 90 | 56 |
| fronte_valico | dal proprio capo | 600 | 90,8 | 9,2 | 0 | 0 | 14 | 78,1 |
| fronte_valico | dal capo avversario | 600 | 90,8 | 9,2 | 0 | 0 | 14 | 77,2 |
| fronte_valico | a condotta pari | 600 | 3,3 | 4,5 | 92,2 | 34,2 | 90 | 60,5 |
| fronte_citta_alta | dal proprio capo | 600 | 61,8 | 38,2 | 0 | 21,7 | 16 | 96,7 |
| fronte_citta_alta | dal capo avversario | 600 | 60,7 | 39,3 | 0 | 21,8 | 16 | 94,8 |
| fronte_citta_alta | a condotta pari | 600 | 7 | 14,7 | 78,3 | 34,2 | 90 | 56,4 |
| fronte_steppa | dal proprio capo | 600 | 55,7 | 44,3 | 0 | 37,8 | 13 | 81,5 |
| fronte_steppa | dal capo avversario | 600 | 67,5 | 32,5 | 0 | 26,7 | 16 | 84,9 |
| fronte_steppa | a condotta pari | 600 | 13,2 | 6,8 | 80 | 34,2 | 90 | 56,4 |
| fronte_laguna | dal proprio capo | 600 | 90,8 | 9,2 | 0 | 0 | 13 | 77,8 |
| fronte_laguna | dal capo avversario | 600 | 90,8 | 9,2 | 0 | 0 | 13 | 77,8 |
| fronte_laguna | a condotta pari | 600 | 10,7 | 4,3 | 85 | 64,7 | 90 | 49,3 |
| fronte_miniere | dal proprio capo | 600 | 70,5 | 29,5 | 0 | 26,3 | 12 | 94,3 |
| fronte_miniere | dal capo avversario | 600 | 70,8 | 29,2 | 0 | 24,3 | 12 | 93,5 |
| fronte_miniere | a condotta pari | 600 | 7 | 7,5 | 85,5 | 34,2 | 90 | 57,8 |
| fronte_gole | dal proprio capo | 600 | 94,5 | 5,5 | 0 | 0 | 11 | 84,1 |
| fronte_gole | dal capo avversario | 600 | 93,7 | 6,3 | 0 | 0 | 11 | 83 |
| fronte_gole | a condotta pari | 600 | 7,7 | 4,3 | 88 | 64,7 | 90 | 59,3 |
| fronte_rocca | dal proprio capo | 600 | 38 | 62 | 0 | 26 | 16 | 94 |
| fronte_rocca | dal capo avversario | 600 | 40,8 | 59,2 | 0 | 24,3 | 16 | 92,7 |
| fronte_rocca | a condotta pari | 600 | 13 | 11,3 | 75,7 | 34,2 | 90 | 58,9 |
| fronte_patria | dal proprio capo | 600 | 65,8 | 34,2 | 0 | 25,5 | 13 | 80,4 |
| fronte_patria | dal capo avversario | 600 | 65 | 35 | 0 | 25,7 | 13 | 80 |
| fronte_patria | a condotta pari | 600 | 9,2 | 6,7 | 84,2 | 34,2 | 90 | 58,2 |

## Chi gioca: quanto ordina e che cosa sbaglia

| profilo | ordini per campagna | giornate con marce | giornate chiuse col comando | gruppi dimenticati | marce sbagliate | riunioni | richiami impediti | giornate senza provviste | gruppi rientrati in patria ogni 100 campagne |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 83,38 | 15,63 | 0 | 0 | 0 | 0,34 | 0 | 3,8 | 46,7 |
| diretto | 35,42 | 8,75 | 0 | 0 | 0 | 0,59 | 0 | 0,98 | 26 |
| attendista | 89,3 | 11,81 | 0 | 0 | 0 | 0,49 | 0 | 3,02 | 58,4 |
| difensore | 264,73 | 0 | 0 | 0 | 0 | 1,34 | 0 | 2,32 | 0 |
| aggiratore | 47,39 | 11,83 | 0 | 0 | 0 | 0,34 | 0 | 1,42 | 50,3 |
| prudente | 82,53 | 11,7 | 0 | 0 | 0 | 1 | 0,74 | 2,4 | 14,8 |
| manovriero | 74,4 | 15,09 | 0 | 0 | 0 | 0,26 | 0 | 2,19 | 9,1 |
| principiante | 71,95 | 15,44 | 10,34 | 12,78 | 1,09 | 0 | 0 | 5,77 | 53,4 |
| distratto | 76,08 | 17,01 | 9,12 | 10,4 | 0,92 | 0,29 | 0 | 4,01 | 57,1 |
| difende_fermo | 83,74 | 12,79 | 0 | 0 | 0 | 0,29 | 0 | 3,99 | 54,1 |
| ordini_per_dodici_giornate | 59,85 | 10,23 | 43,76 | 0 | 0 | 0 | 0 | 48,08 | 54,3 |
| specchio | 343,14 | 24,57 | 0 | 0 | 0 | 0 | 0 | 8,83 | 10,1 |

## Le notizie

Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.

| arrivo | notizie | contengono il vero % | ampiezza media | scarto medio dal vero | livello medio |
|---|---|---|---|---|---|
| 1 | 497552 | 85,7 | 15,13 | 5,97 | 1,22 |
| 2 | 497552 | 96,4 | 15,03 | 4,27 | 1,26 |
| 3 | 497552 | 99,3 | 11,25 | 3,13 | 2,22 |
| 4 | 497552 | 100 | 11,22 | 3,09 | 2,23 |
| 5 | 497552 | 100 | 7,63 | 1,39 | 3,18 |

Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.

| profilo | fronte davvero più debole % |
|---|---|
| metodico | 75,9 |
| diretto | 39,9 |
| attendista | 31,6 |
| difensore | 92 |
| aggiratore | 73,4 |
| prudente | 87,7 |
| manovriero | 79,6 |
| principiante | 36,9 |
| distratto | 69,2 |
| difende_fermo | 79,3 |
| ordini_per_dodici_giornate | 34,4 |
| specchio | 36,2 |

## I bivi

Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.

### fronte_del_terzo_anno

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | guado | 65,2 | 24,5 | 10,3 | 3,98 | 2,5 | 45 | 110 | 261 | 71,9 | 0 | 63,8 | 49 | 91 | 5 | 91 | 7 |
| metodico | istmo | 66,1 | 24,4 | 9,5 | 4,03 | 1,6 | 45,1 | 111 | 261 | 70,9 | 0 | 64 | 48 | 92,6 | 5 | 93 | 7 |
| metodico | pianura_lunga | 66,4 | 25,7 | 8 | 3,98 | 2,2 | 44,4 | 114,5 | 261 | 74,6 | 0 | 60,1 | 46 | 92,6 | 5 | 97 | 7 |
| diretto | guado | 43,4 | 56,6 | 0,1 | 3,19 | 0 | 47,6 | 121 | 261 | 37,1 | 0 | 78,3 | 26 | 85,2 | 5 | 56 | 7,5 |
| diretto | istmo | 42,7 | 57,3 | 0 | 3,19 | 0 | 47 | 119 | 261 | 37,4 | 0 | 77,2 | 26 | 84,4 | 5 | 57 | 8 |
| diretto | pianura_lunga | 42,8 | 57 | 0,1 | 3,33 | 0 | 47,5 | 121 | 261 | 44,9 | 0 | 77,4 | 27 | 89,4 | 5 | 65 | 7 |

### notizie

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | sceglie_il_piu_debole | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | non_le_ascolta | 62,9 | 31,2 | 5,9 | 4,1 | 2,7 | 42,9 | 110 | 261 | 49,3 | 0 | 63,5 | 46 | 89,5 | 5 | 85 | 7 |
| metodico | sceglie_il_piu_forte | 57 | 36,6 | 6,5 | 4,04 | 5,3 | 39,6 | 104 | 261 | 19,1 | 0 | 62,8 | 48 | 82,2 | 5 | 73 | 7 |
| metodico | sempre_lo_stesso_fronte | 61,8 | 31,9 | 6,2 | 4,18 | 4,8 | 43 | 106 | 261 | 47,6 | 0 | 60,2 | 50 | 90,4 | 5 | 94 | 7 |
| diretto | sceglie_il_piu_debole | 41,4 | 58,6 | 0 | 3,52 | 0,3 | 46,5 | 119,5 | 261 | 81,9 | 0 | 73,1 | 28 | 84,1 | 5 | 85 | 7 |
| diretto | non_le_ascolta | 42,7 | 57,2 | 0,1 | 3,17 | 0 | 48,1 | 125 | 261 | 37,6 | 0 | 79,3 | 26 | 87 | 5 | 53 | 7 |
| diretto | sceglie_il_piu_forte | 38,2 | 61,8 | 0 | 3,09 | 0 | 40,6 | 108,5 | 113 | 10,6 | 0 | 67,1 | 25 | 76,7 | 3 | 30 | 8 |
| diretto | sempre_lo_stesso_fronte | 41,1 | 58,9 | 0 | 3,51 | 0,1 | 45,4 | 102,5 | 261 | 39,1 | 0 | 71,9 | 28 | 75,9 | 5 | 80 | 7 |
| aggiratore | sceglie_il_piu_debole | 52 | 44,7 | 3,3 | 3,82 | 0,1 | 39,7 | 117 | 261 | 73,4 | 0 | 92,9 | 28 | 93,3 | 5 | 66 | 8 |
| aggiratore | non_le_ascolta | 53 | 45,2 | 1,9 | 3,91 | 1,1 | 38,7 | 112 | 261 | 36,1 | 0 | 91,1 | 29 | 89,7 | 5 | 62 | 8 |
| aggiratore | sceglie_il_piu_forte | 41,8 | 55 | 3,2 | 3,68 | 3,5 | 31,3 | 89 | 146 | 11,1 | 0 | 90,9 | 24 | 88,1 | 3 | 35 | 8 |
| aggiratore | sempre_lo_stesso_fronte | 47,9 | 48,3 | 3,8 | 3,97 | 1,7 | 38 | 102 | 261 | 45,2 | 0 | 91,7 | 27 | 92,4 | 5 | 59 | 7 |

### chi_resta_in_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuno | 63,8 | 22,5 | 13,8 | 3,82 | 2,7 | 46,4 | 106,5 | 261 | 76,5 | 0 | 63,5 | 55 | 90,7 | 5 | 89 | 7 |
| metodico | non_armata | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | riserva | 56,5 | 22,6 | 20,9 | 3,49 | 0,1 | 42,9 | 102 | 261 | 85,4 | 0 | 40,5 | 53 | 93,7 | 5 | 77 | 8 |
| diretto | nessuno | 42,7 | 57,2 | 0,1 | 3,17 | 0 | 48,1 | 125 | 261 | 37,6 | 0 | 79,3 | 26 | 87 | 5 | 53 | 7 |
| diretto | non_armata | 47,1 | 52,9 | 0 | 3,43 | 0,1 | 49,3 | 120,5 | 261 | 41,1 | 0 | 75,5 | 26 | 83,8 | 5 | 65 | 7 |
| diretto | riserva | 41,8 | 58,1 | 0,1 | 3,17 | 0,2 | 46,8 | 128 | 128,5 | 38,8 | 0 | 74,1 | 26 | 83,8 | 4 | 49 | 8 |

### che_cosa_reclutare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tutte | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | leggere | 62,6 | 24,9 | 12,5 | 4,59 | 1,5 | 36,3 | 102,5 | 261 | 78,3 | 0 | 58,7 | 54 | 87,8 | 5 | 89 | 7 |
| metodico | pesanti | 71,1 | 20,9 | 8 | 3,51 | 7,1 | 51,6 | 84 | 261 | 71,4 | 0 | 59,2 | 44 | 90,7 | 5 | 97 | 6 |
| metodico | cavalleria | 36,1 | 59,2 | 4,7 | 2,73 | 11 | 28,7 | 39 | 183 | 82,7 | 0 | 33,1 | 23,5 | 45,6 | 1 | 6 | 7,5 |
| metodico | nessuna | 21,5 | 76,5 | 2 | 0,77 | 83,1 | 32,2 | 3 | 243 | 37,1 | 0 | 10,8 | 15 | 11,4 | 0 | 0 | – |
| diretto | tutte | 42,7 | 57,2 | 0,1 | 3,17 | 0 | 48,1 | 125 | 261 | 37,6 | 0 | 79,3 | 26 | 87 | 5 | 53 | 7 |
| diretto | leggere | 19,6 | 79,9 | 0,5 | 3,7 | 0 | 22,6 | 73 | 112 | 35,9 | 0 | 68,9 | 25 | 48,8 | 2 | 3 | 8 |
| diretto | pesanti | 54,4 | 45,6 | 0 | 3,2 | 0,4 | 57,1 | 135,5 | 261 | 37,3 | 0 | 72,2 | 28 | 84 | 5 | 91 | 6 |
| diretto | cavalleria | 19,5 | 80,5 | 0 | 2,4 | 14,1 | 20,5 | 38,5 | 170 | 35,5 | 0 | 48 | 18 | 15,3 | 1 | 0 | – |
| diretto | nessuna | 12,4 | 87,6 | 0 | 0,47 | 89,8 | 31,3 | 0 | 259 | 21,6 | 0 | 10 | 16 | 0 | 0 | 0 | – |

### quando_spendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | subito | 70,1 | 20,3 | 9,6 | 3,86 | 1,1 | 48,1 | 107 | 261 | 72,7 | 0 | 66,7 | 47 | 94,3 | 5 | 98 | 6 |
| metodico | distribuito | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | tardi | 67,7 | 27 | 5,3 | 3,69 | 8,8 | 43,5 | 114,5 | 261 | 75,2 | 0 | 53,4 | 44 | 82,6 | 5 | 92 | 7 |

### addestrare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | addestra | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | non_addestra | 69,5 | 21,3 | 9,1 | 4,03 | 0,8 | 46,5 | 123 | 261 | 72,8 | 0 | 66,4 | 49 | 92,2 | 5 | 99 | 6 |

### come_muoversi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | dritta | 66,3 | 25 | 8,7 | 4,03 | 1,9 | 42,9 | 110,5 | 261 | 78,4 | 0 | 56,2 | 44 | 93,2 | 5 | 96 | 7 |
| metodico | aggira | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | difende | 33,2 | 4,9 | 61,8 | 0,62 | 38,3 | 87,1 | 107 | 189 | 79,1 | 0 | 61,7 | 90 | – | 0 | 0 | – |

### entrare_o_attendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | entra | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | attende | 19,6 | 36,5 | 44 | 2,73 | 3,8 | 43,2 | 103,5 | 138 | 85 | 0 | 42,7 | 90 | 39,2 | 1 | 0 | – |
| diretto | entra | 42,7 | 57,2 | 0,1 | 3,17 | 0 | 48,1 | 125 | 261 | 37,6 | 0 | 79,3 | 26 | 87 | 5 | 53 | 7 |
| diretto | attende | 3,2 | 96 | 0,8 | 2,83 | 0 | 17,4 | 53 | 176 | 38,2 | 0 | 59,1 | 41 | 57,1 | 0 | 0 | – |

### guardia_al_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 72,5 | 26 | 1,5 | 4,47 | 1,2 | 42,4 | 104 | 261 | 73,5 | 0 | 66,2 | 38 | 96,4 | 5 | 97 | 6 |
| metodico | una | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | due | 49,9 | 16,9 | 33,3 | 3,37 | 0,8 | 48,7 | 102 | 261 | 85,4 | 0 | 41,8 | 88,5 | 86,3 | 5 | 65 | 8 |
| diretto | nessuna | 42,7 | 57,2 | 0,1 | 3,17 | 0 | 48,1 | 125 | 261 | 37,6 | 0 | 79,3 | 26 | 87 | 5 | 53 | 7 |
| diretto | una | 42,8 | 57,2 | 0,1 | 3,16 | 0,3 | 49 | 130,5 | 261 | 38,8 | 0 | 80,3 | 26 | 87,9 | 5 | 52 | 7,5 |
| diretto | due | 42,7 | 57,2 | 0,1 | 3,16 | 0,3 | 49,1 | 132 | 261 | 38,8 | 0 | 80,1 | 26 | 87,9 | 5 | 52 | 7,5 |

### riprendere_il_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | torna | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | non_torna | 65,6 | 24,4 | 10 | 3,97 | 1,4 | 45,3 | 114 | 261 | 76,6 | 0 | 62,4 | 49 | 93,1 | 5 | 94 | 7 |
| diretto | torna | 43,4 | 56,6 | 0,1 | 3,12 | 0,1 | 47,4 | 128 | 261 | 37,6 | 0 | 79 | 26 | 88,9 | 5 | 51 | 7 |
| diretto | non_torna | 42,7 | 57,2 | 0,1 | 3,17 | 0 | 48,1 | 125 | 261 | 37,6 | 0 | 79,3 | 26 | 87 | 5 | 53 | 7 |

### quanti_gruppi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_riunisce | 69,7 | 23 | 7,3 | 4,51 | 1 | 40,2 | 108 | 261 | 72,5 | 0 | 65,2 | 46 | 94,6 | 5 | 97 | 7 |
| metodico | uno | 63,6 | 36 | 0,4 | 2,95 | 1,2 | 62,5 | 109 | 261 | 77 | 0 | 60,9 | 40 | 80,8 | 5 | 99 | 6 |
| metodico | due | 56,3 | 30,1 | 13,6 | 3,07 | 0,9 | 52,3 | 106 | 261 | 85,7 | 0 | 41,2 | 44 | 89,4 | 5 | 87 | 8 |
| metodico | tre | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| diretto | non_riunisce | 50,5 | 49,5 | 0,1 | 4,78 | 0 | 35 | 111,5 | 261 | 39,6 | 0 | 71,9 | 31 | 84,9 | 5 | 91 | 8 |
| diretto | uno | 42,7 | 57,2 | 0,1 | 3,17 | 0 | 48,1 | 125 | 261 | 37,6 | 0 | 79,3 | 26 | 87 | 5 | 53 | 7 |
| diretto | due | 46,1 | 53,9 | 0 | 4,33 | 0 | 34,1 | 112 | 261 | 34,7 | 0 | 70,2 | 28 | 80,1 | 5 | 81 | 8 |
| diretto | tre | 50,3 | 49,6 | 0,1 | 4,77 | 0 | 35,1 | 111 | 261 | 40 | 0 | 71,6 | 30,5 | 84,9 | 5 | 90 | 8 |

### ritirarsi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | a_meta_delle_forze | 58,7 | 7,2 | 6 | 3,56 | 0,4 | 45,8 | 106,5 | 261 | 80,8 | 0 | 57 | 38 | 87,2 | 5 | 81 | 8 |
| metodico | a_tre_quarti | 52,3 | 3,1 | 2,2 | 3,11 | 0,4 | 49,6 | 122 | 261 | 81,5 | 0 | 60,6 | 35 | 78,4 | 5 | 79 | 8 |

### riordinare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | riordina | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | non_riordina | 59,6 | 27,3 | 13,1 | 3,87 | 2,1 | 38,9 | 100,5 | 261 | 79,3 | 0 | 56 | 47 | 86,2 | 5 | 77 | 8 |

### resa_in_battaglia

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | di_serie | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | mai | 67 | 25,9 | 7,2 | 3,15 | 0,7 | 61,3 | 109 | 261 | 81,6 | 0 | 49,4 | 37 | 92,1 | 5 | 97 | 7 |
| metodico | a_un_quarto_delle_perdite | 60,9 | 25,7 | 13,5 | 5,04 | 5,4 | 27,6 | 106 | 261 | 73,6 | 0 | 65,7 | 50 | 88,8 | 5 | 80 | 8 |
| diretto | di_serie | 42,7 | 57,2 | 0,1 | 3,17 | 0 | 48,1 | 125 | 261 | 37,6 | 0 | 79,3 | 26 | 87 | 5 | 53 | 7 |
| diretto | mai | 52,3 | 47,7 | 0 | 2,5 | 0,4 | 69,8 | 117,5 | 261 | 37 | 0 | 67,1 | 26 | 89,4 | 5 | 87 | 8 |
| diretto | a_un_quarto_delle_perdite | 35,1 | 64,9 | 0,1 | 4,27 | 0,1 | 26,4 | 100,5 | 123 | 39,4 | 0 | 66,1 | 25 | 69,6 | 3 | 31 | 9 |

### come_combattere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tattico | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | manovriero | 66,9 | 20,7 | 12,4 | 4,15 | 1,8 | 41,5 | 112 | 261 | 74,9 | 0 | 63,4 | 49 | 91,9 | 5 | 93 | 7 |

### secondo_fronte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 75 | 15,7 | 9,2 | 3,39 | 2,3 | 45,1 | 108,5 | 261 | 79,7 | 0 | 40,2 | 37 | 92,2 | 5 | 95 | 7 |
| metodico | insieme | 49,8 | 42,4 | 7,8 | 3,67 | 0,7 | 39,6 | 110 | 261 | 75,8 | 0 | 91 | 32 | 88,3 | 5 | 67 | 8 |
| metodico | dopo_comunque | 50,5 | 41,4 | 8,1 | 4,37 | 4,5 | 40,6 | 110 | 261 | 81,6 | 0 | 74,3 | 55 | 87,4 | 5 | 92 | 7 |
| metodico | dopo_se_alla_pari | 63,8 | 26,8 | 9,5 | 4,14 | 2 | 44,3 | 111,5 | 261 | 77 | 0 | 63,6 | 51 | 92,3 | 5 | 96 | 7 |
| metodico | dopo_se_in_forze | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | dopo_se_al_doppio | 66,1 | 23,8 | 10,1 | 3,88 | 2 | 45,4 | 114 | 261 | 77,3 | 0 | 60,3 | 47 | 93,5 | 5 | 92 | 7 |
| diretto | mai | 55,4 | 42,7 | 1,8 | 2,51 | 1,1 | 50,5 | 117 | 108,5 | 35,4 | 0 | 43,3 | 20 | 82,2 | 3 | 31 | 8 |
| diretto | insieme | 46,9 | 52,7 | 0,5 | 3,23 | 0,1 | 46,8 | 129 | 261 | 38,9 | 0 | 92,1 | 21 | 88,1 | 5 | 52 | 9 |
| diretto | dopo_comunque | 42,7 | 57,2 | 0,1 | 3,17 | 0 | 48,1 | 125 | 261 | 37,6 | 0 | 79,3 | 26 | 87 | 5 | 53 | 7 |
| diretto | dopo_se_alla_pari | 52,3 | 45,9 | 1,7 | 3,01 | 0,3 | 50,3 | 122 | 261 | 38,7 | 0 | 60,7 | 26 | 89 | 5 | 57 | 8 |
| diretto | dopo_se_in_forze | 53,5 | 44,9 | 1,7 | 2,88 | 0,6 | 51,9 | 123 | 261 | 39,5 | 0 | 59,4 | 26 | 89 | 5 | 56 | 8 |
| diretto | dopo_se_al_doppio | 54,5 | 43,8 | 1,7 | 2,84 | 0,3 | 52,8 | 124 | 261 | 38,9 | 0 | 58,9 | 26 | 88,1 | 5 | 57 | 8 |

### difesa_di_un_territorio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | con_tutto | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | con_la_riserva | 56,3 | 38,7 | 5 | 3,57 | 1,2 | 42,8 | 99,5 | 261 | 83,7 | 0 | 51,2 | 28 | 0 | 5 | 99 | 6 |
| metodico | non_difende | 56,3 | 38,7 | 5 | 3,57 | 1,2 | 42,8 | 99,5 | 261 | 83,7 | 0 | 51,2 | 28 | 0 | 5 | 99 | 6 |
| diretto | con_tutto | 42,7 | 57,2 | 0,1 | 3,17 | 0 | 48,1 | 125 | 261 | 37,6 | 0 | 79,3 | 26 | 87 | 5 | 53 | 7 |
| diretto | con_la_riserva | 35,8 | 64 | 0,2 | 3,38 | 0 | 41,9 | 106 | 261 | 44,1 | 0 | 74,4 | 25 | 0 | 5 | 81 | 8 |
| diretto | non_difende | 35,8 | 64 | 0,2 | 3,38 | 0 | 41,9 | 106 | 261 | 44,1 | 0 | 74,4 | 25 | 0 | 5 | 81 | 8 |

### chiamata_dalla_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| prudente | mai | 48 | 34,6 | 7,9 | 2,47 | 4,5 | 42,9 | 135 | 187,5 | 90,7 | 0 | 35,5 | 24 | 52 | 3 | 45 | 9 |
| prudente | subito | 45,2 | 35,1 | 9,3 | 2,32 | 7,4 | 42,9 | 134,5 | 206,5 | 91 | 0 | 30 | 24 | 32,3 | 3 | 45 | 9 |
| prudente | dopo_una_sconfitta | 49,2 | 28,5 | 4,8 | 2,85 | 3,9 | 35,6 | 133,5 | 261 | 87,6 | 0 | 34,8 | 23 | 44,8 | 5 | 57 | 8 |

### difficolta

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | facile | 71,7 | 20,4 | 7,9 | 3,59 | 1,3 | 42,6 | 106 | 225 | 81,6 | 0 | 36,3 | 31 | 94 | 5 | 100 | 5 |
| metodico | media | 66 | 24 | 10 | 3,97 | 1,2 | 44,8 | 110,5 | 261 | 75,9 | 0 | 62,3 | 48 | 92,6 | 5 | 93,3 | 7 |
| metodico | difficile | 58,3 | 31,4 | 10,3 | 4,16 | 3,7 | 39,5 | 94 | 269 | 73,5 | 0 | 71,3 | 53 | 85,2 | 5 | 57,7 | 8 |
| diretto | facile | 52,9 | 47,1 | 0 | 3,07 | 0,6 | 43,2 | 121 | 225 | 53,7 | 0 | 58,4 | 26 | 98,3 | 5 | 100 | 6 |
| diretto | media | 43,9 | 56,1 | 0 | 3,24 | 0,2 | 48,5 | 121 | 261 | 38,8 | 0 | 77,9 | 27 | 84,9 | 5 | 57,7 | 7 |
| diretto | difficile | 30,4 | 69,5 | 0,1 | 3,18 | 0,1 | 32,4 | 72 | 180,5 | 36,5 | 0 | 63,1 | 24 | 52,3 | 1 | 5,7 | 9 |
| manovriero | facile | 74,3 | 17,4 | 8,3 | 2,54 | 3 | 56,3 | 98,5 | 225 | 82,7 | 0 | 25,5 | 27 | 98 | 5 | 100 | 5 |
| manovriero | media | 69,2 | 21,6 | 9,2 | 3,09 | 1,5 | 62,3 | 105,5 | 261 | 79,8 | 0 | 53,7 | 40 | 94,5 | 5 | 98,3 | 7 |
| manovriero | difficile | 61,2 | 31,1 | 7,8 | 3,3 | 3,9 | 59,1 | 98 | 269 | 76,3 | 0 | 65,2 | 42 | 86,9 | 5 | 67,3 | 8 |
| principiante | facile | 68,2 | 30,3 | 1,5 | 4,92 | 2,2 | 21,8 | 104 | 225 | 46,2 | 0 | 25,3 | 31 | 74,4 | 5 | 88 | 7 |
| principiante | media | 50,1 | 47,6 | 2,3 | 5,28 | 2 | 19,8 | 79 | 188 | 36,3 | 0 | 48,8 | 37 | 63,4 | 3 | 40,7 | 8 |
| principiante | difficile | 32,9 | 65,7 | 1,4 | 5,13 | 2,1 | 13,9 | 43 | 265,5 | 31,1 | 0 | 58,4 | 38 | 50,5 | 0 | 5 | 7 |
| distratto | facile | 68,9 | 23,3 | 7,8 | 3,48 | 2,9 | 39,7 | 103 | 225 | 74,6 | 0 | 35,1 | 39 | 83,2 | 5 | 99,7 | 6 |
| distratto | media | 61,3 | 31 | 7,7 | 3,89 | 4,8 | 41,2 | 103 | 261 | 69,6 | 0 | 55,7 | 50 | 76,5 | 5 | 86,3 | 8 |
| distratto | difficile | 50,4 | 42,1 | 7,6 | 3,95 | 6,3 | 34,1 | 78 | 252 | 65,3 | 0 | 63,8 | 52 | 69,1 | 3 | 38 | 8 |

### guardia_in_difesa

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 68 | 22,9 | 9 | 4,19 | 1,1 | 44,5 | 106 | 261 | 75,4 | 0 | 62,7 | 48 | 96,2 | 5 | 95 | 7 |
| metodico | una | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | due | 65,4 | 25 | 9,5 | 4,02 | 2,1 | 45,2 | 107,5 | 261 | 75,8 | 0 | 62 | 48 | 86,1 | 5 | 93 | 7 |
| principiante | nessuna | 52,6 | 45,4 | 2 | 5,35 | 1,9 | 20,4 | 82 | 172 | 32,8 | 0 | 48,3 | 36 | 67,3 | 4 | 40 | 8,5 |
| principiante | una | 47,2 | 50,6 | 2,2 | 5,07 | 2,8 | 19,1 | 82,5 | 194,5 | 34 | 0 | 45,3 | 35 | 47,6 | 3 | 45 | 8 |
| principiante | due | 44,4 | 53,6 | 2 | 5,2 | 2 | 18 | 76 | 180,5 | 30,6 | 0 | 43,3 | 35 | 42,2 | 3 | 34 | 8 |

### con_le_reclute

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | apre | 65,4 | 24,5 | 10,1 | 3,98 | 0,7 | 45,3 | 114 | 261 | 77,3 | 0 | 61,2 | 48 | 93,5 | 5 | 94 | 7 |
| metodico | in_forze | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | attende | 70,3 | 21,3 | 8,3 | 3,88 | 12,2 | 45,9 | 114,5 | 261 | 67,8 | 0 | 64,5 | 48 | 94,5 | 5 | 96 | 7 |
| diretto | apre | 42,7 | 57,2 | 0,1 | 3,17 | 0 | 48,1 | 125 | 261 | 37,6 | 0 | 79,3 | 26 | 87 | 5 | 53 | 7 |
| diretto | in_forze | 48,4 | 47,9 | 3,7 | 3,07 | 15,8 | 46,9 | 110 | 261 | 42,5 | 0 | 65,5 | 29 | 81,6 | 5 | 63 | 8 |
| diretto | attende | 50,1 | 45,5 | 4,4 | 3,01 | 18,8 | 47,2 | 110 | 261 | 39,7 | 0 | 63,3 | 29 | 81,1 | 5 | 60 | 8 |

### senza_viveri

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | raccoglie | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | prosegue | 67,5 | 24,8 | 7,7 | 3,95 | 1,7 | 43,3 | 106 | 261 | 76,3 | 0 | 60,1 | 47 | 90,2 | 5 | 94 | 7 |
| attendista | raccoglie | 8,1 | 88,4 | 3,5 | 2,74 | 9,6 | 19,5 | 62 | 181 | 28,4 | 0 | 47,8 | 44 | 35,8 | 0 | 0 | – |
| attendista | prosegue | 5,9 | 90,6 | 3,5 | 2,71 | 11 | 16,7 | 59 | 193 | 33 | 0 | 41,5 | 43 | 16,2 | 0 | 0 | – |

### come_si_difende

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | va_al_campo | 65,5 | 24,2 | 10,3 | 3,96 | 1,4 | 45,3 | 114 | 261 | 77 | 0 | 61,6 | 48 | 93,2 | 5 | 94 | 7 |
| metodico | resta | 59,5 | 32,5 | 8 | 3,86 | 0,9 | 44,8 | 110 | 261 | 80 | 0 | 54,3 | 46 | 47,5 | 5 | 89 | 7 |
| principiante | va_al_campo | 54,7 | 43,2 | 2,1 | 5,31 | 1,2 | 20,6 | 83,5 | 196,5 | 34,6 | 0 | 46,3 | 38 | 66,4 | 4 | 48 | 8 |
| principiante | resta | 39,3 | 57,1 | 3,6 | 4,94 | 1,6 | 16,8 | 75,5 | 174 | 31,8 | 0 | 44 | 36 | 26,8 | 2 | 34 | 8 |

### scorte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_ne_compra | 66 | 24 | 10 | 3,97 | 1,2 | 44,8 | 110,5 | 261 | 75,9 | 0 | 62,3 | 48 | 92,6 | 5 | 93,3 | 7 |
| metodico | le_compra | 65,5 | 24,8 | 9,7 | 3,97 | 2,1 | 44,7 | 107 | 261 | 77 | 0 | 60,3 | 48 | 91,3 | 5 | 92,7 | 7 |
| attendista | non_ne_compra | 7,8 | 88,6 | 3,6 | 2,88 | 3,4 | 19,1 | 59 | 179 | 28,7 | 0 | 46,6 | 42 | 28,3 | 0 | 0 | – |
| attendista | le_compra | 7,7 | 88,5 | 3,8 | 2,7 | 9,7 | 19,3 | 62 | 180 | 30,2 | 0 | 46,1 | 44 | 30,4 | 0 | 0 | – |
| aggiratore | non_ne_compra | 54 | 41,3 | 4,7 | 3,8 | 0,4 | 40,6 | 117,5 | 261 | 72,6 | 0 | 93,1 | 30 | 92,9 | 5 | 74,7 | 8 |
| aggiratore | le_compra | 52,3 | 43,6 | 4,1 | 3,73 | 0,3 | 39,7 | 116 | 261 | 73,8 | 0 | 93,2 | 28 | 91,6 | 5 | 67 | 8 |
| prudente | non_ne_compra | 47,2 | 29,8 | 2,8 | 2,84 | 5,1 | 35,3 | 137 | 197,5 | 89,5 | 0 | 35,6 | 22 | 40,2 | 4 | 47,7 | 9 |
| prudente | le_compra | 49 | 28,7 | 4,9 | 2,84 | 3,6 | 36,6 | 135 | 261 | 87,7 | 0 | 35,6 | 23 | 43,6 | 5 | 52 | 8 |
| manovriero | non_ne_compra | 68,7 | 22,7 | 8,6 | 3,11 | 0,6 | 63,1 | 106 | 261 | 79,1 | 0 | 53,4 | 38 | 95 | 5 | 93 | 7 |
| manovriero | le_compra | 69,2 | 21,6 | 9,2 | 3,09 | 1,5 | 62,3 | 105,5 | 261 | 79,8 | 0 | 53,7 | 40 | 94,5 | 5 | 98,3 | 7 |
| principiante | non_ne_compra | 50,1 | 47,6 | 2,3 | 5,28 | 2 | 19,8 | 79 | 188 | 36,3 | 0 | 48,8 | 37 | 63,4 | 3 | 40,7 | 8 |
| principiante | le_compra | 53,2 | 45,1 | 1,6 | 5,43 | 1,2 | 21,1 | 84 | 197,5 | 38,6 | 0 | 48,1 | 37 | 65,3 | 4 | 48,7 | 8 |

### marcia_forzata

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 65,9 | 24,5 | 9,7 | 3,97 | 1,3 | 44,5 | 111 | 261 | 75,9 | 0 | 62,1 | 48 | 92,3 | 5 | 93,5 | 7 |
| metodico | per_riprendere | 65,9 | 24,5 | 9,7 | 3,97 | 1,3 | 44,5 | 111 | 261 | 75,9 | 0 | 62,1 | 48 | 92,3 | 5 | 93,5 | 7 |
| metodico | sempre | 61,2 | 28,9 | 9,9 | 3,93 | 2,5 | 40 | 109 | 261 | 79,9 | 0 | 51,7 | 40 | 91 | 5 | 83,5 | 8 |
| aggiratore | mai | 52,4 | 43,5 | 4 | 3,76 | 0,3 | 40,1 | 116,5 | 261 | 73,9 | 0 | 92,8 | 29 | 92,5 | 5 | 66,5 | 8 |
| aggiratore | per_riprendere | 52,4 | 43,5 | 4 | 3,76 | 0,3 | 40 | 116 | 261 | 73,9 | 0 | 92,8 | 29 | 92,5 | 5 | 66,5 | 8 |
| aggiratore | sempre | 53,6 | 38,1 | 8,2 | 3,65 | 1,6 | 37,4 | 115 | 261 | 72,9 | 0 | 90,7 | 28 | 98,2 | 5 | 62 | 8 |
| manovriero | mai | 68,7 | 22,2 | 9,1 | 3,09 | 1,4 | 62,7 | 108 | 261 | 80,2 | 0 | 53,5 | 39 | 94,4 | 5 | 98,5 | 7 |
| manovriero | per_riprendere | 68,7 | 22,2 | 9,1 | 3,1 | 1,4 | 62,7 | 108 | 261 | 80,2 | 0 | 53,5 | 39 | 94,6 | 5 | 98,5 | 7 |
| manovriero | sempre | 71,7 | 21,5 | 6,8 | 3,22 | 2,2 | 61,7 | 101,5 | 261 | 76,2 | 0 | 58,3 | 36 | 95,9 | 5 | 99,5 | 6 |
| principiante | mai | 50,8 | 47,2 | 2 | 5,31 | 2,1 | 20,1 | 79,5 | 187 | 35,2 | 0 | 48,9 | 37 | 64,5 | 3 | 40 | 8 |
| principiante | per_riprendere | 50,8 | 47,2 | 2 | 5,31 | 2,1 | 20,1 | 79,5 | 187 | 35,2 | 0 | 48,9 | 37 | 64,5 | 3 | 40 | 8 |
| principiante | sempre | 45,8 | 52,2 | 2,1 | 5,28 | 1,5 | 17,3 | 64,5 | 172,5 | 35,9 | 0 | 48,7 | 35 | 61,6 | 2 | 29 | 8 |

### acquisizioni

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 66,4 | 25,4 | 8,2 | 4,15 | 1,6 | 44,4 | 105 | 261 | 75,3 | 0 | 60,5 | 47 | 81,2 | 5 | 95 | 7 |
| metodico | tutte | 66,7 | 23,3 | 10 | 3,95 | 1,9 | 45,5 | 111,5 | 261 | 74,7 | 0 | 64,2 | 49 | 92,2 | 5 | 92,5 | 7 |
| metodico | tre | 65,9 | 24,5 | 9,7 | 3,97 | 1,3 | 44,5 | 111 | 261 | 75,9 | 0 | 62,1 | 48 | 92,3 | 5 | 93,5 | 7 |
| metodico | stazioni_e_staffette | 67,6 | 23,6 | 8,8 | 4,15 | 1,5 | 44,9 | 106 | 261 | 74,3 | 0 | 62,6 | 48 | 92,3 | 5 | 94,5 | 7 |
| metodico | corpo_permanente | 67 | 25,9 | 7,2 | 4,19 | 1,2 | 44,8 | 107 | 261 | 75,6 | 0 | 60,2 | 47 | 82,7 | 5 | 97 | 7 |
| metodico | ferro_ordinario | 66,2 | 26,1 | 7,7 | 4,14 | 1,4 | 44,6 | 108 | 261 | 76,5 | 0 | 58,5 | 46 | 80,9 | 5 | 96,5 | 7 |
| metodico | carico_animale | 66,6 | 25,1 | 8,3 | 4,16 | 1,2 | 44,5 | 104 | 261 | 75,8 | 0 | 60,3 | 48 | 82,9 | 5 | 96,5 | 7 |
| metodico | cavalleria_montata | 66,4 | 24,6 | 9 | 4,1 | 1 | 46,3 | 113 | 261 | 75,3 | 0 | 60,7 | 48 | 78,8 | 5 | 97,5 | 7 |
| principiante | nessuna | 50,8 | 47,2 | 2 | 5,31 | 2,1 | 20,1 | 79,5 | 187 | 35,2 | 0 | 48,9 | 37 | 64,5 | 3 | 40 | 8 |
| principiante | tutte | 52,2 | 46 | 1,8 | 5,36 | 1,9 | 20,7 | 84 | 171 | 36,1 | 0 | 50,9 | 38 | 74,4 | 3 | 38 | 8,5 |
| principiante | tre | 53,9 | 44,2 | 2 | 5,35 | 1,8 | 21,3 | 83 | 194,5 | 37,3 | 0 | 51,2 | 38 | 76,1 | 4 | 44,5 | 8 |
| principiante | stazioni_e_staffette | 52 | 46,1 | 1,9 | 5,32 | 2 | 20,2 | 83 | 183,5 | 35,7 | 0 | 51,4 | 38 | 73,6 | 3 | 40 | 8 |
| principiante | corpo_permanente | 50,7 | 47,2 | 2 | 5,31 | 2,1 | 20,1 | 78 | 187 | 35,3 | 0 | 48,8 | 37 | 64,7 | 3 | 40 | 8,5 |
| principiante | ferro_ordinario | 50,8 | 47,1 | 2 | 5,31 | 2,1 | 20,1 | 78,5 | 187,5 | 35,3 | 0 | 48,9 | 37 | 64,7 | 3 | 40,5 | 8 |
| principiante | carico_animale | 51,7 | 46,3 | 2 | 5,28 | 2 | 20,7 | 81 | 192 | 37,7 | 0 | 49,8 | 37 | 66 | 4 | 46 | 8 |
| principiante | cavalleria_montata | 50,8 | 47,1 | 2 | 5,31 | 2,1 | 20,1 | 78,5 | 187,5 | 35,3 | 0 | 48,9 | 37 | 64,7 | 3 | 40,5 | 8 |

### rinforzare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 65,9 | 24 | 10,1 | 3,96 | 1,9 | 44,7 | 109 | 261 | 75,8 | 0 | 62,6 | 48 | 92,3 | 5 | 93,3 | 7 |
| metodico | chi_resta | 65,8 | 24 | 10,2 | 3,95 | 1,8 | 44,9 | 109 | 261 | 75,9 | 0 | 62,3 | 48 | 92,3 | 5 | 92 | 7 |
| principiante | mai | 49,7 | 48,2 | 2 | 5,27 | 2,1 | 19,8 | 79 | 186 | 37,2 | 0 | 48,8 | 37 | 63,2 | 3 | 39,3 | 8 |
| principiante | chi_resta | 49,9 | 48,1 | 2 | 5,27 | 2,1 | 20 | 80 | 190 | 37,8 | 0 | 48,9 | 37 | 63,6 | 3 | 41,8 | 8 |
| difende_fermo | mai | 63,2 | 27,5 | 9,3 | 3,89 | 2,4 | 44 | 112 | 261 | 79,3 | 0 | 55 | 45 | 82,9 | 5 | 93,2 | 8 |
| difende_fermo | chi_resta | 63,4 | 27,3 | 9,3 | 3,91 | 2,4 | 43,9 | 110 | 261 | 79,2 | 0 | 55,3 | 46 | 84,8 | 5 | 92,3 | 7 |

### fortificare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 65,8 | 24 | 10,2 | 3,95 | 1,8 | 44,9 | 109 | 261 | 75,9 | 0 | 62,3 | 48 | 92,3 | 5 | 92 | 7 |
| metodico | una_per_inverno | 65 | 24,7 | 10,2 | 3,94 | 2,3 | 44 | 108 | 261 | 76,3 | 0 | 62,1 | 47 | 96,3 | 5 | 89,8 | 7 |
| prudente | mai | 48,7 | 28,4 | 5,2 | 2,85 | 3,4 | 36,2 | 133 | 261 | 87,5 | 0 | 35,1 | 23 | 42 | 5 | 52,3 | 8 |
| prudente | una_per_inverno | 49,3 | 26,6 | 4,8 | 3,13 | 1,8 | 35,1 | 128 | 182 | 87,1 | 0 | 38,3 | 23 | 50,1 | 4 | 44,8 | 9 |
| difende_fermo | mai | 60,6 | 31,4 | 8 | 3,77 | 1,5 | 45 | 111 | 261 | 79,9 | 0 | 53,8 | 45 | 51,3 | 5 | 89,8 | 7 |
| difende_fermo | una_per_inverno | 63,4 | 27,3 | 9,3 | 3,91 | 2,4 | 43,9 | 110 | 261 | 79,2 | 0 | 55,3 | 46 | 84,8 | 5 | 92,3 | 7 |

### presidiare_la_fortezza

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| difende_fermo | la_sola_guarnigione | 60,9 | 29,5 | 9,6 | 4,13 | 3,6 | 42,7 | 110 | 261 | 76,8 | 0 | 58,9 | 51 | 67,5 | 5 | 89 | 7 |
| difende_fermo | un_gruppo_dentro | 63,3 | 27,8 | 9 | 3,93 | 2,5 | 43,7 | 109,5 | 261 | 79 | 0 | 55,3 | 46 | 85,7 | 5 | 92,5 | 8 |

### assediare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | assalta | 66,1 | 24,5 | 9,4 | 4,01 | 1,5 | 44,4 | 110 | 261 | 75,4 | 0 | 63,2 | 46 | 92,5 | 5 | 93,5 | 7 |
| metodico | blocca | 65,9 | 24,5 | 9,7 | 3,97 | 1,3 | 44,5 | 111 | 261 | 75,9 | 0 | 62,1 | 48 | 92,3 | 5 | 93,5 | 7 |
| manovriero | assalta | 69,8 | 22,2 | 8,1 | 3,17 | 1,7 | 62,1 | 103 | 261 | 79,5 | 0 | 54,9 | 38 | 94,5 | 5 | 99 | 7 |
| manovriero | blocca | 68,7 | 22,2 | 9,1 | 3,09 | 1,4 | 62,7 | 108 | 261 | 80,2 | 0 | 53,5 | 39 | 94,4 | 5 | 98,5 | 7 |
| principiante | assalta | 50,8 | 47,2 | 2 | 5,31 | 2,1 | 20,1 | 79,5 | 187 | 35,2 | 0 | 48,9 | 37 | 64,5 | 3 | 40 | 8 |
| principiante | blocca | 50,5 | 47,5 | 2 | 5,16 | 2,2 | 19,7 | 83 | 187 | 35,1 | 0 | 48,7 | 38 | 64,9 | 3 | 40 | 8 |

### partita_lunga

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | media | 68,6 | 19,6 | 11,9 | 4,36 | 1,9 | 52,5 | 323,5 | 0 | 89,6 | 0 | 70,2 | 55 | 91,2 | 15 | 99 | 7 |
| metodico | facile | 71,2 | 19,2 | 9,6 | 4,14 | 2,1 | 47,6 | 297 | 0 | 92,8 | 0 | 47,2 | 43 | 90,6 | 15 | 100 | 6 |
| prudente | media | 35,6 | 37,7 | 18,1 | 2,37 | 20,8 | 40,6 | 657,5 | 326,5 | 96,4 | 0,6 | 37,3 | 34 | 47,3 | 7 | 98 | 10 |
| prudente | facile | 33,9 | 43 | 16,2 | 2,12 | 25,8 | 38,2 | 447,5 | 509,5 | 97,2 | 2,2 | 31,8 | 34 | 47,2 | 4 | 96 | 8 |
| manovriero | media | 73,1 | 17 | 9,9 | 3,62 | 1,5 | 70,1 | 253 | 0 | 90,3 | 0 | 64,6 | 47 | 93,2 | 15 | 100 | 7 |
| manovriero | facile | 75,4 | 14,5 | 10,1 | 3,06 | 3,6 | 64 | 258 | 0 | 92,9 | 0 | 41,7 | 37 | 93,4 | 15 | 100 | 5 |
| principiante | media | 41,3 | 53,3 | 5,3 | 6,04 | 2,7 | 16,3 | 167,5 | 266,5 | 43,6 | 0 | 48 | 38 | 65,3 | 8 | 71 | 10 |
| principiante | facile | 69,4 | 18,4 | 12,2 | 5,87 | 1,4 | 24,8 | 612 | 0 | 67 | 0 | 33,2 | 34 | 86,6 | 15 | 100 | 7 |
| difende_fermo | media | 64,9 | 24 | 11,1 | 4,54 | 2,7 | 51,5 | 292 | 0 | 90,9 | 0 | 63,4 | 53 | 75,2 | 15 | 99 | 7 |
| difende_fermo | facile | 72,8 | 17,9 | 9,3 | 4,04 | 2,1 | 47,2 | 285 | 0 | 92,8 | 0 | 45,3 | 44 | 83,9 | 15 | 100 | 6 |

### passaggio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | rinvia | 68,2 | 20,2 | 11,6 | 4,33 | 1,5 | 48,4 | 224,5 | 306 | 86,5 | 0 | 65 | 50 | 92,4 | 10 | 99,5 | 7 |
| metodico | passa | 71,5 | 17,8 | 10,6 | 4,28 | 1,7 | 51,5 | 241,5 | 304 | 83,5 | 0 | 67,9 | 50 | 92,7 | 10 | 100 | 7 |
| metodico | passa_e_si_ferma | 70,5 | 19,1 | 10,4 | 4,46 | 2,1 | 47,9 | 203,5 | 304 | 84,8 | 0 | 67,2 | 52 | 92,8 | 10 | 100 | 7 |
| principiante | rinvia | 45,6 | 50,3 | 4,1 | 6,08 | 2,2 | 17,7 | 150,5 | 306 | 41,4 | 0 | 50,5 | 39 | 73,4 | 8 | 74 | 10 |
| principiante | passa | 46,5 | 49,1 | 4,3 | 6,02 | 2,3 | 18,2 | 181,5 | 304 | 42,5 | 0 | 51,8 | 39 | 73,3 | 9 | 72,5 | 10 |
| principiante | passa_e_si_ferma | 45,6 | 50,3 | 4,1 | 6,08 | 2,2 | 17,7 | 150,5 | 304 | 41,4 | 0 | 50,5 | 39 | 73,4 | 8 | 74 | 10 |
| difende_fermo | rinvia | 61,3 | 25,8 | 13 | 4,37 | 2,8 | 48,8 | 201,5 | 306 | 88,5 | 0 | 57 | 48 | 72,4 | 10 | 99,5 | 8 |
| difende_fermo | passa | 65 | 24,1 | 10,9 | 4,35 | 2,2 | 52,9 | 268,5 | 304 | 84,8 | 0 | 60,1 | 48 | 73,1 | 10 | 99,5 | 8 |
| difende_fermo | passa_e_si_ferma | 62,2 | 25,7 | 12,1 | 4,49 | 2,6 | 49,2 | 210 | 304 | 87 | 0 | 60,4 | 50 | 71,8 | 10 | 99,5 | 8 |

### regno_lontano

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | macchine | 68,6 | 19,6 | 11,9 | 4,36 | 1,9 | 52,5 | 323,5 | 0 | 89,6 | 0 | 70,2 | 55 | 91,2 | 15 | 99 | 7 |
| metodico | tiratori | 72,1 | 17,6 | 10,3 | 4,64 | 2,3 | 51 | 297 | 0 | 88,7 | 0 | 70,4 | 56 | 89,8 | 15 | 100 | 7 |
| metodico | carico | 71,3 | 20,1 | 8,7 | 4,75 | 1,9 | 51,3 | 308,5 | 0 | 88,7 | 0 | 68,3 | 55 | 80,8 | 15 | 100 | 7 |
| metodico | staffette | 69,3 | 20,7 | 10 | 4,76 | 1 | 49,3 | 303 | 0 | 89,2 | 0 | 69,3 | 56 | 76,6 | 15 | 100 | 7 |
| metodico | uomini | 72 | 18,2 | 9,8 | 4,75 | 1,8 | 50,6 | 290 | 0 | 88,1 | 0 | 70,4 | 56 | 86,9 | 15 | 100 | 7 |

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
| difende_fermo | 0 | 0 | 0 | 0 |
| ordini_per_dodici_giornate | 0 | 0 | 0 | 0 |
| specchio | 0 | 0 | 0 | 0 |

