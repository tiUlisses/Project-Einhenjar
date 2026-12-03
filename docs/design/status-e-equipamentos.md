# Status, inventário, equipamentos e vertentes

> **Proposta v0.1 (2026-12-02).** Pedido do Ulisses: estruturar inventário e status, equipamentos com atributos próprios, uma estrutura matemática para ataque, defesa, vida, regeneração e resistências com base em MMOs de mercado (WoW), nível máximo 99, atributo máximo 99, classificações estilo WoW vindas dos equipamentos, conjuntos com combos, teto de história em 20 nesta fase, supremas no nível 20 e tipos de árvore por classe.
> Os números estão em `data/status.json`, `data/progressao.json` e `data/catalogo/`. Tudo aqui é ponto de partida para balancear: muda-se o número, não o código.
> Decisões registradas em [decisoes.md](../decisoes.md) (2026-12-02). Perguntas em [pendencias.md](../pendencias.md).

## 1. Resumo

| Sistema | Como funciona | Inspiração |
|---|---|---|
| Nível | Máximo 99. A fase 1 da história leva até o **20** (a XP para ali). | RO (99), WoW (teto por expansão) |
| Atributos | FOR, AGI, VIT, INT, DES, SOR até **99** cada; 1.244 pontos do 2 ao 99, custo crescente. Dá para levar dois atributos ao 99. | RO |
| Classificações | Crítico, Celeridade, Maestria, Versatilidade, Vampirismo, Passo e Tenacidade vêm só dos itens, em pontos que viram % pelo nível, com retorno decrescente. | WoW |
| Defesa | VIT (todo dano) + armadura (golpe físico) ou resistência (Lume) contra o nível de quem bate + versatilidade + mitigação. Teto total de 85%. | WoW (armadura), RO (VIT) |
| Regeneração | Vida a cada 5 s pela vida máxima e VIT; 5× fora de luta; 2× sentado (X). | RO |
| Resistências | Cada estado tem uma categoria (controle, movimento, sentidos, contínuo) ligada a um atributo; SOR e Tenacidade somam; corta a duração. | RO (VIT contra atordoamento), WoW (tenacidade) |
| Equipamento | 10 lugares no corpo, 5 raridades, opções aleatórias, refino até +15, cordéis engastados, conjuntos com bônus de 2 e 4 peças e combos. | RO (refino, cartas), WoW (conjuntos), Lost Ark (opções) |
| Vertentes | Cada classe tem 2 ou 3 tipos de árvore (ex.: o Acólito da Penitência, de dano físico, ou do Esconjuro, de dano de fé) com talentos, uma maestria e as supremas do nível 20. Ver [vertentes/](vertentes/README.md). | WoW (especializações e talentos), Lost Ark (despertar) |
| Visual | A classe conserva seu figurino em oito direções. Adornos de topo, rosto e pescoço acompanham o corpo. A guarda e as habilidades usam o instrumento desenhado para o ofício. | RO |

## 2. Níveis e atributos

- `data/progressao.json`: `nivel_maximo` 99, `teto_da_fase` {fase 1, nível 20}, `teto_atributo` 99.
- XP do nível N ao N+1: 50·N² + 50·N (133 mil até o 20; 16,2 milhões até o 99).
- Pontos de atributo ao chegar no nível N: 3 + ⌊N/5⌋ (91 até o 20; 1.244 até o 99). Subir de X para X+1 custa 2 + ⌊(X−1)/10⌋ (628 pontos de 1 a 99).
- O F9 (nível de teste) e os testes passam por cima do teto da fase (`Personagem.liberar_teto`).

## 3. Fórmulas (scripts/sistemas/status.gd)

Todas as constantes estão em `data/status.json`. Itens e talentos chegam como um dicionário de bônus (`Inventario.bonus()` + `Personagem.bonus_talentos()`), com as chaves de `data/catalogo/regras.json` → `chaves`.

### 3.1 Poder e dano

- Corpo a corpo: FOR + (FOR/10)² + DES/5 + SOR/5 + nível + **Ataque**.
- À distância: DES + (DES/10)² + FOR/5 + SOR/5 + nível + **Ataque**.
- Lume e fé: INT + (INT/7)² + nível + **Ataque de Lume**.
- Multiplicador do dano da habilidade = (1 + poder/100) × (1 + versatilidade) × (1 + dano%) × (1 + dano físico% ou de Lume%) × (1 + maestria, quando a maestria é de dano).
- Crítico = crítico da arma básica da classe + SOR × 0,3% + passivas + itens (classificação Crítico e "chance de crítico"). Dano crítico = o da arma + SOR × 0,5% + itens. Teto de 100%.

### 3.2 Vida, defesa e cura

- Vida = (vida base da classe + vida por nível × (nível − 1) + vida dos itens) × (1 + VIT/100) × (1 + vida% dos itens).
- Defesa da VIT (curva): max·x / (x + max/inclinação), com max 35% e 0,5% por ponto perto do zero (4% com VIT 9, 15% com VIT 50, 20% com VIT 99).
- **Armadura** (golpe físico) e **Resistência** (Lume): pontos / (pontos + 100 + 30 × nível do atacante), teto de 75%. Um conjunto do nível certo segura uns 10% (leve), 12% (couro) e 15% (couraça), mais uns 4% do broquel, em qualquer nível: o item velho perde valor como no WoW.
- Resguardo (INT): corta o dano de Lume (curva, teto 25%).
- Dano recebido = dano × (1 − defesa) × (1 − armadura ou resistência e resguardo) × (1 − versatilidade/2) × (1 − mitigação), no mínimo 15% do golpe (teto total de 85%). Dano contínuo (sangramento, fogo, veneno) só passa por defesa, versatilidade e mitigação.
- Cura recebida: 1 + curva da VIT (teto +50%) + itens. Cura causada: (1 + versatilidade) × (1 + cura% dos itens) × (1 + maestria de cura).

### 3.3 Classificações dos itens (estilo WoW)

- Pontos viram porcentagem: pontos / (custo × fator do nível) / 100, com fator = 1 + (nível − 1) × 0,1. Com custo 1: 10 pontos dão 10% no nível 1, 3,4% no 20 e 0,9% no 99. O item do nível certo rende sempre parecido.
- Custos: Crítico 1, Celeridade 1, Maestria 1, Versatilidade 1,2, Vampirismo 1, Passo 0,8, Tenacidade 1.
- **Retorno decrescente** por faixas da porcentagem bruta: até 30% vale inteiro; 30–39% vale 90%; 39–47%, 80%; 47–54%, 70%; 54–66%, 60%; acima, 50%; nada passa de 126% bruto.
- O que cada uma faz:
  - **Crítico**: chance de crítico.
  - **Celeridade**: cadência do básico, recarga da arma e conjuração (manuseio) e recarga das habilidades: recarga / (1 + celeridade × 0,5).
  - **Maestria**: reforça o efeito da maestria da vertente (seção 6). Sem vertente, não faz nada.
  - **Versatilidade**: mais dano e cura; metade disso de dano recebido a menos.
  - **Vampirismo**: cura essa fração do dano causado.
  - **Passo**: velocidade de movimento.
  - **Tenacidade**: soma na resistência a controle, movimento e sentidos.

### 3.4 Atributos nos efeitos secundários

As curvas de retorno decrescente (max·x / (x + max/inclinação)) seguram os efeitos até o 99:

| Curva | Atributo | Perto do zero | Teto | No 9 | No 50 | No 99 |
|---|---|---|---|---|---|---|
| Cadência do básico | AGI | +1,2%/pt | +90% | +9,6% | +36% | +51% |
| Velocidade de movimento | AGI | +0,2%/pt (linear) | +20% | +1,8% | +10% | +19,8% |
| Recarga da Esquiva | AGI | −0,4%/pt | −30% | −3,2% | −12% | −17% |
| Defesa | VIT | −0,5%/pt | −35% | −4% | −14,6% | −20,5% |
| Cura recebida | VIT | +1%/pt | +50% | +7,6% | +25% | +33% |
| Resguardo (Lume) | INT | −0,4%/pt | −25% | −3,1% | −11% | −15% |
| Recarga de Lume | INT | −0,3%/pt | −20% | −2,4% | −8,6% | −11% |
| Manuseio (recarga da arma, conjuração) | DES | +0,8%/pt | +70% | +6,5% | +25% | +37% |
| Precisão (menos dispersão) | DES | −1,5%/pt | −80% | −11% | −39% | −52% |
| Resistência da categoria | VIT/AGI/INT | +0,4%/pt | +30% | +3,2% | +12% | +17% |
| Resistência geral | SOR | +0,1%/pt | +10% | +0,8% | +3,3% | +5% |

### 3.5 Regeneração

A cada 5 s: vida máxima × 0,5% + VIT × 0,2 + regeneração dos itens (× regeneração% dos itens). Fora de luta (5 s sem bater nem apanhar) vale 5×; sentado (X) fora de luta, mais 2×. A ficha mostra a regeneração em luta.

### 3.6 Resistência a estados

| Categoria | Atributo | Estados | Tenacidade soma? |
|---|---|---|---|
| Controle | VIT | atordoado, derrubado | sim |
| Movimento | AGI | lento, preso | sim |
| Sentidos | INT | cego, provocado, calado, medo, encanto, sono | sim |
| Contínuo | VIT | sangrando, queimando, envenenado | não |

Resistência = curva do atributo da categoria + curva da SOR + tenacidade (se a categoria aceita) + itens (`res_todos`, `res_<categoria>`, `res_<estado>`), teto de 80%. Corta a duração do estado; no dano contínuo corta também o dano por segundo. O controle que o jogador aplica dura mais com `controle_pct` (itens, maestria de controle).

### 3.7 Inimigos

- `Actor.nivel`, `tipo_dano` ("fisico" ou "lume"), `familias` (gente, bicho, fuligem, máquina, assombração, tomado, faminto) e `armadura` (padrão 0).
- Inimigo que nasce acima do nível base (`Enemy.nivel_base`): vida × (1 + 0,12 × (nível − 1)) / (o mesmo do nível base) e dano × (1 + 0,1 × (nível − 1)) / (o mesmo do nível base). Os da demo nascem no próprio nível base: nada muda neles.
- O nível de quem bate entra na conta da armadura: um inimigo 10 níveis acima fura bem mais.

## 4. Equipamento

Regras em `data/catalogo/regras.json`; itens em `data/catalogo/equipamentos.json` e conjuntos em `data/catalogo/conjuntos.json`.

### 4.1 Lugares no corpo

| Encaixe de equipamento | Aparência no personagem | Exemplos de peças da mochila |
|---|---|---|
| `chapeu` | A palha de carnaúba tem aparência nesta etapa. A Flor de Mandacaru é uma opção cosmética do mesmo lugar. | Chapéu de palha, quepe, chapéu de couro |
| `rosto` | Adorno ancorado ao rosto. | Óculos de fundição, monóculo, máscara de fuligem |
| `pescoco` | Adorno ancorado ao pescoço. | Lenço contra fuligem, bentinho de romeiro |
| `arma`, `mao_secundaria` | A classe usa o desenho próprio da pose. A navalha dá ao Capoeirista acesso aos gestos próprios de luta armada. | Espada, cajado, grimório, aljava, navalha |
| `traje`, `capa`, `calcado` | O personagem veste o figurino de sua escola escolhido na criação ou no guarda-roupa. | Gibão de couro, capa de oleado, alpercatas |
| `acessorio_1`, `acessorio_2` | Ícone na ficha. | Anel, medalha, relógio |

Arma de duas mãos ocupa também a mão secundária. Um item pode ocupar mais de um lugar (`"ocupa": ["chapeu", "rosto"]`, como um capacete de escafandro). Vestir uma peça tira o que estiver no caminho.

### 4.2 Tipos de arma e mão secundária por classe

| Classe | Armas (mãos) | Mão secundária |
|---|---|---|
| Atirador | garrucha (1, básica), bacamarte (2), rifle de pederneira (2) | polvarinho |
| Espadachim | espada (1, básica), montante (2) | broquel |
| Mago | cajado (2, básica), vara-diapasão (1) | grimório |
| Arqueiro | arco (2, básica) | aljava |
| Acólito | bordão (1, básica), turíbulo de guerra (1), soqueira (1) | terço |
| Capoeirista | mãos livres ou navalha (1) | — |

Trajes têm peso: **leve** (todos), **couro** (todos menos o Mago) e **couraça** (Espadachim e Acólito).

### 4.3 Raridade, opções e encaixes

| Raridade | Opções aleatórias | Encaixes de cordel (máx.) | Teto de cada opção | Orçamento de status |
|---|---|---|---|---|
| Comum | 0 | 1 | — | 0,6 |
| Incomum | 1 | 1 | 40% | 0,8 |
| Raro | 2 | 2 | 60% | 1,0 |
| Épico | 3 | 3 | 80% | 1,2 |
| Lendário | 4 | 4 | 100% | 1,4 |

As opções são sorteadas quando a peça nasce (`regras.json` → `opcoes`): tipo pelo slot, valor entre 25% do teto e o teto da raridade, com teto = base + por nível × nível do item. A bolsa mostra valor / teto como **proficiência** (o Afinador de Lume trabalha isso depois, no [documento de ofícios](oficios-economia-v0.1.md)).

### 4.4 Orçamento (para cadastrar itens coerentes)

- Ataque de arma de uma mão do nível: 8 + 2,2 × nível (10 no 1, 52 no 20). Duas mãos × 1,35.
- Armadura de uma peça: (100 + 30 × nível) × peso (leve 0,111, couro 0,136, couraça 0,17) × fatia (traje 0,45; chapéu e calçado 0,15; capa 0,10; rosto e pescoço 0,05). Broquel: 0,35 da conta de couraça.
- Atributos de uma peça: 1 + nível/8, × orçamento da raridade (arma e traje × 1,5).
- Classificações: 6% (arma, traje), 4% (chapéu, acessório) ou 3% (outros) do próprio nível, × orçamento da raridade. Pontos = % × 100 × custo × fator do nível.
- Vida plana: 4 × nível × fatia (traje 1; chapéu, capa e calçado 0,5; acessório 0,4).

### 4.5 Refino (Ferreiro)

+1 a +15, com o teto de +7 nesta fase. Chance: 100% até +4; 60%, 50%, 40% de +5 a +7; 30% a 10% de +8 a +10; 8% a 3% de +11 a +15. A falha só gasta material; a partir do +11 volta 1 nível. O item nunca quebra. Cada falha enche a **Persistência**, que garante o sucesso quando chega a 100. Cada +1 soma 5% do ataque base da arma (mínimo 1) e 5% da armadura e resistência base da peça (mínimo 1). Um item pode ter `status_por_refino` próprio (o chapéu que ganha crítico a cada +1, como no RO). Acessórios não se refinam. Materiais: réis, lascas de Lume, limalha e lingote de ferro.

### 4.6 Cordéis (Cordelista)

O cordel é o lugar das cartas do RO. Engasta-se num encaixe da peça (`encaixa_em` diz em que slots) e soma status e efeitos. Quatro níveis: Folheto de Feira (×1), Romance (×1,5), Peleja (×2,1) e Cordel de Ouro (×3). Reeditar: 3 iguais viram 1 do nível acima. Engastar é permanente; retirar custa réis e devolve o cordel inteiro em 70% das vezes. O Cordelista imprime o Folheto de Feira com 5 folhetos rasgados do mesmo monstro, tinta de jenipapo e papel de embrulho; os níveis acima só saem de reeditar. Cordel de chefe só cai pronto.

Cadastro em `data/catalogo/cordeis.json`: 11 cordéis (os 6 oponentes da demo e 5 criaturas da fase 1), cada um nos 4 níveis ligados por `proximo`, com sextilha, xilogravura, `monstro`, `folheto` (só o de Feira) e preço. Os níveis têm o mesmo `status` (o Catalogo multiplica); os `efeitos` vêm escalados no próprio cadastro. Ícones em [arte/pedidos/itens.md](../arte/pedidos/itens.md): uma capa por cordel e uma moldura por nível.

### 4.7 Conjuntos e combos

`data/catalogo/conjuntos.json`. Cada conjunto lista as peças e os bônus por número de peças vestidas (2, 3, 4...). Os bônus somam status e podem ter efeitos especiais. O **combo** é o efeito de conjunto que liga duas habilidades: usar a primeira prepara a segunda por alguns segundos, e a segunda bate mais forte (ou cura mais, ou sai mais rápida). O bônus vale no golpe da segunda (0,8 s); numa habilidade que fica no chão, como a Vela de Novena, o combo leva `duracao` e o bônus dura enquanto ela arde.

Os 7 conjuntos da fase 1 (proposta):

| Conjunto | Para | Níveis | 2 peças | 4 peças |
|---|---|---|---|---|
| Promessa de Romeiro | qualquer classe | 2 a 5 | +4% de vida e +2 de regeneração | +8% de cura recebida; abaixo de 30% da vida, 15% menos dano por 6 s (1 vez por minuto) |
| Turno da Fundição | qualquer classe | 7 e 8 | resistência a queimadura e dano contra fuligem | +10 de resistência; cada golpe soma +1% de dano, até +6%, enquanto o ritmo não parar |
| Encourado da Liga | Arqueiro | 8 a 11 | +2 AGI e +6 de Passo | +8 de Crítico; combo Chocalho de Isca → Estrepes de Aroeira (+35% de dano) |
| Aparato do Gabinete | Mago | 11 e 12 | +2 INT e +10 de Maestria | +5% de Mana; combo Válvula de Escape → Estalo Galvânico (+35% de dano) |
| Paramentos do Sineiro | Acólito | 12 e 13 | +2 VIT e +5% de cura | +10 de Maestria; combo Badalada da Matriz → Vela de Novena (+30% de cura e dano enquanto arde) |
| Ronda da Brigada | Atirador | 13 a 15 | +2 DES e +10 de Crítico | +8 de Versatilidade; combo Coronhada → Tiro de Pederneira (+25% de dano e +30% de crítico) |
| Guarnição do Forte Soterrado | Espadachim | 16 a 19 (5 peças) | +3 VIT e +15 de armadura | +15 de Tenacidade; combo Broquelada → Estocada de Cadete (+35% de dano físico e +20% de crítico) |

O catálogo tem 86 peças dos níveis 1 a 20 em `data/catalogo/equipamentos.json` (19 comuns, 20 incomuns, 29 raras, 15 épicas e 3 lendárias), com todas as armas e mãos secundárias de cada classe e 15 chapéus. A aljava e o polvarinho vão junto com o arco, o bacamarte e o rifle (`com_duas_maos` em `tipos_secundaria`); as outras mãos secundárias saem com arma de duas mãos. O `Catalogo.avisos()` aponta peça com ataque ou atributos 25% acima do orçamento.

### 4.8 Efeitos especiais

Itens, cordéis, conjuntos e talentos podem ter `"efeitos": [{"tipo": ..., ...}]`. Tipos (campos em `regras.json` → `efeitos`): `ao_acertar_estado`, `ao_acertar_dano_extra`, `ao_critar_recurso`, `ao_critar_cura`, `ao_matar_cura`, `ao_matar_recarga`, `ao_matar_buff`, `ao_receber_escudo`, `ao_receber_refletir`, `ao_esquivar_buff`, `vida_baixa_buff`, `inicio_luta_buff`, `acumulo_ao_acertar`, `ao_usar_habilidade_buff`, `combo`, `ao_usar_suprema_buff`, `fora_de_luta_buff`. Todos aceitam `recarga` (recarga interna em segundos).

## 5. Inventário e consumíveis

- **Pilhas** (consumíveis, materiais, cordéis, réis, itens de história) ficam em `WorldState.data.inventario`, como já era.
- **Peças** (equipamentos) ficam na ficha: `Personagem.data.bolsa` (cada uma com uid, refino, Persistência, encaixes e opções) e `Personagem.data.equipado` (slot → uid). Vão com a ficha, então no coop o visitante leva o próprio equipamento. Cabem 120 peças.
- **Barra de itens**: teclas 1 a 4 (`Personagem.data.barra_itens`). O 1 é a Garrafada, que agora é um item da bolsa (toda ficha recebe 3; quem cai volta com pelo menos 2, como antes).
- Consumível (`data/catalogo/consumiveis.json`, campo `uso`): cura (`cura_pct` ou `cura`), recurso da classe (`recurso` em pontos ou `recurso_pct` do máximo), efeito temporário (`status` + `segundos`), estado de combate (`estado`), remover estados (`remove_estados`), recarga com grupo compartilhado (`recarga`, `grupo_recarga`), "só fora de luta" (`fora_de_luta`) e um efeito por grupo (`grupo_buff`: a comida nova substitui a anterior, como o "bem alimentado" do WoW). São 16: Garrafada e Garrafada forte, lambedor, garapa, quatro comidas, quatro tônicos, unguento de aroeira, água benta, vela benta e sais de cheiro.
- Materiais (`data/catalogo/materiais.json`): folhetos rasgados, tinta e papel do Cordelista, limalha e lingote do Ferreiro e materiais de ofício.
- Drops (`data/catalogo/loot.json`): uma tabela por inimigo (os 6 da demo e 5 criaturas da fase 1) com folhetos, materiais, consumíveis, cordel pronto (0,1% a 0,4%; 5% no Cobrador) e equipamento por filtro da classe de quem pega. O `Loot.roll` soma a tabela antiga do `loot.gd` e a do catálogo.

## 6. Vertentes, talentos, maestria e supremas

A **vertente** é o tipo de árvore que o jogador monta dentro da classe. Ela abre no nível 5, prepara a linha (nível 10) e a especialização (nível 30), e não as substitui: um Acólito da Penitência chega mais pronto ao Monge ou ao Profano; um Acólito do Esconjuro, ao Capelão. As 11 vertentes das 5 classes estão em [vertentes/](vertentes/README.md).

- Cada classe tem 2 ou 3 vertentes em `data/classe_<id>.json` → `vertentes`.
- Cada nível a partir do 5 dá 1 **ponto de talento** (16 até o 20), separado dos pontos de habilidade. Trocar de vertente devolve os pontos (de graça nesta fase).
- **Talentos** (`tipo: "talento"`, até 3 graus): somam status (mesmas chaves dos itens), modificadores das passivas, ajustes em habilidades (`"ajustes": [{"hab": "vela_de_novena", "chave": "dano", "mult": 0.15}]`, também `"soma"`) e efeitos especiais.
- **Maestria** da vertente: `{"nome", "efeito", "coef", "base", "desc"}`. O efeito é um de `dano`, `dano_fisico`, `dano_lume`, `cura`, `mitigacao`, `dano_critico`, `recurso`, `controle`. Valor = (base + classificação Maestria dos itens) × coef.
- **Supremas** (`tipo: "suprema"`): a habilidade mais forte da vertente, no nível 20, tecla **Z**, com recarga longa (90 a 120 s). Pedem `requer_pontos` gastos na vertente. Cada vertente tem a sua.

### Esquema de uma vertente

Exemplo ilustrativo (os nomes reais estão em `data/classe_<id>.json`):

```json
{
  "id": "mao_pesada", "nome": "Mão Pesada", "foco": "dano físico",
  "resumo": "...", "prepara": ["monge", "profano"],
  "atributos_sugeridos": ["for", "vit"],
  "maestria": {"nome": "Peso da Penitência", "efeito": "dano_fisico", "coef": 1.0, "base": 0.08, "desc": "..."},
  "talentos": [
    {"id": "...", "nome": "...", "tipo": "talento", "nivel": 5, "grau_max": 3, "implementada": true,
     "requisitos": [], "requer_pontos": 0, "icone": -1, "desc": "...",
     "graus": [{"status": {"dano_fisico_pct": 0.03}}, {"status": {"dano_fisico_pct": 0.06}}, {"status": {"dano_fisico_pct": 0.09}}]}
  ],
  "supremas": [
    {"id": "...", "nome": "...", "tipo": "suprema", "nivel": 20, "grau_max": 1, "escala": "corpo",
     "implementada": true, "requer_pontos": 10, "icone": -1, "efeito": "...", "desc": "...",
     "graus": [{"dano": 260, "recarga": 100.0, "raio": 140}]}
  ]
}
```

## 7. Camadas visuais (sprites dos equipamentos)

As seis escolas usam o figurino anime compacto da classe em todos os movimentos. A arma do ofício integra a pintura das mãos e acompanha a ação. Cada peça equipada mantém seu lugar, seus atributos, seus encaixes, seu refino e sua participação em conjuntos. O desenho escolhido no guarda-roupa vale para a criação, a ficha, a escola, o porto e as cópias da esquiva.

Os três encaixes de aparência são topo, rosto e pescoço. A palha equipada prevalece sobre a flor escolhida no guarda-roupa. Tirar a palha na mochila revela a flor. A edição anterior que previa sobrepor armas, trajes, capas e calçados integra o acervo de arte. Os critérios de contato e o processo de teste estão no [guia das camadas](../arte/equipamentos-camadas.md) e no [guia da chapelaria piloto](../arte/chapelaria-piloto.md).

## 8. No código

| Arquivo | O que faz |
|---|---|
| `scripts/sistemas/status.gd` (`Status`) | Todas as contas: curvas, classificações, defesa, dano recebido, regeneração, resistências, escala dos inimigos e `derivar()` |
| `scripts/sistemas/catalogo.gd` (`Catalogo`) | Lê `data/catalogo/*.json`, valida e responde sobre slots, raridades, tipos, chaves, conjuntos, cordéis e drops |
| `autoload/inventario.gd` (`Inventario`) | Bolsa, equipar, bônus, conjuntos, efeitos temporários, consumíveis, refino, cordéis e drops do catálogo |
| `scripts/sistemas/efeitos_itens.gd` | Efeitos especiais (procs) ligados aos ganchos do Player |
| `autoload/personagem.gd` | Nível 99 e teto da fase, vertentes, talentos, maestria, ajustes de habilidade e `derivados()` com o Status |
| `scripts/actors/player.gd` | Dano recebido pelo Status, regeneração, vampirismo, atalhos 1 a 4, suprema (Z) e os ganchos dos efeitos |
| `scripts/actors/actor.gd` | Nível, tipo de dano, famílias e armadura de quem luta; resistência e controle nos estados |

## 9. Perguntas em aberto

Estão em [pendencias.md](../pendencias.md), seção "Status, inventário e equipamentos".
