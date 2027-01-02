import Foundation
import Dati

/// L'impronta canonica dello stato di campagna (05 §2.9): codifica dedicata, campi
/// nell'ordine dichiarato, interi a lunghezza fissa, opzionali con marcatore,
/// insiemi ordinati per identificatore. Mai la codifica JSON generica.
///
/// Il criterio generale vale anche qui: l'impronta deve distinguere due stati che
/// si comportano in modo diverso. Il registro vi entra per intero, perché due
/// campagne con lo stesso schieramento e cronache diverse non sono la stessa
/// partita; le qualificazioni della mappa vi entrano ordinate per casella, perché
/// il loro ordine non è un fatto di gioco.
extension Reparto: CodificabileCanonico {
    /// L'archetipo e gli atomi; il miglioramento e l'anno di leva soltanto quando ci sono
    /// (incarico 31), con il loro marcatore, sicché i reparti ordinari — tutti quelli scritti
    /// prima — diano la stessa impronta al byte (RDA-113).
    public func codifica(in c: inout CodificatoreCanonico) {
        c.testo(archetipo)
        c.intero(Int64(atomi))
        if let miglioramento { c.testo("miglioramento"); c.testo(miglioramento) }
        if let leva { c.testo("leva"); c.intero(Int64(leva)) }
        // La ripartizione in sciami (incarico 33): soltanto quando è dichiarata, col proprio marcatore,
        // sicché un reparto raggruppato da sé ha l'impronta di sempre.
        if let ripartizione {
            c.testo("ripartizione"); c.intero(Int64(ripartizione.count))
            for taglia in ripartizione { c.intero(Int64(taglia)) }
        }
    }
}

extension Gruppo: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        c.intero(id.numero)
        c.testo(parte.rawValue)
        c.testo(nome)
        posizione.codifica(in: &c)
        // La composizione entra nell'impronta nell'ordine dichiarato dei reparti,
        // che è un fatto di gioco (l'ordine dei reparti è quello con cui il gruppo
        // si legge e si divide): due gruppi con reparti diversi — o gli stessi in
        // ordine diverso — non sono lo stesso stato. Il volume NON vi entra a sé:
        // è funzione pura della composizione e degli archetipi, e non aggiunge
        // informazione all'impronta.
        c.intero(Int64(composizione.count))
        for reparto in composizione { reparto.codifica(in: &c) }
        c.vero(azioneSpesa)
        // La marcia lunga in corso entra nell'impronta: due gruppi con la stessa
        // posizione e azione ma marce diverse — o uno in marcia e uno no — non sono
        // lo stesso stato e devono produrre byte diversi.
        c.opzionale(marcia) { cc, m in
            m.destinazione.codifica(in: &cc)
            cc.intero(Int64(m.giorniTotali))
            cc.intero(Int64(m.giorniCompiuti))
        }
        // Lo stato di rifornimento entra nell'impronta: due gruppi altrimenti uguali
        // ma uno senza provviste e uno rifornito non sono lo stesso stato.
        c.intero(Int64(turniSenzaProvviste))
        c.intero(Int64(sostaDovuta))
        c.intero(Int64(turniMarciaForzata))
        // La categoria e l'ordine di imboscata (incarico 19): due gruppi altrimenti uguali
        // ma uno esploratore e uno colonna, o uno appostato e uno no, non sono lo stesso
        // stato. OMESSI quando il gruppo è un armato non appostato — la condizione ordinaria
        // — così che gli scenari armati scritti prima diano la stessa impronta al byte
        // (RDA-113). L'impronta è solo scritta e sottoposta a hash, mai decodificata, sicché
        // l'omissione condizionale non crea ambiguità di lettura: basta che stati diversi
        // diano byte diversi, e la stringa discriminante della categoria e il marcatore
        // dell'agguato lo garantiscono.
        switch categoria {
        case .armato: break
        case .ricognizione(let competenza):
            c.testo("ricognizione"); c.intero(Int64(competenza))
        case .nonArmata(let carico, let sogliaProtezione):
            c.testo("non_armata"); c.intero(Int64(carico)); c.intero(Int64(sogliaProtezione))
        }
        if ordineImboscata { c.testo("in_agguato") }
        // I viveri (incarico 39): omessi quando il gruppo è rifornito — sempre, nelle campagne nate prima della
        // terza edizione —, così che gli stati scritti prima diano la stessa impronta al byte.
        if let viveri { c.testo("viveri"); c.intero(Int64(viveri)) }
        // L'ultimo passo (incarico 40): omesso quando manca — sempre, nelle campagne nate prima della quarta
        // edizione, e per i gruppi del giocatore.
        if let ultimoPasso {
            c.testo("ultimo_passo"); ultimoPasso.lasciata.codifica(in: &c)
            c.intero(Int64(ultimoPasso.giorno)); c.intero(Int64(ultimoPasso.ripensatoIl ?? 0))
        }
        // Da quando è nascosto (incarico 41): omesso per chi non lo è, e prima della quinta edizione.
        if let nascostoDal { c.testo("nascosto_dal"); c.intero(Int64(nascostoDal)) }
        if let distaccatoIl { c.testo("distaccato_il"); c.intero(Int64(distaccatoIl)) }
        if let rinforzatoDal { c.testo("rinforzato_dal"); c.intero(Int64(rinforzatoDal)) }
        if let macchine {
            c.testo("macchine"); c.intero(Int64(macchine.logorio)); c.testo((macchine.guaste ?? []).joined(separator: ","))
        }
        if let dellaFortezza { c.testo("della_fortezza"); dellaFortezza.codifica(in: &c) }
    }
}

extension FattoRegistrato: CodificabileCanonico {
    /// La chiave del testo identifica il caso; poi i suoi valori, nell'ordine
    /// dichiarato. Due voci di registro che raccontano fatti diversi devono
    /// produrre byte diversi, altrimenti l'impronta non distingue due cronache.
    public func codifica(in c: inout CodificatoreCanonico) {
        c.testo(chiaveTesto)
        switch self {
        case .marciaRevocata(let gruppo, let casella):
            c.testo(gruppo); casella.codifica(in: &c)
        case .rifornimentoInterrotto(let gruppo, let casella),
             .sostaDiRifornimento(let gruppo, let casella),
             .rifornimentoRipreso(let gruppo, let casella),
             .esploratoriPerduti(let gruppo, let casella),
             .esploratoriNotati(let gruppo, let casella):
            c.testo(gruppo); casella.codifica(in: &c)
        case .formazioneAvversariaAvvistata(let casella),
             .formazioneAvversariaNascosta(let casella),
             .formazioneSabotata(let casella),
             .formazioneStudiata(let casella),
             .imboscataScattata(let casella),
             .imboscataScoperta(let casella),
             .direzioneDedotta(let casella),
             .battagliaInnescata(let casella):
            casella.codifica(in: &c)
        case .mossaAvversariaOsservata(let mossa):
            // La chiave del testo dice già il senso e se c'è un ufficiale; poi le caselle, e chi comanda.
            mossa.da.codifica(in: &c)
            if let a = mossa.a { c.testo("a"); a.codifica(in: &c) }
            if let ufficiale = mossa.ufficiale { c.testo(ufficiale) }
        case .battagliaConclusa(let casella, let giocatoreSconfitto):
            casella.codifica(in: &c); c.intero(giocatoreSconfitto ? 1 : 0)
        case .viveri(let gruppo, let casella, _, let giorni): // la chiave del testo dice già quale fatto
            c.testo(gruppo); casella.codifica(in: &c); c.intero(Int64(giorni))
        case .ordineAnnullato, .giornataAzzerata:
            break
        case .stagioneCambiata(let stagione):
            c.testo(stagione.rawValue)
        case .tempoCambiato: // la chiave del testo dice già se comincia o smette
            break
        case .arrivoDallaPatria(let gruppo, let casella), .superstitiDispersi(let gruppo, let casella):
            c.testo(gruppo); casella.codifica(in: &c)
        case .superstitiRientrati(let gruppo, let casella, let atomi):
            c.testo(gruppo); casella.codifica(in: &c); c.intero(Int64(atomi))
        case .quartierGeneraleOccupato(let casella), .quartierGeneraleLiberato(let casella),
             .quartierGeneralePreso(let casella, _): // la chiave del testo dice già chi l'ha preso
            casella.codifica(in: &c)
        case .fortezza(let fatto): // la chiave del testo dice già di chi è e che cosa è accaduto
            fatto.casella.codifica(in: &c)
            switch fatto.che {
            case .occupata(let mancano), .tenuta(let mancano): c.intero(Int64(mancano))
            case .sortita(let contro): contro.codifica(in: &c)
            case .liberata, .presa, .bloccata, .sortitaImminente: break
            }
        }
    }
}

extension VoceRegistro: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        c.intero(Int64(numero))
        c.intero(Int64(giorno))
        fatto.codifica(in: &c)
    }
}

extension StatoCampagna {
    public func impronta() -> String {
        var c = CodificatoreCanonico()
        c.testo(mappa.identificatore)
        c.testo(mappa.formato)
        c.intero(mappa.griglia.righe)
        c.intero(mappa.griglia.colonne)
        c.intero(Int64(mappa.qualificazioni.count))
        for casella in mappa.qualificazioni.keys.sorted() {
            casella.codifica(in: &c)
            let q = mappa.qualificazioni[casella]!
            c.testo(q.terreno.rawValue)
            c.testo(q.strada.rawValue)
        }
        c.opzionale(mappa.strettoia) { cc, cella in cella.codifica(in: &cc) }
        mappa.quartierGeneraleGiocatore.codifica(in: &c)
        mappa.quartierGeneraleAvversario.codifica(in: &c)
        c.intero(giorno)
        c.intero(Int64(gruppi.count))
        for gruppo in gruppiOrdinati { gruppo.codifica(in: &c) }
        c.intero(prossimoIdGruppo)
        c.intero(prossimoIndiceNome)
        // Il registro è in ordine di accadimento, che è esso stesso un fatto: non
        // si riordina, come i contatti di battaglia (05 §2.9, RDA-55).
        c.intero(Int64(registro.count))
        for voce in registro { voce.codifica(in: &c) }
        c.intero(prossimoNumeroVoce)
        // Le forze nemiche e le strutture di rifornimento, ordinate per casella: due
        // stati con nemici o strutture in posti diversi si comportano in modo diverso
        // (il taglio e le zone ne dipendono).
        c.intero(Int64(forzeNemiche.count))
        for casella in forzeNemiche.sorted() { casella.codifica(in: &c) }
        c.intero(Int64(struttureDiRifornimento.count))
        for casella in struttureDiRifornimento.sorted() { casella.codifica(in: &c) }
        // La memoria di conoscenza, ordinata per parte e per casella: due partite con
        // ricordi diversi non sono lo stesso stato (l'età dell'informazione conta).
        for parte in Parte.allCases {
            let memoria = conoscenza[parte] ?? [:]
            c.testo(parte.rawValue)
            c.intero(Int64(memoria.count))
            for casella in memoria.keys.sorted() {
                casella.codifica(in: &c)
                c.intero(Int64(memoria[casella]!))
            }
        }
        // Le presunzioni dell'itinerario e la memoria per-formazione dell'ultima posizione
        // nota (incarico 19): due partite che deducono itinerari diversi non sono lo stesso
        // stato. OMESSE quando vuote — nessun esploratore che deduca — così che le partite
        // precedenti diano la stessa impronta al byte (come i gruppi armati sopra).
        if presunti.values.contains(where: { !$0.isEmpty }) {
            for parte in Parte.allCases {
                let insieme = presunti[parte] ?? []
                c.testo(parte.rawValue)
                c.intero(Int64(insieme.count))
                for casella in insieme.sorted() { casella.codifica(in: &c) }
            }
        }
        if ultimaPosizioneNota.values.contains(where: { !$0.isEmpty }) {
            for parte in Parte.allCases {
                let memoria = ultimaPosizioneNota[parte] ?? [:]
                c.testo(parte.rawValue)
                c.intero(Int64(memoria.count))
                for id in memoria.keys.sorted() {
                    c.intero(id.numero)
                    memoria[id]!.codifica(in: &c)
                }
            }
        }
        if studiati.values.contains(where: { !$0.isEmpty }) {
            for parte in Parte.allCases {
                let insieme = studiati[parte] ?? []
                c.testo(parte.rawValue)
                c.intero(Int64(insieme.count))
                for id in insieme.sorted() { c.intero(id.numero) }
            }
        }
        // Le imboscate scattate in attesa, nell'ordine in cui sono avvenute (un fatto di
        // gioco): due partite in cui un'imboscata è scattata o no non sono lo stesso stato.
        // Omesse quando nessuna è scattata, così che le partite precedenti restino identiche.
        if !imboscateInSospeso.isEmpty {
            c.intero(Int64(imboscateInSospeso.count))
            for i in imboscateInSospeso {
                i.casella.codifica(in: &c)
                c.testo(i.imboscante.rawValue)
                c.intero(i.intruso.numero)
                c.intero(Int64(i.giorno))
            }
        }
        // Le imboscate SCOPERTE dalla ricognizione, per parte e casella (incarico 21): due
        // partite in cui un'imboscata è scoperta o no non sono lo stesso stato (l'occultamento vi
        // dipende). Omesse quando nessuna scoperta, così che le partite senza scoperte restino
        // identiche al byte alle precedenti.
        if imboscateScoperte.values.contains(where: { !$0.isEmpty }) {
            for parte in Parte.allCases {
                let insieme = imboscateScoperte[parte] ?? []
                c.testo(parte.rawValue)
                c.intero(Int64(insieme.count))
                for casella in insieme.sorted() { casella.codifica(in: &c) }
            }
        }
        // Le battaglie in sospeso, nell'ordine in cui si sono innescate (incarico 24): due
        // partite in cui una battaglia è in sospeso o no non sono lo stesso stato — la campagna
        // vi è preclusa. Omesse quando nessuna è in sospeso, così che le partite che non arrivano
        // a uno scontro restino identiche al byte alle precedenti.
        if !battaglieInSospeso.isEmpty {
            c.intero(Int64(battaglieInSospeso.count))
            for b in battaglieInSospeso {
                c.testo(b.identificatore)
                b.casella.codifica(in: &c)
                c.intero(b.gruppoGiocatore.numero)
                c.intero(b.gruppoAvversario.numero)
                c.testo(b.primoOccupante.rawValue)
                c.testo(b.imboscante?.rawValue ?? "")
                c.intero(Int64(b.giorno))
                // La privazione (incarico 39): omessa per chi scende rifornito.
                if let giorni = b.privazioneGiocatore { c.testo("privazione_giocatore"); c.intero(Int64(giorni)) }
                if let giorni = b.privazioneAvversario { c.testo("privazione_avversario"); c.intero(Int64(giorni)) }
                if let marce = b.stanchezzaGiocatore { c.testo("stanchezza_giocatore"); c.intero(Int64(marce)) }
                if let marce = b.stanchezzaAvversario { c.testo("stanchezza_avversario"); c.intero(Int64(marce)) }
                if let riparo = b.riparoGiocatore { c.testo("riparo_giocatore"); c.testo(riparo.rawValue) }
                if let riparo = b.riparoAvversario { c.testo("riparo_avversario"); c.testo(riparo.rawValue) }
            }
        }
        // Il calendario e la conclusione (incarico 30): due campagne con calendari diversi, o una
        // conclusa e una no, non sono lo stesso stato. OMESSI quando nulli — le campagne di prova e
        // gli scenari di verifica — così che le partite precedenti diano la stessa impronta al byte.
        if let calendario {
            c.testo("calendario")
            c.intero(Int64(calendario.anno))
            c.intero(Int64(calendario.giornatePerStagione))
            // La giornata con cui il fronte si è aperto (incarico 38), soltanto quando non è la prima.
            if let prima = calendario.primaGiornata { c.testo("prima_giornata"); c.intero(Int64(prima)) }
        }
        if let conclusione {
            c.testo("conclusione")
            c.testo(conclusione.modo.rawValue)
            c.testo(conclusione.vincitore?.rawValue ?? "")
            c.intero(Int64(conclusione.giorno))
        }
        // Le regole con cui la campagna è nata (incarico 32): due campagne che si prendono in un numero
        // diverso di giornate non sono lo stesso stato. OMESSE quando nulle, come sopra.
        if let regole {
            c.testo("regole")
            c.intero(Int64(regole.giornatePerLaPresa))
            // L'edizione e l'ufficiale (incarico 37): omessi quando nulli, sicché le campagne nate prima
            // conservano l'impronta che avevano.
            if let edizione = regole.edizione { c.testo("edizione"); c.intero(Int64(edizione)) }
            if let ufficiale = regole.ufficiale { c.testo("ufficiale"); c.testo(ufficiale) }
            if let attaccante = regole.attaccante { c.testo("attaccante"); c.testo(attaccante.rawValue) }
            if let scorte = regole.scorte { c.testo("scorte_alla_nascita"); c.intero(Int64(scorte)) }
            if let seme = regole.semeDelMeteo { c.testo("seme_del_meteo"); c.testo(String(seme)) }
            if let giorni = regole.viveriAvversari { c.testo("viveri_avversari"); c.intero(Int64(giorni)) }
            if regole.inPatria == true { c.testo("in_patria") }
        }
        // Le occupazioni in corso, i quartieri generali presi e le fortezze, quando ce ne sono.
        if let occupazioni, !occupazioni.isEmpty {
            c.testo("occupazioni")
            c.intero(Int64(occupazioni.count))
            for o in occupazioni {
                o.casella.codifica(in: &c); c.testo(o.occupante.rawValue); c.intero(Int64(o.giornate))
            }
        }
        if let quartieriGeneraliPresi, !quartieriGeneraliPresi.isEmpty {
            c.testo("quartieri_generali_presi")
            c.intero(Int64(quartieriGeneraliPresi.count))
            for casella in quartieriGeneraliPresi { casella.codifica(in: &c) }
        }
        if let fortezze, !fortezze.isEmpty {
            c.testo("fortezze")
            c.intero(Int64(fortezze.count))
            for f in fortezze {
                f.casella.codifica(in: &c); c.testo(f.parte.rawValue)
                if let guarnigione = f.guarnigione {
                    c.testo("guarnigione"); c.intero(Int64(guarnigione.count))
                    for reparto in guarnigione { reparto.codifica(in: &c) }
                }
                if let giornate = f.giornatePerLaPresa { c.testo("presa_in"); c.intero(Int64(giornate)) }
                if let blocco = f.blocco { c.testo("blocco"); c.intero(Int64(blocco)) }
            }
        }
        // I nomi riservati e gli arrivi dalla patria (incarico 31): due campagne che differiscono
        // per i nomi che possono ancora assegnare, o per ciò che deve ancora arrivare, non sono lo
        // stesso stato. OMESSI quando nulli, come sopra.
        if let nomiRiservati {
            c.testo("nomi_riservati")
            c.intero(Int64(nomiRiservati.count))
            for nome in nomiRiservati { c.testo(nome) }
        }
        if let arriviInAttesa {
            c.testo("arrivi_in_attesa")
            c.intero(Int64(arriviInAttesa.count))
            for arrivo in arriviInAttesa {
                c.intero(Int64(arrivo.giorno)); c.testo(arrivo.nome)
                if let parte = arrivo.parte { c.testo(parte.rawValue) }
                if arrivo.chiamato == true { c.testo("chiamato") }
                c.intero(Int64(arrivo.composizione.count))
                for reparto in arrivo.composizione { reparto.codifica(in: &c) }
                switch arrivo.categoria {
                case .armato: c.testo("armato")
                case .ricognizione(let competenza):
                    c.testo("ricognizione"); c.intero(Int64(competenza))
                case .nonArmata(let carico, let sogliaProtezione):
                    c.testo("non_armata"); c.intero(Int64(carico)); c.intero(Int64(sogliaProtezione))
                }
            }
        }
        // I superstiti che rientrano in patria (incarico 34): due campagne che differiscono per gli uomini
        // che riporteranno al regno non sono lo stesso stato. OMESSI quando nulli, come sopra.
        if let rientratiInPatria {
            c.testo("rientrati_in_patria")
            c.intero(Int64(rientratiInPatria.count))
            for rientro in rientratiInPatria {
                c.testo(rientro.parte.rawValue); c.testo(rientro.nome)
                rientro.categoria.codifica(in: &c)
                c.intero(Int64(rientro.composizione.count))
                for reparto in rientro.composizione { reparto.codifica(in: &c) }
                if rientro.feriti == true { c.testo("feriti") }
            }
        }
        // La memoria dello stratega e la riserva avversaria (incarico 37): omesse quando nulle, come sopra.
        if let ricordiAvversari {
            c.testo("ricordi_avversari")
            c.intero(Int64(ricordiAvversari.count))
            for ricordo in ricordiAvversari.sorted(by: { $0.gruppo < $1.gruppo }) {
                c.intero(Int64(ricordo.gruppo.numero)); ricordo.casella.codifica(in: &c)
                c.intero(Int64(ricordo.giorno)); c.intero(ricordo.armata ? 1 : 0)
            }
        }
        if let riservaAvversaria {
            c.testo("riserva_avversaria")
            c.intero(Int64(riservaAvversaria.count))
            for nome in riservaAvversaria { c.testo(nome) }
        }
        // Il limite del calendario (incarico 38): un fronte bloccato e uno che non lo è non sono lo stesso
        // stato. Omesso quando nullo, come sopra.
        if let limiteDelGiorno { c.testo("limite_del_giorno"); c.intero(Int64(limiteDelGiorno)) }
        // I giorni delle scorte (incarico 40): omessi quando nulli, come sopra.
        if let scorte { c.testo("scorte"); c.intero(Int64(scorte)) }
        // Il meteo (incarico 41): il tempo, la previsione, e il punto a cui sono le estrazioni. Omesso quando nullo.
        if let guasti { c.testo("guasti"); c.testo(String(guasti.seme)); c.intero(Int64(guasti.estrazioni)) }
        if let meteo {
            c.testo("meteo")
            c.testo(String(meteo.caso.seme)); c.intero(Int64(meteo.caso.estrazioni))
            c.vero(meteo.piove); c.testo(meteo.domani?.rawValue ?? "")
        }
        // I gruppi riuniti oggi (incarico 41): ciò su cui l'avversario decide. Omessi quando nulli, come sopra.
        if let riunitiOggi {
            c.testo("riuniti_oggi")
            c.intero(Int64(riunitiOggi.count))
            for f in riunitiOggi {
                c.intero(f.gruppo.numero); f.casella.codifica(in: &c)
                c.vero(f.armata); c.vero(f.nascosta); c.vero(f.senzaProvviste)
            }
        }
        return SHA256.improntaEsadecimale(c.byte)
    }
}
