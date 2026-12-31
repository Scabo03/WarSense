# Rapporto di bilanciamento

Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). Codice al commit `3e8c935`, valori 0.23.0, modalità a sciami. Piano: 12 profili per 200 semi per 10 anni nel tronco, 24 bivi; 16900 corse in tutto. Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.

Una «campagna» è un fronte dell'anno che si è combattuto: quelli che il giocatore apre e quelli in cui difende un territorio preso. Le percentuali delle campagne sono sul loro numero; quelle delle battaglie sulle battaglie concluse. «Decise» sono le campagne finite per presa, per annientamento o perché l'avversario ha ritirato un contrattacco battuto; «richiamo» è la ritirata del giocatore. Le giornate di una campagna vanno da quella con cui il fronte si apre a quella in cui si conclude. Le forze sono in atomi delle formazioni armate, le unità sono le formazioni armate.

## Come finiscono le campagne, per profilo

| profilo | campagne | vinte % | perse % | inverno % | richiamo % | vinte per presa % | perse per presa % | giornate (mediana) | giornate delle decise | ferme |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 2082 | 66,5 | 22,7 | 10,8 | 0 | 36,1 | 10,5 | 22 | 21 | 0 |
| diretto | 2741 | 52,7 | 47,3 | 0 | 0 | 36,3 | 2,3 | 16 | 16 | 0 |
| attendista | 2018 | 2,6 | 88,3 | 9,1 | 0 | 0 | 24,5 | 28 | 26 | 0 |
| difensore | 2000 | 0 | 2 | 98 | 0 | 0 | 2 | 90 | 20 | 0 |
| aggiratore | 3008 | 53,1 | 41 | 6 | 0 | 30,1 | 5,7 | 18 | 17 | 0 |
| prudente | 2161 | 46,8 | 21,1 | 7,4 | 24,7 | 24,1 | 17,7 | 23 | 23 | 0 |
| manovriero | 2035 | 66,7 | 23,1 | 10,2 | 0 | 40 | 9,2 | 20 | 19 | 0 |
| principiante | 2572 | 43,4 | 55,3 | 1,3 | 0 | 23,5 | 25,8 | 24 | 24 | 0 |
| distratto | 2322 | 56,6 | 32,6 | 10,8 | 0 | 32,2 | 16,8 | 24 | 23 | 0 |
| difende_fermo | 2183 | 61,2 | 24,6 | 14,2 | 0 | 33 | 13,5 | 23 | 22 | 0 |
| ordini_per_dodici_giornate | 2000 | 0 | 16 | 84 | 0 | 0 | 16 | 90 | 25,5 | 0 |
| specchio | 2000 | 10 | 0 | 90 | 0 | 10 | 0 | 90 | 17 | 0 |

## Il mondo, per profilo

I fronti dell'anno sono quelli che il giocatore apre e quelli che l'avversario apre contro un territorio preso (il contrattacco). Le giornate di guerra sono le giornate dell'anno in cui almeno un fronte era aperto. Una corsa finisce quando il regno avversario è vinto: l'ultimo anno di una corsa è l'ultimo giocato.

| profilo | fronti per anno | anni con due fronti % | giornate di guerra (mediana) | fronti aperti dal giocatore | territorio preso % | presi senza difesa | contrattacchi ogni 100 anni | respinti % | senza difensori % | rapporto di forze nel contrattacco | chiamate ogni 100 fronti | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto (mediana) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1,4 | 40,3 | 41 | 1625 | 64,2 | 0 | 30,8 | 75,3 | 0 | 1,54 | 76,8 | 5 | 93 | 7 |
| diretto | 1,68 | 56,9 | 27 | 2270 | 45,5 | 0 | 28,9 | 87,5 | 0 | 0,69 | 28,7 | 5 | 93 | 8 |
| attendista | 1,01 | 0,9 | 28 | 1999 | 2,6 | 0 | 0,9 | 10,5 | 0 | 1,23 | 3,1 | 0 | 0,5 | 10 |
| difensore | 1 | 0 | 90 | 2000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| aggiratore | 1,87 | 87,7 | 27 | 2320 | 44,4 | 0 | 42,9 | 82,4 | 0 | 1,14 | 64,1 | 5 | 88,5 | 8 |
| prudente | 1,17 | 16,8 | 25 | 1850 | 51,3 | 0 | 16,8 | 20,3 | 19,6 | 0,15 | 51,8 | 5 | 57 | 9 |
| manovriero | 1,44 | 41,2 | 35 | 1648 | 63 | 0 | 27,3 | 82,9 | 0 | 1,45 | 60,2 | 5 | 95,5 | 7 |
| principiante | 1,34 | 34,2 | 30 | 1882 | 38,6 | 0 | 36 | 56,7 | 0 | 1,36 | 65,2 | 2 | 24,5 | 9 |
| distratto | 1,4 | 41,3 | 43 | 1823 | 56,2 | 0 | 30 | 58,9 | 0 | 1,29 | 72,4 | 5 | 75,5 | 8 |
| difende_fermo | 1,37 | 36,3 | 42 | 1717 | 65,9 | 0 | 29,2 | 56,4 | 0 | 1,74 | 78,7 | 5 | 90,5 | 8 |
| ordini_per_dodici_giornate | 1 | 0 | 90 | 2000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| specchio | 1 | 0 | 90 | 2000 | 10 | 0 | 0 | – | – | – | 0 | 1 | 0 | – |

## Le battaglie, per profilo

| profilo | battaglie per anno | anni senza battaglie % | vinte % | cercate dal giocatore % | cercate dall'avversario % | senza un colpo | senza un colpo % | non concluse | chiuse per stallo | giri (mediana) | perdite proprie | perdite avversarie |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 3,29 | 6,9 | 38,4 | 75,2 | 13,2 | 134 | 2,7 | 0 | 0 | 12 | 9,92 | 10,84 |
| diretto | 2,94 | 0,1 | 34 | 91,4 | 6,3 | 73 | 1,5 | 0 | 0 | 13 | 12,01 | 12,54 |
| attendista | 2,66 | 11,1 | 11,6 | 0,6 | 94,5 | 4 | 0,1 | 0 | 0 | 11 | 9,99 | 8,51 |
| difensore | 0,22 | 80 | 90,9 | 0 | 100 | 0 | 0 | 0 | 0 | 15 | 15,55 | 17,36 |
| aggiratore | 3,32 | 1,2 | 34,4 | 87,1 | 4,3 | 125 | 2,3 | 0 | 0 | 12 | 10,07 | 10,3 |
| prudente | 2,62 | 4,3 | 29,9 | 80,4 | 13,2 | 65 | 1,3 | 0 | 0 | 11 | 10,42 | 10,19 |
| manovriero | 2,6 | 5,3 | 56,2 | 79,1 | 7,6 | 56 | 1,5 | 0 | 0 | 14 | 12,45 | 13,49 |
| principiante | 4,28 | 4,4 | 14,7 | 72,6 | 22,5 | 124 | 1,5 | 0 | 0 | 10 | 7,82 | 6,87 |
| distratto | 3,23 | 8,9 | 33,3 | 69,8 | 19,7 | 133 | 2,5 | 0 | 0 | 11 | 9,49 | 10,2 |
| difende_fermo | 3,06 | 6,8 | 38,7 | 69,7 | 20,8 | 64 | 1,3 | 0 | 0 | 12 | 10,35 | 11,35 |
| ordini_per_dodici_giornate | 2,3 | 4 | 14,8 | 0 | 87,8 | 0 | 0 | 0 | 0 | 10 | 9,72 | 7,88 |
| specchio | 0,68 | 58 | 61,8 | 41,2 | 17,6 | 0 | 0 | 0 | 0 | 11 | 9,29 | 10,85 |

## I quartieri generali, per profilo

| profilo | aperture col QG avversario scoperto | prese senza battaglia | occupazioni del proprio QG ogni 100 campagne | di cui respinte % | giornate col proprio QG scoperto | giornate accanto al QG avversario | attese | attese % delle campagne | attese senza battaglia % | attese finite con l'inverno % | giornate fronte a fronte |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 0 | 8 | 12,6 | 6,1 | 16,62 | 2,51 | 4 | 0,2 | 50 | 100 | 7,31 |
| diretto | 0 | 1 | 4,6 | 0 | 15,01 | 1,78 | 0 | 0 | – | – | 3,48 |
| attendista | 0 | 0 | 25 | 0 | 34,77 | 20,68 | 547 | 27,1 | 0,2 | 13,9 | 19,16 |
| difensore | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | – | – | 0,74 |
| aggiratore | 0 | 3 | 9,1 | 0,7 | 19,19 | 1,7 | 0 | 0 | – | – | 4,24 |
| prudente | 0 | 5 | 18,4 | 1,5 | 17,73 | 2,91 | 0 | 0 | – | – | 4,88 |
| manovriero | 0 | 1 | 11,6 | 8,4 | 11,87 | 1,7 | 0 | 0 | – | – | 5,09 |
| principiante | 0 | 9 | 27,8 | 0 | 23,03 | 4,31 | 0 | 0 | – | – | 7,32 |
| distratto | 0 | 13 | 18,5 | 1,9 | 16,14 | 2,82 | 2 | 0,1 | 0 | 0 | 6,43 |
| difende_fermo | 0 | 6 | 14,5 | 6 | 15,39 | 2,29 | 5 | 0,2 | 60 | 100 | 7,53 |
| ordini_per_dodici_giornate | 0 | 0 | 16 | 0 | 53,92 | 17,06 | 200 | 10 | 40 | 100 | 34,42 |
| specchio | 0 | 0 | 0 | – | 0 | 0,36 | 0 | 0 | – | – | 9,76 |

Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale avversario, senza entrarvi, per almeno 30 chiusure di giornata. È «senza battaglia» se finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.

## Lo stratega avversario, per profilo

Che cosa decide chi presidia il quartier generale avversario in ogni giornata in cui un gruppo armato del giocatore gli sta accanto, in per cento di quelle giornate; quante marce avversarie disfano la precedente, e quante ripetono quella di due marce prima (l'andirivieni); e i contrattacchi in cui chi difende ha vinto almeno una battaglia: quanti restano aperti fino all'inverno, e quante giornate passano dall'ultima battaglia alla conclusione.

| profilo | giornate d'assedio | altre minacce % | casella sbarrata % | esce % | nessun presidio % | nessuno in vista % | presidio senza provviste % | tutti sazi % | marce avversarie | disfano la precedente % | andirivieni % | difese con una battaglia vinta | aperte fino all'inverno % | giornate dopo l'ultima battaglia |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 6016 | 0,9 | 0 | 4,8 | 3,3 | 12,2 | 1,4 | 77,3 | 15600 | 9,3 | 0 | 342 | 0 | 1,22 |
| diretto | 6192 | 0 | 0 | 1,5 | 4,4 | 0 | 0,4 | 93,7 | 13370 | 3,6 | 0 | 313 | 0 | 1,04 |
| attendista | 38158 | 0 | 0,4 | 11,4 | 11,3 | 0 | 0 | 77 | 23018 | 9,6 | 0 | 1 | 0 | 1 |
| difensore | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 88040 | 19,6 | 0 | 0 | – | – |
| aggiratore | 6312 | 0 | 0 | 1,2 | 1,6 | 0 | 0,4 | 96,8 | 15845 | 5,9 | 0 | 554 | 0 | 1,23 |
| prudente | 8093 | 0 | 0,5 | 5,4 | 6,2 | 0 | 1,9 | 86 | 19266 | 5,5 | 0,1 | 62 | 0 | 1,06 |
| manovriero | 3405 | 0 | 0 | 1,5 | 2,3 | 9,9 | 0,1 | 86,2 | 12462 | 7,6 | 0 | 325 | 0 | 1,11 |
| principiante | 12959 | 1,1 | 2 | 13,4 | 4 | 0 | 7,3 | 72,3 | 21912 | 3,8 | 0,2 | 333 | 0 | 1,45 |
| distratto | 7100 | 0,4 | 0,3 | 7,4 | 4,5 | 6,7 | 1,4 | 79,4 | 19902 | 7,7 | 0 | 302 | 0 | 1,28 |
| difende_fermo | 5784 | 1,1 | 0,1 | 4,7 | 2,2 | 13,3 | 1,4 | 77,1 | 17393 | 9,7 | 0 | 207 | 0,5 | 1,4 |
| ordini_per_dodici_giornate | 32200 | 33,9 | 0,9 | 8 | 10,3 | 0 | 0 | 47 | 24200 | 17 | 0,2 | 0 | – | – |
| specchio | 640 | 0 | 6,2 | 0 | 0 | 0 | 0 | 93,8 | 49920 | 21,6 | 0 | 0 | – | – |

## I due regni dopo l'ultimo anno, per profilo

| profilo | forze proprie al primo anno | dopo l'ultimo | unità | forze avversarie al primo anno | dopo l'ultimo | unità | rapporto di forze sul fronte | reclutato per anno | anni con scioglimenti % | sciolto per anno | anni con scioglimenti avversari % | sciolto per anno (avversario) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 | 107 | 10 | 190 | 0 | 0 | 0,72 | 36,02 | 0 | 0 | 0,5 | 0,05 |
| diretto | 68 | 110 | 9 | 190 | 0 | 0 | 0,38 | 38,41 | 0 | 0 | 0,4 | 0,06 |
| attendista | 68 | 49,5 | 13 | 190 | 181 | 9 | 0,27 | 22,97 | 0 | 0 | 0 | 0 |
| difensore | 68 | 180 | 3 | 190 | 238 | 6 | 1,44 | 13,32 | 0 | 0 | 0 | 0 |
| aggiratore | 68 | 113 | 11 | 190 | 0 | 0 | 0,68 | 36,53 | 0 | 0 | 0,9 | 0,14 |
| prudente | 68 | 121,5 | 7 | 190 | 0 | 0 | 1,1 | 32,24 | 0 | 0 | 0,9 | 0,08 |
| manovriero | 68 | 94 | 6 | 190 | 0 | 0 | 0,66 | 35,35 | 0 | 0 | 0,6 | 0,1 |
| principiante | 68 | 68 | 8 | 190 | 115 | 6 | 0,73 | 32,71 | 0 | 0 | 0,1 | 0 |
| distratto | 68 | 96 | 12 | 190 | 0 | 0 | 0,66 | 31,83 | 0 | 0 | 0,5 | 0,05 |
| difende_fermo | 68 | 109 | 9 | 190 | 0 | 0 | 0,79 | 34,96 | 0 | 0 | 0,1 | 0 |
| ordini_per_dodici_giornate | 68 | 78 | 14 | 190 | 193 | 9 | 0,715 | 21,44 | 0 | 0 | 0 | 0 |
| specchio | 68 | 179 | 8 | 190 | 191 | 4 | 1,465 | 16,44 | 0 | 0 | 4 | 0,5 |

Il rapporto di forze sul fronte è la mediana, sui fronti che il giocatore apre, degli atomi armati che vi manda — alla partenza e con le chiamate — divisi per quelli che il regno avversario vi ha e vi fa accorrere.

## La crescita delle forze, anno per anno

Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 / 190 | 39 / 149 | 53,5 / 141 | 65 / 125 | 67 / 106 | 72 / 90 | 82 / 69 | 89 / 59 | 90 / 59,5 | 89 / 75 |
| diretto | 68 / 190 | 32 / 152 | 39 / 147 | 39 / 130 | 49 / 107,5 | 58 / 95,5 | 67 / 76,5 | 78 / 60,5 | 81,5 / 52,5 | 80 / 60,5 |
| attendista | 68 / 190 | 27 / 167 | 35 / 168 | 37 / 172 | 38 / 175 | 39 / 177,5 | 41 / 180 | 44 / 179 | 46 / 182 | 48 / 181 |
| difensore | 68 / 190 | 88 / 202 | 108 / 208 | 120 / 220 | 138 / 226 | 144 / 226 | 156 / 232 | 162 / 232 | 168 / 238 | 174 / 238 |
| aggiratore | 68 / 190 | 49 / 158 | 56 / 159 | 55 / 137 | 64 / 122 | 78 / 118 | 83 / 110,5 | 89 / 87 | 97 / 81 | 106,5 / 76,5 |
| prudente | 68 / 190 | 71 / 178 | 69 / 157 | 74 / 151,5 | 83 / 146 | 86,5 / 133,5 | 90,5 / 123,5 | 99 / 114 | 102 / 100 | 105,5 / 95 |
| manovriero | 68 / 190 | 32 / 146 | 52 / 128 | 44 / 110 | 61 / 97 | 69 / 69,5 | 75 / 56 | 81 / 52 | 76 / 62,5 | 73 / 61,5 |
| principiante | 68 / 190 | 71,5 / 178 | 47 / 147 | 44 / 146 | 42 / 143 | 43 / 140 | 49 / 136 | 49 / 133,5 | 53 / 138 | 55,5 / 136,5 |
| distratto | 68 / 190 | 35,5 / 148 | 51 / 153 | 52 / 133 | 56 / 121 | 61 / 104 | 69,5 / 92 | 72 / 90 | 76 / 95 | 84,5 / 87 |
| difende_fermo | 68 / 190 | 39 / 149 | 52 / 144 | 64 / 125 | 63,5 / 109,5 | 74 / 99 | 78 / 82 | 85 / 69,5 | 97 / 62 | 101 / 56 |
| ordini_per_dodici_giornate | 68 / 190 | 76 / 194 | 80 / 193 | 75 / 193 | 61 / 190 | 59 / 180 | 50 / 184 | 59 / 187 | 58 / 187 | 72 / 195 |
| specchio | 68 / 190 | 59 / 178 | 73 / 188 | 85 / 194 | 95 / 206 | 107 / 199 | 114 / 195 | 134 / 185 | 148 / 191 | 162 / 191 |

Campagne vinte e perse, per cento, anno per anno.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 53,5 / 38,5 | 35,8 / 39,4 | 67,5 / 20,9 | 67,3 / 24,3 | 71,5 / 16,1 | 67,3 / 21,9 | 78,7 / 11,5 | 90 / 6,2 | 82,4 / 10,8 | 80,6 / 6,5 |
| diretto | 54,5 / 45,5 | 15 / 85 | 26,2 / 73,8 | 47,1 / 52,9 | 53,2 / 46,8 | 58,2 / 41,8 | 73 / 27 | 75 / 25 | 77 / 23 | 78,9 / 21,1 |
| attendista | 1,5 / 98,5 | 5 / 95 | 1 / 95 | 1 / 93,6 | 3,9 / 75,1 | 4 / 83,1 | 1 / 87,1 | 2,5 / 84,7 | 2,5 / 85,6 | 3,4 / 85,8 |
| difensore | 0 / 20 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| aggiratore | 26,5 / 73,5 | 64,2 / 31,1 | 27,6 / 68,2 | 52,2 / 36,9 | 53,5 / 33,9 | 64,5 / 26 | 65,8 / 29,2 | 73,3 / 24,2 | 69,9 / 28,7 | 76,2 / 23,8 |
| prudente | 34 / 0,5 | 44,5 / 21 | 39,8 / 28,4 | 52,7 / 21,6 | 48 / 30,1 | 42 / 22,9 | 50 / 23,6 | 43,5 / 19,2 | 52,6 / 21,9 | 65,5 / 16,9 |
| manovriero | 50,7 / 43,1 | 74,5 / 15 | 51,1 / 41,9 | 63,1 / 22,2 | 77,2 / 13,2 | 73,8 / 10,1 | 82 / 5,2 | 88,8 / 6,1 | 70 / 15 | 85,7 / 14,3 |
| principiante | 88 / 12 | 57,8 / 41,6 | 31,4 / 67,1 | 31,8 / 66,8 | 30,5 / 68 | 36,8 / 62,8 | 35,3 / 61,8 | 42,4 / 56,8 | 46,4 / 51,2 | 43,2 / 55,9 |
| distratto | 42,9 / 47,5 | 43,8 / 45,6 | 49,6 / 37,9 | 55,2 / 31,8 | 59,8 / 29,7 | 57,6 / 32,4 | 63,1 / 25,8 | 71 / 17,6 | 72,3 / 17,7 | 73,8 / 18,7 |
| difende_fermo | 53,5 / 38,5 | 31,5 / 40,7 | 63,5 / 21,7 | 54,2 / 32,1 | 58,9 / 22,1 | 62 / 20,7 | 74,1 / 15,6 | 76 / 11,2 | 75,9 / 12,5 | 82,3 / 9,7 |
| ordini_per_dodici_giornate | 0 / 0 | 0 / 20 | 0 / 20 | 0 / 60 | 0 / 20 | 0 / 20 | 0 / 20 | 0 / 0 | 0 / 0 | 0 / 0 |
| specchio | 0 / 0 | 0 / 0 | 0 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 0 / 0 | 0 / 0 |

## I fronti

### capitale

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 247 | 75,3 | 10,1 | 14,6 | 21 | 2,85 | 2 | 33,7 | 1 |
| diretto | 306 | 60,8 | 39,2 | 0 | 18 | 2,06 | 0 | 31 | 0,62 |
| attendista | 2 | 50 | 50 | 0 | 54 | 5,5 | 0 | 9,1 | 0,59 |
| aggiratore | 310 | 57,1 | 42,9 | 0 | 17 | 2,46 | 0 | 23,6 | 0,725 |
| prudente | 214 | 53,3 | 0 | 0 | 21 | 3,32 | 0 | 14,5 | 1,28 |
| manovriero | 253 | 75,5 | 9,9 | 14,6 | 22 | 2,17 | 1,6 | 52,6 | 0,91 |
| principiante | 120 | 40,8 | 59,2 | 0 | 29,5 | 4,94 | 0 | 4 | 0,75 |
| distratto | 210 | 71,9 | 12,4 | 15,7 | 28 | 3,01 | 2,4 | 28,2 | 0,94 |
| difende_fermo | 244 | 74,2 | 8,2 | 17,6 | 21,5 | 2,75 | 4,9 | 34,6 | 1,165 |

### guado

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 386 | 65,5 | 30,8 | 3,6 | 23 | 2,58 | 1,6 | 46,1 | 0,85 |
| diretto | 288 | 77,1 | 22,9 | 0 | 15 | 1,42 | 0 | 62,4 | 0,9 |
| attendista | 1136 | 1,8 | 92,7 | 5,5 | 28 | 2,47 | 18 | 14,8 | 0,24 |
| difensore | 1560 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,41 |
| aggiratore | 785 | 51,1 | 48,9 | 0 | 18 | 1,9 | 5,4 | 37,8 | 0,68 |
| prudente | 453 | 48,6 | 17 | 12,8 | 28 | 2,23 | 6,4 | 43,9 | 1,1 |
| manovriero | 356 | 65,2 | 29,2 | 5,6 | 21 | 2,24 | 0,3 | 59,9 | 1 |
| principiante | 680 | 55,6 | 44,1 | 0,3 | 21 | 2,59 | 9,7 | 23,7 | 0,72 |
| distratto | 516 | 52,7 | 34,5 | 12,8 | 23 | 2,29 | 1,9 | 37,4 | 0,72 |
| difende_fermo | 407 | 61,9 | 29,7 | 8,4 | 24 | 2,52 | 0,5 | 46,3 | 0,85 |
| ordini_per_dodici_giornate | 1200 | 0 | 26,7 | 73,3 | 90 | 2,27 | 6,7 | 16,2 | 0,76 |
| specchio | 960 | 0 | 0 | 100 | 90 | 0,42 | 70,8 | 40 | 1,25 |

### istmo

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 512 | 52,9 | 19,9 | 27,1 | 19 | 1,93 | 12,3 | 30,4 | 0,65 |
| diretto | 962 | 40,7 | 59,3 | 0 | 11 | 1,76 | 0 | 26,2 | 0,33 |
| attendista | 432 | 2,8 | 70,1 | 27,1 | 45 | 3,09 | 1,6 | 5,5 | 0,31 |
| difensore | 40 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |
| aggiratore | 833 | 36,9 | 42,1 | 21 | 13 | 1,44 | 20,8 | 25 | 0,69 |
| prudente | 374 | 44,7 | 5,3 | 16,6 | 16 | 2,48 | 2,9 | 18,5 | 1,155 |
| manovriero | 569 | 52 | 23,4 | 24,6 | 17 | 1,45 | 12 | 46,9 | 0,64 |
| principiante | 734 | 43,2 | 54 | 2,9 | 21 | 3,69 | 1,1 | 9,6 | 0,64 |
| distratto | 561 | 49,2 | 30,7 | 20,1 | 23 | 2,14 | 8,9 | 25,5 | 0,57 |
| difende_fermo | 606 | 48,8 | 24,9 | 26,2 | 21 | 1,79 | 10,7 | 30,8 | 0,69 |
| ordini_per_dodici_giornate | 400 | 0 | 0 | 100 | 90 | 2,4 | 0 | 20,8 | 0,545 |
| specchio | 400 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,9 |

### pianura_lunga

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 490 | 68 | 24,9 | 7,1 | 21 | 2,39 | 1,4 | 38,7 | 0,58 |
| diretto | 544 | 66,2 | 33,8 | 0 | 17 | 1,71 | 0,4 | 37,1 | 0,29 |
| attendista | 409 | 4,2 | 94,9 | 1 | 24 | 2,78 | 1,7 | 10,7 | 0,21 |
| difensore | 400 | 0 | 10 | 90 | 90 | 1,1 | 0 | 90,9 | 1,63 |
| aggiratore | 610 | 63,8 | 35,6 | 0,7 | 19 | 1,59 | 8 | 44 | 0,68 |
| prudente | 607 | 45,5 | 26,7 | 6,3 | 22 | 1,89 | 12 | 34,5 | 0,93 |
| manovriero | 439 | 76,5 | 21,2 | 2,3 | 20 | 1,58 | 1,4 | 63 | 0,56 |
| principiante | 566 | 39,8 | 59 | 1,2 | 25 | 3,09 | 14,5 | 15,9 | 0,75 |
| distratto | 585 | 57,4 | 36,8 | 5,8 | 23 | 2,29 | 2,4 | 35,4 | 0,6 |
| difende_fermo | 479 | 60,8 | 27,3 | 11,9 | 22 | 2,28 | 1 | 38 | 0,59 |
| ordini_per_dodici_giornate | 400 | 0 | 0 | 100 | 90 | 2,3 | 0 | 4,3 | 0,63 |
| specchio | 320 | 62,5 | 0 | 37,5 | 20 | 1,88 | 0 | 60 | 2,305 |

### selva

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 447 | 76,5 | 23,5 | 0 | 24 | 2,28 | 0,2 | 41,7 | 0,67 |
| diretto | 641 | 44,3 | 55,7 | 0 | 20 | 1,75 | 0,6 | 34,6 | 0,375 |
| attendista | 39 | 5,1 | 94,9 | 0 | 24 | 0,74 | 46,2 | 10,3 | 0,24 |
| aggiratore | 470 | 68,7 | 31,3 | 0 | 21 | 1,92 | 0,9 | 40,1 | 0,67 |
| prudente | 513 | 45,8 | 38,4 | 0,2 | 27 | 2,06 | 16,8 | 31,8 | 1,25 |
| manovriero | 418 | 72,5 | 27,5 | 0 | 23 | 1,93 | 0,7 | 58,5 | 0,61 |
| principiante | 472 | 31,4 | 68 | 0,6 | 28 | 2,92 | 12,3 | 16,4 | 0,83 |
| distratto | 450 | 62 | 37,1 | 0,9 | 26 | 2,27 | 2 | 38 | 0,75 |
| difende_fermo | 447 | 70,7 | 25,3 | 4 | 27 | 2,25 | 0,2 | 42,9 | 0,74 |
| specchio | 320 | 0 | 0 | 100 | 90 | 1,12 | 25 | 88,9 | 3,35 |

## Lo specchio: i fronti a forze pari

Le stesse forze alle due parti. DAI DUE CAPI: il giocatore attacca col profilo di chi attacca — un gruppo solo, dritto sul quartier generale avversario — e l'avversario difende col suo stratega e con l'ufficiale di quel fronte, una volta sulla mappa com'è e una sulla mappa capovolta, dove il giocatore parte dal capo che nel gioco è dell'avversario. Dice se una mappa è vinta o persa in partenza da uno dei due capi. A CONDOTTA PARI: alle due parti lo stratega dell'avversario; dice quanto pesa stare dalla parte del giocatore, tolte l'abilità, le forze e la mappa.

| mappa | misura | campagne | vince la parte del giocatore % | vince la parte dell'avversario % | inverno % | senza battaglie % | giornate (mediana) | battaglie vinte dalla parte del giocatore % |
|---|---|---|---|---|---|---|---|---|
| fronte_guado | dal proprio capo | 300 | 90 | 10 | 0 | 9,3 | 13 | 100 |
| fronte_guado | dal capo avversario | 300 | 70,7 | 29,3 | 0 | 9,7 | 13 | 99,4 |
| fronte_guado | a condotta pari | 300 | 12 | 1,3 | 86,7 | 36 | 90 | 61,8 |
| fronte_istmo | dal proprio capo | 300 | 99,7 | 0,3 | 0 | 0 | 10 | 99,3 |
| fronte_istmo | dal capo avversario | 300 | 100 | 0 | 0 | 0 | 10 | 99 |
| fronte_istmo | a condotta pari | 300 | 10,7 | 1,7 | 87,7 | 36,3 | 90 | 55,6 |
| fronte_pianura_lunga | dal proprio capo | 300 | 87,7 | 12,3 | 0 | 0,3 | 15 | 98,4 |
| fronte_pianura_lunga | dal capo avversario | 300 | 87,3 | 12,7 | 0 | 0,3 | 15 | 98,1 |
| fronte_pianura_lunga | a condotta pari | 300 | 21,3 | 2,7 | 76 | 36 | 90 | 59,8 |
| fronte_selva | dal proprio capo | 300 | 68 | 32 | 0 | 9,3 | 20 | 96,7 |
| fronte_selva | dal capo avversario | 300 | 36,3 | 63,7 | 0 | 35,7 | 18 | 99,2 |
| fronte_selva | a condotta pari | 300 | 15 | 0,3 | 84,7 | 36,3 | 90 | 63,8 |
| fronte_capitale | dal proprio capo | 300 | 100 | 0 | 0 | 0 | 15 | 99 |
| fronte_capitale | dal capo avversario | 300 | 100 | 0 | 0 | 0 | 15 | 99 |
| fronte_capitale | a condotta pari | 300 | 16,3 | 0,7 | 83 | 36 | 90 | 61,9 |

## Chi gioca: quanto ordina e che cosa sbaglia

| profilo | ordini per campagna | giornate con marce | giornate chiuse col comando | gruppi dimenticati | marce sbagliate | riunioni | richiami impediti | giornate senza provviste | gruppi rientrati in patria ogni 100 campagne |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 91,84 | 16,21 | 0 | 0 | 0 | 0,41 | 0 | 5,1 | 55,6 |
| diretto | 38,77 | 10,08 | 0 | 0 | 0 | 0,54 | 0 | 0,4 | 37,2 |
| attendista | 122,87 | 12,19 | 0 | 0 | 0 | 0,39 | 0 | 3,2 | 105 |
| difensore | 265,58 | 0 | 0 | 0 | 0 | 1,04 | 0 | 0,56 | 0 |
| aggiratore | 53,67 | 12,35 | 0 | 0 | 0 | 0,3 | 0 | 1,96 | 51,3 |
| prudente | 100,44 | 14,03 | 0 | 0 | 0 | 1,21 | 0,95 | 2,39 | 12,5 |
| manovriero | 76,58 | 14,88 | 0 | 0 | 0 | 0,24 | 0 | 2,68 | 10,9 |
| principiante | 64,43 | 14,21 | 9,43 | 11,4 | 0,97 | 0 | 0 | 4,73 | 48,3 |
| distratto | 81,42 | 17,14 | 9,71 | 11,18 | 0,94 | 0,32 | 0 | 4,96 | 66,8 |
| difende_fermo | 101,09 | 13,45 | 0 | 0 | 0 | 0,55 | 0 | 5,93 | 50,5 |
| ordini_per_dodici_giornate | 64,04 | 10,36 | 67,82 | 0 | 0 | 0 | 0 | 68,78 | 86 |
| specchio | 446,66 | 37,1 | 0 | 0 | 0 | 0 | 0 | 14,92 | 8 |

## Le notizie

Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.

| arrivo | notizie | contengono il vero % | ampiezza media | scarto medio dal vero | livello medio |
|---|---|---|---|---|---|
| 1 | 95564 | 85,8 | 15,13 | 5,88 | 1,22 |
| 2 | 95564 | 95,9 | 15,05 | 4,14 | 1,25 |
| 3 | 95564 | 98,9 | 11,25 | 3,33 | 2,22 |
| 4 | 95564 | 100 | 11,23 | 3,27 | 2,23 |
| 5 | 95564 | 100 | 7,64 | 1,36 | 3,18 |

Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.

| profilo | fronte davvero più debole % |
|---|---|
| metodico | 92,3 |
| diretto | 50 |
| attendista | 47,6 |
| difensore | 98 |
| aggiratore | 93 |
| prudente | 96,5 |
| manovriero | 90,8 |
| principiante | 47,7 |
| distratto | 79,3 |
| difende_fermo | 92,9 |
| ordini_per_dodici_giornate | 50 |
| specchio | 46 |

## I bivi

Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.

### fronte_del_terzo_anno

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | guado | 63,8 | 24,3 | 11,9 | 3,26 | 7,1 | 38,1 | 109 | 0 | 82,9 | 0 | 42,8 | 41 | 75,5 | 5 | 88 | 7 |
| metodico | istmo | 63,8 | 23,8 | 12,4 | 3,22 | 9,4 | 38,9 | 109 | 0 | 82,1 | 0 | 44,4 | 43 | 76,7 | 5 | 91 | 7 |
| metodico | pianura_lunga | 63 | 25 | 11,9 | 3,2 | 7,3 | 37,2 | 106,5 | 0 | 89,2 | 0 | 40,5 | 40 | 72,6 | 5 | 89 | 7 |
| diretto | guado | 53,3 | 46,7 | 0 | 2,91 | 0,1 | 35,1 | 110,5 | 0 | 45,2 | 0 | 56 | 26 | 86,5 | 5 | 93 | 8 |
| diretto | istmo | 53,4 | 46,6 | 0 | 2,93 | 0,1 | 34,7 | 108 | 0 | 46,2 | 0 | 56,6 | 26 | 87,3 | 5 | 93 | 8 |
| diretto | pianura_lunga | 49 | 51 | 0 | 2,77 | 0 | 31,9 | 110 | 0 | 62,4 | 0 | 57,4 | 27 | 87,8 | 5 | 94 | 8 |

### notizie

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | sceglie_il_piu_debole | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | non_le_ascolta | 56,6 | 31,9 | 11,5 | 3,15 | 10,8 | 32,8 | 100,5 | 0 | 52,2 | 0 | 42,8 | 43 | 71,8 | 5 | 79 | 8 |
| metodico | sceglie_il_piu_forte | 56,3 | 34,6 | 9,1 | 3,23 | 13,1 | 33,1 | 95 | 0 | 27,8 | 0 | 47,9 | 45 | 68,8 | 5 | 74 | 8 |
| metodico | sempre_lo_stesso_fronte | 61,3 | 28,6 | 10,1 | 3,24 | 10,9 | 36,4 | 97,5 | 0 | 64,5 | 0 | 43,5 | 42 | 72,4 | 5 | 94 | 7 |
| diretto | sceglie_il_piu_debole | 46,3 | 53,7 | 0 | 3,03 | 0 | 26,7 | 99 | 0 | 96,1 | 0 | 64,2 | 28 | 90,7 | 5 | 92 | 8 |
| diretto | non_le_ascolta | 52,9 | 47,1 | 0 | 2,92 | 0,1 | 34 | 110 | 0 | 49 | 0 | 57,5 | 27 | 87,1 | 5 | 92 | 8 |
| diretto | sceglie_il_piu_forte | 50 | 50 | 0 | 2,98 | 0 | 32,7 | 111 | 0 | 27,6 | 0 | 60,3 | 27 | 83,9 | 5 | 89 | 8 |
| diretto | sempre_lo_stesso_fronte | 50 | 50 | 0 | 2,97 | 0 | 30,8 | 97,5 | 0 | 60,5 | 0 | 61,9 | 28 | 87,6 | 5 | 96 | 7 |
| aggiratore | sceglie_il_piu_debole | 52,9 | 40,6 | 6,6 | 3,31 | 1,4 | 34,5 | 114 | 0 | 93,7 | 0 | 87,9 | 28 | 83,5 | 5 | 91 | 8 |
| aggiratore | non_le_ascolta | 50,6 | 45 | 4,5 | 3,34 | 2,1 | 30,7 | 104 | 0 | 56 | 0 | 87,5 | 25 | 81,6 | 5 | 79 | 8 |
| aggiratore | sceglie_il_piu_forte | 46,7 | 48,6 | 4,7 | 3,16 | 11,7 | 28 | 93,5 | 24 | 23,6 | 0 | 81,1 | 24 | 79,4 | 4 | 49 | 8 |
| aggiratore | sempre_lo_stesso_fronte | 50,2 | 45,6 | 4,2 | 3,29 | 4,7 | 32,4 | 99,5 | 0 | 51,6 | 0 | 86,6 | 25 | 81,9 | 5 | 80 | 8 |

### chi_resta_in_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuno | 62,4 | 23,6 | 14 | 3,04 | 10 | 37,9 | 105,5 | 0 | 92,7 | 0 | 38,3 | 41 | 75,3 | 5 | 87 | 7 |
| metodico | non_armata | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | riserva | 53,9 | 25,3 | 20,8 | 2,87 | 2,4 | 39,6 | 109 | 0 | 95 | 0 | 36,4 | 44 | 73,6 | 5 | 88 | 8,5 |
| diretto | nessuno | 52,9 | 47,1 | 0 | 2,92 | 0,1 | 34 | 110 | 0 | 49 | 0 | 57,5 | 27 | 87,1 | 5 | 92 | 8 |
| diretto | non_armata | 50,8 | 49,2 | 0 | 2,88 | 0 | 34,5 | 105 | 0 | 48,3 | 0 | 55,8 | 24 | 89,9 | 5 | 87 | 8 |
| diretto | riserva | 51,6 | 48,4 | 0 | 2,91 | 0,2 | 34,1 | 111 | 0 | 49,4 | 0 | 52,4 | 26 | 87,8 | 5 | 97 | 8 |

### che_cosa_reclutare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tutte | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | leggere | 60,2 | 25,9 | 13,9 | 3,49 | 10,5 | 34 | 117 | 0 | 91,7 | 0 | 43,5 | 46 | 70,4 | 5 | 95 | 8 |
| metodico | pesanti | 62,6 | 26,1 | 11,3 | 2,81 | 9,6 | 42,8 | 89 | 0 | 92,4 | 0 | 32,7 | 32 | 78,2 | 5 | 79 | 8 |
| metodico | cavalleria | 26,6 | 62,7 | 10,7 | 2,01 | 16,7 | 21,1 | 38 | 169 | 92,9 | 0 | 19 | 21 | 28 | 1 | 5 | 9 |
| metodico | nessuna | 29,4 | 60 | 10,6 | 0,68 | 84,3 | 26,2 | 3 | 226 | 88,1 | 0 | 6,9 | 0 | 2,2 | 0 | 0 | – |
| diretto | tutte | 52,9 | 47,1 | 0 | 2,92 | 0,1 | 34 | 110 | 0 | 49 | 0 | 57,5 | 27 | 87,1 | 5 | 92 | 8 |
| diretto | leggere | 27,1 | 72,9 | 0 | 2,92 | 0 | 14,4 | 62 | 129,5 | 45 | 0 | 36,1 | 18 | 50 | 2 | 2 | 10 |
| diretto | pesanti | 37,6 | 62,4 | 0 | 2,14 | 0 | 33,9 | 58 | 87,5 | 42,3 | 0 | 44,4 | 17 | 63 | 3 | 27 | 7 |
| diretto | cavalleria | 15,2 | 84,8 | 0 | 1,96 | 11,5 | 12,1 | 34 | 188,5 | 35,3 | 0 | 14,4 | 14 | 20 | 1 | 0 | – |
| diretto | nessuna | 40 | 60 | 0 | 0,42 | 90 | 31,4 | 0 | 230 | 80 | 0 | 10 | 0 | 0 | 0 | 0 | – |

### quando_spendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | subito | 70,7 | 19,6 | 9,7 | 3,26 | 5,5 | 41,1 | 102,5 | 0 | 93,3 | 0 | 41 | 34 | 75,7 | 5 | 96 | 6 |
| metodico | distribuito | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | tardi | 63,4 | 28,4 | 8,2 | 2,92 | 13,7 | 37,8 | 122,5 | 0 | 90,8 | 0 | 39,7 | 38 | 70,1 | 5 | 87 | 8 |

### addestrare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | addestra | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | non_addestra | 66,9 | 20,6 | 12,5 | 3,21 | 10,9 | 41,3 | 118,5 | 0 | 91,9 | 0 | 42,2 | 42,5 | 77,2 | 5 | 95 | 7 |

### come_muoversi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | dritta | 68,6 | 28 | 3,4 | 3,58 | 1,3 | 36,1 | 105 | 0 | 93 | 0 | 54,2 | 36 | 78,8 | 5 | 98 | 7 |
| metodico | aggira | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | difende | 0 | 0 | 100 | 0 | 100 | – | 170 | 238 | 98 | 0 | 0 | 90 | – | 0 | 0 | – |

### entrare_o_attendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | entra | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | attende | 13 | 39,1 | 47,9 | 2,56 | 18 | 27,5 | 67 | 158,5 | 97,9 | 0 | 5,2 | 78 | 19,5 | 1 | 0 | – |
| diretto | entra | 52,9 | 47,1 | 0 | 2,92 | 0,1 | 34 | 110 | 0 | 49 | 0 | 57,5 | 27 | 87,1 | 5 | 92 | 8 |
| diretto | attende | 0 | 100 | 0 | 2,42 | 0 | 12,9 | 45 | 179 | 47,3 | 0 | 20,1 | 24 | – | 0 | 0 | – |

### guardia_al_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 77,6 | 21,4 | 1,1 | 3,94 | 3,4 | 37,8 | 102 | 0 | 93,3 | 0 | 55,6 | 31 | 91 | 5 | 100 | 6 |
| metodico | una | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | due | 45,9 | 15,2 | 38,9 | 2,54 | 1,5 | 44,4 | 98,5 | 0 | 97 | 0 | 27,8 | 88 | 70,2 | 5 | 55 | 9 |
| diretto | nessuna | 52,9 | 47,1 | 0 | 2,92 | 0,1 | 34 | 110 | 0 | 49 | 0 | 57,5 | 27 | 87,1 | 5 | 92 | 8 |
| diretto | una | 51,4 | 48,6 | 0 | 2,88 | 0,2 | 34,7 | 106 | 0 | 51,5 | 0 | 56,4 | 28 | 90,6 | 5 | 90 | 8 |
| diretto | due | 51,4 | 48,6 | 0 | 2,88 | 0,2 | 34,7 | 106 | 0 | 51,5 | 0 | 56,4 | 28 | 90,6 | 5 | 90 | 8 |

### riprendere_il_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | torna | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | non_torna | 66,5 | 22,4 | 11,1 | 3,24 | 8,7 | 39,3 | 109,5 | 0 | 93,1 | 0 | 41,7 | 39,5 | 76,6 | 5 | 94 | 7 |
| diretto | torna | 52,6 | 47,4 | 0 | 2,91 | 0,1 | 34,5 | 110 | 0 | 48,9 | 0 | 57 | 27 | 87,9 | 5 | 91 | 8 |
| diretto | non_torna | 52,9 | 47,1 | 0 | 2,92 | 0,1 | 34 | 110 | 0 | 49 | 0 | 57,5 | 27 | 87,1 | 5 | 92 | 8 |

### quanti_gruppi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_riunisce | 70,8 | 19,3 | 9,8 | 3,74 | 9,3 | 35 | 101,5 | 0 | 91,8 | 0 | 45,2 | 40 | 83,5 | 5 | 94 | 7 |
| metodico | uno | 65,2 | 32,4 | 2,4 | 2,17 | 10,4 | 54 | 103 | 0 | 88,2 | 0 | 43,8 | 28 | 51,5 | 5 | 100 | 7 |
| metodico | due | 56,4 | 28,1 | 15,5 | 2,54 | 2,7 | 46,2 | 99 | 0 | 94,4 | 0 | 27,5 | 38 | 76,5 | 5 | 89 | 7 |
| metodico | tre | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| diretto | non_riunisce | 47,9 | 51,8 | 0,3 | 3,84 | 0 | 24,3 | 102 | 0 | 44,7 | 0 | 57,2 | 27 | 82,2 | 5 | 73 | 8 |
| diretto | uno | 52,9 | 47,1 | 0 | 2,92 | 0,1 | 34 | 110 | 0 | 49 | 0 | 57,5 | 27 | 87,1 | 5 | 92 | 8 |
| diretto | due | 48,5 | 51,4 | 0,1 | 3,76 | 0 | 24,6 | 97 | 0 | 44 | 0 | 57,5 | 27 | 80,3 | 5 | 80 | 8 |
| diretto | tre | 47,9 | 51,8 | 0,3 | 3,83 | 0 | 24,3 | 101 | 0 | 44,7 | 0 | 57,2 | 27 | 82,2 | 5 | 73 | 8 |

### ritirarsi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | a_meta_delle_forze | 59,9 | 9,4 | 6,9 | 3 | 4,2 | 39,9 | 112 | 0 | 92,3 | 0 | 41,5 | 30 | 66,5 | 5 | 95 | 8 |
| metodico | a_tre_quarti | 38,5 | 5,4 | 5,9 | 2,44 | 7,6 | 37,7 | 112,5 | 33,5 | 93,3 | 0 | 44,1 | 25 | 32 | 4 | 48 | 9 |

### riordinare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | riordina | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | non_riordina | 59,7 | 27,7 | 12,6 | 3,31 | 5,7 | 34,1 | 105 | 0 | 93,8 | 0 | 38,6 | 39 | 73,8 | 5 | 80 | 8 |

### resa_in_battaglia

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | di_serie | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | mai | 63,8 | 25,9 | 10,3 | 2,58 | 6,3 | 56 | 91,5 | 0 | 90,8 | 0 | 37,1 | 33 | 85,9 | 5 | 88 | 7 |
| metodico | a_un_quarto_delle_perdite | 59,8 | 30,5 | 9,7 | 4,46 | 7,5 | 21,4 | 104 | 0 | 94,1 | 0 | 53,3 | 42 | 66,7 | 5 | 88 | 8 |
| diretto | di_serie | 52,9 | 47,1 | 0 | 2,92 | 0,1 | 34 | 110 | 0 | 49 | 0 | 57,5 | 27 | 87,1 | 5 | 92 | 8 |
| diretto | mai | 57,6 | 42,4 | 0 | 2,06 | 0,1 | 62,4 | 103 | 0 | 51,1 | 0 | 67 | 25 | 93,9 | 5 | 98 | 8 |
| diretto | a_un_quarto_delle_perdite | 33,6 | 66,4 | 0 | 3,91 | 0 | 14,5 | 79 | 90 | 37,4 | 0 | 39,1 | 20 | 71,9 | 3 | 23 | 8 |

### come_combattere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tattico | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | manovriero | 67,4 | 22,4 | 10,2 | 3,55 | 8,2 | 37,6 | 110,5 | 0 | 90,7 | 0 | 48,4 | 43 | 76,6 | 5 | 98 | 7 |

### secondo_fronte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 69,1 | 17,9 | 13 | 3,06 | 2,8 | 41,2 | 108 | 0 | 96,1 | 0 | 31 | 34 | 77,8 | 5 | 90 | 8 |
| metodico | insieme | 43 | 50,4 | 6,6 | 3,3 | 2,1 | 33,2 | 101,5 | 0 | 92,1 | 0 | 88 | 27 | 60,1 | 5 | 73 | 8 |
| metodico | dopo_comunque | 49,5 | 40 | 10,5 | 3,75 | 12,8 | 33 | 100 | 0 | 92,5 | 0 | 63,4 | 57 | 65,6 | 5 | 97 | 7 |
| metodico | dopo_se_alla_pari | 63,5 | 25,2 | 11,3 | 3,42 | 9,2 | 37,4 | 102 | 0 | 92,1 | 0 | 43,8 | 44 | 71,4 | 5 | 93 | 7 |
| metodico | dopo_se_in_forze | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | dopo_se_al_doppio | 66,8 | 21,7 | 11,5 | 3,2 | 8,3 | 39,8 | 113 | 0 | 93 | 0 | 40,3 | 39 | 75,3 | 5 | 93 | 8 |
| diretto | mai | 70,3 | 29,7 | 0 | 2,49 | 1,1 | 47,2 | 109 | 0 | 52 | 0 | 39,6 | 20 | 88,1 | 5 | 90 | 7 |
| diretto | insieme | 40,8 | 59,2 | 0 | 3,01 | 0 | 32,9 | 97,5 | 60 | 48,5 | 0 | 84,1 | 18 | 73,3 | 4 | 31 | 9 |
| diretto | dopo_comunque | 52,9 | 47,1 | 0 | 2,92 | 0,1 | 34 | 110 | 0 | 49 | 0 | 57,5 | 27 | 87,1 | 5 | 92 | 8 |
| diretto | dopo_se_alla_pari | 59 | 41 | 0,1 | 2,7 | 0 | 38,6 | 108 | 0 | 50,6 | 0 | 47,8 | 22 | 88,1 | 5 | 91 | 8 |
| diretto | dopo_se_in_forze | 60,9 | 39 | 0,1 | 2,66 | 0 | 40,4 | 112 | 0 | 50,4 | 0 | 47,1 | 21 | 89,6 | 5 | 90 | 8 |
| diretto | dopo_se_al_doppio | 61,4 | 38,5 | 0,1 | 2,62 | 0 | 41,2 | 116 | 0 | 49,7 | 0 | 45,8 | 21 | 89,4 | 5 | 89 | 8 |

### difesa_di_un_territorio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | con_tutto | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | con_la_riserva | 59,4 | 30,9 | 9,7 | 2,9 | 9,2 | 39,2 | 108 | 0 | 93,8 | 0 | 37,1 | 23 | 0 | 5 | 98 | 7 |
| metodico | non_difende | 59,4 | 30,9 | 9,7 | 2,9 | 9,2 | 39,2 | 108 | 0 | 93,8 | 0 | 37,1 | 23 | 0 | 5 | 98 | 7 |
| diretto | con_tutto | 52,9 | 47,1 | 0 | 2,92 | 0,1 | 34 | 110 | 0 | 49 | 0 | 57,5 | 27 | 87,1 | 5 | 92 | 8 |
| diretto | con_la_riserva | 45 | 55 | 0 | 2,74 | 0,1 | 35,9 | 108,5 | 0 | 52,3 | 0 | 62,4 | 24 | 0 | 5 | 98 | 8 |
| diretto | non_difende | 45 | 55 | 0 | 2,74 | 0,1 | 35,9 | 108,5 | 0 | 52,3 | 0 | 62,4 | 24 | 0 | 5 | 98 | 8 |

### chiamata_dalla_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| prudente | mai | 43,8 | 28,5 | 12,6 | 2,34 | 6,1 | 31,3 | 121 | 33,5 | 96,8 | 0 | 17,7 | 26 | 24,6 | 4 | 49 | 9 |
| prudente | subito | 46,1 | 23,7 | 11,1 | 2,52 | 1,6 | 32,3 | 116,5 | 0 | 96,7 | 0 | 16 | 25 | 21,3 | 5 | 57 | 9 |
| prudente | dopo_una_sconfitta | 46,7 | 20,5 | 7,6 | 2,65 | 4,2 | 29,7 | 120,5 | 0 | 96,7 | 0 | 16,8 | 25 | 23,9 | 5 | 58 | 9 |

### difficolta

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | facile | 71,6 | 16,2 | 12,2 | 3,06 | 9,3 | 41 | 109,5 | 0 | 93,7 | 0 | 19,6 | 25 | 86 | 5 | 99 | 6 |
| metodico | media | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | difficile | 55,9 | 31 | 13 | 3,22 | 10,3 | 33,8 | 98 | 0 | 94,3 | 0 | 45,4 | 44 | 68,4 | 5 | 68 | 8 |
| diretto | facile | 58,3 | 41,7 | 0 | 2,87 | 0 | 39,7 | 113 | 0 | 66,4 | 0 | 60,1 | 27 | 96,9 | 5 | 100 | 6 |
| diretto | media | 52,9 | 47,1 | 0 | 2,92 | 0,1 | 34 | 110 | 0 | 49 | 0 | 57,5 | 27 | 87,1 | 5 | 92 | 8 |
| diretto | difficile | 50,7 | 49,3 | 0 | 3,05 | 0 | 36 | 100,5 | 0 | 50,5 | 0 | 62,6 | 28 | 75,8 | 5 | 76 | 8 |
| manovriero | facile | 69,9 | 18,7 | 11,4 | 2,36 | 6,1 | 57,6 | 91 | 0 | 91,6 | 0 | 23,9 | 26 | 68,9 | 5 | 98 | 6 |
| manovriero | media | 66,6 | 22,9 | 10,5 | 2,59 | 5,3 | 57 | 94,5 | 0 | 90,7 | 0 | 42 | 35,5 | 82,9 | 5 | 94 | 7 |
| manovriero | difficile | 63,7 | 26,7 | 9,6 | 2,71 | 6,2 | 56,3 | 87 | 0 | 88,9 | 0 | 53 | 38 | 77,1 | 5 | 87 | 7 |
| principiante | facile | 58,9 | 39,9 | 1,2 | 4,3 | 4 | 18 | 97 | 0 | 55,8 | 0 | 18,6 | 29 | 61,2 | 5 | 78 | 7 |
| principiante | media | 43,8 | 55 | 1,2 | 4,32 | 4,6 | 15,1 | 67 | 109,5 | 48,3 | 0 | 35,3 | 30 | 59,8 | 2 | 24 | 9 |
| principiante | difficile | 35,5 | 64,2 | 0,3 | 4,19 | 5,5 | 12,5 | 47 | 198 | 43,5 | 0 | 32,2 | 28,5 | 49,9 | 1 | 9 | 9 |
| distratto | facile | 65,6 | 26,2 | 8,2 | 3,29 | 6 | 35,9 | 101,5 | 0 | 85,3 | 0 | 25,8 | 30 | 65,8 | 5 | 99 | 7 |
| distratto | media | 58,4 | 30,3 | 11,3 | 3,24 | 8,9 | 34,2 | 99 | 0 | 80,5 | 0 | 42,5 | 44 | 63,6 | 5 | 82 | 8 |
| distratto | difficile | 47,6 | 40,5 | 11,9 | 3,1 | 10,9 | 29 | 89 | 40 | 81,5 | 0 | 44,6 | 43 | 48,1 | 4 | 49 | 8 |

### guardia_in_difesa

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 68 | 20,9 | 11,1 | 3,23 | 8,9 | 39,3 | 111 | 0 | 92,6 | 0 | 41,9 | 39 | 89,1 | 5 | 96 | 7 |
| metodico | una | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | due | 66,8 | 21,5 | 11,7 | 3,22 | 8,6 | 39,1 | 106,5 | 0 | 92,3 | 0 | 41,1 | 41 | 76,8 | 5 | 97 | 7 |
| principiante | nessuna | 43,8 | 55 | 1,2 | 4,32 | 4,6 | 15,1 | 67 | 109,5 | 48,3 | 0 | 35,3 | 30 | 59,8 | 2 | 24 | 9 |
| principiante | una | 44,5 | 53,8 | 1,7 | 4,26 | 5,1 | 14,7 | 75 | 90 | 46,3 | 0 | 32,7 | 29 | 45,2 | 3 | 35 | 8 |
| principiante | due | 39 | 58,2 | 2,8 | 4,18 | 5,7 | 13,1 | 70,5 | 112 | 46,6 | 0 | 29 | 29 | 35,5 | 2 | 22 | 9 |

### con_le_reclute

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | apre | 64,6 | 23,5 | 11,9 | 3,25 | 5,6 | 39,8 | 107,5 | 0 | 93,9 | 0 | 39,9 | 40 | 73,4 | 5 | 94 | 7 |
| metodico | in_forze | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | attende | 68,3 | 19,9 | 11,8 | 3,17 | 15 | 39,9 | 115 | 0 | 92,2 | 0 | 42,6 | 39 | 76,9 | 5 | 95 | 8 |
| diretto | apre | 52,9 | 47,1 | 0 | 2,92 | 0,1 | 34 | 110 | 0 | 49 | 0 | 57,5 | 27 | 87,1 | 5 | 92 | 8 |
| diretto | in_forze | 58,3 | 37,6 | 4,1 | 2,86 | 14,1 | 37,7 | 111,5 | 0 | 60,2 | 0 | 60,4 | 29 | 86,8 | 5 | 90 | 8 |
| diretto | attende | 58,5 | 37,5 | 4,1 | 2,85 | 15,3 | 38,1 | 111,5 | 0 | 59,7 | 0 | 60,1 | 29 | 86,8 | 5 | 87 | 8 |

### senza_viveri

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | raccoglie | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | prosegue | 62,4 | 24,6 | 13 | 3,21 | 5,5 | 37,6 | 112,5 | 0 | 95,1 | 0 | 35,5 | 37 | 71,6 | 5 | 90 | 8 |
| attendista | raccoglie | 2,1 | 88,8 | 9,1 | 2,66 | 11,5 | 12 | 50 | 180 | 47,4 | 0 | 0,9 | 28 | 10 | 0 | 0 | – |
| attendista | prosegue | 1,2 | 87,9 | 10,9 | 2,59 | 11,8 | 12,1 | 51 | 195 | 48,7 | 0 | 0 | 28 | – | 0 | 0 | – |

### come_si_difende

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | va_al_campo | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | resta | 61 | 23,9 | 15,2 | 3,04 | 8,2 | 39,6 | 115 | 0 | 93 | 0 | 36,6 | 43 | 54,4 | 5 | 92 | 8 |
| principiante | va_al_campo | 46,3 | 52,2 | 1,5 | 4,26 | 4,5 | 15,6 | 79 | 89,5 | 49,9 | 0 | 34,2 | 31 | 52,4 | 3 | 41 | 8 |
| principiante | resta | 39,1 | 55,8 | 5,1 | 4 | 7 | 12,9 | 70,5 | 107 | 47,8 | 0 | 28,3 | 30 | 28,9 | 2 | 20 | 8,5 |

### scorte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_ne_compra | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107,5 | 0 | 92,9 | 0 | 41,2 | 40 | 74,2 | 5 | 94 | 7 |
| metodico | le_compra | 64,5 | 24,8 | 10,7 | 3,2 | 7,3 | 38,3 | 108 | 0 | 92,6 | 0 | 38,3 | 39 | 73,2 | 5 | 89 | 7 |
| attendista | non_ne_compra | 2,5 | 89,9 | 7,6 | 2,79 | 1,8 | 11,3 | 54 | 181 | 46,8 | 0 | 1,4 | 25 | 0 | 0 | 0 | – |
| attendista | le_compra | 2,1 | 88,8 | 9,1 | 2,66 | 11,5 | 12 | 50 | 180 | 47,4 | 0 | 0,9 | 28 | 10 | 0 | 0 | – |
| aggiratore | non_ne_compra | 52,6 | 41,9 | 5,4 | 3,3 | 1,4 | 34,9 | 112 | 0 | 93,6 | 0 | 86,9 | 28 | 82,3 | 5 | 84 | 8 |
| aggiratore | le_compra | 52,9 | 40,6 | 6,6 | 3,31 | 1,4 | 34,5 | 114 | 0 | 93,7 | 0 | 87,9 | 28 | 83,5 | 5 | 91 | 8 |
| prudente | non_ne_compra | 44,8 | 17,3 | 6,3 | 2,67 | 3 | 28,2 | 123 | 0 | 96,1 | 0 | 16,4 | 23,5 | 25 | 5 | 52 | 9 |
| prudente | le_compra | 46,7 | 20,5 | 7,6 | 2,65 | 4,2 | 29,7 | 120,5 | 0 | 96,7 | 0 | 16,8 | 25 | 23,9 | 5 | 58 | 9 |
| manovriero | non_ne_compra | 65,2 | 25,1 | 9,7 | 2,56 | 6,1 | 55,8 | 89 | 0 | 90,4 | 0 | 38,3 | 32 | 86,8 | 5 | 92 | 7 |
| manovriero | le_compra | 66,6 | 22,9 | 10,5 | 2,59 | 5,3 | 57 | 94,5 | 0 | 90,7 | 0 | 42 | 35,5 | 82,9 | 5 | 94 | 7 |
| principiante | non_ne_compra | 43,8 | 55 | 1,2 | 4,32 | 4,6 | 15,1 | 67 | 109,5 | 48,3 | 0 | 35,3 | 30 | 59,8 | 2 | 24 | 9 |
| principiante | le_compra | 51,7 | 46,9 | 1,4 | 4,46 | 3,7 | 18 | 79 | 60 | 52,8 | 0 | 40,1 | 31 | 65,2 | 4 | 44 | 8 |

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

