# Rapporto di bilanciamento

Prodotto da `scripts/bilanciamento.py` dai dati grezzi del motore delle corse (`StrumentoVerifica --corse`). Codice al commit `10f5f1b`, valori 0.20.0, modalità a sciami. Piano: 11 profili per 200 semi per 10 anni nel tronco, 15 bivi; 9900 corse in tutto. Ogni numero di questo rapporto viene da quelle righe, e da nessun'altra parte.

Le percentuali delle campagne sono sul numero delle campagne aperte; quelle delle battaglie sulle battaglie concluse. «Decise» sono le campagne finite per presa o per annientamento. Le forze sono in atomi delle formazioni armate, le unità sono le formazioni armate.

## Come finiscono le campagne, per profilo

| profilo | campagne | vinte % | perse % | inverno % | richiamo % | vinte per presa % | perse per presa % | giornate (mediana) | giornate delle decise | ferme |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1993 | 83,5 | 1,1 | 15,4 | 0 | 19 | 0,8 | 16 | 15 | 0 |
| diretto | 1933 | 74 | 19,9 | 6,2 | 0 | 52,6 | 10,8 | 19 | 19 | 0 |
| attendista | 2000 | 0 | 22,5 | 77,5 | 0 | 0 | 22,5 | 90 | 22 | 0 |
| difensore | 2000 | 0 | 3,3 | 96,7 | 0 | 0 | 3,3 | 90 | 22 | 0 |
| aggiratore | 1999 | 89,4 | 2,7 | 7,9 | 0 | 22,4 | 2,6 | 19 | 18 | 0 |
| prudente | 2000 | 47,9 | 16,9 | 19,6 | 15,8 | 34,1 | 14,8 | 25 | 24 | 0 |
| manovriero | 1989 | 87,8 | 0,4 | 11,8 | 0 | 11 | 0 | 14 | 13 | 0 |
| principiante | 1781 | 64,6 | 26,7 | 8,6 | 0 | 28,8 | 13,4 | 27 | 26 | 0 |
| distratto | 1955 | 80,6 | 7,4 | 12 | 0 | 33 | 3,9 | 21 | 20 | 0 |
| ordini_per_dodici_giornate | 2000 | 0 | 0 | 100 | 0 | 0 | 0 | 90 | – | 0 |
| specchio | 2000 | 23,3 | 0 | 76,7 | 0 | 19,9 | 0 | 90 | 15 | 0 |

## Le battaglie, per profilo

| profilo | battaglie per anno | anni senza battaglie % | vinte % | cercate dal giocatore % | cercate dall'avversario % | senza un colpo | senza un colpo % | non concluse | chiuse per stallo | giri (mediana) | perdite proprie | perdite avversarie |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 1,64 | 10,9 | 53,4 | 84,5 | 5,8 | 95 | 2,9 | 0 | 0 | 13 | 11,83 | 13,78 |
| diretto | 1,72 | 5 | 47 | 95,5 | 3,7 | 19 | 0,6 | 0 | 0 | 14 | 15,19 | 15,32 |
| attendista | 0,43 | 66 | 67,2 | 26,6 | 52,2 | 1 | 0,1 | 0 | 0 | 14 | 13,63 | 17,36 |
| difensore | 0,33 | 67 | 90 | 0 | 100 | 0 | 0 | 0 | 0 | 17,5 | 18,4 | 19,4 |
| aggiratore | 1,7 | 6,5 | 49,9 | 88,7 | 4,7 | 48 | 1,4 | 0 | 0 | 14 | 12,98 | 14,01 |
| prudente | 1,84 | 7 | 29,1 | 89,3 | 7,8 | 30 | 0,8 | 0 | 0 | 12 | 11,04 | 11,75 |
| manovriero | 1,23 | 10,2 | 81,8 | 88,5 | 4,2 | 41 | 1,7 | 0 | 0 | 15 | 15,36 | 18,22 |
| principiante | 3,86 | 12,5 | 13,2 | 91,8 | 4,6 | 25 | 0,3 | 0 | 0 | 10 | 7,83 | 7,09 |
| distratto | 1,9 | 8 | 43,8 | 84,3 | 7,2 | 47 | 1,2 | 0 | 0 | 12 | 11,59 | 12,98 |
| ordini_per_dodici_giornate | 0,17 | 83,4 | 40,4 | 0 | 0 | 0 | 0 | 0 | 0 | 10 | 9,16 | 12,58 |
| specchio | 0,67 | 60 | 60 | 55 | 20 | 0 | 0 | 0 | 0 | 11 | 9,4 | 11,5 |

## I quartieri generali, per profilo

| profilo | aperture col QG avversario scoperto | prese senza battaglia | occupazioni del proprio QG ogni 100 campagne | di cui respinte % | giornate col proprio QG scoperto | giornate accanto al QG avversario | attese | attese % delle campagne | attese senza battaglia % | attese finite con l'inverno % | giornate fronte a fronte |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 0 | 0 | 0,9 | 0 | 10,84 | 3,8 | 35 | 1,8 | 0 | 100 | 8,09 |
| diretto | 0 | 0 | 11,6 | 0 | 22,15 | 3,37 | 0 | 0 | – | – | 5 |
| attendista | 0 | 0 | 22,5 | 0 | 73,1 | 61,68 | 1550 | 77,5 | 79,4 | 100 | 62,84 |
| difensore | 0 | 0 | 3,3 | 0 | 0 | 0 | 0 | 0 | – | – | 1,03 |
| aggiratore | 0 | 0 | 2,7 | 0 | 20,69 | 2,82 | 0 | 0 | – | – | 5,79 |
| prudente | 0 | 0 | 16,2 | 0,3 | 16,91 | 4,23 | 0 | 0 | – | – | 6,45 |
| manovriero | 0 | 0 | 0 | – | 6,86 | 1,31 | 0 | 0 | – | – | 4,2 |
| principiante | 0 | 0 | 13,8 | 0 | 29,83 | 8,75 | 13 | 0,7 | 0 | 15,4 | 11,53 |
| distratto | 0 | 0 | 4,2 | 0 | 12,42 | 3,96 | 17 | 0,9 | 0 | 100 | 7,51 |
| ordini_per_dodici_giornate | 0 | 0 | 0 | – | 71,4 | 84,9 | 2000 | 100 | 93,4 | 100 | 85,67 |
| specchio | 0 | 0 | 0 | – | 0 | 0,63 | 0 | 0 | – | – | 10,92 |

Un'«attesa» è una campagna in cui un gruppo armato del giocatore è rimasto accanto al quartier generale avversario, senza entrarvi, per almeno 30 chiusure di giornata. È «senza battaglia» se finisce con l'inverno e da quando l'attesa comincia non nasce più una battaglia.

## I due regni dopo l'ultimo anno, per profilo

| profilo | forze proprie al primo anno | dopo l'ultimo | unità | forze avversarie al primo anno | dopo l'ultimo | unità | rapporto di forze sul fronte | reclutato per anno | anni con scioglimenti % | sciolto per anno | anni con scioglimenti avversari % | sciolto per anno (avversario) |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 | 112 | 6 | 124 | 88 | 7 | 2 | 23 | 0 | 0 | 0 | 0 |
| diretto | 68 | 125 | 7 | 124 | 63 | 6 | 0,88 | 30,42 | 0 | 0 | 0 | 0 |
| attendista | 68 | 163 | 3 | 124 | 170,5 | 4 | 1,45 | 15 | 0 | 0 | 1,1 | 0,07 |
| difensore | 68 | 180 | 3 | 124 | 172 | 4 | 1,515 | 14,9 | 0 | 0 | 0 | 0 |
| aggiratore | 68 | 150 | 7 | 124 | 89 | 8 | 2,75 | 29,58 | 0 | 0 | 0 | 0 |
| prudente | 68 | 127,5 | 6 | 124 | 126 | 7 | 1 | 24,73 | 0 | 0 | 0 | 0 |
| manovriero | 68 | 109 | 5 | 124 | 84 | 9 | 2,6 | 22,64 | 0 | 0 | 0 | 0 |
| principiante | 68 | 80 | 9 | 124 | 103,5 | 9 | 0,83 | 31,2 | 0 | 0 | 0 | 0 |
| distratto | 68 | 104 | 7 | 124 | 83 | 7 | 1,21 | 24,25 | 0 | 0 | 0 | 0 |
| ordini_per_dodici_giornate | 68 | 178 | 13 | 124 | 173 | 5 | 1,79 | 11,99 | 0 | 0 | 0 | 0 |
| specchio | 68 | 163 | 7 | 124 | 146 | 6 | 1,53 | 15,19 | 0 | 0 | 0 | 0 |

Il rapporto di forze sul fronte è la mediana, sulle campagne, degli atomi armati partiti divisi per quelli che il regno avversario aveva su quel fronte.

## La crescita delle forze, anno per anno

Mediane a ogni primavera: forze proprie / forze avversarie di tutti i fronti.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 68 / 124 | 62 / 96 | 76 / 98 | 83,5 / 90 | 88,5 / 90 | 97 / 88 | 101,5 / 87 | 105 / 88 | 105 / 88 | 110 / 89 |
| diretto | 68 / 124 | 90 / 112 | 48 / 100 | 57 / 83 | 68 / 76 | 89 / 72 | 94 / 70 | 108 / 66,5 | 98 / 62 | 118 / 63 |
| attendista | 68 / 124 | 88 / 136 | 103 / 136 | 95 / 136 | 106 / 141 | 114 / 146 | 127 / 143 | 139 / 160 | 148 / 159 | 157 / 166 |
| difensore | 68 / 124 | 88 / 136 | 108 / 142 | 120 / 148 | 138 / 154 | 144 / 160 | 156 / 166 | 162 / 166 | 168 / 172 | 174 / 172 |
| aggiratore | 68 / 124 | 73 / 104 | 82 / 98 | 94 / 92 | 97 / 86 | 110 / 86 | 120 / 86 | 130 / 88 | 138 / 88 | 145 / 89,5 |
| prudente | 68 / 124 | 76 / 112 | 89 / 116 | 88 / 127 | 107 / 118 | 108,5 / 112 | 114,5 / 115,5 | 118 / 120 | 121,5 / 129 | 127 / 129 |
| manovriero | 68 / 124 | 59 / 96 | 67 / 91 | 75 / 86 | 88 / 84 | 93 / 85 | 95 / 82 | 105 / 86 | 106 / 82 | 108 / 85 |
| principiante | 68 / 124 | 67 / 100 | 64 / 90 | 65 / 92 | 65 / 95,5 | 67 / 101,5 | 69 / 101,5 | 70 / 103 | 74 / 103 | 72 / 103,5 |
| distratto | 68 / 124 | 63 / 108 | 65 / 96 | 70 / 92,5 | 77 / 91 | 79 / 88 | 82 / 87,5 | 89,5 / 86 | 93 / 84,5 | 98 / 84 |
| ordini_per_dodici_giornate | 68 / 124 | 88 / 136 | 104 / 137 | 118 / 143 | 132 / 149 | 142 / 155 | 154 / 161 | 160 / 167 | 166 / 167 | 172 / 167 |
| specchio | 68 / 124 | 56 / 118 | 65 / 122 | 85 / 132 | 99 / 127 | 105 / 133 | 119 / 139 | 131 / 145 | 143 / 150 | 149 / 144 |

Campagne vinte e perse, per cento, anno per anno.

| profilo | anno 1 | anno 2 | anno 3 | anno 4 | anno 5 | anno 6 | anno 7 | anno 8 | anno 9 | anno 10 |
|---|---|---|---|---|---|---|---|---|---|---|
| metodico | 74 / 2,5 | 68 / 3,5 | 85,1 / 0 | 83,5 / 1 | 81,5 / 2 | 86 / 0 | 87 / 0,5 | 88,9 / 0 | 88,5 / 0 | 92,5 / 1,5 |
| diretto | 66,5 / 33,5 | 49,6 / 50,4 | 62 / 5 | 60,5 / 34,5 | 91,5 / 6 | 77,5 / 22,5 | 78 / 7 | 73 / 25,5 | 91 / 9 | 82 / 15,5 |
| attendista | 0 / 33 | 0 / 17,5 | 0 / 17,5 | 0 / 33 | 0 / 18 | 0 / 11 | 0 / 36 | 0 / 10 | 0 / 20 | 0 / 29 |
| difensore | 0 / 33 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| aggiratore | 81 / 2 | 70,4 / 1,5 | 77 / 2,5 | 92 / 3 | 97 / 1,5 | 96,5 / 2,5 | 93 / 4 | 94 / 3 | 97,5 / 2,5 | 96 / 4 |
| prudente | 5 / 19,5 | 67 / 25,5 | 51,5 / 10,5 | 57 / 8 | 60 / 6 | 55 / 12 | 52,5 / 14 | 42 / 25,5 | 47 / 22 | 41,5 / 25,5 |
| manovriero | 79 / 4 | 66,1 / 0 | 70 / 0 | 77,7 / 0 | 92 / 0 | 96,5 / 0 | 97,5 / 0 | 98,5 / 0 | 100 / 0 | 99,5 / 0 |
| principiante | 91 / 9 | 76,2 / 23,8 | 65 / 27 | 56,3 / 29,9 | 53,6 / 34,3 | 57,4 / 32,5 | 58,2 / 28,8 | 58,5 / 31,2 | 57,6 / 28,8 | 68 / 24,6 |
| distratto | 78 / 7 | 76,4 / 11,1 | 80 / 11,9 | 78,2 / 8,8 | 77,7 / 10,4 | 75,4 / 7,2 | 81,1 / 5,1 | 81,8 / 6,1 | 86 / 5 | 90,8 / 2 |
| ordini_per_dodici_giornate | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 | 0 / 0 |
| specchio | 0 / 0 | 0 / 0 | 0 / 0 | 33 / 0 | 33,5 / 0 | 33,5 / 0 | 33 / 0 | 33,5 / 0 | 33,5 / 0 | 33 / 0 |

## I fronti

### guado

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 690 | 97,2 | 1,3 | 1,4 | 16 | 2 | 0,1 | 56,4 | 2,81 |
| diretto | 667 | 68,7 | 31,3 | 0 | 19 | 1,21 | 4,5 | 63,2 | 0,81 |
| attendista | 667 | 0 | 48,1 | 51,9 | 90 | 0,48 | 52 | 77,3 | 2,16 |
| difensore | 1273 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,53 |
| aggiratore | 678 | 95,4 | 4,6 | 0 | 19 | 1,82 | 0,1 | 52,3 | 3,3 |
| prudente | 687 | 67,1 | 25,6 | 4,5 | 24 | 1,66 | 4,2 | 45,6 | 1,38 |
| manovriero | 682 | 100 | 0 | 0 | 13 | 1,36 | 0 | 86,4 | 3,5 |
| principiante | 612 | 68,1 | 29,2 | 2,6 | 23,5 | 3,18 | 2,6 | 20,1 | 0,87 |
| distratto | 740 | 88,1 | 8 | 3,9 | 20 | 1,89 | 0,3 | 51,7 | 1,36 |
| ordini_per_dodici_giornate | 667 | 0 | 0 | 100 | 90 | 0,1 | 90,1 | 0 | 2,39 |
| specchio | 667 | 0 | 0 | 100 | 90 | 0,4 | 80,1 | 24,8 | 2,42 |

### istmo

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 643 | 52,9 | 1,1 | 46 | 23 | 1,17 | 32,8 | 42,6 | 0,94 |
| diretto | 667 | 60,4 | 21,7 | 17,8 | 18 | 2,63 | 0 | 27,4 | 0,88 |
| attendista | 667 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,1 |
| difensore | 67 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |
| aggiratore | 661 | 75,8 | 0,3 | 23,9 | 16 | 1,24 | 16,5 | 50,2 | 1,81 |
| prudente | 653 | 3,1 | 6,1 | 46,9 | 40 | 2,21 | 14,1 | 4,4 | 0,49 |
| manovriero | 670 | 64,9 | 0 | 35,1 | 11 | 0,97 | 28,8 | 71 | 1,29 |
| principiante | 613 | 56 | 25,6 | 18,4 | 29 | 5,58 | 0 | 7,6 | 0,81 |
| distratto | 618 | 62,5 | 7,1 | 30,4 | 21 | 1,82 | 18,1 | 30,1 | 1,02 |
| ordini_per_dodici_giornate | 667 | 0 | 0 | 100 | 90 | 0 | 100 | – | 1,17 |
| specchio | 667 | 0 | 0 | 100 | 90 | 0 | 100 | – | 0,94 |

### pianura_lunga

| profilo | campagne | vinte % | perse % | inverno % | giornate (mediana) | battaglie per anno | anni senza battaglie % | battaglie vinte % | rapporto di forze |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 660 | 98,9 | 0,9 | 0,2 | 17 | 1,74 | 0 | 56,8 | 2,7 |
| diretto | 599 | 95 | 5 | 0 | 19 | 1,46 | 0,7 | 71,4 | 0,81 |
| attendista | 666 | 0 | 19,4 | 80,6 | 90 | 0,82 | 46,1 | 61,3 | 2,57 |
| difensore | 660 | 0 | 10 | 90 | 90 | 1 | 0 | 90 | 1,57 |
| aggiratore | 660 | 97 | 3 | 0 | 20 | 2,05 | 2,9 | 47,5 | 2,925 |
| prudente | 660 | 72,1 | 18,3 | 8,2 | 24 | 1,65 | 2,9 | 44,7 | 1,78 |
| manovriero | 637 | 98,7 | 1,3 | 0 | 15 | 1,38 | 0 | 84,9 | 3,15 |
| principiante | 556 | 70,3 | 25,2 | 4,5 | 30 | 4,22 | 2,7 | 15,6 | 0,81 |
| distratto | 597 | 89,9 | 7 | 3 | 22 | 2,15 | 0,2 | 47,1 | 1,27 |
| ordini_per_dodici_giornate | 666 | 0 | 0 | 100 | 90 | 0,4 | 60,1 | 50,4 | 2,53 |
| specchio | 666 | 70 | 0 | 30 | 16 | 1,6 | 0 | 68,8 | 4,335 |

## Lo specchio: i fronti a forze pari

Le stesse forze alle due parti. DAI DUE CAPI: il giocatore attacca col profilo di chi attacca — un gruppo solo, dritto sul quartier generale avversario — e l'avversario difende col suo stratega e con l'ufficiale di quel fronte, una volta sulla mappa com'è e una sulla mappa capovolta, dove il giocatore parte dal capo che nel gioco è dell'avversario. Dice se una mappa è vinta o persa in partenza da uno dei due capi. A CONDOTTA PARI: alle due parti lo stratega dell'avversario; dice quanto pesa stare dalla parte del giocatore, tolte l'abilità, le forze e la mappa.

| mappa | misura | campagne | vince la parte del giocatore % | vince la parte dell'avversario % | inverno % | senza battaglie % | giornate (mediana) | battaglie vinte dalla parte del giocatore % |
|---|---|---|---|---|---|---|---|---|
| fronte_guado | dal proprio capo | 300 | 85,3 | 14,7 | 0 | 9,7 | 15 | 95,9 |
| fronte_guado | dal capo avversario | 300 | 62,3 | 37,7 | 0 | 9,3 | 14 | 90,8 |
| fronte_guado | a condotta pari | 300 | 4,3 | 1 | 94,7 | 36 | 90 | 48,4 |
| fronte_istmo | dal proprio capo | 300 | 95 | 5 | 0 | 0 | 11 | 87,5 |
| fronte_istmo | dal capo avversario | 300 | 94 | 6 | 0 | 0 | 9 | 84,8 |
| fronte_istmo | a condotta pari | 300 | 7,7 | 3 | 89,3 | 36,3 | 90 | 36,1 |
| fronte_pianura_lunga | dal proprio capo | 300 | 84,7 | 15,3 | 0 | 0,3 | 17 | 94,7 |
| fronte_pianura_lunga | dal capo avversario | 300 | 87 | 13 | 0 | 0 | 17 | 95,7 |
| fronte_pianura_lunga | a condotta pari | 300 | 12 | 1,7 | 86,3 | 36 | 90 | 54,5 |

## Chi gioca: quanto ordina e che cosa sbaglia

| profilo | ordini per campagna | giornate con marce | giornate chiuse col comando | gruppi dimenticati | marce sbagliate | riunioni | richiami impediti | giornate senza provviste | gruppi rientrati in patria ogni 100 campagne |
|---|---|---|---|---|---|---|---|---|---|
| metodico | 97,37 | 13,18 | 0 | 0 | 0 | 1,26 | 0 | 5,77 | 15,1 |
| diretto | 77,43 | 10,11 | 0 | 0 | 0 | 1,51 | 0 | 6,77 | 30,3 |
| attendista | 289,66 | 10,71 | 0 | 0 | 0 | 1,02 | 0 | 29,17 | 0,1 |
| difensore | 262,94 | 0 | 0 | 0 | 0 | 1,07 | 0 | 0,86 | 0 |
| aggiratore | 83,86 | 12,4 | 0 | 0 | 0 | 1,43 | 0 | 4,47 | 23,1 |
| prudente | 142,64 | 12,89 | 0 | 0 | 0 | 1,33 | 0,79 | 7,04 | 8,8 |
| manovriero | 76,48 | 11,34 | 0 | 0 | 0 | 1,07 | 0 | 1,97 | 7,5 |
| principiante | 117,53 | 18,03 | 15,93 | 20,75 | 1,35 | 0 | 0 | 17,71 | 61,8 |
| distratto | 90,17 | 14,94 | 10,51 | 12,32 | 0,82 | 1,14 | 0 | 7,49 | 28,4 |
| ordini_per_dodici_giornate | 99,61 | 10,7 | 78 | 0 | 0 | 0 | 0 | 150 | 3,3 |
| specchio | 336,71 | 20,46 | 0 | 0 | 0 | 0 | 0 | 15,28 | 0 |

## Le notizie

Quante notizie contengono ciò che la primavera ha poi mostrato, per arrivo (da 1 a 4 le schermate dell'inverno, 5 la primavera), e quanto sono larghe. Sul tronco, tutti i profili insieme.

| arrivo | notizie | contengono il vero % | ampiezza media | scarto medio dal vero | livello medio |
|---|---|---|---|---|---|
| 1 | 88000 | 78,4 | 13,93 | 6,82 | 1,6 |
| 2 | 88000 | 90,7 | 13,79 | 3,55 | 1,66 |
| 3 | 88000 | 98,4 | 10,53 | 3,41 | 2,49 |
| 4 | 88000 | 100 | 10,41 | 3,35 | 2,55 |
| 5 | 88000 | 100 | 7,16 | 1,55 | 3,42 |

Quante volte il fronte scelto era davvero quello dove il regno avversario era più debole.

| profilo | fronte davvero più debole % |
|---|---|
| metodico | 96,6 |
| diretto | 43,8 |
| attendista | 64,3 |
| difensore | 96,7 |
| aggiratore | 96,6 |
| prudente | 96,7 |
| manovriero | 96,6 |
| principiante | 44,4 |
| distratto | 78,9 |
| ordini_per_dodici_giornate | 66,7 |
| specchio | 36,6 |

## I bivi

Lo stesso profilo con lo stesso seme, giocato una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta e di ciò che ne discende.

### fronte_del_terzo_anno

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | guado | 86,1 | 3,2 | 10,7 | 1,8 | 6,5 | 50,9 | 115 | 89 | 90,5 | 0 |
| metodico | istmo | 71,4 | 3 | 25,6 | 1,62 | 19,5 | 43,6 | 111 | 81 | 89,2 | 0 |
| metodico | pianura_lunga | 84,3 | 3,4 | 12,3 | 1,82 | 9,5 | 48,7 | 112 | 89,5 | 89,8 | 0 |
| diretto | guado | 65,8 | 24,7 | 9,5 | 1,74 | 5 | 38,2 | 109 | 64 | 52,3 | 0 |
| diretto | istmo | 63,1 | 23 | 13,9 | 1,89 | 4,5 | 35,7 | 119 | 62,5 | 42,2 | 0 |
| diretto | pianura_lunga | 66,4 | 27,1 | 6,6 | 1,74 | 5,6 | 44,4 | 108 | 65 | 46,9 | 0 |

### notizie

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | sceglie_il_piu_debole | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | non_le_ascolta | 56,9 | 19,9 | 23,2 | 2,01 | 16,8 | 33,4 | 98,5 | 67 | 38,2 | 0 |
| metodico | sceglie_il_piu_forte | 45,6 | 23,1 | 31,3 | 1,88 | 22,5 | 27,4 | 96 | 82,5 | 13 | 0 |
| metodico | sempre_lo_stesso_fronte | 83 | 1,2 | 15,8 | 1,66 | 11,1 | 52,7 | 113 | 88 | 96,5 | 0 |
| diretto | sceglie_il_piu_debole | 65,1 | 28,2 | 6,6 | 1,86 | 7,1 | 38,5 | 123,5 | 104,5 | 96,6 | 0 |
| diretto | non_le_ascolta | 72,4 | 21,3 | 6,3 | 1,72 | 4,9 | 46,7 | 123 | 63 | 43,8 | 0 |
| diretto | sceglie_il_piu_forte | 60,5 | 30,2 | 9,3 | 2,04 | 4,1 | 35,8 | 123,5 | 50,5 | 13,3 | 0 |
| diretto | sempre_lo_stesso_fronte | 65,1 | 28,2 | 6,6 | 1,86 | 7,1 | 38,5 | 123,5 | 104,5 | 96,6 | 0 |
| aggiratore | sceglie_il_piu_debole | 89,2 | 3,1 | 7,7 | 1,7 | 6,5 | 50,5 | 150,5 | 89 | 96,7 | 0 |
| aggiratore | non_le_ascolta | 59,3 | 23,5 | 17,2 | 1,9 | 16,6 | 34,6 | 120 | 65 | 37,7 | 0 |
| aggiratore | sceglie_il_piu_forte | 45,9 | 29,4 | 24,7 | 1,95 | 20,9 | 28,3 | 106 | 73,5 | 17,3 | 0 |
| aggiratore | sempre_lo_stesso_fronte | 89,1 | 2,9 | 8 | 1,7 | 6,7 | 50,5 | 150,5 | 89 | 96,7 | 0 |

### chi_resta_in_patria

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuno | 84,1 | 1 | 14,9 | 1,53 | 11,5 | 55,3 | 117 | 89,5 | 96,7 | 0 |
| metodico | non_armata | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | riserva | 94,9 | 0,7 | 4,4 | 1,72 | 0 | 56,3 | 121 | 88,5 | 96,7 | 0 |
| diretto | nessuno | 72,4 | 21,3 | 6,3 | 1,72 | 4,9 | 46,7 | 123 | 63 | 43,8 | 0 |
| diretto | non_armata | 62,4 | 37,6 | 0 | 1,79 | 3,9 | 42,3 | 113 | 59 | 40,1 | 0 |
| diretto | riserva | 60,9 | 28,7 | 10,4 | 1,84 | 2,8 | 42 | 121 | 67 | 36,5 | 0 |

### che_cosa_reclutare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tutte | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | leggere | 79,3 | 1 | 19,7 | 1,68 | 13,4 | 51,1 | 131 | 91 | 96,7 | 0 |
| metodico | pesanti | 85,2 | 0,8 | 14 | 1,38 | 10,9 | 61,3 | 106,5 | 86 | 96,7 | 0 |
| metodico | cavalleria | 46,7 | 26,2 | 27,1 | 1,89 | 17 | 26,1 | 43 | 141 | 95,9 | 0 |
| metodico | nessuna | 35,4 | 22,4 | 42,2 | 0,65 | 72,3 | 25,9 | 3 | 166 | 90,7 | 0 |
| diretto | tutte | 72,4 | 21,3 | 6,3 | 1,72 | 4,9 | 46,7 | 123 | 63 | 43,8 | 0 |
| diretto | leggere | 33,3 | 39,8 | 26,9 | 2,66 | 5,6 | 17,9 | 55 | 106 | 37,9 | 0 |
| diretto | pesanti | 69,4 | 23 | 7,6 | 1,74 | 5 | 41,7 | 99 | 61 | 44,8 | 0 |
| diretto | cavalleria | 13,7 | 86,3 | 0 | 1,97 | 4 | 16 | 36 | 196 | 31,4 | 0 |
| diretto | nessuna | 41,5 | 58,5 | 0 | 0,43 | 80 | 22,7 | 2 | 168 | 33,5 | 0 |

### quando_spendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | subito | 83,1 | 1,1 | 15,8 | 1,61 | 11 | 52,2 | 111 | 91 | 96,7 | 0 |
| metodico | distribuito | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | tardi | 84,1 | 2 | 13,9 | 1,71 | 9,8 | 51 | 121 | 90 | 96,7 | 0 |

### addestrare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | addestra | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | non_addestra | 88,1 | 0,4 | 11,5 | 1,5 | 8 | 60,2 | 155,5 | 89 | 96,7 | 0 |

### come_muoversi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | dritta | 94 | 2,8 | 3,2 | 1,8 | 1,7 | 53,9 | 111 | 88 | 96,6 | 0 |
| metodico | aggira | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | difende | 0 | 0 | 100 | 0 | 100 | – | 170 | 172 | 96,7 | 0 |

### entrare_o_attendere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | entra | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | attende | 0 | 10 | 90 | 0,93 | 25,4 | 52 | 86,5 | 111,5 | 96,7 | 0 |
| diretto | entra | 72,4 | 21,3 | 6,3 | 1,72 | 4,9 | 46,7 | 123 | 63 | 43,8 | 0 |
| diretto | attende | 0 | 29,5 | 70,5 | 0,46 | 67,1 | 47,9 | 164 | 170 | 53,5 | 0 |

### guardia_al_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | nessuna | 87,9 | 0,2 | 11,9 | 1,99 | 7,9 | 43,9 | 104,5 | 92 | 96,6 | 0 |
| metodico | una | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | due | 71,7 | 1,3 | 27 | 1,24 | 2,9 | 65,5 | 107 | 98 | 96,7 | 0 |
| diretto | nessuna | 72,4 | 21,3 | 6,3 | 1,72 | 4,9 | 46,7 | 123 | 63 | 43,8 | 0 |
| diretto | una | 59,9 | 19 | 21,1 | 1,59 | 4,8 | 42,9 | 116 | 63 | 51,6 | 0 |
| diretto | due | 60,3 | 19,3 | 20,4 | 1,54 | 4,3 | 44,4 | 116 | 63 | 52,2 | 0 |

### riprendere_il_quartier_generale

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | torna | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | non_torna | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| diretto | torna | 72,5 | 21,1 | 6,4 | 1,72 | 5 | 46,9 | 123 | 63 | 44 | 0 |
| diretto | non_torna | 72,4 | 21,3 | 6,3 | 1,72 | 4,9 | 46,7 | 123 | 63 | 43,8 | 0 |

### quanti_gruppi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | non_riunisce | 70,7 | 0,3 | 29 | 2,12 | 18 | 33,8 | 113 | 100 | 96,7 | 0 |
| metodico | uno | 89,6 | 10,4 | 0 | 1,1 | 7,1 | 90 | 116 | 84 | 96,7 | 0 |
| metodico | due | 91,2 | 5,7 | 3,1 | 1,15 | 1,1 | 82,4 | 133 | 85 | 96,7 | 0 |
| metodico | tre | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| diretto | non_riunisce | 83,7 | 11,3 | 5 | 3,01 | 0,8 | 30,4 | 143 | 66,5 | 44,9 | 0 |
| diretto | uno | 72,4 | 21,3 | 6,3 | 1,72 | 4,9 | 46,7 | 123 | 63 | 43,8 | 0 |
| diretto | due | 74,6 | 17,2 | 8,1 | 2,12 | 2,5 | 35,9 | 126,5 | 62 | 42 | 0 |
| diretto | tre | 81 | 13,2 | 5,7 | 2,69 | 0,8 | 33,5 | 140 | 66 | 45,7 | 0 |

### ritirarsi

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | mai | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | a_meta_delle_forze | 81,5 | 0,9 | 15,3 | 1,62 | 11,7 | 54 | 113 | 89 | 96,7 | 0 |
| metodico | a_tre_quarti | 51,2 | 0,8 | 18,2 | 1,37 | 14,5 | 43,9 | 103 | 95 | 96,7 | 0 |

### riordinare

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | riordina | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | non_riordina | 79,9 | 0,8 | 19,3 | 1,66 | 12,8 | 51,1 | 112,5 | 90 | 96,7 | 0 |

### resa_in_battaglia

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | di_serie | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | mai | 85 | 0,9 | 14,1 | 1,21 | 12,9 | 79,5 | 109,5 | 84,5 | 96,7 | 0 |
| metodico | a_un_quarto_delle_perdite | 82,2 | 2,1 | 15,7 | 2,27 | 14,1 | 31,6 | 112 | 95 | 96,7 | 0 |
| diretto | di_serie | 72,4 | 21,3 | 6,3 | 1,72 | 4,9 | 46,7 | 123 | 63 | 43,8 | 0 |
| diretto | mai | 76,5 | 13,5 | 10 | 1,18 | 0,6 | 77,2 | 129 | 64 | 55,6 | 0 |
| diretto | a_un_quarto_delle_perdite | 45,8 | 35,2 | 19 | 2,67 | 7,1 | 19,1 | 106 | 96 | 32,7 | 0 |

### come_combattere

| profilo | ramo | campagne vinte % | perse % | inverno % | battaglie per anno | anni senza battaglie % | battaglie vinte % | forze proprie dopo l'ultimo anno | forze avversarie dopo l'ultimo anno | fronte davvero più debole % | anni con scioglimenti % |
|---|---|---|---|---|---|---|---|---|---|---|---|
| metodico | tattico | 83,7 | 1,2 | 15,1 | 1,67 | 10,5 | 53,2 | 113 | 88,5 | 96,7 | 0 |
| metodico | manovriero | 87,3 | 0,5 | 12,2 | 1,52 | 8,7 | 56 | 115 | 91 | 96,7 | 0 |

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

