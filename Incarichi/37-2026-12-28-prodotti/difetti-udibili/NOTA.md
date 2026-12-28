# Incarico 37 — I difetti che si sentono giocando: nota del ramo `incarico-37-difetti-udibili`

Ramo nato da `ee37332`; primo commit `2bc9ff6` (lavoro in corso), poi il commit che porta questa nota. Nessuna fusione. Macchina: Xcode 27.3, simulatori «WarSense iPhone Air» e «WarSense iPad Pro 13» (iOS 27.2); per il pilota le istanze 2, per il collaudo la 1. Percorsi dei prodotti relativi a `Incarichi/37-2026-12-28-prodotti/`.

## Che cosa è verde

- `./scripts/collaudo-completo.sh` (avviato con `scripts/corse.py`, 19:31–19:40 del 28 dicembre, 8 minuti e 49 secondi): pacchetto 779 prove eseguite, 5 saltate, 0 fallite (Segnali 96, Confini 8, Motore 392, Verifica 119, Sessione 92, Dati 72); ospitate e d'interfaccia 185 su 185 (168 ospitate, 17 d'interfaccia). Riepilogo in `difetti-udibili/collaudo.txt`. Il collaudo è girato sul codice definitivo; dopo sono cambiati soltanto documenti (`scripts/controlla-deleghe.py` rieseguito: 14 documenti, nessuna delega).
- Impronte dei Contenuti rigenerate e coerenti (`scripts/rigenera-impronte.py --verifica`); versione dei testi ferma a 0.1.1, valori non toccati.
- Fuori perimetro: `git diff ee37332 -- Codice/Sources/Motore Codice/Sources/Verifica Bilanciamento scripts/bilanciamento.py Codice/Sources/Contenuti/Valori` è vuoto.

## 1. S33k — la battaglia persa che chiude la campagna con «Hai vinto»

**Causa** (Motore, `applicaEsitoInCampagna`; diario `36-…/tester/iphone/partita-di-due-anni`): il gruppo avversario vince la battaglia, ne esce con atomi che non formano uno sciame e rientra nel suo regno; era l'ultimo armato, e la campagna si conclude per annientamento. La frase della conclusione superava «Battaglia persa» e il ritorno dei superstiti prima che fossero detti.

**Cambiato.** `Codice/Sources/Segnali/SignificatiCampagna.swift` (`NessoDellaConclusione`, `nesso(fra:)`, `nesso(dellaConclusioneDi:)`, `conclusione(col:)`, `annunci(per:)`), `Segnali.swift` (`AnnuncioDaDire`), `PuntoSegnali.swift` (i fatti di un'azione tradotti insieme), `SignificatiRegno.swift` (`dichiarazioneDiConclusione(…nesso:)`), testi in `Annunci.strings` e `.stringsdict`; nell'app `PartitaCampagna.swift` (`nessoDellaConclusione()`), `SchermataPatria.swift`, `SchermataMappaCampagna.swift` (`riporta`). Le regole non cambiano.

**La regola 7.1 del progetto d'insieme.** Il nesso non decide chi vince: legge chi ha vinto l'ultima battaglia (fatto `battagliaConclusa`, o ultima voce del registro) e chi il Motore ha dichiarato vincitore (`campagnaConclusa`, o `stato.conclusione`), e sullo stato usa la frase soltanto se chi ha perduto la campagna non ha gruppi armati (`stato.gruppiArmati(di:)`). Con le due parti insieme a zero: se il Motore dà la campagna a chi ha vinto la battaglia (edizione 2), i due esiti vanno insieme e non c'è nesso; se la dà all'altro, il nesso c'è. Nessun dato che il Motore non esponga è servito. Non provato contro il Motore della sessione principale, che su `origin/incarico-37` non c'era: le prove usano fatti e stati scritti a mano per i due vincitori, e campagne in cui al vincitore resta un gruppo, che non dipendono da quella regola.

**Prove.** `Codice/Tests/SegnaliTest/NessoDellaConclusioneTest.swift` (9), `Applicazione/ProveOspitate/CompletamentoDellaCampagnaTest.swift` (`test_S33k_…`, 2: sulla mappa e in patria; alla ripresa). Viste fallire: `cancelli-visti-fallire/s33k-la-conclusione-senza-il-nesso.txt`, `s33k-la-dichiarazione-senza-il-nesso.txt`, `s33k-il-nesso-non-letto-sullo-stato-alla-ripresa.txt`, `s33k-il-nesso-che-presume-il-vincitore.txt`.

**Prima** (diario del tester, incarico 36): «Campagna conclusa: l'avversario non ha più gruppi armati. Hai vinto»; dichiarazione «Vittoria: l'avversario non ha più gruppi armati sul fronte…» sopra «Battaglie vinte: 0. Battaglie perse: 1». **Dopo** (prova ospitata: annunci consegnati al punto dei segnali e dichiarazione letta nell'ordine d'accessibilità): «Campagna conclusa: hai perso la battaglia, ma la formazione avversaria ne esce con 2 atomi, che non bastano a formare uno sciame, e rientra nel suo regno. L'avversario non ha più gruppi armati: hai vinto»; «Vittoria: hai perso l'ultima battaglia, ma la formazione avversaria ne è uscita con 2 atomi, che non bastavano a formare uno sciame, ed è rientrata nel suo regno. L'avversario non ha più gruppi armati sul fronte del guado»; alla ripresa «…ma dopo di essa l'avversario non ha più gruppi armati sul fronte del guado». **Non sentito con VoiceOver**: il caso non si ottiene a comando in una partita.

## 2. S33l — l'annuncio di primavera

**Cambiato.** `SignificatiRegno.swift` (`composizionePerTotali`, `ingressoInFila`, `supera`, `annunci(per:)`), `PuntoSegnali.swift`, testi `regno.reclute_intestazione` e `regno.reclute_in_fila_*`. Reclute per totali di specie e in fila sotto un'intestazione; l'annuncio che apre l'inverno, una sua schermata o la primavera supera ciò che attende, e le notizie lo seguono.

**Prove.** `Codice/Tests/SegnaliTest/AnnuncioDiPrimaveraTest.swift` (6); aggiornate le frasi fissate in `TraduttoreRegnoTest`, `TraduttoreRegnoSecondaTappaTest`, `PatriaTest`, `SecondaTappaDelRegnoTest`. Viste fallire: `cancelli-visti-fallire/s33l-*.txt` (3).

**Misure.** Caratteri (stessa primavera, `AnnuncioDiPrimaveraTest`): 474 → 209. Secondi fra «Prosegui alla primavera» e l'inizio delle notizie, `difetti-udibili/misura-della-primavera.py` col pilota (due formazioni di reclute; uscite in `difetti-udibili/primavera/`):

| | prima (app di `ee37332`) | dopo |
|---|---|---|
| iPhone, aspettando la quiete | 33,6 | 22,92 |
| iPad, aspettando la quiete | 33,5 | 23,19 |
| iPhone, proseguendo subito | 53,08 | 22,96 |
| iPad, proseguendo subito | 53,14 | 22,98 |

Prima, proseguendo subito, si sentivano finire le notizie della quarta schermata e l'annuncio di primavera cominciava a 19,8 s; dopo comincia a 0 s e l'ordine è sempre annuncio, «Anno 2, primavera», notizie. I 23 secondi che restano sono il riporto e le due formazioni.

## 3. S33m — la mappa otto per otto sull'iPhone

**Cambiato.** `Applicazione/Sorgenti/VistaMappa.swift` (`Geometria`, `adatta`), `SchermataMappaCampagna.swift` (`disponiLaMappa`, `viewDidLayoutSubviews`). **Prova.** `Applicazione/ProveOspitate/MisuraDellaMappaTest.swift` (4: la regola su ogni larghezza; l'otto per otto su nove larghezze d'iPhone; il dieci per dieci che non si comprime; orizzontale, iPad e rotazione). Viste fallire: `cancelli-visti-fallire/s33m-la-mappa-a-misura-fissa.txt` (è anche la riproduzione: 536 punti in 420), `s33m-la-mappa-compressa-sotto-il-bersaglio-minimo.txt`. In orizzontale e a testo grande: `PorzioneVisibileTest`, `TestoDinamicoTest`, `StabilitaDellaDisposizioneTest`, `RaggiungibilitaTest`, `TaglieEOrientamentiInterfacciaTest`, verdi nel collaudo.

**Prima**: sei colonne e parte della settima (`36-…/tester/iphone/partita-di-due-anni/schermate/campagna-anno-1-apertura.png`). **Dopo**: otto colonne e otto righe nello schermo dell'iPhone Air, caselle di 49,5 punti (`difetti-udibili/pannello/schermate-iphone/mappa-del-guado-otto-per-otto.png`, schermata del pilota); le misure per larghezza in `difetti-udibili/mappa/misura-per-larghezza.txt`. Non provato con un dito sul simulatore: lo dicono le cornici.

## 4. I pannelli annunciati «Avviso»

**Cambiato.** `Applicazione/Sorgenti/PannelloAzioni.swift` (nuovo, uno per tutte le schermate) al posto di ogni `UIAlertController` in `SchermataBattaglia.swift`, `SchermataMappaCampagna.swift` (gruppo, conferma della revoca e del richiamo, ripiegamento) e `SchermataPatria.swift` (scelta del fronte). Etichette delle voci invariate. Undici file di prove ospitate migrati dal tipo dell'avviso a quello del pannello, senza cambiare ciò che pretendono; due (`ToccoDirettoTest`, `TestoDinamicoTest`) ora attendono che il pannello sia comparso prima di guardare.

**Prove.** `ConfiniTest.test_00_7_nessun_avviso_di_sistema_il_pannello_delle_azioni_e_uno`; `PannelloAzioniTest` (5 nuove, 5 adattate); `TestoDinamicoTest` (i due pannelli con ogni controllo, e `vociNonRaggiungibili`); `ImpiantoInterfacciaTest.test_02_6_7_…` (`app.alerts.count == 0`). Viste fallire: `cancelli-visti-fallire/pannello-*.txt` (8). Un difetto vero trovato dalla prova nuova e corretto: alla dimensione del testo più grande le ultime due voci del pannello di un gruppo erano alte zero punti (priorità di un vincolo).

**Prima** (`34-…/tester/sintesi-due-anni.txt`): «Avviso!» 81 e 84 volte in due partite di due anni. **Dopo** (`difetti-udibili/pannello/ascolto-iphone.txt`, `ascolto-ipad.txt`, `ascolto-dei-pannelli.py` col pilota): «Su quale fronte? Heading» e «Azioni per Lupo in riga 7, casella 5 Heading» a 0,78 s dal doppio tocco; scorrendo, le voci nell'ordine e poi «Chiudi il pannello» (sull'iPhone il fuoco resta lì; sull'iPad passa alla maniglia della finestra di iPadOS, non a ciò che sta sotto); nessun elemento di tipo avviso nell'albero; chiuso il pannello il fuoco torna sulla casella. Schermate in `difetti-udibili/pannello/schermate-*/`. Il gesto di fuga è provato dalle prove ospitate, non dato sul simulatore.

## 5. «Tastiera visibile» sull'iPad

**Causa**: non lo dice il gioco. Lo fa dire il comando da tastiera con cui il pilota chiede a VoiceOver la pronuncia intera; l'annuncio taglia ciò che VoiceOver stava dicendo. Riprodotto sul secondo iPad, stesso percorso: senza copie 0 (`difetti-udibili/tastiera-visibile/prima-ipad-senza-copie.txt`); con le copie da tastiera 7 copie su 15 tornano «Tastiera visibile» (`prima-ipad-con-le-copie-da-tastiera.txt`).

**Cambiato.** `Applicazione/Esplorazione/SessioneInterattivaTest.swift`: sull'iPad la copia si chiede col gesto di VoiceOver (quattro tocchi, tre dita) su un comando grande e scoperto, soltanto per le pronunce troncate; sull'iPhone resta la tastiera; `INTERATTIVO_COPIA` impone la via. **Dopo** (`dopo-ipad-con-le-copie-col-gesto.txt`): 8 copie col gesto, intere, da 6,0 a 6,2 s ciascuna, 0 pronunce che nominano la tastiera. È uno strumento, non ha una prova che lo sorvegli. Durante la messa a punto il pilota è caduto una volta («unable to compute coordinates for gesture») e in un'altra corsa non ha trovato su che cosa dare il gesto: corretti entrambi nella scelta dell'elemento.

## Numeri usati

RDA-208 (pannello, nesso, annuncio di primavera) e RDA-209 (misura della mappa, copia col gesto) in `Fondamenta/registro-decisioni-architetturali.md`, in coda. S34 (a–e) in `registro-scostamenti.md`, in coda; S33k, S33l e S33m chiusi nelle loro voci. `Fondamenta/02-accessibilita.md` è alla versione 2.14 (nuovi 2.7.1, 5.7.1, 6.5.7.1, 6.5.8.1, 6.6.3.1, 10.2.1). Le due code dei registri confliggeranno con le voci della sessione principale: si tengono entrambe.

## Non fatto, non verificato

- **Le due partite brevi del tester** (iPhone e iPad, un anno, col pannello nuovo) non sono state giocate. `scripts/tester.py` non è stato toccato né fatto girare: le etichette su cui si regge sono invariate e i pannelli si aprono e si chiudono col pilota sui due apparecchi, ma che giochi una partita intera col pannello nuovo, e sull'iPad col gesto di copia, non è verificato.
- Il gesto di copia è provato su otto copie in patria; non sulla mappa, in battaglia, né con un pannello aperto.
- S33k non risentito con VoiceOver; il nesso non entra nei registri della campagna e della patria (S34a).
- Le righe della patria dicono ancora le reclute reparto per reparto (S34b).
- Dopo una rotazione l'ingrandimento della mappa torna a quello di partenza.
- `scripts/sessione-da-tester.sh` non è stato toccato.

## Tempi

Collaudo completo 8 min 49 s. Compilazione dell'app e delle prove da 3 a 12 s per giro; le prove ospitate scelte da 30 a 100 s per giro. Simulatore col pilota: circa un'ora e mezza fra riproduzioni, misure prima e dopo e ascolti (18:04–18:57 e 19:12–19:54).
