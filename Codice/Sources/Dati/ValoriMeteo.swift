import Foundation

/// IL METEO DI CAMPAGNA (01 §5.9.2, §12.2, §12.2.1; 03 §4.11; progetto d'insieme §7.10; incarico 41; RDA-241). Un
/// fenomeno solo, la pioggia, col suo effetto sul costo in giorni della marcia. Le stagioni operative differiscono
/// soltanto per quanto spesso la previsione dà una possibilità bassa o alta. PROVVISORI, nei dati (00 §13.1).
public struct ValoriMeteo: Codable, Hashable, Sendable {

    /// Con quale frequenza, in una stagione, la previsione per la giornata seguente dà pioggia con ciascuno dei due
    /// gradi del vocabolario (02 §4.4). Ciò che resta all'unità è la giornata senza pioggia possibile, di cui la
    /// previsione non dice nulla.
    public struct Previsioni: Codable, Hashable, Sendable {
        public let possibilitaBassa: Scalato
        public let possibilitaAlta: Scalato
        public init(possibilitaBassa: Scalato, possibilitaAlta: Scalato) {
            self.possibilitaBassa = possibilitaBassa; self.possibilitaAlta = possibilitaAlta
        }
        enum CodingKeys: String, CodingKey {
            case possibilitaBassa = "possibilita_bassa", possibilitaAlta = "possibilita_alta"
        }
    }

    public struct Pioggia: Codable, Hashable, Sendable {
        /// La probabilità che piova davvero, per ciascuno dei due gradi che la previsione ha dichiarato: è quella
        /// che l'estrazione usa (01 §12.2.1).
        public let probabilitaConPossibilitaBassa: Scalato
        public let probabilitaConPossibilitaAlta: Scalato
        /// I giorni in più di uno scatto ordinato mentre piove, per tipo di strada della casella d'arrivo (chiave =
        /// rawValue di `TipoStrada`): il fango pesa fuori dalle strade battute.
        public let pesoStradaArrivo: [String: Int]
        public init(probabilitaConPossibilitaBassa: Scalato, probabilitaConPossibilitaAlta: Scalato,
                    pesoStradaArrivo: [String: Int]) {
            self.probabilitaConPossibilitaBassa = probabilitaConPossibilitaBassa
            self.probabilitaConPossibilitaAlta = probabilitaConPossibilitaAlta
            self.pesoStradaArrivo = pesoStradaArrivo
        }
        enum CodingKeys: String, CodingKey {
            case probabilitaConPossibilitaBassa = "probabilita_con_possibilita_bassa"
            case probabilitaConPossibilitaAlta = "probabilita_con_possibilita_alta"
            case pesoStradaArrivo = "peso_strada_arrivo"
        }
    }

    /// Per stagione operativa (chiave = rawValue di `Stagione`).
    public let previsioni: [String: Previsioni]
    public let pioggia: Pioggia

    public init(previsioni: [String: Previsioni], pioggia: Pioggia) {
        self.previsioni = previsioni; self.pioggia = pioggia
    }

    /// Coerenti: una voce per ciascuna stagione operativa, frequenze che non passano l'unità, una possibilità alta
    /// più probabile della bassa e nessuna delle due certa o impossibile — sarebbe presentare come possibilità una
    /// certezza (01 §12.3) —, un peso non negativo per ogni tipo di strada.
    public var coerenti: Bool {
        Set(previsioni.keys) == Set(Stagione.operative.map(\.rawValue))
            && previsioni.values.allSatisfy {
                $0.possibilitaBassa >= .zero && $0.possibilitaAlta >= .zero && $0.possibilitaBassa + $0.possibilitaAlta <= .uno
            }
            && pioggia.probabilitaConPossibilitaBassa > .zero
            && pioggia.probabilitaConPossibilitaBassa < pioggia.probabilitaConPossibilitaAlta
            && pioggia.probabilitaConPossibilitaAlta < .uno
            && Set(pioggia.pesoStradaArrivo.keys) == Set(TipoStrada.allCases.map(\.rawValue))
            && pioggia.pesoStradaArrivo.values.allSatisfy { $0 >= 0 }
    }
}

extension ValoriMarcia {
    /// Il costo della marcia MENTRE PIOVE (03 §4.11.1): gli stessi valori, coi giorni che la pioggia aggiunge alla
    /// strada della casella d'arrivo. È la stessa grandezza, e chiunque calcoli un costo la legge da qui.
    public func sottoLaPioggia(_ pioggia: ValoriMeteo.Pioggia) -> ValoriMarcia {
        ValoriMarcia(costoGiorniBase: costoGiorniBase, posizioniVisive: posizioniVisive,
                     pesoTerrenoPartenza: pesoTerrenoPartenza, pesoTerrenoArrivo: pesoTerrenoArrivo,
                     pesoStradaArrivo: pesoStradaArrivo.merging(pioggia.pesoStradaArrivo, uniquingKeysWith: +),
                     costoStrettoia: costoStrettoia,
                     sogliaVolumePerGiornoAggiuntivo: sogliaVolumePerGiornoAggiuntivo,
                     sogliaVolumeDellaPrimaEdizione: sogliaVolumeDellaPrimaEdizione,
                     marceForzatePrimaDelRiposo: marceForzatePrimaDelRiposo)
    }
}
