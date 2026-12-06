import Foundation
import Dati
import Motore

// La quarta condotta del giocatore al banco (incarico 35): l'INGENUA, cioè chi gioca come ha giocato il tester
// degli incarichi 32 e 34 quando cercava il quartier generale avversario (`scripts/tester.py`,
// `presa_del_quartier_generale` e `marcia_verso`). Le altre tre restano com'erano, perché le misure si
// confrontino. È la condotta di chi non conosce il gioco: non guarda il proprio quartier generale, non aggira,
// non tende agguati, non divide e non riunisce, non riordina.

extension MisuraFrequenzaBattaglie {

    /// La distanza con cui l'ingenua misura quanto manca alla meta: le righe contano il doppio delle colonne,
    /// come nel tester (`marcia_verso`). Chi marcia così chiude prima la distanza fra le due patrie e soltanto
    /// alla fine si sposta di lato: è il «dritto» di chi non studia la mappa.
    static func distanzaIngenua(_ da: Cella, _ meta: Cella) -> Int {
        abs(da.riga - meta.riga) * 2 + abs(da.colonna - meta.colonna)
    }

    /// Il prossimo gruppo in attesa, nell'ordine di lettura, e il suo ordine. Tre regole, quelle dell'incarico.
    ///
    /// MARCIA DRITTA VERSO IL QUARTIER GENERALE AVVERSARIO: ogni gruppo armato va nella casella vicina che più
    /// lo avvicina (`distanzaIngenua`), a parità in quella che costa meno giornate e poi nella prima in ordine
    /// di lettura; se nessuna lo avvicina resta dov'è. Arrivato accanto, vi entra.
    ///
    /// SI FERMA QUANDO LE PROVVISTE FINISCONO: chi è senza provviste o deve una sosta non marcia e ordina la
    /// sosta con raccolta (01 §5.2.2.4, §5.6.5), finché il rifornimento non riprende.
    ///
    /// COMBATTE SOLTANTO QUANDO LO RAGGIUNGE O QUANDO VIENE RAGGIUNTA: non entra mai in una casella dove vede
    /// una formazione ARMATA avversaria, salvo che sia il quartier generale avversario. Ciò che non vede non lo
    /// ferma: può cadere in un agguato, e allora combatte perché è stata raggiunta.
    ///
    /// Un giorno su quattro, a sorte col seme della partita, un gruppo che avanzerebbe resta: senza, le partite
    /// di una stessa forza iniziale sarebbero tutte uguali (è lo stesso accorgimento della condotta mirata). La
    /// ricognizione esplora, le formazioni non armate presidiano: è ciò che il pannello offre al tester.
    func condottaIngenua(stato: StatoCampagna, vista: VistaCampagna,
                         generatore: inout Generatore) -> ComandoCampagna? {
        guard let gruppo = vista.prossimoGruppoInAttesa(dopo: nil) else { return nil }
        func valido(_ c: ComandoCampagna) -> Bool { motore.valida(c, parte: .giocatore, stato: stato).eValido }
        var candidati: [ComandoCampagna?] = []
        if gruppo.categoria.eRicognizione {
            candidati.append(.esplorazione(gruppo: gruppo.id))
        } else if gruppo.categoria.eArmata {
            if gruppo.deveRifornirsi || gruppo.turniSenzaProvviste > 0 {
                candidati.append(.sostaConRaccolta(gruppo: gruppo.id))
            } else if generatore.prossimo() % 4 != 0 {
                candidati.append(marciaIngenua(di: gruppo, stato: stato, vista: vista))
            }
        }
        candidati += [.presidio(gruppo: gruppo.id), .sostaConRaccolta(gruppo: gruppo.id)]
        return candidati.compactMap { $0 }.first(where: valido)
    }

    /// La marcia dell'ingenua verso il quartier generale avversario, o nulla se nessuna casella vicina la
    /// avvicina. Decide su ciò che il giocatore vede (`VistaCampagna.vociDiCasella`): una formazione armata
    /// avversaria è un ostacolo soltanto dove la sua conoscenza la conferma.
    func marciaIngenua(di gruppo: Gruppo, stato: StatoCampagna, vista: VistaCampagna) -> ComandoCampagna? {
        let meta = stato.mappa.quartierGenerale(di: .avversario)
        guard gruppo.posizione != meta else { return nil }
        func vedeUnArmata(_ casella: Cella) -> Bool {
            vista.vociDiCasella(casella).contains {
                if case .occupanteAvversario(.gruppoArmato) = $0 { return true }
                return false
            }
        }
        let adesso = Self.distanzaIngenua(gruppo.posizione, meta)
        var migliore: (comando: ComandoCampagna, distanza: Int, giornate: Int)?
        for casella in vista.destinazioniValide(per: gruppo.id) {
            guard casella == meta || !vedeUnArmata(casella),
                  let comando = vista.comandoDiMarcia(per: gruppo.id, a: casella) else { continue }
            let distanza = Self.distanzaIngenua(casella, meta)
            let giornate = vista.costoInGiorni(da: gruppo.posizione, a: casella)
            guard distanza < adesso else { continue }
            if let m = migliore, (m.distanza, m.giornate) <= (distanza, giornate) { continue }
            migliore = (comando, distanza, giornate)
        }
        return migliore?.comando
    }
}
