# Rapporto di bilanciamento

Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). Codice al commit `6c3c6b5`, valori 0.23.0, modalità a sciami. Piano: 12 profili per 200 semi per 10 anni nel tronco, 24 bivi; 16900 corse in tutto. Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.

Una «campagna» è un fronte dell'anno che si è combattuto: quelli che il giocatore apre e quelli in cui difende un territorio preso. Le percentuali delle campagne sono sul loro numero; quelle delle battaglie sulle battaglie concluse. «Decise» sono le campagne finite per presa, per annientamento o perché l'avversario ha ritirato un contrattacco battuto; «richiamo» è la ritirata del giocatore. Le giornate di una campagna vanno da quella con cui il fronte si apre a quella in cui si conclude. Le forze sono in atomi delle formazioni armate, le unità sono le formazioni armate.

## Come finiscono le campagne, per profilo

| profilo | campagne | vinte % | perse % | inverno % | richiamo % | vinte per presa % | perse per presa % | giornate (mediana) | giornate delle decise | ferme |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 2072 | 66,4 | 22,9 | 10,7 | 0 | 35,9 | 10,5 | 22 | 21 | 0 |
| diretto | 2734 | 52,9 | 47,1 | 0 | 0 | 36,5 | 2,3 | 16 | 16 | 0 |
| attendista | 2018 | 2,6 | 88,3 | 9,1 | 0 | 0 | 24,5 | 28 | 26 | 0 |
| difensore | 2000 | 0 | 2 | 98 | 0 | 0 | 2 | 90 | 20 | 0 |
| aggiratore | 2998 | 53,3 | 40,8 | 5,9 | 0 | 30,3 | 5,7 | 18 | 17 | 0 |
| prudente | 2161 | 46,8 | 21,1 | 7,4 | 24,7 | 24,1 | 17,7 | 23 | 23 | 0 |
| manovriero | 2035 | 67,5 | 22,2 | 10,3 | 0 | 40,5 | 7,6 | 20 | 19 | 0 |
| principiante | 2574 | 43,4 | 55,3 | 1,3 | 0 | 23,6 | 25,6 | 24 | 24 | 0 |
| distratto | 2319 | 56,7 | 32,6 | 10,7 | 0 | 32,1 | 16,7 | 24 | 23 | 0 |
| difende_fermo | 2178 | 61,2 | 24,4 | 14,5 | 0 | 32,9 | 13,5 | 23 | 22 | 0 |
| ordini_per_dodici_giornate | 2000 | 0 | 16 | 84 | 0 | 0 | 16 | 90 | 25,5 | 0 |
| specchio | 2000 | 10 | 0 | 90 | 0 | 10 | 0 | 90 | 17 | 0 |

## Il mondo, per profilo

I fronti dell'anno sono quelli che il giocatore apre e quelli che l'avversario apre contro un territorio preso (il contrattacco). Le giornate di guerra sono le giornate dell'anno in cui almeno un fronte era aperto. Una corsa finisce quando il regno avversario è vinto: l'ultimo anno di una corsa è l'ultimo giocato.

| profilo | fronti per anno | anni con due fronti % | giornate di guerra (mediana) | fronti aperti dal giocatore | territorio preso % | presi senza difesa | contrattacchi ogni 100 anni | respinti % | senza difensori % | rapporto di forze nel contrattacco | chiamate ogni 100 fronti | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto (mediana) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1,4 | 39,9 | 41 | 1622 | 64,1 | 0 | 30,4 | 75,3 | 0 | 1,54 | 76 | 5 | 92,5 | 7 |
| diretto | 1,68 | 57 | 27 | 2266 | 45,6 | 0 | 28,8 | 87,8 | 0 | 0,72 | 28,7 | 5 | 94 | 8 |
| attendista | 1,01 | 0,9 | 28 | 1999 | 2,6 | 0 | 0,9 | 10,5 | 0 | 1,23 | 3,1 | 0 | 0,5 | 10 |
| difensore | 1 | 0 | 90 | 2000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| aggiratore | 1,87 | 87,6 | 27 | 2310 | 44,5 | 0 | 43 | 82,7 | 0 | 1,14 | 64,2 | 5 | 89 | 8 |
| prudente | 1,17 | 16,8 | 25 | 1850 | 51,3 | 0 | 16,8 | 20,3 | 19,6 | 0,15 | 51,8 | 5 | 57 | 9 |
| manovriero | 1,45 | 42,6 | 35 | 1633 | 63,3 | 0 | 28,7 | 84,8 | 0 | 1,415 | 59,2 | 5 | 95,5 | 7 |
| principiante | 1,34 | 34,3 | 30 | 1883 | 38,7 | 0 | 36 | 56,4 | 0 | 1,36 | 65 | 2 | 25 | 9 |
| distratto | 1,4 | 41,3 | 43 | 1821 | 56,3 | 0 | 30 | 59,2 | 0 | 1,29 | 72 | 5 | 76 | 8 |
| difende_fermo | 1,36 | 35,9 | 42 | 1709 | 66,2 | 0 | 29,4 | 56,3 | 0 | 1,79 | 79,7 | 5 | 90 | 8 |
| ordini_per_dodici_giornate | 1 | 0 | 90 | 2000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| specchio | 1 | 0 | 90 | 2000 | 10 | 0 | 0 | – | – | – | 0 | 1 | 0 | – |

## Le battaglie, per profilo

| profilo | battaglie per anno | anni senza battaglie % | vinte % | cercate dal giocatore % | cercate dall'avversario % | senza un colpo | senza un colpo % | non concluse | chiuse per stallo | giri (mediana) | perdite proprie | perdite avversarie |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 3,29 | 7 | 38,5 | 75,1 | 13,1 | 130 | 2,7 | 0 | 0 | 12 | 9,93 | 10,85 |
| diretto | 2,95 | 0,1 | 34,1 | 91,3 | 6,3 | 75 | 1,6 | 0 | 0 | 13 | 12,01 | 12,54 |
| attendista | 2,66 | 11,1 | 11,6 | 0,6 | 94,5 | 4 | 0,1 | 0 | 0 | 11 | 9,99 | 8,51 |
| difensore | 0,22 | 80 | 90,9 | 0 | 100 | 0 | 0 | 0 | 0 | 15 | 15,55 | 17,36 |
| aggiratore | 3,33 | 1,2 | 34,4 | 87,2 | 4,3 | 128 | 2,4 | 0 | 0 | 12 | 10,05 | 10,29 |
| prudente | 2,62 | 4,3 | 29,9 | 80,4 | 13,2 | 65 | 1,3 | 0 | 0 | 11 | 10,42 | 10,19 |
| manovriero | 2,67 | 5,3 | 56,6 | 78,8 | 7,9 | 49 | 1,3 | 0 | 0 | 14 | 12,24 | 13,25 |
| principiante | 4,28 | 4,3 | 14,8 | 72,7 | 22,4 | 123 | 1,5 | 0 | 0 | 10 | 7,82 | 6,87 |
| distratto | 3,24 | 9 | 33,4 | 69,8 | 19,7 | 134 | 2,5 | 0 | 0 | 11 | 9,48 | 10,19 |
| difende_fermo | 3,05 | 7 | 38,9 | 69,4 | 21,1 | 68 | 1,4 | 0 | 0 | 12 | 10,37 | 11,37 |
| ordini_per_dodici_giornate | 2,3 | 4 | 14,8 | 0 | 87,8 | 0 | 0 | 0 | 0 | 10 | 9,72 | 7,88 |
| specchio | 0,68 | 58 | 61,8 | 41,2 | 17,6 | 0 | 0 | 0 | 0 | 11 | 9,29 | 10,85 |

## I quartieri generali, per profilo

| profilo | aperture col QG avversario scoperto | prese senza battaglia | occupazioni del proprio QG ogni 100 campagne | di cui respinte % | giornate col proprio QG scoperto | giornate accanto al QG avversario | attese | attese % delle campagne | attese senza battaglia % | attese finite con l'inverno % | giornate fronte a fronte |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 0 | 9 | 12,6 | 6,1 | 16,66 | 2,49 | 3 | 0,1 | 33,3 | 100 | 7,32 |
| diretto | 0 | 1 | 4,6 | 0 | 15,08 | 1,79 | 0 | 0 | – | – | 3,49 |
| attendista | 0 | 0 | 25 | 0 | 34,77 | 20,68 | 547 | 27,1 | 0,2 | 13,9 | 19,16 |
| difensore | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | – | – | 0,74 |
| aggiratore | 0 | 3 | 9,1 | 0,7 | 19,2 | 1,71 | 0 | 0 | – | – | 4,25 |
| prudente | 0 | 5 | 18,4 | 1,5 | 17,73 | 2,91 | 0 | 0 | – | – | 4,88 |
| manovriero | 0 | 3 | 10,2 | 11,1 | 12,03 | 1,72 | 0 | 0 | – | – | 5,11 |
| principiante | 0 | 9 | 27,7 | 0 | 23,03 | 4,32 | 0 | 0 | – | – | 7,31 |
| distratto | 0 | 14 | 18,4 | 1,9 | 16,19 | 2,83 | 2 | 0,1 | 0 | 0 | 6,45 |
| difende_fermo | 0 | 5 | 14,5 | 5,7 | 15,24 | 2,28 | 5 | 0,2 | 60 | 100 | 7,55 |
| ordini_per_dodici_giornate | 0 | 0 | 16 | 0 | 53,92 | 17,06 | 200 | 10 | 40 | 100 | 34,42 |
| specchio | 0 | 0 | 0 | – | 0 | 0,36 | 0 | 0 | – | – | 9,76 |

Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale avversario, senza entrarvi, per almeno 30 chiusure di giornata. È «senza battaglia» se finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.

## Lo stratega avversario, per profilo

Che cosa decide chi presidia il quartier generale avversario in ogni giornata in cui un gruppo armato del giocatore gli sta accanto, in per cento di quelle giornate; quante marce avversarie disfano la precedente, e quante ripetono quella di due marce prima (l'andirivieni); e i contrattacchi in cui chi difende ha vinto almeno una battaglia: quanti restano aperti fino all'inverno, e quante giornate passano dall'ultima battaglia alla conclusione.

| profilo | giornate d'assedio | altre minacce % | casella sbarrata % | esce % | nessun presidio % | nessuno in vista % | presidio senza provviste % | tutti sazi % | marce avversarie | disfano la precedente % | andirivieni % | difese con una battaglia vinta | aperte fino all'inverno % | giornate dopo l'ultima battaglia |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 5947 | 0,8 | 0 | 4,9 | 3,3 | 11,5 | 1,4 | 78,2 | 15501 | 9,4 | 0 | 338 | 0 | 1,22 |
| diretto | 6198 | 0 | 0 | 1,5 | 4,5 | 0 | 0,4 | 93,6 | 13418 | 3,6 | 0 | 313 | 0 | 1,05 |
| attendista | 38158 | 0 | 0,4 | 11,4 | 11,3 | 0 | 0 | 77 | 23018 | 9,6 | 0 | 1 | 0 | 1 |
| difensore | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 88040 | 19,6 | 0 | 0 | – | – |
| aggiratore | 6324 | 0 | 0 | 1,2 | 1,6 | 0 | 0,4 | 96,8 | 15834 | 6 | 0 | 556 | 0 | 1,23 |
| prudente | 8093 | 0 | 0,5 | 5,4 | 6,2 | 0 | 1,9 | 86 | 19266 | 5,5 | 0,1 | 62 | 0 | 1,06 |
| manovriero | 3454 | 0 | 0 | 1,7 | 2,4 | 10 | 0 | 85,8 | 12703 | 7,4 | 0 | 344 | 0 | 1,13 |
| principiante | 12975 | 1,1 | 2 | 13,4 | 4 | 0 | 7,2 | 72,3 | 21870 | 3,8 | 0,2 | 332 | 0 | 1,46 |
| distratto | 7098 | 0,4 | 0,3 | 7,4 | 4,5 | 6,7 | 1,4 | 79,3 | 19866 | 7,8 | 0 | 302 | 0 | 1,27 |
| difende_fermo | 5751 | 1,1 | 0,1 | 4,7 | 2,2 | 13,4 | 1,4 | 77,1 | 17646 | 9,5 | 0 | 206 | 1,5 | 2,04 |
| ordini_per_dodici_giornate | 32200 | 33,9 | 0,9 | 8 | 10,3 | 0 | 0 | 47 | 24200 | 17 | 0,2 | 0 | – | – |
| specchio | 640 | 0 | 6,2 | 0 | 0 | 0 | 0 | 93,8 | 49920 | 21,6 | 0 | 0 | – | – |

## I due regni dopo l'ultimo anno, per profilo

| profilo | forze proprie al primo anno | dopo l'ultimo | unità | forze avversarie al primo anno | dopo l'ultimo | unità | rapporto di forze sul fronte | reclutato per anno | anni con scioglimenti % | sciolto per anno | anni con scioglimenti avversari % | sciolto per anno (avversario) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 | 107 | 10 | 190 | 0 | 0 | 0,72 | 36 | 0 | 0 | 0,5 | 0,05 |
| diretto | 68 | 110 | 9 | 190 | 0 | 0 | 0,38 | 38,5 | 0 | 0 | 0,5 | 0,07 |
| attendista | 68 | 49,5 | 13 | 190 | 181 | 9 | 0,27 | 22,97 | 0 | 0 | 0 | 0 |
| difensore | 68 | 180 | 3 | 190 | 238 | 6 | 1,44 | 13,32 | 0 | 0 | 0 | 0 |
| aggiratore | 68 | 113 | 11 | 190 | 0 | 0 | 0,68 | 36,58 | 0 | 0 | 0,9 | 0,14 |
| prudente | 68 | 121,5 | 7 | 190 | 0 | 0 | 1,1 | 32,24 | 0 | 0 | 0,9 | 0,08 |
| manovriero | 68 | 92 | 6 | 190 | 0 | 0 | 0,68 | 35,62 | 0 | 0 | 0,6 | 0,1 |
| principiante | 68 | 67,5 | 8 | 190 | 115 | 6 | 0,73 | 32,7 | 0 | 0 | 0,1 | 0 |
| distratto | 68 | 96 | 11,5 | 190 | 0 | 0 | 0,66 | 31,87 | 0 | 0 | 0,5 | 0,05 |
| difende_fermo | 68 | 108,5 | 9 | 190 | 0 | 0 | 0,79 | 34,88 | 0 | 0 | 0,1 | 0 |
| ordini_per_dodici_giornate | 68 | 78 | 14 | 190 | 193 | 9 | 0,715 | 21,44 | 0 | 0 | 0 | 0 |
| specchio | 68 | 179 | 8 | 190 | 191 | 4 | 1,465 | 16,44 | 0 | 0 | 4 | 0,5 |

Il rapporto di forze sul fronte è la mediana, sui fronti che il giocatore apre, degli atomi armati che vi manda — alla partenza e con le chiamate — divisi per quelli che il regno avversario vi ha e vi fa accorrere.

## La crescita delle forze, anno per anno

Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 / 190 | 39 / 149 | 53,5 / 141 | 65 / 125 | 66 / 106 | 72 / 90 | 82,5 / 69 | 89 / 59 | 90 / 61 | 89 / 75 |
| diretto | 68 / 190 | 32 / 152 | 39 / 147 | 39 / 130 | 49 / 107,5 | 58 / 95,5 | 67,5 / 76 | 78 / 60 | 82 / 53 | 80 / 57,5 |
| attendista | 68 / 190 | 27 / 167 | 35 / 168 | 37 / 172 | 38 / 175 | 39 / 177,5 | 41 / 180 | 44 / 179 | 46 / 182 | 48 / 181 |
| difensore | 68 / 190 | 88 / 202 | 108 / 208 | 120 / 220 | 138 / 226 | 144 / 226 | 156 / 232 | 162 / 232 | 168 / 238 | 174 / 238 |
| aggiratore | 68 / 190 | 49 / 158 | 56 / 159 | 55 / 137 | 64 / 122 | 78 / 118 | 83 / 110,5 | 89 / 87 | 97 / 79 | 106 / 77 |
| prudente | 68 / 190 | 71 / 178 | 69 / 157 | 74 / 151,5 | 83 / 146 | 86,5 / 133,5 | 90,5 / 123,5 | 99 / 114 | 102 / 100 | 105,5 / 95 |
| manovriero | 68 / 190 | 32 / 146 | 52 / 128 | 46 / 108 | 61 / 93 | 71 / 66 | 74 / 56 | 77 / 57 | 77 / 64 | 73 / 61,5 |
| principiante | 68 / 190 | 71,5 / 178 | 47 / 147 | 44 / 146 | 42 / 143 | 43 / 140 | 48 / 136 | 49 / 133,5 | 53 / 138 | 55 / 136 |
| distratto | 68 / 190 | 35,5 / 148 | 51 / 153 | 52 / 133 | 56 / 121 | 61 / 104 | 69 / 92 | 72 / 90 | 76 / 97 | 84 / 88 |
| difende_fermo | 68 / 190 | 39 / 149 | 52 / 144 | 64 / 125 | 63,5 / 110 | 74 / 99 | 78 / 81 | 84,5 / 70 | 97 / 63 | 102 / 56 |
| ordini_per_dodici_giornate | 68 / 190 | 76 / 194 | 80 / 193 | 75 / 193 | 61 / 190 | 59 / 180 | 50 / 184 | 59 / 187 | 58 / 187 | 72 / 195 |
| specchio | 68 / 190 | 59 / 178 | 73 / 188 | 85 / 194 | 95 / 206 | 107 / 199 | 114 / 195 | 134 / 185 | 148 / 191 | 162 / 191 |

Campagne vinte e perse, per cento, anno per anno.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 53,5 / 38,5 | 35,8 / 39,4 | 67,1 / 21,4 | 66,4 / 24,7 | 71,6 / 16,2 | 67,5 / 21,5 | 80 / 11,1 | 89,1 / 7 | 81,7 / 11,3 | 78,1 / 9,4 |
| diretto | 54,5 / 45,5 | 15 / 85 | 26,2 / 73,8 | 46,8 / 53,2 | 53,6 / 46,4 | 58,8 / 41,2 | 72,9 / 27,1 | 76,4 / 23,6 | 78,2 / 21,8 | 80 / 20 |
| attendista | 1,5 / 98,5 | 5 / 95 | 1 / 95 | 1 / 93,6 | 3,9 / 75,1 | 4 / 83,1 | 1 / 87,1 | 2,5 / 84,7 | 2,5 / 85,6 | 3,4 / 85,8 |
| difensore | 0 / 20 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| aggiratore | 26,5 / 73,5 | 64,2 / 31,1 | 27,6 / 68,2 | 52,7 / 36,4 | 54,9 / 33,1 | 64,4 / 26,1 | 66 / 29 | 73,8 / 23,8 | 69,9 / 28,7 | 75,6 / 24,4 |
| prudente | 34 / 0,5 | 44,5 / 21 | 39,8 / 28,4 | 52,7 / 21,6 | 48 / 30,1 | 42 / 22,9 | 50 / 23,6 | 43,5 / 19,2 | 52,6 / 21,9 | 65,5 / 16,9 |
| manovriero | 50,7 / 43,1 | 74,5 / 15 | 51,1 / 40,4 | 66,6 / 20,1 | 79,9 / 10,6 | 73,8 / 8,3 | 82,8 / 5,7 | 89,9 / 5,6 | 69,2 / 15,4 | 85,7 / 14,3 |
| principiante | 88 / 12 | 57,8 / 41,6 | 31,4 / 67,1 | 32 / 66,5 | 30,5 / 68 | 35,8 / 63,8 | 35 / 62 | 42,6 / 56,6 | 46,8 / 50,8 | 43,7 / 55,4 |
| distratto | 42,9 / 47,5 | 43,8 / 45,6 | 49,6 / 37,9 | 55 / 32,7 | 60,2 / 29,4 | 57,9 / 32 | 63,4 / 25,2 | 71,6 / 17,4 | 72,7 / 17,3 | 73,3 / 19 |
| difende_fermo | 53,5 / 38,5 | 31,5 / 40,7 | 63 / 21,7 | 54,1 / 31,5 | 58,1 / 21,7 | 61,6 / 20,9 | 75,4 / 14,8 | 75,4 / 11,5 | 76,7 / 12,1 | 81,8 / 10,6 |
| ordini_per_dodici_giornate | 0 / 0 | 0 / 20 | 0 / 20 | 0 / 60 | 0 / 20 | 0 / 20 | 0 / 20 | 0 / 0 | 0 / 0 | 0 / 0 |
| specchio | 0 / 0 | 0 / 0 | 0 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 20 / 0 | 0 / 0 | 0 / 0 |

## I fronti

### capitale

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 244 | 75,8 | 9,8 | 14,3 | 21 | 2,85 | 2,5 | 33,5 | 0,98 |
| diretto | 308 | 61 | 39 | 0 | 18 | 2,07 | 0 | 31 | 0,615 |
| attendista | 2 | 50 | 50 | 0 | 54 | 5,5 | 0 | 9,1 | 0,59 |
| aggiratore | 308 | 57,8 | 42,2 | 0 | 17 | 2,48 | 0 | 23,7 | 0,73 |
| prudente | 214 | 53,3 | 0 | 0 | 21 | 3,32 | 0 | 14,5 | 1,28 |
| manovriero | 250 | 76,4 | 8,8 | 14,8 | 22 | 2,23 | 0,4 | 52 | 0,91 |
| principiante | 120 | 41,7 | 58,3 | 0 | 30 | 4,96 | 0 | 4,2 | 0,75 |
| distratto | 211 | 72 | 12,3 | 15,6 | 29 | 2,98 | 2,8 | 28,3 | 0,92 |
| difende_fermo | 238 | 75,6 | 7,6 | 16,8 | 21 | 2,79 | 4,6 | 34,5 | 1,17 |

### guado

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 387 | 65,6 | 30,7 | 3,6 | 23 | 2,58 | 1,6 | 46,2 | 0,85 |
| diretto | 284 | 77,1 | 22,9 | 0 | 15 | 1,43 | 0 | 62 | 0,9 |
| attendista | 1136 | 1,8 | 92,7 | 5,5 | 28 | 2,47 | 18 | 14,8 | 0,24 |
| difensore | 1560 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,41 |
| aggiratore | 782 | 51 | 49 | 0 | 18 | 1,9 | 5,4 | 37,7 | 0,68 |
| prudente | 453 | 48,6 | 17 | 12,8 | 28 | 2,23 | 6,4 | 43,9 | 1,1 |
| manovriero | 356 | 65,2 | 29,2 | 5,6 | 21 | 2,25 | 0,3 | 60 | 1 |
| principiante | 681 | 55,5 | 44,2 | 0,3 | 21 | 2,59 | 9,8 | 23,7 | 0,725 |
| distratto | 516 | 52,7 | 34,5 | 12,8 | 23 | 2,29 | 1,9 | 37,4 | 0,72 |
| difende_fermo | 406 | 62,1 | 29,3 | 8,6 | 24 | 2,52 | 0,5 | 46,5 | 0,85 |
| ordini_per_dodici_giornate | 1200 | 0 | 26,7 | 73,3 | 90 | 2,27 | 6,7 | 16,2 | 0,76 |
| specchio | 960 | 0 | 0 | 100 | 90 | 0,42 | 70,8 | 40 | 1,25 |

### istmo

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 515 | 52,8 | 20,2 | 27 | 19 | 1,94 | 12,4 | 30,5 | 0,65 |
| diretto | 949 | 41,1 | 58,9 | 0 | 12 | 1,77 | 0 | 26,5 | 0,33 |
| attendista | 432 | 2,8 | 70,1 | 27,1 | 45 | 3,09 | 1,6 | 5,5 | 0,31 |
| difensore | 40 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |
| aggiratore | 831 | 37,3 | 41,9 | 20,8 | 13 | 1,45 | 20,6 | 25,3 | 0,69 |
| prudente | 374 | 44,7 | 5,3 | 16,6 | 16 | 2,48 | 2,9 | 18,5 | 1,155 |
| manovriero | 589 | 53,7 | 22,6 | 23,8 | 17 | 1,5 | 11,5 | 50,6 | 0,64 |
| principiante | 738 | 43,2 | 53,9 | 2,8 | 21 | 3,69 | 1,1 | 9,7 | 0,64 |
| distratto | 565 | 49,4 | 30,6 | 20 | 23 | 2,15 | 8,8 | 26,1 | 0,57 |
| difende_fermo | 609 | 48,4 | 25,1 | 26,4 | 21 | 1,78 | 11 | 30,6 | 0,69 |
| ordini_per_dodici_giornate | 400 | 0 | 0 | 100 | 90 | 2,4 | 0 | 20,8 | 0,545 |
| specchio | 400 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,9 |

### pianura_lunga

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 487 | 68 | 25,1 | 7 | 21 | 2,4 | 1,4 | 39 | 0,58 |
| diretto | 549 | 65,8 | 34,2 | 0 | 17 | 1,71 | 0,4 | 36,9 | 0,29 |
| attendista | 409 | 4,2 | 94,9 | 1 | 24 | 2,78 | 1,7 | 10,7 | 0,21 |
| difensore | 400 | 0 | 10 | 90 | 90 | 1,1 | 0 | 90,9 | 1,63 |
| aggiratore | 608 | 64 | 35,4 | 0,7 | 19 | 1,59 | 7,9 | 43,8 | 0,68 |
| prudente | 607 | 45,5 | 26,7 | 6,3 | 22 | 1,89 | 12 | 34,5 | 0,93 |
| manovriero | 422 | 77,3 | 19,7 | 3,1 | 20 | 1,64 | 1,4 | 62,4 | 0,57 |
| principiante | 565 | 39,6 | 59,1 | 1,2 | 25 | 3,1 | 14,3 | 16 | 0,75 |
| distratto | 582 | 57,4 | 37,1 | 5,5 | 23 | 2,29 | 2,6 | 35,3 | 0,6 |
| difende_fermo | 479 | 60,5 | 26,7 | 12,7 | 22 | 2,27 | 1 | 38,2 | 0,58 |
| ordini_per_dodici_giornate | 400 | 0 | 0 | 100 | 90 | 2,3 | 0 | 4,3 | 0,63 |
| specchio | 320 | 62,5 | 0 | 37,5 | 20 | 1,88 | 0 | 60 | 2,305 |

### selva

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 439 | 76,1 | 23,9 | 0 | 24 | 2,3 | 0,5 | 41,8 | 0,67 |
| diretto | 644 | 44,6 | 55,4 | 0 | 20 | 1,75 | 0,6 | 34,7 | 0,385 |
| attendista | 39 | 5,1 | 94,9 | 0 | 24 | 0,74 | 46,2 | 10,3 | 0,24 |
| aggiratore | 469 | 68,7 | 31,3 | 0 | 21 | 1,92 | 0,9 | 40,3 | 0,67 |
| prudente | 513 | 45,8 | 38,4 | 0,2 | 27 | 2,06 | 16,8 | 31,8 | 1,25 |
| manovriero | 418 | 73,7 | 26,3 | 0 | 23 | 1,94 | 0,7 | 58,1 | 0,59 |
| principiante | 470 | 31,3 | 68,1 | 0,6 | 28 | 2,94 | 12,1 | 16,4 | 0,83 |
| distratto | 445 | 62,5 | 36,6 | 0,9 | 26 | 2,29 | 2 | 38,1 | 0,74 |
| difende_fermo | 446 | 70,6 | 25,3 | 4 | 27 | 2,27 | 0,2 | 43,6 | 0,74 |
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
| metodico | 92,04 | 16,28 | 0 | 0 | 0 | 0,42 | 0 | 5,12 | 55,8 |
| diretto | 38,94 | 10,12 | 0 | 0 | 0 | 0,54 | 0 | 0,4 | 37,3 |
| attendista | 122,87 | 12,19 | 0 | 0 | 0 | 0,39 | 0 | 3,2 | 105 |
| difensore | 265,58 | 0 | 0 | 0 | 0 | 1,04 | 0 | 0,56 | 0 |
| aggiratore | 53,62 | 12,37 | 0 | 0 | 0 | 0,3 | 0 | 1,95 | 51,2 |
| prudente | 100,44 | 14,03 | 0 | 0 | 0 | 1,21 | 0,95 | 2,39 | 12,5 |
| manovriero | 76,23 | 14,91 | 0 | 0 | 0 | 0,22 | 0 | 2,7 | 10,6 |
| principiante | 64,35 | 14,2 | 9,42 | 11,39 | 0,97 | 0 | 0 | 4,71 | 48,1 |
| distratto | 81,48 | 17,16 | 9,72 | 11,19 | 0,94 | 0,32 | 0 | 4,96 | 66,5 |
| difende_fermo | 101,87 | 13,37 | 0 | 0 | 0 | 0,56 | 0 | 5,96 | 50,8 |
| ordini_per_dodici_giornate | 64,04 | 10,36 | 67,82 | 0 | 0 | 0 | 0 | 68,78 | 86 |
| specchio | 446,66 | 37,1 | 0 | 0 | 0 | 0 | 0 | 14,92 | 8 |

## Le notizie

Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.

| arrivo | notizie | contengono il vero % | ampiezza media | scarto medio dal vero | livello medio |
|---|---|---|---|---|---|
| 1 | 95484 | 85,8 | 15,13 | 5,87 | 1,22 |
| 2 | 95484 | 95,9 | 15,05 | 4,14 | 1,25 |
| 3 | 95484 | 98,9 | 11,25 | 3,33 | 2,22 |
| 4 | 95484 | 100 | 11,23 | 3,27 | 2,23 |
| 5 | 95484 | 100 | 7,64 | 1,36 | 3,18 |

Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.

| profilo | fronte davvero più debole % |
|---|---|
| metodico | 92,4 |
| diretto | 50,1 |
| attendista | 47,6 |
| difensore | 98 |
| aggiratore | 93 |
| prudente | 96,5 |
| manovriero | 90,5 |
| principiante | 47,7 |
| distratto | 79,2 |
| difende_fermo | 92,9 |
| ordini_per_dodici_giornate | 50 |
| specchio | 46 |

## I bivi

Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.

### fronte_del_terzo_anno

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | guado | 63,8 | 24,3 | 11,9 | 3,26 | 7,1 | 38,2 | 109 | 0 | 82,9 | 0 | 42,8 | 41 | 75,5 | 5 | 88 | 7 |
| metodico | istmo | 63,8 | 23,7 | 12,5 | 3,22 | 9,3 | 39 | 110 | 0 | 82,2 | 0 | 44,2 | 43 | 77,1 | 5 | 91 | 7 |
| metodico | pianura_lunga | 63 | 25,1 | 12 | 3,2 | 7,3 | 37,3 | 106,5 | 0 | 89,3 | 0 | 39,8 | 40 | 73,3 | 5 | 89 | 7 |
| diretto | guado | 53,2 | 46,8 | 0 | 2,9 | 0,1 | 35,3 | 111 | 0 | 45,2 | 0 | 56,1 | 26 | 86,1 | 5 | 93 | 8 |
| diretto | istmo | 53,5 | 46,5 | 0 | 2,93 | 0,1 | 34,7 | 108,5 | 0 | 46,4 | 0 | 56,5 | 26 | 87,7 | 5 | 93 | 8 |
| diretto | pianura_lunga | 49 | 51 | 0 | 2,77 | 0 | 31,9 | 110 | 0 | 62,6 | 0 | 57,2 | 27 | 88,5 | 5 | 94 | 8 |

### notizie

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | sceglie_il_piu_debole | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | non_le_ascolta | 56,6 | 32 | 11,5 | 3,15 | 10,7 | 32,9 | 101 | 0 | 52,3 | 0 | 42,5 | 43 | 72 | 5 | 79 | 8 |
| metodico | sceglie_il_piu_forte | 56,6 | 34,5 | 9 | 3,23 | 13,2 | 33,2 | 95 | 0 | 28,1 | 0 | 47,5 | 45 | 68,5 | 5 | 74 | 8 |
| metodico | sempre_lo_stesso_fronte | 61,4 | 28,6 | 10 | 3,24 | 10,7 | 36,4 | 97,5 | 0 | 64,6 | 0 | 43,4 | 42,5 | 72,6 | 5 | 94 | 7 |
| diretto | sceglie_il_piu_debole | 46,4 | 53,6 | 0 | 3,05 | 0 | 26,9 | 99 | 0 | 96,1 | 0 | 64,5 | 29 | 90,4 | 5 | 92 | 8 |
| diretto | non_le_ascolta | 53 | 47 | 0 | 2,93 | 0,1 | 34,1 | 110 | 0 | 49 | 0 | 57,3 | 27 | 87,4 | 5 | 93 | 8 |
| diretto | sceglie_il_piu_forte | 50 | 50 | 0 | 3 | 0 | 33,1 | 111 | 0 | 27,3 | 0 | 60,2 | 27 | 82,1 | 5 | 89 | 8 |
| diretto | sempre_lo_stesso_fronte | 50 | 50 | 0 | 2,97 | 0 | 30,9 | 97,5 | 0 | 60,4 | 0 | 61,7 | 28 | 87,4 | 5 | 96 | 7 |
| aggiratore | sceglie_il_piu_debole | 53,1 | 40,4 | 6,5 | 3,32 | 1,4 | 34,6 | 114,5 | 0 | 93,7 | 0 | 88 | 28 | 83,9 | 5 | 92 | 8 |
| aggiratore | non_le_ascolta | 50,6 | 45 | 4,5 | 3,35 | 2,1 | 30,7 | 103,5 | 0 | 56 | 0 | 87,5 | 25 | 81,6 | 5 | 79 | 8 |
| aggiratore | sceglie_il_piu_forte | 46,7 | 48,6 | 4,7 | 3,16 | 11,7 | 28 | 93,5 | 24 | 23,6 | 0 | 81,1 | 24 | 79,4 | 4 | 49 | 8 |
| aggiratore | sempre_lo_stesso_fronte | 50,3 | 45,5 | 4,2 | 3,29 | 4,7 | 32,6 | 99,5 | 0 | 51,8 | 0 | 86,4 | 25 | 81,9 | 5 | 81 | 8 |

### chi_resta_in_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuno | 62,5 | 23,5 | 14 | 3,05 | 10 | 37,8 | 105,5 | 0 | 92,7 | 0 | 38,3 | 41 | 75,7 | 5 | 87 | 7 |
| metodico | non_armata | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | riserva | 54,1 | 25,2 | 20,6 | 2,89 | 2,4 | 39,8 | 109 | 0 | 95 | 0 | 36,3 | 43 | 74,2 | 5 | 91 | 9 |
| diretto | nessuno | 53 | 47 | 0 | 2,93 | 0,1 | 34,1 | 110 | 0 | 49 | 0 | 57,3 | 27 | 87,4 | 5 | 93 | 8 |
| diretto | non_armata | 51,1 | 48,9 | 0 | 2,88 | 0 | 34,9 | 105 | 0 | 48,1 | 0 | 55,9 | 24 | 89,6 | 5 | 87 | 8 |
| diretto | riserva | 51,5 | 48,5 | 0 | 2,91 | 0,2 | 34,2 | 113,5 | 0 | 49,5 | 0 | 52,1 | 26 | 87,6 | 5 | 97 | 8 |

### che_cosa_reclutare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tutte | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | leggere | 60,2 | 25,8 | 14,1 | 3,5 | 10,6 | 34,2 | 117 | 0 | 91,7 | 0 | 43,5 | 46 | 69,4 | 5 | 95 | 8 |
| metodico | pesanti | 62,4 | 26,4 | 11,3 | 2,82 | 9,5 | 42,8 | 89 | 0 | 92,4 | 0 | 32,5 | 32 | 78 | 5 | 79 | 8 |
| metodico | cavalleria | 26,6 | 62,7 | 10,7 | 2,01 | 16,7 | 21,1 | 38 | 169 | 92,9 | 0 | 19 | 21 | 28 | 1 | 5 | 9 |
| metodico | nessuna | 29,4 | 60 | 10,6 | 0,68 | 84,3 | 26,2 | 3 | 226 | 88,1 | 0 | 6,9 | 0 | 2,2 | 0 | 0 | – |
| diretto | tutte | 53 | 47 | 0 | 2,93 | 0,1 | 34,1 | 110 | 0 | 49 | 0 | 57,3 | 27 | 87,4 | 5 | 93 | 8 |
| diretto | leggere | 27,1 | 72,9 | 0 | 2,92 | 0 | 14,4 | 62 | 129,5 | 44,9 | 0 | 36 | 18 | 49,4 | 2 | 2 | 10 |
| diretto | pesanti | 37,6 | 62,4 | 0 | 2,14 | 0 | 33,9 | 58 | 87,5 | 42,3 | 0 | 44,4 | 17 | 63 | 3 | 27 | 7 |
| diretto | cavalleria | 15,2 | 84,8 | 0 | 1,96 | 11,5 | 12,1 | 34 | 188,5 | 35,3 | 0 | 14,4 | 14 | 20 | 1 | 0 | – |
| diretto | nessuna | 40 | 60 | 0 | 0,42 | 90 | 31,4 | 0 | 230 | 80 | 0 | 10 | 0 | 0 | 0 | 0 | – |

### quando_spendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | subito | 70,7 | 19,7 | 9,6 | 3,27 | 5,5 | 41,2 | 103 | 0 | 93,3 | 0 | 40,9 | 34 | 75,8 | 5 | 96 | 6 |
| metodico | distribuito | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | tardi | 63,3 | 28,5 | 8,1 | 2,92 | 13,7 | 38 | 122,5 | 0 | 90,9 | 0 | 39,5 | 38 | 70,4 | 5 | 87 | 8 |

### addestrare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | addestra | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | non_addestra | 66,8 | 20,6 | 12,6 | 3,2 | 10,9 | 41,4 | 119,5 | 0 | 91,9 | 0 | 42,1 | 42 | 77,2 | 5 | 95 | 7 |

### come_muoversi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | dritta | 68,6 | 27,9 | 3,5 | 3,57 | 1,3 | 36,2 | 106 | 0 | 93 | 0 | 54,2 | 36 | 78,9 | 5 | 98 | 7 |
| metodico | aggira | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | difende | 0 | 0 | 100 | 0 | 100 | – | 170 | 238 | 98 | 0 | 0 | 90 | – | 0 | 0 | – |

### entrare_o_attendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | entra | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | attende | 13 | 39,1 | 47,9 | 2,56 | 18 | 27,5 | 67 | 158,5 | 97,9 | 0 | 5,2 | 78 | 19,5 | 1 | 0 | – |
| diretto | entra | 53 | 47 | 0 | 2,93 | 0,1 | 34,1 | 110 | 0 | 49 | 0 | 57,3 | 27 | 87,4 | 5 | 93 | 8 |
| diretto | attende | 0 | 100 | 0 | 2,42 | 0 | 12,9 | 45 | 179 | 47,3 | 0 | 20,1 | 24 | – | 0 | 0 | – |

### guardia_al_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 77,6 | 21,4 | 1,1 | 3,94 | 3,4 | 37,9 | 102 | 0 | 93,3 | 0 | 55,6 | 31 | 91 | 5 | 100 | 6 |
| metodico | una | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | due | 45,9 | 15,2 | 38,9 | 2,54 | 1,5 | 44,5 | 99,5 | 0 | 97 | 0 | 27,8 | 88 | 70,2 | 5 | 55 | 9 |
| diretto | nessuna | 53 | 47 | 0 | 2,93 | 0,1 | 34,1 | 110 | 0 | 49 | 0 | 57,3 | 27 | 87,4 | 5 | 93 | 8 |
| diretto | una | 51,6 | 48,4 | 0 | 2,9 | 0,2 | 35 | 106 | 0 | 51,5 | 0 | 56,3 | 28 | 90,9 | 5 | 91 | 8 |
| diretto | due | 51,6 | 48,4 | 0 | 2,9 | 0,2 | 35 | 106 | 0 | 51,5 | 0 | 56,3 | 28 | 90,9 | 5 | 91 | 8 |

### riprendere_il_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | torna | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | non_torna | 66,7 | 22,3 | 11 | 3,25 | 8,7 | 39,2 | 107,5 | 0 | 93,1 | 0 | 41,3 | 40 | 77,2 | 5 | 94 | 7 |
| diretto | torna | 52,7 | 47,3 | 0 | 2,91 | 0,1 | 34,7 | 110 | 0 | 48,9 | 0 | 56,8 | 27 | 88,1 | 5 | 92 | 8 |
| diretto | non_torna | 53 | 47 | 0 | 2,93 | 0,1 | 34,1 | 110 | 0 | 49 | 0 | 57,3 | 27 | 87,4 | 5 | 93 | 8 |

### quanti_gruppi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_riunisce | 70,8 | 19,4 | 9,8 | 3,74 | 9,3 | 35,1 | 102 | 0 | 91,8 | 0 | 44,9 | 40 | 83,4 | 5 | 94 | 7 |
| metodico | uno | 65,2 | 32,4 | 2,4 | 2,19 | 10,2 | 54 | 103 | 0 | 87,9 | 0 | 43,9 | 29 | 50,6 | 5 | 100 | 7 |
| metodico | due | 56,3 | 28,2 | 15,6 | 2,53 | 2,7 | 46,2 | 99 | 0 | 94,4 | 0 | 27,4 | 38 | 76,3 | 5 | 89 | 7 |
| metodico | tre | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| diretto | non_riunisce | 47,8 | 51,9 | 0,3 | 3,84 | 0 | 24,4 | 102 | 0 | 44,8 | 0 | 57,1 | 27 | 82,2 | 5 | 73 | 8 |
| diretto | uno | 53 | 47 | 0 | 2,93 | 0,1 | 34,1 | 110 | 0 | 49 | 0 | 57,3 | 27 | 87,4 | 5 | 93 | 8 |
| diretto | due | 48,5 | 51,4 | 0,1 | 3,76 | 0 | 24,6 | 97 | 0 | 44 | 0 | 57,6 | 27 | 80,3 | 5 | 80 | 8 |
| diretto | tre | 47,8 | 51,9 | 0,3 | 3,83 | 0 | 24,4 | 101 | 0 | 44,8 | 0 | 57,1 | 27 | 82,2 | 5 | 73 | 8 |

### ritirarsi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | a_meta_delle_forze | 60 | 9,2 | 7 | 3,01 | 4,2 | 40,1 | 111,5 | 0 | 92,3 | 0 | 41,5 | 30 | 67,4 | 5 | 95 | 8 |
| metodico | a_tre_quarti | 38,4 | 5,5 | 5,9 | 2,44 | 7,6 | 37,7 | 111,5 | 33 | 93,2 | 0 | 43,9 | 25 | 31,3 | 4 | 47 | 9 |

### riordinare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | riordina | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | non_riordina | 59,5 | 28,1 | 12,4 | 3,31 | 5,7 | 34 | 105 | 0 | 93,8 | 0 | 38,6 | 39 | 73,9 | 5 | 79 | 8 |

### resa_in_battaglia

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | di_serie | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | mai | 63,8 | 25,6 | 10,6 | 2,64 | 6,2 | 56,3 | 91 | 0 | 90,8 | 0 | 37,9 | 33 | 86,5 | 5 | 89 | 7 |
| metodico | a_un_quarto_delle_perdite | 59,6 | 30,4 | 10 | 4,47 | 7,4 | 21,4 | 101 | 0 | 94,2 | 0 | 53 | 42 | 66,6 | 5 | 88 | 8 |
| diretto | di_serie | 53 | 47 | 0 | 2,93 | 0,1 | 34,1 | 110 | 0 | 49 | 0 | 57,3 | 27 | 87,4 | 5 | 93 | 8 |
| diretto | mai | 56,4 | 43,6 | 0 | 2,06 | 0 | 61,6 | 101 | 0 | 53,1 | 0 | 64,2 | 25 | 89,5 | 5 | 97 | 8 |
| diretto | a_un_quarto_delle_perdite | 33,6 | 66,4 | 0 | 3,91 | 0 | 14,5 | 79 | 90 | 37,4 | 0 | 39,1 | 20 | 71,9 | 3 | 23 | 8 |

### come_combattere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tattico | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | manovriero | 67,5 | 22,5 | 10 | 3,57 | 8,3 | 37,8 | 110,5 | 0 | 90,7 | 0 | 48,3 | 43 | 76,3 | 5 | 98 | 7 |

### secondo_fronte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 69,1 | 17,9 | 13 | 3,06 | 2,8 | 41,1 | 108 | 0 | 96,1 | 0 | 30,6 | 33,5 | 78,4 | 5 | 90 | 8 |
| metodico | insieme | 42,9 | 50,6 | 6,5 | 3,31 | 2,1 | 33,3 | 101 | 0 | 92,1 | 0 | 88,3 | 27 | 59,8 | 5 | 72 | 7 |
| metodico | dopo_comunque | 49,3 | 40 | 10,6 | 3,74 | 12,8 | 33 | 99,5 | 0 | 92,3 | 0 | 63 | 57 | 64,7 | 5 | 96 | 7 |
| metodico | dopo_se_alla_pari | 63,5 | 25,2 | 11,3 | 3,42 | 9,2 | 37,5 | 102,5 | 0 | 92,2 | 0 | 43,3 | 44 | 71,8 | 5 | 93 | 7 |
| metodico | dopo_se_in_forze | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | dopo_se_al_doppio | 66,8 | 21,7 | 11,5 | 3,2 | 8,3 | 39,7 | 113 | 0 | 93 | 0 | 39,7 | 39 | 76,1 | 5 | 93 | 8 |
| diretto | mai | 70,3 | 29,7 | 0 | 2,51 | 1,2 | 47,5 | 107,5 | 0 | 52 | 0 | 39,6 | 20 | 87,8 | 5 | 90 | 7 |
| diretto | insieme | 40,6 | 59,4 | 0 | 3,01 | 0 | 32,8 | 96,5 | 60 | 48,7 | 0 | 83,9 | 18 | 73,3 | 4 | 31 | 9 |
| diretto | dopo_comunque | 53 | 47 | 0 | 2,93 | 0,1 | 34,1 | 110 | 0 | 49 | 0 | 57,3 | 27 | 87,4 | 5 | 93 | 8 |
| diretto | dopo_se_alla_pari | 59,2 | 40,7 | 0,1 | 2,71 | 0 | 38,9 | 108 | 0 | 50,8 | 0 | 47,5 | 22 | 87,8 | 5 | 93 | 8 |
| diretto | dopo_se_in_forze | 61 | 38,9 | 0,1 | 2,68 | 0 | 40,5 | 112 | 0 | 50,4 | 0 | 46,9 | 21 | 89,3 | 5 | 92 | 8 |
| diretto | dopo_se_al_doppio | 61,6 | 38,4 | 0,1 | 2,63 | 0 | 41,4 | 116 | 0 | 49,7 | 0 | 45,4 | 20 | 89,1 | 5 | 91 | 8 |

### difesa_di_un_territorio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | con_tutto | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | con_la_riserva | 59,4 | 30,9 | 9,7 | 2,9 | 9,2 | 39,2 | 108 | 0 | 93,8 | 0 | 37,1 | 23 | 0 | 5 | 98 | 7 |
| metodico | non_difende | 59,4 | 30,9 | 9,7 | 2,9 | 9,2 | 39,2 | 108 | 0 | 93,8 | 0 | 37,1 | 23 | 0 | 5 | 98 | 7 |
| diretto | con_tutto | 53 | 47 | 0 | 2,93 | 0,1 | 34,1 | 110 | 0 | 49 | 0 | 57,3 | 27 | 87,4 | 5 | 93 | 8 |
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
| metodico | facile | 71,6 | 16,3 | 12,1 | 3,07 | 9,3 | 41 | 109,5 | 0 | 93,7 | 0 | 19,6 | 25 | 86 | 5 | 99 | 6 |
| metodico | media | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | difficile | 55,9 | 31 | 13,2 | 3,2 | 10,3 | 34,3 | 98 | 0 | 94,4 | 0 | 45,3 | 44 | 68,4 | 5 | 68 | 8 |
| diretto | facile | 58,3 | 41,7 | 0 | 2,91 | 0 | 39,4 | 113 | 0 | 66,7 | 0 | 59,8 | 27 | 97,9 | 5 | 100 | 6 |
| diretto | media | 53 | 47 | 0 | 2,93 | 0,1 | 34,1 | 110 | 0 | 49 | 0 | 57,3 | 27 | 87,4 | 5 | 93 | 8 |
| diretto | difficile | 50,6 | 49,4 | 0 | 3,06 | 0 | 36 | 100 | 0 | 50 | 0 | 62,7 | 28 | 75,6 | 5 | 76 | 8 |
| manovriero | facile | 69,9 | 18,7 | 11,4 | 2,36 | 6,1 | 57,6 | 91 | 0 | 91,6 | 0 | 23,9 | 26 | 68,9 | 5 | 98 | 6 |
| manovriero | media | 67,4 | 22 | 10,6 | 2,67 | 5,2 | 56,9 | 92 | 0 | 90,5 | 0 | 43,1 | 36 | 85,6 | 5 | 94 | 7 |
| manovriero | difficile | 63,9 | 26,6 | 9,5 | 2,72 | 6,3 | 56,7 | 86 | 0 | 88,9 | 0 | 52,8 | 38 | 78,4 | 5 | 88 | 7 |
| principiante | facile | 58,8 | 40 | 1,2 | 4,29 | 4 | 18 | 97 | 0 | 55,8 | 0 | 18,6 | 29 | 61,2 | 5 | 78 | 7 |
| principiante | media | 43,9 | 55 | 1,2 | 4,32 | 4,4 | 15,2 | 67 | 109,5 | 48,4 | 0 | 35,5 | 30 | 59,7 | 2 | 24 | 9 |
| principiante | difficile | 35,5 | 64,2 | 0,3 | 4,2 | 5,4 | 12,5 | 47 | 198 | 43,4 | 0 | 32,5 | 29 | 49,7 | 1 | 9 | 9 |
| distratto | facile | 65,5 | 26,2 | 8,3 | 3,28 | 6 | 36 | 102 | 0 | 85,4 | 0 | 25,8 | 30 | 65,8 | 5 | 99 | 7 |
| distratto | media | 58,5 | 30,1 | 11,3 | 3,25 | 8,9 | 34,4 | 100 | 0 | 80,4 | 0 | 42,7 | 44 | 63,9 | 5 | 82 | 8 |
| distratto | difficile | 47,9 | 40,3 | 11,8 | 3,11 | 11 | 29,2 | 89 | 0 | 81,6 | 0 | 44,8 | 44 | 48 | 5 | 51 | 8 |

### guardia_in_difesa

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 67,9 | 20,9 | 11,3 | 3,23 | 8,9 | 39,4 | 110,5 | 0 | 92,6 | 0 | 41,9 | 39 | 89,1 | 5 | 96 | 7 |
| metodico | una | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | due | 66,7 | 21,6 | 11,7 | 3,22 | 8,6 | 39,2 | 107 | 0 | 92,4 | 0 | 41 | 41 | 76,7 | 5 | 97 | 7 |
| principiante | nessuna | 43,9 | 55 | 1,2 | 4,32 | 4,4 | 15,2 | 67 | 109,5 | 48,4 | 0 | 35,5 | 30 | 59,7 | 2 | 24 | 9 |
| principiante | una | 44,5 | 53,9 | 1,6 | 4,26 | 5 | 14,9 | 75 | 93 | 46,3 | 0 | 32,5 | 29 | 44,8 | 3 | 34 | 8 |
| principiante | due | 39,1 | 58,1 | 2,8 | 4,17 | 5,6 | 13,3 | 70,5 | 112 | 46,9 | 0 | 28,7 | 28 | 35,5 | 2 | 22 | 9 |

### con_le_reclute

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | apre | 64,6 | 23,5 | 11,9 | 3,25 | 5,6 | 39,6 | 107,5 | 0 | 93,9 | 0 | 39,6 | 40 | 74 | 5 | 94 | 7 |
| metodico | in_forze | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | attende | 68,5 | 20 | 11,5 | 3,18 | 15 | 39,8 | 113 | 0 | 92,2 | 0 | 42,1 | 39 | 77,5 | 5 | 95 | 8 |
| diretto | apre | 53 | 47 | 0 | 2,93 | 0,1 | 34,1 | 110 | 0 | 49 | 0 | 57,3 | 27 | 87,4 | 5 | 93 | 8 |
| diretto | in_forze | 58,5 | 37,4 | 4,1 | 2,87 | 14,2 | 37,9 | 111,5 | 0 | 60,5 | 0 | 60,1 | 29 | 87 | 5 | 91 | 8 |
| diretto | attende | 58,7 | 37,1 | 4,1 | 2,86 | 15,7 | 38,5 | 111 | 0 | 59,7 | 0 | 60 | 29 | 87 | 5 | 88 | 8 |

### senza_viveri

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | raccoglie | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | prosegue | 62,3 | 24,6 | 13,1 | 3,2 | 5,5 | 37,9 | 112,5 | 0 | 95,1 | 0 | 35,3 | 37 | 71,8 | 5 | 90 | 8 |
| attendista | raccoglie | 2,1 | 88,8 | 9,1 | 2,66 | 11,5 | 12 | 50 | 180 | 47,4 | 0 | 0,9 | 28 | 10 | 0 | 0 | – |
| attendista | prosegue | 1,2 | 87,9 | 10,9 | 2,59 | 11,8 | 12,1 | 51 | 195 | 48,7 | 0 | 0 | 28 | – | 0 | 0 | – |

### come_si_difende

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | va_al_campo | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | resta | 61 | 23,8 | 15,2 | 3,04 | 8,2 | 39,7 | 112,5 | 0 | 93 | 0 | 36,4 | 42,5 | 53,8 | 5 | 91 | 8 |
| principiante | va_al_campo | 46,2 | 52,3 | 1,5 | 4,26 | 4,5 | 15,6 | 79 | 89,5 | 49,9 | 0 | 34,1 | 31 | 52,1 | 3 | 41 | 8 |
| principiante | resta | 38,9 | 56 | 5,2 | 3,99 | 7,1 | 12,9 | 71 | 107 | 47,5 | 0 | 28,2 | 30 | 28,5 | 2 | 19 | 8 |

### scorte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_ne_compra | 66,3 | 22,2 | 11,5 | 3,24 | 8,7 | 39,5 | 107 | 0 | 92,9 | 0 | 40,6 | 41 | 75 | 5 | 94 | 7 |
| metodico | le_compra | 64,3 | 24,9 | 10,8 | 3,18 | 7,3 | 38,4 | 109,5 | 0 | 92,7 | 0 | 38 | 38 | 73,1 | 5 | 89 | 7 |
| attendista | non_ne_compra | 2,5 | 89,9 | 7,6 | 2,79 | 1,8 | 11,3 | 54 | 181 | 46,8 | 0 | 1,4 | 25 | 0 | 0 | 0 | – |
| attendista | le_compra | 2,1 | 88,8 | 9,1 | 2,66 | 11,5 | 12 | 50 | 180 | 47,4 | 0 | 0,9 | 28 | 10 | 0 | 0 | – |
| aggiratore | non_ne_compra | 52,7 | 41,9 | 5,4 | 3,32 | 1,4 | 35 | 112 | 0 | 93,6 | 0 | 86,9 | 28 | 82,2 | 5 | 84 | 8 |
| aggiratore | le_compra | 53,1 | 40,4 | 6,5 | 3,32 | 1,4 | 34,6 | 114,5 | 0 | 93,7 | 0 | 88 | 28 | 83,9 | 5 | 92 | 8 |
| prudente | non_ne_compra | 44,8 | 17,3 | 6,3 | 2,67 | 3 | 28,2 | 123 | 0 | 96,1 | 0 | 16,4 | 23,5 | 25 | 5 | 52 | 9 |
| prudente | le_compra | 46,7 | 20,5 | 7,6 | 2,65 | 4,2 | 29,7 | 120,5 | 0 | 96,7 | 0 | 16,8 | 25 | 23,9 | 5 | 58 | 9 |
| manovriero | non_ne_compra | 65,1 | 24,6 | 10,2 | 2,61 | 6,1 | 56,2 | 90 | 0 | 90,3 | 0 | 39,3 | 32 | 89,2 | 5 | 92 | 7 |
| manovriero | le_compra | 67,4 | 22 | 10,6 | 2,67 | 5,2 | 56,9 | 92 | 0 | 90,5 | 0 | 43,1 | 36 | 85,6 | 5 | 94 | 7 |
| principiante | non_ne_compra | 43,9 | 55 | 1,2 | 4,32 | 4,4 | 15,2 | 67 | 109,5 | 48,4 | 0 | 35,5 | 30 | 59,7 | 2 | 24 | 9 |
| principiante | le_compra | 51,7 | 47 | 1,4 | 4,47 | 3,6 | 18,1 | 79 | 60 | 53 | 0 | 39,9 | 31 | 65 | 4 | 44 | 8 |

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

