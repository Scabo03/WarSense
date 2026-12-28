# I difetti noti, ritrovati dal sistema

Prodotto da `scripts/bilanciamento.py ritrova` al commit `6014e85+modifiche`. Un difetto è ritrovato quando la sua grandezza supera la soglia: sul gioco com'è se è ancora presente, sulla variante di laboratorio che lo rimette — e non sul gioco — se è stato corretto.

| difetto | stato | profili | grandezza | soglia | sul gioco | sulla variante | verdetto |
|---|---|---|---|---|---|---|---|
| quartier_generale_avversario_scoperto | corretto | diretto, aggiratore | aperture_col_quartier_generale_avversario_scoperto | 0 | 0 | 1347 | RITROVATO sulla variante che lo rimette, e assente dal gioco |
| quartier_generale_preso_senza_battaglia | corretto | metodico, diretto | prese_senza_battaglia | 50 | 0 | 398 | RITROVATO sulla variante che lo rimette, e assente dal gioco |
| chi_aspetta_non_combatte_mai | presente | attendista | attese_senza_battaglia_pct | 50 | 79,6 | – | RITROVATO sul gioco com'è |
| ordini_per_dodici_giornate | presente | ordini_per_dodici_giornate | anni_senza_battaglie_pct | 25 | 83,4 | – | RITROVATO sul gioco com'è |

**quartier_generale_avversario_scoperto** — Il quartier generale avversario si apre senza una formazione armata sopra: caduta la formazione armata originaria di un fronte, sul quartier generale cominciava la ricognizione (S32a). Corretto nell'incarico 36 con la regola d'apertura: la prima casella alla formazione armata più numerosa.

**quartier_generale_preso_senza_battaglia** — Il presidio avversario lascia il proprio quartier generale per marciare su quello del giocatore, e un gruppo del giocatore vi entra senza combattere: una campagna su cinque alla build 36 (da 303 a 553 prese senza battaglia su 2 000 campagne, secondo il profilo). Corretto nell'incarico 37 con lo stratega di fronte, il cui presidio non esce. La variante di laboratorio fa nascere le campagne con la prima edizione delle regole: la condotta a pesi, senza ufficiale, senza la riserva che accorre, col passo delle colonne di allora.

**chi_aspetta_non_combatte_mai** — Il giocatore che arriva accanto al quartier generale avversario e aspetta non combatte più: il presidio non esce, e la campagna finisce con l'inverno (S32c). La grandezza: di tutte le attese — le campagne in cui un gruppo armato resta accanto al quartier generale avversario per almeno trenta chiusure di giornata — quante finiscono con l'inverno senza una battaglia da quando l'attesa comincia. È ancora il gioco di oggi. Lo stratega di fronte dell'incarico 37 non l'ha tolto, e per scelta: ogni uscita del presidio regalava il quartier generale (178 prese senza battaglia sul guado con la sortita accesa). Lo toglie il cantiere 3 del progetto d'insieme, che dà un costo all'attesa.

**ordini_per_dodici_giornate** — Chi dà ordini soltanto nelle prime dodici giornate di ogni campagna e chiude le altre col comando passa anni interi senza una battaglia: è il modo in cui il tester con VoiceOver ha giocato la build 35.
