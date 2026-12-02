# Pedidos de arte: Arqueiro

O Arqueiro inteiro já funciona no jogo: a base (níveis 1 a 9), as linhas Caçador e Cantador (nível 10, com as variantes do Espaço) e as quatro especializações (nível 30): Sentinela, Mateiro, Aboiador e Repentista. O código está em `scripts/combat/kits/kit_arqueiro.gd` (mais `arqueiro_flecha.gd`, `arqueiro_armadilha.gd`, `arqueiro_chocalho.gd`, `arqueiro_bicho.gd`, `arqueiro_boiada.gd` e `arqueiro_cancao.gd`, que desenham o provisório), e os números em `data/classe_arqueiro.json`. Este pedido é a arte que ainda falta: efeitos próprios, ícones, as armadilhas, o chocalho, o cão e o carcará, a manada, a montaria e o laço das canções.

Legenda (✔, ◐, ○) e formato das pranchas: [README desta pasta](README.md).

## A classe em poucas linhas

- **Recurso: Foco.** Máximo de 100 (+1% por ponto de INT). Só enche com o Arqueiro parado: depois de 0,25 s quieto, +17 por segundo; andando, nada (a Corda de Caroá no grau 3 e a Sela de Campeio dão um pouco andando). Cada Flechada que acerta dá +2. Os disparos fortes gastam Foco. Na HUD é uma barra verde com "Foco N" ao lado; um risco branco brilha na ponta enquanto enche. A borda fica dourada e o rótulo vira "Na mira" quando a flecha certeira está armada; vira "Vigia N" no Sentinela em vigia e "Montado N" no Aboiador.
- **Mecânica no R: Caça de Espera.** Parado, segure R para espreitar: um círculo verde fica nos pés, o Foco enche +45 por segundo a mais e a faixa acima dos atalhos enche em 1 s. Com a faixa cheia: "Na mira!" em dourado, um pulso de 78 px nos pés, e a próxima Flechada ou Flecha Retesada, em até 6 s, sai certeira (crítico garantido e atravessa mais 2 alvos). A faixa vira dourada e esvazia conforme a janela de 6 s passa. Andar, soltar R, atirar ou usar uma técnica desfaz a espreita. R andando mostra "Pare para espreitar".
- **Paleta.** Cor da classe `#bed69a` (verde de caatinga depois da chuva). Certeira, Último Sol e versos em ouro velho `#ebc888`. Ponta de Lume em ciano `#79dce5` (o único Lume da classe: pontas e iscas). Couro cru `#a8743f` na Corda de Arrasto e no aviso do Estouro. Latão `#c9a046` no chocalho. Madeira `#6b4a2b`, corda de caroá `#c9a46a` e espinho de aroeira `#7a2e22` nas armadilhas. Toada em verde `#bed69a`, Cantiga de Cais em azul de maré `#8fc4e8`.
- **Fantasia.** Gente de caatinga numa província de chaminés: arco de aroeira, corda de caroá, flecha de vara, alpercata e gibão. Caça, rastreia, guia boiada e canta. O arco não faz barulho nem gasta pólvora. Pela lore, a flecha deixa um fio de chuva fina no caminho (a chuva denuncia o caçador): um rastro curto de gotas atrás das flechas fortes é bem-vindo. Nada de flecha mágica brilhante; o brilho é só da Ponta de Lume.

## Tabela das técnicas

Tecla: Q, E, F e T são as ativas (T abre no nível 10); Espaço é o posicionamento. A ordem nas teclas é a do jogador, então a tabela diz só o tipo.

| Id | Nome | Tipo | Nível | Arte hoje | Efeito usado | Ícone |
|---|---|---|---|---|---|---|
| `flechada_de_arco` | Flechada | básico (clique) | 1 | ✔ | projétil `flecha` (certeira: `perfurante`) | não precisa |
| `caca_de_espera` | Caça de Espera | mecânica (R) | 1 | ◐ | `circulo` mantido e `circulo` | ○ pedir |
| `flecha_retesada` | Flecha Retesada | ativa (segurar) | 1 | ◐ | `perfurante` (preparo, mantido e contato) | 6 (perfurante) |
| `corda_de_caroa` | Corda de Caroá | passiva | 2 | ○ | nenhum | ○ pedir |
| `ponta_de_lume` | Ponta de Lume | ativa | 3 | ◐ | `ignicao`, projétil `lume`, `cartucho` | 3 (feixe) |
| `estrepes_de_aroeira` | Estrepes de Aroeira | ativa | 4 | ◐ | `chuva`, zona procedural | 8 (chuva) |
| `rastro_fresco` | Rastro Fresco | passiva | 6 | ◐ | marca `marcado` | ○ pedir |
| `chocalho_de_isca` | Chocalho de Isca | ativa | 7 | ○ | `circulo`, chocalho procedural | ○ pedir |
| `pontaria_de_lajedo` | Pontaria de Lajedo | passiva | 8 | ○ | nenhum | ○ pedir |
| `arapuca` | Arapuca (Caçador) | ativa, marcante | 10 | ○ | `circulo`, `corte`, arapuca procedural | ○ pedir |
| `pulo_de_moita` | Pulo de Moita (Caçador) | posicionamento (Espaço) | 11 | ◐ | `rolamento`, `triplo`, estrepes procedurais | 7 (triplo) |
| `mao_de_armador` | Mão de Armador (Caçador) | passiva | 14 | ○ | nenhum | ○ pedir |
| `corda_de_arrasto` | Corda de Arrasto (Caçador) | ativa | 18 | ◐ | `perfurante`, `feixe` esticado | ○ pedir |
| `caca_encurralada` | Caça Encurralada (Caçador) | passiva | 24 | ○ | nenhum | ○ pedir |
| `flecha_do_ultimo_sol` | Flecha do Último Sol (Sentinela) | ativa, marcante (segurar) | 30 | ◐ | `feixe` (preparo, mantido e contato), linha de mira | ○ pedir |
| `vigia_da_pedra` | Vigia da Pedra (Sentinela) | passiva | 32 | ○ | texto "Vigia" | ○ pedir |
| `matilha` | Matilha (Mateiro) | ativa, marcante | 30 | ◐ | `onda`, `circulo`, `corte`, `estocada` | ○ pedir |
| `cao_e_carcara` | Cão e Carcará (Mateiro) | mecânica | 30 | ◐ | folhas antigas de fauna, `corte` | ○ pedir |
| `toada_de_feira` | Toada (Cantador) | ativa, marcante | 10 | ◐ | `onda`, anel e notas procedurais | 4 (onda) |
| `passo_trocado` | Passo Trocado (Cantador) | posicionamento (Espaço) | 11 | ◐ | `circulo` | ○ pedir |
| `arco_de_rabeca` | Arco de Rabeca (Cantador) | passiva | 13 | ○ | nenhum | ○ pedir |
| `cantiga_de_cais` | Cantiga de Cais (Cantador) | ativa | 17 | ◐ | `guarda`, anel e notas procedurais | 1 (guarda) |
| `rabecada` | Rabecada (Cantador) | ativa | 23 | ◐ | `repulsao` | 10 (repulsão) |
| `estouro_da_boiada` | Estouro da Boiada (Aboiador) | ativa, marcante | 30 | ○ | aviso em faixa, bois da folha do bode, `rolamento` | ○ pedir |
| `sela_de_campeio` | Sela de Campeio (Aboiador) | mecânica | 30 | ○ | só o rótulo "Montado" | ○ pedir |
| `martelo_agalopado` | Martelo Agalopado (Repentista) | ativa, marcante | 30 | ◐ | `onda` por verso | ○ pedir |
| `peleja_de_feira` | Peleja (Repentista) | ativa | 32 | ◐ | `circulo` | ○ pedir |

Ícones já usados pelo Arqueiro (cada um uma vez): 1, 3, 4, 6, 7, 8 e 10. Os pedidos de ícone novo entram em linhas novas da prancha `tecnicas_anime.png`.

Posições: "mão" é o ponto `jogador + direção × 17 + (0, −26)`. "Altura" é quanto acima do chão o efeito é desenhado. Tamanhos são a largura do efeito na tela. Toda ativa tem um preparo de 0,09 s na mão (58 px) e o contato 0,09 s depois; as áreas com atraso mostram aviso no chão.

Os três ids antigos de prévia (`perfurante`, `triplo` e `chuva`) saíram da árvore: viraram a Flecha Retesada (ícone 6), o Tiro Triplo do Pulo de Moita (ícone 7) e os Estrepes de Aroeira (ícone 8).

---

## Base (níveis 1 a 9)

### Flechada
`flechada_de_arco` · básico · nível 1 · clique esquerdo

- **No jogo.** Uma flecha na direção do mouse a cada 0,33 s (mais rápido com AGI, Corda de Caroá e Toada), a 840 px/s por 0,62 s (uns 520 px). Para no primeiro alvo. Dano 20 a 24 × poder à distância, crítico base de 10%. Cada acerto dá +2 de Foco. Não gasta Foco. Certeira (Caça de Espera): a flecha sai dourada, 1,3× maior, com um `perfurante` de 84 px na mão, e atravessa 2 alvos.
- **Arte hoje.** ✔ Estilo de projétil `flecha` (linha 2 de `projeteis_anime.png`), tingido de verde; dourado na certeira.
- **Pedido.** Nada obrigatório. Opcional: o fio de chuva fina da lore, um rastro curto de 3 ou 4 gotas atrás da flecha certeira (40 px), e um estilo de projétil `flecha_certeira` com a pena dourada.

### Caça de Espera
`caca_de_espera` · mecânica · nível 1 · R (segurar)

- **No jogo.** Ver "A classe em poucas linhas". Espreita: `circulo` de 64 px mantido nos pés, na cor da classe, por até 1 s. Faixa cheia: `circulo` de 78 px nos pés e "Na mira!" em dourado acima da cabeça. A faixa da HUD é desenho de código (verde enchendo com marcador branco; dourada esvaziando na janela de 6 s).
- **Arte hoje.** ◐ `circulo` (o efeito de área genérico).
- **Pedido.**
  - Efeito `espreita` (laço, para `Fx.manter`, 64 px): capim seco se fechando em volta dos pés em elipse 2:1, com uma sombra que escurece devagar; o arqueiro "some" no mato. Dissipação: o capim se abre.
  - Efeito `na_mira` (contato, 78 px nos pés e 40 px na cabeça): um estalo dourado em forma de ponta de flecha acima da cabeça e um anel fino de poeira dourada nos pés.
  - Ícone: um olho meio fechado atrás de folhas de marmeleiro, com a ponta de uma flecha entrando no quadro.

### Flecha Retesada
`flecha_retesada` · ativa (segurar) · nível 1

- **No jogo.** Paga o Foco ao apertar. Segure: a corda estica por até 1 s; o arqueiro anda a 55% e a faixa acima dos atalhos enche (dourada quando cheia). O preparo `perfurante` de 58 px segue a mão durante a carga; cheia, vira `perfurante` mantido de 66 px. Solte (ou 3 s depois de cheia): um clarão `perfurante` de 73 a 104 px na frente da mão e a flecha sai de 700 a 970 px/s, por 0,52 a 0,64 s (360 a 620 px), 1 a 1,5× maior conforme a carga. Atravessa alvos. Com Rastro Fresco, marca quem acerta. A Esquiva (ou a variante do Espaço) solta a flecha na hora; atordoado, derrubado ou caído, a corda afrouxa e a flecha não sai (o Foco já foi gasto).
  - Grau 1: 18 de Foco. 17 a 43 de dano; atravessa 2, ou 3 com a corda cheia. Recarga de 3,6 s.
  - Grau 2: 18 de Foco. 20 a 50; atravessa 3, ou 4 cheia. Recarga de 3,4 s.
  - Grau 3: 15 de Foco. 23 a 58; atravessa 4 e, cheia, todos na linha. Recarga de 3,2 s.
- **Arte hoje.** ◐ `perfurante` (a antiga prévia "Flecha Perfurante") e ícone 6.
- **Pedido.**
  - Efeito `retesar` (preparo longo, 3 desenhos que crescem, 58 a 66 px): o arco de aroeira vergando na mão, a corda de caroá esticada e a ponta da flecha tremendo; poeira fina subindo nos pés.
  - Efeito `retesada_solta` (direcional, contato, 104 px): a corda batendo, um risco reto de ar e o fio de chuva fina atrás da flecha.
  - Ícone 6 serve. Se for refeito: um arco de aroeira no limite, a corda em V.

### Corda de Caroá
`corda_de_caroa` · passiva · nível 2

- **No jogo.** Flechada 6%, 12% e 18% mais rápida. Com o Arqueiro parado, +1, +2 e +3 de Foco por acerto da Flechada (andando, só os +2 de sempre). Grau 3: andando, o Foco enche 5 por segundo.
- **Pedido.** Só ícone: uma meada de fibra de caroá trançada, verde-clara, enrolada num arco.

### Ponta de Lume
`ponta_de_lume` · ativa · nível 3

- **No jogo.** Preparo `ignicao` de 58 px na mão; 0,09 s depois a flecha de ponta de Lume sai a 760 px/s por 0,6 s (uns 450 px), 1,15× maior, em ciano. Ela crava no primeiro inimigo (sem dano ainda: um `ignicao` de 40 px no peito do alvo e um aviso circular preso a ele) ou, sem acerto, no chão no fim do voo (`ignicao` de 36 px e aviso no chão). 0,5 s depois estoura: dano de Lume, empurrão e `cartucho` de 1,72 × raio (120 a 146 px), 0,4 × raio acima do ponto.
  - Grau 1: 30 de Foco. 45 de dano em 70 px de raio. Recarga de 9 s.
  - Grau 2: 55 de dano em 85 px. Recarga de 8 s.
  - Grau 3: 65 de dano em 85 px; quem está no raio queima por 3 s, 8 por segundo. Recarga de 7 s.
- **Arte hoje.** ◐ Projétil `lume` (o da Fagulha do Mago), `ignicao` e `cartucho` (do Atirador). Ícone 3.
- **Pedido.**
  - Projétil `flecha_lume`: flecha de vara com a ponta de lasca de Lume pingando luz ciano; 64 × 32 na prancha, medida na tela como a `flecha`.
  - Efeito `ponta_cravada` (laço curto de 0,5 s, 40 px): a lasca cravada pulsando cada vez mais rápido, com gotas de Lume escorrendo.
  - Efeito `ponta_estouro` (contato, 120 a 146 px): estouro de Lume azul, baixo e largo, com lascas de vidro azul voando; dissipação em vapor azulado. Não é fogo de pólvora.
  - Ícone: uma ponta de flecha de vidro azul amarrada numa vara, com uma gota de luz pingando.

### Estrepes de Aroeira
`estrepes_de_aroeira` · ativa · nível 4

- **No jogo.** Preparo `chuva` de 58 px na mão. Um aviso circular aparece no ponto do mouse (até 330 px) e, 0,36 s depois, os estrepes chovem: dano, `chuva` de 2 × raio (160 a 190 px), 0,5 × raio acima do chão. Os estrepes ficam no chão: quem pisa fica lento e sangra (o código aplica a cada 0,25 s). A zona é desenhada em código (`arqueiro_armadilha.gd`, estilo "estrepes"): elipse 2:1 escura com espinhos de aroeira vermelho-escuros espalhados, que somem no fim.
  - Grau 1: 25 de Foco. 30 de dano em 80 px de raio. 5 s no chão, lentidão de 30%, 6 de dano por segundo. Recarga de 10 s.
  - Grau 2: 36 de dano em 95 px. 6 s, lentidão de 40%. Recarga de 9 s.
  - Grau 3: 42 de dano em 95 px. 7 s, lentidão de 40%, 10 por segundo; a Flechada causa +15% em quem está nos estrepes. Recarga de 8 s.
- **Arte hoje.** ◐ `chuva` (a antiga prévia "Chuva de Flechas") e ícone 8; zona procedural.
- **Pedido.**
  - Efeito `estrepes_queda` (contato, 160 a 190 px): um punhado de estrepes de madeira de aroeira caindo em leque e quicando no chão, com poeira baixa.
  - Zona `estrepes` (laço, elipse 2:1, 120 a 190 px): estrepes de quatro pontas espalhados, cor de aroeira `#7a2e22`, com manchas de seiva; uma folha por tamanho ou uma folha que o código escala.
  - Ícone 8 serve. Se for refeito: três estrepes de madeira de quatro pontas sobre areia.

### Rastro Fresco
`rastro_fresco` · passiva · nível 6

- **No jogo.** Quem a Flecha Retesada acerta fica marcado (estado `marcado`) por 4, 5 e 6 s e recebe +8%, +12% e +16% de dano do Arqueiro. Grau 3: cada flecha no marcado devolve 3 de Foco.
- **Arte hoje.** ◐ A marca `marcado` de estado (ver [estados.md](estados.md)).
- **Pedido.** Ícone: uma pegada de bicho fresca na areia, com uma gota vermelha ao lado. Opcional: variante da marca `marcado` com pegada (`rastro`), se o Codex quiser diferenciar da marca do Atirador.

### Chocalho de Isca
`chocalho_de_isca` · ativa · nível 7

- **No jogo.** Preparo `circulo` de 58 px na mão; 0,09 s depois um chocalho de boi fincado numa vara cai no ponto do mouse (até 300 px), com um `circulo` de 1,6 × raio. A cada 0,25 s ele provoca os inimigos no raio (estado `provocado`; eles vão bater nele). Chefes ouvem, mas não vão. Aguenta 3 golpes (cada golpe tira 1, qualquer dano); quebra ou cala no fim do tempo. Só um por vez.
  - Grau 1: 130 px de raio, 3 s. Recarga de 10 s.
  - Grau 2: 160 px, 4 s. Recarga de 9 s.
  - Grau 3: 160 px, 5 s. Quando quebra ou cala, +30 de Foco ("+30 Foco" em verde). Recarga de 8 s.
- **Arte hoje.** ○ Desenho de código (`arqueiro_chocalho.gd`): vara, chocalho de latão balançando, arcos de som e três pontos dos golpes que faltam; área em elipse fina.
- **Pedido.** Ver a seção "Invocações e objetos". Ícone: um chocalho de boi de latão com a badalo de osso, e duas linhas de som.

### Pontaria de Lajedo
`pontaria_de_lajedo` · passiva · nível 8

- **No jogo.** As flechas causam até +8%, +14% e +20% de dano em alvos longe (o bônus cresce de 150 a 450 px de distância). Grau 3: até +5% de chance de crítico em alvos longe.
- **Pedido.** Só ícone: um olho sobre um lajedo de pedra, com três marcas de distância no chão.

---

## Caçador (nível 10)

### Arapuca
`arapuca` · ativa, marcante · nível 10

- **No jogo.** Preparo `circulo` de 58 px na mão; 0,09 s depois a arapuca fica armada no ponto do mouse (até 300 px), com um `circulo` de 56 px. Espera até 30 s. O primeiro inimigo que pisa (24 px mais o raio dele) leva dano, fica preso e exposto (estado `vulneravel`: leva mais dano de tudo); chefe só fica lento (50%). No disparo, `corte` de 84 px apontado para cima, 22 px acima do chão. Passando do limite de arapucas, a mais antiga é recolhida.
  - Grau 1: 45 de dano. Prende por 1,5 s. +15% de dano recebido por 5 s. Até 2 no chão. Recarga de 10 s.
  - Grau 2: 55. Prende por 2 s. +20% por 6 s. Recarga de 9 s.
  - Grau 3: 65. Prende por 2,5 s. +25% por 6 s. Até 3 no chão. Recarga de 9 s.
- **Arte hoje.** ○ Desenho de código (`arqueiro_armadilha.gd`, estilo "arapuca"): laço de corda no chão e vara envergada; no disparo a vara sobe e o laço fecha.
- **Pedido.**
  - Folha `arapuca` (ver "Invocações e objetos").
  - Efeito `arapuca_fecha` (contato, 84 px, vertical): a vara chicoteando para cima e o laço apertando, com lascas e poeira.
  - Ícone: uma arapuca de vara envergada com laço de corda no chão.

### Pulo de Moita
`pulo_de_moita` · posicionamento (Espaço) · nível 11

- **No jogo.** Pula 170 px para trás da mira em 0,28 s, invulnerável. Preparo `rolamento` de 64 px nos pés (0,12 s) e `rolamento` de 95 px no ponto de partida, onde ficam estrepes de 60 px de raio (lentidão de 30%, sem sangramento). Ao cair, `triplo` de 102 px na frente da mão e três flechas em leque (±0,22 rad), 24 de dano cada, 830 px/s por 0,58 s. Desfaz a espreita e solta a corda esticada.
  - Grau 1: estrepes por 3 s. Recarga de 3,5 s.
  - Grau 2: estrepes por 4 s. Recarga de 3 s.
  - Grau 3: 2 cargas, 3 s por carga. Estrepes por 4 s.
- **Arte hoje.** ◐ `rolamento` (do Atirador), `triplo` (a antiga prévia "Tiro Triplo") e ícone 7; estrepes procedurais.
- **Pedido.**
  - Efeito `moita` (contato no ponto de partida, 95 px): um tufo de mato seco balançando e folhas voando, como bicho que se jogou na moita.
  - Efeito `triplo` serve; se for refeito, três riscos de flecha em leque com o fio de chuva fina.
  - Ícone 7 serve. Se for refeito: silhueta saltando para trás de uma moita, com três flechas em leque.

### Mão de Armador
`mao_de_armador` · passiva · nível 14

- **No jogo.** Recarga da Arapuca e dos Estrepes de Aroeira 10%, 20% e 30% menor; +1, +1 e +2 Arapucas no chão. Grau 3: cada flecha num inimigo preso devolve 5 de Foco.
- **Pedido.** Só ícone: uma mão de couro amarrando um laço de corda numa vara.

### Corda de Arrasto
`corda_de_arrasto` · ativa · nível 18

- **No jogo.** Preparo `perfurante` de 58 px na mão; 0,09 s depois sai uma flecha cor de couro a 900 px/s por 0,55 s (uns 500 px). No acerto, um `feixe` esticado da mão até o alvo (a corda) e o alvo é arrastado na direção da armadilha mais perto dele (Arapuca ou Estrepes, até 260 px) ou, sem armadilha, na direção do Caçador (para a 46 px dele). Chefe não é puxado ("Firme").
  - Grau 1: 20 de Foco. 60 de dano, arrasto de até 110 px. Recarga de 10 s.
  - Grau 2: 70 de dano, até 170 px. Recarga de 9 s.
  - Grau 3: 80 de dano, até 170 px, atravessa e arrasta até 2 alvos. Recarga de 8 s.
- **Arte hoje.** ◐ `perfurante`, projétil `flecha` cor de couro e `feixe` como corda.
- **Pedido.**
  - Efeito `corda_esticada` (direcional, 144 px na prancha para o código esticar): uma corda de couro cru tensa, tremendo, presa a uma flecha; contato com 2 desenhos de tranco, dissipação com a corda afrouxando e caindo.
  - Ícone: uma flecha com uma corda de couro enrolada na haste, puxando.

### Caça Encurralada
`caca_encurralada` · passiva · nível 24

- **No jogo.** +10%, +15% e +20% de chance de crítico das flechas em alvo preso ou lento. Grau 3: +25% de dano crítico nesses alvos.
- **Pedido.** Só ícone: um bicho acuado contra uma pedra, com uma ponta de flecha brilhando.

## Sentinela (nível 30, Caçador)

### Flecha do Último Sol
`flecha_do_ultimo_sol` · ativa, marcante (segurar) · nível 30

- **No jogo.** Pede ao menos 30 de Foco e gasta todo. Segure: o Sentinela fica parado, o preparo `feixe` de 70 px cresce na mão e uma linha de mira dourada (900 px, 36 px de largura, até 1.125 px em vigia) aparece no chão, seguindo o mouse; com a corda cheia a linha fica amarelo-clara e o `feixe` vira mantido (66 px). Solte: a flecha atravessa a tela até a parede e acerta todos na linha de uma vez; `feixe` ao longo de toda a linha, 26 px acima do chão, `perfurante` de 120 px na mão e tremor forte. O dano acompanha a fração de Foco gasta; solta antes da hora, cai até a metade.
  - Grau 1: até 100 de dano, corda cheia em 1,2 s. Recarga de 12 s.
  - Grau 2: até 120, cheia em 1 s. Recarga de 11 s.
  - Grau 3: até 140; o primeiro atingido fica preso 1 s (chefe não). Recarga de 10 s.
- **Arte hoje.** ◐ `feixe` (preparo, mantido e contato) e a linha de aviso do `Telegraph`.
- **Pedido.**
  - Efeito `ultimo_sol_carga` (preparo longo, 70 px): o arco vergado contra um disco de sol poente que cresce atrás da mão, laranja e ouro.
  - Efeito `ultimo_sol` (direcional, 144 px na prancha para o código esticar até 1.125 px): um risco de luz de fim de tarde, ouro `#ebc888` com borda laranja, com o fio de chuva fina caindo ao longo do caminho; dissipação em poeira dourada.
  - Ícone: uma flecha atravessando um sol baixo no horizonte do sertão.

### Vigia da Pedra
`vigia_da_pedra` · passiva · nível 32

- **No jogo.** Parado por 1 s, o Sentinela entra em vigia ("Vigia" em verde acima da cabeça, "Vigia N" na HUD): flechas vão 15%, 20% e 25% mais longe e causam +8%, +12% e +16% de dano. Grau 3: em vigia, o Foco enche 50% mais rápido. Os mapas ainda não marcam pontos altos (pendência de infraestrutura).
- **Arte hoje.** ○ Só o texto.
- **Pedido.** Efeito `vigia` (laço discreto, 50 px, para `Fx.manter`): um brilho verde fino nos olhos e o capim parado em volta dos pés. Ícone: um vigia agachado no alto de uma pedra, com o arco atravessado nas costas.

## Mateiro (nível 30, Caçador)

### Cão e Carcará
`cao_e_carcara` · mecânica · nível 30

- **No jogo.** Um cão de caça e um carcará acompanham o Mateiro o tempo todo (são invocações com vida; se caírem, outro chega em 8 s). O cão segue a 64 px; a cada 6 s, se um inimigo chega a 90 px do Mateiro, o cão pula nele (fica a 22 px do alvo), `corte` de 70 px, "Pega!" e o inimigo fica preso 1 s. O carcará voa 30 px acima do chão, segue a 50 px e paira sobre o último alvo atingido, que fica marcado por 4 s (+10% de dano do Mateiro). Com inimigo a até 70 px na frente, a Flechada vira golpe de peixeira: 26 a 32 de dano × poder corpo a corpo, leque curto, a cada 0,4 s, com `corte` de 78 px na frente.
- **Arte hoje.** ◐ Folhas antigas de fauna (`fauna/cachorro` e `fauna/carcara`), fora do formato anime; `corte` e `estocada` nos ataques.
- **Pedido.** Folhas do cão e do carcará (ver "Invocações e objetos"). Efeito `peixeira` (direcional, contato, 78 px): talho curto e baixo de faca de ponta, com brilho de aço. Ícone: o cão e o carcará lado a lado, o carcará de asas abertas.

### Matilha
`matilha` · ativa, marcante · nível 30

- **No jogo.** Alvo: o marcado pelo carcará ou, sem marca, o inimigo mais perto do mouse (até 300 px). Preparo `onda` de 58 px na mão; 0,09 s depois um `circulo` de 70 px no alvo e "Pega!". O cão e o carcará correm até ele (1,9× mais rápidos) e atacam a cada 0,5 s; a primeira mordida do cão prende o alvo por 1 s. Se o Mateiro ainda não aprendeu a mecânica Cão e Carcará, os dois aparecem só para a caçada e somem no fim dela.
  - Grau 1: 4 s, 30 de dano por segundo somados (cão 16, carcará 14). Recarga de 18 s.
  - Grau 2: 5 s, 36 por segundo. Recarga de 16 s.
  - Grau 3: 6 s, 42 por segundo; se o alvo cair, os dois pulam no inimigo mais perto. Recarga de 16 s.
- **Arte hoje.** ◐ `onda`, `circulo`, `corte` (cão) e `estocada` (carcará).
- **Pedido.**
  - Efeito `mordida` (contato, 60 px): dentes fechando, com saliva e poeira.
  - Efeito `bicada` (contato, 50 px, de cima para baixo): mergulho do carcará com penas soltas.
  - Efeito `assobio` (preparo, 58 px): dois dedos na boca e uma linha de som curta (o chamado da caçada).
  - Ícone: um cão de caça saltando e um carcará mergulhando sobre a mesma presa.

## Cantador (nível 10)

### Toada
`toada_de_feira` · ativa, marcante · nível 10

- **No jogo.** Preparo `onda` de 58 px na mão; 0,09 s depois um `onda` de 180 px em volta do Cantador, 30 px acima do chão. A toada toca enquanto ele anda e luta: um anel verde de 200 px de raio no chão com uma onda que se abre, e três notas verdes subindo em volta do corpo (`arqueiro_cancao.gd`). Aliados no raio, ele incluso, ficam apressados; a Flechada dele sai mais depressa.
  - Grau 1: 8 s. +10% de velocidade, Flechada 8% mais rápida. Recarga de 18 s.
  - Grau 2: 10 s. +14% e 12%. Recarga de 16 s.
  - Grau 3: 12 s. +18% e 15%; a habilidade do Espaço recarrega 20% mais rápido enquanto toca. Recarga de 14 s.
- **Arte hoje.** ◐ `onda` e ícone 4; anel e notas desenhados em código.
- **Pedido.**
  - Efeito `toada` (laço, para `Fx.manter`, elipse 2:1 de 400 px): anel de capim batendo no compasso e notas verdes `#bed69a` subindo; 4 desenhos em laço.
  - Efeito `rabeca_preparo` (preparo, 58 px): a rabeca subindo ao ombro e o arco de crina passando nas cordas. Serve também para a Cantiga e o Martelo.
  - Ícone 4 serve. Se for refeito: uma rabeca de feira com notas verdes saindo.

### Passo Trocado
`passo_trocado` · posicionamento (Espaço) · nível 11

- **No jogo.** Preparo `circulo` de 58 px nos pés; passo de dança de 120 px na direção do movimento em 0,22 s, invulnerável; no fim, `circulo` de 70 px nos pés. Aliados a até 150 px, ele incluso, ficam apressados (+20%). As canções não param.
  - Grau 1: impulso de 1,5 s. Recarga de 2,5 s.
  - Grau 2: impulso de 2 s. Recarga de 2 s.
  - Grau 3: 2 cargas, 2 s por carga; cada passo estica em 1 s as canções que estão tocando.
- **Arte hoje.** ◐ `circulo`.
- **Pedido.** Efeito `passo_trocado` (contato, 70 px): rastro de alpercata girando no chão em elipse, com poeira em espiral e duas notas. Ícone: duas alpercatas cruzadas num passo de xaxado.

### Arco de Rabeca
`arco_de_rabeca` · passiva · nível 13

- **No jogo.** Cada flecha que acerta estica as canções que tocam em 0,3, 0,4 e 0,5 s, até +4, +6 e +8 s por canção. Grau 3: com uma canção tocando, as flechas causam +10% de dano.
- **Pedido.** Só ícone: um arco de rabeca de crina cruzado com uma flecha.

### Cantiga de Cais
`cantiga_de_cais` · ativa · nível 17

- **No jogo.** Preparo `guarda` de 58 px na mão; 0,09 s depois um `guarda` de 62 px acima de cada aliado no raio (34 px acima do chão). A cantiga toca enquanto ele anda: anel azul de 194 px de raio e notas azuis (`arqueiro_cancao.gd`). Aliados a até 200 px, ele incluso, ficam protegidos (recebem menos dano). Toca junto com a Toada.
  - Grau 1: 8 s. 10% menos dano. Recarga de 20 s.
  - Grau 2: 10 s. 14%. Recarga de 18 s.
  - Grau 3: 10 s. 18%; quem cai abaixo de 30% de vida recupera 10% dela, uma vez por Cantiga (outro `guarda` em cima dele). Recarga de 16 s.
- **Arte hoje.** ◐ `guarda` e ícone 1; anel e notas desenhados em código.
- **Pedido.**
  - Efeito `cantiga` (laço, elipse 2:1 de 400 px): anel de espuma de maré e notas azuis `#8fc4e8` subindo devagar; 4 desenhos em laço.
  - Efeito `cantiga_guarda` (contato, 62 px): uma vela de jangada pequena e translúcida abrindo sobre o aliado.
  - Ícone 1 serve. Se for refeito: uma vela de jangada com notas azuis.

### Rabecada
`rabecada` · ativa · nível 23

- **No jogo.** Preparo `repulsao` de 58 px na mão; 0,09 s depois uma nota rasgada em cone de 130 px (meio ângulo de 0,7 rad): dano, corta o golpe que o inimigo preparava e atordoa (chefe só perde o golpe). `repulsao` de 143 px, centrado a 58 px na frente, 24 px acima do chão.
  - Grau 1: 25 de Foco. 60 de dano, atordoa 0,6 s. Recarga de 10 s.
  - Grau 2: 70, 0,8 s. Recarga de 9 s.
  - Grau 3: 80, 1 s, com empurrão. Recarga de 8 s.
- **Arte hoje.** ◐ `repulsao` e ícone 10.
- **Pedido.** Efeito `rabecada` (direcional, contato, 143 px): leque de ondas de som rasgadas, como corda que estala, em verde claro com miolo branco, e lascas de breu. Ícone 10 serve; se for refeito, uma rabeca com a corda arrebentando.

## Aboiador (nível 30, Cantador)

### Sela de Campeio
`sela_de_campeio` · mecânica · nível 30

- **No jogo.** O Aboiador está sempre montado: +25% de velocidade e, andando, o Foco enche 6 por segundo. A HUD mostra "Montado N". A montaria vem com a classe e nenhuma aparência muda a força dela. Hoje não há montaria desenhada nem sistema de montaria; em lugar fechado ele devia lutar a pé (os mapas ainda não marcam lugar fechado).
- **Arte hoje.** ○ Só o rótulo da HUD.
- **Pedido.** Montaria (ver "Invocações e objetos"). Ícone: uma sela de couro de vaqueiro com gibão pendurado.

### Estouro da Boiada
`estouro_da_boiada` · ativa, marcante · nível 30

- **No jogo.** Preparo `onda` de 58 px na mão e "Ê boi!" em dourado (o aboio). Um aviso em faixa cor de couro aparece no chão: começa 120 px atrás do Aboiador e vai 760 px na direção do mouse, 130 px de largura, por 0,6 s. Depois a manada (7 bois) corre a 900 px/s pela faixa, levantando poeira (`rolamento` de 92 px a cada 0,1 s); cada inimigo que a frente alcança leva dano uma vez, é empurrado e derrubado (chefe apanha, mas não cai), com `rolamento` de 80 px nele.
  - Grau 1: 110 de dano, derruba 0,5 s. Recarga de 22 s.
  - Grau 2: 135, 0,8 s. Recarga de 20 s.
  - Grau 3: 160, 0,8 s; a manada volta e passa de novo com 60% do dano (96). Recarga de 18 s.
- **Arte hoje.** ○ Bois feitos da folha antiga do bode (`fauna/bode`), tingidos de marrom e 1,25 a 1,5× maiores (`arqueiro_boiada.gd`); poeira `rolamento`.
- **Pedido.**
  - Folha `boi_manada` (ver "Invocações e objetos").
  - Efeito `aboio` (preparo, 58 px): a mão em concha na boca e ondas de voz largas e graves.
  - Efeito `poeira_boiada` (laço, 92 px): nuvem de poeira de caatinga baixa e comprida, com chifres aparecendo.
  - Ícone: três cabeças de boi de chifre longo correndo numa nuvem de poeira.

## Repentista (nível 30, Cantador)

### Martelo Agalopado
`martelo_agalopado` · ativa, marcante · nível 30

- **No jogo.** Preparo `onda` de 58 px na mão; o primeiro verso sai 0,09 s depois e os outros, um por segundo, sem parar de andar. Cada verso: `onda` de 162 px em volta, 30 px acima do chão, "Verso N" em dourado; +5% de dano ao Repentista por 8 s (acumula); inimigos a até 180 px ficam calados (perdem o golpe que preparavam e erram o próximo; hoje usa o estado `cego`). Chefes não são calados.
  - Grau 1: 3 versos, calados 1 s. Recarga de 22 s.
  - Grau 2: 4 versos, 1,5 s. Recarga de 20 s.
  - Grau 3: 5 versos; o último cala por 3 s e tira 10% do dano que os inimigos perto causam no Repentista por 6 s (chefes inclusos). Recarga de 18 s.
- **Arte hoje.** ◐ `onda` por verso; o calado usa a marca de `cego`.
- **Pedido.**
  - Efeito `verso` (contato, 162 px, elipse): letras de cordel soltas girando em anel e se espalhando, em ouro velho sobre papel de folheto.
  - Marca de estado `calado` (ver [estados.md](estados.md)): uma boca costurada com linha, ou um ponto final grande.
  - Ícone: um martelo de dez sílabas escrito como uma ferradura de versos.

### Peleja
`peleja_de_feira` · ativa · nível 32

- **No jogo.** Alvo: o inimigo mais perto do mouse (até 120 px dele e 420 px do Repentista). Preparo `circulo` de 58 px na mão; 0,09 s depois um `circulo` de 84 px no alvo e "Peleja!". Durante o desafio, o alvo bate mais fraco no Repentista e fica exposto (`vulneravel`).
  - Grau 1: 6 s, 15% menos dano, +10% recebido. Recarga de 14 s.
  - Grau 2: 8 s, 20% e 12%. Recarga de 12 s.
  - Grau 3: 8 s, 25% e 15%; se o alvo cair no desafio, a recarga do Martelo cai 5 s ("Peleja ganha"). Recarga de 12 s.
- **Arte hoje.** ◐ `circulo`.
- **Pedido.** Efeito `peleja` (laço sobre o alvo, 60 px, para `Fx.manter`): um folheto de cordel com xilogravura de dois cantadores frente a frente, girando devagar acima da cabeça. Ícone: duas violas cruzadas sobre um folheto de cordel.

---

## Invocações, objetos e desenhos provisórios

Estes pedidos também estão listados para o [pedido de mobs](mobs.md), porque entram no mundo como objetos ou criaturas.

| Id provisório | O que é hoje | Pedido |
|---|---|---|
| `cao_de_caca` | Folha antiga `fauna/cachorro` (fora do formato anime) com barra de vida, seguindo a 64 px (`arqueiro_bicho.gd`). | Folha `assets/visuais/cao_de_caca.png` no formato anime compacto (128 × 128, chão no pixel (64, 107), 8 direções): cão de caça magro de sertão, pelo curto cor de barro, coleira de couro. Poses: parado, corrida (6), salto e mordida (3), dano e queda. Escala: a altura do joelho do Mateiro. |
| `carcara` | Folha antiga `fauna/carcara` a 30 px do chão, sem colisão (`arqueiro_bicho.gd`). | Folha `assets/visuais/carcara.png` no mesmo formato: carcará de capuz preto e bico amarelo, voando. Poses: planando em laço (4), bater de asas (4), mergulho e bicada (3), dano e queda. A sombra no chão fica no pixel (64, 107); o corpo, uns 30 px acima. |
| `chocalho_de_isca` | Vara, chocalho de latão, ondas de som e pontos dos golpes desenhados em código (`arqueiro_chocalho.gd`). | Folha `assets/visuais/chocalho_de_isca.png`, uma vista: vara fincada com um chocalho de boi de latão pendurado, uns 50 px de altura. Quadros: cair e fincar (3), balançando em laço (4), golpe recebido (2), quebrar (3). |
| `arapuca` | Laço e vara envergada desenhados em código (`arqueiro_armadilha.gd`). | Folha `assets/visuais/arapuca.png`, uma vista, 48 px de largura: laço de corda de caroá no chão e vara envergada. Quadros: armando (3), armada em laço discreto (2), disparo (3, a vara sobe e o laço fecha), recolher (2). |
| zona "estrepes" | Elipse escura e espinhos desenhados em código. | Ver Estrepes de Aroeira, `estrepes`. |
| `boi_manada` | 7 bois feitos da folha do bode, tingidos e maiores (`arqueiro_boiada.gd`). | Folha `assets/visuais/boi_manada.png` no formato anime compacto: boi sertanejo de chifre longo, magro, pelagens variadas (o código tinge). Só a corrida (6 quadros) nas 8 direções; uns 70 px de altura na tela. |
| `montaria_aboiador` | Não existe: o Aboiador anda a pé com o bônus de montado. | Folha `assets/visuais/montaria_aboiador.png` (boi de sela ou cavalo de vaqueiro com sela de couro), formato anime, poses de parado, passo e corrida nas 8 direções, com o ponto da sela marcado para o personagem sentar. Depende do sistema de montaria (pendência de infraestrutura). |
| anel das canções | Anel e notas desenhados em código, verde na Toada e azul na Cantiga (`arqueiro_cancao.gd`). | Ver Toada (`toada`) e Cantiga de Cais (`cantiga`). |

Quando a arte chegar, a troca no código é pequena: o id do efeito novo entra no campo `"efeito"` da técnica e no `kit_arqueiro.gd` no lugar do provisório; as folhas do cão, do carcará e dos bois entram no `sprite_sheet` de `_novo_bicho` e no `FOLHA` de `arqueiro_boiada.gd`; o chocalho e a arapuca trocam o `_draw` por um `Sprite2D`.

---

## Vertentes e supremas

Proposta de 2026-12-02 (detalhe em [design/vertentes/arqueiro.md](../../design/vertentes/arqueiro.md)). A vertente é o tipo de árvore que o jogador monta a partir do nível 5, com pontos de talento: a **Tocaia** (espera, armadilha e tiro certeiro; prepara o Caçador) e a **Voz de Feira** (canção que apoia o grupo e atrapalha o inimigo; prepara o Cantador). Cada uma tem 8 talentos passivos, que só precisam de ícone, e uma **suprema** no nível 20, na tecla Z, o golpe mais forte da vertente. As duas supremas já funcionam com efeitos do Codex de outras técnicas e com desenhos de código (`arqueiro_suprema_mundeu.gd` e `arqueiro_suprema_roda.gd`).

Paleta: a da classe (seção "A classe em poucas linhas"). Ouro velho `#ebc888` no que é certeiro e nos versos; couro cru `#a8743f` nos avisos de armadilha; madeira `#6b4a2b`, casca `#4a3220` e corda de caroá `#c9a46a` no tronco; poeira de caatinga `#c8b08a`; verde de caatinga `#bed69a` nas canções. Nada de brilho de Lume nas supremas: o arco não gasta Lume.

### Mundéu (suprema da Tocaia)
`mundeu` · suprema · nível 20 · tecla Z

- **No jogo.** O ponto é o mouse, até 380 px. "Mundéu!" em dourado sobre o Arqueiro e preparo `circulo` de 58 px na mão. Aviso circular cor de couro de 150 px de raio (300 × 150 px na tela) por 0,8 s; enquanto isso, o tronco desenhado em código cai do alto (320 px acima do chão), acelerando, com a sombra crescendo. No impacto: 160 de dano, preso 2,5 s e exposto 6 s (+20%) em todos no raio; chefe fica lento. `chuva` de 300 px e `corte` de 135 px no centro, tremor de tela forte. 0,25 s depois, uma flecha certeira (dourada, 1,3× maior, `perfurante` de 84 px na mão) em cada alvo pego pelo tronco, até 5, uma a cada 0,12 s. Recarga de 100 s.
- **Arte hoje.** ◐ `circulo`, `chuva`, `corte` e `perfurante`; tronco, cordas, poeira e lascas desenhados em código. Sem ícone (a barra mostra o nome).
- **Pedido.**
  - Efeito `mundeu` (não direcional, 300 px de largura, para `Fx.preparar` e `Fx.tecnica` no ponto do aviso):
    - **Preparo (0,8 s, 3 quadros):** um tronco de aroeira deitado, com casca grossa e pontas cortadas a facão, pendurado por duas cordas de caroá no alto do quadro; a sombra elíptica 2:1 cresce no chão; no último quadro as cordas estalam e soltam fiapos.
    - **Contato (2 quadros):** o tronco bate deitado no chão (uns 225 px de comprimento e 28 px de espessura), as tábuas tremem, um anel de poeira de caatinga em elipse 2:1 de 300 a 360 px e lascas de madeira saltando.
    - **Dissipação (3 quadros, 0,7 s):** a poeira assenta e o tronco escurece e some.
  - Projétil `flecha_certeira` (o mesmo pedido opcional da Flechada): flecha de pena dourada com o fio de chuva fina da lore, 3 ou 4 gotas atrás.
  - Ícone: um tronco atravessado sobre um laço de corda armado no chão, com a ponta de uma flecha dourada entrando no quadro.

### Pé de Parede (suprema da Voz de Feira)
`pe_de_parede` · suprema · nível 20 · tecla Z

- **No jogo.** O centro é onde o Arqueiro está. Preparo `onda` de 58 px na mão por 0,5 s (a viola afinando), aviso dourado de 240 px de raio no chão e "Pé de parede!" em dourado. **Rojão:** 90 de dano, empurrão e atordoamento de 1 s em quem está a até 240 px; `onda` de 408 px e `circulo` de 288 px no centro, tremor de tela. **A roda** (desenho de código: dois anéis, ouro e verde, a boca da viola girando entre eles e notas subindo na borda) fica 7 s no chão; o Arqueiro pode sair dela. **6 versos**, um por segundo: um pulso dourado sai do centro até a borda, `onda` de 264 px, "Verso N" em dourado; inimigos na roda levam 25, ficam calados 1 s (marca de `cego`) e lentos 30%; aliados na roda ficam protegidos (20%), apressados (15%) e curam 2% da vida. **A deixa**, no sétimo segundo: 80 de dano e atordoamento de 1,5 s, `onda` de 432 px, `circulo` de 336 px, "A deixa!" e tremor de tela. A roda some em 0,6 s. Recarga de 110 s.
- **Arte hoje.** ◐ `onda` e `circulo`; a roda, o pulso e as notas são desenho de código (`arqueiro_suprema_roda.gd`). Sem ícone.
- **Pedido.**
  - Efeito `afinacao` (preparo, 58 px, na mão): a viola erguida, a mão girando a cravelha e três notas verdes curtas.
  - Efeito `rojao` (contato, elipse 2:1 de 480 × 240 px no chão): onda de som larga em ouro velho com miolo branco, poeira levantando na borda.
  - Efeito `roda_de_cantoria` (laço para `Fx.manter`, 480 px, 4 desenhos): anel duplo no chão em ouro velho e verde de caatinga, com a boca da viola (rosácea de madeira marchetada) girando devagar entre os anéis e letras de folheto e notas subindo na borda.
  - Efeito `verso_de_roda` (contato, 264 px): um anel que sai do centro com letras de cordel soltas voando.
  - Efeito `deixa` (contato, 430 px): a roda inteira estoura em letras douradas e poeira, e os anéis se apagam.
  - Ícone: duas cadeiras de palha encostadas numa parede caiada, com uma viola apoiada numa delas.

### Talentos (só ícone)

Os talentos são passivos: não têm efeito na tela nem tecla, só o ícone na árvore (K). Hoje todos usam `icone` −1 (○, a árvore mostra o nome).

| Id | Nome | Vertente | Nível | Ideia do ícone |
|---|---|---|---|---|
| `olho_de_rastejador` | Olho de Rastejador | Tocaia | 5 | Um olho atento sobre pegadas de bicho na terra |
| `braco_de_aroeira` | Braço de Aroeira | Tocaia | 5 | Braço de gibão puxando um arco de aroeira até a orelha |
| `espera_longa` | Espera Longa | Tocaia | 8 | Chapéu de couro escondido atrás de uma moita, com o sol baixo |
| `ponta_farpada` | Ponta Farpada | Tocaia | 8 | Ponta de flecha de ferro com farpas e uma gota vermelha |
| `laco_firme` | Laço Firme | Tocaia | 11 | Laço de corda de caroá apertado na pata de um bicho |
| `no_de_vaqueiro` | Nó de Vaqueiro | Tocaia | 12 | Nó de corda sobre um punhado de estrepes de aroeira |
| `mira_de_tocaia` | Mira de Tocaia | Tocaia | 14 | Flecha dourada atravessando o centro de uma folha seca |
| `caca_cansada` | Caça Cansada | Tocaia | 16 | Rastro de pegadas cada vez mais curtas, com gotas no fim |
| `batida_de_alpercata` | Batida de Alpercata | Voz de Feira | 5 | Alpercata de couro batendo no chão de terra, com ondas de compasso |
| `assobio_de_estrada` | Assobio de Estrada | Voz de Feira | 5 | Dois dedos na boca e linhas de assobio sobre uma estrada de terra |
| `badalo_de_madrinha` | Badalo de Madrinha | Voz de Feira | 8 | Chocalho de latão (`#c9a046`) com uma fita de couro, balançando |
| `garganta_de_aboio` | Garganta de Aboio | Voz de Feira | 8 | Chapéu de couro de vaqueiro com ondas de voz largas e graves |
| `deixa_trocada` | Deixa Trocada | Voz de Feira | 11 | Folheto de cordel rasgado ao meio no último verso |
| `rojao_de_viola` | Rojão de Viola | Voz de Feira | 12 | Braço de viola com notas saindo em leque |
| `toada_de_aperreio` | Toada de Aperreio | Voz de Feira | 14 | Gibão de couro com três notas na frente, como um escudo |
| `mote_de_desafio` | Mote de Desafio | Voz de Feira | 16 | Mão apontando com um folheto de cordel na outra mão |

### Desenhos provisórios das supremas

| Id provisório | O que é hoje | Pedido |
|---|---|---|
| tronco do Mundéu | Tronco (retângulo de madeira com nós), cordas, sombra, poeira e lascas desenhados em `arqueiro_suprema_mundeu.gd`. | Efeito `mundeu` (acima). Quando ele chegar, o kit troca o `Tronco` por `Fx.preparar` e `Fx.tecnica` com o id novo. |
| roda do Pé de Parede | Anéis, boca da viola, pulso dos versos e notas desenhados em `arqueiro_suprema_roda.gd`. | Efeitos `roda_de_cantoria`, `verso_de_roda` e `deixa` (acima). O kit troca a `Roda` por `Fx.manter` e chama o contato a cada verso. |
