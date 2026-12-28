# Il primo rapporto di bilanciamento

Incarico 36, 28 dicembre 2026. Gioco: valori 0.19.0, quello della build 36. Ogni numero viene dalla linea di base — `Bilanciamento/linea-di-base/rapporto.md` e `metriche.json`, prodotti da `python3 scripts/bilanciamento.py base` —: 11 profili per 200 semi per 10 anni nel tronco e 15 bivi, 9 900 corse, 99 000 anni di gioco, più lo specchio (300 campagne per fronte). Le tabelle intere stanno lì; qui c'è ciò che mostrano e l'ordine di lavoro che se ne ricava. In questo incarico nessun valore è stato ritarato, salvo gli scenari.

## Che cosa regge

- In 99 000 anni nessun invariante del regno o dell'apertura è violato e nessuna corsa si ferma.
- Nessuna battaglia finisce senza un colpo, nessuna resta non conclusa, nessuna si chiude per stallo (su tutte le battaglie di tutti i profili).
- Il quartier generale avversario non si apre più scoperto: 0 aperture su 22 000 campagne; sulla variante di laboratorio che rimette l'apertura della build 35 sono 346 su 2 000 (`scripts/bilanciamento.py ritrova`).
- Le notizie migliorano come devono: contengono ciò che la primavera mostrerà nel 66,8 % dei casi al primo arrivo, nell'87,7 al secondo, nel 96,8 al terzo, e sempre dal quarto; l'intervallo si stringe da 13,4 a 7,0 atomi.

## Che cosa i numeri mostrano

**1. Chi entra nel quartier generale avversario vince quasi sempre, anche giocando male.** Campagne vinte e perse, per cento: metodico 77,1 e 9,4; manovriero 75,8 e 8,3; distratto 75,2 e 15,3; prudente 66,7 e 25,4. Il principiante — non riunisce i gruppi, non esplora, dimentica un gruppo su sette, non ascolta le notizie — vince il 95,7 % delle campagne perdendo il 72 % delle battaglie.

**2. La causa prima è il rapporto di forze sul fronte.** Il regno avversario divide le forze fra tre fronti e il giocatore le porta tutte su uno: la mediana degli atomi armati del giocatore divisi per quelli che l'avversario ha su quel fronte va da 2,2 a 3,8 secondo il profilo. È ciò che lo stratega dell'avversario deve togliere.

**3. Vince lo sciame di gruppi piccoli, e perdere una battaglia non costa.** Bivio «quanti gruppi», stesso profilo e stesso seme: il metodico che non riunisce l'esercito vince il 90,0 % delle campagne e ne perde il 2,3; riunito in un gruppo solo ne vince il 26,8 e ne perde il 71,5. Il diretto: 96,8 e 0,1 contro 46,0 e 52,6. Chi non riunisce vince il 40 % delle battaglie e quasi tutte le campagne: mentre un gruppo perde, un altro entra nel quartier generale.

**4. Il quartier generale avversario si prende senza combattere in una campagna su cinque.** Prese senza una battaglia, su 2 000 campagne: metodico 380, manovriero 404, distratto 348, aggiratore 335, diretto 303, principiante 553. Il presidio esce a cercare il quartier generale del giocatore e lascia il proprio.

**5. Chi aspetta accanto al quartier generale avversario non combatte più.** Dell'attendista 794 campagne su 2 000 sono attese — un gruppo armato fermo accanto al quartier generale avversario per almeno trenta giornate —: tutte finiscono con l'inverno, e nel 92,3 % da quando l'attesa comincia non nasce più una battaglia. Bivio «entrare o attendere»: il metodico che entra vince il 77,0 %, lo stesso che attende il 33,3, con il 53,9 % di campagne finite con l'inverno. È il difetto noto (S32c), ritrovato dal sistema.

**6. Chi difende non viene attaccato.** Il difensore non perde mai e vince il 20,0 % delle campagne; l'80,0 % finisce con l'inverno. Sulla pianura lunga non combatte una sola battaglia in 666 campagne. L'avversario gira intorno a un quartier generale tenuto e non lo assale.

**7. La guardia non paga, e tornare a riprendere il quartier generale non serve.** Bivio «guardia»: il metodico senza guardia vince l'88,7 %, con una il 77,0, con due il 50,0. Bivio «riprendere»: tornare o non tornare dà lo stesso (77,0 e 9,0 contro 76,8 e 8,9). Il motivo sta in un altro numero: delle occupazioni del proprio quartier generale ne vengono respinte al più quattro ogni cento (da 0 a 3,7 % secondo il profilo). Con tre giornate per la presa, chi è lontano non arriva.

**8. A forze pari e a condotta pari vince chi sta dalla parte del giocatore.** Lo specchio dà a tutte e due le parti le stesse forze e la condotta dell'avversario: la parte del giocatore vince il 48,0 % delle campagne sul guado, il 35,3 sull'istmo, il 47,0 sulla pianura lunga; la parte dell'avversario l'8,0, il 3,3 e il 6,3. Le mappe passano il cancello — nessuna è vinta in partenza —, ma fra le due parti c'è un vantaggio da sei a undici volte che non viene dalla mappa: chi muove per primo, e i vantaggi nascosti del giocatore.

**9. I regni crescono senza freno e nessuno scioglie mai nulla.** In dieci anni le forze armate del giocatore passano da 68 atomi a 125–225 secondo il profilo, quelle dell'avversario da 88 a 105–198. Gli anni con uno scioglimento sono zero su 99 000, per tutti e due i regni: il mantenimento non morde. Il regno avversario arriva a 13–18 formazioni armate, piccole; il giocatore a 4–17.

**10. Le notizie contano poco.** Bivio «notizie»: il metodico che apre il fronte più debole vince il 77,0 % e perde il 9,0; quello che non le ascolta il 73,4 e il 19,8; quello che apre apposta il più forte il 75,2 e il 19,9. Finché il rapporto di forze è tre a uno, sapere dove l'avversario è debole cambia le sconfitte, non le vittorie.

**11. Le campagne finiscono presto, e gli anni senza battaglie sono molti.** Le campagne decise si decidono in 9–29 giornate (mediana) su 90. Le battaglie sono da 0,9 a 1,9 per anno (3,3 per il principiante), e gli anni senza una battaglia vanno dal 7 al 50 % secondo il profilo.

**12. In battaglia arrendersi non conviene, e lo stile conta poco.** Bivio «resa»: il metodico che non si arrende mai vince il 90,6 % delle battaglie contro il 78,2 della resa di serie; arrendersi a un quarto delle perdite lo porta al 59,4. Tattico o manovriero: 77,0 contro 75,4 % di campagne vinte.

**13. Reclutare e addestrare.** Il metodico che non addestra finisce con 244,5 atomi invece di 155 e vince meno (69,1 contro 77,0 %): l'addestramento vale ciò che costa. Reclutare soltanto fanteria pesante dà il 91,0 % di campagne vinte; soltanto cavalleria il 78,0 con 58,5 atomi. Spendere tardi rende più che spendere subito (84,1 contro 78,4 %).

**14. Col passare degli anni il vantaggio cala.** Il metodico vince il 100 % delle campagne al primo anno e il 54,5 al decimo, e le perdute salgono da zero al 21,5 %.

## Che cosa ha visto il tester con VoiceOver

Le partite intere giocate attraverso l'interfaccia, ciò che vi si è sentito e ciò che ha bloccato il tester sono nel resoconto dell'incarico e in `Incarichi/36-2026-12-27-prodotti/tester/`.

## L'ordine di lavoro

Ogni voce ha la grandezza con cui il confronto con la linea di base dirà se ha funzionato.

1. **Lo stratega dell'avversario.** Il governo avversario distribuisce le forze e tiene una riserva che accorre sul fronte attaccato (deciso dal titolare); il resto del disegno è chiuso in `Proposte/domande-per-il-titolare-sullo-stratega.md`. Atteso: rapporto di forze sul fronte sotto 2; prese senza battaglia sotto 50 su 2 000 campagne; attese senza battaglia sotto il 50 %; il difensore attaccato almeno in una campagna su due.
2. **Il presidio che esce.** Un gruppo avversario esce a cercare la battaglia quando non si vede in inferiorità, e non lascia vuoto il proprio quartier generale. Atteso: come sopra per le prese senza battaglia, e campagne dell'attendista finite con l'inverno sotto il 20 %.
3. **Lo sciame di gruppi piccoli.** Va tolto il vantaggio di chi non riunisce. Atteso: bivio «quanti gruppi» con meno di venti punti fra «non riunisce» e «tre». Le vie si misurano una per volta con lo stesso bivio.
4. **La difesa del quartier generale.** Una guardia deve valere qualcosa e tornare deve poter riuscire, ferme le tre giornate decise dal titolare. Atteso: occupazioni respinte sopra il 20 %; bivio «guardia» con «una» non peggiore di «nessuna».
5. **Il vantaggio a forze pari.** Si cerca da dove viene lo scarto dello specchio, cominciando dall'ordine di risoluzione della giornata. Atteso: allo specchio le due parti entro un rapporto di due a uno.
6. **Il freno alla crescita.** Mantenimento e costi delle leve. Atteso: anni con scioglimenti sopra zero per chi recluta tutto; forze al decimo anno sotto il doppio di quelle del primo.
7. **L'anno che finisce presto.** Si affronta dopo le voci 1–4, che lo cambiano. Atteso: mediana delle campagne decise sopra 30 giornate.
8. **La modalità a campioni nel sistema.** Quando sarà costruita entra come seconda realizzazione di `ModalitaDelleCorse`, con profili propri.
9. **Lo strumentario vecchio.** Il banco del regno e la misura della frequenza delle battaglie restano per le prove che li usano; la loro rimozione va con la voce 1, che ne riscrive le condotte.
