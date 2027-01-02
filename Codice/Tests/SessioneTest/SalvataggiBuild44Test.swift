import XCTest
@testable import Sessione
import Motore
import Dati
import Contenuti

/// CIÒ CHE È COMINCIATO CON LA BUILD 44 PROSEGUE (00 §15; incarico 44; RDA-275). I numeri della taratura cambiano la riserva
/// avversaria, i presidi di Moldar, l'entrata del livello facile, i punti vita della cavalleria: rigiocati con quelli, tre anni di
/// regno darebbero un altro passato e una battaglia a metà altri uomini. Le fixture le ha scritte il codice di allora.
final class SalvataggiBuild44Test: XCTestCase {
    static let regno = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("SalvataggioRegnoBuild44")
    static let battaglia = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("SalvataggioBattagliaBuild44")
    private var valori: ValoriDiGioco!
    private var valoriRegno: ValoriRegno!

    override func setUpWithError() throws {
        valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        valoriRegno = try CopioniBuild43.valoriRegno(valori)
    }

    private func slot(_ origine: URL, senzaIstantanee: Bool = false) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("build-44-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        try FileManager.default.copyItem(at: origine, to: url)
        if senzaIstantanee {
            for file in try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: nil)
            where file.lastPathComponent.hasPrefix("istantanea-") { try FileManager.default.removeItem(at: file) }
        }
        return url
    }
    private func impronta(_ cartella: URL) throws -> String {
        try String(contentsOf: cartella.appendingPathComponent("impronta.txt"), encoding: .utf8).trimmingCharacters(in: .whitespacesAndNewlines)
    }
    private func ripreso(_ cartella: URL, _ valoriRegno: ValoriRegno) async throws -> SessioneRegno {
        try await SessioneRegno(riprendi: cartella, valori: valoriRegno, fronti: MotoreRegno.basiDeiFronti(di: valoriRegno),
                                versioneValori: valori.versioneEffettiva, versioniCompatibili: valori.versioniCompatibili)
    }

    func test_le_fixture_sono_della_build_44() throws {
        for cartella in [Self.regno, Self.battaglia] {
            let testo = try String(contentsOf: cartella.appendingPathComponent("giornale.jsonl"), encoding: .utf8)
            XCTAssertTrue(testo.contains("\"versione_valori\":\"0.27.0\""))
        }
        XCTAssertTrue(CartellaDiPrima.vale(per: "0.27.0"))
        XCTAssertTrue(CartellaDiPrima.vale(per: "0.9.0+abcd1234"), "i numeri si confrontano da numeri, e il suffisso locale non conta")
        XCTAssertFalse(CartellaDiPrima.vale(per: valori.versione))
    }

    func test_tre_anni_di_regno_si_rigiocano_coi_valori_con_cui_sono_stati_giocati() async throws {
        let regno = try await ripreso(try slot(Self.regno), valoriRegno)
        let adesso = await regno.impronta()
        XCTAssertEqual(adesso, try impronta(Self.regno), "il passato di un regno non cambia coi numeri di oggi")
        // Senza i valori messi da parte il passato verrebbe un altro: è ciò che questa prova sorveglia.
        var nudi = valoriRegno!
        nudi.diPrima = nil
        do {
            let altro = try await ripreso(try slot(Self.regno), nudi)
            let sua = await altro.impronta()
            XCTAssertNotEqual(sua, try impronta(Self.regno), "la fixture non passa per alcun numero cambiato: non sorveglia nulla")
        } catch let errore as SessioneRegno.ErroreSessione {
            guard case .giornaleCorrotto = errore else { return XCTFail("\(errore)") }
        }
    }

    func test_dal_primo_comando_il_regno_gioca_coi_valori_di_oggi_e_si_riapre_uguale() async throws {
        let cartella = try slot(Self.regno)
        let regno = try await ripreso(cartella, valoriRegno)
        for comando in [ComandoRegno.attendiInverno, .prosegui, .prosegui, .prosegui, .prosegui] {
            let (esito, _) = try await regno.esegui(comando)
            XCTAssertNil(esito.motivo)
        }
        let edizione = await regno.stato.edizione
        XCTAssertEqual(edizione, StatoRegno.edizioneCorrente)
        let dopo = await regno.impronta()
        let riaperto = try await ripreso(cartella, valoriRegno)
        let riletta = await riaperto.impronta()
        XCTAssertEqual(riletta, dopo, "il giornale dice da quale riga valgono le regole nuove")
    }

    func test_una_battaglia_a_meta_finisce_coi_numeri_con_cui_e_cominciata() async throws {
        for senza in [false, true] {
            let sessione = try await SessioneBattaglia(riprendi: try slot(Self.battaglia, senzaIstantanee: senza), valori: valori)
            let adesso = await sessione.impronta()
            XCTAssertEqual(adesso, try impronta(Self.battaglia), "senza istantanee: \(senza)")
            XCTAssertEqual(sessione.motore.valori.archetipi["cavalleria_manovrata"]?.puntiVitaPerAtomo, 110)
        }
        XCTAssertEqual(valori.archetipi["cavalleria_manovrata"]?.puntiVitaPerAtomo, 180, "quella nuova ne ha di più")
    }
}
