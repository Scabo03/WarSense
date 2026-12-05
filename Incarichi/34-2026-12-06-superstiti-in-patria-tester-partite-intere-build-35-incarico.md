Incarico 34 — Consolidamento: i superstiti che tornano in patria, il tester sulle partite intere, la build 35

Che cos'è questo documento

È il primo messaggio di una sessione nuova. Vale per intero CLAUDE.md. Archivia questo incarico verbatim in Incarichi con il numero 34 e aggiorna l'indice. Leggi il resoconto dell'incarico 33, in particolare le sezioni «Ciò che non è verificato» e «Chiesto e non fatto», le registrazioni RDA-194, 197 e 198 e gli scostamenti S31g e S31n.

È un incarico di consolidamento, su un tema solo: verificare da cima a fondo, ascoltandola, la build costruita dal 33, e applicare le decisioni del titolare del 5 dicembre. Nessuna meccanica nuova oltre a quella decisa qui sotto.

Lo stato di partenza, da verificare

Il principale è a 93d7b19, con la build 34 su TestFlight caricata da 08125a2. Versione dei valori 0.17.0, con la 0.16.0 fra le compatibili; testi 0.1.1. Schemi dei giornali: battaglia 2, campagna 9, regno 3. Numeri usati fino a RDA-199 e S31r. Accerta che locale e remoto coincidano e che l'albero di lavoro sia pulito; se trovi altro, fermati e dichiaralo.

Convivenza e consumo

Valgono le regole di CLAUDE.md. Tieni la sessione sobria nei consumi: niente sotto-agenti, salvo corse davvero indipendenti e lunghe sui simulatori, e niente lavoro non chiesto che non serva a ciò che segue. Se la capacità non basta, fermati alla fine di una parte completa, carica la build se c'è qualcosa da far provare, e dichiara che cosa resta.

Ordine

Le parti vanno eseguite in quest'ordine.

Prima parte: le decisioni del titolare del 5 dicembre

I superstiti che non formano più uno sciame tornano in patria. La regola sostituisce quella di 01 §4.10.2 costruita nell'incarico 33. Un gruppo che esce da uno scontro con atomi che, resti compresi, non bastano a formare nemmeno uno sciame lascia subito la mappa. I suoi uomini però non sono persi: tornano con i superstiti a fine campagna e restano nel totale del regno, disponibili l'anno seguente con i loro tratti. Vale identico per le due parti: per l'avversario rientrano nel suo regno. Il gioco lo dichiara subito dopo l'esito dello scontro, con il nome del gruppo, il numero degli uomini e il fatto che rientrano in patria, e lo annota nel registro della campagna. Riscrivi 01 §4.10.2 e il punto di 02 che tratta l'annuncio, aggiorna RDA-194 e chiudi S31g con la decisione. Come i superstiti rientrati si ricompongono nel regno, in una formazione propria con il nome di prima oppure dentro altre, sceglilo secondo le regole della seconda tappa su nomi e specie, e dichiaralo. Verifica al banco del regno e alla misura della frequenza che le battaglie senza un colpo restino quante sono oggi, e che gli uomini rientrati compaiano nella primavera seguente.

Le altre due decisioni non cambiano il gioco. La quota di mantenimento resta 0,4: la proposta 1,2 non si applica, e se ne deciderà dopo aver giocato. Le giornate della presa del quartier generale restano tre. Scrivile entrambe in RDA-198 come decisioni del titolare del 5 dicembre.

Seconda parte: il tester sulle partite intere

Nell'incarico 33 il tester (scripts/tester.py) non ha giocato: la verifica con VoiceOver si è fermata ai percorsi a controlli. Adattalo alle righe nuove della patria e alla build attuale, e fagli giocare con VoiceOver, su iPhone e su iPad, almeno due anni interi del regno, con le battaglie giocate fino alla fine. Nel corso delle partite il tester deve: ascoltare le notizie a ogni schermata dell'inverno e in primavera; giocare fino in fondo la seconda campagna contro il presidio rinforzato dall'inverno dell'avversario; aprire il riordino dal pannello di un gruppo e confermarlo; usare almeno una volta il passo che spende tutto il turno; incontrare almeno un gruppo che rientra in patria per la regola della prima parte, nella propria parte e, se capita, in quella avversaria. Se una di queste situazioni non nasce dalla partita, preparala come fa chi tara, dalla cartella Documenti del simulatore, e dichiaralo. Riporta ciò che il tester ha sentito e ciò che lo ha bloccato o confuso, con i diari.

Terza parte: due verifiche che mancano

La durata degli annunci delle notizie. Con lo strumento dell'incarico 32 (Incarichi/32-2026-11-24-prodotti/annunci/misura-annunci.py), misura se l'annuncio delle notizie su tre fronti si sente per intero sui due apparecchi, anche con la voce veloce. Se viene interrotto, o è troppo lungo per essere seguito, proponi come accorciarlo, e applica la proposta solo se non cambia ciò che dice.

I salvataggi dal vivo. Installa sul simulatore l'app della build 34 compilata da 08125a2 e salva un regno, una campagna e uno scontro in corso. Poi installa sopra l'app nuova e verifica che cosa si riapre, come lo vedrà chi aggiorna dalla 34.

Quarta parte: le correzioni

Correggi i difetti che le prime tre parti mostrano, ciascuno con la prova vista fallire prima della correzione. Quelli che non riesci a correggere li dichiari, con la causa trovata.

Le verifiche e la build 35

Con il collaudo completo e la corsa delle sessioni verdi, carica la build 35 e verificala come d'uso. Dichiara la valutazione sulle versioni dei valori e dei tre schemi. La nota per il titolare dice in poche righe che cosa cambia per chi gioca.

Consegna

Come prescrive CLAUDE.md. In più, nel resoconto: per ogni parte, il commit e la prova che la verificano; per ciascuna partita del tester, l'apparecchio, gli anni e le battaglie giocati e il percorso del diario; ciò che il tester ha sentito delle notizie a ogni livello; la misura degli annunci, con i dati grezzi.
