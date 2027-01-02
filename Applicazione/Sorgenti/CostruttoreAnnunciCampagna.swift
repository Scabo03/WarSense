import Foundation
import Dati
import Motore
import Segnali

/// Costruisce le etichette e i valori degli elementi accessibili della mappa
/// (05 §10.7), con la stessa disciplina del costruttore di battaglia: testa fissa
/// che non si taglia mai, ordine registrato delle informazioni (02 §3.8.1),
/// verbosità che taglia dalla coda (00 §9.5). Puro e collaudabile: nessun
/// riferimento all'interfaccia, nessun dato di gioco calcolato qui (00 §3.2).
struct CostruttoreAnnunciCampagna {
    let testi: Testi
    let motore: MotoreCampagna
    let stato: StatoCampagna
    let verbosita: Verbosita

    var vista: VistaCampagna { VistaCampagna(motore: motore, stato: stato, parte: .giocatore) }

    /// La designazione in corso nella schermata (02 §9.2.1). Come in battaglia vive
    /// nella Presentazione e non nello stato di partita (scostamento S2): nessun
    /// comando viene emesso finché la scelta non è confermata.
    enum Designazione: Equatable {
        case nessuna
        case marcia(gruppo: IdGruppo)
        /// La scelta della casella in cui arrivare oggi forzando la marcia (01 §5.6.4; incarico 41).
        case marciaForzata(gruppo: IdGruppo)

        /// Il gruppo per cui si sceglie una casella, se la scelta è in corso.
        var gruppo: IdGruppo? {
            switch self {
            case .nessuna: return nil
            case .marcia(let id), .marciaForzata(let id): return id
            }
        }
    }

    // MARK: - Etichetta di casella

    /// L'etichetta completa di una casella. La testa fissa non si taglia mai (02 §3.9).
    ///
    /// Con una designazione di marcia in corso la casella COMINCIA DALLA SUA POSIZIONE, come la testa
    /// fissa di ogni casella, poi dice ciò che contiene e infine il costo — «riga 3, casella 3, libera,
    /// raggiungibile in 2 giorni» — oppure il motivo per cui non è una destinazione (decisione del
    /// titolare del 2026-11-21, incarico 29; 02 §3.3 dalla versione 2.8). Fino alla build 29 la
    /// disponibilità precedeva la testa e ogni casella raggiungibile ripeteva l'avvertimento
    /// sull'inchiodamento: ora lo dice una volta sola il comando di marcia, quando lo si sceglie
    /// (`pannello.marcia_designazione_avviata`). I tagli di verbosità toccano il solo contenuto: il
    /// costo e il motivo, con cui si decide, non si tagliano.
    func etichettaCasella(_ casella: Cella, designazione: Designazione = .nessuna) -> String {
        var parti: [String] = [testi.frase("casella.testa", casella.riga, casella.colonna).testo]
        parti.append(contentsOf: contenutoCasella(casella))
        if case .marciaForzata(let id) = designazione {
            // Forzando: arriva oggi, e quanto avrebbe impiegato; oppure perché non serve o non si può.
            if let comando = vista.comandoDiMarciaForzata(per: id, a: casella), case .marciaForzata(_, _, let giorni) = comando {
                switch motore.valida(comando, parte: .giocatore, stato: stato) {
                case .valido: parti.append(testi.frase("casella.disponibile_forzando", giorni).testo)
                case .nonValido(let motivo): parti.append(testi.termine(motivo.rawValue).testo)
                }
            }
        }
        if case .marcia(let id) = designazione {
            switch vista.anteprimaMarcia(da: id, a: casella) {
            case .valido:
                // Il costo in GIORNI dello scatto, col plurale di sistema (01 §5.6.3.5). Chi vede
                // riceve la stessa informazione dai nove pallini dell'avanzamento (01 §5.6.3.4).
                let giorni = vista.comandoDiMarcia(per: id, a: casella).flatMap {
                    if case .marcia(_, _, let g) = $0 { return g } else { return nil }
                } ?? 1
                parti.append(testi.frase("casella.disponibile", giorni).testo)
                // I RIFORNIMENTI (01 §5.6.5; incarico 39): soltanto la destinazione che fa passare al gruppo la
                // portata della propria catena lo dichiara, in coda al costo — chi ne esce sente i giorni di
                // viveri che porta, chi vi rientra che è di nuovo rifornito. Le altre non dicono nulla.
                if let gruppo = stato.gruppi[id] {
                    switch motore.passaggioDellaCatena(di: gruppo, verso: casella, stato: stato) {
                    case .esce(let viveri)?:
                        parti.append(testi.termine("casella.oltre_i_rifornimenti").testo)
                        parti.append(testi.frase("rifornimento.viveri", viveri).testo)
                    case .rientra?:
                        parti.append(testi.termine("casella.dentro_i_rifornimenti").testo)
                    case nil: break
                    }
                }
            case .nonValido(let motivo): parti.append(testi.termine(motivo.rawValue).testo)
            }
        }
        return parti.joined(separator: ", ")
    }

    /// La frase dello stato dichiarato di un gruppo (01 §5.16.1). «In marcia» porta
    /// i giorni mancanti e declina al plurale, quindi passa dagli Annunci; gli altri
    /// due termini sono del vocabolario chiuso semplice.
    func fraseStato(_ stato: StatoGruppo) -> String {
        switch stato {
        case .inAttesa, .haAgito, .inAgguato, .inAttesaNascosto: return testi.termine(stato.chiaveTesto).testo
        case .inMarcia(let giorniMancanti): return testi.frase(stato.chiaveTesto, giorniMancanti).testo
        }
    }

    /// La frase dell'occupante PROPRIO, secondo la sua categoria (prima correzione, incarico 19): il
    /// gruppo armato è la categoria ordinaria e non nomina la categoria (02 §8.7), come il suo segno non
    /// porta marcatore; l'esploratore e la formazione non armata la nominano, come il loro segno porta il
    /// proprio marcatore. Ciò che si sente coincide con ciò che si vede. La frase è accordata al genere
    /// del nome del gruppo (02 §4.6): «tuo Corvo», «tua Aquila».
    private func fraseOccupanteProprio(_ gruppo: Gruppo) -> String {
        let nome = soggettoGruppo(gruppo)
        let stato = fraseStato(gruppo.statoDichiarato)
        switch gruppo.categoria {
        case .armato:
            return testi.frase("casella.occupante_proprio", soggetto: nome, stato).testo
        case .ricognizione:
            return testi.frase("casella.occupante_proprio_ricognizione", soggetto: nome, stato).testo
        case .nonArmata:
            return testi.frase("casella.occupante_proprio_non_armata", soggetto: nome, stato).testo
        }
    }

    /// Il contenuto nell'ordine registrato da 02 §3.8.1, ricavato dall'UNICO elenco
    /// di ciò che la casella dichiara (`VistaCampagna.vociDiCasella`). Lo stato di
    /// conoscenza appartiene a un'unità successiva e si salta senza lasciare traccia;
    /// il rifornimento dell'occupante e la zona di rifornimento entrano ora.
    ///
    /// Il ciclo su quell'elenco non ha un ramo di ripiego: un caso aggiunto
    /// all'enumerativo senza la propria frase non compila. È così che la
    /// separazione fra il piano sonoro e quello visivo diventa impossibile per
    /// costruzione anziché per disciplina (RDA-74).
    ///
    /// Il livello sintetico tiene la sola identità di ciò che occupa la casella E la sua prima
    /// anomalia, il rifornimento (02 §3.8.1) — che un gruppo sia senza provviste è troppo per
    /// lasciarlo cadere col resto —, per ciascuno di chi vi sta: la composizione della propria
    /// formazione, che dall'incarico 40 le sta accanto e precede la formazione avversaria, si salta,
    /// e il resto della coda cade, come in battaglia.
    private func contenutoCasella(_ casella: Cella) -> [String] {
        let voci = vista.vociDiCasella(casella)
        var parti: [String] = []
        for voce in voci {
            let eTesta: Bool
            switch voce {
            case .conoscenza, .occupante, .occupanteAvversario, .rifornimento, .stanchezza, .postazioneRinforzata: eTesta = true
            default: eTesta = false
            }
            if !eTesta, verbosita == .sintetico { continue }
            parti.append(frase(di: voce))
        }
        // «Libera» si dice soltanto quando la casella non dichiara nulla: una
        // casella con acqua o con una strada non è vuota di informazione.
        if voci.isEmpty, verbosita != .sintetico {
            parti.append(testi.frase("casella.libera").testo)
        }
        return parti
    }

    /// La frase di una voce di casella. Esaustiva per costruzione.
    private func frase(di voce: VistaCampagna.VoceDiCasella) -> String {
        switch voce {
        case .conoscenza(let stato):
            // «avvistato» porta i turni trascorsi col plurale di sistema (02 §4.2);
            // gli altri stati sono termini chiusi semplici del vocabolario.
            if case .avvistato(let turni) = stato {
                return testi.frase(stato.chiaveTesto, turni).testo
            }
            return testi.termine(stato.chiaveTesto).testo
        case .occupante(let gruppo):
            return fraseOccupanteProprio(gruppo)
        case .occupanteAvversario(let categoria):
            // Senza nome, senza volume, senza stato d'azione (02 §6.4.1, incarico 18): il
            // giocatore la vede, non la conosce. Ma la CATEGORIA sì (prima correzione, incarico
            // 19), e per la sola non armata STUDIATA a fondo anche il carico (01 §5.10.2). Ciò
            // che l'annuncio dichiara coincide con ciò che il segno mostra.
            switch categoria {
            case .gruppoArmato:
                return testi.frase("casella.occupante_avversario").testo
            case .ricognizione:
                return testi.frase("casella.occupante_avversario_ricognizione").testo
            case .nonArmata(let caricoNoto):
                if let carico = caricoNoto {
                    return testi.frase("casella.occupante_avversario_non_armata_studiata", carico).testo
                }
                return testi.frase("casella.occupante_avversario_non_armata").testo
            }
        case .rifornimento(let rifornimento):
            // Lo stato di rifornimento dell'occupante è un termine chiuso: la chiave
            // porta già il giorno (primo/secondo) o la sosta, e non prende numeri. Fanno eccezione i viveri
            // che restano a chi è oltre la portata dei rifornimenti (incarico 39), che dichiarano i giorni e
            // declinano al plurale.
            if let giorni = rifornimento.giorniDichiarati {
                return testi.frase(rifornimento.chiaveTesto, giorni).testo
            }
            return testi.termine(rifornimento.chiaveTesto).testo
        case .stanchezza(let marce):
            return testi.termine(TraduttoreEventiCampagna.chiave(dellaStanchezza: marce)).testo
        case .macchine(let stato): return testi.termine(stato.chiaveTesto).testo
        case .postazioneRinforzata: return testi.termine("postazione.rinforzata").testo
        case .composizionePropria(let reparti):
            // I reparti e gli atomi della propria formazione (incarico 22), con la STESSA
            // frase della divisione — «N atomi di <archetipo>» — sicché non si conia alcun
            // termine nuovo. La categoria sta già in alto, nella voce dell'occupante; qui il
            // dettaglio di che cosa la compone, uniti in elenco. Riguarda le proprie truppe:
            // il giocatore deve poter sapere che cosa muove.
            // Il reparto che porta un miglioramento lo dichiara (01 §4.13; incarico 31): la frase
            // è la stessa della patria, che ne è l'autore; due leve dello stesso reparto sono un totale (S38g).
            return testi.frase("casella.composizione", TraduttoreEventiRegno(testi: testi).composizione(reparti)).testo
        case .zonaDiRifornimento:
            // La zona riusa il termine chiuso «in zona di rifornimento» (02 §4.4.5):
            // è la stessa cosa, e non se ne conia uno nuovo per la casella.
            return testi.termine("rifornimento.in_zona").testo
        case .quartierGenerale(let parte):
            return testi.termine(parte == .giocatore
                                 ? "casella.quartier_generale"
                                 : "casella.quartier_generale_avversario").testo
        case .fortezza(let f):
            // Di chi è; se è presa nient'altro, perché non serve più a nessuno; altrimenti chi la difende, se è
            // bloccata, e quanto è vicina la sortita, coi termini di imminenza (02 §4.4; incarico 42).
            var parti = [testi.termine(f.parte == .giocatore ? "casella.fortezza_tua" : "casella.fortezza_avversaria").testo]
            if f.presa {
                parti.append(testi.termine("casella.fortezza_presa").testo)
            } else {
                parti.append(testi.termine(f.guarnigione ? "casella.fortezza_con_guarnigione" : "casella.fortezza_senza_guarnigione").testo)
                if f.bloccata { parti.append(testi.termine("casella.fortezza_bloccata").testo) }
                if let sortita = f.sortita { parti.append(testi.termine(sortita.chiaveTesto).testo) }
            }
            return parti.joined(separator: testi.frase("regno.separatore_elenco").testo)
        case .occupazione(let mancano):
            return testi.frase("casella.occupazione", mancano).testo
        case .terreno(let terreno):
            return testi.termine("terreno." + terreno.rawValue).testo
        case .strada(let strada):
            return testi.termine("strada." + strada.rawValue).testo
        case .strettoia:
            return testi.termine("casella.strettoia").testo
        }
    }

    /// Il segno disegnato per una voce di casella: la controparte visiva della
    /// frase, presa dalla medesima enumerazione e quindi mai in ritardo su di essa.
    private func segno(di voce: VistaCampagna.VoceDiCasella) -> String? {
        switch voce {
        case .conoscenza(let stato):
            switch stato {
            case .inesplorato: return "?"
            case .presunto: return "~"
            case .avvistato: return "'"
            case .confermato: return nil
            }
        case .occupante(let gruppo):
            // L'occupante PROPRIO ha la sua IDENTITÀ al centro della casella (l'iniziale del
            // nome, una LETTERA); qui, nella riga dei segni, sta il solo marcatore di CATEGORIA
            // (prima correzione, incarico 19). Il gruppo armato è la categoria ordinaria e non
            // porta marcatore, come l'annuncio non ne nomina la categoria; l'esploratore porta
            // «»» e la formazione non armata «≈». Marcatori di FORMA, non di colore.
            switch gruppo.categoria {
            case .armato: return nil
            case .ricognizione: return "»"
            case .nonArmata: return "≈"
            }
        case .occupanteAvversario(let categoria):
            // La formazione AVVERSARIA si distingue dalle proprie per FORMA (prima correzione,
            // incarico 19): non porta una lettera al centro — non se ne conosce il nome — ma un
            // segno «×» nella riga, cui si aggiunge il marcatore di categoria «»» o «≈». «×» da
            // solo è il gruppo armato avversario, categoria ordinaria; la lettera al centro
            // distingue le proprie, il «×» le avversarie, il marcatore la categoria. Dall'incarico
            // 23 la casella dell'avversario avvistato si riempie inoltre di ARANCIONE (in
            // `SchermataMappaCampagna`): è un cue di PARTE ridondante col «×», non un cue di
            // CATEGORIA — le categorie restano distinte per la sola forma, mai per il solo colore.
            switch categoria {
            case .gruppoArmato: return "×"
            case .ricognizione: return "×»"
            case .nonArmata: return "×≈"
            }
        case .rifornimento(let rifornimento):
            switch rifornimento {
            case .senzaProvviste: return "!"
            case .inSosta: return "S"
            case .inZona: return nil
            // I giorni di viveri che restano (incarico 39): chi guarda legge il numero che chi ascolta sente.
            case .viveri(let giorni): return "v" + String(giorni)
            }
        // La stanchezza (incarico 41): chi guarda legge quante marce forzate ha fatto chi ascolta sente lieve o grave.
        case .stanchezza(let marce): return "z" + String(marce)
        // Le macchine (incarico 43): un punto interrogativo se logore, una croce se ferme.
        case .macchine(let stato): return stato == .guaste ? "m×" : "m?"
        // La postazione rinforzata (incarico 42): il segno di un parapetto.
        case .postazioneRinforzata: return "⊓"
        case .composizionePropria:
            // La composizione è un DETTAGLIO parlato dell'occupante proprio, non una categoria:
            // il segno di CATEGORIA sta già sulla voce dell'occupante (incarico 19), e l'identità
            // (l'iniziale del nome) al centro della casella. Il numero degli atomi non ha una FORMA
            // sulla mappa — identità e categoria bastano al colpo d'occhio — sicché non disegna nulla.
            return nil
        case .zonaDiRifornimento: return "R"
        case .quartierGenerale(let parte): return parte == .giocatore ? "Q" : "q"
        // La fortezza (incarico 42): le torri, piene se è del giocatore, vuote se è avversaria; una croce se è presa.
        case .fortezza(let f): return f.presa ? "†" : f.parte == .giocatore ? "♜" : "♖"
        // Chi guarda legge accanto al quartier generale la stessa cosa che si sente: quante giornate
        // mancano perché sia preso.
        case .occupazione(let mancano): return String(mancano)
        case .terreno(let terreno):
            switch terreno {
            case .bosco: return "B"
            case .acqua: return "A"
            case .aperto: return nil
            }
        case .strada: return "="
        case .strettoia: return "><"
        }
    }

    /// Il nome parlato di un gruppo (01 §5.6.0.4), col suo genere (02 §4.6): termine del vocabolario
    /// chiuso, che entra nelle frasi soltanto come soggetto, nella forma scritta per il suo genere.
    func soggettoGruppo(_ gruppo: Gruppo) -> Soggetto {
        testi.soggetto(.gruppo, gruppo.nome)
    }

    /// L'iniziale che compare a schermo sulla casella: ciò che si sente si vede. È il nome da solo, non
    /// una frase: una delle uscite isolate che il controllo del genere ammette (`AccordoDiGenereTest`).
    func inizialeGruppo(_ gruppo: Gruppo) -> String {
        String(testi.nomeIsolato(soggettoGruppo(gruppo)).testo.prefix(1))
    }

    /// I segni disegnati sulla casella per chi guarda, nello stesso ordine in cui
    /// si annunciano e ricavati dallo STESSO elenco: ciò che si sente si vede. L'IDENTITÀ
    /// dell'occupante proprio (l'iniziale del nome) sta al centro della casella; il suo
    /// marcatore di CATEGORIA sta invece qui, nella riga, come per l'avversario, sicché
    /// ciascuna categoria è distinguibile per forma (prima correzione, incarico 19).
    func segniCasella(_ casella: Cella) -> String? {
        let segni = vista.vociDiCasella(casella).compactMap { segno(di: $0) }
        return segni.isEmpty ? nil : segni.joined()
    }

    // MARK: - Pannello della casella (00 §7.4, 02 §9)

    /// Il titolo del pannello di un gruppo.
    func titoloPannello(_ gruppo: Gruppo) -> String {
        testi.frase("pannello.casella_titolo", soggetto: soggettoGruppo(gruppo),
                    gruppo.posizione.riga, gruppo.posizione.colonna).testo
    }

    // MARK: - Informazione di stato (02 §6.4, §6.5.1.3)

    /// L'ordine è quello fisso di 02 §6.5.1.3, ridotto a ciò che esiste: giorno,
    /// gruppi che hanno agito sul totale, gruppi in marcia e — in coda — gruppi senza
    /// rifornimento. Le condizioni assenti non si nominano.
    func informazioneDiStato() -> String {
        let info = vista.informazioneDiStato
        // I gruppi in marcia lunga si dichiarano a parte (01 §5.16): quattro forme,
        // secondo che vi siano gruppi in marcia e che qualcuno abbia già agito.
        var frase: String
        if info.gruppiTotali == 0 {
            // IL FRONTE SU CUI NON C'È NESSUNO DEI PROPRI (progetto d'insieme §4.4.2, §5.2; incarico 38): quello
            // che l'avversario ha aperto, finché i difensori sono in viaggio — o non sono stati chiamati.
            frase = testi.frase("campagna.stato_senza_formazioni", info.giorno).testo
        } else if info.gruppiInMarcia > 0 {
            if info.gruppiCheHannoAgito == 0 {
                frase = testi.frase("campagna.stato_solo_marcia", info.giorno,
                                    info.gruppiInMarcia, info.gruppiTotali).testo
            } else {
                frase = testi.frase("campagna.stato_con_marcia", info.giorno,
                                    info.gruppiCheHannoAgito, info.gruppiTotali, info.gruppiInMarcia).testo
            }
        } else if info.gruppiCheHannoAgito == 0 {
            frase = testi.frase("campagna.stato_tutti_fermi", info.giorno, info.gruppiTotali).testo
        } else {
            frase = testi.frase("campagna.stato", info.giorno,
                                info.gruppiCheHannoAgito, info.gruppiTotali).testo
        }
        // La DATA, nella campagna che dichiara un calendario (01 §5.16; 02 §6.5.1.3: «giorno e
        // stagione»; incarico 30): l'anno, la stagione e quanto manca all'inverno, in TESTA, prima
        // del giorno. Il giorno resta quello del fronte, lo stesso del registro e degli annunci.
        // IL METEO (02 §6.5.2.1; 01 §12.2.1; incarico 41), fra la data e il giorno: che piove, e la previsione per
        // domani coi termini della probabilità. Chi non corre rischi non ne sente parlare.
        if let domani = stato.meteo?.domani {
            frase = testi.frase("campagna.stato_previsione", testi.termine(domani.chiaveTesto).testo).testo + frase
        }
        if stato.meteo?.piove == true { frase = testi.frase("campagna.stato_piove").testo + frase }
        if let data = info.data, let mancano = info.giornateAllInverno {
            frase = testi.frase("campagna.stato_data", data.anno,
                                testi.termine(data.stagione.chiaveTesto).testo, mancano).testo + frase
        }
        // I gruppi senza rifornimento sono una categoria a sé (01 §5.16): si dichiarano
        // in coda quando ce ne sono, e la condizione assente non si nomina (02 §8.7.1).
        if info.gruppiSenzaRifornimento > 0 {
            frase += testi.frase("campagna.stato_senza_rifornimento",
                                 info.gruppiSenzaRifornimento).testo
        }
        // Le battaglie in sospeso si dichiarano IN CODA, «e dove» (01 §6.3, 02 §6.5.1.3, incarico
        // 24): finché ne resta una la campagna è preclusa, e il giocatore sa dove aprirla senza
        // ricostruirlo per tentativi. La condizione assente non si nomina (02 §8.7.1).
        for casella in info.battaglieInSospeso {
            frase += testi.frase("campagna.stato_battaglia_in_sospeso",
                                 casella.riga, casella.colonna).testo
        }
        // I quartieri generali occupati, in coda (02 §6.5.1.4; incarico 32): prima il proprio, che è la
        // cosa più grave che possa accadere, poi quello avversario. La condizione assente non si nomina.
        if let mancano = info.presaSubita {
            frase += testi.frase("campagna.stato_qg_proprio_occupato", mancano).testo
        }
        if let mancano = info.presaInCorso {
            frase += testi.frase("campagna.stato_qg_avversario_occupato", mancano).testo
        }
        // CHI È IN VIAGGIO DALLA PATRIA verso questo fronte, e quando arriva; e l'esercito avversario che è
        // ancora in marcia, finché l'avversario non ha nessuno qui (progetto d'insieme §5.2; incarico 38).
        let situazione = PonteRegnoCampagna.situazione(di: stato)
        if !situazione.inViaggio.isEmpty {
            let voci = situazione.inViaggio.sorted { ($0.value, $0.key) < ($1.value, $1.key) }.map {
                testi.frase("campagne.in_viaggio_voce", soggetto: testi.soggetto(.gruppo, $0.key), $0.value).testo
            }
            frase += testi.frase("campagna.stato_in_viaggio", voci.joined(separator: testi.frase("regno.separatore_elenco").testo)).testo
        }
        if let arrivo = situazione.arrivoAvversario, arrivo > info.giorno {
            frase += testi.frase("campagna.stato_seguito", testi.frase("campagna.avversario_in_marcia", arrivo - info.giorno).testo).testo
        }
        // Chi comanda il fronte avversario, e la fama che ha (progetto d'insieme §5.4; incarico 37): in coda,
        // perché è ciò che cambia di meno. Lo si sente all'apertura, con lo stato, e ogni volta che lo si chiede.
        if let ufficiale = info.ufficialeAvversario {
            frase += testi.frase("campagna.stato_ufficiale", testi.termine(ufficiale.chiaveDelNome).testo,
                                 testi.termine(ufficiale.fama.chiaveTesto).testo).testo
        }
        return frase
    }

    /// L'annuncio di apertura: la mappa, le sue dimensioni e dove sta il proprio
    /// quartier generale, che è il perno della mappa (01 §5.2.1).
    func annuncioApertura() -> String {
        let qg = stato.mappa.quartierGeneraleGiocatore
        var frase = testi.frase("campagna.annuncio_apertura",
                                testi.frase("mappa." + stato.mappa.identificatore).testo,
                                stato.griglia.righe, stato.griglia.colonne,
                                qg.riga, qg.colonna).testo
        // La fortezza del fronte (01 §5.14.3; incarico 42): cambia ciò che bisogna prendere, e si dice entrando.
        for fortezza in stato.sestaEdizione ? stato.fortezze ?? [] : [] where !stato.ePresa(fortezza) {
            frase += testi.frase(fortezza.parte == .giocatore ? "campagna.apertura_fortezza_tua" : "campagna.apertura_fortezza_avversaria",
                                 fortezza.riga, fortezza.colonna).testo
        }
        return frase
    }

    // MARK: - Il richiamo dell'esercito (01 §5.18.2, 02 §6.5.5; incarico 32)

    /// L'etichetta del comando di richiamo: quando non si può dare adesso dichiara il perché, col gruppo
    /// che lo impedisce e dov'è.
    func etichettaDelRichiamo() -> String {
        guard let impedimento = vista.impedimentoDelRichiamo else { return testi.frase("campagna.richiama").testo }
        return testi.frase("campagna.richiama_impedito", motivo(impedimento)).testo
    }

    /// Il motivo, a parole.
    func motivo(_ impedimento: ImpedimentoDelRichiamo) -> String {
        TraduttoreEventiCampagna(testi: testi, parte: .giocatore).impedimento(impedimento).testo
    }

    // MARK: - Registro (01 §5.17, 02 §6.6)

    /// La frase compiuta di una voce del registro, che dichiara il giorno.
    /// La compone il traduttore dei Segnali e non questa struttura: le frasi del
    /// registro hanno UN SOLO autore, altrimenti le due sedi che le producevano
    /// potevano dire cose diverse dello stesso fatto.
    func voceDiRegistro(_ voce: VoceRegistro) -> String {
        TraduttoreEventiCampagna(testi: testi, parte: .giocatore).voceDiRegistro(voce).testo
    }
}
