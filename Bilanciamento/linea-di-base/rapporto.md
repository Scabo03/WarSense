# Rapporto di bilanciamento

Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). Codice al commit `d4d2be2`, valori 0.26.0, modalità a sciami. Piano: 12 profili per 1000 semi per 10 anni nel tronco, 33 bivi; 67000 corse in tutto. Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.

Una «campagna» è un fronte dell'anno che si è combattuto: quelli che il giocatore apre e quelli in cui difende un territorio preso. Le percentuali delle campagne sono sul loro numero; quelle delle battaglie sulle battaglie concluse. «Decise» sono le campagne finite per presa, per annientamento o perché l'avversario ha ritirato un contrattacco battuto; «richiamo» è la ritirata del giocatore. Le giornate di una campagna vanno da quella con cui il fronte si apre a quella in cui si conclude. Le forze sono in atomi delle formazioni armate, le unità sono le formazioni armate.

## Come finiscono le campagne, per profilo

| profilo | campagne | vinte % | perse % | inverno % | richiamo % | vinte per presa % | perse per presa % | giornate (mediana) | giornate delle decise | ferme |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 12207 | 65,8 | 23,9 | 10,3 | 0 | 35,6 | 6,5 | 23 | 22 | 0 |
| diretto | 17155 | 42,7 | 57,3 | 0 | 0 | 23,6 | 16,4 | 14 | 14 | 0 |
| attendista | 14579 | 8,3 | 87,6 | 4,1 | 0 | 0 | 52 | 25 | 24 | 0 |
| difensore | 10000 | 0 | 2 | 98 | 0 | 0 | 2 | 90 | 20 | 0 |
| aggiratore | 16244 | 54,4 | 42 | 3,6 | 0 | 27 | 5,7 | 17 | 16 | 0 |
| prudente | 12313 | 47,2 | 27,7 | 4,6 | 20,5 | 20,9 | 21,6 | 20 | 19 | 0 |
| manovriero | 10762 | 69,2 | 22,4 | 8,4 | 0 | 40,8 | 5,4 | 20 | 19 | 0 |
| principiante | 13328 | 49,5 | 48,7 | 1,8 | 0 | 21,8 | 28,4 | 24 | 24 | 0 |
| distratto | 12765 | 61,1 | 31,2 | 7,6 | 0 | 33,1 | 14,1 | 24 | 23 | 0 |
| difende_fermo | 12358 | 63,3 | 27,4 | 9,3 | 0 | 31,2 | 11,3 | 24 | 23 | 0 |
| ordini_per_dodici_giornate | 14106 | 7,9 | 38 | 54,2 | 0 | 0,1 | 37,9 | 64 | 24 | 0 |
| specchio | 11302 | 20,3 | 0 | 79,7 | 0 | 8,7 | 0 | 90 | 15 | 0 |

## Il mondo, per profilo

I fronti dell'anno sono quelli che il giocatore apre e quelli che l'avversario apre contro un territorio preso (il contrattacco). Le giornate di guerra sono le giornate dell'anno in cui almeno un fronte era aperto. Una corsa finisce quando il regno avversario è vinto: l'ultimo anno di una corsa è l'ultimo giocato.

| profilo | fronti per anno | anni con due fronti % | giornate di guerra (mediana) | fronti aperti dal giocatore | territorio preso % | presi senza difesa | contrattacchi ogni 100 anni | respinti % | senza difensori % | rapporto di forze nel contrattacco | chiamate ogni 100 fronti | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto (mediana) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1,64 | 56,7 | 47 | 8960 | 56,4 | 0 | 43,4 | 91,7 | 0 | 1,31 | 83,6 | 5 | 92,6 | 7 |
| diretto | 1,96 | 80 | 27 | 13937 | 33,1 | 0 | 36,4 | 83,9 | 0 | 1,52 | 43,3 | 5 | 58,4 | 8 |
| attendista | 1,46 | 45,8 | 43 | 9953 | 9,1 | 0 | 5,1 | 37,7 | 0 | 1,65 | 66,9 | 0 | 0 | – |
| difensore | 1 | 0 | 90 | 10000 | 0 | 0 | 0 | – | – | – | 0 | 0 | 0 | – |
| aggiratore | 1,92 | 91,9 | 28 | 12028 | 40,7 | 0 | 46 | 93,4 | 0 | 1,32 | 76,9 | 5 | 81,2 | 8 |
| prudente | 1,35 | 34,9 | 23 | 9125 | 51,4 | 0 | 21,8 | 41,7 | 19,7 | 0,12 | 46,7 | 5 | 51,5 | 8 |
| manovriero | 1,57 | 52,2 | 39 | 8145 | 60,8 | 0 | 37,9 | 95,3 | 0 | 1,35 | 79,3 | 5 | 97,2 | 7 |
| principiante | 1,47 | 47,3 | 36 | 9030 | 44,3 | 0 | 39,1 | 63,4 | 0 | 1,63 | 84,8 | 3 | 40,8 | 8 |
| distratto | 1,6 | 55,3 | 49 | 9381 | 55,2 | 0 | 41,4 | 77,8 | 0 | 1,21 | 80,7 | 5 | 84,5 | 8 |
| difende_fermo | 1,59 | 52,4 | 44 | 9273 | 58,7 | 0 | 39,1 | 77,5 | 0 | 1,39 | 78,5 | 5 | 92,5 | 8 |
| ordini_per_dodici_giornate | 1,41 | 41,1 | 90 | 9996 | 3,7 | 0 | 0,4 | 5 | 0 | 1,77 | 132,3 | 0 | 0 | – |
| specchio | 1,13 | 13 | 90 | 10000 | 9,9 | 0 | 3,7 | 100 | 0 | 2,095 | 40,5 | 1 | 0 | – |

## Le battaglie, per profilo

| profilo | battaglie per anno | anni senza battaglie % | vinte % | cercate dal giocatore % | cercate dall'avversario % | senza un colpo | senza un colpo % | non concluse | chiuse per stallo | giri (mediana) | perdite proprie | perdite avversarie |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 3,92 | 2,5 | 43,9 | 71,9 | 18,7 | 1088 | 3,7 | 0 | 0 | 11 | 9,38 | 10,11 |
| diretto | 3,23 | 0,3 | 47,2 | 89,3 | 7,1 | 560 | 2 | 0 | 0 | 12 | 10,86 | 11,36 |
| attendista | 2,69 | 9,1 | 19,5 | 1,5 | 89,9 | 58 | 0,2 | 0 | 0 | 10 | 10,37 | 8,62 |
| difensore | 1,1 | 8 | 98,2 | 0 | 100 | 0 | 0 | 0 | 0 | 14 | 11,71 | 16,89 |
| aggiratore | 3,8 | 0,5 | 40,6 | 86,3 | 5,5 | 1583 | 4,9 | 0 | 0 | 11 | 9,41 | 9,84 |
| prudente | 2,88 | 3,4 | 34,4 | 83,2 | 12,3 | 863 | 3,3 | 0 | 0 | 11 | 9,57 | 9,09 |
| manovriero | 3,08 | 2 | 62,2 | 72,4 | 17,2 | 638 | 3 | 0 | 0 | 13 | 11,51 | 12,54 |
| principiante | 5,19 | 2,2 | 20,1 | 74,9 | 19,8 | 1070 | 2,3 | 0 | 0 | 9 | 7,37 | 6,44 |
| distratto | 3,86 | 4,9 | 41,2 | 68,9 | 22,5 | 1105 | 3,6 | 0 | 0 | 11 | 9,04 | 9,69 |
| difende_fermo | 3,85 | 2,3 | 43,9 | 61,8 | 31,3 | 443 | 1,5 | 0 | 0 | 11 | 9,29 | 10,39 |
| ordini_per_dodici_giornate | 2,26 | 6,5 | 16,7 | 2,3 | 75,2 | 47 | 0,2 | 0 | 0 | 10 | 10,37 | 8,57 |
| specchio | 1,06 | 37,5 | 62 | 35,8 | 15,5 | 226 | 2,1 | 0 | 0 | 11 | 9,63 | 11,56 |

## I quartieri generali, per profilo

| profilo | aperture col QG avversario scoperto | prese senza battaglia | occupazioni del proprio QG ogni 100 campagne | di cui respinte % | giornate col proprio QG scoperto | giornate accanto al QG avversario | attese | attese % delle campagne | attese senza battaglia % | attese finite con l'inverno % | giornate fronte a fronte |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 0 | 37 | 7,8 | 4,6 | 14,69 | 2,34 | 5 | 0 | 60 | 100 | 5,91 |
| diretto | 0 | 2 | 17,1 | 0 | 14,02 | 1,31 | 0 | 0 | – | – | 2,76 |
| attendista | 0 | 0 | 52,6 | 0 | 27,45 | 16,41 | 2263 | 15,5 | 1 | 15 | 15,55 |
| difensore | 0 | 0 | 2 | 0 | 0 | 0 | 0 | 0 | – | – | 1,96 |
| aggiratore | 0 | 20 | 7,5 | 3,5 | 17,15 | 1,68 | 0 | 0 | – | – | 3,79 |
| prudente | 0 | 2 | 22,8 | 2,7 | 16,79 | 2,47 | 0 | 0 | – | – | 4,31 |
| manovriero | 0 | 7 | 6,1 | 2,4 | 10,71 | 1,77 | 4 | 0 | 100 | 100 | 4,89 |
| principiante | 0 | 61 | 31,3 | 0 | 23,05 | 4,24 | 0 | 0 | – | – | 7,5 |
| distratto | 0 | 55 | 16,3 | 2,2 | 14,39 | 2,69 | 9 | 0,1 | 22,2 | 33,3 | 6,01 |
| difende_fermo | 0 | 33 | 13,3 | 12 | 13,48 | 1,97 | 6 | 0 | 50 | 100 | 5,75 |
| ordini_per_dodici_giornate | 0 | 2 | 37,9 | 0 | 42,94 | 17,18 | 1592 | 11,3 | 42,9 | 95,2 | 25,48 |
| specchio | 0 | 0 | 0 | – | 0,13 | 0,42 | 0 | 0 | – | – | 8,79 |

Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale avversario, senza entrarvi, per almeno 30 chiusure di giornata. È «senza battaglia» se finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.

## Lo stratega avversario, per profilo

Che cosa decide chi presidia il quartier generale avversario in ogni giornata in cui un gruppo armato del giocatore gli sta accanto, in per cento di quelle giornate; quante marce avversarie disfano la precedente, e quante sono il secondo ritorno dello stesso gruppo in dodici giornate (l'andirivieni); e i contrattacchi in cui chi difende ha vinto almeno una battaglia: quanti restano aperti fino all'inverno, e quante giornate passano dall'ultima battaglia alla conclusione.

| profilo | giornate d'assedio | altre minacce % | casella sbarrata % | esce % | nessun presidio % | nessuno in vista % | presidio senza provviste % | troppo lontano % | tutti sazi % | marce avversarie | disfano la precedente % | andirivieni % | difese con una battaglia vinta | aperte fino all'inverno % | giornate dopo l'ultima battaglia |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 32934 | 0,2 | 0,2 | 3,2 | 5,4 | 0,5 | 0,5 | 0 | 89,9 | 87807 | 6,2 | 0 | 2903 | 0 | 1,36 |
| diretto | 27494 | 0 | 0,3 | 2,4 | 1,7 | 0 | 0,5 | 0 | 95,2 | 77186 | 3 | 0 | 2535 | 0 | 1,07 |
| attendista | 219814 | 0,1 | 0,5 | 10 | 14,7 | 0 | 0 | 0 | 74,8 | 165659 | 6,7 | 0,5 | 165 | 0 | 2,31 |
| difensore | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 126690 | 2,5 | 0 | 0 | – | – |
| aggiratore | 33363 | 0 | 0 | 1 | 2,2 | 0 | 0,2 | 0 | 96,6 | 79823 | 5,5 | 0 | 3527 | 0 | 1,4 |
| prudente | 38700 | 0 | 0,8 | 5,5 | 3,6 | 0 | 2 | 0 | 88,2 | 81053 | 3,9 | 0 | 823 | 0 | 1,22 |
| manovriero | 18724 | 0,3 | 0 | 0,7 | 3,1 | 0,8 | 0,1 | 0 | 95,1 | 65971 | 5,3 | 0 | 2503 | 0 | 1,31 |
| principiante | 67366 | 1,4 | 2,5 | 12,9 | 4,3 | 0 | 7,6 | 0 | 71,3 | 118643 | 3 | 0 | 2111 | 0 | 1,43 |
| distratto | 38169 | 0,3 | 0,4 | 4,3 | 3,9 | 0,5 | 0,7 | 0 | 89,9 | 110044 | 5,4 | 0 | 2505 | 0 | 1,37 |
| difende_fermo | 28083 | 0,3 | 0,2 | 3,3 | 3,2 | 0,5 | 0,5 | 0 | 92,1 | 98017 | 5,8 | 0 | 2088 | 0 | 1,12 |
| ordini_per_dodici_giornate | 228838 | 28,4 | 1,1 | 8,7 | 8,9 | 0 | 0 | 0,1 | 52,8 | 167091 | 8,2 | 0,3 | 0 | – | – |
| specchio | 4653 | 0 | 0,5 | 1,1 | 3,3 | 0 | 0 | 0 | 95,1 | 272157 | 10,4 | 0 | 367 | 0 | 1,45 |

## I due regni dopo l'ultimo anno, per profilo

| profilo | forze proprie al primo anno | dopo l'ultimo | unità | forze avversarie al primo anno | dopo l'ultimo | unità | rapporto di forze sul fronte | reclutato per anno | anni con scioglimenti % | sciolto per anno | anni con scioglimenti avversari % | sciolto per anno (avversario) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 | 111 | 8 | 186 | 261 | 8 | 0,7 | 37,6 | 0 | 0 | 0,4 | 0,08 |
| diretto | 68 | 122 | 7 | 186 | 261 | 8 | 0,46 | 38,01 | 0 | 0 | 0 | 0 |
| attendista | 68 | 57 | 12 | 186 | 179,5 | 9 | 0,45 | 24,69 | 0 | 0 | 0 | 0 |
| difensore | 68 | 136 | 3 | 186 | 165 | 7 | 2,025 | 20,36 | 0 | 0 | 0 | 0 |
| aggiratore | 68 | 116 | 9 | 186 | 261 | 8 | 0,68 | 36,75 | 0 | 0 | 0,2 | 0,03 |
| prudente | 68 | 131 | 6 | 186 | 261 | 8 | 1,11 | 31,41 | 0 | 0 | 0,5 | 0,06 |
| manovriero | 68 | 103 | 7 | 186 | 261 | 8 | 0,71 | 37,63 | 0 | 0 | 0,5 | 0,09 |
| principiante | 68 | 78 | 5 | 186 | 186 | 8 | 0,88 | 35,31 | 0 | 0 | 0 | 0 |
| distratto | 68 | 99 | 8 | 186 | 261 | 8 | 0,69 | 34,02 | 0 | 0 | 0,2 | 0,02 |
| difende_fermo | 68 | 111 | 8 | 186 | 261 | 8 | 0,74 | 35,96 | 0 | 0 | 0,1 | 0 |
| ordini_per_dodici_giornate | 68 | 82 | 6 | 186 | 186 | 8 | 1,1 | 21,62 | 0 | 0 | 0 | 0 |
| specchio | 68 | 160 | 6 | 186 | 193 | 6 | 1,41 | 17,68 | 0 | 0 | 0,1 | 0,01 |

Il rapporto di forze sul fronte è la mediana, sui fronti che il giocatore apre, degli atomi armati che vi manda — alla partenza e con le chiamate — divisi per quelli che il regno avversario vi ha e vi fa accorrere.

## La crescita delle forze, anno per anno

Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 / 186 | 41 / 129 | 49 / 122 | 56 / 109 | 65 / 99 | 74 / 87 | 83 / 79 | 91 / 70 | 93 / 65 | 92,5 / 60,5 |
| diretto | 68 / 186 | 34 / 136 | 35 / 127 | 43 / 124 | 53 / 110 | 62 / 95 | 75 / 90 | 93 / 85 | 110 / 83 | 132 / 81,5 |
| attendista | 68 / 186 | 29 / 159 | 36 / 161 | 39 / 163 | 41 / 167 | 44 / 170 | 49 / 173 | 50 / 171 | 52 / 173 | 56 / 175 |
| difensore | 68 / 186 | 82 / 198 | 80 / 170 | 91 / 176 | 98 / 176 | 105 / 171 | 113 / 172 | 120 / 165 | 129 / 165 | 129 / 166 |
| aggiratore | 68 / 186 | 43 / 150 | 43 / 147 | 54 / 131 | 60 / 127 | 69 / 118 | 82 / 106 | 91 / 93 | 99,5 / 84,5 | 108 / 73 |
| prudente | 68 / 186 | 56 / 158 | 63 / 160 | 76 / 158 | 86 / 147 | 92 / 139 | 101 / 136 | 105 / 128,5 | 108 / 139 | 114 / 151 |
| manovriero | 68 / 186 | 35 / 131 | 50 / 128 | 61 / 111 | 67 / 99 | 74 / 73 | 80 / 62 | 85 / 54 | 88 / 60 | 94,5 / 62,5 |
| principiante | 68 / 186 | 68 / 160 | 61 / 138 | 56 / 133 | 58 / 129,5 | 59 / 126 | 61 / 125 | 60 / 124 | 63 / 127 | 61 / 131 |
| distratto | 68 / 186 | 37 / 134 | 46 / 128 | 50 / 119 | 56 / 110 | 65 / 100 | 73 / 91 | 78,5 / 82 | 79 / 76 | 83 / 72 |
| difende_fermo | 68 / 186 | 37,5 / 129 | 41 / 126 | 49 / 115 | 62 / 106 | 73 / 92,5 | 78 / 72 | 87 / 63 | 87 / 56 | 94 / 55 |
| ordini_per_dodici_giornate | 68 / 186 | 66 / 187 | 74 / 187 | 76 / 177 | 74,5 / 174 | 73 / 176 | 74 / 177 | 77 / 179 | 78,5 / 180 | 81 / 183 |
| specchio | 68 / 186 | 61 / 172 | 74 / 180 | 85 / 178 | 92 / 184 | 99 / 184 | 112 / 187 | 123 / 190 | 134 / 188,5 | 147 / 191 |

Campagne vinte e perse, per cento, anno per anno.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 58,7 / 32,7 | 59 / 33,6 | 63,9 / 24,5 | 63,7 / 24,7 | 65,7 / 21,3 | 69,1 / 19,2 | 75 / 15,2 | 76,8 / 12,8 | 78,4 / 12,8 | 79,2 / 13,3 |
| diretto | 39,2 / 60,8 | 11,1 / 88,9 | 26,5 / 73,5 | 41,9 / 58,1 | 50,2 / 49,8 | 53,6 / 46,4 | 53,4 / 46,6 | 54 / 46 | 55,9 / 44,1 | 56,9 / 43 |
| attendista | 23,2 / 72,9 | 6,9 / 91,9 | 7,8 / 89,9 | 7,8 / 86,8 | 5,9 / 86,6 | 2,9 / 93,9 | 5,6 / 88,4 | 10,7 / 86,7 | 7,5 / 88,9 | 9,7 / 86,5 |
| difensore | 0 / 20 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| aggiratore | 30,9 / 69,2 | 33,7 / 59,2 | 51,4 / 46,2 | 50 / 43,8 | 48,5 / 44,4 | 66,6 / 29,6 | 72,4 / 25,1 | 71,7 / 26,8 | 76,3 / 22,4 | 78,4 / 20,9 |
| prudente | 44,2 / 1,4 | 46,6 / 20,6 | 45,1 / 40,4 | 48,9 / 25,5 | 48,8 / 30,9 | 47,2 / 27,3 | 49,9 / 25,7 | 46,4 / 31,2 | 50,4 / 31 | 43,2 / 37,8 |
| manovriero | 55,6 / 38,2 | 63,3 / 30,7 | 66,5 / 29,9 | 71,6 / 20 | 75,2 / 15,3 | 74,5 / 11,7 | 79,1 / 8,5 | 81,4 / 8,4 | 85,3 / 6,8 | 80,2 / 3,3 |
| principiante | 88,7 / 11,3 | 63,1 / 36,9 | 46,7 / 50,8 | 42,1 / 54,9 | 42,8 / 54,7 | 42,4 / 55,4 | 42 / 56,1 | 46 / 52,3 | 46,2 / 52,5 | 45,9 / 52 |
| distratto | 56 / 34,6 | 53,2 / 40,5 | 57,6 / 35,1 | 54,9 / 38 | 58,9 / 34,2 | 65,9 / 26,6 | 70,9 / 22 | 72,9 / 19,8 | 70,9 / 20,1 | 72,1 / 20,7 |
| difende_fermo | 58,7 / 32,7 | 39,3 / 54,5 | 61,6 / 31,7 | 60,4 / 28,5 | 66,6 / 22,6 | 68,3 / 19,7 | 74,2 / 16,6 | 76,7 / 14 | 75,3 / 13,9 | 82,9 / 9,3 |
| ordini_per_dodici_giornate | 0 / 24,6 | 0 / 16 | 11 / 45,5 | 10,5 / 38,2 | 12,3 / 32,9 | 10,2 / 37,2 | 8,3 / 40,8 | 8,2 / 43,8 | 6,8 / 43,5 | 5,9 / 44,6 |
| specchio | 9,5 / 0 | 8,7 / 0 | 21 / 0 | 24,6 / 0 | 25 / 0 | 25,6 / 0 | 34,4 / 0 | 28,4 / 0 | 13,3 / 0 | 7,3 / 0 |

## I fronti

### capitale

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 1752 | 52,9 | 31,8 | 15,4 | 36 | 3,94 | 0,6 | 41,1 | 0,83 |
| diretto | 800 | 73 | 27 | 0 | 24 | 3,4 | 0 | 53,1 | 0,95 |
| attendista | 5 | 0 | 0 | 100 | 90 | 1 | 0 | 100 | 0,82 |
| aggiratore | 1415 | 57,4 | 42,6 | 0 | 19 | 3,87 | 0 | 40,7 | 0,81 |
| prudente | 1163 | 44,3 | 0 | 0,5 | 22 | 4,28 | 0 | 33 | 1,39 |
| manovriero | 1552 | 62,6 | 14,4 | 23 | 34 | 2,9 | 0,3 | 67,7 | 0,9 |
| principiante | 976 | 41,8 | 58,1 | 0,1 | 34 | 6,9 | 0 | 15,9 | 0,98 |
| distratto | 1584 | 53,3 | 33,2 | 13,4 | 41 | 4,07 | 0,3 | 39,8 | 0,86 |
| difende_fermo | 1600 | 57,8 | 23,2 | 18,9 | 35 | 3,86 | 0,1 | 45,3 | 1,04 |

### guado

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 1815 | 76,1 | 16,9 | 7 | 26 | 2,33 | 0,4 | 50,8 | 1,1 |
| diretto | 1582 | 69,2 | 30,8 | 0 | 15 | 1,74 | 0,8 | 60,6 | 0,95 |
| attendista | 5084 | 7,4 | 91,3 | 1,2 | 27 | 2,27 | 19,3 | 21,2 | 0,46 |
| difensore | 600 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,1 |
| aggiratore | 3871 | 50,1 | 49,9 | 0 | 17 | 1,89 | 1,6 | 36,5 | 0,67 |
| prudente | 2238 | 57 | 26 | 8,9 | 20 | 1,77 | 8,8 | 44,2 | 1,1 |
| manovriero | 1624 | 81,2 | 16,3 | 2,5 | 19 | 2,2 | 0 | 65,8 | 1,095 |
| principiante | 2840 | 54,1 | 45,4 | 0,5 | 22 | 2,81 | 7,4 | 23,7 | 0,855 |
| distratto | 2307 | 65,8 | 28,3 | 5,9 | 23 | 2,12 | 1,5 | 43,6 | 0,92 |
| difende_fermo | 1878 | 72,2 | 18,1 | 9,8 | 28 | 2,34 | 0,4 | 50,1 | 1,1 |
| ordini_per_dodici_giornate | 5564 | 6,2 | 21,9 | 71,9 | 71 | 1,79 | 5,6 | 23,6 | 1,24 |
| specchio | 4834 | 0 | 0 | 100 | 90 | 1,04 | 28,2 | 54,8 | 1,34 |

### istmo

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 3158 | 56,6 | 19,4 | 23,9 | 16 | 1,83 | 11,7 | 33,2 | 0,66 |
| diretto | 5822 | 40,7 | 59,3 | 0 | 11 | 1,62 | 1,6 | 27,4 | 0,38 |
| attendista | 2427 | 15,1 | 71,3 | 13,6 | 36 | 3,19 | 1,2 | 7,6 | 0,46 |
| difensore | 200 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |
| aggiratore | 4989 | 38,9 | 49,3 | 11,8 | 12 | 1,59 | 11,6 | 24,9 | 0,58 |
| prudente | 2393 | 45,8 | 8,1 | 7,8 | 15 | 2,7 | 1,6 | 16,2 | 1 |
| manovriero | 2994 | 55,7 | 27,8 | 16,6 | 16 | 1,54 | 7,3 | 45,4 | 0,65 |
| principiante | 3225 | 52,4 | 42 | 5,5 | 22 | 4,1 | 0,9 | 11,1 | 0,68 |
| distratto | 2902 | 57,8 | 25,9 | 16,3 | 19 | 2,06 | 5 | 29,5 | 0,64 |
| difende_fermo | 3264 | 57,5 | 25 | 17,6 | 15 | 1,88 | 5 | 32,4 | 0,67 |
| ordini_per_dodici_giornate | 2356 | 0,3 | 0,1 | 99,5 | 90 | 2,03 | 18 | 2,7 | 0,91 |
| specchio | 2000 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,99 |

### patria

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 27 | 88,9 | 11,1 | 0 | 12 | 1,78 | 0 | 54,2 | – |
| diretto | 32 | 93,8 | 6,2 | 0 | 12 | 1,28 | 0 | 73,2 | – |
| attendista | 4119 | 2,9 | 97,1 | 0 | 19 | 0,18 | 83,2 | 4,7 | – |
| aggiratore | 314 | 95,2 | 4,8 | 0 | 13 | 1,46 | 0 | 68,1 | – |
| prudente | 1198 | 24,6 | 75,4 | 0 | 15 | 0,41 | 60,9 | 63,6 | – |
| manovriero | 13 | 100 | 0 | 0 | 12 | 1,08 | 0 | 100 | – |
| principiante | 761 | 47,7 | 51,9 | 0,4 | 16 | 1,06 | 24,4 | 47,8 | – |
| distratto | 88 | 75 | 25 | 0 | 14,5 | 1,28 | 6,8 | 54,9 | – |
| difende_fermo | 40 | 37,5 | 62,5 | 0 | 15 | 1,15 | 0 | 13 | – |
| ordini_per_dodici_giornate | 4070 | 18,1 | 81,8 | 0,1 | 21 | 0,95 | 27,6 | 12,3 | – |
| specchio | 934 | 100 | 0 | 0 | 12 | 1,53 | 0 | 77,6 | – |

### pianura_lunga

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 2852 | 69,5 | 27,3 | 3,2 | 20 | 1,82 | 0,5 | 44,6 | 0,55 |
| diretto | 3991 | 52,9 | 47,1 | 0 | 16 | 1,17 | 5,2 | 51,2 | 0,37 |
| attendista | 2058 | 16,8 | 81,7 | 1,5 | 27 | 2,78 | 6,8 | 23,9 | 0,36 |
| difensore | 9200 | 0 | 2,2 | 97,8 | 90 | 1,2 | 0 | 98,2 | 2,11 |
| aggiratore | 2786 | 74,1 | 25,8 | 0,1 | 18 | 1,4 | 3 | 50,9 | 0,72 |
| prudente | 2999 | 54,7 | 21,7 | 4,6 | 20 | 1,77 | 9 | 36,9 | 0,92 |
| manovriero | 2003 | 84,3 | 15,3 | 0,4 | 19 | 1,25 | 0,4 | 76 | 0,65 |
| principiante | 2929 | 50,6 | 48,2 | 1,2 | 25 | 3,01 | 12,5 | 22,5 | 0,86 |
| distratto | 3107 | 63,1 | 33,2 | 3,6 | 22 | 1,81 | 3,1 | 43,4 | 0,6 |
| difende_fermo | 2999 | 59,7 | 38 | 2,3 | 21 | 2,13 | 0,4 | 42,4 | 0,57 |
| ordini_per_dodici_giornate | 1999 | 0,9 | 36,1 | 63 | 90 | 1,92 | 13,9 | 18,3 | 1,17 |
| specchio | 1991 | 68,2 | 0 | 31,8 | 19 | 1,79 | 0 | 65,1 | 2 |

### selva

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 2603 | 74,2 | 25,2 | 0,6 | 26 | 2,67 | 0,1 | 51 | 0,74 |
| diretto | 4928 | 23 | 77 | 0 | 15 | 1,76 | 9,8 | 60,6 | 0,59 |
| attendista | 886 | 0,1 | 81,3 | 18,6 | 24 | 1,3 | 7,1 | 69,4 | 0,5 |
| aggiratore | 2869 | 61,9 | 38,1 | 0 | 20 | 2,48 | 1 | 54,9 | 0,75 |
| prudente | 2322 | 42,7 | 46,4 | 1,6 | 24,5 | 2,18 | 13,1 | 45,8 | 1,34 |
| manovriero | 2576 | 69,4 | 30,4 | 0,2 | 24 | 2,3 | 0,1 | 63 | 0,61 |
| principiante | 2597 | 43,1 | 56,7 | 0,2 | 26 | 3,63 | 2,6 | 28 | 1,03 |
| distratto | 2777 | 62,5 | 36,2 | 1,3 | 29 | 2,78 | 0,6 | 48,3 | 0,69 |
| difende_fermo | 2577 | 72 | 27,2 | 0,8 | 27 | 2,64 | 0 | 50,6 | 0,79 |
| ordini_per_dodici_giornate | 117 | 0 | 71,8 | 28,2 | 25 | 1,08 | 0 | 93,7 | 1,27 |
| specchio | 1543 | 0 | 0 | 100 | 90 | 0,38 | 72,6 | 66,1 | 2,18 |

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
| fronte_valico | a condotta pari | 600 | 3,2 | 4,5 | 92,3 | 34,2 | 90 | 60,5 |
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
| metodico | 85,19 | 15,79 | 0 | 0 | 0 | 0,32 | 0 | 3,84 | 49,6 |
| diretto | 35,54 | 8,7 | 0 | 0 | 0 | 0,59 | 0 | 0,97 | 28,6 |
| attendista | 89,04 | 11,81 | 0 | 0 | 0 | 0,49 | 0 | 3 | 58,2 |
| difensore | 264,73 | 0 | 0 | 0 | 0 | 1,34 | 0 | 2,32 | 0 |
| aggiratore | 46,94 | 11,92 | 0 | 0 | 0 | 0,34 | 0 | 1,39 | 48,8 |
| prudente | 80,53 | 11,7 | 0 | 0 | 0 | 0,97 | 0,69 | 2,23 | 17,4 |
| manovriero | 72,69 | 14,96 | 0 | 0 | 0 | 0,25 | 0 | 2,05 | 8,9 |
| principiante | 70,86 | 15,26 | 10,2 | 12,58 | 1,07 | 0 | 0 | 5,62 | 52,7 |
| distratto | 74,99 | 16,85 | 8,98 | 10,23 | 0,9 | 0,28 | 0 | 3,92 | 55,5 |
| difende_fermo | 85,34 | 12,96 | 0 | 0 | 0 | 0,31 | 0 | 4,23 | 53,2 |
| ordini_per_dodici_giornate | 59,85 | 10,22 | 43,57 | 0 | 0 | 0 | 0 | 47,71 | 54,8 |
| specchio | 348,77 | 24,87 | 0 | 0 | 0 | 0 | 0 | 9 | 10,1 |

## Le notizie

Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.

| arrivo | notizie | contengono il vero % | ampiezza media | scarto medio dal vero | livello medio |
|---|---|---|---|---|---|
| 1 | 499426 | 85,9 | 15,14 | 5,95 | 1,22 |
| 2 | 499426 | 96,3 | 15,04 | 4,28 | 1,25 |
| 3 | 499426 | 99,3 | 11,25 | 3,13 | 2,22 |
| 4 | 499426 | 100 | 11,22 | 3,09 | 2,23 |
| 5 | 499426 | 100 | 7,64 | 1,39 | 3,18 |

Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.

| profilo | fronte davvero più debole % |
|---|---|
| metodico | 78,8 |
| diretto | 42,5 |
| attendista | 30,9 |
| difensore | 92 |
| aggiratore | 78,7 |
| prudente | 87,9 |
| manovriero | 77,9 |
| principiante | 37,6 |
| distratto | 69,7 |
| difende_fermo | 80,4 |
| ordini_per_dodici_giornate | 33,8 |
| specchio | 36,4 |

## I bivi

Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.

### fronte_del_terzo_anno

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | guado | 66,6 | 23,9 | 9,5 | 3,95 | 3,9 | 44,2 | 105,5 | 261 | 71,2 | 0 | 59,6 | 47 | 92,1 | 5 | 93 | 7 |
| metodico | istmo | 66,4 | 23,8 | 9,8 | 3,96 | 3 | 43,8 | 104 | 261 | 70,1 | 0 | 60,1 | 48 | 91,8 | 5 | 90 | 7 |
| metodico | pianura_lunga | 65,9 | 26,3 | 7,7 | 3,95 | 2,2 | 43,9 | 104 | 261 | 73,2 | 0 | 57,4 | 46 | 89 | 5 | 89 | 7 |
| diretto | guado | 44,5 | 55,5 | 0,1 | 3,19 | 0 | 49 | 122,5 | 261 | 43,1 | 0 | 79,1 | 27 | 82,9 | 5 | 65 | 8 |
| diretto | istmo | 44,4 | 55,6 | 0 | 3,18 | 0,1 | 49,8 | 123 | 261 | 42,9 | 0 | 78,2 | 27 | 82,5 | 5 | 67 | 8 |
| diretto | pianura_lunga | 41,2 | 58,7 | 0,1 | 3,3 | 0,3 | 46,1 | 118,5 | 261 | 42,4 | 0 | 78,6 | 26 | 88,2 | 5 | 64 | 8 |

### notizie

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | sceglie_il_piu_debole | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | non_le_ascolta | 65,4 | 28,3 | 6,3 | 4,1 | 2,9 | 44 | 106 | 261 | 44,7 | 0 | 65 | 48 | 91 | 5 | 91 | 7 |
| metodico | sceglie_il_piu_forte | 59,4 | 34,7 | 5,9 | 4,02 | 6 | 40,2 | 103 | 261 | 21 | 0 | 63,3 | 47 | 83,9 | 5 | 73 | 8 |
| metodico | sempre_lo_stesso_fronte | 62,6 | 31,2 | 6,1 | 4,15 | 4,4 | 42,4 | 98 | 261 | 45,9 | 0 | 60,9 | 50 | 88,3 | 5 | 88 | 6 |
| diretto | sceglie_il_piu_debole | 43,8 | 56,2 | 0 | 3,48 | 0 | 46,6 | 118 | 261 | 83 | 0 | 72,5 | 27 | 87,3 | 5 | 88 | 7 |
| diretto | non_le_ascolta | 43 | 56,9 | 0,1 | 3,21 | 0,2 | 48,4 | 126 | 261 | 41,7 | 0 | 80,7 | 27 | 83,3 | 5 | 58 | 8 |
| diretto | sceglie_il_piu_forte | 40,5 | 59,5 | 0 | 3,17 | 0,1 | 43 | 111 | 152,5 | 13,8 | 0 | 71 | 26 | 79,6 | 3,5 | 48 | 8 |
| diretto | sempre_lo_stesso_fronte | 40 | 60 | 0 | 3,49 | 0 | 45,4 | 107,5 | 261 | 45,1 | 0 | 73 | 28 | 75,4 | 5 | 84 | 8 |
| aggiratore | sceglie_il_piu_debole | 53,3 | 44,2 | 2,5 | 3,91 | 0 | 39,1 | 113 | 261 | 79,2 | 0 | 91,5 | 26 | 93,5 | 5 | 85 | 9 |
| aggiratore | non_le_ascolta | 51,1 | 46,9 | 1,9 | 3,94 | 0,7 | 36,5 | 101,5 | 261 | 39,8 | 0 | 90,6 | 27 | 90,3 | 5 | 62 | 8 |
| aggiratore | sceglie_il_piu_forte | 42,9 | 54,2 | 2,9 | 3,7 | 3,1 | 31,2 | 89 | 149 | 11,4 | 0 | 91,3 | 24 | 89,3 | 3 | 37 | 9 |
| aggiratore | sempre_lo_stesso_fronte | 49,2 | 48 | 2,7 | 4,03 | 1,2 | 38 | 100,5 | 261 | 48,7 | 0 | 91,1 | 25 | 92,1 | 5 | 71 | 8 |

### chi_resta_in_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuno | 65,3 | 24 | 10,7 | 3,84 | 1,3 | 43,8 | 104 | 261 | 79,1 | 0 | 55,5 | 47 | 92 | 5 | 89 | 7 |
| metodico | non_armata | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | riserva | 56,9 | 22,9 | 20,1 | 3,5 | 0,2 | 43 | 99 | 261 | 84,6 | 0 | 38,7 | 51 | 95,3 | 5 | 82 | 8 |
| diretto | nessuno | 43 | 56,9 | 0,1 | 3,21 | 0,2 | 48,4 | 126 | 261 | 41,7 | 0 | 80,7 | 27 | 83,3 | 5 | 58 | 8 |
| diretto | non_armata | 44 | 56 | 0 | 3,36 | 0 | 49,3 | 119 | 261 | 41,8 | 0 | 76,9 | 26 | 80,9 | 5 | 56 | 8 |
| diretto | riserva | 43,3 | 56,7 | 0 | 3,14 | 0,2 | 48,4 | 122 | 261 | 42,2 | 0 | 77,4 | 27 | 80,4 | 5 | 53 | 8 |

### che_cosa_reclutare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tutte | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | leggere | 62 | 26,8 | 11,1 | 4,7 | 2,2 | 33,7 | 104 | 261 | 80,3 | 0 | 56 | 51 | 83,5 | 5 | 89 | 8 |
| metodico | pesanti | 70,2 | 20,9 | 8,9 | 3,4 | 8,1 | 50,3 | 82 | 261 | 74,9 | 0 | 52,8 | 43 | 90,8 | 5 | 88 | 6 |
| metodico | cavalleria | 35,9 | 54,8 | 9,3 | 2,68 | 15,1 | 28,4 | 39 | 183 | 82,4 | 0 | 35,9 | 26 | 48,6 | 1 | 6 | 8 |
| metodico | nessuna | 22,6 | 73,6 | 3,8 | 0,71 | 84,3 | 34,6 | 5 | 243 | 36,7 | 0 | 11,8 | 14 | 13 | 0 | 0 | – |
| diretto | tutte | 43 | 56,9 | 0,1 | 3,21 | 0,2 | 48,4 | 126 | 261 | 41,7 | 0 | 80,7 | 27 | 83,3 | 5 | 58 | 8 |
| diretto | leggere | 21,7 | 78 | 0,3 | 3,69 | 0 | 23,8 | 73 | 112 | 36,4 | 0 | 68,3 | 24 | 55 | 2 | 3 | 7 |
| diretto | pesanti | 55,1 | 44,9 | 0 | 3,21 | 0,4 | 58 | 134 | 261 | 36,2 | 0 | 70,8 | 28 | 82,9 | 5 | 97 | 6 |
| diretto | cavalleria | 19,9 | 80,1 | 0 | 2,37 | 14,4 | 20,2 | 38,5 | 170,5 | 34,9 | 0 | 46,2 | 18 | 14,3 | 1 | 0 | – |
| diretto | nessuna | 12,3 | 87,7 | 0 | 0,46 | 89,8 | 31,8 | 0 | 259 | 21,6 | 0 | 10 | 15 | 0 | 0 | 0 | – |

### quando_spendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | subito | 69,5 | 19 | 11,5 | 3,88 | 2,7 | 45,9 | 105 | 261 | 77,2 | 0 | 59,4 | 47 | 96 | 5 | 96 | 7 |
| metodico | distribuito | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | tardi | 67,5 | 26,1 | 6,4 | 3,51 | 11 | 43 | 110,5 | 261 | 76,9 | 0 | 50,3 | 44 | 80,1 | 5 | 90 | 7 |

### addestrare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | addestra | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | non_addestra | 70,6 | 20,1 | 9,3 | 4,03 | 0,6 | 46,5 | 120 | 261 | 76,4 | 0 | 61,9 | 48 | 92,7 | 5 | 100 | 6 |

### come_muoversi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | dritta | 66,6 | 26,5 | 6,9 | 4,05 | 1,1 | 42,6 | 113 | 261 | 78,8 | 0 | 54,8 | 43 | 88,5 | 5 | 99 | 7 |
| metodico | aggira | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | difende | 32,9 | 5 | 62,2 | 0,61 | 39,1 | 86,9 | 104,5 | 188 | 79,5 | 0 | 60,9 | 90 | – | 0 | 0 | – |

### entrare_o_attendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | entra | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | attende | 20 | 36,1 | 43,9 | 2,77 | 4,2 | 43,6 | 108 | 138 | 85,8 | 0 | 41,6 | 90 | 38,5 | 1 | 0 | – |
| diretto | entra | 43 | 56,9 | 0,1 | 3,21 | 0,2 | 48,4 | 126 | 261 | 41,7 | 0 | 80,7 | 27 | 83,3 | 5 | 58 | 8 |
| diretto | attende | 3 | 96,2 | 0,8 | 2,85 | 0,1 | 17,4 | 49 | 174 | 39 | 0 | 60 | 41 | 50 | 0 | 0 | – |

### guardia_al_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 72,8 | 25 | 2,2 | 4,32 | 1,8 | 42,5 | 107 | 261 | 72,1 | 0 | 65 | 38 | 96,9 | 5 | 100 | 7 |
| metodico | una | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | due | 51,4 | 16,6 | 32 | 3,37 | 1,4 | 47,8 | 94 | 261 | 85,8 | 0 | 42,7 | 83 | 86,2 | 5 | 67 | 8 |
| diretto | nessuna | 43 | 56,9 | 0,1 | 3,21 | 0,2 | 48,4 | 126 | 261 | 41,7 | 0 | 80,7 | 27 | 83,3 | 5 | 58 | 8 |
| diretto | una | 42,9 | 57,1 | 0 | 3,18 | 0,2 | 49,4 | 126 | 261 | 40,4 | 0 | 82,5 | 27 | 84,5 | 5 | 58 | 8 |
| diretto | due | 43,1 | 56,9 | 0 | 3,19 | 0,2 | 49,3 | 125,5 | 261 | 40,3 | 0 | 82,4 | 27 | 84,8 | 5 | 58 | 8 |

### riprendere_il_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | torna | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | non_torna | 66,6 | 23,1 | 10,3 | 3,95 | 3,3 | 44,3 | 106,5 | 261 | 77,7 | 0 | 58,5 | 48 | 94,1 | 5 | 92 | 7 |
| diretto | torna | 43,8 | 56,1 | 0,1 | 3,24 | 0,3 | 47,6 | 125,5 | 261 | 42 | 0 | 80,5 | 27 | 85,7 | 5 | 64 | 8 |
| diretto | non_torna | 43 | 56,9 | 0,1 | 3,21 | 0,2 | 48,4 | 126 | 261 | 41,7 | 0 | 80,7 | 27 | 83,3 | 5 | 58 | 8 |

### quanti_gruppi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_riunisce | 69,8 | 20,7 | 9,6 | 4,33 | 2,9 | 40 | 106,5 | 261 | 75,9 | 0 | 61,4 | 46 | 95,6 | 5 | 99 | 7 |
| metodico | uno | 63 | 36,4 | 0,5 | 2,85 | 1,9 | 62,5 | 111,5 | 261 | 78,4 | 0 | 58 | 35 | 78,9 | 5 | 97 | 7 |
| metodico | due | 55,4 | 29,5 | 15,1 | 3,04 | 1,6 | 51,1 | 105 | 261 | 83,7 | 0 | 40,1 | 47 | 89,9 | 5 | 88 | 7 |
| metodico | tre | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| diretto | non_riunisce | 47,9 | 51,9 | 0,1 | 4,6 | 0 | 33,2 | 116,5 | 261 | 37,6 | 0 | 67,1 | 29 | 83 | 5 | 78 | 8 |
| diretto | uno | 43 | 56,9 | 0,1 | 3,21 | 0,2 | 48,4 | 126 | 261 | 41,7 | 0 | 80,7 | 27 | 83,3 | 5 | 58 | 8 |
| diretto | due | 46,4 | 53,6 | 0,1 | 4,31 | 0 | 34,2 | 109 | 261 | 34,9 | 0 | 69,4 | 28 | 81,2 | 5 | 78 | 8 |
| diretto | tre | 47,9 | 52 | 0,1 | 4,58 | 0 | 33,3 | 115,5 | 261 | 37,8 | 0 | 67 | 29 | 83 | 5 | 78 | 8 |

### ritirarsi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | a_meta_delle_forze | 59,7 | 6,7 | 5,6 | 3,51 | 0,2 | 47 | 108 | 261 | 81,3 | 0 | 56,2 | 38 | 85,6 | 5 | 84 | 8 |
| metodico | a_tre_quarti | 52,1 | 2,8 | 2,1 | 3,07 | 0,1 | 50,6 | 121 | 261 | 81,1 | 0 | 62,1 | 35 | 74,4 | 5 | 76 | 8 |

### riordinare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | riordina | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | non_riordina | 60,3 | 28 | 11,7 | 3,83 | 2,5 | 39 | 102 | 261 | 79,7 | 0 | 54,4 | 47 | 85,5 | 5 | 82 | 8 |

### resa_in_battaglia

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | di_serie | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | mai | 66,4 | 25,8 | 7,8 | 3,14 | 0,8 | 61,8 | 108 | 261 | 82,5 | 0 | 47,2 | 37 | 93,5 | 5 | 96 | 7 |
| metodico | a_un_quarto_delle_perdite | 60,4 | 25,6 | 13,9 | 5 | 5,9 | 27,2 | 104 | 261 | 76,4 | 0 | 61,9 | 49 | 90,3 | 5 | 80 | 8 |
| diretto | di_serie | 43 | 56,9 | 0,1 | 3,21 | 0,2 | 48,4 | 126 | 261 | 41,7 | 0 | 80,7 | 27 | 83,3 | 5 | 58 | 8 |
| diretto | mai | 52,6 | 47,4 | 0 | 2,5 | 0 | 69,8 | 112 | 261 | 33,5 | 0 | 67,9 | 26 | 88,7 | 5 | 86 | 8 |
| diretto | a_un_quarto_delle_perdite | 33,3 | 66,6 | 0,1 | 4,12 | 0,2 | 25 | 112 | 101 | 38,5 | 0 | 65,7 | 25 | 70 | 3 | 17 | 9 |

### come_combattere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tattico | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | manovriero | 67 | 21,7 | 11,3 | 4,16 | 1,2 | 41,4 | 114 | 261 | 77,7 | 0 | 60,8 | 48 | 90,5 | 5 | 97 | 7 |

### secondo_fronte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 73,3 | 15,6 | 11,1 | 3,46 | 1,9 | 43,4 | 111 | 261 | 81,1 | 0 | 38,9 | 38 | 94,1 | 5 | 94 | 7 |
| metodico | insieme | 50,8 | 39,8 | 9,3 | 3,68 | 1 | 41,5 | 105 | 261 | 80,2 | 0 | 89,5 | 33 | 92,4 | 5 | 64 | 8 |
| metodico | dopo_comunque | 53,8 | 38,3 | 7,9 | 4,34 | 4,1 | 42 | 107 | 261 | 78,6 | 0 | 78,4 | 53 | 88 | 5 | 91 | 7 |
| metodico | dopo_se_alla_pari | 63,9 | 25,5 | 10,5 | 4,05 | 3,9 | 44,5 | 106 | 261 | 78 | 0 | 61 | 51 | 91,7 | 5 | 91 | 7 |
| metodico | dopo_se_in_forze | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | dopo_se_al_doppio | 67,3 | 22,1 | 10,7 | 3,86 | 3,5 | 45,1 | 110 | 261 | 77,7 | 0 | 58,4 | 47 | 93,7 | 5 | 92 | 7 |
| diretto | mai | 55,6 | 43,6 | 0,8 | 2,5 | 0,4 | 50,5 | 117,5 | 110 | 32,5 | 0 | 41,7 | 20 | 81,7 | 3 | 34 | 8 |
| diretto | insieme | 48,5 | 51,1 | 0,4 | 3,29 | 0,2 | 48,7 | 124,5 | 261 | 51,1 | 0 | 91 | 21 | 89 | 5 | 60 | 8 |
| diretto | dopo_comunque | 43 | 56,9 | 0,1 | 3,21 | 0,2 | 48,4 | 126 | 261 | 41,7 | 0 | 80,7 | 27 | 83,3 | 5 | 58 | 8 |
| diretto | dopo_se_alla_pari | 50,2 | 46,6 | 3,2 | 2,95 | 0,1 | 50 | 119 | 261 | 38,8 | 0 | 59,5 | 27 | 82,6 | 5 | 55 | 8 |
| diretto | dopo_se_in_forze | 52,1 | 44,8 | 3,2 | 2,78 | 0,6 | 51,9 | 119,5 | 261 | 38,7 | 0 | 58,3 | 27 | 84,3 | 5 | 58 | 8,5 |
| diretto | dopo_se_al_doppio | 52,8 | 44 | 3,2 | 2,71 | 0,7 | 52,2 | 120 | 261 | 37,7 | 0 | 57 | 27 | 83,9 | 5 | 62 | 9 |

### difesa_di_un_territorio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | con_tutto | 65,8 | 23,8 | 10,3 | 3,9 | 2,5 | 44 | 110 | 261 | 78,7 | 0 | 56,9 | 47 | 91,7 | 5 | 93,1 | 7 |
| metodico | con_la_riserva | 56,5 | 36 | 7,5 | 3,48 | 2,3 | 42,5 | 100 | 261 | 84,1 | 0 | 49,3 | 29 | 0,5 | 5 | 94,4 | 6 |
| metodico | non_difende | 56,5 | 36 | 7,5 | 3,48 | 2,3 | 42,5 | 100 | 261 | 84,1 | 0 | 49,3 | 29 | 0,5 | 5 | 94,4 | 6 |
| diretto | con_tutto | 42,7 | 57,2 | 0 | 3,22 | 0,3 | 47,4 | 122 | 261 | 42,3 | 0 | 80,2 | 27 | 83,9 | 5 | 57,9 | 8 |
| diretto | con_la_riserva | 35,8 | 64,1 | 0 | 3,39 | 0,1 | 42,1 | 107 | 261 | 43,2 | 0 | 77,3 | 26 | 0,7 | 5 | 79,5 | 8 |
| diretto | non_difende | 35,8 | 64,1 | 0 | 3,39 | 0,1 | 42,1 | 107 | 261 | 43,2 | 0 | 77,3 | 26 | 0,7 | 5 | 79,5 | 8 |

### chiamata_dalla_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| prudente | mai | 48,5 | 35,1 | 8,2 | 2,44 | 5,4 | 43,4 | 143 | 176,5 | 90,8 | 0 | 36,5 | 23 | 55,9 | 3 | 42 | 9 |
| prudente | subito | 46,8 | 34,4 | 9,3 | 2,31 | 5,4 | 44,7 | 127 | 220,5 | 90,6 | 0 | 32,7 | 24 | 24,2 | 3,5 | 47 | 8 |
| prudente | dopo_una_sconfitta | 48 | 26,3 | 4,3 | 2,91 | 3,4 | 34,2 | 126 | 261 | 88,3 | 0 | 35 | 22,5 | 46,3 | 5 | 56 | 8 |

### difficolta

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | facile | 73,4 | 17,7 | 8,9 | 3,4 | 1,9 | 41,7 | 107 | 225 | 82,4 | 0 | 34,1 | 30 | 95,1 | 5 | 100 | 5 |
| metodico | media | 66,1 | 23,2 | 10,7 | 3,93 | 2,8 | 44,3 | 110 | 261 | 78,3 | 0 | 57,7 | 48 | 93 | 5 | 92,3 | 7 |
| metodico | difficile | 57,9 | 32,5 | 9,7 | 4,07 | 4,3 | 38,3 | 93,5 | 269 | 74,3 | 0 | 66,9 | 50 | 83,5 | 5 | 56 | 8 |
| diretto | facile | 51 | 49 | 0 | 3,17 | 0,4 | 41,3 | 120 | 225 | 51,7 | 0 | 61,3 | 26 | 98,9 | 5 | 100 | 6 |
| diretto | media | 42,6 | 57,3 | 0 | 3,23 | 0,5 | 47,3 | 122 | 261 | 41,6 | 0 | 79,3 | 27 | 83,7 | 5 | 58,3 | 8 |
| diretto | difficile | 30,2 | 69,6 | 0,2 | 3,15 | 0 | 30,4 | 63 | 211 | 32,9 | 0 | 59,7 | 23 | 46,4 | 1 | 4,7 | 9 |
| manovriero | facile | 74,7 | 18,2 | 7,1 | 2,55 | 3,6 | 56,7 | 100 | 225 | 81 | 0 | 23,9 | 27 | 97,7 | 5 | 100 | 5 |
| manovriero | media | 69,2 | 22,5 | 8,3 | 3,08 | 1,7 | 61,9 | 100,5 | 261 | 78,6 | 0 | 52,1 | 39 | 94,7 | 5 | 97,7 | 7 |
| manovriero | difficile | 61,7 | 31,3 | 7 | 3,32 | 3,9 | 58,4 | 93 | 269 | 76,9 | 0 | 63 | 41 | 85,9 | 5 | 70,7 | 8 |
| principiante | facile | 68,8 | 30,1 | 1,1 | 4,86 | 2,6 | 22,4 | 105 | 225 | 46,2 | 0 | 24,1 | 31 | 73,2 | 5 | 90,7 | 6 |
| principiante | media | 48,3 | 49,7 | 2 | 5,11 | 2,4 | 19,8 | 78 | 190 | 37,6 | 0 | 47,3 | 36 | 61 | 3 | 40,3 | 8 |
| principiante | difficile | 31,4 | 67,3 | 1,3 | 4,99 | 2,4 | 13,2 | 41 | 269 | 32,4 | 0 | 57,1 | 37 | 46,8 | 0 | 4,3 | 5 |
| distratto | facile | 68,8 | 22,7 | 8,4 | 3,43 | 3,5 | 39,4 | 102 | 225 | 75,2 | 0 | 33,1 | 37 | 82,5 | 5 | 99,7 | 6 |
| distratto | media | 61,9 | 30,9 | 7,2 | 3,86 | 4,8 | 41,8 | 99,5 | 261 | 69,9 | 0 | 55,9 | 49 | 76,9 | 5 | 85,7 | 8 |
| distratto | difficile | 49,7 | 42,8 | 7,4 | 3,92 | 6,1 | 33,9 | 73 | 256 | 65,1 | 0 | 64,1 | 52 | 67,4 | 3 | 37,7 | 8 |

### guardia_in_difesa

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 67,4 | 21,8 | 10,8 | 4 | 2,6 | 43,3 | 110,5 | 261 | 77,8 | 0 | 57,9 | 47 | 96,6 | 5 | 92 | 7 |
| metodico | una | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | due | 66,2 | 23,3 | 10,5 | 3,89 | 2,9 | 44,4 | 108 | 261 | 77,9 | 0 | 56,9 | 48 | 88,8 | 5 | 91 | 7 |
| principiante | nessuna | 50,3 | 47,7 | 1,9 | 5,2 | 2,6 | 20,5 | 79,5 | 194 | 37 | 0 | 45,5 | 36 | 63,3 | 3 | 45 | 8 |
| principiante | una | 46,7 | 50,8 | 2,5 | 5,11 | 2,3 | 18,9 | 73 | 181 | 34,2 | 0 | 44,9 | 36 | 50,4 | 3 | 37 | 8 |
| principiante | due | 44,7 | 53,3 | 2 | 5,07 | 2,6 | 18,8 | 75 | 175,5 | 32,3 | 0 | 44,3 | 35 | 42,1 | 2 | 32 | 8 |

### con_le_reclute

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | apre | 65,7 | 23,3 | 11 | 3,92 | 2,7 | 44,6 | 106,5 | 261 | 78,6 | 0 | 57,7 | 48 | 93,7 | 5 | 93 | 7 |
| metodico | in_forze | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | attende | 69,3 | 18,9 | 11,8 | 3,77 | 12,2 | 45,6 | 111,5 | 261 | 71,7 | 0 | 61,7 | 48 | 93,6 | 5 | 94 | 7 |
| diretto | apre | 43 | 56,9 | 0,1 | 3,21 | 0,2 | 48,4 | 126 | 261 | 41,7 | 0 | 80,7 | 27 | 83,3 | 5 | 58 | 8 |
| diretto | in_forze | 47,8 | 47,5 | 4,7 | 2,99 | 16,3 | 45,9 | 109 | 261 | 43 | 0 | 64,5 | 28 | 81,9 | 5 | 54 | 8 |
| diretto | attende | 49,5 | 45,5 | 5 | 2,98 | 18,5 | 46,4 | 109 | 261 | 39,3 | 0 | 65,2 | 29 | 81 | 5 | 54 | 8 |

### senza_viveri

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | raccoglie | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | prosegue | 68,6 | 23,9 | 7,5 | 4,02 | 1,7 | 43,8 | 105 | 261 | 76,1 | 0 | 61,4 | 47 | 91,9 | 5 | 92 | 7 |
| attendista | raccoglie | 7,9 | 88,6 | 3,5 | 2,72 | 8,7 | 19,2 | 56 | 179,5 | 29,2 | 0 | 46,3 | 44 | 38,8 | 0 | 0 | – |
| attendista | prosegue | 6,9 | 89,4 | 3,7 | 2,74 | 9,9 | 17 | 58 | 189 | 35,8 | 0 | 39,3 | 42 | 23,7 | 0 | 0 | – |

### come_si_difende

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | va_al_campo | 66,1 | 22,9 | 11 | 3,91 | 3,6 | 44,6 | 106,5 | 261 | 78,3 | 0 | 58 | 48 | 93,8 | 5 | 92 | 7 |
| metodico | resta | 59,9 | 29,6 | 10,5 | 3,69 | 3,3 | 43,8 | 111 | 261 | 80,4 | 0 | 51,6 | 47 | 47,4 | 5 | 86 | 7 |
| principiante | va_al_campo | 52,6 | 45 | 2,4 | 5,18 | 1,6 | 20,4 | 85 | 186 | 32,9 | 0 | 44,2 | 38 | 65,6 | 4 | 48 | 8 |
| principiante | resta | 39,9 | 58,1 | 2 | 4,9 | 2,3 | 16,8 | 76,5 | 175 | 33,6 | 0 | 43 | 34 | 25,5 | 3 | 34 | 7 |

### scorte

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_ne_compra | 65,8 | 23,9 | 10,3 | 3,92 | 2,5 | 43,9 | 111 | 261 | 78,8 | 0 | 56,7 | 47 | 91,7 | 5 | 92,6 | 7 |
| metodico | le_compra | 66,5 | 23,8 | 9,7 | 3,85 | 2,5 | 44,5 | 108 | 261 | 78,8 | 0 | 57,7 | 47 | 91,3 | 5 | 93,4 | 7 |
| attendista | non_ne_compra | 7,9 | 88,3 | 3,8 | 2,88 | 3,4 | 19 | 57 | 177 | 28,1 | 0 | 46,2 | 42 | 26,2 | 0 | 0 | – |
| attendista | le_compra | 8,3 | 87,6 | 4,1 | 2,69 | 9,1 | 19,5 | 57 | 179,5 | 30,9 | 0 | 45,8 | 43 | 37,7 | 0 | 0 | – |
| aggiratore | non_ne_compra | 55,3 | 40,6 | 4,1 | 3,85 | 0,5 | 41 | 116 | 261 | 76,7 | 0 | 92,6 | 29 | 93,7 | 5 | 79,2 | 8 |
| aggiratore | le_compra | 54,4 | 42 | 3,6 | 3,8 | 0,5 | 40,6 | 116 | 261 | 78,7 | 0 | 91,9 | 28 | 93,4 | 5 | 81,2 | 8 |
| prudente | non_ne_compra | 46,7 | 29,9 | 3,5 | 2,82 | 4,7 | 35,2 | 133 | 195 | 88,7 | 0 | 34,1 | 22 | 39,5 | 4 | 47,1 | 9 |
| prudente | le_compra | 47,2 | 27,7 | 4,6 | 2,88 | 3,4 | 34,4 | 131 | 261 | 87,9 | 0 | 34,9 | 23 | 41,7 | 5 | 51,5 | 8 |
| manovriero | non_ne_compra | 68,3 | 24,7 | 7 | 3,07 | 0,7 | 61,5 | 103 | 261 | 79,1 | 0 | 48,4 | 35 | 95,7 | 5 | 91,7 | 7 |
| manovriero | le_compra | 69,2 | 22,4 | 8,4 | 3,08 | 2 | 62,2 | 103 | 261 | 77,9 | 0 | 52,2 | 39 | 95,3 | 5 | 97,2 | 7 |
| principiante | non_ne_compra | 49,5 | 48,7 | 1,8 | 5,19 | 2,2 | 20,1 | 78 | 186 | 37,6 | 0 | 47,3 | 36 | 63,4 | 3 | 40,8 | 8 |
| principiante | le_compra | 54 | 44,7 | 1,3 | 5,34 | 1,9 | 21,5 | 83 | 261 | 39,9 | 0 | 47,4 | 36 | 68,5 | 5 | 51,6 | 8 |

### marcia_forzata

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 65,8 | 23,7 | 10,5 | 3,9 | 2,5 | 44,1 | 110 | 261 | 78,8 | 0 | 57 | 47 | 92,1 | 5 | 92,5 | 7 |
| metodico | per_riprendere | 65,8 | 23,6 | 10,5 | 3,9 | 2,5 | 44,1 | 110 | 261 | 78,7 | 0 | 57 | 47 | 92,1 | 5 | 92,7 | 7 |
| metodico | sempre | 61,4 | 28,4 | 10,2 | 3,93 | 2,4 | 39,6 | 109,5 | 261 | 79,9 | 0 | 52,7 | 42 | 91,8 | 5 | 85,8 | 8 |
| aggiratore | mai | 54,1 | 42,4 | 3,5 | 3,78 | 0,4 | 40,4 | 115 | 261 | 78,7 | 0 | 91,9 | 27,5 | 92,8 | 5 | 80,5 | 8 |
| aggiratore | per_riprendere | 54,1 | 42,4 | 3,5 | 3,78 | 0,4 | 40,4 | 115 | 261 | 78,7 | 0 | 91,9 | 28 | 92,8 | 5 | 80,3 | 8 |
| aggiratore | sempre | 56 | 36,2 | 7,7 | 3,69 | 1,4 | 38,7 | 116 | 261 | 74,3 | 0 | 90,2 | 28 | 97,4 | 5 | 66 | 8 |
| manovriero | mai | 69,1 | 22,3 | 8,6 | 3,08 | 1,9 | 62,3 | 102 | 261 | 78,1 | 0 | 52 | 38 | 94,8 | 5 | 97,5 | 7 |
| manovriero | per_riprendere | 69,1 | 22,3 | 8,6 | 3,08 | 1,9 | 62,3 | 102 | 261 | 78,1 | 0 | 52 | 38 | 94,8 | 5 | 97,5 | 7 |
| manovriero | sempre | 66,2 | 25,9 | 7,9 | 3,08 | 2,5 | 62,4 | 102 | 261 | 81,2 | 0 | 48,2 | 33 | 96,6 | 5 | 94,8 | 7 |
| principiante | mai | 49,3 | 48,9 | 1,8 | 5,16 | 2,2 | 20,1 | 79 | 185,5 | 38,4 | 0 | 48,1 | 36 | 63,3 | 3 | 39,5 | 8 |
| principiante | per_riprendere | 49,3 | 48,9 | 1,8 | 5,16 | 2,2 | 20,1 | 79 | 185,5 | 38,4 | 0 | 48,1 | 36 | 63,3 | 3 | 39,5 | 8 |
| principiante | sempre | 44,3 | 54,4 | 1,3 | 5,17 | 1,7 | 17,3 | 63 | 172 | 34,7 | 0 | 47,5 | 34 | 59,7 | 2 | 25,2 | 8 |

### acquisizioni

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 66,6 | 25,2 | 8,2 | 4 | 1,4 | 44,9 | 106,5 | 261 | 78,6 | 0 | 55,9 | 46 | 78 | 5 | 97 | 7 |
| metodico | tutte | 65,7 | 23,5 | 10,8 | 3,79 | 2,5 | 44,2 | 114 | 261 | 78,7 | 0 | 56,9 | 48 | 91,9 | 5 | 92 | 7 |
| metodico | tre | 66,4 | 23,6 | 10 | 3,95 | 2,7 | 44,1 | 109 | 261 | 78 | 0 | 57,7 | 47 | 93,3 | 5 | 92 | 7 |
| metodico | stazioni_e_staffette | 69,4 | 21,3 | 9,4 | 4 | 1,8 | 44,8 | 107,5 | 261 | 76,3 | 0 | 60 | 48 | 93,6 | 5 | 97,5 | 7 |
| metodico | corpo_permanente | 68,6 | 23,3 | 8,1 | 4,05 | 1,6 | 44,7 | 107 | 261 | 77,2 | 0 | 57,9 | 47 | 81 | 5 | 98,5 | 7 |
| metodico | ferro_ordinario | 68 | 24,2 | 7,9 | 4,04 | 1,5 | 44,2 | 104 | 261 | 77,7 | 0 | 57 | 46 | 80,3 | 5 | 97,5 | 7 |
| metodico | carico_animale | 68,3 | 23,6 | 8,1 | 4,03 | 2 | 44,8 | 104 | 261 | 77,3 | 0 | 57,9 | 47 | 80,2 | 5 | 97,5 | 7 |
| metodico | cavalleria_montata | 68 | 21,7 | 10,2 | 4 | 1,4 | 44,3 | 112 | 261 | 78,4 | 0 | 55,1 | 46 | 79,6 | 5 | 98,5 | 7 |
| principiante | nessuna | 49,1 | 48,8 | 2,1 | 5,13 | 2,5 | 20,2 | 79 | 197 | 37,1 | 0 | 46,8 | 36 | 60,3 | 3 | 43,5 | 8 |
| principiante | tutte | 52,3 | 46 | 1,7 | 5,36 | 2,4 | 20,6 | 76 | 175,5 | 37,7 | 0 | 50,2 | 37 | 76,1 | 3 | 39 | 9 |
| principiante | tre | 51,9 | 46,1 | 2 | 5,26 | 2,2 | 21,6 | 81 | 183 | 38,3 | 0 | 49,7 | 37 | 75,2 | 3 | 41,5 | 9 |
| principiante | stazioni_e_staffette | 51,6 | 46,9 | 1,5 | 5,23 | 2,7 | 20,7 | 81 | 171,5 | 36,9 | 0 | 50,1 | 37 | 73,3 | 3 | 38 | 8 |
| principiante | corpo_permanente | 49 | 48,9 | 2,1 | 5,13 | 2,6 | 20,2 | 79 | 196 | 36,9 | 0 | 46,8 | 36 | 60,1 | 3 | 43 | 8 |
| principiante | ferro_ordinario | 49,1 | 48,8 | 2 | 5,13 | 2,5 | 20,2 | 79 | 197 | 36,9 | 0 | 46,9 | 36 | 60,3 | 3 | 43,5 | 8 |
| principiante | carico_animale | 48,8 | 49,6 | 1,7 | 5,16 | 2,6 | 20,5 | 78 | 190,5 | 39,3 | 0 | 48,3 | 36 | 63,4 | 3 | 41,5 | 8 |
| principiante | cavalleria_montata | 49,1 | 48,8 | 2 | 5,13 | 2,5 | 20,2 | 79 | 197 | 36,9 | 0 | 46,9 | 36 | 60,3 | 3 | 43,5 | 8 |

### rinforzare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 65,8 | 23,4 | 10,9 | 3,89 | 2,6 | 44 | 109 | 261 | 78,8 | 0 | 57,3 | 48 | 92,1 | 5 | 91,7 | 7 |
| metodico | chi_resta | 65,8 | 23,7 | 10,5 | 3,9 | 2,5 | 44,1 | 110 | 261 | 78,8 | 0 | 57 | 47 | 92,1 | 5 | 92,5 | 7 |
| principiante | mai | 49,3 | 48,9 | 1,8 | 5,16 | 2,2 | 20,1 | 79 | 185,5 | 38,4 | 0 | 48,1 | 36 | 63,3 | 3 | 39,5 | 8 |
| principiante | chi_resta | 49,8 | 48,4 | 1,7 | 5,17 | 2,3 | 20,2 | 80 | 188 | 38,7 | 0 | 48 | 36 | 62,5 | 3 | 42 | 8 |
| difende_fermo | mai | 62,6 | 28,8 | 8,6 | 3,83 | 2 | 44,1 | 111 | 261 | 80,1 | 0 | 50,3 | 44 | 77,8 | 5 | 90,7 | 8 |
| difende_fermo | chi_resta | 63 | 27,8 | 9,2 | 3,83 | 2,5 | 44,1 | 110 | 261 | 80,2 | 0 | 52,4 | 44 | 77,4 | 5 | 91 | 8 |

### fortificare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 65,8 | 23,7 | 10,5 | 3,9 | 2,5 | 44,1 | 110 | 261 | 78,8 | 0 | 57 | 47 | 92,1 | 5 | 92,5 | 7 |
| metodico | una_per_inverno | 65,6 | 24,3 | 10,1 | 3,92 | 2,3 | 43,7 | 107 | 261 | 78,6 | 0 | 58,6 | 46 | 96,6 | 5 | 90,8 | 7 |
| prudente | mai | 47,5 | 27,5 | 4,6 | 2,88 | 3,3 | 34,6 | 130,5 | 261 | 88 | 0 | 35,5 | 23 | 43 | 5 | 52,3 | 8 |
| prudente | una_per_inverno | 47,5 | 26,1 | 4,1 | 3,11 | 1,7 | 33,8 | 127 | 179 | 87,4 | 0 | 37,5 | 23 | 48,4 | 3 | 42,8 | 9 |
| difende_fermo | mai | 60,6 | 28,6 | 10,8 | 3,66 | 2,5 | 43,5 | 109 | 261 | 81,5 | 0 | 50,5 | 46 | 54,8 | 5 | 90,3 | 7 |
| difende_fermo | una_per_inverno | 63 | 27,8 | 9,2 | 3,83 | 2,5 | 44,1 | 110 | 261 | 80,2 | 0 | 52,4 | 44 | 77,4 | 5 | 91 | 8 |

### presidiare_la_fortezza

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| difende_fermo | la_sola_guarnigione | 61 | 30,8 | 8,2 | 4,06 | 2,9 | 43,1 | 105,5 | 261 | 80,3 | 0 | 52,9 | 46 | 55,4 | 5 | 85,5 | 7 |
| difende_fermo | un_gruppo_dentro | 63,7 | 27,5 | 8,7 | 3,86 | 2,7 | 44,3 | 112 | 261 | 80,2 | 0 | 52,6 | 44,5 | 76,1 | 5 | 93 | 8 |

### assediare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | assalta | 67,2 | 23,4 | 9,4 | 3,98 | 2,8 | 44,1 | 109,5 | 261 | 77,2 | 0 | 58,9 | 45 | 93,1 | 5 | 95 | 7 |
| metodico | blocca | 66,4 | 23,6 | 10 | 3,95 | 2,7 | 44,1 | 109 | 261 | 78 | 0 | 57,7 | 47 | 93,3 | 5 | 92 | 7 |
| manovriero | assalta | 69,9 | 22,7 | 7,5 | 3,15 | 1,8 | 60,9 | 102 | 261 | 78,1 | 0 | 53 | 36 | 94,8 | 5 | 97,5 | 7 |
| manovriero | blocca | 68,6 | 22,7 | 8,7 | 3,08 | 1,8 | 62,2 | 100 | 261 | 79,2 | 0 | 51,8 | 39 | 94,2 | 5 | 98 | 7 |
| principiante | assalta | 49,1 | 48,8 | 2,1 | 5,13 | 2,5 | 20,2 | 79 | 197 | 37,1 | 0 | 46,8 | 36 | 60,3 | 3 | 43,5 | 8 |
| principiante | blocca | 49,2 | 49 | 1,8 | 5,07 | 2,6 | 20,3 | 79,5 | 180 | 39,1 | 0 | 47,2 | 38 | 63,5 | 3 | 38 | 8 |

### partita_lunga

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | media | 71,3 | 17,4 | 11,3 | 4,57 | 3,2 | 49,9 | 283 | 0 | 89 | 0 | 68,3 | 56 | 90,5 | 15 | 100 | 7 |
| metodico | facile | 71,4 | 18,7 | 9,9 | 4,05 | 1,5 | 47 | 286,5 | 0 | 92,9 | 0 | 47,8 | 43 | 89 | 15 | 100 | 5 |
| prudente | media | 36 | 38,8 | 16 | 2,39 | 18 | 41,1 | 598,5 | 421,5 | 96,3 | 0,6 | 41 | 34 | 45 | 7 | 97 | 9 |
| prudente | facile | 33,7 | 40,6 | 19,2 | 2,13 | 23,9 | 40,9 | 766,5 | 284,5 | 96,6 | 1,7 | 28,8 | 34 | 39,4 | 9,5 | 97 | 8 |
| manovriero | media | 73 | 17,5 | 9,5 | 3,65 | 1,7 | 69,5 | 246,5 | 0 | 90,2 | 0 | 64,6 | 46 | 94,1 | 15 | 99 | 7 |
| manovriero | facile | 76,1 | 14 | 9,9 | 3,09 | 2,1 | 64,6 | 248 | 0 | 92,3 | 0 | 40,4 | 37 | 93,6 | 15 | 100 | 5 |
| principiante | media | 40,7 | 52,9 | 6,4 | 5,87 | 3,3 | 17 | 205 | 241,5 | 41,1 | 0 | 44,5 | 37 | 65 | 8 | 74 | 10 |
| principiante | facile | 70,6 | 18,1 | 11,2 | 5,77 | 1,6 | 25,4 | 602 | 0 | 67,5 | 0 | 31 | 33 | 87,9 | 15 | 100 | 6 |
| difende_fermo | media | 65 | 24,3 | 10,7 | 4,55 | 2,2 | 51,1 | 284 | 0 | 90,3 | 0 | 61,6 | 52 | 71,6 | 15 | 100 | 8 |
| difende_fermo | facile | 72,3 | 18,1 | 9,6 | 3,92 | 2,1 | 47 | 278 | 0 | 93,2 | 0 | 44,7 | 41 | 76,8 | 15 | 100 | 6 |

### passaggio

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | rinvia | 68,8 | 19,4 | 11,8 | 4,31 | 2,9 | 47,5 | 215 | 306 | 86,9 | 0 | 62,6 | 50 | 92,6 | 10 | 100 | 7 |
| metodico | passa | 71 | 17,4 | 11,5 | 4,17 | 3,2 | 51,2 | 255 | 304 | 85,9 | 0 | 63,3 | 49 | 94 | 10 | 100 | 8 |
| metodico | passa_e_si_ferma | 70,8 | 19 | 10,2 | 4,39 | 2,2 | 47,4 | 209 | 304 | 86,5 | 0 | 62,8 | 49 | 93 | 10 | 100 | 7,5 |
| principiante | rinvia | 44,3 | 51,8 | 3,9 | 5,86 | 2,4 | 17,8 | 158,5 | 306 | 39,9 | 0 | 50,8 | 38 | 72,8 | 7 | 72 | 10 |
| principiante | passa | 43,3 | 52,5 | 4,2 | 5,83 | 2,3 | 17,6 | 136,5 | 304 | 42 | 0 | 48,7 | 37 | 73,5 | 7 | 68,5 | 10 |
| principiante | passa_e_si_ferma | 44,3 | 51,8 | 3,9 | 5,86 | 2,4 | 17,8 | 158,5 | 304 | 39,9 | 0 | 50,8 | 38 | 72,8 | 7 | 72 | 10 |
| difende_fermo | rinvia | 62,9 | 24,8 | 12,3 | 4,37 | 2,8 | 48,4 | 204 | 306 | 88,2 | 0 | 54,5 | 48 | 66,6 | 10 | 100 | 8 |
| difende_fermo | passa | 64,8 | 24,1 | 11,1 | 4,33 | 3,3 | 53,1 | 254,5 | 304 | 84,8 | 0 | 59,2 | 48 | 68,5 | 10 | 99,5 | 8 |
| difende_fermo | passa_e_si_ferma | 62,9 | 25,5 | 11,6 | 4,37 | 3 | 49,2 | 213,5 | 304 | 87,6 | 0 | 58,1 | 48 | 68,6 | 10 | 99,5 | 8 |

### regno_lontano

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % | anni con due fronti % | giornate di guerra | contrattacchi respinti % | territori dopo l'ultimo anno | regni vinti % | anno del regno vinto |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | macchine | 71,3 | 17,4 | 11,3 | 4,57 | 3,2 | 49,9 | 283 | 0 | 89 | 0 | 68,3 | 56 | 90,5 | 15 | 100 | 7 |
| metodico | tiratori | 70,7 | 17,9 | 11,4 | 4,64 | 3 | 50,1 | 289 | 0 | 90,2 | 0 | 68,7 | 55 | 89 | 15 | 100 | 7 |
| metodico | carico | 70,4 | 19,5 | 10,1 | 4,66 | 2,2 | 50,6 | 306,5 | 0 | 90,2 | 0 | 66,3 | 55 | 80,8 | 15 | 100 | 7 |
| metodico | staffette | 71,2 | 20,5 | 8,3 | 4,72 | 1,5 | 49,1 | 292 | 0 | 88,8 | 0 | 67,1 | 52 | 76,6 | 15 | 100 | 7 |
| metodico | uomini | 71 | 18,6 | 10,4 | 4,73 | 2 | 49,4 | 275,5 | 0 | 88,9 | 0 | 69,5 | 56 | 88,8 | 15 | 100 | 7 |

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

