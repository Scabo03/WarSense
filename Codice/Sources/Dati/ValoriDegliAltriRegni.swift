import Foundation

/// UN REGNO NEMICO DOPO IL PRIMO (01 §14.6.1; progetto d'insieme §4.5, §4.6; incarico 42; RDA-253). I regni vengono uno dopo
/// l'altro: presa la capitale di uno, con l'inverno il giocatore confina col successivo. Ciascuno ha i suoi territori, i suoi
/// ufficiali, le forze con cui comincia e la dottrina del suo governo; le regole sono le stesse per tutti (01 §5.9.1.8).
public struct ValoriDellAltroRegno: Codable, Hashable, Sendable {
    public let identificatore: IdentificatoreDati
    /// I suoi territori, con la stessa forma di quelli del primo: quelli di confine si attaccano da ciò che si è già preso.
    public let fronti: [FronteDelRegno]
    /// Il suo governo: le quote, le forze iniziali, la riserva, gli ufficiali.
    public let avversari: ValoriAvversari
    /// I TERRITORI DEL REGNO PRIMA DI LUI CHE CONFINANO COL SUO (RDA-254): il suo governo può attaccarli anche se non sono mai
    /// stati suoi, e comincia da quello che non ha una fortezza. Vuoto: un governo che riprende soltanto ciò che ha perduto.
    public let attacca: [IdentificatoreDati]

    public init(identificatore: IdentificatoreDati, fronti: [FronteDelRegno], avversari: ValoriAvversari,
                attacca: [IdentificatoreDati]) {
        self.identificatore = identificatore; self.fronti = fronti; self.avversari = avversari; self.attacca = attacca
    }
}

extension ValoriRegno {
    /// I territori di tutti i regni, del primo e di quelli che vengono dopo, nell'ordine in cui si incontrano.
    public var tuttiIFronti: [FronteDelRegno] { fronti + altriRegni.flatMap(\.fronti) }

    /// Quanti regni nemici il mondo ha.
    public var quantiRegni: Int { 1 + altriRegni.count }

    /// I TERRITORI DEL MONDO CHE SI CONOSCE quando si sono vinti quei regni: quelli dei regni vinti e di chi confina adesso.
    public func fronti(dopo vinti: Int) -> [FronteDelRegno] { fronti + altriRegni.prefix(max(0, vinti)).flatMap(\.fronti) }

    /// I territori del solo regno che confina quando se ne sono vinti quei tanti: l'ultimo regno, se sono vinti tutti.
    public func frontiDelRegno(dopo vinti: Int) -> [FronteDelRegno] {
        vinti <= 0 || altriRegni.isEmpty ? fronti : altriRegni[min(vinti, altriRegni.count) - 1].fronti
    }

    /// Il governo di quel regno: del primo, o di uno di quelli che vengono dopo.
    public func avversari(del regno: IdentificatoreDati?) -> ValoriAvversari {
        regno.flatMap { id in altriRegni.first { $0.identificatore == id }?.avversari } ?? avversari
    }

    /// L'ufficiale che comanda un fronte, di qualunque regno sia.
    public func ufficiale(del fronte: IdentificatoreDati) -> IdentificatoreDati? {
        avversari.ufficiale(del: fronte) ?? altriRegni.lazy.compactMap { $0.avversari.ufficiale(del: fronte) }.first
    }

    /// Il regno com'è se il mondo avesse soltanto quello: le stesse voci e le stesse regole, i suoi territori e il suo governo.
    /// È ciò che il caricatore controlla, con le regole del primo.
    func comeSeFosseIlSolo(_ regno: ValoriDellAltroRegno) -> ValoriRegno {
        ValoriRegno(di: self, fronti: regno.fronti, avversari: regno.avversari)
    }
}
