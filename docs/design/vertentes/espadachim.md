# Vertentes do Espadachim

> **Proposta v0.1 (2026-12-02), para o Ulisses aprovar.** Nada aqui é decisão. As regras gerais das vertentes (pontos de talento, maestria, supremas e o esquema do JSON) estão na seção 6 de [status e equipamentos](../status-e-equipamentos.md).
> Dados em `data/classe_espadachim.json` → `vertentes`. Código das supremas e dos talentos que mexem no golpe em `scripts/combat/kits/kit_espadachim.gd`. Pedidos de arte em [arte/pedidos/skills-espadachim.md](../../arte/pedidos/skills-espadachim.md#vertentes-e-supremas).

## 1. Resumo

O Espadachim ganha duas vertentes. As duas usam o que a classe já tem (Talho, broquel no R, Estocada, Meia-Volta, Broquelada) e puxam a classe para lados opostos: uma fica parada atrás do broquel, a outra sai de banda e entra com a ponta.

| Vertente | Foco | Prepara | Atributos | Maestria | Suprema (Z, nível 20) |
|---|---|---|---|---|---|
| **Guarda do Forte** | proteção e controle | Cavaleiro, General e Sobrevivente | VIT, FOR | Couro e Latão: mitigação | **Pedra e Cal**: crava o broquel, segura a área e derruba no fim |
| **Ponta e Fio** | dano físico e contra-ataque | Errante, Duelista e Mestre das Armas | FOR, AGI, SOR | Tempo Certo: dano crítico | **Fio da Navalha**: seis talhos de adversário em adversário e a ponta no escolhido |

Uma terceira vertente ficou de fora: a "luta longa" do Sobrevivente (vida baixa, roubo de vida) se misturava com a Guarda do Forte e com o Pé Plantado. Ela entra se o Ulisses quiser (ver as perguntas).

**Como os pontos fecham.** A vertente abre no nível 5 e dá 1 ponto de talento por nível: 16 até o 20. Cada vertente tem 8 talentos que somam 20 graus. A suprema pede 10 pontos gastos na vertente e custa 1. No nível 20 o jogador fecha 15 graus de talento e a suprema: sobram 5 graus de fora, então duas fichas da mesma vertente saem diferentes.

**Camadas.** Os talentos pedem pontos já gastos na vertente: 0 (níveis 5 a 7), 3 (8 e 9), 6 (11 a 13) e 9 (15). A suprema pede 10.

**Tensão entre as duas.** O Pé Plantado (base) dá dano a quem não usa o Espaço. A Guarda do Forte combina com ele. A Ponta e Fio ganha crítico justamente ao usar o Espaço (Passo de Banda) e perde o Pé Plantado nisso.

## 2. Guarda do Forte

**Fantasia.** Os cadetes que guardam o forte de frente para o mar. O broquel vai na frente e o grupo vem atrás. A Guarda do Forte aguenta o golpe, prende a atenção do inimigo e cobre quem recua. É a escola de quem vai jurar a uma Casa e carregar o estandarte (Cavaleiro, General) e de quem precisa durar na estrada (Sobrevivente).

- **Prepara:** `cavaleiro`, `general`, `sobrevivente`.
- **Atributos sugeridos:** VIT e FOR.
- **Maestria: Couro e Latão** (`mitigacao`, coef 0,75, base 0,08). Todo dano recebido cai (8% + Maestria dos itens) × 0,75: 6% sem itens; cada 1% de Maestria dos itens soma mais 0,75%.

### Talentos

| Camada | Nível | Talento | Graus | O que faz (grau 1 / 2 / 3) | Como funciona |
|---|---|---|---|---|---|
| 0 | 5 | **Corpo de Praça** | 3 | +3/6/9% de vida máxima e +15/30/45 de armadura | `status`: `vida_pct`, `armadura` |
| 0 | 5 | **Aro de Latão** | 3 | Broquel erguido (R): 55/60/65% menos dano de frente (era 50%). Broquel Firme: +3/6/9% de bloqueio | `ajustes`: `folego_de_cadete.guarda`, `broquel_firme.bloqueio` |
| 0 | 7 | **Broquel Assentado** | 2 | Zona dourada do R até 0,44/0,48 s (era 0,40). O aparo atordoa 0,9/1,1 s (era 0,7) e dá 20/25 de Fôlego (era 15) | `ajustes`: `faixa_ate`, `aparo_atordoa`, `aparo_folego` |
| 3 | 8 | **Pancada de Chapa** | 3 | Broquelada: +15/30/45% de dano, +1/2/2 s de provocação; grau 3: 1 alvo a mais | `ajustes`: `broquelada.dano`, `provoca`, `alvos` |
| 3 | 9 | **Cobre a Retirada** | 2 | Com o broquel erguido, os aliados a até 160/200 px recebem 10/15% menos dano. Grau 2: o Espadachim fica firme (empurrão ×0,25) enquanto segura o broquel | kit: estado `protegido` nos aliados a cada 0,25 s |
| 6 | 11 | **Não Arreda** | 3 | Abaixo de 35% da vida: 10/15/20% menos dano e +15/20/25% de cura recebida por 6/7/8 s. Uma vez a cada 40 s | `efeitos`: `vida_baixa_buff` |
| 6 | 13 | **Formar Quadrado** | 2 | A Meia-Volta provoca os atingidos por 2/3 s e deixa o Espadachim recebendo 10/15% menos dano por 3/4 s | kit: estados `provocado` e `protegido` |
| 9 | 15 | **Aro Cravejado** (pede Aro de Latão) | 2 | Quem bate de perto (até 140 px) leva de volta 40/80% do dano que chegou ao Espadachim, uma vez a cada 0,5 s | `efeitos`: `ao_receber_refletir` |

### Suprema: Pedra e Cal

`pedra_e_cal` · nível 20 · tecla Z · recarga de 100 s · não gasta Fôlego · escala com o poder corpo a corpo.

Crava o broquel no chão como a muralha do forte, de pedra e cal.

1. **Preparo (0,4 s).** O Espadachim quase para (20% do passo), ergue o broquel e um aviso em círculo de 150 px acompanha o corpo. "Pedra e Cal" sobe em latão.
2. **Pancada.** Todos no círculo levam 130 de dano, são empurrados para fora, ficam atordoados por 1 s (chefes e elites, metade) e provocados por 4 s. A tela treme forte.
3. **Muralha (6 s).** A área fica no chão onde ele cravou. A cada 0,25 s, quem está dentro é renovado: o Espadachim e os aliados recebem 30% menos dano; os inimigos ficam 30% mais lentos. Nada empurra o Espadachim nesses 6 s. A faixa acima dos atalhos mostra o tempo que falta.
4. **A muralha cai.** No fim, um cone de 190 px (69° para cada lado) na direção do mouse: 220 de dano, empurrão forte e queda de 1 s.
- Depois do preparo, nada interrompe a suprema; só cair cancela o resto.
- Total: 350 de dano base por alvo (130 + 220). A Meia-Volta no grau 3 dá 74, e a Carga do Sertão no grau 3, 110: a Pedra e Cal bate de 3 a 5 vezes isso, mais o controle e a área.

### Build sugerida até o nível 20 (tanque de grupo)

| Nível | Ponto | Gasto na vertente |
|---|---|---|
| 5, 6, 7 | Aro de Latão 1, 2, 3 | 3 |
| 8 | Pancada de Chapa 1 | 4 |
| 9, 10 | Cobre a Retirada 1, 2 | 6 |
| 11, 12 | Não Arreda 1, 2 | 8 |
| 13 | Formar Quadrado 1 | 9 |
| 14 | Corpo de Praça 1 | 10 |
| 15, 16 | Aro Cravejado 1, 2 | 12 |
| 17 | Formar Quadrado 2 | 13 |
| 18 | Pancada de Chapa 2 | 14 |
| 19 | Não Arreda 3 | 15 |
| 20 | **Pedra e Cal** | 16 |

Fica de fora: Corpo de Praça 2 e 3, Broquel Assentado e Pancada de Chapa 3. Quem joga sozinho troca Cobre a Retirada por Corpo de Praça 2 e 3 e Broquel Assentado.

## 3. Ponta e Fio

**Fantasia.** A lâmina antes do broquel: talho ligeiro, estocada funda e a resposta em cima do golpe do outro. É a esgrima que a Academia guarda para os melhores e que a estrada ensina a quem sobra. Prepara o Errante (a Andança no Espaço conta para o Passo de Banda), o Duelista (contra-ataque e execução) e o Mestre das Armas (a Argolinha da lança também bate mais).

- **Prepara:** `errante`, `duelista`, `mestre_das_armas`.
- **Atributos sugeridos:** FOR, AGI e SOR.
- **Maestria: Tempo Certo** (`dano_critico`, coef 2,5, base 0,08). O crítico entra mais fundo: +(8% + Maestria dos itens) × 2,5 de dano crítico, ou +20% sem itens; cada 1% de Maestria dos itens soma mais 2,5%.

### Talentos

| Camada | Nível | Talento | Graus | O que faz (grau 1 / 2 / 3) | Como funciona |
|---|---|---|---|---|---|
| 0 | 5 | **Pedra de Amolar** | 3 | Talho +8/16/24% de dano (os dois talhos e a estocada do fim do combo) | `ajustes`: `talho_de_espada.dano`, `dano_final` |
| 0 | 5 | **Achar a Brecha** | 3 | +2/4/6% de chance de crítico | `status`: `critico_pct` |
| 0 | 7 | **Pulso Ligeiro** | 2 | Talho 6/12% mais rápido: um golpe a cada 0,35/0,33 s (era 0,37), antes da AGI | `ajustes`: `talho_de_espada.intervalo` |
| 3 | 8 | **Contratempo** | 2 | A resposta do broquel dá +70/90% ao Talho (era +50%), fica pronta por 1,5/1,8 s (era 1,2) e volta a cada 2/1,5 s (era 2,5) | `ajustes`: `resposta`, `resposta_janela`, `resposta_recarga` |
| 3 | 9 | **Estocada Funda** | 3 | Estocada de Cadete +12/24/36% de dano e +10/20/30 px de alcance; grau 3: recarga de 2,5 s (era 3). Argolinha (Cavaleiro) +12/24/36% de dano | `ajustes`: `estocada_de_cadete.dano`, `alcance`, `recarga`; `argolinha.dano` |
| 6 | 11 | **Fôlego Roubado** | 3 | Cada crítico devolve 4/6/8 de Fôlego, uma vez a cada 0,4 s | `efeitos`: `ao_critar_recurso` |
| 6 | 12 | **Passo de Banda** | 2 | Depois do Espaço (Esquiva, Andança ou Arranque de Sela), o próximo Talho em até 1/1,5 s é crítico garantido; grau 2: esse Talho dá +10 de Fôlego se acertar | kit: `_banda_t` no Espaço, crítico forçado no Talho |
| 9 | 15 | **Acerto de Contas** (pede Achar a Brecha) | 2 | Todo golpe do Espadachim bate 15/30% mais em quem tem até 30% da vida | kit: no `_ferir` de todos os golpes |

### Suprema: Fio da Navalha

`fio_da_navalha` · nível 20 · tecla Z · recarga de 90 s · não gasta Fôlego · escala com o poder corpo a corpo.

No fio da navalha não há meio-termo: um erro e acabou.

1. **Preparo (0,25 s).** Aviso em círculo de 220 px em volta do corpo, em prata. "Fio da Navalha" sobe em prata. Precisa poder andar (preso não usa).
2. **Seis talhos (0,66 s).** Os inimigos no círculo entram numa fila, o mais perto do mouse primeiro. A cada 0,11 s o Espadachim dá um passo curto (até 130 px, invulnerável, atravessando inimigos) até o próximo da fila e corta: 45 de dano, com crítico normal. Com um inimigo só, os seis talhos vão nele.
3. **A ponta (0,08 s depois).** Volta ao primeiro escolhido (ou ao mais perto, se ele caiu) e crava a estocada: 150 de dano, crítico garantido, e ele sangra 15 por segundo por 4 s. "Ponta!" sobe do alvo e a tela treme forte.
- Sem inimigo no círculo, os talhos saem num leque à frente e a ponta numa linha de 160 px.
- O relógio da sequência é tempo de jogo: num quadro lento, os passos atrasados saem juntos, e a suprema dura o mesmo em qualquer máquina.
- Total num alvo só: 270 dos talhos + 150 da ponta (sempre crítica: uns 255 com o crítico de 1,5 e a maestria sem itens) + o sangramento. O Corte de Vereda no grau 3 dá 95: o Fio da Navalha bate de 4 a 5 vezes isso num alvo, ou se espalha pela roda inteira.

### Build sugerida até o nível 20 (duelo e crítico)

| Nível | Ponto | Gasto na vertente |
|---|---|---|
| 5, 6 | Pedra de Amolar 1, 2 | 2 |
| 7 | Pulso Ligeiro 1 | 3 |
| 8 | Contratempo 1 | 4 |
| 9 | Estocada Funda 1 | 5 |
| 10 | Contratempo 2 | 6 |
| 11 | Fôlego Roubado 1 | 7 |
| 12, 13 | Passo de Banda 1, 2 | 9 |
| 14 | Achar a Brecha 1 | 10 |
| 15, 16 | Acerto de Contas 1, 2 | 12 |
| 17 | Pedra de Amolar 3 | 13 |
| 18, 19 | Achar a Brecha 2, 3 | 15 |
| 20 | **Fio da Navalha** | 16 |

Fica de fora: Pulso Ligeiro 2, Estocada Funda 2 e 3 e Fôlego Roubado 2 e 3. Quem vai para o Cavaleiro e o Mestre das Armas troca Acerto de Contas por Estocada Funda 2 e 3 (a Argolinha cresce junto).

## 4. Números do teste dos kits

`tools/testes/kits.gd`, nível 35, tudo no grau máximo, 4 bonecos em fila (sem linha, para isolar a vertente):

| Uso | Dano medido em 1,7 s |
|---|---|
| Meia-Volta (com Formar Quadrado) | 119 |
| Estocada de Cadete (com Estocada Funda) | 236 |
| **Pedra e Cal**, só a pancada (2 bonecos no círculo) | 434 |
| A muralha caindo, 6 s depois (1 boneco no cone) | 317 |
| **Fio da Navalha** (6 talhos e a ponta, com sangramento) | 841 |

## 5. Perguntas para o Ulisses

1. **Duas vertentes ou três?** A terceira seria a "luta longa" do Sobrevivente (vida baixa, roubo de vida, Teimosia mais cedo). Hoje o Sobrevivente fica preparado pela Guarda do Forte.
2. **Pedra e Cal cai para o lado do mouse.** Prefere que a muralha caia em volta (círculo), sem mirar?
3. **Suprema que não é interrompida** depois do preparo (como o "super armor" das supremas do Lost Ark). Serve para as outras classes também?
4. **Maestria da Ponta e Fio em dano crítico.** Ou prefere dano físico, mais simples de ler?
5. **Nomes:** Guarda do Forte, Ponta e Fio, Couro e Latão, Tempo Certo, Pedra e Cal, Fio da Navalha e os 16 talentos. Algum troca?

## 6. Termos novos (proposta, para o glossário)

| Termo | O que é |
|---|---|
| **Guarda do Forte** | Vertente de proteção do Espadachim: o broquel na frente, o grupo atrás. Prepara Cavaleiro, General e Sobrevivente |
| **Ponta e Fio** | Vertente de dano do Espadachim: a esgrima de estocada (ponta) e talho (fio), com contra-ataque. Prepara Errante, Duelista e Mestre das Armas |
| **Pedra e Cal** | Suprema da Guarda do Forte. "De pedra e cal" é o que não se arreda, como a muralha do forte |
| **Fio da Navalha** | Suprema da Ponta e Fio. "No fio da navalha" é a hora em que um erro decide tudo; seis talhos e a ponta, sem meio-termo. Chamava-se Quebra da Barra, nome que ficou com a suprema do Esconjuro, do Acólito |
| **Assentar praça** | Alistar-se como soldado (uso de época). "Praça" é o soldado sem patente; daí o talento Corpo de Praça |
| **Contratempo** | Na esgrima, deixar o golpe vir para responder em cima dele |
| **De banda** | De lado, de esguelha (uso do Norte). Dá nome ao Passo de Banda |
