import Foundation
import Dati
import Motore
import Sessione

/// UNA PARTITA SALVATA GIÀ AVANTI (incarico 42): un regno che un profilo ha giocato col motore fino a una situazione, scritto
/// come uno slot qualunque, che il gioco riprende dalla sua via ordinaria. Serve al tester, che non può giocare otto anni per
/// incontrare il secondo regno, e a chi prova l'interfaccia. Lo stato è quello che il motore ha prodotto: nessuno lo ritocca.
public enum PartitaAvanti {
    public enum Situazione: String, CaseIterable, Sendable {
        /// La primavera in cui si può attaccare un territorio con la fortezza.
        case assedio
        /// L'autunno dell'anno in cui la capitale del primo regno è caduta: con l'inverno confina il secondo.
        case secondoRegno = "secondo_regno"
        /// La primavera in cui un avversario marcia sulla patria (incarico 43).
        case patria
        /// L'autunno dell'anno in cui è caduta la capitale di Moldar: con l'inverno confina il regno lontano, e con la
        /// primavera marcia sulla patria.
        case regnoLontano = "regno_lontano"
        /// La primavera in cui l'esercito che parte ha tiratori e macchine da tiro, e c'è un territorio da attaccare.
        case macchine
        /// L'autunno dell'anno in cui è caduta la capitale dell'ultimo regno: con l'inverno la partita è compiuta.
        case partitaCompiuta = "partita_compiuta"
    }

    /// Scrive lo slot nella cartella e dice che cosa contiene. Il seme è il primo, da quello dato, in cui il profilo arriva
    /// alla situazione entro gli anni dati.
    public static func scrivi(_ situazione: Situazione, cartellaValori: URL, profili fileDeiProfili: URL, profilo nome: String,
                              daSeme: UInt64, anni: Int, uscita: URL) throws -> String {
        let banco = try BancoDelleCorse(cartellaValori: cartellaValori)
        guard let profilo = try FileDelBilanciamento.profili(da: fileDeiProfili).first(where: { $0.identificatore == nome }) else {
            throw FileDelBilanciamento.Errore.profiloIgnoto(nome)
        }
        for seme in daSeme..<(daSeme + 200) {
            var trovato: StatoRegno?
            _ = try banco.motore.corriConTraccia(profilo: profilo, seme: seme, anni: anni, conTraccia: false,
                                                   regni: banco.valoriRegno.quantiRegni) { momento, stato in
                guard trovato == nil else { return }
                switch (situazione, momento) {
                case (.assedio, .primavera):
                    let attaccabili = banco.motore.motoreRegno.territoriAttaccabili(stato).filter { stato.ce(.fortezza, su: $0.identificatore) }
                    if !attaccabili.isEmpty, stato.frontiAperti.isEmpty { trovato = stato }
                case (.secondoRegno, .primaDellInverno):
                    let capitale = banco.valoriRegno.fronti.first(where: \.eLaCapitale)?.identificatore
                    if stato.frontiDellAnno.contains(where: { $0.territorio == capitale && $0.territorioPassaA == .giocatore }) { trovato = stato }
                case (.patria, .primavera):
                    if stato.frontiAperti.contains(where: \.eSullaPatria) { trovato = stato }
                case (.regnoLontano, .primaDellInverno), (.partitaCompiuta, .primaDellInverno):
                    let vinti = situazione == .regnoLontano ? 1 : 2
                    let capitale = banco.valoriRegno.frontiDelRegno(dopo: vinti).first(where: \.eLaCapitale)?.identificatore
                    if (stato.regniVinti ?? 0) == vinti, stato.frontiDellAnno.contains(where: { $0.territorio == capitale && $0.territorioPassaA == .giocatore }) { trovato = stato }
                case (.macchine, .primavera):
                    let pronti = stato.forze.formazioni.filter { !$0.inPatria && ($0.arrivo == nil || $0.arrivo == .primavera) }.flatMap(\.composizione)
                    func quanti(_ archetipo: IdentificatoreDati) -> Int { pronti.filter { $0.archetipo == archetipo }.reduce(0) { $0 + $1.atomi } }
                    if quanti(Self.tiratori) >= 6, quanti(Self.macchine) >= 2, stato.frontiAperti.isEmpty,
                       !banco.motore.motoreRegno.territoriAttaccabili(stato).isEmpty { trovato = stato }
                default: break
                }
            }
            guard let stato = trovato else { continue }
            try? FileManager.default.removeItem(at: uscita)
            try FileManager.default.createDirectory(at: uscita, withIntermediateDirectories: true)
            _ = try Giornale.nuovo(a: uscita.appendingPathComponent(SessioneRegno.nomeGiornale), fondazione: FondazioneRegno(
                versioneSchema: FondazioneRegno.schemaCorrente, versioneValori: banco.valori.versioneEffettiva,
                versioneTesti: "0.1.1", seme: seme, identificatore: "partita-avanti-\(situazione.rawValue)",
                modalita: FondazioneRegno.modalitaASciami, statoIniziale: stato))
            return ["partita_avanti.situazione=" + situazione.rawValue, "profilo=" + nome, "seme=\(seme)", "anno=\(stato.anno)",
                    "territori=" + (stato.territoriPresi ?? []).joined(separator: "+"),
                    "atomi=\(stato.forze.consistenzaInArmi.misura)",
                    "fortezze=" + (stato.opere ?? []).map(\.territorio).joined(separator: "+")].joined(separator: ",")
        }
        throw Errore.situazioneMaiRaggiunta(situazione.rawValue)
    }

    static let tiratori: IdentificatoreDati = "tiratori"
    static let macchine: IdentificatoreDati = "macchina_tiro"

    public enum Errore: Error { case situazioneMaiRaggiunta(String) }
}
