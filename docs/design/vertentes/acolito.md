# Vertentes do Acólito

> **Proposta v0.1 (2026-12-02), para o Ulisses aprovar.** Pedido: árvores que o jogador monta dentro da classe, uma de dano físico e outra de dano de fé no Acólito, preparando as próximas classes (Profano e Monge de um lado, o exorcismo do Capelão do outro), e uma suprema no nível 20 que depende da árvore escolhida.
> Regras gerais das vertentes, da maestria e das supremas: [status-e-equipamentos.md, seção 6](../status-e-equipamentos.md#6-vertentes-talentos-maestria-e-supremas). Números em `data/classe_acolito.json` → `vertentes`; código em `scripts/combat/kits/kit_acolito.gd` e `acolito_suprema.gd` (desenho provisório). Pedido de arte em [skills-acolito.md](../../arte/pedidos/skills-acolito.md#vertentes-e-supremas).
> Tudo aqui é proposta: nomes, números e a ideia de dar uso à FOR no Acólito. Nada entrou em [decisoes.md](../../decisoes.md).

## 1. As três vertentes em uma tela

| Vertente | Foco | Prepara | Atributos | Maestria | Suprema (Z, nível 20) |
|---|---|---|---|---|---|
| **Penitência** | Dano físico: bordão, punhos, o corpo que aguenta | Monge (Monge de Ferro, Asceta) e Profano | FOR, VIT | Braço de Romeiro: dano físico | **Ofício de Trevas**: 6 golpes em volta e o estalo no escuro |
| **Esconjuro** | Dano de fé: a reza que fere o que não é deste mundo | Sacerdote e Capelão (exorcismo) | INT, SOR | Palavra de Esconjuro: dano de fé | **Quebra da Barra**: a luz da madrugada em área, contra mortos e assombrações |
| **Misericórdia** | Cura e proteção | Sacerdote e Capelão (enfermaria) | INT, VIT | Obra de Misericórdia: cura | **Corrente de Oração**: aura que cura, protege e socorre quem cai |

A terceira vertente entrou porque ficou bem distinta das outras duas: a Penitência bate de perto, o Esconjuro fere de longe e pesa nos mortos, e a Misericórdia segura o grupo de pé. O papel do Acólito na bíblia é "cura, proteção e controle"; sem ela, nenhuma árvore escolheria a cura.

### Como as contas funcionam

- **Pontos.** 1 ponto de talento por nível do 5 ao 20: são 16 até o fim desta fase.
- **Camadas.** Cada talento pede pontos já gastos na vertente: 0, 3, 6 ou 9. A suprema pede 10 e o nível 20, e custa 1 ponto.
- **Escolha.** Cada vertente tem 8 talentos e 18 ou 19 graus no total. Quem quer a suprema gasta 15 pontos em talentos e 1 nela, então fica sempre de fora alguma coisa (3 ou 4 graus).
- **Maestria.** Valor = (base + classificação Maestria dos itens) × coef. A base é 8% nas três. *Pedido ao integrador:* hoje `Status.derivar` só soma a Maestria dos itens e ignora a `base`.
- **Poder.** Toda a classe escala com o poder de fé (INT). A Penitência é a exceção proposta: com o Bordão de Jucá, o bordão e as mãos batem com o maior entre o poder corpo a corpo (FOR) e o de fé. Assim a FOR, o Ataque do bordão e da soqueira (armas de escala "corpo" no catálogo) e o dano físico dos itens passam a valer no Acólito. É a resposta proposta à pendência "FOR fica sem uso".
- **Curas e dano de fé.** No Acólito, as curas multiplicam pelo mesmo poder de fé que o dano. Por isso, tudo o que dá "dano de fé" (Ladainha dos Santos, a maestria do Esconjuro) também sobe as curas. A Misericórdia mexe só na cura.

Números entre parênteses "× poder" multiplicam pelo poder da escala. No nível 20, com INT 40, o poder de fé fica perto de ×1,85; com FOR 40 e um bordão do nível, o corpo a corpo fica perto de ×1,8 a ×2.

## 2. Penitência

**Fantasia.** O romeiro que chegou a pé. O bordão é de jucá, o pau-ferro do sertão, e a mão é de quem capinou. Penitência aqui é aguentar: a pedra da promessa na cabeça, a légua andada, o joelho no chão. Não há autoflagelação nem ferida aberta (isso fica para o Profano, com a leitura sensível que ele já pede).

**Prepara.** O Monge (os socos do Terço de Pau-Ferro, Palma Firme, Mão de Pilão e o Juízo Final do Asceta batem com o corpo pelo Bordão de Jucá) e o Profano (os socos de corrente também). O Monge de Ferro ganha vida, armadura e o Ofício, que segura o grupo em volta.

**Atributos.** FOR e VIT. A INT fica para a Graça (1% por ponto) e para as curas, que continuam de fé. A ficha deixa redistribuir os atributos ao escolher a vertente.

**Maestria: Braço de Romeiro.** `dano_fisico`, coef 1,0, base 8%. Vale no que bate com o corpo: com o Bordão de Jucá, o básico, a Badalada e os golpes de mão; e sempre no Ofício de Trevas.

### Talentos

| Camada | Nível | Talento | Graus | O que faz (grau 1 / 2 / 3) |
|---|---|---|---|---|
| 0 pontos | 5 | **Bordão de Jucá** | 1 | Bordoada, Badalada da Matriz, socos do Monge e do Profano, Palma Firme, Mão de Pilão e Juízo Final usam o maior entre o poder corpo a corpo e o de fé. +4 de Ataque. *Tem código no kit.* |
| 0 | 5 | **Pedra de Promessa** | 3 | +3 / 6 / 9% de vida máxima e +8 / 16 / 24 de Armadura |
| 0 | 6 | **Enxada e Terço** | 3 | Golpe básico 4 / 8 / 12% mais rápido (`cadencia_pct`) |
| 3 | 8 | **Badalo de Ferro** | 2 | Badalada da Matriz +12 / 25% de dano; no grau 2, raio +10% (ajustes) |
| 3 | 9 | **Nó do Bordão** | 2 | +3 / 6% de chance de crítico e +10 / 20% de dano crítico |
| 6 | 11 | **Légua de Romeiro** (pede Enxada e Terço 1) | 3 | Cada golpe que acerta soma +1 / 1,5 / 2% de dano físico, até 5 acúmulos, por 4 s desde o último golpe |
| 6 | 12 | **Pé do Bordão** (pede Bordão de Jucá) | 2 | A cada 3 básicos que acertam, o terceiro racha o chão: 60 / 90% do dano do golpe em todos a até 70 / 85 px do alvo; no grau 2, 30% mais lento por 1 s. Vale no bordão e nos socos. *Tem código no kit.* |
| 9 | 15 | **Promessa Paga** | 2 | Derrubar um inimigo cura 3 / 5% da vida máxima (1 vez por segundo) e dá +8 / 12% de dano físico por 5 s (1 vez a cada 3 s) |

### Suprema: Ofício de Trevas

`oficio_de_trevas` · escala corpo (bate com o maior entre corpo a corpo e fé) · recarga de 100 s · efeito provisório `repulsao`.

Na Semana Santa, no Ofício de Trevas, as velas do tenebrário apagam uma a uma e, no escuro, a igreja inteira estala. O Acólito faz o mesmo com o bordão.

1. Preparo de 0,09 s. "Ofício de Trevas" sobe da cabeça; acima dela aparece o tenebrário (7 velas em triângulo) e o chão em volta começa a escurecer.
2. Por 1,8 s, o bordão gira: **6 golpes**, um a cada 0,3 s, cada um numa direção (dá a volta a partir da mira). Cada golpe causa **35 × poder** em todos a até **120 px** e apaga uma vela. O Acólito anda a 60%, não é empurrado ("firme") e não usa básico nem outras ativas; o Espaço funciona.
3. No escuro, 0,25 s depois do sexto golpe, **o estalo**: **120 × poder** em todos a até **170 px**, empurrão forte (420) e **derrubado por 1 s** (chefes não caem). A vela do alto some e volta.

Total num alvo que fica perto: 330 × poder (uns 600 a 650 no nível 20). Para comparar, no mesmo teste a Badalada (com o Badalo de Ferro) faz uns 87 por alvo e o Turíbulo uns 116: a suprema fica entre 3,5 e 5 vezes uma ativa forte, e em área.

### Build sugerida até o 20

FOR como atributo principal a partir do 5, VIT em seguida, INT só o bastante para a Graça.

| Nível | Ponto | Nível | Ponto |
|---|---|---|---|
| 5 | Bordão de Jucá | 13 | Pé do Bordão 2 |
| 6 | Enxada e Terço 1 | 14 | Légua de Romeiro 2 |
| 7 | Pedra de Promessa 1 | 15 | Promessa Paga 1 |
| 8 | Badalo de Ferro 1 | 16 | Promessa Paga 2 |
| 9 | Nó do Bordão 1 | 17 | Légua de Romeiro 3 |
| 10 | Badalo de Ferro 2 | 18 | Enxada e Terço 2 |
| 11 | Légua de Romeiro 1 | 19 | Nó do Bordão 2 |
| 12 | Pé do Bordão 1 | 20 | **Ofício de Trevas** |

Fica de fora: Pedra de Promessa 2 e 3 e Enxada e Terço 3. Quem vai tanquear como Monge de Ferro troca o Nó do Bordão pela Pedra de Promessa.

## 3. Esconjuro

**Fantasia.** A reza que fere o que não é deste mundo. Vela de promessa, incenso grosso, o sino que dobra a finados, o breviário gasto de um padre que não voltou. A luz do Acólito não é Lume: é cera, pavio e palavra. Contra os vivos pesa menos; contra mortos, assombrações e crias dos Antigos, pesa muito.

**Prepara.** O Capelão, a linha pura do Sacerdote que junta cura e exorcismo (decisão de 2026-12-01). A Vela de Novena e o Turíbulo são os avós do Exército de Velas e da Água da Sé.

**Atributos.** INT (poder de fé e Graça) e SOR (crítico, que o Latim Certo devolve em Graça).

**Maestria: Palavra de Esconjuro.** `dano_lume` (dano de Lume e fé), coef 1,0, base 8%. No Acólito sobe o dano e também as curas, porque usam o mesmo poder.

### Talentos

| Camada | Nível | Talento | Graus | O que faz (grau 1 / 2 / 3) |
|---|---|---|---|---|
| 0 pontos | 5 | **Ladainha dos Santos** | 3 | +3 / 6 / 9% de dano de fé |
| 0 | 5 | **Vela de Promessa** | 2 | Vela de Novena arde +1 / 2 s e queima mortos e assombrações 25 / 50% mais (ajustes) |
| 0 | 7 | **Incenso Grosso** | 3 | Turíbulo Aceso +10 / 20 / 30% de dano; contra mortos e assombrações, de ×1,5 para ×1,6 / 1,7 / 1,8 (ajustes) |
| 3 | 8 | **Latim Certo** | 2 | +3 / 6% de chance de crítico; cada crítico devolve 3 / 5 de Graça (até 2 vezes por segundo) |
| 3 | 9 | **Chama de Cera** | 2 | A luz votiva da Bordoada vai 25 / 50% mais longe e atravessa +1 / 2 inimigos (ajustes) |
| 6 | 11 | **Toque de Finados** | 2 | Quem a Badalada acerta fica vulnerável por 4 s: +8 / 15% de dano recebido de tudo; mortos e assombrações, o dobro. *Tem código no kit.* |
| 6 | 12 | **Breviário Gasto** (pede Ladainha 1) | 3 | +8 / 16 / 24% de dano contra assombrações, tomados e fuligem viva; +4 / 8 / 12% contra os Famintos e suas crias |
| 9 | 15 | **Reza Brava** (pede Latim Certo 1) | 2 | Com a Graça acima de 70% do máximo (contada depois de pagar a técnica), tudo o que escala com a fé fica 8 / 15% mais forte. *Tem código no kit.* |

### Suprema: Quebra da Barra

`quebra_da_barra` · escala fé · recarga de 110 s · efeito provisório `circulo`.

Visagem não aguenta o raiar do dia. O Acólito reza as matinas fora de hora, e a barra quebra antes do galo cantar.

1. Ergue o terço: preparo `prece` acima da cabeça e um aviso circular de **230 px** em volta de onde ele está, cor de madrugada, por **0,6 s**. "Quebra da Barra" sobe da cabeça. Ele pode sair andando: o ponto fica.
2. A luz abre do centro: **180 × poder** em todos no círculo (**×1,6** em mortos, assombrações e crias dos Antigos), **cego por 4 s** e **vulnerável (+20% de dano recebido) por 6 s**. Aliados na luz perdem até 2 efeitos ruins. Tremor de tela e quatro raios nos pontos cardeais.
3. A claridade fica **5 s** no chão: **24 × poder por segundo** em quem está nela (×1,6 nos sobrenaturais), e mortos e assombrações são empurrados para fora, como no Exército de Velas do grau 3.

Num vivo que fica no círculo: 300 × poder, mais os 20% da vulnerabilidade sobre tudo o que o grupo bater nele. Num morto: 480 × poder. No teste, uns 380 por alvo só no impacto e no primeiro segundo da claridade, contra uns 180 do Turíbulo já reforçado pelo Incenso Grosso.

### Build sugerida até o 20

INT principal, SOR em seguida, VIT para não cair.

| Nível | Ponto | Nível | Ponto |
|---|---|---|---|
| 5 | Ladainha dos Santos 1 | 13 | Toque de Finados 2 |
| 6 | Ladainha dos Santos 2 | 14 | Breviário Gasto 2 |
| 7 | Incenso Grosso 1 | 15 | Reza Brava 1 |
| 8 | Latim Certo 1 | 16 | Reza Brava 2 |
| 9 | Chama de Cera 1 | 17 | Ladainha dos Santos 3 |
| 10 | Incenso Grosso 2 | 18 | Incenso Grosso 3 |
| 11 | Toque de Finados 1 | 19 | Latim Certo 2 |
| 12 | Breviário Gasto 1 | 20 | **Quebra da Barra** |

Fica de fora: Vela de Promessa, Chama de Cera 2 e Breviário Gasto 3. Numa região de muitas assombrações, troque a Chama de Cera pela Vela de Promessa e leve o Breviário ao 3.

## 4. Misericórdia

**Fantasia.** A enfermaria da Santa Casa levada para a rua. Caldo quente, vela de cabeceira, escapulário bordado por quem esperou alguém voltar do mar, noite em claro. As obras de misericórdia como ofício: visitar os enfermos, repartir, não deixar ninguém cair sozinho.

**Prepara.** O Sacerdote (Bênção, Vigília de Cabeceira, Pão Repartido) e o lado de enfermaria do Capelão (Exército de Velas e Água da Sé curam).

**Atributos.** INT (curas, escudos e Graça) e VIT (vida e cura recebida, para quem fica na frente cuidando).

**Maestria: Obra de Misericórdia.** `cura`, coef 1,0, base 8%. Toda cura do Acólito, nele e nos aliados.

### Talentos

| Camada | Nível | Talento | Graus | O que faz (grau 1 / 2 / 3) |
|---|---|---|---|---|
| 0 pontos | 5 | **Caldo da Santa Casa** | 3 | Curas 4 / 8 / 12% mais fortes (`cura_pct`) |
| 0 | 5 | **Escapulário Bordado** | 2 | Escapulário Bento segura 15 / 30% a mais e dura +1 / 2 s (ajustes) |
| 0 | 6 | **Vela de Cabeceira** | 3 | Vela de Novena cura 10 / 20 / 30% a mais; nos graus 2 e 3, luz 10 / 15% maior (ajustes) |
| 3 | 8 | **Esmola de Graça** | 2 | Vela e Escapulário custam 10 / 20% menos Graça; Graça máxima +5 / 10% |
| 3 | 9 | **Noite em Claro** | 2 | Abaixo de 35% da vida: 10 / 15% menos dano e +10 / 20% de cura recebida por 6 s (1 vez a cada 30 s) |
| 6 | 11 | **Fumaça Mansa** | 2 | Turíbulo Aceso cura 20 / 40% a mais e cega +0,5 / 1 s (ajustes) |
| 6 | 12 | **Visita aos Enfermos** (pede Caldo 1) | 2 | Usar uma técnica de fé dá +5 / 8% de cura causada e 5 / 8% menos dano recebido por 6 s |
| 9 | 15 | **Sobra do Caldo** (pede Escapulário Bordado 1) | 2 | A cura que passa da vida máxima vira escudo por 5 s, até 10 / 15% da vida máxima de quem foi curado. *Tem código no kit.* |

### Suprema: Corrente de Oração

`corrente_de_oracao` · escala fé · recarga de 100 s · efeito provisório `prece`.

Quando o terço de um só não basta, o povo dá as mãos. Ninguém solta enquanto a reza durar.

1. Preparo de 0,09 s. **Cura na hora 110 × poder** em todos a até **220 px** (o Acólito incluso). "Corrente de Oração" sobe da cabeça.
2. Por **8 s**, a corrente anda com ele: contas do terço girando nos pés, aura de 220 px e um fio de contas até cada aliado dentro. A cada 0,5 s, quem está nela cura **15 × poder** (30 por segundo) e fica **protegido (25% menos dano)**.
3. **Socorro:** quem cai abaixo de **30% da vida** dentro da corrente recebe na hora **25% da vida máxima**, uma vez por pessoa. "A corrente segura!" sobe da cabeça.

As curas passam pela Ronda de Enfermaria, pelo Pão Repartido e pela Sobra do Caldo. Total por aliado que fica dentro: 350 × poder, mais o socorro e os 25% de proteção. Para comparar, a Bênção do Sacerdote no grau 3 cura 65 e dá escudo de 20%.

### Build sugerida até o 20

INT principal, VIT em seguida.

| Nível | Ponto | Nível | Ponto |
|---|---|---|---|
| 5 | Caldo da Santa Casa 1 | 13 | Vela de Cabeceira 2 |
| 6 | Vela de Cabeceira 1 | 14 | Fumaça Mansa 2 |
| 7 | Escapulário Bordado 1 | 15 | Sobra do Caldo 1 |
| 8 | Esmola de Graça 1 | 16 | Sobra do Caldo 2 |
| 9 | Noite em Claro 1 | 17 | Caldo da Santa Casa 3 |
| 10 | Caldo da Santa Casa 2 | 18 | Visita aos Enfermos 2 |
| 11 | Fumaça Mansa 1 | 19 | Esmola de Graça 2 |
| 12 | Visita aos Enfermos 1 | 20 | **Corrente de Oração** |

Fica de fora: Vela de Cabeceira 3, Escapulário Bordado 2 e Noite em Claro 2. Jogando sozinho, troque a Visita aos Enfermos 2 pela Noite em Claro 2.

## 5. No código

| O quê | Onde |
|---|---|
| Talentos só de dados (status, ajustes, modificadores, efeitos) | `data/classe_acolito.json`, lidos pelo `Personagem` e pelo `efeitos_itens.gd` |
| Bordão de Jucá e Reza Brava | `kit_acolito.gd`, `mult()` (o Kit chama em `dano()` e nas curas) |
| Pé do Bordão | `kit_acolito.gd`, `_pe_do_bordao()`, chamado pelo básico (bordão, socos do Monge e do Profano) |
| Toque de Finados | `kit_acolito.gd`, `_badalada_bate()` |
| Sobra do Caldo | `kit_acolito.gd`, `_curar()` e `_sobra_do_caldo()` |
| Supremas | `kit_acolito.gd`, `_oficio_de_trevas()`, `_quebra_da_barra()` e `_corrente_de_oracao()`, despachadas pelo id em `_despachar()` (ação "suprema" ou "") e com a recarga gasta por `pronta()`; desenho provisório em `acolito_suprema.gd` |
| Faixa e legenda acima dos atalhos | Ofício: as 6 velas apagando; Corrente: o tempo que falta |

Teste: `tools/testes/kits.gd ... acolito --rapido --so=<vertente>` aprende tudo no grau máximo e usa a suprema.

## 6. Perguntas para o Ulisses

1. **FOR no Acólito.** A Penitência dá uso à FOR pelo Bordão de Jucá (vale o maior entre corpo a corpo e fé). Aprova, ou prefere manter a classe inteira na INT e deixar a Penitência com dano geral em vez de dano físico?
2. **Três vertentes.** A Misericórdia (cura e proteção) entra como terceira, ou fica só Penitência e Esconjuro, com a cura espalhada nas duas?
3. **Ofício de Trevas.** O nome e a imagem vêm do rito da Semana Santa (as velas do tenebrário e o estalo no escuro). Passa na leitura sensível? A alternativa é **Matraca**, a matraca de madeira que toca quando os sinos calam.
4. **Quebra da Barra contra os Famintos.** O Breviário Gasto dá metade do bônus contra os Famintos, e a suprema trata o Cobrador como vivo (ele é Faminto, não morto). Os Famintos devem sofrer o exorcismo inteiro?
5. **Curas e dano de fé.** No Acólito, dano de fé (itens e Esconjuro) também sobe as curas, porque usam o mesmo poder. Mantém, ou as curas passam a usar só o poder de fé, sem os bônus de dano?

## 7. Termos novos (proposta, para o glossário)

| Termo | O que é |
|---|---|
| **Penitência** | Vertente de dano físico do Acólito: bordão de jucá, punhos e o corpo que aguenta a estrada |
| **Esconjuro** | Vertente de dano de fé do Acólito: a reza que fere mortos, assombrações e crias dos Antigos |
| **Misericórdia** | Vertente de cura e proteção do Acólito: a enfermaria da Santa Casa levada para a rua |
| **Ofício de Trevas** | Suprema da Penitência. Do rito da Semana Santa em que as velas do tenebrário apagam uma a uma |
| **Quebra da Barra** | Suprema do Esconjuro. "Quebra da barra" é o raiar do dia; as visagens não aguentam a madrugada |
| **Corrente de Oração** | Suprema da Misericórdia: o povo de mãos dadas em reza, que cura e segura quem cai |
| **Jucá** | O pau-ferro do sertão, madeira dura do bordão de romeiro (Bordão de Jucá) |
| **Tenebrário** | O candelabro triangular do Ofício de Trevas; aparece sobre a cabeça do Acólito na suprema |
