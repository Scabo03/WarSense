Incarico 44 — La taratura della battaglia, e oltre.

Valgono CLAUDE.md, forma-dei-resoconti.md e memoria-infrastruttura.md. Archivia questo testo in Incarichi/ come gli altri incarichi.

Punto di partenza: principale a 2b40647, build 43 e 44 valide. All'avvio dichiara lo stato come nel 43. Leggi poi dall'API pubblica di GitHub l'integrazione continua degli ultimi commit di principale, che la chat non è riuscita a leggere. Se è rossa per una prova, quella si corregge per prima.

Che cosa fare, nell'ordine di §11 del progetto d'insieme:

Il cantiere 9, la taratura della battaglia a sciami: archetipi, munizioni e protezioni, resa e ritirata, vantaggio della sorpresa, con i suoi traguardi. Ha in carico anche i sei traguardi non raggiunti: la mediana delle campagne decise, la guardia che paga, il quartier generale che si riprende, difendere un territorio che paga, il peso delle notizie, la condotta pari. E ha in carico gli scostamenti S40h, S40i e S41d. Le grandezze oggi sul filo (vittorie e sconfitte del principiante, la partita intera a 18 anni, le sconfitte del metodico) devono restare dentro le loro fasce, con margine se puoi.
S41a, nel punto che ti conviene. Quando l'attacco alla patria non osa e viene richiamato, chi gioca non deve trovarsi a chiudere ventiquattro giornate in cui non succede nulla. Come risolverlo lo decidi tu.
Il tiro dei tiratori e delle macchine, ascoltato con VoiceOver in almeno una partita del tester in cui li comanda davvero. Nel 43 la partita C li aveva in campo e non li comandava.
Poi il cantiere 7, lo scontro a campioni, che non dipende da nulla.
Poi gli ufficiali che cadono, ciò che resta del cantiere 6.

Vai fin dove arrivi, e fermati solo per capacità. A ogni parte finita, misurata e collaudata, fai una build, come hai fatto con la 43 e la 44. Decidi tu tutto ciò che CLAUDE.md ti affida, e scrivilo nei documenti. Al titolare arriva una domanda solo nel caso previsto da CLAUDE.md, con il ripiego già applicato.

Due regole che nel 43 non sono state rispettate, e che valgono anche qui:

mentre giocano le partite del tester non si lanciano compilazioni, prove, corse pesanti né simulatori in più, nemmeno a priorità bassa, e tutto parte da scripts/corse.py. Se la macchina è condivisa con altre sessioni, si concordano le finestre come nel 43;
un ramo va su principale solo dopo il collaudo completo verde, mai prima.

Convivenza con gli altri progetti: si usano solo i simulatori di WarSense, che restano muti come dice memoria-infrastruttura.md. Nessun comando su simulatori, finestre o processi altrui. Nessuna modifica globale, compresa la selezione di Xcode. Device Hub si chiude solo con scripts/chiudi-device-hub.sh. Certificati, profili, identificatori e versione di marketing restano come sono, e il numero di build lo dà lo script di caricamento.

Nel resoconto, come sempre: che cosa cambia per chi gioca, che cosa si è sentito con VoiceOver, le misure con la loro linea di base, che cosa è andato storto. Il messaggio finale nel terminale: esito delle build, commit, rami e percorsi.
