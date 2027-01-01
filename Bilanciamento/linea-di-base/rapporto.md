# Rapporto di bilanciamento

Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). Codice al commit `5d6325f`, valori 0.25.0, modalità a sciami. Piano: 12 profili per 1000 semi per 10 anni nel tronco, 32 bivi; 49100 corse in tutto. Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.

Una «campagna» è un fronte dell'anno che si è combattuto: quelli che il giocatore apre e quelli in cui difende un territorio preso. Le percentuali delle campagne sono sul loro numero; quelle delle battaglie sulle battaglie concluse. «Decise» sono le campagne finite per presa, per annientamento o perché l'avversario ha ritirato un contrattacco battuto; «richiamo» è la ritirata del giocatore. Le giornate di una campagna vanno da quella con cui il fronte si apre a quella in cui si conclude. Le forze sono in atomi delle formazioni armate, le unità sono le formazioni armate.

## Come finiscono le campagne, per profilo

| profilo | campagne | vinte % | perse % | inverno % | richiamo % | vinte per presa % | perse per presa % | giornate (mediana) | giornate delle decise | ferme |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 12484 | 64,9 | 25 | 10,1 | 0 | 36,5 | 7,1 | 23 | 22 | 0 |
| diretto | 17915 | 38,4 | 61,5 | 0 | 0 | 19,7 | 16 | 13 | 13 | 0 |
| attendista | 10233 | 5,1 | 80 | 14,8 | 0 | 0 | 40,1 | 27 | 25 | 0 |
| difensore | 10000 | 0 | 2 | 98 | 0 | 0 | 2 | 90 | 20 | 0 |
| aggiratore | 16497 | 53,9 | 40,8 | 5,4 | 0 | 29,2 | 5,8 | 18 | 17 | 0 |
| prudente | 11087 | 43,1 | 26,1 | 8,6 | 22,2 | 22,8 | 20,6 | 22 | 21 | 0 |
| manovriero | 11261 | 71,2 | 19,8 | 9 | 0 | 40,1 | 4,8 | 20 | 19 | 0 |
| principiante | 12955 | 48,6 | 48,3 | 3,1 | 0 | 22,1 | 27,4 | 25 | 24 | 0 |
| distratto | 13282 | 58,9 | 32,7 | 8,3 | 0 | 31,5 | 14,8 | 25 | 24 | 0 |
| difende_fermo | 12793 | 60,1 | 28,8 | 11,1 | 0 | 29,1 | 12,2 | 25 | 23 | 0 |
| ordini_per_dodici_giornate | 10043 | 2,6 | 15 | 82,4 | 0 | 0,1 | 15 | 90 | 32 | 0 |
| specchio | 10289 | 12,4 | 0 | 87,5 | 0 | 8,4 | 0 | 90 | 16 | 0 |

## Il mondo, per profilo

I fronti dell'anno sono quelli che il giocatore apre e quelli che l'avversario apre contro un territorio preso (il contrattacco). Le giornate di guerra sono le giornate dell'anno in cui almeno un fronte era aperto. Una corsa finisce quando il regno avversario è vinto: l'ultimo anno di una corsa è l'ultimo giocato.

| profilo | fronti per anno | anni con due fronti % | giornate di guerra (mediana) | fronti aperti dal giocatore | territorio preso % | presi senza difesa | contrattacchi ogni 100 anni | respinti % | senza difensori % | rapporto di forze nel contrattacco | chiamate ogni 100 fronti | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto (mediana) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1,67 | 58,6 | 49 | 9097 | 55 | 0 | 45,2 | 91,5 | 0 | 1,26 | 81,5 | 5 | 90,4 | 7 |
| diretto | 1,96 | 77,5 | 26 | 14793 | 29,8 | 1 | 34,2 | 79,4 | 0 | 1,2 | 39,1 | 3 | 42,8 | 8 |
| attendista | 1,02 | 2,3 | 28 | 9999 | 4,7 | 0 | 2,3 | 22,6 | 0 | 1,41 | 7,7 | 0 | 0 | – |
| difensore | 1 | 0 | 90 | 10000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| aggiratore | 1,92 | 92,8 | 30 | 12075 | 39,5 | 0 | 51,6 | 93,1 | 0 | 1,21 | 82 | 5 | 75,1 | 8 |
| prudente | 1,21 | 20,7 | 24 | 9188 | 46,2 | 0 | 20,7 | 28,2 | 29,2 | 0,12 | 45,2 | 5 | 51,4 | 8 |
| manovriero | 1,64 | 59,9 | 42 | 8123 | 61,5 | 0 | 45,7 | 96,4 | 0 | 1,33 | 85,1 | 5 | 99 | 7 |
| principiante | 1,41 | 40,7 | 36 | 9207 | 42,8 | 0 | 40,7 | 62,7 | 0 | 1,59 | 83,3 | 3 | 36,4 | 8 |
| distratto | 1,6 | 54,9 | 50 | 9730 | 52,1 | 0 | 42,8 | 77,8 | 0 | 1,12 | 79,7 | 5 | 78,5 | 8 |
| difende_fermo | 1,59 | 52,4 | 48 | 9629 | 54,4 | 0 | 39,4 | 77,4 | 0 | 1,31 | 74,3 | 5 | 86 | 8 |
| ordini_per_dodici_giornate | 1 | 0,4 | 90 | 10000 | 2,6 | 0 | 0,4 | 9,3 | 0 | 1,62 | 3,1 | 0 | 0 | – |
| specchio | 1,03 | 2,9 | 90 | 10000 | 9,9 | 0 | 2,9 | 99,3 | 0 | 1,64 | 13,2 | 1 | 0 | – |

## Le battaglie, per profilo

| profilo | battaglie per anno | anni senza battaglie % | vinte % | cercate dal giocatore % | cercate dall'avversario % | senza un colpo | senza un colpo % | non concluse | chiuse per stallo | giri (mediana) | perdite proprie | perdite avversarie |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 4,06 | 5,5 | 42,9 | 71,2 | 18,7 | 1321 | 4,3 | 0 | 0 | 11 | 9,43 | 10,2 |
| diretto | 3,19 | 0,1 | 43,4 | 90,5 | 5,8 | 700 | 2,4 | 0 | 0 | 12 | 11,1 | 11,64 |
| attendista | 2,47 | 15,2 | 13,8 | 1 | 93,6 | 24 | 0,1 | 0 | 0 | 11 | 11,24 | 8,91 |
| difensore | 0,22 | 80 | 90,9 | 0 | 100 | 0 | 0 | 0 | 0 | 17 | 12,36 | 21,09 |
| aggiratore | 3,88 | 0,7 | 40 | 85,6 | 5,9 | 1560 | 4,7 | 0 | 0 | 11 | 9,62 | 9,8 |
| prudente | 2,81 | 5,8 | 31,2 | 81,9 | 13,4 | 428 | 1,7 | 0 | 0 | 11 | 10,12 | 9,31 |
| manovriero | 3,24 | 4,2 | 65 | 71 | 17,4 | 871 | 3,9 | 0 | 0 | 13 | 11,37 | 12,86 |
| principiante | 5,39 | 2,1 | 17,8 | 74,6 | 20 | 1179 | 2,4 | 0 | 0 | 9 | 7,35 | 6,38 |
| distratto | 3,93 | 4,7 | 39,2 | 68,8 | 22,3 | 1330 | 4,1 | 0 | 0 | 10 | 9,15 | 9,72 |
| difende_fermo | 3,83 | 5,6 | 43,2 | 60,7 | 32,1 | 336 | 1,1 | 0 | 0 | 11 | 9,42 | 10,7 |
| ordini_per_dodici_giornate | 2,04 | 9 | 15 | 3 | 86,1 | 11 | 0,1 | 0 | 0 | 10 | 10,78 | 8,49 |
| specchio | 0,97 | 39 | 60,9 | 31,8 | 14,1 | 162 | 1,7 | 0 | 0 | 12 | 9,88 | 12,01 |

## I quartieri generali, per profilo

| profilo | aperture col QG avversario scoperto | prese senza battaglia | occupazioni del proprio QG ogni 100 campagne | di cui respinte % | giornate col proprio QG scoperto | giornate accanto al QG avversario | attese | attese % delle campagne | attese senza battaglia % | attese finite con l'inverno % | giornate fronte a fronte |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 0 | 10 | 8,3 | 3,9 | 15,31 | 2,33 | 6 | 0 | 66,7 | 100 | 6,11 |
| diretto | 0 | 1 | 17 | 0 | 13,4 | 1,31 | 0 | 0 | – | – | 2,65 |
| attendista | 0 | 0 | 41 | 0 | 36,76 | 18,96 | 2440 | 23,8 | 1 | 33,7 | 17,59 |
| difensore | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | – | – | 0,82 |
| aggiratore | 0 | 12 | 7,4 | 2 | 18,47 | 1,7 | 0 | 0 | – | – | 4,12 |
| prudente | 0 | 10 | 21,7 | 3,1 | 18,61 | 2,77 | 0 | 0 | – | – | 4,83 |
| manovriero | 0 | 4 | 5,5 | 3 | 11,02 | 1,73 | 2 | 0 | 50 | 100 | 4,76 |
| principiante | 0 | 57 | 29,1 | 0 | 24,75 | 4,5 | 2 | 0 | 0 | 0 | 7,96 |
| distratto | 0 | 51 | 16,6 | 2,3 | 14,77 | 2,75 | 10 | 0,1 | 20 | 40 | 6,07 |
| difende_fermo | 0 | 7 | 13,9 | 7,9 | 14,35 | 1,92 | 3 | 0 | 33,3 | 100 | 5,92 |
| ordini_per_dodici_giornate | 0 | 3 | 15 | 0 | 64,99 | 25,08 | 2374 | 23,6 | 27,7 | 98,9 | 41,03 |
| specchio | 0 | 1 | 0 | 0 | 0,11 | 0,36 | 0 | 0 | – | – | 8,75 |

Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale avversario, senza entrarvi, per almeno 30 chiusure di giornata. È «senza battaglia» se finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.

## Lo stratega avversario, per profilo

Che cosa decide chi presidia il quartier generale avversario in ogni giornata in cui un gruppo armato del giocatore gli sta accanto, in per cento di quelle giornate; quante marce avversarie disfano la precedente, e quante sono il secondo ritorno dello stesso gruppo in dodici giornate (l'andirivieni); e i contrattacchi in cui chi difende ha vinto almeno una battaglia: quanti restano aperti fino all'inverno, e quante giornate passano dall'ultima battaglia alla conclusione.

| profilo | giornate d'assedio | altre minacce % | casella sbarrata % | esce % | nessun presidio % | nessuno in vista % | presidio senza provviste % | troppo lontano % | tutti sazi % | marce avversarie | disfano la precedente % | andirivieni % | difese con una battaglia vinta | aperte fino all'inverno % | giornate dopo l'ultima battaglia |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 33636 | 0,2 | 0,2 | 3 | 3,4 | 0,6 | 0,6 | 0 | 92 | 94302 | 6,6 | 0 | 3029 | 0 | 1,47 |
| diretto | 28880 | 0 | 0,3 | 1,9 | 1,2 | 0 | 0,5 | 0 | 96,2 | 77419 | 3 | 0 | 2399 | 0 | 1,04 |
| attendista | 177002 | 0 | 0,7 | 10,8 | 13,4 | 0 | 0 | 0,3 | 74,8 | 118226 | 7,1 | 0,5 | 45 | 0 | 1,31 |
| difensore | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 443250 | 9,4 | 0 | 0 | – | – |
| aggiratore | 34551 | 0 | 0 | 0,8 | 2,5 | 0 | 0,1 | 0 | 96,5 | 85197 | 5,4 | 0 | 3964 | 0 | 1,43 |
| prudente | 39336 | 0 | 0,8 | 6,4 | 3,2 | 0 | 2,2 | 0 | 87,3 | 79571 | 4,2 | 0 | 515 | 0 | 1,19 |
| manovriero | 19225 | 0,1 | 0 | 0,7 | 3,1 | 0,8 | 0 | 0 | 95,2 | 72342 | 5,3 | 0 | 3068 | 0 | 1,36 |
| principiante | 69535 | 1,4 | 2,8 | 13 | 4,3 | 0 | 7,9 | 0 | 70,6 | 116004 | 3,3 | 0 | 2206 | 0 | 1,5 |
| distratto | 40338 | 0,3 | 0,4 | 4,1 | 3,4 | 0,5 | 0,9 | 0 | 90,4 | 119194 | 5,5 | 0 | 2651 | 0 | 1,37 |
| difende_fermo | 28393 | 0,2 | 0,2 | 3,1 | 2,4 | 0,5 | 0,5 | 0 | 93,2 | 100042 | 6,1 | 0 | 2184 | 0 | 1,08 |
| ordini_per_dodici_giornate | 242773 | 36,1 | 1,2 | 5,1 | 11,6 | 0 | 0 | 0,1 | 45,9 | 115672 | 11,3 | 0,3 | 0 | – | – |
| specchio | 3750 | 0 | 0,4 | 1,6 | 1,3 | 0 | 0 | 0 | 96,7 | 255804 | 10,4 | 0 | 288 | 0 | 1,5 |

## I due regni dopo l'ultimo anno, per profilo

| profilo | forze proprie al primo anno | dopo l'ultimo | unità | forze avversarie al primo anno | dopo l'ultimo | unità | rapporto di forze sul fronte | reclutato per anno | anni con scioglimenti % | sciolto per anno | anni con scioglimenti avversari % | sciolto per anno (avversario) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 | 108,5 | 8 | 190 | 261 | 8 | 0,69 | 37,07 | 0 | 0 | 0,3 | 0,08 |
| diretto | 68 | 127 | 9 | 190 | 103 | 5 | 0,41 | 36,18 | 0 | 0 | 0 | 0 |
| attendista | 68 | 72 | 10 | 190 | 188,5 | 9 | 0,35 | 22,84 | 0 | 0 | 0 | 0 |
| difensore | 68 | 212 | 3 | 190 | 238 | 6 | 1,44 | 15,64 | 0 | 0 | 0 | 0 |
| aggiratore | 68 | 118 | 8 | 190 | 261 | 8 | 0,67 | 36,04 | 0 | 0 | 0,3 | 0,03 |
| prudente | 68 | 130 | 6 | 190 | 261 | 8 | 1,1 | 31,34 | 0 | 0 | 0,5 | 0,11 |
| manovriero | 68 | 108 | 8 | 190 | 261 | 8 | 0,71 | 38,04 | 0 | 0 | 1 | 0,25 |
| principiante | 68 | 80 | 5 | 190 | 175 | 8 | 0,82 | 34,8 | 0 | 0 | 0 | 0 |
| distratto | 68 | 102 | 9 | 190 | 261 | 8 | 0,66 | 33,36 | 0 | 0 | 0,1 | 0,03 |
| difende_fermo | 68 | 112 | 8 | 190 | 261 | 8 | 0,72 | 34,59 | 0 | 0 | 0,2 | 0,08 |
| ordini_per_dodici_giornate | 68 | 94 | 6 | 190 | 198 | 8 | 0,97 | 20,69 | 0 | 0 | 0 | 0 |
| specchio | 68 | 163 | 6 | 190 | 193 | 5 | 1,44 | 16,95 | 0 | 0 | 0,9 | 0,07 |

Il rapporto di forze sul fronte è la mediana, sui fronti che il giocatore apre, degli atomi armati che vi manda — alla partenza e con le chiamate — divisi per quelli che il regno avversario vi ha e vi fa accorrere.

## La crescita delle forze, anno per anno

Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 / 190 | 39 / 137 | 55 / 130 | 55 / 115 | 69 / 106 | 78 / 91 | 84 / 79 | 90 / 74 | 89 / 82 | 86 / 78 |
| diretto | 68 / 190 | 37 / 139 | 35 / 131 | 44 / 127 | 53 / 123 | 62 / 115 | 70 / 106 | 86 / 99 | 107 / 91 | 125 / 86 |
| attendista | 68 / 190 | 32 / 167 | 37 / 168 | 43 / 174 | 47 / 179 | 51 / 182 | 57 / 181 | 61 / 183 | 63 / 185 | 70 / 188 |
| difensore | 68 / 190 | 82 / 202 | 102 / 208 | 122 / 220 | 136 / 226 | 150 / 226 | 164 / 232 | 176 / 232 | 188 / 238 | 200 / 238 |
| aggiratore | 68 / 190 | 40 / 160 | 53 / 155 | 57 / 143 | 68 / 132 | 78 / 117 | 85 / 104 | 93 / 98 | 100 / 94 | 106 / 90 |
| prudente | 68 / 190 | 57 / 163 | 65 / 163 | 76 / 158 | 87 / 149 | 92,5 / 139,5 | 102 / 131,5 | 108 / 128 | 112 / 136 | 119 / 147 |
| manovriero | 68 / 190 | 38 / 133 | 52 / 125,5 | 66 / 111 | 72 / 95 | 76 / 76 | 82 / 63 | 86 / 56,5 | 90 / 52 | 87 / 47 |
| principiante | 68 / 190 | 69 / 164 | 60 / 144 | 58 / 139 | 56 / 136 | 60 / 135 | 62 / 132 | 64 / 131 | 66 / 132 | 66 / 135 |
| distratto | 68 / 190 | 37 / 141 | 45 / 134 | 48 / 125 | 56 / 117 | 65 / 110 | 71 / 101 | 76,5 / 90 | 78 / 84 | 84 / 83 |
| difende_fermo | 68 / 190 | 37 / 137 | 44 / 130 | 48 / 118 | 62 / 111 | 72 / 99 | 83 / 80 | 90 / 71 | 93 / 79 | 90 / 85 |
| ordini_per_dodici_giornate | 68 / 190 | 74 / 191 | 77 / 192 | 85 / 194 | 85 / 194 | 85 / 191 | 85 / 192 | 89 / 193 | 93 / 195 | 93 / 196 |
| specchio | 68 / 190 | 64 / 180 | 68 / 186 | 83 / 186 | 93 / 191 | 98 / 192 | 112 / 195 | 123 / 197 | 136,5 / 195 | 151 / 194 |

Campagne vinte e perse, per cento, anno per anno.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 52,3 / 39,3 | 58,8 / 31,2 | 60,8 / 26 | 65 / 22,4 | 72,2 / 20,3 | 70,5 / 20,3 | 72,3 / 16,1 | 76,1 / 13,1 | 72,6 / 16,6 | 83,4 / 10,7 |
| diretto | 37,2 / 62,8 | 6 / 94 | 19,9 / 80,1 | 31,7 / 68,3 | 43,6 / 56,4 | 41,7 / 58,2 | 51,5 / 48,4 | 49,7 / 50,2 | 52,5 / 47,4 | 53,6 / 46,4 |
| attendista | 6,7 / 89,2 | 6,4 / 92,4 | 2,4 / 91,1 | 2,8 / 81,8 | 3,1 / 76,4 | 6,1 / 75 | 5,6 / 75,7 | 5,4 / 75 | 7,9 / 72,8 | 4,9 / 72 |
| difensore | 0 / 20 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| aggiratore | 20,6 / 79,5 | 44,4 / 49 | 43,1 / 51,1 | 56,2 / 32,2 | 53,4 / 35,1 | 65,3 / 29,7 | 68,3 / 28,6 | 71,5 / 26,5 | 73,1 / 25,5 | 72,9 / 26,1 |
| prudente | 42,7 / 1,4 | 48,3 / 22 | 47,5 / 26,4 | 43,3 / 24,6 | 39,8 / 26 | 37,4 / 32,5 | 41,8 / 31,3 | 43,7 / 29,7 | 45,2 / 32,4 | 42,4 / 34,6 |
| manovriero | 54,1 / 40,5 | 70,9 / 21,5 | 70,8 / 17,9 | 71,6 / 17,5 | 76,3 / 17,1 | 77,5 / 11,8 | 81,2 / 6,2 | 84,4 / 5,2 | 86,4 / 6 | 88,9 / 4,8 |
| principiante | 87,8 / 12,2 | 60,7 / 39,3 | 41,5 / 54,2 | 42,6 / 53,6 | 41,3 / 53,6 | 42 / 54,5 | 40,3 / 56,2 | 47,4 / 49 | 47,4 / 49,3 | 43,7 / 53,2 |
| distratto | 51,3 / 39,2 | 50,2 / 42,8 | 55,8 / 36,6 | 54,1 / 39,3 | 57,2 / 34,4 | 62,5 / 28,8 | 68 / 23,6 | 69 / 21,6 | 71,1 / 20 | 71,2 / 20,4 |
| difende_fermo | 52,3 / 39,3 | 36 / 55 | 54,9 / 33,1 | 53,6 / 31,7 | 64,5 / 25,5 | 69,1 / 20,7 | 73,1 / 13,8 | 74,4 / 11 | 74,5 / 13,9 | 75,6 / 15 |
| ordini_per_dodici_giornate | 0 / 24,6 | 0 / 16,6 | 0,1 / 17,8 | 3,3 / 17,6 | 6,3 / 11,6 | 3,5 / 13,6 | 2,9 / 12,6 | 4,4 / 10,7 | 3,4 / 12,9 | 2,4 / 12,2 |
| specchio | 9,5 / 0 | 8,7 / 0 | 6,6 / 0 | 8,4 / 0 | 17,3 / 0 | 10,3 / 0,1 | 20,1 / 0,1 | 20,6 / 0 | 17,2 / 0 | 6,6 / 0 |

## I fronti

### capitale

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 1613 | 56 | 30,1 | 13,9 | 41 | 4,27 | 0,2 | 39,7 | 0,78 |
| diretto | 748 | 57,2 | 42,8 | 0 | 20 | 3,21 | 0 | 51,7 | 0,68 |
| aggiratore | 1424 | 52,7 | 47,3 | 0 | 19 | 3,9 | 0 | 38,8 | 0,755 |
| prudente | 1203 | 42,7 | 0 | 0,4 | 22 | 4,2 | 0,1 | 32,1 | 1,34 |
| manovriero | 1614 | 61,3 | 15,4 | 23,3 | 34 | 2,87 | 0,3 | 69 | 0,86 |
| principiante | 895 | 40,7 | 59,2 | 0,1 | 34 | 7,16 | 0 | 14,7 | 0,88 |
| distratto | 1486 | 52,8 | 32,2 | 14,9 | 43,5 | 4,15 | 0,1 | 39,5 | 0,83 |
| difende_fermo | 1412 | 60,9 | 18,1 | 21 | 37 | 3,95 | 0 | 46,4 | 1,05 |

### guado

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 1962 | 70,7 | 22,3 | 7 | 26 | 2,32 | 0,4 | 49 | 0,88 |
| diretto | 2028 | 75,8 | 24,2 | 0 | 16 | 1,86 | 2 | 58 | 0,88 |
| attendista | 5493 | 3,6 | 90,2 | 6,2 | 24 | 1,93 | 27,8 | 18,3 | 0,35 |
| difensore | 7800 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,44 |
| aggiratore | 4296 | 57,3 | 42,7 | 0 | 18 | 1,89 | 2 | 39,7 | 0,62 |
| prudente | 2236 | 49,6 | 29,2 | 11 | 23 | 1,89 | 8,8 | 38,7 | 1,1 |
| manovriero | 1707 | 75,3 | 23,1 | 1,5 | 20 | 2,24 | 0,1 | 65,4 | 0,87 |
| principiante | 2890 | 54,6 | 44,3 | 1,1 | 22 | 2,9 | 7 | 23,9 | 0,85 |
| distratto | 2323 | 64,6 | 29,9 | 5,5 | 24 | 2,13 | 1,5 | 42,3 | 0,79 |
| difende_fermo | 1921 | 68,6 | 24,7 | 6,7 | 27 | 2,41 | 0,1 | 48,2 | 0,91 |
| ordini_per_dodici_giornate | 5592 | 4,4 | 12,6 | 83 | 90 | 1,97 | 6,1 | 20,2 | 1,09 |
| specchio | 4911 | 0 | 0 | 100 | 90 | 1,08 | 25,2 | 57,1 | 1,33 |

### istmo

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 3296 | 62,6 | 16 | 21,5 | 15 | 1,69 | 12 | 38,6 | 0,68 |
| diretto | 6307 | 34,9 | 65 | 0,1 | 11 | 1,59 | 1,1 | 24,2 | 0,33 |
| attendista | 2285 | 6,2 | 46,8 | 47 | 51 | 3,2 | 2 | 4,7 | 0,38 |
| difensore | 200 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |
| aggiratore | 5108 | 37,8 | 45 | 17,2 | 12 | 1,51 | 16,8 | 25,7 | 0,62 |
| prudente | 2518 | 35,1 | 8,2 | 19,4 | 18 | 2,61 | 8,4 | 11,7 | 0,94 |
| manovriero | 3079 | 59,5 | 23,1 | 17,4 | 15 | 1,35 | 8,1 | 53,9 | 0,67 |
| principiante | 3576 | 51,5 | 39,7 | 8,9 | 23 | 4,13 | 0,8 | 10,4 | 0,58 |
| distratto | 3253 | 57,6 | 26,8 | 15,5 | 19 | 2,09 | 4,4 | 28,7 | 0,62 |
| difende_fermo | 3932 | 54,9 | 24,3 | 20,9 | 16 | 1,78 | 10,6 | 35,1 | 0,68 |
| ordini_per_dodici_giornate | 2338 | 0,2 | 0 | 99,8 | 90 | 2,04 | 17 | 3,1 | 0,77 |
| specchio | 2000 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |

### pianura_lunga

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 3194 | 60,1 | 34,5 | 5,5 | 21 | 2,08 | 1,1 | 36,7 | 0,53 |
| diretto | 4340 | 43,9 | 56,1 | 0 | 16 | 1,27 | 5 | 40,5 | 0,35 |
| attendista | 2097 | 8,8 | 88,2 | 3,1 | 28 | 3,05 | 3 | 12,4 | 0,31 |
| difensore | 2000 | 0 | 10 | 90 | 90 | 1,1 | 0 | 90,9 | 1,675 |
| aggiratore | 2979 | 68,2 | 31,7 | 0,1 | 19 | 1,63 | 2,7 | 45,5 | 0,63 |
| prudente | 2539 | 49,5 | 29,9 | 6,3 | 21 | 1,76 | 13,8 | 36,3 | 0,96 |
| manovriero | 2398 | 84,4 | 12,9 | 2,7 | 20 | 1,66 | 0,5 | 68,1 | 0,64 |
| principiante | 2993 | 46,8 | 51,6 | 1,6 | 26 | 3,39 | 10,9 | 17 | 0,82 |
| distratto | 3440 | 56 | 38,6 | 5,3 | 23 | 1,97 | 2,6 | 37,5 | 0,57 |
| difende_fermo | 2963 | 54 | 41,1 | 4,8 | 23 | 2,19 | 0,3 | 34,9 | 0,62 |
| ordini_per_dodici_giornate | 2001 | 0,6 | 36,9 | 62,5 | 90 | 2,23 | 9,3 | 12,9 | 1,1 |
| specchio | 1998 | 64,1 | 0,1 | 35,8 | 20 | 1,85 | 0,1 | 63,6 | 2 |

### selva

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 2419 | 75,9 | 23,4 | 0,7 | 26 | 2,8 | 0,1 | 51,9 | 0,74 |
| diretto | 4492 | 18,1 | 81,9 | 0 | 14 | 1,65 | 9,6 | 61,6 | 0,49 |
| attendista | 358 | 0 | 88 | 12 | 23 | 1,24 | 2 | 75 | 0,41 |
| aggiratore | 2690 | 63,8 | 36,2 | 0 | 21 | 2,61 | 0,5 | 53,1 | 0,74 |
| prudente | 2591 | 39,2 | 49,1 | 2 | 24 | 2,12 | 15,2 | 43,7 | 1,42 |
| manovriero | 2463 | 76,7 | 23,1 | 0,2 | 25 | 2,3 | 0,2 | 67,4 | 0,67 |
| principiante | 2601 | 42,6 | 57,4 | 0 | 27 | 3,81 | 2,5 | 26,5 | 1,03 |
| distratto | 2780 | 62,6 | 35 | 2,4 | 29,5 | 2,86 | 0,6 | 47,5 | 0,68 |
| difende_fermo | 2565 | 68,4 | 30,6 | 1 | 29 | 2,75 | 0,1 | 52,8 | 0,82 |
| ordini_per_dodici_giornate | 112 | 0 | 56,2 | 43,8 | 27,5 | 1,09 | 0 | 89,3 | 1,395 |
| specchio | 1380 | 0 | 0 | 100 | 90 | 0,51 | 59,5 | 74,7 | 2,38 |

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
| metodico | 87,59 | 15,94 | 0 | 0 | 0 | 0,32 | 0 | 4,03 | 51,2 |
| diretto | 34,31 | 8,48 | 0 | 0 | 0 | 0,59 | 0 | 0,89 | 33,3 |
| attendista | 132,9 | 12,33 | 0 | 0 | 0 | 0,68 | 0 | 3,3 | 83,6 |
| difensore | 265,61 | 0 | 0 | 0 | 0 | 1,08 | 0 | 0,56 | 0 |
| aggiratore | 52,78 | 12,25 | 0 | 0 | 0 | 0,39 | 0 | 1,74 | 52 |
| prudente | 101,36 | 12,52 | 0 | 0 | 0 | 1,13 | 0,89 | 3,16 | 16,7 |
| manovriero | 75,04 | 14,94 | 0 | 0 | 0 | 0,25 | 0 | 2,22 | 9,4 |
| principiante | 78,1 | 16,01 | 11,16 | 13,82 | 1,13 | 0 | 0 | 6,05 | 61,7 |
| distratto | 76,17 | 17,07 | 9,13 | 10,39 | 0,91 | 0,27 | 0 | 3,93 | 60,5 |
| difende_fermo | 91,02 | 13,22 | 0 | 0 | 0 | 0,33 | 0 | 4,78 | 52,7 |
| ordini_per_dodici_giornate | 72,88 | 10,61 | 68,09 | 0 | 0 | 0 | 0 | 87,36 | 61,5 |
| specchio | 373,5 | 28,47 | 0 | 0 | 0 | 0 | 0 | 9,81 | 11,2 |

## Le notizie

Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.

| arrivo | notizie | contengono il vero % | ampiezza media | scarto medio dal vero | livello medio |
|---|---|---|---|---|---|
| 1 | 512518 | 86,2 | 15,12 | 5,96 | 1,22 |
| 2 | 512518 | 96,8 | 15,03 | 4,17 | 1,26 |
| 3 | 512518 | 99,4 | 11,24 | 3,17 | 2,22 |
| 4 | 512518 | 100 | 11,21 | 3,13 | 2,23 |
| 5 | 512518 | 100 | 7,63 | 1,42 | 3,18 |

Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.

| profilo | fronte davvero più debole % |
|---|---|
| metodico | 93,9 |
| diretto | 49,9 |
| attendista | 44,7 |
| difensore | 98 |
| aggiratore | 88,6 |
| prudente | 96,3 |
| manovriero | 92,3 |
| principiante | 48,4 |
| distratto | 81,9 |
| difende_fermo | 94,5 |
| ordini_per_dodici_giornate | 53,3 |
| specchio | 45,2 |

## I bivi

Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.

### fronte_del_terzo_anno

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | guado | 64,6 | 25,9 | 9,6 | 4,06 | 2,5 | 41,7 | 109 | 261 | 86,4 | 0 | 59,5 | 48 | 90,3 | 5 | 87 | 7 |
| metodico | istmo | 65,4 | 24,9 | 9,7 | 4,13 | 4,4 | 42,2 | 109 | 261 | 88 | 0 | 59,4 | 49 | 92 | 5 | 92 | 7 |
| metodico | pianura_lunga | 65,6 | 25,6 | 8,8 | 4,14 | 2,4 | 42,3 | 111,5 | 261 | 88 | 0 | 61,7 | 48 | 91 | 5 | 92 | 7 |
| diretto | guado | 37 | 62,9 | 0,1 | 3,24 | 0 | 41,7 | 126 | 105 | 51,4 | 0 | 75 | 26 | 70,1 | 3 | 39 | 8 |
| diretto | istmo | 35,1 | 64,9 | 0 | 3,2 | 0 | 39,9 | 119 | 105,5 | 48,8 | 0 | 73,9 | 25 | 68 | 3 | 35 | 7 |
| diretto | pianura_lunga | 37,8 | 62,1 | 0,1 | 3,3 | 0,1 | 42,5 | 126,5 | 108,5 | 53,8 | 0 | 78,2 | 26 | 80,2 | 3,5 | 42 | 8 |

### notizie

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | sceglie_il_piu_debole | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | non_le_ascolta | 61,7 | 31,1 | 7,2 | 4,14 | 3,5 | 39,6 | 103 | 261 | 60,1 | 0 | 59,2 | 49 | 90,1 | 5 | 80 | 7 |
| metodico | sceglie_il_piu_forte | 53 | 37,3 | 9,7 | 3,95 | 9,3 | 36,3 | 99 | 261 | 29,9 | 0 | 59,1 | 50 | 82,4 | 5 | 61 | 8 |
| metodico | sempre_lo_stesso_fronte | 59,6 | 31,8 | 8,6 | 4,15 | 7,8 | 40,2 | 101,5 | 261 | 69,5 | 0 | 57,4 | 51 | 88,1 | 5 | 84 | 7 |
| diretto | sceglie_il_piu_debole | 38,6 | 61,4 | 0 | 3,56 | 0,1 | 42 | 116,5 | 261 | 86,6 | 0 | 81,4 | 27 | 84,6 | 5 | 73 | 8 |
| diretto | non_le_ascolta | 38,6 | 61,4 | 0,1 | 3,26 | 0,1 | 43,6 | 121 | 102,5 | 48,9 | 0 | 78,7 | 26 | 74,5 | 4 | 42 | 7,5 |
| diretto | sceglie_il_piu_forte | 35,7 | 64,3 | 0 | 3,18 | 0 | 38,7 | 119,5 | 141 | 18,8 | 0 | 71,6 | 27 | 71,4 | 3 | 39 | 7 |
| diretto | sempre_lo_stesso_fronte | 36 | 64 | 0 | 3,56 | 0,2 | 39,9 | 109 | 261 | 57,6 | 0 | 75,7 | 28 | 71,1 | 5 | 66 | 8 |
| aggiratore | sceglie_il_piu_debole | 52 | 43,1 | 4,8 | 3,88 | 0,8 | 38,8 | 118,5 | 261 | 88,7 | 0 | 93,1 | 29 | 93 | 5 | 71 | 8 |
| aggiratore | non_le_ascolta | 52,4 | 44,1 | 3,5 | 4,08 | 2,4 | 37,7 | 116 | 261 | 57,9 | 0 | 93,1 | 29 | 94 | 5 | 74 | 8 |
| aggiratore | sceglie_il_piu_forte | 41,9 | 53,1 | 5 | 3,9 | 2,9 | 32,4 | 95,5 | 136,5 | 19,5 | 0 | 92,9 | 28 | 87,2 | 3 | 37 | 9 |
| aggiratore | sempre_lo_stesso_fronte | 49,1 | 47,6 | 3,3 | 4,04 | 1,5 | 37,9 | 109 | 261 | 54,6 | 0 | 93,9 | 28,5 | 93,7 | 5 | 66 | 7,5 |

### chi_resta_in_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuno | 61,8 | 25,6 | 12,6 | 4 | 6,6 | 43,3 | 107,5 | 261 | 94,3 | 0 | 58,7 | 51 | 91,9 | 5 | 86 | 7 |
| metodico | non_armata | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | riserva | 60,2 | 21,9 | 17,9 | 3,57 | 0,4 | 43,8 | 106 | 261 | 96,1 | 0 | 43,4 | 51 | 93,5 | 5 | 89 | 8 |
| diretto | nessuno | 38,6 | 61,4 | 0,1 | 3,26 | 0,1 | 43,6 | 121 | 102,5 | 48,9 | 0 | 78,7 | 26 | 74,5 | 4 | 42 | 7,5 |
| diretto | non_armata | 39,3 | 60,7 | 0 | 3,38 | 0 | 43,9 | 127,5 | 107 | 49,5 | 0 | 78,1 | 26 | 80 | 3 | 44 | 7 |
| diretto | riserva | 36,6 | 63,4 | 0 | 3,22 | 0,1 | 41,5 | 116 | 126 | 48,9 | 0 | 73,5 | 25 | 77,6 | 4 | 44 | 7 |

### che_cosa_reclutare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tutte | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | leggere | 60,6 | 28 | 11,5 | 4,63 | 7,8 | 33,2 | 102 | 261 | 94,7 | 0 | 52,4 | 50 | 85,2 | 5 | 86 | 8 |
| metodico | pesanti | 67,2 | 20,1 | 12,7 | 3,39 | 8,8 | 48,4 | 81 | 261 | 94,3 | 0 | 51,5 | 45 | 85,4 | 5 | 87 | 7 |
| metodico | cavalleria | 29,6 | 61,2 | 9,3 | 2,78 | 11,3 | 26,6 | 37,5 | 193 | 95,2 | 0 | 27,6 | 25 | 41,4 | 1 | 4 | 8,5 |
| metodico | nessuna | 32,8 | 55,7 | 11,5 | 0,76 | 83 | 29 | 4 | 255 | 87 | 0 | 10,4 | 0 | 10,8 | 0 | 0 | – |
| diretto | tutte | 38,6 | 61,4 | 0,1 | 3,26 | 0,1 | 43,6 | 121 | 102,5 | 48,9 | 0 | 78,7 | 26 | 74,5 | 4 | 42 | 7,5 |
| diretto | leggere | 16 | 83,8 | 0,2 | 3,81 | 0 | 19 | 72,5 | 125 | 41,3 | 0 | 77,6 | 25 | 50,4 | 2 | 1 | 10 |
| diretto | pesanti | 50 | 50 | 0 | 3,09 | 0,5 | 52,9 | 139,5 | 261 | 46,5 | 0 | 66,4 | 26 | 81,8 | 5 | 80 | 7 |
| diretto | cavalleria | 11 | 89 | 0 | 2,54 | 9,1 | 14,2 | 39 | 195,5 | 40,6 | 0 | 63,3 | 21 | 10,4 | 1 | 0 | – |
| diretto | nessuna | 29,1 | 70,9 | 0 | 0,55 | 88,4 | 25,8 | 5 | 255 | 82,8 | 0 | 10 | 0 | 0 | 0 | 0 | – |

### quando_spendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | subito | 69,2 | 21,5 | 9,3 | 4,03 | 4,3 | 45 | 107 | 261 | 93,6 | 0 | 61,2 | 46,5 | 94,6 | 5 | 93 | 6 |
| metodico | distribuito | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | tardi | 65,5 | 28 | 6,5 | 3,57 | 11,8 | 42,3 | 110,5 | 261 | 94,5 | 0 | 44,9 | 43 | 76 | 5 | 91 | 7 |

### addestrare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | addestra | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | non_addestra | 69,9 | 22,2 | 7,8 | 4,25 | 2,4 | 44,9 | 118 | 261 | 93 | 0 | 63,4 | 48 | 93 | 5 | 99 | 7 |

### come_muoversi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | dritta | 64,6 | 26,2 | 9,2 | 4,21 | 1,3 | 40,8 | 112 | 261 | 91,6 | 0 | 57,7 | 45 | 92,2 | 5 | 93 | 8 |
| metodico | aggira | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | difende | 0 | 0 | 100 | 0 | 100 | – | 166 | 238 | 98 | 0 | 0 | 90 | – | 0 | 0 | – |

### entrare_o_attendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | entra | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | attende | 17,8 | 32,4 | 49,8 | 2,63 | 15,3 | 36,6 | 108 | 147 | 91,4 | 0 | 20,8 | 90 | 44 | 1 | 0 | – |
| diretto | entra | 38,6 | 61,4 | 0,1 | 3,26 | 0,1 | 43,6 | 121 | 102,5 | 48,9 | 0 | 78,7 | 26 | 74,5 | 4 | 42 | 7,5 |
| diretto | attende | 1,6 | 97,5 | 0,8 | 2,9 | 0 | 15,2 | 59 | 183,5 | 48,2 | 0 | 52,9 | 39 | – | 0 | 0 | – |

### guardia_al_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 69,9 | 30 | 0,2 | 4,56 | 1,4 | 42,5 | 111,5 | 261 | 87,8 | 0 | 67,2 | 38 | 97,8 | 5 | 96 | 7 |
| metodico | una | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | due | 48,3 | 17,5 | 34,2 | 3,31 | 1,2 | 47 | 96 | 261 | 96 | 0 | 42,6 | 88 | 81,6 | 5 | 59 | 9 |
| diretto | nessuna | 38,6 | 61,4 | 0,1 | 3,26 | 0,1 | 43,6 | 121 | 102,5 | 48,9 | 0 | 78,7 | 26 | 74,5 | 4 | 42 | 7,5 |
| diretto | una | 38,6 | 61,3 | 0,1 | 3,22 | 0,7 | 44,1 | 133 | 106 | 50,4 | 0 | 76,8 | 26 | 78,2 | 3 | 45 | 8 |
| diretto | due | 38,6 | 61,3 | 0,1 | 3,22 | 0,7 | 44,1 | 133 | 106 | 50,4 | 0 | 76,8 | 26 | 78,2 | 3 | 45 | 8 |

### riprendere_il_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | torna | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | non_torna | 64,9 | 25 | 10,1 | 4,1 | 4,4 | 42,3 | 107 | 261 | 93,9 | 0 | 59,4 | 50 | 91 | 5 | 88 | 7 |
| diretto | torna | 38,5 | 61,4 | 0,1 | 3,21 | 0 | 42,4 | 125 | 106 | 47,4 | 0 | 77,9 | 26 | 76 | 4 | 44 | 7,5 |
| diretto | non_torna | 38,6 | 61,4 | 0,1 | 3,26 | 0,1 | 43,6 | 121 | 102,5 | 48,9 | 0 | 78,7 | 26 | 74,5 | 4 | 42 | 7,5 |

### quanti_gruppi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_riunisce | 68,2 | 24 | 7,8 | 4,52 | 3 | 37,8 | 106,5 | 261 | 93,7 | 0 | 60,9 | 48 | 92,3 | 5 | 95 | 7 |
| metodico | uno | 65,4 | 34,6 | 0 | 3,05 | 4,5 | 61,7 | 114,5 | 261 | 91,5 | 0 | 65,4 | 41 | 79,2 | 5 | 99 | 6 |
| metodico | due | 54,6 | 33,6 | 11,7 | 3,14 | 2 | 50,4 | 109 | 261 | 91,9 | 0 | 45,9 | 47 | 87 | 5 | 77 | 7 |
| metodico | tre | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| diretto | non_riunisce | 41,1 | 58,8 | 0,1 | 4,81 | 0 | 31 | 110 | 261 | 50,3 | 0 | 77,2 | 29 | 75,6 | 5 | 73 | 8 |
| diretto | uno | 38,6 | 61,4 | 0,1 | 3,26 | 0,1 | 43,6 | 121 | 102,5 | 48,9 | 0 | 78,7 | 26 | 74,5 | 4 | 42 | 7,5 |
| diretto | due | 39,6 | 60,3 | 0,1 | 4,44 | 0 | 30,8 | 111 | 261 | 42,2 | 0 | 75 | 28 | 82,4 | 5 | 68 | 9 |
| diretto | tre | 41,2 | 58,8 | 0,1 | 4,78 | 0 | 31,1 | 113 | 261 | 50,3 | 0 | 77,2 | 29 | 75,6 | 5 | 73 | 8 |

### ritirarsi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | a_meta_delle_forze | 52,3 | 7,2 | 6,5 | 3,42 | 4,1 | 43,4 | 104 | 261 | 89,6 | 0 | 56,1 | 37 | 84,7 | 5 | 68 | 8 |
| metodico | a_tre_quarti | 50,2 | 3,6 | 2,3 | 3,21 | 0,6 | 48,7 | 124 | 261 | 93,9 | 0 | 61,2 | 35 | 77,1 | 5 | 74 | 8 |

### riordinare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | riordina | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | non_riordina | 55,8 | 31,7 | 12,5 | 3,9 | 5,2 | 36,9 | 102 | 261 | 93,7 | 0 | 49,4 | 48 | 83,1 | 5 | 73 | 8 |

### resa_in_battaglia

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | di_serie | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | mai | 66,4 | 25,1 | 8,5 | 3,13 | 5,5 | 62,2 | 115 | 261 | 90,3 | 0 | 53,3 | 40 | 96 | 5 | 93 | 8 |
| metodico | a_un_quarto_delle_perdite | 57,7 | 30,4 | 11,9 | 5,12 | 8,4 | 24,5 | 105 | 261 | 90,8 | 0 | 57,8 | 49 | 87,2 | 5 | 78 | 9 |
| diretto | di_serie | 38,6 | 61,4 | 0,1 | 3,26 | 0,1 | 43,6 | 121 | 102,5 | 48,9 | 0 | 78,7 | 26 | 74,5 | 4 | 42 | 7,5 |
| diretto | mai | 48,6 | 51,4 | 0 | 2,73 | 0 | 68,3 | 115,5 | 261 | 46,5 | 0 | 83,4 | 28 | 88 | 5 | 88 | 8 |
| diretto | a_un_quarto_delle_perdite | 22,5 | 77,4 | 0,1 | 4,17 | 0,1 | 17,7 | 76 | 133 | 43 | 0 | 61,8 | 25 | 47,2 | 2 | 4 | 8,5 |

### come_combattere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tattico | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | manovriero | 65,1 | 23,2 | 11,7 | 4,24 | 3,8 | 40,3 | 112 | 261 | 92,4 | 0 | 59,9 | 48 | 90,1 | 5 | 87 | 7 |

### secondo_fronte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 72 | 17 | 11 | 3,37 | 4,7 | 44,3 | 112 | 261 | 94,6 | 0 | 39,6 | 39 | 90,8 | 5 | 86 | 7 |
| metodico | insieme | 49,5 | 40,9 | 9,7 | 3,83 | 0,8 | 40,5 | 106 | 261 | 91,5 | 0 | 91,6 | 37 | 89,1 | 5 | 67 | 9 |
| metodico | dopo_comunque | 50 | 41,5 | 8,5 | 4,44 | 6,3 | 40,5 | 111 | 261 | 93,3 | 0 | 75,2 | 57 | 81,6 | 5 | 81 | 7 |
| metodico | dopo_se_alla_pari | 61,6 | 28,8 | 9,6 | 4,25 | 4,7 | 41,3 | 104 | 261 | 92,5 | 0 | 61,1 | 52 | 88 | 5 | 88 | 7 |
| metodico | dopo_se_in_forze | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | dopo_se_al_doppio | 65,7 | 24,2 | 10,1 | 3,99 | 4,4 | 42,6 | 110,5 | 261 | 93,7 | 0 | 58,4 | 49 | 91,3 | 5 | 86 | 7 |
| diretto | mai | 58,6 | 38,5 | 2,9 | 2,67 | 2,2 | 50,8 | 125 | 224,5 | 46,9 | 0 | 42,5 | 24 | 82,5 | 4,5 | 50 | 8 |
| diretto | insieme | 42,7 | 57,2 | 0,1 | 3,22 | 0,3 | 45 | 134 | 93 | 58,8 | 0 | 94,4 | 20 | 86,1 | 4 | 39 | 9 |
| diretto | dopo_comunque | 38,6 | 61,4 | 0,1 | 3,26 | 0,1 | 43,6 | 121 | 102,5 | 48,9 | 0 | 78,7 | 26 | 74,5 | 4 | 42 | 7,5 |
| diretto | dopo_se_alla_pari | 47,6 | 48,8 | 3,6 | 3,02 | 0,1 | 46 | 122,5 | 261 | 53,9 | 0 | 56 | 26 | 81,8 | 5 | 65 | 9 |
| diretto | dopo_se_in_forze | 49,2 | 47,2 | 3,6 | 2,94 | 0,1 | 46,1 | 119 | 261 | 52,8 | 0 | 52,7 | 26 | 81,6 | 5 | 64 | 9 |
| diretto | dopo_se_al_doppio | 50 | 46,4 | 3,6 | 2,84 | 0,2 | 47,1 | 125,5 | 261 | 52,7 | 0 | 51,8 | 26 | 80,5 | 5 | 62 | 9 |

### difesa_di_un_territorio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | con_tutto | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | con_la_riserva | 54,6 | 36,7 | 8,8 | 3,52 | 4,9 | 44,4 | 104 | 261 | 91,3 | 0 | 52,2 | 30 | 0,4 | 5 | 93 | 7 |
| metodico | non_difende | 54,6 | 36,7 | 8,8 | 3,52 | 4,9 | 44,4 | 104 | 261 | 91,3 | 0 | 52,2 | 30 | 0,4 | 5 | 93 | 7 |
| diretto | con_tutto | 38,6 | 61,4 | 0,1 | 3,26 | 0,1 | 43,6 | 121 | 102,5 | 48,9 | 0 | 78,7 | 26 | 74,5 | 4 | 42 | 7,5 |
| diretto | con_la_riserva | 33,1 | 66,8 | 0,1 | 3,51 | 0,1 | 40,8 | 106,5 | 261 | 52 | 0 | 79,6 | 26 | 1 | 5 | 72 | 9 |
| diretto | non_difende | 33,1 | 66,8 | 0,1 | 3,51 | 0,1 | 40,8 | 106,5 | 261 | 52 | 0 | 79,6 | 26 | 1 | 5 | 72 | 9 |

### chiamata_dalla_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| prudente | mai | 44,7 | 29,9 | 11,5 | 2,54 | 5 | 38,7 | 136 | 261 | 97,4 | 0 | 22,9 | 25 | 43,3 | 5 | 56 | 9 |
| prudente | subito | 44,1 | 30,4 | 11,4 | 2,38 | 7,4 | 38,4 | 127,5 | 261 | 97,7 | 0 | 12,9 | 25 | 14,3 | 5 | 63 | 9 |
| prudente | dopo_una_sconfitta | 42,7 | 25,2 | 8,7 | 2,84 | 5 | 30,4 | 128,5 | 234,5 | 95,8 | 0 | 20,1 | 25 | 28 | 4,5 | 50 | 8,5 |

### difficolta

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | facile | 71,8 | 20,5 | 7,8 | 3,58 | 0,8 | 42,6 | 110 | 225 | 94,6 | 0 | 34,7 | 29 | 94,3 | 5 | 99,3 | 6 |
| metodico | media | 65,1 | 25,2 | 9,8 | 4,1 | 4,5 | 43,2 | 109 | 261 | 93,7 | 0 | 59,7 | 49 | 91,2 | 5 | 91,7 | 7 |
| metodico | difficile | 55,1 | 36,9 | 8 | 4,27 | 5,1 | 36,2 | 95 | 269 | 93,2 | 0 | 65,7 | 52 | 82 | 4 | 49,3 | 8 |
| diretto | facile | 48 | 52 | 0 | 3,19 | 0,3 | 38,8 | 126 | 225 | 57,8 | 0 | 61,6 | 26 | 96,6 | 5 | 100 | 6 |
| diretto | media | 38 | 61,9 | 0 | 3,21 | 0,1 | 43,1 | 127 | 104 | 49,9 | 0 | 77,2 | 26 | 77,3 | 3 | 42 | 8 |
| diretto | difficile | 21,1 | 78,8 | 0,1 | 3,16 | 0 | 24 | 72 | 243,5 | 43,9 | 0 | 61,6 | 23 | 36,9 | 1 | 11,3 | 7 |
| manovriero | facile | 74,4 | 17,2 | 8,3 | 2,61 | 3,2 | 59,5 | 106 | 225 | 90,1 | 0 | 25,5 | 25 | 100 | 5 | 100 | 6 |
| manovriero | media | 71,6 | 19,9 | 8,5 | 3,27 | 3,9 | 64,8 | 106 | 261 | 91,7 | 0 | 61,1 | 42 | 96,6 | 5 | 99 | 7 |
| manovriero | difficile | 62,4 | 30,5 | 7,1 | 3,37 | 5 | 59 | 99 | 269 | 92 | 0 | 65,4 | 43 | 88,9 | 5 | 71 | 8 |
| principiante | facile | 67,1 | 31 | 1,9 | 5,01 | 2,6 | 21,2 | 112,5 | 225 | 57,1 | 0 | 26,2 | 32 | 75,2 | 5 | 89,3 | 7 |
| principiante | media | 49,2 | 47,6 | 3,2 | 5,38 | 2,1 | 17,8 | 81 | 178,5 | 48,9 | 0 | 40,9 | 37 | 64,8 | 3 | 39,7 | 8 |
| principiante | difficile | 33,1 | 64 | 3 | 5,2 | 3 | 12,3 | 50,5 | 263 | 39,7 | 0 | 38,4 | 34 | 49,8 | 0 | 5,7 | 5 |
| distratto | facile | 68,1 | 24,3 | 7,6 | 3,49 | 2,7 | 38,5 | 103 | 225 | 86,8 | 0 | 35,5 | 38 | 85,7 | 5 | 100 | 6 |
| distratto | media | 59,9 | 31,5 | 8,6 | 3,94 | 5,1 | 39,9 | 105 | 261 | 82 | 0 | 56,7 | 50 | 78,1 | 5 | 81 | 8 |
| distratto | difficile | 48,4 | 43,3 | 8,3 | 3,94 | 7 | 32,7 | 77 | 235 | 80,4 | 0 | 60,3 | 53 | 69,7 | 3 | 31,7 | 8 |

### guardia_in_difesa

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 67,1 | 23,7 | 9,2 | 4,26 | 4,1 | 42,2 | 102,5 | 261 | 93,2 | 0 | 62,6 | 48 | 94,7 | 5 | 88 | 7 |
| metodico | una | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | due | 65,1 | 24,6 | 10,3 | 4,15 | 4,1 | 42,7 | 109 | 261 | 93,8 | 0 | 60,6 | 49 | 88,8 | 5 | 89 | 7 |
| principiante | nessuna | 49,8 | 46,9 | 3,4 | 5,4 | 1,4 | 18,1 | 84,5 | 170 | 48,7 | 0 | 41,2 | 37 | 63,4 | 3 | 38 | 8 |
| principiante | una | 47,2 | 48,9 | 3,9 | 5,23 | 2 | 17,4 | 80,5 | 169 | 47,1 | 0 | 38,9 | 35 | 45,9 | 2,5 | 36 | 8 |
| principiante | due | 42,3 | 53,2 | 4,5 | 5,21 | 2,4 | 15,8 | 75,5 | 155,5 | 44,9 | 0 | 35,8 | 35 | 35,9 | 2 | 26 | 8 |

### con_le_reclute

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | apre | 64,2 | 25,4 | 10,4 | 4,09 | 3,6 | 42,2 | 108,5 | 261 | 93,9 | 0 | 59,1 | 50 | 90,8 | 5 | 88 | 7 |
| metodico | in_forze | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | attende | 66,2 | 21,4 | 12,3 | 3,93 | 11,3 | 43,7 | 105,5 | 261 | 93,2 | 0 | 58 | 49 | 91 | 5 | 90 | 7 |
| diretto | apre | 38,6 | 61,4 | 0,1 | 3,26 | 0,1 | 43,6 | 121 | 102,5 | 48,9 | 0 | 78,7 | 26 | 74,5 | 4 | 42 | 7,5 |
| diretto | in_forze | 41,2 | 54,8 | 4 | 3,18 | 15,9 | 41,4 | 113 | 121 | 49,1 | 0 | 67,4 | 29 | 75,6 | 3,5 | 45 | 7 |
| diretto | attende | 41,7 | 54,1 | 4,2 | 3,17 | 17,8 | 41,3 | 112,5 | 136,5 | 46,9 | 0 | 66,2 | 29 | 77,2 | 4 | 47 | 8 |

### senza_viveri

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | raccoglie | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | prosegue | 63,9 | 27,4 | 8,7 | 4,04 | 3,9 | 41 | 109 | 261 | 91,5 | 0 | 58,3 | 48 | 87,5 | 5 | 89 | 7 |
| attendista | raccoglie | 4,2 | 80,3 | 15,5 | 2,43 | 14,7 | 13,3 | 73,5 | 189,5 | 44,3 | 0 | 1,9 | 28 | 5,3 | 0 | 0 | – |
| attendista | prosegue | 3 | 80,3 | 16,7 | 2,52 | 14,8 | 12,5 | 72 | 203,5 | 44 | 0 | 1,1 | 29 | 9,1 | 0 | 0 | – |

### come_si_difende

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | va_al_campo | 64,8 | 25 | 10,3 | 4,08 | 4,5 | 42,4 | 109 | 261 | 93,7 | 0 | 59,8 | 50 | 90,6 | 5 | 88 | 7 |
| metodico | resta | 57,2 | 32,4 | 10,5 | 3,74 | 4 | 41,2 | 114,5 | 261 | 92,7 | 0 | 51,3 | 49 | 50,9 | 5 | 84 | 8 |
| principiante | va_al_campo | 48,5 | 47,8 | 3,8 | 5,29 | 3,2 | 18,1 | 87,5 | 179,5 | 44,9 | 0 | 41,8 | 37 | 57,7 | 3 | 41 | 8 |
| principiante | resta | 41,3 | 53,8 | 4,9 | 5 | 3,2 | 16,4 | 83,5 | 169 | 40,3 | 0 | 35,2 | 34 | 20,8 | 2 | 33 | 7 |

### scorte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_ne_compra | 65,1 | 25,2 | 9,8 | 4,1 | 4,5 | 43,2 | 109 | 261 | 93,7 | 0 | 59,7 | 49 | 91,2 | 5 | 91,7 | 7 |
| metodico | le_compra | 63,6 | 25,8 | 10,6 | 3,95 | 6,6 | 43 | 110,5 | 261 | 94 | 0 | 58,4 | 49 | 91,6 | 5 | 88 | 8 |
| attendista | non_ne_compra | 6,6 | 77,9 | 15,5 | 2,74 | 7,1 | 14,9 | 67,5 | 186 | 42,5 | 0 | 3,2 | 28 | 27,3 | 0 | 0 | – |
| attendista | le_compra | 4,4 | 80,8 | 14,8 | 2,47 | 15,4 | 13,3 | 74 | 190 | 44,7 | 0 | 2 | 28 | 18,3 | 0 | 0 | – |
| aggiratore | non_ne_compra | 54,5 | 39,3 | 6,2 | 3,88 | 0,5 | 40,2 | 118 | 261 | 89,3 | 0 | 94,4 | 32 | 93,5 | 5 | 75 | 8 |
| aggiratore | le_compra | 53,8 | 41 | 5,1 | 3,87 | 0,9 | 39,8 | 119 | 261 | 88,3 | 0 | 92,7 | 30 | 92,6 | 5 | 74 | 8 |
| prudente | non_ne_compra | 42,2 | 27,6 | 6,5 | 2,8 | 5 | 31,8 | 133 | 216 | 95,3 | 0 | 21,5 | 24 | 32,6 | 4 | 48,3 | 9 |
| prudente | le_compra | 43,3 | 24,8 | 9,1 | 2,81 | 5,7 | 30,9 | 130 | 261 | 96,4 | 0 | 20,6 | 25 | 32 | 5 | 54,7 | 8 |
| manovriero | non_ne_compra | 68,9 | 21,5 | 9,6 | 3,2 | 3,3 | 64 | 103 | 261 | 92,8 | 0 | 57,2 | 42 | 96,1 | 5 | 94 | 7 |
| manovriero | le_compra | 71,6 | 19,9 | 8,5 | 3,27 | 3,9 | 64,8 | 106 | 261 | 91,7 | 0 | 61,1 | 42 | 96,6 | 5 | 99 | 7 |
| principiante | non_ne_compra | 49,2 | 47,6 | 3,2 | 5,38 | 2,1 | 17,8 | 81 | 178,5 | 48,9 | 0 | 40,9 | 37 | 64,8 | 3 | 39,7 | 8 |
| principiante | le_compra | 52,8 | 44,4 | 2,7 | 5,47 | 2,2 | 19,7 | 85 | 202,5 | 49,4 | 0 | 43,7 | 37 | 67,6 | 4 | 47 | 8 |

### marcia_forzata

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 65,1 | 25 | 10 | 4,1 | 4,7 | 42,9 | 108,5 | 261 | 93,6 | 0 | 60,5 | 49 | 91,2 | 5 | 91 | 7 |
| metodico | per_riprendere | 65,1 | 24,9 | 10 | 4,1 | 4,7 | 42,9 | 108 | 261 | 93,5 | 0 | 60,7 | 49 | 91,2 | 5 | 91 | 7 |
| metodico | sempre | 60,4 | 29,7 | 9,8 | 3,96 | 5,9 | 38,4 | 109,5 | 261 | 92,4 | 0 | 53,1 | 42 | 91,6 | 5 | 78 | 8 |
| aggiratore | mai | 53,6 | 41,4 | 5 | 3,89 | 1 | 39,6 | 118 | 261 | 88 | 0 | 92,6 | 30 | 93,2 | 5 | 71 | 8 |
| aggiratore | per_riprendere | 53,6 | 41,3 | 5 | 3,89 | 1 | 39,6 | 118 | 261 | 88 | 0 | 92,5 | 30 | 93,2 | 5 | 71 | 8 |
| aggiratore | sempre | 52,2 | 36,1 | 11,6 | 3,62 | 1,5 | 37,7 | 115 | 261 | 90,8 | 0 | 92,9 | 30 | 97,7 | 5 | 52,5 | 9 |
| manovriero | mai | 71,6 | 19,8 | 8,6 | 3,27 | 3,4 | 64,9 | 107 | 261 | 92,2 | 0 | 61,6 | 42 | 96,4 | 5 | 99 | 7 |
| manovriero | per_riprendere | 71,6 | 19,8 | 8,6 | 3,27 | 3,4 | 64,9 | 107 | 261 | 92,2 | 0 | 61,6 | 42 | 96,4 | 5 | 99 | 7 |
| manovriero | sempre | 66,9 | 25,6 | 7,5 | 3,25 | 3,8 | 61,6 | 105 | 261 | 93,9 | 0 | 56,1 | 38 | 96,1 | 5 | 94,5 | 7 |
| principiante | mai | 48,3 | 48 | 3,7 | 5,33 | 2,4 | 17,7 | 83 | 170 | 47,3 | 0 | 40,1 | 37 | 63,1 | 3 | 37 | 8 |
| principiante | per_riprendere | 48,3 | 48 | 3,7 | 5,33 | 2,4 | 17,7 | 83 | 170 | 47,3 | 0 | 40,1 | 37 | 63,1 | 3 | 37 | 8 |
| principiante | sempre | 44,1 | 52,6 | 3,3 | 5,33 | 1,9 | 15,3 | 70 | 176 | 45,8 | 0 | 37,4 | 33 | 61,5 | 2 | 28 | 8 |

### acquisizioni

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 65 | 25 | 10 | 4,08 | 7,6 | 43,6 | 102 | 261 | 94,3 | 0 | 55,2 | 49 | 83,2 | 5 | 90,5 | 7 |
| metodico | tutte | 64,2 | 26,2 | 9,6 | 4,04 | 4,6 | 42,5 | 116 | 261 | 94,2 | 0 | 58,6 | 49 | 89,9 | 5 | 92,5 | 7 |
| metodico | tre | 65,1 | 25 | 10 | 4,1 | 4,7 | 42,9 | 108,5 | 261 | 93,6 | 0 | 60,5 | 49 | 91,2 | 5 | 91 | 7 |
| metodico | stazioni_e_staffette | 66,3 | 24,4 | 9,3 | 4,15 | 5 | 43 | 102 | 261 | 94,1 | 0 | 60,4 | 49 | 90,1 | 5 | 92,5 | 7 |
| metodico | corpo_permanente | 64,9 | 23,7 | 11,4 | 4,05 | 7,5 | 44,2 | 111 | 261 | 94,7 | 0 | 57,4 | 50 | 83,2 | 5 | 92,5 | 7 |
| metodico | ferro_ordinario | 64,4 | 25,2 | 10,4 | 4,13 | 5 | 42,4 | 106,5 | 261 | 94,6 | 0 | 56,8 | 49 | 81,7 | 5 | 90,5 | 7 |
| metodico | carico_animale | 64,8 | 25,6 | 9,6 | 4,14 | 5,3 | 43,2 | 108 | 261 | 93,5 | 0 | 59,4 | 49 | 81,3 | 5 | 92 | 7 |
| metodico | cavalleria_montata | 65,7 | 23,8 | 10,5 | 4,18 | 5 | 43,8 | 109,5 | 261 | 94,2 | 0 | 60,1 | 50 | 81,4 | 5 | 92 | 6,5 |
| principiante | nessuna | 48,3 | 48 | 3,7 | 5,33 | 2,4 | 17,7 | 83 | 170 | 47,3 | 0 | 40,1 | 37 | 63,1 | 3 | 37 | 8 |
| principiante | tutte | 50,3 | 46,3 | 3,4 | 5,47 | 2,1 | 18,4 | 78 | 178,5 | 46,6 | 0 | 43,5 | 37 | 75,2 | 3 | 32,5 | 8 |
| principiante | tre | 51 | 45,1 | 4 | 5,46 | 2 | 18,7 | 81,5 | 181,5 | 47,2 | 0 | 43,6 | 38 | 75,7 | 3 | 36,5 | 9 |
| principiante | stazioni_e_staffette | 50,9 | 45,7 | 3,4 | 5,47 | 1,9 | 18,6 | 78 | 178,5 | 46,2 | 0 | 44,6 | 38 | 74,6 | 3 | 35 | 8 |
| principiante | corpo_permanente | 47,8 | 48,4 | 3,8 | 5,34 | 2,4 | 17,5 | 81 | 170 | 47 | 0 | 39,9 | 37 | 62,6 | 3 | 36 | 8 |
| principiante | ferro_ordinario | 48,4 | 47,9 | 3,7 | 5,34 | 2,3 | 17,7 | 82 | 170 | 47,1 | 0 | 40,2 | 37 | 63 | 3 | 37 | 8 |
| principiante | carico_animale | 49,6 | 46,9 | 3,6 | 5,34 | 2,4 | 18,7 | 83,5 | 165,5 | 47 | 0 | 41,6 | 37 | 66,7 | 3 | 33,5 | 8 |
| principiante | cavalleria_montata | 48,4 | 47,9 | 3,7 | 5,34 | 2,3 | 17,7 | 82 | 170 | 47,1 | 0 | 40,2 | 37 | 63 | 3 | 37 | 8 |

### rinforzare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 64,6 | 24,8 | 10,6 | 4,04 | 5,8 | 42,4 | 109 | 261 | 93,9 | 0 | 58,5 | 49 | 91,8 | 5 | 89,7 | 7 |
| metodico | chi_resta | 64,8 | 24,9 | 10,2 | 4,06 | 5,7 | 42,8 | 109 | 261 | 93,8 | 0 | 59 | 49 | 91,7 | 5 | 90 | 7 |
| principiante | mai | 48,5 | 48,6 | 3 | 5,37 | 2,1 | 17,8 | 81 | 179,5 | 48,2 | 0 | 40,5 | 36 | 62,4 | 3 | 38 | 8 |
| principiante | chi_resta | 48,5 | 48,7 | 2,9 | 5,38 | 2 | 18 | 82 | 174 | 48,7 | 0 | 40,9 | 36 | 62,9 | 3 | 36,2 | 8 |
| difende_fermo | mai | 59,8 | 29,3 | 10,9 | 3,84 | 5,9 | 42,9 | 111 | 261 | 94,3 | 0 | 52,2 | 48 | 75,4 | 5 | 85,8 | 8 |
| difende_fermo | chi_resta | 60,2 | 28,6 | 11,2 | 3,82 | 5,9 | 43,3 | 111 | 261 | 94,4 | 0 | 52,4 | 48 | 78 | 5 | 86,2 | 8 |

### fortificare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 64,8 | 24,9 | 10,2 | 4,06 | 5,7 | 42,8 | 109 | 261 | 93,8 | 0 | 59 | 49 | 91,7 | 5 | 90 | 7 |
| metodico | una_per_inverno | 64,7 | 26 | 9,3 | 4,07 | 5,8 | 42,8 | 109 | 261 | 93,8 | 0 | 60 | 47 | 95,9 | 5 | 87,3 | 7 |
| prudente | mai | 43,1 | 26,1 | 8,8 | 2,81 | 5,7 | 31 | 129 | 261 | 96,4 | 0 | 21,1 | 25 | 29,7 | 5 | 50,8 | 8 |
| prudente | una_per_inverno | 43,5 | 25,2 | 8,6 | 3 | 4,2 | 31,6 | 128 | 191 | 96,1 | 0 | 22,4 | 24 | 36,3 | 4 | 44,3 | 9 |
| difende_fermo | mai | 57,6 | 31 | 11,3 | 3,66 | 5,3 | 41,5 | 112 | 261 | 93,6 | 0 | 51,5 | 48 | 58,8 | 5 | 85,5 | 8 |
| difende_fermo | una_per_inverno | 60,2 | 28,6 | 11,2 | 3,82 | 5,9 | 43,3 | 111 | 261 | 94,4 | 0 | 52,4 | 48 | 78 | 5 | 86,2 | 8 |

### presidiare_la_fortezza

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| difende_fermo | la_sola_guarnigione | 58,6 | 31,7 | 9,8 | 4,23 | 4 | 42,3 | 111 | 261 | 94,3 | 0 | 56 | 51 | 61,2 | 5 | 85 | 8 |
| difende_fermo | un_gruppo_dentro | 59,9 | 29,8 | 10,3 | 3,89 | 4,7 | 42,5 | 112,5 | 261 | 94,7 | 0 | 51,9 | 47 | 76,9 | 5 | 87 | 8 |

### assediare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | assalta | 63,9 | 26,6 | 9,6 | 4,16 | 4,2 | 42,3 | 113 | 261 | 93,8 | 0 | 59,8 | 47 | 90,8 | 5 | 86 | 7 |
| metodico | blocca | 65,1 | 25 | 10 | 4,1 | 4,7 | 42,9 | 108,5 | 261 | 93,6 | 0 | 60,5 | 49 | 91,2 | 5 | 91 | 7 |
| manovriero | assalta | 71,5 | 20 | 8,5 | 3,36 | 3,4 | 64,1 | 107 | 261 | 92,2 | 0 | 62 | 41 | 96,1 | 5 | 99 | 7 |
| manovriero | blocca | 71,6 | 19,8 | 8,6 | 3,27 | 3,4 | 64,9 | 107 | 261 | 92,2 | 0 | 61,6 | 42 | 96,4 | 5 | 99 | 7 |
| principiante | assalta | 48,3 | 48 | 3,7 | 5,33 | 2,4 | 17,7 | 83 | 170 | 47,3 | 0 | 40,1 | 37 | 63,1 | 3 | 37 | 8 |
| principiante | blocca | 49,8 | 46,6 | 3,6 | 5,25 | 2,7 | 18,1 | 88 | 172,5 | 47,4 | 0 | 41,7 | 38 | 64,1 | 3 | 39 | 9 |

### partita_lunga

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | media | 67 | 20,5 | 12,5 | 4,45 | 3,6 | 47,3 | 239,5 | 0 | 95,8 | 0 | 65,2 | 53 | 90,6 | 10 | 100 | 8 |
| metodico | facile | 70,2 | 19,6 | 10,2 | 3,85 | 2,2 | 43,5 | 225 | 0 | 97 | 0 | 39,4 | 34 | 94,1 | 10 | 100 | 6 |
| prudente | media | 40,7 | 30,8 | 9,8 | 2,76 | 13,1 | 36,6 | 361 | 0 | 97,8 | 0,1 | 22,8 | 25 | 35,7 | 10 | 92 | 10 |
| prudente | facile | 50,9 | 30,8 | 8,7 | 2,3 | 22,4 | 38,9 | 339 | 0 | 98,6 | 0 | 6,6 | 26 | 45 | 10 | 97 | 8 |
| manovriero | media | 70 | 18,9 | 11,1 | 3,53 | 2,4 | 67,4 | 203 | 0 | 95,8 | 0 | 63,2 | 45 | 93,9 | 10 | 100 | 7 |
| manovriero | facile | 72,6 | 14,1 | 13,2 | 2,88 | 1,7 | 61,1 | 195 | 0 | 94,9 | 0 | 31,3 | 30 | 97,1 | 10 | 100 | 6 |
| principiante | media | 42,4 | 50,2 | 7,4 | 6,22 | 2,7 | 15,6 | 140,5 | 238 | 41,6 | 0 | 38,5 | 39 | 62,2 | 7,5 | 72 | 10 |
| principiante | facile | 68,6 | 23,6 | 7,8 | 5,61 | 2,2 | 23,2 | 311,5 | 0 | 64,5 | 0 | 29,1 | 33 | 80,9 | 10 | 100 | 7,5 |
| difende_fermo | media | 58,6 | 27,1 | 14,3 | 4,46 | 3,9 | 47,7 | 203 | 0 | 95,8 | 0 | 54,6 | 50 | 63,6 | 10 | 100 | 8 |
| difende_fermo | facile | 68,3 | 20 | 11,6 | 3,85 | 0,5 | 42 | 214 | 0 | 97,4 | 0 | 37,3 | 33 | 70,5 | 10 | 100 | 6 |

### passaggio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | rinvia | 67,3 | 20,2 | 12,5 | 4,42 | 3,6 | 47,6 | 233,5 | 0 | 95,9 | 0 | 65,6 | 52 | 90,9 | 10 | 100 | 7,5 |
| metodico | passa | 69,8 | 18,8 | 11,5 | 4,26 | 4,1 | 50,8 | 275 | 0 | 95,3 | 0 | 66,6 | 51 | 93,1 | 10 | 100 | 8 |
| metodico | passa_e_si_ferma | 69 | 20,8 | 10,2 | 4,49 | 3,9 | 46,1 | 214 | 0 | 95,6 | 0 | 66,3 | 53,5 | 90,5 | 10 | 100 | 8 |
| principiante | rinvia | 44,4 | 49 | 6,6 | 6,24 | 2,8 | 16,4 | 135,5 | 199,5 | 44,6 | 0 | 40,5 | 39 | 73,9 | 8 | 68 | 10 |
| principiante | passa | 45,1 | 47,4 | 7,5 | 6,19 | 2,9 | 16,7 | 164 | 144,5 | 45,4 | 0 | 40,3 | 39 | 74 | 8 | 68,5 | 10 |
| principiante | passa_e_si_ferma | 44,4 | 49 | 6,6 | 6,24 | 2,8 | 16,4 | 135,5 | 199,5 | 44,6 | 0 | 40,5 | 39 | 73,9 | 8 | 68 | 10 |
| difende_fermo | rinvia | 59,1 | 27,2 | 13,7 | 4,46 | 4,3 | 47,7 | 199 | 0 | 95,7 | 0 | 56 | 51 | 65,8 | 10 | 99,5 | 8 |
| difende_fermo | passa | 63 | 26,7 | 10,3 | 4,42 | 4,2 | 52 | 271 | 0 | 94,1 | 0 | 59 | 50 | 70,4 | 10 | 99,5 | 8 |
| difende_fermo | passa_e_si_ferma | 60,7 | 27,8 | 11,5 | 4,51 | 3,8 | 47,7 | 213,5 | 0 | 95,6 | 0 | 57,9 | 51 | 67,7 | 10 | 100 | 8 |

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

