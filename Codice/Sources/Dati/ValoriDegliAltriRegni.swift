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
    /// Può esserci anche la PATRIA (`FronteDellaPatria.identificatore`; incarico 43; RDA-261), che non si fortifica.
    public let attacca: [IdentificatoreDati]
    /// IL REGNO LONTANO (01 §14.6.1; incarico 43; RDA-262) ha una specializzazione, nell'ambito in cui il giocatore è più
    /// debole. Nulla per ogni altro regno.
    public let specializzazione: SpecializzazioneDelRegno?

    public init(identificatore: IdentificatoreDati, fronti: [FronteDelRegno], avversari: ValoriAvversari,
                attacca: [IdentificatoreDati], specializzazione: SpecializzazioneDelRegno? = nil) {
        self.identificatore = identificatore; self.fronti = fronti; self.avversari = avversari; self.attacca = attacca
        self.specializzazione = specializzazione
    }
}

/// IN CHE COSA PUÒ ESSERE FORTE IL REGNO LONTANO (01 §14.6.1–§14.6.4; incarico 43; RDA-262). Si fissa una volta sola, con la
/// primavera in cui il giocatore ha quelle acquisizioni — o quando il regno confina, se non le ha avute prima —, sull'ambito
/// in cui ne ha meno; a parità, il primo che in questo elenco, letto in giro, segue quello della sua ultima acquisizione: così
/// ciascuno dei cinque può toccare, e dipende da ciò che il giocatore ha fatto. Da allora non cambia.
public struct SpecializzazioneDelRegno: Codable, Hashable, Sendable {
    public struct Ambito: Codable, Hashable, Sendable {
        public let ambito: AmbitoDiAvanzamento
        /// Ciò che il regno ha già acquisito quando confina, se la fase lo ammette (01 §14.6.4).
        public let acquisizioni: [IdentificatoreDati]
        /// La riserva con cui comincia, al posto di quella comune; nella sola fase che ammette tutte le sue acquisizioni.
        public let riserva: [FormazioneIniziale]
        public init(ambito: AmbitoDiAvanzamento, acquisizioni: [IdentificatoreDati], riserva: [FormazioneIniziale]) {
            self.ambito = ambito; self.acquisizioni = acquisizioni; self.riserva = riserva
        }
    }
    public let dopoAcquisizioni: Int
    public let ambiti: [Ambito]
    public init(dopoAcquisizioni: Int, ambiti: [Ambito]) { self.dopoAcquisizioni = dopoAcquisizioni; self.ambiti = ambiti }

    enum CodingKeys: String, CodingKey { case dopoAcquisizioni = "dopo_acquisizioni", ambiti }

    /// Coerente: tutti e cinque gli ambiti, una volta ciascuno; di ognuno acquisizioni che esistono e sono sue.
    func coerente(con acquisizioni: ValoriAcquisizioni?) -> Bool {
        guard let acquisizioni, dopoAcquisizioni >= 1, ambiti.count == AmbitoDiAvanzamento.allCases.count,
              Set(ambiti.map(\.ambito)).count == ambiti.count else { return false }
        return ambiti.allSatisfy { voce in
            !voce.acquisizioni.isEmpty && !voce.riserva.isEmpty && voce.acquisizioni.allSatisfy { quale in
                acquisizioni.elenco.contains { $0.identificatore == quale && $0.ambito == voce.ambito }
            }
        }
    }
}

/// LA PATRIA DEL GIOCATORE COME CAMPO DI BATTAGLIA (P §5.2; incarico 43; RDA-261). Non è un territorio: non si possiede, non si
/// fortifica e non cambia mai padrone, perché la rendita della patria arriva comunque vada (01 §5.5.1.6, decisione del
/// titolare). Ma un governo avversario può marciarvi, e chi la perde perde con l'inverno il territorio preso per ultimo.
public struct FronteDellaPatria: Codable, Hashable, Sendable {
    /// Come si chiama nei fronti dell'anno e nei testi.
    public static let identificatore: IdentificatoreDati = "patria"
    public let mappa: IdentificatoreDati
    /// Quante giornate impiega chi vi si chiama: è già a casa.
    public let giornateDiViaggio: Int
    /// L'anno dal quale vi marcia il primo regno, se non ha perduto nulla che possa riprendere.
    public let dallAnno: Int
    /// La quota di ciò che il regno avversario ha in armi che la sua riserva deve avere per marciarvi: meno di quella del
    /// contrattacco, perché non c'è un territorio da tenere, e chi aspetta in casa va cercato.
    public let soglia: Scalato
    public init(mappa: IdentificatoreDati, giornateDiViaggio: Int, dallAnno: Int, soglia: Scalato) {
        self.mappa = mappa; self.giornateDiViaggio = giornateDiViaggio; self.dallAnno = dallAnno; self.soglia = soglia
    }
    enum CodingKeys: String, CodingKey {
        case mappa, giornateDiViaggio = "giornate_di_viaggio", dallAnno = "dall_anno", soglia
    }

    /// Il fronte che vi si apre: la sua mappa, e nient'altro.
    public var fronte: FronteDelRegno { FronteDelRegno(identificatore: Self.identificatore, mappa: mappa) }
}

extension ValoriRegno {
    /// I territori di tutti i regni, del primo e di quelli che vengono dopo, nell'ordine in cui si incontrano.
    public var tuttiIFronti: [FronteDelRegno] { fronti + altriRegni.flatMap(\.fronti) }

    /// Quanti regni nemici il mondo ha.
    public var quantiRegni: Int { 1 + altriRegni.count }

    /// Tutti i luoghi su cui un fronte può aprirsi: i territori e la patria.
    public var tuttiICampi: [FronteDelRegno] { tuttiIFronti + (patria.map { [$0.fronte] } ?? []) }

    /// IL REGNO LONTANO (01 §14.6.1): quello della fila che ha una specializzazione; nullo se nessuno.
    public var regnoLontano: ValoriDellAltroRegno? { altriRegni.first { $0.specializzazione != nil } }

    public func altroRegno(_ identificatore: IdentificatoreDati?) -> ValoriDellAltroRegno? {
        identificatore.flatMap { id in altriRegni.first { $0.identificatore == id } }
    }

    /// L'AMBITO IN CUI UN REGNO CON QUELLE ACQUISIZIONI È PIÙ DEBOLE (01 §14.6.1): quello in cui ne ha meno; a parità, il primo
    /// dopo quello dell'ultima acquisizione, nell'ordine che il regno lontano dichiara e in giro; il primo dell'elenco, per chi non
    /// ne ha. Nullo senza regno lontano.
    public func ambitoPiuDebole(con acquisite: [IdentificatoreDati]?) -> AmbitoDiAvanzamento? {
        guard let specializzazione = regnoLontano?.specializzazione else { return nil }
        func quante(_ ambito: AmbitoDiAvanzamento) -> Int {
            (acquisite ?? []).filter { acquisizione($0)?.ambito == ambito }.count
        }
        let ambiti = specializzazione.ambiti.map(\.ambito)
        let dopo = (acquisite?.last.flatMap { acquisizione($0)?.ambito }.flatMap(ambiti.firstIndex) ?? -1) + 1
        let inGiro = ambiti.indices.map { ambiti[($0 + dopo) % ambiti.count] }
        return inGiro.enumerated().min { (quante($0.element), $0.offset) < (quante($1.element), $1.offset) }?.element
    }

    /// Le giornate che impiega chi il GIOCATORE chiama su quel fronte: quelle del viaggio, o quelle della patria.
    public func giornateDiChiSiChiama(su fronte: IdentificatoreDati, con acquisite: [IdentificatoreDati]?) -> Int? {
        fronte == FronteDellaPatria.identificatore ? patria?.giornateDiViaggio : giornateDiViaggio(con: acquisite)
    }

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
        fronte == FronteDellaPatria.identificatore ? avversari.ufficialeDellaRiserva
            : avversari.ufficiale(del: fronte) ?? altriRegni.lazy.compactMap { $0.avversari.ufficiale(del: fronte) }.first
    }

    /// Il regno com'è se il mondo avesse soltanto quello: le stesse voci e le stesse regole, i suoi territori e il suo governo.
    /// È ciò che il caricatore controlla, con le regole del primo.
    func comeSeFosseIlSolo(_ regno: ValoriDellAltroRegno) -> ValoriRegno {
        ValoriRegno(di: self, fronti: regno.fronti, avversari: regno.avversari)
    }
}
