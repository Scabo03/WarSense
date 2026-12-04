import XCTest
@testable import Dati
import Contenuti

/// IL CARICATORE DEGLI ASSETTI (01 §4.7; 03 §5.19; incarico 33): il file `assetti.json` di fabbrica si carica,
/// e ogni file guasto è rifiutato col proprio motivo.
final class CaricamentoAssettiTest: XCTestCase {

    private func copiaDiLavoro() throws -> URL {
        let copia = FileManager.default.temporaryDirectory.appendingPathComponent("valori-assetti-\(UUID().uuidString)")
        try FileManager.default.copyItem(at: Contenuti.valoriDiFabbrica, to: copia)
        addTeardownBlock { try? FileManager.default.removeItem(at: copia) }
        return copia
    }

    /// Carica i valori dopo aver riscritto `assetti.json` con le voci date.
    private func carica(_ modifica: (inout [[String: Any]]) -> Void) throws -> ValoriDiGioco {
        let copia = try copiaDiLavoro()
        let url = copia.appendingPathComponent("assetti.json")
        var voci = try XCTUnwrap(JSONSerialization.jsonObject(with: try Data(contentsOf: url)) as? [[String: Any]])
        modifica(&voci)
        try JSONSerialization.data(withJSONObject: voci).write(to: url)
        return try CaricatoreValori.carica(da: copia)
    }

    private func rifiuto(_ modifica: @escaping (inout [[String: Any]]) -> Void,
                         file: StaticString = #filePath, line: UInt = #line) -> ErroreDati? {
        var errore: ErroreDati?
        XCTAssertThrowsError(try carica(modifica), file: file, line: line) { errore = $0 as? ErroreDati }
        return errore
    }

    func test_01_4_7_gli_assetti_di_fabbrica_si_caricano_e_ogni_archetipo_ha_le_proprie_taglie() throws {
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        XCTAssertEqual(Set(valori.assetti.taglie.keys), Set(valori.archetipi.keys), "nessun archetipo senza assetti")
        for (archetipo, taglie) in valori.assetti.taglie {
            XCTAssertFalse(taglie.isEmpty, archetipo)
            XCTAssertEqual(taglie, taglie.sorted(), "\(archetipo): crescenti")
            XCTAssertEqual(Set(taglie).count, taglie.count, "\(archetipo): senza ripetizioni")
            XCTAssertEqual(valori.assetti.tagliaMinima(di: archetipo), taglie.first)
        }
        XCTAssertEqual(valori.assetti.taglie(di: "fanteria_pesante"), [4, 8, 12, 16])
        XCTAssertTrue(valori.assetti.ammette(12, per: "fanteria_pesante"))
        XCTAssertFalse(valori.assetti.ammette(24, per: "fanteria_pesante"))
        XCTAssertEqual(valori.assetti.taglie(di: "archetipo_che_non_esiste"), [])
    }

    /// Nessuno sciame eccede il volume base di un turno del formato più capiente: è ciò che toglie dal gioco
    /// il reparto che non può scendere in campo né muoversi per la sua mole (RDA-191, RDA-194).
    func test_01_4_7_nessuno_sciame_di_fabbrica_eccede_il_volume_di_un_turno() throws {
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        let volumeDiUnTurno = try XCTUnwrap(valori.formati.values.map(\.budgetVolumeBase).max())
        for (archetipo, taglie) in valori.assetti.taglie {
            let perAtomo = try XCTUnwrap(valori.archetipi[archetipo]).volumePerAtomo
            XCTAssertLessThanOrEqual(Int64(try XCTUnwrap(taglie.last)) * perAtomo, volumeDiUnTurno, archetipo)
        }
    }

    func test_05_7_8_un_archetipo_ignoto_e_rifiutato() {
        let e = rifiuto { $0.append(["archetipo": "fanteria_inesistente", "taglie": [3]]) }
        XCTAssertEqual(e?.chiave, "errore.dati.assetti_incoerenti")
        XCTAssertEqual(e?.file, "assetti.json")
        XCTAssertEqual(e?.voce, "fanteria_inesistente")
    }

    func test_05_7_8_un_archetipo_dichiarato_due_volte_e_rifiutato() {
        let e = rifiuto { $0.append(["archetipo": "fanteria_leggera", "taglie": [5]]) }
        XCTAssertEqual(e?.chiave, "errore.dati.identificatore_duplicato")
        XCTAssertEqual(e?.voce, "fanteria_leggera")
    }

    func test_05_7_8_un_archetipo_senza_assetti_e_rifiutato() {
        let e = rifiuto { voci in voci.removeAll { $0["archetipo"] as? String == "tiratori" } }
        XCTAssertEqual(e?.chiave, "errore.dati.assetti_incoerenti")
        XCTAssertEqual(e?.voce, "tiratori")
    }

    func test_05_7_8_le_taglie_vuote_non_positive_o_non_crescenti_sono_rifiutate() {
        for guaste: [Int] in [[], [0, 3], [-2], [6, 3], [3, 3, 6]] {
            let e = rifiuto { voci in
                for i in voci.indices where voci[i]["archetipo"] as? String == "fanteria_leggera" { voci[i]["taglie"] = guaste }
            }
            XCTAssertEqual(e?.chiave, "errore.dati.assetti_incoerenti", "\(guaste)")
            XCTAssertEqual(e?.voce, "fanteria_leggera", "\(guaste)")
        }
    }

    func test_05_7_8_uno_sciame_che_eccede_il_volume_di_un_turno_e_rifiutato() {
        // Ventiquattro fanti pesanti: 336 di volume, più del volume base di un turno. È il reparto che
        // sulla mappa media non poteva muoversi.
        let e = rifiuto { voci in
            for i in voci.indices where voci[i]["archetipo"] as? String == "fanteria_pesante" { voci[i]["taglie"] = [4, 8, 24] }
        }
        XCTAssertEqual(e?.chiave, "errore.dati.assetto_troppo_ingombrante")
        XCTAssertEqual(e?.voce, "fanteria_pesante")
    }

    func test_05_7_8_le_chiavi_di_errore_degli_assetti_hanno_il_proprio_testo() throws {
        let testi = try Testi.carica(albero: Contenuti.testiDiFabbrica, lingua: "it")
        for chiave in ["errore.dati.assetti_incoerenti", "errore.dati.assetto_troppo_ingombrante"] {
            XCTAssertTrue(testi.esiste(chiave), chiave)
        }
    }
}
