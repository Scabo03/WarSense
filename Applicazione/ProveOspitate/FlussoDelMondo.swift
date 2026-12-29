import XCTest
import Dati
import Motore
@testable import WarSense

/// IL FLUSSO DEL MONDO per le prove ospitate (01 §5.6.10; 02 §6.5.4; progetto d'insieme §4.3.1; incarico 38):
/// dalla patria alla schermata delle campagne, da lì nel fronte, e ritorno. Le prove che fino alla build 37
/// aprivano «la campagna dell'anno» dalla patria passano di qui: i tre livelli sono quelli che il giocatore
/// percorre, e ogni passo usa il comando o il gancio che la schermata dà.
@MainActor
enum FlussoDelMondo {

    static func attendi(_ che: String, giri: Int = 600, file: StaticString = #filePath, line: UInt = #line,
                        _ condizione: () -> Bool) async throws {
        for _ in 0..<giri where !condizione() { try await Task.sleep(nanoseconds: 20_000_000) }
        XCTAssertTrue(condizione(), "attesa scaduta: \(che)", file: file, line: line)
    }

    /// LA SCHERMATA DELLE CAMPAGNE, aperta dalla patria col suo comando e caricata. Se è già aperta, è quella.
    static func campagne(da patria: SchermataPatria, file: StaticString = #filePath,
                         line: UInt = #line) async throws -> SchermataCampagne {
        if patria.presentedViewController == nil { patria.apriLeCampagnePerProva() }
        try await attendi("si apre la schermata delle campagne", file: file, line: line) {
            patria.presentedViewController is SchermataCampagne
        }
        let campagne = try XCTUnwrap(patria.presentedViewController as? SchermataCampagne, file: file, line: line)
        campagne.loadViewIfNeeded()
        try await attendi("la schermata delle campagne si carica", file: file, line: line) {
            !campagne.corpoPerProva.arrangedSubviews.isEmpty
        }
        return campagne
    }

    /// APRE UN FRONTE su quel territorio: patria, campagne, e la mappa del fronte caricata.
    static func apriUnFronte(da patria: SchermataPatria, su territorio: IdentificatoreDati,
                             file: StaticString = #filePath, line: UInt = #line) async throws
        -> (campagne: SchermataCampagne, mappa: SchermataMappaCampagna) {
        let campagne = try await campagne(da: patria, file: file, line: line)
        let mappa = try await apriUnFronte(dalle: campagne, su: territorio, file: file, line: line)
        return (campagne, mappa)
    }

    /// Apre un fronte dalla schermata delle campagne già aperta.
    static func apriUnFronte(dalle campagne: SchermataCampagne, su territorio: IdentificatoreDati,
                             file: StaticString = #filePath, line: UInt = #line) async throws -> SchermataMappaCampagna {
        await campagne.apriPerProva(su: territorio)
        try await attendi("si entra nel fronte", file: file, line: line) {
            campagne.presentedViewController is SchermataMappaCampagna
        }
        let mappa = try XCTUnwrap(campagne.presentedViewController as? SchermataMappaCampagna, file: file, line: line)
        try await attendi("la mappa si carica", file: file, line: line) { !mappa.elementiPerProva.isEmpty }
        return mappa
    }

    /// ENTRA in un fronte aperto col comando della schermata delle campagne, e dà la mappa caricata.
    static func entra(dalle campagne: SchermataCampagne, nel territorio: IdentificatoreDati,
                      file: StaticString = #filePath, line: UInt = #line) async throws -> SchermataMappaCampagna {
        let comando = try XCTUnwrap(campagne.corpoPerProva.arrangedSubviews
            .first { $0.accessibilityIdentifier == "campagne.entra." + territorio } as? UIControl,
                                    "manca il comando per entrare nel fronte «\(territorio)»", file: file, line: line)
        comando.sendActions(for: .touchUpInside)
        try await attendi("si entra nel fronte", file: file, line: line) {
            campagne.presentedViewController is SchermataMappaCampagna
        }
        let mappa = try XCTUnwrap(campagne.presentedViewController as? SchermataMappaCampagna, file: file, line: line)
        try await attendi("la mappa si carica", file: file, line: line) { !mappa.elementiPerProva.isEmpty }
        return mappa
    }

    /// ESCE DALLA MAPPA col suo comando — «Torna alle campagne» —, e attende che la schermata delle campagne
    /// l'abbia congedata e si sia riletta.
    static func esci(dalla mappa: SchermataMappaCampagna, alle campagne: SchermataCampagne,
                     file: StaticString = #filePath, line: UInt = #line) async throws {
        mappa.esciPerProva()
        try await attendi("si torna alle campagne", file: file, line: line) { campagne.presentedViewController == nil }
        // Il ritorno rilegge il regno e i fronti in un compito a sé: lo si attende sul fuoco, che torna sul
        // comando da cui si era entrati, o sul titolo.
        try await Task.sleep(nanoseconds: 200_000_000)
    }

    /// TORNA IN PATRIA dalla schermata delle campagne col gesto di fuga (02 §6.7), e attende che la patria
    /// l'abbia congedata e si sia riletta.
    static func tornaInPatria(dalle campagne: SchermataCampagne, patria: SchermataPatria,
                              file: StaticString = #filePath, line: UInt = #line) async throws {
        XCTAssertTrue(campagne.accessibilityPerformEscape(), file: file, line: line)
        try await attendi("si torna in patria", file: file, line: line) { patria.presentedViewController == nil }
        try await Task.sleep(nanoseconds: 200_000_000)
    }

    /// Lo slot di un fronte dentro quello del regno.
    static func slot(delFronte territorio: IdentificatoreDati) -> URL {
        PartitaRegno.cartella(delFronte: territorio)
    }

    /// La partita di un fronte aperto, com'è per chi tiene i fronti.
    static func partita(delFronte territorio: IdentificatoreDati, in regno: PartitaRegno,
                        file: StaticString = #filePath, line: UInt = #line) async throws -> PartitaCampagna {
        let aperti = try await regno.frontiAperti()
        return try XCTUnwrap(aperti.first { $0.territorio == territorio }?.partita,
                             "il regno non ha un fronte aperto su «\(territorio)»", file: file, line: line)
    }
}
