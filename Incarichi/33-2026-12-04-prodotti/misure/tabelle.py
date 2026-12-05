#!/usr/bin/env python3
"""Le tabelle dell'incarico 33, dai dati grezzi dei due banchi (una riga JSON per anno o per partita).

Per ogni stadio e per ciascuno dei due tattici:
  - banco del regno, per condotta e per fronte: campagne vinte, perse e interrotte dall'inverno; prese del
    quartier generale e annientamenti nei due versi; battaglie combattute, vinte e perse; battaglie che non
    finiscono (anni fermi); anni con violazioni degli invarianti;
  - misura della frequenza, per mappa e per condotta: battaglie combattute, vinte e perse; uscite per stallo;
    battaglie senza un colpo; partite ferme.

Strumento che produce i dati: StrumentoVerifica (--regno 200 --anni 5; --frequenza-battaglie 200
--giornate-massime 730; ciascuno anche con --tattico-pari). Uso: python3 tabelle.py [cartella delle misure]"""
import json, os, sys, collections
QUI = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.abspath(__file__))
STADI = ['0-prima', '1-dopo-il-passo', '2-con-gli-assetti', '3-con-il-riordino', '4-con-il-regno-avversario']
CONDOTTE = ['competente', 'prudente', 'mirata']

def righe(percorso):
    if not os.path.exists(percorso): return None
    return [json.loads(r) for r in open(percorso) if r.strip()]

def regno(stadio, banco):
    dati = righe(os.path.join(QUI, stadio, banco, 'banco-del-regno.jsonl'))
    if dati is None: return
    print(f'\n== {stadio} / {banco}: campagne e battaglie per condotta e per fronte ({len(dati)} anni)')
    print('condotta   | fronte        | anni | vinte | perse | interr. | prese gioc. | prese avv. | annient. gioc. | annient. avv. | battaglie | vinte | perse | ferme | con violazioni')
    for condotta in CONDOTTE:
        fronti = sorted({d['fronte'] for d in dati if d['condotta'] == condotta})
        for fronte in fronti + ['tutti']:
            g = [d for d in dati if d['condotta'] == condotta and (fronte == 'tutti' or d['fronte'] == fronte)]
            def conta(modo, chi): return sum(1 for d in g if d['conclusione'] == modo and d.get('vincitore') == chi)
            print(f"{condotta:10} | {fronte:13} | {len(g):4} | {sum(1 for d in g if d.get('vincitore')=='giocatore'):5} | "
                  f"{sum(1 for d in g if d.get('vincitore')=='avversario'):5} | {sum(1 for d in g if d['conclusione']=='inverno'):7} | "
                  f"{conta('presa','giocatore'):11} | {conta('presa','avversario'):10} | {conta('annientamento','giocatore'):14} | "
                  f"{conta('annientamento','avversario'):13} | {sum(d['battaglie'] for d in g):9} | {sum(d['vinte'] for d in g):5} | "
                  f"{sum(d['perse'] for d in g):5} | {sum(1 for d in g if d['conclusione']=='ferma'):5} | {sum(1 for d in g if d['violazioni']):5}")

def frequenza(stadio, banco):
    dati = righe(os.path.join(QUI, stadio, banco, 'frequenza-battaglie.jsonl'))
    if dati is None: return
    print(f'\n== {stadio} / {banco}: battaglie per mappa e per condotta ({len(dati)} partite)')
    print('mappa            | condotta   | partite | battaglie | vinte | perse | uscite per stallo | senza un colpo | ferme | con violazioni')
    for mappa in sorted({d['formato'] for d in dati}):
        for condotta in CONDOTTE:
            g = [d for d in dati if d['formato'] == mappa and d['condotta'] == condotta]
            if not g: continue
            print(f"{mappa:16} | {condotta:10} | {len(g):7} | {sum(d['battaglie'] for d in g):9} | {sum(d['vinte'] for d in g):5} | "
                  f"{sum(d['perse'] for d in g):5} | {sum(d.get('uscite_per_stallo',0) for d in g):17} | {sum(d.get('senza_colpi',0) for d in g):14} | "
                  f"{sum(1 for d in g if d['fine']=='ferma'):5} | {sum(1 for d in g if d['violazioni']):5}")

for stadio in STADI:
    for banco in ['regno', 'regno-tattico-pari']: regno(stadio, banco)
    for banco in ['frequenza', 'frequenza-tattico-pari']: frequenza(stadio, banco)
