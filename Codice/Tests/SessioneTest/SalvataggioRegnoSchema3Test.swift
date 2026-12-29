import XCTest
import Sessione
import Motore
import Dati
import Contenuti

/// UN REGNO SALVATO CON LE BUILD DALLA 34 ALLA 36 (00 §15.2; incarico 37; RDA-212). Dal progetto d'insieme il
/// regno avversario nasce con una riserva e coi presidi organizzati, il governo distribuisce le reclute fra la
/// riserva e i fronti, e il mantenimento costa una moneta l'anno per atomo: il giornale di un regno di prima,
/// rigiocato con queste regole, darebbe un altro regno. Lo schema del giornale del regno è salito da 3 a 4, e
/// un regno di schema 3 è dichiarato di un formato precedente: non si apre, e il file resta com'era.
///
/// La fixture è il giornale d'oro del regno com'era fino alla build 36: scritto dal codice dell'incarico 33
/// (commit `969c361`, valori 0.17.0, schema 3), con l'impronta che quel codice ha calcolato. Non si rigenera
/// col codice di oggi.
final class SalvataggioRegnoSchema3Test: XCTestCase {

    static let fixture = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
        .appendingPathComponent("SalvataggioRegnoSchema3")

    private func slot() throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("regno-schema-3-\(UUID().uuidString)")
        addTeardownBlock { try? FileManager.default.removeItem(at: url) }
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        try FileManager.default.copyItem(at: Self.fixture.appendingPathComponent("giornale.jsonl"),
                                         to: url.appendingPathComponent(SessioneRegno.nomeGiornale))
        return url
    }

    func test_incarico_37_un_regno_di_schema_3_e_dichiarato_di_un_formato_precedente_e_resta_com_era() async throws {
        let valori = try CaricatoreValori.carica(da: Contenuti.valoriDiFabbrica)
        let valoriRegno = try CaricatoreRegno.carica(da: Contenuti.valoriDiFabbrica,
                                                     archetipiNoti: Set(valori.archetipi.keys),
                                                     miglioramentiNoti: Set(valori.miglioramenti.keys),
                                                     assetti: valori.assetti)
        let cartella = try slot()
        let giornale = cartella.appendingPathComponent(SessioneRegno.nomeGiornale)
        let prima = try Data(contentsOf: giornale)
        XCTAssertEqual(Giornale.schemaDelRegno(a: giornale), 3, "la fixture è di schema 3, com'era fino alla build 36")
        let testo = try XCTUnwrap(String(data: prima, encoding: .utf8))
        XCTAssertTrue(testo.contains("\"versione_valori\":\"0.17.0\""))
        XCTAssertTrue(valori.versioniCompatibili.contains("0.17.0"),
                      "la versione dei valori è fra le compatibili: a rifiutarlo è lo schema, non i valori")
        XCTAssertGreaterThan(FondazioneRegno.schemaCorrente, 3)
        do {
            _ = try SessioneRegno(riprendi: cartella, valori: valoriRegno, versioneValori: valori.versioneEffettiva,
                                  versioniCompatibili: valori.versioniCompatibili)
            XCTFail("un regno di schema 3 non si riapre con una storia alterata")
        } catch let errore as SessioneRegno.ErroreSessione {
            XCTAssertEqual(errore, .schemaIncompatibile(atteso: FondazioneRegno.schemaCorrente, trovato: 3))
        }
        XCTAssertEqual(try Data(contentsOf: giornale), prima, "il file resta com'era")
    }
}
