import XCTest
@testable import Motore
@testable import Dati
import Contenuti
import Verifica

/// IL PASSAGGIO ALLA FASE ANTICA (01 §2.6, §2.8.2.4; incarico 42; RDA-257, RDA-258): la soglia distribuita, ciò che riapre, le
/// leve che prima non c'erano, il regno nato prima che non cambia, e la sonda che riconta da sé.
final class FaseAnticaTest: XCTestCase {

    private var valori: ValoriDiGioco!
    private var regno: ValoriRegno!
    private var motore: MotoreRegno!
    /// Le cinque della fase arcaica: la soglia dei valori.
    private let arcaiche: [IdentificatoreDati] = ["ferro_ordinario", "cavalleria_montata", "stazioni_e_staffette", "carico_animale", "corpo_permanente"]

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        regno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica, archetipiNoti: Set(valori.archetipi.keys),
                                           miglioramentiNoti: Set(valori.miglioramenti.keys), assetti: valori.assetti)
        motore = MotoreRegno.delGioco(valori: regno)
    }

    /// Un inverno ricco, col regno che ha già quelle acquisizioni.
    private func inverno(con acquisite: [IdentificatoreDati] = []) throws -> StatoRegno {
        var iniziale = try motore.statoIniziale()
        iniziale.acquisizioni = acquisite.isEmpty ? nil : acquisite
        var stato = motore.applica(.attendiInverno, stato: iniziale).0
        for risorsa in Risorsa.allCases { stato.riserve[risorsa] = 5000 }
        return stato
    }

    private func primavera(_ stato: StatoRegno) -> (prima: StatoRegno, dopo: StatoRegno, eventi: [EventoRegno]) {
        var stato = stato
        while stato.momento.stazione != MomentoDellAnno.stazioniInvernali { stato = motore.applica(.prosegui, stato: stato).0 }
        let (dopo, eventi) = motore.applica(.prosegui, stato: stato)
        return (stato, dopo, eventi)
    }

    private func ordina(_ voce: IdentificatoreDati, _ stato: inout StatoRegno, _ riga: UInt = #line) {
        let comando = ComandoRegno.ordina(voce: voce, bersaglio: nil)
        XCTAssertTrue(motore.valida(comando, stato: stato).eValido, voce, line: riga)
        stato = motore.applica(comando, stato: stato).0
    }

    /// Con una acquisizione meno della soglia la fase resta; con la soglia cambia, una volta sola, e si sente.
    func test_la_fase_cambia_quando_la_soglia_e_raggiunta_e_una_volta_sola() throws {
        let soglia = try XCTUnwrap(regno.acquisizioni?.soglia)
        XCTAssertEqual(soglia.acquisizioni, arcaiche.count)
        var stato = try inverno(con: Array(arcaiche.dropLast(2)))
        ordina(arcaiche[3], &stato)
        let ancora = primavera(stato)
        XCTAssertEqual(ancora.dopo.fase, .arcaica)
        XCTAssertFalse(ancora.eventi.contains(.faseCominciata(fase: .antica)))

        stato = try inverno(con: Array(arcaiche.dropLast()))
        ordina(arcaiche[4], &stato)
        XCTAssertEqual(stato.fase, .arcaica, "non vale ancora")
        let passata = primavera(stato)
        XCTAssertEqual(passata.dopo.fase, .antica)
        XCTAssertEqual(passata.eventi.filter { $0 == .faseCominciata(fase: .antica) }.count, 1)
        XCTAssertEqual(passata.dopo.registro.filter { $0.fatto == .faseCominciata(fase: .antica) }.count, 1)
        // Le truppe restano quelle che sono (01 §2.8.1), e non c'è una fase dopo.
        XCTAssertEqual(passata.dopo.forze, passata.prima.forze)
        let dopo = primavera(motore.applica(.attendiInverno, stato: passata.dopo).0)
        XCTAssertEqual(dopo.dopo.fase, .antica)
        XCTAssertFalse(dopo.eventi.contains { if case .faseCominciata = $0 { return true } else { return false } })
    }

    /// La soglia conta gli AMBITI, e non soltanto quante (01 §2.6.2).
    func test_la_soglia_vuole_ambiti_diversi() {
        func di(_ ambiti: [AmbitoDiAvanzamento]) -> ValoriRegno {
            var altri = regno!
            let vere = regno.acquisizioni!
            altri.acquisizioni = ValoriAcquisizioni(
                baseCosto: vere.baseCosto,
                elenco: zip(arcaiche.prefix(4), ambiti).map { Acquisizione(identificatore: $0, ambito: $1, fase: .arcaica, effetto: .viveriInPiu(giorni: 1)) }
                    + vere.elenco.filter { $0.fase == .antica },
                ordineDelGoverno: [], denaroPerLeLeve: 0, soglia: SogliaDiFase(acquisizioni: 4, ambiti: 3))
            return altri
        }
        let a = AmbitoDiAvanzamento.allCases
        XCTAssertNil(di([a[0], a[0], a[1], a[1]]).faseCheSiApre(da: .arcaica, con: Array(arcaiche.prefix(4))), "quattro in due ambiti non bastano")
        XCTAssertEqual(di([a[0], a[0], a[1], a[2]]).faseCheSiApre(da: .arcaica, con: Array(arcaiche.prefix(4))), .antica)
    }

    /// Le acquisizioni della fase antica prima non si ordinano, e le leve che danno nemmeno; poi sì.
    func test_la_fase_antica_riapre_gli_ambiti_e_da_leve_che_non_c_erano() throws {
        var arcaico = try inverno(con: arcaiche)
        arcaico.fase = .arcaica
        for voce in ["fionda_di_piombo", "macchina_da_tiro", "leva_tiratori", "leva_macchina_tiro"] as [IdentificatoreDati] {
            XCTAssertEqual(motore.valida(.ordina(voce: voce, bersaglio: nil), stato: arcaico).motivo, .voceIgnota, voce)
        }
        var antico = try inverno(con: arcaiche)
        antico.fase = .antica
        XCTAssertEqual(motore.valida(.ordina(voce: "leva_tiratori", bersaglio: nil), stato: antico).motivo, .voceIgnota)
        ordina("fionda_di_piombo", &antico)
        ordina("macchina_da_tiro", &antico)
        XCTAssertFalse(motore.valida(.ordina(voce: "leva_tiratori", bersaglio: nil), stato: antico).eValido, "dalla primavera")
        var poi = motore.applica(.attendiInverno, stato: primavera(antico).dopo).0
        for risorsa in Risorsa.allCases { poi.riserve[risorsa] = 5000 }
        ordina("leva_tiratori", &poi)
        ordina("leva_macchina_tiro", &poi)
        let forze = primavera(poi).dopo.forze.formazioni.flatMap(\.composizione)
        XCTAssertEqual(forze.filter { $0.archetipo == "tiratori" }.reduce(0) { $0 + $1.atomi }, 6)
        XCTAssertEqual(forze.filter { $0.archetipo == "macchina_tiro" }.reduce(0) { $0 + $1.atomi }, 2)
    }

    /// La moneta coniata conserva il denaro e nient'altro; i segnali codificati precisano le notizie.
    func test_la_moneta_e_i_segnali_fanno_cio_che_dicono() throws {
        let quota = regno.quotaDiRiporto(di: .denaro, con: ["moneta_coniata"])
        XCTAssertGreaterThan(quota, regno.quotaRiporto)
        XCTAssertEqual(regno.quotaDiRiporto(di: .metalli, con: ["moneta_coniata"]), regno.quotaRiporto)
        let senza = primavera(try inverno()).dopo, con = primavera(try inverno(con: ["moneta_coniata"]))
        XCTAssertEqual(con.dopo.riserve[.denaro], Int(quota.applicato(a: Int64(con.prima.entrataDellAnno[.denaro]))))
        XCTAssertGreaterThan(con.dopo.riserve[.denaro], senza.riserve[.denaro])
        XCTAssertEqual(con.dopo.riserve[.metalli], senza.riserve[.metalli])

        let prime = try inverno().notizie, piu = try inverno(con: ["segnali_codificati"]).notizie
        XCTAssertFalse(prime.isEmpty)
        for (a, b) in zip(prime, piu) { XCTAssertEqual(b.punti, a.punti + 2, a.fronte) }
    }

    /// Un regno nato prima della build 42 non passa di fase rigiocando gli inverni già giocati.
    func test_un_regno_nato_prima_non_cambia_fase() throws {
        var stato = try inverno(con: Array(arcaiche.dropLast()))
        ordina(arcaiche[4], &stato)
        stato.edizione = nil
        XCTAssertEqual(primavera(stato).dopo.fase, .arcaica)
    }

    /// Anche il regno avversario passa, e chi gioca lo sente dalle sue acquisizioni; e chi confina dopo è della fase del giocatore.
    func test_il_regno_avversario_passa_con_la_stessa_soglia() throws {
        var stato = try inverno()
        stato.regnoAvversario?.regno.acquisizioni = arcaiche
        let passata = primavera(stato)
        XCTAssertEqual(passata.dopo.regnoAvversario?.regno.fase, .antica)
        XCTAssertEqual(passata.dopo.fase, .arcaica)
        XCTAssertFalse(passata.eventi.contains(.faseCominciata(fase: .antica)), "il riquadro è del giocatore")
    }

    /// Batte le mura la sola macchina da tiro; quanto vale sul colpo lo prova `PostazioneRinforzataTest`.
    func test_batte_le_mura_la_sola_macchina_da_tiro() {
        XCTAssertEqual(valori.archetipi.values.filter { $0.batteLeMura == true }.map(\.identificatore), ["macchina_tiro"])
    }

    func test_la_sonda_riferisce_la_fase_fuori_regola() throws {
        let sonda = SondaInvariantiRegno(), codice = "fase_fuori_regola"
        var stato = try inverno(con: Array(arcaiche.dropLast()))
        ordina(arcaiche[4], &stato)
        let vera = primavera(stato)
        func riferisce(_ guasta: (inout StatoRegno) -> Void) -> Bool {
            var dopo = vera.dopo; guasta(&dopo)
            return sonda.controlla(prima: vera.prima, dopo: dopo,
                                   passo: .primavera(quotaRiporto: regno.quotaRiporto, entrata: vera.prima.entrataDellAnno),
                                   giornateOperative: regno.giornateOperative, valori: regno)
                .map(SondaInvariantiRegno.codice(di:)).contains(codice)
        }
        XCTAssertFalse(riferisce { _ in })
        XCTAssertTrue(riferisce { $0.fase = .arcaica }, "la soglia c'è e la fase non è cambiata")
        XCTAssertTrue(riferisce { $0.regnoAvversario?.regno.fase = .antica }, "l'avversario è passato senza averla")
        let d = try inverno()
        var abusiva = motore.applica(.prosegui, stato: d).0
        abusiva.lavori.append(LavoroOrdinato(voce: "leva_tiratori", costo: .vuote, stazione: 2,
                                             effetto: .reclutaReparto(archetipo: "tiratori", atomi: 6), pronto: .primavera, bersaglio: nil))
        XCTAssertTrue(sonda.controlla(prima: d, dopo: abusiva, passo: .stazioneSuccessiva, giornateOperative: regno.giornateOperative, valori: regno)
            .map(SondaInvariantiRegno.codice(di:)).contains(codice), "una leva che il regno non ha")
    }
}
