# Prodotti delle prove dell'incarico 33

Testo, JSON, script e una selezione di schermate; nessun fascicolo grezzo di risultati.

| cartella | che cosa contiene |
|---|---|
| `misure/` | i due banchi di `StrumentoVerifica` (banco del regno, `--regno 200 --anni 5`; frequenza delle battaglie, `--frequenza-battaglie 200 --giornate-massime 730`), col tattico di serie e con `--tattico-pari`, in cinque stadi: `0-prima` (il codice di gioco della build 33), `1-dopo-il-passo`, `2-con-gli-assetti`, `3-con-il-riordino`, `4-con-il-regno-avversario` (il codice della build 34); più `2a-assetti-senza-dispersione` e `alternativa-un-regno-avversario-per-fronte`. `tabelle.py` produce `tabelle.txt` dai dati grezzi: campagne e battaglie per condotta e per fronte, per ogni stadio |
| `misure/proposte/` | le due proposte misurate e non applicate: la quota di mantenimento (0,4 – 2,4; banco a cinque anni, col tattico pari e a dieci anni) e le giornate della presa del quartier generale (1, 2, 3, 5, 7) |
| `cancelli-visti-fallire/` | le uscite dei cancelli e delle prove viste fallire, con la mutazione che le fa fallire: il passo, gli assetti e il riordino, l'inverno dell'avversario, `scripts/corse.py`, le prove della seconda tappa con le notizie |
| `verifica-voiceover/` | i percorsi a controlli con VoiceOver acceso (`percorsi.py`: inverno, precise, riordino), il lanciatore (`corri.sh`), e per ciascun apparecchio (`iphone/`, `ipad/`) il diario (`percorsi.jsonl`: ogni comando, ciò che VoiceOver ha pronunciato per intero, ogni controllo col suo esito), l'uscita del guidatore, i tempi, i comandi e gli esiti della sessione del pilota; `schermate/`, una selezione |
| `collaudo/`, `build-34/` | gli esiti del collaudo completo e della corsa delle sessioni sul codice della build, il registro del caricamento e la verifica su App Store Connect (se la build è uscita: vedi il resoconto) |

## I dati grezzi tolti

I dati grezzi (`banco-del-regno.jsonl`, `frequenza-battaglie.jsonl`) degli stadi `1-dopo-il-passo`, `2-con-gli-assetti`, `2a-assetti-senza-dispersione` e `3-con-il-riordino` sono stati tolti da questa cartella per stare nei venti megabyte: sedici file, ventidue megabyte. Si leggono al commit `207cfe6` (`git show 207cfe6:Incarichi/33-2026-12-04-prodotti/misure/<stadio>/<banco>/<file>`). Di quegli stadi restano qui i rapporti in testo dello strumento e le tabelle di `tabelle.txt`, prodotte quando i dati c'erano; rilanciato oggi, `tabelle.py` salta gli stadi senza dati.
