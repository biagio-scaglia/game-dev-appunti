---
tags: [gameplay, dungeon, capitolo-1, galassia/gioco]
stato: deciso, da fare
---
# Il dungeon delle radici

Sotto l'albero secco della foresta (capitolo 1): le radici della pianta sul davanzale di Lethe,
quella che nessuno annaffia più. Buio, terra umida, radici morte che chiudono i passaggi.
Per andare avanti serve **luce** (la verità) e il gesto **Aprire** → [[I gesti]]. Alla fine il
**Cervo Secco**, e l'albero fa una foglia → [[Nemici e boss]].

## Deciso (25/11/2026)
- **7 stanze** più l'arena del boss, circa 15-20 minuti.
- **Senza magia** (se Lethe ha mentito a Selene e al Lete) le lanterne le accende **Selene**, e
  ogni volta si affievolisce un po': qualcun altro paga per le bugie → [[Entità compagna]].
- **La mappa del dungeon** nel menu di pausa, con le stanze già visitate.
- Addon: ~~**Beehave** per il Cervo Secco~~ (26/11: il cervo è fatto a stati espliciti come gli
  altri nemici, cinque stati non valevano un plugin in più e due autoload); **Phantom Camera** per ora no (bastano la camera
  bloccata sulla stanza e il regista delle cutscene).

## Le stanze
```
                 [ Arena: il Cervo Secco ]
                            |
 [ Le lanterne ] --- [ Il cuore delle radici ] --- [ Il masso ]
        |                   |                          |
 [ La chiave ]       [ Ingresso + riposo ]       [ Il forziere ]
  (spine a tempo)     (buio, Selene fa luce)     (Heart Thread)
```

## Gli elementi
- Stanze a schermo: la camera resta sulla stanza e scivola passando una porta.
- Buio e luce: lanterne di radice da accendere con la magia (aprono cancelli, mostrano il sentiero);
  le falene vanno alla luce (si attirano lontano).
- Gli **occhi nelle radici**: si aprono al buio e la seguono, la luce li chiude → [[📚 Riferimenti e ispirazioni]].
- Il gesto **Aprire** dalla pietra antica a metà dungeon: apre le tende di radici (entra la luna).
  Tornando nella radura apre i rovi verso la nicchia.
- La **Old Key** e una porta chiusa; piastre a pressione e un masso da spingere.
- Trappole che si vedono arrivare: spine di radice a tempo, terra che crolla.
- Forzieri (Heart Thread, una Letter Page, un Moon Drop) → [[Cose da fare]].
- Una pozza del **Lete**: cura tutto, fa dimenticare → [[Il Lete]].
- Il riposo all'ingresso: un cuore in una cornice d'argento.

## I passi
1. La zona 2, la radura dell'albero secco, e il passaggio dalla prima zona.
2. ~~Le stanze (dai dati, come la radura), la camera per stanza, le porte.~~ **Fatto (26/11).**
3. ~~Porta chiusa e chiave, forziere, piastra, cancello di radici.~~ **Fatto (26/11).**
4. ~~Buio, lanterne, occhi, il gesto Aprire.~~ **Fatto (26/11).**
5. ~~Trappole, il masso, la pozza del Lete, la mappa nel menu.~~ **Fatto (26/11 e 30/11).**
6. ~~Il Cervo Secco.~~ **Fatto (26/11).**
7. ~~La foglia e la fine del capitolo.~~ **Fatto (30/11).**

## In gioco (passo 2)
- **Si scende** dal buco tra le radici: un tonfo, il nero che si apre, la luce che scende dal buco.
  *"It smells like the pot. The plant pot, when I still watered it."* Selene: *"I can make a
  little light. Not much. But a little."* Obiettivo: **Find the heart of the roots**.
- **Le stanze**: la camera resta sulla stanza e **scivola** passando una porta (Lethe si ferma un
  attimo e fa un passo dentro). La prima volta compaiono il **nome** e **una riga**:
  - *Under the Tree* — "The roots she never watered."
  - *The Heart of the Roots* — "Everything dry is still holding on."
  - *The Lantern Roots* — "Light, if someone brings it."
  - *The Stone Room* — "Some things are too heavy to move alone."
  - *The Thorn Passage* — "It hurts to go forward. It hurts to stay."
  - *The Buried Things* — "What you hide, stays."
  - *Where the Deer Sleeps* — "Something sleeps where the light can't reach."
- **Il racconto nelle cose**:
  - la **cornice d'argento** (il riposo): pulita, senza foto, solo un cuore a matita;
  - il **cuore delle radici**: un nodo grande come un letto che **batte**, una luce viola nella
    crepa. *"It looks dead, and it's alive."* Visto lui, l'obiettivo diventa **Find a way past the roots**;
  - l'**annaffiatoio mai usato**, col prezzo ancora attaccato: *"I was going to start taking care
    of things. The plant first. Then me."* Selene: *"What happened?"* → *"Nothing happened. That's
    the thing."* (verità) o *"I just forgot."* (bugia);
  - il **cancello di radici** che chiude l'arena: dietro, qualcosa di grande dorme.
- **La musica**: un bordone sotto terra, il **battito lento del cuore delle radici** in tutte le
  stanze, gocce nel buio, le prime note del lamento del titolo su un vetro lontano.
- Il dungeon è una zona come le radure (zone_roots_layout.gd): terra e pavimento di radici
  nell'autotile, si dipinge nell'editor come il bosco.

## In gioco (passo 3): i meccanismi raccontano
Ogni meccanismo è un pezzo della camera di Lethe, cresciuto tra le radici. Nessuno ha bisogno
della magia: si risolve anche dicendo solo bugie (c'è un test).
1. **La piastra** (le lanterne): una pietra piatta con l'**impronta di una mano piccola**, da
   bambina, che brilla appena. Ci sali sopra, scatta, e le radici che chiudono il passaggio
   verso le spine **si ritirano**. *"My hands were that small, once."* Selene: *"The roots moved
   for you. They remember you."*
2. **La chiave** (il passaggio delle spine): è **la chiave della sua camera**. *"I keep it on the
   inside. So nobody can- So I can stay in."*
3. **La porta chiusa** (tra il masso e le cose sepolte): è **la porta della sua camera**, quaggiù,
   coperta di radici, col graffio vicino alla maniglia. *"It's locked. From the inside."* Con la
   chiave: *"I locked it. Every night. Then every day. ...I never thought I'd be the one outside."*
4. **La scatola** (le cose sepolte): la **scatola da scarpe di sotto il letto**, le cose da non
   guardare. Disegni, il biglietto di un concerto mai visto, **due braccialetti dell'amicizia, uno
   mai regalato**. *"She stopped writing after a while. ...I stopped answering first."* Dentro il
   **filo rosso** (Heart Thread): il cuore regge una stretta in più. (Nessun trauma: un'amica
   persa piano, per silenzio. Come tutto il resto.)

Si ricordano nei salvataggi (flag plate_, gate_, key_, door_, box_). Il codice: forest/zone_puzzles.gd,
i dati in zone_roots_layout.gd (PLATES, GATES, KEYS, LOCKS, CHESTS).

## In gioco (passo 4): la luce
Si risolve anche con sole bugie (c'è un test), ma costa a qualcun altro.
1. **Il gesto Aprire** (la stanza del masso): la pietra antica non ha un occhio inciso, ha una
   **mano aperta che scosta qualcosa**. *"I used to open them every morning. Then later. Then not
   at all."* Da qui Lethe apre le radici che chiudono, col tasto di parlare → [[I gesti]].
2. **Le lanterne di radice** (la stanza delle lanterne, 3): radici intrecciate a gabbia attorno a
   un vuoto. Si accendono con la **luce della magia** (il proiettile o le fiammelle le toccano).
   **Senza magia le accende Selene**: *"I don't have any light left."* / *"...I do. A little."*
   Ogni volta Selene **si stanca** per sempre (meno luce, colori più spenti) e mente: *"There. I'm
   fine."* (la riga che mente). La prima volta, la battuta: *"I'm fine. Really."*
3. **La tenda di radici**: la terza lanterna è dietro radici sottili che pendono come una tenda.
   Col gesto si scosta, **scende la luna** e accende la lanterna.
4. **Gli occhi nelle radici** (sulle pareti delle stanze buie): si aprono quando Lethe è vicina
   e intorno è buio, la seguono con la pupilla, la luce li chiude. Non fanno male: guardano.
5. **Tutte accese**: lontano il cancello dell'arena (ora nel varco della parete del cuore, si vede
   arrivando) si apre. Se le ha accese la luce di Lethe, le fiamme si piegano verso di lei e
   quattro piccole si staccano: **Vigil**, il secondo incantesimo. Obiettivi: *Read the old stone* →
   *Light the lantern roots* → *Go where the deer sleeps*.
6. **Tornando nella prima radura**, col gesto si aprono i rovi verso la nicchia della pietra.

**Vigil (la veglia)**: quattro fiammelle di verità escono dalle mani, girano attorno a Lethe (fanno
male a chi toccano, la seguono se si muove), poi partono una dopo l'altra verso i nemici vicini,
piegando per seguirli; senza nemici, a ventaglio dove guarda. Ispirazione di movimento: le spade
evocate di Vergil (DMC3); qui sono fiamme piccole, viola e bianche → [[Verità = Magia, Bugia = Spada]].

**L'atmosfera**: le lanterne hanno un fuoco vivo (la vampata quando prendono, le braci, il
crepitio che si sente avvicinandosi); nell'aria la polvere; ogni tanto una goccia cade dal buio
(l'anello per terra, il plip con l'eco) e lontano una radice scricchiola e cade un filo di terra.
Gli occhi si aprono con un suono umido e sbattono la palpebra. Nel passaggio delle spine la siepe
di rovi al piede delle pareti è fitta e non si attraversa.

## In gioco (passo 5): le trappole e il masso
1. **Le spine di radice a tempo** (il passaggio delle spine, tra l'entrata e la chiave): una fila
   di buchi per terra. La terra trema e spuntano le punte (si vedono e si sentono arrivare), poi
   escono radici appuntite alte come Lethe, fanno male, si ritirano. Partono a onda: si passa
   aspettando il varco. Selene, la prima volta: *"Wait for them to go back down."*
2. **La terra che crolla** (la stanza del masso): una striscia di terra crepata chiude l'angolo
   est. Ci si mette piede e **cede tutta insieme**: si cade (un pezzo di cuore) e ci si ritrova
   dov'era prima; resta il buco. Correndo non si attraversa.
3. **Il masso**: *"Some things are too heavy to move alone."* La prima volta Lethe spinge e non
   si muove: *"Everything down here is too heavy."* Selene: *"Then don't push it alone. I'm small.
   But I'm here."* Da lì si spinge insieme (la luce di Selene corre al masso), due celle per volta.
   Selene indica la terra crepata: un masso così la riempirebbe.
4. Spinto due volte a destra **sprofonda** nella terra che crolla e ne resta la cima: un ponte.
   Dall'altra parte la **Moon Pearl** (una luna in più): *"It waited."*
Si risolve anche con sole bugie. Il codice: forest/zone_traps.gd, forest/zone_boulders.gd; i dati:
SPIKES, CRUMBLE, BOULDERS, TREASURES.

## In gioco (passo 7): la foglia, la fine dell'atto 1
- **Si esce dalla caverna** dalle radici della prima stanza (*Under the Tree*), in alto a sinistra:
  radici grosse che pendono come una scala, la luna che filtra da sopra. Con la foglia l'obiettivo
  è *Climb back up the roots, under the tree*; sulla mappa l'uscita è una freccia.
- **La foglia all'albero** (la radura): *"I brought it back."* La foglia sale e si attacca al ramo
  accanto all'altra: due foglie, e un germoglio. Le ultime parole cambiano con la verità
  (*"It's been a long time. ...But it's not too late."*, Selene: *"That's how it starts."*) o con
  le bugie (*"Two leaves. ...It won't last."*). *"I want to go home."* Selene: *"Then look. The moon left
  you a door."* Accanto all'albero sale dal terreno **lo specchio di casa**: non mostra la radura,
  mostra la sua stanza. Selene: *"I can't come through there. ...I'll be here. In the moon. Every
  night."* *Go home* o *Stay*: si torna quando si vuole (obiettivo *Go home through the mirror*).
  Passando, la transizione della strada e, sul buio, il cartello *CHAPTER 1 - THE FOREST* con
  *"Two leaves."* (o *"Two leaves. For now."* con le bugie).
- **A casa, senza Selene** (l'epilogo, prologue/epilogue.gd): si risveglia nel letto, la stessa
  notte. *"...Selene?"* Niente; la luna alla finestra sembra sbattere l'occhio, poi è solo la luna.
  Terra sotto le unghie. La pianta del davanzale ha **una foglia nuova**; sulla parete c'è **un
  quadro della foresta**. Le cose della stanza dicono cose nuove (diverse con verità o bugie):
  la luna, il calendario, il poster, la foto, il vassoio (un biglietto nuovo: *"I heard you moving
  tonight... I'm just glad."* oppure solo *"Please."*), le pagine (*"I'm sorry for not
  answering."*), il letto (*"I'm not tired. ...And this time it's true."*). Guardate tre cose,
  **bussano**: la voce l'ha sentita camminare tutta la notte. Si può dire la verità (*"I went
  somewhere. There was a forest."*), mentire o tacere. Poi *END OF ACT 1*, e si resta in camera.
- **Il quadro** (dopo l'atto) riporta nella foresta, davanti all'albero; con la verità è una notte
  blu con le due foglie, con le bugie è grigio e restano solo i rossi. Dalla foresta **gli specchi**
  (lo specchio della prima radura, la cornice d'argento, lo specchio di casa accanto all'albero)
  riportano a casa, davanti al quadro.
- **Le transizioni** (fx/route_transition.gd): ogni passaggio (zona, casa, quadro) segue la strada.
  Con la verità un ingresso dolce **a forma di luna**: la scena resta dentro una luna che si
  stringe in uno spicchio nel blu della notte, e dall'altra parte si riapre. Con le bugie una
  **spirale**: l'immagine si avvita verso il centro, arrossa e va al nero.
Il codice: forest/forest_story.gd (chapter_end, home_mirror), fx/route_transition.gd, prologue/epilogue.gd, main.gd (il quadro, la
pianta), i dialoghi in forest, prologue e stanza.dialogue.

## In gioco (passo 5, la fine): la pozza del Lete e la mappa
- **La pozza del Lete** sta nella stanza del cuore, sotto il cancello dell'arena: la tentazione più
  forte arriva prima del cervo. Nera, ferma, non riflette niente (*"Not even her."*); accanto un
  carillon dolce e un filo di nebbia (la cosa più bella del dungeon, apposta). Si beve dal bordo
  (anche dal ruscello della prima radura, dopo la prima volta): cura tutto, la luce piena, e
  **qualcosa si dimentica**, senza dirlo: le stanze della mappa tornano bianche (entrando, il nome
  compare come la prima volta), oppure la prossima frase di Selene non c'è. La prima volta Selene:
  *"See? Better."* Si contano i sorsi ("lethe_drinks") → [[Il Lete]].
- **La mappa** (voce *Map* del menu): le stanze che Lethe ricorda, i passaggi, dove sta (un punto
  che batte), il riposo, l'arena segnata di rosso finché il cervo c'è; quelle accanto solo come
  contorno con "?". Nella foresta: *"There is no map of this place. Only the path."*
Il codice: forest/zone_lethe.gd, menu/map_view.gd (i dati da forest_zone.gd, map_data()).

## In gioco (passo 6): il Cervo Secco
Lo spirito dell'albero secco, la bugia *"It hasn't been that long"* con un corpo. **Di fronte**: la
corteccia bianca e morta coi segni della betulla, le corna a ramo secco spalancate con le foglie
morte e un germoglio verde (l'unico), gli occhi vuoti con la luce viola, un buco nel petto e dentro
il cuore dell'albero che batte viola. Anteprima: docs/cervo_secco.png.
1. **L'entrata**: le radici ricrescono e chiudono l'arena dietro Lethe; il cervo dorme, apre un
   occhio: *"It hasn't been that long."* (la riga che mente, due volte). Lethe: *"...That's what I
   kept saying."* Poi la barra (*The Dry Deer*) e la musica dello scontro (il cuore che batte forte,
   il carillon del titolo che stona).
2. **Lo scontro**: si avvicina; prende la mira (abbassa le corna, raspa, occhi e cuore si accendono,
   **una scia viola per terra** dove andrà); **carica in linea retta**; contro la parete sbatte, la
   terra trema, **cadono i rami** (prima l'ombra per terra) e resta **stordito** con le corna
   piantate: lì prende il doppio. Fuori dallo stordimento la corteccia ferma metà della spada; la
   magia passa. A metà vita **bramisce**, le crepe si accendono: preavviso più corto, due cariche.
3. **Se Lethe cade** si ricomincia (il cervo torna a dormire, le radici si riaprono).
4. **La fine** dall'ultimo colpo: con la **magia** lo libera (*"It has been a long time."* si inchina
   e si scioglie in luce); con la **spada** lo rompe (*"Not that long. ...Right?"* corteccia e foglie
   morte). Tutte e due: dove stava una **foglia verde** da portare all'albero (il passo 7).
Il codice: enemies/dry_deer.gd, forest/zone_boss.gd, fx/falling_branch.gd, ui/boss_bar.gd; i dati:
BOSS, BOSS_ROOM, BOSS_GATE.

Il codice: forest/zone_lanterns.gd (lanterne e tende), forest/root_eye.gd, magic/vigil.gd e
vigil_flame.gd, magic/light_catch.gd; i dati: LANTERNS, CURTAINS, LANTERNS_OPEN, EYES.

Collegato: [[Trama - bozza]], [[I gesti]], [[Nemici e boss]], [[Entità compagna]]

Galassia: [[🌌 Il gioco]]
