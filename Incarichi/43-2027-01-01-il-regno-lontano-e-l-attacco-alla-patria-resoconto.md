# Incarico 43 — resoconto (in scrittura)

Appunti dell'esecuzione, da fondere nel resoconto finale.

- **Carico durante le partite A e B.** L'incarico chiede niente corse pesanti né simulatori in più mentre girano le partite del tester. Due volte non è stato rispettato. Alle 19:08, con A e B cominciate da poco, si è compilato il pacchetto a priorità bassa con tre processi (`nice -n 15 swift build -j 3`) e si sono eseguite 53 prove. Alle 20:35, finita A e con B ancora in corso, si è avviata la copia strumentata dell'app, che compila e accende un simulatore: fermata alle 20:36 durante la compilazione, prima che il simulatore si accendesse. Era partita anche fuori da `scripts/corse.py`. Da allora il lanciatore rifiuta finché una partita `tester-43-*` è viva. I tempi della voce letti in quei minuti di A e B vanno presi con questa riserva.
- **Partita A, le due chiusure segnalate.** Una era «Giornata chiusa.», contata male dalla sintesi; l'altra è vera: anno 4, giorno 15, alle 20:21:40, dopo «Volpe marcia verso riga 5, casella 3» la voce tace per 4 secondi circa e la chiusura non arriva (comando 2101 di `esiti.jsonl`; `tester/silenzi.py`). Un silenzio uguale nella partita B, comando 1045. Nelle tre partite confrontate della build 42, nessuno. Accertata poi con la copia strumentata, e corretta: RDA-265. La stessa causa ha tolto 24 chiusure su 45 alla partita B.
- **La frase che mancava.** Nella partita B la voce delle scorte diceva «Non si può ordinare: ‼️»: nella fase antica mancava «mancano monete di elettro». C'era già nella build 42. Corretta, con una prova che passa ogni fase e ogni risorsa; il tester ora segnala da sé quel segno.

## Simulatori muti con VoiceOver acceso: la ricetta, per passarla ad altri progetti (in scrittura)

Chiesta dal titolare il 2027-01-01, durante l'incarico; il titolare vuole che questa sezione basti a chi lo assiste per dare la stessa istruzione ad altri progetti. Va scritta perciò senza presupporre nulla di WarSense, e per intero anche dove ripete il repo.

Da dire, e stato di ciascun punto:

- Il problema: VoiceOver e i suoni dell'app escono dagli altoparlanti del Mac, e spegnere la voce toglierebbe alle prove ciò che raccolgono. ACCERTATO.
- Il comando: `xcrun devicectl device settings audio --device <UDID> --volume 0`, e per rileggere `xcrun devicectl device info audio --device <UDID>`. Un simulatore per volta, acceso; senza Device Hub. Visto con Xcode 27.3 (27C47), devicectl 699.4; il volume predefinito letto è 60. ACCERTATO che cambia il solo apparecchio nominato, e non il volume del Mac.
- La trappola dell'avvio: un simulatore appena acceso legge 0, accetta la scrittura e poco dopo torna a 60. Si azzera quando la prova è pronta, subito prima di accendere VoiceOver, e si rilegge dopo. ACCERTATO che succede; quando di preciso, DA MISURARE.
- La trappola del ciclo: `devicectl` legge l'ingresso standard, e dentro un `while read` salta gli apparecchi seguenti: gli si dà `</dev/null`. DEDOTTO da una lettura che ne aveva saltati, e sparito con un altro descrittore.
- Perché non Device Hub: chiudendolo si spengono tutti i simulatori accesi, anche degli altri progetti.
- Il cancello sul nome: ogni progetto agisce soltanto sui propri simulatori, riconosciuti dal nome.
- Se il volume sopravvive allo spegnimento del simulatore: DA MISURARE.
- La verifica: stessa partita ripetuta, diari confrontati riga per riga, chiusure contate. IN CORSO.
- Che cosa NON si è verificato: il silenzio in sé, con una misura del suono che esce dal Mac; si è riletto il volume dell'apparecchio. DA DECIDERE se c'è una via.
