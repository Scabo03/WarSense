#!/usr/bin/env python3
"""Le corse lunghe di una sessione — collaudo, sessioni sul simulatore, banchi — avviate, elencate e fermate
dai loro IDENTIFICATIVI DI PROCESSO, registrati all'avvio (incarico 33).

Perché esiste. Sulla stessa macchina girano altri progetti con le loro corse (`xcodebuild`, `swift`,
simulatori): fermare una corsa cercandola per nome o per riga di comando può fermare quella di un altro.
Qui una corsa si ferma soltanto se l'ha avviata questo script, e soltanto se il processo registrato è
ancora QUEL processo.

Uso:
  scripts/corse.py avvia <nome> -- <comando> [argomenti…]   avvia in sottofondo e registra
  scripts/corse.py elenca                                    le corse registrate, vive o finite
  scripts/corse.py ferma <nome>                              ferma quella corsa, e i processi che ha generato
  scripts/corse.py ferma --tutte                             ferma tutte le corse registrate

Il registro sta in `.corse/` nella radice del progetto (non versionata): un file per corsa, col numero di
processo, il gruppo di processi, l'istante d'avvio letto dal sistema, il comando e il file dell'uscita.

IL CANCELLO. `ferma` RIFIUTA, con uscita 3 e senza toccare nulla, quando il numero di processo registrato
appartiene oggi a un processo avviato in un altro istante: il sistema riusa i numeri, e quel processo non è
la corsa registrata. Una corsa già finita si toglie dal registro senza fermare nulla.
"""
import json, os, signal, subprocess, sys, time

RADICE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REGISTRO = os.path.join(RADICE, '.corse')


def avvio_di(pid):
    """L'istante in cui il sistema dice avviato quel processo; stringa vuota se non esiste."""
    r = subprocess.run(['ps', '-o', 'lstart=', '-p', str(pid)], capture_output=True, text=True)
    return r.stdout.strip()


def scheda(nome):
    return os.path.join(REGISTRO, nome + '.json')


def leggi(nome):
    with open(scheda(nome), encoding='utf-8') as f:
        return json.load(f)


def nomi():
    if not os.path.isdir(REGISTRO):
        return []
    return sorted(f[:-5] for f in os.listdir(REGISTRO) if f.endswith('.json'))


def stato(corsa):
    """«viva» se il processo registrato è ancora quello; «finita» se non c'è più; «altrui» se quel numero
    di processo è oggi di un processo avviato in un altro istante."""
    adesso = avvio_di(corsa['pid'])
    if not adesso:
        return 'finita'
    return 'viva' if adesso == corsa['avvio'] else 'altrui'


def avvia(nome, comando):
    if not nome or '/' in nome or nome.startswith('-'):
        sys.exit('corse: il nome della corsa non è valido')
    os.makedirs(REGISTRO, exist_ok=True)
    if os.path.exists(scheda(nome)) and stato(leggi(nome)) == 'viva':
        print(f'corse: «{nome}» è già in corso (processo {leggi(nome)["pid"]}): fermala prima, o dalle un altro nome')
        sys.exit(2)
    uscita = os.path.join(REGISTRO, nome + '.uscita.txt')
    with open(uscita, 'w') as registro:
        # Un gruppo di processi proprio: fermare la corsa ferma anche ciò che ha generato, e nient'altro.
        processo = subprocess.Popen(comando, cwd=os.getcwd(), stdout=registro, stderr=subprocess.STDOUT,
                                    stdin=subprocess.DEVNULL, start_new_session=True)
    # L'istante d'avvio si legge dal sistema, non dall'orologio di questo script: è ciò che `ferma` confronta.
    for _ in range(50):
        istante = avvio_di(processo.pid)
        if istante:
            break
        time.sleep(0.02)
    with open(scheda(nome), 'w', encoding='utf-8') as f:
        json.dump({'nome': nome, 'pid': processo.pid, 'gruppo': os.getpgid(processo.pid) if istante else processo.pid,
                   'avvio': istante, 'comando': comando, 'uscita': uscita, 'cartella': os.getcwd()},
                  f, ensure_ascii=False, indent=1)
    print(f'corse: «{nome}» avviata, processo {processo.pid}; uscita in {uscita}')


def elenca():
    tutte = nomi()
    if not tutte:
        print('corse: nessuna corsa registrata')
        return
    for nome in tutte:
        corsa = leggi(nome)
        print(f'{nome}: {stato(corsa)}, processo {corsa["pid"]}, avviata {corsa["avvio"]}: {" ".join(corsa["comando"])}')


def ferma(nome):
    """Ferma la corsa. Restituisce 0 se fermata o già finita, 3 se rifiutata, 4 se non registrata."""
    if not os.path.exists(scheda(nome)):
        print(f'corse: «{nome}» non è registrata: non fermo nulla che non ho avviato io')
        return 4
    corsa = leggi(nome)
    com_e = stato(corsa)
    if com_e == 'altrui':
        print(f'corse: RIFIUTO di fermare «{nome}»: il processo {corsa["pid"]} oggi è stato avviato '
              f'«{avvio_di(corsa["pid"])}», quello registrato «{corsa["avvio"]}». Non è la corsa che ho avviato io: non lo tocco.')
        return 3
    if com_e == 'finita':
        os.remove(scheda(nome))
        print(f'corse: «{nome}» era già finita; tolta dal registro')
        return 0
    try:
        os.killpg(corsa['gruppo'], signal.SIGTERM)
    except ProcessLookupError:
        pass
    for _ in range(100):
        if stato(corsa) != 'viva':
            break
        time.sleep(0.1)
    else:
        try:
            os.killpg(corsa['gruppo'], signal.SIGKILL)
        except ProcessLookupError:
            pass
        time.sleep(0.3)
    if stato(corsa) == 'viva':
        print(f'corse: «{nome}» non si è fermata (processo {corsa["pid"]})')
        return 5
    os.remove(scheda(nome))
    print(f'corse: «{nome}» fermata (processo {corsa["pid"]} e il suo gruppo)')
    return 0


def main(argomenti):
    if len(argomenti) >= 4 and argomenti[0] == 'avvia' and argomenti[2] == '--':
        avvia(argomenti[1], argomenti[3:])
        return 0
    if argomenti == ['elenca']:
        elenca()
        return 0
    if len(argomenti) == 2 and argomenti[0] == 'ferma':
        if argomenti[1] == '--tutte':
            return max([ferma(nome) for nome in nomi()] or [0])
        return ferma(argomenti[1])
    print(__doc__)
    return 64


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
