# Rapporto di bilanciamento

Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). Codice al commit `e623db3`, valori 0.23.0, modalità a sciami. Piano: 12 profili per 200 semi per 10 anni nel tronco, 24 bivi; 19900 corse in tutto. Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.

Una «campagna» è un fronte dell'anno che si è combattuto: quelli che il giocatore apre e quelli in cui difende un territorio preso. Le percentuali delle campagne sono sul loro numero; quelle delle battaglie sulle battaglie concluse. «Decise» sono le campagne finite per presa, per annientamento o perché l'avversario ha ritirato un contrattacco battuto; «richiamo» è la ritirata del giocatore. Le giornate di una campagna vanno da quella con cui il fronte si apre a quella in cui si conclude. Le forze sono in atomi delle formazioni armate, le unità sono le formazioni armate.

## Come finiscono le campagne, per profilo

| profilo | campagne | vinte % | perse % | inverno % | richiamo % | vinte per presa % | perse per presa % | giornate (mediana) | giornate delle decise | ferme |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 2177 | 64,5 | 21,8 | 13,7 | 0 | 35,6 | 10,1 | 22 | 21 | 0 |
| diretto | 2752 | 52,6 | 47,4 | 0 | 0 | 36,1 | 2,4 | 16 | 16 | 0 |
| attendista | 2018 | 2,7 | 87,8 | 9,5 | 0 | 0 | 28 | 28 | 26 | 0 |
| difensore | 2000 | 0 | 2 | 98 | 0 | 0 | 2 | 90 | 20 | 0 |
| aggiratore | 2960 | 54,7 | 39 | 6,2 | 0 | 30,1 | 5,5 | 18 | 18 | 0 |
| prudente | 2157 | 47,2 | 20,8 | 7,4 | 24,6 | 24,9 | 17,3 | 23 | 23 | 0 |
| manovriero | 2027 | 66,8 | 23,1 | 10 | 0 | 39,6 | 9 | 20 | 19 | 0 |
| principiante | 2552 | 43,1 | 55,3 | 1,6 | 0 | 23,6 | 25,9 | 24 | 24 | 0 |
| distratto | 2370 | 58,6 | 32,8 | 8,6 | 0 | 33,2 | 15,6 | 24 | 23 | 0 |
| difende_fermo | 2305 | 58,5 | 25,4 | 16,1 | 0 | 35,1 | 14,9 | 22 | 21 | 0 |
| ordini_per_dodici_giornate | 2000 | 0 | 20 | 80 | 0 | 0 | 18 | 90 | 30,5 | 0 |
| specchio | 2000 | 10 | 0 | 90 | 0 | 8 | 0 | 90 | 17 | 0 |

## Il mondo, per profilo

I fronti dell'anno sono quelli che il giocatore apre e quelli che l'avversario apre contro un territorio preso (il contrattacco). Le giornate di guerra sono le giornate dell'anno in cui almeno un fronte era aperto. Una corsa finisce quando il regno avversario è vinto: l'ultimo anno di una corsa è l'ultimo giocato.

| profilo | fronti per anno | anni con due fronti % | giornate di guerra (mediana) | fronti aperti dal giocatore | territorio preso % | presi senza difesa | contrattacchi ogni 100 anni | respinti % | senza difensori % | rapporto di forze nel contrattacco | chiamate ogni 100 fronti | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto (mediana) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1,4 | 39,7 | 39 | 1692 | 61,5 | 0 | 31,1 | 75,9 | 0 | 1,5 | 79 | 5 | 90,5 | 8 |
| diretto | 1,69 | 57,1 | 27 | 2277 | 45,4 | 0 | 29,1 | 87,4 | 0 | 0,67 | 28,6 | 5 | 93 | 8 |
| attendista | 1,01 | 0,9 | 28 | 1999 | 2,7 | 0 | 0,9 | 10,5 | 0 | 1,23 | 3,1 | 0 | 0 | – |
| difensore | 1 | 0 | 90 | 2000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| aggiratore | 1,87 | 88,1 | 28 | 2253 | 45,5 | 0 | 44,7 | 84,3 | 0 | 1,2 | 67,2 | 5 | 91 | 8 |
| prudente | 1,16 | 16,5 | 25 | 1852 | 51,8 | 0 | 16,5 | 19,7 | 20 | 0,15 | 53,3 | 5 | 59 | 9 |
| manovriero | 1,44 | 41,7 | 35 | 1637 | 63,5 | 0 | 27,8 | 81,3 | 0 | 1,47 | 60,1 | 5 | 95 | 7 |
| principiante | 1,33 | 33,5 | 30 | 1878 | 38,3 | 0 | 35,3 | 56,4 | 0 | 1,35 | 64,8 | 2 | 27 | 9 |
| distratto | 1,43 | 43,9 | 42 | 1838 | 57,9 | 0 | 32 | 61,7 | 0 | 1,27 | 73,8 | 5 | 78,5 | 8 |
| difende_fermo | 1,37 | 37 | 40 | 1794 | 64,1 | 0 | 30,4 | 49,9 | 0 | 1,73 | 83,4 | 5 | 81,5 | 8 |
| ordini_per_dodici_giornate | 1 | 0 | 90 | 2000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| specchio | 1 | 0 | 90 | 2000 | 10 | 0 | 0 | – | – | – | 0 | 1 | 0 | – |

## Le battaglie, per profilo

| profilo | battaglie per anno | anni senza battaglie % | vinte % | cercate dal giocatore % | cercate dall'avversario % | senza un colpo | senza un colpo % | non concluse | chiuse per stallo | giri (mediana) | perdite proprie | perdite avversarie |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 3,31 | 6,8 | 36,8 | 72 | 14,5 | 148 | 2,9 | 0 | 0 | 11 | 9,68 | 10,44 |
| diretto | 2,96 | 0,1 | 33,9 | 91,7 | 6,1 | 75 | 1,6 | 0 | 0 | 13 | 11,92 | 12,48 |
| attendista | 2,62 | 11,4 | 11,9 | 1 | 94,2 | 3 | 0,1 | 0 | 0 | 11 | 10,14 | 8,62 |
| difensore | 0,22 | 80 | 90,9 | 0 | 100 | 0 | 0 | 0 | 0 | 15 | 15,55 | 17,36 |
| aggiratore | 3,33 | 1,7 | 34,8 | 88,9 | 3,7 | 136 | 2,6 | 0 | 0 | 12 | 10,11 | 10,32 |
| prudente | 2,61 | 4,4 | 30,1 | 81 | 13,3 | 56 | 1,2 | 0 | 0 | 11 | 10,54 | 10,3 |
| manovriero | 2,62 | 5,3 | 56,3 | 79,3 | 8,1 | 57 | 1,6 | 0 | 0 | 14 | 12,4 | 13,41 |
| principiante | 4,29 | 4,8 | 14,6 | 72,5 | 22,7 | 118 | 1,4 | 0 | 0 | 10 | 7,8 | 6,86 |
| distratto | 3,24 | 8,5 | 34,5 | 70,5 | 19,1 | 145 | 2,7 | 0 | 0 | 11 | 9,52 | 10,36 |
| difende_fermo | 3,04 | 6,8 | 36,4 | 66,3 | 22,8 | 75 | 1,5 | 0 | 0 | 12 | 10,13 | 10,89 |
| ordini_per_dodici_giornate | 2,34 | 0 | 11,1 | 2,6 | 86,3 | 0 | 0 | 0 | 0 | 10 | 9,83 | 8,37 |
| specchio | 0,84 | 56 | 57,1 | 38,1 | 16,7 | 0 | 0 | 0 | 0 | 11,5 | 10,12 | 12,26 |

## I quartieri generali, per profilo

| profilo | aperture col QG avversario scoperto | prese senza battaglia | occupazioni del proprio QG ogni 100 campagne | di cui respinte % | giornate col proprio QG scoperto | giornate accanto al QG avversario | attese | attese % delle campagne | attese senza battaglia % | attese finite con l'inverno % | giornate fronte a fronte |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 0 | 3 | 12,2 | 3,4 | 16,77 | 2,51 | 3 | 0,1 | 33,3 | 100 | 6,3 |
| diretto | 0 | 2 | 4,8 | 0 | 15,04 | 1,79 | 0 | 0 | – | – | 3,49 |
| attendista | 0 | 0 | 28,2 | 0 | 34,47 | 20,11 | 459 | 22,7 | 0,2 | 15,3 | 18,59 |
| difensore | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | – | – | 0,74 |
| aggiratore | 0 | 1 | 8,4 | 0 | 19,42 | 1,72 | 0 | 0 | – | – | 4,3 |
| prudente | 0 | 3 | 17,9 | 1,3 | 17,6 | 2,89 | 0 | 0 | – | – | 4,88 |
| manovriero | 0 | 1 | 11,2 | 7,5 | 11,97 | 1,73 | 0 | 0 | – | – | 5,1 |
| principiante | 0 | 12 | 28,1 | 0 | 23,24 | 4,32 | 0 | 0 | – | – | 7,34 |
| distratto | 0 | 11 | 17,1 | 2 | 14,88 | 2,79 | 2 | 0,1 | 0 | 0 | 6,24 |
| difende_fermo | 0 | 4 | 16 | 4,9 | 15,17 | 2,32 | 7 | 0,3 | 71,4 | 100 | 6,65 |
| ordini_per_dodici_giornate | 0 | 0 | 18 | 0 | 54,4 | 19,96 | 280 | 14 | 0 | 100 | 39,24 |
| specchio | 0 | 0 | 0 | – | 0 | 0,42 | 0 | 0 | – | – | 9,44 |

Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale avversario, senza entrarvi, per almeno 30 chiusure di giornata. È «senza battaglia» se finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.

## Lo stratega avversario, per profilo

Che cosa decide chi presidia il quartier generale avversario in ogni giornata in cui un gruppo armato del giocatore gli sta accanto, in per cento di quelle giornate; quante marce avversarie disfano la precedente, e quante sono il secondo ritorno dello stesso gruppo in dodici giornate (l'andirivieni); e i contrattacchi in cui chi difende ha vinto almeno una battaglia: quanti restano aperti fino all'inverno, e quante giornate passano dall'ultima battaglia alla conclusione.

| profilo | giornate d'assedio | altre minacce % | casella sbarrata % | esce % | nessun presidio % | nessuno in vista % | presidio senza provviste % | tutti sazi % | marce avversarie | disfano la precedente % | andirivieni % | difese con una battaglia vinta | aperte fino all'inverno % | giornate dopo l'ultima battaglia |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 6206 | 0,7 | 0,1 | 6,7 | 3 | 10,9 | 1,5 | 77,1 | 16017 | 6,4 | 0 | 377 | 0 | 1,15 |
| diretto | 6256 | 0 | 0 | 1,4 | 4,1 | 0 | 0,4 | 94,1 | 13438 | 3,4 | 0 | 315 | 0 | 1,04 |
| attendista | 37064 | 0 | 0,3 | 11,5 | 11,9 | 0 | 0 | 76,2 | 22631 | 7,7 | 0 | 1 | 0 | 1 |
| difensore | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 89120 | 9,7 | 0 | 0 | – | – |
| aggiratore | 6333 | 0 | 0 | 1,1 | 1,8 | 0 | 0,3 | 96,7 | 15636 | 4,7 | 0 | 573 | 0 | 1,2 |
| prudente | 8035 | 0 | 0,6 | 5,4 | 6,2 | 0 | 2,1 | 85,7 | 19145 | 4,1 | 0,1 | 60 | 0 | 1,13 |
| manovriero | 3444 | 0 | 0 | 1,7 | 2,4 | 10,4 | 0,1 | 85,3 | 12124 | 6,2 | 0 | 321 | 0 | 1,08 |
| principiante | 12905 | 1,1 | 2,1 | 13,4 | 4 | 0 | 7,2 | 72,3 | 21722 | 3,2 | 0 | 327 | 0 | 1,48 |
| distratto | 7141 | 0,3 | 0,3 | 7,3 | 4,6 | 6,7 | 1,4 | 79,5 | 19833 | 5,4 | 0 | 336 | 0 | 1,23 |
| difende_fermo | 6039 | 1,5 | 0 | 6,7 | 2,7 | 13,8 | 1,7 | 73,6 | 18713 | 6,2 | 0 | 202 | 0 | 1,06 |
| ordini_per_dodici_giornate | 38040 | 31,9 | 0,8 | 6,7 | 10 | 0 | 0 | 50,6 | 25600 | 10,9 | 0 | 0 | – | – |
| specchio | 840 | 0 | 0 | 4,8 | 14,3 | 0 | 0 | 81 | 48200 | 10,1 | 0 | 0 | – | – |

## I due regni dopo l'ultimo anno, per profilo

| profilo | forze proprie al primo anno | dopo l'ultimo | unità | forze avversarie al primo anno | dopo l'ultimo | unità | rapporto di forze sul fronte | reclutato per anno | anni con scioglimenti % | sciolto per anno | anni con scioglimenti avversari % | sciolto per anno (avversario) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 | 107 | 10,5 | 190 | 0 | 0 | 0,7 | 35,03 | 0 | 0 | 0,8 | 0,08 |
| diretto | 68 | 110,5 | 9 | 190 | 0 | 0 | 0,36 | 38,37 | 0 | 0 | 0,6 | 0,08 |
| attendista | 68 | 51 | 13 | 190 | 180 | 9 | 0,26 | 23,01 | 0 | 0 | 0 | 0 |
| difensore | 68 | 180 | 3 | 190 | 238 | 6 | 1,44 | 13,32 | 0 | 0 | 0 | 0 |
| aggiratore | 68 | 110 | 11 | 190 | 0 | 0 | 0,68 | 36,7 | 0 | 0 | 0,8 | 0,11 |
| prudente | 68 | 122 | 7 | 190 | 0 | 0 | 1,1 | 32,32 | 0 | 0 | 1 | 0,08 |
| manovriero | 68 | 93 | 6 | 190 | 0 | 0 | 0,67 | 35,47 | 0 | 0 | 0,9 | 0,16 |
| principiante | 68 | 68 | 8 | 190 | 118 | 6 | 0,71 | 32,63 | 0 | 0 | 0,1 | 0 |
| distratto | 68 | 101 | 12 | 190 | 0 | 0 | 0,67 | 32,41 | 0 | 0 | 0,5 | 0,05 |
| difende_fermo | 68 | 108 | 10 | 190 | 0 | 0 | 0,75 | 33,73 | 0 | 0 | 0,8 | 0,06 |
| ordini_per_dodici_giornate | 68 | 67 | 13 | 190 | 185 | 9 | 0,7 | 21,32 | 0 | 0 | 0 | 0 |
| specchio | 68 | 150 | 8 | 190 | 184 | 5 | 1,405 | 17,32 | 0 | 0 | 4 | 0,5 |

Il rapporto di forze sul fronte è la mediana, sui fronti che il giocatore apre, degli atomi armati che vi manda — alla partenza e con le chiamate — divisi per quelli che il regno avversario vi ha e vi fa accorrere.

## La crescita delle forze, anno per anno

Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 / 190 | 36 / 150 | 51 / 153,5 | 57 / 138 | 64 / 121 | 71 / 102 | 81 / 81,5 | 84 / 69 | 87 / 70 | 86,5 / 72 |
| diretto | 68 / 190 | 32 / 152 | 39 / 147 | 38 / 130 | 49 / 112 | 59 / 96 | 66 / 77,5 | 78 / 61 | 82,5 / 53 | 80 / 59 |
| attendista | 68 / 190 | 27 / 167 | 35 / 168 | 37 / 172 | 38 / 175 | 38 / 177 | 42 / 178 | 43 / 178 | 46 / 180 | 49 / 181 |
| difensore | 68 / 190 | 88 / 202 | 108 / 208 | 120 / 220 | 138 / 226 | 144 / 226 | 156 / 232 | 162 / 232 | 168 / 238 | 174 / 238 |
| aggiratore | 68 / 190 | 49 / 158 | 56 / 159 | 57 / 143,5 | 68 / 121 | 80 / 111 | 83 / 107 | 87 / 90,5 | 100,5 / 79,5 | 110 / 75 |
| prudente | 68 / 190 | 71 / 178 | 69 / 156 | 74 / 152 | 86,5 / 146 | 86,5 / 133 | 92 / 122,5 | 99 / 112 | 103 / 99,5 | 106 / 96 |
| manovriero | 68 / 190 | 32 / 146 | 52,5 / 128,5 | 44,5 / 110 | 61 / 97 | 70 / 69 | 73 / 57 | 83 / 49 | 77 / 80 | 77 / 66 |
| principiante | 68 / 190 | 69 / 174,5 | 43,5 / 147 | 44 / 146 | 41 / 146 | 44 / 143 | 48,5 / 139 | 51,5 / 138 | 54 / 140 | 55 / 138,5 |
| distratto | 68 / 190 | 35,5 / 148 | 51 / 147,5 | 52 / 136 | 59 / 123 | 62 / 105 | 69 / 96 | 77 / 90 | 82 / 84 | 87 / 76 |
| difende_fermo | 68 / 190 | 36 / 150 | 51 / 153,5 | 56,5 / 141 | 60 / 125 | 67 / 111 | 73 / 98 | 81 / 80 | 94 / 71 | 98 / 63 |
| ordini_per_dodici_giornate | 68 / 190 | 76 / 194 | 80 / 193 | 75 / 193 | 75 / 192 | 49 / 181 | 56 / 180 | 60 / 188 | 62 / 182 | 63 / 188 |
| specchio | 68 / 190 | 59 / 178 | 79 / 190 | 85 / 198 | 93 / 193 | 93 / 196 | 94 / 186 | 114 / 191 | 127 / 183 | 136 / 195 |

Campagne vinte e perse, per cento, anno per anno.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 38 / 37,5 | 60,8 / 27,7 | 56 / 23,6 | 65,3 / 23,9 | 68,5 / 20 | 69,4 / 20,4 | 77,1 / 11,2 | 81,8 / 11,8 | 86 / 7 | 76,6 / 10,6 |
| diretto | 54,5 / 45,5 | 15 / 85 | 24,4 / 75,6 | 46,6 / 53,4 | 53,6 / 46,4 | 57,6 / 42,4 | 71,8 / 28,2 | 77,2 / 22,8 | 76,5 / 23,5 | 79,3 / 20,7 |
| attendista | 1,5 / 98,5 | 5,5 / 94,5 | 1 / 93 | 1 / 94,1 | 5,4 / 73,7 | 3,5 / 83,6 | 1 / 85,1 | 3,4 / 88,7 | 2,5 / 82,1 | 2,5 / 84,8 |
| difensore | 0 / 20 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| aggiratore | 27,2 / 72,8 | 68,2 / 23,7 | 31,9 / 62,5 | 56,1 / 31,8 | 55,8 / 33,9 | 64,4 / 27,1 | 62,5 / 33,3 | 71,1 / 26,3 | 77,4 / 21,2 | 78,4 / 21,6 |
| prudente | 34,5 / 0,5 | 45,5 / 18 | 39,7 / 27,8 | 53,2 / 24,8 | 44,1 / 31,1 | 43,4 / 24,2 | 52,1 / 21,7 | 43,8 / 19,2 | 55,2 / 18,6 | 66 / 15,6 |
| manovriero | 50,7 / 43,1 | 74,4 / 15,5 | 52,9 / 40,4 | 63,8 / 20,7 | 78,8 / 12,4 | 73,6 / 10,4 | 80,5 / 7,7 | 86 / 8,6 | 72,2 / 13,9 | 76,7 / 20 |
| principiante | 87 / 13 | 54,7 / 44,7 | 30,8 / 67,2 | 30,6 / 67,6 | 32,5 / 65,7 | 36,9 / 62,4 | 38,9 / 57,8 | 43,1 / 54,9 | 44,3 / 53,7 | 41,7 / 56,9 |
| distratto | 44,7 / 49 | 41,3 / 49,1 | 50,8 / 37,7 | 59,5 / 30,7 | 61,8 / 30,4 | 56,6 / 32,6 | 65,6 / 26,9 | 73,9 / 18 | 77,6 / 15,5 | 78,8 / 12,1 |
| difende_fermo | 38 / 37,5 | 56,7 / 29,3 | 51,1 / 24,9 | 57,2 / 30,1 | 56,2 / 30,4 | 60,5 / 28,9 | 64,6 / 19,8 | 70,3 / 14,6 | 78,8 / 10,1 | 73,2 / 10,7 |
| ordini_per_dodici_giornate | 0 / 0 | 0 / 20 | 0 / 40 | 0 / 40 | 0 / 0 | 0 / 0 | 0 / 20 | 0 / 40 | 0 / 20 | 0 / 20 |
| specchio | 0 / 0 | 0 / 0 | 0 / 0 | 20 / 0 | 0 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 0 / 0 | 20 / 0 |

## I fronti

### capitale

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 238 | 76,1 | 11,8 | 12,2 | 21 | 3 | 2,1 | 30,8 | 0,96 |
| diretto | 302 | 61,6 | 38,4 | 0 | 18 | 2,1 | 0 | 31 | 0,62 |
| attendista | 3 | 0 | 100 | 0 | 55 | 4,33 | 0 | 0 | 0,42 |
| aggiratore | 315 | 57,8 | 42,2 | 0 | 17 | 2,52 | 0 | 23,5 | 0,74 |
| prudente | 216 | 54,6 | 0 | 0 | 21 | 3,19 | 0 | 15,5 | 1,35 |
| manovriero | 251 | 75,7 | 11,2 | 13,1 | 24 | 2,2 | 2 | 52,3 | 0,9 |
| principiante | 114 | 47,4 | 52,6 | 0 | 30 | 5,07 | 0 | 4 | 0,805 |
| distratto | 235 | 66,8 | 17,9 | 15,3 | 26 | 2,84 | 2,6 | 28,6 | 0,92 |
| difende_fermo | 219 | 74,4 | 8,7 | 16,9 | 21 | 2,8 | 4,6 | 33,6 | 1,19 |

### guado

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 465 | 56,6 | 27,3 | 16,1 | 22 | 2,65 | 1,3 | 37 | 0,72 |
| diretto | 286 | 76,9 | 23,1 | 0 | 15 | 1,37 | 0 | 61,3 | 0,9 |
| attendista | 1124 | 2,1 | 91,8 | 6 | 28 | 2,36 | 18,7 | 15,5 | 0,23 |
| difensore | 1560 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,41 |
| aggiratore | 795 | 53,6 | 46,4 | 0 | 18 | 1,78 | 5,7 | 39,9 | 0,68 |
| prudente | 448 | 49,3 | 17,2 | 12,9 | 28 | 2,27 | 6,2 | 43,1 | 1,1 |
| manovriero | 346 | 66,2 | 28,6 | 5,2 | 21 | 2,23 | 0,6 | 60,1 | 1,04 |
| principiante | 686 | 56,1 | 43,3 | 0,6 | 21 | 2,58 | 9 | 24,1 | 0,69 |
| distratto | 497 | 57,7 | 34,4 | 7,8 | 23 | 2,13 | 1,4 | 40 | 0,755 |
| difende_fermo | 494 | 53,2 | 26,7 | 20 | 21 | 2,6 | 0,6 | 37,8 | 0,72 |
| ordini_per_dodici_giornate | 1200 | 0 | 26,7 | 73,3 | 90 | 2 | 0 | 11,7 | 0,805 |
| specchio | 1000 | 0 | 0 | 100 | 90 | 0,8 | 56 | 55 | 1,27 |

### istmo

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 507 | 52,7 | 18,3 | 29 | 20 | 1,97 | 12,8 | 30,2 | 0,65 |
| diretto | 969 | 39,7 | 60,3 | 0 | 12 | 1,8 | 0 | 25,7 | 0,33 |
| attendista | 440 | 2,7 | 69,3 | 28 | 45 | 3,17 | 1,6 | 6 | 0,31 |
| difensore | 40 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |
| aggiratore | 802 | 38,4 | 39 | 22,6 | 13 | 1,49 | 22,3 | 25,3 | 0,72 |
| prudente | 387 | 44,2 | 5,7 | 16,8 | 17 | 2,42 | 3,1 | 18,9 | 1,145 |
| manovriero | 577 | 51,3 | 23,6 | 25,1 | 17 | 1,45 | 11,8 | 46,5 | 0,64 |
| principiante | 729 | 41,8 | 54,5 | 3,7 | 21 | 3,77 | 0,5 | 9,3 | 0,62 |
| distratto | 592 | 48,1 | 33,6 | 18,2 | 22 | 2,17 | 8,8 | 25,4 | 0,59 |
| difende_fermo | 594 | 48,8 | 24,7 | 26,4 | 20,5 | 1,77 | 12,1 | 31 | 0,68 |
| ordini_per_dodici_giornate | 400 | 0 | 0 | 100 | 90 | 2,6 | 0 | 19,2 | 0,63 |
| specchio | 400 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,88 |

### pianura_lunga

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 534 | 68,2 | 23 | 8,8 | 21 | 2,3 | 0,7 | 40,6 | 0,545 |
| diretto | 542 | 68,6 | 31,4 | 0 | 17 | 1,71 | 0,4 | 39 | 0,27 |
| attendista | 408 | 4,2 | 95,6 | 0,2 | 24 | 2,78 | 1,5 | 10,8 | 0,24 |
| difensore | 400 | 0 | 10 | 90 | 90 | 1,1 | 0 | 90,9 | 1,63 |
| aggiratore | 572 | 65,7 | 33,6 | 0,7 | 19 | 1,7 | 7,9 | 43,2 | 0,68 |
| prudente | 603 | 45,4 | 26,7 | 6 | 22 | 1,88 | 12,4 | 34,4 | 0,93 |
| manovriero | 431 | 77 | 21,3 | 1,6 | 20 | 1,6 | 1,4 | 65,6 | 0,57 |
| principiante | 554 | 38,8 | 60,1 | 1,1 | 25 | 3,09 | 14,1 | 15,6 | 0,73 |
| distratto | 604 | 61,4 | 35,6 | 3 | 23 | 2,22 | 1,7 | 38,8 | 0,61 |
| difende_fermo | 551 | 59,2 | 31,2 | 9,6 | 21 | 2,09 | 0,9 | 39,5 | 0,575 |
| ordini_per_dodici_giornate | 400 | 0 | 20 | 80 | 90 | 3,1 | 0 | 3,2 | 0,6 |
| specchio | 360 | 55,6 | 0 | 44,4 | 24 | 2,22 | 0 | 55 | 2,03 |

### selva

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 433 | 76 | 24 | 0 | 24 | 2,28 | 0,5 | 43 | 0,71 |
| diretto | 653 | 43,6 | 56,4 | 0 | 20 | 1,75 | 0,6 | 34,3 | 0,36 |
| attendista | 43 | 4,7 | 95,3 | 0 | 24 | 0,72 | 51,2 | 12,9 | 0,18 |
| aggiratore | 476 | 68,9 | 31,1 | 0 | 21 | 1,86 | 0,6 | 40,6 | 0,67 |
| prudente | 503 | 46,7 | 37,4 | 0,2 | 27 | 2,09 | 16,9 | 32,4 | 1,27 |
| manovriero | 422 | 73 | 27 | 0 | 23 | 1,95 | 0,7 | 57,6 | 0,605 |
| principiante | 469 | 30,1 | 69,1 | 0,9 | 28 | 2,96 | 12,8 | 16 | 0,82 |
| distratto | 442 | 65,4 | 33,9 | 0,7 | 26 | 2,33 | 2,3 | 38,4 | 0,73 |
| difende_fermo | 447 | 68,5 | 26 | 5,6 | 27 | 2,26 | 0,4 | 38,3 | 0,86 |
| specchio | 240 | 0 | 0 | 100 | 90 | 0,33 | 66,7 | 100 | 3,475 |

## Lo specchio: i fronti a forze pari

Le stesse forze alle due parti. DAI DUE CAPI: il giocatore attacca col profilo di chi attacca — un gruppo solo, dritto sul quartier generale avversario — e l'avversario difende col suo stratega e con l'ufficiale di quel fronte, una volta sulla mappa com'è e una sulla mappa capovolta, dove il giocatore parte dal capo che nel gioco è dell'avversario. Dice se una mappa è vinta o persa in partenza da uno dei due capi. A CONDOTTA PARI: alle due parti lo stratega dell'avversario; dice quanto pesa stare dalla parte del giocatore, tolte l'abilità, le forze e la mappa.

| mappa | misura | campagne | vince la parte del giocatore % | vince la parte dell'avversario % | inverno % | senza battaglie % | giornate (mediana) | battaglie vinte dalla parte del giocatore % |
|---|---|---|---|---|---|---|---|---|
| fronte_guado | dal proprio capo | 300 | 90 | 10 | 0 | 9,3 | 13 | 100 |
| fronte_guado | dal capo avversario | 300 | 70,7 | 29,3 | 0 | 9,7 | 13 | 99,4 |
| fronte_guado | a condotta pari | 300 | 17,7 | 1,7 | 80,7 | 36 | 90 | 60,5 |
| fronte_istmo | dal proprio capo | 300 | 99,7 | 0,3 | 0 | 0 | 10 | 99,3 |
| fronte_istmo | dal capo avversario | 300 | 100 | 0 | 0 | 0 | 10 | 99 |
| fronte_istmo | a condotta pari | 300 | 10,3 | 1,7 | 88 | 36,3 | 90 | 55,5 |
| fronte_pianura_lunga | dal proprio capo | 300 | 87,7 | 12,3 | 0 | 0,3 | 15 | 98,7 |
| fronte_pianura_lunga | dal capo avversario | 300 | 79 | 21 | 0 | 0,3 | 15 | 90,3 |
| fronte_pianura_lunga | a condotta pari | 300 | 16 | 5 | 79 | 36 | 90 | 60,8 |
| fronte_selva | dal proprio capo | 300 | 68 | 32 | 0 | 9,3 | 20 | 96,7 |
| fronte_selva | dal capo avversario | 300 | 36 | 64 | 0 | 35,7 | 18 | 98,4 |
| fronte_selva | a condotta pari | 300 | 15 | 0,3 | 84,7 | 36,3 | 90 | 63,7 |
| fronte_capitale | dal proprio capo | 300 | 100 | 0 | 0 | 0 | 15 | 99 |
| fronte_capitale | dal capo avversario | 300 | 100 | 0 | 0 | 0 | 15 | 99 |
| fronte_capitale | a condotta pari | 300 | 25 | 1 | 74 | 36 | 90 | 60 |

## Chi gioca: quanto ordina e che cosa sbaglia

| profilo | ordini per campagna | giornate con marce | giornate chiuse col comando | gruppi dimenticati | marce sbagliate | riunioni | richiami impediti | giornate senza provviste | gruppi rientrati in patria ogni 100 campagne |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 91,62 | 16,07 | 0 | 0 | 0 | 0,39 | 0 | 4,64 | 58,5 |
| diretto | 38,77 | 10,07 | 0 | 0 | 0 | 0,54 | 0 | 0,4 | 37,8 |
| attendista | 122,67 | 12,21 | 0 | 0 | 0 | 0,41 | 0 | 3,27 | 103 |
| difensore | 265,58 | 0 | 0 | 0 | 0 | 1,04 | 0 | 0,56 | 0 |
| aggiratore | 54,72 | 12,52 | 0 | 0 | 0 | 0,32 | 0 | 2,01 | 50,5 |
| prudente | 101,05 | 14,03 | 0 | 0 | 0 | 1,22 | 0,96 | 2,38 | 12,7 |
| manovriero | 76,47 | 14,94 | 0 | 0 | 0 | 0,24 | 0 | 2,68 | 10,6 |
| principiante | 65,32 | 14,23 | 9,54 | 11,54 | 0,97 | 0 | 0 | 4,75 | 48,4 |
| distratto | 76,42 | 16,98 | 9,13 | 10,48 | 0,94 | 0,31 | 0 | 4,5 | 65,9 |
| difende_fermo | 99,14 | 13,1 | 0 | 0 | 0 | 0,53 | 0 | 5,76 | 52 |
| ordini_per_dodici_giornate | 66,34 | 10,48 | 65,98 | 0 | 0 | 0 | 0 | 70,98 | 88 |
| specchio | 404,24 | 37,66 | 0 | 0 | 0 | 0 | 0 | 13,56 | 10 |

## Le notizie

Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.

| arrivo | notizie | contengono il vero % | ampiezza media | scarto medio dal vero | livello medio |
|---|---|---|---|---|---|
| 1 | 96471 | 85,6 | 15,14 | 5,96 | 1,21 |
| 2 | 96471 | 95,8 | 15,06 | 4,16 | 1,25 |
| 3 | 96471 | 98,9 | 11,26 | 3,36 | 2,21 |
| 4 | 96471 | 100 | 11,23 | 3,3 | 2,23 |
| 5 | 96471 | 100 | 7,64 | 1,36 | 3,18 |

Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.

| profilo | fronte davvero più debole % |
|---|---|
| metodico | 92,1 |
| diretto | 49,6 |
| attendista | 45,8 |
| difensore | 98 |
| aggiratore | 93,4 |
| prudente | 96,3 |
| manovriero | 90,3 |
| principiante | 47 |
| distratto | 82,2 |
| difende_fermo | 92 |
| ordini_per_dodici_giornate | 54 |
| specchio | 44 |

## I bivi

Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.

### fronte_del_terzo_anno

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | guado | 61,8 | 26,1 | 12,1 | 3,21 | 6,9 | 36,3 | 106,5 | 0 | 81,9 | 0 | 42,6 | 35 | 70,2 | 5 | 85 | 8 |
| metodico | istmo | 61,7 | 25,5 | 12,7 | 3,18 | 8,7 | 36,8 | 106,5 | 0 | 81,3 | 0 | 43,4 | 39 | 73,3 | 5 | 84 | 8 |
| metodico | pianura_lunga | 62,8 | 22,7 | 14,5 | 3,25 | 7,3 | 36,3 | 106 | 0 | 89,3 | 0 | 41,9 | 40 | 79,4 | 5 | 91 | 8 |
| diretto | guado | 52,7 | 47,3 | 0 | 2,92 | 0,1 | 34,5 | 111,5 | 0 | 44,6 | 0 | 55,1 | 26 | 85,1 | 5 | 93 | 8 |
| diretto | istmo | 52,8 | 47,2 | 0 | 2,94 | 0,1 | 34,2 | 109,5 | 0 | 45,8 | 0 | 55,5 | 26 | 86,3 | 5 | 93 | 8 |
| diretto | pianura_lunga | 49,3 | 50,7 | 0 | 2,76 | 0 | 32,2 | 110 | 0 | 62,6 | 0 | 57,7 | 27 | 87,4 | 5 | 94 | 8 |

### notizie

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | sceglie_il_piu_debole | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | non_le_ascolta | 56,9 | 30,6 | 12,5 | 3,24 | 10,5 | 32,6 | 97 | 0 | 52,7 | 0 | 43,7 | 40 | 78,6 | 5 | 72 | 8 |
| metodico | sceglie_il_piu_forte | 49,8 | 35,8 | 14,4 | 3,03 | 19,9 | 30,4 | 92 | 0 | 23,1 | 0 | 40,8 | 43 | 69,1 | 5 | 56 | 7 |
| metodico | sempre_lo_stesso_fronte | 61 | 28,6 | 10,4 | 3,25 | 10,7 | 34,6 | 100 | 0 | 62,7 | 0 | 43,5 | 40 | 71,7 | 5 | 94 | 7 |
| diretto | sceglie_il_piu_debole | 46,1 | 53,9 | 0 | 3,06 | 0 | 25,8 | 99 | 0 | 96,1 | 0 | 64,2 | 29 | 92 | 5 | 91 | 8 |
| diretto | non_le_ascolta | 52,7 | 47,3 | 0 | 2,94 | 0,1 | 33,7 | 110 | 0 | 48,9 | 0 | 57,2 | 27 | 86,8 | 5 | 92 | 8 |
| diretto | sceglie_il_piu_forte | 49,4 | 50,6 | 0 | 3 | 0 | 32,3 | 108 | 0 | 26,6 | 0 | 59,6 | 27 | 82,9 | 5 | 88 | 9 |
| diretto | sempre_lo_stesso_fronte | 49,7 | 50,3 | 0 | 2,98 | 0 | 30,3 | 97,5 | 0 | 61,1 | 0 | 61 | 28 | 86,8 | 5 | 96 | 7,5 |
| aggiratore | sceglie_il_piu_debole | 54,5 | 38,6 | 6,9 | 3,31 | 1,5 | 35,3 | 110,5 | 0 | 93,5 | 0 | 88,9 | 28 | 84,7 | 5 | 92 | 8 |
| aggiratore | non_le_ascolta | 52,4 | 43,2 | 4,4 | 3,34 | 2,1 | 31,9 | 104,5 | 0 | 58,9 | 0 | 87,5 | 27 | 81,3 | 5 | 82 | 8 |
| aggiratore | sceglie_il_piu_forte | 48 | 47,3 | 4,7 | 3,16 | 11 | 29,1 | 94,5 | 0 | 23,7 | 0 | 81,2 | 25 | 81,7 | 5 | 51 | 8 |
| aggiratore | sempre_lo_stesso_fronte | 51,7 | 44,1 | 4,2 | 3,28 | 4,6 | 32,8 | 100 | 0 | 52,6 | 0 | 87,2 | 27 | 82,6 | 5 | 83 | 7 |

### chi_resta_in_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuno | 60 | 24,4 | 15,6 | 3,09 | 9,1 | 35,3 | 108,5 | 0 | 91,9 | 0 | 36,1 | 39 | 74,2 | 5 | 81 | 8 |
| metodico | non_armata | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | riserva | 55,8 | 27,1 | 17,1 | 2,96 | 0,8 | 37,7 | 110,5 | 0 | 95,2 | 0 | 35,8 | 42 | 73,5 | 5 | 88 | 8 |
| diretto | nessuno | 52,7 | 47,3 | 0 | 2,94 | 0,1 | 33,7 | 110 | 0 | 48,9 | 0 | 57,2 | 27 | 86,8 | 5 | 92 | 8 |
| diretto | non_armata | 50,4 | 49,6 | 0 | 2,88 | 0 | 33,9 | 105 | 0 | 48,3 | 0 | 54,8 | 23 | 88,9 | 5 | 86 | 8 |
| diretto | riserva | 51,8 | 48,2 | 0 | 2,9 | 0,2 | 34,1 | 111 | 0 | 49,2 | 0 | 52,6 | 26 | 87 | 5 | 97 | 8 |

### che_cosa_reclutare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tutte | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | leggere | 57,6 | 26,1 | 16,3 | 3,53 | 9,8 | 32 | 118,5 | 0 | 92,1 | 0 | 42,3 | 45 | 67,9 | 5 | 89 | 9 |
| metodico | pesanti | 59,2 | 27,6 | 13,2 | 2,83 | 9,6 | 40,7 | 85 | 0 | 91,3 | 0 | 32,8 | 32 | 77,1 | 5 | 76 | 8 |
| metodico | cavalleria | 24,2 | 63,1 | 12,7 | 2,02 | 15,6 | 20 | 37 | 179 | 93,5 | 0 | 17,9 | 21 | 30,7 | 1 | 3 | 9 |
| metodico | nessuna | 21,6 | 58,9 | 19,4 | 0,67 | 83,6 | 21,7 | 4 | 228 | 89 | 0 | 6,6 | 0 | 3,4 | 0 | 0 | – |
| diretto | tutte | 52,7 | 47,3 | 0 | 2,94 | 0,1 | 33,7 | 110 | 0 | 48,9 | 0 | 57,2 | 27 | 86,8 | 5 | 92 | 8 |
| diretto | leggere | 27,2 | 72,8 | 0 | 2,92 | 0 | 14,2 | 62,5 | 129 | 45,4 | 0 | 36,1 | 18 | 51,5 | 2 | 1 | 10 |
| diretto | pesanti | 37,7 | 62,3 | 0 | 2,13 | 0 | 33,9 | 58 | 87,5 | 42,1 | 0 | 44,7 | 17 | 63,9 | 3 | 27 | 7 |
| diretto | cavalleria | 15,3 | 84,7 | 0 | 1,96 | 11,5 | 11,8 | 34 | 188,5 | 35,4 | 0 | 14,6 | 14 | 20 | 1 | 0 | – |
| diretto | nessuna | 40 | 60 | 0 | 0,42 | 90 | 30 | 0 | 230 | 80 | 0 | 10 | 0 | 0 | 0 | 0 | – |

### quando_spendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | subito | 68,8 | 18,3 | 12,9 | 3,26 | 5,6 | 39,4 | 103 | 0 | 92,6 | 0 | 41 | 34 | 79,1 | 5 | 97 | 7 |
| metodico | distribuito | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | tardi | 55,4 | 35,1 | 9,5 | 2,87 | 12,7 | 35,2 | 110,5 | 0 | 91,7 | 0 | 35 | 30 | 66,8 | 5 | 67 | 8 |

### addestrare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | addestra | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | non_addestra | 65,4 | 19 | 15,6 | 3,22 | 11 | 39,4 | 121 | 0 | 91,3 | 0 | 40,2 | 42 | 80,8 | 5 | 93 | 7 |

### come_muoversi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | dritta | 69,4 | 27,3 | 3,4 | 3,54 | 1,6 | 36,9 | 110 | 0 | 93,1 | 0 | 53,7 | 35 | 77,6 | 5 | 100 | 7 |
| metodico | aggira | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | difende | 0 | 2 | 98 | 0,06 | 96 | 33,3 | 170 | 238 | 98 | 0 | 2 | 90 | – | 0 | 0 | – |

### entrare_o_attendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | entra | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | attende | 12,9 | 39,3 | 47,8 | 2,52 | 17,7 | 26,9 | 67 | 157 | 97,8 | 0 | 5,4 | 79 | 22 | 1 | 0 | – |
| diretto | entra | 52,7 | 47,3 | 0 | 2,94 | 0,1 | 33,7 | 110 | 0 | 48,9 | 0 | 57,2 | 27 | 86,8 | 5 | 92 | 8 |
| diretto | attende | 0 | 100 | 0 | 2,45 | 0 | 13,1 | 45 | 179 | 47,1 | 0 | 20,7 | 24 | – | 0 | 0 | – |

### guardia_al_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 77,5 | 21,5 | 1 | 3,93 | 3,6 | 37,4 | 102 | 0 | 93,1 | 0 | 54,6 | 31 | 91,2 | 5 | 100 | 6 |
| metodico | una | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | due | 46,2 | 14 | 39,8 | 2,53 | 1,5 | 44,5 | 98,5 | 0 | 97,1 | 0 | 27,7 | 90 | 71,9 | 5 | 63 | 9 |
| diretto | nessuna | 52,7 | 47,3 | 0 | 2,94 | 0,1 | 33,7 | 110 | 0 | 48,9 | 0 | 57,2 | 27 | 86,8 | 5 | 92 | 8 |
| diretto | una | 51,5 | 48,5 | 0 | 2,9 | 0,2 | 34,4 | 106 | 0 | 50,5 | 0 | 56,6 | 28 | 91 | 5 | 90 | 8 |
| diretto | due | 51,5 | 48,5 | 0 | 2,9 | 0,2 | 34,4 | 106 | 0 | 50,5 | 0 | 56,6 | 28 | 91 | 5 | 90 | 8 |

### riprendere_il_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | torna | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | non_torna | 65 | 20,8 | 14,2 | 3,29 | 8,3 | 37,6 | 104,5 | 0 | 92,2 | 0 | 41,5 | 39 | 79,4 | 5 | 92 | 8 |
| diretto | torna | 52,5 | 47,5 | 0 | 2,93 | 0,1 | 34,4 | 110,5 | 0 | 48,6 | 0 | 56,9 | 27 | 87,6 | 5 | 91 | 8 |
| diretto | non_torna | 52,7 | 47,3 | 0 | 2,94 | 0,1 | 33,7 | 110 | 0 | 48,9 | 0 | 57,2 | 27 | 86,8 | 5 | 92 | 8 |

### quanti_gruppi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_riunisce | 68,6 | 18,8 | 12,6 | 3,67 | 8,9 | 33,4 | 105 | 0 | 91,2 | 0 | 43 | 39 | 83,9 | 5 | 94 | 8 |
| metodico | uno | 65,7 | 31,9 | 2,4 | 2,17 | 10,2 | 54,2 | 103 | 0 | 88,2 | 0 | 43,5 | 27 | 52,3 | 5 | 100 | 7 |
| metodico | due | 57,8 | 27,1 | 15 | 2,59 | 2,5 | 46 | 100,5 | 0 | 95,7 | 0 | 26,5 | 38 | 78 | 5 | 94 | 7 |
| metodico | tre | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| diretto | non_riunisce | 47 | 52,8 | 0,3 | 3,82 | 0 | 23,9 | 97,5 | 0 | 44,2 | 0 | 56,3 | 27 | 79,8 | 5 | 71 | 8 |
| diretto | uno | 52,7 | 47,3 | 0 | 2,94 | 0,1 | 33,7 | 110 | 0 | 48,9 | 0 | 57,2 | 27 | 86,8 | 5 | 92 | 8 |
| diretto | due | 48,5 | 51,4 | 0,1 | 3,8 | 0 | 25,4 | 97 | 0 | 47,2 | 0 | 57,2 | 27 | 81,9 | 5 | 80 | 8 |
| diretto | tre | 47 | 52,8 | 0,3 | 3,82 | 0 | 23,9 | 97,5 | 0 | 44,2 | 0 | 56,3 | 27 | 79,8 | 5 | 71 | 8 |

### ritirarsi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | a_meta_delle_forze | 54,5 | 9,8 | 6,3 | 2,99 | 5,7 | 36,6 | 114 | 0 | 92,6 | 0 | 43,3 | 27 | 64 | 5 | 97 | 8 |
| metodico | a_tre_quarti | 40,7 | 6,9 | 7,1 | 2,45 | 10,1 | 37,6 | 113,5 | 0 | 92 | 0 | 45,9 | 27 | 42,1 | 5 | 62 | 9 |

### riordinare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | riordina | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | non_riordina | 60 | 26,3 | 13,8 | 3,38 | 5,9 | 33,7 | 106,5 | 0 | 93,4 | 0 | 39,6 | 39 | 78,8 | 5 | 84 | 9 |

### resa_in_battaglia

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | di_serie | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | mai | 64,4 | 25,5 | 10 | 2,59 | 6,2 | 55,7 | 90 | 0 | 90,7 | 0 | 37,5 | 33 | 85 | 5 | 89 | 7 |
| metodico | a_un_quarto_delle_perdite | 58,7 | 30,5 | 10,8 | 4,44 | 8,5 | 21,3 | 106,5 | 0 | 94,4 | 0 | 52,5 | 42 | 66,7 | 5 | 87 | 8 |
| diretto | di_serie | 52,7 | 47,3 | 0 | 2,94 | 0,1 | 33,7 | 110 | 0 | 48,9 | 0 | 57,2 | 27 | 86,8 | 5 | 92 | 8 |
| diretto | mai | 57,8 | 42,2 | 0 | 2,05 | 0,1 | 62,2 | 101 | 0 | 50,3 | 0 | 67,3 | 25 | 93,9 | 5 | 98 | 7,5 |
| diretto | a_un_quarto_delle_perdite | 33,6 | 66,4 | 0 | 3,89 | 0 | 14,8 | 79,5 | 88 | 37 | 0 | 39,2 | 20 | 70,2 | 3 | 22 | 8,5 |

### come_combattere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tattico | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | manovriero | 66,7 | 22 | 11,3 | 3,52 | 11,4 | 38,2 | 108,5 | 0 | 84,3 | 0 | 48,2 | 41 | 76,2 | 5 | 94 | 7 |

### secondo_fronte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 67,4 | 17,7 | 14,9 | 3,1 | 3,5 | 38,3 | 109 | 0 | 96,2 | 0 | 31,5 | 33 | 80,4 | 5 | 90 | 8 |
| metodico | insieme | 42,6 | 50,8 | 6,6 | 3,31 | 1,6 | 33,4 | 101,5 | 0 | 92,2 | 0 | 87,3 | 27 | 59,9 | 5 | 71 | 8 |
| metodico | dopo_comunque | 48,2 | 41,7 | 10,1 | 3,71 | 13,8 | 32 | 98,5 | 0 | 91,6 | 0 | 65,9 | 55 | 66,8 | 5 | 94 | 7 |
| metodico | dopo_se_alla_pari | 62,6 | 23,3 | 14,1 | 3,41 | 9,7 | 36,3 | 102 | 0 | 91,9 | 0 | 42,3 | 44 | 76,1 | 5 | 93 | 7 |
| metodico | dopo_se_in_forze | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | dopo_se_al_doppio | 65,3 | 20,7 | 14,1 | 3,21 | 8,5 | 37,9 | 107 | 0 | 92,4 | 0 | 40 | 38 | 79,3 | 5 | 92 | 8 |
| diretto | mai | 70,4 | 29,5 | 0,1 | 2,49 | 1,1 | 47,1 | 109 | 0 | 52,2 | 0 | 38,9 | 20 | 87,9 | 5 | 91 | 8 |
| diretto | insieme | 40,2 | 59,8 | 0 | 3,02 | 0 | 32,1 | 96 | 60,5 | 48,2 | 0 | 84,1 | 18 | 72,8 | 4 | 27 | 9 |
| diretto | dopo_comunque | 52,7 | 47,3 | 0 | 2,94 | 0,1 | 33,7 | 110 | 0 | 48,9 | 0 | 57,2 | 27 | 86,8 | 5 | 92 | 8 |
| diretto | dopo_se_alla_pari | 58,8 | 41,2 | 0,1 | 2,73 | 0 | 38,1 | 108 | 0 | 50,7 | 0 | 47,3 | 22 | 87,1 | 5 | 91 | 8 |
| diretto | dopo_se_in_forze | 60,7 | 39,2 | 0,1 | 2,69 | 0 | 39,9 | 112 | 0 | 50,5 | 0 | 46,6 | 21 | 88,7 | 5 | 90 | 8 |
| diretto | dopo_se_al_doppio | 61,3 | 38,6 | 0,1 | 2,64 | 0 | 40,7 | 116 | 0 | 49,8 | 0 | 45,2 | 20 | 88,6 | 5 | 89 | 8 |

### difesa_di_un_territorio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | con_tutto | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | con_la_riserva | 56,9 | 28,8 | 14,3 | 2,87 | 10,2 | 36,7 | 105 | 0 | 92,6 | 0 | 34,5 | 23 | 0 | 5 | 97 | 7 |
| metodico | non_difende | 56,9 | 28,8 | 14,3 | 2,87 | 10,2 | 36,7 | 105 | 0 | 92,6 | 0 | 34,5 | 23 | 0 | 5 | 97 | 7 |
| diretto | con_tutto | 52,7 | 47,3 | 0 | 2,94 | 0,1 | 33,7 | 110 | 0 | 48,9 | 0 | 57,2 | 27 | 86,8 | 5 | 92 | 8 |
| diretto | con_la_riserva | 45 | 55 | 0 | 2,74 | 0,1 | 35,5 | 110 | 0 | 52,1 | 0 | 62,1 | 24 | 0 | 5 | 98 | 8 |
| diretto | non_difende | 45 | 55 | 0 | 2,74 | 0,1 | 35,5 | 110 | 0 | 52,1 | 0 | 62,1 | 24 | 0 | 5 | 98 | 8 |

### chiamata_dalla_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| prudente | mai | 43,9 | 27 | 11,5 | 2,4 | 5,6 | 31,2 | 121,5 | 18 | 96,9 | 0 | 17,2 | 26 | 29,4 | 4,5 | 50 | 9,5 |
| prudente | subito | 46,1 | 22,8 | 11 | 2,55 | 1,4 | 32,1 | 119,5 | 0 | 96,7 | 0 | 15,8 | 25 | 21,6 | 5 | 56 | 9 |
| prudente | dopo_una_sconfitta | 47 | 20,2 | 8,1 | 2,62 | 4,5 | 29,7 | 120,5 | 0 | 96,2 | 0 | 16,2 | 25 | 22,7 | 5 | 59 | 9 |

### difficolta

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | facile | 69,7 | 16,3 | 13,9 | 3,12 | 7,6 | 39,2 | 109 | 0 | 93,3 | 0 | 18,6 | 23 | 75,9 | 5 | 99,7 | 6 |
| metodico | media | 64,1 | 21,6 | 14,3 | 3,27 | 7,5 | 37,2 | 107 | 0 | 92,2 | 0 | 39,5 | 39 | 75,4 | 5 | 91,3 | 8 |
| metodico | difficile | 54,5 | 32,3 | 13,3 | 3,14 | 9,5 | 33 | 98,5 | 0 | 94,2 | 0 | 44,4 | 41 | 60,9 | 5 | 62,7 | 8 |
| diretto | facile | 57,7 | 42,3 | 0 | 2,86 | 0,3 | 37,7 | 115 | 0 | 69,1 | 0 | 55 | 25 | 99 | 5 | 100 | 6 |
| diretto | media | 52,5 | 47,5 | 0 | 2,96 | 0,1 | 34,1 | 110 | 0 | 49,6 | 0 | 56,7 | 27 | 87,1 | 5 | 93,3 | 8 |
| diretto | difficile | 50,1 | 49,9 | 0 | 3,08 | 0 | 35 | 100 | 0 | 53,2 | 0 | 62,7 | 28 | 77,6 | 5 | 74,3 | 9 |
| manovriero | facile | 75,2 | 16,8 | 7,9 | 2,49 | 4,6 | 56,8 | 89 | 0 | 91,1 | 0 | 21,6 | 23 | 92,1 | 5 | 100 | 6 |
| manovriero | media | 66,8 | 23 | 10,2 | 2,61 | 5,2 | 56,5 | 94 | 0 | 90,5 | 0 | 42,2 | 36 | 81,9 | 5 | 95,7 | 7 |
| manovriero | difficile | 64,1 | 27,3 | 8,6 | 2,73 | 5,8 | 55,3 | 87 | 0 | 88,7 | 0 | 53,6 | 39 | 76,6 | 5 | 89,3 | 7 |
| principiante | facile | 65,5 | 33,2 | 1,3 | 4,32 | 4,2 | 19,6 | 104 | 0 | 57,9 | 0 | 17 | 28 | 67,2 | 5 | 91 | 7 |
| principiante | media | 42,6 | 55,9 | 1,5 | 4,27 | 4,7 | 14,5 | 68 | 117,5 | 47,2 | 0 | 32,4 | 29 | 55,6 | 2 | 26,7 | 9 |
| principiante | difficile | 33,8 | 65,2 | 1 | 4,17 | 5,4 | 11,4 | 46,5 | 199 | 42,1 | 0 | 29,8 | 27 | 47,8 | 1 | 6,3 | 8 |
| distratto | facile | 66,7 | 25 | 8,4 | 3,12 | 6,7 | 36 | 103 | 0 | 86,1 | 0 | 25 | 30 | 75,4 | 5 | 98,3 | 6 |
| distratto | media | 58 | 32,6 | 9,4 | 3,21 | 8,4 | 34,3 | 100 | 0 | 82,8 | 0 | 43,7 | 43 | 61,7 | 5 | 79,7 | 8 |
| distratto | difficile | 47,1 | 42,3 | 10,5 | 3,1 | 11,3 | 28 | 84,5 | 65 | 82,5 | 0 | 46 | 44 | 49,5 | 4 | 44,3 | 8 |

### guardia_in_difesa

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 67,1 | 19,4 | 13,5 | 3,29 | 8,9 | 38,9 | 109 | 0 | 91,3 | 0 | 46,2 | 40 | 89,6 | 5 | 96 | 8 |
| metodico | una | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | due | 64,1 | 21 | 14,9 | 3,26 | 9 | 37,5 | 104 | 0 | 92,3 | 0 | 40,9 | 40 | 73,4 | 5 | 93 | 8 |
| principiante | nessuna | 44,2 | 54,5 | 1,4 | 4,33 | 4,6 | 15,2 | 67 | 106,5 | 47 | 0 | 35,5 | 31 | 59,8 | 2 | 28 | 9 |
| principiante | una | 44,8 | 53,1 | 2,1 | 4,27 | 4,7 | 14,5 | 75,5 | 96,5 | 49,4 | 0 | 33 | 29 | 45,2 | 3 | 31 | 8 |
| principiante | due | 38,4 | 58,8 | 2,8 | 4,2 | 5 | 13,2 | 67,5 | 115 | 47,5 | 0 | 28,6 | 28 | 33 | 2 | 17 | 8 |

### con_le_reclute

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | apre | 61,5 | 23,2 | 15,4 | 3,28 | 5,6 | 37,1 | 103,5 | 0 | 93,9 | 0 | 40,4 | 40 | 75,9 | 5 | 89 | 8 |
| metodico | in_forze | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | attende | 66,6 | 18,8 | 14,6 | 3,23 | 14,2 | 38,4 | 110,5 | 0 | 91,2 | 0 | 42,4 | 39 | 78,4 | 5 | 91 | 8 |
| diretto | apre | 52,7 | 47,3 | 0 | 2,94 | 0,1 | 33,7 | 110 | 0 | 48,9 | 0 | 57,2 | 27 | 86,8 | 5 | 92 | 8 |
| diretto | in_forze | 58,5 | 37,1 | 4,5 | 2,88 | 14,1 | 37,3 | 111,5 | 0 | 60,8 | 0 | 61,1 | 29 | 87,1 | 5 | 90 | 8 |
| diretto | attende | 58,6 | 36,9 | 4,5 | 2,87 | 15,2 | 37,7 | 111,5 | 0 | 60,3 | 0 | 60,7 | 29 | 87 | 5 | 88 | 8 |

### senza_viveri

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | raccoglie | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | prosegue | 63,4 | 26,1 | 10,5 | 3,32 | 8,1 | 36,9 | 106 | 0 | 89 | 0 | 43,3 | 37 | 75,5 | 5 | 92 | 7 |
| attendista | raccoglie | 2,6 | 88,2 | 9,2 | 2,61 | 11,6 | 12,1 | 51 | 180 | 46,6 | 0 | 0,9 | 28 | 10 | 0 | 0 | – |
| attendista | prosegue | 1,4 | 87,8 | 10,8 | 2,63 | 12,5 | 12,5 | 50 | 194,5 | 49,6 | 0 | 0 | 28 | – | 0 | 0 | – |

### come_si_difende

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | va_al_campo | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | resta | 58,8 | 25,1 | 16 | 3,03 | 7,8 | 37,1 | 109,5 | 0 | 91,5 | 0 | 38 | 40 | 47,9 | 5 | 87 | 9 |
| principiante | va_al_campo | 46 | 52,1 | 1,9 | 4,24 | 4,8 | 15,8 | 78,5 | 95 | 48,8 | 0 | 33,8 | 31 | 51,3 | 3 | 39 | 8 |
| principiante | resta | 38,7 | 55,8 | 5,5 | 4,05 | 5,6 | 13,2 | 73 | 112 | 45,3 | 0 | 28,7 | 31 | 30,5 | 2 | 20 | 8 |

### scorte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_ne_compra | 64,6 | 20,8 | 14,5 | 3,29 | 8,8 | 37,5 | 106 | 0 | 92,2 | 0 | 41,2 | 39 | 77,8 | 5 | 93 | 8 |
| metodico | le_compra | 60,4 | 24,7 | 14,9 | 3,24 | 8,1 | 35 | 105,5 | 0 | 91,9 | 0 | 36,2 | 39 | 70,1 | 5 | 86 | 8 |
| attendista | non_ne_compra | 3,3 | 89,7 | 7 | 2,79 | 1,1 | 11,3 | 53 | 184 | 46,5 | 0 | 1,9 | 25 | 5,3 | 0 | 0 | – |
| attendista | le_compra | 2,6 | 88,2 | 9,2 | 2,61 | 11,6 | 12,1 | 51 | 180 | 46,6 | 0 | 0,9 | 28 | 10 | 0 | 0 | – |
| aggiratore | non_ne_compra | 55,5 | 38,6 | 5,9 | 3,27 | 1,5 | 36,7 | 113,5 | 0 | 92,9 | 0 | 89,1 | 29 | 82,5 | 5 | 89 | 8 |
| aggiratore | le_compra | 54,5 | 38,6 | 6,9 | 3,31 | 1,5 | 35,3 | 110,5 | 0 | 93,5 | 0 | 88,9 | 28 | 84,7 | 5 | 92 | 8 |
| prudente | non_ne_compra | 44,9 | 17,9 | 6,5 | 2,67 | 3,7 | 28 | 123 | 0 | 96 | 0 | 17,1 | 24 | 25,3 | 5 | 51 | 9 |
| prudente | le_compra | 47 | 20,2 | 8,1 | 2,62 | 4,5 | 29,7 | 120,5 | 0 | 96,2 | 0 | 16,2 | 25 | 22,7 | 5 | 59 | 9 |
| manovriero | non_ne_compra | 65,8 | 24,8 | 9,5 | 2,57 | 6,6 | 55,7 | 89,5 | 0 | 90,6 | 0 | 37,8 | 33 | 86,5 | 5 | 93 | 7 |
| manovriero | le_compra | 67,1 | 22,5 | 10,4 | 2,62 | 5,4 | 56,8 | 96 | 0 | 89,9 | 0 | 42,9 | 36 | 82,2 | 5 | 94 | 7 |
| principiante | non_ne_compra | 44,2 | 54,5 | 1,4 | 4,33 | 4,6 | 15,2 | 67 | 106,5 | 47 | 0 | 35,5 | 31 | 59,8 | 2 | 28 | 9 |
| principiante | le_compra | 51,5 | 46,9 | 1,5 | 4,47 | 3,1 | 17,7 | 79,5 | 64,5 | 51 | 0 | 39,6 | 31 | 65,2 | 3,5 | 40 | 8 |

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

