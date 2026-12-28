import Foundation
import Dati
import Motore

/// LA CAMPAGNA DELL'ANNO GIOCATA DA UN PROFILO, nella modalità a sciami (incarico 36). Non contiene regole:
/// ogni esito viene dal Motore, l'avversario muove con la condotta del gioco (`CondottaAvversaria`) e le
/// battaglie si combattono con lo scontro che il gioco apre da una campagna — lo stesso formato, la stessa
/// caratteristica e lo stesso ufficiale avversario (`modello`). Ciò che aggiunge è il GIOCATORE: gli ordini
/// che una persona con quel profilo darebbe, un gruppo alla volta, nell'ordine in cui il gioco glieli
/// presenta, compresi quelli che dimentica e le giornate che chiude col comando.
///
/// Decide soltanto su ciò che il giocatore sa: la vista della campagna (`VistaCampagna`), che tace ciò che
/// non osserva, e ciò che il gioco gli dichiara sempre — il proprio quartier generale occupato (01 §5.18.3.3).
struct CampagnaASciami: Sendable {
    let motore: MotoreCampagna
    let valoriCampagna: ValoriCampagna
    let modello: PonteCampagnaBattaglia.Modello
    let sonda: SondaInvariantiCampagna
    let condottaAvversaria = CondottaAvversaria()

    init(motore: MotoreCampagna, valoriCampagna: ValoriCampagna, modello: PonteCampagnaBattaglia.Modello) {
        self.motore = motore
        self.valoriCampagna = valoriCampagna
        self.modello = modello
        sonda = SondaInvariantiCampagna(taglie: motore.valori.assetti.taglie)
    }

    /// I tetti con cui si combatte una battaglia: gli stessi del banco di campagna.
    static let tettoGiri = 400
    static let tettoPassi = 40_000
    static let tettoPassiPerGiornata = 400
    static let tettoPassiAvversario = 2000

    struct Giocata {
        var stato: StatoCampagna
        var campagna: CampagnaDellaCorsa
        var violazioni: Set<String>
        /// La traccia della campagna, una riga per ordine e per fatto, quando è stata chiesta: serve a
        /// leggere una partita com'è andata, giornata per giornata.
        var traccia: [String] = []
    }

    /// Un gruppo in una riga di traccia: la parte, il nome, la casella, gli atomi.
    static func descritto(_ g: Gruppo) -> String {
        [g.parte.rawValue.prefix(1) + String(g.id.numero), g.nome, String(g.posizione.riga) + Self.virgola + String(g.posizione.colonna),
         String(atomi(g.composizione))].joined(separator: Self.barra)
    }
    static let virgola = ","
    static let barra = "/"

    /// Un comando in una riga di traccia.
    static func descritto(_ comando: ComandoCampagna, _ stato: StatoCampagna) -> String {
        let chi = stato.gruppi[comando.gruppo].map(descritto) ?? String(comando.gruppo.numero)
        switch comando {
        case .marcia(_, let a, let giorni):
            return ["marcia", chi, String(a.riga) + virgola + String(a.colonna), String(giorni)].joined(separator: ":")
        case .presidio: return ["presidio", chi].joined(separator: ":")
        case .revocaMarcia: return ["revoca", chi].joined(separator: ":")
        case .divisione: return ["divisione", chi].joined(separator: ":")
        case .riunione(_, let con):
            return ["riunione", chi, stato.gruppi[con].map(descritto) ?? String(con.numero)].joined(separator: ":")
        case .sostaConRaccolta: return ["sosta", chi].joined(separator: ":")
        case .esplorazione: return ["esplora", chi].joined(separator: ":")
        case .imboscata: return ["imboscata", chi].joined(separator: ":")
        case .sabotaggio: return ["sabotaggio", chi].joined(separator: ":")
        case .studioApprofondito: return ["studio", chi].joined(separator: ":")
        case .riordino: return ["riordino", chi].joined(separator: ":")
        }
    }

    static func atomi(_ reparti: [Reparto]) -> Int { reparti.reduce(0) { $0 + $1.atomi } }

    // MARK: - La variante dell'apertura

    /// L'apertura com'era fino alla build 35 (`Variante.aperturaInOrdineDElenco`): le formazioni avversarie
    /// nelle stesse caselle, ma prese nell'ordine dell'elenco anziché con la formazione armata più numerosa
    /// per prima. È lo scenario che il gioco dava prima della correzione di S32a, ricostruito qui.
    static func aperturaInOrdineDElenco(_ scenario: ScenarioCampagna) -> ScenarioCampagna {
        let gruppi = scenario.gruppiAvversario
        var prima: Int?
        for indice in gruppi.indices where gruppi[indice].categoria == FormazioneArmata.categoria {
            let atomi = gruppi[indice].composizione.reduce(0) { $0 + $1.atomi }
            if prima.map({ atomi > gruppi[$0].composizione.reduce(0) { $0 + $1.atomi } }) ?? true { prima = indice }
        }
        guard let prima else { return scenario }
        // Le caselle nell'ordine in cui il ponte le ha date: la prima alla più numerosa, le altre in elenco.
        var caselle = [gruppi[prima].casella]
        for indice in gruppi.indices where indice != prima { caselle.append(gruppi[indice].casella) }
        let rimessi = gruppi.enumerated().map { indice, gruppo in
            ScenarioCampagna.GruppoIniziale(riga: caselle[indice].riga, colonna: caselle[indice].colonna,
                                            composizione: gruppo.composizione, categoria: gruppo.categoria,
                                            competenza: gruppo.competenza, carico: gruppo.carico,
                                            sogliaProtezione: gruppo.sogliaProtezione, nome: gruppo.nome)
        }
        return ScenarioCampagna(mappa: scenario.mappa, gruppiGiocatore: scenario.gruppiGiocatore,
                                gruppiAvversario: rimessi, forzeNemiche: scenario.forzeNemiche,
                                struttureDiRifornimento: scenario.struttureDiRifornimento,
                                calendario: scenario.calendario, nomiRiservati: scenario.nomiRiservati,
                                arrivi: scenario.arrivi, regole: scenario.regole, fortezze: scenario.fortezze,
                                arriviAvversari: scenario.arriviAvversari)
    }

    enum FormazioneArmata { static let categoria = "armato" }

    // MARK: - La partita

    /// Gioca la campagna fino alla sua conclusione, o finché si ferma.
    func gioca(scenario: ScenarioCampagna, profilo: Profilo, sorte: Sorte, anno: Int,
               limiteGiornate: Int, conTraccia: Bool = false) throws -> Giocata {
        var stato = try FabbricaCampagna.crea(scenario: scenario, valori: valoriCampagna,
                                              archetipiNoti: Set(motore.valori.archetipi.keys))
        var traccia: [String] = []
        func annota(_ parti: String...) {
            if conTraccia { traccia.append(([String(stato.giorno)] + parti).joined(separator: "|")) }
        }
        if conTraccia {
            traccia.append((["apertura", scenario.mappa] + stato.gruppiOrdinati.map(Self.descritto)).joined(separator: "|"))
        }
        let mio = stato.mappa.quartierGenerale(di: .giocatore), suo = stato.mappa.quartierGenerale(di: .avversario)
        var misure: [String: Int] = [:]
        func conta(_ chiave: String, _ quanto: Int = 1) { if quanto != 0 { misure[chiave, default: 0] += quanto } }
        if stato.occupante(di: suo, parte: .avversario)?.categoria.eArmata != true { conta(MisureDellaCampagna.aperturaScoperta) }
        if stato.occupante(di: mio, parte: .giocatore)?.categoria.eArmata != true { conta(MisureDellaCampagna.aperturaScopertaPropria) }

        let giornoIniziale = stato.giorno
        let atomiPartiti = stato.gruppi(di: .giocatore).filter { $0.categoria.eArmata }
            .reduce(0) { $0 + Self.atomi($1.composizione) }
        var battaglie: [BattagliaDellaCorsa] = []
        var caselleCombattute = Set<Cella>()
        var violazioni = Set<String>()
        var precedente = stato
        var cercate: [String: MisuraFrequenzaBattaglie.Cercata] = [:]
        var motivoFerma: String?
        var giornoDelControllo = stato.giorno, passiNelGiorno = 0
        var dimenticati = Set<IdGruppo>(), giornoDeiDimenticati = Int.min
        // A specchio la parte del giocatore ha la memoria che il Motore tiene per l'avversario (incarico 37).
        var ricordiASpecchio: [RicordoDiFormazione] = []
        var giornoDeiRicordi = stato.giorno
        var giornoDelRichiamoImpedito = Int.min
        var giornoDelleMarce = Int.min

        /// La sonda degli invarianti, dopo ogni cambiamento dello stato.
        func sorveglia() {
            if profilo.campagna.condotta == .specchio, stato.giorno != giornoDeiRicordi {
                ricordiASpecchio = ricordiDellaParteDelGiocatore(ricordiASpecchio, stato: stato, giorno: stato.giorno - 1)
                giornoDeiRicordi = stato.giorno
            }
            let chiuse = stato.giorno - precedente.giorno + (stato.conclusione != nil && precedente.conclusione == nil ? 1 : 0)
            let viste = sonda.controlla(stato: stato)
                + sonda.controllaConteggioDellOccupazione(prima: precedente, dopo: stato, giornateChiuse: chiuse)
            precedente = stato
            violazioni.formUnion(viste.map(SondaInvariantiCampagna.codice(di:)))
        }

        /// Ciò che si misura a ogni passo, dagli eventi che il Motore ne ha dato.
        func osserva(_ eventi: [EventoCampagna]) {
            for battaglia in stato.battaglieInSospeso where cercate[battaglia.identificatore] == nil {
                cercate[battaglia.identificatore] = MisuraFrequenzaBattaglie.cercata(battaglia, eventi: eventi)
            }
            var chiusa = false
            for evento in eventi {
                switch evento {
                case .giornataChiusa: chiusa = true
                case .quartierGeneraleOccupato(_, let occupante, _):
                    conta(occupante == .giocatore ? MisureDellaCampagna.occupazioniDelQuartierGeneraleAvversario
                                                  : MisureDellaCampagna.occupazioniDelProprioQuartierGenerale)
                case .occupazioneInterrotta(_, let occupante):
                    if occupante == .avversario { conta(MisureDellaCampagna.occupazioniRespinte) }
                case .superstitiRientrati(_, _, let parte, _, let atomi):
                    if parte == .giocatore {
                        conta(MisureDellaCampagna.gruppiRientrati)
                        conta(MisureDellaCampagna.atomiRientrati, atomi)
                    }
                default: break
                }
            }
            guard chiusa else { return }
            let mie = stato.gruppi(di: .giocatore).filter { $0.categoria.eArmata }
            let sue = stato.gruppi(di: .avversario).filter { $0.categoria.eArmata }
            conta(MisureDellaCampagna.giornateSenzaProvviste,
                  mie.filter { $0.turniSenzaProvviste > 0 || $0.sostaDovuta > 0 }.count)
            if stato.battaglieInSospeso.isEmpty, mie.contains(where: { mio in
                sue.contains { stato.griglia.distanza(mio.posizione, $0.posizione) <= 1 } }) {
                conta(MisureDellaCampagna.giornateFronteAFronte)
            }
            if mie.contains(where: { stato.griglia.distanza($0.posizione, suo) == 1 }),
               !mie.contains(where: { $0.posizione == suo }) {
                conta(MisureDellaCampagna.giornateAccantoAlQuartierGeneraleAvversario)
                if misure[MisureDellaCampagna.primaGiornataAccantoAlQuartierGeneraleAvversario] == nil {
                    misure[MisureDellaCampagna.primaGiornataAccantoAlQuartierGeneraleAvversario] = max(1, stato.giorno - 1)
                }
            }
            if !mie.contains(where: { $0.posizione == mio }) { conta(MisureDellaCampagna.giornateColQuartierGeneraleScoperto) }
        }

        partita: while true {
            if stato.giorno != giornoDelControllo { giornoDelControllo = stato.giorno; passiNelGiorno = 0 }
            passiNelGiorno += 1
            if passiNelGiorno > Self.tettoPassiPerGiornata {
                motivoFerma = ["passi_oltre_il_tetto", String(stato.giorno)].joined(separator: ":"); break
            }
            // Le battaglie in sospeso si combattono per prime: la campagna è bloccata (01 §6.4).
            if let battaglia = stato.battaglieInSospeso.first {
                let prima = stato
                let combattuta = combatti(battaglia, stato: stato, profilo: profilo)
                var riga = combattuta.riga
                riga.giorno = battaglia.giorno - giornoIniziale + 1
                switch cercate[battaglia.identificatore] ?? MisuraFrequenzaBattaglie.cercata(battaglia, eventi: []) {
                case .dalGiocatore: riga.cercata = Parte.giocatore.rawValue
                case .dallAvversario: riga.cercata = Parte.avversario.rawValue
                case .daEntrambi: riga.cercata = Self.cercataDaEntrambi
                }
                riga.sulQuartierGeneraleDi = prima.mappa.quartierGeneraleSu(battaglia.casella)?.rawValue
                battaglie.append(riga)
                caselleCombattute.insert(battaglia.casella)
                annota("battaglia", String(battaglia.casella.riga) + Self.virgola + String(battaglia.casella.colonna),
                       riga.cercata, String(riga.forzeGiocatore), String(riga.forzeAvversario),
                       riga.sconfitto ?? Self.ferma, String(riga.perditeGiocatore), String(riga.perditeAvversario), String(riga.giri))
                guard let esito = combattuta.esito else {
                    motivoFerma = ["battaglia_non_conclusa", String(battaglia.giorno)].joined(separator: ":"); break
                }
                let eventi = motore.applicaEsitoInCampagna(esito, in: &stato)
                sorveglia()
                osserva(eventi)
                continue
            }
            if stato.conclusione != nil { break }
            if stato.giorno - giornoIniziale >= limiteGiornate {
                motivoFerma = ["oltre_il_calendario", String(stato.giorno)].joined(separator: ":"); break
            }

            // LA RITIRATA: chi ha perduto troppo richiama l'esercito, se il gioco glielo lascia fare (01 §5.18.2).
            if let quota = profilo.campagna.ritirata, atomiPartiti > 0, !stato.gruppiInAttesa(di: .giocatore).isEmpty {
                let restano = stato.gruppi(di: .giocatore).filter { $0.categoria.eArmata }
                    .reduce(0) { $0 + Self.atomi($1.composizione) }
                if restano * 1000 < atomiPartiti * quota {
                    if motore.impedimentoDelRichiamo(stato) == nil {
                        annota("richiamo")
                        let eventi = motore.richiama(&stato)
                        sorveglia()
                        osserva(eventi)
                        continue
                    } else if giornoDelRichiamoImpedito != stato.giorno {
                        giornoDelRichiamoImpedito = stato.giorno
                        conta(MisureDellaCampagna.richiamiImpediti)
                    }
                }
            }

            // LA RIUNIONE: chi vuole pochi gruppi da muovere riunisce i due gruppi armati vicini più piccoli,
            // finché ne ha più di quanti ne vuole. Non è un'azione e non spende la giornata (01 §5.6.0.3).
            if let volute = profilo.campagna.armate, profilo.campagna.giornateDiOrdini.map({ stato.giorno - giornoIniziale + 1 <= $0 }) ?? true {
                var riunito = false
                let armate = stato.gruppi(di: .giocatore).filter { $0.categoria.eArmata }
                if armate.count > volute {
                    var migliore: (a: IdGruppo, b: IdGruppo, atomi: Int)?
                    for a in armate {
                        for b in armate where a.id < b.id && stato.griglia.adiacenti(a.posizione, b.posizione) {
                            let comando = ComandoCampagna.riunione(gruppo: a.id, con: b.id)
                            guard motore.valida(comando, parte: .giocatore, stato: stato).eValido else { continue }
                            let atomi = Self.atomi(a.composizione) + Self.atomi(b.composizione)
                            if migliore.map({ atomi < $0.atomi }) ?? true { migliore = (a.id, b.id, atomi) }
                        }
                    }
                    if let migliore {
                        annota(Self.descritto(.riunione(gruppo: migliore.a, con: migliore.b), stato))
                        let applicato = motore.applica(.riunione(gruppo: migliore.a, con: migliore.b), parte: .giocatore, stato: stato)
                        stato = applicato.0
                        sorveglia()
                        osserva(applicato.1)
                        conta(MisureDellaCampagna.riunioni)
                        riunito = true
                    }
                }
                if riunito { continue }
            }

            // CHI TORNA A RIPRENDERE IL PROPRIO QUARTIER GENERALE e sta marciando altrove revoca la marcia: perde
            // le giornate spese e la giornata di oggi (01 §5.6.3.3), e da domani torna.
            if profilo.campagna.riprende, profilo.campagna.condotta != .specchio,
               stato.quartierGeneraleOccupato(su: mio, da: .avversario),
               !sorte.accade(profilo.errori.occupazioneNonSentita, .occupazioneNonSentita, anno, stato.giorno),
               let chi = chiTorna(stato), chi.inMarcia, chi.marcia?.destinazione != mio,
               motore.valida(.revocaMarcia(gruppo: chi.id), parte: .giocatore, stato: stato).eValido {
                annota(Self.descritto(.revocaMarcia(gruppo: chi.id), stato))
                let applicato = motore.applica(.revocaMarcia(gruppo: chi.id), parte: .giocatore, stato: stato)
                stato = applicato.0
                sorveglia()
                osserva(applicato.1)
                conta(MisureDellaCampagna.marceRevocate)
                continue
            }

            // GLI ORDINI DEL GIOCATORE: un gruppo alla volta, nell'ordine di lettura. Chi ascolta può non
            // ritrovare un gruppo; e chi dà ordini soltanto nelle prime giornate chiude le altre col comando.
            if giornoDeiDimenticati != stato.giorno {
                giornoDeiDimenticati = stato.giorno
                dimenticati = []
                for gruppo in stato.gruppiInAttesa(di: .giocatore)
                where sorte.accade(profilo.errori.gruppoDimenticato, .gruppoDimenticato, anno, stato.giorno, gruppo.id.numero) {
                    dimenticati.insert(gruppo.id)
                }
            }
            let soloColComando = profilo.campagna.giornateDiOrdini.map { stato.giorno - giornoIniziale + 1 > $0 } ?? false
            let inAttesa = stato.gruppiInAttesa(di: .giocatore)
            let daOrdinare = soloColComando ? [] : inAttesa.filter { !dimenticati.contains($0.id) }
            var haOrdinato = false
            if let gruppo = daOrdinare.first {
                let vista = VistaCampagna(motore: motore, stato: stato, parte: .giocatore)
                var scelta = ordine(per: gruppo, stato: stato, vista: vista, profilo: profilo, sorte: sorte,
                                    anno: anno, primaGiornata: stato.giorno == giornoIniziale)
                if profilo.campagna.condotta == .specchio {
                    // A specchio decide la condotta dell'avversario, per il gruppo che essa sceglie; se il
                    // Motore respinge la proposta il gruppo resta, com'è per l'avversario.
                    // Ciò che osserva mentre decide lo ricorda, come l'avversario prima che le marce avanzino.
                    ricordiASpecchio = ricordiDellaParteDelGiocatore(ricordiASpecchio, stato: stato, giorno: stato.giorno,
                                                                     soloNota: true)
                    let proposto = condottaAvversaria.prossimoComando(vista: vistaASpecchio(stato: stato, ricordi: ricordiASpecchio))
                    if let proposto, motore.valida(proposto, parte: .giocatore, stato: stato).eValido {
                        scelta = Scelta(comando: proposto)
                    } else if let proposto, let restare = motore.ordineDiRestare(per: proposto.gruppo, parte: .giocatore, stato: stato) {
                        scelta = Scelta(comando: restare)
                    }
                }
                guard motore.valida(scelta.comando, parte: .giocatore, stato: stato).eValido else {
                    motivoFerma = ["comando_respinto", String(stato.giorno)].joined(separator: ":"); break partita
                }
                if scelta.sbagliata { conta(MisureDellaCampagna.marceSbagliate) }
                if case .marcia = scelta.comando, giornoDelleMarce != stato.giorno {
                    giornoDelleMarce = stato.giorno
                    conta(MisureDellaCampagna.giornateConMarce)
                }
                conta(MisureDellaCampagna.ordini)
                annota(Self.descritto(scelta.comando, stato))
                let applicato = motore.applica(scelta.comando, parte: .giocatore, stato: stato)
                stato = applicato.0
                sorveglia()
                osserva(applicato.1)
                haOrdinato = true
            } else if !inAttesa.isEmpty {
                // Restano soltanto i gruppi che il giocatore non ordina: chiude la giornata col comando, che
                // dà loro l'ordine di restare (01 §5.6.0.6).
                conta(MisureDellaCampagna.giornateChiuseColComando)
                annota("chiude_col_comando", String(inAttesa.count))
                if !soloColComando { conta(MisureDellaCampagna.gruppiDimenticati, inAttesa.count) }
                let chiusura = motore.concludiLaGiornataDelGiocatore(&stato)
                sorveglia()
                osserva(chiusura.eventi)
                haOrdinato = true
            }

            // Il turno dell'avversario, quando il giocatore ha concluso (01 §5.6.11): la condotta del gioco,
            // convalidata come nella Sessione.
            var passiAvversario = 0
            while stato.gruppiInAttesa(di: .giocatore).isEmpty, stato.battaglieInSospeso.isEmpty,
                  stato.conclusione == nil, !stato.gruppiInAttesa(di: .avversario).isEmpty {
                passiAvversario += 1
                if passiAvversario > Self.tettoPassiAvversario {
                    motivoFerma = ["avversario_oltre_il_tetto", String(stato.giorno)].joined(separator: ":"); break partita
                }
                guard let proposto = condottaAvversaria.prossimoComando(vista: motore.vistaAvversario(stato: stato))
                else { break }
                var comando = proposto
                if !motore.valida(proposto, parte: .avversario, stato: stato).eValido {
                    conta(MisureDellaCampagna.proposteAvversarieRespinte)
                    guard let restare = motore.ordineDiRestare(per: proposto.gruppo, parte: .avversario, stato: stato) else {
                        motivoFerma = ["avversario_senza_ordine", String(stato.giorno)].joined(separator: ":"); break partita
                    }
                    comando = restare
                }
                annota(Self.descritto(comando, stato))
                let applicato = motore.applica(comando, parte: .avversario, stato: stato)
                stato = applicato.0
                sorveglia()
                osserva(applicato.1)
            }
            // Nessuno attende e la giornata non si è chiusa: la chiude il comando del giocatore.
            if !haOrdinato, stato.gruppiInAttesa(di: .giocatore).isEmpty, stato.gruppiInAttesa(di: .avversario).isEmpty,
               stato.battaglieInSospeso.isEmpty, stato.conclusione == nil {
                let chiusura = motore.concludiLaGiornataDelGiocatore(&stato)
                sorveglia()
                osserva(chiusura.eventi)
            }
        }

        var conclusione = Self.ferma, vincitore: String?
        if let conclusa = stato.conclusione, motivoFerma == nil {
            conclusione = conclusa.modo.rawValue
            vincitore = conclusa.vincitore?.rawValue
            // La presa di un quartier generale su cui non si è mai combattuto.
            if conclusa.modo == .presa, let chi = conclusa.vincitore,
               !caselleCombattute.contains(stato.mappa.quartierGenerale(di: chi.avversaria)) {
                conta(chi == .giocatore ? MisureDellaCampagna.presaSenzaBattaglia : MisureDellaCampagna.presaSubitaSenzaBattaglia)
            }
        }
        let campagna = CampagnaDellaCorsa(conclusione: conclusione, vincitore: vincitore,
                                          giornate: stato.conclusione?.giorno ?? (stato.giorno - giornoIniziale),
                                          battaglie: battaglie, misure: misure, motivoFerma: motivoFerma)
        if conTraccia {
            traccia.append((["conclusione", conclusione, vincitore ?? Self.ferma, String(campagna.giornate)]
                            + stato.gruppiOrdinati.map(Self.descritto)).joined(separator: "|"))
        }
        return Giocata(stato: stato, campagna: campagna, violazioni: violazioni, traccia: traccia)
    }

    static let ferma = "ferma"
    static let cercataDaEntrambi = "entrambi"

    // MARK: - Gli ordini di un gruppo

    struct Scelta {
        var comando: ComandoCampagna
        /// Vero se la marcia è finita in una casella che non era quella voluta.
        var sbagliata = false
    }

    /// L'ordine che il profilo dà a quel gruppo, adesso. Restituisce sempre un comando valido: l'ultimo
    /// riparo è restare, che un gruppo in attesa può sempre fare (invariante della giocabilità).
    func ordine(per gruppo: Gruppo, stato: StatoCampagna, vista: VistaCampagna, profilo: Profilo, sorte: Sorte,
                anno: Int, primaGiornata: Bool) -> Scelta {
        func valido(_ c: ComandoCampagna) -> Bool { motore.valida(c, parte: .giocatore, stato: stato).eValido }
        let restare: [ComandoCampagna] = [.presidio(gruppo: gruppo.id), .sostaConRaccolta(gruppo: gruppo.id)]
        func primo(_ candidati: [ComandoCampagna?]) -> Scelta {
            Scelta(comando: (candidati.compactMap { $0 } + restare).first(where: valido) ?? .presidio(gruppo: gruppo.id))
        }
        // Chi deve rifornirsi non ha altro ordine (01 §5.2.2.4).
        if gruppo.deveRifornirsi { return primo([.sostaConRaccolta(gruppo: gruppo.id)]) }
        if !gruppo.categoria.eArmata, profilo.campagna.condotta != .specchio,
           let scelta = faStrada(gruppo, stato: stato, vista: vista, profilo: profilo) {
            return scelta
        }
        if gruppo.categoria.eRicognizione {
            return primo([profilo.campagna.esplora ? .esplorazione(gruppo: gruppo.id) : nil])
        }
        guard gruppo.categoria.eArmata, profilo.campagna.condotta != .specchio else { return primo([]) }

        let c = profilo.campagna
        let mio = stato.mappa.quartierGenerale(di: .giocatore), suo = stato.mappa.quartierGenerale(di: .avversario)
        let armate = stato.gruppi(di: .giocatore).filter { $0.categoria.eArmata }
        let giorno = stato.giorno

        /// Le caselle in cui il giocatore vede una formazione armata avversaria. Chi ascolta può non
        /// averne sentita una.
        func vedeUnArmata(_ casella: Cella) -> Bool {
            guard !sorte.accade(profilo.errori.avversarioNonVisto, .avversarioNonVisto, anno, giorno,
                                casella.riga * 100 + casella.colonna) else { return false }
            return vista.vociDiCasella(casella).contains {
                if case .occupanteAvversario(.gruppoArmato) = $0 { return true }
                return false
            }
        }
        /// Vicino a sé vede una formazione armata: chi resta, se il profilo lo vuole, si apposta.
        var armataAccanto: Bool {
            stato.griglia.vicini(di: gruppo.posizione).contains(where: vedeUnArmata)
        }
        func resta() -> Scelta {
            primo([c.imbosca && armataAccanto ? .imboscata(gruppo: gruppo.id) : nil])
        }

        /// La marcia verso una meta per la via più breve in giornate, girando attorno alle caselle da
        /// evitare, in cui non entra mai (la meta è sempre ammessa, salvo che sia vietata). Si marcia
        /// soltanto se la casella scelta lascia meno giornate di quante ne restano da qui: chi non può
        /// avvicinarsi resta. Chi ascolta può finire in un'altra delle caselle raggiungibili.
        func marcia(verso meta: Cella, evitando: Set<Cella> = [], metaVietata: Bool = false) -> Scelta? {
            let ostacoli = evitando.subtracting([meta, gruppo.posizione])
            let giornate = MotoreCampagna.giornate(
                verso: meta, volumeColonna: motore.volume(di: gruppo), mappa: stato.mappa,
                marcia: motore.marcia(per: stato), evitando: ostacoli)
            guard let adesso = giornate[gruppo.posizione] else { return nil }
            var migliore: (comando: ComandoCampagna, giornate: Int)?
            let destinazioni = vista.destinazioniValide(per: gruppo.id)
            for casella in destinazioni {
                guard !ostacoli.contains(casella), !(metaVietata && casella == meta),
                      let resto = giornate[casella], resto < adesso,
                      let comando = vista.comandoDiMarcia(per: gruppo.id, a: casella) else { continue }
                let totale = vista.costoInGiorni(da: gruppo.posizione, a: casella) + resto
                if migliore.map({ totale < $0.giornate }) ?? true { migliore = (comando, totale) }
            }
            guard let scelta = migliore else { return nil }
            if sorte.accade(profilo.errori.casellaSbagliata, .casellaSbagliata, anno, giorno, gruppo.id.numero),
               destinazioni.count > 1 {
                let altra = destinazioni[sorte.indice(destinazioni.count, .casellaScelta, anno, giorno, gruppo.id.numero)]
                if let comando = vista.comandoDiMarcia(per: gruppo.id, a: altra), valido(comando), comando != scelta.comando {
                    return Scelta(comando: comando, sbagliata: true)
                }
            }
            return Scelta(comando: scelta.comando)
        }

        // IL RIORDINO, il primo giorno: il gruppo armato più numerosa si organizza in sciami più grandi.
        let piuNumerosa = armate.max { (Self.atomi($0.composizione), -$0.id.numero) < (Self.atomi($1.composizione), -$1.id.numero) }
        if c.riordina, primaGiornata, gruppo.id == piuNumerosa?.id, vista.puoRiordinare(per: gruppo.id) {
            let reparti = vista.repartiDaRiordinare(per: gruppo.id)
            let inGrande: [[Int]] = reparti.map { reparto in
                var scelte: [Int: Int] = [:]
                for taglia in reparto.taglieDaScegliere {
                    let quanti = vista.massimo(di: taglia, scelte: scelte, per: reparto.reparto)
                    if quanti > 0 { scelte[taglia] = quanti }
                }
                return vista.ripartizione(scelte: scelte, di: reparto.reparto)
            }
            if let comando = vista.comandoDiRiordino(per: gruppo.id, ripartizioni: inGrande) { return Scelta(comando: comando) }
        }

        // IL PROPRIO QUARTIER GENERALE OCCUPATO: chi lo riprende manda il gruppo che arriva prima.
        if c.riprende, gruppo.posizione != mio, stato.quartierGeneraleOccupato(su: mio, da: .avversario),
           !sorte.accade(profilo.errori.occupazioneNonSentita, .occupazioneNonSentita, anno, giorno),
           chiTorna(stato)?.id == gruppo.id, let scelta = marcia(verso: mio) {
            return scelta
        }

        // LA GUARDIA: le formazioni armate più piccole restano sul proprio quartier generale, se ne resta
        // almeno un'altra per andare avanti. Finché il quartier generale è occupato da chi deve ancora
        // partire, la guardia che gli sbarra la strada gli fa posto.
        let guardie = leGuardie(stato, profilo)
        if guardie.contains(gruppo.id) {
            if gruppo.posizione == mio { return resta() }
            // Sul quartier generale c'è ancora un gruppo che deve partire: la guardia aspetta che esca, e se
            // gli sbarra la strada si scosta. Vi entra quando è libero.
            if let sopra = stato.occupante(di: mio, parte: .giocatore), sopra.categoria.eArmata, !guardie.contains(sopra.id) {
                return faStrada(gruppo, stato: stato, vista: vista, profilo: profilo) ?? resta()
            }
            return marcia(verso: mio) ?? resta()
        }

        switch c.condotta {
        case .difende:
            // Attorno al proprio quartier generale: chi è lontano rientra, chi è accanto aspetta.
            if stato.griglia.distanza(gruppo.posizione, mio) > 1, let scelta = marcia(verso: mio, metaVietata: true) {
                return scelta
            }
            return resta()
        case .specchio:
            return resta()
        case .dritta, .aggira:
            if gruppo.posizione == suo { return resta() }
            let accanto = stato.griglia.distanza(gruppo.posizione, suo) == 1
            if accanto, !c.entra { return resta() }
            if sorte.accade(c.esitazione, .esitazione, anno, giorno, gruppo.id.numero) { return resta() }
            // Ciò attorno a cui gira: chi aggira, ogni formazione che vede; chi evita, le sole armate; chi
            // marcia dritto e non evita entra dove vuole, e combatte chi trova.
            var ostacoli = Set<Cella>()
            if c.condotta == .aggira {
                ostacoli = Set(vista.caselleFormazioniAvversarieNote)
            } else if c.evita {
                ostacoli = Set(stato.griglia.tutteLeCaselle.filter(vedeUnArmata))
            }
            return marcia(verso: suo, evitando: ostacoli, metaVietata: !c.entra) ?? resta()
        }
    }

    /// LE GUARDIE: i gruppi armati che il profilo tiene sul proprio quartier generale — i più piccoli, a parità
    /// quelli di identificatore minore. Chi difende ne tiene almeno una; gli altri ne tengono quante il
    /// profilo dice, purché resti almeno un gruppo armato per andare avanti.
    func leGuardie(_ stato: StatoCampagna, _ profilo: Profilo) -> Set<IdGruppo> {
        let armate = stato.gruppi(di: .giocatore).filter { $0.categoria.eArmata }
        let perGrandezza = armate.sorted { (Self.atomi($0.composizione), $0.id.numero) < (Self.atomi($1.composizione), $1.id.numero) }
        let quante = profilo.campagna.condotta == .difende ? max(profilo.campagna.guardie, 1)
                                                           : min(profilo.campagna.guardie, max(0, armate.count - 1))
        return Set(perGrandezza.prefix(quante).map(\.id))
    }

    /// CHI NON COMBATTE FA STRADA. Una formazione di ricognizione o non armata che sta nella casella per cui
    /// un proprio gruppo armato vicino deve passare — la casella che più lo avvicina al quartier generale
    /// avversario — si sposta di lato o indietro, e il gruppo armato passa il giorno dopo. È ciò che fa una
    /// persona quando il gioco le dice che la casella è occupata da un suo gruppo. Nullo se non intralcia.
    func faStrada(_ gruppo: Gruppo, stato: StatoCampagna, vista: VistaCampagna, profilo: Profilo) -> Scelta? {
        guard profilo.campagna.condotta != .difende else { return nil }
        let suo = stato.mappa.quartierGenerale(di: .avversario)
        let guardie = leGuardie(stato, profilo)
        for armata in stato.gruppi(di: .giocatore)
        where armata.categoria.eArmata && !armata.inMarcia && armata.posizione != suo && armata.id != gruppo.id
            && !guardie.contains(armata.id) && stato.griglia.adiacenti(armata.posizione, gruppo.posizione) {
            let giornate = MotoreCampagna.giornate(verso: suo, volumeColonna: motore.volume(di: armata),
                                                   mappa: stato.mappa, marcia: motore.marcia(per: stato))
            guard let daQui = giornate[gruppo.posizione], let daLei = giornate[armata.posizione], daQui < daLei else { continue }
            // È la casella migliore per lei: nessun'altra sua vicina la porta più avanti.
            let migliore = stato.griglia.vicini(di: armata.posizione).compactMap { giornate[$0] }.min() ?? daQui
            guard daQui == migliore else { continue }
            var scelto: (comando: ComandoCampagna, giornate: Int)?
            for casella in vista.destinazioniValide(per: gruppo.id) where casella != armata.posizione {
                guard let comando = vista.comandoDiMarcia(per: gruppo.id, a: casella), let resto = giornate[casella] else { continue }
                // Di lato o indietro: mai più avanti sulla via di chi deve passare.
                guard resto >= daQui else { continue }
                if scelto.map({ resto > $0.giornate }) ?? true { scelto = (comando, resto) }
            }
            if let scelto { return Scelta(comando: scelto.comando) }
        }
        return nil
    }

    /// Il gruppo armato del giocatore che arriverebbe per primo al proprio quartier generale: è lui che
    /// torna a riprenderlo. A parità di giornate, quello di identificatore minore.
    func chiTorna(_ stato: StatoCampagna) -> Gruppo? {
        let mio = stato.mappa.quartierGenerale(di: .giocatore)
        func giornateVersoCasa(_ g: Gruppo) -> Int {
            MotoreCampagna.giornate(verso: mio, volumeColonna: motore.volume(di: g), mappa: stato.mappa,
                                    marcia: motore.marcia(per: stato))[g.posizione] ?? Int.max
        }
        return stato.gruppi(di: .giocatore).filter { $0.categoria.eArmata && $0.posizione != mio }
            .min { (giornateVersoCasa($0), $0.id.numero) < (giornateVersoCasa($1), $1.id.numero) }
    }

    // MARK: - Lo specchio

    /// La mappa coi due quartieri generali scambiati: è la mappa come la vede chi sta dall'altra parte.
    static func scambiata(_ mappa: MappaCampagna) -> MappaCampagna {
        guard var campi = (try? JSONSerialization.jsonObject(with: JSONEncoder().encode(mappa))) as? [String: Any]
        else { return mappa }
        let mio = campi[chiaveDelMio], suo = campi[chiaveDelSuo]
        campi[chiaveDelMio] = suo
        campi[chiaveDelSuo] = mio
        return (try? JSONDecoder().decode(MappaCampagna.self, from: JSONSerialization.data(withJSONObject: campi))) ?? mappa
    }
    static let chiaveDelMio = "quartierGeneraleGiocatore"
    static let chiaveDelSuo = "quartierGeneraleAvversario"

    /// LA VISTA DELL'AVVERSARIO, COSTRUITA PER IL GIOCATORE: i suoi gruppi, la mappa coi quartieri generali
    /// scambiati, e delle formazioni avversarie soltanto quelle che il giocatore osserva adesso — con le
    /// stesse regole con cui il Motore la costruisce per l'avversario (`MotoreCampagna.vistaAvversario`):
    /// l'appostato resta occulto finché non è scoperto, e il proprio quartier generale occupato si sa sempre.
    /// La memoria delle formazioni avversarie dalla parte del giocatore, tenuta come il Motore tiene quella
    /// dell'avversario (`MotoreCampagna.ricordaLeFormazioni`): la stessa regola, guardata dall'altra parte.
    /// Come il Motore, il ricordo si prende due volte: mentre si decide (`soloNota`), prima che le marce
    /// avanzino, e a giornata chiusa, quando si cancella ciò che non c'è più.
    func ricordiDellaParteDelGiocatore(_ prima: [RicordoDiFormazione], stato: StatoCampagna, giorno: Int,
                                       soloNota: Bool = false) -> [RicordoDiFormazione] {
        guard stato.secondaEdizione, let stratega = valoriCampagna.stratega else { return [] }
        var ricordi = prima
        let viste = soloNota ? [] : motore.caselleOsservate(da: .giocatore, stato: stato)
        var noti = Set<IdGruppo>()
        for g in stato.gruppi(di: .avversario) where notaAlGiocatore(g, stato: stato) {
            noti.insert(g.id)
            let ricordo = RicordoDiFormazione(gruppo: g.id, casella: g.posizione, giorno: giorno, armata: g.categoria.eArmata)
            if let posto = ricordi.firstIndex(where: { $0.gruppo == g.id }) { ricordi[posto] = ricordo } else { ricordi.append(ricordo) }
        }
        if !soloNota {
            ricordi.removeAll { ricordo in
                if noti.contains(ricordo.gruppo) { return false }
                if viste.contains(ricordo.casella) { return true }
                return giorno - ricordo.giorno >= stratega.memoriaGiornate
            }
        }
        return ricordi.sorted { $0.gruppo < $1.gruppo }
    }

    func notaAlGiocatore(_ g: Gruppo, stato: StatoCampagna) -> Bool {
        let confermata = g.ordineImboscata
            ? stato.imboscateScoperte[.giocatore]?.contains(g.posizione) == true
            : motore.osservata(g.posizione, da: .giocatore, stato: stato)
        return confermata || stato.quartierGeneraleOccupato(su: g.posizione, da: .avversario)
    }

    func vistaASpecchio(stato: StatoCampagna, ricordi: [RicordoDiFormazione] = []) -> VistaAvversario {
        let propri = stato.gruppi(di: .giocatore)
        var volumi: [IdGruppo: Int64] = [:]
        for g in propri { volumi[g.id] = motore.volume(di: g) }
        var note = Set<Cella>()
        var notiPerId = Set<IdGruppo>()
        for g in stato.gruppi.values where g.parte == .avversario && notaAlGiocatore(g, stato: stato) {
            note.insert(g.posizione)
            notiPerId.insert(g.id)
        }
        // Lo stratega dalla parte del giocatore: lo stesso ufficiale del fronte, gli stessi valori, la memoria
        // tenuta qui sopra. Nulla dove la campagna non lo dichiara.
        var stratega: VistaAvversario.Stratega?
        if let regole = stato.regole, regole.secondaEdizione, let valoriStratega = valoriCampagna.stratega,
           let id = regole.ufficiale, let ufficiale = motore.valori.ufficiali[id] {
            var ricordate: [Cella: Int] = [:]
            for ricordo in ricordi where ricordo.armata && !notiPerId.contains(ricordo.gruppo) {
                let eta = max(1, stato.giorno - ricordo.giorno)
                ricordate[ricordo.casella] = min(ricordate[ricordo.casella] ?? eta, eta)
            }
            let suo = stato.mappa.quartierGenerale(di: .avversario)
            stratega = VistaAvversario.Stratega(
                valori: valoriStratega, ufficiale: ufficiale, giorno: stato.giorno,
                giornatePerLaPresa: regole.giornatePerLaPresa, ricordate: ricordate, giornateAlProssimoArrivo: nil,
                zonaDelQuartierGeneraleNemicoAttiva: !stato.quartierGeneraleOccupato(su: suo, da: .giocatore))
        }
        var presa: VistaAvversario.Presa?
        if let regole = stato.regole {
            func mancano(_ casella: Cella, _ occupante: Parte) -> Int? {
                guard stato.quartierGeneraleOccupato(su: casella, da: occupante) else { return nil }
                guard let occupazione = stato.occupazione(di: casella) else { return regole.giornatePerLaPresa + 1 }
                return regole.giornatePerLaPresa - occupazione.giornate
            }
            presa = VistaAvversario.Presa(
                mancanoAlGiocatore: mancano(stato.mappa.quartierGenerale(di: .giocatore), .avversario),
                mancanoAllAvversario: mancano(stato.mappa.quartierGenerale(di: .avversario), .giocatore),
                armateNote: note.filter { stato.occupante(di: $0, parte: .avversario)?.categoria.eArmata == true })
        }
        return VistaAvversario(mappa: Self.scambiata(stato.mappa), marcia: motore.marcia(per: stato),
                               condotta: valoriCampagna.condotta, gruppiPropri: propri, volumi: volumi,
                               formazioniGiocatoreNote: note, presa: presa, stratega: stratega)
    }

    // MARK: - La battaglia

    /// L'ufficiale con cui combatte il giocatore simulato: quello del gioco, con la resa del profilo.
    func ufficialeDelGiocatore(_ ufficiale: DefinizioneUfficiale, _ profilo: Profilo) -> DefinizioneUfficiale {
        guard let quota = profilo.battaglia.resaAllePerdite,
              var campi = (try? JSONSerialization.jsonObject(with: JSONEncoder().encode(ufficiale))) as? [String: Any]
        else { return ufficiale }
        // La soglia del tattico è la tolleranza divisa per la propensione: con la propensione a uno la
        // tolleranza è la soglia; con la propensione a zero la resa non avviene mai.
        campi[Self.chiaveDellaPropensione] = quota == 0 ? 0 : 1
        campi[Self.chiaveDellaTolleranza] = Double(quota) / 1000
        return (try? JSONDecoder().decode(DefinizioneUfficiale.self, from: JSONSerialization.data(withJSONObject: campi))) ?? ufficiale
    }
    static let chiaveDellaPropensione = "propensione_ritirata"
    static let chiaveDellaTolleranza = "tolleranza_perdite"

    struct Combattuta {
        var riga: BattagliaDellaCorsa
        var esito: EsitoInCampagna?
    }

    /// Combatte una battaglia in sospeso: lo scenario dal ponte col modello del gioco, il tattico del gioco
    /// per l'avversario, e per il giocatore lo stile e la resa del profilo.
    func combatti(_ battaglia: BattagliaInSospeso, stato: StatoCampagna, profilo: Profilo) -> Combattuta {
        let forzeGiocatore = Self.atomi(stato.gruppi[battaglia.gruppoGiocatore]?.composizione ?? [])
        let forzeAvversario = Self.atomi(stato.gruppi[battaglia.gruppoAvversario]?.composizione ?? [])
        var riga = BattagliaDellaCorsa(giorno: battaglia.giorno, cercata: Parte.avversario.rawValue,
                                       daImboscata: battaglia.daImboscata, sulQuartierGeneraleDi: nil,
                                       forzeGiocatore: forzeGiocatore, forzeAvversario: forzeAvversario,
                                       perditeGiocatore: 0, perditeAvversario: 0, sconfitto: nil,
                                       senzaColpi: false, perStallo: false, conclusa: false, giri: 0)
        let motoreB = MotoreBattaglia(valori: motore.valori)
        // L'ufficiale avversario è quello del fronte, quando la campagna lo dichiara (incarico 37).
        guard let uffId = PonteCampagnaBattaglia.ufficiale(per: stato, modello: modello),
              let ufficiale = motore.valori.ufficiali[uffId] else {
            return Combattuta(riga: riga, esito: nil)
        }
        let scenario = PonteCampagnaBattaglia.scenario(da: battaglia, stato: stato, modello: modello,
                                                      assetti: motore.valori.assetti)
        guard var sb = try? FabbricaBattaglia.crea(scenario: scenario, valori: motore.valori).0 else {
            return Combattuta(riga: riga, esito: nil)
        }
        let suo = TatticoBattaglia(motore: motoreB, ufficiale: ufficiale, parte: .avversario)
        // Il giocatore simulato combatte con l'ufficiale del modello, com'era: non eredita il carattere
        // dell'ufficiale che ha davanti. A specchio sì: le due parti hanno lo stesso.
        let delModello = modello.ufficialeAvversario.flatMap { motore.valori.ufficiali[$0] } ?? ufficiale
        let base = profilo.campagna.condotta == .specchio ? ufficiale : delModello
        let mio = TatticoBattaglia(motore: motoreB, ufficiale: ufficialeDelGiocatore(base, profilo), parte: .giocatore)
        let manovra = CondottaManovriera(motore: motoreB, tattico: mio)
        var passi = 0
        while sb.esito == nil, sb.giro <= Self.tettoGiri, passi < Self.tettoPassi {
            passi += 1
            let parte = sb.parteDiTurno
            let comando: ComandoBattaglia
            if parte == .avversario {
                let decisione = suo.decisione(stato: sb)
                if decisione.perStallo { riga.perStallo = true }
                comando = decisione.comando
            } else {
                switch profilo.battaglia.stile {
                case .tattico: comando = mio.prossimoComando(stato: sb)
                case .manovriero: comando = manovra.prossimoComando(stato: sb, parte: .giocatore)
                }
            }
            sb = motoreB.applica(comando, parte: parte, stato: sb).0
        }
        riga.giri = sb.giro
        guard sb.esito != nil else { return Combattuta(riga: riga, esito: nil) }
        let esito = PonteCampagnaBattaglia.esito(da: sb, per: battaglia, stato: stato, valori: motore.valori)
        riga.conclusa = true
        riga.sconfitto = esito.sconfitto.rawValue
        riga.senzaColpi = sb.perditeSubite.values.reduce(0, +) == 0
        riga.perditeGiocatore = forzeGiocatore - Self.atomi(esito.composizioneGiocatore)
        riga.perditeAvversario = forzeAvversario - Self.atomi(esito.composizioneAvversario)
        return Combattuta(riga: riga, esito: esito)
    }
}
