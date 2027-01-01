# Rapporto di bilanciamento

Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). Codice al commit `3b76db5`, valori 0.25.0, modalità a sciami. Piano: 12 profili per 1000 semi per 10 anni nel tronco, 32 bivi; 49100 corse in tutto. Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.

Una «campagna» è un fronte dell'anno che si è combattuto: quelli che il giocatore apre e quelli in cui difende un territorio preso. Le percentuali delle campagne sono sul loro numero; quelle delle battaglie sulle battaglie concluse. «Decise» sono le campagne finite per presa, per annientamento o perché l'avversario ha ritirato un contrattacco battuto; «richiamo» è la ritirata del giocatore. Le giornate di una campagna vanno da quella con cui il fronte si apre a quella in cui si conclude. Le forze sono in atomi delle formazioni armate, le unità sono le formazioni armate.

## Come finiscono le campagne, per profilo

| profilo | campagne | vinte % | perse % | inverno % | richiamo % | vinte per presa % | perse per presa % | giornate (mediana) | giornate delle decise | ferme |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 12436 | 65,2 | 24,3 | 10,5 | 0 | 36,8 | 7 | 23 | 21 | 0 |
| diretto | 17912 | 38,5 | 61,5 | 0 | 0 | 19,7 | 15,9 | 13 | 13 | 0 |
| attendista | 10228 | 5,1 | 80,1 | 14,8 | 0 | 0 | 40 | 27 | 25 | 0 |
| difensore | 10000 | 0 | 2 | 98 | 0 | 0 | 2 | 90 | 20 | 0 |
| aggiratore | 16471 | 54 | 40,8 | 5,2 | 0 | 29,5 | 5,7 | 18 | 17 | 0 |
| prudente | 11093 | 43 | 26 | 8,9 | 22 | 22,9 | 20,6 | 22 | 21 | 0 |
| manovriero | 11267 | 71,2 | 19,8 | 9 | 0 | 40,2 | 4,8 | 20 | 19 | 0 |
| principiante | 12991 | 48,4 | 48,6 | 3 | 0 | 22,2 | 27,7 | 25 | 24 | 0 |
| distratto | 13090 | 59,5 | 32,2 | 8,3 | 0 | 32,4 | 14,3 | 25 | 24 | 0 |
| difende_fermo | 12630 | 59,3 | 28 | 12,7 | 0 | 29,3 | 12 | 25 | 23 | 0 |
| ordini_per_dodici_giornate | 10038 | 2,5 | 15 | 82,5 | 0 | 0,1 | 15 | 90 | 32 | 0 |
| specchio | 10286 | 12,4 | 0 | 87,6 | 0 | 8,4 | 0 | 90 | 16 | 0 |

## Il mondo, per profilo

I fronti dell'anno sono quelli che il giocatore apre e quelli che l'avversario apre contro un territorio preso (il contrattacco). Le giornate di guerra sono le giornate dell'anno in cui almeno un fronte era aperto. Una corsa finisce quando il regno avversario è vinto: l'ultimo anno di una corsa è l'ultimo giocato.

| profilo | fronti per anno | anni con due fronti % | giornate di guerra (mediana) | fronti aperti dal giocatore | territorio preso % | presi senza difesa | contrattacchi ogni 100 anni | respinti % | senza difensori % | rapporto di forze nel contrattacco | chiamate ogni 100 fronti | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto (mediana) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1,67 | 58,7 | 49 | 9017 | 55,5 | 0 | 45,8 | 91,6 | 0 | 1,24 | 84,2 | 5 | 90,7 | 7 |
| diretto | 1,96 | 77,5 | 26 | 14787 | 29,8 | 1 | 34,3 | 79,4 | 0 | 1,18 | 39,1 | 3 | 42,7 | 8 |
| attendista | 1,02 | 2,3 | 28 | 9992 | 4,8 | 0 | 2,4 | 22,9 | 0 | 1,35 | 7,8 | 0 | 0 | – |
| difensore | 1 | 0 | 90 | 10000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| aggiratore | 1,92 | 92,1 | 30 | 12051 | 39,7 | 0 | 51,5 | 93,1 | 0 | 1,18 | 81,8 | 5 | 76,3 | 8 |
| prudente | 1,21 | 20,6 | 25 | 9201 | 46,4 | 0 | 20,6 | 26,8 | 29,4 | 0,12 | 44,9 | 5 | 51,5 | 8 |
| manovriero | 1,64 | 59,8 | 42 | 8129 | 61,5 | 0 | 45,6 | 96,4 | 0 | 1,31 | 85,1 | 5 | 99 | 7 |
| principiante | 1,41 | 40,6 | 36 | 9241 | 42,6 | 0 | 40,6 | 62,7 | 0 | 1,55 | 82,7 | 3 | 35,6 | 8 |
| distratto | 1,59 | 54,7 | 50 | 9575 | 52,8 | 0 | 42,8 | 78,7 | 0 | 1,09 | 81,1 | 5 | 80,4 | 8 |
| difende_fermo | 1,56 | 49,5 | 48 | 9399 | 55,8 | 0 | 40 | 77,7 | 0 | 1,29 | 80 | 5 | 85,2 | 8 |
| ordini_per_dodici_giornate | 1 | 0,4 | 90 | 9999 | 2,5 | 0 | 0,4 | 2,6 | 0 | 1,67 | 2,8 | 0 | 0 | – |
| specchio | 1,03 | 2,9 | 90 | 10000 | 9,9 | 0 | 2,9 | 99,3 | 0 | 1,49 | 13 | 1 | 0 | – |

## Le battaglie, per profilo

| profilo | battaglie per anno | anni senza battaglie % | vinte % | cercate dal giocatore % | cercate dall'avversario % | senza un colpo | senza un colpo % | non concluse | chiuse per stallo | giri (mediana) | perdite proprie | perdite avversarie |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 4,03 | 5,5 | 43,4 | 71,1 | 18,6 | 1339 | 4,5 | 0 | 0 | 11 | 9,29 | 10,27 |
| diretto | 3,19 | 0,1 | 43,4 | 90,6 | 5,8 | 703 | 2,4 | 0 | 0 | 12 | 11,09 | 11,64 |
| attendista | 2,46 | 15,9 | 13,9 | 1 | 93,7 | 30 | 0,1 | 0 | 0 | 11 | 11,07 | 8,95 |
| difensore | 0,22 | 80 | 90,9 | 0 | 100 | 0 | 0 | 0 | 0 | 17 | 12,36 | 21,09 |
| aggiratore | 3,89 | 0,8 | 39,9 | 85,7 | 5,8 | 1537 | 4,6 | 0 | 0 | 11 | 9,47 | 9,77 |
| prudente | 2,81 | 5,8 | 31,5 | 81,8 | 13,4 | 443 | 1,7 | 0 | 0 | 11 | 10,03 | 9,35 |
| manovriero | 3,23 | 4,2 | 65 | 71 | 17,4 | 877 | 3,9 | 0 | 0 | 13 | 11,34 | 12,86 |
| principiante | 5,36 | 2,2 | 18 | 74,8 | 19,9 | 1235 | 2,5 | 0 | 0 | 9 | 7,26 | 6,4 |
| distratto | 3,93 | 4,6 | 39,4 | 68,9 | 22,3 | 1345 | 4,2 | 0 | 0 | 10 | 8,92 | 9,74 |
| difende_fermo | 3,75 | 5,4 | 43,5 | 60,2 | 32,4 | 355 | 1,2 | 0 | 0 | 11 | 9,22 | 10,85 |
| ordini_per_dodici_giornate | 2,03 | 9,3 | 15 | 3 | 86,1 | 10 | 0 | 0 | 0 | 10 | 10,66 | 8,47 |
| specchio | 0,97 | 39 | 60,7 | 31,8 | 14 | 159 | 1,6 | 0 | 0 | 12 | 9,88 | 12,01 |

## I quartieri generali, per profilo

| profilo | aperture col QG avversario scoperto | prese senza battaglia | occupazioni del proprio QG ogni 100 campagne | di cui respinte % | giornate col proprio QG scoperto | giornate accanto al QG avversario | attese | attese % delle campagne | attese senza battaglia % | attese finite con l'inverno % | giornate fronte a fronte |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 0 | 11 | 8,1 | 3,6 | 15,36 | 2,32 | 6 | 0 | 66,7 | 100 | 6,12 |
| diretto | 0 | 1 | 16,9 | 0 | 13,4 | 1,3 | 0 | 0 | – | – | 2,65 |
| attendista | 0 | 0 | 40,9 | 0 | 36,65 | 18,98 | 2431 | 23,8 | 1,3 | 33,9 | 17,56 |
| difensore | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | – | – | 0,82 |
| aggiratore | 0 | 14 | 7,2 | 1,9 | 18,44 | 1,71 | 0 | 0 | – | – | 4,12 |
| prudente | 0 | 12 | 21,7 | 3 | 18,64 | 2,78 | 0 | 0 | – | – | 4,85 |
| manovriero | 0 | 4 | 5,5 | 2,9 | 11,01 | 1,73 | 2 | 0 | 50 | 100 | 4,76 |
| principiante | 0 | 60 | 29,3 | 0 | 24,65 | 4,48 | 1 | 0 | 0 | 0 | 7,95 |
| distratto | 0 | 43 | 16,1 | 1,9 | 14,83 | 2,76 | 9 | 0,1 | 22,2 | 33,3 | 6,12 |
| difende_fermo | 0 | 6 | 13,8 | 9,9 | 14,24 | 1,91 | 5 | 0 | 60 | 100 | 5,99 |
| ordini_per_dodici_giornate | 0 | 3 | 15,1 | 0 | 65,49 | 25,06 | 2362 | 23,5 | 28,6 | 98,9 | 41,02 |
| specchio | 0 | 1 | 0 | 0 | 0,11 | 0,36 | 0 | 0 | – | – | 8,76 |

Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale avversario, senza entrarvi, per almeno 30 chiusure di giornata. È «senza battaglia» se finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.

## Lo stratega avversario, per profilo

Che cosa decide chi presidia il quartier generale avversario in ogni giornata in cui un gruppo armato del giocatore gli sta accanto, in per cento di quelle giornate; quante marce avversarie disfano la precedente, e quante sono il secondo ritorno dello stesso gruppo in dodici giornate (l'andirivieni); e i contrattacchi in cui chi difende ha vinto almeno una battaglia: quanti restano aperti fino all'inverno, e quante giornate passano dall'ultima battaglia alla conclusione.

| profilo | giornate d'assedio | altre minacce % | casella sbarrata % | esce % | nessun presidio % | nessuno in vista % | presidio senza provviste % | troppo lontano % | tutti sazi % | marce avversarie | disfano la precedente % | andirivieni % | difese con una battaglia vinta | aperte fino all'inverno % | giornate dopo l'ultima battaglia |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 33343 | 0,2 | 0,2 | 3,1 | 3,4 | 0,6 | 0,6 | 0 | 91,9 | 93643 | 6,5 | 0 | 3066 | 0 | 1,47 |
| diretto | 28866 | 0 | 0,2 | 1,9 | 1,1 | 0 | 0,5 | 0 | 96,3 | 77379 | 3 | 0 | 2401 | 0 | 1,04 |
| attendista | 177221 | 0 | 0,7 | 10,7 | 13,8 | 0 | 0 | 0,3 | 74,5 | 117658 | 7,1 | 0,6 | 50 | 0 | 2,14 |
| difensore | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 443250 | 9,4 | 0 | 0 | – | – |
| aggiratore | 34759 | 0 | 0 | 0,8 | 2,5 | 0 | 0,1 | 0 | 96,5 | 85100 | 5,4 | 0 | 3958 | 0 | 1,44 |
| prudente | 39395 | 0 | 0,8 | 6,4 | 3,2 | 0 | 2,2 | 0 | 87,4 | 80643 | 4,2 | 0 | 510 | 0 | 1,17 |
| manovriero | 19180 | 0,1 | 0 | 0,7 | 3,1 | 0,8 | 0,1 | 0 | 95,1 | 72379 | 5,3 | 0 | 3069 | 0 | 1,36 |
| principiante | 69368 | 1,4 | 2,7 | 13 | 4,2 | 0 | 7,8 | 0 | 70,8 | 116882 | 3,3 | 0 | 2233 | 0 | 1,52 |
| distratto | 40100 | 0,3 | 0,5 | 4,1 | 3,4 | 0,5 | 0,9 | 0 | 90,4 | 117225 | 5,5 | 0 | 2685 | 0 | 1,39 |
| difende_fermo | 27982 | 0,2 | 0,2 | 3,1 | 2,4 | 0,5 | 0,5 | 0 | 93,1 | 98866 | 6,1 | 0 | 2256 | 0,2 | 1,13 |
| ordini_per_dodici_giornate | 242408 | 36 | 1,2 | 5 | 11,7 | 0 | 0 | 0,1 | 45,9 | 115596 | 11,3 | 0,3 | 0 | – | – |
| specchio | 3745 | 0 | 0,4 | 1,6 | 1,3 | 0 | 0 | 0 | 96,7 | 256013 | 10,4 | 0 | 285 | 0 | 1,5 |

## I due regni dopo l'ultimo anno, per profilo

| profilo | forze proprie al primo anno | dopo l'ultimo | unità | forze avversarie al primo anno | dopo l'ultimo | unità | rapporto di forze sul fronte | reclutato per anno | anni con scioglimenti % | sciolto per anno | anni con scioglimenti avversari % | sciolto per anno (avversario) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 | 111 | 9 | 190 | 261 | 8 | 0,68 | 37,14 | 0 | 0 | 0,3 | 0,08 |
| diretto | 68 | 127 | 9 | 190 | 103,5 | 5 | 0,41 | 36,18 | 0 | 0 | 0 | 0 |
| attendista | 68 | 73,5 | 12 | 190 | 188 | 9 | 0,34 | 22,8 | 0 | 0 | 0 | 0 |
| difensore | 68 | 212 | 3 | 190 | 238 | 6 | 1,44 | 15,64 | 0 | 0 | 0 | 0 |
| aggiratore | 68 | 119 | 10 | 190 | 261 | 8 | 0,64 | 36,09 | 0 | 0 | 0,3 | 0,02 |
| prudente | 68 | 133 | 6 | 190 | 261 | 8 | 1,1 | 31,43 | 0 | 0 | 0,4 | 0,08 |
| manovriero | 68 | 109 | 8 | 190 | 261 | 8 | 0,71 | 38,07 | 0 | 0 | 1 | 0,25 |
| principiante | 68 | 83 | 7 | 190 | 174 | 8 | 0,8 | 34,8 | 0 | 0 | 0 | 0 |
| distratto | 68 | 105 | 10 | 190 | 261 | 8 | 0,64 | 33,54 | 0 | 0 | 0,1 | 0,02 |
| difende_fermo | 68 | 117 | 10 | 190 | 261 | 8 | 0,71 | 34,58 | 0 | 0 | 0,1 | 0,04 |
| ordini_per_dodici_giornate | 68 | 95 | 9 | 190 | 199 | 8 | 0,94 | 20,65 | 0 | 0 | 0 | 0 |
| specchio | 68 | 162 | 6 | 190 | 193,5 | 5 | 1,43 | 16,93 | 0 | 0 | 0,9 | 0,07 |

Il rapporto di forze sul fronte è la mediana, sui fronti che il giocatore apre, degli atomi armati che vi manda — alla partenza e con le chiamate — divisi per quelli che il regno avversario vi ha e vi fa accorrere.

## La crescita delle forze, anno per anno

Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 / 190 | 39 / 137 | 55 / 130 | 55 / 115 | 70 / 106 | 79 / 91 | 86 / 80 | 95 / 78 | 96 / 80 | 95 / 76 |
| diretto | 68 / 190 | 37 / 139 | 35 / 131 | 44 / 127 | 53,5 / 123 | 62 / 115 | 70 / 106 | 86 / 99 | 107 / 91 | 126 / 86 |
| attendista | 68 / 190 | 32 / 167 | 37 / 168 | 43 / 174 | 47 / 179 | 51 / 182 | 57 / 181 | 62 / 183 | 63 / 185 | 72 / 188 |
| difensore | 68 / 190 | 82 / 202 | 102 / 208 | 122 / 220 | 136 / 226 | 150 / 226 | 164 / 232 | 176 / 232 | 188 / 238 | 200 / 238 |
| aggiratore | 68 / 190 | 40 / 160 | 53 / 155 | 57 / 143 | 69 / 132 | 78 / 116 | 85 / 104 | 94 / 95 | 100 / 93 | 105 / 88 |
| prudente | 68 / 190 | 57 / 163 | 65 / 163 | 76 / 158 | 87 / 149 | 92 / 138 | 101 / 129 | 108 / 125 | 113 / 133 | 119 / 144 |
| manovriero | 68 / 190 | 38 / 133 | 52 / 125,5 | 66 / 111 | 72 / 95 | 76 / 76 | 83 / 63 | 88 / 56 | 89,5 / 52 | 90 / 49 |
| principiante | 68 / 190 | 69 / 164 | 60 / 144 | 57 / 139 | 56 / 135,5 | 60 / 134 | 63,5 / 132,5 | 67 / 132 | 69 / 132 | 69 / 134,5 |
| distratto | 68 / 190 | 37 / 141 | 45 / 134 | 49 / 125 | 56 / 117 | 66 / 109 | 74 / 97 | 82 / 87 | 85 / 84 | 86 / 87 |
| difende_fermo | 68 / 190 | 37 / 137 | 44 / 130 | 48 / 120 | 62 / 112 | 75 / 100 | 89 / 80 | 96 / 73 | 100 / 71 | 98,5 / 83,5 |
| ordini_per_dodici_giornate | 68 / 190 | 74 / 191 | 77 / 192 | 85 / 194 | 85 / 194 | 85 / 191 | 85 / 192 | 90 / 193 | 93 / 195 | 94 / 196 |
| specchio | 68 / 190 | 64 / 180 | 68 / 186 | 83 / 186 | 93 / 191 | 98 / 192 | 112 / 195 | 123 / 197 | 136 / 195 | 150 / 194 |

Campagne vinte e perse, per cento, anno per anno.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 52,3 / 39,3 | 58,7 / 31,1 | 60,4 / 25,7 | 65,1 / 21,9 | 72 / 19,9 | 72,4 / 18,3 | 74 / 14,6 | 76 / 11,8 | 74,9 / 13,5 | 79,9 / 12,6 |
| diretto | 37,2 / 62,8 | 6 / 94 | 19,9 / 80,1 | 31,7 / 68,3 | 43,6 / 56,4 | 41,8 / 58,1 | 51,6 / 48,3 | 49,8 / 50,2 | 52,4 / 47,5 | 53,8 / 46,2 |
| attendista | 6,7 / 89,2 | 6,4 / 92,4 | 2,4 / 91,1 | 2,8 / 82,7 | 2,9 / 76,8 | 6 / 74,3 | 5,2 / 76 | 5,3 / 75,1 | 7,5 / 74,4 | 6 / 70,2 |
| difensore | 0 / 20 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| aggiratore | 20,6 / 79,5 | 44,1 / 49,2 | 43,6 / 50,5 | 57,1 / 31,6 | 54,4 / 34,6 | 64,7 / 30,3 | 67,6 / 29,3 | 71,9 / 26,4 | 72,7 / 26 | 73,2 / 25,8 |
| prudente | 42,7 / 1,4 | 48,3 / 22 | 47,3 / 26,4 | 44,4 / 24,1 | 38,8 / 26,1 | 36,4 / 32,3 | 42,3 / 30,9 | 42,6 / 31,2 | 44,8 / 32,4 | 43,6 / 33,8 |
| manovriero | 54,1 / 40,5 | 70,9 / 21,5 | 70,8 / 17,9 | 71,8 / 17,2 | 76 / 17,4 | 77,2 / 12 | 81,8 / 5,9 | 84,2 / 5,7 | 85,2 / 6,6 | 91,2 / 4,4 |
| principiante | 87,8 / 12,2 | 61 / 39 | 42,1 / 54,1 | 42,6 / 53,9 | 40,3 / 54,8 | 40,9 / 55,9 | 41 / 55,6 | 46,6 / 49,5 | 47 / 49,9 | 44,3 / 52,7 |
| distratto | 51,3 / 39,2 | 50,2 / 42,5 | 55,8 / 36,1 | 54,7 / 37,9 | 58,8 / 32 | 65,4 / 27,1 | 67,5 / 23 | 72,6 / 20 | 72,4 / 20,8 | 67,7 / 24,4 |
| difende_fermo | 52,3 / 39,3 | 35,1 / 55,8 | 53,5 / 30,8 | 50,5 / 31,3 | 64 / 23,5 | 68,9 / 19 | 73 / 12,5 | 71,9 / 11,2 | 72,1 / 13,5 | 78,3 / 14,3 |
| ordini_per_dodici_giornate | 0 / 24,6 | 0 / 16,7 | 0,1 / 18,1 | 3,2 / 17,7 | 6,5 / 11,3 | 3,5 / 13,1 | 3 / 12,4 | 3,3 / 10,9 | 3,1 / 12,7 | 2,1 / 13 |
| specchio | 9,5 / 0 | 8,7 / 0 | 6,6 / 0 | 8,5 / 0 | 17,1 / 0 | 10,3 / 0,1 | 20,2 / 0,1 | 20,2 / 0 | 17 / 0 | 6,7 / 0 |

## I fronti

### capitale

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 1572 | 57,7 | 27,7 | 14,6 | 40 | 4,26 | 0,2 | 40,4 | 0,78 |
| diretto | 750 | 56,9 | 43,1 | 0 | 20 | 3,22 | 0 | 51,6 | 0,66 |
| aggiratore | 1483 | 51,4 | 48,6 | 0 | 19 | 3,93 | 0 | 38,2 | 0,72 |
| prudente | 1195 | 43,1 | 0 | 0,3 | 22 | 4,19 | 0,1 | 32,4 | 1,32 |
| manovriero | 1622 | 61 | 15,8 | 23,2 | 33 | 2,86 | 0,3 | 69,2 | 0,855 |
| principiante | 884 | 40,3 | 59,6 | 0,1 | 34 | 7,19 | 0 | 14,7 | 0,82 |
| distratto | 1482 | 54,3 | 32,7 | 13,1 | 43 | 4,26 | 0,1 | 38,5 | 0,77 |
| difende_fermo | 1332 | 64 | 16,1 | 20 | 35 | 3,95 | 0 | 47,2 | 1,04 |

### guado

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 1951 | 70,5 | 21,6 | 7,9 | 26 | 2,32 | 0,4 | 49,5 | 0,88 |
| diretto | 2029 | 75,8 | 24,2 | 0 | 16 | 1,86 | 2 | 58 | 0,88 |
| attendista | 5494 | 3,6 | 90,4 | 6 | 24 | 1,91 | 29 | 18,6 | 0,33 |
| difensore | 7800 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,44 |
| aggiratore | 4286 | 57,1 | 42,9 | 0 | 18 | 1,89 | 1,9 | 39,6 | 0,57 |
| prudente | 2234 | 49,5 | 29 | 11,1 | 23 | 1,9 | 9 | 38,8 | 1,1 |
| manovriero | 1706 | 75,4 | 23,1 | 1,5 | 20 | 2,24 | 0,1 | 65,4 | 0,87 |
| principiante | 2911 | 55,1 | 44 | 0,9 | 22 | 2,91 | 6,8 | 24,2 | 0,84 |
| distratto | 2302 | 64,7 | 29,4 | 5,9 | 24 | 2,12 | 1,5 | 42,7 | 0,78 |
| difende_fermo | 1959 | 65,9 | 24,7 | 9,4 | 27 | 2,44 | 0 | 48,1 | 0,91 |
| ordini_per_dodici_giornate | 5592 | 4,2 | 12,5 | 83,3 | 90 | 1,97 | 6 | 20 | 1,07 |
| specchio | 4912 | 0 | 0 | 100 | 90 | 1,08 | 25 | 56,8 | 1,31 |

### istmo

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 3314 | 62,3 | 15,8 | 21,9 | 15 | 1,68 | 12,2 | 38,9 | 0,68 |
| diretto | 6303 | 34,8 | 65,1 | 0,1 | 11 | 1,59 | 1,1 | 24,1 | 0,33 |
| attendista | 2286 | 5,9 | 46,6 | 47,5 | 52 | 3,2 | 2 | 4,7 | 0,375 |
| difensore | 200 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |
| aggiratore | 5073 | 37,9 | 45,2 | 16,9 | 12 | 1,51 | 16,6 | 25,8 | 0,61 |
| prudente | 2520 | 34,5 | 8,7 | 20,7 | 18 | 2,59 | 8,4 | 11,8 | 0,94 |
| manovriero | 3078 | 59,5 | 23,1 | 17,4 | 15 | 1,34 | 8 | 53,9 | 0,67 |
| principiante | 3581 | 51,7 | 39,7 | 8,6 | 23 | 4,13 | 0,9 | 10,5 | 0,56 |
| distratto | 3203 | 57,7 | 25,8 | 16,6 | 18 | 2,07 | 4,5 | 29,2 | 0,62 |
| difende_fermo | 3918 | 54,4 | 23,6 | 22 | 16 | 1,8 | 10,2 | 35,7 | 0,67 |
| ordini_per_dodici_giornate | 2331 | 0,1 | 0 | 99,9 | 90 | 2,01 | 17,9 | 3,2 | 0,74 |
| specchio | 2000 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |

### pianura_lunga

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 3198 | 60,3 | 34 | 5,7 | 21 | 2,08 | 1,1 | 36,8 | 0,52 |
| diretto | 4338 | 44 | 56 | 0 | 16 | 1,27 | 5 | 40,5 | 0,35 |
| attendista | 2094 | 9 | 88,1 | 2,9 | 27 | 3,03 | 2,9 | 12,6 | 0,3 |
| difensore | 2000 | 0 | 10 | 90 | 90 | 1,1 | 0 | 90,9 | 1,675 |
| aggiratore | 2948 | 69 | 30,9 | 0,1 | 19 | 1,63 | 2,5 | 46 | 0,62 |
| prudente | 2529 | 49,8 | 29,9 | 6,2 | 21 | 1,76 | 13,8 | 36,5 | 0,95 |
| manovriero | 2400 | 84,5 | 12,8 | 2,7 | 20 | 1,66 | 0,4 | 68,2 | 0,64 |
| principiante | 3022 | 46,3 | 52,2 | 1,6 | 26 | 3,34 | 10,9 | 17,4 | 0,81 |
| distratto | 3389 | 55,8 | 38,9 | 5,3 | 23 | 1,98 | 2,5 | 37,6 | 0,55 |
| difende_fermo | 2934 | 51,7 | 41 | 7,3 | 23 | 2,19 | 0,5 | 34,7 | 0,61 |
| ordini_per_dodici_giornate | 2000 | 0,6 | 37,4 | 62,1 | 90 | 2,23 | 9,6 | 13 | 1,08 |
| specchio | 1995 | 64 | 0,1 | 35,9 | 20 | 1,85 | 0,1 | 63,6 | 2 |

### selva

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 2401 | 76,4 | 23,1 | 0,5 | 26 | 2,76 | 0,2 | 52,7 | 0,72 |
| diretto | 4492 | 18,3 | 81,7 | 0 | 14 | 1,65 | 9,6 | 61,6 | 0,49 |
| attendista | 354 | 0 | 89,5 | 10,5 | 23 | 1,23 | 2 | 76,3 | 0,38 |
| aggiratore | 2681 | 64,5 | 35,5 | 0 | 21 | 2,62 | 0,5 | 52,7 | 0,71 |
| prudente | 2615 | 39 | 48,5 | 2,3 | 24 | 2,15 | 15 | 43,9 | 1,39 |
| manovriero | 2461 | 76,7 | 23,1 | 0,2 | 25 | 2,29 | 0,2 | 67,3 | 0,67 |
| principiante | 2593 | 41,5 | 58,4 | 0,1 | 27 | 3,8 | 2,4 | 26,8 | 1 |
| distratto | 2714 | 65 | 33,5 | 1,5 | 29 | 2,85 | 0,3 | 48,2 | 0,64 |
| difende_fermo | 2487 | 68,1 | 28,6 | 3,3 | 28 | 2,72 | 0 | 53,6 | 0,8 |
| ordini_per_dodici_giornate | 115 | 0 | 56,5 | 43,5 | 27 | 1,08 | 0 | 91,1 | 1,4 |
| specchio | 1379 | 0 | 0 | 100 | 90 | 0,51 | 59,7 | 74,9 | 2,33 |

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

## Chi gioca: quanto ordina e che cosa sbaglia

| profilo | ordini per campagna | giornate con marce | giornate chiuse col comando | gruppi dimenticati | marce sbagliate | riunioni | richiami impediti | giornate senza provviste | gruppi rientrati in patria ogni 100 campagne |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 87,93 | 15,84 | 0 | 0 | 0 | 0,34 | 0 | 4,09 | 50,1 |
| diretto | 34,3 | 8,48 | 0 | 0 | 0 | 0,59 | 0 | 0,89 | 33,4 |
| attendista | 132,29 | 12,26 | 0 | 0 | 0 | 0,69 | 0 | 3,3 | 83 |
| difensore | 265,61 | 0 | 0 | 0 | 0 | 1,08 | 0 | 0,56 | 0 |
| aggiratore | 52,61 | 12,28 | 0 | 0 | 0 | 0,39 | 0 | 1,71 | 51,9 |
| prudente | 102,77 | 12,65 | 0 | 0 | 0 | 1,14 | 0,9 | 3,16 | 16,5 |
| manovriero | 75,03 | 14,93 | 0 | 0 | 0 | 0,25 | 0 | 2,22 | 9,4 |
| principiante | 77,63 | 15,97 | 11,1 | 13,74 | 1,13 | 0 | 0 | 6,01 | 61,3 |
| distratto | 76,66 | 17,13 | 9,2 | 10,47 | 0,92 | 0,29 | 0 | 3,94 | 59,7 |
| difende_fermo | 93,14 | 13,03 | 0 | 0 | 0 | 0,36 | 0 | 4,84 | 51,3 |
| ordini_per_dodici_giornate | 72,73 | 10,61 | 68,18 | 0 | 0 | 0 | 0 | 87,32 | 61,2 |
| specchio | 373,64 | 28,47 | 0 | 0 | 0 | 0 | 0 | 9,8 | 11,3 |

## Le notizie

Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.

| arrivo | notizie | contengono il vero % | ampiezza media | scarto medio dal vero | livello medio |
|---|---|---|---|---|---|
| 1 | 512350 | 86,2 | 15,13 | 5,96 | 1,22 |
| 2 | 512350 | 96,8 | 15,03 | 4,17 | 1,26 |
| 3 | 512350 | 99,4 | 11,25 | 3,17 | 2,22 |
| 4 | 512350 | 100 | 11,22 | 3,13 | 2,23 |
| 5 | 512350 | 100 | 7,63 | 1,42 | 3,18 |

Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.

| profilo | fronte davvero più debole % |
|---|---|
| metodico | 93,9 |
| diretto | 49,8 |
| attendista | 44,7 |
| difensore | 98 |
| aggiratore | 88,8 |
| prudente | 96,3 |
| manovriero | 92,3 |
| principiante | 48,4 |
| distratto | 81,7 |
| difende_fermo | 94,3 |
| ordini_per_dodici_giornate | 53,3 |
| specchio | 45,2 |

## I bivi

Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.

### fronte_del_terzo_anno

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | guado | 65,8 | 24,5 | 9,7 | 4,09 | 2 | 42,4 | 109 | 261 | 86,5 | 0 | 59,2 | 48 | 91,8 | 5 | 89 | 7 |
| metodico | istmo | 65,9 | 24,3 | 9,7 | 4,13 | 4,3 | 42,9 | 109,5 | 261 | 87,9 | 0 | 60 | 49 | 93,3 | 5 | 91 | 7 |
| metodico | pianura_lunga | 66,7 | 23,9 | 9,4 | 4,12 | 1,8 | 43,4 | 109,5 | 261 | 87,8 | 0 | 62,8 | 49 | 92,6 | 5 | 90 | 7 |
| diretto | guado | 37 | 62,9 | 0,1 | 3,22 | 0,1 | 41,8 | 126,5 | 102,5 | 51,5 | 0 | 74,8 | 26 | 70,3 | 3 | 38 | 8 |
| diretto | istmo | 35,1 | 64,9 | 0 | 3,18 | 0,1 | 40 | 120,5 | 102,5 | 48,9 | 0 | 73,7 | 25 | 68,2 | 3 | 34 | 7 |
| diretto | pianura_lunga | 37,9 | 62,1 | 0,1 | 3,3 | 0,1 | 42,5 | 129 | 108,5 | 53,9 | 0 | 78,2 | 26 | 80,6 | 3,5 | 42 | 8 |

### notizie

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | sceglie_il_piu_debole | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | non_le_ascolta | 62,5 | 30 | 7,5 | 4,15 | 3,5 | 40,5 | 107 | 261 | 61,7 | 0 | 60,2 | 49 | 91,2 | 5 | 82 | 7 |
| metodico | sceglie_il_piu_forte | 52,7 | 37 | 10,3 | 4 | 9 | 36,2 | 100,5 | 261 | 31,6 | 0 | 59,5 | 51 | 83,9 | 5 | 60 | 7,5 |
| metodico | sempre_lo_stesso_fronte | 60,7 | 30,5 | 8,8 | 4,18 | 8,2 | 40,5 | 101,5 | 261 | 69,3 | 0 | 58,2 | 51 | 89,6 | 5 | 88 | 7 |
| diretto | sceglie_il_piu_debole | 38,6 | 61,4 | 0 | 3,56 | 0,1 | 42 | 118 | 261 | 86,6 | 0 | 81,3 | 27 | 84,6 | 5 | 73 | 8 |
| diretto | non_le_ascolta | 38,6 | 61,4 | 0,1 | 3,26 | 0,2 | 43,6 | 122 | 100,5 | 49 | 0 | 78,6 | 26 | 74,9 | 3,5 | 41 | 7 |
| diretto | sceglie_il_piu_forte | 35,8 | 64,2 | 0 | 3,18 | 0 | 38,9 | 120 | 141 | 18,6 | 0 | 71,7 | 27 | 71,6 | 3 | 39 | 7 |
| diretto | sempre_lo_stesso_fronte | 36 | 64 | 0 | 3,56 | 0,2 | 39,9 | 109 | 261 | 57,6 | 0 | 75,7 | 28 | 71,6 | 5 | 66 | 8 |
| aggiratore | sceglie_il_piu_debole | 52,7 | 42,9 | 4,4 | 3,91 | 0,9 | 39,1 | 121 | 261 | 89,1 | 0 | 92,1 | 29 | 93,2 | 5 | 74 | 8 |
| aggiratore | non_le_ascolta | 51,9 | 45 | 3,1 | 4,09 | 2,2 | 37,3 | 115,5 | 261 | 56,6 | 0 | 93,6 | 29 | 93,9 | 5 | 74 | 8 |
| aggiratore | sceglie_il_piu_forte | 41,3 | 53,5 | 5,1 | 3,89 | 3 | 32,5 | 96,5 | 139,5 | 19,4 | 0 | 92,6 | 27 | 87,6 | 3 | 40 | 9 |
| aggiratore | sempre_lo_stesso_fronte | 49,4 | 47,4 | 3,2 | 4,08 | 1,7 | 37,7 | 109 | 261 | 56,1 | 0 | 93,4 | 29 | 94 | 5 | 68 | 8 |

### chi_resta_in_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuno | 63,5 | 24,2 | 12,4 | 3,96 | 6,6 | 43,8 | 111,5 | 261 | 94,5 | 0 | 58,4 | 50 | 91,8 | 5 | 92 | 7 |
| metodico | non_armata | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | riserva | 59,9 | 22 | 18,1 | 3,52 | 0,4 | 44 | 113 | 261 | 96,1 | 0 | 43,3 | 51 | 93,2 | 5 | 88 | 8 |
| diretto | nessuno | 38,6 | 61,4 | 0,1 | 3,26 | 0,2 | 43,6 | 122 | 100,5 | 49 | 0 | 78,6 | 26 | 74,9 | 3,5 | 41 | 7 |
| diretto | non_armata | 39,5 | 60,5 | 0 | 3,39 | 0 | 44,1 | 126,5 | 107 | 49,6 | 0 | 78,2 | 25 | 80,4 | 3 | 44 | 7 |
| diretto | riserva | 36,6 | 63,4 | 0 | 3,22 | 0,1 | 41,6 | 116,5 | 126 | 48,6 | 0 | 73,5 | 25 | 77,9 | 4 | 44 | 7 |

### che_cosa_reclutare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tutte | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | leggere | 60,4 | 27,8 | 11,8 | 4,65 | 8 | 33 | 102 | 261 | 94,7 | 0 | 52 | 50 | 84 | 5 | 87 | 8 |
| metodico | pesanti | 67,4 | 19,6 | 13,1 | 3,35 | 9 | 48,6 | 82,5 | 261 | 94,6 | 0 | 51 | 45 | 85,2 | 5 | 89 | 7 |
| metodico | cavalleria | 30,1 | 60,4 | 9,6 | 2,8 | 11 | 26,7 | 39 | 192,5 | 95 | 0 | 28,8 | 25 | 42,2 | 1 | 4 | 8,5 |
| metodico | nessuna | 32,5 | 54,4 | 13,2 | 0,75 | 83,3 | 29,2 | 4,5 | 255 | 87,3 | 0 | 10,4 | 0 | 9,5 | 0 | 0 | – |
| diretto | tutte | 38,6 | 61,4 | 0,1 | 3,26 | 0,2 | 43,6 | 122 | 100,5 | 49 | 0 | 78,6 | 26 | 74,9 | 3,5 | 41 | 7 |
| diretto | leggere | 16 | 83,8 | 0,2 | 3,81 | 0 | 19 | 72,5 | 125 | 41,6 | 0 | 77,6 | 25 | 50,4 | 2 | 1 | 10 |
| diretto | pesanti | 50 | 50 | 0 | 3,09 | 0,5 | 53 | 139,5 | 261 | 46,5 | 0 | 66,4 | 26 | 81,8 | 5 | 80 | 7 |
| diretto | cavalleria | 11 | 89 | 0 | 2,54 | 9,1 | 14,2 | 39 | 195,5 | 40,5 | 0 | 63,3 | 21 | 10,4 | 1 | 0 | – |
| diretto | nessuna | 29,1 | 70,9 | 0 | 0,55 | 88,4 | 25,8 | 5 | 255 | 82,8 | 0 | 10 | 0 | 0 | 0 | 0 | – |

### quando_spendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | subito | 68,9 | 21,3 | 9,8 | 4 | 4,2 | 45,2 | 109 | 261 | 93,6 | 0 | 61,1 | 46 | 94,1 | 5 | 91 | 7 |
| metodico | distribuito | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | tardi | 66,5 | 26,5 | 7 | 3,61 | 11,9 | 43,7 | 115,5 | 261 | 94,3 | 0 | 46,8 | 44 | 76,8 | 5 | 93 | 7 |

### addestrare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | addestra | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | non_addestra | 71 | 20,9 | 8,1 | 4,21 | 2,6 | 45,5 | 120 | 261 | 92,6 | 0 | 64,4 | 48 | 93,3 | 5 | 99 | 6 |

### come_muoversi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | dritta | 64,9 | 25,9 | 9,1 | 4,15 | 1,5 | 41,3 | 111 | 261 | 91,6 | 0 | 58,4 | 45 | 91,9 | 5 | 92 | 7 |
| metodico | aggira | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | difende | 0 | 0 | 100 | 0 | 100 | – | 166 | 238 | 98 | 0 | 0 | 90 | – | 0 | 0 | – |

### entrare_o_attendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | entra | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | attende | 16 | 33,5 | 50,5 | 2,6 | 15,3 | 36,4 | 116 | 149,5 | 91,6 | 0 | 19 | 90 | 41,2 | 1 | 0 | – |
| diretto | entra | 38,6 | 61,4 | 0,1 | 3,26 | 0,2 | 43,6 | 122 | 100,5 | 49 | 0 | 78,6 | 26 | 74,9 | 3,5 | 41 | 7 |
| diretto | attende | 1,6 | 97,5 | 0,8 | 2,9 | 0 | 15,2 | 59 | 183,5 | 48,2 | 0 | 52,9 | 39 | – | 0 | 0 | – |

### guardia_al_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 69,7 | 29,2 | 1,1 | 4,54 | 1 | 42 | 111,5 | 261 | 92,7 | 0 | 63,8 | 37 | 97,3 | 5 | 97 | 7 |
| metodico | una | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | due | 49,3 | 16 | 34,7 | 3,26 | 1,3 | 47,9 | 108 | 261 | 96 | 0 | 42,9 | 90 | 83,1 | 5 | 62 | 9 |
| diretto | nessuna | 38,6 | 61,4 | 0,1 | 3,26 | 0,2 | 43,6 | 122 | 100,5 | 49 | 0 | 78,6 | 26 | 74,9 | 3,5 | 41 | 7 |
| diretto | una | 38,7 | 61,3 | 0,1 | 3,2 | 0,7 | 44,2 | 133,5 | 105 | 50,6 | 0 | 76,9 | 26 | 78 | 3 | 45 | 8 |
| diretto | due | 38,7 | 61,3 | 0,1 | 3,2 | 0,7 | 44,2 | 133 | 105 | 50,6 | 0 | 76,9 | 26 | 78,3 | 3 | 45 | 8 |

### riprendere_il_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | torna | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | non_torna | 66,1 | 23,6 | 10,2 | 4,12 | 4,3 | 42,7 | 106 | 261 | 93,9 | 0 | 60 | 50 | 91,3 | 5 | 90 | 7 |
| diretto | torna | 38,4 | 61,5 | 0,1 | 3,2 | 0 | 42,5 | 123,5 | 104,5 | 47,4 | 0 | 78 | 26 | 76,1 | 4 | 43 | 7 |
| diretto | non_torna | 38,6 | 61,4 | 0,1 | 3,26 | 0,2 | 43,6 | 122 | 100,5 | 49 | 0 | 78,6 | 26 | 74,9 | 3,5 | 41 | 7 |

### quanti_gruppi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_riunisce | 68,5 | 22,7 | 8,8 | 4,48 | 2,9 | 38,3 | 109 | 261 | 93,2 | 0 | 61,1 | 47 | 92,4 | 5 | 93 | 7 |
| metodico | uno | 65,1 | 34,9 | 0 | 3,04 | 4,5 | 61,7 | 115 | 261 | 91,6 | 0 | 65,3 | 41 | 78,9 | 5 | 98 | 6,5 |
| metodico | due | 55,3 | 32,4 | 12,3 | 3,16 | 1,8 | 49,9 | 110 | 261 | 91,9 | 0 | 45,5 | 48 | 86,2 | 5 | 81 | 7 |
| metodico | tre | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| diretto | non_riunisce | 41,5 | 58,3 | 0,2 | 4,81 | 0 | 31,2 | 117,5 | 261 | 51,5 | 0 | 76,8 | 29 | 76,7 | 5 | 75 | 8 |
| diretto | uno | 38,6 | 61,4 | 0,1 | 3,26 | 0,2 | 43,6 | 122 | 100,5 | 49 | 0 | 78,6 | 26 | 74,9 | 3,5 | 41 | 7 |
| diretto | due | 39,6 | 60,2 | 0,2 | 4,44 | 0 | 30,8 | 111 | 261 | 42 | 0 | 74,8 | 28 | 82,2 | 5 | 68 | 9 |
| diretto | tre | 41,5 | 58,3 | 0,2 | 4,79 | 0 | 31,4 | 118 | 261 | 51,5 | 0 | 76,8 | 29 | 76,7 | 5 | 75 | 8 |

### ritirarsi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | a_meta_delle_forze | 55,4 | 7,5 | 7,9 | 3,4 | 3,9 | 44,3 | 116,5 | 261 | 88,9 | 0 | 54,9 | 37 | 85,5 | 5 | 69 | 8 |
| metodico | a_tre_quarti | 51,2 | 3,3 | 2,4 | 3,16 | 0,6 | 49,8 | 132 | 261 | 94,1 | 0 | 58,1 | 34 | 75,7 | 5 | 76 | 8 |

### riordinare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | riordina | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | non_riordina | 57,2 | 30,9 | 11,9 | 3,91 | 4,9 | 37,4 | 106 | 261 | 93,8 | 0 | 50,3 | 47 | 84,6 | 5 | 78 | 9 |

### resa_in_battaglia

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | di_serie | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | mai | 66,5 | 25 | 8,5 | 3,13 | 5,5 | 62,2 | 117 | 261 | 90,4 | 0 | 53 | 40 | 95,9 | 5 | 94 | 8 |
| metodico | a_un_quarto_delle_perdite | 57,7 | 29,5 | 12,8 | 5,04 | 9 | 24,6 | 109 | 261 | 90,8 | 0 | 57,5 | 49 | 86 | 5 | 78 | 8 |
| diretto | di_serie | 38,6 | 61,4 | 0,1 | 3,26 | 0,2 | 43,6 | 122 | 100,5 | 49 | 0 | 78,6 | 26 | 74,9 | 3,5 | 41 | 7 |
| diretto | mai | 48,6 | 51,4 | 0 | 2,73 | 0 | 68,3 | 115,5 | 261 | 46,5 | 0 | 83,4 | 28 | 88 | 5 | 88 | 8 |
| diretto | a_un_quarto_delle_perdite | 22,5 | 77,4 | 0,1 | 4,19 | 0 | 17,7 | 76,5 | 133 | 43,1 | 0 | 61,9 | 25 | 46,4 | 2 | 4 | 8,5 |

### come_combattere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tattico | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | manovriero | 66,5 | 22,2 | 11,2 | 4,17 | 3,6 | 41,5 | 117,5 | 261 | 92,3 | 0 | 59,9 | 47 | 90,6 | 5 | 95 | 7 |

### secondo_fronte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 72,7 | 14,8 | 12,5 | 3,36 | 4,8 | 44,7 | 114 | 261 | 95,4 | 0 | 39,8 | 38 | 91,7 | 5 | 89 | 7 |
| metodico | insieme | 49,6 | 40,5 | 10 | 3,78 | 0,7 | 40,9 | 111 | 261 | 92,5 | 0 | 90,8 | 38 | 90 | 5 | 70 | 9 |
| metodico | dopo_comunque | 49,6 | 42,1 | 8,2 | 4,43 | 6 | 41,4 | 111 | 261 | 93,1 | 0 | 75,1 | 56 | 81,3 | 5 | 82 | 7,5 |
| metodico | dopo_se_alla_pari | 62,9 | 27,3 | 9,9 | 4,25 | 4,5 | 41,5 | 103,5 | 261 | 93,7 | 0 | 60,7 | 52 | 88,7 | 5 | 87 | 7 |
| metodico | dopo_se_in_forze | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | dopo_se_al_doppio | 66,6 | 23,2 | 10,2 | 4,02 | 4,2 | 43 | 109 | 261 | 93,7 | 0 | 59,3 | 49 | 91 | 5 | 90 | 7 |
| diretto | mai | 58,4 | 38,8 | 2,9 | 2,69 | 1,6 | 50,5 | 127 | 214 | 45,5 | 0 | 42,7 | 24 | 82,1 | 4,5 | 50 | 8 |
| diretto | insieme | 42,6 | 57,3 | 0,1 | 3,22 | 0,3 | 44,8 | 136 | 91 | 59 | 0 | 94,1 | 20 | 85,7 | 4 | 38 | 9 |
| diretto | dopo_comunque | 38,6 | 61,4 | 0,1 | 3,26 | 0,2 | 43,6 | 122 | 100,5 | 49 | 0 | 78,6 | 26 | 74,9 | 3,5 | 41 | 7 |
| diretto | dopo_se_alla_pari | 46,5 | 49,7 | 3,8 | 3,02 | 0,2 | 44,3 | 123,5 | 261 | 51,7 | 0 | 53,1 | 26 | 81 | 5 | 59 | 9 |
| diretto | dopo_se_in_forze | 48,1 | 47,9 | 4 | 2,93 | 0,1 | 44,6 | 122,5 | 261 | 51,2 | 0 | 48,7 | 25 | 82,4 | 5 | 60 | 9 |
| diretto | dopo_se_al_doppio | 49,4 | 46,6 | 4 | 2,89 | 0,1 | 45 | 124 | 261 | 51,1 | 0 | 48 | 25 | 82,7 | 5 | 59 | 9 |

### difesa_di_un_territorio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | con_tutto | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | con_la_riserva | 55,4 | 36,1 | 8,5 | 3,46 | 5,1 | 44,9 | 106 | 261 | 91,4 | 0 | 52 | 30 | 0,4 | 5 | 94 | 7 |
| metodico | non_difende | 55,4 | 36,1 | 8,5 | 3,46 | 5,1 | 44,9 | 106 | 261 | 91,4 | 0 | 52 | 30 | 0,4 | 5 | 94 | 7 |
| diretto | con_tutto | 38,6 | 61,4 | 0,1 | 3,26 | 0,2 | 43,6 | 122 | 100,5 | 49 | 0 | 78,6 | 26 | 74,9 | 3,5 | 41 | 7 |
| diretto | con_la_riserva | 32,9 | 67 | 0,1 | 3,52 | 0,1 | 40,6 | 107,5 | 261 | 52,4 | 0 | 79,5 | 26 | 0 | 5 | 71 | 9 |
| diretto | non_difende | 32,9 | 67 | 0,1 | 3,52 | 0,1 | 40,6 | 107,5 | 261 | 52,4 | 0 | 79,5 | 26 | 0 | 5 | 71 | 9 |

### chiamata_dalla_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| prudente | mai | 44,6 | 29,9 | 11,7 | 2,53 | 5,1 | 38,8 | 136 | 261 | 97,4 | 0 | 22,8 | 25 | 43 | 5 | 56 | 9 |
| prudente | subito | 44,4 | 30,2 | 11,5 | 2,39 | 7,2 | 38,6 | 128,5 | 261 | 97,7 | 0 | 12,9 | 25 | 14,3 | 5 | 65 | 9 |
| prudente | dopo_una_sconfitta | 42,5 | 25,2 | 9,4 | 2,83 | 5,2 | 30,6 | 129,5 | 202,5 | 96,1 | 0 | 20,8 | 25 | 28,6 | 3,5 | 48 | 8 |

### difficolta

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | facile | 71,9 | 20,6 | 7,5 | 3,56 | 0,8 | 42,4 | 112 | 225 | 94,6 | 0 | 34,4 | 29 | 93,6 | 5 | 99,3 | 6 |
| metodico | media | 65,5 | 24,4 | 10,2 | 4,07 | 4,3 | 43,7 | 111 | 261 | 93,7 | 0 | 59,3 | 49 | 91,1 | 5 | 92,7 | 7 |
| metodico | difficile | 55,5 | 35,7 | 8,8 | 4,22 | 5,2 | 36,3 | 98 | 269 | 92,9 | 0 | 64,8 | 51 | 82 | 5 | 54 | 8 |
| diretto | facile | 48 | 52 | 0 | 3,19 | 0,3 | 38,8 | 126,5 | 225 | 57,8 | 0 | 61,6 | 26 | 96,6 | 5 | 100 | 6 |
| diretto | media | 38 | 62 | 0 | 3,21 | 0,1 | 43 | 127 | 102 | 49,8 | 0 | 77,1 | 26 | 77,4 | 3 | 41,3 | 8 |
| diretto | difficile | 21,1 | 78,8 | 0,1 | 3,16 | 0 | 24 | 72 | 244 | 44 | 0 | 61,6 | 23 | 36,8 | 1 | 11,3 | 7 |
| manovriero | facile | 74,4 | 17,3 | 8,3 | 2,61 | 3,2 | 59,5 | 106 | 225 | 90,1 | 0 | 25,4 | 25 | 100 | 5 | 100 | 6 |
| manovriero | media | 71,7 | 19,9 | 8,4 | 3,26 | 3,9 | 64,8 | 106,5 | 261 | 91,6 | 0 | 61,2 | 42 | 96,6 | 5 | 99 | 7 |
| manovriero | difficile | 62,5 | 30,3 | 7,1 | 3,38 | 4,8 | 59 | 99 | 269 | 91,9 | 0 | 65,7 | 43 | 88,8 | 5 | 71,7 | 8 |
| principiante | facile | 66,8 | 31,3 | 1,9 | 5,04 | 2,5 | 21,2 | 112 | 225 | 57,3 | 0 | 25,6 | 32 | 74,4 | 5 | 88,7 | 7 |
| principiante | media | 49,3 | 47,7 | 3,1 | 5,37 | 2,2 | 18,1 | 84 | 178 | 48,2 | 0 | 41,4 | 37 | 64,9 | 3 | 37,7 | 8 |
| principiante | difficile | 33 | 64,3 | 2,8 | 5,18 | 3,1 | 12,3 | 54 | 265 | 39,6 | 0 | 37,8 | 34 | 49 | 0 | 6,3 | 6 |
| distratto | facile | 68,2 | 23,8 | 8 | 3,46 | 2,8 | 39 | 108 | 225 | 86,9 | 0 | 34,4 | 38 | 85,5 | 5 | 100 | 6 |
| distratto | media | 59,9 | 31,4 | 8,7 | 3,92 | 5 | 39,6 | 105,5 | 261 | 82,2 | 0 | 55,3 | 51 | 77,9 | 5 | 82 | 8 |
| distratto | difficile | 48,2 | 42,7 | 9,1 | 3,91 | 6,5 | 33 | 83 | 231,5 | 79,8 | 0 | 59,4 | 53 | 68,9 | 3 | 32,3 | 8 |

### guardia_in_difesa

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 68,2 | 22,4 | 9,4 | 4,26 | 4,2 | 42,8 | 106,5 | 261 | 93,1 | 0 | 61,9 | 48 | 95 | 5 | 91 | 7 |
| metodico | una | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | due | 65,1 | 22,5 | 12,3 | 4,06 | 4,3 | 44 | 115,5 | 261 | 93,6 | 0 | 59,9 | 50 | 90,4 | 5 | 88 | 7 |
| principiante | nessuna | 50,2 | 46,7 | 3,1 | 5,43 | 1,5 | 18 | 85,5 | 172,5 | 48,3 | 0 | 42,2 | 38 | 64,4 | 3 | 40 | 9 |
| principiante | una | 45,8 | 50,3 | 3,9 | 5,17 | 2,2 | 17,1 | 81,5 | 169 | 46 | 0 | 38,2 | 35 | 46,5 | 2 | 34 | 8 |
| principiante | due | 41,9 | 53,3 | 4,8 | 5,13 | 2,5 | 16,7 | 80 | 157,5 | 43,6 | 0 | 35,4 | 34 | 37,5 | 2 | 24 | 8 |

### con_le_reclute

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | apre | 65,5 | 24 | 10,5 | 4,09 | 3,6 | 42,9 | 108,5 | 261 | 93,8 | 0 | 59,4 | 50 | 91,8 | 5 | 90 | 7 |
| metodico | in_forze | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | attende | 67,4 | 20 | 12,6 | 3,9 | 10,7 | 44,3 | 105,5 | 261 | 93,3 | 0 | 57,8 | 49 | 92,1 | 5 | 91 | 7 |
| diretto | apre | 38,6 | 61,4 | 0,1 | 3,26 | 0,2 | 43,6 | 122 | 100,5 | 49 | 0 | 78,6 | 26 | 74,9 | 3,5 | 41 | 7 |
| diretto | in_forze | 41,2 | 54,7 | 4,1 | 3,17 | 15,7 | 41,4 | 113,5 | 130,5 | 50,1 | 0 | 67,3 | 29 | 75,9 | 4 | 46 | 7,5 |
| diretto | attende | 41,5 | 54,1 | 4,3 | 3,17 | 17,6 | 41,2 | 112,5 | 137 | 47,5 | 0 | 66,2 | 29 | 77,1 | 4 | 47 | 8 |

### senza_viveri

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | raccoglie | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | prosegue | 63,3 | 27,3 | 9,4 | 4 | 3,6 | 41 | 112,5 | 261 | 91,3 | 0 | 58,2 | 48 | 87,4 | 5 | 84 | 7 |
| attendista | raccoglie | 4,3 | 80,4 | 15,2 | 2,43 | 15,4 | 13,7 | 75 | 190 | 44,6 | 0 | 1,7 | 28 | 5,9 | 0 | 0 | – |
| attendista | prosegue | 2,8 | 80,6 | 16,6 | 2,53 | 14,3 | 12,5 | 73 | 202 | 43,8 | 0 | 1,1 | 29 | 0 | 0 | 0 | – |

### come_si_difende

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | va_al_campo | 66 | 23,7 | 10,3 | 4,1 | 4,2 | 42,9 | 108 | 261 | 93,7 | 0 | 60,1 | 50 | 91,5 | 5 | 90 | 7 |
| metodico | resta | 55,1 | 29,7 | 15,1 | 3,6 | 3,9 | 42,2 | 111,5 | 261 | 94,2 | 0 | 45,7 | 49 | 49,5 | 5 | 82 | 8 |
| principiante | va_al_campo | 48,4 | 48,1 | 3,6 | 5,32 | 3,1 | 18,3 | 87,5 | 175 | 45,4 | 0 | 41,2 | 37 | 56,8 | 3 | 39 | 8 |
| principiante | resta | 37,8 | 51,5 | 10,7 | 4,63 | 5,4 | 15,9 | 86,5 | 169 | 41,4 | 0 | 28,8 | 35 | 31,9 | 2 | 27 | 7 |

### scorte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_ne_compra | 65,5 | 24,4 | 10,2 | 4,07 | 4,3 | 43,7 | 111 | 261 | 93,7 | 0 | 59,3 | 49 | 91,1 | 5 | 92,7 | 7 |
| metodico | le_compra | 63,9 | 25,3 | 10,7 | 3,93 | 6,7 | 43,1 | 113 | 261 | 94 | 0 | 57,2 | 49 | 91,6 | 5 | 90 | 8 |
| attendista | non_ne_compra | 6,4 | 77,8 | 15,8 | 2,72 | 8 | 15,3 | 69 | 185 | 42,5 | 0 | 3 | 27 | 23,5 | 0 | 0 | – |
| attendista | le_compra | 4,5 | 80,9 | 14,6 | 2,46 | 16,1 | 13,6 | 74 | 190 | 44,6 | 0 | 1,9 | 28 | 23,7 | 0 | 0 | – |
| aggiratore | non_ne_compra | 54,6 | 39,3 | 6,1 | 3,86 | 0,6 | 40,4 | 119 | 261 | 89,5 | 0 | 94,5 | 32 | 93,8 | 5 | 74,7 | 8 |
| aggiratore | le_compra | 53,9 | 41,1 | 5 | 3,88 | 1 | 39,7 | 119 | 261 | 88,4 | 0 | 92,2 | 30 | 92,7 | 5 | 75 | 8 |
| prudente | non_ne_compra | 42,3 | 27,2 | 6,6 | 2,8 | 4,8 | 32 | 132,5 | 223 | 95,4 | 0 | 21,2 | 24 | 32,4 | 4 | 49,7 | 9 |
| prudente | le_compra | 43,1 | 25,4 | 9,5 | 2,8 | 6 | 31,2 | 133 | 261 | 96,4 | 0 | 21,1 | 25 | 30,6 | 5 | 51,7 | 9 |
| manovriero | non_ne_compra | 68,8 | 21,6 | 9,6 | 3,19 | 3,3 | 63,8 | 104,5 | 261 | 92,9 | 0 | 57,2 | 42 | 96,1 | 5 | 94,3 | 7 |
| manovriero | le_compra | 71,7 | 19,9 | 8,4 | 3,26 | 3,9 | 64,8 | 106,5 | 261 | 91,6 | 0 | 61,2 | 42 | 96,6 | 5 | 99 | 7 |
| principiante | non_ne_compra | 49,3 | 47,7 | 3,1 | 5,37 | 2,2 | 18,1 | 84 | 178 | 48,2 | 0 | 41,4 | 37 | 64,9 | 3 | 37,7 | 8 |
| principiante | le_compra | 52,7 | 44,6 | 2,7 | 5,48 | 2 | 19,6 | 87 | 197,5 | 50,3 | 0 | 43,7 | 37 | 66,9 | 4 | 45,3 | 8 |

### marcia_forzata

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 65,8 | 24,2 | 10 | 4,09 | 4,5 | 43,3 | 109 | 261 | 93,6 | 0 | 60 | 49 | 91 | 5 | 93 | 7 |
| metodico | per_riprendere | 65,8 | 24,2 | 10 | 4,1 | 4,5 | 43,2 | 109 | 261 | 93,5 | 0 | 60 | 49 | 91 | 5 | 93 | 7 |
| metodico | sempre | 60,8 | 28,9 | 10,3 | 3,96 | 5,4 | 38,8 | 113 | 261 | 92,5 | 0 | 52,2 | 42 | 92,9 | 5 | 82,5 | 8 |
| aggiratore | mai | 53,8 | 41,4 | 4,7 | 3,91 | 1,1 | 39,6 | 119 | 261 | 88,1 | 0 | 91,9 | 30 | 93,2 | 5 | 73 | 8 |
| aggiratore | per_riprendere | 53,9 | 41,4 | 4,7 | 3,91 | 1,1 | 39,6 | 119 | 261 | 88,1 | 0 | 91,9 | 30 | 93,2 | 5 | 73 | 8 |
| aggiratore | sempre | 51,9 | 36,1 | 12 | 3,59 | 1,7 | 37,8 | 118 | 261 | 90,3 | 0 | 92,5 | 30 | 97,8 | 5 | 52,5 | 9 |
| manovriero | mai | 71,6 | 19,8 | 8,6 | 3,27 | 3,4 | 65 | 107,5 | 261 | 92,2 | 0 | 61,5 | 42 | 96,5 | 5 | 99 | 7 |
| manovriero | per_riprendere | 71,6 | 19,8 | 8,6 | 3,27 | 3,4 | 65 | 107,5 | 261 | 92,2 | 0 | 61,5 | 42 | 96,5 | 5 | 99 | 7 |
| manovriero | sempre | 66,9 | 25,4 | 7,6 | 3,25 | 3,8 | 61,7 | 105,5 | 261 | 93,9 | 0 | 56,2 | 38 | 96,1 | 5 | 94,5 | 7 |
| principiante | mai | 48,5 | 48,1 | 3,4 | 5,33 | 2,4 | 17,8 | 84 | 171 | 46,7 | 0 | 41 | 37 | 63,3 | 3 | 36 | 9 |
| principiante | per_riprendere | 48,5 | 48,1 | 3,4 | 5,33 | 2,4 | 17,8 | 84 | 171 | 46,7 | 0 | 41 | 37 | 63,3 | 3 | 36 | 9 |
| principiante | sempre | 44,4 | 52,2 | 3,3 | 5,32 | 2,1 | 15,4 | 72,5 | 182,5 | 46,7 | 0 | 37,3 | 33 | 62 | 2 | 30 | 8 |

### acquisizioni

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 65,8 | 24,2 | 10 | 4,03 | 7,5 | 44,1 | 106 | 261 | 94,3 | 0 | 54,7 | 48 | 85,1 | 5 | 91,5 | 7 |
| metodico | tutte | 65,3 | 24,6 | 10,1 | 4,05 | 4,3 | 42,9 | 117 | 261 | 93,8 | 0 | 59,3 | 49 | 90,8 | 5 | 92 | 7 |
| metodico | tre | 65,8 | 24,2 | 10 | 4,09 | 4,5 | 43,3 | 109 | 261 | 93,6 | 0 | 60 | 49 | 91 | 5 | 93 | 7 |
| metodico | stazioni_e_staffette | 66,7 | 23,7 | 9,6 | 4,16 | 4,8 | 43 | 107 | 261 | 94 | 0 | 60,1 | 49 | 91 | 5 | 92,5 | 7 |
| metodico | corpo_permanente | 64,9 | 22,9 | 12,2 | 3,98 | 7,6 | 44,4 | 113 | 261 | 94,5 | 0 | 57,4 | 51 | 83,3 | 5 | 91,5 | 7 |
| metodico | ferro_ordinario | 64,7 | 24,3 | 11 | 4,07 | 5,1 | 43,1 | 108 | 261 | 94,7 | 0 | 57 | 49 | 81,8 | 5 | 92 | 7 |
| metodico | carico_animale | 64,9 | 24,7 | 10,5 | 4,09 | 5 | 43,8 | 114 | 261 | 94 | 0 | 59,1 | 49 | 81,9 | 5 | 92 | 7 |
| metodico | cavalleria_montata | 66,2 | 22,9 | 10,9 | 4,12 | 5,2 | 44,2 | 115 | 261 | 94,2 | 0 | 59,7 | 50 | 82 | 5 | 92 | 6 |
| principiante | nessuna | 48,5 | 48,1 | 3,4 | 5,33 | 2,4 | 17,8 | 84 | 171 | 46,7 | 0 | 41 | 37 | 63,3 | 3 | 36 | 9 |
| principiante | tutte | 50 | 47,2 | 2,8 | 5,46 | 2,2 | 18,6 | 80 | 168,5 | 46,3 | 0 | 44,6 | 37 | 73,9 | 3 | 31,5 | 8 |
| principiante | tre | 51,3 | 44,9 | 3,8 | 5,47 | 2,1 | 18,9 | 82,5 | 188 | 45,9 | 0 | 43,9 | 38 | 76,1 | 3 | 40 | 9 |
| principiante | stazioni_e_staffette | 50,9 | 46,2 | 2,9 | 5,45 | 2 | 19 | 82,5 | 176 | 46 | 0 | 45,6 | 38 | 74,1 | 3 | 32 | 8,5 |
| principiante | corpo_permanente | 48 | 48,5 | 3,5 | 5,33 | 2,5 | 17,6 | 83 | 171 | 46,4 | 0 | 40,8 | 37 | 62,9 | 3 | 35 | 9 |
| principiante | ferro_ordinario | 48,5 | 48,1 | 3,4 | 5,33 | 2,4 | 17,8 | 84 | 171 | 46,5 | 0 | 41 | 37 | 63,2 | 3 | 36 | 9 |
| principiante | carico_animale | 49,7 | 47,1 | 3,1 | 5,32 | 2,3 | 18,9 | 85 | 165 | 48,2 | 0 | 42,1 | 37 | 65,7 | 3 | 33,5 | 8 |
| principiante | cavalleria_montata | 48,5 | 48,1 | 3,4 | 5,33 | 2,4 | 17,8 | 84 | 171 | 46,5 | 0 | 41 | 37 | 63,2 | 3 | 36 | 9 |

### rinforzare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 65,1 | 23,9 | 11 | 4,01 | 5,7 | 43,3 | 111 | 261 | 93,9 | 0 | 59 | 49 | 92 | 5 | 90 | 7 |
| metodico | chi_resta | 65,2 | 24,2 | 10,6 | 4,02 | 5,6 | 43,5 | 111 | 261 | 93,9 | 0 | 59 | 49 | 91,8 | 5 | 90,3 | 7 |
| principiante | mai | 48,5 | 48,6 | 2,9 | 5,36 | 2,2 | 18 | 84 | 177 | 48,1 | 0 | 40,7 | 36 | 62,8 | 3 | 36 | 8 |
| principiante | chi_resta | 48,7 | 48,3 | 3 | 5,36 | 2,2 | 18,1 | 84 | 175 | 48,3 | 0 | 41,1 | 36 | 63,3 | 3 | 36,3 | 8 |
| difende_fermo | mai | 58,8 | 28,5 | 12,7 | 3,73 | 5,4 | 43,1 | 114 | 261 | 94,1 | 0 | 49 | 47 | 77 | 5 | 83,7 | 8 |
| difende_fermo | chi_resta | 59,2 | 27,8 | 13 | 3,73 | 5,5 | 43,4 | 115,5 | 261 | 94,1 | 0 | 49,5 | 48 | 78,4 | 5 | 84,2 | 8 |

### fortificare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 65,2 | 24,2 | 10,6 | 4,02 | 5,6 | 43,5 | 111 | 261 | 93,9 | 0 | 59 | 49 | 91,8 | 5 | 90,3 | 7 |
| metodico | una_per_inverno | 65,3 | 24,6 | 10,1 | 4,04 | 5,8 | 43,6 | 112,5 | 261 | 93,6 | 0 | 60 | 47 | 96,3 | 5 | 89,7 | 7 |
| prudente | mai | 43 | 26,1 | 9,2 | 2,81 | 5,7 | 31,3 | 132 | 261 | 96,4 | 0 | 21 | 25 | 28,7 | 5 | 50,3 | 9 |
| prudente | una_per_inverno | 42,1 | 25 | 10,7 | 2,98 | 4,2 | 31,7 | 130 | 192 | 96,1 | 0 | 22,3 | 24 | 35,9 | 4 | 44,5 | 9 |
| difende_fermo | mai | 55,5 | 29,1 | 15,5 | 3,5 | 5 | 43,2 | 116,5 | 261 | 94,4 | 0 | 46,7 | 48 | 55,1 | 5 | 83,3 | 8 |
| difende_fermo | una_per_inverno | 59,2 | 27,8 | 13 | 3,73 | 5,5 | 43,4 | 115,5 | 261 | 94,1 | 0 | 49,5 | 48 | 78,4 | 5 | 84,2 | 8 |

### presidiare_la_fortezza

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| difende_fermo | la_sola_guarnigione | 57,1 | 31 | 11,9 | 4,15 | 3,9 | 42,5 | 119,5 | 261 | 94,2 | 0 | 52,1 | 51 | 61,1 | 5 | 80,5 | 8 |
| difende_fermo | un_gruppo_dentro | 59 | 28,1 | 13 | 3,78 | 4 | 42,8 | 117 | 261 | 94,1 | 0 | 48,6 | 47 | 77,8 | 5 | 85,5 | 8 |

### assediare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | assalta | 64,9 | 25,1 | 10 | 4,13 | 4,3 | 42,8 | 118 | 261 | 93,6 | 0 | 59,6 | 47 | 91,4 | 5 | 88,5 | 7 |
| metodico | blocca | 65,8 | 24,2 | 10 | 4,09 | 4,5 | 43,3 | 109 | 261 | 93,6 | 0 | 60 | 49 | 91 | 5 | 93 | 7 |
| manovriero | assalta | 71,5 | 20 | 8,4 | 3,36 | 3,2 | 64 | 107 | 261 | 92,2 | 0 | 61,8 | 41 | 96,1 | 5 | 99 | 7 |
| manovriero | blocca | 71,6 | 19,8 | 8,6 | 3,27 | 3,4 | 65 | 107,5 | 261 | 92,2 | 0 | 61,5 | 42 | 96,5 | 5 | 99 | 7 |
| principiante | assalta | 48,5 | 48,1 | 3,4 | 5,33 | 2,4 | 17,8 | 84 | 171 | 46,7 | 0 | 41 | 37 | 63,3 | 3 | 36 | 9 |
| principiante | blocca | 49,1 | 47,4 | 3,5 | 5,26 | 2,5 | 17,7 | 87 | 180,5 | 47,8 | 0 | 41,6 | 38 | 62,7 | 3 | 38,5 | 9 |

### partita_lunga

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | media | 68,1 | 20,3 | 11,7 | 4,41 | 3,8 | 47,3 | 234,5 | 0 | 95,5 | 0 | 67,1 | 52 | 91,4 | 10 | 100 | 7 |
| metodico | facile | 71,9 | 17,6 | 10,5 | 3,89 | 0,7 | 43,4 | 228,5 | 0 | 96,9 | 0 | 40,5 | 35 | 93,9 | 10 | 100 | 6 |
| prudente | media | 40,1 | 31,9 | 11,1 | 2,71 | 13,3 | 37,3 | 369,5 | 0 | 97,8 | 0,1 | 23,1 | 25 | 36,5 | 10 | 93 | 10 |
| prudente | facile | 52,3 | 29,2 | 8,3 | 2,34 | 21,2 | 38,3 | 325,5 | 0 | 98,5 | 0 | 6,3 | 26 | 39,5 | 10 | 97 | 8 |
| manovriero | media | 70,4 | 18,9 | 10,7 | 3,55 | 2,3 | 67,4 | 200,5 | 0 | 95,8 | 0 | 63,5 | 45 | 94 | 10 | 100 | 7 |
| manovriero | facile | 72,5 | 14,5 | 12,9 | 2,88 | 1,7 | 61,1 | 195,5 | 0 | 94,9 | 0 | 31,7 | 30 | 95,7 | 10 | 100 | 6 |
| principiante | media | 42,3 | 51,6 | 6,1 | 5,96 | 4,1 | 15,9 | 166 | 198,5 | 39,1 | 0 | 38,8 | 37 | 61,4 | 7 | 70 | 10 |
| principiante | facile | 67,8 | 23,6 | 8,6 | 5,55 | 2,1 | 23,7 | 336,5 | 0 | 64,6 | 0 | 28,1 | 32 | 79,6 | 10 | 100 | 8 |
| difende_fermo | media | 58,3 | 27,2 | 14,5 | 4,28 | 3,9 | 48,3 | 214,5 | 0 | 96 | 0 | 52,2 | 49 | 66,7 | 10 | 98 | 8 |
| difende_fermo | facile | 69,1 | 19,6 | 11,3 | 3,77 | 0,2 | 42,8 | 224,5 | 0 | 97,4 | 0 | 37,3 | 33 | 66,7 | 10 | 100 | 6 |

### passaggio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | rinvia | 68,3 | 19,8 | 12 | 4,4 | 3,7 | 47,7 | 236 | 0 | 95,5 | 0 | 66,8 | 51 | 91,5 | 10 | 100 | 7 |
| metodico | passa | 71 | 18 | 11 | 4,29 | 4 | 50,5 | 274 | 0 | 95,2 | 0 | 66,8 | 51 | 93,4 | 10 | 100 | 8 |
| metodico | passa_e_si_ferma | 69,2 | 20,3 | 10,6 | 4,46 | 3,6 | 46,8 | 229 | 0 | 95,7 | 0 | 65,5 | 53 | 90,3 | 10 | 100 | 8 |
| principiante | rinvia | 43,5 | 50,8 | 5,7 | 5,98 | 3,5 | 16,7 | 152,5 | 186,5 | 42,1 | 0 | 40,2 | 37 | 71,6 | 8 | 66,5 | 10 |
| principiante | passa | 45,2 | 49,2 | 5,6 | 5,89 | 3,5 | 17,5 | 183,5 | 91,5 | 41,5 | 0 | 40,8 | 37 | 73,2 | 9 | 69 | 10 |
| principiante | passa_e_si_ferma | 43,5 | 50,8 | 5,7 | 5,98 | 3,5 | 16,7 | 152,5 | 186,5 | 42,1 | 0 | 40,2 | 37 | 71,6 | 8 | 66,5 | 10 |
| difende_fermo | rinvia | 57,8 | 27,4 | 14,7 | 4,24 | 3,6 | 49,1 | 216,5 | 0 | 95,3 | 0 | 52,7 | 49 | 68,7 | 10 | 98,5 | 8 |
| difende_fermo | passa | 62,5 | 25,5 | 12,1 | 4,3 | 3,8 | 52,3 | 273,5 | 0 | 93,6 | 0 | 55,9 | 50 | 70,9 | 10 | 99,5 | 8 |
| difende_fermo | passa_e_si_ferma | 59,2 | 27 | 13,8 | 4,35 | 3,4 | 49,2 | 230 | 0 | 95,1 | 0 | 55,2 | 51 | 68,2 | 10 | 99,5 | 8 |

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

