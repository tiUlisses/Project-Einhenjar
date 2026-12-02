# Pedidos de arte: Acólito

O Acólito inteiro já funciona no jogo: a base (níveis 1 a 9), as linhas Sacerdote e Monge (nível 10, com as variantes do Espaço) e as quatro especializações (nível 30): Capelão, Profano, Monge de Ferro e Asceta. O código está em `scripts/combat/kits/kit_acolito.gd` (mais `acolito_zona.gd`, que desenha o provisório das velas, do incenso e da sacristia), e os números em `data/classe_acolito.json`. Este pedido é a arte que ainda falta: efeitos próprios, ícones, a vela de novena e as zonas no chão.

Legenda (✔, ◐, ○) e formato das pranchas: [README desta pasta](README.md).

## A classe em poucas linhas

- **Recurso: Graça.** Máximo de 100 (+1% por ponto de INT). Nunca usa Lume. Vem da reza (R), dos golpes de bordão (+3 por golpe que acerta) e, fora de luta (4 s sem bater nem apanhar), volta sozinha 11 por segundo até a metade do máximo. Na HUD é uma barra dourada com "Graça N" ao lado. No Monge, uma fileira de contas douradas embaixo da barra mostra as contas do terço (10, 15 ou 20). No Profano, a barra vira o sangue (vermelho, com uma marca branca em 15% da vida) e o rótulo "Sangue próprio".
- **Mecânica no R: Terço de Caminho.** Segure R para rezar andando a 50% da velocidade. A cada 0,4 s passa uma conta (+5 de Graça); a dezena inteira (10 contas, 4 s) dá +10 de Graça, cura 4% da vida e conta como mecânica bem feita no treino. Bater, usar habilidade, esquivar ou soltar o R interrompe, e a dezena recomeça. A faixa acima dos atalhos (224 × 7 px) mostra as 10 contas acendendo, a cruz do terço no fim e a legenda "R   Terço de Caminho   conta N de 10". Com menos de 20% de Graça, a faixa aparece apagada com "R   Terço de Caminho: segure para rezar".
- **Toda a classe escala com INT** (poder de fé), até os socos do Monge. Curas, escudos e dano das técnicas multiplicam pelo poder de fé.
- **Paleta.** Cor da classe `#ffe3a1` (luz de vela). Latão de igreja `#ebc888`. Cera creme `#efe4c8`. Fumaça de incenso cinza quente `#e0d9c2`. Água benta azul pálido `#bde6ff` com brilho prateado. Madeira de pau-ferro `#5a3a22` (contas do Monge). Profano: vermelho-ferrugem `#b0303f` e violeta escuro `#3a1830`, sem vermelho vivo de sangue.
- **Fantasia.** A fé do povo do Ceará de 1850: terço, bordão de romeiro, vela de novena, sino da matriz, turíbulo, escapulário e água benta da pia da Sé. Nada de paladino de videogame, cruz em chamas ou armadura de cruzado. Os objetos são de igreja de vila, gastos e cuidados, e a luz é de vela, não de Lume.
- **Leitura sensível.** Objetos católicos aparecem com respeito: nada quebrado, profanado ou usado como piada. A luz queima só mortos, assombrações e crias dos Antigos. A Chaga do Profano não mostra corte, lâmina nem sangue jorrando (ver a seção dele). Nada que lembre religiões afro-brasileiras ou indígenas vivas.

## Tabela das técnicas

Tecla: Q, E, F e T são as ativas (T abre no nível 10); Espaço é o posicionamento. A ordem nas teclas é a do jogador, então a tabela diz só o tipo.

| Id | Nome | Tipo | Nível | Arte hoje | Efeito usado | Ícone |
|---|---|---|---|---|---|---|
| `bordoada_de_acolito` | Bordoada | básico (clique) | 1 | ◐ | `corte`, `estocada`, projétil `graca` ✔ | não precisa |
| `terco_de_caminho` | Terço de Caminho | mecânica (R) | 1 | ◐ | `circulo` em laço, `prece` | ○ pedir |
| `vela_de_novena` | Vela de Novena | ativa | 1 | ○ | vela e luz procedurais, `circulo` | 11 (círculo) ◐ |
| `joelho_calejado` | Joelho Calejado | passiva | 2 | ○ | nenhum | ○ pedir |
| `badalada_da_matriz` | Badalada da Matriz | ativa | 3 | ◐ | `repulsao` ×4 | ○ pedir |
| `escapulario_bento` | Escapulário Bento | ativa | 4 | ◐ | `prece`, `guarda`, `repulsao` | 1 (guarda) ◐ |
| `pe_de_romeiro` | Pé de Romeiro | passiva | 5 | ○ | nenhum | ○ pedir |
| `turibulo_aceso` | Turíbulo Aceso | ativa | 7 | ◐ | `rolamento`, `circulo`, nuvem procedural | ○ pedir |
| `ronda_de_enfermaria` | Ronda de Enfermaria | passiva | 8 | ○ | nenhum | ○ pedir |
| `bencao_do_sacerdote` | Bênção (Sacerdote) | ativa, marcante | 10 | ✔ | `prece` (era a Prece de Cura) | 9 (prece) ✔ |
| `ao_pe_do_leito` | Ao Pé do Leito (Sacerdote) | posicionamento (Espaço) | 11 | ◐ | `rolamento`, `prece` | ○ pedir |
| `vigilia_de_cabeceira` | Vigília de Cabeceira (Sacerdote) | ativa (segurar) | 15 | ◐ | `prece` em laço | ○ pedir |
| `pao_repartido` | Pão Repartido (Sacerdote) | passiva | 20 | ○ | só o número da cura | ○ pedir |
| `sacristia_aberta` | Sacristia Aberta (Sacerdote) | ativa | 25 | ◐ | `circulo`, círculo de giz procedural | ○ pedir |
| `exercito_de_velas` | Exército de Velas (Capelão) | ativa, marcante | 30 | ◐ | `circulo` em laço, velas procedurais | ○ pedir |
| `agua_da_se` | Água da Sé (Capelão) | ativa | 32 | ◐ | `prece`, `repulsao` tingido de azul | 4 (onda) ◐ |
| `chaga_do_sem_nome` | Chaga do Sem-Nome (Profano) | ativa, marcante | 30 | ◐ | `repulsao` tingido, fio procedural | ○ pedir |
| `sangue_proprio` | Sangue Próprio (Profano) | mecânica (troca o clique) | 30 | ◐ | `estocada` tingido | ○ pedir |
| `palma_firme` | Palma Firme (Monge) | ativa, marcante | 10 | ◐ | `repulsao` | 10 (repulsão) ✔ |
| `terco_de_pau_ferro` | Terço de Pau-Ferro (Monge) | mecânica (troca o clique) | 10 | ◐ | `estocada` | ○ pedir |
| `atalho_da_serra` | Atalho da Serra (Monge) | posicionamento (Espaço) | 12 | ◐ | `rolamento` | ○ pedir |
| `jejum_de_novico` | Jejum de Noviço (Monge) | passiva | 15 | ○ | nenhum | ○ pedir |
| `mao_de_pilao` | Mão de Pilão (Monge) | ativa | 20 | ◐ | `repulsao`, `corte` | ○ pedir |
| `voto_de_pedra` | Voto de Pedra (Monge de Ferro) | ativa, marcante | 30 | ◐ | `guarda` em laço, `repulsao` | ○ pedir |
| `postura_de_portao` | Postura de Portão (Monge de Ferro) | mecânica | 30 | ◐ | `guarda` | ○ pedir |
| `juizo_final` | Juízo Final (Asceta) | ativa, marcante | 30 | ◐ | `estocada`, `repulsao` | ○ pedir |
| `terco_cheio` | Terço Cheio (Asceta) | passiva | 31 | ○ | nenhum | ○ pedir |

Ícones já usados pelo Acólito (cada um uma vez): 1, 4, 9, 10 e 11. O 10 (palma aberta empurrando luz) ficou na Palma Firme, onde a imagem cabe; a Badalada, que herdou os números da Repulsão do protótipo, pede um sino próprio. O 4 (onda verde-água) está na Água da Sé só até chegar o aspersório. Os pedidos de ícone novo entram em linhas novas da prancha `tecnicas_anime.png`.

Posições: "mão" é o ponto `jogador + direção × 17 + (0, −26)`. "Altura" é quanto acima do chão o efeito é desenhado. Tamanhos são a largura do efeito na tela. Raios de área são no chão (elipse 2:1 na tela). O preparo dura 0,09 s e o contato vem 0,09 s depois, salvo onde está dito.

### De onde veio a arte do protótipo

O protótipo do Codex tinha três técnicas genéricas do Acólito. Elas saíram da árvore e os números e efeitos foram para técnicas do desenho:

- **Prece de Cura** (cura 45 em volta, `prece` 88 px a 36 px de altura, ícone 9) virou a **Bênção** do Sacerdote.
- **Repulsão** (pulso de 118 px com empurrão, quatro `repulsao` nos pontos cardeais) virou a **Badalada da Matriz**.
- **Círculo de Graça** (área de 110 px com aviso de 0,32 s, dano e cura) virou o **Turíbulo Aceso**.
- A **luz votiva** (projétil `graca`) virou a segunda metade da Bordoada: a estocada com a ponta do bordão solta a luz. O golpe básico é de bordão (corpo a corpo curto), como pede o desenho da classe e a fala do Padre-mestre no treino ("Bordão firme, e cada golpe que acerta devolve um pouco de Graça"); a luz votiva dá alcance médio ao segundo golpe.

---

## Base (níveis 1 a 9)

### Bordoada
`bordoada_de_acolito` · básico · nível 1 · clique esquerdo

- **No jogo.** Um golpe a cada 0,36 s (mais rápido com AGI), alternando dois:
  - **Varredura:** arco de 80 px à frente (abertura de uns 115°), empurrão leve. Efeito `corte` de 84 px em `jogador + direção × 34`, 22 px de altura.
  - **Estocada:** linha de 80 px (28 px de largura) à frente, empurrão leve. Efeito `estocada` de 76 px em `mão + direção × 24`. Da ponta (80 px à frente) sai a luz votiva: projétil `graca` a 565 px/s por 0,42 s (mais uns 240 px), que atravessa 1 inimigo e não acerta de novo quem já levou a ponta do bordão.
  - Dano de 15 a 18 por golpe × poder de fé; crítico base de 6%. Cada golpe que acerta dá 3 de Graça. Depois de 0,9 s sem bater, o par recomeça pela varredura.
- **Arte hoje.** ◐ `corte` (círculo dourado do corte giratório) e `estocada` emprestados; ✔ o projétil `graca` é o do Codex.
- **Pedido.**
  - Efeito `bordoada` (direcional, aponta para Leste): arco curto de bordão de madeira escura, rastro de luz de vela, meia-lua de uns 115°; 84 px. Contato com o estalo da madeira; dissipação em fiapos de luz.
  - Efeito `estocada_bordao` (direcional): o bordão estocando reto, a ponta acendendo como pavio e soltando a luz votiva; 76 px, achatado.
  - Opcional: um respingo de luz votiva no acerto (40 px), com cera de vela caindo.

### Terço de Caminho
`terco_de_caminho` · mecânica · nível 1 · R (segurar)

- **No jogo.** Ver "A classe em poucas linhas". Enquanto reza, um `circulo` de 70 px fica em laço nos pés (20 px de altura) e segue o Acólito. Na dezena: `prece` de 88 px a 36 px de altura e "Dezena!" subindo da cabeça.
  - Grau único: conta a cada 0,4 s, +5 de Graça; dezena: +10 de Graça e cura de 4% da vida; anda a 50% (65% e 80% com o Pé de Romeiro).
- **Arte hoje.** ◐ `circulo` em laço e `prece`. A faixa e as contas da HUD são desenho de código (círculos de 4,6 px e uma cruz de traço).
- **Pedido.**
  - Efeito `terco_reza` (para `Fx.manter`): contas de luz girando devagar em volta das mãos postas, em elipse 2:1, deixando um rastro fino de luz de vela; 70 px. Discreto: o jogador anda com isso por vários segundos.
  - Efeito `dezena` (contato): a cruz do terço acendendo acima da cabeça, com as 10 contas acesas em roda; 88 px. Dissipação: as contas se apagam uma a uma, subindo.
  - HUD (opcional): conta apagada e acesa em 10 × 10 px e a cruz do terço em 10 × 16 px, para a faixa acima dos atalhos.
  - Ícone: mãos de romeiro segurando um terço de contas de madeira, com um bordão encostado.

### Vela de Novena
`vela_de_novena` · ativa · nível 1 · começa na tecla Q

- **No jogo.** Preparo `prece` de 58 px na mão. A vela é fincada no ponto do mouse (até 260 px). A luz (círculo de 90 px de raio, 110 px no grau 3) fica no chão e, a cada 0,5 s, cura os aliados na luz e queima mortos e assombrações (hoje: Fuliginoso e Devedor). Uma vela por vez: uma nova apaga a anterior. No contato aparece um `circulo` de 2 × raio, a 0,33 × raio de altura.
  - Grau 1: 25 de Graça; arde 5 s; cura 10 por segundo; queima 12 por segundo. Recarga de 10 s.
  - Grau 2: arde 6 s; cura 13; queima 16. Recarga de 9,5 s.
  - Grau 3: arde 7 s em 110 px; cura 16; queima 20; ao apagar devolve 10 de Graça. Recarga de 9 s.
- **Arte hoje.** ○ A vela é desenho de código (`acolito_zona.gd`, estilo "vela"): toco de cera creme de uns 30 px, pavio e chama tremendo, sombra; a luz é uma elipse dourada no chão e uma `PointLight2D` quente. Ícone 11 (círculo com cruz) provisório.
- **Pedido.**
  - Folha `assets/visuais/vela_de_novena.png` (objeto, ver também [mobs.md](mobs.md)): vela de novena comprida, cera creme com uma fita estreita, fincada num pires de barro; uns 30 px de altura na tela. Quadros: acender (3), arder em laço (4, chama tremendo e cera escorrendo devagar) e apagar (3, fumacinha subindo). Uma vista só serve.
  - Efeito `luz_de_vela` (laço, para `Fx.manter`): luz quente no chão em elipse 2:1, com borda suave e pingos de cera brilhando; 180 a 220 px.
  - Efeito `queima_de_vela` (contato, 48 px): faísca dourada que estala no peito do morto ou da assombração atingida.
  - Ícone: uma vela de novena acesa num pires de barro, com um halo pequeno.

### Joelho Calejado
`joelho_calejado` · passiva · nível 2

- **No jogo.** +5%, +10% e +15% de vida máxima. Grau 2: rezando, recebe 10% menos dano. Grau 3: 20% menos e não é empurrado enquanto reza.
- **Pedido.** Só ícone: um joelho de hábito remendado sobre um degrau de pedra gasto, com um terço pendurado.

### Badalada da Matriz
`badalada_da_matriz` · ativa · nível 3

- **No jogo.** Preparo `repulsao` de 58 px na mão, para cima. O bordão bate no chão: todos num círculo de 118 px de raio em volta (130 px nos graus 2 e 3) levam dano, empurrão forte (370) e ficam 40% mais lentos. Quatro `repulsao` nos pontos cardeais (em `centro + direção × (0,5; 0,3) × raio`, 12 px de altura, largura = raio) e tremor de tela.
  - Grau 1: 18 de Graça, 33 de dano, lentidão de 1,5 s. Recarga de 6 s.
  - Grau 2: 40 de dano, 130 px. Recarga de 5,5 s.
  - Grau 3: 48 de dano; antes da lentidão, atordoa 0,6 s (chefes não). Recarga de 5 s.
- **Arte hoje.** ◐ `repulsao` (era a Repulsão do protótipo). Sem ícone.
- **Pedido.**
  - Efeito `badalada` (contato e dissipação): o som do sino em anéis concêntricos de bronze e luz de vela saindo do pé do bordão, em elipse 2:1, com o desenho translúcido de um sino de matriz aparecendo por um instante no alto; 236 a 260 px, achatado. Dissipação: os anéis abrem e somem.
  - Preparo: o bordão erguido com um brilho na ponta (58 px).
  - Ícone: o sino de bronze de uma matriz de vila, com duas ondas de som.

### Escapulário Bento
`escapulario_bento` · ativa · nível 4

- **No jogo.** Preparo `prece` de 58 px na mão. O escudo vai para o aliado mais perto do mouse (a até 140 px dele); sem aliado, para o Acólito. Efeito `guarda` de 80 px no alvo, a 30 px de altura. O escudo segura o dano por 6 s (a marca "escudo" fica acima da cabeça). No grau 3, quando o escudo se gasta, empurra os inimigos a até 100 px e solta quatro `repulsao`.
  - Grau 1: 22 de Graça, escudo de 40. Recarga de 10 s.
  - Grau 2: escudo de 55. Recarga de 9 s.
  - Grau 3: escudo de 70 e o empurrão ao se gastar. Recarga de 8 s.
- **Arte hoje.** ◐ `guarda` (o broquel do Espadachim) e ícone 1.
- **Pedido.**
  - Efeito `escapulario` (contato): dois retalhos de pano marrom com uma cruz bordada, presos por cordão, descendo sobre os ombros do alvo e acendendo; 80 px.
  - Efeito `escapulario_gasto` (contato, 200 px): o cordão se desfaz em fitas de luz que empurram para fora.
  - Ícone: o escapulário de pano marrom com a cruz bordada, sobre fundo de luz de vela.

### Pé de Romeiro
`pe_de_romeiro` · passiva · nível 5

- **No jogo.** Rezando, anda a 65%, 80% e 80% da velocidade. Grau 3: o Espaço (Esquiva e variantes) não interrompe a reza.
- **Pedido.** Só ícone: uma alpercata de couro de romeiro na estrada de terra, com um terço enrolado no tornozelo.

### Turíbulo Aceso
`turibulo_aceso` · ativa · nível 7

- **No jogo.** Preparo `rolamento` (fumaça) de 58 px na mão. Um aviso circular cor de incenso (110 px de raio, 125 px no grau 3) aparece até 220 px à frente, no ponto do mouse, com o preparo `circulo` de 58 px; 0,32 s depois a nuvem cai: dano (×1,5 em mortos e assombrações), os inimigos ficam cegos por 3 s (o próximo golpe de cada um erra; a marca "cego" fica acima da cabeça) e os aliados na fumaça se curam. Contato: `circulo` de 2 × raio e `rolamento` de 1,3 × raio tingido de incenso.
  - Grau 1: 25 de Graça, 45 de dano, cura 28. Recarga de 7 s.
  - Grau 2: 55 de dano, cura 34.
  - Grau 3: 65 de dano, cura 40, 125 px; a nuvem fica 3 s no chão e fere 15 por segundo quem está nela. Recarga de 6,5 s.
- **Arte hoje.** ◐ `rolamento` e `circulo` (era o Círculo de Graça do protótipo); a nuvem do grau 3 é desenho de código (`acolito_zona.gd`, estilo "incenso": elipse cinza e baforadas subindo). Sem ícone.
- **Pedido.**
  - Preparo `turibulo` (58 px): o turíbulo de latão balançando na corrente, soltando um fio de fumaça.
  - Efeito `incenso` (contato e dissipação): nuvem de incenso branca acinzentada, com brasas douradas dentro, caindo e se espalhando em elipse 2:1; 220 a 250 px. Dissipação: a fumaça sobe em fiapos.
  - Zona `nuvem_de_incenso` (laço de 3 s, 250 px): a mesma fumaça baixa, rolando devagar no chão.
  - Ícone: turíbulo de latão aceso, com a fumaça fazendo uma volta.

### Ronda de Enfermaria
`ronda_de_enfermaria` · passiva · nível 8

- **No jogo.** Curas e escudos 8%, 16% e 24% mais fortes. Grau 3: quem está abaixo de 30% da vida recebe 50% a mais das curas do Acólito.
- **Pedido.** Só ícone: uma bacia de ágata com pano branco dobrado e um frasco de remédio da Santa Casa.

---

## Sacerdote (nível 10)

### Bênção
`bencao_do_sacerdote` · ativa, marcante · nível 10

- **No jogo.** Preparo `prece` de 58 px na mão. Todos os aliados a até 140 px (160 px no grau 3) curam na hora, ganham vida extra (escudo do tamanho de uma parte da vida máxima) e recebem menos dano (marcas "escudo" e "protegido"). Efeito `prece` de 88 px sobre o Sacerdote (36 px de altura) e de 60 px sobre cada aliado.
  - Grau 1: 35 de Graça; cura 45; vida extra de 10%; 10% menos dano por 12 s. Recarga de 20 s.
  - Grau 2: cura 55; 15% e 15%. Recarga de 18 s.
  - Grau 3: 160 px; cura 65; 20% e 20% por 15 s. Recarga de 16 s.
- **Arte hoje.** ✔ `prece` e ícone 9, feitos para a Prece de Cura do protótipo, que virou esta técnica.
- **Pedido.** Nada obrigatório. Opcional: uma mão erguida em bênção sobre a luz da prece, para diferenciar da dezena do terço (que hoje usa o mesmo `prece`).

### Ao Pé do Leito
`ao_pe_do_leito` · posicionamento · nível 11 · Espaço (no lugar da Esquiva)

- **No jogo.** Se há um aliado a até 120 px do mouse e a até 260 px do Sacerdote (320 px nos graus 2 e 3), o Sacerdote corre até o lado dele a 640 px/s, invulnerável, e ao chegar cura os dois (`prece` de 64 px sobre o aliado). Sem aliado, dá um passo largo de 190 px na direção do movimento e cura metade no próprio Sacerdote (`prece` de 56 px). No início, `rolamento` de 80 px e os ecos da Esquiva.
  - Grau 1: cura 20. Recarga de 3 s.
  - Grau 2: alcance de 320 px; cura 30. Recarga de 2,5 s.
  - Grau 3: cura 40 e tira 1 efeito ruim do aliado e do Sacerdote. 2 cargas.
- **Arte hoje.** ◐ `rolamento` e `prece`. Sem ícone.
- **Pedido.**
  - Efeito `ao_pe_do_leito` (direcional, 80 px): passos leves com a barra do hábito e um pano branco de enfermaria esvoaçando.
  - Efeito `chegada_de_cabeceira` (contato, 64 px): uma mão pousando no ombro, com um brilho morno de vela.
  - Ícone: a cabeceira de um leito de ferro da Santa Casa, com uma vela acesa ao lado.

### Vigília de Cabeceira
`vigilia_de_cabeceira` · ativa (segurar) · nível 15

- **No jogo.** Segure a tecla: o Sacerdote vela o aliado a até 140 px do mouse (e a até 300 px dele) ou a si mesmo. Enquanto segura (até 8 s), anda a 40%, gasta Graça e cura a cada 0,25 s; só o Espaço sai. Preparo `prece` de 58 px na mão e `prece` de 70 px em laço sobre o velado (36 px de altura), seguindo-o. A faixa acima dos atalhos enche com o tempo; no grau 3 há uma marca dourada em 2 s. A recarga corre depois de soltar.
  - Grau 1: 10 de Graça por segundo; cura 25 por segundo. Recarga de 6 s.
  - Grau 2: cura 32 por segundo.
  - Grau 3: cura 40 por segundo; depois de 2 s, o velado recebe 15% menos dano até a vigília acabar.
- **Arte hoje.** ◐ `prece` em laço. Sem ícone.
- **Pedido.**
  - Efeito `vigilia` (laço, 70 px): uma lamparina de azeite pequena pairando sobre o velado, com fios de luz quente descendo devagar.
  - Efeito `vigilia_fio` (direcional, esticável, 144 px na prancha): um fio fino de luz de vela da mão do Sacerdote ao velado.
  - Ícone: lamparina de cabeceira acesa ao lado de um travesseiro.

### Pão Repartido
`pao_repartido` · passiva · nível 20

- **No jogo.** 15%, 25% e 35% de cada cura do Sacerdote salta para o aliado mais ferido a até 220 px; sem aliado ferido, vira escudo no próprio Sacerdote por 4 s, e por esse caminho o escudo dele não passa de 10%, 15% e 20% da vida máxima. Grau 3: o Sacerdote também recebe essa parte. Hoje só aparece o número da cura (e a marca "escudo").
- **Pedido.**
  - Efeito `pao_repartido` (contato, 40 px): migalhas de luz que saltam de quem foi curado para quem recebe a parte.
  - Ícone: um pão partido ao meio sobre um pano, com luz saindo do miolo.

### Sacristia Aberta
`sacristia_aberta` · ativa · nível 25

- **No jogo.** Preparo `circulo` de 58 px nos pés. Um círculo de 120 px de raio é riscado em volta do Sacerdote e fica parado no chão por 3 s (4 s nos graus 2 e 3), com `circulo` de 240 px no contato. Os inimigos que olhavam para quem está dentro passam a mirar numa sombra invisível 40 px atrás de cada um, do lado de fora: param de perseguir e batem no vazio. Golpes de área ainda acertam. No grau 3, quando o círculo acaba, o próximo golpe do Sacerdote causa +30% de dano ("+30% no próximo golpe" sobe da cabeça).
  - Grau 1: 30 de Graça, 3 s. Recarga de 30 s.
  - Grau 2: 4 s. Recarga de 26 s.
  - Grau 3: 4 s e o golpe reforçado.
- **Arte hoje.** ◐ `circulo` no contato; o círculo é desenho de código (`acolito_zona.gd`, estilo "sacristia": traços de giz girando devagar e uma porta riscada na borda de baixo, com luz fraca). A sombra é uma `Invocacao` invisível e não precisa de arte.
- **Pedido.**
  - Zona `sacristia` (laço, 240 px): círculo de giz riscado no chão de pedra, com o desenho de uma porta de sacristia entreaberta e luz de vela vazando dela.
  - Ícone: porta de sacristia de madeira entreaberta, com luz saindo pela fresta.

---

## Capelão (nível 30, Sacerdote)

### Exército de Velas
`exercito_de_velas` · ativa, marcante · nível 30

- **No jogo.** Preparo `prece` de 58 px na mão. Um anel de 10 velas (12 nos graus 2 e 3) se acende a 92% do raio, em volta de onde o Capelão estava, com uma luz no centro e `circulo` em laço de 2 × raio. A cada 0,5 s, cura os aliados dentro e queima mortos, assombrações e crias dos Antigos. No grau 3, a luz empurra os mortos para fora do círculo. Não fecha porta de Faminto (o Cobrador não é morto).
  - Grau 1: 50 de Graça; 140 px de raio; 6 s; cura 30 por segundo; queima 45 por segundo. Recarga de 35 s.
  - Grau 2: 170 px; 8 s. Recarga de 32 s.
  - Grau 3: mortos e assombrações não entram. Recarga de 30 s.
- **Arte hoje.** ◐ `circulo` em laço e velas de código (`acolito_zona.gd`, estilo "velas"). Sem ícone.
- **Pedido.**
  - As velas usam a folha `vela_de_novena` (o código desenha a 80%).
  - Zona `exercito_de_velas` (laço, 280 a 340 px): um círculo dourado no chão ligando as velas, com cera escorrida e cruzes pequenas de luz entre elas.
  - Efeito `barreira_de_velas` (contato, 60 px): faísca dourada onde um morto bate na borda e é empurrado.
  - Ícone: um anel de velas acesas visto de cima, com uma cruz pequena no meio.

### Água da Sé
`agua_da_se` · ativa · nível 32

- **No jogo.** Preparo `prece` de 58 px na mão. Um leque de água benta à frente (160 px, abertura de uns 80°): cura os aliados molhados, fere mortos e assombrações (e um pouco os vivos), e o Capelão, que se benze antes, cura a metade. Efeito `repulsao` tingido de azul pálido, 144 px, em `jogador + direção × 62`, 24 px de altura.
  - Grau 1: 20 de Graça; cura 50; 80 de dano em mortos e assombrações, 30 nos outros. Recarga de 6 s.
  - Grau 2: cura 60; 95 e 35. Recarga de 5 s.
  - Grau 3: cura 70; 110 e 40; mortos e assombrações ficam 40% mais lentos por 2 s.
- **Arte hoje.** ◐ `repulsao` tingido de azul; ◐ ícone 4 (onda), emprestado do Mago.
- **Pedido.**
  - Efeito `agua_benta` (direcional, 144 px): o aspersório de latão sacudindo um leque de gotas com brilho prateado. Contato: gotas brilhando no ar; dissipação: as gotas caem e, nos mortos, sobe um vapor fino.
  - Ícone: aspersório de latão pingando, com a pia de pedra da Sé atrás.

---

## Profano (nível 30, Sacerdote)

**Cuidado de leitura sensível.** O poder do Profano vem da Chaga do Sem-Nome, carregada no corpo e paga com a própria vida, nunca por pacto. A arte não mostra corte, lâmina, ferida aberta nem sangue jorrando: a Chaga é uma marca escura no antebraço, coberta por uma faixa de pano, que se abre como fenda de luz baça (ferrugem e violeta escuro). O custo em vida aparece só na barra de sangue da HUD. A irmandade de penitentes é fé católica popular: nada de imagem dela como vilã.

### Chaga do Sem-Nome
`chaga_do_sem_nome` · ativa, marcante · nível 30

- **No jogo.** Custa 10% da vida atual (não sai abaixo de 15% da vida). Preparo `repulsao` tingido de vermelho (58 px) na mão. A Chaga acerta o inimigo mais perto (até 320 px) e pula para os que estão juntos dele (até 150 px de um ao outro). Um fio procedural vermelho-escuro liga a mão ao primeiro e cada inimigo ao próximo (0,3 s), e um `repulsao` vermelho de 56 px estala em cada um, 28 px de altura. Todos ficam sangrando (a marca "sangrando").
  - Grau 1: sangramento de 2% da vida máxima do Profano por segundo, por 6 s; até 3 saltos. Recarga de 10 s.
  - Grau 2: até 5 saltos. Recarga de 9 s.
  - Grau 3: 3% por segundo; quem morre com a Chaga passa a ferida a todos a até 140 px. Recarga de 9 s.
- **Arte hoje.** ◐ `repulsao` tingido e o fio de código (`_Elo` em `kit_acolito.gd`). Sem ícone.
- **Pedido.**
  - Preparo `chaga` (58 px): a faixa do antebraço se afrouxa e a marca escura acende por baixo, em ferrugem e violeta.
  - Efeito `chaga_fio` (direcional, esticável, 144 px na prancha): um fio de fome, ferrugem com miolo violeta, que treme entre dois pontos.
  - Efeito `chaga_alvo` (contato, 56 px): a mesma marca escura acendendo no peito do inimigo, como uma fenda de luz baça.
  - Ícone: um antebraço enfaixado com uma fenda de luz escura sob a faixa.

### Sangue Próprio
`sangue_proprio` · mecânica · nível 30 · troca o clique

- **No jogo.** O clique vira socos de corrente: um a cada 0,42 s, cone de 80 px, 16 a 20 de dano × poder de fé, e o alvo sangra 3 por segundo (× poder de fé) por 3 s. Efeito `estocada` tingido de vermelho, 78 px. As habilidades custam vida no lugar da Graça (0,5% da vida atual por ponto de Graça do custo). Golpe em quem tem a Chaga devolve 1% da vida máxima. Rezar com R estanca o sangue e cura 1% da vida máxima por conta. Na HUD, a barra de Graça vira a barra de sangue.
- **Arte hoje.** ◐ `estocada` tingido. Sem ícone.
- **Pedido.**
  - Efeito `soco_de_corrente` (direcional, 78 px): punho com uma corrente de ferro enrolada, elos batendo, rastro ferrugem. Sem sangue.
  - Ícone: punho fechado com corrente de ferro enrolada.

---

## Monge (nível 10)

### Terço de Pau-Ferro
`terco_de_pau_ferro` · mecânica · nível 10 · troca o clique

- **No jogo.** O clique vira um combo de 3 socos, um a cada 0,3 s (mais rápido com AGI), cone de 80 px, 13 a 16 de dano × poder de fé; o terceiro empurra. Cada soco que acerta passa uma conta (até 10) e dá 2 de Graça. Efeito `estocada` de 62 px (84 px no terceiro), em `jogador + direção × 32`, 24 px de altura. Na HUD, as contas são pontos dourados sob a barra de Graça. Fora de luta (4 s sem acertar), as contas caem 1 por segundo.
- **Arte hoje.** ◐ `estocada`. Sem ícone.
- **Pedido.**
  - Efeito `soco_terco` (direcional, 62 px; versão maior de 84 px para o terceiro soco): punho com o terço de contas de pau-ferro enrolado, as contas balançando e soltando uma faísca dourada no acerto.
  - HUD (opcional): conta de madeira apagada e acesa em 6 × 6 px para a fileira sob a barra.
  - Ícone: mão fechada com terço de contas de madeira escura.

### Palma Firme
`palma_firme` · ativa, marcante · nível 10

- **No jogo.** Preparo `repulsao` de 58 px na mão. Gasta até 5 contas. Cone de 90 px à frente: dano, empurrão forte (420) e atordoamento de 0,5 a 1 s conforme as contas (chefes não). Efeito `repulsao` de 110 px em `jogador + direção × 46`, 24 px de altura.
  - Grau 1: 40 de dano, +8 por conta. Recarga de 7 s.
  - Grau 2: 50, +10 por conta. Recarga de 6 s.
  - Grau 3: 60, +12 por conta; quem bate em outro inimigo ou na parede fica atordoado o dobro ("Bateu!" sobe da cabeça).
- **Arte hoje.** ◐ `repulsao`; ✔ ícone 10 (palma aberta empurrando luz).
- **Pedido.** Efeito `palma` (direcional, 110 px): a marca de uma palma aberta de luz dourada empurrando, com as contas do terço girando no pulso. O ícone 10 serve.

### Atalho da Serra
`atalho_da_serra` · posicionamento · nível 12 · Espaço (no lugar da Esquiva)

- **No jogo.** Passo longo e baixo a 640 px/s, invulnerável, atravessando os inimigos (uns 165 px; 205 px nos graus 2 e 3). Passa 1 conta por inimigo atravessado (até 2; até 3 nos graus 2 e 3). `rolamento` de 80 px no início e de 70 px na chegada; "+N contas" sobe da cabeça.
  - Grau 1: recarga de 3 s. Grau 2: recarga de 2,5 s. Grau 3: 2 cargas.
- **Arte hoje.** ◐ `rolamento` (a poeira do Atirador). Sem ícone.
- **Pedido.**
  - Efeito `atalho` (direcional, 80 px): poeira baixa de trilha de serra com folhas secas de cafezal levantando atrás dos pés.
  - Ícone: trilha estreita de serra entre pedras, com uma sandália em movimento.

### Jejum de Noviço
`jejum_de_novico` · passiva · nível 15

- **No jogo.** Com 5 contas ou mais, recebe 6%, 10% e 14% menos dano. Grau 3: cada soco que acerta cura 1% da vida.
- **Pedido.** Só ícone: uma tigela de barro vazia com um terço de madeira dentro.

### Mão de Pilão
`mao_de_pilao` · ativa · nível 20

- **No jogo.** Precisa de 3 contas e gasta as 3. Preparo `repulsao` de 58 px acima da cabeça (58 px de altura), as mãos juntas. Aviso circular de 70 px de raio (90 px no grau 3), centrado 70 px à frente, com preparo `corte` de 58 px; 0,2 s depois as mãos descem: dano e derrubada (chefes não). Contato `corte` de 2,2 × raio, 10 px de altura, e tremor de tela.
  - Grau 1: 70 de dano; derruba 0,6 s. Recarga de 8 s.
  - Grau 2: 85 de dano. Recarga de 7 s.
  - Grau 3: 100 de dano em 90 px; derruba 0,9 s.
- **Arte hoje.** ◐ `repulsao` e `corte` (achatado como onda de choque). Sem ícone.
- **Pedido.**
  - Preparo `pilao_ergue` (58 px): as duas mãos unidas no alto, com o terço pendurado.
  - Efeito `pilao` (contato, 154 a 198 px, achatado): impacto no chão com rachaduras de terra vermelha e grãos de café saltando; dissipação em poeira.
  - Ícone: mão de pilão de madeira descendo num pilão de café.

---

## Monge de Ferro (nível 30, Monge)

### Postura de Portão
`postura_de_portao` · mecânica · nível 30

- **No jogo.** Parado por 0,5 s, o Monge firma a postura: `guarda` de 70 px virada para onde ele olha, 15 px à frente e 28 px de altura, a borda da barra de Graça fica dourada e grossa e o rótulo vira "Postura". Recebe 20% menos dano e devolve 25% do dano de quem bate a até 100 px. Cada soco faz o alvo mirar no Monge por 3 s (marca "provocado"). Andar desfaz a postura.
- **Arte hoje.** ◐ `guarda`. Sem ícone.
- **Pedido.**
  - Efeito `postura` (contato, 70 px): os pés firmando no chão com um anel de poeira, e por um instante a silhueta translúcida de um portão de madeira atrás do Monge.
  - Ícone: portão de mosteiro de madeira com a tranca de ferro.

### Voto de Pedra
`voto_de_pedra` · ativa, marcante · nível 30

- **No jogo.** Preparo `guarda` de 58 px na mão. Por 4 s (5 s e 6 s), o Monge não se mexe, recebe 80% menos dano, não é empurrado nem um pouco (marca "firme") e todo inimigo a até 220 px fica provocado (só mira nele). `guarda` de 96 px em laço, virada para o mouse, 15 px à frente e 28 px de altura; a faixa acima dos atalhos mostra o tempo que falta e o rótulo vira "Voto N s". Esquivar quebra o voto. No grau 3, ao sair, devolve em volta (150 px) 30% de todo o dano que tentaram causar nele, com quatro `repulsao`.
  - Grau 1: 30 de Graça; 4 s. Recarga de 30 s.
  - Grau 2: 5 s. Recarga de 27 s.
  - Grau 3: 6 s e a devolução.
- **Arte hoje.** ◐ `guarda` em laço e `repulsao`. Sem ícone.
- **Pedido.**
  - Efeito `voto_de_pedra` (laço, 96 px): a pele e o hábito ganhando textura de pedra cinza da serra, com musgo e fendas douradas; dissipação: a pedra racha e cai em lascas.
  - Efeito `voto_devolve` (contato, 300 px, achatado): onda de lascas de pedra e luz saindo em anel.
  - Ícone: um monge sentado de pernas cruzadas, meio virado pedra, com musgo nos ombros.

---

## Asceta (nível 30, Monge)

### Juízo Final
`juizo_final` · ativa, marcante · nível 30

- **No jogo.** Preparo `estocada` de 58 px na mão. Gasta todas as contas e toda a Graça num soco no inimigo mais perto à frente (cone de 90 px). Efeito `estocada` de 120 px em `jogador + direção × 50`, 26 px de altura; "Juízo Final" sobe da cabeça; tremor forte. No grau 3, com o terço e a Graça cheios, uma onda acerta todos a até 150 px com metade do dano (quatro `repulsao`).
  - Grau 1: 50 de dano, +8 por conta e +0,4 por ponto de Graça (com 10 contas e 100 de Graça, 170 × poder de fé). Recarga de 30 s.
  - Grau 2: +10 por conta e +0,5 por ponto de Graça. Recarga de 27 s.
  - Grau 3: +12 por conta, +0,6 por ponto de Graça e a onda.
- **Arte hoje.** ◐ `estocada` e `repulsao`. Sem ícone.
- **Pedido.**
  - Preparo `juizo_carga` (58 px): o punho fechado e as contas do terço acendendo uma a uma.
  - Efeito `juizo_final` (direcional, 120 a 160 px): soco que explode em luz dourada, com as contas do terço espalhando para a frente.
  - Efeito `juizo_onda` (contato, 300 px, achatado): anel de luz dourada rente ao chão.
  - Ícone: punho fechado com um terço comprido de contas todas acesas.

### Terço Cheio
`terco_cheio` · passiva · nível 31

- **No jogo.** Máximo de 15, 15 e 20 contas. Grau 2: o terceiro soco do combo passa 2 contas. Grau 3: com o terço cheio, os socos ficam 15% mais rápidos ("Terço cheio!" sobe da cabeça quando enche).
- **Pedido.** Só ícone: um terço comprido de muitas contas, enrolado várias vezes no pulso.

---

## Invocações, objetos e desenhos provisórios

Estes pedidos também vão para o [pedido de mobs](mobs.md), porque entram no mundo como objetos.

| Id provisório | O que é hoje | Pedido |
|---|---|---|
| `vela_de_novena` | Vela de código (`acolito_zona.gd`, classe `_Vela`): toco de cera creme de uns 8 × 30 px (24 px no anel do Exército), pavio, chama tremendo e sombra; uma `PointLight2D` dourada. Não é ator: não tem vida nem colisão. | Folha `assets/visuais/vela_de_novena.png`: vela de novena comprida num pires de barro, uns 30 px de altura. Quadros: acender (3), arder em laço (4), apagar (3). Uma vista só. Serve também para o anel do Exército de Velas (a 80%). |
| zona "vela" | Elipse dourada com borda (`acolito_zona.gd`). | Ver Vela de Novena, `luz_de_vela`. |
| zona "velas" | Elipse dourada, dois anéis e as velas de código. | Ver Exército de Velas, `exercito_de_velas`. |
| zona "incenso" | Elipse cinza e baforadas subindo, desenhada acima dos atores. | Ver Turíbulo Aceso, `nuvem_de_incenso`. |
| zona "sacristia" | Traços de giz girando e uma porta riscada. | Ver Sacristia Aberta, `sacristia`. |
| sombra da Sacristia | `Invocacao` invisível (sem colisão, invulnerável) que os inimigos perseguem enquanto o círculo dura. | Nenhum. Se um dia ganhar desenho, uma silhueta escura e translúcida de hábito, sem rosto. |
| fio da Chaga | Linha ondulada vermelho-escura de 0,3 s (`_Elo` em `kit_acolito.gd`). | Ver Chaga do Sem-Nome, `chaga_fio`. |

Quando a arte chegar, a troca no código é pequena: o id do efeito novo entra no campo `"efeito"` da técnica e no `kit_acolito.gd` no lugar do provisório; a folha da vela entra no `acolito_zona.gd` no lugar da classe `_Vela`.

---

## Vertentes e supremas

As vertentes são as árvores que o jogador monta dentro da classe a partir do nível 5 (proposta em [vertentes/acolito.md](../../design/vertentes/acolito.md)): **Penitência** (dano físico), **Esconjuro** (dano de fé) e **Misericórdia** (cura e proteção). Cada uma tem 8 talentos e uma **suprema** no nível 20, na tecla **Z**, com recarga de 100 a 110 s. Tudo já funciona com arte provisória: os efeitos do Codex que existem e o desenho de código de `scripts/combat/kits/acolito_suprema.gd` (como o `acolito_zona.gd` das velas).

A suprema é o golpe mais forte da vertente e precisa ler assim na tela: maior que qualquer ativa, com preparo claro, contato pesado e uma dissipação que deixa marca. Paleta da classe (ver o topo deste arquivo): luz de vela `#ffe3a1`, latão `#ebc888`, cera `#efe4c8`, pau-ferro `#5a3a22`. Duas cores novas, só para as supremas: **madrugada** `#f6c9a0` (laranja-rosado do raiar do dia) e **trevas** `#0a050f` (o escuro do tenebrário, sempre translúcido).

### Ofício de Trevas (Penitência)
`oficio_de_trevas` · suprema · nível 20 · Z

- **No jogo.** Na Semana Santa, as velas do tenebrário apagam uma a uma e, no escuro, a igreja estala. Preparo `repulsao` de 58 px na mão, para cima; "Ofício de Trevas" sobe da cabeça. Por 1,8 s o bordão gira: 6 golpes, um a cada 0,3 s, cada um numa direção (dá a volta a partir da mira), com `corte` de 100 px em `jogador + direção × 34`, 22 px de altura, e tremor leve. Cada golpe fere tudo a até 120 px e apaga uma vela do tenebrário. 0,25 s depois do sexto, o estalo: tudo a até 170 px leva dano, empurrão forte e cai por 1 s; quatro `repulsao` nos pontos cardeais, `repulsao` de 240 px no centro tingido de marrom e tremor forte. O Acólito anda a 60% e não é empurrado enquanto gira. A faixa acima dos atalhos mostra 6 velas apagando, com a legenda "Ofício de Trevas   vela N de 6".
  - Grau único: 6 golpes de 35 × poder em 120 px; estalo de 120 × poder em 170 px, derruba 1 s (chefes não). Recarga de 100 s.
- **Arte hoje.** ◐ `corte`, `repulsao` e o desenho de código: o tenebrário (triângulo de madeira com 7 velinhas, 3 em cada lado e 1 no alto) uns 100 px acima da cabeça; as velas apagam alternando os lados, de baixo para cima, soltando um fio de fumaça; no chão, uma elipse escura de 120 px que fica mais funda a cada vela; no estalo, a vela do alto some e um anel escuro abre até uns 290 px. Sem ícone.
- **Pedido.**
  - Preparo `trevas_preparo` (58 px): o bordão erguido na vertical, com a ponta acendendo como pavio.
  - Efeito `trevas_giro` (direcional, contato, 100 px): o bordão de jucá varrendo em meia-lua, rastro de luz de vela que escurece a cada golpe (do dourado ao marrom); dissipação em fiapos de fumaça de vela apagada. Usado 6 vezes seguidas, girando.
  - Objeto `tenebrario` (folha pequena, uma vista): candelabro triangular de madeira escura com 7 velas, uns 48 × 40 px; 8 quadros, de 7 velas acesas a nenhuma (a do alto por último), mais 3 quadros de fumaça.
  - Efeito `trevas_estalo` (contato e dissipação, 340 px, achatado): o chão estala em rachaduras retas de terra vermelha saindo do pé do bordão, um anel de escuro (`#0a050f` translúcido) abrindo para fora e, por 2 quadros, a luz de vela voltando do centro. Sem cruz desenhada no chão nem fogo.
  - Ícone: o tenebrário com uma única vela acesa no alto, e o pé do bordão de jucá no canto de baixo.

### Quebra da Barra (Esconjuro)
`quebra_da_barra` · suprema · nível 20 · Z

- **No jogo.** Visagem não aguenta o raiar do dia. O Acólito ergue o terço: preparo `prece` de 72 px uns 58 px acima dele, que dura o aviso inteiro; aviso circular de 230 px de raio em volta de onde ele estava, na cor madrugada, por 0,6 s, com o preparo `circulo` de 96 px no centro. "Quebra da Barra" sobe da cabeça. Ele pode sair andando: o ponto fica. No contato, a luz abre do centro até a borda em 0,35 s: dano em tudo (×1,6 em mortos, assombrações e crias dos Antigos), cego 4 s e vulnerável 6 s; aliados perdem até 2 efeitos ruins. `circulo` de 460 px tingido de madrugada, clarão de 140 px no centro, quatro `repulsao` tingidos e tremor forte. A claridade fica 5 s no chão: fere quem está nela a cada 0,5 s e empurra os mortos e assombrações para fora.
  - Grau único: 180 × poder em 230 px (×1,6 nos sobrenaturais), cego 4 s, vulnerável 20% por 6 s; claridade de 5 s com 24 × poder por segundo. Recarga de 110 s.
- **Arte hoje.** ◐ `prece`, `circulo`, `repulsao` tingidos e o desenho de código: anel claro que abre, 16 raios rentes ao chão girando devagar, elipse cor de madrugada e uma `PointLight2D` laranja-rosada. Sem ícone.
- **Pedido.**
  - Preparo `barra_preparo` (72 px, laço curto): as mãos erguendo o terço, as contas acendendo da cor de vela para a cor de madrugada.
  - Efeito `quebra_da_barra` (contato e dissipação, 460 px, achatado 2:1): a luz do raiar do dia rasgando o chão a partir do centro, um anel de madrugada que corre para fora e, por um instante, a silhueta de um galo de cata-vento de torre. Dissipação: o anel some e deixa a claridade.
  - Efeito `claridade` (laço, para `Fx.manter`, 460 px): chão iluminado de manhã cedo, com poeira brilhando no ar e raios longos e finos; discreto, porque fica 5 s.
  - Efeito `visagem_foge` (contato, 64 px): fiapo de sombra que se desfaz em cinza quando um morto ou assombração é empurrado para fora da luz.
  - Ícone: o sol nascendo atrás da torre de uma matriz de vila, com um terço pendurado na frente.

### Corrente de Oração (Misericórdia)
`corrente_de_oracao` · suprema · nível 20 · Z

- **No jogo.** O povo de mãos dadas em reza. Preparo `prece` de 58 px na mão. Cura na hora todos a até 220 px (`prece` de 96 px no Acólito, 64 px em cada aliado, 36 px de altura); "Corrente de Oração" sobe da cabeça. Por 8 s a corrente anda com o Acólito: a cada 0,5 s cura e protege (25% menos dano) quem está dentro; quem cai abaixo de 30% da vida recebe 25% da vida máxima na hora, uma vez, e "A corrente segura!" sobe da cabeça dele. A faixa acima dos atalhos mostra o tempo que falta, com a legenda "Corrente de Oração   N s".
  - Grau único: cura 110 × poder; por 8 s, 30 × poder por segundo e 25% menos dano; socorro de 25% da vida abaixo de 30%. Recarga de 100 s.
- **Arte hoje.** ◐ `prece` e o desenho de código: aura dourada de 220 px no chão, 20 contas do terço girando nos pés (a cada 10, uma maior) e um fio de contas correndo do peito do Acólito ao peito de cada aliado dentro; `PointLight2D` dourada. Sem ícone.
- **Pedido.**
  - Efeito `corrente_aura` (laço, para `Fx.manter`, 440 px, achatado): roda de contas de luz de vela girando no chão em volta do Acólito, com a cruz do terço passando de vez em quando. Discreto, porque dura 8 s e o grupo luta em cima dela.
  - Efeito `corrente_fio` (traço entre dois pontos, até 220 px): fio de contas de luz ligando os peitos, com as contas correndo devagar do Acólito para o aliado. Pode ser uma tira de 64 × 16 px que se repete.
  - Efeito `corrente_socorro` (contato, 80 px): duas mãos de luz segurando os ombros do aliado por trás, e um anel de contas que aperta.
  - Ícone: mãos dadas em roda, vistas de cima, com um terço passando entre elas.

### Talentos das vertentes

Talentos não vão para a barra: precisam só de ícone (para a árvore, tecla K). Os que mudam alguma coisa na tela estão marcados com **Efeito**.

| Id | Nome | Vertente | Ideia do ícone |
|---|---|---|---|
| `bordao_de_juca` | Bordão de Jucá | Penitência | Bordão de pau-ferro escuro, com o nó no meio e a ponta gasta |
| `pedra_de_promessa` | Pedra de Promessa | Penitência | Pedra lisa de rio sobre um pano dobrado, como o romeiro leva na cabeça |
| `enxada_e_terco` | Enxada e Terço | Penitência | Cabo de enxada com um terço de madeira enrolado |
| `badalo_de_ferro` | Badalo de Ferro | Penitência | Badalo de ferro preto pendurado, com ondas de som graves |
| `no_do_bordao` | Nó do Bordão | Penitência | Close do nó da madeira, com um brilho de impacto |
| `legua_de_romeiro` | Légua de Romeiro | Penitência | Marco de légua de pedra na beira da estrada, com pegadas de alpercata |
| `pe_do_bordao` | Pé do Bordão | Penitência | Ponta do bordão batendo e o chão rachando em volta. **Efeito:** `pe_do_bordao` (contato, 140 a 170 px, achatado), rachaduras de terra seca saindo do ponto do golpe; hoje é o `corte` tingido de terra |
| `promessa_paga` | Promessa Paga | Penitência | Ex-voto de madeira (uma perna entalhada) com uma fita amarrada |
| `ladainha_dos_santos` | Ladainha dos Santos | Esconjuro | Folha de reza com linhas repetidas e uma vela ao lado |
| `vela_de_promessa` | Vela de Promessa | Esconjuro | Vela grande de pavio trançado, com cera escorrida até o chão |
| `incenso_grosso` | Incenso Grosso | Esconjuro | Pedras de breu e benjoim numa naveta de latão, fumaça grossa |
| `latim_certo` | Latim Certo | Esconjuro | Livro aberto com uma palavra sublinhada e um brilho |
| `chama_de_cera` | Chama de Cera | Esconjuro | A luz votiva (pingo de luz de vela) voando longe, com rastro |
| `toque_de_finados` | Toque de Finados | Esconjuro | Sino da matriz com uma fita preta amarrada no badalo. **Efeito:** a marca "vulnerável" dos estados já existe |
| `breviario_gasto` | Breviário Gasto | Esconjuro | Breviário de capa de couro gasta, páginas moles, fita marcadora puída |
| `reza_brava` | Reza Brava | Esconjuro | Terço todo aceso apertado num punho |
| `caldo_da_santa_casa` | Caldo da Santa Casa | Misericórdia | Tigela de barro com caldo fumegando e uma colher de pau |
| `escapulario_bordado` | Escapulário Bordado | Misericórdia | Escapulário com bordado de flores e a cruz em linha dourada |
| `vela_de_cabeceira` | Vela de Cabeceira | Misericórdia | Vela curta num castiçal ao lado de um travesseiro |
| `esmola_de_graca` | Esmola de Graça | Misericórdia | Mão aberta deixando cair contas de luz numa cuia |
| `noite_em_claro` | Noite em Claro | Misericórdia | Cadeira ao lado da cama, lua na janela e uma vela quase no fim |
| `fumaca_mansa` | Fumaça Mansa | Misericórdia | Turíbulo pequeno soltando fumaça clara e lisa |
| `visita_aos_enfermos` | Visita aos Enfermos | Misericórdia | Porta de enfermaria entreaberta, com luz de vela saindo |
| `sobra_do_caldo` | Sobra do Caldo | Misericórdia | Tigela transbordando, e a sobra virando um escudinho de luz. **Efeito:** o escudo usa a marca "escudo" dos estados |

Quando a arte chegar, a troca é a mesma das outras técnicas: o id do efeito novo vai no campo `"efeito"` da suprema (o kit lê de lá o efeito do contato) e no `kit_acolito.gd` no lugar do provisório; o tenebrário, a claridade e a corrente entram no `acolito_suprema.gd` no lugar do desenho de código.
