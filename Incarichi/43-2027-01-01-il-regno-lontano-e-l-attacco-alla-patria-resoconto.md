# Incarico 43 — Il regno lontano e l'attacco alla patria — resoconto

Rami `incarico-43` e `incarico-43-guasti`, da `7147eff`, uniti e cancellati. Due build: la 43 col regno lontano e l'attacco alla patria, la 44 coi guasti delle macchine. Prodotti in `Incarichi/43-2027-01-01-prodotti/`.

## Lo stato di partenza

Come l'incarico lo dichiara: principale a `7147eff`, locale uguale al remoto, build 42 valida su App Store Connect, registro concorde (`scripts/controlla-build.py`). Integrazione continua su `7147eff`: corsa 53168479865 fallita senza eseguire un passo, «The job was not acquired by Runner of type hosted even after multiple attempts»; sullo stesso codice, `6078f4b`, la 53165512147 è verde.

## Le modifiche

| commit | che cosa |
|---|---|
| `ad6d33d` | dati grezzi a colonne letti a flusso, cancelli sul peso e sulla rilettura: `scripts/bilanciamento.py` |
| `5b4637f` | RDA-260, l'istruzione eseguita esce dalla coda: `Codice/Sources/Segnali/CodaAnnunci.swift` |
| `5fd78cd`, `fcdc408`, `44df96d` | RDA-261, 262, 263: regno lontano, attacco alla patria, partita compiuta, valori 0.26.0, partite salvate della build 42 |
| `a2c91a8` | partite già avanti, tester, prove sullo schermo |
| `658d11b` | la frase che mancava nella fase antica; il tester segnala `‼️` |
| `b70030a`, `648f092`, `b58297a` | RDA-265, la fine stimata di chi esce sopra un altro annuncio |
| `2f99d9f`, `beed478` | simulatori muti; i miglioramenti perduti detti per totali |
| `c0f8a4e`, `281ec6a` | diciassette guasti di proposito, tutti rifiutati: `cancelli-visti-fallire/` |
| `59c089c` | RDA-264, la taratura |
| `0cd6554`, `1f121eb` | linea di base definitiva; piano d'insieme 1.8, §11 |
| `07d08d9` | «se ne hai» nell'annuncio della patria; due prove sullo schermo aggiornate |

**Versioni.** Valori 0.26.0, con la 0.25.0 compatibile: cambiano regole che incidono su una partita in corso. Schemi 2, 9 e 5 e testi 0.1.1 fermi; terza edizione delle regole del regno (RDA-263). Provato su due salvataggi scritti dal codice della build 42.

**I guasti delle macchine** sono una seconda consegna, dopo la build 43: `1c9f86e` il Motore, la voce e la sonda; `b66c6e6` le frasi più corte; `0080bfe` coi guasti di proposito. Valori 0.27.0, con la 0.26.0 compatibile, settima edizione delle regole di campagna, schemi e testi fermi; provati su un salvataggio scritto dal codice della build 43 (`SalvataggiBuild43Test`).

## I dati grezzi

Il file passa da 76,4 a 27,7 MB (`ls`), 35,5 con la linea di base nuova, che ha un terzo di corse in più. Rifare metriche, rapporto e traguardi chiedeva 8,2 GB (`/usr/bin/time -l`) e ne chiede 1,45 (`bilanciamento.py rileggi`); le metriche rifatte sono identiche (`cmp`). I due cancelli si sono visti fallire: `cancelli-visti-fallire/dati-grezzi.txt`.

## La misura

Linea di base al commit `0080bfe`, coi guasti: 67 000 corse, nessuna violazione, 51 traguardi su 57, nessun rifiuto, i sette difetti noti ritrovati. Il confronto con la build 42 è in `bilanciamento/confronto-con-la-build-42.md` e, nelle grandezze che contano, in §11. Le sconfitte del metodico, da guardare per prime, sono 23,9 (limite 25).

## Che cosa si è sentito nelle quattro partite

Con VoiceOver, da `scripts/tester.py`; diari, sintesi e schermate in `tester/`. Le prime due girano sul codice di `a2c91a8`, le altre due su `b58297a`.

- **A, iPhone, `la-patria-attaccata`** (due anni, patria senza territori). L'attacco si annuncia in primavera con le cinque giornate che mancano; chi è chiamato arriva il giorno dopo. Due primavere di fila, due difese vinte, «La patria è salva». Poi due attacchi perduti, alla pianura lunga e all'istmo. Una chiusura non sentita su 59.
- **B, iPad, `il-regno-lontano`** (dal dodicesimo anno). D'inverno «Ora confini col regno di Vereth» e «La forza del regno di Vereth sta nel carico»; in primavera Vereth marcia sulla patria, non attacca quattro gruppi fermi e dopo venticinque giornate è richiamato (S41a). Presa la steppa, con 25 tiri dei tiratori e 4 delle macchine: bersaglio, efficacia e perdite si sentono. 24 chiusure su 45 non sentite: RDA-265.
- **C, iPhone, `i-tiratori-e-le-macchine`** (rocca, quindicesimo anno). Battaglia vinta contro chi sta dentro le mura, poi il quartier generale cade: la capitale resta a Vereth. Tre batterie e tre sciami di tiratori in campo e nessun tiro: il tester comanda otto sciami per turno e loro erano in fondo. Corretto nel tester dopo la partita. 15 chiusure su 15 sentite.
- **D, iPad, `la-partita-compiuta`** (dall'inverno della caduta). Il riquadro «La partita è compiuta», i regni vinti, il regno che continua; l'inverno e la primavera seguenti senza più notizie di nessuno.

**Che cosa fa di diverso dalla build 42.** L'avversario viene in casa; dopo Moldar c'è Vereth, di cui si sa un poco per volta; la partita ha una fine. L'istruzione eseguita non si legge più, e dopo una battaglia non si sentono i suoi fatti arretrati.

**E, per i guasti** (valori di quelle due partite alzati apposta, `regno-avanti-coi-guasti.py`): `i-guasti-delle-macchine`, un anno intero, tre guasti annunciati, macchine fuori dalla battaglia; `i-guasti-riparati`, otto giornate, guasto, ritorno e riparazione. Hanno cambiato la regola e la voce: la frase durava dodici secondi davanti alla chiusura della giornata, e tre su quindici il tester non le ha aspettate; e riparare soltanto sul quartier generale era impossibile, perché nella casella c'è la guardia. Ora vale anche la casella accanto.

**Difetti trovati ascoltando, tutti corretti.** «Difendi il territorio della patria», che territorio non è. Le chiusure mute di B (RDA-265), che RDA-260 aveva reso frequenti. «Non si può ordinare: ‼️»: nella fase antica mancava «mancano monete di elettro», già nella build 42. Cinque frasi uguali di fila per gli addestramenti perduti di una formazione, ora un totale solo.

**Le quattro chiusure della partita A dell'incarico 42.** Erano del gioco, non della macchina: RDA-260.

## Che cosa è andato storto

- **Carico durante le partite A e B.** L'incarico vieta corse pesanti e simulatori in più mentre il tester gioca. Due volte non è stato rispettato: alle 19:08 una compilazione a priorità bassa con 53 prove, a partite cominciate da poco; alle 20:35, con B in corso, la copia strumentata dell'app, fermata entro un minuto circa, prima che accendesse il simulatore. Era partita anche fuori da `scripts/corse.py`. I tempi della voce di quei minuti valgono con questa riserva.
- **RDA-265, prima via.** Zittire l'interrotto con un testo vuoto: misurata, non funziona, scartata (`annunci/via-scartata-silenzio/`).
- **Il volume dei simulatori.** La prima versione credeva allo zero che si legge all'accensione, e la prima ripetizione muta è rimasta a 60 fino a prima del diario.
- **Il primo collaudo completo è rosso**: 213 prove sul simulatore su 215. Non intermittenze: due prove descrivevano il gioco di prima, le notizie sulla pianura lunga col presidio vecchio e una terza primavera senza l'attacco alla patria. Aggiornate a ciò che si sente ora, e la seconda adesso pretende l'annuncio parola per parola. Leggendolo è uscito un difetto vero: a chi non ha territori si diceva che ne avrebbe perso uno.
- **La prima linea di base rifiuta tre traguardi**, la seconda uno: RDA-264. Tre corse da un quarto d'ora invece di una.
- **Unito prima del collaudo.** Il ramo dei guasti è andato su `principale` coi gruppi di prove principali verdi, ma prima del collaudo completo: la regola vuole il contrario. Sessioni e collaudo lo hanno poi trovato verde, e nulla è stato caricato nel frattempo.
- **Turni con altre due sessioni** sulla stessa macchina, concordati per messaggio su invito del titolare: il blocco pesante ha aspettato le loro finestre. Una compilazione altrui di 17 secondi è caduta su due rilevazioni, tolte dai tempi.

## Decisioni prese da solo che non sono nel registro

- **Due build invece di una.** La 43 è uscita con la parte finita; i guasti delle macchine, che toccano regole, battaglia, salvataggi e testi, sono la 44. In un primo momento li avevo rinviati al prossimo incarico per scelta: riletto l'incarico, che permette di fermarsi soltanto per capacità, li ho costruiti.
- **Una quarta prova a volume 60 non si è fatta**, per non far suonare il Mac dieci minuti: dichiarato nella ricetta qui sotto.

## Simulatori muti con VoiceOver acceso: la ricetta, per passarla ad altri progetti

Chiesta dal titolare durante l'incarico. Questa sezione si legge da sola, senza conoscere WarSense: serve a chi assiste il titolare per dare la stessa istruzione ad altri progetti.

**Il problema.** Le prove che accendono VoiceOver su un simulatore iOS fanno uscire la voce e i suoni dell'app dagli altoparlanti del Mac. Spegnere VoiceOver non si può: le prove raccolgono ciò che dice.

**La soluzione.** Il volume del singolo simulatore si mette a zero da riga di comando, con uno strumento che arriva con Xcode. VoiceOver continua a parlare, e le prove continuano a riceverne il testo.

    xcrun devicectl device settings audio --device <UDID> --volume 0     # da 0 a 100; il predefinito letto è 60
    xcrun devicectl device info audio --device <UDID>                    # rilegge: «Volume: 0»

Il simulatore dev'essere acceso. Il comando agisce soltanto sull'apparecchio nominato: letti prima e dopo, il volume del Mac e quello dei simulatori di altri progetti non sono cambiati. Visto con Xcode 27.3 (27C47), devicectl 699.4, simulatori con iOS 27.2. Con versioni precedenti non è provato: si controlla che `xcrun devicectl help device settings audio` esista.

**Le quattro trappole.**

1. *Lo zero dell'avvio è falso.* Un simulatore appena acceso legge 0 per circa sette secondi, accetta la scrittura, e poi torna da sé a 60. Chi azzera subito dopo l'accensione crede di esserci riuscito. Si aspetta che compaia il volume vero, oppure si azzera quando la prova è pronta, subito prima di accendere VoiceOver; e si rilegge dopo averlo acceso.
2. *Lo zero non dura.* Spento e riacceso il simulatore, il volume è di nuovo 60. Va rimesso a ogni accensione, dallo script che accende.
3. *`devicectl` consuma l'ingresso standard.* Dentro un ciclo di shell che legge un elenco di simulatori ne salta alcuni: gli si aggiunge `</dev/null`.
4. *Device Hub non serve, ed è rischioso.* Ha un comando per il suono, ma chiudendolo si spengono tutti i simulatori accesi, anche quelli di altri progetti.

**Che cosa adattare.** Ogni progetto agisce soltanto sui propri simulatori: lo script controlla il nome dell'apparecchio prima di toccarlo, e rifiuta gli altri. Il minimo è questo, con il nome del progetto al posto di NOME:

    muto() {  # $1 UDID di un simulatore acceso, del progetto
      xcrun simctl list devices | grep -F "($1)" | grep -q "^ *NOME " || { echo "non è nostro: $1" >&2; return 2; }
      local v=0 k=0
      leggi() { xcrun devicectl device info audio --device "$1" 2>/dev/null </dev/null | sed -n 's/^Volume: *//p'; }
      while [ $k -lt 30 ]; do v="$(leggi "$1")"; [ -n "$v" ] && [ "$v" != 0 ] && break; sleep 0.5; k=$((k+1)); done   # lo zero dell'avvio
      xcrun devicectl device settings audio --device "$1" --volume 0 >/dev/null 2>&1 </dev/null
      [ "$(leggi "$1")" = 0 ]   # dopo aver acceso VoiceOver si rilegge ancora
    }

Questa forma breve è stata eseguita così com'è scritta, con il nome di WarSense, in `bash` e in `zsh`, su un iPad simulato appena acceso: volume a zero in cinque secondi, ancora zero dodici secondi dopo, e rifiuto dell'apparecchio di un altro progetto. Lo script completo di WarSense è `scripts/volume-warsense.sh`.

**Come si è verificato.** La stessa partita di prova, comandata da uno script che ascolta VoiceOver, giocata cinque volte sullo stesso simulatore: una a volume 60, due a 0, due a 1. Sempre gli stessi 124 comandi nello stesso ordine, e sempre lo stesso insieme di frasi raccolte. Il diario non è identico riga per riga, e non lo è nemmeno fra due partite allo stesso volume, perché la prova campiona la voce a intervalli e a volte mette una frase nella riga accanto:

| Confronto | Righe diverse su 36 |
|---|---|
| 1 contro 1 | 5 |
| 60 contro 1 | 5 e 4 |
| 60 contro 0 | 6 e 5 |
| 0 contro 0 | 1 |

Il titolare aveva chiesto di abbandonare lo zero se pochi punti di volume avessero evitato problemi: il volume 1 non dà risultati diversi dallo zero, perciò è rimasto lo zero. Poi i tempi, su una copia dell'app che registra ogni annuncio, dove la frase da sentire è la chiusura di una giornata di gioco: 24 su 24 a tutti e due i volumi sull'iPhone, con mediana di 9,28 secondi a 60 e 9,26 a 0; 16 su 16 sull'iPad, 3,88 e 3,86. Infine l'inizio di un'altra partita ripetuto muto: 8 chiusure su 8 e le stesse azioni. Dati e strumenti in `Incarichi/43-2027-01-01-prodotti/muto/`; i rifiuti visti di proposito in `cancelli-visti-fallire/volume.txt`.

**Che cosa non è verificato.** Il suono che esce dagli altoparlanti non è stato misurato: si è riletto il volume dell'apparecchio. Manca una coppia di partite uguali entrambe a volume 60, perché avrebbe fatto rumore per dieci minuti. Chi confronta prove nuove con prove vecchie guarda le azioni, l'insieme delle frasi e quelle che non devono mancare, non l'uguaglianza delle righe.

**In un altro progetto, prima di adottarlo**, si ripete una prova breve già fatta e si controlla che raccolga le stesse frasi: la verifica di qui vale per il modo in cui WarSense ascolta VoiceOver, con l'interfaccia per le prove di XCTest.

## Collaudo, sessioni complete, build

- **Collaudo completo** (`scripts/collaudo-completo.sh`): il primo rosso, il secondo verde, 1 046 prove del pacchetto con 11 saltate e 215 su 215 sul simulatore. Il caricamento lo rifà da sé, verde. Estratti in `collaudo/`.
- **Sessioni complete** (`scripts/esegui-sessioni-complete.sh`): verdi, 144 campagne al dito, la parte nel Motore e 32 battaglie.
- **Build 43** da `4492fca`, caricata il 2 gennaio 2027 alle 03:16. Su App Store Connect (`scripts/asc_api.py`): VALID, non scaduta, treno 1.1.0, che è il più alto, nel gruppo di test interno, nota allegata; `build-caricate.md` concorde (`scripts/controlla-build.py`). La versione di marketing non è cambiata.
- **Build 44** da `70bd302`, coi guasti delle macchine, caricata il 2 gennaio 2027 alle 06:23. VALID, non scaduta, stesso treno, gruppo interno, nota allegata, registro concorde. Sessioni complete verdi prima del caricamento; il collaudo completo è quello che il caricamento esegue da sé, verde.

Macchina: macOS 27.0.1 (26A434), Xcode 27.3 (27C47), Swift 6.4.4; simulatori iOS 27.2.

## Fatto senza che fosse chiesto

- RDA-265 e la copia strumentata che l'ha spiegata (`annunci/`).
- La frase mancante della fase antica; i miglioramenti perduti detti una volta sola; nel tester, chi tira comanda prima degli altri, e il segno di una frase mancante si segnala da sé.
- Tre bivi del bilanciamento con più semi (RDA-264).
- Chiesti dal titolare durante l'incarico: i simulatori muti, e i turni con le altre sessioni.

## Chiesto e non fatto

- **Il cantiere 9 o il 7**: da lì riprende §11. Mi sono fermato dopo una parte completa, per giudizio e non per una misura: erano passate più di dodici ore dal primo commit e la sessione era già stata riassunta una volta, e il cantiere 9 chiede molte corse di taratura, una linea di base e un'altra consegna intera.
- **La partita C non prova il tiro**: le macchine e i tiratori erano in campo e il tester non li comandava. Il tiro in battaglia si sente nella B.
- **Non verificato:** il suono che esce dal Mac coi simulatori a zero; quanto un giocatore vero cada nella debolezza S41d.

## Tempi

| | |
|---|---|
| Partite del tester (`tempi.txt`) | A 5 263 s, B 5 740 s, C 2 895 s, D 637 s; coi guasti 2 067 s, e due riprese di otto e nove giornate |
| Ripetizioni per il volume | quattro volte la D, circa 640 s l'una; l'inizio della C |
| Linee di base (`corse.secondi`) | 836, 996 e 1 041 s; 1 048 coi guasti |
| Collaudo completo | 23 minuti il primo, 22 il secondo; 26 e 27 quelli col caricamento, archivio compreso |
| Sessioni complete | 61 minuti ogni volta, di cui 3 533 e 3 524 s la prova sull'interfaccia |
| Attesa delle altre sessioni | dalle 22:25 alle 23:47 del 1° gennaio, con lavoro leggero |
