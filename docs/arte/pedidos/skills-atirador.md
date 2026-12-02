# Pedidos de arte: Atirador

O Atirador inteiro já funciona no jogo: a base (níveis 1 a 9), as linhas Pistoleiro e Bacamarteiro (nível 10, com as variantes do Espaço) e as quatro especializações (nível 30): Ás do Gatilho, Volante, Artilheiro e Maquinista. O código está em `scripts/combat/kits/kit_atirador.gd`, mais três ajudantes: `atirador_zona.gd` (desenha o cerco, a pólvora acesa e o chão em brasa), `atirador_armadura.gd` (a armadura a vapor) e `atirador_carcara.gd` (o carcará de lata). Os números estão em `data/classe_atirador.json`. Este pedido é a arte que ainda falta: efeitos próprios, ícones, as armas do Ás do Gatilho, o canhão portátil, a armadura a vapor e o carcará de lata.

Legenda (✔, ◐, ○) e formato das pranchas: [README desta pasta](README.md).

## A classe em poucas linhas

- **Recurso: Pólvora.** São as cargas da garrucha: 6 no tambor (8 com o Par de Garruchas do Pistoleiro). Cada Disparo gasta 1 carga; o tambor vazio começa a recarga sozinho. Na HUD, cada carga é um cartucho de latão (`#ebc888`) no painel de estado; os gastos ficam cinza (`#52615a`). Ao lado, um rótulo: "Pólvora", "Reforçada" (tiros reforçados da recarga perfeita, em latão), "Frio ×N" (Sangue Frio, em azul frio `#b8e6ff`), "Armadura" (Maquinista), "Canhão" (Artilheiro, em ciano) ou o nome da arma em punho (Ás do Gatilho).
- **Mecânica no R: Recarga Perfeita.** R começa a recarga (1,3 s, mais rápida com DES e com a Mão Ligeira). Uma faixa acima da barra de atalhos mostra o marcador branco correndo; a zona dourada vai de 45% a 68% da recarga (mais larga com SOR e a Mão Ligeira). R de novo dentro da zona: recarga perfeita, o tambor enche, "Perfeita!" sobe da cabeça e todos os tiros desse tambor saem reforçados (dano ×1,7 e atravessam 2 alvos). R fora da zona: "Engasgou!" e o marcador volta 35% da faixa. Com o tambor cheio, R não recarrega e avisa "Tambor cheio: atire antes de recarregar." A recarga perfeita conta como mecânica bem feita no treino do prólogo.
  - No Ás do Gatilho, **segurar** R por 0,22 s troca de arma (pistolas, escopeta e rifle); a mesma faixa enche em latão enquanto o R está seguro.
  - No Artilheiro, a faixa mostra o canhão armando em ciano (0,7 s parado) e fica cheia enquanto ele está armado.
  - No Maquinista, dentro da armadura, a faixa mostra o tempo que resta e R sai da armadura.
- **Paleta.** Cor da classe `#ebc888` (latão de cartucho). Pólvora e reforço em ouro `#ffbf33`; balas comuns em marfim `#ffeba6`. Lume (Cartucho de Lume, Canhão de Lume) em ciano `#66e6ff`. Giz da Brigada em branco-giz `#f5f5e6`. Sangue Frio em azul frio `#b8e6ff`. Fumaça de pólvora branca acinzentada, madeira de coronha `#6b4423`, ferro `#3b4148`.
- **Fantasia.** A arma nova da província: garrucha, rifle de pederneira e cartucho de Lume da Guarda Nacional. O tiro chia como chuva na brasa e a fumaça desce em gotas (regra do Lume nas jornadas de classe). O Pistoleiro atira correndo nos becos e telhados de Fortaleza; o Bacamarteiro é o batalhão do Crato, com bacamarte boca-de-sino, chapéu de fitas e salva de São João; o Ás do Gatilho troca de arma sem perder o tempo do tiro; a Volante cerca, prende e marca; o Artilheiro fica parado com o canhão portátil de Lume; o Maquinista veste a armadura a vapor do Gabinete e solta o carcará de lata.

## Tabela das técnicas

Tecla: Q, E, F e T são as ativas (T abre no nível 10); Espaço é o posicionamento. A ordem nas teclas é a do jogador, então a tabela diz só o tipo.

| Id | Nome | Tipo | Nível | Arte hoje | Efeito usado | Ícone |
|---|---|---|---|---|---|---|
| `disparo` | Disparo | básico (clique) | 1 | ✔ | projétil `tiro` | não precisa |
| `recarga_ativa` | Recarga Ativa | mecânica (R) | 1 | ◐ | faixa da HUD; texto "Perfeita!" | ○ pedir |
| `leque_de_chumbo` | Leque de Chumbo | ativa | 1 | ✔ | `leque` | 13 (leque) |
| `mao_ligeira` | Mão Ligeira | passiva | 2 | ○ | nenhum | ○ pedir |
| `cartucho_de_lume` | Cartucho de Lume | ativa | 3 | ✔ | `cartucho` | 14 (cartucho) |
| `tiro_de_pederneira` | Tiro de Pederneira | ativa | 4 | ◐ | `capanga_rifle`, projétil `pederneira` | ○ pedir |
| `coronhada` | Coronhada | ativa | 5 | ◐ | `estocada` | ○ pedir |
| `polvora_fina` | Pólvora Fina | passiva | 6 | ○ | nenhum | ○ pedir |
| `olho_de_guarda` | Olho de Guarda | passiva | 8 | ○ | nenhum | ○ pedir |
| `tiro_de_rolamento` | Tiro de Rolamento (Pistoleiro) | posicionamento (Espaço), marcante | 10 | ✔ | `rolamento` | 12 (rolamento) |
| `par_de_garruchas` | Par de Garruchas (Pistoleiro) | passiva | 12 | ○ | nenhum; a folha mostra uma garrucha só | ○ pedir |
| `rajada_de_beco` | Rajada de Beco (Pistoleiro) | ativa | 15 | ◐ | `leque` | ○ pedir |
| `sangue_frio` | Sangue Frio (Pistoleiro) | passiva | 20 | ◐ | `estocada` no tiro crítico | ○ pedir |
| `marca_da_brigada` | Marca da Brigada (Pistoleiro) | ativa | 25 | ◐ | `estocada`, `circulo` | ○ pedir |
| `duelo_ao_sol` | Duelo ao Sol (Ás do Gatilho) | ativa, marcante | 30 | ◐ | `circulo`, `capanga_rifle` | ○ pedir |
| `troca_de_armas` | Troca de Armas (Ás do Gatilho) | mecânica (segurar R) | 30 | ◐ | `leque`, `capanga_rifle`; arma não aparece | ○ pedir |
| `cerco` | Cerco (Volante) | ativa, marcante | 30 | ◐ | aviso, `circulo`, cerco desenhado em código, `guarda` | ○ pedir |
| `rede_de_volante` | Rede de Volante (Volante) | ativa | 32 | ◐ | `guarda`, projétil `tiro` aumentado | ○ pedir |
| `estouro_de_bacamarte` | Estouro de Bacamarte (Bacamarteiro) | ativa, marcante | 10 | ◐ | `leque`, `repulsao`, pólvora desenhada em código | ○ pedir |
| `coice` | Coice (Bacamarteiro) | posicionamento (Espaço) | 10 | ◐ | `leque`, `rolamento` | ○ pedir |
| `boca_de_sino` | Boca-de-Sino (Bacamarteiro) | passiva | 14 | ○ | nenhum | ○ pedir |
| `polvora_de_festa` | Pólvora de Festa (Bacamarteiro) | ativa | 20 | ◐ | `ignicao`, `repulsao` | ◐ 5 (ignição) |
| `salva_de_sao_joao` | Salva de São João (Artilheiro) | ativa, marcante | 30 | ◐ | aviso, `cartucho`, brasa desenhada em código | ○ pedir |
| `canhao_de_lume` | Canhão de Lume (Artilheiro) | mecânica (parado) | 30 | ◐ | `cartucho`, projétil `lume` dobrado; canhão não aparece | ○ pedir |
| `automato_de_guerra` | Autômato de Guerra (Maquinista) | ativa, marcante | 30 | ◐ | folha do Autômato de Lume tingida, `automato_lume`, `repulsao`, `cartucho` | ○ pedir |
| `carcara_de_lata` | Carcará de Lata (Maquinista) | ativa | 32 | ◐ | folha antiga `fauna/carcara` tingida, `circulo`, `estocada`, `cartucho` | ○ pedir |

Ícones já usados pelo Atirador (cada um uma vez): 5, 12, 13 e 14. O 5 (ignição) é provisório na Pólvora de Festa: é um círculo de Lume com chamas, e o pedido é um ícone de fogos de São João. Os pedidos de ícone novo entram em linhas novas da prancha `tecnicas_anime.png`.

Posições: "mão" é o ponto `jogador + direção × 17 + (0, −26)`. "Altura" é quanto acima do chão o efeito é desenhado. Tamanhos são a largura do efeito na tela. As áreas em círculo são elipses 2:1 no chão: o raio vale na horizontal, e na vertical vale a metade. O personagem tem uns 73 px de altura no mapa.

---

## Base (níveis 1 a 9)

### Disparo
`disparo` · básico · nível 1 · clique esquerdo

- **No jogo.** Um tiro na direção do mouse a cada 0,24 s (mais rápido com AGI), 900 px/s, alcance de uns 500 px, com uma dispersão pequena que cai com DES. Dano de 13 a 16 × poder à distância, crítico de 10% (+SOR) que multiplica por 1,6. Tiro reforçado (depois da recarga perfeita) sai dourado, com dano ×1,7 e atravessando 2 alvos. Com o Par de Garruchas, os tiros saem alternando as mãos (6 px para cada lado da mira).
- **Arte hoje.** ✔ projétil `tiro` (marfim; dourado quando reforçado).
- **Pedido.** Nada obrigatório. Opcional: efeito `disparo` (contato, 36 px, direcional): clarão curto na boca da garrucha com um fio de fumaça que cai em gotas.

### Recarga Ativa
`recarga_ativa` · mecânica · nível 1 · R

- **No jogo.** Descrita no resumo acima. Recarregando, o personagem fica em guarda (folha "equipado"). Recarga perfeita: "Perfeita!" em latão sobe da cabeça, aviso na tela e, com a Mão Ligeira no grau 3, a recarga das habilidades cai 1 s.
- **Arte hoje.** ◐ só a faixa da HUD (desenho de código) e o texto.
- **Pedido.**
  - Efeito `recarga_perfeita` (contato, 48 px, na mão): estalo de latão, a caçoleta fechando e um anel curto de faíscas douradas. Dissipação: as faíscas caem como gotas.
  - Ícone: a garrucha aberta com um cartucho entrando e uma faixa dourada atrás.

### Leque de Chumbo
`leque_de_chumbo` · ativa · nível 1

- **No jogo.** Pose de golpe de 0,29 s. Preparo `leque` de 50 px na mão por 0,07 s; então o contato `leque` de 118 px, 64 px à frente e 26 px de altura, e os chumbos: 7 (grau 1) ou 9 (graus 2 e 3) num leque de 24° para cada lado, 760 px/s, uns 210 px de alcance, cada um atravessando 1 alvo. Dano 13 / 13 / 16 por chumbo × poder à distância. Quem está a até 70 px num cone de 34° é empurrado (forte; mais forte no grau 3). Recarga 5 / 4,5 / 4 s. Com a Boca-de-Sino o cone, o efeito e o empurrão crescem até 30%; no Ás do Gatilho a escopeta põe +4 chumbos e abre 30%, e o rifle fecha o leque num feixe de uns 8° para cada lado que vai a uns 580 px e atravessa 2.
- **Arte hoje.** ✔ efeito `leque` e ícone 13.
- **Pedido.** Nada.

### Mão Ligeira
`mao_ligeira` · passiva · nível 2

- **No jogo.** Recarga da arma 10 / 20 / 30% mais rápida; faixa dourada 15 / 30 / 45% mais larga; no grau 3 a recarga perfeita tira 1 s da recarga das habilidades.
- **Arte hoje.** ○ nenhuma.
- **Pedido.** Ícone: mão enluvada segurando três cartuchos entre os dedos, com um risco de movimento.

### Cartucho de Lume
`cartucho_de_lume` · ativa · nível 3

- **No jogo.** Arremessa a carga até 330 px na direção do mouse. Aviso circular ciano no chão (raio 85 / 100 / 110 px) com o preparo `cartucho` de raio × 0,68 de largura; 0,55 s depois explode: 52 / 60 / 70 de dano × poder de Lume, empurrão, contato `cartucho` de raio × 1,72, 33 px de altura. No grau 3, uma segunda explosão com raio × 0,7 e metade do dano, 0,4 s depois.
- **Arte hoje.** ✔ efeito `cartucho` e ícone 14.
- **Pedido.** Nada.

### Tiro de Pederneira
`tiro_de_pederneira` · ativa · nível 4

- **No jogo.** O personagem trava a mira: uma faixa no chão de 520 × 18 px mostra a linha de tiro por 0,35 s (0,3 s no grau 3), com o preparo `capanga_rifle` de 58 px na mão o tempo todo. No fim, o contato `capanga_rifle` de 96 px, 40 px à frente da mão, e a bala `pederneira` a 1.500 px/s, que atravessa todos na linha. Dano 45 / 55 / 65 × poder à distância; no grau 3, sempre crítico. Recarga 8 / 7 / 6 s.
- **Arte hoje.** ◐ `capanga_rifle` (o tiro do capanga de rifle do Codex) no preparo e no contato.
- **Pedido.**
  - Efeito `pederneira` (preparo e contato, direcional, desenhado para Leste). Preparo (3 quadros, 58 px): o cão do rifle armando e uma faísca na caçoleta. Contato (96 px): clarão comprido na boca do cano, chiado de Lume em gotas e uma nuvem de fumaça branca que fica para trás. Dissipação: a fumaça abre e desce.
  - Ícone: rifle de pederneira deitado, com a faixa de mira no chão e a bala atravessando três silhuetas.

### Coronhada
`coronhada` · ativa · nível 5

- **No jogo.** Golpe instantâneo (pose de 0,2 s) num cone de 74 px e 54° para cada lado: 20 / 28 / 36 de dano × poder corpo a corpo, empurrão forte e interrompe o golpe que o inimigo preparava (chefes não). No grau 3 põe 2 cargas de volta no tambor. Efeito `estocada` de 55 px, 40 px à frente e 22 px de altura. Recarga 6 / 5 / 4 s.
- **Arte hoje.** ◐ `estocada` (a estocada de espada do Codex).
- **Pedido.**
  - Efeito `coronhada` (contato, 55 px, direcional): arco curto da coronha de madeira (`#6b4423`) com um estalo branco no fim e lascas de poeira.
  - Ícone: coronha da garrucha em primeiro plano, batendo, com um estalo.

### Pólvora Fina
`polvora_fina` · passiva · nível 6

- **No jogo.** Tiros reforçados com +15 / +30 / +45% de dano; no grau 3 atravessam 1 alvo a mais.
- **Arte hoje.** ○ nenhuma.
- **Pedido.** Ícone: polvarinho de chifre derramando pólvora fina e dourada numa peneira.

### Olho de Guarda
`olho_de_guarda` · passiva · nível 8

- **No jogo.** +3 / +6 / +9% de chance de crítico em tudo.
- **Arte hoje.** ○ nenhuma.
- **Pedido.** Ícone: olho atento sob a aba do quepe da Guarda, com uma mira fina refletida na pupila e o cais à noite atrás.

---

## Pistoleiro (nível 10)

### Tiro de Rolamento
`tiro_de_rolamento` · posicionamento (Espaço) · nível 10 · marcante

- **No jogo.** O preparo `rolamento` de 64 px vai junto com o jogador (11 px de altura) por 0,12 s enquanto ele rola 84 px na direção do movimento (420 px/s por 0,2 s), sem levar dano. Aos 0,12 s, o contato `rolamento` de 95 px, 22 px atrás e 12 px de altura, e tiros dourados em até 3 / 4 / 4 alvos a até 340 px (26 / 30 / 34 de dano cada). Sem alvo, um tiro reto. Recarga 4 / 3,5 / 3,5 s (2 cargas no grau 3), mais curta com AGI. Preso (rede, raiz), não rola, como a Esquiva comum. Com o Sangue Frio, prepara os Disparos críticos.
- **Arte hoje.** ✔ efeito `rolamento` e ícone 12.
- **Pedido.** Nada.

### Par de Garruchas
`par_de_garruchas` · passiva · nível 12

- **No jogo.** +2 cargas de Pólvora (8 no tambor); cadência +0 / +8 / +15%. Os tiros alternam as mãos (6 px para cada lado da mira).
- **Arte hoje.** ○ a folha do Atirador mostra uma garrucha só.
- **Pedido.**
  - Folha ou camada com duas garruchas (ver "Invocações, objetos e folhas" abaixo).
  - Ícone: duas garruchas cruzadas pelo cano, com um coldre duplo de couro.

### Rajada de Beco
`rajada_de_beco` · ativa · nível 15

- **No jogo.** Precisa de pelo menos 1 carga. Pose de 0,3 s e preparo `leque` de 58 px na mão por 0,09 s. Então um tiro por carga no tambor (até 8), um a cada 0,07 s, varrendo de 6° de um lado da mira até 6° do outro; o jogador continua andando. Cada tiro tem 70 / 85 / 100% do dano do Disparo e usa o reforço e o Sangue Frio. Em cada tiro, um `leque` de 40 px na mão, 16 px à frente. No grau 3, o tambor volta cheio no fim (sem reforço). Recarga 8 / 7 / 6 s.
- **Arte hoje.** ◐ `leque` pequeno em cada tiro.
- **Pedido.**
  - Efeito `rajada` (contato, 40 px, direcional): clarão de boca de garrucha curto e estreito, com fumaça; dois desenhos, um para cada mão, ou um só com `espelha`.
  - Ícone: duas garruchas disparando em leque num beco estreito, com cápsulas no ar.

### Sangue Frio
`sangue_frio` · passiva · nível 20

- **No jogo.** Depois da Esquiva ou do Tiro de Rolamento, "Sangue frio" sobe da cabeça em azul frio e os próximos 1 / 2 / 2 Disparos (de qualquer arma) são críticos; no grau 3 o multiplicador do crítico sobe 0,2. O rótulo da HUD mostra "Frio ×N". Cada tiro garantido solta um `estocada` de 40 px na boca do cano.
- **Arte hoje.** ◐ `estocada` na boca do cano.
- **Pedido.**
  - Efeito `sangue_frio` (contato, 40 px, direcional): um brilho fino e azul frio correndo pelo cano até a boca, como geada.
  - Ícone: olho semicerrado e uma gota de suor parada no ar, com reflexo azul.

### Marca da Brigada
`marca_da_brigada` · ativa · nível 25

- **No jogo.** Escolhe o inimigo mais perto do mouse (até 90 px dele) ou o primeiro na linha da mira, até 450 px. Pose de 0,3 s, preparo `estocada` de 58 px na mão por 0,09 s e um tiro de giz branco (1.000 px/s) com 30 / 36 / 42 de dano. Quem leva o tiro fica marcado por 6 / 8 / 8 s: tudo o que o Atirador causa nele sai 15 / 20 / 25% mais forte. Na marca, um `circulo` de 56 px e um `circulo` de 46 px mantido nos pés do alvo, que o acompanha. No grau 3, se o marcado cai, a marca pula para o inimigo mais perto dele (até 300 px) pelo tempo que faltava. Recarga 12 / 11 / 10 s.
- **Arte hoje.** ◐ `estocada` no preparo e `circulo` (o círculo de luz do Codex) como marca.
- **Pedido.**
  - Efeito `giz_brigada` (laço, 46 px, para `Fx.manter`): um X de giz riscado no chão dentro de um círculo tracejado, em branco-giz `#f5f5e6`, pulsando de leve. Contato (56 px): o giz riscando, com pó branco.
  - Projétil `giz` (estilo novo, 4 quadros de 64 × 32 px): bala branca com rastro de pó de giz.
  - Ícone: um pedaço de giz e um X riscado numa parede de tijolo, com o selo da Brigada do Oculto.

---

## Ás do Gatilho (nível 30, Pistoleiro)

### Duelo ao Sol
`duelo_ao_sol` · ativa · nível 30 · marcante

- **No jogo.** Por até 1,5 s, os inimigos a até 560 px ficam 60% mais lentos e um `circulo` de 120 px fica nos pés do jogador. O mouse marca os alvos ao passar sobre eles (até 4 / 5 / 6): cada marcado ganha um `circulo` de 44 px nos pés e um número em latão sobre a cabeça; a faixa da HUD mostra o tempo e os alvos marcados. A tecla de novo ou o clique dispara em todos de uma vez; se o tempo acaba, o tiro completa os alvos com os mais próximos. Cada alvo leva 80 / 90 / 100 de dano (no grau 3, crítico garantido), com um risco de bala `pederneira` saindo do jogador, um `capanga_rifle` de 52 px no alvo e um de 96 px na mão. Recarga 16 / 15 / 14 s.
- **Arte hoje.** ◐ `circulo` (círculo de luz) e `capanga_rifle`.
- **Pedido.**
  - Efeito `sol_a_pino` (laço, 120 px, nos pés do jogador): o sol a pino como um disco de luz branca e dourada no chão, sombra curtíssima e o ar tremendo de calor.
  - Efeito `mira_duelo` (laço, 44 px): mira de duelo no chão (círculo e cruz finos em latão) que aperta devagar.
  - Efeito `tiro_duelo` (contato, 52 px): impacto seco com fumaça e um brilho de sol.
  - Ícone: o sol a pino sobre uma rua de terra, com um chapéu e uma pistola sacada.

### Troca de Armas
`troca_de_armas` · mecânica · nível 30 · segurar R

- **No jogo.** Segurar R por 0,22 s troca a arma em punho: pistolas, escopeta, rifle. O nome da arma sobe em latão e aparece no rótulo da HUD. Cada arma tem o seu tambor; a que vai para o coldre com cargas faltando recarrega sozinha no tempo da recarga.
  - Pistolas: o Disparo de sempre (8 cargas com o Par de Garruchas).
  - Escopeta: 2 cargas; cada tiro solta 5 chumbos de 70% do Disparo num leque de 9° para cada lado (uns 245 px), um tiro a cada 0,62 s, com empurrão; efeito `leque` de 84 px, 48 px à frente. No Leque de Chumbo, +4 chumbos e cone 30% mais largo.
  - Rifle: 3 cargas; bala `pederneira` de 230% do Disparo que atravessa 2 alvos, 1.400 px/s, uns 700 px; um tiro a cada 0,7 s; efeito `capanga_rifle` de 84 px na mão. O Leque de Chumbo vira um feixe estreito que vai mais longe e atravessa 2.
- **Arte hoje.** ◐ `leque` e `capanga_rifle`; a folha do Atirador mostra sempre a garrucha.
- **Pedido.**
  - As armas na folha (ver "Invocações, objetos e folhas").
  - Efeito `escopeta` (contato, 84 px, direcional): clarão largo e baixo de escopeta de cano serrado, com chumbo em leque curto.
  - Efeito `troca_arma` (contato, 48 px, na mão): giro rápido da arma com um risco de latão.
  - Ícone: pistola, escopeta e rifle em leque, como cartas na mão.

---

## Volante (nível 30, Pistoleiro)

### Cerco
`cerco` · ativa · nível 30 · marcante

- **No jogo.** Pose de 0,3 s, preparo `leque` de 58 px na mão e um aviso circular de 130 px de raio no ponto do mouse (até 320 px). Aos 0,4 s o cerco fecha: 40 / 50 / 60 de dano em quem está dentro, um `circulo` de 260 px e, por 6 / 7 / 8 s, o cerco desenhado em código (estacas de 13 px de altura em volta da elipse e uma corda balançando entre elas). A cada 0,5 s, quem está dentro fica 30 / 40 / 50% mais lento, recebe 10 / 15 / 20% mais dano e leva 8 / 10 / 12 de dano por segundo dos tiros de supressão. No grau 3, quem sai do cerco fica preso por 1 s (uma vez por cerco), com um `guarda` de 50 px. Recarga 16 / 15 / 14 s.
- **Arte hoje.** ◐ aviso no chão, `circulo` ao fechar, estacas e corda desenhadas em código, `guarda` em quem fica preso.
- **Pedido.**
  - Efeito `cerco` (laço, elipse 2:1 de 260 px, para `Fx.manter`): estacas de pau fincadas em volta, corda de sisal entre elas e fumaça de pólvora baixa correndo por dentro; transparente o bastante para ver os inimigos. Dois desenhos de laço (a corda balança, a fumaça corre).
  - Efeito `cerco_fecha` (contato, 260 px): as estacas caindo do alto e cravando, com um estalo de tiros em volta.
  - Ícone: estacas e corda em círculo sobre a areia, com um rifle encostado.

### Rede de Volante
`rede_de_volante` · ativa · nível 32

- **No jogo.** Pose de 0,3 s, preparo `guarda` de 58 px na mão por 0,09 s e a rede, que voa a 620 px/s até 460 px. O primeiro inimigo atingido fica preso por 1,5 / 2 / 2,5 s (chefes e elites, metade) e perde o golpe que preparava; não causa dano. No grau 3 prende também quem está a até 70 px dele. Na captura, um `guarda` de 64 px (140 px no grau 3), 30 px de altura. Recarga 10 / 9 / 8 s.
- **Arte hoje.** ◐ `guarda` (o escudo do Codex, que lembra uma trama) e o projétil `tiro` aumentado, em cor de corda.
- **Pedido.**
  - Projétil `rede` (estilo novo): rede dobrada girando, com pesos de chumbo nas pontas.
  - Efeito `rede` (contato, 64 px, e laço para quem segue preso): a rede abrindo sobre o alvo e caindo até o chão, com os pesos batendo. Dissipação: a rede afrouxa.
  - Ícone: rede de corda aberta no ar, com quatro pesos de chumbo.

---

## Bacamarteiro (nível 10)

### Estouro de Bacamarte
`estouro_de_bacamarte` · ativa · nível 10 · marcante

- **No jogo.** Pose de 0,35 s e preparo `leque` de 58 px na mão por 0,09 s. Então o estouro: `leque` de 150 px, 72 px à frente e 26 px de altura, `repulsao` de 70 px na boca do cano, e 11 / 11 / 13 chumbos de 14 / 16 / 17 de dano num cone de 43° para cada lado e 170 px, cada um atravessando 1. Quando os chumbos chegam (0,15 s depois), quem está no cone cai por 0,5 / 0,8 / 1 s e é jogado longe; o coice empurra o atirador para trás na hora. No grau 3, pólvora acesa no chão por 3 s (uma elipse de uns 70 px de raio a 94 px à frente) queima quem pisa (12 por segundo). Com a Boca-de-Sino, cone, chumbos e efeito crescem. Recarga 8 / 7 / 6 s.
- **Arte hoje.** ◐ `leque` grande e `repulsao`; a pólvora acesa é desenho de código (mancha escura com brasas piscando).
- **Pedido.**
  - Efeito `estouro` (preparo 58 px e contato 150 px, direcional): o bacamarte boca-de-sino cuspindo uma nuvem grossa de fumaça branca e um cone largo de chumbo e fagulhas, com o chão levantando poeira. Dissipação: a fumaça fica pesada e desce em gotas.
  - Zona `polvora_acesa` (laço, elipse 2:1 de 140 px): rastro de pólvora queimando no chão, fagulhas pulando.
  - Ícone: bacamarte boca-de-sino visto de frente, a boca em sino soltando fumaça e chumbo.

### Coice
`coice` · posicionamento (Espaço) · nível 10

- **No jogo.** Instantâneo: um tiro em cone para trás (110 px, 34° para cada lado) com 24 / 28 / 32 de dano e empurrão; no grau 2 e 3 o cone derruba por 0,5 s. O coice lança o atirador 144 px para a frente (600 px/s por 0,24 s), sem levar dano. Um `leque` de 110 px para trás, 56 px atrás do ponto de partida, e um `rolamento` de 80 px no chão. Recarga 4 s (2 cargas no grau 3), mais curta com AGI. Preso, não sai, como a Esquiva comum. Desarma o Canhão de Lume.
- **Arte hoje.** ◐ `leque` virado para trás e `rolamento`.
- **Pedido.**
  - Efeito `coice` (contato, 110 px, direcional, desenhado para Leste e girado para trás): o estouro para trás com fumaça, mais um rastro de poeira e de pés arrastando no sentido do salto.
  - Ícone: o atirador voando para a frente com o bacamarte apontado para trás e uma nuvem de fumaça.

### Boca-de-Sino
`boca_de_sino` · passiva · nível 14

- **No jogo.** Leque de Chumbo, Estouro de Bacamarte e Coice: cones 10 / 20 / 30% maiores (alcance, abertura e efeito); no grau 3, +2 chumbos no Leque e no Estouro.
- **Arte hoje.** ○ nenhuma.
- **Pedido.** Ícone: a boca em sino do bacamarte, de latão, com as fitas do batalhão amarradas.

### Pólvora de Festa
`polvora_de_festa` · ativa · nível 20

- **No jogo.** Pose de 0,3 s, preparo `ignicao` de 58 px na mão por 0,09 s e um aviso laranja de 95 px de raio no ponto do mouse (até 320 px). Aos 0,45 s estoura: 30 / 34 / 38 de dano, queimadura de 14 / 16 / 18 por segundo por 3 s, `ignicao` de 133 px, 24 px de altura, e 5 estalos `repulsao` de 38 px espalhados na área, um a cada 0,08 s. No grau 2 os atingidos ficam 30% mais lentos por 2 s; no grau 3 eles fogem do estouro por 1 s (perdem o golpe que preparavam). Recarga 9 / 8,5 / 8 s.
- **Arte hoje.** ◐ `ignicao` (a ignição de Lume do Codex) e `repulsao`; ícone 5 (ignição), também provisório.
- **Pedido.**
  - Efeito `fogos_festa` (contato, 133 px): estouro de fogos de São João, com busca-pé, chuvinha e estrelas coloridas (amarelo, vermelho e verde sobre o ciano do Lume), fumaça colorida baixa.
  - Efeito `estalo` (contato, 38 px): estalinho de traque, uma estrela curta e um fiapo de fumaça.
  - Ícone: um punhado de fogos de festa (busca-pé e traques) amarrado com fita, um deles aceso.

---

## Artilheiro (nível 30, Bacamarteiro)

### Salva de São João
`salva_de_sao_joao` · ativa · nível 30 · marcante

- **No jogo.** Pose de 0,35 s e preparo `cartucho` de 58 px na mão. Uma área de 170 px de raio no ponto do mouse (até 380 px) recebe 8 / 10 / 12 explosões, uma a cada 0,14 s; metade cai em cima dos inimigos que estavam na área, o resto em pontos sorteados. Cada explosão avisa no chão (55 px de raio, 0,4 s) e causa 34 / 36 / 38 de dano × poder de Lume, com um `cartucho` de 88 px a 22 px de altura. No grau 3 as explosões queimam (12 por segundo) e a área fica em brasa por 4 s (desenho de código: mancha vermelha com brasas). Recarga 16 / 15 / 14 s.
- **Arte hoje.** ◐ avisos no chão, `cartucho` menor em cada explosão, brasa desenhada em código.
- **Pedido.**
  - Efeito `granada_festa` (contato, 88 px): granada de fogos estourando, menor que o cartucho, com fagulhas coloridas de festa sobre o ciano do Lume.
  - Efeito `rojao` (preparo, 58 px, na mão): o rojão subindo da mão com rastro de fagulha.
  - Zona `brasa` (laço, elipse 2:1 de 340 px): chão em brasa, carvões acesos e fumaça baixa.
  - Ícone: o céu da festa cheio de rojões caindo sobre uma praça, com bandeirinhas.

### Canhão de Lume
`canhao_de_lume` · mecânica · nível 30 · parado

- **No jogo.** Parado por 0,7 s (a faixa da HUD enche em ciano), o canhão arma: "Canhão armado" sobe da cabeça e um preparo `cartucho` de 58 px na mão por 0,3 s. Armado, o personagem fica em guarda e não anda; o clique dispara uma bala de canhão a cada 0,85 s (projétil `lume` em dobro, 520 px/s, até 420 px), que explode onde bate ou no fim: 44 de dano × poder de Lume num raio de 75 px, com `cartucho` de 129 px. Cada bala gasta 1 carga de Pólvora; na boca, `cartucho` de 64 px, e o tiro empurra o atirador um pouco para trás. Andar recolhe o canhão em 0,25 s; a Esquiva e o Coice desarmam na hora.
- **Arte hoje.** ◐ `cartucho` e o projétil `lume` aumentado; o canhão não aparece na folha.
- **Pedido.**
  - Pose de canhão armado na folha (ver "Invocações, objetos e folhas").
  - Projétil `bala_canhao` (estilo novo): bala de ferro com veios de Lume ciano e rastro de fumaça.
  - Efeito `canhao` (contato, 129 px): impacto da bala de canhão, terra subindo e um anel de Lume.
  - Ícone: canhão portátil de Lume de latão sobre um tripé, com a boca brilhando em ciano.

---

## Maquinista (nível 30, Bacamarteiro)

### Autômato de Guerra
`automato_de_guerra` · ativa · nível 30 · marcante

- **No jogo.** O jogador some e a armadura a vapor aparece no lugar dele por 8 / 10 / 12 s, copiando o passo e a direção (hoje: a folha do Autômato de Lume tingida de latão, escala 0,92). Ao vestir, `automato_lume` de 120 px (30 px à frente, 40 px de altura), `repulsao` de 96 px e "Autômato de Guerra" em latão. Dentro: escudo de 120 / 150 / 180 × poder de Lume, 30% menos dano recebido, quase nada empurra (empurrão ×0,25), passo a 85%. O clique vira murro a vapor: cone de 95 px e 49° para cada lado, 30 / 33 / 36 de dano, empurrão, um a cada 0,5 s, com `automato_lume` de 96 px 46 px à frente; a armadura toca a pose de golpe. R ou a tecla de novo saem antes. Ao sair, `automato_lume` de 100 px; no grau 3 a armadura explode: 80 de dano num raio de 130 px, com `cartucho` de 224 px. Recarga 24 / 22 / 20 s.
- **Arte hoje.** ◐ folha do Autômato de Lume tingida, `automato_lume` (o jato de vapor do Codex), `repulsao` e `cartucho`.
- **Pedido.**
  - Folha `automato_de_guerra` (ver "Invocações, objetos e folhas").
  - Efeito `murro_vapor` (contato, 96 px, direcional): punho de ferro com um jato de vapor saindo do cotovelo e faíscas no impacto.
  - Efeito `vestir_armadura` (contato, 120 px): placas de latão fechando em volta do corpo, vapor subindo das juntas.
  - Ícone: o elmo da armadura a vapor do Gabinete, com a caldeira no peito acesa em ciano.

### Carcará de Lata
`carcara_de_lata` · ativa · nível 32

- **No jogo.** Solta o carcará mecânico (um por vez) por 10 / 12 / 14 s, que voa a 260 px/s, 30 px acima do chão, até o inimigo mais perto do mouse (ou o primeiro na mira, até 520 px). Ele marca 1 / 2 / 2 inimigos (o alvo e o mais perto dele), renovando a marca a cada 0,4 s: o Atirador causa 15% a mais nos marcados. Cada marca nova solta um `circulo` de 46 px nos pés. A bicada (alcance 48 px) causa 22 / 26 / 30 de dano × poder de Lume a cada 1 s, com `estocada` de 53 px. Se o alvo cai, passa para o inimigo mais perto. No grau 3, no fim (ou abatido), explode: 70 de dano num raio de 90 px, com `cartucho` de 155 px. Ele tem 90 de vida e pode ser abatido. Recarga 16 / 15 / 14 s.
- **Arte hoje.** ◐ folha antiga `fauna/carcara` tingida de lata, `circulo`, `estocada` e `cartucho`.
- **Pedido.**
  - Folha `carcara_de_lata` (ver "Invocações, objetos e folhas").
  - Efeito `marca_carcara` (contato, 46 px, e laço para o marcado): um alvo de latão girando sobre o inimigo, com o olho de vidro do carcará refletido.
  - Efeito `bicada_lata` (contato, 53 px, direcional): o bico de lata descendo em mergulho, com faísca de metal.
  - Ícone: o carcará de lata de asas abertas, rebites e engrenagens, preso a um fio fino.

---

## Invocações, objetos e folhas

Estes pedidos também estão listados para o [pedido de mobs](mobs.md), porque entram no mundo como folhas de personagem.

| Id provisório | O que é hoje | Pedido |
|---|---|---|
| `automato_de_guerra` | A folha anime do Autômato de Lume (`automato_de_lume`) tingida de latão `(1,0; 0,86; 0,62)`, escala 0,92, no lugar do jogador (o jogador fica invisível enquanto veste). Não é alvo nem colide: quem apanha é o jogador, com o escudo. | Folha `assets/visuais/automato_de_guerra.png` no formato anime compacto (128 × 128 por célula, chão no pixel (64, 107), 8 direções): a armadura a vapor do Gabinete com o Atirador dentro (o rosto à vista na viseira), placas de latão, caldeira de Lume no peito e escapes de vapor nos ombros. Poses: repouso, andar (pesado), murro (2 ou 3 quadros), guarda e queda. Um pouco maior que o jogador (uns 90 px de altura na tela), menor que o Autômato de Lume da Prova. Confira a escala ao lado do jogador no cais. |
| `carcara_de_lata` | A folha antiga `fauna/carcara` tingida de lata `(0,8; 0,86; 0,92)`, desenhada 30 px acima do chão. Tem 90 de vida. | Folha `assets/visuais/carcara_de_lata.png` no formato anime compacto (8 direções): carcará mecânico de lata rebitada, olho de vidro ciano e um fio fino saindo das costas (o fio da oficina). Poses: voo em laço (4 quadros), mergulho e bicada (2), queda. Desenhado com o chão no pixel (64, 107) e o corpo uns 30 px acima, com a sombra no chão. |
| armas do Ás do Gatilho | A folha do Atirador só tem a garrucha; a troca aparece no texto e na HUD. | Colunas de ataque e guarda com escopeta de cano serrado e rifle de pederneira, nas 8 direções: ou duas folhas (`atirador_escopeta.png`, `atirador_rifle.png`) só com as colunas de ataque e guarda, ou uma camada de arma separada. A camada separada precisa de código novo no `Player`. |
| duas garruchas do Pistoleiro | A folha mostra uma garrucha só. | Colunas de ataque com uma garrucha em cada mão (alternando o braço que dispara), 8 direções; mesma solução de folha ou camada das armas do Ás. |
| canhão portátil do Artilheiro | Não aparece: armado, o personagem só fica em guarda. | Pose de canhão armado (8 direções, 2 quadros e 1 de tiro com recuo): o canhão portátil de Lume de latão apoiado no ombro ou num tripé baixo, a boca brilhando em ciano. Folha `atirador_canhao.png` ou camada de arma. |
| bacamarte do Bacamarteiro | A folha mostra a garrucha também no Estouro e no Coice. | Colunas de ataque com o bacamarte boca-de-sino (e o chapéu de fitas do batalhão, como cosmético da linha), 8 direções. |

Quando a arte chegar, a troca no código é pequena: o id do efeito novo entra no campo `"efeito"` da técnica e no `kit_atirador.gd` no lugar do provisório; as folhas da armadura e do carcará entram pelo nome (`atlas` da invocação, hoje `automato_de_lume` e `fauna/carcara`); as zonas `cerco`, `polvora_acesa` e `brasa` entram no `atirador_zona.gd` (um `Fx.manter` no lugar do `_draw`); as armas, as duas garruchas, o canhão e o bacamarte precisam de um ponto no `Player` para trocar a folha conforme a arma em punho.

---

## Vertentes e supremas

**Proposta (2026-12-02).** As vertentes são o tipo de árvore que o Atirador monta do nível 5 ao 20 com pontos de talento, e cada uma fecha com uma suprema no nível 20 (tecla Z). O desenho completo está em [design/vertentes/atirador.md](../../design/vertentes/atirador.md). Tudo já funciona no jogo com arte provisória; os talentos são passivos e só precisam de ícone, menos os que dizem "efeito" abaixo.

- **Gatilho Ligeiro** (pistola rápida, crítico e recarga perfeita; prepara Pistoleiro, Ás do Gatilho e Volante). Suprema: **Rua Varrida**.
- **Chumbo Grosso** (pólvora pesada, chumbo em cone, explosão e cartucho de Lume; prepara Bacamarteiro, Artilheiro e Maquinista). Suprema: **Fogo na Pedreira**.

| Id | Nome | Vertente | Tipo | Arte hoje | Efeito usado | Ícone |
|---|---|---|---|---|---|---|
| `rua_varrida` | Rua Varrida | Gatilho Ligeiro | suprema (Z) | ◐ | aviso, `leque`, projétil `tiro` dourado, `capanga_rifle`, `estocada` | ○ pedir |
| `fogo_na_pedreira` | Fogo na Pedreira | Chumbo Grosso | suprema (Z) | ◐ | avisos, `cartucho`, `repulsao`, zona `brasa` | ○ pedir |
| 8 talentos de cada vertente | (tabela abaixo) | | talento | ○ | nenhum, menos Na Hora Certa, Rastro de Pólvora e Bafo de Pólvora | ○ pedir |

### Rua Varrida
`rua_varrida` · suprema · nível 20 · Z · Gatilho Ligeiro

- **No jogo.** Pose de 0,35 s, preparo `leque` de 64 px na mão por 0,3 s, um aviso circular em latão de 420 px de raio em volta do atirador e "Rua Varrida" em latão sobre a cabeça. Então a varrida: 20 tiros em 2,2 s (um a cada 0,11 s), revezando entre os 3 inimigos mais perto, um de cada mão (6 px para cada lado da mira), projétil `tiro` dourado a 1.000 px/s; a cada 3 tiros, um `leque` de 40 px na boca da garrucha e um tremor leve. O atirador anda a 60%, fica firme e segue virando para cada alvo. No fim, o Tiro de Misericórdia: a mira corre numa linha dourada até o inimigo com menos vida (0,3 s, preparo `capanga_rifle` de 58 px), e a bala sai com `capanga_rifle` de 110 px na boca, um risco de bala até o alvo e `estocada` de 72 px nele, com tremor forte. "Misericórdia" sobe da cabeça e o atirador sai apressado por 2 s. Dano: 16 por tiro × poder à distância e 100 no Tiro de Misericórdia, sempre crítico. Recarga 100 s.
- **Arte hoje.** ◐ efeitos de outras técnicas (`leque`, `capanga_rifle`, `estocada`) e o projétil `tiro` dourado; a garrucha não gira na folha.
- **Pedido.**
  - Efeito `varrida_giro` (preparo, 64 px, na mão, 0,3 s): as duas garruchas girando nos dedos, com um risco de latão em círculo e fagulhas de espoleta.
  - Efeito `varrida_tiro` (contato, 40 px, direcional): clarão curto e duplo de boca de garrucha, cápsula de latão pulando para o lado e um fio de fumaça branca. Dissipação: a fumaça desce em gotas (o tiro do Atirador chia como chuva na brasa).
  - Efeito `varrida_laco` (laço em volta do atirador, elipse 2:1 de 120 px, enquanto dura): fumaça branca girando baixa e cápsulas caindo no chão.
  - Efeito `misericordia` (preparo 58 px por 0,3 s e contato 110 px, direcional): no preparo, o cão da garrucha armando e um brilho de latão no cano; no contato, um clarão longo e estreito, com o risco da bala dourado `#ffbf33`. Dissipação: um fio de fumaça que sobe reto e para.
  - Tamanho: o laço não passa de 120 px para não esconder os alvos; o clarão final é o maior da classe na boca do cano.
  - Cor: latão `#ebc888`, tiros e risco em ouro `#ffbf33`, fumaça branca acinzentada. Nada de ciano (não é Lume).
  - Ícone: duas garruchas cruzadas sobre o calçamento de uma rua ao sol a pino, com cápsulas espalhadas e a sombra curta.

### Fogo na Pedreira
`fogo_na_pedreira` · suprema · nível 20 · Z · Chumbo Grosso

- **No jogo.** Pose de 0,4 s, preparo `cartucho` de 64 px na mão por 0,2 s, `repulsao` de 60 px no pé e "Fogo!" em laranja sobre a cabeça. 5 cargas ficam no chão, em linha, do pé do atirador (60 px) até o ponto do mouse (entre 160 e 380 px). Cada carga tem o seu aviso laranja `#ff9e4d` (80 px de raio; 150 px na última) com um preparo `cartucho` pequeno no meio, que dura até ela estourar. A primeira estoura aos 0,9 s e as outras seguem a cada 0,14 s, como um pavio correndo: cada uma faz um `cartucho` de 144 px a 28 px de altura, tremor médio, 90 de dano × poder à distância e um empurrão curto. A última, a carga-mestra (1,46 s), faz um `cartucho` de 285 px a 44 px de altura, `repulsao` de 165 px no chão, 5 estalos espalhados e o tremor mais forte da classe: 220 de dano, derruba por 1,2 s e joga longe. O chão da mestra fica em brasa por 4 s (150 px de raio, zona `brasa` desenhada em código). Recarga 110 s.
- **Arte hoje.** ◐ avisos no chão, `cartucho` em todas as explosões, `repulsao`, brasa desenhada em código.
- **Pedido.**
  - Objeto `carga_pedreira` (laço, 32 px, no chão): cartucho de papel pardo grosso amarrado com barbante, meio enterrado, com o pavio aceso soltando faísca. É o preparo de cada carga, até ela estourar.
  - Efeito `pavio` (laço curto, 24 px): a faísca do rastilho correndo pelo chão de uma carga à outra (pode ser um ponto de luz com rastro de fumaça fina).
  - Efeito `carga_pedreira` (contato, 144 px, `achatar`): estouro de pedreira: terra e lascas de pedra subindo, fumaça de pólvora parda e poucas fagulhas. Dissipação: a poeira assenta.
  - Efeito `carga_mestra` (contato, 285 px): coluna de terra e pedra subindo alto, anel de poeira correndo no chão e pedras caindo em volta. Dissipação: a poeira assenta sobre brasas. A brasa que fica usa a zona `brasa` já pedida para a Salva de São João.
  - Tamanho: as 4 cargas pequenas com a mesma altura; a mestra bem mais alta (é o ponto alto da suprema).
  - Cor: fogo laranja `#ff9e4d`, fumaça parda e cinza, terra ocre, latão `#ebc888` só no cartucho na mão. Nada de ciano: é pólvora de pedreira, não Lume.
  - Ícone: uma fileira de cargas de papel pardo cravadas em pedra rachada, com o pavio aceso correndo entre elas.

### Talentos das vertentes

Os talentos são passivos e não ocupam tecla; aparecem na árvore (K) e na ficha. Pedido: um ícone para cada (128 × 128, linhas novas da prancha `tecnicas_anime.png`), com o mesmo acabamento dos ícones das técnicas. Os três com "efeito" já mostram um efeito provisório no jogo.

| Id | Nome | Vertente | O que faz | Ideia do ícone |
|---|---|---|---|---|
| `dedo_no_gatilho` | Dedo no Gatilho | Gatilho Ligeiro | Cadência do Disparo +4% a +12% | O indicador no gatilho da garrucha, com três riscos de movimento |
| `pontaria_de_telhado` | Pontaria de Telhado | Gatilho Ligeiro | Crítico +2% a +6% | O atirador agachado numa cumeeira de telha, a garrucha apontada para a rua de baixo |
| `tambor_afinado` | Tambor Afinado | Gatilho Ligeiro | Faixa dourada mais larga e recarga mais rápida | Tambor de cartuchos aberto com uma faixa dourada passando por trás, como um diapasão |
| `passo_de_beco` | Passo de Beco | Gatilho Ligeiro | Depois do Espaço, a próxima habilidade à distância bate mais | Pegadas de bota virando a esquina de um beco, com um risco de bala saindo delas |
| `escola_dos_becos` | Escola dos Becos | Gatilho Ligeiro | Pederneira, Rolamento e Rajada mais fortes | Uma placa de rua da rua do Fogo furada de bala, com um coldre duplo pendurado |
| `o_proximo` | O Próximo | Gatilho Ligeiro | Derrubar um inimigo adianta as recargas | Um chapéu caído no chão e a garrucha já apontando para a frente, com um ponteiro de relógio |
| `olho_parado` | Olho Parado | Gatilho Ligeiro | Crítico que cresce a cada acerto | Um olho semicerrado com a mira refletida na pupila e cinco marquinhas em volta |
| `na_hora_certa` | Na Hora Certa | Gatilho Ligeiro | Recarga perfeita deixa 2 tiros críticos | Relógio de bolso aberto com o ponteiro na faixa dourada e um cartucho em frente. Efeito hoje: o texto "Na hora certa" em azul frio e o rótulo "Frio ×2" na HUD; pedido opcional de efeito `hora_certa` (contato, 48 px, na mão): o relógio estalando e um brilho azul frio `#b8e6ff` no cano |
| `carga_dobrada` | Carga Dobrada | Chumbo Grosso | Mais chumbos no Leque e no Estouro | Duas mãos-cheias de chumbo grosso caindo na boca de sino do bacamarte |
| `firme_no_coice` | Firme no Coice | Chumbo Grosso | Vida e resistência a controle | Bota plantada no chão rachado, com o bacamarte dando coice para trás |
| `cartucho_recheado` | Cartucho Recheado | Chumbo Grosso | Cartucho de Lume e Pólvora de Festa maiores | Cartucho de Lume estufado, amarrado com barbante extra, o ciano vazando pelas costuras |
| `coice_domado` | Coice Domado | Chumbo Grosso | Leque e Estouro: recarga menor e mais empurrão | Bacamarte apoiado no ombro com uma correia de couro presa, fumaça para a frente |
| `chumbo_e_lume` | Chumbo e Lume | Chumbo Grosso | Habilidade à distância prepara a próxima de Lume | Bolinhas de chumbo caindo dentro de uma chama ciano de Lume |
| `estrondo_no_ouvido` | Estrondo no Ouvido | Chumbo Grosso | Chance de atordoar ao acertar | Uma orelha com ondas de estampido e estrelinhas de tontura |
| `rastro_de_polvora` | Rastro de Pólvora | Chumbo Grosso | O Cartucho de Lume deixa o chão em chamas | Um rastro de pólvora queimando no chão até um cartucho. Efeito hoje: a zona `polvora_acesa` (desenho de código) com 75% do raio da explosão; usa o pedido `polvora_acesa` do Estouro de Bacamarte |
| `bafo_de_polvora` | Bafo de Pólvora | Chumbo Grosso | A recarga perfeita estoura em volta | A boca do bacamarte soltando um anel grosso de fumaça para todos os lados. Efeito hoje: `repulsao` em volta do atirador (140 px); pedido de efeito `bafo` (contato, 140 px, em volta do atirador): anel de fumaça de pólvora com fagulhas, empurrando a poeira para fora |

Quando a arte chegar: o id do efeito novo entra no campo `"efeito"` da suprema em `data/classe_atirador.json` e no `kit_atirador.gd` (seção "Supremas") no lugar do provisório; os ícones entram no campo `"icone"` de cada talento e suprema (hoje `-1`).
