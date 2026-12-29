Il confronto fra la linea di base della build 37 (commit `10f5f1b`) e la linea di base dell'incarico 38 (commit `1fd5b57`), prodotto con la funzione `confronto` di `scripts/bilanciamento.py` sulle due `metriche.json` (la prima da `git show principale:Bilanciamento/linea-di-base/metriche.json`).

# Confronto con la linea di base

Linea di base: commit `10f5f1b`, valori 0.20.0, del 2026-12-28 20:06:20. Adesso: commit `1fd5b57`, valori 0.21.0.

**Il piano o i profili non sono quelli della linea di base**: le differenze qui sotto misurano anche quel cambiamento, non soltanto quello del gioco.

Grandezze confrontate: 17452. Cambiate: 6345. Nuove: 7400. Sparite: 0.

## Le grandezze dei profili che sono cambiate

| profilo | grandezza | linea di base | adesso | scarto |
|---|---|---|---|---|
| metodico | anni | 2000 | 1536 | -464 |
| metodico | campagne | 1993 | 1970 | -23 |
| metodico | anni_senza_campagna_pct | 0,3 | 12 | 11,7 |
| metodico | campagne_vinte_pct | 83,5 | 63,4 | -20,1 |
| metodico | campagne_perse_pct | 1,1 | 23,1 | 22 |
| metodico | campagne_interrotte_dall_inverno_pct | 15,4 | 13,5 | -1,9 |
| metodico | vinte_per_presa_pct | 19 | 28,5 | 9,5 |
| metodico | vinte_per_annientamento_pct | 64,5 | 34,9 | -29,6 |
| metodico | perse_per_presa_pct | 0,8 | 11,3 | 10,5 |
| metodico | perse_per_annientamento_pct | 0,4 | 11,8 | 11,4 |
| metodico | giornate_mediana | 16 | 23 | 7 |
| metodico | giornate_mediana_delle_decise | 15 | 22 | 7 |
| metodico | battaglie_per_anno | 1,64 | 3,12 | 1,48 |
| metodico | anni_senza_battaglie_pct | 10,9 | 17 | 6,1 |
| metodico | battaglie | 3276 | 4788 | 1512 |
| metodico | battaglie_vinte_pct | 53,4 | 30,8 | -22,6 |
| metodico | battaglie_cercate_dal_giocatore_pct | 84,5 | 80,2 | -4,3 |
| metodico | battaglie_cercate_dall_avversario_pct | 5,8 | 9 | 3,2 |
| metodico | battaglie_senza_un_colpo | 95 | 134 | 39 |
| metodico | battaglie_senza_un_colpo_pct | 2,9 | 2,8 | -0,1 |
| metodico | battaglie_sul_proprio_quartier_generale_pct | 0 | 3 | 3 |
| metodico | battaglie_sul_quartier_generale_avversario_pct | 84,7 | 78,6 | -6,1 |
| metodico | giri_per_battaglia_mediana | 13 | 11 | -2 |
| metodico | perdite_proprie_per_battaglia | 11,83 | 10,14 | -1,69 |
| metodico | perdite_avversarie_per_battaglia | 13,78 | 11,61 | -2,17 |
| metodico | occupazioni_del_proprio_quartier_generale_per_cento_campagne | 0,9 | 12,1 | 11,2 |
| metodico | occupazioni_respinte_pct | 0 | 2,1 | 2,1 |
| metodico | giornate_col_quartier_generale_scoperto_per_campagna | 10,84 | 14,91 | 4,07 |
| metodico | giornate_fronte_a_fronte_per_campagna | 8,09 | 7,86 | -0,23 |
| metodico | giornate_accanto_al_quartier_generale_avversario_per_campagna | 3,8 | 4,12 | 0,32 |
| metodico | attese | 35 | 19 | -16 |
| metodico | attese_pct | 1,8 | 1 | -0,8 |
| metodico | attese_senza_battaglia | 0 | 1 | 1 |
| metodico | attese_senza_battaglia_pct | 0 | 5,3 | 5,3 |
| metodico | giornate_senza_provviste_per_campagna | 5,77 | 8,3 | 2,53 |
| metodico | ordini_per_campagna | 97,37 | 98,26 | 0,89 |
| metodico | giornate_con_marce_per_campagna | 13,18 | 16,95 | 3,77 |
| metodico | riunioni_per_campagna | 1,26 | 0,45 | -0,81 |
| metodico | gruppi_rientrati_in_patria_per_cento_campagne | 15,1 | 65,5 | 50,4 |
| metodico | anni_con_scioglimenti_avversari_pct | 0 | 0,6 | 0,6 |
| metodico | misura_sciolta_avversaria_per_anno | 0 | 0,08 | 0,08 |
| metodico | misura_reclutata_per_anno | 23 | 33,96 | 10,96 |
| metodico | mantenimento_mediana | 78 | 44 | -34 |
| metodico | forze_proprie_dopo_l_ultimo_anno_mediana | 112 | 103 | -9 |
| metodico | forze_avversarie_al_primo_anno_mediana | 124 | 190 | 66 |
| metodico | forze_avversarie_dopo_l_ultimo_anno_mediana | 88 | 0 | -88 |
| metodico | unita_proprie_dopo_l_ultimo_anno_mediana | 6 | 11 | 5 |
| metodico | unita_avversarie_dopo_l_ultimo_anno_mediana | 7 | 0 | -7 |
| metodico | rapporto_di_forze_sul_fronte_mediana | 2 | 0,64 | -1,36 |
| metodico | rapporto_di_forze_col_solo_presidio_mediana | 3,19 | 1,23 | -1,96 |
| metodico | riserva_avversaria_mediana | 3 | 28 | 25 |
| metodico | fronte_davvero_piu_debole_pct | 96,6 | 85,1 | -11,5 |
| diretto | anni | 2000 | 1789 | -211 |
| diretto | campagne | 1933 | 2395 | 462 |
| diretto | anni_senza_campagna_pct | 3,4 | 20,6 | 17,2 |
| diretto | campagne_vinte_pct | 74 | 52,6 | -21,4 |
| diretto | campagne_perse_pct | 19,9 | 42,9 | 23 |
| diretto | campagne_interrotte_dall_inverno_pct | 6,2 | 4,6 | -1,6 |
| diretto | vinte_per_presa_pct | 52,6 | 29,3 | -23,3 |
| diretto | vinte_per_annientamento_pct | 21,4 | 23,3 | 1,9 |
| diretto | perse_per_presa_pct | 10,8 | 9,1 | -1,7 |
| diretto | perse_per_annientamento_pct | 9,1 | 33,7 | 24,6 |
| diretto | battaglie_per_anno | 1,72 | 2,63 | 0,91 |
| diretto | anni_senza_battaglie_pct | 5 | 27,7 | 22,7 |
| diretto | battaglie | 3431 | 4704 | 1273 |
| diretto | battaglie_vinte_pct | 47 | 35,5 | -11,5 |
| diretto | battaglie_cercate_dal_giocatore_pct | 95,5 | 92,7 | -2,8 |
| diretto | battaglie_cercate_dall_avversario_pct | 3,7 | 5,5 | 1,8 |
| diretto | battaglie_senza_un_colpo | 19 | 130 | 111 |
| diretto | battaglie_senza_un_colpo_pct | 0,6 | 2,8 | 2,2 |
| diretto | battaglie_sul_quartier_generale_avversario_pct | 92,7 | 90,2 | -2,5 |
| diretto | giri_per_battaglia_mediana | 14 | 13 | -1 |
| diretto | perdite_proprie_per_battaglia | 15,19 | 13,04 | -2,15 |
| diretto | perdite_avversarie_per_battaglia | 15,32 | 13,09 | -2,23 |
| diretto | occupazioni_del_proprio_quartier_generale_per_cento_campagne | 11,6 | 11,7 | 0,1 |
| diretto | giornate_col_quartier_generale_scoperto_per_campagna | 22,15 | 20,71 | -1,44 |
| diretto | giornate_fronte_a_fronte_per_campagna | 5 | 4,41 | -0,59 |
| diretto | giornate_accanto_al_quartier_generale_avversario_per_campagna | 3,37 | 3,22 | -0,15 |
| diretto | giornate_senza_provviste_per_campagna | 6,77 | 5,59 | -1,18 |
| diretto | ordini_per_campagna | 77,43 | 58,86 | -18,57 |
| diretto | giornate_con_marce_per_campagna | 10,11 | 10,7 | 0,59 |
| diretto | riunioni_per_campagna | 1,51 | 0,85 | -0,66 |
| diretto | gruppi_rientrati_in_patria_per_cento_campagne | 30,3 | 40,5 | 10,2 |
| diretto | anni_con_scioglimenti_avversari_pct | 0 | 0,1 | 0,1 |
| diretto | misura_sciolta_avversaria_per_anno | 0 | 0,01 | 0,01 |
| diretto | misura_reclutata_per_anno | 30,42 | 37,02 | 6,6 |
| diretto | mantenimento_mediana | 63 | 36 | -27 |
| diretto | forze_proprie_dopo_l_ultimo_anno_mediana | 125 | 112 | -13 |
| diretto | forze_avversarie_al_primo_anno_mediana | 124 | 190 | 66 |
| diretto | forze_avversarie_dopo_l_ultimo_anno_mediana | 63 | 0 | -63 |
| diretto | unita_proprie_dopo_l_ultimo_anno_mediana | 7 | 8 | 1 |
| diretto | unita_avversarie_dopo_l_ultimo_anno_mediana | 6 | 0 | -6 |
| diretto | rapporto_di_forze_sul_fronte_mediana | 0,88 | 0,61 | -0,27 |
| diretto | rapporto_di_forze_col_solo_presidio_mediana | 2,62 | 1,08 | -1,54 |
| diretto | riserva_avversaria_mediana | 34 | 25 | -9 |
| diretto | fronte_davvero_piu_debole_pct | 43,8 | 62,3 | 18,5 |
| attendista | campagne_perse_pct | 22,5 | 34,7 | 12,2 |
| attendista | campagne_interrotte_dall_inverno_pct | 77,5 | 65,3 | -12,2 |
| attendista | perse_per_presa_pct | 22,5 | 34,7 | 12,2 |
| attendista | battaglie_per_anno | 0,43 | 0,5 | 0,07 |
| attendista | anni_senza_battaglie_pct | 66 | 53,9 | -12,1 |
| attendista | battaglie | 866 | 998 | 132 |
| attendista | battaglie_vinte_pct | 67,2 | 79,8 | 12,6 |
| attendista | battaglie_cercate_dal_giocatore_pct | 26,6 | 50,1 | 23,5 |
| attendista | battaglie_cercate_dall_avversario_pct | 52,2 | 34 | -18,2 |
| attendista | battaglie_senza_un_colpo | 1 | 0 | -1 |
| attendista | battaglie_senza_un_colpo_pct | 0,1 | 0 | -0,1 |
| attendista | perdite_proprie_per_battaglia | 13,63 | 11,78 | -1,85 |
| attendista | perdite_avversarie_per_battaglia | 17,36 | 15,62 | -1,74 |
| attendista | occupazioni_del_proprio_quartier_generale_per_cento_campagne | 22,5 | 34,7 | 12,2 |
| attendista | giornate_col_quartier_generale_scoperto_per_campagna | 73,1 | 64,89 | -8,21 |
| attendista | giornate_fronte_a_fronte_per_campagna | 62,84 | 54,78 | -8,06 |
| attendista | giornate_accanto_al_quartier_generale_avversario_per_campagna | 61,68 | 53,37 | -8,31 |
| attendista | campagne_d_attesa | 912 | 493 | -419 |
| attendista | campagne_d_attesa_pct | 45,6 | 24,6 | -21 |
| attendista | attese | 1550 | 1306 | -244 |
| attendista | attese_pct | 77,5 | 65,3 | -12,2 |
| attendista | attese_senza_battaglia | 1231 | 1047 | -184 |
| attendista | attese_senza_battaglia_pct | 79,4 | 80,2 | 0,8 |
| attendista | giornate_senza_provviste_per_campagna | 29,17 | 27,73 | -1,44 |
| attendista | ordini_per_campagna | 289,66 | 256,31 | -33,35 |
| attendista | giornate_con_marce_per_campagna | 10,71 | 11,43 | 0,72 |
| attendista | riunioni_per_campagna | 1,02 | 1,03 | 0,01 |
| attendista | anni_con_scioglimenti_avversari_pct | 1,1 | 0 | -1,1 |
| attendista | misura_sciolta_avversaria_per_anno | 0,07 | 0 | -0,07 |
| attendista | misura_reclutata_per_anno | 15 | 15,09 | 0,09 |
| attendista | mantenimento_mediana | 115 | 118 | 3 |
| attendista | forze_proprie_dopo_l_ultimo_anno_mediana | 163 | 161,5 | -1,5 |
| attendista | forze_avversarie_al_primo_anno_mediana | 124 | 190 | 66 |
| attendista | forze_avversarie_dopo_l_ultimo_anno_mediana | 170,5 | 216 | 45,5 |
| attendista | unita_avversarie_dopo_l_ultimo_anno_mediana | 4 | 6 | 2 |
| attendista | rapporto_di_forze_sul_fronte_mediana | 1,45 | 2,025 | 0,575 |
| attendista | rapporto_di_forze_col_solo_presidio_mediana | 2,62 | 3,38 | 0,76 |
| attendista | riserva_avversaria_mediana | 15 | 14 | -1 |
| attendista | fronte_davvero_piu_debole_pct | 64,3 | 79,7 | 15,4 |
| difensore | campagne_perse_pct | 3,3 | 2 | -1,3 |
| difensore | campagne_interrotte_dall_inverno_pct | 96,7 | 98 | 1,3 |
| difensore | perse_per_presa_pct | 3,3 | 2 | -1,3 |
| difensore | battaglie_per_anno | 0,33 | 0,2 | -0,13 |
| difensore | anni_senza_battaglie_pct | 67 | 80 | 13 |
| difensore | battaglie | 660 | 400 | -260 |
| difensore | giri_per_battaglia_mediana | 17,5 | 17 | -0,5 |
| difensore | perdite_proprie_per_battaglia | 18,4 | 17,2 | -1,2 |
| difensore | perdite_avversarie_per_battaglia | 19,4 | 18,3 | -1,1 |
| difensore | occupazioni_del_proprio_quartier_generale_per_cento_campagne | 3,3 | 2 | -1,3 |
| difensore | giornate_fronte_a_fronte_per_campagna | 1,03 | 0,98 | -0,05 |
| difensore | giornate_senza_provviste_per_campagna | 0,86 | 0,52 | -0,34 |
| difensore | ordini_per_campagna | 262,94 | 265,72 | 2,78 |
| difensore | riunioni_per_campagna | 1,07 | 1,06 | -0,01 |
| difensore | misura_reclutata_per_anno | 14,9 | 13,2 | -1,7 |
| difensore | mantenimento_mediana | 115 | 127 | 12 |
| difensore | forze_avversarie_al_primo_anno_mediana | 124 | 190 | 66 |
| difensore | forze_avversarie_dopo_l_ultimo_anno_mediana | 172 | 238 | 66 |
| difensore | unita_avversarie_dopo_l_ultimo_anno_mediana | 4 | 6 | 2 |
| difensore | rapporto_di_forze_sul_fronte_mediana | 1,515 | 1,44 | -0,075 |
| difensore | rapporto_di_forze_col_solo_presidio_mediana | 3,38 | 4,15 | 0,77 |
| difensore | riserva_avversaria_mediana | 36 | 48 | 12 |
| difensore | fronte_davvero_piu_debole_pct | 96,7 | 98 | 1,3 |
| aggiratore | anni | 2000 | 1721 | -279 |
| aggiratore | campagne | 1999 | 2905 | 906 |
| aggiratore | anni_senza_campagna_pct | 0,1 | 5,3 | 5,2 |
| aggiratore | campagne_vinte_pct | 89,4 | 46,3 | -43,1 |
| aggiratore | campagne_perse_pct | 2,7 | 49 | 46,3 |
| aggiratore | campagne_interrotte_dall_inverno_pct | 7,9 | 4,8 | -3,1 |
| aggiratore | vinte_per_presa_pct | 22,4 | 28,3 | 5,9 |
| aggiratore | vinte_per_annientamento_pct | 67 | 17,9 | -49,1 |
| aggiratore | perse_per_presa_pct | 2,6 | 12,6 | 10 |
| aggiratore | perse_per_annientamento_pct | 0,1 | 36,4 | 36,3 |
| aggiratore | giornate_mediana_delle_decise | 18 | 19 | 1 |
| aggiratore | battaglie_per_anno | 1,7 | 3,07 | 1,37 |
| aggiratore | anni_senza_battaglie_pct | 6,5 | 6,9 | 0,4 |
| aggiratore | battaglie | 3407 | 5275 | 1868 |
| aggiratore | battaglie_vinte_pct | 49,9 | 28,4 | -21,5 |
| aggiratore | battaglie_cercate_dal_giocatore_pct | 88,7 | 88,4 | -0,3 |
| aggiratore | battaglie_cercate_dall_avversario_pct | 4,7 | 3,9 | -0,8 |
| aggiratore | battaglie_senza_un_colpo | 48 | 148 | 100 |
| aggiratore | battaglie_senza_un_colpo_pct | 1,4 | 2,8 | 1,4 |
| aggiratore | battaglie_sul_proprio_quartier_generale_pct | 0,1 | 0,2 | 0,1 |
| aggiratore | battaglie_sul_quartier_generale_avversario_pct | 88,7 | 86,5 | -2,2 |
| aggiratore | giri_per_battaglia_mediana | 14 | 12 | -2 |
| aggiratore | perdite_proprie_per_battaglia | 12,98 | 10,29 | -2,69 |
| aggiratore | perdite_avversarie_per_battaglia | 14,01 | 10,58 | -3,43 |
| aggiratore | occupazioni_del_proprio_quartier_generale_per_cento_campagne | 2,7 | 14,6 | 11,9 |
| aggiratore | occupazioni_respinte_pct | 0 | 1,7 | 1,7 |
| aggiratore | giornate_col_quartier_generale_scoperto_per_campagna | 20,69 | 19,48 | -1,21 |
| aggiratore | giornate_fronte_a_fronte_per_campagna | 5,79 | 4,56 | -1,23 |
| aggiratore | giornate_accanto_al_quartier_generale_avversario_per_campagna | 2,82 | 2,63 | -0,19 |
| aggiratore | giornate_senza_provviste_per_campagna | 4,47 | 5,3 | 0,83 |
| aggiratore | ordini_per_campagna | 83,86 | 54,71 | -29,15 |
| aggiratore | giornate_con_marce_per_campagna | 12,4 | 12,81 | 0,41 |
| aggiratore | riunioni_per_campagna | 1,43 | 0,38 | -1,05 |
| aggiratore | gruppi_rientrati_in_patria_per_cento_campagne | 23,1 | 54,7 | 31,6 |
| aggiratore | anni_con_scioglimenti_avversari_pct | 0 | 0,8 | 0,8 |
| aggiratore | misura_sciolta_avversaria_per_anno | 0 | 0,11 | 0,11 |
| aggiratore | misura_reclutata_per_anno | 29,58 | 34,07 | 4,49 |
| aggiratore | mantenimento_mediana | 91 | 46 | -45 |
| aggiratore | forze_proprie_dopo_l_ultimo_anno_mediana | 150 | 110 | -40 |
| aggiratore | forze_avversarie_al_primo_anno_mediana | 124 | 190 | 66 |
| aggiratore | forze_avversarie_dopo_l_ultimo_anno_mediana | 89 | 0 | -89 |
| aggiratore | unita_proprie_dopo_l_ultimo_anno_mediana | 7 | 12 | 5 |
| aggiratore | unita_avversarie_dopo_l_ultimo_anno_mediana | 8 | 0 | -8 |
| aggiratore | rapporto_di_forze_sul_fronte_mediana | 2,75 | 0,49 | -2,26 |
| aggiratore | rapporto_di_forze_col_solo_presidio_mediana | 3,75 | 0,83 | -2,92 |
| aggiratore | riserva_avversaria_mediana | 4 | 32 | 28 |
| aggiratore | fronte_davvero_piu_debole_pct | 96,6 | 92 | -4,6 |
| prudente | anni | 2000 | 1733 | -267 |
| prudente | campagne | 2000 | 2039 | 39 |
| prudente | campagne_vinte_pct | 47,9 | 52,8 | 4,9 |
| prudente | campagne_perse_pct | 16,9 | 21,5 | 4,6 |
| prudente | campagne_interrotte_dall_inverno_pct | 19,6 | 4 | -15,6 |
| prudente | campagne_richiamate_pct | 15,8 | 21,6 | 5,8 |
| prudente | vinte_per_presa_pct | 34,1 | 20,8 | -13,3 |
| prudente | vinte_per_annientamento_pct | 13,8 | 32 | 18,2 |
| prudente | perse_per_presa_pct | 14,8 | 19,1 | 4,3 |
| prudente | perse_per_annientamento_pct | 2 | 2,4 | 0,4 |
| prudente | giornate_mediana_delle_decise | 24 | 25 | 1 |
| prudente | battaglie_per_anno | 1,84 | 2,98 | 1,14 |
| prudente | anni_senza_battaglie_pct | 7 | 2,4 | -4,6 |
| prudente | battaglie | 3671 | 5167 | 1496 |
| prudente | battaglie_vinte_pct | 29,1 | 19,9 | -9,2 |
| prudente | battaglie_cercate_dal_giocatore_pct | 89,3 | 94,2 | 4,9 |
| prudente | battaglie_cercate_dall_avversario_pct | 7,8 | 2,9 | -4,9 |
| prudente | battaglie_senza_un_colpo | 30 | 49 | 19 |
| prudente | battaglie_senza_un_colpo_pct | 0,8 | 0,9 | 0,1 |
| prudente | battaglie_sul_proprio_quartier_generale_pct | 2,9 | 1,3 | -1,6 |
| prudente | battaglie_sul_quartier_generale_avversario_pct | 88,2 | 91,7 | 3,5 |
| prudente | giri_per_battaglia_mediana | 12 | 11 | -1 |
| prudente | perdite_proprie_per_battaglia | 11,04 | 10,08 | -0,96 |
| prudente | perdite_avversarie_per_battaglia | 11,75 | 10,06 | -1,69 |
| prudente | occupazioni_del_proprio_quartier_generale_per_cento_campagne | 16,2 | 20,3 | 4,1 |
| prudente | occupazioni_respinte_pct | 0,3 | 1 | 0,7 |
| prudente | giornate_col_quartier_generale_scoperto_per_campagna | 16,91 | 17,6 | 0,69 |
| prudente | giornate_fronte_a_fronte_per_campagna | 6,45 | 8,1 | 1,65 |
| prudente | giornate_accanto_al_quartier_generale_avversario_per_campagna | 4,23 | 6,24 | 2,01 |
| prudente | giornate_senza_provviste_per_campagna | 7,04 | 8,95 | 1,91 |
| prudente | ordini_per_campagna | 142,64 | 104,87 | -37,77 |
| prudente | giornate_con_marce_per_campagna | 12,89 | 15,81 | 2,92 |
| prudente | riunioni_per_campagna | 1,33 | 1,2 | -0,13 |
| prudente | richiami_impediti_per_campagna | 0,79 | 1,89 | 1,1 |
| prudente | gruppi_rientrati_in_patria_per_cento_campagne | 8,8 | 16,1 | 7,3 |
| prudente | anni_con_scioglimenti_avversari_pct | 0 | 0,5 | 0,5 |
| prudente | misura_sciolta_avversaria_per_anno | 0 | 0,05 | 0,05 |
| prudente | misura_reclutata_per_anno | 24,73 | 35,79 | 11,06 |
| prudente | mantenimento_mediana | 76 | 57 | -19 |
| prudente | forze_proprie_dopo_l_ultimo_anno_mediana | 127,5 | 132 | 4,5 |
| prudente | forze_avversarie_al_primo_anno_mediana | 124 | 190 | 66 |
| prudente | forze_avversarie_dopo_l_ultimo_anno_mediana | 126 | 0 | -126 |
| prudente | unita_proprie_dopo_l_ultimo_anno_mediana | 6 | 7 | 1 |
| prudente | unita_avversarie_dopo_l_ultimo_anno_mediana | 7 | 0 | -7 |
| prudente | rapporto_di_forze_sul_fronte_mediana | 1 | 0,97 | -0,03 |
| prudente | rapporto_di_forze_col_solo_presidio_mediana | 3,75 | 1,6 | -2,15 |
| prudente | riserva_avversaria_mediana | 36 | 20 | -16 |
| prudente | fronte_davvero_piu_debole_pct | 96,7 | 94,5 | -2,2 |
| manovriero | anni | 2000 | 1542 | -458 |
| manovriero | campagne | 1989 | 1882 | -107 |
| manovriero | anni_senza_campagna_pct | 0,6 | 12,3 | 11,7 |
| manovriero | campagne_vinte_pct | 87,8 | 67,8 | -20 |
| manovriero | campagne_perse_pct | 0,4 | 24,7 | 24,3 |
| manovriero | campagne_interrotte_dall_inverno_pct | 11,8 | 7,5 | -4,3 |
| manovriero | vinte_per_presa_pct | 11 | 33,8 | 22,8 |
| manovriero | vinte_per_annientamento_pct | 76,8 | 34 | -42,8 |
| manovriero | perse_per_presa_pct | 0 | 9,3 | 9,3 |
| manovriero | perse_per_annientamento_pct | 0,4 | 15,4 | 15 |
| manovriero | giornate_mediana | 14 | 21 | 7 |
| manovriero | giornate_mediana_delle_decise | 13 | 21 | 8 |
| manovriero | battaglie_per_anno | 1,23 | 2,42 | 1,19 |
| manovriero | anni_senza_battaglie_pct | 10,2 | 16,5 | 6,3 |
| manovriero | battaglie | 2452 | 3736 | 1284 |
| manovriero | battaglie_vinte_pct | 81,8 | 51,1 | -30,7 |
| manovriero | battaglie_cercate_dal_giocatore_pct | 88,5 | 80,2 | -8,3 |
| manovriero | battaglie_cercate_dall_avversario_pct | 4,2 | 7,7 | 3,5 |
| manovriero | battaglie_senza_un_colpo | 41 | 140 | 99 |
| manovriero | battaglie_senza_un_colpo_pct | 1,7 | 3,7 | 2 |
| manovriero | battaglie_sul_proprio_quartier_generale_pct | 0 | 2,9 | 2,9 |
| manovriero | battaglie_sul_quartier_generale_avversario_pct | 89,3 | 77,8 | -11,5 |
| manovriero | giri_per_battaglia_mediana | 15 | 14 | -1 |
| manovriero | perdite_proprie_per_battaglia | 15,36 | 13,05 | -2,31 |
| manovriero | perdite_avversarie_per_battaglia | 18,22 | 14,71 | -3,51 |
| manovriero | prese_senza_battaglia | 0 | 2 | 2 |
| manovriero | occupazioni_del_proprio_quartier_generale_per_cento_campagne | 0 | 10,5 | 10,5 |
| manovriero | occupazioni_respinte_pct | – | 2 | – |
| manovriero | giornate_col_quartier_generale_scoperto_per_campagna | 6,86 | 9,67 | 2,81 |
| manovriero | giornate_fronte_a_fronte_per_campagna | 4,2 | 4,35 | 0,15 |
| manovriero | giornate_accanto_al_quartier_generale_avversario_per_campagna | 1,31 | 1,94 | 0,63 |
| manovriero | giornate_senza_provviste_per_campagna | 1,97 | 4,47 | 2,5 |
| manovriero | ordini_per_campagna | 76,48 | 73,94 | -2,54 |
| manovriero | giornate_con_marce_per_campagna | 11,34 | 15,54 | 4,2 |
| manovriero | riunioni_per_campagna | 1,07 | 0,28 | -0,79 |
| manovriero | gruppi_rientrati_in_patria_per_cento_campagne | 7,5 | 12,6 | 5,1 |
| manovriero | anni_con_scioglimenti_avversari_pct | 0 | 0,3 | 0,3 |
| manovriero | misura_sciolta_avversaria_per_anno | 0 | 0,02 | 0,02 |
| manovriero | misura_reclutata_per_anno | 22,64 | 33,17 | 10,53 |
| manovriero | mantenimento_mediana | 77 | 35 | -42 |
| manovriero | forze_proprie_dopo_l_ultimo_anno_mediana | 109 | 82 | -27 |
| manovriero | forze_avversarie_al_primo_anno_mediana | 124 | 190 | 66 |
| manovriero | forze_avversarie_dopo_l_ultimo_anno_mediana | 84 | 0 | -84 |
| manovriero | unita_avversarie_dopo_l_ultimo_anno_mediana | 9 | 0 | -9 |
| manovriero | rapporto_di_forze_sul_fronte_mediana | 2,6 | 0,66 | -1,94 |
| manovriero | rapporto_di_forze_col_solo_presidio_mediana | 3,43 | 1,2 | -2,23 |
| manovriero | riserva_avversaria_mediana | 0 | 25 | 25 |
| manovriero | fronte_davvero_piu_debole_pct | 96,6 | 90 | -6,6 |
| principiante | anni | 2000 | 1901 | -99 |
| principiante | campagne | 1781 | 2131 | 350 |
| principiante | anni_senza_campagna_pct | 10,9 | 13,4 | 2,5 |
| principiante | campagne_vinte_pct | 64,6 | 44,7 | -19,9 |
| principiante | campagne_perse_pct | 26,7 | 51,1 | 24,4 |
| principiante | campagne_interrotte_dall_inverno_pct | 8,6 | 4,2 | -4,4 |
| principiante | vinte_per_presa_pct | 28,8 | 22,7 | -6,1 |
| principiante | vinte_per_annientamento_pct | 35,8 | 22,1 | -13,7 |
| principiante | perse_per_presa_pct | 13,4 | 32,7 | 19,3 |
| principiante | perse_per_annientamento_pct | 13,3 | 18,4 | 5,1 |
| principiante | battaglie_per_anno | 3,86 | 4,02 | 0,16 |
| principiante | anni_senza_battaglie_pct | 12,5 | 17,3 | 4,8 |
| principiante | battaglie | 7713 | 7646 | -67 |
| principiante | battaglie_vinte_pct | 13,2 | 12,6 | -0,6 |
| principiante | battaglie_cercate_dal_giocatore_pct | 91,8 | 91,3 | -0,5 |
| principiante | battaglie_cercate_dall_avversario_pct | 4,6 | 4,7 | 0,1 |
| principiante | battaglie_senza_un_colpo | 25 | 110 | 85 |
| principiante | battaglie_senza_un_colpo_pct | 0,3 | 1,4 | 1,1 |
| principiante | battaglie_sul_quartier_generale_avversario_pct | 81,2 | 78,4 | -2,8 |
| principiante | perdite_proprie_per_battaglia | 7,83 | 7,86 | 0,03 |
| principiante | perdite_avversarie_per_battaglia | 7,09 | 7 | -0,09 |
| principiante | occupazioni_del_proprio_quartier_generale_per_cento_campagne | 13,8 | 34,5 | 20,7 |
| principiante | giornate_col_quartier_generale_scoperto_per_campagna | 29,83 | 27,56 | -2,27 |
| principiante | giornate_fronte_a_fronte_per_campagna | 11,53 | 10,3 | -1,23 |
| principiante | giornate_accanto_al_quartier_generale_avversario_per_campagna | 8,75 | 7,07 | -1,68 |
| principiante | attese | 13 | 10 | -3 |
| principiante | attese_pct | 0,7 | 0,5 | -0,2 |
| principiante | attese_finite_con_l_inverno_pct | 15,4 | 10 | -5,4 |
| principiante | giornate_senza_provviste_per_campagna | 17,71 | 14,83 | -2,88 |
| principiante | ordini_per_campagna | 117,53 | 85 | -32,53 |
| principiante | giornate_con_marce_per_campagna | 18,03 | 16,55 | -1,48 |
| principiante | giornate_chiuse_col_comando_per_campagna | 15,93 | 11,97 | -3,96 |
| principiante | gruppi_dimenticati_per_campagna | 20,75 | 15,02 | -5,73 |
| principiante | marce_sbagliate_per_campagna | 1,35 | 1,15 | -0,2 |
| principiante | gruppi_rientrati_in_patria_per_cento_campagne | 61,8 | 52,4 | -9,4 |
| principiante | misura_reclutata_per_anno | 31,2 | 31,65 | 0,45 |
| principiante | mantenimento_mediana | 45 | 42 | -3 |
| principiante | forze_proprie_dopo_l_ultimo_anno_mediana | 80 | 77,5 | -2,5 |
| principiante | forze_avversarie_al_primo_anno_mediana | 124 | 190 | 66 |
| principiante | forze_avversarie_dopo_l_ultimo_anno_mediana | 103,5 | 123 | 19,5 |
| principiante | unita_proprie_dopo_l_ultimo_anno_mediana | 9 | 8 | -1 |
| principiante | unita_avversarie_dopo_l_ultimo_anno_mediana | 9 | 7 | -2 |
| principiante | rapporto_di_forze_sul_fronte_mediana | 0,83 | 0,65 | -0,18 |
| principiante | rapporto_di_forze_col_solo_presidio_mediana | 1,89 | 1,15 | -0,74 |
| principiante | riserva_avversaria_mediana | 31 | 36 | 5 |
| principiante | fronte_davvero_piu_debole_pct | 44,4 | 47,8 | 3,4 |
| distratto | anni | 2000 | 1672 | -328 |
| distratto | campagne | 1955 | 2101 | 146 |
| distratto | anni_senza_campagna_pct | 2,2 | 14,4 | 12,2 |
| distratto | campagne_vinte_pct | 80,6 | 57,9 | -22,7 |
| distratto | campagne_perse_pct | 7,4 | 31 | 23,6 |
| distratto | campagne_interrotte_dall_inverno_pct | 12 | 11,1 | -0,9 |
| distratto | vinte_per_presa_pct | 33 | 27 | -6 |
| distratto | vinte_per_annientamento_pct | 47,5 | 30,9 | -16,6 |
| distratto | perse_per_presa_pct | 3,9 | 15,5 | 11,6 |
| distratto | perse_per_annientamento_pct | 3,5 | 15,5 | 12 |
| distratto | giornate_mediana | 21 | 25 | 4 |
| distratto | giornate_mediana_delle_decise | 20 | 24 | 4 |
| distratto | battaglie_per_anno | 1,9 | 3,04 | 1,14 |
| distratto | anni_senza_battaglie_pct | 8 | 17,2 | 9,2 |
| distratto | battaglie | 3808 | 5090 | 1282 |
| distratto | battaglie_vinte_pct | 43,8 | 28,3 | -15,5 |
| distratto | battaglie_cercate_dal_giocatore_pct | 84,3 | 80,8 | -3,5 |
| distratto | battaglie_cercate_dall_avversario_pct | 7,2 | 10,6 | 3,4 |
| distratto | battaglie_senza_un_colpo | 47 | 138 | 91 |
| distratto | battaglie_senza_un_colpo_pct | 1,2 | 2,7 | 1,5 |
| distratto | battaglie_sul_proprio_quartier_generale_pct | 0,3 | 4,5 | 4,2 |
| distratto | battaglie_sul_quartier_generale_avversario_pct | 83,9 | 79 | -4,9 |
| distratto | giri_per_battaglia_mediana | 12 | 11 | -1 |
| distratto | perdite_proprie_per_battaglia | 11,59 | 9,82 | -1,77 |
| distratto | perdite_avversarie_per_battaglia | 12,98 | 11 | -1,98 |
| distratto | prese_senza_battaglia | 0 | 2 | 2 |
| distratto | occupazioni_del_proprio_quartier_generale_per_cento_campagne | 4,2 | 16,8 | 12,6 |
| distratto | occupazioni_respinte_pct | 0 | 1,1 | 1,1 |
| distratto | giornate_col_quartier_generale_scoperto_per_campagna | 12,42 | 14,87 | 2,45 |
| distratto | giornate_fronte_a_fronte_per_campagna | 7,51 | 7,21 | -0,3 |
| distratto | giornate_accanto_al_quartier_generale_avversario_per_campagna | 3,96 | 4,18 | 0,22 |
| distratto | attese | 17 | 10 | -7 |
| distratto | attese_pct | 0,9 | 0,5 | -0,4 |
| distratto | attese_senza_battaglia | 0 | 1 | 1 |
| distratto | attese_senza_battaglia_pct | 0 | 10 | 10 |
| distratto | giornate_senza_provviste_per_campagna | 7,49 | 8,08 | 0,59 |
| distratto | ordini_per_campagna | 90,17 | 86,68 | -3,49 |
| distratto | giornate_con_marce_per_campagna | 14,94 | 17,77 | 2,83 |
| distratto | giornate_chiuse_col_comando_per_campagna | 10,51 | 10,28 | -0,23 |
| distratto | gruppi_dimenticati_per_campagna | 12,32 | 11,89 | -0,43 |
| distratto | marce_sbagliate_per_campagna | 0,82 | 1,01 | 0,19 |
| distratto | riunioni_per_campagna | 1,14 | 0,4 | -0,74 |
| distratto | gruppi_rientrati_in_patria_per_cento_campagne | 28,4 | 72,6 | 44,2 |
| distratto | anni_con_scioglimenti_avversari_pct | 0 | 0,2 | 0,2 |
| distratto | misura_sciolta_avversaria_per_anno | 0 | 0,02 | 0,02 |
| distratto | misura_reclutata_per_anno | 24,25 | 31,11 | 6,86 |
| distratto | mantenimento_mediana | 62 | 42 | -20 |
| distratto | forze_proprie_dopo_l_ultimo_anno_mediana | 104 | 97 | -7 |
| distratto | forze_avversarie_al_primo_anno_mediana | 124 | 190 | 66 |
| distratto | forze_avversarie_dopo_l_ultimo_anno_mediana | 83 | 0 | -83 |
| distratto | unita_proprie_dopo_l_ultimo_anno_mediana | 7 | 12 | 5 |
| distratto | unita_avversarie_dopo_l_ultimo_anno_mediana | 7 | 0 | -7 |
| distratto | rapporto_di_forze_sul_fronte_mediana | 1,21 | 0,64 | -0,57 |
| distratto | rapporto_di_forze_col_solo_presidio_mediana | 2,62 | 1,17 | -1,45 |
| distratto | riserva_avversaria_mediana | 13 | 29 | 16 |
| distratto | fronte_davvero_piu_debole_pct | 78,9 | 76,6 | -2,3 |
| ordini_per_dodici_giornate | battaglie_per_anno | 0,17 | 0,3 | 0,13 |
| ordini_per_dodici_giornate | anni_senza_battaglie_pct | 83,4 | 78 | -5,4 |
| ordini_per_dodici_giornate | battaglie | 332 | 600 | 268 |
| ordini_per_dodici_giornate | battaglie_vinte_pct | 40,4 | 13,3 | -27,1 |
| ordini_per_dodici_giornate | giri_per_battaglia_mediana | 10 | 11 | 1 |
| ordini_per_dodici_giornate | perdite_proprie_per_battaglia | 9,16 | 9,53 | 0,37 |
| ordini_per_dodici_giornate | perdite_avversarie_per_battaglia | 12,58 | 11,73 | -0,85 |
| ordini_per_dodici_giornate | giornate_col_quartier_generale_scoperto_per_campagna | 71,4 | 79,64 | 8,24 |
| ordini_per_dodici_giornate | giornate_fronte_a_fronte_per_campagna | 85,67 | 85,44 | -0,23 |
| ordini_per_dodici_giornate | giornate_accanto_al_quartier_generale_avversario_per_campagna | 84,9 | 84,74 | -0,16 |
| ordini_per_dodici_giornate | campagne_d_attesa | 1668 | 1560 | -108 |
| ordini_per_dodici_giornate | campagne_d_attesa_pct | 83,4 | 78 | -5,4 |
| ordini_per_dodici_giornate | attese_senza_battaglia | 1868 | 1720 | -148 |
| ordini_per_dodici_giornate | attese_senza_battaglia_pct | 93,4 | 86 | -7,4 |
| ordini_per_dodici_giornate | giornate_senza_provviste_per_campagna | 150 | 186,56 | 36,56 |
| ordini_per_dodici_giornate | ordini_per_campagna | 99,61 | 95,7 | -3,91 |
| ordini_per_dodici_giornate | giornate_con_marce_per_campagna | 10,7 | 10,9 | 0,2 |
| ordini_per_dodici_giornate | gruppi_rientrati_in_patria_per_cento_campagne | 3,3 | 12 | 8,7 |
| ordini_per_dodici_giornate | misura_reclutata_per_anno | 11,99 | 12,84 | 0,85 |
| ordini_per_dodici_giornate | mantenimento_mediana | 139 | 128,5 | -10,5 |
| ordini_per_dodici_giornate | forze_proprie_dopo_l_ultimo_anno_mediana | 178 | 169 | -9 |
| ordini_per_dodici_giornate | forze_avversarie_al_primo_anno_mediana | 124 | 190 | 66 |
| ordini_per_dodici_giornate | forze_avversarie_dopo_l_ultimo_anno_mediana | 173 | 234 | 61 |
| ordini_per_dodici_giornate | unita_avversarie_dopo_l_ultimo_anno_mediana | 5 | 6 | 1 |
| ordini_per_dodici_giornate | rapporto_di_forze_sul_fronte_mediana | 1,79 | 1,455 | -0,335 |
| ordini_per_dodici_giornate | rapporto_di_forze_col_solo_presidio_mediana | 3,25 | 3,96 | 0,71 |
| ordini_per_dodici_giornate | riserva_avversaria_mediana | 31 | 36 | 5 |
| ordini_per_dodici_giornate | fronte_davvero_piu_debole_pct | 66,7 | 80 | 13,3 |
| specchio | campagne_vinte_pct | 23,3 | 10 | -13,3 |
| specchio | campagne_interrotte_dall_inverno_pct | 76,7 | 90 | 13,3 |
| specchio | vinte_per_presa_pct | 19,9 | 8 | -11,9 |
| specchio | vinte_per_annientamento_pct | 3,4 | 2 | -1,4 |
| specchio | giornate_mediana_delle_decise | 15 | 22 | 7 |
| specchio | battaglie_per_anno | 0,67 | 0,7 | 0,03 |
| specchio | anni_senza_battaglie_pct | 60 | 62 | 2 |
| specchio | battaglie | 1332 | 1400 | 68 |
| specchio | battaglie_vinte_pct | 60 | 42,9 | -17,1 |
| specchio | battaglie_cercate_dal_giocatore_pct | 55 | 42,9 | -12,1 |
| specchio | battaglie_cercate_dall_avversario_pct | 20 | 11,4 | -8,6 |
| specchio | battaglie_sul_proprio_quartier_generale_pct | 15 | 8,6 | -6,4 |
| specchio | battaglie_sul_quartier_generale_avversario_pct | 55 | 37,1 | -17,9 |
| specchio | giri_per_battaglia_mediana | 11 | 12 | 1 |
| specchio | perdite_proprie_per_battaglia | 9,4 | 11,09 | 1,69 |
| specchio | perdite_avversarie_per_battaglia | 11,5 | 12,29 | 0,79 |
| specchio | giornate_fronte_a_fronte_per_campagna | 10,92 | 13,12 | 2,2 |
| specchio | giornate_accanto_al_quartier_generale_avversario_per_campagna | 0,63 | 0,5 | -0,13 |
| specchio | giornate_senza_provviste_per_campagna | 15,28 | 20,42 | 5,14 |
| specchio | ordini_per_campagna | 336,71 | 426,68 | 89,97 |
| specchio | giornate_con_marce_per_campagna | 20,46 | 37,96 | 17,5 |
| specchio | anni_con_scioglimenti_avversari_pct | 0 | 2 | 2 |
| specchio | misura_sciolta_avversaria_per_anno | 0 | 0,36 | 0,36 |
| specchio | misura_reclutata_per_anno | 15,19 | 17,28 | 2,09 |
| specchio | mantenimento_mediana | 100 | 87,5 | -12,5 |
| specchio | forze_proprie_dopo_l_ultimo_anno_mediana | 163 | 170 | 7 |
| specchio | forze_avversarie_al_primo_anno_mediana | 124 | 190 | 66 |
| specchio | forze_avversarie_dopo_l_ultimo_anno_mediana | 146 | 187 | 41 |
| specchio | unita_avversarie_dopo_l_ultimo_anno_mediana | 6 | 4 | -2 |
| specchio | rapporto_di_forze_sul_fronte_mediana | 1,53 | 1,42 | -0,11 |
| specchio | rapporto_di_forze_col_solo_presidio_mediana | 2,5 | 2,56 | 0,06 |
| specchio | riserva_avversaria_mediana | 12 | 22,5 | 10,5 |
| specchio | fronte_davvero_piu_debole_pct | 36,6 | 46 | 9,4 |

## Le altre grandezze cambiate (per fronte, per anno, notizie, bivi, specchio)

Sono 5881; qui le cinquanta con lo scarto relativo più grande. Tutte stanno in `confronto.json`.

| grandezza | linea di base | adesso | scarto |
|---|---|---|---|
| profili/metodico/per_fronte/guado/perse_per_annientamento_pct | 0 | 8,8 | 8,8 |
| profili/metodico/per_fronte/guado/battaglie_sul_proprio_quartier_generale_pct | 0 | 4,9 | 4,9 |
| profili/metodico/per_fronte/guado/occupazioni_respinte_pct | 0 | 1,2 | 1,2 |
| profili/metodico/per_fronte/guado/anni_con_scioglimenti_avversari_pct | 0 | 0,5 | 0,5 |
| profili/metodico/per_fronte/guado/misura_sciolta_avversaria_per_anno | 0 | 0,08 | 0,08 |
| profili/metodico/per_fronte/guado/riserva_avversaria_mediana | 0 | 36 | 36 |
| profili/metodico/per_fronte/istmo/perse_per_presa_pct | 0 | 2 | 2 |
| profili/metodico/per_fronte/istmo/battaglie_senza_un_colpo | 0 | 19 | 19 |
| profili/metodico/per_fronte/istmo/battaglie_senza_un_colpo_pct | 0 | 1,6 | 1,6 |
| profili/metodico/per_fronte/istmo/battaglie_sul_proprio_quartier_generale_pct | 0 | 0,9 | 0,9 |
| profili/metodico/per_fronte/istmo/occupazioni_del_proprio_quartier_generale_per_cento_campagne | 0 | 3 | 3 |
| profili/metodico/per_fronte/istmo/occupazioni_respinte_pct | – | 12,5 | – |
| profili/metodico/per_fronte/istmo/attese_senza_battaglia | 0 | 1 | 1 |
| profili/metodico/per_fronte/istmo/attese_senza_battaglia_pct | 0 | 5,3 | 5,3 |
| profili/metodico/per_fronte/istmo/anni_con_scioglimenti_avversari_pct | 0 | 0,6 | 0,6 |
| profili/metodico/per_fronte/istmo/misura_sciolta_avversaria_per_anno | 0 | 0,08 | 0,08 |
| profili/metodico/per_fronte/pianura_lunga/perse_per_annientamento_pct | 0 | 4,9 | 4,9 |
| profili/metodico/per_fronte/pianura_lunga/anni_senza_battaglie_pct | 0 | 2,4 | 2,4 |
| profili/metodico/per_fronte/pianura_lunga/anni_con_scioglimenti_avversari_pct | 0 | 0,7 | 0,7 |
| profili/metodico/per_fronte/pianura_lunga/misura_sciolta_avversaria_per_anno | 0 | 0,12 | 0,12 |
| profili/metodico/per_fronte/pianura_lunga/riserva_avversaria_mediana | 0 | 27 | 27 |
| profili/metodico/per_anno/3/campagne_perse_pct | 0 | 9,6 | 9,6 |
| profili/metodico/per_anno/6/campagne_perse_pct | 0 | 21,9 | 21,9 |
| profili/metodico/per_anno/8/campagne_perse_pct | 0 | 8,1 | 8,1 |
| profili/metodico/per_anno/9/campagne_perse_pct | 0 | 11,4 | 11,4 |
| profili/diretto/per_fronte/guado/campagne_interrotte_dall_inverno_pct | 0 | 0,4 | 0,4 |
| profili/diretto/per_fronte/istmo/perse_per_presa_pct | 0 | 3,2 | 3,2 |
| profili/diretto/per_fronte/istmo/anni_senza_battaglie_pct | 0 | 3,1 | 3,1 |
| profili/diretto/per_fronte/istmo/battaglie_senza_un_colpo | 0 | 4 | 4 |
| profili/diretto/per_fronte/istmo/battaglie_senza_un_colpo_pct | 0 | 0,2 | 0,2 |
| profili/diretto/per_fronte/istmo/occupazioni_del_proprio_quartier_generale_per_cento_campagne | 0 | 3,4 | 3,4 |
| profili/diretto/per_fronte/istmo/occupazioni_respinte_pct | – | 0 | – |
| profili/diretto/per_fronte/istmo/anni_con_scioglimenti_avversari_pct | 0 | 0,1 | 0,1 |
| profili/diretto/per_fronte/istmo/misura_sciolta_avversaria_per_anno | 0 | 0,01 | 0,01 |
| profili/diretto/per_anno/2/forze_avversarie_sul_fronte | 36 | – | – |
| profili/diretto/per_anno/2/campagne_vinte_pct | 49,6 | – | – |
| profili/diretto/per_anno/2/campagne_perse_pct | 50,4 | – | – |
| profili/diretto/per_anno/2/battaglie | 2,02 | – | – |
| profili/attendista/per_fronte/guado/gruppi_rientrati_in_patria_per_cento_campagne | 0 | 0,2 | 0,2 |
| profili/aggiratore/per_fronte/guado/campagne_interrotte_dall_inverno_pct | 0 | 0,5 | 0,5 |
| profili/aggiratore/per_fronte/guado/perse_per_annientamento_pct | 0 | 30 | 30 |
| profili/aggiratore/per_fronte/guado/anni_con_scioglimenti_avversari_pct | 0 | 0,8 | 0,8 |
| profili/aggiratore/per_fronte/guado/misura_sciolta_avversaria_per_anno | 0 | 0,11 | 0,11 |
| profili/aggiratore/per_fronte/guado/riserva_avversaria_mediana | 0 | 37 | 37 |
| profili/aggiratore/per_fronte/istmo/perse_per_presa_pct | 0 | 0,3 | 0,3 |
| profili/aggiratore/per_fronte/istmo/battaglie_cercate_dall_avversario_pct | 0 | 0,3 | 0,3 |
| profili/aggiratore/per_fronte/istmo/battaglie_senza_un_colpo | 0 | 17 | 17 |
| profili/aggiratore/per_fronte/istmo/battaglie_senza_un_colpo_pct | 0 | 1,6 | 1,6 |
| profili/aggiratore/per_fronte/istmo/occupazioni_del_proprio_quartier_generale_per_cento_campagne | 0 | 0,3 | 0,3 |
| profili/aggiratore/per_fronte/istmo/occupazioni_respinte_pct | – | 0 | – |

## Grandezze nuove (7400)

`profili/metodico/fronti_per_anno`, `profili/metodico/anni_con_due_fronti_pct`, `profili/metodico/giornate_di_guerra_mediana`, `profili/metodico/fronti_aperti_dal_giocatore`, `profili/metodico/territori_presi_pct`, `profili/metodico/territori_presi_senza_difesa`, `profili/metodico/contrattacchi`, `profili/metodico/contrattacchi_per_cento_anni`, `profili/metodico/contrattacchi_respinti_pct`, `profili/metodico/contrattacchi_senza_difensori_pct`, `profili/metodico/rapporto_di_forze_nel_contrattacco_mediana`, `profili/metodico/chiamate_per_cento_fronti`, `profili/metodico/territori_dopo_l_ultimo_anno_mediana`, `profili/metodico/regni_vinti_pct`, `profili/metodico/anno_del_regno_vinto_mediana`, `profili/metodico/rendita_dopo_l_ultimo_anno_mediana`, `profili/metodico/rendita_avversaria_dopo_l_ultimo_anno_mediana`, `profili/metodico/per_fronte/capitale/anni`, `profili/metodico/per_fronte/capitale/corse`, `profili/metodico/per_fronte/capitale/campagne`, `profili/metodico/per_fronte/capitale/anni_senza_campagna_pct`, `profili/metodico/per_fronte/capitale/campagne_vinte_pct`, `profili/metodico/per_fronte/capitale/campagne_perse_pct`, `profili/metodico/per_fronte/capitale/campagne_interrotte_dall_inverno_pct`, `profili/metodico/per_fronte/capitale/campagne_richiamate_pct`, `profili/metodico/per_fronte/capitale/campagne_ferme`, `profili/metodico/per_fronte/capitale/vinte_per_presa_pct`, `profili/metodico/per_fronte/capitale/vinte_per_annientamento_pct`, `profili/metodico/per_fronte/capitale/perse_per_presa_pct`, `profili/metodico/per_fronte/capitale/perse_per_annientamento_pct`, `profili/metodico/per_fronte/capitale/giornate_mediana`, `profili/metodico/per_fronte/capitale/giornate_mediana_delle_decise`, `profili/metodico/per_fronte/capitale/battaglie_per_anno`, `profili/metodico/per_fronte/capitale/anni_senza_battaglie_pct`, `profili/metodico/per_fronte/capitale/battaglie`, `profili/metodico/per_fronte/capitale/battaglie_vinte_pct`, `profili/metodico/per_fronte/capitale/battaglie_cercate_dal_giocatore_pct`, `profili/metodico/per_fronte/capitale/battaglie_cercate_dall_avversario_pct`, `profili/metodico/per_fronte/capitale/battaglie_senza_un_colpo`, `profili/metodico/per_fronte/capitale/battaglie_senza_un_colpo_pct` …

