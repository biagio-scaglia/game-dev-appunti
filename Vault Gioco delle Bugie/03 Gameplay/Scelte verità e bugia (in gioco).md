---
tags: [gameplay, dialoghi, karma, flowchart, galassia/bugie]
stato: in gioco
---
# Scelte verità e bugia (in gioco)

Tutte le scelte tra verità e bugia che ci sono **adesso** nel gioco (prologo e capitolo 1), in
ordine di gioco, e quello che cambiano. Verde: verità (`truth += 1`). Rosso: bugia (`lies += 1`,
la riga si guasta). Viola: quello che succede dopo. Si aggiorna quando cambiano i dialoghi
(`stanza/dialogue/*.dialogue`) → [[Sistema Karma]], [[Verità = Magia, Bugia = Spada]].
Lo schizzo corto, a mano (il sentiero delle 12 tappe, verità sopra e bugie sotto), in Excalidraw: [[Scelte verità e bugia.excalidraw]].

```mermaid
flowchart TD
    classDef truth fill:#1f3d2b,stroke:#6fcf8a,color:#e8ffe8
    classDef lie fill:#3d1f24,stroke:#e0556b,color:#ffe8ea
    classDef none fill:#24202c,stroke:#8a809a,color:#ddd8e6
    classDef effect fill:#2a2140,stroke:#9b7be0,color:#efe8ff
    classDef place fill:#14111a,stroke:#5fb8e8,color:#d8eefa

    subgraph STANZA["La stanza di Lethe (prologo)"]
        M0["Lo specchio coperto, un angolo scoperto"]:::place
        M0 --> M1["Look into the corner.<br/><i>That's me.</i>"]:::truth
        M0 --> M2["It's just old furniture.<br/><i>Nothing to see here.</i>"]:::lie
        D0["Bussano: <i>Lethe? ...Are you awake?</i>"]:::place
        D0 --> D1["I'm awake.<br/><i>Please eat something.</i>"]:::truth
        D0 --> D2["I'm asleep.<br/><i>...Goodnight, then.</i>"]:::lie
        D0 --> D3["Say nothing.<br/><i>The voice doesn't ask again.</i>"]:::none
        F0["Lo specchio chiama: Pull the sheet off / Not yet"]:::effect
    end

    M1 & M2 --> D0
    D1 & D2 & D3 --> F0
    F0 --> S0

    subgraph RADURA1["Foresta, la prima radura"]
        S0["Selene scende dalla luna: <i>Are you hurt?</i>"]:::place
        S0 --> S1["My hand. The glass cut me."]:::truth
        S0 --> S2["I'm fine."]:::lie
        S1 --> S1e["La magia: Truth Spark<br/><i>When you say it, it shines.</i>"]:::effect
        S2 --> S2e["Niente magia; la scheggia sente la bugia<br/>(la spada cresce con le bugie)"]:::effect
        L0["Il ruscello del Lete, la prima volta<br/>Selene: <i>Just a sip. It stops hurting.</i>"]:::place
        L0 --> L1["It scares me."]:::truth
        L0 --> L2["I'm not thirsty."]:::lie
        L1 --> L1e["La magia, se non c'era ancora"]:::effect
    end

    S1e & S2e --> L0
    L1 & L2 --> T0

    subgraph RADURA2["Foresta, la radura dell'albero secco"]
        T0["L'albero secco, una foglia sola<br/>Selene: <i>When did you last water it?</i>"]:::place
        T0 --> T1["I don't remember.<br/><i>It's still holding on.</i>"]:::truth
        T0 --> T2["It was already dead.<br/><i>...Then why does it have a leaf?</i>"]:::lie
    end

    T1 & T2 --> W0

    subgraph DUNGEON["Il dungeon delle radici"]
        W0["L'annaffiatoio mai usato<br/>Selene: <i>What happened?</i>"]:::place
        W0 --> W1["Nothing happened.<br/><i>That's the hardest kind.</i>"]:::truth
        W0 --> W2["I forgot."]:::lie
        LA["Le tre lanterne"]:::place
        LA --> LA1["Con la magia: le accende Lethe<br/>→ impara Vigil (le quattro fiammelle)"]:::effect
        LA --> LA2["Senza magia: le accende Selene<br/>→ Selene si stanca, per sempre<br/><i>There. I'm fine.</i> (mente)"]:::effect
        B0["Il Cervo Secco<br/><i>It hasn't been that long.</i>"]:::place
        B0 --> B1["Ultimo colpo con la magia<br/><i>It has been a long time.</i><br/>libero, si scioglie in luce"]:::truth
        B0 --> B2["Ultimo colpo con la spada<br/><i>Not that long. ...Right?</i><br/>rotto"]:::lie
        LEAF["La foglia verde → all'albero (passo 7)"]:::effect
    end

    W1 & W2 --> LA
    LA1 & LA2 --> B0
    B1 & B2 --> LEAF

    subgraph CASA["A casa, la fine dell'atto 1 (senza Selene)"]
        H0["La foglia all'albero: due foglie<br/>verità: <i>it's not too late</i><br/>bugie: <i>it won't last</i>"]:::effect
        V0["Bussano: <i>I heard you. Walking around, all night.</i>"]:::place
        V0 --> V1["I went somewhere. I think.<br/><i>You can tell me about it.</i>"]:::truth
        V0 --> V2["I was asleep.<br/><i>...Okay. Sleep, then.</i>"]:::lie
        V0 --> V3["Say nothing.<br/><i>Goodnight, Lethe.</i>"]:::none
        PQ["Il quadro della foresta<br/>verità: notte blu, due foglie<br/>bugie: grigio, solo il rosso<br/>→ riporta nella foresta"]:::effect
    end

    LEAF --> H0
    H0 --> V0
    V1 & V2 & V3 --> PQ

    subgraph SEMPRE["Ogni volta che succede"]
        K0["Il cuore si spezza → ci si risveglia allo specchio<br/>Selene: <i>Don't do that again. Please.</i>"]:::place
        K0 --> K1["That hurt.<br/><i>I know. I felt it too.</i>"]:::truth
        K0 --> K2["I'm okay."]:::lie
        Q0["Il Lete (ruscello, pozza)"]:::place
        Q0 --> Q1["Drink: cura tutto,<br/>dimentica le stanze o una frase di Selene"]:::effect
        Q0 --> Q2["Leave it."]:::none
    end
```

## Quello che verità e bugie cambiano (sempre)
- **La magia** c'è solo con la verità (la prima: con Selene o al Lete); la luce (gli MP) torna
  anche dicendo la verità nei dialoghi → [[Verità = Magia, Bugia = Spada]].
- **La spada di vetro** cresce con le bugie (scheggia, pugnale, lama) → [[La spada di vetro]].
- **Il mondo si svuota**: con più bugie che verità i colori si spengono, restano i rossi.
- **Gli occhi**: più bugie, più occhi nella schermata del cuore spezzato, e il rosario di occhi
  nello Stato del menu.
- **Ogni verità** in un dialogo ridà due lune di luce.

Collegato: [[Sistema a scelte (grafo)]], [[Tema - Le bugie]], [[Il dungeon delle radici]], [[Il Lete]]

Galassia: [[🌌 Le bugie]]
