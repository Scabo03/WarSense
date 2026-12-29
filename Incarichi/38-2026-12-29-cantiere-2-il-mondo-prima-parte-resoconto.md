# Incarico 38 — resoconto dell'interruzione

La sessione si è fermata prima della fine: il 29 dicembre 2026, verso le 22:30, l'ambiente ha comunicato che il limite d'uso dell'account era raggiunto, con una breve proroga. È il dato che mostra l'esaurimento. Tutto ciò che esiste è committato e spinto sul ramo `incarico-38`; `principale` non è stato toccato (7f2e191, uguale a `origin/principale`). LA BUILD 38 NON È USCITA: le prove ospitate non sono ancora adeguate, il collaudo completo non è stato eseguito.

## Che cosa c'è, con il commit

- a056e38 — l'incarico archiviato verbatim e la riga dell'indice (`Incarichi/`).
- b5bd6d6 — S35j accertato e chiuso: era il tester (`scripts/tester.py`, `registro-scostamenti.md`, `Incarichi/38-2026-12-29-prodotti/s35j/`).
- de157cd — `Fondamenta/progetto-d-insieme.md` alla versione 1.2.
- dda3b47 — il mondo nel Motore, nella Sessione e nel banco (`Codice/Sources`, `Codice/Tests`, `Bilanciamento/profili.json`, `Bilanciamento/piano.json`, `scripts/bilanciamento.py`); schema del regno a 5, valori 0.21.0.
- 67ad9d5, a8c7a76 — il mondo nell'app e nei testi (`Applicazione/Sorgenti/SchermataCampagne.swift`, `SchermataPatria.swift`, `PartitaRegno.swift`, `SchermataMappaCampagna.swift`, `SchermateContorno.swift`, `Codice/Sources/Contenuti/Testi/`), le prove del mondo nel Motore (`Codice/Tests/MotoreTest/MondoDelRegnoTest.swift`).
- il commit di questo resoconto — le prove del mondo nella Sessione (`Codice/Tests/SessioneTest/SessioneDelMondoTest.swift`), lo strumento delle varianti (`Incarichi/38-2026-12-29-prodotti/bilanciamento/prova-di-una-variante.py`), la sezione 11 del progetto d'insieme.

## Che cosa è verificato, e con che cosa

- `swift test`, pacchetto intero: verde alle 21:45 (797 prove; `Incarichi/38-2026-12-29-prodotti/collaudo/pacchetto-seconda-corsa-verde.txt`) e di nuovo dopo il cambio dei testi. DOPO quell'ultima corsa sono cambiati il preavviso dello scarto nei valori, la consegna della riserva nella Sessione e le frasi delle schermate nel traduttore: da allora sono state eseguite soltanto `MondoDelRegnoTest` (18 prove, verdi) e `SessioneDelMondoTest` (7 prove, verdi). Il pacchetto intero su questo stato NON è verificato.
- I sorgenti dell'app compilano (`xcodebuild build-for-testing`, 22:05): gli errori erano tutti nelle prove ospitate, che usano ganci tolti.
- Bilanciamento, piano intero sull'albero di lavoro (`scripts/bilanciamento.py corri`, 13 500 corse): nessuna violazione, nessuna corsa ferma. Metodico: 63,2 % di campagne vinte e 24,0 perse, regno avversario vinto nell'89,5 % delle corse, all'ottavo anno (mediana); principiante 45,1 e 50,5, regno vinto nel 25,5 %. Anni con due fronti 40,7 % (metodico); giornate di guerra 40 (mediana); contrattacchi in 37 anni su cento fra quelli in cui il metodico tiene un territorio, respinti per metà. I dati di quella corsa non sono versionati: la linea di base nuova NON è stata fatta, e `Bilanciamento/traguardi.json` è quello dell'incarico 37.
- Specchio dai due capi sulle cinque mappe (`scripts/bilanciamento.py specchio`, 300 campagne per misura): scarto 23,0 al guado, 1,0 all'istmo, 2,3 alla pianura lunga, 29,7 alla selva, 0,0 alla capitale; il cancello ne vuole al più 33,3.

## Difetti trovati dalle misure e corretti (dda3b47)

- Chiuso un contrattacco a cui il giocatore non aveva mandato nessuno, il regno perdeva le formazioni che sarebbero partite: lo ha riferito la sonda (`formazione_in_patria_cambiata`, 200 anni).
- Chi restava del presidio di un territorio perduto senza essere partito conservava l'annotazione del presidio, e le notizie di primavera dicevano il falso (`notizia_falsa`, 1 078 anni).
- Il contrattacco stava sul fronte dalla prima giornata e prendeva il quartier generale vuoto prima che un difensore potesse arrivare (8 717 territori perduti su 10 531 contrattacchi): ora paga le giornate di viaggio. Riunito in una formazione sola lasciava vuoto il proprio quartier generale (204 difese vinte dal metodico per presa senza battaglia su 511): ora la formazione minore fa da guardia del campo.

## Che cosa era chiesto e non è fatto

- Le prove ospitate e d'interfaccia adeguate al flusso nuovo: le stava adeguando un sotto-agente sul ramo `incarico-38-interfaccia`, fermato all'interruzione; lo stato di quel ramo non è verificato.
- I mutanti dei cinque invarianti nuovi della sonda (`territori_fuori_regola`, `entrata_fuori_regola`, `chiamata_fuori_regola`, `fronte_fuori_regola`, `formazione_su_un_fronte_chiuso`): `BancoRegnoTest` li dichiara, ma nessuna prova li viola ancora di proposito.
- La linea di base nuova coi dati grezzi, i traguardi aggiornati, la decisione scritta sullo scarto fra i fronti.
- Il tester con VoiceOver sulle partite di due anni: `scripts/tester.py` non conosce ancora la schermata delle campagne.
- Il registro delle decisioni (da RDA-214), gli scostamenti da chiudere (S35a, S35i), il riallineamento dei documenti 01–05, la nota per il titolare, le note di rilascio.
- Il collaudo completo, la corsa delle sessioni, la build 38.

Da dove riprendere: `Fondamenta/progetto-d-insieme.md`, sezione 11.
