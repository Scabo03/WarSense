import Foundation
import Dati

/// LE MACCHINE DI UN GRUPPO (01 §5.7.1; incarico 43; RDA-266): quanto sono logore, e quali sono ferme. Uno stato solo per tutte le
/// macchine del gruppo, perché chi ascolta ne senta uno. Nullo, e omesso, per chi non ne ha e per chi le ha come nuove.
public struct MacchineDelGruppo: Hashable, Codable, Sendable {
    public var logorio: Int
    /// Gli archetipi guasti: non scendono in battaglia finché non si riparano. Nullo finché funzionano.
    public var guaste: [IdentificatoreDati]?
    public init(logorio: Int = 0, guaste: [IdentificatoreDati]? = nil) { self.logorio = logorio; self.guaste = guaste }
}

/// I tre stati del vocabolario chiuso (02 §4.4; 01 §5.7.1). Le efficienti non si nominano.
public enum StatoDelleMacchine: String, Hashable, Codable, Sendable, CaseIterable {
    case efficienti, logore, guaste
    public var chiaveTesto: String { "macchine." + rawValue }
}

extension Gruppo {
    /// I reparti fermi per un guasto: non scendono in battaglia, e tornano al gruppo coi superstiti come i resti (01 §4.10). Un
    /// gruppo che senza di loro non avrebbe uno sciame le schiera lo stesso: difende ciò che ha.
    func repartiFermi(_ regole: RegoleDegliAssetti) -> Set<IdentificatoreDati> {
        guard let guaste = macchine?.guaste, !guaste.isEmpty else { return [] }
        let altri = regole.totali(di: composizione).filter { !guaste.contains($0.archetipo) }
        return altri.contains { !regole.sciami($0).isEmpty } ? Set(guaste) : []
    }
}

extension MotoreCampagna {
    /// I valori delle macchine, se questo fronte le logora: dalla settima edizione delle regole.
    func macchineSulFronte(_ stato: StatoCampagna) -> ValoriMacchine? { stato.settimaEdizione ? valoriCampagna.macchine : nil }

    /// Le macchine che un gruppo porta, per archetipo, nell'ordine dei dati.
    func macchine(di gruppo: Gruppo, _ v: ValoriMacchine) -> [IdentificatoreDati] {
        v.archetipi.filter { a in gruppo.composizione.contains { $0.archetipo == a } }
    }

    /// In che stato sono le macchine di un gruppo; nullo se non ne ha, o se su questo fronte non si logorano.
    public func statoDelleMacchine(di gruppo: Gruppo, stato: StatoCampagna) -> StatoDelleMacchine? {
        guard let v = macchineSulFronte(stato), !macchine(di: gruppo, v).isEmpty else { return nil }
        if gruppo.macchine?.guaste?.isEmpty == false { return .guaste }
        return (gruppo.macchine?.logorio ?? 0) >= v.logoraDa ? .logore : .efficienti
    }

    /// Dove una macchina guasta si ripara: PRESSO il proprio quartier generale, o una propria fortezza che tiene (01 §5.7.1) —
    /// lì, o nella casella accanto. Soltanto lì sopra non bastava: nella casella ci sta un gruppo solo, ed è quasi sempre la
    /// guardia (partita del tester, incarico 43).
    func siRiparaQui(_ gruppo: Gruppo, stato: StatoCampagna) -> Bool {
        let fortezze = (stato.fortezze ?? []).filter { $0.parte == gruppo.parte && !stato.ePresa($0) }.map(\.casella)
        return ([stato.mappa.quartierGenerale(di: gruppo.parte)] + fortezze).contains { stato.griglia.distanza($0, gruppo.posizione) <= 1 }
    }

    /// IL GENERATORE DEI GUASTI di un fronte: dal seme del suo meteo, con una sequenza sua. Le estrazioni dei guasti non
    /// spostano il tempo che farà.
    static func guastiAllaNascita(di stato: StatoCampagna, valori: ValoriMacchine?) -> GeneratoreDelCaso? {
        guard stato.settimaEdizione, valori != nil, let seme = stato.regole?.semeDelMeteo else { return nil }
        return GeneratoreDelCaso(seme: seme ^ 0x6775_6173_7469_0043)
    }

    /// IL LOGORIO DELLA MARCIA (01 §5.7.1, §12.2): chi oggi ha marciato logora le sue macchine, e per ciascun gruppo una prova
    /// sola dice se si fermano, con la probabilità dello stato in cui erano partite. Nell'ordine degli identificativi, perché il
    /// giornale si rigiochi identico.
    func logoraLeMacchine(di marciati: [IdGruppo], _ stato: inout StatoCampagna) -> [EventoCampagna] {
        guard let v = macchineSulFronte(stato), stato.guasti != nil else { return [] }
        var eventi: [EventoCampagna] = []
        for id in marciati.sorted() {
            guard let gruppo = stato.gruppi[id], let prima = statoDelleMacchine(di: gruppo, stato: stato), prima != .guaste else { continue }
            var ora = gruppo.macchine ?? MacchineDelGruppo()
            ora.logorio += v.logorioPerGiornoDiMarcia
            if stato.guasti!.accade(con: prima == .logore ? v.guastoDaLogora : v.guastoDaEfficiente) { ora.guaste = macchine(di: gruppo, v) }
            stato.gruppi[id]!.macchine = ora
            eventi.append(contentsOf: dichiaraLeMacchine(di: id, prima: prima, stato))
        }
        return eventi
    }

    /// IL LOGORIO DELLA BATTAGLIA: chi vi è sceso con le sue macchine le riporta più logore. Quelle ferme non hanno combattuto.
    func logoraLeMacchine(dopoLaBattagliaDi id: IdGruppo, _ stato: inout StatoCampagna) -> [EventoCampagna] {
        guard let v = macchineSulFronte(stato), let gruppo = stato.gruppi[id] else { return [] }
        guard let prima = statoDelleMacchine(di: gruppo, stato: stato) else { stato.gruppi[id]!.macchine = nil; return [] }
        guard prima != .guaste else { return [] }
        var ora = gruppo.macchine ?? MacchineDelGruppo()
        ora.logorio += v.logorioPerBattaglia
        stato.gruppi[id]!.macchine = ora
        return dichiaraLeMacchine(di: id, prima: prima, stato)
    }

    /// Lo stato peggiorato si dice, una volta: quando diventano logore, e quando si fermano.
    private func dichiaraLeMacchine(di id: IdGruppo, prima: StatoDelleMacchine, _ stato: StatoCampagna) -> [EventoCampagna] {
        guard let gruppo = stato.gruppi[id], let ora = statoDelleMacchine(di: gruppo, stato: stato), ora != prima else { return [] }
        return [.macchinePeggiorate(gruppo: id, nome: gruppo.nome, casella: gruppo.posizione, ora: ora)]
    }

    /// Chi si divide porta con sé lo stato delle macchine che prende; chi si riunisce ha quello delle peggiori.
    func macchineDopoLaDivisione(_ stato: inout StatoCampagna, origine: Gruppo, nuovo: IdGruppo) {
        guard let v = macchineSulFronte(stato), let quali = origine.macchine else { return }
        for id in [origine.id, nuovo] { stato.gruppi[id]!.macchine = macchine(di: stato.gruppi[id]!, v).isEmpty ? nil : quali }
    }
    func macchineDopoLaRiunione(_ stato: inout StatoCampagna, _ a: Gruppo, _ b: Gruppo, risultante: IdGruppo) {
        guard macchineSulFronte(stato) != nil, a.macchine != nil || b.macchine != nil else { return }
        let guaste = Set((a.macchine?.guaste ?? []) + (b.macchine?.guaste ?? []))
        stato.gruppi[risultante]!.macchine = MacchineDelGruppo(logorio: max(a.macchine?.logorio ?? 0, b.macchine?.logorio ?? 0),
                                                               guaste: guaste.isEmpty ? nil : guaste.sorted())
    }
}
