# Pedidos de arte: Mago

O Mago inteiro já funciona no jogo: a base (níveis 1 a 9), as linhas Erudito e Lâmina Arcana (nível 10, com as variantes do Espaço) e as quatro especializações (nível 30): Arquimago, Bruxo, Benzedor de Guerra e Relampejante. O código está em `scripts/combat/kits/kit_mago.gd` (mais `mago_lampiao.gd`, `mago_zona.gd`, `mago_arco.gd` e `mago_suprema.gd`, que desenham o provisório), e os números em `data/classe_mago.json`. As vertentes e supremas (nível 5 e 20) estão na seção "Vertentes e supremas". Este pedido é a arte que ainda falta: efeitos próprios, ícones, o lampião, as zonas no chão e o arco de Lume.

Legenda (✔, ◐, ○) e formato das pranchas: [README desta pasta](README.md).

## A classe em poucas linhas

- **Recurso: Mana.** Máximo de 100 (+1% por ponto de INT). Volta 9 por segundo sozinha. Todo feitiço gasta Mana, até a Fagulha (4 por disparo). Na HUD é uma barra ciano com "Mana N" ao lado; vira "Afinado N" em azul quando o próximo feitiço está afinado. Na Lâmina Arcana, uma fileira de pontos dourados embaixo da barra mostra a carga arcana (amarelo elétrico no Relampejante, piscando quando cheia).
- **Mecânica no R: Diapasão.** R bate o diapasão: o mago para e a Mana volta 30 por segundo enquanto o zumbido corre (1,5 s). Uma faixa acima da barra de atalhos mostra a faixa azul (de 55% a 72% do zumbido) e um marcador branco que corre da esquerda para a direita. R de novo com o marcador na faixa azul: +30 de Mana na hora e o próximo feitiço de dano sai afinado (dano ×1,5). Fora da faixa: −5 de Mana e 1 s sem Mana voltar, nem batendo o diapasão de novo. O Espaço e qualquer técnica interrompem o zumbido.
- **Paleta.** Cor da classe `#79dce5` (Lume ciano). Faixa e "Afinado" em azul `#5fb8ff`. Carga arcana e Letra Miúda em latão `#ebc888`. Carga elétrica e estalo em amarelo pálido `#ffe27a` com miolo branco. Brasa em laranja `#ff9a4a` com miolo ciano (é Lume, não fogo comum). Vapor em branco azulado. Praga do Bruxo em violeta `#d98cf2`. Espinho em verde seco `#6b9e52` sobre areia `#c9a46a`.
- **Fantasia.** O Mago de 1850 é cientista e operário: caderno, diapasão, válvula, lampião de rua, lacre de cartório. Nada de runa brilhante de videogame; o Lume é azul, pinga e cheira a terra molhada.

## Tabela das técnicas

Tecla: Q, E, F e T são as ativas (T abre no nível 10); Espaço é o posicionamento. A ordem nas teclas é a do jogador, então a tabela diz só o tipo.

| Id | Nome | Tipo | Nível | Arte hoje | Efeito usado | Ícone |
|---|---|---|---|---|---|---|
| `fagulha_de_lume` | Fagulha | básico (clique) | 1 | ✔ | projétil `lume` | não precisa |
| `diapasao_de_lume` | Diapasão | mecânica (R) | 1 | ◐ | `circulo`, `onda` | ○ pedir |
| `brasa_de_caldeira` | Brasa de Caldeira | ativa | 1 | ◐ | `ignicao`, projétil `lume` | 5 (ignição) |
| `pulmao_de_fole` | Pulmão de Fole | passiva | 2 | ○ | nenhum | ○ pedir |
| `valvula_de_escape` | Válvula de Escape | ativa | 3 | ◐ | `onda` | 4 (onda) |
| `ouvido_de_afinador` | Ouvido de Afinador | passiva | 4 | ○ | nenhum | ○ pedir |
| `estalo_galvanico` | Estalo Galvânico | ativa | 5 | ◐ | `feixe` e arco procedural | 3 (feixe) |
| `gesto_curto_arcano` | Gesto Curto | passiva | 6 | ○ | nenhum | ○ pedir |
| `lampiao_de_esquina` | Lampião de Esquina | ativa | 8 | ○ | poste do cenário, `circulo`, `cartucho` | ○ pedir |
| `raio_de_lume` | Raio de Lume (Erudito) | ativa, marcante | 10 | ◐ | `feixe` mantido | ○ pedir |
| `pagina_virada` | Página Virada (Erudito) | posicionamento (Espaço) | 11 | ◐ | `repulsao` | ○ pedir |
| `paciencia_de_copista` | Paciência de Copista (Erudito) | passiva | 15 | ○ | nenhum | ○ pedir |
| `cera_de_lacre` | Cera de Lacre (Erudito) | ativa | 20 | ◐ | zona procedural, `circulo` | ○ pedir |
| `letra_miuda` | Letra Miúda (Erudito) | passiva | 25 | ◐ | marca `marcado` e texto | ○ pedir |
| `trovoada_de_oran` | Trovoada de Oran (Arquimago) | ativa, marcante | 30 | ◐ | `ignicao`, arco e chuva procedurais | ○ pedir |
| `ensaio_combinado` | Ensaio Combinado (Arquimago) | mecânica | 30 | ◐ | `ignicao`, `circulo`, `cartucho` | ○ pedir |
| `mau_olhado` | Mau-Olhado (Bruxo) | ativa, marcante | 30 | ◐ | `circulo`, `cartucho`, arco | ○ pedir |
| `chao_de_xique_xique` | Chão de Xique-Xique (Bruxo) | ativa | 32 | ○ | zona procedural, `cartucho` | ○ pedir |
| `lamina_de_lume` | Lâmina de Lume (Lâmina Arcana) | ativa, marcante | 10 | ◐ | `corte`, `feixe` | 2 (corte) |
| `fio_carregado` | Fio Carregado (Lâmina Arcana) | mecânica (troca o clique) | 10 | ◐ | `corte` | ○ pedir |
| `bote_de_cascavel` | Bote de Cascavel (Lâmina Arcana) | posicionamento (Espaço) | 12 | ◐ | `estocada` | 0 (estocada) |
| `tempera_de_fundicao` | Têmpera de Fundição (Lâmina Arcana) | passiva | 15 | ○ | arco procedural | ○ pedir |
| `guarda_acesa` | Guarda Acesa (Lâmina Arcana) | ativa | 20 | ◐ | `guarda`, `repulsao`, arco | 1 (guarda) |
| `reza_forte` | Reza Forte (Benzedor de Guerra) | ativa, marcante | 30 | ◐ | `prece`, `circulo` | 9 (prece) |
| `ramo_verde_do_benzedor` | Ramo Verde (Benzedor de Guerra) | passiva (troca o golpe) | 31 | ◐ | `repulsao` | ○ pedir |
| `rasga_ceu` | Rasga-Céu (Relampejante) | ativa, marcante | 30 | ◐ | `feixe`, arco | ○ pedir |
| `luvas_de_cobre` | Luvas de Cobre (Relampejante) | mecânica | 30 | ◐ | `repulsao`, arcos | ○ pedir |

Ícones já usados pelo Mago (cada um uma vez): 0, 1, 2, 3, 4, 5 e 9. Os pedidos de ícone novo entram em linhas novas da prancha `tecnicas_anime.png`.

Posições: "mão" é o ponto `jogador + direção × 17 + (0, −26)`. "Altura" é quanto acima do chão o efeito é desenhado. Tamanhos são a largura do efeito na tela.

---

## Base (níveis 1 a 9)

### Fagulha
`fagulha_de_lume` · básico · nível 1 · clique esquerdo

- **No jogo.** Um projétil de Lume na direção do mouse, a cada 0,43 s (mais rápido com AGI), a 585 px/s por 0,82 s (uns 480 px). Para no primeiro inimigo. Dano 25 a 29 × poder de Lume, crítico base de 8%. Gasta 4 de Mana; sem Mana, não sai (sem aviso, para não encher a tela).
- **Arte hoje.** ✔ Estilo de projétil `lume` (linha 2 de `projeteis_anime.png`), tingido de ciano.
- **Pedido.** Nada obrigatório. Opcional: um respingo pequeno de Lume no acerto (40 px), que pinga para baixo.

### Diapasão
`diapasao_de_lume` · mecânica · nível 1 · R

- **No jogo.** R: o mago para (não anda nem usa o clique), e um anel azul fica nos pés enquanto o zumbido dura (1,5 s). A Mana volta 30 por segundo. A faixa acima dos atalhos (224 × 7 px) tem a faixa azul de 55% a 72% e o marcador branco. R de novo dentro da faixa: "Afinado!" sobe da cabeça, um pulso azul de 90 px aparece na altura do peito, +30 de Mana e o próximo feitiço de dano sai com ×1,5 (×1,7 e ×1,9 com o Ouvido de Afinador). Fora da faixa: "Desafinou", −5 de Mana e 1 s sem Mana voltar (um zumbido novo nesse segundo não devolve nada).
- **Arte hoje.** ◐ `circulo` mantido nos pés (70 px, na cor azul) e `onda` pequena no acerto. A faixa da HUD é desenho de código.
- **Pedido.**
  - Efeito `diapasao` (zumbido, para `Fx.manter`): o diapasão de latão aparece na mão livre por 0,1 s (preparo), depois ondas concêntricas finas saem dos pés em elipse 2:1, em azul `#5fb8ff`, repetindo enquanto dura; 70 px. Dissipação: as ondas se abrem e somem.
  - Efeito `afinado` (acerto na faixa): um estalo de luz azul em forma de garfo de duas pontas acima da cabeça, 90 px, que se desfaz em notas de luz subindo.
  - Ícone: um diapasão de latão vibrando, com duas linhas de onda azul de cada lado.

### Brasa de Caldeira
`brasa_de_caldeira` · ativa · nível 1 · começa na tecla Q

- **No jogo.** Segure a tecla: uma brasa cresce na mão de 30 a 76 px enquanto carrega (cheia em 1 s; 0,7 s com Gesto Curto no grau 3). O mago anda a 60% e a faixa acima dos atalhos enche (fica dourada quando cheia). Solte: um clarão na mão (40 a 64 px) e a brasa voa a 520 px/s até o mouse (máximo 360 px). Ela estoura no primeiro inimigo que toca ou no ponto do mouse: área de 94 px de raio (122 px com carga cheia, graus 2 e 3), com empurrão leve.
  - Grau 1: 22 de Mana, 32 a 64 de dano conforme a carga. Recarga de 6 s.
  - Grau 2: 22 de Mana, 36 a 74. Carga cheia: área 30% maior. Recarga de 5,5 s.
  - Grau 3: 18 de Mana, 40 a 84. Carga cheia: área maior e o chão queima por 3 s (12 de dano por segundo). Recarga de 5 s.
- **Arte hoje.** ◐ A brasa na mão é o `ignicao` em laço; o voo é o projétil `lume` aumentado (1,3× a 2,2×); o estouro é o `ignicao` com 2 × raio de largura, 0,42 × raio acima do ponto. O chão em brasa é um círculo laranja procedural (`mago_zona.gd`, estilo "brasa"). Ícone 5.
- **Pedido.**
  - Efeito `brasa_carga` (preparo longo): uma brasa de carvão com miolo ciano na palma, crescendo e soltando faíscas; 3 desenhos que crescem.
  - Projétil `brasa`: carvão aceso girando com rastro de fagulha laranja e miolo ciano; 64 × 32 na prancha, medida na tela 46 × 26 (o código aumenta até 2,2×).
  - Efeito `brasa_estouro` (contato): estouro de carvão e Lume, chama baixa e larga (não coluna), com pedaços de brasa caindo; 188 px (244 px na carga cheia). Dissipação: fumaça escura e brasas no chão.
  - Zona `chao_em_brasa` (laço de 3 s, elipse 2:1, 188 a 244 px): chão rachado com brasas pulsando.
  - Ícone 5 serve. Se for refeito: uma pá de caldeira com uma brasa azul.

### Pulmão de Fole
`pulmao_de_fole` · passiva · nível 2

- **No jogo.** +10%, +20% e +30% de Mana máxima e de Mana por segundo. No grau 3, a Mana volta 20% mais rápido no Diapasão.
- **Pedido.** Só ícone: um fole de forja de couro e madeira soprando ar azul.

### Válvula de Escape
`valvula_de_escape` · ativa · nível 3

- **No jogo.** Preparo de 0,09 s (onda pequena de 58 px no corpo), depois um jato de vapor em volta do mago: 148 px de raio, empurrão forte e lentidão por 2 s. Efeito de 296 px, 12 px acima do chão.
  - Grau 1: 20 de Mana, 31 de dano, lentidão de 30%. Recarga de 8 s.
  - Grau 2: 36 de dano, lentidão de 40%. Recarga de 7,5 s.
  - Grau 3: 42 de dano, lentidão de 50%, e o mago fica protegido (−20% de dano recebido) por 2 s. Recarga de 7 s.
- **Arte hoje.** ◐ `onda` (a antiga Onda Arcana) e ícone 4.
- **Pedido.**
  - Efeito `valvula` (contato e dissipação): anel de vapor branco azulado saindo do chão em elipse 2:1, com jatos curtos para fora como de uma válvula de caldeira e gotas de Lume; 296 px, achatado. Dissipação: o vapor sobe e some.
  - Preparo: uma válvula de latão girando na mão e um chiado de vapor (58 px).
  - Ícone: uma válvula de caldeira de latão soltando um jato de vapor azulado.

### Ouvido de Afinador
`ouvido_de_afinador` · passiva · nível 4

- **No jogo.** Faixa azul 15%, 30% e 45% mais larga. Grau 2: feitiço afinado ×1,7. Grau 3: ×1,9 e pela metade da Mana.
- **Pedido.** Só ícone: uma orelha com um diapasão encostado e uma linha de onda azul.

### Estalo Galvânico
`estalo_galvanico` · ativa · nível 5

- **No jogo.** Preparo de 0,09 s na mão (58 px). O arco sai da mão em linha reta (até 390 px, faixa de 23 px) e acerta o primeiro inimigo da linha. Depois salta, a cada 0,06 s, para o inimigo mais perto (até 170 px) que ainda não levou, 15% mais fraco a cada salto. Em cada alvo aparece um estalo pequeno de 40 px, 30 px acima do chão.
  - Grau 1: 14 de Mana, 41 de dano, até 3 alvos. Recarga de 4,5 s.
  - Grau 2: 46 de dano, até 4 alvos. Recarga de 4 s.
  - Grau 3: 52 de dano, até 5 alvos; o último fica atordoado 0,5 s (chefes não). Recarga de 3,6 s.
- **Arte hoje.** ◐ `feixe` da mão até o primeiro alvo (comprimento × 1,07, 24 px de altura) e os saltos em risco procedural (`mago_arco.gd`). Ícone 3.
- **Pedido.**
  - Efeito `estalo` (direcional, aponta para Leste): arco elétrico quebrado de Lume, amarelo pálido com miolo branco e contorno ciano, que estica do ponto de partida ao alvo; desenhado com 144 px de comprimento para o código esticar. Contato com 2 desenhos de tremida, dissipação em faíscas.
  - Efeito `estalo_alvo` (40 px): faísca curta em cruz no peito do alvo.
  - Ícone 3 serve. Se for refeito: duas esferas de latão de laboratório com um arco entre elas.

### Gesto Curto
`gesto_curto_arcano` · passiva · nível 6

- **No jogo.** Segurar e conjurar ficam 8%, 16% e 24% mais rápidos (Brasa de Caldeira, Raio de Lume, Cera de Lacre e o conjuro da Trovoada). Grau 3: a Brasa fica cheia em 0,7 s.
- **Pedido.** Só ícone: dois dedos estalando com uma fagulha, e um frasco de vidro intacto atrás.

### Lampião de Esquina
`lampiao_de_esquina` · ativa · nível 8

- **No jogo.** Preparo de 0,09 s na mão. Finca um lampião no ponto do mouse (até 240 px): ele brota do chão em 0,18 s, acende uma luz ciano que clareia o chão em volta e, a cada intervalo, solta uma fagulha (projétil `lume` a 0,8×, 520 px/s, saindo 58 px acima do chão) no inimigo mais perto a até 300 px. Um arco fino no pé do poste mostra o tempo que falta. Só arde um lampião por vez; plantar outro apaga o anterior. Não é alvo dos inimigos.
  - Grau 1: 30 de Mana, 8 s, 1 fagulha por segundo, 14 de dano. Recarga de 10 s.
  - Grau 2: 9 s, 1 fagulha a cada 0,9 s, 17 de dano.
  - Grau 3: 10 s, 1 fagulha a cada 0,85 s, 20 de dano. Ao apagar, aviso no chão de 0,5 s e estouro de 50 de dano em 90 px de raio.
- **Arte hoje.** ○ O poste do cenário (`assets/sprites/poste_lume.png`, a 85%) com uma luz e um halo pulsando; `circulo` de 72 px no pé ao fincar; estouro `cartucho` de 155 px.
- **Pedido.** Ver também a seção "Invocações e objetos" abaixo.
  - Ícone: um lampião de rua de ferro com chama azul e uma fagulha saindo de lado.

---

## Erudito (nível 10)

### Raio de Lume
`raio_de_lume` · ativa, marcante · nível 10

- **No jogo.** Segure a tecla: um feixe contínuo sai da mão e vai a 420 px, seguindo o mouse (gira suavemente). Atravessa todos na linha (faixa de 18 px). Acerta a cada 0,2 s. O dano por segundo sobe do mínimo ao máximo em 3 s (carga cheia; mais cedo com Gesto Curto e Paciência de Copista). O mago anda a 45%, e a Mana não volta sozinha; o feixe apaga quando a tecla é solta ou a Mana acaba. A faixa acima dos atalhos enche até a carga cheia, e "Carga cheia" sobe da cabeça.
  - Grau 1: 6 de Mana para acender e 12 por segundo; 30 a 60 de dano por segundo. Recarga de 5 s.
  - Grau 2: 34 a 68.
  - Grau 3: 38 a 76; com carga cheia o feixe dobra de largura (36 px).
- **Arte hoje.** ◐ `feixe` mantido (`Fx.manter`), esticado para 449 px e girado a cada quadro; fica 1,9× mais grosso na carga cheia do grau 3.
- **Pedido.**
  - Efeito `raio_de_lume` (direcional, laço): feixe contínuo de Lume ciano com miolo branco, ondulando, com gotas pingando para baixo ao longo do feixe; 144 px de comprimento na prancha para esticar a 449 px. Preparo: o cajado acende na ponta. Contato: 2 desenhos de laço que se emendam nas pontas. Dissipação: o feixe se parte em gotas.
  - Um segundo laço mais grosso para a carga cheia (ou o mesmo com miolo mais largo).
  - Ícone: um cajado de laboratório soltando um feixe reto que atravessa três silhuetas.

### Página Virada
`pagina_virada` · posicionamento · nível 11 · Espaço

- **No jogo.** Um clarão no ponto de partida (84 px, 32 px de altura) e o mago avança muito rápido, invulnerável e atravessando inimigos, sem soltar o feitiço que está segurando; na chegada, outro clarão menor (64 px). Custa 10 de Mana; sem Mana, sai um passo comum de esquiva com "Sem Mana".
  - Grau 1: 142 px em 0,15 s. Recarga de 3 s.
  - Grau 2: 178 px em 0,17 s. Recarga de 2,5 s.
  - Grau 3: 2 cargas; o clarão deixa lentos (40%) por 1 s os inimigos a até 90 px do ponto de partida.
- **Arte hoje.** ◐ `repulsao` nas duas pontas e os ecos da esquiva comum.
- **Pedido.**
  - Efeito `pagina` (partida): o mago some num redemoinho de folhas de papel amarelado com letras azuis acesas; 84 px. Dissipação: as folhas caem e queimam em Lume.
  - Efeito `pagina_chegada` (64 px): as folhas se juntam de volta.
  - Ícone: uma página de caderno virando, com o canto aceso em azul.

### Paciência de Copista
`paciencia_de_copista` · passiva · nível 15

- **No jogo.** Feitiço segurado até a carga cheia (Brasa, Raio, Cera): +10%, +15% e +20% de chance de crítico. Graus 2 e 3: 20% e 30% menos Mana (a Brasa e a Cera devolvem essa parte ao soltar cheias; o Raio gasta menos por segundo depois de cheio). Grau 3: a carga cheia chega 20% mais cedo.
- **Pedido.** Só ícone: uma pena de copista sobre um caderno aberto, com uma ampulheta pequena.

### Cera de Lacre
`cera_de_lacre` · ativa · nível 20

- **No jogo.** Segure a tecla: um círculo de cera aparece no chão no ponto do mouse (até 360 px) e segue o mouse, crescendo de 60 a 115 px de raio em 1,2 s; o preenchimento dourado mostra a carga, e a borda engrossa quando cheia. O mago anda a 60%. Solte: o lacre fecha (`circulo` de 2,1 × raio) e quem está dentro fica preso. Chefes e elites só ficam lentos (50%).
  - Grau 1: 30 de Mana; preso de 1 a 2 s conforme a carga. Recarga de 12 s.
  - Grau 2: de 1 a 2,5 s. Recarga de 11 s.
  - Grau 3: de 1 a 3 s, e os presos ficam vulneráveis (+15% de dano recebido) enquanto presos. Recarga de 10 s.
- **Arte hoje.** ◐ Círculo procedural (`mago_zona.gd`, estilo "cera") enquanto segura; `circulo` ao lacrar; o "preso" usa a marca provisória de estado.
- **Pedido.**
  - Zona `cera_previa` (laço, elipse 2:1, 120 a 230 px): poça de cera vermelho-escura se espalhando, com borda de Lume ciano.
  - Efeito `lacre` (contato): o carimbo de um sinete desce do alto e marca a cera com um selo; a cera endurece em volta dos pés (2,1 × raio). Dissipação: a cera racha e vira pó.
  - Ícone: um sinete de cartório sobre uma gota de cera, com brilho azul.

### Letra Miúda
`letra_miuda` · passiva · nível 25

- **No jogo.** Todo feitiço com carga cheia (Brasa, Raio, Cera) deixa uma letra nos alvos por 6 s (hoje é a marca de estado "marcado"). O próximo feitiço de outro lançamento num alvo marcado cobra a conta: um segundo número de dano (+10%, +18%, +25% do golpe) e "Conta cobrada" em latão. Grau 3: devolve 10 de Mana.
- **Arte hoje.** ◐ Ponto dourado da marca `marcado` e texto.
- **Pedido.**
  - Marca `letra_miuda` (acima da cabeça, 18 px): um pedacinho de papel com letras miúdas, preso por um alfinete.
  - Efeito `conta_cobrada` (50 px): o papel se rasga em letras de latão que voam.
  - Ícone: uma lupa sobre um contrato de letras miúdas.

---

## Arquimago (nível 30, Erudito)

### Trovoada de Oran
`trovoada_de_oran` · ativa, marcante · nível 30

- **No jogo.** Conjura por 1 s, parado (o cajado erguido com um preparo de 58 px na mão; aviso circular azul de 230 px de raio no ponto do mouse, até 420 px). Depois a chuva cai na área por 4 s (marca vapor do Ensaio) e os raios caem um a um, cada um num inimigo da área (prefere quem levou menos), ou num ponto qualquer se não houver ninguém. Cada raio: risco de 280 px de altura até o chão, clarão de 78 px e 35 de dano em 34 px de raio (marca estalo).
  - Grau 1: 60 de Mana, 8 raios. Recarga de 35 s.
  - Grau 2: 10 raios. Recarga de 32 s.
  - Grau 3: 12 raios; a chuva deixa os inimigos da área 30% mais lentos. Recarga de 30 s.
- **Arte hoje.** ◐ `ignicao` no preparo e em cada raio, o risco procedural (`mago_arco.gd`) e a chuva procedural (`mago_zona.gd`, estilo "chuva": elipse escura e riscos de água).
- **Pedido.**
  - Efeito `trovoada_conjuro` (preparo longo, 1 s): o cajado aponta para o alto, nuvens escuras giram acima do mago.
  - Zona `chuva_de_oran` (laço de 4 s, elipse 2:1, 460 px): nuvem baixa sobre a área, chuva azulada caindo, poças no chão. Tem de ficar transparente o bastante para ver os inimigos.
  - Efeito `raio_de_oran` (contato, vertical): o raio desce do alto da tela (280 px) até o chão, com clarão e vidro-de-raio no ponto; 78 px de largura no chão.
  - Ícone: uma nuvem de chuva sobre um telhado com um raio azul.

### Ensaio Combinado
`ensaio_combinado` · mecânica · nível 30

- **No jogo.** Cada feitiço de elemento marca o inimigo por 4 s. Brasa: Brasa de Caldeira e Lampião. Vapor: Válvula de Escape e a chuva da Trovoada. Estalo: Estalo Galvânico e os raios da Trovoada. Uma marca de outro elemento reage com a que já está lá e limpa as duas:
  - Brasa com vapor, **escalda**: queimadura de 20 de dano por segundo por 4 s (`ignicao` de 70 px no alvo e "Escalda!").
  - Vapor com estalo, **prende**: preso por 1 s; chefes só ficam lentos (`circulo` de 64 px e "Prende!").
  - Estalo com brasa, **estoura**: 60 de dano em 80 px de raio (`cartucho` de 138 px e "Estoura!").
- **Arte hoje.** ◐ As reações usam efeitos de outras técnicas; as marcas de elemento ainda não aparecem no inimigo.
- **Pedido.**
  - Três marcas pequenas acima da cabeça (18 px): brasa (carvão laranja), vapor (nuvenzinha branca), estalo (faísca amarela).
  - Três efeitos de reação: `escalda` (vapor fervendo em volta do corpo, 70 px), `prende` (água que vira vidro em volta dos pés, 64 px), `estoura` (explosão de faíscas e brasas, 138 px).
  - Ícone: três frascos de ensaio (laranja, branco e amarelo) ligados por tubos.

---

## Bruxo (nível 30, Erudito)

### Mau-Olhado
`mau_olhado` · ativa, marcante · nível 30

- **No jogo.** Preparo de 0,09 s na mão. Põe a praga no inimigo mais perto do mouse (até 140 px do mouse e 420 px do mago; sem ninguém ali, o mais perto do mago): risco violeta da mão ao alvo, `circulo` de 72 px nos pés e "Mau-Olhado". O alvo fica vulnerável por 8 s. Cada feitiço seu que acerta nele (um por lançamento, fora a Fagulha) põe 1 praga ("Praga N"). Ativar de novo estoura as pragas: `cartucho` de 90 + 16 × pragas px e o dano. A recarga só começa depois do estouro (ou do fim da praga).
  - Grau 1: 20 de Mana; +10% de dano recebido; até 3 pragas; 40 de dano por praga. Recarga de 10 s.
  - Grau 2: +15%; até 4 pragas.
  - Grau 3: +20%; até 5 pragas; o estouro passa o Mau-Olhado, sem pragas, para o inimigo mais perto (até 300 px), com o mesmo risco violeta entre os dois. Esse segundo junta pragas do mesmo jeito e estoura na hora, sem esperar a recarga (que já corre desde o primeiro estouro), mas não passa de novo.
- **Arte hoje.** ◐ `circulo`, `cartucho`, risco procedural e a marca de "vulnerável".
- **Pedido.**
  - Marca `mau_olhado` (acima da cabeça, 22 px): um olho violeta entreaberto, com contas pequenas em volta, uma por praga (até 5).
  - Efeito `mau_olhado` (contato no alvo, 72 px): um olho se abre no chão sob o alvo e fecha.
  - Efeito `estouro_de_praga` (90 a 170 px): as contas estouram em fumaça violeta e cacos de Lume.
  - Ícone: um olho violeta com uma lágrima de Lume.

### Chão de Xique-Xique
`chao_de_xique_xique` · ativa · nível 32

- **No jogo.** Preparo de 0,09 s na mão. No ponto do mouse (até 360 px) brotam espinho de xique-xique e areia solta (estouro de 1,6 × raio). Cada inimigo que entra fica preso uma vez (chefes só ficam lentos); quem está dentro sangra 12 de vida por segundo.
  - Grau 1: 30 de Mana; 100 px de raio; 5 s; preso por 1 s. Recarga de 14 s.
  - Grau 2: 125 px; 6 s; preso por 1,5 s.
  - Grau 3: 8 s; se o inimigo com o Mau-Olhado ficar preso, ganha 1 praga.
- **Arte hoje.** ○ Zona procedural (`mago_zona.gd`, estilo "espinhos": areia e triângulos verdes) e `cartucho` no estouro.
- **Pedido.**
  - Efeito `xique_xique_brota` (contato, 160 a 200 px): cactos de xique-xique rompendo o chão com areia subindo.
  - Zona `xique_xique` (laço, elipse 2:1, 200 a 250 px): touceiras de xique-xique com espinhos e areia fofa se mexendo. Dissipação: os cactos secam e afundam.
  - Ícone: um galho de xique-xique com espinhos e um pé de bota preso na areia.

---

## Lâmina Arcana (nível 10)

### Fio Carregado
`fio_carregado` · mecânica · nível 10 · troca o clique

- **No jogo.** O clique vira corte de lâmina temperada: arco curto à frente (80 px de alcance, 57° para cada lado), a cada 0,38 s (mais rápido com AGI e Têmpera), 20 a 26 de dano × poder corpo a corpo, sem gastar Mana. Cada corte que acerta enche 1 carga arcana (até 5; até 8 com Têmpera; até 10 no Relampejante). Sem acertar nada por 6 s, a carga esvazia. O efeito do corte (92 px) fica 38 px à frente, 22 px de altura.
- **Arte hoje.** ◐ `corte`.
- **Pedido.**
  - Efeito `corte_arcano` (contato curto, 92 px): meia-lua de lâmina com fio de Lume ciano.
  - Pontos de carga na HUD já são desenho de código; se o Codex quiser, um ícone de 12 px de gota de Lume em latão.
  - Ícone: uma lâmina com o fio aceso e cinco pontos de luz.

### Lâmina de Lume
`lamina_de_lume` · ativa, marcante · nível 10

- **No jogo.** Precisa de 1 carga ou mais e gasta todas (não gasta Mana). Preparo de 0,09 s na mão; corte em arco largo à frente (105 px, 72° para cada lado), com empurrão. Efeito `corte` de 200 px, 46 px à frente.
  - Grau 1: 30 de dano, +10 por carga. Recarga de 6 s.
  - Grau 2: 32, +11 por carga. Recarga de 5 s.
  - Grau 3: 34, +12 por carga. Com 5 cargas ou mais, o arco solta uma onda que vai a 380 px (faixa de 30 px, metade do dano), hoje um `feixe` de 400 px.
- **Arte hoje.** ◐ `corte` e `feixe`. Ícone 2.
- **Pedido.**
  - Efeito `lamina_de_lume` (contato, 200 px): arco largo de Lume puro, ciano com miolo branco, mais grosso que o corte comum.
  - Efeito `onda_de_lume` (direcional, 400 px): meia-lua de Lume que voa reto e deixa rastro.
  - Ícone 2 serve.

### Bote de Cascavel
`bote_de_cascavel` · posicionamento · nível 12 · Espaço

- **No jogo.** Avança reto, invulnerável e atravessando inimigos; no fim do avanço corta quem estava no caminho (faixa de 26 px). Se acertar, ganha 1 carga arcana. Efeito `estocada` ao longo do caminho (comprimento + 70 px, 24 px de altura).
  - Grau 1: 132 px em 0,22 s; 20 de dano × poder corpo a corpo. Recarga de 3 s.
  - Grau 2: 166 px em 0,26 s; 28 de dano. Recarga de 2,5 s.
  - Grau 3: 2 cargas; 34 de dano.
- **Arte hoje.** ◐ `estocada`. Ícone 0.
- **Pedido.**
  - Efeito `bote` (direcional): um rastro em S, como o bote de uma cascavel, com escamas de luz ciano; 200 a 240 px.
  - Ícone: uma cascavel dando o bote em volta de uma lâmina.

### Têmpera de Fundição
`tempera_de_fundicao` · passiva · nível 15

- **No jogo.** Carga máxima de 6, 7 e 8. Graus 2 e 3: cortes 8% e 15% mais rápidos. Grau 3: com a carga cheia, cada corte solta uma faísca no alvo (10 de dano × poder de Lume), hoje um risco procedural.
- **Pedido.** Efeito `faisca_de_tempera` (30 px) e ícone: uma lâmina saindo vermelha da forja, mergulhada num balde com vapor azul.

### Guarda Acesa
`guarda_acesa` · ativa · nível 20

- **No jogo.** Precisa de 2 cargas e gasta as 2. Preparo de 0,09 s e a guarda fica erguida à frente por 1 s (`guarda` de 84 px, 22 px à frente, 30 px de altura). O primeiro golpe que chegar é aparado (dano zero): "Aparou!", clarão de 96 px e uma descarga de Lume (risco) até quem bateu.
  - Grau 1: devolve 40 de dano. Recarga de 8 s.
  - Grau 2: 55. Recarga de 7 s.
  - Grau 3: 70; se aparar, as 2 cargas voltam.
- **Arte hoje.** ◐ `guarda`, `repulsao` e risco procedural. Ícone 1.
- **Pedido.**
  - Efeito `guarda_acesa` (laço de 1 s): a lâmina na horizontal com o fio aceso, soltando faíscas.
  - Efeito `aparo` (contato, 96 px): o estalo do aparo com estrela de faíscas ciano.
  - Ícone 1 serve; se refeito, uma lâmina atravessada com o fio aceso.

---

## Benzedor de Guerra (nível 30, Lâmina Arcana)

O Benzedor aprende com Dona Rita, rezadeira dos cafezais. A arte própria fica na reza de casa e no ramo verde. O ícone 9 (mãos com o terço) é emprestado até chegar o ícone pedido abaixo.

### Reza Forte
`reza_forte` · ativa, marcante · nível 30

- **No jogo.** Preparo de 0,09 s acima da cabeça (58 px). O Lume do bastão abre em círculo (150 px em volta): cura os aliados no círculo (o próprio Benzedor incluso) e tira efeitos ruins. Efeitos: `prece` de 100 px 42 px acima e `circulo` de 300 px no chão.
  - Grau 1: 40 de Mana; cura 15% da vida; tira 1 efeito ruim. Recarga de 24 s.
  - Grau 2: cura 20%; tira 2. Recarga de 21 s.
  - Grau 3: cura 25%; tira todos e protege de novos por 2 s. Recarga de 18 s.
- **Arte hoje.** ◐ `prece` e `circulo`. Ícone 9.
- **Pedido.**
  - Efeito `reza_forte` (contato): ramo verde balançando no alto e folhas de Lume caindo em círculo; 300 px no chão.
  - Ícone: um ramo verde de arruda e um bastão cruzados, com folhas acesas.

### Ramo Verde
`ramo_verde_do_benzedor` · passiva · nível 31 · troca o golpe

- **No jogo.** O corte vira golpe de bastão (o efeito troca para `repulsao`, 92 px). Cada golpe que acerta cura 2%, 3% e 4% da vida dos aliados a até 160 px; no grau 3, o Benzedor também se cura.
- **Pedido.** Efeito `bastao_e_ramo` (contato, 92 px): pancada de bastão com folhas verdes espalhando. Ícone: um ramo verde com uma gota de Lume.

---

## Relampejante (nível 30, Lâmina Arcana)

### Luvas de Cobre
`luvas_de_cobre` · mecânica · nível 30

- **No jogo.** A carga vira carga elétrica e vai até 10 (pontos amarelos na HUD, piscando quando cheia). Cheia: o próximo golpe descarrega em volta (60 de dano em 90 px, clarão de 180 px, riscos até cada alvo e "Descarga!"). Cheia por mais de 3 s: uma faixa vermelha acima dos atalhos conta o tempo; no fim, perde a carga e 5% da vida ("As luvas queimaram a mão!").
- **Arte hoje.** ◐ `repulsao` e riscos procedurais.
- **Pedido.**
  - Efeito `descarga` (contato, 180 px): estrela de raios curtos saindo das luvas, amarelo pálido com contorno ciano.
  - Efeito `mao_queimada` (60 px): fumaça e faíscas na mão.
  - Ícone: um par de luvas de cobre com faíscas entre os dedos.

### Rasga-Céu
`rasga_ceu` · ativa, marcante · nível 30

- **No jogo.** Precisa de 1 carga ou mais e gasta todas. Preparo de 0,09 s na mão; o mago vira raio e atravessa 420 px em linha reta em 0,3 s, invulnerável e atravessando inimigos. No fim, todos na faixa de 30 px do caminho levam o dano; risco de raio e `feixe` ao longo do caminho, 30 px de altura.
  - Grau 1: 50 de dano, +9 por carga. Recarga de 16 s.
  - Grau 2: 55, +9 por carga. Recarga de 14 s.
  - Grau 3: 60, +9 por carga; o raio volta ao ponto de partida e acerta de novo com 40% do dano.
- **Arte hoje.** ◐ `feixe`, risco procedural e os ecos da esquiva.
- **Pedido.**
  - Efeito `rasga_ceu` (direcional, laço curto de 0,3 s): o corpo vira um raio horizontal amarelo pálido com miolo branco, 144 px na prancha para esticar até 470 px; deixa vidro-de-raio no chão na dissipação.
  - Ícone: uma silhueta virando raio sobre um lajedo.

---

## Vertentes e supremas

A partir do nível 5 o Mago escolhe uma vertente, o tipo de árvore que ele monta com pontos de talento, e no nível 20 ganha a suprema da vertente na tecla Z. São duas vertentes (proposta em [design/vertentes/mago.md](../../design/vertentes/mago.md)): **Fornalha** (Lume à distância, área e queima) e **Esgrima de Lume** (lâmina e Lume de perto). As duas supremas funcionam com desenho provisório (`scripts/combat/kits/mago_suprema.gd`) e efeitos de outras técnicas. Talentos e supremas estão com `"icone": -1` (a barra e a árvore mostram o nome).

Paleta das vertentes: a da classe. Fornalha puxa para a brasa laranja `#ff9a4a` com miolo ciano `#79dce5` e ferro preto; Esgrima de Lume puxa para o ciano `#79dce5`, o latão `#ebc888` e a poeira de estrada `#c9a46a`.

### Boca de Fornalha
`boca_de_fornalha` · suprema · nível 20 · Z · vertente Fornalha

- **No jogo.** O mago conjura 0,6 s parado, com o cajado erguido. No ponto do mouse (até 420 px) aparece a boca redonda de uma fornalha de Lume no chão, 170 px de raio (elipse de 340 × 170 px na tela), com o aviso laranja. Por 1,2 s ela puxa o ar: os inimigos a até 280 px são arrastados para o centro. Então sobe a labareda: 300 de dano × poder de Lume em toda a boca, empurrão para fora, queimadura por 4 s e tremor de tela forte. O chão fica em brasa por 5 s (a zona "brasa" de `mago_zona.gd`, do mesmo tamanho). Custa 40 de Mana; recarga de 100 s.
- **Arte hoje.** ◐ A grelha e a coluna da labareda são desenho de código (`mago_suprema.gd`, estilo "fornalha"); o preparo na mão é o `ignicao`; o contato é o `ignicao` (2,4 × raio de largura, 0,55 × raio acima do chão) com a `onda` (2,3 × raio) no chão; aviso de código em laranja. Sem ícone.
- **Pedido.**
  - Efeito `boca_de_fornalha`, em quatro tempos:
    - **Preparo** (0,6 s, na mão erguida, 64 px): faíscas laranja caem do cajado e riscam o chão.
    - **Laço do chão** (1,2 s, para `Fx.manter`, 340 × 170 px, elipse 2:1, desenhado no chão): a boca de ferro preto com grelha de barras paralelas; por baixo, o Lume acende do laranja `#ff9a4a` ao ciano `#79dce5` e pulsa cada vez mais rápido; riscos de ar e poeira correm da borda para o centro.
    - **Contato** (0,35 s): a labareda sobe da grelha numa coluna de fogo de Lume ciano com miolo branco e borda laranja, uns 340 px de largura na base e 380 px de altura, mais um anel de brasa que corre pelo chão até 1,6 × o raio.
    - **Dissipação** (0,35 s): a coluna afina e vira fumaça cinza e fagulhas que sobem; a grelha fica rubra e escurece.
  - O chão em brasa que fica depois é o mesmo pedido `chao_em_brasa` da Brasa de Caldeira, em 170 px de raio.
  - Ícone: a boca redonda de uma fornalha vista de cima, tampa de ferro aberta e labareda azul saindo da grelha.

### Redemoinho de Lume
`redemoinho_de_lume` · suprema · nível 20 · Z · vertente Esgrima de Lume

- **No jogo.** O mago gira com a lâmina (ou o cajado) acesa por 2,5 s e anda a 75%. Em volta dele, um redemoinho de poeira e Lume de 115 px de raio acompanha o corpo. A cada 0,25 s sai um corte em volta (a direção do corte gira 90° de um para o outro), e os inimigos a até 200 px são puxados para dentro. O mago fica "protegido" no giro. No fim, o redemoinho se desfaz num estouro de 160 px de raio que empurra e derruba. Custa 30 de Mana; recarga de 95 s.
- **Arte hoje.** ◐ O funil é desenho de código (`mago_suprema.gd`, estilo "redemoinho": elipse de poeira e riscos de areia e de Lume girando, abrindo para cima); cada corte é o `corte` (1,3 × raio, 30 px à frente, 24 px de altura); o estouro é a `repulsao` (2 × 160 px) com a `onda` (2,2 × 160 px). Sem ícone.
- **Pedido.**
  - Efeito `redemoinho_de_lume` (laço de 2,5 s, para `Fx.manter`, centrado no mago, 230 px de largura e uns 150 px de altura): um funil de poeira de estrada `#c9a46a` que abre para cima, com fitas de Lume ciano `#79dce5` girando por dentro e folhas secas e cisco no ar. 8 quadros de giro em laço. Pés do mago no centro da base.
  - Efeito `corte_giratorio` (contato, direcional, 150 px): o arco da lâmina acesa, mais aberto que o `corte`, com rastro de poeira.
  - Efeito `estouro_de_redemoinho` (contato e dissipação, 320 px no chão): o funil se abre de uma vez num anel de poeira e Lume que corre para fora; a poeira assenta devagar.
  - Ícone: um redemoinho de poeira na estrada de terra com uma lâmina acesa girando no meio.

### Talentos das vertentes

Os talentos não têm efeito visual próprio: os que aparecem no jogo usam o que já existe (queimadura e derrubado nas marcas de estado, o estouro do Fogo de Monturo com o `ignicao`, o texto "+N Mana" do Para-Raios e o escudo do Peito de Bigorna). Cada um precisa de um ícone na árvore. Todos hoje: `"icone": -1`.

| Id | Nome | Vertente | Camada | Ícone (ideia) |
|---|---|---|---|---|
| `braco_de_foguista` | Braço de Foguista | Fornalha | 0 | Braço de manga arregaçada com a pá de carvão diante da boca acesa da caldeira |
| `grelha_larga` | Grelha Larga | Fornalha | 0 | Grelha de ferro vista de cima, com o fogo de Lume espalhado até a borda |
| `borralho_arcano` | Borralho | Fornalha | 0 | Brasas pequenas ainda acesas num monte de cinza, com um fio de fumaça azul |
| `manometro_arcano` | Manômetro | Fornalha | 3 | Mostrador redondo de latão com o ponteiro passando do vermelho |
| `calo_de_ensaio` | Calo de Ensaio | Fornalha | 3 | Mão calejada segurando o diapasão de latão, com uma gota de Lume na palma |
| `rescaldo_arcano` | Rescaldo | Fornalha | 6 | Viga queimada no chão onde o fogo azul pega de novo |
| `fogo_de_monturo` | Fogo de Monturo | Fornalha | 6 | Monte de entulho fumegando, com uma labareda saltando para o monte ao lado |
| `cinza_quente_arcana` | Cinza Quente | Fornalha | 9 | Chão de terra com cinza cinzenta e brasas laranja e ciano por baixo |
| `avental_de_fundicao` | Avental de Fundição | Esgrima de Lume | 0 | Avental de couro grosso, chamuscado, pendurado num prego |
| `dentro_da_medida` | Dentro da Medida | Esgrima de Lume | 0 | Duas pontas de lâmina quase se tocando, com um traço de distância entre elas |
| `valvula_aberta` | Válvula Aberta | Esgrima de Lume | 0 | Volante de válvula todo aberto, com o jato de vapor saindo de lado |
| `peito_de_bigorna` | Peito de Bigorna | Esgrima de Lume | 3 | Bigorna com um escudo de Lume ciano por cima |
| `roda_de_amolador` | Roda de Amolador | Esgrima de Lume | 3 | Roda de pedra de amolar com a lâmina soltando faíscas ciano |
| `para_raios_arcano` | Para-Raios | Esgrima de Lume | 6 | Haste de para-raios no telhado recebendo um raio que desce pelo fio |
| `malho_de_fundicao` | Malho de Fundição | Esgrima de Lume | 6 | Malho de ferreiro batendo na bigorna, com uma onda de vapor |
| `ultimo_turno_arcano` | Último Turno | Esgrima de Lume | 9 | Relógio de ponto passando da hora, com uma lâmina acesa encostada |

---

## Invocações, objetos e desenhos provisórios

Estes pedidos também estão listados para o [pedido de mobs](mobs.md), porque entram no mundo como objetos.

| Id provisório | O que é hoje | Pedido |
|---|---|---|
| `lampiao_de_esquina` | Poste do cenário (`poste_lume.png`, 20 × 90, a 85%) com `PointLight2D` ciano e halo desenhado. Não é ator: não tem vida nem colisão. | Folha `assets/visuais/lampiao_de_esquina.png`: lampião de ferro de rua, uns 70 px de altura na tela, base com três pés cravados no chão. Quadros: brotar (3), aceso em laço (4, chama azul tremendo), disparo (2, a chama cospe a fagulha para o lado do alvo) e apagar (3). Uma vista só serve; se quiser oito, segue o formato de 128 × 128 com chão no pixel (64, 107). |
| zona "brasa" | Elipse laranja procedural (`mago_zona.gd`). | Ver Brasa de Caldeira, `chao_em_brasa`. |
| zona "espinhos" | Elipse de areia e triângulos verdes procedurais. | Ver Chão de Xique-Xique, `xique_xique`. |
| zona "chuva" | Elipse escura e riscos de água procedurais (desenhada acima dos atores). | Ver Trovoada de Oran, `chuva_de_oran`. |
| zona "cera" | Elipse com preenchimento dourado que cresce. | Ver Cera de Lacre, `cera_previa`. |
| arco de Lume | Risco quebrado em três camadas (ciano, claro e branco), 0,15 a 0,3 s (`mago_arco.gd`). | Efeito `estalo` direcional (ver Estalo Galvânico); o código passa a esticar a linha do efeito entre os dois pontos. |
| suprema "fornalha" | Elipse de ferro com barras, fogo que esquenta do laranja ao ciano e coluna de labareda em degradê (`mago_suprema.gd`). | Ver Boca de Fornalha, `boca_de_fornalha`. |
| suprema "redemoinho" | Elipse de poeira e riscos de areia e de Lume girando em volta do mago (`mago_suprema.gd`). | Ver Redemoinho de Lume, `redemoinho_de_lume`. |

Quando a arte chegar, a troca no código é pequena: o id do efeito novo entra no campo `"efeito"` da técnica e no `kit_mago.gd` no lugar do provisório; a folha do lampião entra no `mago_lampiao.gd` no lugar do poste do cenário.
