# Rapporto di bilanciamento

Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). Codice al commit `4d0633a+modifiche`, valori 0.19.0, modalità a sciami. Piano: 11 profili per 200 semi per 10 anni nel tronco, 15 bivi; 9900 corse in tutto. Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.

Le percentuali delle campagne sono sul numero delle campagne aperte; quelle delle battaglie sulle battaglie concluse. «Decise» sono le campagne finite per presa o per annientamento. Le forze sono in atomi delle formazioni armate, le unità sono le formazioni armate.

## Come finiscono le campagne, per profilo

| profilo | campagne | vinte % | perse % | inverno % | richiamo % | vinte per presa % | perse per presa % | giornate (mediana) | giornate delle decise | ferme |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 2000 | 77,1 | 9,4 | 13,5 | 0 | 21,9 | 9,4 | 33 | 25 | 0 |
| diretto | 2000 | 45,1 | 53,4 | 1,4 | 0 | 23,8 | 53,4 | 24 | 24 | 0 |
| attendista | 2000 | 19,6 | 39,7 | 40,8 | 0 | 0 | 39,7 | 25 | 19 | 0 |
| difensore | 2000 | 20 | 0 | 80 | 0 | 0 | 0 | 90 | 17,5 | 0 |
| aggiratore | 2000 | 53,8 | 33,2 | 13,1 | 0 | 22,2 | 33,2 | 22 | 20 | 0 |
| prudente | 2000 | 66,7 | 25,4 | 8 | 0 | 18,3 | 25,4 | 32,5 | 29 | 0 |
| manovriero | 2000 | 75,8 | 8,3 | 15,8 | 0 | 23,2 | 8,3 | 28 | 23 | 0 |
| principiante | 2000 | 95,7 | 2,6 | 1,7 | 0 | 49 | 2,6 | 24 | 24 | 0 |
| distratto | 2000 | 75,2 | 15,3 | 9,5 | 0 | 21,8 | 15,3 | 26 | 24 | 0 |
| ordini_per_dodici_giornate | 2000 | 6,7 | 3,3 | 90 | 0 | 0 | 3,3 | 90 | 9 | 0 |
| specchio | 2000 | 79,9 | 0 | 20,1 | 0 | 26,6 | 0 | 19 | 15 | 0 |

## Le battaglie, per profilo

| profilo | battaglie per anno | anni senza battaglie % | vinte % | cercate dal giocatore % | cercate dall'avversario % | senza un colpo | senza un colpo % | non concluse | chiuse per stallo | giri (mediana) | perdite proprie | perdite avversarie |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1,43 | 17,3 | 78,9 | 50,1 | 33,3 | 0 | 0 | 0 | 0 | 12 | 10,2 | 12,28 |
| diretto | 1,54 | 37,1 | 62,7 | 47,9 | 43,9 | 0 | 0 | 0 | 0 | 14 | 11,09 | 12,65 |
| attendista | 1,06 | 42,4 | 85,3 | 23,6 | 51,3 | 0 | 0 | 0 | 0 | 15 | 13,45 | 14,91 |
| difensore | 0,9 | 50 | 77,8 | 0 | 100 | 0 | 0 | 0 | 0 | 15 | 14,56 | 13,56 |
| aggiratore | 1,22 | 36,2 | 68,4 | 41 | 37,9 | 0 | 0 | 0 | 0 | 13 | 11,56 | 13,13 |
| prudente | 1,51 | 15,1 | 64,6 | 53,2 | 43,4 | 0 | 0 | 0 | 0 | 14 | 11,64 | 13,06 |
| manovriero | 1,31 | 18,1 | 88,3 | 47,3 | 34,7 | 0 | 0 | 0 | 0 | 13 | 10,8 | 13,18 |
| principiante | 3,27 | 10,1 | 28 | 83,8 | 7,9 | 0 | 0 | 0 | 0 | 11 | 7,43 | 7,11 |
| distratto | 1,51 | 16,9 | 73,4 | 50,1 | 32,5 | 0 | 0 | 0 | 0 | 12 | 10,32 | 12,35 |
| ordini_per_dodici_giornate | 1,03 | 30,1 | 25,7 | 9,7 | 54,9 | 0 | 0 | 0 | 0 | 11 | 8,85 | 10,36 |
| specchio | 1,87 | 6,7 | 62,5 | 33,9 | 37,5 | 0 | 0 | 0 | 0 | 15 | 9,79 | 11,23 |

## I quartieri generali, per profilo

| profilo | aperture col QG avversario scoperto | prese senza battaglia | occupazioni del proprio QG ogni 100 campagne | di cui respinte % | giornate col proprio QG scoperto | giornate accanto al QG avversario | attese | attese % delle campagne | attese senza battaglia % | attese finite con l'inverno % | giornate fronte a fronte |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 0 | 380 | 9,8 | 3,6 | 15,31 | 2,11 | 0 | 0 | – | – | 8,84 |
| diretto | 0 | 303 | 53,5 | 0,1 | 19,05 | 2,15 | 0 | 0 | – | – | 8,28 |
| attendista | 0 | 0 | 39,9 | 0,4 | 39,95 | 28,49 | 794 | 39,7 | 92,3 | 100 | 33,7 |
| difensore | 0 | 0 | 0 | – | 0 | 0 | 0 | 0 | – | – | 1,1 |
| aggiratore | 0 | 335 | 34,2 | 2,5 | 25,11 | 1,49 | 0 | 0 | – | – | 8,11 |
| prudente | 0 | 156 | 25,9 | 1,5 | 12,26 | 3,06 | 0 | 0 | – | – | 12,22 |
| manovriero | 0 | 404 | 8,7 | 2,9 | 13,17 | 1,65 | 1 | 0,1 | 100 | 100 | 7,91 |
| principiante | 0 | 553 | 2,7 | 3,7 | 15 | 5,48 | 1 | 0,1 | 0 | 0 | 12,42 |
| distratto | 0 | 348 | 16,1 | 2,8 | 14,91 | 1,99 | 0 | 0 | – | – | 9,38 |
| ordini_per_dodici_giornate | 0 | 0 | 3,3 | 0 | 37,57 | 65,28 | 1602 | 80,1 | 83,3 | 100 | 71,89 |
| specchio | 0 | 465 | 0 | – | 17,51 | 0,67 | 0 | 0 | – | – | 18,26 |

Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale avversario, senza entrarvi, per almeno 30 chiusure di giornata. È «senza battaglia» se finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.

## I due regni dopo l'ultimo anno, per profilo

| profilo | forze proprie al primo anno | dopo l'ultimo | unità | forze avversarie al primo anno | dopo l'ultimo | unità | rapporto di forze sul fronte | reclutato per anno | anni con scioglimenti % | sciolto per anno | anni con scioglimenti avversari % | sciolto per anno (avversario) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 | 155 | 5 | 88 | 139,5 | 13 | 3,825 | 23,33 | 0 | 0 | 0 | 0 |
| diretto | 68 | 198 | 7 | 88 | 165 | 16 | 2,55 | 28,89 | 0 | 0 | 0 | 0 |
| attendista | 68 | 183,5 | 4,5 | 88 | 175 | 15 | 2,44 | 25,69 | 0 | 0 | 0 | 0 |
| difensore | 68 | 183 | 4 | 88 | 185 | 13 | 2,62 | 24,6 | 0 | 0 | 0 | 0 |
| aggiratore | 68 | 225 | 5 | 88 | 182,5 | 15 | 3,65 | 29,47 | 0 | 0 | 0 | 0 |
| prudente | 68 | 214 | 5 | 88 | 141,5 | 14 | 3,62 | 31,88 | 0 | 0 | 0 | 0 |
| manovriero | 68 | 141 | 5 | 88 | 138,5 | 13 | 3,38 | 21,34 | 0 | 0 | 0 | 0 |
| principiante | 68 | 199,5 | 10 | 88 | 130,5 | 16,5 | 3,125 | 36,73 | 0 | 0 | 0 | 0 |
| distratto | 68 | 140,5 | 5 | 88 | 133 | 14 | 3,18 | 22,46 | 0 | 0 | 0 | 0 |
| ordini_per_dodici_giornate | 68 | 217 | 17 | 88 | 198 | 16 | 2,45 | 22,73 | 0 | 0 | 0 | 0 |
| specchio | 68 | 125 | 10 | 88 | 105 | 18 | 2,15 | 23,39 | 0 | 0 | 0 | 0 |

Il rapporto di forze sul fronte è la mediana, sulle campagne, degli atomi armati partiti divisi per quelli che il regno avversario aveva su quel fronte.

## La crescita delle forze, anno per anno

Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 / 88 | 94 / 83 | 100 / 98,5 | 116 / 103,5 | 125 / 105 | 133 / 110 | 135 / 115 | 144 / 124 | 147 / 127 | 151,5 / 134 |
| diretto | 68 / 88 | 100 / 82 | 122 / 116 | 142 / 136 | 160 / 162 | 168 / 173 | 179 / 169,5 | 184 / 169,5 | 195 / 176,5 | 189 / 164,5 |
| attendista | 68 / 88 | 88 / 108 | 108 / 102 | 123 / 132 | 137 / 130 | 151 / 150 | 166 / 162 | 173 / 163 | 181 / 168,5 | 178 / 173 |
| difensore | 68 / 88 | 88 / 108 | 108 / 128 | 128 / 148 | 154 / 174 | 174 / 194 | 182 / 207 | 167 / 195 | 156 / 163 | 167 / 170 |
| aggiratore | 68 / 88 | 96 / 82 | 116 / 102 | 141,5 / 121 | 159,5 / 136 | 175 / 150,5 | 188 / 157 | 199 / 167 | 208 / 173 | 217 / 177,5 |
| prudente | 68 / 88 | 95 / 82 | 112 / 99 | 132 / 110 | 148 / 108 | 167 / 115 | 186 / 127 | 190 / 141 | 197 / 136 | 209 / 139,5 |
| manovriero | 68 / 88 | 94 / 83 | 93 / 98 | 113,5 / 104 | 117 / 105 | 125,5 / 112 | 131 / 120 | 135 / 127 | 140 / 129,5 | 142 / 132 |
| principiante | 68 / 88 | 91 / 89,5 | 114 / 102 | 129,5 / 106 | 143 / 112 | 156 / 116 | 170 / 120 | 176,5 / 120 | 183 / 124 | 192 / 128,5 |
| distratto | 68 / 88 | 88 / 83 | 98 / 95,5 | 107 / 99 | 114 / 103 | 118 / 107 | 125 / 113 | 130 / 118 | 131,5 / 123 | 135 / 126 |
| ordini_per_dodici_giornate | 68 / 88 | 83 / 107 | 95 / 102 | 112 / 128 | 128 / 138 | 143 / 157 | 164 / 177 | 175 / 174 | 201 / 182 | 221 / 190 |
| specchio | 68 / 88 | 74 / 90 | 78 / 85 | 72 / 100 | 78 / 97 | 99 / 98 | 107 / 93 | 105 / 78 | 109 / 88 | 125 / 90 |

Campagne vinte e perse, per cento, anno per anno.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 100 / 0 | 93 / 7 | 93,5 / 0 | 76 / 1 | 77 / 3,5 | 77 / 7 | 71 / 13 | 64 / 18,5 | 65 / 22,5 | 54,5 / 21,5 |
| diretto | 91 / 9 | 33,5 / 66,5 | 30,5 / 69,5 | 46,5 / 53,5 | 31 / 69 | 43 / 57 | 51,5 / 44,5 | 24 / 75,5 | 49,5 / 48,5 | 51 / 41 |
| attendista | 24,5 / 0,5 | 36 / 16 | 11,5 / 43,5 | 23,5 / 42,5 | 4 / 60 | 9 / 52,5 | 23,5 / 41 | 18,5 / 49 | 26 / 45 | 19 / 47 |
| difensore | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 100 / 0 | 100 / 0 | 0 / 0 |
| aggiratore | 99,5 / 0,5 | 73 / 27 | 58,5 / 28,5 | 28 / 56,5 | 55 / 41 | 44,5 / 30,5 | 45,5 / 41 | 42,5 / 39 | 45 / 34,5 | 46 / 33,5 |
| prudente | 100 / 0 | 64 / 34 | 89 / 4,5 | 59,5 / 38,5 | 57,5 / 38 | 50 / 41,5 | 58 / 37,5 | 68,5 / 16 | 60,5 / 28,5 | 59,5 / 15 |
| manovriero | 100 / 0 | 97,5 / 2,5 | 80,5 / 0 | 73 / 1 | 73 / 2,5 | 78 / 10 | 62,5 / 13 | 66,5 / 18,5 | 67 / 19,5 | 60,5 / 16,5 |
| principiante | 99,5 / 0,5 | 96,5 / 3,5 | 93 / 7 | 96,5 / 3,5 | 96 / 3 | 97 / 2,5 | 95 / 2 | 95 / 2 | 95 / 0,5 | 93,5 / 1,5 |
| distratto | 97 / 2 | 93 / 7 | 91,5 / 4 | 76 / 9,5 | 81 / 9,5 | 70,5 / 18 | 60,5 / 28 | 64 / 22 | 67,5 / 22 | 50,5 / 31,5 |
| ordini_per_dodici_giornate | 0 / 0 | 66,5 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 33 | 0 / 0 | 0 / 0 | 0 / 0 |
| specchio | 66,5 / 0 | 100 / 0 | 100 / 0 | 66,5 / 0 | 66,5 / 0 | 100 / 0 | 66,5 / 0 | 66,5 / 0 | 66,5 / 0 | 100 / 0 |

## I fronti

### guado

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 496 | 72 | 12,5 | 15,5 | 31 | 1,43 | 9,1 | 83 | 4,015 |
| diretto | 667 | 28,6 | 68,5 | 2,8 | 20 | 1,67 | 29,8 | 53,1 | 2,55 |
| attendista | 667 | 21,7 | 37,5 | 40,8 | 24 | 1,05 | 47,4 | 80 | 2,42 |
| difensore | 267 | 0 | 0 | 100 | 90 | 0,75 | 25,1 | 0 | 2,57 |
| aggiratore | 617 | 45,7 | 37,8 | 16,5 | 20 | 1,38 | 30,6 | 71,5 | 3,85 |
| prudente | 505 | 53,9 | 43,2 | 3 | 23 | 1,41 | 16,6 | 67 | 3,84 |
| manovriero | 495 | 67,5 | 13,5 | 19 | 26 | 1,37 | 11,1 | 90,7 | 3,78 |
| principiante | 678 | 97,9 | 1,6 | 0,4 | 24 | 3,56 | 5,8 | 30,2 | 3,235 |
| distratto | 704 | 73,7 | 16,9 | 9,4 | 26 | 1,61 | 8,5 | 75,8 | 3,36 |
| ordini_per_dodici_giornate | 667 | 9,9 | 0 | 90,1 | 90 | 1,4 | 10 | 35,6 | 2,3 |
| specchio | 667 | 79,9 | 0 | 20,1 | 15 | 2,2 | 10 | 72,7 | 2,15 |

### istmo

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 771 | 79,2 | 11,2 | 9,6 | 28 | 1,6 | 16,1 | 74,4 | 3,62 |
| diretto | 667 | 68,1 | 31,9 | 0 | 28 | 2,02 | 29,4 | 70,5 | 2,45 |
| attendista | 667 | 16,3 | 29,7 | 54 | 90 | 1,31 | 30,7 | 89,6 | 2,4 |
| difensore | 1067 | 37,5 | 0 | 62,5 | 90 | 1,5 | 25 | 87,5 | 2,62 |
| aggiratore | 734 | 56,7 | 35,7 | 7,6 | 24 | 1,25 | 38,7 | 72,3 | 3,56 |
| prudente | 649 | 73,3 | 12,2 | 14,5 | 40 | 1,59 | 21,9 | 72,4 | 3,49 |
| manovriero | 732 | 76,6 | 7,8 | 15,6 | 28 | 1,44 | 14,6 | 83 | 3,09 |
| principiante | 692 | 95,4 | 0,4 | 4,2 | 22 | 3,54 | 11 | 24,4 | 3 |
| distratto | 609 | 74,4 | 14 | 11,7 | 26 | 1,62 | 16,3 | 70,1 | 2,9 |
| ordini_per_dodici_giornate | 667 | 0 | 0 | 100 | 90 | 0,3 | 70 | 33 | 2,45 |
| specchio | 667 | 69,9 | 0 | 30,1 | 26 | 1,8 | 10 | 61,2 | 1,89 |

### pianura_lunga

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 733 | 78,3 | 5,5 | 16,2 | 37 | 1,27 | 24,1 | 81,9 | 3,67 |
| diretto | 666 | 38,7 | 59,8 | 1,5 | 24 | 0,92 | 52,1 | 62,8 | 2,6 |
| attendista | 666 | 20,6 | 52 | 27,5 | 22 | 0,82 | 49,1 | 85,1 | 2,52 |
| difensore | 666 | 0 | 0 | 100 | 90 | 0 | 100 | – | 2,62 |
| aggiratore | 649 | 58,1 | 26 | 15,9 | 22 | 1,04 | 38,8 | 59,4 | 3,64 |
| prudente | 846 | 69,1 | 24,8 | 6 | 33 | 1,52 | 8,9 | 57 | 3,52 |
| manovriero | 773 | 80,5 | 5,6 | 14 | 31 | 1,16 | 25,7 | 92,7 | 3,38 |
| principiante | 630 | 93,7 | 6 | 0,3 | 25 | 2,66 | 13,8 | 30 | 3,22 |
| distratto | 687 | 77,3 | 15 | 7,7 | 28 | 1,32 | 26,1 | 74,1 | 3,29 |
| ordini_per_dodici_giornate | 666 | 10,1 | 9,9 | 80 | 90 | 1,4 | 10,1 | 14,3 | 2,59 |
| specchio | 666 | 89,9 | 0 | 10,1 | 15 | 1,6 | 0 | 50 | 2,68 |

## Lo specchio: i fronti a forze pari e a condotta pari

Una campagna sola per riga di dati: le stesse forze alle due parti, e alle due parti la condotta dell'avversario del gioco. Dice se una mappa è vinta o persa in partenza, tolte l'abilità e le forze.

| mappa | campagne | vince la parte del giocatore % | vince la parte dell'avversario % | inverno % | senza battaglie % | giornate (mediana) | battaglie vinte dalla parte del giocatore % |
|---|---|---|---|---|---|---|---|
| fronte_guado | 300 | 48 | 8 | 44 | 29,7 | 39 | 56,2 |
| fronte_istmo | 300 | 35,3 | 3,3 | 61,3 | 28,3 | 90 | 57,6 |
| fronte_pianura_lunga | 300 | 47 | 6,3 | 46,7 | 43,3 | 41 | 49,2 |

## Chi gioca: quanto ordina e che cosa sbaglia

| profilo | ordini per campagna | giornate con marce | giornate chiuse col comando | gruppi dimenticati | marce sbagliate | riunioni | richiami impediti | giornate senza provviste | gruppi rientrati in patria ogni 100 campagne |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 122,83 | 19,83 | 0 | 0 | 0 | 1,35 | 0 | 12,5 | 5,7 |
| diretto | 87,64 | 8 | 0 | 0 | 0 | 1,29 | 0 | 9,03 | 28,2 |
| attendista | 173,06 | 11,45 | 0 | 0 | 0 | 1,57 | 0 | 34,46 | 5,2 |
| difensore | 225,2 | 0 | 0 | 0 | 0 | 1,6 | 0 | 2,3 | 0 |
| aggiratore | 105,62 | 14,88 | 0 | 0 | 0 | 1,45 | 0 | 10,35 | 17,1 |
| prudente | 136,55 | 10,33 | 0 | 0 | 0 | 1,61 | 0 | 13,48 | 1,7 |
| manovriero | 117,06 | 18,34 | 0 | 0 | 0 | 1,15 | 0 | 11,32 | 3,8 |
| principiante | 138,2 | 18,28 | 16,06 | 24,54 | 1,5 | 0 | 0 | 22,32 | 34,8 |
| distratto | 98,51 | 17,64 | 11,77 | 13,45 | 0,88 | 1,31 | 0 | 12,72 | 10,3 |
| ordini_per_dodici_giornate | 96,85 | 10,77 | 71,26 | 0 | 0 | 0 | 0 | 110,87 | 50 |
| specchio | 185,45 | 12,9 | 0 | 0 | 0 | 0 | 0 | 31,69 | 20,1 |

## Le notizie

Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.

| arrivo | notizie | contengono il vero % | ampiezza media | scarto medio dal vero | livello medio |
|---|---|---|---|---|---|
| 1 | 66000 | 66,8 | 13,35 | 7,82 | 1,75 |
| 2 | 66000 | 87,7 | 13,07 | 3,63 | 1,86 |
| 3 | 66000 | 96,8 | 10,06 | 2,84 | 2,64 |
| 4 | 66000 | 100 | 9,88 | 2,68 | 2,72 |
| 5 | 66000 | 100 | 6,96 | 1,75 | 3,52 |

Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.

| profilo | fronte davvero più debole % |
|---|---|
| metodico | 95,1 |
| diretto | 36,6 |
| attendista | 32,1 |
| difensore | 76,7 |
| aggiratore | 91,5 |
| prudente | 92,5 |
| manovriero | 95,3 |
| principiante | 42,6 |
| distratto | 74,5 |
| ordini_per_dodici_giornate | 36,6 |
| specchio | 23,3 |

## I bivi

Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.

### fronte_del_terzo_anno

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | guado | 78,7 | 9,5 | 11,8 | 1,52 | 14 | 76,5 | 151 | 133,5 | 87 | 0 |
| metodico | istmo | 75,2 | 14,5 | 10,3 | 1,51 | 17,3 | 76,1 | 145,5 | 136 | 86,2 | 0 |
| metodico | pianura_lunga | 77,3 | 10,5 | 12,2 | 1,36 | 19,8 | 78,5 | 151 | 140 | 91,9 | 0 |
| diretto | guado | 40,9 | 58,5 | 0,6 | 1,44 | 41,1 | 60,4 | 181 | 182 | 37,5 | 0 |
| diretto | istmo | 58,2 | 40,6 | 1,2 | 1,55 | 33,9 | 65,2 | 203,5 | 147 | 31,8 | 0 |
| diretto | pianura_lunga | 38,3 | 60,4 | 1,3 | 1,43 | 40,4 | 60,8 | 186 | 184 | 39,7 | 0 |

### notizie

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | sceglie_il_piu_debole | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | non_le_ascolta | 73,4 | 19,8 | 6,8 | 1,6 | 18,9 | 69,8 | 135 | 124,5 | 28,4 | 0 |
| metodico | sceglie_il_piu_forte | 75,2 | 19,9 | 4,9 | 1,68 | 15,1 | 70,5 | 136,5 | 115,5 | 12 | 0 |
| metodico | sempre_lo_stesso_fronte | 73,4 | 12,3 | 14,3 | 1,59 | 16 | 78,2 | 148,5 | 134,5 | 73,4 | 0 |
| diretto | sceglie_il_piu_debole | 44,7 | 54,8 | 0,5 | 1,27 | 42,6 | 60,5 | 211 | 198 | 94,6 | 0 |
| diretto | non_le_ascolta | 46 | 52,6 | 1,4 | 1,53 | 36,8 | 63,2 | 198 | 165 | 35,6 | 0 |
| diretto | sceglie_il_piu_forte | 59,1 | 40,9 | 0 | 1,7 | 30,6 | 65,6 | 190,5 | 131 | 8,1 | 0 |
| diretto | sempre_lo_stesso_fronte | 42,1 | 56,6 | 1,3 | 1,34 | 43,7 | 59,8 | 210 | 211 | 62,5 | 0 |
| aggiratore | sceglie_il_piu_debole | 53,5 | 33,5 | 13 | 1,21 | 35,6 | 69,1 | 226,5 | 183,5 | 91,3 | 0 |
| aggiratore | non_le_ascolta | 62,6 | 28,7 | 8,7 | 1,51 | 27,8 | 70,8 | 214,5 | 134 | 29,7 | 0 |
| aggiratore | sceglie_il_piu_forte | 65,5 | 30,6 | 3,9 | 1,55 | 27,3 | 64,5 | 209 | 139,5 | 8,1 | 0 |
| aggiratore | sempre_lo_stesso_fronte | 42,2 | 43,5 | 14,3 | 1,38 | 35,6 | 68,2 | 200,5 | 194 | 63,5 | 0 |

### chi_resta_in_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuno | 73,5 | 14,3 | 12,2 | 1,49 | 14,2 | 74,4 | 146 | 146 | 94,1 | 0 |
| metodico | non_armata | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | riserva | 63,7 | 22 | 14,3 | 1,54 | 12,1 | 71,3 | 144 | 156,5 | 91,3 | 0 |
| diretto | nessuno | 46 | 52,6 | 1,4 | 1,53 | 36,8 | 63,2 | 198 | 165 | 35,6 | 0 |
| diretto | non_armata | 50,1 | 42,9 | 7 | 1,47 | 42,8 | 99 | 210,5 | 123,5 | 32,4 | 0 |
| diretto | riserva | 44,3 | 55,5 | 0,2 | 1,34 | 44,2 | 67,8 | 185 | 173,5 | 32,9 | 0 |

### che_cosa_reclutare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tutte | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | leggere | 84,8 | 9,2 | 6 | 1,57 | 16,4 | 78,9 | 154 | 129,5 | 95,1 | 0 |
| metodico | pesanti | 91 | 3,2 | 5,8 | 1,38 | 18,3 | 91,1 | 134 | 123 | 96 | 0 |
| metodico | cavalleria | 78 | 7,5 | 14,5 | 1,96 | 14,8 | 54,8 | 58,5 | 145 | 95,5 | 0 |
| metodico | nessuna | 53,8 | 25,4 | 20,8 | 1 | 40,6 | 53,6 | 4 | 225,5 | 92,4 | 0 |
| diretto | tutte | 46 | 52,6 | 1,4 | 1,53 | 36,8 | 63,2 | 198 | 165 | 35,6 | 0 |
| diretto | leggere | 46,8 | 53,2 | 0 | 1,7 | 39,6 | 45,6 | 185 | 210 | 38,5 | 0 |
| diretto | pesanti | 42,2 | 57,6 | 0,2 | 1,23 | 42,4 | 67,4 | 155 | 201,5 | 40,6 | 0 |
| diretto | cavalleria | 25,6 | 74,4 | 0 | 0,87 | 64,1 | 76,2 | 69 | 241 | 33,4 | 0 |
| diretto | nessuna | 45,1 | 54,9 | 0 | 0,5 | 68,1 | 45,8 | 4 | 238,5 | 44,5 | 0 |

### quando_spendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | subito | 78,4 | 8 | 13,6 | 1,44 | 17,6 | 80,2 | 158 | 141 | 95,2 | 0 |
| metodico | distribuito | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | tardi | 84,1 | 5,5 | 10,4 | 1,5 | 19,2 | 77,9 | 149,5 | 134 | 95,6 | 0 |

### addestrare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | addestra | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | non_addestra | 69,1 | 14 | 16,9 | 1,28 | 20,2 | 87,2 | 244,5 | 142 | 95,8 | 0 |

### come_muoversi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | dritta | 88,9 | 9,9 | 1,2 | 1,46 | 17,5 | 71,7 | 146,5 | 130,5 | 95,5 | 0 |
| metodico | aggira | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | difende | 10 | 0 | 90 | 0,9 | 60 | 77,8 | 195 | 192 | 76,7 | 0 |

### entrare_o_attendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | entra | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | attende | 33,3 | 12,8 | 53,9 | 1,28 | 10,4 | 70,2 | 128,5 | 155 | 89,4 | 0 |
| diretto | entra | 46 | 52,6 | 1,4 | 1,53 | 36,8 | 63,2 | 198 | 165 | 35,6 | 0 |
| diretto | attende | 6,6 | 47,4 | 46 | 1,12 | 53,7 | 75,9 | 167 | 199 | 32,3 | 0 |

### guardia_al_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 88,7 | 6,3 | 5 | 1,67 | 21,1 | 61,8 | 143,5 | 138 | 94,2 | 0 |
| metodico | una | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | due | 50 | 12,2 | 37,8 | 1,39 | 5,3 | 83,2 | 128 | 133,5 | 92,7 | 0 |
| diretto | nessuna | 46 | 52,6 | 1,4 | 1,53 | 36,8 | 63,2 | 198 | 165 | 35,6 | 0 |
| diretto | una | 45,3 | 53,9 | 0,8 | 1,51 | 37,2 | 66,5 | 193 | 166,5 | 35,9 | 0 |
| diretto | due | 38,4 | 61,4 | 0,2 | 1,16 | 47,9 | 86,6 | 191,5 | 158 | 38,7 | 0 |

### riprendere_il_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | torna | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | non_torna | 76,8 | 8,9 | 14,3 | 1,44 | 17,1 | 78,1 | 155 | 144,5 | 94,8 | 0 |
| diretto | torna | 47 | 51,7 | 1,3 | 1,53 | 37 | 62,9 | 198 | 165 | 35,6 | 0 |
| diretto | non_torna | 46 | 52,6 | 1,4 | 1,53 | 36,8 | 63,2 | 198 | 165 | 35,6 | 0 |

### quanti_gruppi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_riunisce | 90 | 2,3 | 7,7 | 2,31 | 16,7 | 40,1 | 147 | 136,5 | 95,6 | 0 |
| metodico | uno | 26,8 | 71,5 | 1,7 | 0,93 | 52,4 | 97,6 | 133 | 229 | 90 | 0 |
| metodico | due | 47,7 | 29,3 | 23 | 1,21 | 15,9 | 82,1 | 141,5 | 159 | 91,4 | 0 |
| metodico | tre | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| diretto | non_riunisce | 96,8 | 0,1 | 3,1 | 2,48 | 10,2 | 39,7 | 240 | 102 | 22,9 | 0 |
| diretto | uno | 46 | 52,6 | 1,4 | 1,53 | 36,8 | 63,2 | 198 | 165 | 35,6 | 0 |
| diretto | due | 66,2 | 33,2 | 0,6 | 1,59 | 25,3 | 62,3 | 226 | 140,5 | 30,1 | 0 |
| diretto | tre | 68,5 | 31,1 | 0,4 | 1,91 | 12,8 | 42 | 225,5 | 145 | 26,3 | 0 |

### ritirarsi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | a_meta_delle_forze | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | a_tre_quarti | 75,6 | 7,5 | 12,4 | 1,44 | 13,7 | 80,3 | 154 | 136 | 93,4 | 0 |

### riordinare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | riordina | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | non_riordina | 73,7 | 11,5 | 14,8 | 1,46 | 20,7 | 74,4 | 145 | 149,5 | 94,9 | 0 |

### resa_in_battaglia

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | di_serie | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | mai | 79,9 | 6,3 | 13,8 | 1,32 | 17,9 | 90,6 | 153 | 132,5 | 96,5 | 0 |
| metodico | a_un_quarto_delle_perdite | 73,9 | 12,4 | 13,7 | 1,68 | 15,4 | 59,4 | 150,5 | 151 | 94,1 | 0 |
| diretto | di_serie | 46 | 52,6 | 1,4 | 1,53 | 36,8 | 63,2 | 198 | 165 | 35,6 | 0 |
| diretto | mai | 50,2 | 48,1 | 1,7 | 1,4 | 31,3 | 82,3 | 195 | 152,5 | 36,2 | 0 |
| diretto | a_un_quarto_delle_perdite | 39,6 | 59 | 1,4 | 1,8 | 37,7 | 46,7 | 185,5 | 168 | 37,6 | 0 |

### come_combattere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tattico | 77 | 9 | 14 | 1,43 | 17,1 | 78,2 | 155 | 142,5 | 94,9 | 0 |
| metodico | manovriero | 75,4 | 11,2 | 13,4 | 1,48 | 16,9 | 75,6 | 150,5 | 144,5 | 95,1 | 0 |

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

