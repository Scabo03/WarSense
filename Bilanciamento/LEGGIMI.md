# Il bilanciamento

Qui sta la base del bilanciamento del gioco (incarico 36): i giocatori simulati, il piano delle corse, i difetti che il sistema deve ritrovare da solo, la linea di base e i rapporti. Il motore che gioca sta nel pacchetto (`Codice/Sources/Verifica/Bilanciamento/`), lo strumento che misura è `scripts/bilanciamento.py`. La decisione e i suoi motivi sono in RDA-204; l'architettura in 05 §12.13.

## Il comando di ogni incarico

```
python3 scripts/bilanciamento.py confronta
```

Compila lo strumento, fa correre il piano sul codice com'è adesso, e scrive che cosa è cambiato rispetto alla linea di base: `Bilanciamento/ultima-corsa/confronto.md` (e `confronto.json`), accanto alle metriche e al rapporto della corsa. Dura circa quindici minuti su tredici processori (49 100 corse, 440 467 anni di gioco, dall'incarico 42, coi mille semi del tronco; erano cinque). Una corsa finisce quando l'ultimo regno avversario del piano è vinto. `WARSENSE_PROCESSORI=n` limita i processori che la corsa usa, per non togliere la macchina alle altre sessioni. Un incarico che tocca regole o valori riporta nel resoconto quel confronto; se il cambiamento è voluto, fa della corsa la linea di base nuova con `base` e lo dichiara.

## Gli altri comandi

| comando | che cosa fa |
|---|---|
| `scripts/bilanciamento.py corri` | corre il piano e scrive dati grezzi, metriche e rapporto in `Bilanciamento/ultima-corsa/` |
| `scripts/bilanciamento.py rapporto <cartella>` | rifà metriche e rapporto dai dati grezzi di una cartella |
| `scripts/bilanciamento.py base` | corre il piano, ne fa la linea di base nuova (`Bilanciamento/linea-di-base/`), e la rilegge dal file che si versiona |
| `scripts/bilanciamento.py rileggi [cartella]` | rifà le metriche dai dati grezzi versionati e RIFIUTA se non sono quelle scritte, o se servono più di 2 000 MB |
| `scripts/bilanciamento.py ritrova` | la prova che il sistema ritrova da solo i difetti noti (`difetti-noti.json`) |
| `scripts/bilanciamento.py specchio [campagne]` | lo specchio: ogni fronte a forze pari, dai due capi della mappa e a condotta pari |
| `scripts/bilanciamento.py traguardi [cartella]` | il cancello dei traguardi dei cantieri (`traguardi.json`), letto sulle metriche della linea di base o di una cartella; non fa correre nulla |

Opzioni: `--piano <file>`, `--profili <file>`, `--uscita <cartella>`, `--senza-compilare`. Una corsa singola raccontata giornata per giornata: `Codice/.build/bilanciamento/release/StrumentoVerifica --traccia <profilo> --profili Bilanciamento/profili.json [--seme n] [--anni n]` (un esempio è `Incarichi/36-2026-12-27-prodotti/bilanciamento/traccia-metodico.txt`: l'apertura con le caselle e gli atomi di ogni gruppo, poi un ordine per riga, delle due parti).

## I file

- `profili.json` — i giocatori simulati. Un profilo è un insieme di scelte, dal regno alla battaglia: quale fronte apre (il più debole per le notizie, il più forte, a rotazione, sempre lo stesso, a caso), chi tiene in patria, che cosa recluta e quando spende, se addestra e mantiene; come muove (dritto, aggirando, difendendo, come l'avversario), se entra nel quartier generale avversario o aspetta accanto, se evita le formazioni armate, quante guardie lascia, in quanti gruppi riunisce l'esercito, se torna a riprendere il proprio quartier generale, quando si ritira, se riordina, esplora, tende agguati; come combatte e a quante perdite si arrende; e gli ERRORI di chi gioca ascoltando, in millesimi: il gruppo dimenticato, la casella sbagliata, l'avversario non visto, l'occupazione non sentita, le notizie non ascoltate, l'inverno interrotto a metà. Dodici profili: `metodico`, `diretto`, `attendista`, `difensore`, `aggiratore`, `prudente`, `manovriero`, `principiante`, `distratto`, `difende_fermo` (il metodico che in difesa non esce), `ordini_per_dodici_giornate` (il tester della build 35), `specchio` (la condotta dell'avversario, giocata dalla parte del giocatore).
- `piano.json` — quali profili, quanti semi, quanti anni, quali BIVI. Un bivio prende un profilo e una scelta, e rigioca la stessa corsa con lo stesso seme una volta per ramo: fino alla scelta forzata i rami sono la stessa storia, e la differenza è l'effetto di quella scelta. Quindici bivi: il fronte del terzo anno, le notizie, chi resta in patria, che cosa reclutare, quando spendere, addestrare, come muoversi, entrare o attendere, la guardia al quartier generale, riprendere il quartier generale, in quanti gruppi, ritirarsi, riordinare, la resa in battaglia, come combattere.
- `difetti-noti.json` — i difetti che il sistema deve ritrovare da solo. Un difetto ancora presente dev'essere ritrovato sul gioco com'è; un difetto corretto dev'essere ritrovato sulla variante di laboratorio che lo rimette, e non sul gioco: così la correzione resta sorvegliata.
- `linea-di-base/` — `metriche.json`, `rapporto.md` e `traguardi.md` della corsa con cui ogni corsa successiva si confronta. Dall'incarico 37 i suoi dati grezzi sono versionati, compressi: `linea-di-base/corsa/corse.jsonl.gz` (una riga per anno di ogni corsa) e `specchio.jsonl.gz`. Dall'incarico 38 sono al formato 2 — ogni anno porta i suoi fronti: chi li ha aperti, le forze, le chiamate, che ne è stato del territorio. Dall'incarico 43 le righe compresse stanno A COLONNE, a blocchi di quattromila anni: non si perde nulla, e da 73 MB ne pesano 28 (`in_colonne` e `dalle_colonne` nello strumento; `traguardi` rifiuta un file sopra i 50 MB). Chi verifica rifà metriche e rapporto senza compilare il Motore con `python3 scripts/bilanciamento.py rapporto Bilanciamento/linea-di-base/corsa`: li legge a flusso, con circa un gigabyte fra tutti i processi (erano otto) e in quattro secondi; li scrive in quella cartella, e sono identici a quelli della linea di base. `WARSENSE_PROCESSORI=1` scende a 350 MB, in venti secondi.
- `traguardi.json` — i traguardi dei cantieri del progetto d'insieme (`Fondamenta/progetto-d-insieme.md` §9): per ciascuno la grandezza del rapporto, la fascia in cui deve stare, e lo stato — raggiunto, o da raggiungere dal cantiere indicato. Il cancello rifiuta il traguardo raggiunto che esce dalla fascia e quello da raggiungere che vi è entrato; il collaudo lo esegue sulla linea di base.
- `primo-rapporto.md` — il primo rapporto di bilanciamento, sulla linea di base della build 36: che cosa mostravano i numeri, e l'ordine di lavoro che se ne ricavava. Lo stato di quell'ordine di lavoro dopo il cantiere 1, coi numeri della linea di base nuova, è in `Fondamenta/progetto-d-insieme.md` §11.
- `ultima-corsa/` — l'uscita predefinita dei comandi; git la ignora.

## Come è fatto

- **Gioca col gioco vero.** Il motore delle corse usa `MotoreRegno`, `MotoreCampagna` e `MotoreBattaglia` per i soli comandi che il gioco dà a chi gioca; la campagna dell'anno è quella che il gioco apre (`PonteRegnoCampagna.scenario`: seconda edizione delle regole, ufficiale del fronte, riserva chiamata), e l'avversario è la `CondottaAvversaria` del gioco, che vi decide con lo `StrategaDiFronte`. La variante `regole_di_prima` fa nascere le campagne con la prima edizione: serve ai difetti noti. A ogni anno controlla gli invarianti del regno e dell'apertura (`SondaInvariantiRegno`): un anno con una violazione è contato a parte, e la linea di base ne ha zero.
- **Riproducibile.** Il caso di un profilo non ha stato: ogni estrazione è una funzione del seme e del punto in cui la si chiede (`Sorte`). Stesso codice, stessi profili, stesso piano: stesse righe, in qualunque ordine e su quanti processori si vuole.
- **Un formato solo.** Una riga JSON per anno di ogni corsa (`DatiGrezzi.swift`, formato 1): il regno prima e dopo, le notizie, la campagna con le sue battaglie, e una mappa aperta di misure. Tutte le grandezze del rapporto si ricavano da quelle righe, in Python.
- **Pronto per i campioni.** Il motore conosce la modalità di battaglia soltanto attraverso `ModalitaDelleCorse` (`MotoreDelleCorse.swift`): la modalità a sciami è una sua realizzazione, e quella a campioni vi entrerà come un'altra, con le proprie misure nella stessa mappa aperta e lo stesso strumento.
- **Lo specchio**, a forze pari, in due misure (incarico 37). *Dai due capi*: chi attacca — un profilo che riunisce l'esercito e marcia sul quartier generale avversario — gioca la mappa com'è e capovolta, contro lo stratega e l'ufficiale di quel fronte; dice se una mappa è vinta o persa in partenza. È un cancello del collaudo (`BilanciamentoTest.test_nessun_fronte_e_vinto_o_perso_in_partenza`): fra i due capi la quota di campagne vinte da chi attacca non differisce di più di un terzo, e da ciascuno almeno una campagna su cinque si decide. *A condotta pari*: lo stesso stratega e lo stesso ufficiale dalle due parti; dice se fra pari qualcosa accade. Le righe di `specchio.jsonl` portano la misura (`orientamento`: `com_e`, `capovolta`; nulla a condotta pari).

## Che cosa il sistema non fa

- Non misura l'interfaccia: lo fa il tester con VoiceOver (`scripts/tester.py`, `scripts/sessione-da-tester.sh`), che gioca partite intere attraverso lo schermo e riporta ciò che si sente.
- I profili sono regole scritte a mano, non giocatori che imparano: dicono che cosa accade a chi gioca in un certo modo, non qual è il modo migliore di giocare. Un profilo nuovo si aggiunge in `profili.json`; una scelta nuova è un campo di `Profilo.swift` e un punto di `Forzatura`.

## Il mondo nel bilanciamento (incarico 38)

- **Gli anni hanno più fronti.** Il motore delle corse gioca l'anno come il gioco lo dà: il contrattacco che il governo avversario apre in primavera, il fronte che il profilo apre, un secondo fronte insieme al primo o dopo, i fronti giocati a turno col più indietro per primo e il limite del calendario imposto a ciascuno, le chiamate dalla patria. Il rapporto ha una sezione «Il mondo, per profilo»: fronti per anno, anni con due fronti, giornate di guerra, territorio preso, contrattacchi e quanti respinti, chiamate, regni vinti e in che anno.
- **Le scelte dei profili** (`profili.json`, sotto `regno` e `campagna`): `secondo_fronte` (mai, insieme, dopo), `forza_per_un_altro_fronte` e `giornate_per_un_altro_fronte`, `difesa` (tutto, riserva, mai), `chiamata` (mai, subito, dopo_una_sconfitta), `difficolta`, `guardie_in_difesa`. Ciascuna ha il suo punto di forzatura e il suo bivio nel piano: `secondo_fronte`, `difesa_di_un_territorio`, `chiamata_dalla_patria`, `difficolta`, `guardia_in_difesa`.
- **La sonda del regno** riferisce cinque violazioni in più — territori, entrata, chiamata, fronti, formazioni rimaste su un fronte chiuso —, ciascuna col mutante che la fa scattare (`MondoNelBancoTest`).
- **Provare un valore senza toccare il gioco**: `Incarichi/38-2026-12-29-prodotti/bilanciamento/prova-di-una-variante.py` fa correre un piano ridotto con una cartella di valori sovrapposti e stampa le fasce; il rumore su quel piano è di circa tre punti.

## Le reclute, i viveri e la privazione nel bilanciamento (incarico 39)

- **Le scelte dei profili** (`profili.json`): sotto `regno`, `con_le_reclute` (apre, in_forze, attende) e `forza_con_le_reclute` — che cosa fa il profilo l'anno in cui ha in armi, da mandare, le sole reclute dell'ultimo inverno —; sotto `campagna`, `senza_viveri` (raccoglie, prosegue) — che cosa fa un gruppo che ha finito i viveri oltre la portata dei propri rifornimenti. Ciascuna ha il suo punto di forzatura e il suo bivio nel piano: `con_le_reclute`, `senza_viveri`. I bivi sono diciannove.
- **Le grandezze nuove del rapporto**: `anni_senza_fronti_pct`, `anni_delle_sole_reclute_pct` e quanti di quegli anni hanno un fronte, i fronti delle sole reclute vinti e perduti; e la privazione in battaglia — le battaglie in cui una sola parte è scesa senza provviste (`battaglie_senza_provviste_*`, `battaglie_contro_chi_e_senza_provviste_*`) contro quelle in cui tutte e due erano rifornite (`battaglie_rifornite_*`). Ogni battaglia dei dati grezzi porta `privazione_giocatore` e `privazione_avversario`, e l'anno `sole_reclute`.
- **Tutti i profili insieme.** Le metriche hanno una voce `tutti_i_profili`: le stesse grandezze sul tronco intero. Serve a ciò che non è di un modo di giocare ma del gioco: quanto pesa scendere in battaglia senza provviste si legge lì (`tutti_i_profili/battaglie_senza_provviste_perse_pct` contro `tutti_i_profili/battaglie_rifornite_perse_pct`).
- **Il difetto noto di S36i** ha la sua variante di laboratorio, `reclute_che_non_aprono`: l'anno delle sole reclute nessun fronte si apre, come il gioco imponeva fino alla build 38.
- **La sonda di campagna** riceve i valori dei viveri (`SondaInvariantiCampagna(taglie:viveri:)`) e rifà da sé il conto di ogni chiusura: chi ne fa nascere una per le corse glieli deve dare, o nei fronti della terza edizione riferisce `viveri_fuori_regola`.
- **Stampa in corso d'opera.** Lanciato con `python3 -u`, lo strumento scrive le righe man mano: senza, l'uscita rediretta su un file resta vuota fino alla fine della corsa.

## Lo stratega, le difese e le scorte nel bilanciamento (incarico 40)

- **Perché il presidio non esce.** Per ogni giornata d'assedio — un gruppo armato del giocatore accanto al quartier generale avversario, e nessuno sopra — i dati grezzi contano che cosa ne decide chi lo presidia (`misure.sortita_<motivo>`; i motivi sono `StrategaDiFronte.EsitoDellaSortita`, la stessa funzione che decide). Il rapporto li dà nella sezione «Lo stratega avversario», con l'andirivieni e le difese vuote.
- **L'andirivieni** (`andirivieni_avversari_pct`): delle marce dei gruppi armati avversari, quelle che ripetono la marcia di due marce prima. `passi_disfatti_avversari_pct` conta quelle che disfano la precedente: una su dieci è normale, perché un ripensamento ha un motivo.
- **Il richiamo dell'avversario.** Un fronte di difesa chiuso perché il governo avversario ha richiamato l'esercito sta fra le campagne vinte e fra le decise (`vinte_per_ritirata_avversaria_pct`); `campagne_richiamate_pct` resta la ritirata del giocatore.
- **Le scelte dei profili**: sotto `regno`, `scorte` (quante volte le compra in primavera); sotto `campagna`, `condotta_in_difesa` (come muove su un fronte che ha aperto l'avversario). Ciascuna ha il suo punto di forzatura e il suo bivio (`scorte`, `come_si_difende`). Il profilo `difende_fermo` è il metodico che in difesa resta attorno al proprio quartier generale: senza di lui il fronte di difesa vuoto non si vedeva.
- **La variante `regole_della_build_39`** fa nascere i fronti con la terza edizione delle regole: rimette il fronte di difesa vuoto e l'andirivieni. I difetti noti sono sette.
- **Provare in fretta.** Un piano ridotto di cinque profili per cento semi dura una decina di secondi: si prova una variante alla volta, tre insieme con quattro processori ciascuna, e soltanto la configurazione scelta si misura col piano intero. Sotto i cento semi il rumore passa i tre punti.

## Il meteo, i feriti, la marcia forzata e le acquisizioni nel bilanciamento (incarico 41)

- **Le scelte dei profili**: sotto `campagna`, `forza` (mai, per_riprendere, sempre) — quando un gruppo forza la marcia —; sotto `regno`, `acquisisce` — quali acquisizioni compra, nell'ordine in cui le vuole, una per inverno — e `denaro_per_le_leve`, quanto gli deve restare. Ciascuna ha il suo punto di forzatura (`forza`, `acquisisce`, con «nessuna» per non comprarne) e il suo bivio (`marcia_forzata`, `acquisizioni`). Un'acquisizione che i valori non hanno fa rifiutare la corsa (`FileDelBilanciamento.Errore.acquisizioneIgnota`): in silenzio non si comprerebbe mai.
- **Le grandezze nuove**: `acquisizioni_dopo_l_ultimo_anno_mediana` e `acquisizioni_avversarie_dopo_l_ultimo_anno_mediana`; nei dati grezzi, per anno, quella ordinata e quante ne hanno i due regni.
- **Il caso.** Dalla quinta edizione il tempo di un fronte è estratto. Viene dal seme della corsa: la stessa corsa dà lo stesso tempo, e due rami di un bivio hanno lo stesso tempo finché aprono gli stessi fronti negli stessi anni.
- **Le invarianti nuove della sonda**: `meteo_fuori_regola` (la sonda rifà le estrazioni) e `acquisizione_fuori_regola` (nessun regno ha ciò che non ha ordinato, per tutti e due).
- **Quanti semi.** Con cento l'errore tipo di uno scarto fra due rami è di due punti: un traguardo che vuole tre o cinque punti ne chiede trecento. Lo hanno i bivi `difficolta` e `scorte`.
- **I dati grezzi della linea di base** non portano più le notizie nelle righe dei bivi, dove nessuna grandezza le legge: da 58 a 34 MB, con le stesse metriche.

## La fortezza, il secondo regno e la fase antica nel bilanciamento (incarico 42)

- **Il tronco ha mille semi** (erano duecento). Con duecento la mediana delle forze del prudente andava da 124 a 145 secondo i semi, e il traguardo che la legge ne dipendeva. Con mille l'errore tipo di una quota di campagne è di mezzo punto. I bivi restano coi loro.
- **Lo specchio ha seicento campagne** per mappa e per verso: con trecento la selva oscillava attorno al cancello.
- **Le scelte dei profili**: sotto `campagna`, `rinforza` (chi resta fermo scava), `blocca` (davanti a una fortezza aspetta la sortita), `presidia_la_fortezza`; sotto `regno`, `costruisce` (una fortezza per inverno). Ciascuna ha il suo punto di forzatura e il suo bivio: `rinforzare`, `assediare`, `presidiare_la_fortezza`, `fortificare`.
- **Un bivio può durare di più del tronco**: `anni` e `regni` nel piano. `partita_lunga` e `passaggio` giocano fino a trenta anni contro due regni.
- **Le grandezze nuove**: le difese con e senza fortezza, gli assedi, il secondo regno (quanti lo vincono, quando, quanto dura, quante volte attacca), il passaggio di fase (quanti, in che anno, a che punto della partita).
- **Le invarianti nuove della sonda**: `fortezza_incoerente`, `opera_fuori_regola`, `fase_fuori_regola`.
- **Una partita già avanti.** `StrumentoVerifica --partita-avanti <assedio|secondo_regno> --profili <file> --uscita <cartella> [--traccia <profilo>] [--seme n]` scrive uno slot del regno giocato dal motore fino a quella situazione. Il gioco lo riprende da «Riprendi il regno»: serve al tester, che non può giocare otto anni per incontrare il secondo regno.

## Il regno lontano e la patria nel bilanciamento (incarico 43)

- **I dati grezzi a flusso.** Lo strumento legge a blocchi di corse intere e tiene in memoria le sole somme (`Raccolta`, `Raccolte`). Una grandezza nuova è una riga in `Raccolta` (che cosa si conta) e una in `misure` (che cosa se ne ricava); una mediana chiede i valori coi loro conti (`valori`), una quota due conti (`quanti`).
- **La partita intera**: il bivio `partita_lunga` gioca fino a quarantacinque anni contro tre regni, e `regno_lontano` la rigioca con le acquisizioni che fanno nascere Vereth forte in ciascuno dei cinque ambiti.
- **Le grandezze nuove**: il terzo regno (quanti lo vincono, quando, quanto dura, quante volte attacca) e gli attacchi alla patria (quanti, respinti, senza difensori). Gli attacchi alla patria non stanno fra i contrattacchi, che restano confrontabili con le linee di base di prima.
- **Le invarianti nuove della sonda**: `lontano_fuori_regola`; il fronte della patria e il territorio perduto con lei stanno in `fronte_fuori_regola` e `territori_fuori_regola`.
- **Le partite già avanti nuove**: `--partita-avanti <patria|regno_lontano|macchine|partita_compiuta>`.
- **Provare in fretta**: `Incarichi/43-2027-01-01-prodotti/bilanciamento/prova.py`, con `--regni 3 --anni 45` per le partite intere.
