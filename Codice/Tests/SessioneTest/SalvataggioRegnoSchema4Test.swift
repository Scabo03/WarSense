import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// UN REGNO SALVATO CON LA BUILD 37 (00 §15.2; incarico 38). Col mondo i territori cambiano padrone e danno la
/// rendita, l'anno ha più fronti, il regno avversario ha cinque territori e contrattacca, e la campagna vinta
/// non ha più un premio suo: il giornale di un regno di prima, rigiocato con queste regole, darebbe un altro
/// regno. Lo schema del giornale del regno è salito da 4 a 5, e un regno di schema 4 è dichiarato di un formato
/// precedente: non si apre, e il file resta com'era.
///
/// La fixture è il giornale d'oro del regno com'era alla build 37: scritto dal codice dell'incarico 37 (commit
/// `854c4f8`, valori 0.20.0, schema 4), con l'impronta che quel codice ha calcolato. Non si rigenera col codice
/// di oggi.
final class SalvataggioRegnoSchema4Test: XCTestCase {

    static let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("SalvataggioRegnoSchema4")

    private func slot() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("regno-schema-4-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        try FileManager.default.copyItem(at: Self.fixture.appendingPathComponent("giornale.jsonl"),
                                         to: url.appendingPathComponent(SessioneRegno.nomeGiornale))
        return url
    }

    func test_incarico_38_un_regno_di_schema_4_e_dichiarato_di_un_formato_precedente_e_resta_com_era() async throws {
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        let valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica,
                                                     archetipiNoti: Set(valori.archetipi.keys),
                                                     miglioramentiNoti: Set(valori.miglioramenti.keys),
                                                     assetti: valori.assetti)
        let cartella = try slot()
        let giornale = cartella.appendingPathComponent(SessioneRegno.nomeGiornale)
        let prima = try Data(contentsOf: giornale)
        XCTAssertEqual(Giornale.schemaDelRegno(a: giornale), 4, "la fixture è di schema 4, com'era alla build 37")
        let testo = try XCTUnwrap(String(data: prima, encoding: .utf8))
        XCTAssertTrue(testo.contains("\"versione_valori\":\"0.20.0\""))
        XCTAssertTrue(valori.versioniCompatibili.contains("0.20.0"),
                      "la versione dei valori è fra le compatibili: a rifiutarlo è lo schema, non i valori")
        XCTAssertEqual(FondazioneRegno.schemaCorrente, 5)
        do {
            _ = try SessioneRegno(riprendi: cartella, valori: valoriRegno, versioneValori: valori.versioneEffettiva,
                                  versioniCompatibili: valori.versioniCompatibili)
            XCTFail("un regno di schema 4 non si riapre con una storia alterata")
        } catch let errore as SessioneRegno.ErroreSessione {
            XCTAssertEqual(errore, .schemaIncompatibile(atteso: FondazioneRegno.schemaCorrente, trovato: 4),
                           "a rifiutarlo è lo schema, e lo si dichiara come tale: non un giornale corrotto")
        }
        XCTAssertEqual(try Data(contentsOf: giornale), prima, "il file resta com'era")
    }

    /// LA RIGA DI FONDAZIONE DI PRIMA SI DECODIFICA ANCORA, e si ricodifica identica: lo stato che porta la sola
    /// campagna dell'anno si legge e si scrive com'era (00 §15). È ciò che permette di dichiarare l'incompatibilità
    /// invece di trovare un giornale illeggibile.
    func test_incarico_38_le_righe_di_un_regno_di_schema_4_si_decodificano_e_si_ricodificano_identiche() throws {
        let codificatore = JSONEncoder()
        codificatore.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
        let testo = try String(contentsOf: Self.fixture.appendingPathComponent("giornale.jsonl"), encoding: .utf8)
        var righe = 0
        for riga in testo.split(separator: "\n") {
            let voce = try JSONDecoder().decode(RigaGiornale.self, from: Data(riga.utf8))
            XCTAssertEqual(String(decoding: try codificatore.encode(voce), as: UTF8.self), String(riga))
            righe += 1
        }
        XCTAssertGreaterThan(righe, 20)
    }
}
