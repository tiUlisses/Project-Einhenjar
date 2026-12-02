# Vertentes do Arqueiro: Tocaia e Voz de Feira

> **Status: proposta v0.1 (2026-12-02), já jogável no protótipo. Espera a aprovação do Ulisses.** Pedido: "construir algumas skills e poder alternar elas na barra, ter uma ultimate no level 20 mais poderosa e com base na árvore de skills que a pessoa pode montar". O sistema de vertentes (pontos de talento, maestria, suprema na tecla Z) está em [status-e-equipamentos.md](../status-e-equipamentos.md), seção 6. Nomes, números e comportamentos daqui são proposta. Ainda não há documento online deste arquivo.
> Dados: `data/classe_arqueiro.json`, campo `vertentes`. Código: `scripts/combat/kits/kit_arqueiro.gd` (supremas e talentos que mexem no tiro) e os desenhos provisórios `arqueiro_suprema_mundeu.gd` e `arqueiro_suprema_roda.gd`. Arte: [pedidos/skills-arqueiro.md](../../arte/pedidos/skills-arqueiro.md), seção "Vertentes e supremas".

## 1. Resumo

O Arqueiro tem duas vertentes, uma para cada linha da bíblia:

| Vertente | Fantasia | Prepara | Atributos | Maestria | Suprema (Z, nível 20) |
|---|---|---|---|---|---|
| **Tocaia** | O caçador que espera: espreita, armadilha e tiro certeiro | Caçador; Sentinela e Mateiro | DES, SOR | Mão Quieta: dano crítico | **Mundéu**: o tronco de aroeira despenca, prende todos e cada um leva uma flecha certeira |
| **Voz de Feira** | O arqueiro que canta enquanto atira: apoia o grupo e atrapalha o inimigo | Cantador; Aboiador e Repentista | DES, AGI, VIT | Fôlego de Aboio: duração dos controles | **Pé de Parede**: a roda de cantoria fica no chão; os versos ferem, calam e atrasam os inimigos e protegem, apressam e curam os aliados |

Como funciona (seção 6 de status e equipamentos):

- A vertente abre no **nível 5**. Cada nível do 5 ao 20 dá 1 **ponto de talento** (16 no nível 20), separado dos pontos de habilidade.
- Cada vertente tem **8 talentos** em 4 camadas. A camada pede pontos gastos na vertente: 0 (nível 5), 3 (nível 8), 6 (nível 11 e 12) e 9 (nível 14 e 16).
- A **suprema** pede 10 pontos gastos na vertente e o nível 20. Ela também custa 1 ponto de talento. Sobram 15 pontos para talentos.
- Os talentos somam **20 graus** (Tocaia) e **19 graus** (Voz de Feira). O jogador escolhe: sempre ficam 4 ou 5 graus de fora.
- Trocar de vertente devolve todos os pontos, de graça nesta fase.
- Os talentos valem na base da classe. Só dois têm uma parte que depende da linha: o Nó de Vaqueiro (Arapuca, do Caçador) e o Rojão de Viola (Toada e Cantiga de Cais, do Cantador). Assim a vertente certa prepara a linha certa, e a vertente "trocada" continua útil.

**A suprema** é o golpe mais forte da vertente. Por alvo, ela soma uns 320 a 360 de dano base (antes do poder à distância), ou seja, 4 a 4,5 vezes uma ativa forte do nível 18 ao 23 (Corda de Arrasto e Rabecada dão 80). Recarga de 100 s (Mundéu) e 110 s (Pé de Parede).

## 2. Tocaia

**Fantasia.** Tocaia é caçar escondido, esperando o bicho passar. É o que o Pouso da Liga ensina primeiro (Caça de Espera) levado ao extremo: o Arqueiro fica quieto no mato, arma o chão e solta a flecha na hora certa. Mais crítico, flecha certeira mais forte e mais dano em quem está preso, lento ou cansado.

**Prepara.** O Caçador (Arapuca, Pulo de Moita, Corda de Arrasto, Caça Encurralada) no nível 10 e, depois, a Sentinela (tiro parado e de longe) e o Mateiro (o cão segura, o carcará marca).

**Atributos sugeridos.** DES (poder à distância) e SOR (chance e dano crítico).

**Maestria: Mão Quieta** (`dano_critico`, coef 3, base 0,08). Mão que não treme na hora do tiro. Os críticos causam +24% de dano (8% de base × 3). Cada 1% de Maestria dos itens soma mais 3%. Com a arma básica (crítico de ×1,6 mais a SOR), o crítico do Arqueiro sobe para uns ×1,87.

### Talentos

| Camada | Nível | Talento (`id`) | Graus | O que faz por grau |
|---|---|---|---|---|
| 0 | 5 | Olho de Rastejador (`olho_de_rastejador`) | 3 | +2/4/6% de chance de crítico. Grau 3: cada crítico devolve 2 de Foco (no máximo um a cada 0,5 s) |
| 0 | 5 | Braço de Aroeira (`braco_de_aroeira`) | 3 | Flecha Retesada com +8/16/24% de dano. Grau 3: a corda enche em 0,85 s em vez de 1 s |
| 3 | 8 | Espera Longa (`espera_longa`) | 2 | Caça de Espera: a espreita enche em 0,8/0,6 s (era 1 s) e a flecha certeira espera 8/10 s (era 6 s) |
| 3 | 8 | Ponta Farpada (`ponta_farpada`) | 2 | Golpes que acertam têm 15/30% de chance de fazer sangrar por 4 s, 6/9 de dano por segundo; no máximo uma vez por segundo |
| 6 | 11 | Laço Firme (`laco_firme`) | 3 | Flechas com +6/12/18% de dano em alvo preso ou lento (Estrepes, Arapuca, Pulo de Moita, Mundéu, cão do Mateiro) |
| 6 | 12 | Nó de Vaqueiro (`no_de_vaqueiro`) | 2 | Estrepes de Aroeira com +10/+20 px de raio e +1/+2 s no chão. No Caçador, a Arapuca prende +0,5/+1 s |
| 9 | 14 | Mira de Tocaia (`mira_de_tocaia`) | 3 | Toda flecha certeira (Caça de Espera e Mundéu) com +15/30/45% de dano. Pede Espera Longa no grau 1 |
| 9 | 16 | Caça Cansada (`caca_cansada`) | 2 | Flechas com +12/24% de dano em alvos com menos de 35% de vida |

"Flechas" são a Flechada, a Flecha Retesada, o Tiro Triplo do Pulo de Moita, a Corda de Arrasto, a Flecha do Último Sol e as flechas do Mundéu. Os bônus de dano das flechas somam entre si (como a Pontaria de Lajedo e o Rastro Fresco já faziam).

### Suprema: Mundéu

`mundeu` · suprema · nível 20 · tecla Z · escala com o poder à distância · recarga de 100 s

Mundéu é a armadilha grande do sertão: um tronco pesado preso por corda e vara, que despenca quando o bicho pisa no gatilho. Aqui o Arqueiro arma e solta o mundéu de uma vez.

1. **Z:** o ponto é o mouse, até 380 px. "Mundéu!" em dourado sobre o Arqueiro.
2. **Aviso de 0,8 s:** um círculo de 150 px de raio, cor de couro cru, no chão. O tronco de aroeira aparece no alto, preso por duas cordas, e cai acelerando; a sombra cresce no chão.
3. **Impacto:** 160 de dano (× poder à distância, pode critar) em todos no raio. Cada um perde o golpe que preparava, fica **preso por 2,5 s** e **exposto por 6 s** (+20% de dano recebido). Chefe não fica preso: fica lento 50% (metade do tempo, como todo controle em chefe). Tremor forte de tela, poeira e lascas.
4. **Tiro certeiro:** 0,25 s depois, o Arqueiro solta uma **flecha certeira em cada alvo que o tronco pegou** (preso ou, no chefe, lento), do mais perto ao mais longe, até 5 flechas, uma a cada 0,12 s. Cada flecha: 90 de dano, **crítico garantido**, já com os 20% da exposição.

Por alvo, sem talentos: 160 + 90 × crítico (×1,63 a ×1,87) × 1,2 ≈ 335 a 360 de dano base. No teste (nível 20, atributos da sugestão de criação, todos os talentos da Tocaia no grau máximo, 3 bonecos no raio): 1.790 de dano somado, uns 600 por boneco. Laço Firme e Mira de Tocaia somam bem com ele: o alvo está preso e a flecha é certeira.

### Build sugerida até o nível 20 (com o Caçador no 10)

| Nível | Ponto | Gastos na vertente |
|---|---|---|
| 5, 7, 17 | Olho de Rastejador 1, 2, 3 | 1, 3, 13 |
| 6, 9, 18 | Braço de Aroeira 1, 2, 3 | 2, 5, 14 |
| 8, 10 | Espera Longa 1, 2 | 4, 6 |
| 11, 12, 13 | Laço Firme 1, 2, 3 | 7, 8, 9 |
| 14, 15, 16 | Mira de Tocaia 1, 2, 3 | 10, 11, 12 |
| 19 | Ponta Farpada 1 | 15 |
| 20 | **Mundéu** | 16 |

Ficam de fora: Ponta Farpada 2, Nó de Vaqueiro e Caça Cansada. Variante "armadilheiro": troque a Mira de Tocaia pelo Nó de Vaqueiro (2) e pela Caça Cansada (1); fica mais forte em grupo de inimigos e mais fraca no tiro único.

## 3. Voz de Feira

**Fantasia.** A voz do Arqueiro que anda de feira em feira: a toada que apressa a boiada, o aboio que segura o gado, o repente que cala o adversário. Ele atira enquanto canta. Apoia o grupo (velocidade, menos dano, cura) e atrapalha o inimigo (lento, calado, exposto, atordoado). Mais cadência, Foco e controle.

**Prepara.** O Cantador (Toada, Passo Trocado, Arco de Rabeca, Cantiga de Cais, Rabecada) no nível 10 e, depois, o Aboiador (manada e montaria) e o Repentista (versos que fortalecem e calam).

**Atributos sugeridos.** DES (poder à distância), AGI (cadência e passo) e VIT (vida, para ficar na roda).

**Maestria: Fôlego de Aboio** (`controle`, coef 2, base 0,08). O aboio comprido segura o gado parado. Os controles do Arqueiro duram +16% (8% de base × 2): atordoar, derrubar, prender, lentidão e provocação. Cada 1% de Maestria dos itens soma mais 2%. O calado (hoje o estado `cego`) não entra, como no resto do jogo.

### Talentos

| Camada | Nível | Talento (`id`) | Graus | O que faz por grau |
|---|---|---|---|---|
| 0 | 5 | Batida de Alpercata (`batida_de_alpercata`) | 3 | Cada golpe que acerta soma 1 acúmulo de +1,5% de cadência da Flechada, até 4/6/8 acúmulos (+6/9/12%); somem 3 s depois do último acerto |
| 0 | 5 | Assobio de Estrada (`assobio_de_estrada`) | 3 | Flecha Retesada solta com a corda cheia: o Arqueiro e os aliados a até 200 px ficam apressados, +10/15/20% de velocidade por 3 s |
| 3 | 8 | Badalo de Madrinha (`badalo_de_madrinha`) | 2 | Chocalho de Isca com +20/+40 px de raio e +1/+2 s. Quando cala ou quebra, quem estava em volta fica lento 30% por 2/3 s |
| 3 | 8 | Garganta de Aboio (`garganta_de_aboio`) | 2 | Foco máximo +6/12%; parado, o Foco enche +2/+4 por segundo |
| 6 | 11 | Deixa Trocada (`deixa_trocada`) | 2 | A Flecha Retesada cala quem acerta por 1/1,5 s: perde o golpe que preparava e erra o próximo. Chefe não. Pede Assobio de Estrada no grau 1 |
| 6 | 12 | Rojão de Viola (`rojao_de_viola`) | 2 | No Cantador, a Toada e a Cantiga de Cais tocam +2/+4 s e alcançam +20/+40 px |
| 9 | 14 | Toada de Aperreio (`toada_de_aperreio`) | 2 | Abaixo de 35% de vida, 12/24% menos dano recebido por 5 s; uma vez a cada 30 s |
| 9 | 16 | Mote de Desafio (`mote_de_desafio`) | 3 | Golpes que acertam têm 10/20/30% de chance de expor o alvo por 4 s (+10% de dano de todos); no máximo uma vez a cada 2 s |

### Suprema: Pé de Parede

`pe_de_parede` · suprema · nível 20 · tecla Z · escala com o poder à distância · recarga de 110 s

Cantoria de pé de parede é a cantoria tradicional: os cantadores sentam encostados na parede do alpendre e cantam a noite inteira, verso puxando verso. Aqui o Arqueiro planta a roda no chão e canta.

1. **Z:** o centro é onde o Arqueiro está. A viola afina por **0,5 s** (preparo na mão e aviso dourado de 240 px de raio no chão). "Pé de parede!" em dourado.
2. **Rojão:** 90 de dano (pode critar) em todos a até 240 px, empurrão de 300 e **atordoamento de 1 s**; perdem o golpe que preparavam. Tremor de tela.
3. **A roda fica no chão** onde foi aberta, por 7 s. O Arqueiro pode sair dela; quem está dentro na hora de cada verso recebe o verso.
4. **6 versos, um por segundo:** cada um causa 25 de dano em quem está na roda, cala por 1 s (erra o próximo golpe) e deixa lento 30%. O Arqueiro e os aliados na roda recebem **20% menos dano**, andam **15% mais rápido** e **curam 2% da vida** a cada verso (12% na roda inteira).
5. **A deixa, no sétimo segundo:** 80 de dano, empurrão e **atordoamento de 1,5 s**. A roda se apaga.
6. Chefes apanham e ficam lentos, mas não são atordoados nem calados. Se o Arqueiro cair, a roda acaba.

Por alvo que fica na roda: 90 + 6 × 25 + 80 = 320 de dano base, mais 3 s de atordoamento e 6 s de calado e lento. No teste (nível 20, todos os talentos, 3 bonecos): 1.288 de dano somado, uns 430 por boneco; o Arqueiro curou 54 de vida (6 versos de 2% da vida de 395). Com o Cantador, a roda conta como canção tocando para o Arco de Rabeca (+10% de dano das flechas).

### Build sugerida até o nível 20 (com o Cantador no 10)

| Nível | Ponto | Gastos na vertente |
|---|---|---|
| 5, 7 | Assobio de Estrada 1, 2 | 1, 3 |
| 6, 9, 19 | Batida de Alpercata 1, 2, 3 | 2, 5, 15 |
| 8, 10 | Badalo de Madrinha 1, 2 | 4, 6 |
| 11, 15 | Deixa Trocada 1, 2 | 7, 11 |
| 12, 13 | Rojão de Viola 1, 2 | 8, 9 |
| 14 | Toada de Aperreio 1 | 10 |
| 16, 17, 18 | Mote de Desafio 1, 2, 3 | 12, 13, 14 |
| 20 | **Pé de Parede** | 16 |

Ficam de fora: Assobio de Estrada 3, Garganta de Aboio e Toada de Aperreio 2. Sem o Cantador, troque o Rojão de Viola pela Garganta de Aboio (2).

## 4. No código

| O quê | Onde |
|---|---|
| Talentos que só somam status, ajustes e efeitos (Olho de Rastejador, Braço de Aroeira, Espera Longa, Ponta Farpada, Nó de Vaqueiro, Batida de Alpercata, Garganta de Aboio, Rojão de Viola, Toada de Aperreio, Mote de Desafio) | Só no JSON: `status`, `ajustes` (lidos por `Personagem.param`) e `efeitos` (`scripts/sistemas/efeitos_itens.gd`) |
| Laço Firme, Caça Cansada | `kit_arqueiro.gd`, `_mult_flecha` (chaves `dano_preso`, `dano`, `limiar` do grau) |
| Mira de Tocaia | `kit_arqueiro.gd`, `_calcular_acerto` (chave `certeira`, na flecha com crítico garantido) |
| Assobio de Estrada | `kit_arqueiro.gd`, `_disparar_retesada` e `_assobio` (chaves `pressa`, `duracao`, `raio`) |
| Deixa Trocada | `kit_arqueiro.gd`, `_acertou` (chave `cala`) |
| Badalo de Madrinha | `kit_arqueiro.gd`, `_chocalho_cair` (chaves `lento`, `lento_dur`; o raio e a duração vão por ajuste) |
| Mundéu | `kit_arqueiro.gd`, `_mundeu`, `_mundeu_cai`, `_mundeu_flechas`; desenho do tronco em `arqueiro_suprema_mundeu.gd` |
| Pé de Parede | `kit_arqueiro.gd`, `_pe_de_parede`, `_roda_abrir`, `_tick_roda`, `_roda_verso`, `_roda_deixa`, `_roda_fechar`; desenho da roda em `arqueiro_suprema_roda.gd` |

Teste: `tools/testes/kits.gd ... arqueiro --rapido --so=tocaia` e `--so=voz_de_feira` (escolhe a vertente, aprende tudo no grau máximo e usa a suprema).

## 5. Perguntas para o Ulisses

1. **Nomes.** Tocaia e Voz de Feira para as vertentes; Mundéu e Pé de Parede para as supremas; Mão Quieta e Fôlego de Aboio para as maestrias. Aprova ou prefere outros? "Mundéu" (armadilha de queda) vem do tupi, como caatinga, carcará e caroá; é palavra comum do sertão, não crença.
2. **Terceira vertente.** Uma ideia que ficaria bem distinta: uma vertente do **bicho** (cão, carcará, boiada e montaria), que prepara o Mateiro e o Aboiador, cruzando as duas linhas. Vale fazer agora ou fica para quando o sistema de montaria e as folhas dos bichos existirem?
3. **Maestria da Voz de Feira.** Duração dos controles (proposta) combina com "atrapalhar o inimigo", mas não reforça as canções. Prefere mitigação ou cura?
4. **Talentos que dependem da linha.** O Nó de Vaqueiro (parte da Arapuca) e o Rojão de Viola só valem inteiros na linha "certa". Está bom assim, ou todo talento deve valer igual em qualquer linha?
5. **A roda do Pé de Parede** fica fixa no chão (a cantoria de pé de parede não anda). Prefere que ela siga o Arqueiro, como a Toada e a Cantiga de Cais?
