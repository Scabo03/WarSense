import Foundation
import Verifica

// Il guscio da riga di comando del programma di verifica (05 §12.1). Tutta la
// misura vive nella libreria Verifica, così che il fumo delle simulazioni sia
// collaudabile come qualunque altro bersaglio (05 §14.7, RDA-58).
//
// Uso:
//   swift run StrumentoVerifica
//   swift run StrumentoVerifica --valori <cartella> --scenari <cartella> --uscita <cartella> --fumo
//   swift run StrumentoVerifica --scenari-campagna <cartella> | --senza-campagna
//   swift run -c release StrumentoVerifica --frequenza-battaglie <partite> [--giornate-massime <n>] [--uscita <cartella>]
//     la misura della frequenza delle battaglie (incarico 29): <partite> partite intere per formato e per
//     condotta del giocatore, sugli scenari del gioco; scrive i dati grezzi (una riga JSON per partita)
//     e il riepilogo per formato e condotta.
//   swift run -c release StrumentoVerifica --regno <partite> [--anni <n>] [--uscita <cartella>]
//     il banco del regno (incarico 30): <partite> partite di <n> anni per condotta del giocatore, con la
//     campagna dell'anno giocata fino alla sua conclusione e l'inverno; scrive i dati grezzi (una riga
//     JSON per anno) e il riepilogo per condotta e per fronte.
//   … --frequenza-battaglie e --regno con --tattico-pari
//   … --regno con --senza-avversari: il banco senza i regni avversari, com'era fino alla build 33
//     il tattico che al banco gioca per il giocatore non si arrende a metà delle perdite, come non si
//     arrende quello dell'avversario (incarico 32).
//   swift run -c release StrumentoVerifica --duelli [--uscita <cartella>]
//     lo squilibrio fra le mappe (incarico 32): i duelli fra le composizioni degli scenari e le loro
//     varianti, nei due ordini d'azione e con gli eserciti scambiati; una riga JSON per duello e la tabella.

//   swift run -c release StrumentoVerifica --battaglie <casi.jsonl> --uscita <esiti.jsonl>
//   swift run -c release StrumentoVerifica --corse --profili <file> --piano <file> --uscita <cartella>
//     il motore delle corse del bilanciamento (incarico 36): ogni profilo del piano per ogni seme, e ogni
//     ramo di ogni bivio, per gli anni del piano; scrive i dati grezzi, una riga JSON per anno. Lo si lancia
//     di norma da `scripts/bilanciamento.py`, che ne ricava il rapporto e il confronto con la linea di base.
//   swift run -c release StrumentoVerifica --specchio <campagne> [--mappe a,b,c] --uscita <cartella>
//     lo specchio (incarico 36): campagne a forze pari e a condotta pari sulle mappe dei fronti — o su
//     quelle indicate —, per dire se una mappa è vinta o persa in partenza.

var cartellaValori = Ambiente.valoriDiFabbrica
var cartellaScenari = Ambiente.scenariDiFabbrica
var cartellaScenariCampagna: URL? = Ambiente.scenariCampagnaDiFabbrica
var cartellaUscita: URL?
var fumo = false
var partiteFrequenza: Int?
var giornateMassime = 365
var partiteRegno: Int?
var duelli = false
var tatticoPari = false
var senzaAvversari = false
var anniRegno = 5
var corse = false
var fileDeiProfili: URL?
var fileDelPiano: URL?
var campagneASpecchio: Int?
var mappeDelloSpecchio: [String] = []
var profiloDellaTraccia: String?
var semeDellaTraccia: UInt64 = 0
var mappaDellaTracciaASpecchio: String?
var partitaAvanti: PartitaAvanti.Situazione?

var casiDiBattaglia: URL?
var argomenti = Array(CommandLine.arguments.dropFirst())
while let argomento = argomenti.first {
    argomenti.removeFirst()
    switch argomento {
    case "--valori":
        guard let valore = argomenti.first else { break }
        argomenti.removeFirst()
        cartellaValori = URL(fileURLWithPath: valore)
    case "--scenari":
        guard let valore = argomenti.first else { break }
        argomenti.removeFirst()
        cartellaScenari = URL(fileURLWithPath: valore)
    case "--uscita":
        guard let valore = argomenti.first else { break }
        argomenti.removeFirst()
        cartellaUscita = URL(fileURLWithPath: valore)
    case "--scenari-campagna":
        guard let valore = argomenti.first else { break }
        argomenti.removeFirst()
        cartellaScenariCampagna = URL(fileURLWithPath: valore)
    case "--senza-campagna":
        cartellaScenariCampagna = nil
    case "--fumo":
        fumo = true
    case "--frequenza-battaglie":
        guard let valore = argomenti.first, let n = Int(valore) else { break }
        argomenti.removeFirst()
        partiteFrequenza = n
    case "--giornate-massime":
        guard let valore = argomenti.first, let n = Int(valore) else { break }
        argomenti.removeFirst()
        giornateMassime = n
    case "--regno":
        guard let valore = argomenti.first, let n = Int(valore) else { break }
        argomenti.removeFirst()
        partiteRegno = n
    case "--duelli":
        duelli = true
    case "--tattico-pari":
        tatticoPari = true
    case "--senza-avversari":
        // Il banco del regno com'era fino alla build 33: nessun regno avversario (incarico 33).
        senzaAvversari = true
    case "--battaglie":
        guard let valore = argomenti.first else { break }
        argomenti.removeFirst()
        casiDiBattaglia = URL(fileURLWithPath: valore)
    case "--corse":
        corse = true
    case "--profili":
        guard let valore = argomenti.first else { break }
        argomenti.removeFirst()
        fileDeiProfili = URL(fileURLWithPath: valore)
    case "--piano":
        guard let valore = argomenti.first else { break }
        argomenti.removeFirst()
        fileDelPiano = URL(fileURLWithPath: valore)
    case "--specchio":
        guard let valore = argomenti.first, let n = Int(valore) else { break }
        argomenti.removeFirst()
        campagneASpecchio = n
    case "--traccia":
        // --traccia <profilo> [--seme n] [--anni n] --profili <file>: una corsa sola, scritta riga per riga.
        guard let valore = argomenti.first else { break }
        argomenti.removeFirst()
        profiloDellaTraccia = valore
    case "--traccia-specchio":
        // --traccia-specchio <mappa> [--seme n]: una campagna a specchio sola, scritta riga per riga.
        guard let valore = argomenti.first else { break }
        argomenti.removeFirst()
        mappaDellaTracciaASpecchio = valore
    case "--partita-avanti":
        // --partita-avanti <assedio|secondo_regno|patria|regno_lontano|macchine|partita_compiuta> [--traccia <profilo>] [--seme n] [--anni n] --profili <file> --uscita <cartella>:
        // uno slot del regno già avanti, giocato dal motore (incarico 42).
        guard let valore = argomenti.first.flatMap(PartitaAvanti.Situazione.init(rawValue:)) else { break }
        argomenti.removeFirst()
        partitaAvanti = valore
    case "--seme":
        guard let valore = argomenti.first, let n = UInt64(valore) else { break }
        argomenti.removeFirst()
        semeDellaTraccia = n
    case "--mappe":
        guard let valore = argomenti.first else { break }
        argomenti.removeFirst()
        mappeDelloSpecchio = valore.split(separator: ",").map(String.init)
    case "--anni":
        guard let valore = argomenti.first, let n = Int(valore) else { break }
        argomenti.removeFirst()
        anniRegno = n
    default:
        FileHandle.standardError.write(Data(("verifica.argomento_ignoto=" + argomento + "\n").utf8))
        exit(2)
    }
}

if corse {
    do {
        guard let fileDeiProfili, let fileDelPiano, let cartellaUscita else {
            FileHandle.standardError.write(Data("verifica.corse_senza_profili_piano_o_uscita\n".utf8))
            exit(2)
        }
        let riepilogo = try CorseDaRigaDiComando.esegui(cartellaValori: cartellaValori, profili: fileDeiProfili,
                                                        piano: fileDelPiano, uscita: cartellaUscita)
        print(riepilogo.testo)
        exit(riepilogo.errori.isEmpty ? 0 : 1)
    } catch {
        FileHandle.standardError.write(Data(("verifica.errore=\(error)\n").utf8))
        exit(1)
    }
}

if let casiDiBattaglia {
    do {
        guard let cartellaUscita else {
            FileHandle.standardError.write(Data("verifica.battaglie_senza_uscita\n".utf8))
            exit(2)
        }
        let quante = try BancoDelleBattaglie(cartellaValori: cartellaValori).esegui(casi: casiDiBattaglia, uscita: cartellaUscita)
        print("battaglie=\(quante)")
        exit(0)
    } catch {
        FileHandle.standardError.write(Data(("verifica.errore=\(error)\n").utf8))
        exit(1)
    }
}

if let partitaAvanti {
    do {
        guard let fileDeiProfili, let cartellaUscita else {
            FileHandle.standardError.write(Data("verifica.partita_avanti_senza_profili_o_uscita\n".utf8))
            exit(2)
        }
        print(try PartitaAvanti.scrivi(partitaAvanti, cartellaValori: cartellaValori, profili: fileDeiProfili,
                                       profilo: profiloDellaTraccia ?? "metodico", daSeme: semeDellaTraccia,
                                       anni: max(anniRegno, 15), uscita: cartellaUscita))
        exit(0)
    } catch {
        FileHandle.standardError.write(Data(("verifica.errore=\(error)\n").utf8))
        exit(1)
    }
}

if let profilo = profiloDellaTraccia {
    do {
        guard let fileDeiProfili else {
            FileHandle.standardError.write(Data("verifica.traccia_senza_profili\n".utf8))
            exit(2)
        }
        print(try TracciaDaRigaDiComando.esegui(cartellaValori: cartellaValori, profili: fileDeiProfili,
                                                profilo: profilo, seme: semeDellaTraccia, anni: anniRegno))
        exit(0)
    } catch {
        FileHandle.standardError.write(Data(("verifica.errore=\(error)\n").utf8))
        exit(1)
    }
}

if let mappa = mappaDellaTracciaASpecchio {
    do {
        print(try SpecchioDaRigaDiComando.traccia(cartellaValori: cartellaValori, mappa: mappa, seme: semeDellaTraccia))
        exit(0)
    } catch {
        FileHandle.standardError.write(Data(("verifica.errore=\(error)\n").utf8))
        exit(1)
    }
}

if let campagne = campagneASpecchio {
    do {
        guard let cartellaUscita else {
            FileHandle.standardError.write(Data("verifica.specchio_senza_uscita\n".utf8))
            exit(2)
        }
        print(try SpecchioDaRigaDiComando.esegui(cartellaValori: cartellaValori, campagne: campagne,
                                                 mappe: mappeDelloSpecchio, uscita: cartellaUscita))
        exit(0)
    } catch {
        FileHandle.standardError.write(Data(("verifica.errore=\(error)\n").utf8))
        exit(1)
    }
}

if let partite = partiteFrequenza {
    do {
        let rapporto = try FrequenzaBattaglieDaRigaDiComando.esegui(
            cartellaValori: cartellaValori, partite: partite, giornateMassime: giornateMassime, tatticoPari: tatticoPari)
        if let cartellaUscita {
            try FileManager.default.createDirectory(at: cartellaUscita, withIntermediateDirectories: true)
            try rapporto.grezzi.write(to: cartellaUscita.appendingPathComponent("frequenza-battaglie.jsonl"),
                                      atomically: true, encoding: .utf8)
            try rapporto.testo.write(to: cartellaUscita.appendingPathComponent("frequenza-battaglie.txt"),
                                     atomically: true, encoding: .utf8)
        }
        print(rapporto.testo)
        exit(0)
    } catch {
        FileHandle.standardError.write(Data(("verifica.errore=\(error)\n").utf8))
        exit(1)
    }
}

if let partite = partiteRegno {
    do {
        let rapporto = try BancoRegnoDaRigaDiComando.esegui(cartellaValori: cartellaValori,
                                                            partite: partite, anni: anniRegno, tatticoPari: tatticoPari,
                                                            conGliAvversari: !senzaAvversari)
        if let cartellaUscita {
            try FileManager.default.createDirectory(at: cartellaUscita, withIntermediateDirectories: true)
            try rapporto.grezzi.write(to: cartellaUscita.appendingPathComponent("banco-del-regno.jsonl"),
                                      atomically: true, encoding: .utf8)
            try rapporto.testo.write(to: cartellaUscita.appendingPathComponent("banco-del-regno.txt"),
                                     atomically: true, encoding: .utf8)
            if !rapporto.campioneDiNotizie.isEmpty {
                try rapporto.campioneDiNotizie.write(to: cartellaUscita.appendingPathComponent("notizie-campione.jsonl"),
                                                     atomically: true, encoding: .utf8)
            }
        }
        print(rapporto.testo)
        exit(0)
    } catch {
        FileHandle.standardError.write(Data(("verifica.errore=\(error)\n").utf8))
        exit(1)
    }
}

if duelli {
    do {
        let rapporto = try DuelliDaRigaDiComando.esegui(cartellaValori: cartellaValori)
        if let cartellaUscita {
            try FileManager.default.createDirectory(at: cartellaUscita, withIntermediateDirectories: true)
            try rapporto.grezzi.write(to: cartellaUscita.appendingPathComponent("duelli.jsonl"), atomically: true, encoding: .utf8)
            try rapporto.testo.write(to: cartellaUscita.appendingPathComponent("duelli.txt"), atomically: true, encoding: .utf8)
        }
        print(rapporto.testo)
        exit(0)
    } catch {
        FileHandle.standardError.write(Data(("verifica.errore=\(error)\n").utf8))
        exit(1)
    }
}

do {
    let programma = ProgrammaDiVerifica(cartellaValori: cartellaValori,
                                        cartellaScenari: cartellaScenari,
                                        cartellaScenariCampagna: cartellaScenariCampagna,
                                        fumo: fumo)
    let rapporto = try programma.esegui()
    if let cartellaUscita {
        try rapporto.scrivi(in: cartellaUscita)
        print("verifica.uscita=" + cartellaUscita.path)
    } else {
        print(rapporto.testo)
    }
} catch {
    FileHandle.standardError.write(Data(("verifica.errore=\(error)\n").utf8))
    exit(1)
}
