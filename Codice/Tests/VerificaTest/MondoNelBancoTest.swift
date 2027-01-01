import XCTest
import Motore
import Dati
import Contenuti
@testable import Verifica

/// IL MONDO NEL BANCO (progetto d'insieme §4, §5.2, §10.3; incarico 38). Due cose. La sonda degli invarianti del
/// regno ha cinque regole nuove — i territori, l'entrata che ne discende, la chiamata dalla patria, l'apertura di
/// un fronte, la formazione su un fronte chiuso —, e qui ciascuna è violata di proposito in uno stato costruito
/// apposta e riferita col suo codice, mentre sulle transizioni vere la sonda tace. E il motore delle corse gioca
/// l'anno coi fronti: più fronti portati avanti a turno entro lo scarto, il contrattacco che arriva dopo le
/// giornate di viaggio, la difesa che il profilo sceglie, la corsa che finisce col regno vinto.
final class MondoNelBancoTest: XCTestCase {

    static let cartella = BilanciamentoTest.cartella

    var banco: BancoDelleCorse!
    var profili: [Profilo]!
    var valoriRegno: ValoriRegno!
    var motore: MotoreRegno!
    let sonda = SondaInvariantiRegno()

    override func setUpWithError() throws {
        banco = try BancoDelleCorse(cartellaValori: Contenuti.valoriDiFabbrica)
        profili = try FileDelBilanciamento.profili(da: Self.cartella.appendingPathComponent("profili.json"))
        valoriRegno = banco.valoriRegno
        motore = MotoreRegno.delGioco(valori: valoriRegno)
    }

    private func profilo(_ nome: String) throws -> Profilo {
        try XCTUnwrap(profili.first { $0.identificatore == nome }, nome)
    }

    // MARK: - La sonda: ogni invariante del mondo, violato di proposito

    private func codici(prima: StatoRegno, dopo: StatoRegno, _ passo: SondaInvariantiRegno.Passo) -> Set<String> {
        Set(sonda.controlla(prima: prima, dopo: dopo, passo: passo, giornateOperative: valoriRegno.giornateOperative,
                            valori: valoriRegno).map(SondaInvariantiRegno.codice(di:)))
    }

    private func applica(_ comando: ComandoRegno, _ stato: inout StatoRegno, riga: UInt = #line) -> [EventoRegno] {
        XCTAssertNil(motore.valida(comando, stato: stato).motivo, "\(comando)", line: riga)
        let (nuovo, eventi, _) = motore.applicaConIlGoverno(comando, stato: stato)
        stato = nuovo
        return eventi
    }

    /// L'esito di un fronte che il giocatore decide prendendo il quartier generale: tornano i suoi; del
    /// presidio e della riserva avversaria torna tutto, e da allora è riserva.
    private func preso(_ territorio: IdentificatoreDati, _ stato: StatoRegno) throws -> EsitoCampagna {
        let avversario = try XCTUnwrap(stato.regnoAvversario)
        let tornano = stato.forze.formazioni.filter { $0.fronte == territorio }.map {
            FormazioneDelRegno(nome: $0.nome, categoria: $0.categoria, composizione: $0.composizione)
        }
        return EsitoCampagna(fronte: territorio, anno: stato.anno, modo: .presa, vincitore: .giocatore, giornate: 20,
                             battaglieVinte: 0, battagliePerse: 0, superstiti: .sciami(formazioni: tornano, prossimoNome: 0),
                             superstitiAvversari: .sciami(formazioni: avversario.forze(sul: territorio).formazioni, prossimoNome: 0),
                             conoscenza: .nessuna,
                             riservaAvversaria: .sciami(formazioni: avversario.riservaPartita(per: territorio).formazioni, prossimoNome: 0))
    }

    func test_incarico_38_ogni_invariante_del_mondo_violato_di_proposito_e_riferito() throws {
        var visti = Set<String>()
        func attendi(_ codice: String, _ trovati: Set<String>, riga: UInt = #line) {
            XCTAssertTrue(trovati.contains(codice), "la sonda non riferisce «\(codice)»: ha visto \(trovati.sorted())", line: riga)
            visti.insert(codice)
        }

        // 1. L'APERTURA DI UN FRONTE. Vera, la sonda tace.
        var stato = try motore.statoIniziale()
        _ = applica(.destina(unita: "falco", alFronte: false), &stato)
        var prima = stato
        _ = applica(.apriFronte(territorio: "guado", giorno: 1), &stato)
        let apertura = (prima: prima, dopo: stato)
        XCTAssertEqual(codici(prima: apertura.prima, dopo: apertura.dopo, .aperturaDelFronte(territorio: "guado", giorno: 1)), [])
        // Dichiarata a un'altra giornata, o su un altro territorio.
        attendi("fronte_fuori_regola", codici(prima: apertura.prima, dopo: apertura.dopo, .aperturaDelFronte(territorio: "guado", giorno: 9)))
        attendi("fronte_fuori_regola", codici(prima: apertura.prima, dopo: apertura.dopo, .aperturaDelFronte(territorio: "istmo", giorno: 1)))
        // Su un territorio che il regno possiede già.
        var guasto = apertura
        guasto.prima.territoriPresi = ["guado"]; guasto.dopo.territoriPresi = ["guado"]
        attendi("fronte_fuori_regola", codici(prima: guasto.prima, dopo: guasto.dopo, .aperturaDelFronte(territorio: "guado", giorno: 1)))
        // Su un territorio a cui non si arriva: l'interno, senza un confine preso.
        guasto = apertura
        guasto.dopo.frontiDellAnno = [FronteDellAnno(territorio: "selva", attaccante: .giocatore, giornoDiApertura: 1)]
        guasto.dopo.forze = apertura.prima.forze.partendo(per: "selva")
        attendi("fronte_fuori_regola", codici(prima: guasto.prima, dopo: guasto.dopo, .aperturaDelFronte(territorio: "selva", giorno: 1)))
        // A una giornata più arretrata di quella che il regno ha già raggiunto.
        guasto = apertura
        guasto.prima.frontiDellAnno = [FronteDellAnno(territorio: "istmo", attaccante: .giocatore, giornoDiApertura: 30)]
        guasto.dopo.frontiDellAnno = guasto.prima.frontiDellAnno + apertura.dopo.frontiDellAnno
        attendi("fronte_fuori_regola", codici(prima: guasto.prima, dopo: guasto.dopo, .aperturaDelFronte(territorio: "guado", giorno: 1)))
        // Chi parte non è chi doveva: una formazione tenuta in patria si ritrova sul fronte.
        guasto = apertura
        guasto.dopo.forze = apertura.dopo.forze.chiamando("falco", sul: "guado")
        XCTAssertTrue(codici(prima: guasto.prima, dopo: guasto.dopo, .aperturaDelFronte(territorio: "guado", giorno: 1))
            .contains("forze_cambiate_fuori_tempo"), "all'apertura parte chi era destinato a partire, e nessun altro")

        // 2. LA CHIAMATA DALLA PATRIA. Vera, la sonda tace.
        prima = stato
        _ = applica(.chiama(unita: "falco", fronte: "guado"), &stato)
        let chiamata = (prima: prima, dopo: stato)
        XCTAssertEqual(codici(prima: chiamata.prima, dopo: chiamata.dopo, .chiamata(unita: "falco", fronte: "guado")), [])
        // Chiamare costa; oppure con chi è chiamato parte un'altra formazione; oppure il fronte non è aperto.
        var storto = chiamata.dopo
        storto.riserve[.denaro] -= 1
        attendi("chiamata_fuori_regola", codici(prima: chiamata.prima, dopo: storto, .chiamata(unita: "falco", fronte: "guado")))
        attendi("chiamata_fuori_regola", codici(prima: chiamata.prima, dopo: chiamata.prima, .chiamata(unita: "falco", fronte: "guado")))
        attendi("chiamata_fuori_regola", codici(prima: chiamata.prima, dopo: chiamata.dopo, .chiamata(unita: "falco", fronte: "istmo")))
        // Chi è già su un fronte non si chiama.
        attendi("chiamata_fuori_regola", codici(prima: chiamata.dopo, dopo: chiamata.dopo, .chiamata(unita: "falco", fronte: "guado")))
        // LE RECLUTE (incarico 39; RDA-224): quella pronta in primavera si chiama, e la sonda tace; quella che
        // matura in estate non c'è ancora, e chiamarla è fuori regola.
        func conLaRecluta(_ arrivo: Stagione) -> (prima: StatoRegno, dopo: StatoRegno) {
            var prima = chiamata.prima
            prima.forze = .sciami(formazioni: prima.forze.formazioni.map { formazione in
                var nuova = formazione
                if formazione.nome == "falco" { nuova.arrivo = arrivo }
                return nuova
            }, prossimoNome: 0)
            var dopo = prima
            dopo.forze = prima.forze.chiamando("falco", sul: "guado")
            return (prima, dopo)
        }
        let diPrimavera = conLaRecluta(.primavera)
        XCTAssertEqual(codici(prima: diPrimavera.prima, dopo: diPrimavera.dopo, .chiamata(unita: "falco", fronte: "guado")), [])
        let destate = conLaRecluta(.estate)
        attendi("chiamata_fuori_regola", codici(prima: destate.prima, dopo: destate.dopo, .chiamata(unita: "falco", fronte: "guado")))

        // 3. LA FORMAZIONE SU UN FRONTE CHE NON È APERTO: in qualunque passo.
        storto = chiamata.dopo
        storto.forze = storto.forze.chiamando("orso", sul: "istmo")
        attendi("formazione_su_un_fronte_chiuso", codici(prima: chiamata.prima, dopo: storto, .chiamata(unita: "falco", fronte: "guado")))

        // 4. L'INVERNO COI TERRITORI. Il fronte deciso dal giocatore gli dà il territorio, e l'entrata è la
        // rendita della patria e di quel territorio. Vero, la sonda tace.
        let esito = try preso("guado", stato)
        prima = stato
        _ = motore.applicaEsito(esito, in: &stato)
        XCTAssertEqual(codici(prima: prima, dopo: stato, .rientroDallaCampagna(esito)), [])
        prima = stato
        var entrata = Riserve()
        for evento in applica(.attendiInverno, &stato) { if case .invernoCominciato(_, let e, _, _) = evento { entrata = e } }
        let inverno = (prima: prima, dopo: stato)
        let passo = SondaInvariantiRegno.Passo.arrivoDellInverno(entrata: entrata, mantenimento: valoriRegno.mantenimento)
        XCTAssertEqual(inverno.dopo.territoriPresi, ["guado"])
        XCTAssertEqual(codici(prima: inverno.prima, dopo: inverno.dopo, passo), [])
        // Il territorio non arriva; oppure ne arriva uno che nessun fronte ha dato.
        storto = inverno.dopo
        storto.territoriPresi = []
        attendi("territori_fuori_regola", codici(prima: inverno.prima, dopo: storto, passo))
        storto.territoriPresi = ["guado", "istmo"]
        attendi("territori_fuori_regola", codici(prima: inverno.prima, dopo: storto, passo))
        // L'entrata dichiarata non è la rendita di ciò che il regno possiede: con una moneta in più, o senza
        // la rendita del territorio appena preso.
        var gonfia = entrata
        gonfia[.denaro] += 1
        attendi("entrata_fuori_regola", codici(prima: inverno.prima, dopo: inverno.dopo,
                                               .arrivoDellInverno(entrata: gonfia, mantenimento: valoriRegno.mantenimento)))
        attendi("entrata_fuori_regola", codici(prima: inverno.prima, dopo: inverno.dopo,
                                               .arrivoDellInverno(entrata: Riserve(valoriRegno.renditaAnnua), mantenimento: valoriRegno.mantenimento)))
        // La capitale è del giocatore, e il regno avversario non è dichiarato vinto.
        storto = inverno.dopo
        storto.territoriPresi = valoriRegno.fronti.map(\.identificatore)
        var conLaCapitale = inverno.prima
        conLaCapitale.frontiDellAnno.append(FronteDellAnno(territorio: "capitale", attaccante: .giocatore, giornoDiApertura: 21,
                                                           esito: EsitoCampagna(fronte: "capitale", anno: 1, modo: .presa, vincitore: .giocatore,
                                                                                giornate: 40, battaglieVinte: 0, battagliePerse: 0, superstiti: .vuote)))
        storto.frontiDellAnno = conLaCapitale.frontiDellAnno
        attendi("territori_fuori_regola", codici(prima: conLaCapitale, dopo: storto, passo))

        // 5. LA PRIMAVERA COL CONTRATTACCO. Vera, la sonda tace; un fronte dell'avversario contro un territorio
        // che il giocatore non ha, o aperto a un'altra giornata, è fuori regola.
        for _ in 1..<MomentoDellAnno.stazioniInvernali { _ = applica(.prosegui, &stato) }
        prima = stato
        _ = applica(.prosegui, &stato)
        let primavera = SondaInvariantiRegno.Passo.primavera(quotaRiporto: valoriRegno.quotaRiporto, entrata: entrata)
        XCTAssertEqual(stato.frontiAperti.map(\.attaccante), [.avversario], "coi valori di fabbrica il governo contrattacca")
        XCTAssertEqual(codici(prima: prima, dopo: stato, primavera), [])
        storto = stato
        storto.frontiDellAnno = [FronteDellAnno(territorio: "istmo", attaccante: .avversario, giornoDiApertura: 1)]
        attendi("fronte_fuori_regola", codici(prima: prima, dopo: storto, primavera))
        storto.frontiDellAnno = [FronteDellAnno(territorio: "guado", attaccante: .avversario, giornoDiApertura: 4)]
        attendi("fronte_fuori_regola", codici(prima: prima, dopo: storto, primavera))

        XCTAssertEqual(visti, BancoRegnoTest.invariantiDelMondo, "un invariante del mondo è privo di mutante")
        print("SONDA-REGNO-38 invarianti=\(BancoRegnoTest.invariantiDelMondo.count) mutanti_riferiti=\(visti.count)")
    }

    /// IL RITORNO DELL'AVVERSARIO COL MONDO (progetto d'insieme §5.2): perduto il territorio, nessuno lo presidia
    /// più; vinto il contrattacco, la riserva lo presidia. La sonda tace sul vero e riferisce il guasto.
    func test_incarico_38_il_ritorno_avversario_col_mondo_e_sorvegliato() throws {
        func codici(_ prima: StatoRegno, _ dopo: StatoRegno, _ esito: EsitoCampagna) -> Set<String> {
            Set(sonda.controllaIlRitornoAvversario(prima: prima, dopo: dopo, esito: esito, valori: valoriRegno)
                .map(SondaInvariantiRegno.codice(di:)))
        }
        var stato = try motore.statoIniziale()
        _ = applica(.apriCampagna(fronte: "guado"), &stato)
        let esito = try preso("guado", stato)
        var prima = stato
        _ = motore.applicaEsito(esito, in: &stato)
        XCTAssertEqual(codici(prima, stato, esito), [])
        // Il presidio del territorio perduto resta annotato: è il difetto che le notizie false hanno mostrato.
        var guasto = stato
        var avversario = try XCTUnwrap(guasto.regnoAvversario)
        let unoDellaRiserva = try XCTUnwrap(avversario.riserva.nomiDelleUnita.first)
        avversario.presidi[unoDellaRiserva] = "guado"
        guasto.regnoAvversario = avversario
        XCTAssertEqual(codici(prima, guasto, esito), ["ritorno_avversario_non_conservato"])
        // Il contrattacco vinto: ciò che resta dell'esercito presidia il territorio ripreso.
        _ = applica(.attendiInverno, &stato)
        for _ in 1...MomentoDellAnno.stazioniInvernali { _ = applica(.prosegui, &stato) }
        XCTAssertEqual(stato.frontiAperti.map(\.attaccante), [.avversario])
        let suo = try XCTUnwrap(stato.regnoAvversario)
        let ripreso = EsitoCampagna(fronte: "guado", anno: stato.anno, modo: .presa, vincitore: .avversario, giornate: 12,
                                    battaglieVinte: 0, battagliePerse: 0, superstiti: .vuote, superstitiAvversari: .vuote,
                                    conoscenza: .nessuna,
                                    riservaAvversaria: .sciami(formazioni: suo.riservaPartita(per: "guado").formazioni, prossimoNome: 0))
        prima = stato
        _ = motore.applicaEsito(ripreso, in: &stato)
        XCTAssertEqual(codici(prima, stato, ripreso), [])
        // La riserva torna in patria invece di presidiare ciò che ha ripreso.
        guasto = stato
        avversario = try XCTUnwrap(guasto.regnoAvversario)
        for nome in avversario.unita(sul: "guado") {
            avversario.presidi[nome] = nil
            avversario.regno.forze = avversario.regno.forze.destinando(nome, alFronte: false)
        }
        guasto.regnoAvversario = avversario
        XCTAssertEqual(codici(prima, guasto, ripreso), ["ritorno_avversario_non_conservato"])
    }

    // MARK: - Il motore delle corse: l'anno coi fronti

    func test_incarico_38_i_dati_grezzi_dicono_ogni_fronte_dell_anno_e_la_corsa_finisce_col_regno_vinto() throws {
        var conDueFronti = 0, contrattacchi = 0, regniVinti = 0, presiSenzaDifesa = 0
        for seme in 0..<6 {
            let anni = try banco.motore.corri(profilo: try profilo("metodico"), seme: UInt64(seme), anni: 10)
            XCTAssertFalse(anni.isEmpty)
            for (indice, anno) in anni.enumerated() {
                XCTAssertEqual(anno.violazioni, [], "metodico/\(seme)/\(anno.anno)")
                let fronti = try XCTUnwrap(anno.fronti, "col mondo ogni anno porta i suoi fronti")
                XCTAssertNil(anno.campagna, "la campagna di ciascun fronte sta nel fronte, e non si ripete")
                if fronti.count >= 2 { conDueFronti += 1 }
                contrattacchi += fronti.filter { $0.attaccante == Parte.avversario.rawValue }.count
                presiSenzaDifesa += fronti.filter(\.senzaDifesa).count
                var raggiunta = 1
                for fronte in fronti {
                    XCTAssertGreaterThanOrEqual(fronte.apertura, 1)
                    XCTAssertLessThanOrEqual(fronte.chiusura, valoriRegno.giornateOperative)
                    XCTAssertGreaterThanOrEqual(fronte.chiusura, fronte.apertura)
                    XCTAssertNotEqual(fronte.campagna.conclusione, CampagnaASciami.ferma, fronte.campagna.motivoFerma ?? "")
                    XCTAssertTrue([MotoreDelleCorse.preso, MotoreDelleCorse.nonPreso, MotoreDelleCorse.tenuto, MotoreDelleCorse.perduto]
                        .contains(fronte.territorioEsito))
                    // Chi attacca prende o non prende; chi difende tiene o perde.
                    let delGiocatore = fronte.attaccante == Parte.giocatore.rawValue
                    XCTAssertEqual([MotoreDelleCorse.preso, MotoreDelleCorse.nonPreso].contains(fronte.territorioEsito), delGiocatore)
                    // Un fronte del giocatore non si apre a una giornata più arretrata di una già raggiunta da un
                    // fronte concluso; quello dell'avversario si apre con la primavera.
                    if delGiocatore { raggiunta = max(raggiunta, fronte.apertura) } else { XCTAssertEqual(fronte.apertura, 1) }
                }
                XCTAssertEqual(Set(fronti.map(\.territorio)).count, fronti.count, "su un territorio si apre al più un fronte per anno")
                let guerra = try XCTUnwrap(anno.giornateDiGuerra)
                XCTAssertLessThanOrEqual(guerra, valoriRegno.giornateOperative)
                XCTAssertEqual(guerra == 0, fronti.isEmpty)
                // I territori: quanti ne aveva in primavera, quanti dopo l'inverno; la rendita cresce con loro.
                let prima = try XCTUnwrap(anno.territori), dopo = try XCTUnwrap(anno.territoriDopo)
                let presi = fronti.filter { $0.territorioEsito == MotoreDelleCorse.preso }.count
                let perduti = fronti.filter { $0.territorioEsito == MotoreDelleCorse.perduto }.count
                if anno.regnoVinto == true {
                    XCTAssertEqual(dopo, valoriRegno.fronti.count, "presa la capitale i territori sono tutti del giocatore")
                    XCTAssertEqual(indice, anni.count - 1, "vinto il regno avversario la corsa è finita")
                    // Con l'inverno confina il regno che viene dopo, con la rendita dei suoi territori (incarico 42).
                    let dopoDiLui = valoriRegno.frontiDelRegno(dopo: 1).reduce(0) { $0 + ($1.rendita?["denaro"] ?? 0) }
                    XCTAssertEqual(anno.renditaAvversaria, dopoDiLui)
                    XCTAssertEqual(anno.regniVintiDopo, 1)
                    regniVinti += 1
                } else {
                    XCTAssertEqual(dopo, prima + presi - perduti, "metodico/\(seme)/\(anno.anno)")
                }
                XCTAssertEqual(anno.difficolta, "media")
                // La riga si rilegge com'è scritta.
                let riga = try DatiGrezzi.riga(anno)
                XCTAssertEqual(try DatiGrezzi.riga(try DatiGrezzi.decodificatore.decode(AnnoDellaCorsa.self, from: Data(riga.utf8))), riga)
            }
            if anni.last?.regnoVinto != true { XCTAssertEqual(anni.count, 10) }
        }
        XCTAssertGreaterThan(conDueFronti, 0, "in sei corse di dieci anni il metodico non apre mai due fronti nello stesso anno")
        XCTAssertGreaterThan(contrattacchi, 0, "in sei corse di dieci anni l'avversario non contrattacca mai")
        XCTAssertGreaterThan(regniVinti, 0, "in sei corse di dieci anni il metodico non vince mai il regno avversario")
        print("MONDO-NEL-BANCO anni_con_due_fronti=\(conDueFronti) contrattacchi=\(contrattacchi) regni_vinti=\(regniVinti) presi_senza_difesa=\(presiSenzaDifesa)")
    }

    func test_incarico_38_la_difesa_e_il_secondo_fronte_sono_scelte_del_profilo_e_cambiano_la_corsa() throws {
        /// I fronti di un profilo forzato, su qualche seme.
        func fronti(_ forzature: [Forzatura], profilo nome: String = "metodico") throws -> [FronteDellaCorsa] {
            try (0..<5).flatMap { seme in
                try banco.motore.corri(profilo: try profilo(nome), seme: UInt64(seme), anni: 8, forzature: forzature)
                    .flatMap { $0.fronti ?? [] }
            }
        }
        func difese(_ fronti: [FronteDellaCorsa]) -> [FronteDellaCorsa] { fronti.filter { $0.attaccante == Parte.avversario.rawValue } }
        // CHI NON DIFENDE non manda nessuno, e perde ogni territorio che l'avversario contrattacca.
        let senzaDifesa = difese(try fronti([Forzatura(punto: .difesa, valore: "mai")]))
        XCTAssertFalse(senzaDifesa.isEmpty)
        XCTAssertTrue(senzaDifesa.allSatisfy { $0.forzeProprie.unita == 0 && $0.chiamate == 0 })
        XCTAssertTrue(senzaDifesa.allSatisfy { $0.territorioEsito == MotoreDelleCorse.perduto },
                      "senza difensori l'avversario marcia sul quartier generale e lo prende")
        // E lo perde senza una battaglia, dopo le giornate di viaggio dell'esercito avversario: non prima.
        let viaggio = try XCTUnwrap(valoriRegno.giornateDiViaggio)
        // Dove c'è una fortezza combatte la sua guarnigione, che da sola non basta (01 §5.14.3.1; incarico 42).
        XCTAssertTrue(senzaDifesa.allSatisfy { $0.chiusura > viaggio })
        for difesa in senzaDifesa where !difesa.campagna.battaglie.isEmpty {
            XCTAssertEqual(difesa.campagna.misure[MisureDellaCampagna.fortezzaPropria], 1, "una battaglia senza difensori e senza fortezza")
        }
        // CHI DIFENDE CON TUTTO chiama ogni formazione armata, e qualche territorio lo tiene.
        let conTutto = difese(try fronti([Forzatura(punto: .difesa, valore: "tutto")]))
        XCTAssertFalse(conTutto.isEmpty)
        XCTAssertTrue(conTutto.contains { $0.chiamate > 0 && $0.forzeProprie.unita > 0 })
        XCTAssertTrue(conTutto.contains { $0.territorioEsito == MotoreDelleCorse.tenuto }, "nessun contrattacco respinto")
        XCTAssertTrue(conTutto.contains { !$0.campagna.battaglie.isEmpty }, "chi difende combatte")
        // IL SECONDO FRONTE: chi non lo apre mai ha al più un fronte suo per anno; chi lo apre dopo, ne ha di più.
        func attacchiPerAnno(_ forzature: [Forzatura]) throws -> [Int] {
            try (0..<5).flatMap { seme in
                try banco.motore.corri(profilo: try profilo("metodico"), seme: UInt64(seme), anni: 8, forzature: forzature)
                    .map { ($0.fronti ?? []).filter { $0.attaccante == Parte.giocatore.rawValue }.count }
            }
        }
        let mai = try attacchiPerAnno([Forzatura(punto: .secondoFronte, valore: "mai")])
        XCTAssertLessThanOrEqual(mai.max() ?? 0, 1)
        let dopo = try attacchiPerAnno([Forzatura(punto: .secondoFronte, valore: "dopo"), Forzatura(punto: .forzaPerUnAltroFronte, valore: "0")])
        XCTAssertGreaterThanOrEqual(dopo.max() ?? 0, 2, "chi apre un altro fronte dopo il primo non lo apre mai")
        let insieme = try attacchiPerAnno([Forzatura(punto: .secondoFronte, valore: "insieme")])
        XCTAssertGreaterThanOrEqual(insieme.max() ?? 0, 2)
        // LA GUARDIA IN DIFESA è una scelta che il profilo può fare, e che il bivio `guardia_in_difesa` misura.
        // Nessun profilo la impone. Sul piano intero (`scripts/bilanciamento.py base`, incarico 38) chi difendendo
        // lascia una guardia al quartier generale non respinge più contrattacchi: il metodico 58,4 su cento con
        // una guardia contro 74,5 senza, il principiante 20,4 contro 20,2. Ogni profilo difende dunque come attacca.
        func perduti(_ guardie: String) throws -> (perduti: Int, difese: Int) {
            let d = difese(try fronti([Forzatura(punto: .guardieInDifesa, valore: guardie)], profilo: "principiante"))
            return (d.filter { $0.territorioEsito == MotoreDelleCorse.perduto }.count, d.count)
        }
        let senzaGuardia = try perduti("0"), conLaGuardia = try perduti("1")
        XCTAssertGreaterThan(senzaGuardia.difese, 0)
        XCTAssertGreaterThan(conLaGuardia.difese, 0)
        print("MONDO-NEL-BANCO principiante difese_perdute senza_guardia=\(senzaGuardia.perduti)/\(senzaGuardia.difese) con_la_guardia=\(conLaGuardia.perduti)/\(conLaGuardia.difese)")
        XCTAssertFalse(senzaGuardia == conLaGuardia, "la guardia in difesa è una scelta che cambia la corsa")
        for nome in ["principiante", "diretto", "aggiratore", "metodico"] {
            XCTAssertNil(try profilo(nome).campagna.guardieInDifesa, "\(nome): ogni profilo difende come attacca")
        }
    }

    func test_incarico_38_i_compiti_in_parallelo_non_cambiano_il_risultato_al_cambiare_dei_processori() throws {
        // Ogni compito scrive nel proprio posto: con uno, con tre o con tutti i processori il risultato è lo stesso.
        final class Raccolta: @unchecked Sendable {
            var valori: [Int]
            let serratura = NSLock()
            init(_ quanti: Int) { valori = Array(repeating: 0, count: quanti) }
            func scrivi(_ indice: Int, _ valore: Int) { serratura.lock(); valori[indice] = valore; serratura.unlock() }
        }
        func corri() -> [Int] {
            let raccolta = Raccolta(200)
            InParallelo.esegui(200) { indice in raccolta.scrivi(indice, indice * indice) }
            return raccolta.valori
        }
        let attesi = (0..<200).map { $0 * $0 }
        XCTAssertEqual(corri(), attesi)
        for processori in ["1", "3"] {
            setenv(InParallelo.variabile, processori, 1)
            XCTAssertEqual(corri(), attesi, "con \(processori) processori")
        }
        unsetenv(InParallelo.variabile)
    }
}
