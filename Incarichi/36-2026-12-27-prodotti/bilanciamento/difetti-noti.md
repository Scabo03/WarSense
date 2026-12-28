# I difetti noti, ritrovati dal sistema

Prodotto da `scripts/bilanciamento.py ritrova` al commit `4ce4cd8`. Un difetto è ritrovato quando la sua grandezza supera la soglia: sul gioco com'è se è ancora presente, sulla variante di laboratorio che lo rimette — e non sul gioco — se è stato corretto.

| difetto | stato | profili | grandezza | soglia | sul gioco | sulla variante | verdetto |
|---|---|---|---|---|---|---|---|
| quartier_generale_avversario_scoperto | corretto | diretto, aggiratore | aperture_col_quartier_generale_avversario_scoperto | 0 | 0 | 346 | RITROVATO sulla variante che lo rimette, e assente dal gioco |
| chi_aspetta_non_combatte_mai | presente | attendista | attese_senza_battaglia_pct | 50 | 91,7 | – | RITROVATO sul gioco com'è |
| ordini_per_dodici_giornate | presente | ordini_per_dodici_giornate | anni_senza_battaglie_pct | 25 | 30,1 | – | RITROVATO sul gioco com'è |

**quartier_generale_avversario_scoperto** — Il quartier generale avversario si apre senza una formazione armata sopra: caduta la formazione armata originaria di un fronte, sul quartier generale cominciava la ricognizione (S32a). Corretto nell'incarico 36 con la regola d'apertura: la prima casella alla formazione armata più numerosa.

**chi_aspetta_non_combatte_mai** — Il giocatore che arriva accanto al quartier generale avversario e aspetta non combatte più: il presidio non esce, e la campagna finisce con l'inverno (S32c). La grandezza: di tutte le attese — le campagne in cui un gruppo armato resta accanto al quartier generale avversario per almeno trenta chiusure di giornata — quante finiscono con l'inverno senza una battaglia da quando l'attesa comincia. È il gioco di oggi: lo correggerà lo stratega dell'avversario.

**ordini_per_dodici_giornate** — Chi dà ordini soltanto nelle prime dodici giornate di ogni campagna e chiude le altre col comando passa anni interi senza una battaglia: è il modo in cui il tester con VoiceOver ha giocato la build 35.
