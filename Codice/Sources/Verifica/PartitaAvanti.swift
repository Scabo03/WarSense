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
            _ = try banco.motore.corriConTraccia(profilo: profilo, seme: seme, anni: anni, conTraccia: false, regni: 1) { momento, stato in
                guard trovato == nil else { return }
                switch (situazione, momento) {
                case (.assedio, .primavera):
                    let attaccabili = banco.motore.motoreRegno.territoriAttaccabili(stato).filter { stato.ce(.fortezza, su: $0.identificatore) }
                    if !attaccabili.isEmpty, stato.frontiAperti.isEmpty { trovato = stato }
                case (.secondoRegno, .primaDellInverno):
                    let capitale = banco.valoriRegno.fronti.first(where: \.eLaCapitale)?.identificatore
                    if stato.frontiDellAnno.contains(where: { $0.territorio == capitale && $0.territorioPassaA == .giocatore }) { trovato = stato }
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

    public enum Errore: Error { case situazioneMaiRaggiunta(String) }
}
