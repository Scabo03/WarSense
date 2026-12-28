# I traguardi dei cantieri

Prodotto da `scripts/bilanciamento.py traguardi` sulle metriche di `linea-di-base` (commit `10f5f1b`, del 2026-12-28 20:06:20).

| cantiere | traguardo | fascia | vale | esito |
|---|---|---|---|---|
| 1 | nessun_invariante_violato | al più 0 | 0 | raggiunto |
| 1 | prese_senza_battaglia | al più 49 | 0 | raggiunto |
| 1 | sciame_di_gruppi_piccoli_metodico | al più 20 | 13 | raggiunto |
| 1 | sciame_di_gruppi_piccoli_diretto | al più 20 | 2,7 | raggiunto |
| 1 | specchio_dai_due_capi | al più 33.3 | 23 | raggiunto |
| 1 | freno_alla_crescita_del_metodico | al più 1.99 | 1,65 | raggiunto |
| 2 | le_notizie_contano | almeno 10 | 26,8 | raggiunto |
| 2 | chi_gioca_male_perde | da 20 a 50 | 26,7 | raggiunto |
| 2 | rapporto_di_forze_sul_fronte | al più 1.99 | 2 | da raggiungere |
| 2 | freno_alla_crescita_di_chi_combatte | al più 135 | 150 | da raggiungere |
| 2 | chi_difende_viene_attaccato | al più 50 | 67 | da raggiungere |
| 2 | la_guardia_paga | almeno 0 | -4,2 | da raggiungere |
| 2 | l_anno_non_finisce_presto | almeno 30 | 15 | da raggiungere |
| 2 | chi_gioca_bene_vince_il_giusto | da 50 a 75 | 83,5 | da raggiungere |
| 2 | chi_gioca_bene_perde_qualcosa | da 10 a 25 | 1,1 | da raggiungere |
| 2 | chi_gioca_male_vince_poco | da 20 a 50 | 64,6 | da raggiungere |
| 3 | chi_aspetta_combatte | al più 49.9 | 79,4 | da raggiungere |
| 3 | l_attendista_non_arriva_all_inverno | al più 19.9 | 77,5 | da raggiungere |
| 3 | il_quartier_generale_si_riprende | almeno 20 | 0 | da raggiungere |
| 3 | a_condotta_pari_qualcosa_si_decide | al più 80 | 94,7 | da raggiungere |

**nessun_invariante_violato** — In nessun anno di nessun profilo la sonda degli invarianti trova una violazione.

**prese_senza_battaglia** — Il quartier generale avversario non si prende senza combattere: per ogni profilo che cerca la battaglia, meno di 50 prese senza una battaglia su 2 000 campagne (erano da 303 a 553). Lo ottiene il presidio che non lascia il quartier generale.

**sciame_di_gruppi_piccoli_metodico** — Bivio «quanti gruppi», metodico: fra chi non riunisce l'esercito e chi lo tiene in tre gruppi, non più di venti punti di campagne vinte (erano 90,0 e 77,0, e 26,8 riunito in uno). Lo ottiene il passo delle colonne.

**sciame_di_gruppi_piccoli_diretto** — Lo stesso bivio per il diretto (erano 96,8 e 68,5).

**specchio_dai_due_capi** — Nessun fronte è vinto o perso in partenza per la sua mappa: a forze pari, fra i due capi della mappa la quota di campagne vinte da chi attacca non differisce di più di un terzo.

**freno_alla_crescita_del_metodico** — A territorio fermo le forze del decimo anno stanno sotto il doppio di quelle del primo, per chi gioca bene (erano 155 da 68).

**le_notizie_contano** — Bivio «notizie», metodico: aprire il fronte che le notizie dicono più debole vale almeno dieci punti di campagne vinte più del non ascoltarle (erano 77,0 e 73,4). Raggiunto già col cantiere 1: la riserva e la dottrina del governo rendono diversi i fronti.

**chi_gioca_male_perde** — Fascia di riferimento, chi gioca male: il principiante perde fra il 20 e il 50 % delle campagne (ne perdeva il 2,6).

**rapporto_di_forze_sul_fronte** — La mediana delle forze armate del giocatore divise per quelle che l'avversario può mettere sul fronte (presidio e riserva) sta sotto 2 per il metodico (era 3,8). Il cantiere 1 l'ha portata a 2,0; il resto viene dal regno avversario che si dissangua perdendo ogni anno presidio e riserva del fronte perduto, e lo cura l'esito territoriale.

**freno_alla_crescita_di_chi_combatte** — Lo stesso freno per ogni profilo che cerca la battaglia: forze del decimo anno sotto il doppio delle 68 del primo. L'aggiratore arriva a 150. La quota del mantenimento si ritara quando la rendita dipende dai territori.

**chi_difende_viene_attaccato** — Il difensore combatte almeno in un anno su due (anni senza battaglie al più il 50 %). Oggi l'ufficiale avversario assalta un quartier generale tenuto soltanto se è irruente e non si vede in inferiorità; lo cura il contrattacco avversario sui territori presi.

**la_guardia_paga** — Bivio «guardia», metodico: tenere una guardia sul proprio quartier generale non fa vincere meno campagne che non tenerla (erano 77,0 e 88,7; oggi 83,7 e 87,9). Una guardia paga quando l'incursione è probabile: col contrattacco avversario.

**l_anno_non_finisce_presto** — La mediana delle giornate delle campagne decise sta sopra 30 per il metodico (era 25, oggi 15): con un fronte solo per anno la campagna si decide al primo scontro sul quartier generale. Lo cura il mondo: più fronti nello stesso anno.

**chi_gioca_bene_vince_il_giusto** — Fascia di riferimento, chi gioca bene: il metodico vince fra il 50 e il 75 % delle campagne.

**chi_gioca_bene_perde_qualcosa** — Fascia di riferimento, chi gioca bene: il metodico perde fra il 10 e il 25 % delle campagne (oggi l'1,1: l'avversario non ha modo di togliergli un fronte).

**chi_gioca_male_vince_poco** — Fascia di riferimento, chi gioca male: il principiante vince fra il 20 e il 50 % delle campagne (ne vinceva il 95,7, oggi il 64,6).

**chi_aspetta_combatte** — Delle attese accanto al quartier generale avversario, meno della metà finisce senza più una battaglia (erano il 92,3 %). Il presidio non esce, perché ogni sua uscita regalava il quartier generale: l'attesa deve costare a chi aspetta e a chi è assediato, con l'autonomia e l'effetto dell'approvvigionamento in battaglia.

**l_attendista_non_arriva_all_inverno** — Le campagne dell'attendista finite con l'inverno stanno sotto il 20 % (erano il 40,8, oggi il 77,5: l'avversario non gli lascia più prendere un quartier generale vuoto).

**il_quartier_generale_si_riprende** — Delle occupazioni del proprio quartier generale almeno una su cinque è respinta, per il diretto che non lascia guardia. Oggi chi lo occupa è la riserva avversaria riunita, e per riprenderlo bisogna vincerla entrando: lo cambia il logoramento di chi occupa lontano da casa.

**a_condotta_pari_qualcosa_si_decide** — Allo specchio a forze e condotta pari almeno una campagna su cinque si decide su ogni fronte (oggi dal 5 al 14 %: a parità chi entra è svantaggiato e aspettare non costa).
