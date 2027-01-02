import Foundation
import Dati
import Motore

/// IL BANCO DELLE BATTAGLIE (incarico 44; progetto d'insieme §9, cantiere 9): una battaglia alla volta, fuori da
/// ogni campagna, perché la taratura del combattimento si misuri per quello che è. Chi lo chiede scrive i casi —
/// una riga JSON per battaglia: i due mazzi, chi agisce per primo, l'agguato, la resa di ciascuna parte — e riceve
/// una riga per caso con l'esito. Il campo è quello che il gioco apre (`BancoDelleCorse`), le regole sono quelle
/// del Motore, e a comandare le due parti è il tattico del gioco. Deterministico: stessi casi, stesse righe.
public struct BancoDelleBattaglie: Sendable {

    /// Un reparto di un mazzo: l'archetipo, la taglia dello sciame, quanti sciami.
    public struct Sciami: Codable, Sendable {
        public var archetipo: String
        public var atomi: Int
        public var esemplari: Int
    }

    public struct Parte: Codable, Sendable {
        public var mazzo: [Sciami]
        /// L'ufficiale col cui carattere combatte; assente, quello dello scontro di prova.
        public var ufficiale: String?
        /// La quota di perdite, in millesimi delle forze impiegate, a cui dichiara la resa: zero mai; assente,
        /// quella dell'ufficiale.
        public var resa: Int?
        /// Lo stile: `tattico` o `manovriero` (le due condotte dei giocatori simulati). Vale per il giocatore.
        public var stile: String?
    }

    public struct Caso: Codable, Sendable {
        public var identificatore: String
        public var giocatore: Parte
        public var avversario: Parte
        public var primo: String
        public var agguato: Bool?
        public var fase: Fase?
        public var riparo: Riparo?
    }

    public struct Esito: Codable, Sendable {
        public var identificatore: String
        public var vince: String?
        public var modo: String?
        public var giri: Int
        public var atomi: [String: Int]
        public var superstiti: [String: Int]
        /// Chi ha dichiarato la resa, a quale giro, e quanti uomini aveva ancora in quel momento.
        public var resaDi: String?
        public var giroDellaResa: Int?
        public var allaResa: [String: Int]?
        /// Quanti tiri, e quanti reparti si sono disimpegnati, per parte.
        public var tiri: [String: Int]
        public var disingaggi: Int
    }

    let banco: BancoDelleCorse
    public init(cartellaValori: URL) throws { banco = try BancoDelleCorse(cartellaValori: cartellaValori) }

    /// Gioca i casi di un file (una riga JSON ciascuno) e scrive gli esiti nello stesso ordine.
    public func esegui(casi file: URL, uscita: URL) throws -> Int {
        let casi = try String(contentsOf: file, encoding: .utf8).split(separator: "\n").map {
            try JSONDecoder().decode(Caso.self, from: Data($0.utf8))
        }
        let posti = Posti(quanti: casi.count)
        InParallelo.esegui(casi.count) { i in posti.metti(i, gioca(casi[i])) }
        let codificatore = JSONEncoder(); codificatore.outputFormatting = .sortedKeys
        var testo = Data()
        for esito in posti.tutti { testo.append(try codificatore.encode(esito)); testo.append(0x0A) }
        try testo.write(to: uscita)
        return casi.count
    }

    private final class Posti: @unchecked Sendable {
        private var esiti: [Esito?]
        private let serratura = NSLock()
        init(quanti: Int) { esiti = Array(repeating: nil, count: quanti) }
        func metti(_ i: Int, _ esito: Esito) { serratura.lock(); esiti[i] = esito; serratura.unlock() }
        var tutti: [Esito] { esiti.compactMap { $0 } }
    }

    func gioca(_ caso: Caso) -> Esito {
        let valori = banco.valori
        let modello = banco.campagna.modello
        func mazzo(_ parte: Parte) -> [ScenarioBattaglia.ElementoScenario] {
            parte.mazzo.map {
                ScenarioBattaglia.ElementoScenario(archetipo: $0.archetipo, protezione: modello.protezioni[$0.archetipo] ?? modello.protezione,
                                                   atomi: Int64($0.atomi), esemplari: $0.esemplari)
            }
        }
        func quanti(_ parte: Parte) -> Int { parte.mazzo.reduce(0) { $0 + $1.atomi * $1.esemplari } }
        var esito = Esito(identificatore: caso.identificatore, vince: nil, modo: nil, giri: 0,
                          atomi: [Motore.Parte.giocatore.rawValue: quanti(caso.giocatore),
                                  Motore.Parte.avversario.rawValue: quanti(caso.avversario)],
                          superstiti: [:], resaDi: nil, giroDellaResa: nil, allaResa: nil, tiri: [:], disingaggi: 0)
        func ufficiale(_ parte: Parte) -> DefinizioneUfficiale? {
            guard let id = parte.ufficiale ?? modello.ufficialeAvversario, let uno = valori.ufficiali[id] else { return nil }
            guard let resa = parte.resa else { return uno }
            return CampagnaASciami.conLaResa(resa, uno)
        }
        guard let primo = Motore.Parte(rawValue: caso.primo), let mio = ufficiale(caso.giocatore), let suo = ufficiale(caso.avversario) else { return esito }
        let scenario = ScenarioBattaglia(
            formato: modello.formato, caratteristica: modello.caratteristica, ostacoli: [], primoOccupante: primo,
            imboscata: caso.agguato ?? false, deckGiocatore: mazzo(caso.giocatore), deckAvversario: mazzo(caso.avversario),
            ufficialeAvversario: caso.avversario.ufficiale ?? modello.ufficialeAvversario, fase: caso.fase ?? modello.fase,
            riparoGiocatore: primo == .giocatore ? caso.riparo : nil, riparoAvversario: primo == .avversario ? caso.riparo : nil)
        guard var stato = try? FabbricaBattaglia.crea(scenario: scenario, valori: valori).0 else { return esito }
        let motore = MotoreBattaglia(valori: valori)
        let tattici: [Motore.Parte: TatticoBattaglia] = [
            .giocatore: TatticoBattaglia(motore: motore, ufficiale: mio, parte: .giocatore),
            .avversario: TatticoBattaglia(motore: motore, ufficiale: suo, parte: .avversario)]
        let manovra = CondottaManovriera(motore: motore, tattico: tattici[.giocatore]!)
        let manovriero = caso.giocatore.stile == Profilo.Stile.manovriero.rawValue
        func vivi(_ parte: Motore.Parte) -> Int {
            let inCampo = (Array(stato.sciami.values) + (stato.sciamiEvacuati ?? [])).filter { $0.parte == parte }.reduce(0) {
                $0 + Int($1.atomiPresenti(puntiVitaPerAtomo: valori.archetipi[$1.archetipo]!.puntiVitaPerAtomo,
                                          minimo: valori.minimi.atomiMinimiSciameVivo))
            }
            return inCampo + (stato.deck[parte] ?? []).reduce(0) { $0 + Int($1.atomi) * $1.esemplari }
        }
        var passi = 0
        while stato.esito == nil, stato.giro <= CampagnaASciami.tettoGiri, passi < CampagnaASciami.tettoPassi {
            passi += 1
            let parte = stato.parteDiTurno
            let comando = parte == .giocatore && manovriero
                ? manovra.prossimoComando(stato: stato, parte: parte) : tattici[parte]!.prossimoComando(stato: stato)
            if case .dichiaraResa = comando {
                esito.resaDi = parte.rawValue
                esito.giroDellaResa = stato.giro
                esito.allaResa = [Motore.Parte.giocatore.rawValue: vivi(.giocatore), Motore.Parte.avversario.rawValue: vivi(.avversario)]
            }
            if case .tira = comando { esito.tiri[parte.rawValue, default: 0] += 1 }
            let (dopo, eventi) = motore.applica(comando, parte: parte, stato: stato)
            stato = dopo
            esito.disingaggi += eventi.reduce(0) { if case .disingaggio = $1 { return $0 + 1 } else { return $0 } }
        }
        esito.giri = stato.giro
        esito.vince = stato.esito?.sconfitto.avversaria.rawValue
        esito.modo = stato.esito.map { "\($0.modo)" }
        esito.superstiti = [Motore.Parte.giocatore.rawValue: vivi(.giocatore), Motore.Parte.avversario.rawValue: vivi(.avversario)]
        return esito
    }
}
