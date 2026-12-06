Incarico 35 — Lo stratega dell'avversario: una proposta misurata, senza costruzione

Che cos'è questo documento

È il primo messaggio di una sessione nuova. Vale per intero CLAUDE.md. Archivia questo incarico verbatim in Incarichi con il numero 35 e aggiorna l'indice. Leggi i resoconti degli incarichi 33 e 34, gli scostamenti S31k, S31m e S31q, nel documento 01 i punti 5.9.1.8, 6.1.3, 12.1 e da 14.1 a 14.7, nel documento 05 i punti da 5.1 a 5.4, e CondottaAvversaria.

È un incarico di progettazione. Il 6 dicembre il titolare ha deciso di affrontare il comportamento dell'avversario, ma vuole decidere lui le regole prima che vengano costruite. Il prodotto è una proposta misurata, con le domande per il titolare. Il gioco sul principale non cambia e non si carica nessuna build.

Lo stato di partenza, da verificare

Il principale è a fcb3403, con la build 35 su TestFlight caricata da c5c83f3. Versione dei valori 0.18.0, con la 0.17.0 e la 0.16.0 fra le compatibili; testi 0.1.1. Schemi dei giornali: battaglia 2, campagna 9, regno 3. Numeri usati fino a RDA-201 e S31r. Accerta che locale e remoto coincidano e che l'albero di lavoro sia pulito; se trovi altro, fermati e dichiaralo.

Perché

Nella build 35 il tester ha giocato due volte due anni interi senza combattere nemmeno una battaglia. I suoi gruppi arrivano davanti al quartier generale avversario senza provviste e si fermano. Il presidio avversario non esce mai e torna sempre sul proprio quartier generale. A livello del regno l'avversario divide le forze in parti uguali sui tre fronti, non tiene riserve e non le sposta, e le sue reclute d'estate e d'autunno non arrivano al fronte entro l'anno (S31m, S31q). Il giocatore che concentra le forze si trova davanti un terzo di quelle avversarie. Al banco, la condotta competente perde il proprio quartier generale 238 volte su mille anni, 62 delle quali senza combattere.

Che cosa deve dire la proposta

I livelli sono due, ciascuno con le sue domande.

Il regno. Come il regno avversario distribuisce le forze fra i fronti: dove si concentra e in base a che cosa; se tiene una riserva, e quanto grande; quando e come sposta forze da un fronte all'altro; come arrivano al fronte le reclute d'estate e d'autunno, con le stesse regole del giocatore. È un organo che il punto 5.3 del documento 05 non prevede: proponi se debba essere un organo nuovo o un compito del governo. Vale identico per le due modalità di battaglia, perché il regno è lo stesso. Nella modalità a campioni diventa la distribuzione di combattenti ed eroi fra i fronti.

La campagna. Quando un gruppo avversario esce a cercare la battaglia invece di aspettare, e quando torna a difendere. Oggi la condotta ha un solo valore di carattere, l'aggressività. I documenti invece prevedono gli ufficiali, ciascuno con i suoi parametri, presentati prima della battaglia con nome e reputazione, e con un carattere che anche chi ascolta deve poter riconoscere (01 da 14.2 a 14.5, 05 §5.2). Proponi quanta parte di quel disegno serve adesso e quanta può aspettare, e come il giocatore la percepisce ascoltando. Questo livello vale per la modalità a sciami; per quella a campioni dichiara che cosa ne resta.

Vincoli. Tutto resta deterministico (01 §12.1). L'avversario decide soltanto su ciò che la sua conoscenza gli consente (05 §5.1). Ha le stesse risorse e le stesse regole del giocatore (01 §5.9.1.8). La difficoltà resta separata dal comportamento (01 §14.4).

Per ogni domanda proponi due o tre opzioni, ciascuna con come funziona, vantaggi e costi, e la tua raccomandazione. Quando è una misura a poter decidere, prova l'opzione su una copia di laboratorio e misurala. Le copie di laboratorio non si fondono nel principale: consegna il loro codice come differenza nei prodotti, insieme ai dati grezzi e allo strumento.

Le misure

Il banco del regno e la misura della frequenza, con le tre condotte e i due tattici, sulla build di oggi e su ogni variante provata. Aggiungi al banco una quarta condotta del giocatore, «ingenua», che gioca come il tester: marcia dritta verso il quartier generale avversario, si ferma quando le provviste finiscono, e combatte soltanto quando lo raggiunge o quando viene raggiunta. È la misura che conta di più, perché riproduce la partita che oggi non ha battaglie. Questa condotta può entrare nel banco sul principale, perché resta utile anche dopo. Per ogni variante e ogni condotta riporta:

le battaglie per anno e per fronte, e chi le ha cercate;
le campagne vinte, perse e interrotte dall'inverno;
le prese del quartier generale nelle due direzioni;
le battaglie senza un colpo e quelle che non finiscono.
Se si può stimare senza costruirle, riporta anche quanto cambierebbero il quadro le scorte della tappa 4, che allungano l'autonomia dei gruppi; se non si può, dichiaralo.

Le domande per il titolare

Scrivile in Proposte/domande-per-il-titolare-sullo-stratega.md, in una forma che si possa trasformare direttamente in un questionario. Ogni domanda deve stare in piedi da sola. Per prima va l'opzione consigliata, e ogni opzione dice come funziona, vantaggi oppure perché la consigli, e costi, con i numeri della misura quando ci sono.

Una riga a parte

Nell'integrazione continua, il passo che scarica xcodegen è fallito una volta per un collegamento interrotto (corsa #77, uscita 28 di curl). Aggiungi a quel download i tentativi ripetuti.

Ordine e capacità

Se la capacità non basta, consegna per prime la proposta con le domande e la misura della condotta ingenua sulla build di oggi. Le varianti misurate vengono dopo: dichiara quali non hai provato.

Consegna

Come prescrive CLAUDE.md. In più, nel resoconto: dove stanno la proposta e le domande; per ogni misura, la tabella con i dati grezzi e lo strumento che la produce; per ogni copia di laboratorio, la differenza consegnata. Dichiara che non c'è build.
