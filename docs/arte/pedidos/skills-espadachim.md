# Pedidos de arte: Espadachim

O Espadachim inteiro já funciona no jogo: a base (níveis 1 a 9), as linhas Cavaleiro e Errante (nível 10, com as variantes do Espaço) e as quatro especializações (nível 30): Mestre das Armas, General, Duelista e Sobrevivente. O código está em `scripts/combat/kits/kit_espadachim.gd` (mais `espadachim_estandarte.gd`, que desenha o estandarte provisório), e os números em `data/classe_espadachim.json`. Este pedido é a arte que ainda falta: efeitos próprios, ícones, o cavalo da Academia, o estandarte fincado e as armas do Mestre das Armas. As vertentes (proposta, nível 5 a 20) e as duas supremas da tecla Z estão em [Vertentes e supremas](#vertentes-e-supremas).

Legenda (✔, ◐, ○) e formato das pranchas: [README desta pasta](README.md).

## A classe em poucas linhas

- **Recurso: Fôlego.** Vai de 0 a 100 e começa cheio. Na luta, não volta sozinho: cada golpe do Talho que acerta dá +14; a Esquiva tira 8; as habilidades fortes gastam de 15 a 40. Fora da luta (3 s sem causar nem levar dano), volta 20 por segundo. Na HUD é uma barra na cor da classe com "Fôlego N" ao lado. A barra fica ciano enquanto dura a Têmpera de Campo; no Mestre das Armas o rótulo vira "N · Arma" (a arma em punho); o rótulo fica em latão enquanto a resposta do broquel está pronta.
- **Mecânica no R: Broquel.** Segurar R ergue o broquel à frente, virado para o mouse: o dano que vem de frente (até 100° para cada lado) cai pela metade, o empurrão fica em 25% e o passo fica a 55%. Uma faixa acima da barra de atalhos (a mesma do Diapasão do Mago) mostra o broquel assentando: 0,9 s de faixa, com a zona dourada de 0,12 a 0,40 s depois de erguer, e um marcador branco correndo da esquerda para a direita.
  - Golpe de frente com o marcador na zona dourada: **aparo**. Dano zero, +15 de Fôlego; quem bateu de perto fica atordoado 0,7 s, perde o golpe que preparava e é empurrado (tiro aparado só não fere); "Aparo!" em latão e a tela treme.
  - Soltar o R com o marcador na zona dourada: **resposta**. "Resposta!" em latão; por 1,2 s o próximo Talho bate 50% mais forte e dá +10 de Fôlego (uma barra em latão encolhe na faixa). Uma resposta a cada 2,5 s; enquanto ela não volta, a legenda da faixa diz "resposta em N s" e a zona dourada só apara.
  - O Espaço, o clique e qualquer técnica baixam o broquel. Aparo e resposta contam como mecânica bem feita no treino do prólogo.
- **Paleta.** Cor da classe `#e4b27b` (couro claro e areia). Metal, latão e textos de acerto em `#ebc888`. Lume (só na Têmpera de Campo) em ciano `#8ce6ff`. Faixa do Aparo de Sabre em prata `#dfe8ea`. Madeira do mastro `#7a5532`, contorno `#2a1c10`, faixa do pano em marfim `#f4e5c3`.
- **Fantasia.** A arma velha da província: espada de cadete, broquel de couro com aro e umbo de latão, farda da Academia de Armas do Império. Nada brilha, a não ser a Têmpera: ali a lâmina sua água e o corte deixa um risco de garoa no ar (é Lume, azul e úmido, não fogo). O Cavaleiro tem o cavalo da Academia e a cavalhada; o Errante tem poeira de estrada, sabre e couro curtido.

## Tabela das técnicas

Tecla: Q, E, F e T são as ativas (T abre no nível 10); Espaço é o posicionamento. A ordem nas teclas é a do jogador, então a tabela diz só o tipo.

| Id | Nome | Tipo | Nível | Arte hoje | Efeito usado | Ícone |
|---|---|---|---|---|---|---|
| `talho_de_espada` | Talho | básico (clique) | 1 | ✔ | `corte`, `estocada` | não precisa |
| `folego_de_cadete` | Fôlego de Cadete (broquel) | mecânica (R) | 1 | ◐ | `guarda` mantido, `estocada` | ○ pedir |
| `estocada_de_cadete` | Estocada de Cadete | ativa | 1 | ✔ | `estocada` | 0 (estocada) |
| `broquel_firme` | Broquel Firme | passiva | 2 | ○ | nenhum | ○ pedir |
| `meia_volta` | Meia-Volta | ativa | 3 | ✔ | `corte` | 2 (corte) |
| `broquelada` | Broquelada | ativa | 4 | ◐ | `guarda`, `repulsao` | 1 (guarda) |
| `pe_plantado` | Pé Plantado | passiva | 6 | ○ | nenhum | ○ pedir |
| `tempera_de_campo` | Têmpera de Campo | ativa | 7 | ◐ | `feixe` mantido | 3 (feixe) |
| `ordem_unida` | Ordem Unida | passiva | 8 | ○ | nenhum | ○ pedir |
| `carga_do_sertao` | Carga do Sertão (Cavaleiro) | ativa, marcante | 10 | ◐ | aviso em linha, `rolamento`, `repulsao`; sem cavalo | ○ pedir |
| `arranque_de_sela` | Arranque de Sela (Cavaleiro) | posicionamento (Espaço) | 11 | ◐ | `rolamento`, `repulsao`; sem cavalo | ○ pedir |
| `estandarte_jurado` | Estandarte Jurado (Cavaleiro) | passiva | 13 | ○ | estado `escudo` (Queiroz) | ○ pedir |
| `argolinha` | Argolinha (Cavaleiro) | ativa | 18 | ◐ | `estocada` | 6 (perfurante) |
| `talho_de_montante` | Talho de Montante (Cavaleiro) | ativa | 24 | ◐ | aviso em cone, `corte`, `repulsao` | ○ pedir |
| `arsenal_vivo` | Arsenal Vivo (Mestre das Armas) | ativa, marcante | 30 | ◐ | `corte`, `estocada` | ○ pedir |
| `troca_de_guarda` | Troca de Guarda (Mestre das Armas) | mecânica (troca o clique) | 30 | ◐ | `corte`, `estocada`; arma não aparece | ○ pedir |
| `toque_de_corneta` | Toque de Corneta (General) | ativa, marcante | 30 | ◐ | `repulsao` | ○ pedir |
| `estandarte_fincado` | Estandarte Fincado (General) | ativa | 32 | ○ | estandarte desenhado em código, `circulo`, `repulsao` | ○ pedir |
| `andanca` | Andança (Errante) | posicionamento (Espaço), marcante | 10 | ◐ | `corte` | ○ pedir |
| `sem_bandeira` | Sem Bandeira (Errante) | passiva | 12 | ○ | nenhum | ○ pedir |
| `corte_de_vereda` | Corte de Vereda (Errante) | ativa | 15 | ◐ | `corte` | ○ pedir |
| `folego_de_estrada` | Fôlego de Estrada (Errante) | passiva | 20 | ○ | nenhum | ○ pedir |
| `aparo_de_sabre` | Aparo de Sabre (Errante) | ativa | 25 | ◐ | `guarda` mantido, `corte` | ○ pedir |
| `ponto_final` | Ponto Final (Duelista) | ativa, marcante | 30 | ◐ | `estocada`, `repulsao` | ○ pedir |
| `desafio_de_honra` | Desafio de Honra (Duelista) | ativa | 32 | ◐ | `circulo` mantido, marca `marcado` | ○ pedir |
| `teimosia` | Teimosia (Sobrevivente) | ativa, marcante | 30 | ◐ | `ignicao` | ○ pedir |
| `osso_duro` | Osso Duro (Sobrevivente) | passiva | 31 | ○ | nenhum | ○ pedir |

Ícones já usados pelo Espadachim (cada um uma vez): 0, 1, 2, 3 e 6. Os pedidos de ícone novo entram em linhas novas da prancha `tecnicas_anime.png`.

Posições: "mão" é o ponto `jogador + direção × 17 + (0, −26)`. "Altura" é quanto acima do chão o efeito é desenhado. Tamanhos são a largura do efeito na tela. As áreas em círculo (Meia-Volta, giro do montante, estandarte) são elipses 2:1 no chão: o raio vale na horizontal, e na vertical vale a metade.

---

## Base (níveis 1 a 9)

### Talho
`talho_de_espada` · básico · nível 1 · clique esquerdo

- **No jogo.** Combo de 3 golpes na direção do mouse, um a cada 0,37 s (mais rápido com AGI); o terceiro espera 30% a mais. Parar de bater por 0,6 s além do intervalo recomeça o combo. Golpes 1 e 2: talho em leque de 83 px de alcance (52° para cada lado), 28 de dano × poder corpo a corpo, empurrão leve. Golpe 3: estocada numa linha de 112 px (faixa de 32 px), 36 de dano, empurrão maior. Cada golpe que acerta dá +14 de Fôlego (uma vez por golpe, não por alvo). O efeito do talho fica 41 px à frente, 23 px de altura, com 82 px; o da estocada fica no meio da linha, com 118 px.
- **Arte hoje.** ✔ `corte` nos dois talhos e `estocada` no terceiro golpe (os efeitos do Codex para o corte e a Estocada do Espadachim).
- **Pedido.** Nada obrigatório. Opcional: efeito `talho` (contato curto, 82 px, direcional): meia-lua de aço claro mais fina que o `corte`, com um desenho para cada lado do vaivém (o 1º golpe da direita para a esquerda, o 2º ao contrário; ou um só, com `espelha`).

### Fôlego de Cadete (broquel)
`folego_de_cadete` · mecânica · nível 1 · R

- **No jogo.** Segurar R ergue o broquel; soltar baixa. Números no resumo acima: −50% do dano de frente, empurrão ×0,25, passo a 55%, zona dourada de 0,12 a 0,40 s (faixa de 0,9 s), aparo (+15 de Fôlego, atacante de perto atordoado 0,7 s) e resposta (+50% no próximo Talho em até 1,2 s, +10 de Fôlego, uma a cada 2,5 s). Segurando além de 0,9 s, o marcador para no fim e o broquel continua erguido, só com a redução comum.
  - O broquel é um `guarda` mantido de 91 px, 15 px à frente e 28 px de altura, que gira com a mira; fica mais claro e dourado enquanto o marcador está na zona.
  - Aparo: `guarda` de 104 px, 18 px à frente, "Aparo!" e tremida de tela.
  - Resposta: preparo `estocada` de 58 px na mão por 0,12 s e "Resposta!"; o Talho da resposta solta também um `repulsao` de 64 px, 36 px à frente.
- **Arte hoje.** ◐ `guarda` (o efeito da Guarda do Codex) mantido diante do corpo; `estocada` no preparo da resposta. A faixa da HUD é desenho de código.
- **Pedido.**
  - Efeito `broquel` (laço, direcional, para `Fx.manter`): broquel redondo de couro com aro e umbo de latão erguido na altura do peito, visto de três quartos; 91 px. Dois desenhos de laço (um brilho leve correndo pelo aro). Se a folha do Espadachim ganhar uma pose de guarda (ver "Invocações e objetos"), o efeito vira só o brilho do aro.
  - Efeito `aparo_broquel` (contato, 104 px): estalo metálico no aro, estrela de faíscas brancas e latão e uma lasca de couro. Dissipação: as faíscas caem.
  - Efeito `resposta` (preparo de 0,12 s, 58 px): a espada recolhida junto ao corpo com um brilho curto de latão na ponta.
  - Ícone: um broquel de couro com aro de latão, uma lâmina cruzando atrás e uma faixa dourada no aro.

### Estocada de Cadete
`estocada_de_cadete` · ativa · nível 1 · começa na tecla Q

- **No jogo.** Preparo de 0,09 s na mão (58 px) e um passo na direção do mouse em 0,09 s (sem invulnerabilidade). 0,09 s depois, a estocada numa linha (faixa de 32 px), atravessando todos, com empurrão. Efeito `estocada` do comprimento da linha + 6%, no meio dela, 23 px de altura (151 px no grau 1).
  - Grau 1: 15 de Fôlego, 43 de dano, passo de 40 px, linha de 142 px. Recarga de 3 s.
  - Grau 2: 50 de dano, passo de 50 px, linha de 150 px.
  - Grau 3: 58 de dano, passo de 60 px, linha de 160 px; se acertar, devolve os 15 de Fôlego.
- **Arte hoje.** ✔ `estocada` e ícone 0.
- **Pedido.** Nada obrigatório. Opcional: poeira curta nos pés no passo (40 px).

### Broquel Firme
`broquel_firme` · passiva · nível 2

- **No jogo.** Sem precisar do R: golpe corpo a corpo (de até 120 px) que vem de frente perde 10%, 18% e 25% do dano, e cada golpe bloqueado dá +3, +4 e +5 de Fôlego. Grau 3: segura também tiros e flechas. Soma com o broquel erguido.
- **Arte hoje.** ○ Nenhuma (só o número de dano menor e a barra de Fôlego subindo).
- **Pedido.**
  - Opcional: efeito `bloqueio` (contato, 36 px): faísca curta no aro do broquel. O código passa a mostrar quando existir.
  - Ícone: um broquel de couro amassado de pancada, com o aro de latão reluzindo.

### Meia-Volta
`meia_volta` · ativa · nível 3

- **No jogo.** Preparo de 0,09 s na mão (`corte` de 58 px). 0,09 s depois, giro com a espada estendida: dano e empurrão em todos em volta (elipse no chão). Efeito `corte` com o dobro do raio de largura, centrado no corpo, 12 px de altura; a tela treme.
  - Grau 1: 35 de Fôlego, 58 de dano, raio de 112 px. Recarga de 7 s.
  - Grau 2: 66 de dano, raio de 120 px. Recarga de 6,5 s.
  - Grau 3: 30 de Fôlego, 74 de dano, raio de 128 px, empurrão bem maior. Recarga de 6 s.
- **Arte hoje.** ✔ `corte` (o do Corte Circular do Codex) e ícone 2.
- **Pedido.** Opcional: efeito `meia_volta` próprio (contato, 224 a 256 px, achatado): um anel completo de aço em elipse 2:1, com o rastro da lâmina fechando a volta.

### Broquelada
`broquelada` · ativa · nível 4

- **No jogo.** Preparo de 0,09 s na mão (`guarda` de 58 px). 0,09 s depois, pancada de broquel no inimigo mais perto à frente (cone curto, 49° para cada lado): dano, empurrão, atordoamento (chefes e elites não ficam atordoados), provocação (o alvo só ataca o Espadachim) e o alvo perde o golpe que preparava. Efeito `repulsao` de 80 px, 40 px à frente, 22 px de altura; a tela treme.
  - Grau 1: 20 de Fôlego, 25 de dano, 1 alvo a até 75 px, atordoado 0,8 s, provocado 3 s. Recarga de 7 s.
  - Grau 2: 32 de dano, atordoado 1 s. Recarga de 6 s.
  - Grau 3: 40 de dano, até 3 alvos a até 85 px, atordoado 1,2 s, provocado 4 s. Recarga de 5 s.
- **Arte hoje.** ◐ `guarda` no preparo e `repulsao` no contato. Ícone 1 (guarda).
- **Pedido.**
  - Efeito `broquelada` (contato, direcional, 80 px): o broquel batendo de chapa, onda curta de impacto em latão e poeira. As estrelinhas do atordoamento já vêm da marca de estado.
  - Ícone 1 serve; se for refeito, o broquel em movimento com linhas de impacto.

### Pé Plantado
`pe_plantado` · passiva · nível 6

- **No jogo.** Em luta (até 3 s depois de causar ou levar dano), cada segundo sem usar o Espaço (Esquiva, Arranque de Sela, Andança) soma dano: +2%, +3% e +4% por segundo, até +8%, +12% e +16%. Grau 3: no bônus máximo, os golpes empurram 50% mais. O Espaço ou o fim da luta zera o bônus.
- **Arte hoje.** ○ Nenhuma.
- **Pedido.**
  - Opcional: marca `pe_plantado` (laço discreto nos pés, 60 px) quando o bônus estiver no máximo: as botas cravadas, com poeira presa no chão.
  - Ícone: uma bota de montaria firme sobre terra rachada.

### Têmpera de Campo
`tempera_de_campo` · ativa · nível 7

- **No jogo.** Não gasta Fôlego. Preparo de 0,12 s na mão (`feixe` de 58 px) e um clarão `feixe` de 84 px saindo da mão; depois a lâmina fica acesa (`feixe` mantido de 46 px em ciano, preso na mão, 20 px à frente e 27 px de altura) e a barra do Fôlego fica ciano. Enquanto dura, cada alvo que o Talho acerta leva um dano de Lume a mais (× poder de Lume, sem crítico), com um `feixe` de 72 px 42 px à frente.
  - Grau 1: +10 de dano de Lume por alvo, 5 s. Recarga de 10 s.
  - Grau 2: +13, 6 s. Recarga de 10 s.
  - Grau 3: +16, 6 s; o último golpe do combo solta um corte de Lume numa linha de 180 px (faixa de 36 px, 32 de dano, sem crítico), mostrado por um `feixe` de 189 px. Recarga de 9 s.
- **Arte hoje.** ◐ `feixe` (o feixe arcano do Codex). Ícone 3 (feixe).
- **Pedido.**
  - Efeito `tempera` (laço, direcional, 46 px, para `Fx.manter`): o fio da espada aceso em Lume ciano `#8ce6ff`, suando gotas de água que escorrem e pingam. Preparo: a mão passa pela lâmina e o fio acende do punho à ponta.
  - Efeito `fio_de_garoa` (contato, 72 px): o risco de garoa no ar que o golpe deixa, gotas finas que caem e somem.
  - Efeito `corte_de_lume` (direcional, 189 px na tela, desenhado com 144 px para esticar): corte reto de Lume que voa e deixa garoa.
  - Ícone 3 serve; se for refeito, uma espada de cadete com o fio azul e gotas escorrendo.

### Ordem Unida
`ordem_unida` · passiva · nível 8

- **No jogo.** Empurrões, atordoamentos e quedas que o Espadachim recebe duram 20%, 40% e 60% menos. Grau 3: com Fôlego acima de 50, nada interrompe a habilidade que já saiu (a Andança, o Arsenal Vivo, a volta da Carga e o golpe do montante seguem mesmo se ele for atordoado).
- **Arte hoje.** ○ Nenhuma.
- **Pedido.** Só ícone: três cadetes em fila, de perfil, com a espada ao ombro.

---

## Cavaleiro (nível 10)

### Carga do Sertão
`carga_do_sertao` · ativa, marcante · nível 10

- **No jogo.** Puxa a lança (no Mestre das Armas). Aviso em linha no chão (72 px de largura, do comprimento do galope) na direção do mouse por 0,25 s; nesse tempo o Cavaleiro quase para (20% do passo) e um preparo `rolamento` de 64 px aparece no corpo. Depois galopa a 640 px/s, atravessando os inimigos e sem ser empurrado. Cada inimigo a até 36 px do corpo leva o dano uma vez, é jogado para o lado e cai (derrubado); `repulsao` de 70 px em cada um e a tela treme. Na largada, um `rolamento` de 110 px; a poeira é um `rolamento` de 80 px a cada 0,08 s atrás do Cavaleiro.
  - Grau 1: 30 de Fôlego, galope de 256 px (0,4 s), 80 de dano, queda de 0,5 s. Recarga de 12 s.
  - Grau 2: 95 de dano, queda de 0,7 s. Recarga de 11 s.
  - Grau 3: galope de 320 px (0,5 s), 110 de dano, queda de 0,9 s. 0,12 s depois, volta pela mesma linha com 60% do dano (66). Recarga de 10 s.
- **Arte hoje.** ◐ Não há cavalo: o próprio personagem corre, com os ecos do passo, a poeira do `rolamento` e o `repulsao` nos atropelados.
- **Pedido.**
  - O cavalo da Academia montado: ver "Invocações e objetos".
  - Efeito `galope_poeira` (laço curto, direcional, 80 a 110 px): terra vermelha levantada pelos cascos, saindo para trás.
  - Efeito `atropelo` (contato, 70 px, direcional para o lado): pancada com terra e lascas.
  - Ícone: um cavalo a galope de frente, com a lança baixa e poeira.

### Arranque de Sela
`arranque_de_sela` · posicionamento · nível 11 · Espaço

- **No jogo.** Ocupa o Espaço no lugar da Esquiva e vai na direção em que o jogador anda. Não gasta Fôlego. Preparo `rolamento` de 64 px (0,12 s) e um arranque de 120 px em 0,2 s, sem invulnerabilidade, mas sem ser empurrado e atravessando inimigos; `rolamento` de 95 px na largada. Quem está a até 34 px no caminho é jogado longe, com `repulsao` de 60 px.
  - Grau 1: recarga de 3 s.
  - Grau 2: recarga de 2,5 s; quem é empurrado perde o golpe que preparava.
  - Grau 3: 2 cargas.
- **Arte hoje.** ◐ `rolamento` e `repulsao`; sem cavalo.
- **Pedido.**
  - Efeito `arranque` (direcional, 95 px): o peito e a cabeça do cavalo aparecem por um instante na frente do Cavaleiro e somem num rastro de poeira. Se a folha montada existir, o código usa 0,2 s dela no lugar.
  - Ícone: um estribo com espora e uma linha de velocidade.

### Estandarte Jurado
`estandarte_jurado` · passiva · nível 13

- **No jogo.** Vale a Casa jurada na jornada do Cavaleiro (sem juramento, a Casa da família da origem De fora, ou a Studart, dona do picadeiro). Graus 1, 2 e 3 multiplicam o bônus por 1, 2 e 3:
  - Studart: +10% de Fôlego ganho. Queiroz: escudo de 6% da vida, que volta depois de 5 s sem levar dano. Caminha: +5% de defesa. Barroso: +4% de crítico. Alencar: +6% de dano das habilidades. Feitosa: +8% de dano do Talho. Frota: recargas 6% mais curtas.
  - Grau 3: os aliados a até 200 px recebem 6% menos dano.
- **Arte hoje.** ○ Nenhuma; o escudo da Queiroz usa a marca do estado `escudo`.
- **Pedido.**
  - Opcional: flâmula pequena nas costas ou na sela, desenhada em tons claros neutros para o código tingir com a cor da Casa.
  - Ícone: um estandarte enrolado preso à sela, com um laço de fita (em branco, para tingir).

### Argolinha
`argolinha` · ativa · nível 18

- **No jogo.** Puxa a lança (no Mestre das Armas). Preparo de 0,09 s na mão (`estocada` de 58 px). 0,09 s depois, estocada longa de lança numa linha de 230 px (faixa de 28 px), atravessando todos, com empurrão; o primeiro alvo da linha leva crítico garantido. Efeito `estocada` de 242 px no meio da linha, 23 px de altura.
  - Grau 1: 20 de Fôlego, 65 de dano. Recarga de 8 s.
  - Grau 2: 75 de dano. Recarga de 7 s.
  - Grau 3: 85 de dano; se o primeiro alvo morrer, metade da recarga volta. Recarga de 6 s.
- **Arte hoje.** ◐ `estocada` esticado. Ícone 6 (perfurante).
- **Pedido.**
  - Efeito `argolinha` (direcional, 242 px na tela, desenhado com 144 px para esticar): estocada longa de lança com fita, e uma argola de latão que brilha na ponta no contato.
  - Ícone 6 serve; se for refeito, a ponta de uma lança passando por uma argola pendurada numa fita.

### Talho de Montante
`talho_de_montante` · ativa · nível 24

- **No jogo.** Puxa o montante das costas. Preparo de 0,35 s (`corte` de 70 px na mão), quase parado (20% do passo), com um aviso em cone no chão (120 px, 63° para cada lado) que enche no mesmo tempo. Depois o golpe desce: dano, empurrão forte e queda em todos no cone; `corte` de 190 px 55 px à frente (20 px de altura) e `repulsao` de 110 px no chão 85 px à frente; a tela treme forte.
  - Grau 1: 40 de Fôlego, 90 de dano, queda de 0,6 s. Recarga de 10 s.
  - Grau 2: 105 de dano, queda de 0,8 s. Recarga de 9 s.
  - Grau 3: 120 de dano; com o Fôlego cheio, não gasta Fôlego. Recarga de 9 s.
- **Arte hoje.** ◐ `corte`, `repulsao` e o aviso em cone.
- **Pedido.**
  - Efeito `montante_preparo` (preparo longo de 0,35 s, 70 px): o montante subindo por cima do ombro, com um brilho correndo pela lâmina.
  - Efeito `montante` (contato, direcional, 190 px, achatado): lâmina larga descendo em arco e rachando o chão, com terra voando. Dissipação: poeira baixa.
  - Ícone: um montante de duas mãos fincado em chão rachado.

---

## Mestre das Armas (nível 30, Cavaleiro)

### Arsenal Vivo
`arsenal_vivo` · ativa, marcante · nível 30

- **No jogo.** Preparo de 0,09 s na mão (`corte` de 58 px) e 4 golpes sem pausa, um com cada arma (o primeiro em 0,09 s, os outros a cada 0,18 s; 0,63 s ao todo):
  1. Espada: leque de 95 px à frente (54° para cada lado); `corte` de 110 px, 45 px à frente.
  2. Lança: linha de 160 px (faixa de 32 px); `estocada` de 168 px, 84 px à frente.
  3. Montante: giro em volta (raio de 110 px), empurrão forte; `corte` de 220 px no corpo e a tela treme.
  4. Sabre: leque de 90 px (63° para cada lado); `corte` de 96 px, 40 px à frente. Termina com o sabre na mão ("Sabre" sobe da cabeça).
  - Grau 1: 40 de Fôlego, 42 de dano por golpe. Recarga de 14 s.
  - Grau 2: 48 de dano por golpe. Recarga de 13 s.
  - Grau 3: 54 de dano por golpe; o giro do montante derruba todos em volta por 0,6 s. Recarga de 12 s.
- **Arte hoje.** ◐ `corte` e `estocada`; a arma na mão não muda.
- **Pedido.**
  - Usa os efeitos das armas pedidos na Troca de Guarda (`golpe_lanca`, `golpe_montante`, `golpe_sabre`), mais um `giro_montante` (contato, 220 px, achatado): a lâmina larga fazendo a volta inteira rente ao chão.
  - Ícone: as quatro armas em leque (espada, lança, montante e sabre), atadas por uma fita da Academia.

### Troca de Guarda
`troca_de_guarda` · mecânica · nível 30 · troca o clique

- **No jogo.** Cada habilidade puxa a arma dela, e o Talho segue a arma em punho: espada (Estocada de Cadete, Meia-Volta, Broquelada), lança (Argolinha, Carga do Sertão), montante (Talho de Montante) e sabre (fim do Arsenal Vivo). Na troca, o nome da arma sobe da cabeça em latão e o rótulo da HUD vira "N · Arma". O primeiro golpe depois da troca bate 25% mais.
  - Espada: o Talho comum (2 talhos de 28 e uma estocada de 36).
  - Lança: 2 estocadas de 30 numa linha de 135 px (faixa de 30 px), a cada 0,42 s, +16 de Fôlego por acerto; `estocada` de 142 px.
  - Montante: 1 golpe largo de 55 num leque de 100 px (72° para cada lado), a cada 0,72 s, empurrão forte, +24 de Fôlego; `corte` de 130 px.
  - Sabre: 4 cortes de 21 num leque de 78 px (46° para cada lado), a cada 0,27 s, +10 de Fôlego; `corte` de 74 px.
- **Arte hoje.** ◐ Os efeitos do Talho; a folha do Espadachim só mostra a espada.
- **Pedido.**
  - As armas na mão: ver "Invocações e objetos".
  - Efeito `golpe_lanca` (contato, direcional, 142 px): estocada fina de lança com fita.
  - Efeito `golpe_montante` (contato, direcional, 130 px, achatado): arco largo e pesado.
  - Efeito `golpe_sabre` (contato, direcional, 74 px): risco curvo, rápido e estreito.
  - Ícone: duas armas trocando de mão, com uma seta em volta.

---

## General (nível 30, Cavaleiro)

### Toque de Corneta
`toque_de_corneta` · ativa, marcante · nível 30

- **No jogo.** Não gasta Fôlego. Preparo de 0,12 s na mão (`repulsao` de 58 px, a corneta na boca). O General ganha ataque (o dano dele sobe), e ele e os aliados a até 260 px ficam protegidos (recebem menos dano). Quatro `repulsao` saem em cruz até 150 px, "Toque de Corneta" sobe em latão e a tela treme.
  - Grau 1: +15% de ataque, 10% menos dano, 6 s. Recarga de 30 s.
  - Grau 2: +20%, 15% menos dano, 8 s. Recarga de 27 s.
  - Grau 3: +25%, 20% menos dano, 8 s; o toque tira lentidão e atordoamento do grupo. Recarga de 24 s.
- **Arte hoje.** ◐ `repulsao`.
- **Pedido.**
  - Efeito `corneta_preparo` (preparo de 0,12 s, 58 px): corneta de quartel de latão erguida à boca.
  - Efeito `toque` (contato, 300 px, achatado): ondas de som em elipse 2:1 saindo do General, com notas pequenas em latão. Dissipação: as ondas se abrem e somem.
  - Ícone: uma corneta de quartel com fita e borla.

### Estandarte Fincado
`estandarte_fincado` · ativa · nível 32

- **No jogo.** Finca o estandarte 28 px à frente: 40 de dano × poder corpo a corpo e empurrão forte em 110 px de raio; `circulo` de 220 px no ponto, quatro `repulsao` em cruz e a tela treme. O estandarte fica 8 s, com uma área de 150 px de raio em volta; só arde um por vez (fincar outro recolhe o anterior, que some em 0,35 s). Não é alvo dos inimigos. A cada 0,25 s, a área renova os bônus de quem está nela.
  - Grau 1: perto dele, o General causa +10% de dano. Recarga de 20 s.
  - Grau 2: +15%, e o General e os aliados recebem 10% menos dano. Recarga de 19 s.
  - Grau 3: +20% e 15% menos dano; inimigos na área ficam 20% mais lentos. Recarga de 18 s.
- **Arte hoje.** ○ Desenho de código (`espadachim_estandarte.gd`): mastro de madeira de 86 px, pano de uns 36 × 30 px na cor da classe com uma faixa marfim, tremulando; a área é uma elipse na cor da classe com borda e pulso lento.
- **Pedido.** Ver "Invocações e objetos" (folha do estandarte e a zona da aura).
  - Efeito `fincada` (contato, 220 px, achatado): o mastro cravando no chão com terra rachando em estrela.
  - Ícone: um estandarte fincado na terra com o pano ao vento.

---

## Errante (nível 10)

### Andança
`andanca` · posicionamento, marcante · nível 10 · Espaço

- **No jogo.** Ocupa o Espaço no lugar da Esquiva e vai na direção do mouse: 2 ou 3 passos de 56 px, cada um em 0,09 s, invulnerável e atravessando inimigos, com 0,04 s entre eles. Cada passo corta quem estiver no caminho (faixa de 80 px), com empurrão; `corte` de 96 px 18 px à frente a cada passo. Se nenhum passo acertar, gasta 8 de Fôlego (como a Esquiva); se algum acertar, não gasta.
  - Grau 1: 2 passos, 24 de dano cada. Recarga de 4 s.
  - Grau 2: 3 passos, 26 de dano cada. Recarga de 3,5 s.
  - Grau 3: 3 passos, 30 de dano cada. Recarga de 3 s.
- **Arte hoje.** ◐ `corte` e os ecos do passo da esquiva.
- **Pedido.**
  - Efeito `andanca` (contato, direcional, 96 px): corte baixo e rápido de sabre com poeira de estrada nos pés.
  - Ícone: pegadas de alpercata na terra, cortadas por um risco de lâmina.

### Sem Bandeira
`sem_bandeira` · passiva · nível 12

- **No jogo.** Sem aliado a até 220 px: +8%, +12% e +16% de dano. Graus 2 e 3: +2 e +3 de Fôlego por golpe do Talho que acerta. Grau 3: com 3 ou mais inimigos a até 130 px, recebe 10% menos dano.
- **Arte hoje.** ○ Nenhuma.
- **Pedido.** Só ícone: um mastro vazio, sem pano, fincado na beira da estrada.

### Corte de Vereda
`corte_de_vereda` · ativa · nível 15

- **No jogo.** Preparo de 0,09 s na mão (`corte` de 58 px). 0,09 s depois, talho largo de sabre num leque de 118 px à frente (74° para cada lado), com empurrão; +5 de Fôlego por alvo atingido. Efeito `corte` de 177 px, 52 px à frente.
  - Grau 1: 20 de Fôlego, 75 de dano. Recarga de 6 s.
  - Grau 2: 85 de dano. Recarga de 5,5 s.
  - Grau 3: 95 de dano; os atingidos sangram 10 por segundo por 3 s. Recarga de 5 s.
- **Arte hoje.** ◐ `corte`.
- **Pedido.**
  - Efeito `vereda` (contato, direcional, 177 px): talho largo de sabre que corta mato seco, com folhas e gravetos voando. Dissipação: os gravetos caem.
  - Ícone: um sabre abrindo caminho no mato seco.

### Fôlego de Estrada
`folego_de_estrada` · passiva · nível 20

- **No jogo.** A Esquiva e a Andança sem acerto gastam 5 e 3 de Fôlego (em vez de 8); no grau 3 não gastam, e cada passo da Andança que acerta dá +5 de Fôlego.
- **Arte hoje.** ○ Nenhuma.
- **Pedido.** Só ícone: um cantil de couro e um chapéu de palha à beira da estrada.

### Aparo de Sabre
`aparo_de_sabre` · ativa · nível 25

- **No jogo.** Não gasta Fôlego. Ergue o sabre: `guarda` mantido de 80 px, 15 px à frente e 28 px de altura, e a faixa acima dos atalhos fica prateada e esvazia no tempo da janela. O primeiro golpe que chegar, de qualquer lado, é aparado (dano zero, sem empurrão): o Errante vira para quem bateu e devolve um contra-corte num leque de 95 px (52° para cada lado), com `guarda` de 96 px, `corte` de 112 px e "Aparo!" em latão. No Duelista, aparar o desafiado zera a recarga.
  - Grau 1: janela de 0,4 s, contra-corte de 60. Recarga de 8 s.
  - Grau 2: janela de 0,5 s, 75. Recarga de 7 s.
  - Grau 3: janela de 0,5 s, 90 e +20 de Fôlego. Recarga de 6 s.
- **Arte hoje.** ◐ `guarda` e `corte`.
- **Pedido.**
  - Efeito `aparo_sabre` (laço curto, direcional, 80 px): o sabre atravessado na horizontal diante do corpo, com um brilho prata `#dfe8ea` correndo pelo fio.
  - Efeito `contra_corte` (contato, 112 px): estalo do aparo com faíscas prateadas, seguido de um corte curto em diagonal.
  - Ícone: dois sabres se cruzando, com faíscas no ponto de encontro.

---

## Duelista (nível 30, Errante)

### Ponto Final
`ponto_final` · ativa, marcante · nível 30

- **No jogo.** Preparo de 0,09 s na mão (`estocada` de 58 px). 0,09 s depois, punhalada no inimigo mais perto à frente (95 px, 46° para cada lado). Se o alvo está com pouca vida (até o limite do grau), morre na hora, sem rolar crítico: "Ponto Final" em latão sobre ele, `repulsao` de 90 px e a tela treme. Chefe e elite não morrem assim: levam o triplo do dano. Fora do limite, é um golpe comum (pode ser crítico). Efeito `estocada` de 96 px no alvo; sem alvo, `estocada` de 90 px no ar.
  - Grau 1: 30 de Fôlego, 120 de dano, limite de 15% da vida. Recarga de 12 s.
  - Grau 2: 140 de dano, limite de 20%. Recarga de 11 s.
  - Grau 3: 160 de dano, limite de 25%; se matar, a recarga zera. Recarga de 10 s.
- **Arte hoje.** ◐ `estocada` e `repulsao`.
- **Pedido.**
  - Efeito `ponto_final` (contato, 96 px): punhal curto entrando, e um ponto de luz em latão que fica um instante e se apaga, como o ponto no fim de uma frase.
  - Ícone: um punhal com um ponto em latão na ponta.

### Desafio de Honra
`desafio_de_honra` · ativa · nível 32

- **No jogo.** Escolhe o inimigo mais perto do mouse a até 320 px do Duelista; sem ninguém, não sai (aviso "Nenhum adversário ao alcance do desafio."). Preparo de 0,12 s na mão (`estocada` de 58 px) apontado para ele; um `circulo` de 64 px fica nos pés do alvo enquanto dura e "Desafiado" sobe em latão. Enquanto a marca dura, o desafiado leva mais dano do Duelista, e aparar um golpe dele (com o broquel no R ou com o Aparo de Sabre) zera a recarga do Aparo de Sabre.
  - Grau 1: +10% de dano nele, 10 s. Recarga de 15 s.
  - Grau 2: +15%, 12 s. Recarga de 14 s.
  - Grau 3: +20%, 12 s; todo contra-corte do Aparo de Sabre no desafiado é crítico. Recarga de 13 s.
- **Arte hoje.** ◐ `circulo` mantido nos pés do alvo e a marca do estado `marcado`.
- **Pedido.**
  - Marca `desafiado` (acima da cabeça, 22 px): uma luva de couro atirada.
  - Efeito `campo_de_honra` (laço no chão, elipse 2:1, 64 px): círculo riscado na terra, como o campo de honra no alto da serra.
  - Ícone: uma luva atirada ao chão diante de um sabre.

---

## Sobrevivente (nível 30, Errante)

### Teimosia
`teimosia` · ativa, marcante · nível 30

- **No jogo.** Não gasta Fôlego. Por alguns segundos a vida não cai abaixo de 1, nada empurra o Sobrevivente e parte do dano que ele causa vira cura. `ignicao` de 110 px no corpo ao ativar, `ignicao` mantido de 70 px nos pés enquanto dura e "Teimosia".
  - Grau 1: 4 s, 20% do dano em cura. Recarga de 50 s.
  - Grau 2: 5 s, 30%. Recarga de 45 s.
  - Grau 3: 6 s, 40%; no fim, o Fôlego vai a 100 ("Fôlego!"). Recarga de 40 s.
- **Arte hoje.** ◐ `ignicao`, que parece fogo; precisa de arte própria.
- **Pedido.**
  - Efeito `teimosia` (contato, 110 px): o pé batendo no chão e a terra seca rachando em volta.
  - Efeito `teimosia_laco` (laço, 70 px, nos pés): poeira e suor subindo do corpo, um contorno de terra seca em volta; nada de fogo.
  - Ícone: uma mão de couro curtido fechada sobre a terra rachada.

### Osso Duro
`osso_duro` · passiva · nível 31

- **No jogo.** +1% de dano a cada 5 s de luta, até +10%, +15% e +20%. Abaixo de metade da vida, +5%, +10% e +15% de dano; no grau 3 também 10% menos dano recebido. A luta acaba depois de 3 s sem causar nem levar dano.
- **Arte hoje.** ○ Nenhuma.
- **Pedido.** Só ícone: um osso de boi cruzado com um facão.

---

## Vertentes e supremas

As vertentes são proposta (2026-12-02): o desenho e os números estão em [design/vertentes/espadachim.md](../../design/vertentes/espadachim.md), os dados em `data/classe_espadachim.json` → `vertentes` e o código das supremas no `kit_espadachim.gd`. São duas, cada uma com 8 talentos (passivos, sem tecla) e uma suprema na tecla Z (nível 20). Os talentos não têm efeito na tela: pedem só ícone. Todo talento e suprema está com `"icone": -1` até a linha nova da prancha `tecnicas_anime.png` chegar.

- **Guarda do Forte** (proteção e controle): o broquel na frente e o grupo atrás. Paleta: couro `#e4b27b`, latão `#ebc888`, pedra cinza quente e cal em marfim `#f4e5c3`.
- **Ponta e Fio** (dano e contra-ataque): estocada (ponta) e talho (fio). Paleta: prata `#dfe8ea` e latão `#ebc888`, com a luz pálida do fio na cor da classe `#e4b27b`.

### Ícones dos talentos

| Id | Talento | Vertente | Nível | Arte hoje | Ícone pedido |
|---|---|---|---|---|---|
| `corpo_de_praca` | Corpo de Praça | Guarda do Forte | 5 | ○ | Farda de cadete dobrada, com a caneca de lata da ração em cima |
| `aro_de_latao` | Aro de Latão | Guarda do Forte | 5 | ○ | O aro de latão do broquel em destaque, reluzindo, com uma marca de golpe no couro |
| `broquel_assentado` | Broquel Assentado | Guarda do Forte | 7 | ○ | O broquel preso ao antebraço pelas correias, com uma faixa dourada correndo pelo aro |
| `pancada_de_chapa` | Pancada de Chapa | Guarda do Forte | 8 | ○ | O broquel batendo de chapa, com linhas de impacto e uma estrela de pancada |
| `cobre_a_retirada` | Cobre a Retirada | Guarda do Forte | 9 | ○ | Um broquel na frente e duas silhuetas pequenas recuando atrás dele |
| `nao_arreda` | Não Arreda | Guarda do Forte | 11 | ○ | Um marco de légua de pedra na beira da estrada, com uma espada encostada |
| `formar_quadrado` | Formar Quadrado | Guarda do Forte | 13 | ○ | Quatro broquéis em quadrado vistos de cima, com as pontas das espadas para fora |
| `aro_cravejado` | Aro Cravejado | Guarda do Forte | 15 | ○ | O aro do broquel com cravos de latão em volta e uma faísca num deles |
| `pedra_de_amolar` | Pedra de Amolar | Ponta e Fio | 5 | ○ | Uma pedra de amolar com o fio da espada passando e faíscas curtas |
| `achar_a_brecha` | Achar a Brecha | Ponta e Fio | 5 | ○ | Um olho espiando pelo vão entre duas lâminas cruzadas |
| `pulso_ligeiro` | Pulso Ligeiro | Ponta e Fio | 7 | ○ | O punho da espada na mão, com linhas de velocidade em volta do pulso |
| `contratempo` | Contratempo | Ponta e Fio | 8 | ○ | Duas lâminas: a de baixo desvia a de cima, e uma seta em latão volta contra quem atacou |
| `estocada_funda` | Estocada Funda | Ponta e Fio | 9 | ○ | A ponta da espada atravessando um boneco de pano de treino até a guarda |
| `folego_roubado` | Fôlego Roubado | Ponta e Fio | 11 | ○ | Um sopro de ar saindo de um risco de corte e voltando para a mão fechada do Espadachim |
| `passo_de_banda` | Passo de Banda | Ponta e Fio | 12 | ○ | A silhueta do Espadachim de perfil, girando de lado, e a lâmina entrando na diagonal |
| `acerto_de_contas` | Acerto de Contas | Ponta e Fio | 15 | ○ | Um recibo de papel cortado ao meio por uma lâmina |

### Pedra e Cal
`pedra_e_cal` · suprema da Guarda do Forte · nível 20 · tecla Z

- **No jogo.** Não gasta Fôlego; recarga de 100 s. Depois do preparo, nada interrompe.
  - Preparo de 0,4 s, quase parado (20% do passo): preparo `guarda` de 72 px na mão e um aviso em círculo de 150 px em latão preso ao corpo. "Pedra e Cal" sobe em latão.
  - Pancada: 130 de dano, empurrão, atordoa 1 s e provoca 4 s em todos no círculo. `circulo` de 300 px no chão (8 px de altura), `guarda` de 110 px 18 px à frente (26 px de altura), quatro `repulsao` em cruz (a rajada do Estandarte Fincado, até 150 px) e tremida forte.
  - Muralha: `circulo` mantido de 300 px no chão, em latão, por 6 s, no ponto onde ele cravou. Quem está dentro recebe 30% menos dano (Espadachim e aliados, marca `protegido`) ou fica 30% mais lento (inimigos, marca `lento`). O Espadachim fica firme. A faixa acima dos atalhos esvazia em latão.
  - A muralha cai: cone de 190 px na direção do mouse, 220 de dano e queda de 1 s. `onda` de 209 px a 85 px à frente (10 px de altura), `repulsao` de 120 px a 114 px à frente e tremida forte.
- **Arte hoje.** ◐ `guarda`, `circulo`, `repulsao` e `onda`; o aviso no chão é desenho de código.
- **Pedido.**
  - Efeito `pedra_e_cal_preparo` (preparo de 0,4 s, 72 px): o broquel erguido acima da cabeça com as duas mãos, o aro de latão acendendo, pronto para descer.
  - Efeito `pedra_e_cal` (contato, 300 px, elipse 2:1, achatado): o broquel cravado de borda no chão, a terra rachando em anel e pó de cal branco subindo. Dissipação: o pó assenta devagar.
  - Efeito `muralha` (laço de 6 s para `Fx.manter`, 300 px, elipse 2:1 no chão): um anel baixo de pedra e cal, como o pé da muralha de um forte, transparente o bastante para ver os inimigos dentro; juntas em latão e um fio de pó de cal subindo. Dois ou três desenhos de laço.
  - Efeito `muralha_cai` (contato, direcional, 210 px, achatado): a muralha tombando para a frente em blocos, com uma onda de pó branco. Dissipação: pó baixo rente ao chão.
  - Ícone: um broquel de couro cravado de borda num muro de pedra e cal.

### Fio da Navalha
`fio_da_navalha` · suprema da Ponta e Fio · nível 20 · tecla Z

- **No jogo.** Não gasta Fôlego; recarga de 90 s. Precisa poder andar. Depois do preparo, nada interrompe.
  - Preparo de 0,25 s: preparo `estocada` de 64 px na mão e um aviso em círculo de 220 px em prata preso ao corpo. "Fio da Navalha" sobe em prata.
  - Seis talhos em 0,66 s: a cada 0,11 s, um passo curto e invulnerável (até 130 px, com os ecos do passo da Esquiva) até o próximo inimigo do círculo e um corte de 45 de dano; `corte` de 92 px direcional no alvo (24 px de altura), tremida leve. Com um inimigo só, os seis vão nele; sem inimigo, saem à frente.
  - A ponta, 0,08 s depois: passo até o primeiro escolhido (o mais perto do mouse), preparo `estocada` de 64 px na mão e a estocada de 150 de dano, crítico garantido, com sangramento de 4 s. `estocada` de 150 px 30 px antes do alvo, `repulsao` de 104 px no alvo, "Ponta!" em prata e tremida forte.
- **Arte hoje.** ◐ `estocada`, `corte` e `repulsao`; o aviso no chão é desenho de código.
- **Pedido.**
  - Efeito `fio_da_navalha_preparo` (preparo de 0,25 s, 64 px): a lâmina recolhida junto ao quadril, com um fio de luz pálida correndo da guarda à ponta.
  - Efeito `talho_da_navalha` (contato, direcional, 92 px): risco fino e reto de luz pálida, prata com a borda na cor da classe (`#e4b27b`), que corta o ar e some depressa. Se der, 2 ou 3 ângulos diferentes para os talhos seguidos não parecerem iguais.
  - Efeito `ponta_da_navalha` (contato, direcional, 150 px, achatado 0,7): a estocada abre atrás do alvo um rasgo de luz, como um risco de luz na linha da lâmina. Dissipação: a luz se fecha num ponto e apaga.
  - Opcional: efeito `rastro_da_navalha` (laço curto de 0,1 s, 60 px): o eco do Espadachim em prata entre um passo e outro, mais nítido que o eco da Esquiva.
  - Ícone: uma lâmina de espada contra o horizonte, com meio sol nascendo atrás, em prata e latão.

---

## Invocações, objetos e desenhos provisórios

Estes pedidos também estão listados para o [pedido de mobs](mobs.md), porque entram no mundo como objetos ou folhas de personagem.

| Id provisório | O que é hoje | Pedido |
|---|---|---|
| `estandarte_fincado` | Desenho de código (`espadachim_estandarte.gd`): mastro de 86 px, pano de uns 36 × 30 px na cor da classe com faixa marfim, tremulando, e a área em elipse 2:1 de 150 px de raio com borda pulsando. Não é ator: não tem vida nem colisão. | Folha `assets/visuais/estandarte_fincado.png`: estandarte de quartel de madeira e pano, uns 90 px de altura na tela, ponta de ferro cravada no chão. Quadros: fincar (3), tremulando em laço (4) e recolher (3). Uma vista só serve. Pano em tons claros neutros (o código tinge com a cor da classe ou da Casa). Mais a zona `aura_estandarte` (laço, elipse 2:1, 300 px): anel de poeira assentada e linhas de formação no chão, transparente o bastante para ver os inimigos. |
| cavalo da Academia | Não existe: a Carga do Sertão e o Arranque de Sela movem o próprio personagem, com poeira. | Folha `assets/visuais/espadachim_montado.png` no formato anime compacto (128 × 128 por célula, chão no pixel (64, 107), 8 direções): o Espadachim no cavalo da Academia (alazão de sela de couro e fivelas de latão), com galope (4 quadros), arranque (2) e a lança baixa. Confira a escala ao lado do jogador a pé no cais. Se for mais fácil, o cavalo sozinho (`cavalo_academia.png`) com o mesmo chão e o código põe o cavaleiro por cima. |
| armas do Mestre das Armas | A folha do Espadachim só tem a espada (e o broquel); a troca aparece só no texto e na HUD. | Colunas de ataque com lança, montante e sabre nas 8 direções: ou três folhas (`espadachim_lanca.png`, `espadachim_montante.png`, `espadachim_sabre.png`) só com as colunas de ataque, ou uma camada de arma separada. A camada separada precisa de código novo no `Player`. |
| broquel erguido | `guarda` mantido na frente do corpo. | Uma pose de guarda na folha do Espadachim (8 direções, 1 ou 2 quadros): o broquel erguido na altura do peito e a espada recolhida. Com ela, o efeito `broquel` fica só como brilho do aro. |

Quando a arte chegar, a troca no código é pequena: o id do efeito novo entra no campo `"efeito"` da técnica e no `kit_espadachim.gd` no lugar do provisório; a folha do estandarte entra no `espadachim_estandarte.gd` no lugar do `_draw`; o cavalo e as armas precisam de um ponto no `Player` para trocar a folha durante a carga e conforme a arma em punho.
