import Foundation
import Dati

// L'impronta canonica dello stato del regno (05 §2.9): codifica dedicata, campi nell'ordine
// dichiarato, interi a lunghezza fissa, opzionali con marcatore. Due stati che si comportano in
// modo diverso devono dare byte diversi; mai la codifica JSON generica.

extension Riserve: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        for risorsa in Risorsa.allCases { c.intero(Int64(self[risorsa])) }
    }
}

extension CategoriaFormazione: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        switch self {
        case .armato: c.testo("armato")
        case .ricognizione(let competenza):
            c.testo("ricognizione"); c.intero(Int64(competenza))
        case .nonArmata(let carico, let sogliaProtezione):
            c.testo("non_armata"); c.intero(Int64(carico)); c.intero(Int64(sogliaProtezione))
        }
    }
}

extension ForzeDelRegno: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        switch self {
        case .sciami(let formazioni, let prossimoNome):
            c.testo("sciami")
            // L'ordine delle formazioni è un fatto di gioco: è quello in cui partono per il fronte.
            c.intero(Int64(formazioni.count))
            for formazione in formazioni {
                c.testo(formazione.nome)
                formazione.categoria.codifica(in: &c)
                c.intero(Int64(formazione.composizione.count))
                for reparto in formazione.composizione { reparto.codifica(in: &c) }
                c.vero(formazione.inPatria)
                c.testo(formazione.arrivo?.rawValue ?? "")
                // Il fronte su cui la formazione è (incarico 38), soltanto quando è su un fronte: chi è in
                // patria conserva l'impronta di prima.
                if let fronte = formazione.fronte { c.testo("sul_fronte"); c.testo(fronte) }
            }
            c.intero(Int64(prossimoNome))
        }
    }
}

extension BersaglioMilitare: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        c.testo(unita); c.intero(Int64(elemento))
    }
}

extension ElementoDelleForze: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        c.testo(unita); reparto.codifica(in: &c)
    }
}

extension IngressoNelleForze: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        c.testo(unita); categoria.codifica(in: &c)
        c.intero(Int64(composizione.count))
        for reparto in composizione { reparto.codifica(in: &c) }
        c.testo(arrivo.rawValue); c.vero(confluite)
    }
}

extension EffettoMilitare: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        c.testo(gancio)
        switch self {
        case .reclutaReparto(let archetipo, let atomi):
            c.testo(archetipo); c.intero(Int64(atomi))
        case .miglioraReparto(let miglioramento), .mantieniMiglioramento(let miglioramento):
            c.testo(miglioramento)
        case .acquisisci(let acquisizione):
            c.testo(acquisizione)
        case .costruisci(let opera):
            c.testo(opera.rawValue)
        }
    }
}

extension EsitoCampagna: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        c.testo(fronte); c.intero(Int64(anno)); c.testo(modo.rawValue)
        c.testo(vincitore?.rawValue ?? "")
        c.intero(Int64(giornate)); c.intero(Int64(battaglieVinte)); c.intero(Int64(battagliePerse))
        superstiti.codifica(in: &c)
        // I superstiti avversari e la conoscenza del fronte (incarico 33) entrano nell'impronta soltanto
        // quando ci sono, sicché l'esito di una campagna senza regno avversario conserva la propria.
        if let superstitiAvversari {
            c.testo("avversari"); superstitiAvversari.codifica(in: &c)
            (conoscenza ?? .nessuna).codifica(in: &c)
        }
        // Gli uomini rientrati dai gruppi che non formavano più uno sciame (incarico 34), soltanto quando ci sono.
        if let rientratiInPatria {
            c.testo("rientrati_in_patria"); c.intero(Int64(rientratiInPatria.count))
            for rientro in rientratiInPatria { rientro.codifica(in: &c) }
        }
        // La riserva avversaria che torna (incarico 37) e il territorio preso senza difesa (incarico 38),
        // soltanto quando ci sono.
        if let riservaAvversaria { c.testo("riserva_avversaria"); riservaAvversaria.codifica(in: &c) }
        if let senzaDifesa { c.testo("senza_difesa"); c.vero(senzaDifesa) }
    }
}

extension RientroNelleForze: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        c.testo(unita)
        c.intero(Int64(composizione.count))
        for reparto in composizione { reparto.codifica(in: &c) }
        c.testo(accoltaDa ?? "")
        if feriti == true { c.testo("feriti") } // incarico 41: omesso per i superstiti
    }
}

extension ConoscenzaDelFronte: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        c.intero(Int64(penetrazione)); c.vero(conquista); c.intero(Int64(ricognizione)); c.intero(Int64(torri))
    }
}

extension Notizia: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        c.testo(fronte); c.intero(Int64(arrivo)); c.intero(Int64(punti)); c.intero(Int64(livello))
        c.intero(Int64(misura.minimo)); c.intero(Int64(misura.massimo))
        c.opzionale(unita) { cc, u in cc.intero(Int64(u.minimo)); cc.intero(Int64(u.massimo)) }
    }
}

extension FattoDiPatria: CodificabileCanonico {
    public func codifica(in c: inout CodificatoreCanonico) {
        switch self {
        case .campagnaConclusa(let fronte, let modo, let vincitore):
            c.testo("campagna_conclusa"); c.testo(fronte); c.testo(modo.rawValue)
            c.testo(vincitore?.rawValue ?? "")
        case .invernoCominciato:
            c.testo("inverno_cominciato")
        case .acquisizioneCompiuta(let acquisizione, let dellAvversario):
            c.testo(acquisizione); c.vero(dellAvversario)
        case .operaCompiuta(let opera, let territorio, let dellAvversario):
            c.testo("opera_compiuta"); c.testo(opera.rawValue); c.testo(territorio); c.vero(dellAvversario)
        case .miglioramentoDato(let migliorato):
            c.testo("miglioramento_dato"); migliorato.codifica(in: &c)
        case .primaveraCominciata(let eccedenzaPerduta):
            c.testo("primavera_cominciata"); c.vero(eccedenzaPerduta)
        case .mantenimentoPrelevato(let quota):
            c.testo("mantenimento_prelevato"); quota.codifica(in: &c)
        case .elementoSciolto(let sciolto):
            c.testo("elemento_sciolto"); sciolto.codifica(in: &c)
        case .recluteEntrate(let ingresso):
            c.testo("reclute_entrate"); ingresso.codifica(in: &c)
        case .miglioramentoPerduto(let perduto):
            c.testo("miglioramento_perduto"); perduto.codifica(in: &c)
        case .notiziaArrivata(let notizia):
            c.testo("notizia_arrivata"); notizia.codifica(in: &c)
        case .superstitiRientrati(let rientro):
            c.testo("superstiti_rientrati"); rientro.codifica(in: &c)
        case .unitaAccorpata(let rientro):
            c.testo("unita_accorpata"); rientro.codifica(in: &c)
        case .territorioPreso(let territorio):
            c.testo("territorio_preso"); c.testo(territorio)
        case .territorioPerduto(let territorio):
            c.testo("territorio_perduto"); c.testo(territorio)
        case .fronteApertoDallAvversario(let territorio):
            c.testo("fronte_aperto_dall_avversario"); c.testo(territorio)
        case .faseCominciata(let fase):
            c.testo("fase_cominciata"); c.testo(fase.rawValue)
        case .regnoConfinante(let regno):
            c.testo("regno_confinante"); c.testo(regno)
        case .regnoLontano(let regno, let noto, let ambito):
            c.testo("regno_lontano"); c.testo(regno); c.testo(noto.rawValue); c.opzionale(ambito) { cc, a in cc.testo(a.rawValue) }
        case .partitaCompiuta:
            c.testo("partita_compiuta")
        case .regnoAvversarioVinto:
            c.testo("regno_avversario_vinto")
        case .territorioSenzaDifesa(let territorio):
            c.testo("territorio_senza_difesa"); c.testo(territorio)
        }
    }
}

extension StatoRegno {
    /// L'impronta canonica dello stato: SHA-256 sulla codifica canonica (05 §2.9).
    public func impronta() -> String {
        var c = CodificatoreCanonico()
        codifica(in: &c)
        return SHA256.improntaEsadecimale(c.byte)
    }

    /// La codifica canonica dello stato. Il regno avversario e le notizie (incarico 33) vi entrano in
    /// coda e soltanto quando ci sono: uno stato che non ne ha conserva l'impronta di prima.
    func codifica(in c: inout CodificatoreCanonico) {
        c.intero(Int64(anno))
        switch momento {
        case .operativo: c.testo("operativo")
        case .inverno(let stazione): c.testo("inverno"); c.intero(Int64(stazione))
        }
        c.testo(fase.rawValue)
        riserve.codifica(in: &c)
        entrataDellAnno.codifica(in: &c)
        forze.codifica(in: &c)
        switch campagna {
        case .nonAperta: c.testo("non_aperta")
        case .aperta(let fronte): c.testo("aperta"); c.testo(fronte)
        case .conclusa(let esito): c.testo("conclusa"); esito.codifica(in: &c)
        }
        // I FRONTI DELL'ANNO (incarico 38), in coda al fronte «di adesso» e soltanto quando dicono di più di
        // esso: più d'uno, uno aperto dall'avversario, o uno aperto dopo la prima giornata. Un regno con un
        // fronte solo per anno, aperto dal giocatore alla prima giornata, conserva l'impronta di prima.
        if frontiDellAnno.count > 1 || frontiDellAnno.contains(where: { $0.attaccante != .giocatore || $0.giornoDiApertura != 1 }) {
            c.testo("fronti"); c.intero(Int64(frontiDellAnno.count))
            for fronte in frontiDellAnno {
                c.testo(fronte.territorio); c.testo(fronte.attaccante.rawValue); c.intero(Int64(fronte.giornoDiApertura))
                c.opzionale(fronte.esito) { cc, esito in esito.codifica(in: &cc) }
            }
        }
        if let territoriPresi {
            c.testo("territori"); c.intero(Int64(territoriPresi.count))
            for territorio in territoriPresi { c.testo(territorio) }
        }
        if let difficolta { c.testo("difficolta"); c.testo(difficolta) }
        if let scorteComprate { c.testo("scorte"); c.intero(Int64(scorteComprate)) }
        if let acquisizioni {
            c.testo("acquisizioni"); c.intero(Int64(acquisizioni.count))
            for acquisizione in acquisizioni { c.testo(acquisizione) }
        }
        if let edizione { c.testo("edizione"); c.intero(Int64(edizione)) }
        if let regniVinti { c.testo("regni_vinti"); c.intero(Int64(regniVinti)) }
        if let specializzazione { c.testo("specializzazione"); c.testo(specializzazione.rawValue) }
        if let notoDelLontano { c.testo("noto_del_lontano"); c.testo(notoDelLontano.rawValue) }
        if let opere {
            c.testo("opere"); c.intero(Int64(opere.count))
            for costruita in opere { c.testo(costruita.opera.rawValue); c.testo(costruita.territorio) }
        }
        // I lavori, nell'ordine in cui sono stati ordinati: è l'ordine in cui si annullano.
        c.intero(Int64(lavori.count))
        for lavoro in lavori {
            c.testo(lavoro.voce); lavoro.costo.codifica(in: &c)
            c.intero(Int64(lavoro.stazione)); lavoro.effetto.codifica(in: &c)
            c.testo(lavoro.pronto.rawValue)
            c.opzionale(lavoro.bersaglio) { cc, b in b.codifica(in: &cc) }
        }
        // Il registro è in ordine di accadimento, che è esso stesso un fatto (RDA-55).
        c.intero(Int64(registro.count))
        for voce in registro {
            c.intero(Int64(voce.numero)); c.intero(Int64(voce.anno)); c.testo(voce.stagione.rawValue)
            voce.fatto.codifica(in: &c)
        }
        c.intero(Int64(prossimoNumeroVoce))
        // Il mantenimento prelevato e ciò che ha sciolto in questo inverno: è ciò che la prima
        // schermata dichiara, e due inverni che dichiarano cose diverse non sono lo stesso stato.
        mantenimento.codifica(in: &c)
        c.intero(Int64(sciolti.count))
        for sciolto in sciolti { sciolto.codifica(in: &c) }
        if let avversario = regnoAvversario {
            c.testo("avversario")
            avversario.regno.codifica(in: &c)
            c.intero(Int64(avversario.presidi.count))
            for nome in avversario.presidi.keys.sorted() { c.testo(nome); c.testo(avversario.presidi[nome]!) }
            c.intero(Int64(avversario.conoscenza.count))
            for fronte in avversario.conoscenza.keys.sorted() {
                c.testo(fronte); avversario.conoscenza[fronte]!.codifica(in: &c)
            }
            // La riserva su un fronte e il regno vinto (incarico 38), soltanto quando ci sono.
            if let fronte = avversario.riservaSulFronte {
                c.testo("riserva_sul_fronte"); c.testo(fronte)
                c.intero(Int64(avversario.riservaPartita?.count ?? 0))
                for nome in avversario.riservaPartita ?? [] { c.testo(nome) }
            }
            if avversario.eVinto { c.testo("vinto") }
            if let quale = avversario.identificatore { c.testo("quale_regno"); c.testo(quale) }
        }
        if !notizie.isEmpty {
            c.testo("notizie"); c.intero(Int64(notizie.count))
            for notizia in notizie { notizia.codifica(in: &c) }
        }
    }
}
