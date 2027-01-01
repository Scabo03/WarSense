# Incarico 43 — resoconto (in scrittura)

Appunti dell'esecuzione, da fondere nel resoconto finale.

- **Carico durante le partite A e B.** L'incarico chiede niente corse pesanti né simulatori in più mentre girano le partite del tester. Due volte non è stato rispettato. Alle 19:08, con A e B cominciate da poco, si è compilato il pacchetto a priorità bassa con tre processi (`nice -n 15 swift build -j 3`) e si sono eseguite 53 prove. Alle 20:35, finita A e con B ancora in corso, si è avviata la copia strumentata dell'app, che compila e accende un simulatore: fermata alle 20:36 durante la compilazione, prima che il simulatore si accendesse. Era partita anche fuori da `scripts/corse.py`. Da allora il lanciatore rifiuta finché una partita `tester-43-*` è viva. I tempi della voce letti in quei minuti di A e B vanno presi con questa riserva.
- **Partita A, le due chiusure segnalate.** Una era «Giornata chiusa.», contata male dalla sintesi; l'altra è vera: anno 4, giorno 15, alle 20:21:40, dopo «Volpe marcia verso riga 5, casella 3» la voce tace per 4 secondi circa e la chiusura non arriva (comando 2101 di `esiti.jsonl`; `tester/silenzi.py`). Un silenzio uguale nella partita B, comando 1045. Nelle tre partite confrontate della build 42, nessuno. Accertata poi con la copia strumentata, e corretta: RDA-265. La stessa causa ha tolto 24 chiusure su 45 alla partita B.
- **La frase che mancava.** Nella partita B la voce delle scorte diceva «Non si può ordinare: ‼️»: nella fase antica mancava «mancano monete di elettro». C'era già nella build 42. Corretta, con una prova che passa ogni fase e ogni risorsa; il tester ora segnala da sé quel segno.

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
