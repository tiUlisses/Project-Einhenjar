# Pedidos de arte dos equipamentos

## Produção atual

As seis classes vestem o figurino escolhido para a escola. Cada item da mochila tem uma ficha e um ícone. A palha e a flor são os dois modelos de topo em validação artística. [Guia das camadas](../equipamentos-camadas.md) · [Padrões para chapelaria](../chapelaria-piloto.md)

| Entrega | Referência de produção |
| --- | --- |
| Chapéu de Palha de Carnaúba | Uma pintura compartilhada pelo item `chapeu_de_palha_de_carnauba` e pelo cosmético `chapeu_palha`. A aba assenta na testa em cada vista. |
| Flor de Mandacaru | Cosmético inicial `flor`, preso na têmpora. O cabelo cobre as partes da flor que ficam do lado oposto da cabeça. |
| Quatro peças de rosto e quatro de pescoço | Manter a relação com olhos, orelhas e gola nas seis classes e nas variações de cabelo e roupa de cada uma. |
| Armas, secundárias, capas, trajes, calçados e acessórios de bolso | Produzir e revisar o ícone e a descrição de inventário. A pose de combate e seus instrumentos são desenhados junto ao personagem. |
| Demais chapéus | A ficha, o ícone, as propriedades e os desenhos de estudo ficam disponíveis para consulta. A produção de novas aparências depende da avaliação dos pilotos. |

O catálogo atual reúne 86 equipamentos. A Flor de Mandacaru pertence ao catálogo cosmético. O conjunto de ícones e o formato de exportação são descritos no [guia dos ícones](../../../tools/sprites/icones_inventario/README.md).

## Acervo dos pedidos anteriores

O documento abaixo registra a proposta original de 85 equipamentos, anterior à inclusão da navalha. As marcas **●** e **○** indicam o estágio das pinturas naquela versão. As filas P0 a P3 de armas sobrepostas, roupas, calçados e chapéus adicionais têm valor histórico. As descrições, paletas, identidades e referências de ícone continuam disponíveis para a equipe. [Prancha de vestuário do estudo](../anime-compacto/Vestuario-das-seis-escolas.webp)

<details>
<summary>Consultar a proposta anterior, as paletas e as fichas por peça</summary>

## 1. Formato em uma tela

| Peça | Arquivo | Grade |
|---|---|---|
| **Camada ancorada**: chapéu, rosto, pescoço, traje, capa, calçados, terço e polvarinho | `assets/visuais/equipamentos/<folha>.png` | 8 colunas × 1 linha de células de 64 × 64, uma por direção, na ordem L, SE, S, SO, O, NO, N, NE. O pixel (32, 48) de cada célula é o pivô e cai na âncora do corpo naquele quadro. Uma 2ª linha, opcional, traz a variante da pose de ação (golpe). |
| **Camada de folha inteira**: armas, broquel, grimório e aljava | `assets/visuais/equipamentos/<folha>.png`, ou `<folha>_<classe>.png` | A mesma grade da folha do corpo: 30 colunas × 8 linhas de células de 128 × 128, com o chão em (64, 107). Desenhe exatamente sobre o quadro do corpo. |
| **Ícone**: todas as peças | `assets/interface/itens/<id>.png` | 64 × 64, fundo transparente. |

- **Grade da folha inteira.** As linhas são as direções (L, SE, S, SO, O, NO, N, NE). As colunas são as poses: repouso 0–3, andar 4–9, guarda 10–13, ação 14–18, dano 19–21, queda 22–25 e sentar 26–29.
- **Âncoras.** Incluem cabeça, rosto, pescoço, mãos, costas e cintura, além de testa, gola, quadril e as duas solas. Cada pedido diz a sua.
  - As posições por quadro ficam em `assets/visuais/ancoras/<folha_do_corpo>.json`, geradas por `tools/sprites/ancoras.py` a partir de um PNG de marcadores. Esse PNG é pedido no guia das camadas.
  - Sem marcadores, o jogo usa um padrão automático.
- **Pré-requisito das armas.** A camada de arma só aparece se o corpo tiver a folha `<prefixo>_maos`, com as mãos em pose e sem arma. Sem essa folha, o corpo continua com a arma desenhada (`_equipado`) e a camada fica escondida. Por isso, as folhas `_maos` das cinco classes abrem a fila (P0).
- **Ordem de desenho.**
  - A ordem exata por direção está em `data/visual_equipamentos.json`.
  - Regra geral: o que está na mão direita passa para trás do corpo em SO, O, NO e N.
  - O que está na mão esquerda (arco, broquel e grimório) passa para trás em N, NE, L e SE.
  - A capa e a aljava ficam atrás do corpo em L, SE, S, SO e O, e na frente em NO, N e NE (de costas para a câmera).
  - Desenhe a peça inteira, sem recortar o pedaço que o corpo cobre.
- **Uma folha por classe.** O jogo procura primeiro `<folha>_<classe>.png` e, se não achar, `<folha>.png`. A capa usa a mesma folha nas seis classes e acompanha a gola e o quadril de cada corpo. Armas e mãos secundárias são de uma classe só e têm uma folha.
- **Escala.** Na célula de 128, o personagem tem uns 92 px da sola ao topo da cabeça; no mapa, uns 73 px. A cabeça ocupa uns 30 × 34 px da célula. Os tamanhos dos pedidos estão em pixels da célula do corpo.
- **Ícone.**
  - Mostre o item sozinho, em três quartos ou de perfil, ocupando uns 48 a 56 px dos 64.
  - Contorno escuro de 1 px, luz de cima à esquerda e sem moldura (a interface põe a moldura da raridade).
  - O ícone e a camada são a mesma peça vista de perto: mesma paleta, mesmos detalhes.
- **Estilo.** É o anime compacto das folhas do corpo, com o mesmo traço e a mesma luz (ver o [guia do elenco](../anime-compacto/README.md)).
  - Peças de uso, gastas e com remendo.
  - O metal é fosco e só brilha onde o pedido diz.
  - O Lume (azul) aparece só onde o pedido manda. Raridade alta não é sinônimo de brilho: um item épico de 1850 é bem-feito e bem cuidado, não luminoso.
- **Troca.** Trocar arte é trocar o PNG. O id e o nome da folha não mudam; eles ficam no save e no JSON.

## 2. Prioridade

| Fila | O que entra | Por quê |
|---|---|---|
| **P0** | Pré-requisitos (fora deste pedido): as folhas `_maos` das 5 classes e os marcadores de âncora.<br>Armas de nível 1: `garrucha_de_feira`, `espada_de_ferro_batido`, `cajado_de_aprendiz`, `arco_de_marmeleiro`, `bordao_de_romeiro`.<br>Chapéus de nível 1 a 5: `lenco_de_jangadeiro`, `chapeu_de_palha_de_carnauba`, `chapeu_coco_de_capanga`, `quepe_da_guarda_nacional`.<br>Os ícones desses 9 itens e da `camisa_de_algodao_cru`. | É o que o jogador veste no prólogo e o que mostra que a camada funciona. |
| **P1** | Mão secundária até o nível 5: `broquel_de_couro_cru`, `terco_de_coquinho`, `polvarinho_de_chifre`, `aljava_de_couro_cru`, `caderno_de_formulas`.<br>`diapasao_de_aprendiz`, `bentinho_de_romeiro` e `capa_de_oleado`.<br>Armas de nível 6 a 10: `garrucha_de_cano_curto`, `sabre_de_cadete`, `cajado_de_poste`, `arco_de_aroeira`, `bordao_de_pau_ferro`, `soqueira_de_couro_cru`, `bacamarte_de_festa`, `arco_de_pau_darco`, `turibulo_de_ferro`, e o `broquel_da_academia`.<br>Os ícones de todas as peças até o nível 10, inclusive as que só têm ícone (o `relogio_de_bolso_adiantado` cai do chefe da greve). | Drops e lojas do porto e dos primeiros níveis. Cobre todos os tipos de arma até o nível 10 (o montante e o rifle vêm depois). |
| **P2** | Chapéus de nível 7 a 14: `gorro_de_fundidor`, `chapeu_de_couro_de_vaqueiro`, `touca_da_santa_casa`, `chapeu_de_tropeiro`, `cartola_de_penhor`, `barrete_de_sacristao`, `feltro_de_abas_largas`.<br>Rosto e pescoço: `oculos_de_fundicao`, `lenco_contra_fuligem`, `lupa_de_afinador`, `cachimbo_de_barro`, `mascara_de_fuligem`.<br>Armas e mão secundária de nível 11 a 14: `diapasao_de_afinador`, `cajado_de_veio_azul`, `espada_de_aco_de_trilho`, `bordao_do_sineiro`, `garrucha_de_ronda`, `arco_de_mira_de_latao`, `memorias_do_gabinete`, `terco_de_contas_de_lagrima`, `aljava_de_couro_de_bode`, `polvarinho_da_guarda`.<br>Capas: `opa_de_irmandade`, `capote_de_ronda`.<br>Os ícones de nível 11 a 14. | Meio da fase 1. Inclui a maior parte dos conjuntos: desenhe as peças de cada conjunto juntas (seção 11). |
| **P3** | Nível 15 a 20: `montante_quebra_pedra`, `rifle_de_lajedo`, `sabre_de_cavalaria`, `garrucha_de_coronha_de_juca`, `cajado_de_manometro`, `arco_de_chifre_de_cabriola`, `bordao_da_procissao`, `broquel_de_bronze_de_canhao`, `capacete_de_escafandro`, `morriao_do_forte`, `chapeu_de_meia_lua`, `plastrao_de_seda`, `capote_de_faroleiro`.<br>Os lendários de regiões futuras: `monoculo_de_lume_de_coracao` e `chapeu_do_aboio_perdido`.<br>Os ícones de nível 15 a 20. | Fim da fase 1 e chefes que ainda não estão no jogo. |

Ao todo são 66 peças com camada (9 em P0, 18 em P1, 24 em P2, 15 em P3) e 85 ícones.

## 3. Paleta de referência

Os materiais se repetem entre as peças. Use estes tons como base e os da peça (no pedido) para os detalhes. As cores de cada classe estão nos pedidos `skills-<classe>.md`.

| Material | Luz | Sombra |
|---|---|---|
| Ferro batido | `#8a9099` | `#4a4f57` |
| Latão | `#c9a24a` | `#7a5d2c` (base `#b8914a`) |
| Cobre | `#d08a55` | `#b4693a` |
| Bronze de canhão (com verdete `#5f8a6e`) | `#b08850` | `#8c6a3c` |
| Prata | `#e3e5e8` | `#c9ccd1` |
| Couro de veado (encourado) | `#c69a66` | `#a7794a` |
| Couro curtido | `#6e4426` | `#3e2617` |
| Couro cru | `#c9a476` | `#b08458` |
| Madeira clara (aroeira, marmeleiro) | `#a07c52` | `#6b4a33` |
| Pau-ferro e pau-d'arco | `#6e4426` | `#4e3426` |
| Palha de carnaúba | `#e6d4a0` | `#d8c38a` |
| Feltro preto de beco | `#3a3a3f` | `#232326` |
| Pano de algodão cru | `#efe6d2` | `#c9c2b4` |
| Vermelho de irmandade | `#b23a3a` | `#9c2a2a` |
| Fuligem | `#5d5d62` | `#2b2b30` |
| Lume | `#6fd3ff` | `#4fc3f7` |
| Lume de coração (só no monóculo lendário) | `#e8f6ff` | `#6fd3ff` |

## 4. Armas

Todas as armas são de **folha inteira**: 30 × 8 células de 128 × 128, desenhadas sobre o quadro do corpo da classe (`<prefixo>_maos`). O arco fica na mão esquerda; as outras armas, na mão direita. Cada item abaixo diz só o que foge destas regras comuns.

| Colunas | Pose | O que a arma faz |
|---|---|---|
| 0–3 | Repouso | Na mão, parada, acompanhando a respiração do corpo (1 px). Armas de fogo com o cano para o chão; lâminas e bordões com a ponta para baixo ou apoiados. |
| 4–9 | Andar | Balança com o braço, sem atraso. Armas de duas mãos ficam atravessadas no corpo ou no ombro, como a folha `_maos` mostrar. |
| 10–13 | Guarda | Em posição de uso: cano na linha do alvo, lâmina à frente, bordão em diagonal, arco erguido. |
| 14–18 | Ação | O golpe ou o disparo. Contato no quadro 15 ou 16, como no corpo. O recuo e o brilho do metal entram na camada; clarão, fumaça, faísca e rastro de golpe são efeitos de técnica (pedidos `skills-<classe>.md`), não camada. |
| 19–21 | Dano | A arma estremece com a mão; não cai. |
| 22–25 | Queda | A arma solta da mão no quadro 23 e fica no chão ao lado do corpo até o fim. |
| 26–29 | Sentar | No colo, atravessada, ou apoiada no chão ao lado, conforme o tamanho. |

- **Atrás do corpo.** Nas direções SO, O, NO e N, a mão direita fica do lado longe da câmera e a arma vai para trás do corpo (com o arco, isso acontece em N, NE, L e SE). Desenhe a arma inteira mesmo assim; quem esconde é a ordem de desenho.
- **Duas mãos.** Cajado, arco, bacamarte, rifle e montante são seguros com as duas mãos. A segunda mão pega a arma onde a folha `_maos` puser a mão; o pedido diz onde a arma tem a empunhadura.
- **Tamanho.** É dado em pixels da célula do corpo (o personagem tem uns 92 px na célula). Uma arma não passa de 1,2 vez a altura do personagem, para caber na célula de 128.
- **Ícone.** É a arma sozinha, na diagonal de baixo à esquerda para cima à direita, a não ser que o pedido diga outra coisa.

### Atirador

**`garrucha_de_feira`** · Garrucha de Feira · nível 1 · comum · Atirador · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/garrucha_de_feira.png`, âncora mão direita.
- **Forma:** Pistola de um cano curto de ferro, cão de pederneira grande e coronha curva de madeira clara com arame enrolado no cabo. De frente, a boca do cano e o cão; de lado, o perfil inteiro; de costas, só a ponta da coronha sai do punho.
- **Poses:** Repouso com o cano para o chão; no andar, balança com o braço; na guarda e na ação, braço estendido e recuo curto no quadro 15 (o clarão é do efeito `tiro`); no dano, a mão abre e fecha; na queda, a garrucha fica no chão perto da mão; sentado, no colo.
- **Paleta:** ferro `#4a4f57`, madeira `#a07c52`, arame `#8a9099`.
- **Tamanho:** 16 × 7 px de perfil, pouco maior que a mão.
- **Ícone:** A garrucha de perfil, cano para a direita, com o arame no cabo bem visível.

**`garrucha_de_cano_curto`** · Garrucha de Cano Curto · nível 6 · incomum · Atirador · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/garrucha_de_cano_curto.png`, âncora mão direita.
- **Forma:** Garrucha de cano muito curto e grosso, boca larga, coronha em bico de pato e ferragens de latão. Mais compacta que a de feira: some quase toda no punho de costas.
- **Poses:** As da garrucha de feira. Na ação, o recuo é mais seco (1 px a mais).
- **Paleta:** ferro `#4a4f57`, latão `#b8914a`, madeira escura `#6b4a33`.
- **Tamanho:** 13 × 7 px de perfil.
- **Ícone:** A garrucha curta em três quartos, boca larga para o observador.

**`garrucha_de_ronda`** · Garrucha de Ronda · nível 13 · raro · Atirador · conjunto Ronda da Brigada · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/garrucha_de_ronda.png`, âncora mão direita.
- **Forma:** Cano oitavado longo de ferro azulado, coronha preta com um quadrado claro raspado onde estava o número da Brigada. Linha elegante, de arma de polícia.
- **Poses:** As da garrucha de feira. Na guarda, cano mais alto, na linha do olho.
- **Paleta:** ferro azulado `#3f4a5a`, coronha `#2a2224`, raspado `#b9b2a6`, brilho de lampião `#6fd3ff`.
- **Tamanho:** 18 × 7 px de perfil.
- **Ícone:** A garrucha de perfil sob uma luz azul de lampião, com o raspado da coronha visível.

**`garrucha_de_coronha_de_juca`** · Garrucha de Coronha de Jucá · nível 18 · épico · Atirador · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/garrucha_de_coronha_de_juca.png`, âncora mão direita.
- **Forma:** Coronha de jucá quase preta com veio avermelhado, cano com anéis de prata e mordente da pederneira de latão. Terra seca nas frestas, de quem saiu de uma botija.
- **Poses:** As da garrucha de feira. No quadro de crítico não há nada a mais: o brilho é do efeito.
- **Paleta:** jucá `#3d2a22`, veio `#6a3a2a`, prata `#c9ccd1`, latão `#b8914a`, terra `#8c6a46`.
- **Tamanho:** 18 × 8 px de perfil.
- **Ícone:** A garrucha deitada sobre um punhado de terra com uma pataca de prata ao lado.

**`bacamarte_de_festa`** · Bacamarte de Festa · nível 9 · incomum · Atirador · duas mãos · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/bacamarte_de_festa.png`, âncora mão direita.
- **Forma:** Arma longa de cano grosso que abre em boca de sino, coronha comprida e uma fita vermelha e amarela de festa de junho amarrada no cano. De frente, a boca de sino é um círculo grande; de lado, o perfil inteiro; de costas, a coronha passa por cima do ombro.
- **Poses:** Duas mãos. Repouso com o cano atravessado para baixo; andar com o bacamarte no ombro; guarda com a coronha no quadril e a boca para a frente; ação com recuo forte que joga o tronco 2 px para trás no quadro 15; queda com a arma no chão; sentado, atravessado no colo. A fita balança um quadro depois do movimento.
- **Paleta:** ferro `#5b5f66`, madeira `#7a5233`, fita `#c0392b` e `#e0b23a`.
- **Tamanho:** 34 px de comprimento (um terço da altura do personagem).
- **Ícone:** O bacamarte em diagonal, boca de sino para cima e para a direita, com a fita.

**`rifle_de_lajedo`** · Rifle de Lajedo · nível 16 · raro · Atirador · duas mãos · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/rifle_de_lajedo.png`, âncora mão direita.
- **Forma:** Rifle de pederneira de cano longo e fino, coronha de caça com bochecheira de couro, alça de mira de latão e bandoleira de couro cru. De frente, só o cano e a mira; de lado, o perfil inteiro; de costas, a coronha e a bandoleira.
- **Poses:** Duas mãos. Repouso com o rifle de cano para cima, apoiado no ombro; andar igual; guarda com a coronha no ombro e o olho na mira; ação com o tiro e o recuo no quadro 15; sentado, com o rifle apoiado no ombro e a coronha no chão.
- **Paleta:** ferro `#4a4f57`, madeira `#8a5a3a`, couro `#a7794a`, latão `#b8914a`.
- **Tamanho:** 44 px de comprimento.
- **Ícone:** O rifle na horizontal sobre uma pedra de lajedo cinza.

### Espadachim

**`espada_de_ferro_batido`** · Espada de Ferro Batido · nível 1 · comum · Espadachim · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/espada_de_ferro_batido.png`, âncora mão direita.
- **Forma:** Lâmina reta e larga de ferro fosco com marcas de martelo, guarda em cruz simples e punho de couro enrolado. De frente, a lâmina vista de fio fica fina; de lado, larga; de costas, o punho e a guarda saem da mão.
- **Poses:** Repouso com a ponta para o chão; andar com a lâmina baixa ao lado da perna; guarda com a ponta para a frente na altura do peito; ação com o talho em leque e a estocada (o rastro é do efeito `corte`); queda com a espada no chão; sentado, a espada deitada no colo.
- **Paleta:** ferro `#6d7178`, marcas `#4a4f57`, couro `#6e4426`.
- **Tamanho:** 34 px de comprimento (26 de lâmina).
- **Ícone:** A espada em diagonal, ponta para cima e à direita, com as marcas de martelo.

**`sabre_de_cadete`** · Sabre de Cadete · nível 6 · incomum · Espadachim · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/sabre_de_cadete.png`, âncora mão direita.
- **Forma:** Sabre de lâmina fina e curva, guarda-mão em concha de latão e punho com fio de latão; um número pequeno gravado no pomo.
- **Poses:** As da espada de ferro batido. Na guarda, a curva da lâmina fica para cima.
- **Paleta:** aço `#a9afb8`, latão `#b8914a`, punho `#2f2a26`.
- **Tamanho:** 34 px de comprimento.
- **Ícone:** O sabre em diagonal com a concha de latão em primeiro plano.

**`espada_de_aco_de_trilho`** · Espada de Aço de Trilho · nível 12 · raro · Espadachim · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/espada_de_aco_de_trilho.png`, âncora mão direita.
- **Forma:** Lâmina reta e grossa de aço cinza-azulado. Perto do punho, o dorso ainda mostra o perfil em I do trilho; a guarda é uma tala de junção de trilho com dois parafusos.
- **Poses:** As da espada de ferro batido.
- **Paleta:** aço `#7f8a96`, sombra `#4b5563`, parafusos `#b8914a`, punho de couro `#3e2617`.
- **Tamanho:** 36 px de comprimento.
- **Ícone:** A espada de pé, com o perfil de trilho e os parafusos da guarda bem desenhados.

**`sabre_de_cavalaria`** · Sabre de Cavalaria · nível 18 · épico · Espadachim · conjunto Guarnição do Forte Soterrado · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/sabre_de_cavalaria.png`, âncora mão direita.
- **Forma:** Sabre de lâmina larga levemente curva, guarda em cesto de bronze esverdeado, crosta branca de sal perto do punho e borla de couro. Combina com o broquel de bronze e o morrião da Guarnição.
- **Poses:** As da espada de ferro batido. A borla atrasa um quadro no andar e na ação.
- **Paleta:** aço `#9aa3ad`, bronze `#7d7a4c`, verdete `#5f8a6e`, sal `#e7e2d6`, couro `#6e4426`.
- **Tamanho:** 40 px de comprimento.
- **Ícone:** O sabre na bainha, com o cesto de bronze e grãos de sal brilhando.

**`montante_quebra_pedra`** · Montante Quebra-Pedra · nível 15 · raro · Espadachim · duas mãos · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/montante_quebra_pedra.png`, âncora mão direita.
- **Forma:** Espada enorme de duas mãos, lâmina larga de ferro escuro com a ponta rombuda (quadrada) e lascas no fio, punho comprido sem enfeite e barra simples de guarda. Pó de pedra nas lascas.
- **Poses:** Duas mãos. Repouso com o montante apoiado no ombro; andar igual; guarda com a lâmina em diagonal à frente, as duas mãos no punho; ação com golpe vertical de cima para baixo (pico no quadro 16); queda com o montante no chão; sentado, fincado no chão ao lado.
- **Paleta:** ferro `#4a4f57`, fio `#8a9099`, pó de pedra `#c9b79c`, punho `#3e2617`.
- **Tamanho:** 56 px de comprimento (60% da altura).
- **Ícone:** O montante fincado numa laje rachada.

### Mago

**`cajado_de_aprendiz`** · Cajado de Aprendiz · nível 1 · comum · Mago · duas mãos · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/cajado_de_aprendiz.png`, âncora mão direita.
- **Forma:** Bastão de pau-d'arco torneado que chega ao queixo do personagem, engaste simples de latão no alto com uma lasca de Lume de superfície (azul pálido, quase cinza) e uma etiqueta de papel amarrada com o número da Escola.
- **Poses:** Duas mãos. Repouso com o cajado de pé, apoiado no chão ao lado do pé; andar com o cajado na mão, ponta para cima; guarda com o cajado inclinado à frente; ação com o engaste apontado para o alvo no quadro 15 (a fagulha é do efeito); queda com o cajado no chão; sentado, encostado no ombro.
- **Paleta:** madeira `#8a5a3a`, latão `#b8914a`, Lume pálido `#a9c4cc`, papel `#e8dcc0`.
- **Tamanho:** 70 px de altura (chega ao queixo).
- **Ícone:** O cajado na vertical com a lasca de Lume e a etiqueta de papel.

**`diapasao_de_aprendiz`** · Vara-Diapasão de Aprendiz · nível 5 · incomum · Mago · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/diapasao_de_aprendiz.png`, âncora mão direita.
- **Forma:** Vara de ferro com um garfo de diapasão de dois dentes na ponta, um dos dentes levemente torto.
- **Poses:** Uma mão. Repouso com a vara para baixo; andar balançando; guarda com o garfo erguido à altura do rosto; ação com o garfo apontado e os dentes tremendo 1 px nos quadros 15 e 16 (o zumbido é do efeito); sentado, a vara no colo.
- **Paleta:** ferro `#6d7178`, sombra `#4a4f57`.
- **Tamanho:** 40 px de comprimento.
- **Ícone:** O diapasão de pé, com o dente torto e três riscos curtos de vibração.

**`cajado_de_poste`** · Cajado de Poste · nível 6 · incomum · Mago · duas mãos · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/cajado_de_poste.png`, âncora mão direita.
- **Forma:** Um pedaço de poste de esquina de ferro fundido, com a base de rosca embaixo e a manga de vidro do lampião no alto, com Lume azul dentro.
- **Poses:** As do cajado de aprendiz. O Lume dentro do vidro fica 1 tom mais claro nos quadros de ação.
- **Paleta:** ferro fundido `#3b3f45`, vidro `#9fb8c2`, Lume `#6fd3ff`.
- **Tamanho:** 72 px de altura.
- **Ícone:** O alto do poste com a manga de vidro acesa em azul.

**`diapasao_de_afinador`** · Vara-Diapasão de Afinador · nível 11 · raro · Mago · conjunto Aparato do Gabinete · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/diapasao_de_afinador.png`, âncora mão direita.
- **Forma:** Vara de latão polido com um garfo de diapasão grande e reto na ponta, anel de cortiça no punho e a letra "lá" gravada. Peça mais fina e mais limpa que a de aprendiz.
- **Poses:** As da vara-diapasão de aprendiz.
- **Paleta:** latão `#c9a24a`, sombra `#7a5d2c`, cortiça `#a8875f`.
- **Tamanho:** 44 px de comprimento.
- **Ícone:** O diapasão de latão com o "lá" gravado e um anel de vibração azul fraco.

**`cajado_de_veio_azul`** · Cajado de Veio Azul · nível 12 · raro · Mago · duas mãos · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/cajado_de_veio_azul.png`, âncora mão direita.
- **Forma:** Bastão de pedra cinza cortado ao longo de um veio de Lume que corre em espiral, enrolado em couro no meio, onde a mão segura.
- **Poses:** As do cajado de aprendiz. O veio fica 1 tom mais claro nos quadros de ação.
- **Paleta:** pedra `#7d7f82`, sombra `#53565a`, veio `#4fc3f7`, couro `#6e4426`.
- **Tamanho:** 74 px de altura.
- **Ícone:** O bastão de pedra em diagonal com o veio azul brilhando.

**`cajado_de_manometro`** · Cajado de Manômetro · nível 18 · épico · Mago · duas mãos · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/cajado_de_manometro.png`, âncora mão direita.
- **Forma:** Haste de cano de cobre com uma válvula de roda no meio e, no alto, um manômetro redondo de mostrador branco e ponteiro vermelho, preso por braçadeiras e tubos finos.
- **Poses:** As do cajado de aprendiz. Nos quadros de ação, o ponteiro do manômetro sobe (3 posições do quadro 14 ao 16) e volta no 18.
- **Paleta:** cobre `#b4693a`, sombra `#7a4425`, mostrador `#efeae0`, ponteiro `#c0392b`, latão `#b8914a`.
- **Tamanho:** 78 px de altura.
- **Ícone:** O manômetro de frente, ponteiro quase no vermelho, com o cano de cobre saindo para baixo.

### Arqueiro

**`arco_de_marmeleiro`** · Arco de Marmeleiro · nível 1 · comum · Arqueiro · duas mãos · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/arco_de_marmeleiro.png`, âncora mão esquerda.
- **Forma:** Arco simples de vara fina de marmeleiro, com a casca em partes, e corda de caroá clara. Fica na mão do arco (a que segura o arco na folha `_equipado` de hoje); a outra mão puxa a corda.
- **Poses:** Duas mãos. Repouso com o arco baixo, corda frouxa; andar com o arco na mão; guarda com o arco erguido e a corda meio tensa; ação com a corda puxada até o rosto nos quadros 14 e 15, solta no 16 (a flecha é projétil) e o arco vibrando no 17; queda com o arco no chão; sentado, atravessado no colo.
- **Paleta:** madeira `#b59a6a`, casca `#7b6a4e`, corda `#d8c9a3`.
- **Tamanho:** 60 px de altura com o arco envergado.
- **Ícone:** O arco na vertical, corda reta, casca de marmeleiro visível.

**`arco_de_aroeira`** · Arco de Aroeira · nível 6 · incomum · Arqueiro · duas mãos · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/arco_de_aroeira.png`, âncora mão esquerda.
- **Forma:** Arco de madeira vermelho-escura de aroeira, mais grosso que o de marmeleiro, com o punho enrolado em couro.
- **Poses:** As do arco de marmeleiro.
- **Paleta:** aroeira `#7b4a32`, sombra `#4e2c1d`, couro `#a7794a`, corda `#d8c9a3`.
- **Tamanho:** 62 px de altura.
- **Ícone:** O arco de aroeira em diagonal com o couro do punho.

**`arco_de_pau_darco`** · Arco de Pau-d'Arco · nível 10 · raro · Arqueiro · duas mãos · conjunto Encourado da Liga · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/arco_de_pau_darco.png`, âncora mão esquerda.
- **Forma:** Arco de pau-d'arco marrom-oliva com as pontas levemente recurvadas, punho de couro de veado e uma borla de couro pendurada. Combina com o chapéu, o gibão e as perneiras do encourado.
- **Poses:** As do arco de marmeleiro. A borla atrasa um quadro.
- **Paleta:** madeira `#7a5a3a`, oliva `#6b6a3e`, couro de veado `#b08458`.
- **Tamanho:** 64 px de altura.
- **Ícone:** O arco com a borla de couro e as pontas recurvadas.

**`arco_de_mira_de_latao`** · Arco de Mira de Latão · nível 14 · raro · Arqueiro · duas mãos · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/arco_de_mira_de_latao.png`, âncora mão esquerda.
- **Forma:** Arco de madeira escura com uma mira de latão parafusada acima do punho (um pino e um anel) e parafusos de latão aparentes. Mistura de sertão e Gabinete.
- **Poses:** As do arco de marmeleiro. Na guarda, o anel da mira fica na linha do olho.
- **Paleta:** madeira `#4e3426`, latão `#b8914a`, corda `#d8c9a3`.
- **Tamanho:** 64 px de altura.
- **Ícone:** O punho do arco em close com a mira de latão.

**`arco_de_chifre_de_cabriola`** · Arco de Chifre de Cabriola · nível 18 · épico · Arqueiro · duas mãos · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/arco_de_chifre_de_cabriola.png`, âncora mão esquerda.
- **Forma:** Arco curto e recurvo feito de dois chifres retorcidos cinza-escuros, com a espiral do chifre visível, unidos por um punho de madeira e tendão; corda escura.
- **Poses:** As do arco de marmeleiro. A ponta dos chifres treme 1 px na soltura.
- **Paleta:** chifre `#3a3836`, espiral `#6b6560`, tendão `#c9b48a`, corda `#4a3a2a`.
- **Tamanho:** 58 px de altura.
- **Ícone:** O arco de chifre em diagonal, com a espiral dos chifres bem marcada.

### Acólito

**`bordao_de_romeiro`** · Bordão de Romeiro · nível 1 · comum · Acólito · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/bordao_de_romeiro.png`, âncora mão direita.
- **Forma:** Cajado de madeira clara quase da altura do personagem, liso de tanto uso, com uma fita desbotada azul e branca amarrada no alto.
- **Poses:** Uma mão. Repouso com o bordão de pé, apoiado no chão; andar como bastão de caminhada (a ponta toca o chão nos quadros 5 e 8); guarda com o bordão atravessado à frente; ação com a varredura e a estocada da Bordoada (a luz votiva é do efeito); queda com o bordão no chão; sentado, encostado no ombro. A fita atrasa um quadro.
- **Paleta:** madeira `#c2a477`, sombra `#8a6e4a`, fita `#8fb3d9` e `#efeae0`.
- **Tamanho:** 80 px de altura.
- **Ícone:** O bordão na vertical com a fita desbotada balançando.

**`bordao_de_pau_ferro`** · Bordão de Pau-Ferro · nível 6 · incomum · Acólito · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/bordao_de_pau_ferro.png`, âncora mão direita.
- **Forma:** Bordão de madeira quase preta, com nós salientes e ponteira de ferro embaixo. Um cordãozinho de contas amarrado perto do alto.
- **Poses:** As do bordão de romeiro.
- **Paleta:** pau-ferro `#2f2420`, nós `#4a3a30`, ferro `#6d7178`.
- **Tamanho:** 78 px de altura.
- **Ícone:** O bordão escuro com os nós e a ponteira de ferro.

**`soqueira_de_couro_cru`** · Soqueira de Couro Cru · nível 8 · incomum · Acólito · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/soqueira_de_couro_cru.png`, âncora mão direita.
- **Forma:** Faixas de couro cru enroladas nos dois punhos, com uma placa de ferro nos nós dos dedos. Fica nas duas mãos (a camada é uma só).
- **Poses:** Uma mão (as duas fechadas). Repouso e andar com os punhos meio fechados; guarda com os punhos erguidos; ação com o soco (pico no quadro 16); sentado, mãos no joelho.
- **Paleta:** couro cru `#b08458`, sombra `#7a5638`, ferro `#5b5f66`.
- **Tamanho:** As mãos ficam 2 px mais largas.
- **Ícone:** Um punho fechado de lado, com o couro enrolado e a placa de ferro.

**`turibulo_de_ferro`** · Turíbulo de Ferro · nível 10 · raro · Acólito · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/turibulo_de_ferro.png`, âncora mão direita.
- **Forma:** Incensório de ferro em forma de globo com furos em cruz, numa corrente de dois palmos presa a uma argola. Um fiapo de fumaça cinza de 3 a 4 px sai dos furos (a nuvem grande do Turíbulo Aceso é efeito).
- **Poses:** Uma mão. Repouso com o turíbulo pendurado parado; andar com balanço curto; guarda com a corrente curta e o globo à frente; ação com o arco de balanço completo (o globo passa de um lado a outro do corpo nos quadros 14 a 17); sentado, no chão ao lado. A fumaça segue o balanço com 1 quadro de atraso.
- **Paleta:** ferro `#4a4f57`, brilho `#8a9099`, brasa `#e07b39`, fumaça `#bdbdbd`.
- **Tamanho:** Globo de 9 px; corrente de 24 px.
- **Ícone:** O turíbulo pendurado com o fiapo de fumaça e a brasa vista pelos furos.

**`bordao_do_sineiro`** · Bordão do Sineiro · nível 13 · raro · Acólito · conjunto Paramentos do Sineiro · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/bordao_do_sineiro.png`, âncora mão direita.
- **Forma:** Bordão de madeira escura com um sino pequeno de bronze amarrado no alto por tira de couro e um pedaço de corda de sino puída enrolado logo abaixo. Combina com o barrete, o terço e a opa dos Paramentos.
- **Poses:** As do bordão de romeiro. O sino balança no andar e bate no quadro de contato da ação.
- **Paleta:** madeira `#4e3426`, bronze `#a07a3c`, corda `#c2a477`.
- **Tamanho:** 80 px de altura; sino de 6 px.
- **Ícone:** O alto do bordão com o sino de bronze e a corda enrolada.

**`bordao_da_procissao`** · Bordão da Procissão das Almas · nível 18 · épico · Acólito · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/bordao_da_procissao.png`, âncora mão direita.
- **Forma:** Bordão de ferro forjado terminado numa cruz simples, com uma lanterninha de procissão pendurada num gancho logo abaixo (vidro e chama de vela). A única luz quente do Acólito.
- **Poses:** As do bordão de romeiro. A lanterna balança 1 quadro atrasada; a chama fica 1 tom mais clara na ação.
- **Paleta:** ferro `#3b3f45`, brilho `#8a9099`, vidro `#d9cfa8`, chama `#f2c46b`.
- **Tamanho:** 84 px de altura; lanterna de 7 px.
- **Ícone:** A cruz de ferro com a lanterninha acesa contra fundo escuro.

## 5. Mão secundária

Broquel, grimório e aljava são de folha inteira e seguem as regras das armas (o broquel e o grimório na mão esquerda, a aljava nas costas). Terço e polvarinho são ancorados: uma célula de 64 × 64 por direção. Broquel, grimório e terço vão com arma de uma mão. A aljava (nas costas) e o polvarinho (na cintura) não ocupam a mão: desenhe-os para funcionar também com o arco, o bacamarte e o rifle, que são seguros com as duas mãos.

### Broquel (Espadachim)

**`broquel_de_couro_cru`** · Broquel de Couro Cru · nível 3 · comum · Espadachim · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/broquel_de_couro_cru.png`, âncora mão esquerda.
- **Forma:** Rodela de couro cru com aro de ferro e quatro cravos. Vai no antebraço esquerdo: de frente, a face do broquel; de lado, o perfil fino; de costas, a alça e o avesso de madeira.
- **Poses:** Repouso e andar com o broquel baixo, junto ao corpo; guarda (R) com o broquel erguido na frente do peito; ação acompanhando o braço (na Broquelada, avança no quadro 15); queda com o broquel no chão; sentado, encostado na perna.
- **Paleta:** couro cru `#b08458`, aro `#4a4f57`, cravos `#8a9099`.
- **Tamanho:** 18 px de diâmetro.
- **Ícone:** O broquel de frente, um pouco inclinado.

**`broquel_da_academia`** · Broquel da Academia · nível 9 · incomum · Espadachim · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/broquel_da_academia.png`, âncora mão esquerda.
- **Forma:** Rodela de madeira forrada de chapa pintada de verde-escuro, com um brasão gasto em que só a coroa ainda se reconhece.
- **Poses:** As do broquel de couro cru.
- **Paleta:** verde `#2f4f3a`, chapa gasta `#6d7178`, coroa `#c9a24a`.
- **Tamanho:** 20 px de diâmetro.
- **Ícone:** O broquel de frente com a coroa descascada.

**`broquel_de_bronze_de_canhao`** · Broquel de Bronze de Canhão · nível 17 · épico · Espadachim · conjunto Guarnição do Forte Soterrado · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/broquel_de_bronze_de_canhao.png`, âncora mão esquerda.
- **Forma:** Broquel de bronze esverdeado com o anel da boca de um canhão em relevo no centro e rebites em volta. Mesmo bronze do sabre e do morrião da Guarnição.
- **Poses:** As do broquel de couro cru. Na guarda, o relevo pega a luz de cima.
- **Paleta:** bronze `#8c6a3c`, verdete `#5f8a6e`, rebites `#c9a24a`.
- **Tamanho:** 22 px de diâmetro.
- **Ícone:** O broquel de frente com o anel de canhão e manchas de verdete.

### Grimório (Mago, com a vara-diapasão)

**`caderno_de_formulas`** · Caderno de Fórmulas · nível 5 · comum · Mago · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/caderno_de_formulas.png`, âncora mão esquerda.
- **Forma:** Caderno de capa dura marrom com cantoneiras gastas, folhas soltas saindo e um lápis preso no elástico. Fechado debaixo do braço; aberto na mão esquerda na guarda e na ação.
- **Poses:** Repouso e andar com o caderno fechado debaixo do braço; guarda com o caderno aberto; ação com uma página virando (quadros 14 e 15); queda com o caderno caído aberto; sentado, aberto no colo.
- **Paleta:** capa `#6b4a33`, cantoneiras `#3e2617`, papel `#e8dcc0`, lápis `#c9a24a`.
- **Tamanho:** 14 × 18 px fechado.
- **Ícone:** O caderno fechado com as folhas soltas e o lápis.

**`memorias_do_gabinete`** · Memórias do Gabinete · nível 12 · raro · Mago · conjunto Aparato do Gabinete · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/memorias_do_gabinete.png`, âncora mão esquerda.
- **Forma:** Volume grosso encadernado em couro de bode, com um lacre vermelho com uma engrenagem na capa e três fitas marcadoras. Nas páginas abertas, as linhas brilham azul fraco.
- **Poses:** As do caderno de fórmulas. Na ação, as linhas das páginas ficam 1 tom mais claras.
- **Paleta:** couro `#5a3b26`, lacre `#a3262a`, fitas `#2f4f6f`, páginas `#e8dcc0`, brilho `#6fd3ff`.
- **Tamanho:** 16 × 20 px fechado.
- **Ícone:** O volume em pé, com o lacre da engrenagem e as fitas.

### Terço (Acólito)

**`terco_de_coquinho`** · Terço de Coquinho · nível 3 · comum · Acólito · ○

- **Camada:** ancorada, `assets/visuais/equipamentos/terco_de_coquinho.png` (8 células de 64 × 64), âncora mão esquerda.
- **Forma:** Terço de contas de coquinho marrom-claras com um crucifixo de madeira, pendurado da mão esquerda.
- **Poses:** Uma célula por direção com as contas penduradas para baixo. Segunda linha (ação): as contas balançam para o lado do golpe.
- **Paleta:** contas `#9c7a52`, sombra `#6b4a33`, linha `#d8c9a3`.
- **Tamanho:** 16 px de comprimento pendurado.
- **Ícone:** O terço enrolado em espiral com o crucifixo por cima.

**`terco_de_contas_de_lagrima`** · Terço de Contas-de-Lágrima · nível 13 · raro · Acólito · conjunto Paramentos do Sineiro · ○

- **Camada:** ancorada, `assets/visuais/equipamentos/terco_de_contas_de_lagrima.png` (8 células de 64 × 64), âncora mão esquerda.
- **Forma:** Terço de contas-de-lágrima cinza-pérola e foscas, crucifixo de latão e uma medalhinha. Combina com os Paramentos.
- **Poses:** As do terço de coquinho.
- **Paleta:** contas `#c9c6bd`, sombra `#8f8b80`, latão `#b8914a`.
- **Tamanho:** 18 px de comprimento pendurado.
- **Ícone:** As contas-de-lágrima numa mão aberta.

### Aljava (Arqueiro)

**`aljava_de_couro_cru`** · Aljava de Couro Cru · nível 4 · comum · Arqueiro · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/aljava_de_couro_cru.png`, âncora costas.
- **Forma:** Tubo de couro cru com alça de corda atravessada no peito e penas pardas das flechas saindo pela boca. De frente, só a alça e as penas sobre o ombro direito; de lado, o tubo inclinado nas costas; de costas, a aljava inteira.
- **Poses:** Acompanha as costas em todas as poses; as penas tremem no andar. Na ação, a mão vai à aljava só quando a folha do corpo já faz o gesto.
- **Paleta:** couro cru `#b08458`, corda `#d8c9a3`, penas `#7b6a4e`.
- **Tamanho:** 26 px de comprimento.
- **Ícone:** A aljava em pé com as penas.

**`aljava_de_couro_de_bode`** · Aljava de Couro de Bode · nível 14 · raro · Arqueiro · ○

- **Camada:** folha inteira, `assets/visuais/equipamentos/aljava_de_couro_de_bode.png`, âncora costas.
- **Forma:** Aljava de couro escuro de bode com pelo nas bordas, tampa de couro presa por tira e dois feixes de flechas.
- **Poses:** As da aljava de couro cru.
- **Paleta:** couro `#4e3426`, pelo `#8a7660`, penas `#6b6560`.
- **Tamanho:** 28 px de comprimento.
- **Ícone:** A aljava com a tampa meio aberta e os dois feixes.

### Polvarinho (Atirador)

**`polvarinho_de_chifre`** · Polvarinho de Chifre · nível 3 · comum · Atirador · ○

- **Camada:** ancorada, `assets/visuais/equipamentos/polvarinho_de_chifre.png` (8 células de 64 × 64), âncora cintura.
- **Forma:** Chifre de boi curvo e claro, raspado até ficar fino, com bico de latão e cordão, pendurado no lado direito do cinto.
- **Poses:** Uma célula por direção; some atrás do corpo nas vistas de costas (z de `data/visual_equipamentos.json`). Segunda linha (ação): o chifre balança 2 px.
- **Paleta:** chifre `#e3d3b0`, ponta `#6b5a44`, latão `#b8914a`.
- **Tamanho:** 12 px de comprimento.
- **Ícone:** O chifre curvo com o bico de latão.

**`polvarinho_da_guarda`** · Polvarinho da Guarda · nível 14 · raro · Atirador · ○

- **Camada:** ancorada, `assets/visuais/equipamentos/polvarinho_da_guarda.png` (8 células de 64 × 64), âncora cintura.
- **Forma:** Polvarinho de latão em forma de pera achatada, com bico medidor de mola e um brasão gravado.
- **Poses:** As do polvarinho de chifre.
- **Paleta:** latão `#c9a24a`, sombra `#7a5d2c`.
- **Tamanho:** 10 px de altura.
- **Ícone:** O polvarinho de latão de frente, com o brasão.

## 6. Chapéus

Todos ancorados na cabeça (o escafandro, no rosto). Uma célula por direção; a segunda linha (ação) só onde o pedido diz. Chapéu vai por cima do cabelo: desenhe a copa inteira, sem buraco para o cabelo, e deixe a franja do corpo aparecer por baixo da aba quando couber.

**`lenco_de_jangadeiro`** · Lenço de Jangadeiro · nível 1 · comum · todas as classes · ●

- **Camada vestível produzida:** ancorada, `assets/visuais/equipamentos/lenco_de_jangadeiro.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Lenço de algodão vermelho desbotado de sal amarrado na cabeça, nó atrás e pontas caindo na nuca. Justo à cabeça: de frente cobre a testa; de lado aparece o nó; de costas, o nó e as pontas.
- **Poses:** Segunda linha (ação): as pontas voam para trás.
- **Paleta:** lenço `#c46a5a`, sombra `#8f3f35`, sal `#efe3d3`.
- **Tamanho:** 32 px de largura (a cabeça inteira).
- **Ícone:** O lenço dobrado com o nó.

**`chapeu_de_palha_de_carnauba`** · Chapéu de Palha de Carnaúba · nível 2 · comum · todas as classes · conjunto Promessa de Romeiro · ●

- **Camada vestível produzida:** ancorada, `assets/visuais/equipamentos/chapeu_de_palha_de_carnauba.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Chapéu de palha de carnaúba trançada, aba larga e copa baixa e redonda, fita de pano escuro. A aba faz sombra nos olhos. De costas, a aba esconde a nuca.
- **Poses:** Uma linha basta.
- **Paleta:** palha `#d8c38a`, trança `#b59a5e`, fita `#3e2617`.
- **Tamanho:** 48 px de largura de aba; copa de 10 px acima do crânio.
- **Ícone:** O chapéu visto de cima e de lado, com a trança da palha.

**`chapeu_coco_de_capanga`** · Chapéu-Coco de Capanga · nível 3 · comum · todas as classes · ●

- **Camada vestível produzida:** ancorada, `assets/visuais/equipamentos/chapeu_coco_de_capanga.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Chapéu-coco preto de copa redonda e dura, aba curta enrolada nos lados e fita preta.
- **Poses:** Uma linha basta.
- **Paleta:** feltro `#232326`, brilho `#4a4a52`, fita `#121214`.
- **Tamanho:** 34 px de largura; copa de 12 px.
- **Ícone:** O chapéu-coco de lado com o brilho na copa.

**`quepe_da_guarda_nacional`** · Quepe da Guarda Nacional · nível 5 · incomum · todas as classes · ●

- **Camada vestível produzida:** ancorada, `assets/visuais/equipamentos/quepe_da_guarda_nacional.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Quepe de pano azul com pala de couro preto engraxada e cinta escura, inclinado para trás.
- **Poses:** Uma linha basta.
- **Paleta:** pano `#2f4a7a`, sombra `#1e3052`, pala `#151515`.
- **Tamanho:** 32 px de largura; 10 px de copa.
- **Ícone:** O quepe em três quartos com o brilho da pala.

**`gorro_de_fundidor`** · Gorro de Fundidor · nível 7 · incomum · todas as classes · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/gorro_de_fundidor.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Gorro de lã grossa cinza-escuro com a borda dobrada, úmido (brilho escuro), com pontinhos queimados de fagulha.
- **Poses:** Uma linha basta.
- **Paleta:** lã `#4a4a4f`, sombra `#2b2b30`, queimado `#8a4a2a`.
- **Tamanho:** 32 px de largura.
- **Ícone:** O gorro dobrado com as marcas de fagulha.

**`chapeu_de_couro_de_vaqueiro`** · Chapéu de Couro de Vaqueiro · nível 8 · incomum · todas as classes · conjunto Encourado da Liga · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/chapeu_de_couro_de_vaqueiro.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Chapéu de couro de veado de copa baixa, aba virada para cima na frente, costuras aparentes, enfeites de couro recortado e barbicacho sob o queixo.
- **Poses:** Uma linha basta. O barbicacho fica atrás do queixo nas vistas de frente.
- **Paleta:** couro `#a7794a`, sombra `#6e4426`, costura `#e3d3b0`.
- **Tamanho:** 44 px de largura.
- **Ícone:** O chapéu de couro de frente com a aba virada.

**`touca_da_santa_casa`** · Touca da Santa Casa · nível 9 · incomum · todas as classes · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/touca_da_santa_casa.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Touca branca engomada com duas abas dobradas que saem para os lados como asinhas, presa por uma tira de pano.
- **Poses:** Uma linha basta.
- **Paleta:** branco `#efeae0`, sombra `#c9c2b4`, tira `#9fb3c8`.
- **Tamanho:** 38 px de largura.
- **Ícone:** A touca de frente, com as abas engomadas.

**`chapeu_de_tropeiro`** · Chapéu de Tropeiro · nível 10 · incomum · todas as classes · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/chapeu_de_tropeiro.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Chapéu de feltro marrom de abas largas e moles, um pouco caídas, com barbicacho de couro.
- **Poses:** Segunda linha (ação): a aba levanta na frente.
- **Paleta:** feltro `#6b4a33`, sombra `#4e3426`, barbicacho `#3e2617`.
- **Tamanho:** 50 px de largura.
- **Ícone:** O chapéu de abas moles com o barbicacho pendurado.

**`cartola_de_penhor`** · Cartola de Penhor · nível 11 · raro · todas as classes · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/cartola_de_penhor.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Cartola alta preta, um pouco amassada na copa, com uma etiqueta de papel de penhor (um número) presa na fita.
- **Poses:** Uma linha basta.
- **Paleta:** feltro `#232326`, amassado `#3a3a40`, etiqueta `#e8dcc0`.
- **Tamanho:** 30 px de largura; 26 px de copa acima do crânio.
- **Ícone:** A cartola com a etiqueta do penhor em destaque.

**`barrete_de_sacristao`** · Barrete de Sacristão · nível 12 · raro · todas as classes · conjunto Paramentos do Sineiro · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/barrete_de_sacristao.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Barrete preto de quatro cantos, com as cristas em cima e uma borla pequena no topo.
- **Poses:** Uma linha basta.
- **Paleta:** preto `#1f1d22`, borla `#3a3540`.
- **Tamanho:** 30 px de largura; 12 px de altura.
- **Ícone:** O barrete em três quartos com a borla.

**`feltro_de_abas_largas`** · Feltro de Abas Largas · nível 14 · raro · todas as classes · conjunto Ronda da Brigada · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/feltro_de_abas_largas.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Feltro cinza de copa com vinco e aba larga caída na frente, que esconde os olhos. O chapéu do beco noir. Combina com o capote e as botinas da Ronda.
- **Poses:** Segunda linha (ação): a aba levanta 2 px e mostra os olhos.
- **Paleta:** feltro `#5d5d62`, sombra `#3a3a3f`, fita `#232326`.
- **Tamanho:** 46 px de largura.
- **Ícone:** O chapéu de lado com a sombra funda debaixo da aba.

**`capacete_de_escafandro`** · Capacete de Escafandro · nível 16 · épico · todas as classes · ocupa chapéu e rosto · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/capacete_de_escafandro.png` (8 células de 64 × 64), âncora rosto.
- **Forma:** Capacete redondo de cobre de mergulhador, janela de vidro redonda com grade na frente, janelinhas dos lados, parafusos de latão e gola apoiada nos ombros. Cobre a cabeça inteira (tapa o rosto). A âncora é o rosto, para a peça inteira caber na célula: o pivô fica na altura da janela.
- **Poses:** Uma linha basta. O vidro tem um reflexo fixo e embaçado.
- **Paleta:** cobre `#b4693a`, sombra `#7a4425`, latão `#c9a24a`, vidro `#9fb8c2`.
- **Tamanho:** 42 px de largura; de 26 px acima do pivô até 14 abaixo.
- **Ícone:** O capacete de frente, janela embaçada.

**`morriao_do_forte`** · Morrião do Forte · nível 16 · épico · Espadachim, Acólito · peso couraça · conjunto Guarnição do Forte Soterrado · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/morriao_do_forte.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Morrião de ferro com crista alta em arco e abas viradas em bico na frente e atrás, ferrugem leve e areia na forração. Mesmo conjunto do sabre e do broquel da Guarnição.
- **Poses:** Uma linha basta.
- **Paleta:** ferro `#5b5f66`, ferrugem `#8a4a2a`, areia `#d8c38a`.
- **Tamanho:** 44 px de largura; crista de 14 px acima do crânio.
- **Ícone:** O morrião de lado com a crista.

**`chapeu_de_meia_lua`** · Chapéu de Meia-Lua · nível 17 · épico · todas as classes · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/chapeu_de_meia_lua.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Chapéu de couro de cangaceiro com a aba da frente quebrada em meia-lua e as laterais levantadas, estrelas de latão costuradas, um espelhinho redondo na testa e barbicacho.
- **Poses:** Uma linha basta. O espelhinho tem um ponto de brilho.
- **Paleta:** couro `#7a4a2a`, sombra `#4e2c1d`, latão `#c9a24a`, espelho `#dfe8ee`.
- **Tamanho:** 48 px de largura.
- **Ícone:** O chapéu de frente com as estrelas e o espelhinho.

**`chapeu_do_aboio_perdido`** · Chapéu do Aboio Perdido · nível 20 · lendário · todas as classes · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/chapeu_do_aboio_perdido.png` (8 células de 64 × 64), âncora cabeça.
- **Forma:** Chapéu de couro de vaqueiro velho e escurecido, bordas gastas, com duas pontas de chifre douradas presas na fita e um brilho pálido de luar nas bordas.
- **Poses:** Uma linha basta. O brilho de luar é pintado, não animado.
- **Paleta:** couro `#4e3426`, gasto `#7a5638`, ouro `#d4af37`, luar `#c9dbe8`.
- **Tamanho:** 46 px de largura.
- **Ícone:** O chapéu sobre um mourão de cerca, à noite, com as pontas de ouro.

## 7. Rosto

**`oculos_de_fundicao`** · Óculos de Fundição · nível 7 · incomum · todas as classes · conjunto Turno da Fundição · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/oculos_de_fundicao.png` (8 células de 64 × 64), âncora rosto.
- **Forma:** Óculos de couro com duas lentes redondas de vidro fumê verde-escuro, aro de latão e tira atrás da cabeça. Combina com o avental e os tamancos da fundição.
- **Poses:** Uma linha basta. De costas aparece só a tira.
- **Paleta:** couro `#5a3b26`, lente `#2f4a3a`, reflexo `#7fae8f`, latão `#b8914a`.
- **Tamanho:** 30 px de largura.
- **Ícone:** Os óculos de frente com reflexo nas lentes.

**`lupa_de_afinador`** · Lupa de Afinador · nível 11 · raro · todas as classes · conjunto Aparato do Gabinete · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/lupa_de_afinador.png` (8 células de 64 × 64), âncora rosto.
- **Forma:** Lupa de relojoeiro presa num aro de latão sobre o olho direito, com três lentes articuladas dobradas de lado e corrente fina até a gola.
- **Poses:** Uma linha basta. Some nas vistas de costas.
- **Paleta:** latão `#c9a24a`, lente `#cfe3ea`, corrente `#8a9099`.
- **Tamanho:** 12 px.
- **Ícone:** A lupa com as três lentes abertas em leque.

**`mascara_de_fuligem`** · Máscara de Fuligem · nível 13 · raro · todas as classes · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/mascara_de_fuligem.png` (8 células de 64 × 64), âncora rosto.
- **Forma:** Máscara de couro sobre o nariz e a boca, com um filtro redondo de lata na frente e tiras atrás da cabeça.
- **Poses:** Uma linha basta.
- **Paleta:** couro `#4e3426`, lata `#8a9099`, fuligem `#2b2b30`.
- **Tamanho:** 22 px de largura.
- **Ícone:** A máscara de frente com o filtro redondo.

**`monoculo_de_lume_de_coracao`** · Monóculo de Lume de Coração · nível 18 · lendário · todas as classes · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/monoculo_de_lume_de_coracao.png` (8 células de 64 × 64), âncora rosto.
- **Forma:** Monóculo de aro de prata com lente de Lume de coração, quase branca e levemente azulada, o único brilho forte do rosto; corrente fina até a gola.
- **Poses:** Uma linha basta. Some nas vistas de costas.
- **Paleta:** prata `#c9ccd1`, Lume de coração `#e8f6ff`, halo `#9fe3ff`.
- **Tamanho:** 10 px.
- **Ícone:** O monóculo com a lente acesa e veios finos de luz.

## 8. Pescoço

**`bentinho_de_romeiro`** · Bentinho de Romeiro · nível 3 · comum · todas as classes · conjunto Promessa de Romeiro · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/bentinho_de_romeiro.png` (8 células de 64 × 64), âncora pescoço.
- **Forma:** Cordão marrom com dois quadradinhos de pano bordados com uma cruz: um no peito (visto de frente) e outro nas costas (visto de costas).
- **Poses:** Uma linha basta.
- **Paleta:** cordão `#6b4a33`, pano `#9c2a2a` e `#efeae0`.
- **Tamanho:** Quadradinhos de 5 px.
- **Ícone:** Os dois bentinhos unidos pelo cordão.

**`lenco_contra_fuligem`** · Lenço contra Fuligem · nível 8 · incomum · todas as classes · conjunto Turno da Fundição · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/lenco_contra_fuligem.png` (8 células de 64 × 64), âncora pescoço.
- **Forma:** Lenço de algodão cinza-azulado amarrado no pescoço, puxado até o queixo, úmido. Combina com os óculos e o avental da fundição.
- **Poses:** Segunda linha (ação): as pontas do nó voam.
- **Paleta:** lenço `#7f8fa0`, sombra `#56606d`.
- **Tamanho:** 26 px de largura.
- **Ícone:** O lenço dobrado em triângulo com gotas de chuva.

**`cachimbo_de_barro`** · Cachimbo de Barro · nível 12 · raro · todas as classes · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/cachimbo_de_barro.png` (8 células de 64 × 64), âncora pescoço.
- **Forma:** Cachimbo de barro de cabo longo no canto da boca, uns 8 px acima do pivô do pescoço, com um fiapo de fumaça.
- **Poses:** Uma linha basta. Some nas vistas de costas.
- **Paleta:** barro `#a0603a`, cabo `#7a4a2a`, fumaça `#bdbdbd`.
- **Tamanho:** 14 px de comprimento.
- **Ícone:** O cachimbo de lado com a fumaça subindo.

**`plastrao_de_seda`** · Plastrão de Seda · nível 16 · raro · todas as classes · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/plastrao_de_seda.png` (8 células de 64 × 64), âncora pescoço.
- **Forma:** Gravata plastrão de seda cinza, volumosa no peito, com alfinete de pérola falsa.
- **Poses:** Uma linha basta.
- **Paleta:** seda `#8c8c94`, sombra `#5d5d62`, pérola `#efeae0`.
- **Tamanho:** 16 px de largura.
- **Ícone:** O plastrão dobrado com o alfinete.

## 9. Capas

Cada capa usa oito vistas ancoradas na gola. O eixo do quadril orienta a inclinação e a altura dos pés limita a barra quando o personagem senta. A capa fica atrás do corpo em L, SE, S, SO e O, e na frente em NO, N e NE.

**`capa_de_oleado`** · Capa de Oleado · nível 4 · comum · todas as classes · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/capa_de_oleado.png`, oito vistas com pivô na gola.
- **Forma:** Capa curta de lona oleada verde-escura até a cintura, com capuz caído nas costas e brilho de oleado.
- **Poses:** Andar com a barra balançando um quadro atrasada; guarda e ação com a capa abrindo no movimento do braço; dano com o tranco; queda com a capa espalhada no chão; sentado, a capa dobrada atrás.
- **Paleta:** lona `#3f5a46`, brilho `#6f8f74`, sombra `#263a2c`.
- **Tamanho:** Da gola à cintura (uns 30 px).
- **Ícone:** A capa dobrada com o capuz por cima.

**`opa_de_irmandade`** · Opa de Irmandade · nível 13 · raro · todas as classes · conjunto Paramentos do Sineiro · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/opa_de_irmandade.png`, oito vistas com pivô na gola.
- **Forma:** Opa de cetim vermelho, curta e sem mangas, aberta na frente, com gola e borda de galão dourado e um sino bordado nas costas. Combina com o bordão, o barrete e o terço do Sineiro.
- **Poses:** As da capa de oleado. O cetim tem brilho mais vivo nas dobras.
- **Paleta:** cetim `#9c2a2a`, sombra `#6a1c1c`, galão `#c9a24a`.
- **Tamanho:** Da gola à cintura (uns 30 px).
- **Ícone:** A opa aberta mostrando o sino bordado.

**`capote_de_ronda`** · Capote de Ronda · nível 14 · raro · todas as classes · conjunto Ronda da Brigada · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/capote_de_ronda.png`, oito vistas com pivô na gola.
- **Forma:** Capote longo de lã escura até a canela, gola alta levantada, abotoado no peito, molhado de chuva. Combina com o feltro e as botinas da Ronda.
- **Poses:** As da capa de oleado. A barra bate na perna no andar (quadros 5 e 8); na queda, cobre o corpo.
- **Paleta:** lã `#2b2d33`, sombra `#18191d`, botões `#8a9099`, chuva `#9fb8c2`.
- **Tamanho:** Da gola à canela (uns 62 px).
- **Ícone:** O capote pendurado num cabide de parede.

**`capote_de_faroleiro`** · Capote de Faroleiro · nível 17 · épico · todas as classes · ●

- **Camada:** ancorada, `assets/visuais/equipamentos/capote_de_faroleiro.png`, oito vistas com pivô na gola.
- **Forma:** Capote preto pesado com capuz, puído nas bordas, com gotas de água e sal na lã.
- **Poses:** As da capa de oleado. As gotas ficam no lugar (são pintura).
- **Paleta:** lã `#1f1f24`, puído `#3a3a40`, sal `#e7e2d6`.
- **Tamanho:** Da gola ao joelho (uns 50 px).
- **Ícone:** O capote dobrado na soleira de uma porta, com gotas.

## 10. Trajes, calçados e acessórios

Os oito trajes sobrepõem a roupa da classe e assentam na gola. Os cinco pares de calçados seguem os apoios esquerdo e direito de cada animação. Cada peça também tem ícone na mochila. Os seis acessórios de bolso usam a imagem da ficha.

| Id | Nome | Nível | Raridade | Classes | Ícone | Paleta |
|---|---|---:|---|---|---|---|
| `camisa_de_algodao_cru` | Camisa de Algodão Cru | 1 | comum | todas as classes | Camisa de algodão cru dobrada, com botões de osso. | `#e8dcc0`, `#c9b79c` |
| `avental_de_fundidor` | Avental de Fundidor (Turno da Fundição) | 8 | incomum | Espadachim, Arqueiro, Atirador, Acólito | Avental de sola grossa pendurado, com respingos de ferro brilhando. | `#6e4426`, `#3e2617`, respingo `#e07b39` |
| `gibao_de_couro_de_vaqueiro` | Gibão de Couro de Vaqueiro (Encourado da Liga) | 9 | raro | Espadachim, Arqueiro, Atirador, Acólito | Gibão de couro de veado aberto, com as costuras e os recortes do encourado. | `#a7794a`, `#6e4426`, `#e3d3b0` |
| `peitoral_de_chapa_de_caldeira` | Peitoral de Chapa de Caldeira | 12 | raro | Espadachim, Acólito | Peitoral de duas chapas rebitadas com correias, marcas de martelo. | `#5b5f66`, `#8a9099`, correia `#3e2617` |
| `casaca_de_ensaio` | Casaca de Ensaio (Aparato do Gabinete) | 12 | raro | todas as classes | Casaca de lã com as mangas chamuscadas e giz no bolso. | `#3f3a4a`, chamuscado `#2b2b30`, giz `#efeae0` |
| `gibao_bordado_de_cangaceiro` | Gibão Bordado de Cangaceiro | 17 | épico | Espadachim, Arqueiro, Atirador, Acólito | Gibão de couro bordado de linha de cor, com estrelas e o signo-de-salomão nas costas. | `#7a4a2a`, linhas `#c0392b` `#e0b23a` `#2f6f8f` |
| `sobrecasaca_de_fio_de_lume` | Sobrecasaca de Fio de Lume | 18 | épico | todas as classes | Sobrecasaca escura dobrada, com um fio azul de Lume brilhando na trama. | `#2b2d3a`, fio `#6fd3ff` |
| `couraca_de_cavalaria` | Couraça de Cavalaria (Guarnição do Forte Soterrado) | 19 | épico | Espadachim, Acólito | Couraça de peito de ferro polido, com um amassado fundo no lado do coração. | `#9aa3ad`, `#5b5f66`, couro `#6e4426` |
| `alpercatas_de_romeiro` | Alpercatas de Romeiro (Promessa de Romeiro) | 4 | comum | todas as classes | Par de alpercatas de couro cru com tira de rabicho, sola gasta. | `#b08458`, `#7a5638` |
| `tamancos_de_fundicao` | Tamancos de Fundição (Turno da Fundição) | 7 | incomum | todas as classes | Par de tamancos de sola de pau com couro pregado, chamuscados. | madeira `#8a5a3a`, couro `#4e3426` |
| `perneiras_de_couro` | Perneiras de Couro (Encourado da Liga) | 11 | raro | Espadachim, Arqueiro, Atirador, Acólito | Perneiras de couro cru com as tiras de amarrar. | `#a7794a`, `#6e4426` |
| `botinas_de_ronda` | Botinas de Ronda (Ronda da Brigada) | 15 | raro | todas as classes | Par de botinas de couro escuro, sola de borracha do Pará, molhadas. | `#2f2a26`, borracha `#4a4040`, brilho `#9fb8c2` |
| `botas_de_cano_alto_do_forte` | Botas de Cano Alto do Forte (Guarnição do Forte Soterrado) | 18 | épico | Espadachim, Acólito | Botas de montaria com grevas de ferro e fivelas, areia na sola. | `#3e2617`, ferro `#5b5f66`, areia `#d8c38a` |
| `cordao_de_sao_francisco` | Cordão de São Francisco (Promessa de Romeiro) | 5 | comum | todas as classes | Cordão branco com três nós, enrolado. | `#efeae0`, `#c9c2b4` |
| `relogio_de_bolso_adiantado` | Relógio de Bolso Adiantado | 5 | lendário | todas as classes | Relógio de bolso de prata aberto, ponteiros adiantados para perto da meia-noite, corrente solta. | prata `#c9ccd1`, mostrador `#efeae0`, ponteiros `#232326` |
| `medalha_de_sao_bento` | Medalha de São Bento | 8 | incomum | todas as classes | Medalha de cobre com a cruz e as letras gastas, numa fita. | cobre `#b4693a`, fita `#2f2a26` |
| `moeda_de_botija` | Moeda de Botija | 10 | incomum | todas as classes | Moeda de prata antiga, gasta, com terra grudada na borda. | prata `#c9ccd1`, terra `#8c6a46` |
| `medalha_da_guarda_nacional` | Medalha da Guarda Nacional | 15 | raro | todas as classes | Medalha de campanha com fita verde e amarela. | metal `#c9a24a`, fita `#2f7a3a` e `#e0b23a` |
| `anel_de_pedra_de_lume` | Anel de Pedra de Lume | 17 | épico | todas as classes | Anel de ferro com uma pedra azul de Lume do tamanho de um feijão, brilho pulsando. | ferro `#4a4f57`, Lume `#4fc3f7` |

## 11. Conjuntos

As peças de um conjunto dividem paleta e um detalhe que se reconhece de longe. Os bônus estão em `data/catalogo/conjuntos.json`.

| Conjunto | Peças | Detalhe comum |
|---|---|---|
| Promessa de Romeiro | `chapeu_de_palha_de_carnauba`, `bentinho_de_romeiro`, `alpercatas_de_romeiro`, `cordao_de_sao_francisco` | Palha, pano bento e couro cru gastos de estrada; fita escura. |
| Turno da Fundição | `oculos_de_fundicao`, `lenco_contra_fuligem`, `avental_de_fundidor`, `tamancos_de_fundicao` | Couro chamuscado, vidro fumê e respingos de ferro em brasa `#e07b39`. |
| Encourado da Liga | `arco_de_pau_darco`, `chapeu_de_couro_de_vaqueiro`, `gibao_de_couro_de_vaqueiro`, `perneiras_de_couro` | Couro de veado `#a7794a` com costura clara `#e3d3b0` e recortes do encourado. |
| Ronda da Brigada | `garrucha_de_ronda`, `feltro_de_abas_largas`, `capote_de_ronda`, `botinas_de_ronda` | Cinza de beco, lã molhada e um reflexo azul de lampião `#6fd3ff`. |
| Aparato do Gabinete | `diapasao_de_afinador`, `memorias_do_gabinete`, `lupa_de_afinador`, `casaca_de_ensaio` | Latão polido `#c9a24a`, lacre vermelho e linhas de Lume azul. |
| Paramentos do Sineiro | `bordao_do_sineiro`, `barrete_de_sacristao`, `terco_de_contas_de_lagrima`, `opa_de_irmandade` | Vermelho de irmandade `#9c2a2a`, bronze de sino e preto de sacristia. |
| Guarnição do Forte Soterrado | `sabre_de_cavalaria`, `broquel_de_bronze_de_canhao`, `morriao_do_forte`, `couraca_de_cavalaria`, `botas_de_cano_alto_do_forte` | Bronze e ferro com verdete `#5f8a6e`, sal e areia da duna. |

## 12. Fora deste pedido

- As folhas do corpo `_maos` e os marcadores de âncora estão descritos no [guia das camadas](../equipamentos-camadas.md); aqui são só pré-requisito.
- Clarões de tiro, rastros de golpe, fagulhas e auras são efeitos de técnica (pedidos `skills-<classe>.md`), não camada do item.
- Cosméticos (Vinténs de Prata) usam o mesmo formato de camada, mas não têm status e não entram neste catálogo.

</details>
