Incarico 33 — Il passo sempre possibile, assetti e riordino, l'inverno degli avversari, e la build 34

Che cos'è questo documento

È il primo messaggio di una sessione nuova. Vale per intero CLAUDE.md. Archivia questo incarico verbatim in Incarichi con il numero 33 e aggiorna l'indice. Leggi il resoconto dell'incarico 32, in particolare RDA-187, 188, 189 e 191, e nel piano del regno la tappa 2, parte assetti e riordino, e la tappa 3.

Lo stato di partenza, da verificare

Il principale è a 4da5c70, con la build 33 su TestFlight compilata da c5bcb09. La versione dei valori è 0.16.0, con la 0.15.0 fra le compatibili. Gli schemi dei giornali sono: battaglia 2, campagna 9, regno 2. I numeri sono usati fino a RDA-192 e S30g. Accerta che locale e remoto coincidano e che l'albero di lavoro sia pulito; se trovi altro, fermati e dichiaralo.

Convivenza e consumo

Valgono le regole di CLAUDE.md. Usa i sotto-agenti soltanto per lavori davvero indipendenti e lunghi da eseguire, come le corse in parallelo sui simulatori: l'incarico 32 ha lavorato bene senza.

Ordine e priorità

Le parti sono tre e vanno eseguite in quest'ordine. Se la capacità non basta, fermati alla fine di una parte completa, carica la build e dichiara che cosa resta.

Prima parte: il passo sempre possibile

Decisione del titolare del 25 novembre. In battaglia un reparto può sempre fare un passo, spendendo tutto il volume del turno, anche quando il passo costerebbe più del volume disponibile. È la variante «tetto al passo» misurata in RDA-191: un reparto troppo ingombrante si muove lento, ma non resta immobile. La regola vale identica per le due parti, e il tattico deve saperla usare. Scrivila nel documento 01, dove si trattano il volume e il movimento in battaglia, e in 02. L'annuncio di un passo che consuma tutto il turno lo dichiara prima della conferma, perché il giocatore sa così che quel turno non farà altro. Tieni la ritirata dell'avversario per stallo di RDA-189 come rete di sicurezza. Misura se dopo la regola scatta ancora, e quante battaglie si chiudono senza perdite sulla mappa media.

Seconda parte: assetti e riordino

È l'ultima parte della tappa 2 del piano del regno, non costruita nell'incarico 31: 01 §4.7–4.11 e §5.6.8.1, lo scostamento S29l, il piano. Cambia il modo in cui un gruppo diventa un deck di battaglia, e chiede la schermata di ridistribuzione. Costruiscila come dicono i documenti. Verifica che, con gli assetti, il gruppo pesante della mappa media non resti più fermo per la sua mole. Rifai le misure toccate.

Terza parte: l'inverno degli avversari

È la tappa 3 del piano. Il regno avversario, d'inverno, recluta e si prepara con le stesse regole del giocatore, secondo 01 §14.7. In primavera il fronte trova le forze del regno avversario e non più quelle dello scenario, come stabilisce RDA-163. Comprende anche le notizie fra una stagione e l'altra, nella misura in cui il piano le mette in questa tappa. Gli scenari andranno comunque risistemati dal titolare: toccali soltanto quanto la tappa richiede, e dichiaralo.

Le notizie fra le stagioni

Decisione del titolare del 4 dicembre. Nella modalità a sciami le notizie sugli avversari restano mai del tutto certe, ma sono meno vaghe di come le descrive oggi 01 §5.9.1.7. Il fondo che arriva a chiunque non è più soltanto voce corsa: dà già indicazioni utili, anche se imprecise. La precisione cresce più in fretta con la penetrazione dei fronti, le conquiste, la ricognizione e le torri di osservazione, che devono continuare a fare una differenza che si sente. La deroga della modalità a campioni non cambia, e resta il limite di 01 §5.9.1.6 su che cosa le notizie possono riguardare. Scrivilo in 01 §5.9.1.7 e nella tappa 3 del piano, con i valori nei file di dati. Al banco del regno misura, per ciascuna delle quattro schermate dell'inverno, quanto le notizie si scostano dalla realtà, con e senza torri e ricognizione. Nel resoconto riporta qualche notizia per ciascun livello di precisione, trascritta da ciò che VoiceOver pronuncia al tester.

Le misure, e due proposte per il titolare

Alla fine rifai il banco del regno e la misura della frequenza delle battaglie, con le tre condotte. Riporta per ciascun fronte: le battaglie combattute vinte e perse, le campagne vinte, perse e interrotte dall'inverno, le prese del quartier generale nelle due direzioni, e le battaglie che non finiscono. Poi due proposte, misurate e non applicate, perché decide il titolare. La prima riguarda il mantenimento: nel banco dell'incarico 31 costava da 27 a 50 monete su una rendita di 200 e non scioglieva mai nulla, quindi proponi una quota che freni davvero l'accumulo, con l'effetto misurato. La seconda riguarda la presa del quartier generale: con l'avversario che cresce, proponi se tenere tre giornate o cambiarle, con l'effetto misurato.

Le verifiche e la build 34

Verifica ogni parte attraverso l'interfaccia, con il pilota e il tester con VoiceOver su iPhone e iPad. Con il collaudo completo e la corsa delle sessioni verdi, carica la build 34 e verificala come d'uso. Dichiara la valutazione sulle versioni dei valori e dei tre schemi, e se le partite salvate con la build 33 non si riaprono lo dicono la nota e il gioco. La nota per il titolare dice in poche righe che cosa cambia per chi gioca.

Consegna

Come prescrive CLAUDE.md. In più, nel resoconto: per ogni parte, il commit e la prova che la verificano; le tabelle prima e dopo delle misure, con i dati grezzi e lo strumento che le produce; le due proposte, con i numeri.

Due accorgimenti per non perdere tempo. Dopo il caricamento non aspettare l'esito dell'integrazione continua: il collaudo completo sulla macchina basta, e l'esito remoto lo controlla chi esamina il lavoro dal repo. Scrivi questa regola in CLAUDE.md. Inoltre, per fermare le corse che hai avviato tu, sul simulatore o al banco, prepara uno script che le fermi in base agli identificativi dei processi registrati al loro avvio, e non con filtri sulla riga di comando: nell'incarico 32 un filtro non ha fermato una corsa vecchia, e per una ventina di secondi otto processi hanno scritto agli stessi piloti. Se nella sessione la guida delle prove mostra altri difetti, correggili quando costano tempo, e dichiarali.
