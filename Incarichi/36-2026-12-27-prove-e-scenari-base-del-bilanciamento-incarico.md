Incarico 36 — Le prove e gli scenari, rifatti come base del bilanciamento

Che cos'è questo documento

È il primo messaggio di una sessione nuova. Vale per intero CLAUDE.md. Archivia questo incarico verbatim in Incarichi con il numero 36 e aggiorna l'indice.

Prima di tutto, la regola nuova

Il titolare ha già fissato ciò che vuole dal gioco. Tutto il resto lo decidi tu: design, bilanciamento, architettura, valori, scenari, prove. Scrivi le decisioni nei documenti, con il loro motivo, e vai avanti. Al titolare arriva una domanda soltanto se una scelta cambierebbe qualcosa che ha deciso lui, in un modo di cui si accorgerebbe giocando. Anche allora la domanda arriva insieme al ripiego che hai già applicato. Il resoconto non contiene altre domande. Scrivi questa regola in CLAUDE.md, al posto di ogni prescrizione che dica di lasciare una scelta al titolare. Lo stesso vale per i documenti: dove trovi un punto segnato «da decidere dal titolare» che non tocca ciò che lui ha deciso, decidilo tu e chiudilo.

Lo stato di partenza, da verificare

Il principale è a afc5c83, con la build 35 su TestFlight caricata da c5c83f3. Versione dei valori 0.18.0, con la 0.17.0 e la 0.16.0 compatibili; testi 0.1.1. Schemi dei giornali: battaglia 2, campagna 9, regno 3. Numeri usati fino a RDA-202 e S32e. Accerta che locale e remoto coincidano e che l'albero di lavoro sia pulito; se trovi altro, fermati e dichiaralo.

Perché

Finora ogni misura del bilanciamento poggia su ponteggi accumulati da agosto e mai rifatti. Gli scenari delle campagne risalgono a prima che esistesse il regno, con forze fisse, e le mappe sono squilibrate fra loro. Le condotte del banco non giocano come persone: la competente lascia scoperto il proprio quartier generale e non torna mai a riprenderlo, l'ingenua entra dritta, e la condotta che aspetta esiste solo in laboratorio. Il tester con VoiceOver dà ordini per 12 giornate su 90. Il banco gioca cinque anni. Il titolare vuole che le prove e gli scenari diventino la parte più avanzata del progetto: il punto da cui si parte per far girare moltissime corse, con le varie scelte e diramazioni, e arrivare a rilevazioni empiriche e a un bilanciamento solido. Rifai ciò che serve, anche da capo se lo giudichi necessario. Che cosa tenere dell'esistente lo decidi tu.

Che cosa costruire

Gli scenari, rifatti sul regno vero. I fronti hanno una geografia propria e mappe equilibrate fra loro. Le forze avversarie vengono dal regno avversario (RDA-163), non da schieramenti fissi. Il tutto è coerente con i documenti su campagne e fronti. Se nel farlo tocchi l'apertura dei presidi, correggi anche S32a: sul quartier generale comincia la formazione armata più numerosa, come il titolare ha già scelto. Tieni separati gli scenari del gioco da quelli che servono solo alle prove.

I giocatori simulati. Servono più profili che giocano come persone, dal regno alla battaglia: che cosa reclutare e mantenere, quale fronte aprire, chi tenere in patria, come muoversi in campagna (marciare dritto, aggirare, difendere, attendere, ritirarsi), come combattere. Devono comprendere anche giocatori poco abili, e giocatori che sbagliano come sbaglia una persona che gioca ascoltando. Nei bivi che contano una corsa deve potersi ramificare, così da misurare l'effetto di una scelta a parità di tutto il resto.

Il motore delle corse. Moltissime corse riproducibili con il seme, in parallelo quando non si misura il tempo. Partite lunghe almeno dieci anni, o fino alla fine che il gioco prevede. Dati grezzi in un formato unico. Uno strumento solo, che produce il rapporto di bilanciamento con le grandezze che contano per chi gioca: battaglie per anno, durata delle campagne, anni senza battaglie, vittorie e sconfitte per profilo, crescita delle forze dei due regni, prese del quartier generale, battaglie senza un colpo e battaglie che non finiscono, scioglimenti, quanto contano le notizie. Conserva una linea di base e un confronto automatico con essa, in un solo comando, così che ogni incarico successivo misuri il proprio effetto. Progettalo in modo che la modalità a campioni possa entrarci quando sarà costruita.

Il tester con VoiceOver, rifatto. Deve giocare attraverso l'interfaccia partite intere come una persona: ordini ogni giornata, ascolto delle notizie, ingresso nei quartieri generali, riordino, battaglie fino alla fine. Le corse sono poche ma complete, su iPhone e iPad. Il resoconto riporta ciò che il tester ha sentito e ciò che lo ha bloccato.

La prova che il sistema funziona. Deve ritrovare da solo i difetti già noti: il quartier generale avversario che si apre scoperto, se non lo hai già corretto, e il giocatore che aspetta accanto al quartier generale senza mai combattere. Un sistema che non li ritrova non è finito.

Il primo rapporto

Alla fine fai girare il sistema completo sulla build nuova e consegna il primo rapporto di bilanciamento. Dentro ci vanno ciò che i numeri mostrano e l'ordine di lavoro che ne ricavi per i prossimi incarichi, senza domande. In questo incarico non ritarare valori che non riguardino gli scenari: lo stratega dell'avversario e il bilanciamento vengono dopo, e si misurano con questo sistema. Per lo stratega c'è già la proposta del 35. Il titolare ha scelto la formazione armata più numerosa sul quartier generale, l'organo che decide è il governo, e c'è una riserva che accorre. Il resto è tuo.

Convivenza e consumo

Valgono le regole di CLAUDE.md. I sotto-agenti servono soltanto per corse davvero indipendenti e lunghe. Se la capacità non basta, fermati dopo una parte completa, spingi, e dichiara da dove riprendere: l'incarico continuerà in una sessione nuova.

Le verifiche e la build 36

Gli scenari cambiano il gioco, quindi alla fine c'è una build. Con il collaudo completo e la corsa delle sessioni verdi, carica la build 36 e verificala come d'uso. Dichiara la valutazione sulle versioni dei valori e degli schemi. La nota per il titolare dice in poche righe che cosa cambia per chi gioca, e nient'altro.

Consegna

Come prescrive CLAUDE.md, con un resoconto breve. Ci vanno, con commit e percorsi, ciò che dal repo non si vede, dove stanno il sistema e il rapporto, e come si lancia il confronto con la linea di base.
