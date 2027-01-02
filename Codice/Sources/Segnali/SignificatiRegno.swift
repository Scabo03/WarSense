import Foundation
import Dati
import Motore

/// La traduzione dei fatti del regno in significato e annuncio (05 §10.7; incarico 30), gemella dei
/// traduttori della battaglia e della campagna: stessa struttura, stesse regole, perché il giocatore
/// impari un modo solo (00 §7.1). È anche l'UNICO autore delle frasi del regno — annunci, voci del
/// registro della patria, costi, impedimenti, forze —, sicché la schermata della patria e i segnali
/// non possano dire cose diverse dello stesso fatto. Parte neutra e collaudabile: nessun canale di
/// piattaforma.
public struct TraduttoreEventiRegno: Sendable {
    let testi: Testi
    /// Le acquisizioni dei valori (incarico 41): servono a dire coi loro numeri che cosa cambiano. Vuote per chi ne
    /// dice soltanto il nome.
    let acquisizioni: [Acquisizione]

    public init(testi: Testi, acquisizioni: [Acquisizione] = []) {
        self.testi = testi; self.acquisizioni = acquisizioni
    }

    /// Vero se all'evento segue un'ALTRA SCHERMATA (incarico 32): aperta la campagna si entra sulla
    /// mappa; con l'inverno e con la primavera la patria cambia corpo e il fuoco torna in testa. Il
    /// punto dei segnali lo chiede prima di consegnare i fatti dell'azione, perché li accompagnino a
    /// priorità alta (RDA-183). Il passaggio da una schermata dell'inverno alla successiva non è fra
    /// questi: gli elementi si aggiornano sul posto e il fuoco resta dov'è (02 §8.7.3).
    public static func cambiaSchermata(_ evento: EventoRegno) -> Bool {
        switch evento {
        case .campagnaAperta, .campagnaConclusa, .invernoCominciato, .primaveraCominciata: return true
        case .faseCominciata, .lavoroOrdinato, .stazioneAperta, .unitaDestinata, .notizieArrivate, .unitaChiamata,
             .fronteApertoDallAvversario, .territoriCambiati, .difficoltaScelta, .riservaAvversariaChiamata, .scorteComprate, .acquisizioneCompiuta, .operaCompiuta, .regnoConfinante, .regnoLontano, .partitaCompiuta, .unitaAccorpate: return false
        }
    }

    /// Vero se l'evento apre UN ALTRO MOMENTO DELL'ANNO per un comando di chi gioca — l'inverno, una sua
    /// schermata, la primavera — e il suo annuncio SUPERA perciò ciò che la coda tiene ancora (S33l;
    /// incarico 37; 05 §10.7: l'esito chiesto dal giocatore interrompe). Ciò che attende è della
    /// schermata che si è lasciata: fino alla build 36 chi proseguiva mentre la voce diceva ancora le
    /// notizie le sentiva finire PRIMA dell'annuncio della schermata nuova, e in primavera prima
    /// dell'annuncio di primavera, sicché l'ordine fra i due non era fisso. Le notizie superate restano
    /// nelle righe della patria finché non ne arrivano altre, e nel registro (00 §6.4).
    public static func supera(_ evento: EventoRegno) -> Bool {
        switch evento {
        case .invernoCominciato, .stazioneAperta, .primaveraCominciata: return true
        case .faseCominciata, .campagnaAperta, .campagnaConclusa, .lavoroOrdinato, .unitaDestinata, .notizieArrivate, .unitaChiamata,
             .fronteApertoDallAvversario, .territoriCambiati, .difficoltaScelta, .riservaAvversariaChiamata, .scorteComprate, .acquisizioneCompiuta, .operaCompiuta, .regnoConfinante, .regnoLontano, .partitaCompiuta, .unitaAccorpate: return false
        }
    }

    /// GLI ANNUNCI DEI FATTI DI UN'AZIONE SOLA, uno per fatto e nello stesso ordine; nullo per il fatto che
    /// non si annuncia. Se l'azione apre un altro momento dell'anno, il PRIMO annuncio supera ciò che
    /// attende e gli altri lo seguono in coda: l'ordine è sempre quello dei fatti — la schermata o la
    /// primavera, poi le sue notizie (02 §6.5.8).
    ///
    /// I TERRITORI CHE CAMBIANO PADRONE SI DICONO CON L'INVERNO CHE LI CAMBIA (incarico 38): la loro frase sta
    /// in testa all'annuncio dell'inverno, nello stesso annuncio — «Il territorio del guado è tuo. Comincia
    /// l'inverno dell'anno 1. Entrate: …» —, perché l'entrata che segue ne dipende. Detta come annuncio a sé,
    /// nelle partite con VoiceOver arrivava dopo le notizie: l'annuncio dell'inverno accompagna lo
    /// spostamento del fuoco e passa avanti, e ciò che lo precedeva finiva in coda.
    public func annunci(per eventi: [EventoRegno], fase: Fase, forze: ForzeDelRegno? = nil) -> [AnnuncioDaDire?] {
        var daSuperare = eventi.contains(where: Self.supera)
        let conLInverno = eventi.contains { if case .invernoCominciato = $0 { return true } else { return false } }
        var deiTerritori: String? = conLInverno ? eventi.lazy.compactMap { evento -> String? in
            guard case .territoriCambiati = evento else { return nil }
            return self.annuncio(per: evento, fase: fase, forze: forze)?.testo
        }.first : nil
        let insieme = deiTerritori != nil
        return eventi.map { evento in
            if insieme, case .territoriCambiati = evento { return nil }
            guard var testo = annuncio(per: evento, fase: fase, forze: forze) else { return nil }
            if let prima = deiTerritori, case .invernoCominciato = evento {
                testo = TestoLocalizzato(testo: prima + separatoreDiFrasi + testo.testo, lingua: testo.lingua)
                deiTerritori = nil
            }
            defer { daSuperare = false }
            return AnnuncioDaDire(testo: testo, supera: daSuperare)
        }
    }

    /// Ciò che separa le voci di un elenco e le frasi di un'etichetta: testo anch'esso, e quindi
    /// fuori dal codice (00 §14.1).
    private var separatoreDiElenco: String { testi.frase("regno.separatore_elenco").testo }
    private var separatoreDiFrasi: String { testi.frase("regno.separatore_frasi").testo }

    // MARK: - Termini

    /// Il termine chiuso di una risorsa (01 §5.5.1). Il denaro prende il nome della moneta della
    /// fase storica (01 §5.5.1.3): nelle frasi sta nella stessa posizione di ogni altra risorsa, e
    /// a cambiare con la fase è questa sola parola (02 §4.4.1.4).
    public func termine(_ risorsa: Risorsa, fase: Fase) -> String {
        testi.termine(Self.chiave(di: risorsa, fase: fase)).testo
    }

    /// La chiave del termine di una risorsa nel vocabolario.
    public static func chiave(di risorsa: Risorsa, fase: Fase) -> String {
        switch risorsa {
        case .denaro: return "risorsa.denaro." + fase.rawValue
        default: return "risorsa." + risorsa.rawValue
        }
    }

    /// Il nome di un fronte (01 §5.6.9): per punti di riferimento, e comincia sempre con «fronte».
    public func fronte(_ identificatore: IdentificatoreDati) -> String {
        testi.frase("fronte." + identificatore).testo
    }

    /// Il nome di un territorio (progetto d'insieme §4.1; incarico 38): lo stesso punto di riferimento del suo
    /// fronte, e comincia sempre con «territorio». Il fronte è la guerra dell'anno; il territorio è ciò che si
    /// prende, si possiede e rende.
    public func territorio(_ identificatore: IdentificatoreDati) -> String {
        testi.frase("territorio." + identificatore).testo
    }

    /// Il nome di un regno che viene dopo il primo (incarico 42; RDA-253): comincia con «regno».
    public func regno(_ identificatore: IdentificatoreDati) -> String { testi.frase("regno_nemico." + identificatore).testo }

    /// In che cosa è forte il regno lontano (01 §14.6.1; incarico 43): dice che cosa ci si troverà davanti, non il nome
    /// dell'ambito.
    public func specialita(_ ambito: AmbitoDiAvanzamento) -> String { testi.frase("specialita." + ambito.rawValue).testo }

    /// IL RIQUADRO DELLA PARTITA COMPIUTA (P §4.6; incarico 43): una riga per cosa.
    public func riquadroDellaPartita(anno: Int, regni: Int) -> [String] {
        [testi.frase("partita.riquadro.che_cosa", anno).testo, testi.frase("partita.riquadro.regni", regni).testo,
         testi.frase("partita.riquadro.poi").testo]
    }

    /// Il termine chiuso di un livello di difficoltà (progetto d'insieme §5.5).
    public func difficolta(_ identificatore: IdentificatoreDati) -> String {
        testi.termine(Self.chiave(dellaDifficolta: identificatore)).testo
    }

    public static func chiave(dellaDifficolta identificatore: IdentificatoreDati) -> String {
        "difficolta." + identificatore
    }

    /// Una voce del regno come soggetto di frase, con il suo genere (02 §4.6).
    public func voce(_ identificatore: IdentificatoreDati) -> Soggetto {
        testi.soggetto(.voceDelRegno, identificatore)
    }

    /// Il termine chiuso di un miglioramento (01 §4.13): nelle frasi sta in coda, dove non chiede
    /// né articolo né accordo.
    public func miglioramento(_ identificatore: IdentificatoreDati) -> String {
        testi.termine(Self.chiave(delMiglioramento: identificatore)).testo
    }

    public static func chiave(delMiglioramento identificatore: IdentificatoreDati) -> String {
        "miglioramento." + identificatore
    }

    /// Il titolo di una linguetta dell'inverno (01 §5.9.1.3).
    public func linguetta(_ identificatore: IdentificatoreDati) -> String {
        testi.frase(Self.chiave(dellaLinguetta: identificatore)).testo
    }

    public static func chiave(dellaLinguetta identificatore: IdentificatoreDati) -> String {
        "patria.linguetta." + identificatore
    }

    // MARK: - Le forze (01 §5.6.0, §5.6.0.4; incarico 31): la sola parte che dipende dalla modalità

    /// Il solo nome di un archetipo, dentro un elenco (incarico 44).
    private func nomeDelReparto(_ archetipo: IdentificatoreDati) -> String {
        testi.frase("regno.nome_del_reparto", soggetto: testi.soggetto(.unita, archetipo)).testo
    }

    /// Un reparto in parole: «6 atomi di fanteria leggera», e se porta un miglioramento «8 atomi di
    /// fanteria pesante con addestramento mirato». L'archetipo è il soggetto della frase, con il suo
    /// genere (02 §4.6).
    public func reparto(_ reparto: Reparto, conMiglioramento: Bool = true) -> String {
        let unita = testi.soggetto(.unita, reparto.archetipo)
        if conMiglioramento, let chiave = reparto.miglioramento {
            return testi.frase("regno.reparto_migliorato", soggetto: unita, reparto.atomi,
                               miglioramento(chiave)).testo
        }
        return testi.frase("divisione.reparto", soggetto: unita, reparto.atomi).testo
    }

    /// I REPARTI DI UNA COMPOSIZIONE, DETTI PER TOTALI (S33l, S38g; incarichi 37 e 41): quelli che si dicono allo
    /// stesso modo — stesso archetipo, stesso miglioramento — sono un totale solo, nell'ordine in cui
    /// compaiono (01 §4.9): due leve di fanteria leggera sono «12 atomi di fanteria leggera», non «6 atomi di
    /// fanteria leggera, 6 atomi di fanteria leggera», che chi ascolta non sa se sia una ripetizione. È la
    /// sola frase con cui il gioco dice di che cosa è fatta una formazione, in patria e sulla mappa; i reparti
    /// si tengono distinti soltanto dove se ne sceglie uno — la divisione, il bersaglio di una voce.
    public func composizione(_ reparti: [Reparto]) -> String {
        Self.perTotali(reparti.map { ($0, "") }).map { reparto($0.reparto) }.joined(separator: separatoreDiElenco)
    }

    /// Lo stesso per i reparti di più formazioni (incarico 43): ciascuna formazione ha i suoi totali. La primavera dell'anno
    /// 19 diceva quattro volte di fila «Aquila ha 1 atomo di cavalleria manovrata senza più addestramento mirato».
    static func perTotali(_ elementi: [ElementoDelleForze]) -> [ElementoDelleForze] {
        perTotali(elementi.map { ($0.reparto, $0.unita) }).map { ElementoDelleForze(unita: elementi[$0.primo].unita, reparto: $0.reparto) }
    }

    /// I reparti che si dicono allo stesso modo, sommati: stesso archetipo, stesso miglioramento e stesso `stato`,
    /// nell'ordine in cui compaiono. `primo` è il posto del primo fra quelli sommati.
    static func perTotali(_ reparti: [(reparto: Reparto, stato: String)]) -> [(reparto: Reparto, primo: Int)] {
        var ordine: [[String]] = []
        var trovati: [[String]: (atomi: Int, primo: Int)] = [:]
        for (posto, voce) in reparti.enumerated() {
            let chiave = [voce.reparto.archetipo, voce.reparto.miglioramento ?? "", voce.stato]
            if trovati[chiave] == nil { ordine.append(chiave) }
            trovati[chiave, default: (0, posto)].atomi += voce.reparto.atomi
        }
        return ordine.map { chiave in
            let (atomi, primo) = trovati[chiave]!
            let campione = reparti[primo].reparto
            return (Reparto(archetipo: campione.archetipo, atomi: atomi, miglioramento: campione.miglioramento), primo)
        }
    }

    /// Un reparto di una formazione d'INVERNO, con ciò che il giocatore deve sapere per decidere
    /// (01 §4.14): se il miglioramento che porta va ancora mantenuto, se è già stato mantenuto, o se
    /// un addestramento è in corso. `lavori` sono quelli ordinati in questo inverno.
    func repartoDInverno(_ reparto: Reparto, bersaglio: BersaglioMilitare, lavori: [LavoroOrdinato]) -> String {
        let base = self.reparto(reparto)
        guard let lavoro = lavori.first(where: { $0.bersaglio == bersaglio }) else {
            return reparto.miglioramento == nil ? base
                                                : testi.frase("regno.miglioramento_da_mantenere", base).testo
        }
        switch lavoro.effetto.specie {
        case .migliora(let chiave):
            return testi.frase("regno.miglioramento_in_corso", base, miglioramento(chiave)).testo
        case .mantiene:
            return testi.frase("regno.miglioramento_mantenuto", base).testo
        case .recluta, .acquisisce, .costruisce:
            return base
        }
    }

    /// La riga di una formazione in patria (incarico 31): il nome — che è il soggetto, e che il
    /// giocatore ritrova uguale da un anno all'altro —, la categoria, i reparti, e DOVE VA: se parte
    /// per il fronte o resta in patria; per le reclute dell'inverno, dove e quando entrano.
    /// `lavori`, d'inverno, aggiungono a ciascun reparto lo stato del suo miglioramento. `fronti`, coi
    /// fronti aperti, dicono dov'è ADESSO la formazione che è su uno di essi (S29q, punto d; incarico 32;
    /// col mondo il fronte ha un nome, incarico 38): una formazione già sul fronte dichiara il fronte, la
    /// casella e i reparti che ha, una distrutta che non c'è più; quella chiamata dalla patria è in viaggio, e
    /// dice quando arriva; e soltanto la recluta che deve ancora maturare parla al futuro. `condotta` è vero
    /// quando nessun fronte dell'anno è più aperto: chi doveva ancora arrivarvi resta in patria.
    public func formazione(_ formazione: FormazioneDelRegno, lavori: [LavoroOrdinato]? = nil,
                           fronti: [IdentificatoreDati: SituazioneDelFronte] = [:], condotta: Bool = false) -> String {
        let nome = testi.soggetto(.gruppo, formazione.nome)
        let categoria = testi.termine(formazione.categoria.chiaveCategoria).testo
        if let territorio = formazione.fronte, let situazione = fronti[territorio] {
            let delFronte = self.fronte(territorio)
            if let giorno = situazione.inViaggio[formazione.nome] {
                return testi.frase("patria.formazione_in_viaggio", soggetto: nome, categoria,
                                   composizione(formazione.composizione), delFronte, giorno).testo
            }
            if !situazione.inArrivo.contains(formazione.nome) {
                guard let presenza = situazione.sulFronte[formazione.nome] else {
                    return testi.frase("patria.formazione_perduta", soggetto: nome, categoria, delFronte).testo
                }
                return testi.frase("patria.formazione_sul_fronte", soggetto: nome, categoria,
                                   composizione(presenza.composizione),
                                   presenza.casella.riga, presenza.casella.colonna, delFronte).testo
            }
        }
        let reparti: String
        if let lavori {
            // D'inverno due reparti uguali si dicono insieme se è uguale anche il lavoro ordinato su ciascuno.
            func bersaglio(_ indice: Int) -> BersaglioMilitare { BersaglioMilitare(unita: formazione.nome, elemento: indice) }
            let voci = formazione.composizione.enumerated().map { indice, reparto in
                (reparto: reparto, stato: lavori.first { $0.bersaglio == bersaglio(indice) }.map { "\($0.effetto.specie)" } ?? "")
            }
            reparti = Self.perTotali(voci).map {
                repartoDInverno($0.reparto, bersaglio: bersaglio($0.primo), lavori: lavori)
            }.joined(separator: separatoreDiElenco)
        } else {
            reparti = composizione(formazione.composizione)
        }
        guard let arrivo = formazione.arrivo else {
            return formazione.inPatria
                ? testi.frase("patria.formazione_in_patria", soggetto: nome, categoria, reparti).testo
                : testi.frase("patria.formazione_al_fronte", soggetto: nome, categoria, reparti).testo
        }
        let stagione = testi.termine(arrivo.chiaveTesto).testo
        if arrivo == .inverno {
            return testi.frase("patria.reclute_con_l_inverno", soggetto: nome, categoria, reparti).testo
        }
        if formazione.inPatria || condotta {
            return testi.frase("patria.reclute_in_patria", soggetto: nome, categoria, reparti, stagione).testo
        }
        return arrivo == .primavera
            ? testi.frase("patria.reclute_in_primavera", soggetto: nome, categoria, reparti).testo
            : testi.frase("patria.reclute_a_campagna_aperta", soggetto: nome, categoria, reparti, stagione).testo
    }

    /// Le forze in parole, una riga per unità: è ciò che la patria elenca.
    public func forze(_ forze: ForzeDelRegno, lavori: [LavoroOrdinato]? = nil,
                      fronti: [IdentificatoreDati: SituazioneDelFronte] = [:],
                      condotta: Bool = false) -> [(unita: IdentificatoreDati, testo: String)] {
        switch forze {
        case .sciami(let formazioni, _):
            return formazioni.map { ($0.nome, formazione($0, lavori: lavori, fronti: fronti, condotta: condotta)) }
        }
    }

    /// La frase che dichiara l'ingresso delle reclute di un inverno (01 §4.12; incarico 31): quale
    /// formazione formano, con che cosa, e dove e quando entra.
    public func ingresso(_ ingresso: IngressoNelleForze) -> String {
        let nome = testi.soggetto(.gruppo, ingresso.unita)
        // Per totali (S33l; incarico 37): la frase dice che cosa la formazione ha, come la dirà la mappa.
        let reparti = composizione(ingresso.composizione)
        if ingresso.confluite {
            return testi.frase("regno.reclute_confluite", soggetto: nome, reparti).testo
        }
        switch ingresso.arrivo {
        case .primavera:
            return testi.frase("regno.reclute_in_primavera", soggetto: nome, reparti).testo
        case .estate, .autunno:
            return testi.frase("regno.reclute_a_campagna_aperta", soggetto: nome, reparti,
                               testi.termine(ingresso.arrivo.chiaveTesto).testo).testo
        case .inverno:
            return testi.frase("regno.reclute_con_l_inverno", soggetto: nome, reparti).testo
        }
    }

    /// Le reclute di un inverno IN FILA, nell'annuncio di primavera (S33l; incarico 37): sotto
    /// un'intestazione che dice una volta che sono le reclute dell'inverno, per ciascuna formazione il
    /// nome, ciò che ha per totali, e dove e quando arriva — al fronte in primavera, in estate o in
    /// autunno, in patria con l'inverno. La frase intera, che dice anche in quale casella entra, resta
    /// alla riga della patria e al registro (02 §6.5.4.5, §6.6.3), come per le notizie (02 §6.5.8).
    /// Misurato nell'incarico 36: con due formazioni di reclute l'annuncio con le frasi intere era di
    /// 594 caratteri, e le notizie cominciavano 37,8 secondi dopo.
    func ingressoInFila(_ ingresso: IngressoNelleForze) -> String {
        let nome = testi.soggetto(.gruppo, ingresso.unita)
        let reparti = composizione(ingresso.composizione)
        if ingresso.confluite {
            return testi.frase("regno.reclute_in_fila_confluite", soggetto: nome, reparti).testo
        }
        switch ingresso.arrivo {
        case .primavera:
            return testi.frase("regno.reclute_in_fila_primavera", soggetto: nome, reparti).testo
        case .estate, .autunno:
            return testi.frase("regno.reclute_in_fila_a_campagna_aperta", soggetto: nome, reparti,
                               testi.termine(ingresso.arrivo.chiaveTesto).testo).testo
        case .inverno:
            return testi.frase("regno.reclute_in_fila_con_l_inverno", soggetto: nome, reparti).testo
        }
    }

    /// La frase degli uomini che rientrano da un gruppo che non formava più uno sciame (01 §4.10.2; incarico
    /// 34): due proposizioni, ciascuna col proprio soggetto e le sue forme accordate (02 §4.6) — il gruppo da
    /// cui venivano, che è rientrato coi suoi reparti, e la formazione che ne accoglie gli uomini —; oppure, se
    /// nessuna formazione armata è rientrata con loro, il gruppo stesso, che resta una formazione a sé.
    public func rientro(_ rientro: RientroNelleForze) -> String {
        let reparti = composizione(rientro.composizione)
        let gruppo = testi.soggetto(.gruppo, rientro.unita)
        // I FERITI (incarico 41): il gruppo li ritrova, o rinasce con loro; quando sono troppo pochi li accoglie
        // un'altra formazione, o restano a sé.
        if rientro.feriti == true {
            if rientro.accoltaDa == rientro.unita { return testi.frase("regno.feriti_nel_gruppo", soggetto: gruppo, reparti).testo }
            if let accolti = rientro.accoltaDa {
                return testi.frase("regno.superstiti_rientrati_e_accolti",
                                   testi.frase("regno.feriti_guariti", soggetto: gruppo, reparti).testo,
                                   testi.frase("regno.feriti_accolti", soggetto: testi.soggetto(.gruppo, accolti)).testo).testo
            }
            return testi.frase("regno.feriti_ricomposti", soggetto: gruppo, reparti).testo
        }
        guard let accolti = rientro.accoltaDa else {
            return testi.frase("regno.superstiti_rientrati_da_soli", soggetto: gruppo, reparti).testo
        }
        return testi.frase("regno.superstiti_rientrati_e_accolti",
                           testi.frase("regno.superstiti_rientrati", soggetto: gruppo, reparti).testo,
                           testi.frase("regno.superstiti_accolti", soggetto: testi.soggetto(.gruppo, accolti)).testo).testo
    }

    /// La frase del gruppo che non formava più uno sciame e dei suoi uomini, che passano a un altro (incarico 44; RDA-272).
    public func accorpato(_ rientro: RientroNelleForze) -> String {
        let suo = testi.frase("regno.gruppo_troppo_piccolo", soggetto: testi.soggetto(.gruppo, rientro.unita)).testo
        guard let accolti = rientro.accoltaDa else { return suo }
        return testi.frase("regno.superstiti_rientrati_e_accolti", suo,
                           testi.frase("regno.superstiti_accolti", soggetto: testi.soggetto(.gruppo, accolti)).testo).testo
    }

    /// La frase di ciò che il mantenimento ha sciolto (01 §4.14.1.1).
    public func sciolto(_ elemento: ElementoDelleForze) -> String {
        testi.frase("regno.reparto_sciolto", soggetto: testi.soggetto(.gruppo, elemento.unita),
                    reparto(elemento.reparto)).testo
    }

    /// La frase di un miglioramento compiuto (01 §4.13).
    public func migliorato(_ elemento: ElementoDelleForze) -> String {
        testi.frase("regno.miglioramento_dato", soggetto: testi.soggetto(.gruppo, elemento.unita),
                    reparto(elemento.reparto)).testo
    }

    /// La frase di un miglioramento perduto perché non mantenuto (01 §4.14): il reparto resta.
    public func miglioramentoPerduto(_ elemento: ElementoDelleForze) -> String {
        testi.frase("regno.miglioramento_perduto", soggetto: testi.soggetto(.gruppo, elemento.unita),
                    reparto(elemento.reparto, conMiglioramento: false),
                    elemento.reparto.miglioramento.map { miglioramento($0) } ?? "").testo
    }

    /// Il bersaglio di una voce in parole: «8 atomi di fanteria pesante di Lupo». Nullo se non esiste.
    public func bersaglio(_ bersaglio: BersaglioMilitare, forze: ForzeDelRegno) -> String? {
        guard let reparto = forze.reparto(bersaglio) else { return nil }
        return testi.frase("regno.bersaglio_descritto", soggetto: testi.soggetto(.gruppo, bersaglio.unita),
                           self.reparto(reparto)).testo
    }

    /// Il bersaglio di un lavoro ordinato: il reparto, oppure — per un'opera permanente, la cui voce porta il nome
    /// dell'opera (01 §5.14.2; incarico 42) — «il territorio del guado».
    private func descritto(_ bersaglio: BersaglioMilitare, di voce: IdentificatoreDati, forze: ForzeDelRegno) -> String? {
        OperaPermanente(rawValue: voce) == nil ? self.bersaglio(bersaglio, forze: forze)
            : testi.frase("campagne.il_territorio", territorio(bersaglio.unita)).testo
    }

    // MARK: - Risorse, costi, impedimenti (01 §5.9.1.5, 02 §8.7)

    /// L'elenco delle quantità non nulle, nell'ordine fisso delle risorse: «monete di bronzo 220,
    /// uomini 26». Vuoto se non c'è nulla da elencare.
    public func elenco(_ quantita: Riserve, fase: Fase) -> String {
        quantita.risorseInGioco
            .map { testi.frase("regno.entrata_voce", termine($0, fase: fase), quantita[$0]).testo }
            .joined(separator: separatoreDiElenco)
    }

    /// Il costo di una voce nella forma che dice quanto costa su quanto se ne possiede, per le sole
    /// risorse che la voce consuma (02 §8.7): «Costa: monete di bronzo 30 su 220, uomini 6 su 26.»
    public func costo(_ costo: Riserve, su riserve: Riserve, fase: Fase) -> String {
        let voci = costo.risorseInGioco
            .map { testi.frase("regno.costo_voce", termine($0, fase: fase), costo[$0], riserve[$0]).testo }
        return testi.frase("regno.costo", voci.joined(separator: separatoreDiElenco)).testo
    }

    /// L'impossibilità di ordinare, con le risorse che mancano (01 §5.9.1.5): «Non si può ordinare:
    /// mancano uomini, mancano metalli.» Una frase intera per ciascuna risorsa (00 §14.2).
    public func impedimento(_ mancanti: [Risorsa], fase: Fase) -> String {
        let frasi = mancanti.map { risorsa -> String in
            switch risorsa {
            case .denaro: return testi.frase("regno.manca.denaro." + fase.rawValue).testo
            default: return testi.frase("regno.manca." + risorsa.rawValue).testo
            }
        }
        return testi.frase("regno.non_ordinabile", frasi.joined(separator: separatoreDiElenco)).testo
    }

    /// Il motivo per cui un comando del regno è respinto (05 §3.2): il termine chiuso, oppure, per
    /// le risorse insufficienti, l'impedimento che le nomina.
    public func motivo(_ motivo: MotivoNonValidoRegno, fase: Fase) -> TestoLocalizzato {
        if case .risorseInsufficienti(let mancanti) = motivo {
            return TestoLocalizzato(testo: impedimento(mancanti, fase: fase), lingua: testi.lingua)
        }
        return testi.termine(motivo.chiaveTesto)
    }

    /// Ciò che una voce militare dà, in parole (05 §7.7): è la sola frase delle voci che dipende
    /// dalla modalità di battaglia.
    public func effetto(_ effetto: EffettoMilitare) -> String {
        switch effetto {
        case .reclutaReparto(_, let atomi):
            return testi.frase("regno.effetto.recluta_reparto", atomi).testo
        case .miglioraReparto:
            return testi.frase("regno.effetto.migliora_reparto").testo
        case .mantieniMiglioramento:
            return testi.frase("regno.effetto.mantieni_miglioramento").testo
        case .acquisisci(let quale):
            return cheCosaCambia(quale)
        case .costruisci(let opera):
            return testi.frase("opera.effetto." + opera.rawValue).testo
        }
    }

    /// CIÒ CHE UN'ACQUISIZIONE CAMBIA (01 §2.6; incarico 41), in una frase coi numeri dei valori: una per ciascun
    /// gancio, sicché un'acquisizione nuova non chiede testo nuovo se cambia una cosa che il gioco già conosce.
    public func cheCosaCambia(_ quale: IdentificatoreDati) -> String {
        guard let effetto = acquisizioni.first(where: { $0.identificatore == quale })?.effetto else { return "" }
        func meno(_ quota: Scalato) -> Int { Int((Scalato.uno - quota).applicato(a: 100)) }
        switch effetto {
        case .costoDelleLeve(let risorsa, let quota):
            return testi.frase("acquisizione.effetto.costo_delle_leve", testi.termine("risorsa.nelle_leve." + risorsa.rawValue).testo,
                               meno(quota)).testo
        case .costoDellaLeva(_, let quota): return testi.frase("acquisizione.effetto.costo_della_leva_a_cavallo", meno(quota)).testo
        case .viaggioPiuBreve(let giornate): return testi.frase("acquisizione.effetto.viaggio_piu_breve", giornate).testo
        case .viveriInPiu(let giorni): return testi.frase("acquisizione.effetto.viveri_in_piu", giorni).testo
        case .mantenimento(let quota): return testi.frase("acquisizione.effetto.mantenimento", meno(quota)).testo
        case .levaNuova(let voce): return testi.frase("acquisizione.effetto." + voce).testo
        case .notiziePiuPrecise: return testi.frase("acquisizione.effetto.notizie_piu_precise").testo
        case .riporto(let risorsa, let quota):
            return testi.frase("acquisizione.effetto.riporto." + risorsa.rawValue, Int(quota.applicato(a: 100))).testo
        }
    }

    /// IL RIQUADRO DEL PASSAGGIO DI FASE (01 §2.6.3, §2.6.3.1; incarico 42; RDA-257): che cosa è successo, gli ambiti che
    /// riaprono, gli avversari, le truppe che restano quelle che sono. Si legge una volta, e si chiude con una conferma.
    public func riquadro(dellaFase fase: Fase) -> [String] {
        let ambiti = AmbitoDiAvanzamento.allCases.filter { ambito in acquisizioni.contains { $0.fase == fase && $0.ambito == ambito } }
        return [testi.frase("fase.riquadro.che_cosa").testo,
                testi.frase("fase.riquadro.ambiti", ambiti.map { testi.termine("ambito." + $0.rawValue).testo }.joined(separator: separatoreDiElenco)).testo,
                testi.frase("fase.riquadro.avversari").testo,
                testi.frase("fase.riquadro.truppe").testo]
    }

    /// La riga della patria che dice che cosa il regno ha acquisito, nell'ordine in cui è arrivato, e che cosa cambia;
    /// nulla finché non ha niente: le acquisizioni che mancano non si elencano (01 §2.6.2.2).
    public func acquisite(_ acquisite: [IdentificatoreDati]?) -> String? {
        guard let acquisite, !acquisite.isEmpty else { return nil }
        return testi.frase("patria.acquisizioni", acquisite.map { quale in
            testi.frase("patria.acquisizione", soggetto: voce(quale), cheCosaCambia(quale)).testo
        }.joined(separator: separatoreDiFrasi)).testo
    }

    /// L'etichetta di una voce da ordinare (01 §5.9.1.5, 02 §8.7, §8.7.1), in ordine fisso: il nome;
    /// l'impossibilità, prontamente e con le risorse che mancano, soltanto quando c'è — una voce
    /// acquistabile non dichiara di esserlo —; il costo sulla riserva; ciò che dà e quando sarà
    /// pronta. I livelli di verbosità tagliano dalla coda (00 §9.5): il sintetico omette l'ultima.
    public func etichetta(dellaVoce voce: VoceDelRegno, costo: Riserve, riserve: Riserve,
                          pronta: Stagione, fase: Fase, verbosita: Verbosita,
                          pocoEfficaceContro: [IdentificatoreDati] = []) -> String {
        let soggetto = self.voce(voce.identificatore)
        var parti = [testi.frase("regno.voce_nome", soggetto: soggetto).testo]
        let mancanti = riserve.mancanti(per: costo)
        if !mancanti.isEmpty { parti.append(impedimento(mancanti, fase: fase)) }
        parti.append(self.costo(costo, su: riserve, fase: fase))
        if verbosita != .sintetico {
            if case .acquisisci(let quale) = voce.effetto {
                // Un'acquisizione non è pronta e basta: vale per sempre, ed è ciò che la distingue da ogni altra voce.
                parti.append(testi.frase("regno.voce_acquisizione", cheCosaCambia(quale)).testo)
            } else {
                parti.append(testi.frase("regno.voce_effetto", soggetto: soggetto, effetto(voce.effetto),
                                         testi.termine(pronta.chiaveTesto).testo).testo)
            }
            // Contro chi il reparto è poco efficace (01 §3.3.2; incarico 44; RDA-267), e soltanto se ce n'è: la scelta che si
            // fa in patria si paga sul campo, e chi recluta deve saperlo adesso.
            if !pocoEfficaceContro.isEmpty {
                parti.append(testi.frase("regno.voce_poco_efficace", pocoEfficaceContro.map(nomeDelReparto).joined(separator: separatoreDiElenco)).testo)
            }
        }
        return parti.joined(separator: separatoreDiFrasi)
    }

    /// L'etichetta di un'acquisizione che si è già ordinata in questo inverno (incarico 41): resta dov'era, perché il
    /// fuoco non la perda (00 §11.1), e lo dice.
    public func etichetta(giaOrdinata voce: VoceDelRegno) -> String {
        testi.frase("regno.voce_gia_ordinata", soggetto: self.voce(voce.identificatore)).testo
    }

    /// L'ETICHETTA DELLE SCORTE E DERRATE (01 §5.6.5.2; 02 §6.5.4.8; incarico 40), nella patria fuori dall'inverno: il
    /// nome; perché non si possono comprare adesso, se non si può — le risorse che mancano, o gli acquisti
    /// dell'anno già fatti —; il costo sulla riserva; ciò che danno; e i giorni che l'anno ha già.
    public func etichetta(delleScorte scorte: ValoriScorte, comprate: Int, giorni: Int, costo: Riserve,
                          riserve: Riserve, fase: Fase, verbosita: Verbosita) -> String {
        var parti = [testi.frase("scorte.nome").testo]
        if comprate >= scorte.massimoPerAnno {
            parti.append(testi.frase("scorte.gia_comprate").testo)
        } else {
            let mancanti = riserve.mancanti(per: costo)
            if !mancanti.isEmpty { parti.append(impedimento(mancanti, fase: fase)) }
            parti.append(self.costo(costo, su: riserve, fase: fase))
            if verbosita != .sintetico { parti.append(testi.frase("scorte.effetto", scorte.giorniDiViveri).testo) }
        }
        if giorni > 0 { parti.append(testi.frase("scorte.gia_nell_anno", giorni).testo) }
        return parti.joined(separator: separatoreDiFrasi)
    }

    /// L'etichetta di una voce che si ordina SU un reparto esistente (01 §4.13, §4.14), nell'elenco
    /// dell'inverno: il nome; che il reparto si sceglie, oppure che non ce n'è alcuno; ciò che dà e
    /// quando sarà pronta. Il costo dipende dal reparto e lo dichiara ciascuna scelta.
    public func etichetta(dellaVoceConBersaglio voce: VoceDelRegno, bersagli: Int, pronta: Stagione,
                          verbosita: Verbosita) -> String {
        // Le due frasi che hanno la voce per soggetto si compongono per prime, ciascuna con la
        // propria chiave scritta per esteso: il cancello dell'accordo di genere legge le chiamate
        // con un'espressione regolare, e una frase senza soggetto seguita da una con soggetto,
        // senza una virgola in mezzo, gli parrebbe una chiave non letterale.
        let soggetto = self.voce(voce.identificatore)
        let nome = testi.frase("regno.voce_nome", soggetto: soggetto).testo
        let cheCosaDa = testi.frase("regno.voce_effetto", soggetto: soggetto, effetto(voce.effetto),
                                    testi.termine(pronta.chiaveTesto).testo).testo
        let scelta = bersagli == 0 ? testi.frase("regno.voce_senza_bersagli").testo
                                   : testi.frase("regno.voce_con_bersaglio").testo
        var parti = [nome, scelta]
        if verbosita != .sintetico { parti.append(cheCosaDa) }
        return parti.joined(separator: separatoreDiFrasi)
    }

    /// L'ETICHETTA DI UN'OPERA PERMANENTE fra le voci dell'inverno (01 §5.14.2; incarico 42): il nome; se si può ordinare
    /// adesso, e altrimenti perché — non c'è un territorio del regno che non l'abbia già, oppure l'inverno non basta
    /// più —; quanto costa; che cosa fa. Il costo non dipende dal territorio, e si dice qui.
    public func etichetta(dellOpera voce: VoceDelRegno, territori: Int, inTempo: Bool, costo: Riserve, riserve: Riserve,
                          fase: Fase, verbosita: Verbosita) -> String {
        let soggetto = self.voce(voce.identificatore)
        var parti = [testi.frase("regno.voce_nome", soggetto: soggetto).testo]
        if territori == 0 { parti.append(testi.frase("regno.voce_senza_territori").testo) }
        else if !inTempo { parti.append(testi.frase("regno.voce_fuori_tempo").testo) }
        else {
            let mancanti = riserve.mancanti(per: costo)
            parti.append(mancanti.isEmpty ? testi.frase("regno.voce_con_territorio").testo : impedimento(mancanti, fase: fase))
        }
        parti.append(self.costo(costo, su: riserve, fase: fase))
        if verbosita != .sintetico {
            parti.append(testi.frase("regno.voce_opera", effetto(voce.effetto)).testo)
        }
        return parti.joined(separator: separatoreDiFrasi)
    }

    /// La scelta di un territorio su cui costruire: il territorio, e quanto rende, che è ciò che l'opera difende.
    public func etichetta(delTerritorio fronte: FronteDelRegno, fase: Fase) -> String {
        testi.frase("patria.territorio_da_fortificare", territorio(fronte.identificatore),
                    elenco(Riserve(fronte.rendita ?? [:]), fase: fase)).testo
    }

    /// L'etichetta di una scelta nell'elenco dei reparti su cui ordinare una voce: la formazione e
    /// il reparto; l'impossibilità, se c'è; il costo sulla riserva (02 §8.7).
    public func etichetta(delBersaglio bersaglio: BersaglioMilitare, forze: ForzeDelRegno, costo: Riserve,
                          riserve: Riserve, fase: Fase) -> String {
        var parti: [String] = []
        if let reparto = forze.reparto(bersaglio) {
            parti.append(testi.frase("regno.bersaglio", soggetto: testi.soggetto(.gruppo, bersaglio.unita),
                                     self.reparto(reparto)).testo)
        }
        let mancanti = riserve.mancanti(per: costo)
        if !mancanti.isEmpty { parti.append(impedimento(mancanti, fase: fase)) }
        parti.append(self.costo(costo, su: riserve, fase: fase))
        return parti.joined(separator: separatoreDiFrasi)
    }

    /// La riga di un lavoro già ordinato: «Leva di fanteria leggera, pronta in primavera»; per le
    /// voci con un bersaglio, anche su che cosa.
    public func lavoroElencato(_ lavoro: LavoroOrdinato, forze: ForzeDelRegno) -> String {
        let stagione = testi.termine(lavoro.pronto.chiaveTesto).testo
        if let bersaglio = lavoro.bersaglio, let descritto = descritto(bersaglio, di: lavoro.voce, forze: forze) {
            return testi.frase("regno.lavoro_elencato_su", soggetto: voce(lavoro.voce), stagione, descritto).testo
        }
        return testi.frase("regno.lavoro_elencato", soggetto: voce(lavoro.voce), stagione).testo
    }

    /// La conferma dell'annullamento di una spesa.
    public func spesaAnnullata(_ lavoro: LavoroOrdinato) -> TestoLocalizzato {
        testi.frase("regno.spesa_annullata", soggetto: voce(lavoro.voce))
    }

    /// Ciò che la PRIMA schermata dell'inverno dichiara del mantenimento (01 §4.14.1.1): quanto il
    /// gioco ha prelevato da sé e, se il denaro non è bastato, che cosa ha sciolto. Vuoto se non
    /// c'era nulla da mantenere.
    public func dichiarazioneDelMantenimento(prelevato: Riserve, sciolti: [ElementoDelleForze],
                                             fase: Fase) -> [String] {
        var righe: [String] = []
        if !prelevato.sonoVuote {
            righe.append(testi.frase("patria.mantenimento", elenco(prelevato, fase: fase)).testo)
        }
        if !sciolti.isEmpty {
            righe.append(testi.frase("patria.mantenimento_insufficiente").testo)
            righe += sciolti.map { testi.frase("regno.frase_in_elenco", sciolto($0)).testo }
        }
        return righe
    }

    // MARK: - Eventi (05 §3.7)

    /// Il significato di segnale per l'evento, se ne merita uno. Il tetto dei significati è chiuso
    /// (02 §11.5): gli ordini del giocatore portano la conferma, come sulla mappa; i fatti del
    /// calendario si annunciano a parole e non ne aggiungono.
    public func significato(per evento: EventoRegno) -> SignificatoSegnale? {
        switch evento {
        case .campagnaAperta, .lavoroOrdinato, .unitaDestinata, .unitaChiamata, .difficoltaScelta, .scorteComprate: return .conferma
        // Le notizie sugli avversari si annunciano a parole: il tetto dei significati è chiuso (02 §11.5).
        // Così il fronte che l'avversario apre e i territori che cambiano padrone: fatti del calendario.
        case .campagnaConclusa, .invernoCominciato, .stazioneAperta, .primaveraCominciata,
             .notizieArrivate, .fronteApertoDallAvversario, .territoriCambiati, .riservaAvversariaChiamata,
             .acquisizioneCompiuta, .operaCompiuta, .regnoConfinante, .regnoLontano, .partitaCompiuta, .faseCominciata, .unitaAccorpate: return nil
        }
    }

    /// L'annuncio per l'evento, già nella lingua dichiarata. Nulla per la conclusione della
    /// campagna, che ha la propria schermata (05 §9.3). `forze` sono quelle del regno dopo
    /// l'evento: servono a nominare il bersaglio di una voce.
    public func annuncio(per evento: EventoRegno, fase: Fase, forze: ForzeDelRegno? = nil) -> TestoLocalizzato? {
        switch evento {
        case .campagnaAperta(let fronte):
            return testi.frase("regno.campagna_aperta", self.fronte(fronte))
        case .campagnaConclusa:
            return nil
        case .invernoCominciato(let anno, let entrata, let mantenimento, let sciolti):
            // Una frase per fatto, in fila: l'inverno con l'entrata; il mantenimento che il gioco
            // ha prelevato da sé; e, se il denaro non è bastato, ciò che è stato sciolto.
            var testo = testi.frase("regno.inverno_cominciato", anno, elenco(entrata, fase: fase)).testo
            if !mantenimento.sonoVuote {
                testo += testi.frase("regno.mantenimento_prelevato", elenco(mantenimento, fase: fase)).testo
            }
            if !sciolti.isEmpty { testo += testi.frase("regno.mantenimento_insufficiente").testo }
            for elemento in sciolti { testo += testi.frase("regno.frase_in_fila", sciolto(elemento)).testo }
            return TestoLocalizzato(testo: testo, lingua: testi.lingua)
        case .unitaAccorpate(let accorpati):
            return TestoLocalizzato(testo: accorpati.map(accorpato).joined(separator: separatoreDiFrasi), lingua: testi.lingua)
        case .lavoroOrdinato(let voce, _, let pronto, let bersaglio):
            let stagione = testi.termine(pronto.chiaveTesto).testo
            if let bersaglio, let forze, let descritto = descritto(bersaglio, di: voce, forze: forze) {
                return testi.frase("regno.lavoro_ordinato_su", soggetto: self.voce(voce), stagione, descritto)
            }
            return testi.frase("regno.lavoro_ordinato", soggetto: self.voce(voce), stagione)
        case .stazioneAperta(let stazione):
            return testi.frase("regno.stazione_aperta", stazione, MomentoDellAnno.stazioniInvernali)
        case .primaveraCominciata(let anno, let perduto, let ingressi, let migliorati, let perduti):
            // Una frase per fatto, in fila: la primavera, ciò che il riporto ha tolto se ha tolto
            // qualcosa (la condizione assente non si nomina, 02 §8.7.1), le reclute, i miglioramenti
            // compiuti, quelli perduti. Le reclute in forma breve, sotto un'intestazione detta una volta
            // (S33l; incarico 37): le notizie seguono questo annuncio, e chi sceglie il fronte le aspetta.
            var testo = testi.frase("regno.primavera_cominciata", anno).testo
            if !perduto.sonoVuote {
                testo += testi.frase("regno.riporto_perduto", elenco(perduto, fase: fase)).testo
            }
            if !ingressi.isEmpty { testo += testi.frase("regno.reclute_intestazione").testo }
            for ingresso in ingressi { testo += testi.frase("regno.frase_in_fila", ingressoInFila(ingresso)).testo }
            for elemento in Self.perTotali(migliorati) { testo += testi.frase("regno.frase_in_fila", migliorato(elemento)).testo }
            for elemento in Self.perTotali(perduti) { testo += testi.frase("regno.frase_in_fila", miglioramentoPerduto(elemento)).testo }
            return TestoLocalizzato(testo: testo, lingua: testi.lingua)
        case .unitaDestinata(let unita, let alFronte):
            // Due chiamate con la chiave scritta per esteso, non una con la chiave scelta: il
            // cancello dell'accordo di genere vuole leggere quale frase riceve il soggetto.
            let nome = testi.soggetto(.gruppo, unita)
            return alFronte ? testi.frase("regno.unita_al_fronte", soggetto: nome)
                            : testi.frase("regno.unita_in_patria", soggetto: nome)
        case .notizieArrivate(_, let notizie):
            // Un'intestazione che dice una volta che cosa le notizie contano — gli atomi in armi, comprese le leve
            // per la primavera —, e per ciascun fronte, in fila, il livello e gli intervalli (02 §6.5.8; incarico 34:
            // misurato, l'annuncio con la frase intera di ogni fronte durava venticinque secondi a voce normale).
            // Le righe della patria e il registro tengono la frase intera, che si regge da sé.
            guard !notizie.isEmpty else { return nil }
            var testo = testi.frase("notizie.arrivate").testo
            for notizia in notizie { testo += testi.frase("regno.frase_in_fila", self.notiziaInFila(notizia)).testo }
            return TestoLocalizzato(testo: testo, lingua: testi.lingua)
        case .unitaChiamata(let unita, let fronte, let giornate):
            return testi.frase("regno.unita_chiamata", soggetto: testi.soggetto(.gruppo, unita), self.fronte(fronte), giornate)
        case .fronteApertoDallAvversario(FronteDellaPatria.identificatore, let giornate, let nostre):
            // Sulla patria (incarico 43; RDA-261): chi la difende è già a casa, e si dice che cosa c'è in gioco.
            return testi.frase("regno.patria_attaccata", giornate, nostre)
        case .fronteApertoDallAvversario(let territorio, let giornate, let nostre):
            return testi.frase("regno.fronte_aperto_dall_avversario", self.territorio(territorio), self.fronte(territorio), giornate, nostre)
        case .territoriCambiati(let presi, let perduti, let regnoVinto):
            // Una frase per fatto, in fila: il regno vinto per primo, se lo è; poi ogni territorio preso e
            // ogni territorio perduto. Con il regno vinto i territori presi sono tutti i suoi, e li dice quella frase.
            var frasi: [String] = []
            if regnoVinto {
                frasi.append(testi.frase("regno.regno_vinto").testo)
            } else {
                frasi += presi.map { testi.frase("regno.territorio_preso", self.territorio($0)).testo }
            }
            frasi += perduti.map { testi.frase("regno.territorio_perduto", self.territorio($0)).testo }
            guard !frasi.isEmpty else { return nil }
            return TestoLocalizzato(testo: frasi.joined(separator: separatoreDiFrasi), lingua: testi.lingua)
        case .difficoltaScelta(let livello):
            return testi.frase("regno.difficolta_scelta", difficolta(livello))
        case .acquisizioneCompiuta(let quale, let dellAvversario):
            // Una capacità nuova, del regno o dell'avversario (01 §2.6, §2.8; incarico 41): il nome; che cosa cambia lo
            // dice la riga della patria.
            return dellAvversario ? testi.frase("regno.acquisizione_avversaria", soggetto: voce(quale))
                                  : testi.frase("regno.acquisizione_compiuta", soggetto: voce(quale))
        case .operaCompiuta(_, let territorio, let dellAvversario):
            return dellAvversario ? testi.frase("regno.fortezza_avversaria", self.territorio(territorio))
                                  : testi.frase("regno.fortezza_compiuta", self.territorio(territorio))
        case .regnoConfinante(let regno):
            return testi.frase("regno.regno_confinante", self.regno(regno))
        case .regnoLontano(let regno, let noto, let ambito):
            // Il regno lontano (01 §14.6.1, §14.6.5; incarico 43): il nome, le voci su ciò in cui è forte, la certezza.
            return ambito.map { testi.frase("regno.lontano." + noto.rawValue, self.regno(regno), specialita($0)) }
                ?? testi.frase("regno.lontano." + noto.rawValue, self.regno(regno))
        case .partitaCompiuta:
            return nil // la dice il suo riquadro: `riquadroDellaPartita(anno:regni:)`
        case .faseCominciata:
            return nil // la dice il suo riquadro (01 §2.6.3.1): `riquadro(dellaFase:)`
        case .scorteComprate(let costo, let giorni):
            return testi.frase("regno.scorte_comprate", giorni, elenco(costo, fase: fase))
        case .riservaAvversariaChiamata:
            // Ciò che il governo avversario fa della sua riserva il giocatore non lo sa (01 §5.6.11).
            return nil
        }
    }

    // MARK: - Le notizie d'inverno (01 §5.9.1.7; 02 §6.5.8; incarico 33)

    /// LA FRASE DI UNA NOTIZIA: il fronte, il livello di precisione detto a parole, e ciò che il regno
    /// avversario avrà in armi in primavera, per intervalli. Mai un numero solo: la notizia non è
    /// certa, e la frase non deve sembrarlo (01 §5.9.1.7). Nella modalità a sciami la misura sono gli
    /// atomi e le unità le formazioni.
    public func notizia(_ notizia: Notizia) -> TestoLocalizzato {
        if notizia.eDellaRiserva { return notiziaDellaRiserva(notizia) }
        let fronte = self.fronte(notizia.fronte)
        let livello = testi.frase("notizia.livello.\(notizia.livello)").testo
        guard let unita = notizia.unita else {
            return testi.frase("notizia.frase", fronte, livello, notizia.misura.minimo, notizia.misura.massimo)
        }
        let quante = unita.massimo == unita.minimo + 1
            ? testi.frase("notizia.unita_due", unita.minimo, unita.massimo).testo
            : testi.frase("notizia.unita", unita.minimo, unita.massimo).testo
        return testi.frase("notizia.frase_con_unita", fronte, livello,
                           notizia.misura.minimo, notizia.misura.massimo, quante)
    }

    /// LA NOTIZIA SULLA RISERVA (progetto d'insieme §5.2; incarico 37): non dice un fronte ma ciò che il regno
    /// avversario tiene in patria in armi, e che accorre sul fronte su cui si apre la campagna. La stessa forma
    /// delle altre: il livello detto a parole e gli intervalli, mai un numero solo.
    func notiziaDellaRiserva(_ notizia: Notizia) -> TestoLocalizzato {
        let livello = testi.frase("notizia.livello.\(notizia.livello)").testo
        guard let unita = notizia.unita else {
            return testi.frase("notizia.riserva.frase", livello, notizia.misura.minimo, notizia.misura.massimo)
        }
        return testi.frase("notizia.riserva.frase_con_unita", livello, notizia.misura.minimo, notizia.misura.massimo,
                           quanteUnita(unita))
    }

    /// Quante unità dice un intervallo: «1 o 2» quando sono due numeri di fila, «fra 1 e 3» altrimenti.
    func quanteUnita(_ unita: IntervalloDiNotizia) -> String {
        unita.massimo == unita.minimo + 1 ? testi.frase("notizia.unita_due", unita.minimo, unita.massimo).testo
                                          : testi.frase("notizia.unita", unita.minimo, unita.massimo).testo
    }

    /// La notizia in fila nell'annuncio (02 §6.5.8; incarico 34): il fronte, il livello detto a parole, gli intervalli —
    /// e dai livelli più alti le formazioni —, senza ciò che l'intestazione dell'annuncio ha già detto.
    func notiziaInFila(_ notizia: Notizia) -> String {
        let livello = testi.frase("notizia.livello.\(notizia.livello)").testo
        if notizia.eDellaRiserva {
            guard let unita = notizia.unita else {
                return testi.frase("notizia.riserva.in_fila", livello, notizia.misura.minimo, notizia.misura.massimo).testo
            }
            return testi.frase("notizia.riserva.in_fila_con_unita", livello, notizia.misura.minimo, notizia.misura.massimo,
                               quanteUnita(unita)).testo
        }
        let fronte = self.fronte(notizia.fronte)
        guard let unita = notizia.unita else {
            return testi.frase("notizia.in_fila", fronte, livello, notizia.misura.minimo, notizia.misura.massimo).testo
        }
        let quante = unita.massimo == unita.minimo + 1
            ? testi.frase("notizia.unita_due", unita.minimo, unita.massimo).testo
            : testi.frase("notizia.unita", unita.minimo, unita.massimo).testo
        return testi.frase("notizia.in_fila_con_unita", fronte, livello,
                           notizia.misura.minimo, notizia.misura.massimo, quante).testo
    }

    // MARK: - Registro della patria (01 §5.17, 02 §6.6)

    /// La frase di una voce del registro della patria: compiuta, con l'anno e la stagione cui si
    /// riferisce, una frase intera per ciascun fatto (00 §14.2).
    public func voceDiRegistro(_ voce: VoceRegistroPatria, fase: Fase) -> TestoLocalizzato {
        let stagione = testi.termine(voce.stagione.chiaveTesto).testo
        /// I fatti delle forze hanno già la propria frase, la stessa dell'annuncio: il registro vi
        /// premette l'anno e la stagione.
        func datato(_ frase: String) -> TestoLocalizzato {
            testi.frase("registro_patria.fatto", voce.anno, stagione, frase)
        }
        switch voce.fatto {
        case .campagnaConclusa(let fronte, let modo, let vincitore):
            let chiave: String
            switch modo {
            case .inverno: chiave = "registro_patria.campagna_interrotta"
            case .annientamento:
                chiave = vincitore == .giocatore ? "registro_patria.campagna_vinta"
                                                 : "registro_patria.campagna_perduta"
            case .presa:
                chiave = vincitore == .giocatore ? "registro_patria.campagna_presa_vinta"
                                                 : "registro_patria.campagna_presa_perduta"
            case .richiamo:
                chiave = vincitore == .giocatore ? "registro_patria.campagna_ritirata_avversaria"
                                                 : "registro_patria.campagna_richiamata"
            }
            return testi.frase(chiave, voce.anno, stagione, self.fronte(fronte))
        case .invernoCominciato:
            return testi.frase("registro_patria.inverno_cominciato", voce.anno, stagione)
        case .primaveraCominciata(let eccedenzaPerduta):
            return testi.frase(eccedenzaPerduta ? "registro_patria.primavera_con_riporto"
                                                : "registro_patria.primavera",
                               voce.anno, stagione)
        case .mantenimentoPrelevato(let quota):
            return testi.frase("registro_patria.mantenimento_prelevato", voce.anno, stagione,
                               elenco(quota, fase: fase))
        case .elementoSciolto(let elemento):
            return datato(sciolto(elemento))
        case .unitaAccorpata(let rientro):
            return datato(accorpato(rientro))
        case .recluteEntrate(let ingresso):
            return datato(self.ingresso(ingresso))
        case .acquisizioneCompiuta(let quale, let dellAvversario):
            return dellAvversario ? datato(testi.frase("regno.acquisizione_avversaria", soggetto: self.voce(quale)).testo)
                                  : datato(testi.frase("regno.acquisizione_compiuta", soggetto: self.voce(quale)).testo)
        case .operaCompiuta(_, let territorio, let dellAvversario):
            return datato((dellAvversario ? testi.frase("regno.fortezza_avversaria", self.territorio(territorio))
                                          : testi.frase("regno.fortezza_compiuta", self.territorio(territorio))).testo)
        case .miglioramentoDato(let elemento):
            return datato(migliorato(elemento))
        case .miglioramentoPerduto(let elemento):
            return datato(miglioramentoPerduto(elemento))
        case .notiziaArrivata(let notizia):
            return datato(self.notizia(notizia).testo)
        case .superstitiRientrati(let rientro):
            return datato(self.rientro(rientro))
        case .territorioPreso(let territorio):
            return testi.frase("registro_patria.territorio_preso", voce.anno, stagione, self.territorio(territorio))
        case .territorioPerduto(let territorio):
            return testi.frase("registro_patria.territorio_perduto", voce.anno, stagione, self.territorio(territorio))
        case .fronteApertoDallAvversario(FronteDellaPatria.identificatore):
            return testi.frase("registro_patria.patria_attaccata", voce.anno, stagione)
        case .fronteApertoDallAvversario(let territorio):
            return testi.frase("registro_patria.fronte_aperto_dall_avversario", voce.anno, stagione,
                               self.territorio(territorio))
        case .regnoAvversarioVinto:
            return testi.frase("registro_patria.regno_vinto", voce.anno, stagione)
        case .faseCominciata(let nuova):
            return testi.frase("registro_patria.fase_cominciata", voce.anno, stagione, testi.termine("fase." + nuova.rawValue).testo)
        case .regnoConfinante(let regno):
            return testi.frase("registro_patria.regno_confinante", voce.anno, stagione, self.regno(regno))
        case .regnoLontano(let regno, let noto, let ambito):
            return ambito.map { testi.frase("registro_patria.lontano." + noto.rawValue, voce.anno, stagione, self.regno(regno), specialita($0)) }
                ?? testi.frase("registro_patria.lontano." + noto.rawValue, voce.anno, stagione, self.regno(regno))
        case .partitaCompiuta:
            return testi.frase("registro_patria.partita_compiuta", voce.anno, stagione)
        case .territorioSenzaDifesa(let territorio):
            return testi.frase("registro_patria.territorio_senza_difesa", voce.anno, stagione, self.territorio(territorio))
        }
    }

    // MARK: - La dichiarazione di conclusione della campagna (05 §9.3)

    /// Le voci della dichiarazione di conclusione, in ordine fisso, ciascuna una frase (02 §10.3):
    /// l'esito e il modo; la durata; le battaglie; ciò che rientra, e — per ogni gruppo che aveva lasciato il
    /// fronte perché non formava più uno sciame — chi ne accoglie gli uomini (01 §4.10.2; incarico 34); i
    /// premi che l'esito aggiunge alla rendita, o che non ce ne sono. I premi li calcola il Motore, non
    /// questa struttura.
    ///
    /// `nesso` (S33k; incarico 37) è ciò che lega l'ultima battaglia alla conclusione quando i due esiti
    /// sono opposti — la campagna vinta con l'ultima battaglia perduta, o perduta con l'ultima vinta —: la
    /// prima voce lo dice, perché «Vittoria» sopra «Battaglie vinte: 0. Battaglie perse: 1» non resti
    /// senza un perché. Lo legge chi mostra la dichiarazione, sullo stato della campagna conclusa
    /// (`TraduttoreEventiCampagna.nesso(dellaConclusioneDi:)`).
    ///
    /// `territorio` (progetto d'insieme §4.4; incarico 38) è ciò che l'esito fa del territorio, quando il mondo
    /// c'è: la voce che lo dice segue quella dell'esito. Nullo senza il mondo, e allora non si dice nulla.
    ///
    /// `apertoIlGiorno` (incarico 40): l'esito dice l'ULTIMA GIORNATA dell'anno in cui il fronte è vissuto, non
    /// quante ne ha avute; di un fronte aperto al giorno 21 e finito al 41 la dichiarazione diceva «Durata: 41
    /// giornate». Non ha un valore predefinito: chi dichiara una conclusione deve sapere quando il fronte è nato.
    public func dichiarazioneDiConclusione(_ esito: EsitoCampagna, premi: Riserve, fase: Fase, apertoIlGiorno apertura: Int,
                                           nesso: TraduttoreEventiCampagna.NessoDellaConclusione? = nil,
                                           territorio: SorteDelTerritorio? = nil) -> [String] {
        let nome = fronte(esito.fronte)
        var voci: [String] = []
        if esito.senzaDifesa == true {
            // Il fronte che non è diventato una campagna: nessuna giornata, nessuna battaglia, nessuno è partito.
            voci.append(testi.frase("conclusione.senza_difesa", self.territorio(esito.fronte)).testo)
            if let territorio { voci.append(sorte(territorio, di: esito.fronte)) }
            return voci
        }
        switch esito.modo {
        case .inverno:
            voci.append(testi.frase("conclusione.inverno", nome).testo)
        case .annientamento:
            switch nesso {
            case .vintaDopoUnaBattagliaPersa(.rientrato(let atomi)?) where esito.vinta:
                voci.append(testi.frase("conclusione.vittoria_dopo_battaglia_persa", nome, atomi).testo)
            case .vintaDopoUnaBattagliaPersa(.annientato?) where esito.vinta:
                voci.append(testi.frase("conclusione.vittoria_dopo_battaglia_persa_annientata", nome).testo)
            case .vintaDopoUnaBattagliaPersa(nil) where esito.vinta:
                voci.append(testi.frase("conclusione.vittoria_dopo_battaglia_persa_comunque", nome).testo)
            case .perdutaDopoUnaBattagliaVinta(let gruppo?, .rientrato(let atomi)) where !esito.vinta:
                voci.append(testi.frase("conclusione.sconfitta_dopo_battaglia_vinta",
                                        soggetto: testi.soggetto(.gruppo, gruppo), atomi, nome).testo)
            case .perdutaDopoUnaBattagliaVinta where !esito.vinta:
                voci.append(testi.frase("conclusione.sconfitta_dopo_battaglia_vinta_annientato", nome).testo)
            default:
                voci.append(testi.frase(esito.vinta ? "conclusione.vittoria" : "conclusione.sconfitta", nome).testo)
            }
        case .presa:
            voci.append(testi.frase(esito.vinta ? "conclusione.presa_vittoria" : "conclusione.presa_sconfitta", nome).testo)
        case .richiamo:
            voci.append(testi.frase(esito.vinta ? "conclusione.richiamo_avversario" : "conclusione.richiamo", nome).testo)
        }
        if let territorio { voci.append(sorte(territorio, di: esito.fronte)) }
        voci.append(testi.frase("conclusione.giornate", esito.giornate - apertura + 1).testo)
        voci.append(testi.frase("conclusione.battaglie", esito.battaglieVinte, esito.battagliePerse).testo)
        let rientrano = esito.superstiti.numeroDiUnita
        voci.append(rientrano == 0 ? testi.frase("conclusione.nessun_rientro").testo
                                   : testi.frase("conclusione.rientro", rientrano).testo)
        for rientro in esito.rientratiInPatria ?? [] { voci.append(self.rientro(rientro)) }
        voci.append(premi.sonoVuote ? testi.frase("conclusione.nessun_premio").testo
                                    : testi.frase("conclusione.premio", elenco(premi, fase: fase)).testo)
        return voci
    }

    // MARK: - Il mondo nelle schermate (01 §5.6.10; 02 §6.5.4; progetto d'insieme §4; incarico 38)

    /// Più frasi in fila, ciascuna chiusa dal punto tranne l'ultima: la forma delle righe della patria e della
    /// schermata delle campagne, che sono elementi soli (02 §10.3).
    private func inFila(_ frasi: [String]) -> String {
        guard var testo = frasi.first else { return "" }
        for frase in frasi.dropFirst() { testo = testi.frase("campagne.frasi", testo, frase).testo }
        return testo
    }

    /// Chi comanda un territorio avversario, e la fama che ha (progetto d'insieme §5.4): «Lo comanda Ardan,
    /// intraprendente».
    public func comanda(_ ufficiale: UfficialeDelFronte) -> String {
        testi.frase("campagne.comanda", testi.termine(ufficiale.chiaveDelNome).testo,
                    testi.termine(ufficiale.fama.chiaveTesto).testo).testo
    }

    /// LA RIGA DI UN FRONTE APERTO (01 §5.6.10.1, §5.6.10.2): il fronte e la sua data; se lo ha aperto
    /// l'avversario; quanti gruppi vi attendono un ordine, o che non vi è nessuno e chi è in viaggio; l'esercito
    /// avversario ancora in marcia; e lo scarto dagli altri fronti — se è il più indietro, di quanto è avanti, o
    /// che è bloccato e chi è rimasto indietro. `avantiDi` è quante giornate è avanti sul più arretrato degli
    /// altri fronti aperti, col suo territorio; nullo se è il solo fronte aperto.
    public func fronteAperto(_ territorio: IdentificatoreDati, attaccante: Parte, situazione: SituazioneDelFronte,
                             avantiDi: (giornate: Int, indietro: IdentificatoreDati)?) -> String {
        let nome = fronte(territorio)
        var frasi: [String] = []
        if let data = situazione.data {
            frasi.append(testi.frase("campagne.fronte_aperto", nome, testi.termine(data.stagione.chiaveTesto).testo,
                                     data.giorno, data.giornateOperative).testo)
        } else {
            frasi.append(testi.frase("patria.campagna_aperta", nome).testo)
        }
        if territorio == FronteDellaPatria.identificatore {
            frasi.append(testi.frase("campagne.patria_attaccata").testo) // non è un territorio (incarico 43; RDA-261)
        } else if attaccante == .avversario {
            frasi.append(testi.frase("campagne.attaccato", self.territorio(territorio)).testo)
        }
        if situazione.sulFronte.isEmpty {
            frasi.append(testi.frase("campagne.nessuno_sul_fronte").testo)
        } else if situazione.daMuovere > 0 {
            frasi.append(testi.frase("campagne.gruppi_da_muovere", situazione.daMuovere).testo)
        } else {
            frasi.append(testi.frase("campagne.nessuno_da_muovere").testo)
        }
        if !situazione.inViaggio.isEmpty {
            let voci = situazione.inViaggio.sorted { ($0.value, $0.key) < ($1.value, $1.key) }.map {
                testi.frase("campagne.in_viaggio_voce", soggetto: testi.soggetto(.gruppo, $0.key), $0.value).testo
            }
            frasi.append(testi.frase("campagne.in_viaggio", voci.joined(separator: separatoreDiElenco)).testo)
        }
        if let arrivo = situazione.arrivoAvversario, let data = situazione.data, arrivo > data.giorno {
            frasi.append(testi.frase("campagna.avversario_in_marcia", arrivo - data.giorno).testo)
        }
        if let avantiDi {
            if situazione.bloccato {
                frasi.append(testi.frase("campagne.bloccato", avantiDi.giornate, fronte(avantiDi.indietro)).testo)
            } else if avantiDi.giornate > 0 {
                frasi.append(testi.frase("campagne.avanti_di", avantiDi.giornate, fronte(avantiDi.indietro)).testo)
            } else {
                frasi.append(testi.frase("campagne.piu_indietro").testo)
            }
        }
        return inFila(frasi)
    }

    /// LA RIGA DI UN FRONTE CONCLUSO nell'anno: com'è finito, e che cosa ha fatto del territorio.
    public func fronteConcluso(_ concluso: FronteDellAnno, conIlMondo: Bool) -> String {
        guard let esito = concluso.esito else { return testi.frase("patria.campagna_aperta", fronte(concluso.territorio)).testo }
        let sorte = conIlMondo ? SorteDelTerritorio(concluso).map { self.sorte($0, di: concluso.territorio) } : nil
        if esito.senzaDifesa == true {
            return inFila([testi.frase("conclusione.senza_difesa", territorio(concluso.territorio)).testo] + (sorte.map { [$0] } ?? []))
        }
        let nome = fronte(esito.fronte)
        let come: String
        switch esito.modo {
        case .inverno: come = testi.frase("patria.campagna_interrotta", nome).testo
        case .annientamento, .presa:
            come = testi.frase(esito.vinta ? "patria.campagna_vinta" : "patria.campagna_perduta", nome).testo
        case .richiamo:
            come = testi.frase(esito.vinta ? "patria.campagna_ritirata_avversaria" : "patria.campagna_richiamata", nome).testo
        }
        return inFila([come] + (sorte.map { [$0] } ?? []))
    }

    /// I territori che il regno ha preso, in una frase: è ciò che la patria dice di ciò che possiede.
    public func territoriPresi(_ presi: [IdentificatoreDati]) -> String {
        presi.isEmpty ? testi.frase("patria.nessun_territorio").testo
                      : testi.frase("patria.territori_presi", presi.map(territorio).joined(separator: separatoreDiElenco)).testo
    }

    /// LA RIGA DI UN TERRITORIO nella schermata delle campagne (progetto d'insieme §4.1, §4.2): di chi è, chi lo
    /// comanda se è dell'avversario, che cosa rende, e come vi si arriva — o perché non lo si può ancora attaccare.
    public func territorio(_ voce: FronteDelRegno, tuo: Bool, ufficiale: UfficialeDelFronte?, raggiungibile: Bool,
                           fortificato: Bool = false, fase: Fase) -> String {
        let nome = territorio(voce.identificatore)
        let rendita = elenco(Riserve(voce.rendita ?? [:]), fase: fase)
        // La fortezza (01 §5.14.3; incarico 42) si dice subito dopo di chi è: cambia il modo di prenderlo e di tenerlo.
        let fortezza = fortificato ? [testi.frase(tuo ? "campagne.fortezza_tua" : "campagne.fortezza_avversaria").testo] : []
        if tuo { return inFila([testi.frase("campagne.territorio_tuo", nome, rendita).testo] + fortezza) }
        var frasi: [String] = []
        if let ufficiale {
            frasi.append(testi.frase("campagne.territorio_avversario", nome, testi.termine(ufficiale.chiaveDelNome).testo,
                                     testi.termine(ufficiale.fama.chiaveTesto).testo, rendita).testo)
        } else {
            frasi.append(testi.frase("campagne.territorio_avversario_senza_ufficiale", nome, rendita).testo)
        }
        frasi += fortezza
        if voce.daDove.isEmpty {
            frasi.append(testi.frase("campagne.di_confine").testo)
        } else {
            // «prima va preso il territorio del guado, il territorio dell'istmo o il territorio della pianura
            // lunga»; «vi si arriva dal territorio della selva».
            let forma = raggiungibile ? "campagne.dal_territorio" : "campagne.il_territorio"
            var daDove = voce.daDove.map { testi.frase(forma, territorio($0)).testo }
            let ultimo = daDove.removeLast()
            let elenco = daDove.isEmpty ? ultimo
                : testi.frase("campagne.elenco_o", daDove.joined(separator: separatoreDiElenco), ultimo).testo
            frasi.append(testi.frase(raggiungibile ? "campagne.vi_si_arriva" : "campagne.non_raggiungibile", elenco).testo)
        }
        return inFila(frasi)
    }

    /// LA VOCE DI UN TERRITORIO nella scelta del fronte da aprire: il territorio e la sua mappa, chi lo comanda,
    /// e l'ultima notizia che se ne ha — è su questo che si sceglie (01 §5.9.1.7; progetto d'insieme §5.4).
    public func territorioDaAttaccare(_ identificatore: IdentificatoreDati, righe: Int?, colonne: Int?,
                                      ufficiale: UfficialeDelFronte?, notizia: Notizia?, fortificato: Bool = false) -> String {
        var frasi: [String] = []
        if let righe, let colonne {
            frasi.append(testi.frase("patria.territorio_voce", territorio(identificatore), righe, colonne).testo)
        } else {
            frasi.append(territorio(identificatore))
        }
        if let ufficiale { frasi.append(comanda(ufficiale)) }
        if fortificato { frasi.append(testi.frase("campagne.fortezza_avversaria").testo) }
        if let notizia { frasi.append(self.notizia(notizia).testo) }
        return inFila(frasi)
    }

    /// LA NOTIZIA DI UN TERRITORIO con chi lo comanda (progetto d'insieme §5.4): la notizia, e in coda l'ufficiale.
    public func notizia(_ notizia: Notizia, ufficiale: UfficialeDelFronte?) -> String {
        guard let ufficiale, !notizia.eDellaRiserva else { return self.notizia(notizia).testo }
        return testi.frase("patria.notizia_con_ufficiale", self.notizia(notizia).testo,
                           testi.termine(ufficiale.chiaveDelNome).testo, testi.termine(ufficiale.fama.chiaveTesto).testo).testo
    }

    /// LA VOCE DI UN LIVELLO DI DIFFICOLTÀ nella scelta (progetto d'insieme §5.5): il livello, e ciò che fa —
    /// i centesimi della rendita dei suoi territori che il regno avversario riceve.
    public func voceDiDifficolta(_ livello: LivelloDiDifficolta) -> String {
        testi.frase("patria.difficolta_voce", difficolta(livello.identificatore),
                    Int(livello.quotaEntrata.grezzo * 100 / Scalato.fattore)).testo
    }

    /// Il livello di difficoltà in corso, in una frase: «Difficoltà media».
    public func difficoltaInCorso(_ livello: IdentificatoreDati) -> String {
        testi.frase("patria.difficolta", difficolta(livello)).testo
    }

    /// Che cosa un fronte concluso fa del suo territorio (progetto d'insieme §4.4).
    public enum SorteDelTerritorio: Hashable, Sendable, CaseIterable {
        /// Il giocatore attaccava e ha deciso il fronte: il territorio è suo dall'inverno.
        case preso
        /// Il giocatore attaccava e non lo ha deciso: il territorio resta all'avversario.
        case nonPreso
        /// Il giocatore difendeva, e l'avversario non ha deciso il fronte: il territorio resta suo.
        case tenuto
        /// Il giocatore difendeva, e l'avversario ha deciso il fronte: il territorio torna a lui con l'inverno.
        case perduto
        /// Il giocatore difendeva la patria, e l'ha tenuta, o l'ha perduta (incarico 43; RDA-261).
        case patriaSalva, patriaCaduta

        /// La sorte del territorio di un fronte concluso.
        public init?(_ fronte: FronteDellAnno) {
            guard let esito = fronte.esito else { return nil }
            guard !fronte.eSullaPatria else { self = fronte.laPatriaECaduta ? .patriaCaduta : .patriaSalva; return }
            switch (fronte.attaccante, esito.decide(per: fronte.attaccante)) {
            case (.giocatore, true): self = .preso
            case (.giocatore, false): self = .nonPreso
            case (.avversario, true): self = .perduto
            case (.avversario, false): self = .tenuto
            }
        }
    }

    /// La frase che dice la sorte di un territorio.
    public func sorte(_ sorte: SorteDelTerritorio, di identificatore: IdentificatoreDati) -> String {
        let nome = territorio(identificatore)
        switch sorte {
        case .preso: return testi.frase("conclusione.territorio_preso", nome).testo
        case .nonPreso: return testi.frase("conclusione.territorio_non_preso", nome).testo
        case .tenuto: return testi.frase("conclusione.territorio_tenuto", nome).testo
        case .perduto: return testi.frase("conclusione.territorio_perduto", nome).testo
        case .patriaSalva: return testi.frase("conclusione.patria_salva").testo
        case .patriaCaduta: return testi.frase("conclusione.patria_caduta").testo
        }
    }
}
