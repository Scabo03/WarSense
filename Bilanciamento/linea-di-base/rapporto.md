# Rapporto di bilanciamento

Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). Codice al commit `774db0e`, valori 0.24.0, modalità a sciami. Piano: 12 profili per 200 semi per 10 anni nel tronco, 26 bivi; 27900 corse in tutto. Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.

Una «campagna» è un fronte dell'anno che si è combattuto: quelli che il giocatore apre e quelli in cui difende un territorio preso. Le percentuali delle campagne sono sul loro numero; quelle delle battaglie sulle battaglie concluse. «Decise» sono le campagne finite per presa, per annientamento o perché l'avversario ha ritirato un contrattacco battuto; «richiamo» è la ritirata del giocatore. Le giornate di una campagna vanno da quella con cui il fronte si apre a quella in cui si conclude. Le forze sono in atomi delle formazioni armate, le unità sono le formazioni armate.

## Come finiscono le campagne, per profilo

| profilo | campagne | vinte % | perse % | inverno % | richiamo % | vinte per presa % | perse per presa % | giornate (mediana) | giornate delle decise | ferme |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 2500 | 64,8 | 24,6 | 10,6 | 0 | 36,1 | 8 | 21,5 | 20 | 0 |
| diretto | 3296 | 39,6 | 60,4 | 0 | 0 | 23 | 2,5 | 15 | 15 | 0 |
| attendista | 2042 | 4,5 | 79,9 | 15,7 | 0 | 0 | 38,9 | 29 | 26 | 0 |
| difensore | 2000 | 0 | 2 | 98 | 0 | 0 | 2 | 90 | 21 | 0 |
| aggiratore | 3153 | 59,1 | 33,2 | 7,7 | 0 | 31,8 | 5,2 | 19 | 18 | 0 |
| prudente | 2272 | 48,5 | 20,5 | 9,4 | 21,6 | 23,5 | 14,9 | 22 | 21 | 0 |
| manovriero | 2229 | 72,7 | 20,2 | 7,1 | 0 | 39,2 | 6,2 | 20 | 19 | 0 |
| principiante | 2559 | 50 | 45 | 5 | 0 | 24,4 | 26,3 | 26 | 25 | 0 |
| distratto | 2594 | 60,4 | 29,4 | 10,2 | 0 | 33,4 | 14,5 | 24 | 23 | 0 |
| difende_fermo | 2518 | 55,6 | 32,4 | 12 | 0 | 32,8 | 17,8 | 23 | 21 | 0 |
| ordini_per_dodici_giornate | 2012 | 2,4 | 13,9 | 83,7 | 0 | 0 | 13,9 | 90 | 34 | 0 |
| specchio | 2042 | 11,4 | 0 | 88,6 | 0 | 7,7 | 0 | 90 | 18 | 0 |

## Il mondo, per profilo

I fronti dell'anno sono quelli che il giocatore apre e quelli che l'avversario apre contro un territorio preso (il contrattacco). Le giornate di guerra sono le giornate dell'anno in cui almeno un fronte era aperto. Una corsa finisce quando il regno avversario è vinto: l'ultimo anno di una corsa è l'ultimo giocato.

| profilo | fronti per anno | anni con due fronti % | giornate di guerra (mediana) | fronti aperti dal giocatore | territorio preso % | presi senza difesa | contrattacchi ogni 100 anni | respinti % | senza difensori % | rapporto di forze nel contrattacco | chiamate ogni 100 fronti | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto (mediana) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1,7 | 60,1 | 46 | 1796 | 56,5 | 0 | 47,9 | 87,4 | 0 | 1,07 | 90,4 | 5 | 90,5 | 7 |
| diretto | 1,98 | 77,1 | 28 | 2847 | 34,1 | 0 | 27 | 74,6 | 0 | 0,79 | 25,6 | 5 | 77,5 | 8 |
| attendista | 1,02 | 2,1 | 30 | 2000 | 4 | 0 | 2,1 | 23,8 | 0 | 1,225 | 7,5 | 0 | 0 | – |
| difensore | 1 | 0 | 90 | 2000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| aggiratore | 1,94 | 94,2 | 36 | 2188 | 44,5 | 0 | 59,4 | 92,1 | 0 | 1,14 | 94 | 5 | 84 | 8 |
| prudente | 1,25 | 25,2 | 26 | 1815 | 51,5 | 0 | 25,2 | 36,5 | 22,8 | 0,12 | 51 | 5 | 58 | 8 |
| manovriero | 1,69 | 64,1 | 41 | 1573 | 63,3 | 0 | 49,6 | 95,3 | 0 | 1,26 | 93,4 | 5 | 98 | 7 |
| principiante | 1,44 | 43,8 | 39,5 | 1780 | 46,4 | 0 | 43,8 | 58,2 | 0 | 1,44 | 96,1 | 3 | 44,5 | 8 |
| distratto | 1,63 | 57,3 | 49 | 1877 | 54,8 | 0 | 45,2 | 76 | 0 | 1,03 | 88,6 | 5 | 84 | 8 |
| difende_fermo | 1,58 | 48,3 | 42 | 1920 | 62,7 | 0 | 37,5 | 41 | 0 | 1,3 | 81,5 | 5 | 81,5 | 8 |
| ordini_per_dodici_giornate | 1,01 | 0,6 | 90 | 1999 | 2,4 | 0 | 0,7 | 7,7 | 0 | 1,58 | 4,4 | 0 | 0 | – |
| specchio | 1,02 | 2,1 | 90 | 2000 | 9,6 | 0 | 2,1 | 100 | 0 | 1,52 | 9,7 | 1 | 0 | – |

## Le battaglie, per profilo

| profilo | battaglie per anno | anni senza battaglie % | vinte % | cercate dal giocatore % | cercate dall'avversario % | senza un colpo | senza un colpo % | non concluse | chiuse per stallo | giri (mediana) | perdite proprie | perdite avversarie |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 3,71 | 4,2 | 38 | 77,1 | 11,5 | 292 | 5,3 | 0 | 0 | 11 | 9,51 | 10,77 |
| diretto | 3,41 | 0,1 | 32,4 | 89,5 | 7,1 | 163 | 2,9 | 0 | 0 | 12 | 11,66 | 12,11 |
| attendista | 2,56 | 16,1 | 12,8 | 1,1 | 93,4 | 6 | 0,1 | 0 | 0 | 10 | 10,7 | 8,87 |
| difensore | 0,22 | 80 | 90,9 | 0 | 100 | 0 | 0 | 0 | 0 | 16 | 15,18 | 23,91 |
| aggiratore | 3,62 | 0,7 | 37,2 | 84 | 7 | 377 | 6,4 | 0 | 0 | 11 | 10,14 | 10,51 |
| prudente | 2,79 | 5,8 | 28,4 | 79,3 | 15,4 | 137 | 2,7 | 0 | 0 | 11 | 10,4 | 10,07 |
| manovriero | 3,11 | 3,6 | 58,4 | 79,8 | 8,4 | 189 | 4,6 | 0 | 0 | 13 | 11,78 | 13,28 |
| principiante | 5,35 | 1,9 | 14,5 | 73 | 20,9 | 246 | 2,6 | 0 | 0 | 9 | 7,28 | 6,59 |
| distratto | 3,59 | 4,1 | 34,8 | 73,9 | 16,2 | 285 | 5 | 0 | 0 | 11 | 9,35 | 10,49 |
| difende_fermo | 3,33 | 3,5 | 36,8 | 70,5 | 19,9 | 163 | 3,1 | 0 | 0 | 11 | 10,21 | 11,42 |
| ordini_per_dodici_giornate | 2,1 | 9,6 | 13,1 | 3,7 | 83,7 | 1 | 0 | 0 | 0 | 10 | 10,32 | 8,58 |
| specchio | 1,08 | 33,4 | 55,6 | 30,8 | 16,2 | 53 | 2,5 | 0 | 0 | 11 | 9,7 | 11,22 |

## I quartieri generali, per profilo

| profilo | aperture col QG avversario scoperto | prese senza battaglia | occupazioni del proprio QG ogni 100 campagne | di cui respinte % | giornate col proprio QG scoperto | giornate accanto al QG avversario | attese | attese % delle campagne | attese senza battaglia % | attese finite con l'inverno % | giornate fronte a fronte |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 0 | 5 | 9,6 | 3,3 | 15,3 | 2,39 | 3 | 0,1 | 33,3 | 100 | 6,2 |
| diretto | 0 | 0 | 3,5 | 0 | 14,11 | 1,59 | 0 | 0 | – | – | 3 |
| attendista | 0 | 0 | 40,1 | 0 | 38,19 | 20,57 | 538 | 26,3 | 3,7 | 34,4 | 18,95 |
| difensore | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | – | – | 0,78 |
| aggiratore | 0 | 7 | 7,1 | 1,3 | 20,23 | 1,73 | 0 | 0 | – | – | 4,68 |
| prudente | 0 | 8 | 16 | 4,1 | 18,88 | 2,92 | 0 | 0 | – | – | 4,89 |
| manovriero | 0 | 0 | 7,2 | 3,1 | 10,78 | 1,79 | 0 | 0 | – | – | 4,91 |
| principiante | 0 | 13 | 28,7 | 0 | 26,05 | 4,66 | 0 | 0 | – | – | 8,4 |
| distratto | 0 | 6 | 17,3 | 2,2 | 15,4 | 2,73 | 3 | 0,1 | 0 | 33,3 | 6,15 |
| difende_fermo | 0 | 3 | 19,1 | 4,2 | 12,89 | 2,1 | 3 | 0,1 | 33,3 | 100 | 6,44 |
| ordini_per_dodici_giornate | 0 | 0 | 13,9 | 0 | 68,48 | 27,24 | 512 | 25,4 | 27,1 | 99,6 | 44,07 |
| specchio | 0 | 0 | 0 | – | 0,08 | 0,38 | 0 | 0 | – | – | 8,4 |

Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale avversario, senza entrarvi, per almeno 30 chiusure di giornata. È «senza battaglia» se finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.

## Lo stratega avversario, per profilo

Che cosa decide chi presidia il quartier generale avversario in ogni giornata in cui un gruppo armato del giocatore gli sta accanto, in per cento di quelle giornate; quante marce avversarie disfano la precedente, e quante sono il secondo ritorno dello stesso gruppo in dodici giornate (l'andirivieni); e i contrattacchi in cui chi difende ha vinto almeno una battaglia: quanti restano aperti fino all'inverno, e quante giornate passano dall'ultima battaglia alla conclusione.

| profilo | giornate d'assedio | altre minacce % | casella sbarrata % | esce % | nessun presidio % | nessuno in vista % | presidio senza provviste % | troppo lontano % | tutti sazi % | marce avversarie | disfano la precedente % | andirivieni % | difese con una battaglia vinta | aperte fino all'inverno % | giornate dopo l'ultima battaglia |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 6911 | 0,6 | 0,1 | 3,1 | 4,2 | 7,8 | 0,6 | 0 | 83,5 | 17722 | 6,2 | 0 | 589 | 0 | 1,31 |
| diretto | 6517 | 0 | 0,2 | 1,8 | 1,1 | 0 | 0,4 | 0 | 96,5 | 12795 | 3,4 | 0 | 313 | 0 | 1,15 |
| attendista | 38491 | 0 | 0,6 | 10,4 | 13,9 | 0 | 0 | 1,1 | 73,9 | 23731 | 6,6 | 0,1 | 10 | 0 | 1 |
| difensore | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 88568 | 9,4 | 0 | 0 | – | – |
| aggiratore | 6700 | 0 | 0 | 1 | 2,9 | 0 | 0,1 | 0 | 95,9 | 17352 | 4,8 | 0 | 843 | 0 | 1,38 |
| prudente | 8433 | 0 | 1 | 6,8 | 3,6 | 0 | 2,4 | 0 | 86,3 | 17288 | 3,7 | 0 | 167 | 0 | 1,17 |
| manovriero | 3896 | 0 | 0 | 0,8 | 2,3 | 8,9 | 0 | 0 | 88 | 14420 | 4,8 | 0 | 625 | 0 | 1,25 |
| principiante | 14030 | 1,6 | 2,7 | 13,2 | 3,8 | 0 | 7,7 | 0 | 71 | 23238 | 3,6 | 0,1 | 425 | 0 | 1,49 |
| distratto | 7820 | 0,4 | 0,3 | 4,7 | 3,2 | 5,5 | 0,8 | 0 | 85 | 22298 | 5,5 | 0 | 524 | 0 | 1,3 |
| difende_fermo | 6090 | 0,8 | 0,2 | 3,3 | 1,9 | 7,9 | 0,7 | 0 | 85,3 | 19985 | 6,5 | 0 | 199 | 0,5 | 1,37 |
| ordini_per_dodici_giornate | 52924 | 37,5 | 1,1 | 4,6 | 11 | 0 | 0 | 0,2 | 45,6 | 23079 | 11,5 | 0,4 | 0 | – | – |
| specchio | 778 | 0 | 0,9 | 2,4 | 1,9 | 0 | 0 | 0 | 94,7 | 50069 | 10 | 0 | 42 | 0 | 1,4 |

## I due regni dopo l'ultimo anno, per profilo

| profilo | forze proprie al primo anno | dopo l'ultimo | unità | forze avversarie al primo anno | dopo l'ultimo | unità | rapporto di forze sul fronte | reclutato per anno | anni con scioglimenti % | sciolto per anno | anni con scioglimenti avversari % | sciolto per anno (avversario) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 | 118 | 11 | 190 | 0 | 0 | 0,67 | 35,69 | 0 | 0 | 0,3 | 0,12 |
| diretto | 68 | 111,5 | 10 | 190 | 0 | 0 | 0,35 | 37,03 | 0 | 0 | 0 | 0 |
| attendista | 68 | 76 | 14 | 190 | 210 | 10 | 0,31 | 22,76 | 0 | 0 | 0 | 0 |
| difensore | 68 | 212 | 3 | 190 | 238 | 6 | 1,415 | 16 | 0 | 0 | 0 | 0 |
| aggiratore | 68 | 119 | 10 | 190 | 0 | 0 | 0,68 | 35,57 | 0 | 0 | 0,1 | 0,01 |
| prudente | 68 | 134,5 | 7 | 190 | 0 | 0 | 1,08 | 31,94 | 0 | 0 | 0,4 | 0,09 |
| manovriero | 68 | 113 | 12 | 190 | 0 | 0 | 0,67 | 37,96 | 0 | 0 | 1,1 | 0,16 |
| principiante | 68 | 88,5 | 9 | 190 | 104 | 5 | 0,79 | 34,45 | 0 | 0 | 0 | 0 |
| distratto | 68 | 109,5 | 12 | 190 | 0 | 0 | 0,65 | 32,71 | 0 | 0 | 0,1 | 0,02 |
| difende_fermo | 68 | 120 | 12 | 190 | 0 | 0 | 0,725 | 33,86 | 0 | 0 | 0 | 0 |
| ordini_per_dodici_giornate | 68 | 94 | 13 | 190 | 213 | 9 | 0,88 | 20,5 | 0 | 0 | 0 | 0 |
| specchio | 68 | 152,5 | 10 | 190 | 196 | 5,5 | 1,3 | 17,23 | 0 | 0 | 1,1 | 0,09 |

Il rapporto di forze sul fronte è la mediana, sui fronti che il giocatore apre, degli atomi armati che vi manda — alla partenza e con le chiamate — divisi per quelli che il regno avversario vi ha e vi fa accorrere.

## La crescita delle forze, anno per anno

Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 / 190 | 40 / 138 | 51 / 133 | 59 / 125 | 69 / 113 | 80,5 / 98,5 | 89,5 / 86,5 | 94 / 83 | 98,5 / 88,5 | 106 / 77 |
| diretto | 68 / 190 | 37 / 141 | 38 / 135 | 44 / 130 | 51,5 / 117 | 63 / 111,5 | 71 / 101,5 | 78,5 / 85 | 89 / 75 | 87 / 87 |
| attendista | 68 / 190 | 33 / 166 | 37 / 170 | 43 / 175 | 48 / 181,5 | 52 / 185 | 59 / 188,5 | 62 / 195 | 67 / 203 | 73,5 / 206,5 |
| difensore | 68 / 190 | 82 / 202 | 102 / 208 | 122 / 220 | 136 / 226 | 150 / 226 | 164 / 232 | 176 / 232 | 188 / 238 | 200 / 238 |
| aggiratore | 68 / 190 | 52 / 157 | 55 / 158 | 65 / 145,5 | 72 / 133 | 80 / 117 | 90 / 102 | 93 / 110 | 99 / 103 | 107 / 92 |
| prudente | 68 / 190 | 67 / 169 | 68 / 167 | 81 / 158,5 | 90,5 / 150 | 96 / 140,5 | 102 / 127 | 107 / 117 | 113 / 115 | 110 / 134 |
| manovriero | 68 / 190 | 38 / 138 | 52,5 / 132 | 60 / 114 | 73 / 103 | 81 / 81 | 91 / 70 | 92,5 / 61,5 | 92 / 68 | 91 / 53 |
| principiante | 68 / 190 | 73,5 / 177 | 60 / 147 | 61 / 147 | 58 / 139 | 62 / 138 | 64 / 135 | 69 / 139 | 74 / 143 | 76,5 / 152 |
| distratto | 68 / 190 | 39,5 / 141 | 46 / 137 | 52 / 129 | 60 / 119 | 70 / 112 | 80 / 102 | 85 / 97 | 94 / 90 | 96 / 91 |
| difende_fermo | 68 / 190 | 40 / 138 | 47,5 / 133 | 53 / 124 | 60 / 119 | 73 / 117 | 84 / 104,5 | 98 / 91 | 102,5 / 79 | 104 / 91 |
| ordini_per_dodici_giornate | 68 / 190 | 66 / 191 | 83 / 199 | 87 / 199 | 89 / 199 | 90 / 195,5 | 89 / 198 | 92 / 203 | 93,5 / 209 | 92,5 / 210 |
| specchio | 68 / 190 | 64 / 180 | 73 / 185 | 86 / 189 | 91 / 193 | 96 / 198 | 105 / 199,5 | 115 / 199,5 | 130,5 / 199 | 143 / 197 |

Campagne vinte e perse, per cento, anno per anno.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 53,8 / 35,8 | 50,2 / 42,1 | 61,7 / 27 | 60 / 26,1 | 71,7 / 18 | 74,1 / 14,6 | 76,6 / 12,1 | 78,7 / 13,5 | 84,7 / 5,9 | 74,1 / 15,5 |
| diretto | 37,8 / 62,2 | 15 / 85 | 20,2 / 79,8 | 26,9 / 73,1 | 42,5 / 57,5 | 43,5 / 56,5 | 58,7 / 41,3 | 64,3 / 35,7 | 60,5 / 39,5 | 57,5 / 42,5 |
| attendista | 8,5 / 87,5 | 5 / 94 | 3,4 / 89,7 | 1 / 84,1 | 2,4 / 76,2 | 6,3 / 78,5 | 2,4 / 72,7 | 3,4 / 78,3 | 4,8 / 71 | 7,2 / 67,6 |
| difensore | 0 / 20 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| aggiratore | 22,8 / 77,2 | 47 / 44 | 60,2 / 27 | 64,2 / 21,3 | 60,3 / 26,7 | 64,3 / 27,6 | 74,3 / 21,3 | 76,3 / 21,9 | 78,5 / 20,3 | 81,7 / 17,4 |
| prudente | 32,5 / 1,5 | 47,5 / 9,9 | 52,5 / 18,1 | 54,5 / 23,4 | 50,4 / 23 | 43 / 25,3 | 48,8 / 23,6 | 54,5 / 20,2 | 52,3 / 27,9 | 44,9 / 31,2 |
| manovriero | 56,7 / 38,1 | 77,5 / 17,1 | 63,3 / 30,1 | 75,1 / 17,3 | 76,5 / 15,7 | 82,6 / 8,1 | 86,6 / 4,1 | 89,7 / 3,8 | 83,9 / 6,5 | 92,9 / 0 |
| principiante | 86 / 14 | 62,6 / 37,4 | 42,5 / 50,5 | 47,1 / 50,9 | 41,9 / 49,8 | 41,6 / 53,7 | 43,1 / 51,4 | 50,4 / 41,9 | 45 / 47,7 | 45,5 / 45 |
| distratto | 54,6 / 34,6 | 48,8 / 43,4 | 56,4 / 34,7 | 54 / 34,7 | 65,2 / 26,2 | 64,8 / 22,1 | 67,8 / 21,5 | 71,2 / 17,4 | 71,5 / 17,5 | 76,1 / 19,3 |
| difende_fermo | 53,8 / 35,8 | 38,7 / 53 | 44,8 / 45,2 | 41,8 / 44,2 | 54,3 / 32,7 | 62,9 / 23,5 | 68,3 / 17,9 | 72,2 / 15 | 67,6 / 17,9 | 71,7 / 16,3 |
| ordini_per_dodici_giornate | 0 / 27,5 | 0 / 29 | 0 / 10 | 5,5 / 9,5 | 6 / 9,5 | 2,5 / 13,9 | 4,5 / 8,4 | 2,5 / 9,4 | 1,5 / 9,9 | 1,5 / 11,8 |
| specchio | 6,5 / 0 | 6,1 / 0 | 4,3 / 0 | 13,9 / 0 | 15,1 / 0 | 11,4 / 0 | 20,4 / 0 | 18,5 / 0 | 10,3 / 0 | 7,9 / 0 |

## I fronti

### capitale

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 281 | 64,4 | 16 | 19,6 | 25 | 2,8 | 8,5 | 27,4 | 0,82 |
| diretto | 300 | 51,7 | 48,3 | 0 | 17 | 2,05 | 0 | 31,4 | 0,63 |
| attendista | 2 | 0 | 100 | 0 | 57 | 5 | 0 | 0 | 0,31 |
| aggiratore | 247 | 68 | 32 | 0 | 19 | 3,04 | 0 | 22,9 | 0,74 |
| prudente | 222 | 52,3 | 0 | 0 | 21 | 3,32 | 0 | 15,1 | 1,33 |
| manovriero | 285 | 68,8 | 11,9 | 19,3 | 26 | 2,16 | 3,2 | 51,5 | 0,83 |
| principiante | 150 | 59,3 | 40 | 0,7 | 33 | 6,23 | 0 | 5 | 1,045 |
| distratto | 285 | 58,9 | 21,8 | 19,3 | 33 | 2,89 | 5,3 | 24,6 | 0,84 |
| difende_fermo | 234 | 69,7 | 9,4 | 20,9 | 22 | 2,79 | 4,7 | 32,6 | 1,17 |

### guado

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 415 | 69,9 | 24,6 | 5,5 | 24 | 2,32 | 0,2 | 46,5 | 0,83 |
| diretto | 353 | 69,4 | 30,6 | 0 | 16 | 1,86 | 0,3 | 54,9 | 0,88 |
| attendista | 1091 | 3,8 | 88,5 | 7,7 | 25 | 2,08 | 26,4 | 18,8 | 0,33 |
| difensore | 1560 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,44 |
| aggiratore | 796 | 68,8 | 31,2 | 0 | 19 | 2 | 1,9 | 43 | 0,68 |
| prudente | 515 | 50,9 | 22,5 | 13,2 | 22 | 1,93 | 6,6 | 46,9 | 1 |
| manovriero | 329 | 82,1 | 15,2 | 2,7 | 19 | 2,19 | 0,3 | 62,7 | 0,97 |
| principiante | 599 | 57,8 | 40,7 | 1,5 | 22 | 2,83 | 5,8 | 25,8 | 0,85 |
| distratto | 497 | 66,8 | 26,8 | 6,4 | 23 | 2,01 | 0,8 | 44,4 | 0,755 |
| difende_fermo | 438 | 60,5 | 33,6 | 5,9 | 23 | 2,27 | 0 | 45,9 | 0,85 |
| ordini_per_dodici_giornate | 1113 | 4,3 | 9,6 | 86,1 | 90 | 2,09 | 5,9 | 16,9 | 0,945 |
| specchio | 989 | 0 | 0 | 100 | 90 | 1,08 | 25,9 | 49,8 | 1,22 |

### istmo

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 680 | 56,6 | 19,3 | 24,1 | 16 | 1,9 | 9,6 | 32,1 | 0,66 |
| diretto | 1122 | 26,6 | 73,4 | 0 | 11 | 1,7 | 0,1 | 18,1 | 0,29 |
| attendista | 463 | 3,2 | 49,5 | 47,3 | 51 | 3,11 | 4,3 | 3,3 | 0,32 |
| difensore | 40 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |
| aggiratore | 1018 | 37,8 | 38,3 | 23,9 | 14 | 1,44 | 23,7 | 26,7 | 0,62 |
| prudente | 546 | 39,6 | 10,1 | 20,1 | 18 | 2,55 | 9,5 | 13,9 | 0,94 |
| manovriero | 577 | 59,3 | 26,5 | 14,2 | 15 | 1,65 | 6,9 | 45,7 | 0,67 |
| principiante | 720 | 45,4 | 39,9 | 14,7 | 24 | 4,28 | 0,6 | 8,8 | 0,57 |
| distratto | 611 | 55,5 | 23,4 | 21,1 | 19 | 2,06 | 4,9 | 27,3 | 0,64 |
| difende_fermo | 794 | 48,1 | 30 | 21,9 | 16 | 1,73 | 7,1 | 30,1 | 0,68 |
| ordini_per_dodici_giornate | 475 | 0 | 0 | 100 | 90 | 1,95 | 16,8 | 7,4 | 0,7 |
| specchio | 400 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,84 |

### pianura_lunga

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 621 | 63,9 | 32,5 | 3,5 | 21 | 1,94 | 1,3 | 39,8 | 0,52 |
| diretto | 800 | 42,5 | 57,5 | 0 | 16 | 1,33 | 1 | 38 | 0,35 |
| attendista | 419 | 7,2 | 88,8 | 4,1 | 29 | 3,09 | 3,3 | 12,9 | 0,26 |
| difensore | 400 | 0 | 10 | 90 | 90 | 1,1 | 0 | 90,9 | 1,355 |
| aggiratore | 569 | 73,1 | 26,9 | 0 | 19 | 1,69 | 2,5 | 46,7 | 0,67 |
| prudente | 485 | 54,8 | 22,7 | 6,6 | 21 | 1,79 | 10,9 | 40,8 | 0,95 |
| manovriero | 492 | 85,4 | 12 | 2,6 | 20 | 1,54 | 0,4 | 70,8 | 0,58 |
| principiante | 579 | 49,9 | 48 | 2,1 | 27 | 3,45 | 6 | 17,3 | 0,9 |
| distratto | 637 | 60 | 33,3 | 6,8 | 24 | 2,03 | 3,1 | 39 | 0,56 |
| difende_fermo | 583 | 49,6 | 43,7 | 6,7 | 23 | 2,05 | 1,9 | 36,8 | 0,67 |
| ordini_per_dodici_giornate | 400 | 0 | 42 | 58 | 90 | 2,28 | 13,5 | 9,2 | 1,02 |
| specchio | 382 | 61 | 0 | 39 | 21 | 1,97 | 0 | 61,8 | 1,91 |

### selva

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 503 | 73 | 26,6 | 0,4 | 25 | 2,41 | 0,6 | 42,6 | 0,63 |
| diretto | 721 | 36,9 | 63,1 | 0 | 20 | 2 | 2,5 | 37,2 | 0,35 |
| attendista | 67 | 7,5 | 92,5 | 0 | 24 | 1,43 | 22,4 | 13,5 | 0,29 |
| aggiratore | 523 | 66 | 34 | 0 | 23 | 2,11 | 4 | 44,4 | 0,69 |
| prudente | 504 | 48 | 36,5 | 0,8 | 28 | 2,12 | 20,6 | 29,2 | 1,31 |
| manovriero | 546 | 71,8 | 28,2 | 0 | 23 | 1,95 | 0,5 | 62,1 | 0,57 |
| principiante | 511 | 44,6 | 55,2 | 0,2 | 30 | 3,56 | 5,9 | 15,3 | 0,855 |
| distratto | 564 | 61,3 | 37,8 | 0,9 | 26 | 2,35 | 2,1 | 36,7 | 0,62 |
| difende_fermo | 469 | 64,2 | 33 | 2,8 | 28 | 2,33 | 0 | 39,5 | 0,78 |
| ordini_per_dodici_giornate | 24 | 0 | 16,7 | 83,3 | 90 | 1,25 | 0 | 16,7 | 1,45 |
| specchio | 271 | 0 | 0 | 100 | 90 | 1,23 | 12,5 | 60,2 | 2,27 |

## Lo specchio: i fronti a forze pari

Le stesse forze alle due parti. DAI DUE CAPI: il giocatore attacca col profilo di chi attacca — un gruppo solo, dritto sul quartier generale avversario — e l'avversario difende col suo stratega e con l'ufficiale di quel fronte, una volta sulla mappa com'è e una sulla mappa capovolta, dove il giocatore parte dal capo che nel gioco è dell'avversario. Dice se una mappa è vinta o persa in partenza da uno dei due capi. A CONDOTTA PARI: alle due parti lo stratega dell'avversario; dice quanto pesa stare dalla parte del giocatore, tolte l'abilità, le forze e la mappa.

| mappa | misura | campagne | vince la parte del giocatore % | vince la parte dell'avversario % | inverno % | senza battaglie % | giornate (mediana) | battaglie vinte dalla parte del giocatore % |
|---|---|---|---|---|---|---|---|---|
| fronte_guado | dal proprio capo | 300 | 90 | 10 | 0 | 9,3 | 13 | 100 |
| fronte_guado | dal capo avversario | 300 | 70,7 | 29,3 | 0 | 9,7 | 13 | 99,4 |
| fronte_guado | a condotta pari | 300 | 17,7 | 1,7 | 80,7 | 36 | 90 | 60,5 |
| fronte_istmo | dal proprio capo | 300 | 100 | 0 | 0 | 0 | 10 | 99 |
| fronte_istmo | dal capo avversario | 300 | 100 | 0 | 0 | 0 | 10 | 98,7 |
| fronte_istmo | a condotta pari | 300 | 10,3 | 1,7 | 88 | 36,3 | 90 | 55,5 |
| fronte_pianura_lunga | dal proprio capo | 300 | 87,7 | 12,3 | 0 | 0,3 | 15 | 98,7 |
| fronte_pianura_lunga | dal capo avversario | 300 | 79 | 21 | 0 | 0,3 | 15 | 90,3 |
| fronte_pianura_lunga | a condotta pari | 300 | 16 | 5 | 79 | 36 | 90 | 60,8 |
| fronte_selva | dal proprio capo | 300 | 67,3 | 32,7 | 0 | 9,3 | 20 | 96,5 |
| fronte_selva | dal capo avversario | 300 | 35,3 | 64,7 | 0 | 35,7 | 18 | 98,4 |
| fronte_selva | a condotta pari | 300 | 15 | 0,3 | 84,7 | 36,3 | 90 | 63,7 |
| fronte_capitale | dal proprio capo | 300 | 100 | 0 | 0 | 0 | 15 | 99 |
| fronte_capitale | dal capo avversario | 300 | 100 | 0 | 0 | 0 | 15 | 99 |
| fronte_capitale | a condotta pari | 300 | 25 | 1 | 74 | 36 | 90 | 60 |

## Chi gioca: quanto ordina e che cosa sbaglia

| profilo | ordini per campagna | giornate con marce | giornate chiuse col comando | gruppi dimenticati | marce sbagliate | riunioni | richiami impediti | giornate senza provviste | gruppi rientrati in patria ogni 100 campagne |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 82,05 | 15,52 | 0 | 0 | 0 | 0,37 | 0 | 3,72 | 50,8 |
| diretto | 37,42 | 9,73 | 0 | 0 | 0 | 0,49 | 0 | 0,41 | 43,1 |
| attendista | 137,9 | 12,74 | 0 | 0 | 0 | 0,75 | 0 | 3,5 | 87 |
| difensore | 265,62 | 0 | 0 | 0 | 0 | 1,06 | 0 | 0,56 | 0 |
| aggiratore | 59,6 | 12,98 | 0 | 0 | 0 | 0,46 | 0 | 1,99 | 50,8 |
| prudente | 103,5 | 13,02 | 0 | 0 | 0 | 1,14 | 0,92 | 2,87 | 14,4 |
| manovriero | 67,53 | 15,23 | 0 | 0 | 0 | 0,26 | 0 | 1,71 | 10,2 |
| principiante | 84,19 | 16,76 | 11,99 | 14,9 | 1,24 | 0 | 0 | 6,26 | 63,9 |
| distratto | 77,07 | 17,23 | 9,19 | 10,49 | 0,96 | 0,36 | 0 | 4,04 | 57,7 |
| difende_fermo | 88,75 | 12,25 | 0 | 0 | 0 | 0,46 | 0 | 4,89 | 51,9 |
| ordini_per_dodici_giornate | 74,57 | 10,77 | 69 | 0 | 0 | 0 | 0 | 94,49 | 67,5 |
| specchio | 371,11 | 33,84 | 0 | 0 | 0 | 0 | 0 | 11,75 | 13,5 |

## Le notizie

Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.

| arrivo | notizie | contengono il vero % | ampiezza media | scarto medio dal vero | livello medio |
|---|---|---|---|---|---|
| 1 | 93549 | 84,5 | 15,08 | 6,35 | 1,23 |
| 2 | 93549 | 96,3 | 14,99 | 4,12 | 1,27 |
| 3 | 93549 | 99,3 | 11,21 | 3,28 | 2,23 |
| 4 | 93549 | 100 | 11,19 | 3,24 | 2,24 |
| 5 | 93549 | 100 | 7,61 | 1,38 | 3,19 |

Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.

| profilo | fronte davvero più debole % |
|---|---|
| metodico | 90,3 |
| diretto | 51,8 |
| attendista | 46 |
| difensore | 98 |
| aggiratore | 91,8 |
| prudente | 94,9 |
| manovriero | 92 |
| principiante | 48,7 |
| distratto | 82,6 |
| difende_fermo | 90,7 |
| ordini_per_dodici_giornate | 56,4 |
| specchio | 44,9 |

## I bivi

Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.

### fronte_del_terzo_anno

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | guado | 64,8 | 25,3 | 9,9 | 3,66 | 3 | 38 | 117,5 | 0 | 79,6 | 0 | 61,8 | 45 | 86,1 | 5 | 88 | 7 |
| metodico | istmo | 64,9 | 25,2 | 9,9 | 3,67 | 4 | 38,7 | 117 | 0 | 81,7 | 0 | 60,1 | 44 | 86,7 | 5 | 92 | 7 |
| metodico | pianura_lunga | 65,3 | 25,1 | 9,6 | 3,73 | 2,5 | 39,5 | 116 | 0 | 86 | 0 | 61,4 | 45 | 87,2 | 5 | 95 | 7 |
| diretto | guado | 39,5 | 60,5 | 0 | 3,34 | 0,1 | 32,1 | 116,5 | 0 | 52,1 | 0 | 72 | 28 | 73,8 | 5 | 77 | 8 |
| diretto | istmo | 38,9 | 61,1 | 0 | 3,29 | 0 | 31,9 | 115,5 | 0 | 51,4 | 0 | 71,6 | 27 | 74 | 5 | 76 | 8 |
| diretto | pianura_lunga | 37,8 | 62,2 | 0 | 3,44 | 0 | 31,1 | 110 | 0 | 55,4 | 0 | 79,8 | 28 | 72,4 | 5 | 78 | 8 |

### notizie

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | sceglie_il_piu_debole | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | non_le_ascolta | 60,5 | 29,4 | 10,1 | 3,73 | 3,4 | 35,8 | 113,5 | 0 | 54,1 | 0 | 62,6 | 46 | 83,7 | 5 | 78 | 7 |
| metodico | sceglie_il_piu_forte | 54,5 | 36,3 | 9,3 | 3,64 | 7 | 32,3 | 111,5 | 0 | 31,7 | 0 | 58,3 | 46 | 77,4 | 5 | 64 | 8 |
| metodico | sempre_lo_stesso_fronte | 61 | 28,8 | 10,2 | 3,66 | 5,7 | 35,5 | 107 | 0 | 60,9 | 0 | 59,7 | 46 | 82,8 | 5 | 90 | 7 |
| diretto | sceglie_il_piu_debole | 40,1 | 59,9 | 0 | 3,48 | 0 | 30,9 | 108,5 | 0 | 92,6 | 0 | 79,7 | 28 | 81,8 | 5 | 98 | 7 |
| diretto | non_le_ascolta | 38,7 | 61,3 | 0 | 3,4 | 0 | 31,9 | 107 | 0 | 52,3 | 0 | 76,6 | 28 | 73,9 | 5 | 77 | 8 |
| diretto | sceglie_il_piu_forte | 33,8 | 66,2 | 0 | 3,21 | 0 | 28 | 102 | 0 | 19,7 | 0 | 67,5 | 27 | 62,4 | 5 | 52 | 7,5 |
| diretto | sempre_lo_stesso_fronte | 37,2 | 62,8 | 0 | 3,42 | 0,1 | 29,7 | 100 | 0 | 53,4 | 0 | 73,2 | 28 | 70,1 | 5 | 76 | 7 |
| aggiratore | sceglie_il_piu_debole | 58,8 | 34,3 | 6,9 | 3,64 | 1,1 | 36,4 | 122 | 0 | 92,4 | 0 | 93,2 | 35 | 91,4 | 5 | 88 | 8 |
| aggiratore | non_le_ascolta | 53,7 | 42,2 | 4,1 | 3,73 | 1,4 | 31,8 | 113 | 0 | 58 | 0 | 93,8 | 30 | 91 | 5 | 77 | 7 |
| aggiratore | sceglie_il_piu_forte | 45 | 49,2 | 5,8 | 3,52 | 3,3 | 28,6 | 107 | 23 | 22,2 | 0 | 94,1 | 29 | 85,1 | 4,5 | 50 | 8 |
| aggiratore | sempre_lo_stesso_fronte | 49,6 | 44,6 | 5,8 | 3,6 | 1,6 | 31,1 | 114,5 | 0 | 46,8 | 0 | 94 | 31 | 85,8 | 5 | 78 | 8 |

### chi_resta_in_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuno | 63 | 24,1 | 12,9 | 3,58 | 8,7 | 37,5 | 113,5 | 0 | 90,8 | 0 | 57,9 | 48 | 87,4 | 5 | 91 | 7 |
| metodico | non_armata | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | riserva | 59,6 | 22,9 | 17,4 | 3,12 | 0,1 | 40,6 | 118 | 0 | 95,1 | 0 | 46,5 | 47 | 86,6 | 5 | 88 | 8 |
| diretto | nessuno | 38,7 | 61,3 | 0 | 3,4 | 0 | 31,9 | 107 | 0 | 52,3 | 0 | 76,6 | 28 | 73,9 | 5 | 77 | 8 |
| diretto | non_armata | 41 | 59 | 0 | 3,39 | 0,6 | 33,8 | 111 | 0 | 52,2 | 0 | 75,8 | 27 | 75,8 | 5 | 74 | 8 |
| diretto | riserva | 40,1 | 59,9 | 0 | 3,4 | 0 | 33,3 | 107 | 0 | 47,3 | 0 | 77,2 | 29 | 71,8 | 5 | 84 | 8 |

### che_cosa_reclutare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tutte | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | leggere | 61,2 | 25,8 | 12,9 | 4,22 | 5,8 | 30,5 | 116 | 0 | 91,6 | 0 | 58,7 | 49 | 81,8 | 5 | 91 | 7 |
| metodico | pesanti | 65,4 | 23,5 | 11,2 | 3,24 | 7,5 | 43 | 87,5 | 0 | 91,1 | 0 | 50,3 | 43 | 82,8 | 5 | 84 | 7 |
| metodico | cavalleria | 36,5 | 53 | 10,5 | 2,8 | 11,3 | 22,6 | 45 | 150,5 | 92,7 | 0 | 35,8 | 29 | 55,4 | 2 | 11 | 8 |
| metodico | nessuna | 33,4 | 55,5 | 11,1 | 0,8 | 82,9 | 27,1 | 5 | 256,5 | 81,5 | 0 | 10,6 | 0 | 11,7 | 0 | 0 | – |
| diretto | tutte | 38,7 | 61,3 | 0 | 3,4 | 0 | 31,9 | 107 | 0 | 52,3 | 0 | 76,6 | 28 | 73,9 | 5 | 77 | 8 |
| diretto | leggere | 17,2 | 82,6 | 0,2 | 4,23 | 0 | 12,6 | 78,5 | 108 | 45,9 | 0 | 93,3 | 29 | 47,6 | 3 | 22 | 10 |
| diretto | pesanti | 53,4 | 46,6 | 0 | 2,95 | 0,1 | 45,4 | 131 | 0 | 49,4 | 0 | 69,5 | 28 | 88,6 | 5 | 98 | 7 |
| diretto | cavalleria | 11,1 | 88,9 | 0 | 2,59 | 11 | 10,4 | 41 | 190,5 | 40,5 | 0 | 71,2 | 23 | 17,9 | 2 | 0 | – |
| diretto | nessuna | 29,3 | 70,7 | 0 | 0,55 | 88,3 | 25,6 | 5 | 264 | 82,9 | 0 | 10 | 0 | 0 | 0 | 0 | – |

### quando_spendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | subito | 70 | 20,9 | 9,1 | 3,68 | 3,5 | 42,4 | 117 | 0 | 89,1 | 0 | 65,6 | 42 | 93,2 | 5 | 94 | 6 |
| metodico | distribuito | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | tardi | 64,7 | 27,3 | 8 | 3,33 | 11,9 | 37,3 | 112 | 0 | 89,8 | 0 | 47,6 | 44 | 75,6 | 5 | 91 | 7 |

### addestrare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | addestra | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | non_addestra | 70 | 20,8 | 9,3 | 3,95 | 2,6 | 40,5 | 122 | 0 | 88,8 | 0 | 66,6 | 47 | 90,4 | 5 | 99 | 6 |

### come_muoversi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | dritta | 69 | 26 | 5 | 4,04 | 1 | 36,2 | 118,5 | 0 | 92,2 | 0 | 64 | 42 | 91,1 | 5 | 99 | 7 |
| metodico | aggira | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | difende | 0 | 0 | 100 | 0 | 100 | – | 166 | 238 | 98 | 0 | 0 | 90 | – | 0 | 0 | – |

### entrare_o_attendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | entra | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | attende | 14,3 | 37,4 | 48,3 | 2,65 | 18 | 25 | 79 | 180,5 | 97,2 | 0 | 7,9 | 90 | 9,9 | 1 | 1 | 8 |
| diretto | entra | 38,7 | 61,3 | 0 | 3,4 | 0 | 31,9 | 107 | 0 | 52,3 | 0 | 76,6 | 28 | 73,9 | 5 | 77 | 8 |
| diretto | attende | 0,9 | 98,9 | 0,2 | 2,84 | 0,1 | 14,3 | 64 | 205 | 49,3 | 0 | 50,2 | 37 | 0 | 0 | 0 | – |

### guardia_al_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 73,2 | 25,2 | 1,6 | 4,53 | 2 | 34,5 | 113,5 | 0 | 91,3 | 0 | 69,5 | 37,5 | 94,2 | 5 | 99 | 6 |
| metodico | una | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | due | 50,1 | 13,8 | 36,2 | 3,02 | 0,7 | 45,7 | 110 | 0 | 95,7 | 0 | 43,2 | 90 | 81 | 5 | 66 | 8 |
| diretto | nessuna | 38,7 | 61,3 | 0 | 3,4 | 0 | 31,9 | 107 | 0 | 52,3 | 0 | 76,6 | 28 | 73,9 | 5 | 77 | 8 |
| diretto | una | 38,9 | 60,9 | 0,2 | 3,38 | 0,1 | 32,3 | 107,5 | 0 | 51,3 | 0 | 76,3 | 28 | 72 | 5 | 75 | 8 |
| diretto | due | 38,9 | 60,9 | 0,2 | 3,38 | 0,1 | 32,2 | 107,5 | 0 | 51,3 | 0 | 76,3 | 28 | 72 | 5 | 75 | 8 |

### riprendere_il_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | torna | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | non_torna | 65,8 | 24,3 | 9,9 | 3,72 | 3,8 | 38,5 | 117 | 0 | 90,4 | 0 | 61,1 | 45 | 86,6 | 5 | 94 | 7 |
| diretto | torna | 38,8 | 61,2 | 0 | 3,39 | 0 | 32,2 | 109 | 0 | 52,3 | 0 | 76,5 | 28 | 74,4 | 5 | 79 | 8 |
| diretto | non_torna | 38,7 | 61,3 | 0 | 3,4 | 0 | 31,9 | 107 | 0 | 52,3 | 0 | 76,6 | 28 | 73,9 | 5 | 77 | 8 |

### quanti_gruppi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_riunisce | 69,8 | 21,6 | 8,5 | 4,29 | 4,4 | 33,9 | 111 | 0 | 88,9 | 0 | 65,2 | 44 | 89,5 | 5 | 98 | 7 |
| metodico | uno | 66,9 | 33,1 | 0 | 2,89 | 4,5 | 56,5 | 109,5 | 0 | 91,8 | 0 | 67,1 | 40 | 74,8 | 5 | 98 | 6,5 |
| metodico | due | 57,9 | 27,2 | 14,9 | 2,82 | 1,3 | 47,4 | 110 | 0 | 94,7 | 0 | 44,6 | 44 | 85,1 | 5 | 93 | 7 |
| metodico | tre | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| diretto | non_riunisce | 42 | 57,9 | 0,1 | 4,67 | 0 | 24,8 | 110,5 | 0 | 48,3 | 0 | 75,5 | 36 | 69,1 | 5 | 70 | 7 |
| diretto | uno | 38,7 | 61,3 | 0 | 3,4 | 0 | 31,9 | 107 | 0 | 52,3 | 0 | 76,6 | 28 | 73,9 | 5 | 77 | 8 |
| diretto | due | 34,5 | 65,4 | 0,1 | 4,31 | 0 | 22,4 | 103,5 | 0 | 40,7 | 0 | 75 | 29 | 64,1 | 5 | 57 | 8 |
| diretto | tre | 42 | 57,8 | 0,1 | 4,65 | 0 | 24,9 | 110 | 0 | 48,2 | 0 | 75,6 | 36 | 69,2 | 5 | 70 | 7 |

### ritirarsi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | a_meta_delle_forze | 58,1 | 5,2 | 8,3 | 3,32 | 3,1 | 40,5 | 121,5 | 0 | 92,8 | 0 | 57,2 | 36 | 83,6 | 5 | 81 | 8 |
| metodico | a_tre_quarti | 52,3 | 2,5 | 3,5 | 2,94 | 0,8 | 45,3 | 136,5 | 0 | 91 | 0 | 60,7 | 32 | 70,3 | 5 | 76 | 8 |

### riordinare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | riordina | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | non_riordina | 55,3 | 28,7 | 15,9 | 3,55 | 7,6 | 30,5 | 116 | 0 | 92,8 | 0 | 51,8 | 46 | 85,6 | 5 | 62 | 9 |

### resa_in_battaglia

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | di_serie | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | mai | 67,8 | 24,2 | 8 | 2,99 | 6 | 55,3 | 122 | 0 | 93,3 | 0 | 56,9 | 38 | 95 | 5 | 97 | 8 |
| metodico | a_un_quarto_delle_perdite | 57,3 | 27,3 | 15,3 | 4,66 | 5,9 | 21,6 | 112 | 0 | 88 | 0 | 59,2 | 48 | 81,9 | 5 | 72 | 9 |
| diretto | di_serie | 38,7 | 61,3 | 0 | 3,4 | 0 | 31,9 | 107 | 0 | 52,3 | 0 | 76,6 | 28 | 73,9 | 5 | 77 | 8 |
| diretto | mai | 50,9 | 49,1 | 0 | 2,46 | 0,1 | 59,1 | 113 | 0 | 43,4 | 0 | 84,9 | 27 | 90,7 | 5 | 94 | 8 |
| diretto | a_un_quarto_delle_perdite | 24,4 | 75,6 | 0 | 4,54 | 0 | 14,6 | 73 | 119,5 | 43,1 | 0 | 69,2 | 28 | 47,4 | 2 | 30 | 9 |

### come_combattere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tattico | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | manovriero | 65,3 | 23 | 11,7 | 3,94 | 5,3 | 35,4 | 124,5 | 0 | 92,8 | 0 | 61,5 | 47,5 | 86,3 | 5 | 92 | 7 |

### secondo_fronte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 74,9 | 14 | 11 | 3,15 | 3,2 | 44,9 | 118 | 0 | 94,3 | 0 | 43,4 | 37,5 | 92,2 | 5 | 93 | 7 |
| metodico | insieme | 48 | 43,3 | 8,7 | 3,5 | 1,7 | 34,6 | 113,5 | 0 | 91,2 | 0 | 92,3 | 35 | 86,7 | 5 | 68 | 8 |
| metodico | dopo_comunque | 50,9 | 39,5 | 9,7 | 4 | 7,3 | 32,9 | 114 | 0 | 90,8 | 0 | 75,1 | 55 | 82,7 | 5 | 88 | 7 |
| metodico | dopo_se_alla_pari | 63,1 | 27,4 | 9,5 | 3,83 | 3,6 | 36,4 | 116,5 | 0 | 90,2 | 0 | 61,9 | 47 | 84,8 | 5 | 92 | 7 |
| metodico | dopo_se_in_forze | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | dopo_se_al_doppio | 66,3 | 23,6 | 10,1 | 3,63 | 3,4 | 39,5 | 126,5 | 0 | 90,7 | 0 | 61 | 44 | 87,4 | 5 | 92 | 7 |
| diretto | mai | 56,1 | 39,9 | 4 | 2,7 | 0,6 | 38,5 | 113 | 0 | 38,8 | 0 | 38 | 22 | 78,2 | 5 | 60 | 8 |
| diretto | insieme | 44,7 | 54,7 | 0,7 | 3,16 | 0 | 37,3 | 114 | 0 | 56,4 | 0 | 91,7 | 20 | 80,4 | 5 | 67 | 8 |
| diretto | dopo_comunque | 38,7 | 61,3 | 0 | 3,4 | 0 | 31,9 | 107 | 0 | 52,3 | 0 | 76,6 | 28 | 73,9 | 5 | 77 | 8 |
| diretto | dopo_se_alla_pari | 46,4 | 49 | 4,6 | 3,04 | 0,2 | 32,4 | 107 | 0 | 46,5 | 0 | 47,2 | 27 | 76 | 5 | 69 | 8 |
| diretto | dopo_se_in_forze | 48,2 | 47,1 | 4,8 | 2,95 | 0,2 | 33,6 | 109 | 0 | 45,7 | 0 | 43,4 | 26 | 77,3 | 5 | 70 | 8 |
| diretto | dopo_se_al_doppio | 48,5 | 46,6 | 4,9 | 2,91 | 0,2 | 34,1 | 108 | 0 | 46,3 | 0 | 42,8 | 25,5 | 77,6 | 5 | 68 | 8 |

### difesa_di_un_territorio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | con_tutto | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | con_la_riserva | 55,3 | 36,8 | 7,9 | 3,16 | 4 | 34,2 | 109,5 | 0 | 93,2 | 0 | 46,4 | 24 | 0 | 5 | 96 | 5 |
| metodico | non_difende | 55,3 | 36,8 | 7,9 | 3,16 | 4 | 34,2 | 109,5 | 0 | 93,2 | 0 | 46,4 | 24 | 0 | 5 | 96 | 5 |
| diretto | con_tutto | 38,7 | 61,3 | 0 | 3,4 | 0 | 31,9 | 107 | 0 | 52,3 | 0 | 76,6 | 28 | 73,9 | 5 | 77 | 8 |
| diretto | con_la_riserva | 33 | 66,9 | 0,1 | 3,24 | 0 | 30,1 | 109,5 | 0 | 52,5 | 0 | 78,1 | 26 | 0 | 5 | 78 | 8 |
| diretto | non_difende | 33 | 66,9 | 0,1 | 3,24 | 0 | 30,1 | 109,5 | 0 | 52,5 | 0 | 78,1 | 26 | 0 | 5 | 78 | 8 |

### chiamata_dalla_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| prudente | mai | 48 | 27,3 | 9,5 | 2,38 | 7,2 | 34,3 | 143 | 0 | 97,4 | 0 | 21 | 25 | 40,2 | 5 | 69 | 9 |
| prudente | subito | 47,4 | 28,5 | 11,4 | 2,31 | 4,5 | 35,7 | 134 | 0 | 97,4 | 0 | 16,2 | 26 | 20,3 | 5 | 70 | 8 |
| prudente | dopo_una_sconfitta | 48,7 | 18,6 | 10,3 | 2,82 | 4,6 | 27,5 | 133 | 0 | 94,6 | 0 | 24,7 | 26 | 35,7 | 5 | 62 | 8 |

### difficolta

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | facile | 72,8 | 19,4 | 7,8 | 3,69 | 0,2 | 39,9 | 116 | 0 | 92,2 | 0 | 41,3 | 31 | 95,3 | 5 | 100 | 6 |
| metodico | media | 64,1 | 24,5 | 11,4 | 3,68 | 5 | 37,9 | 119 | 0 | 91,3 | 0 | 58,5 | 46 | 87,6 | 5 | 89 | 7 |
| metodico | difficile | 55,9 | 31,5 | 12,6 | 3,74 | 5,6 | 31,6 | 106 | 0 | 90,5 | 0 | 64,3 | 49 | 81,5 | 5 | 63 | 8 |
| diretto | facile | 48,6 | 51,4 | 0 | 3,36 | 0,3 | 37,7 | 127 | 0 | 60,7 | 0 | 70 | 28 | 95,4 | 5 | 100 | 6 |
| diretto | media | 39,1 | 60,9 | 0 | 3,4 | 0 | 31,8 | 112 | 0 | 51,3 | 0 | 76,5 | 28 | 71,6 | 5 | 77,7 | 8 |
| diretto | difficile | 23,8 | 76,2 | 0 | 3,3 | 0 | 22,8 | 73 | 219 | 43,2 | 0 | 68,5 | 25 | 40,5 | 1 | 19,3 | 7 |
| manovriero | facile | 75,9 | 19,7 | 4,4 | 2,89 | 0,9 | 55,4 | 111 | 0 | 93,4 | 0 | 26,9 | 28 | 98,1 | 5 | 100 | 5 |
| manovriero | media | 72,1 | 20,2 | 7,8 | 3,09 | 4,2 | 58,7 | 113 | 0 | 92,8 | 0 | 62,7 | 42 | 95,5 | 5 | 97,7 | 7 |
| manovriero | difficile | 65,5 | 26,2 | 8,3 | 3,1 | 4,4 | 53,3 | 104 | 0 | 91,5 | 0 | 66,2 | 43 | 86,6 | 5 | 82,7 | 7 |
| principiante | facile | 70,5 | 26,7 | 2,8 | 5,14 | 2 | 19,3 | 114 | 0 | 55,9 | 0 | 27,5 | 33 | 72,5 | 5 | 93 | 6 |
| principiante | media | 49,5 | 45,7 | 4,8 | 5,33 | 2 | 14,4 | 87 | 102,5 | 46,5 | 0 | 43,5 | 39 | 58,1 | 3 | 42,3 | 8 |
| principiante | difficile | 35,7 | 59,8 | 4,5 | 5,23 | 3,4 | 11,4 | 62 | 242 | 42,9 | 0 | 41,2 | 37 | 52,6 | 1 | 8,3 | 7 |
| distratto | facile | 67,2 | 24,1 | 8,7 | 3,52 | 1,8 | 37,1 | 113,5 | 0 | 85,6 | 0 | 37,8 | 39 | 80,2 | 5 | 99 | 6 |
| distratto | media | 60,1 | 29,9 | 10 | 3,6 | 4,6 | 34,5 | 109 | 0 | 83,4 | 0 | 57,1 | 48 | 75,2 | 5 | 82,7 | 8 |
| distratto | difficile | 50,7 | 39,6 | 9,7 | 3,65 | 5 | 29,7 | 92 | 67,5 | 81 | 0 | 62,2 | 51 | 65 | 4 | 49,3 | 8 |

### guardia_in_difesa

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 66,7 | 23,4 | 9,9 | 3,79 | 5 | 37 | 118 | 0 | 90,6 | 0 | 60,4 | 44 | 91,7 | 5 | 93 | 7 |
| metodico | una | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | due | 66,2 | 25 | 8,7 | 3,74 | 3,7 | 39,1 | 112 | 0 | 89,8 | 0 | 62,6 | 45 | 86,7 | 5 | 92 | 7 |
| principiante | nessuna | 51,6 | 43,3 | 5,1 | 5,38 | 2,2 | 15 | 91 | 0 | 50,8 | 0 | 44,1 | 40 | 57,8 | 5 | 51 | 8 |
| principiante | una | 47,5 | 47,3 | 5,3 | 5,23 | 2,5 | 14,8 | 94,5 | 93 | 45,9 | 0 | 38,1 | 38 | 42,2 | 3,5 | 48 | 8 |
| principiante | due | 42 | 51,7 | 6,3 | 5,02 | 3,4 | 13 | 87,5 | 129,5 | 41,2 | 0 | 35,1 | 36 | 30,9 | 2 | 37 | 7 |

### con_le_reclute

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | apre | 65,2 | 24,9 | 9,9 | 3,71 | 3,1 | 38,7 | 117 | 0 | 90 | 0 | 60,5 | 45 | 86,5 | 5 | 92 | 7 |
| metodico | in_forze | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | attende | 65,4 | 23 | 11,6 | 3,59 | 9,4 | 38,7 | 123,5 | 0 | 88,7 | 0 | 62,2 | 46 | 87,1 | 5 | 88 | 7 |
| diretto | apre | 38,7 | 61,3 | 0 | 3,4 | 0 | 31,9 | 107 | 0 | 52,3 | 0 | 76,6 | 28 | 73,9 | 5 | 77 | 8 |
| diretto | in_forze | 41,1 | 54,2 | 4,7 | 3,17 | 15,7 | 31,5 | 100,5 | 0 | 51,5 | 0 | 64,5 | 30 | 67,2 | 5 | 69 | 8 |
| diretto | attende | 42,4 | 51,9 | 5,7 | 3,09 | 19,6 | 32,1 | 100 | 0 | 47,3 | 0 | 62,6 | 30 | 69,4 | 5 | 65 | 8 |

### senza_viveri

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | raccoglie | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | prosegue | 66,2 | 23,4 | 10,4 | 3,69 | 4,8 | 36,5 | 119,5 | 0 | 91,2 | 0 | 62 | 44 | 86,9 | 5 | 93 | 7 |
| attendista | raccoglie | 5 | 78,9 | 16,1 | 2,58 | 15,2 | 12,5 | 73 | 209 | 45,8 | 0 | 2,3 | 30 | 21,7 | 0 | 0 | – |
| attendista | prosegue | 2,4 | 81,4 | 16,3 | 2,6 | 12,6 | 11,4 | 73 | 225 | 46,2 | 0 | 0,9 | 29 | 11,1 | 0 | 0 | – |

### come_si_difende

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | va_al_campo | 65,6 | 24,6 | 9,8 | 3,71 | 3,6 | 38,7 | 117 | 0 | 89,8 | 0 | 61,1 | 45 | 86,4 | 5 | 92 | 7 |
| metodico | resta | 55,4 | 33,4 | 11,2 | 3,35 | 3,5 | 36,7 | 120,5 | 0 | 90,8 | 0 | 49,6 | 42 | 36,3 | 5 | 80 | 8 |
| principiante | va_al_campo | 53,9 | 41,2 | 4,9 | 5,2 | 1,8 | 15 | 98 | 0 | 46,8 | 0 | 44,9 | 42 | 61,5 | 5 | 55 | 7 |
| principiante | resta | 38,8 | 41,2 | 19,9 | 4,21 | 12,8 | 13,5 | 103,5 | 135,5 | 44,8 | 0 | 26,8 | 43 | 50,4 | 2 | 28 | 7 |

### scorte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_ne_compra | 64,1 | 24,5 | 11,4 | 3,68 | 5 | 37,9 | 119 | 0 | 91,3 | 0 | 58,5 | 46 | 87,6 | 5 | 89 | 7 |
| metodico | le_compra | 64,1 | 24,2 | 11,7 | 3,62 | 6,1 | 37,4 | 116 | 0 | 91,1 | 0 | 57,9 | 46 | 88,2 | 5 | 92 | 7 |
| attendista | non_ne_compra | 5,1 | 77,7 | 17,2 | 2,81 | 7,9 | 13,6 | 72 | 210 | 44,3 | 0 | 3,2 | 29 | 15 | 0 | 0,3 | 10 |
| attendista | le_compra | 4 | 80,1 | 16 | 2,55 | 16,2 | 12,6 | 74 | 209 | 45,4 | 0 | 1,9 | 30 | 19,3 | 0 | 0 | – |
| aggiratore | non_ne_compra | 57,7 | 35,3 | 7,1 | 3,62 | 0,7 | 36,5 | 118 | 0 | 92,8 | 0 | 95,2 | 36 | 90,8 | 5 | 84,7 | 8 |
| aggiratore | le_compra | 58 | 33,9 | 8,2 | 3,56 | 0,8 | 37,3 | 117 | 0 | 91,3 | 0 | 94,4 | 36 | 91,7 | 5 | 82,7 | 8 |
| prudente | non_ne_compra | 47,4 | 18,6 | 7,9 | 2,83 | 3,5 | 26,5 | 135 | 0 | 95,2 | 0 | 23,1 | 24 | 36,5 | 5 | 60,3 | 9 |
| prudente | le_compra | 48,9 | 20 | 9,6 | 2,78 | 5,6 | 28,7 | 134 | 0 | 94,6 | 0 | 24,7 | 25 | 35,2 | 5 | 59 | 9 |
| manovriero | non_ne_compra | 70 | 21,8 | 8,1 | 3,07 | 3,8 | 57,9 | 113 | 0 | 93,2 | 0 | 58,7 | 42 | 95,6 | 5 | 98 | 7 |
| manovriero | le_compra | 72,1 | 20,2 | 7,8 | 3,09 | 4,2 | 58,7 | 113 | 0 | 92,8 | 0 | 62,7 | 42 | 95,5 | 5 | 97,7 | 7 |
| principiante | non_ne_compra | 49,5 | 45,7 | 4,8 | 5,33 | 2 | 14,4 | 87 | 102,5 | 46,5 | 0 | 43,5 | 39 | 58,1 | 3 | 42,3 | 8 |
| principiante | le_compra | 54,7 | 41,7 | 3,7 | 5,45 | 1,9 | 16,4 | 94 | 0 | 50 | 0 | 47,2 | 40 | 60,8 | 5 | 52,3 | 8 |

### marcia_forzata

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 64,8 | 24,6 | 10,6 | 3,71 | 4,2 | 38 | 118 | 0 | 90,3 | 0 | 60,1 | 46 | 87,4 | 5 | 90,5 | 7 |
| metodico | per_riprendere | 64,8 | 24,6 | 10,7 | 3,71 | 4,2 | 38 | 117,5 | 0 | 90,1 | 0 | 60 | 46 | 87,4 | 5 | 90 | 7 |
| metodico | sempre | 62,3 | 28,6 | 9,1 | 3,73 | 5,1 | 32,5 | 116,5 | 0 | 93,4 | 0 | 54,7 | 36 | 92,1 | 5 | 86 | 7 |
| aggiratore | mai | 59,1 | 33,2 | 7,7 | 3,62 | 0,7 | 37,2 | 119 | 0 | 91,8 | 0 | 94,2 | 36 | 92,1 | 5 | 84 | 8 |
| aggiratore | per_riprendere | 59,1 | 33,2 | 7,7 | 3,62 | 0,7 | 37,2 | 119 | 0 | 91,6 | 0 | 94,2 | 36 | 92,1 | 5 | 84 | 8 |
| aggiratore | sempre | 51,9 | 35,7 | 12,4 | 3,33 | 1,4 | 32,9 | 118 | 0 | 91,6 | 0 | 93,5 | 31 | 98 | 5 | 59,5 | 9 |
| manovriero | mai | 72,7 | 20,2 | 7,1 | 3,11 | 3,6 | 58,4 | 113 | 0 | 92 | 0 | 64,1 | 41 | 95,3 | 5 | 98 | 7 |
| manovriero | per_riprendere | 72,7 | 20,2 | 7,1 | 3,11 | 3,6 | 58,4 | 113 | 0 | 92 | 0 | 64,1 | 41 | 95,3 | 5 | 98 | 7 |
| manovriero | sempre | 68 | 23,3 | 8,8 | 3,12 | 5,3 | 56,3 | 109 | 0 | 93,4 | 0 | 60,2 | 36 | 94 | 5 | 94 | 6 |
| principiante | mai | 50 | 45 | 5 | 5,35 | 1,9 | 14,5 | 88,5 | 104 | 48,7 | 0 | 43,8 | 39,5 | 58,2 | 3 | 44,5 | 8 |
| principiante | per_riprendere | 50 | 45 | 5 | 5,35 | 1,9 | 14,5 | 88,5 | 104 | 48,7 | 0 | 43,8 | 39,5 | 58,2 | 3 | 44,5 | 8 |
| principiante | sempre | 47,9 | 47,4 | 4,7 | 5,4 | 2 | 13,4 | 80 | 109,5 | 47,2 | 0 | 41,5 | 37 | 60,1 | 3 | 39 | 8 |

### acquisizioni

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 63,8 | 25,2 | 11 | 3,75 | 4,9 | 37,7 | 115 | 0 | 90,2 | 0 | 59 | 46 | 75,1 | 5 | 94 | 7 |
| metodico | tutte | 64,4 | 25,4 | 10,2 | 3,7 | 4,9 | 37,1 | 120,5 | 0 | 90,5 | 0 | 58,4 | 45 | 86,4 | 5 | 89 | 7 |
| metodico | tre | 64,8 | 24,6 | 10,6 | 3,71 | 4,2 | 38 | 118 | 0 | 90,3 | 0 | 60,1 | 46 | 87,4 | 5 | 90,5 | 7 |
| metodico | stazioni_e_staffette | 66,3 | 22,6 | 11,1 | 3,79 | 4,1 | 38,4 | 113 | 0 | 90 | 0 | 60 | 46 | 88,6 | 5 | 93 | 7 |
| metodico | corpo_permanente | 63,7 | 24,7 | 11,6 | 3,73 | 6,1 | 37,5 | 119 | 0 | 89,7 | 0 | 58,3 | 47 | 73,3 | 5 | 90 | 7 |
| metodico | ferro_ordinario | 63,5 | 25,4 | 11,1 | 3,8 | 3,9 | 37,2 | 113 | 0 | 90 | 0 | 58,7 | 47 | 75,1 | 5 | 92 | 7 |
| metodico | carico_animale | 64,8 | 24,4 | 10,8 | 3,85 | 4,1 | 38 | 112 | 0 | 90,4 | 0 | 59,7 | 47 | 78,2 | 5 | 92,5 | 7 |
| metodico | cavalleria_montata | 64,7 | 24,3 | 11 | 3,82 | 4,2 | 37,2 | 117 | 0 | 89,6 | 0 | 59,5 | 47 | 74,7 | 5 | 96 | 7 |
| principiante | nessuna | 50 | 45 | 5 | 5,35 | 1,9 | 14,5 | 88,5 | 104 | 48,7 | 0 | 43,8 | 39,5 | 58,2 | 3 | 44,5 | 8 |
| principiante | tutte | 54,1 | 41,9 | 4 | 5,47 | 1,8 | 16,2 | 89,5 | 65 | 49,4 | 0 | 49,3 | 41 | 73,6 | 4 | 47,5 | 8 |
| principiante | tre | 53,2 | 42,9 | 3,9 | 5,42 | 1,7 | 15,7 | 88 | 91 | 49,4 | 0 | 47,9 | 40 | 71,6 | 3 | 45 | 8 |
| principiante | stazioni_e_staffette | 54,3 | 41,2 | 4,5 | 5,5 | 1,6 | 15,8 | 90,5 | 61,5 | 48,8 | 0 | 49,5 | 42 | 73,6 | 4 | 48,5 | 8 |
| principiante | corpo_permanente | 49,8 | 45,3 | 4,9 | 5,36 | 1,9 | 14,4 | 87,5 | 109 | 48,6 | 0 | 43,9 | 39 | 58,3 | 3 | 42,5 | 8 |
| principiante | ferro_ordinario | 50 | 45,1 | 4,9 | 5,35 | 1,9 | 14,5 | 88,5 | 106,5 | 48,8 | 0 | 43,8 | 40 | 58,2 | 3 | 44 | 8 |
| principiante | carico_animale | 48,8 | 47 | 4,3 | 5,3 | 2,5 | 14,7 | 89 | 107,5 | 48,7 | 0 | 43,3 | 38 | 56,5 | 3 | 43 | 8 |
| principiante | cavalleria_montata | 50 | 45,1 | 4,9 | 5,35 | 1,9 | 14,5 | 88,5 | 106,5 | 48,8 | 0 | 43,8 | 40 | 58,2 | 3 | 44 | 8 |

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

