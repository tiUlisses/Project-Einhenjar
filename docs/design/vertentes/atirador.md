# Vertentes do Atirador: Gatilho Ligeiro e Chumbo Grosso

> **Proposta v0.1 (2026-12-02), para o Ulisses aprovar.** Nada aqui é decisão. Nomes, números e a divisão em duas vertentes são proposta.
> Regras gerais das vertentes (pontos de talento, maestria, supremas, esquema do JSON): [status-e-equipamentos.md](../status-e-equipamentos.md), seção 6. Árvore da classe: [personagem-e-progressao.md](../personagem-e-progressao.md), seção 6.5. Lore da classe: [jornadas-de-classe.md](../../lore/jornadas-de-classe.md) e [mundo-e-classes-v0.2.md](../../lore/mundo-e-classes-v0.2.md).
> Dados em `data/classe_atirador.json` → `vertentes`. Código dos talentos que mudam o kit e das supremas em `scripts/combat/kits/kit_atirador.gd` (seções "Vertentes" e "Supremas"). Pedidos de arte: [skills-atirador.md](../../arte/pedidos/skills-atirador.md), seção "Vertentes e supremas".
> Este documento ainda não tem cópia online.

## 1. Resumo

A vertente é o tipo de árvore que o Atirador monta a partir do nível 5. Ela não troca a linha nem a especialização: prepara o caminho para elas. O Atirador tem duas vertentes, uma para cada linha da bíblia.

| Vertente | Foco | Prepara | Maestria | Suprema (nível 20, tecla Z) |
|---|---|---|---|---|
| **Gatilho Ligeiro** | Pistola rápida: precisão, crítico e recarga perfeita | Pistoleiro, Ás do Gatilho, Volante | Sol a Pino: dano crítico | Rua Varrida |
| **Chumbo Grosso** | Pólvora pesada: chumbo em cone, explosão, cartucho de Lume e controle de perto | Bacamarteiro, Artilheiro, Maquinista | Pólvora de Arroba: todo dano | Fogo na Pedreira |

**Pontos.** Do nível 5 ao 20 entram 16 pontos de talento. A suprema custa 1 e pede 10 pontos gastos na vertente, então sobram 15 para os talentos. O Gatilho Ligeiro tem 8 talentos com 19 graus; o Chumbo Grosso, 8 talentos com 18 graus. O jogador escolhe o que deixar de fora (4 e 3 graus).

**Camadas.** Os talentos abrem por camada de pontos gastos na vertente: 0, 3, 6 e 9. Na prática, a camada 3 abre no nível 8 (o primeiro talento dela pede nível 8), a 6 no 12 e a 9 no 15.

**A recarga perfeita muda de cara.** A mecânica da classe (R na faixa dourada) ganha um talento final em cada vertente: no Gatilho Ligeiro ela deixa os próximos tiros críticos (Na Hora Certa); no Chumbo Grosso ela estoura a fumaça do cano em volta do atirador (Bafo de Pólvora).

**O sangue não soma número.** Como manda a [jornada de classes](../../lore/jornadas-de-classe.md) (seção 1), nada aqui vem do dom antigo. Tudo é ofício: treino de telhado, pólvora bem medida e o que se aprende nas pedreiras.

**Por que duas e não três.** Uma terceira vertente de controle e caça (marcas, redes, lentidão) prepararia só a Volante, e o que o Atirador tem para controlar antes do nível 10 é pouco (empurrão do Leque, interrupção da Coronhada). Uma de Lume puro (cartuchos e engenhocas) teria só o Cartucho de Lume até o nível 19. As duas ficariam vazias no começo e roubariam talentos das outras. Ver a pergunta 1.

## 2. Gatilho Ligeiro

**Fantasia.** O pistoleiro dos telhados da rua do Fogo. Dedo leve, olho parado e a recarga no tempo exato. Atira correndo, rola e volta atirando, e cada tambor carregado na hora certa sai crítico. É o que a Brigada do Oculto procura quando precisa de alguém que acerte de longe e sem tremer.

**Prepara.** O Pistoleiro (Tiro de Rolamento, Rajada de Beco e Sangue Frio ganham com Escola dos Becos, Passo de Beco e Na Hora Certa), o Ás do Gatilho (crítico e cadência valem nas três armas) e a Volante (Tiro de Pederneira mais forte).

**Atributos sugeridos.** DES (poder à distância, recarga da arma, precisão), AGI (cadência e Esquiva) e SOR (crítico, dano crítico e faixa dourada mais larga).

**Maestria: Sol a Pino** (`dano_critico`, coeficiente 2,0, base 10%). Ao sol a pino ninguém tem sombra onde se esconder: +20% de dano crítico, e cada ponto da classificação Maestria dos equipamentos vale o dobro. O coeficiente 2 compensa: dano crítico só rende quando o tiro é crítico. Com uns 30 a 40% de crítico no nível 20, a maestria rende uns 5 a 7% de dano, perto dos 8% da Pólvora de Arroba.

### Talentos

| Camada | Nível | Talento | Graus | O que faz | Como funciona |
|---|---|---|---|---|---|
| 0 | 5 | **Dedo no Gatilho** | 3 | Cadência do Disparo +4%, +8%, +12% | status `cadencia_pct` |
| 0 | 5 | **Pontaria de Telhado** | 3 | Chance de crítico +2%, +4%, +6% | status `critico_pct` |
| 3 | 8 | **Tambor Afinado** | 3 | Faixa dourada 10%, 20%, 30% mais larga e recarga da arma 5%, 10%, 15% mais rápida (soma com a Mão Ligeira) | modificadores `faixa` e `recarga_arma` |
| 3 | 9 | **Passo de Beco** | 2 | Depois da Esquiva, do Tiro de Rolamento ou do Coice, a próxima habilidade à distância em até 3 s causa +15%, +30% de dano | efeito `combo` (primeira: posicionamento; segunda: escala distância) |
| 6 | 12 | **Escola dos Becos** | 2 | Tiro de Pederneira e Tiro de Rolamento +12%, +24% de dano; cada tiro da Rajada de Beco +10%, +20% | ajustes `dano` e `fracao` |
| 6 | 13 | **O Próximo** | 2 | Derrubar um inimigo adianta todas as recargas (Esquiva e suprema inclusas) em 0,75 s, 1,5 s; no máximo uma vez por segundo | efeito `ao_matar_recarga` |
| 9 | 15 | **Olho Parado** | 3 | Cada acerto soma 1 acúmulo de +1%, +1,5%, +2% de crítico, até 5 (+5%, +7,5%, +10%); dura 3 s desde o último acerto | efeito `acumulo_ao_acertar` |
| 9 | 18 | **Na Hora Certa** | 1 | A recarga perfeita deixa os 2 primeiros tiros do tambor críticos garantidos (como o Sangue Frio; com os dois, vale o maior número de tiros). Pede Tambor Afinado | código no kit (`_perfeita_dos_talentos`) |

### Suprema: Rua Varrida

`rua_varrida` · nível 20 · tecla Z · escala à distância (DES) · recarga de 100 s · pede 10 pontos na vertente.

As duas garruchas giram e varrem a rua. É o golpe que fecha um beco inteiro.

1. **Preparo (0,3 s).** Um aviso circular de 420 px marca o alcance; as garruchas giram na mão ("Rua Varrida" em latão sobre a cabeça). O atirador fica **firme** (quase não é empurrado) até o fim.
2. **Varrida (2,2 s).** 20 tiros, um a cada 0,11 s, revezando entre os 3 inimigos mais perto até 420 px. Cada tiro: 16 de dano × poder à distância, pode ser crítico e atravessa 1 alvo. Um tiro sai de cada mão. Sem inimigos, os tiros saem em leque para a frente. Não gasta Pólvora, não depende da arma em punho, e o Disparo fica parado enquanto as garruchas varrem. O atirador anda a 60% e pode usar as outras habilidades.
3. **Tiro de Misericórdia.** No fim, a mira corre em linha (0,3 s) até o inimigo com menos vida (em fração) no alcance, e a bala sai certeira: 100 de dano × poder à distância, **sempre crítica**, com empurrão. Depois, 2 s de passo 25% mais rápido (**apressado**).

A faixa acima dos atalhos mostra o tempo da varrida, e a legenda diz "Rua Varrida". Medido no nível 20 (seção 4): uns 690 a 750 de dano num alvo só, 4 a 5 vezes o Tiro de Pederneira; uns 950 no total em 4 alvos.

### Build sugerida até o nível 20: "Telhado da rua do Fogo"

| Nível | Ponto em | Gastos |
|---|---|---|
| 5, 6, 7 | Pontaria de Telhado 1, 2, 3 | 3 |
| 8 | Tambor Afinado 1 | 4 |
| 9 | Passo de Beco 1 | 5 |
| 10 | Tambor Afinado 2 | 6 |
| 11 | Passo de Beco 2 | 7 |
| 12, 13 | Escola dos Becos 1, 2 | 9 |
| 14 | Dedo no Gatilho 1 | 10 |
| 15, 16, 17 | Olho Parado 1, 2, 3 | 13 |
| 18 | Na Hora Certa | 14 |
| 19 | O Próximo 1 | 15 |
| 20 | **Rua Varrida** | 16 |

Ficam de fora: Dedo no Gatilho 2 e 3, Tambor Afinado 3 e O Próximo 2. Quem prefere atirar mais e recarregar menos troca a Pontaria pelo Dedo no Gatilho.

## 3. Chumbo Grosso

**Fantasia.** O bacamarte carregado até a boca. Chumbo em cone, cartucho de Lume e o pé plantado contra o coice. Quem chega perto cai, e o que fica de pé leva a explosão. É o que o batalhão de bacamarteiros do Crato reconhece de longe, pela fumaça, e o que o Gabinete chama quando precisa abrir caminho na pedra.

**Prepara.** O Bacamarteiro (Estouro de Bacamarte com mais chumbo, recarga menor e mais empurrão; Pólvora de Festa maior), o Artilheiro (Cartucho de Lume e Pólvora de Festa, a escala de Lume e o combo Chumbo e Lume, que também vale na Salva de São João) e o Maquinista (vida, resistência a controle e luta de perto).

**Atributos sugeridos.** DES (poder à distância do Leque, do Estouro e da suprema), INT (poder de Lume do Cartucho, da Pólvora de Festa e do Rastro de Pólvora) e VIT (vida e defesa para lutar perto).

**Maestria: Pólvora de Arroba** (`dano`, coeficiente 1,0, base 8%). Quem compra pólvora por arroba não economiza no tiro: +8% de todo dano, à distância e de Lume, e mais com a classificação Maestria dos equipamentos. É "todo dano" porque a vertente mistura chumbo (DES) e Lume (INT).

### Talentos

| Camada | Nível | Talento | Graus | O que faz | Como funciona |
|---|---|---|---|---|---|
| 0 | 5 | **Carga Dobrada** | 3 | Leque de Chumbo e Estouro de Bacamarte soltam +1, +2, +3 chumbos | ajuste `chumbos` (soma) |
| 0 | 6 | **Firme no Coice** | 3 | Vida máxima +3%, +6%, +9% e resistência a controle (atordoar e derrubar) +5%, +10%, +15% | status `vida_pct` e `res_controle` |
| 3 | 8 | **Cartucho Recheado** | 3 | Cartucho de Lume e Pólvora de Festa: dano +10%, +20%, +30% e raio +5%, +10%, +15% | ajustes `dano` e `raio` |
| 3 | 10 | **Coice Domado** | 2 | Leque de Chumbo e Estouro de Bacamarte: recarga 8%, 16% menor e empurrão 15%, 30% maior | ajustes `recarga` e `empurrao` |
| 6 | 12 | **Chumbo e Lume** | 2 | Uma habilidade à distância prepara a próxima de Lume: se ela vier em até 4 s, causa +15%, +30% de dano | efeito `combo` (primeira: escala distância; segunda: escala Lume) |
| 6 | 13 | **Estrondo no Ouvido** | 2 | Golpe que acerta tem 10%, 20% de chance de atordoar por 0,6 s, no máximo uma vez a cada 5 s | efeito `ao_acertar_estado` |
| 9 | 15 | **Rastro de Pólvora** | 2 | A explosão do Cartucho de Lume deixa o chão em chamas por 2 s, 3 s (raio de 75% da explosão): queimadura de 10, 14 por segundo × poder de Lume. Pede Cartucho Recheado | código no kit (`_rastro_de_polvora`) |
| 9 | 18 | **Bafo de Pólvora** | 1 | A recarga perfeita estoura a fumaça presa no cano: 30 de dano × poder à distância em quem está a até 100 px, empurrão e lentidão de 30% por 2 s | código no kit (`_bafo_de_polvora`) |

### Suprema: Fogo na Pedreira

`fogo_na_pedreira` · nível 20 · tecla Z · escala à distância (DES) · recarga de 110 s · pede 10 pontos na vertente.

O grito das pedreiras de Lume antes de a rocha voar. O atirador crava uma fileira de cargas de pedreira no chão e manda todo mundo correr.

1. **Cravar (instantâneo).** Pose de 0,4 s, preparo de cartucho na mão e "Fogo!" sobre a cabeça. 5 cargas ficam no chão, em linha, do pé do atirador (60 px) até o ponto do mouse (entre 160 e 380 px). Cada uma tem o seu aviso circular, com a carga acesa no meio.
2. **Pavio (0,9 s).** O pavio corre da carga mais perto para a mais longe.
3. **Estouros em sequência.** A primeira carga estoura aos 0,9 s, e as outras seguem a cada 0,14 s. As 4 primeiras: 90 de dano × poder à distância num raio de 80 px, com um empurrão curto.
4. **Carga-mestra (1,46 s).** A última, no ponto do mouse: 220 de dano × poder à distância num raio de 150 px, **derruba** por 1,2 s e joga longe; 5 estalos espalhados e um tremor forte da tela. O chão fica **em brasa** por 4 s (queimadura de 16 por segundo × poder à distância).

Quem mira a carga-mestra no inimigo forte leva a mestra e uma ou duas cargas pequenas. Medido no nível 20 (seção 4): uns 630 de dano num alvo só (3 vezes o Cartucho de Lume já reforçado pela vertente, quase 5 vezes o Cartucho comum) e uns 1.900 no total em 4 alvos.

### Build sugerida até o nível 20: "Bacamarte de festa"

| Nível | Ponto em | Gastos |
|---|---|---|
| 5, 6 | Carga Dobrada 1, 2 | 2 |
| 7 | Firme no Coice 1 | 3 |
| 8, 9, 10 | Cartucho Recheado 1, 2, 3 | 6 |
| 11 | Carga Dobrada 3 | 7 |
| 12, 13 | Chumbo e Lume 1, 2 | 9 |
| 14 | Coice Domado 1 | 10 |
| 15, 16 | Rastro de Pólvora 1, 2 | 12 |
| 17 | Firme no Coice 2 | 13 |
| 18 | Bafo de Pólvora | 14 |
| 19 | Coice Domado 2 | 15 |
| 20 | **Fogo na Pedreira** | 16 |

Ficam de fora: Firme no Coice 3 e Estrondo no Ouvido. Quem vai para o Maquinista e luta mais perto troca o Rastro de Pólvora pelo Estrondo no Ouvido e fecha o Firme no Coice.

## 4. Medição

Teste local no nível 20, com os atributos da sugestão de criação (sem itens: poder à distância ×1,29, de Lume ×1,24), todos os talentos da vertente no grau máximo, bonecos de treino a 200 px. Dano total em 3,6 s depois do uso, com críticos e queimaduras.

| Vertente (linha) | Habilidade | 1 alvo | 4 alvos (total) |
|---|---|---|---|
| Gatilho Ligeiro | Tiro de Pederneira (com Escola dos Becos) | 167 | 334 |
| Gatilho Ligeiro | Cartucho de Lume (sem talento) | 130 | 477 |
| Gatilho Ligeiro (Pistoleiro) | Rajada de Beco (com Escola dos Becos) | 176 | 207 |
| Gatilho Ligeiro | **Rua Varrida** | 688 | 922 |
| Gatilho Ligeiro (Pistoleiro) | **Rua Varrida** | 748 | 955 |
| Chumbo Grosso | Tiro de Pederneira (sem talento) | 135 | 270 |
| Chumbo Grosso (Bacamarteiro) | Cartucho de Lume (com Cartucho Recheado e Rastro) | 214 | 809 |
| Chumbo Grosso (Bacamarteiro) | Pólvora de Festa (com Cartucho Recheado) | 170 | 519 |
| Chumbo Grosso (Bacamarteiro) | **Fogo na Pedreira** | 627 | 1.934 |

A Rua Varrida é a suprema de alvo único (4 a 5 vezes uma ativa forte num alvo, uns 2 vezes em grupo). O Fogo na Pedreira é a de área (3 a 5 vezes num alvo, 2,4 vezes o Cartucho reforçado em grupo). O teste dos kits (`tools/testes/kits.gd --so=gatilho_ligeiro` e `--so=chumbo_grosso`) usa as duas e passa.

## 5. No código

| Onde | O quê |
|---|---|
| `data/classe_atirador.json` → `vertentes` | As duas vertentes, maestrias, talentos e supremas. Status, ajustes, modificadores e efeitos dos talentos são somados pelo `Personagem` sem código novo |
| `kit_atirador.gd` → `usar()` | Despacho das supremas: `rua_varrida` e `fogo_na_pedreira` (funcionam com a ação "suprema" ou "") |
| `kit_atirador.gd` → `finish_reload()` | Chama `_perfeita_dos_talentos()` na recarga perfeita: Na Hora Certa e Bafo de Pólvora |
| `kit_atirador.gd` → `_explosao_lume()` | Parâmetro novo `rastro` (padrão falso): a explosão principal do Cartucho acende o chão com o Rastro de Pólvora |
| `kit_atirador.gd` | Rua Varrida: `_varrida_t` (tempo que falta, desce no `tick`), trava o Disparo, passo a 60%, faixa e legenda na HUD; `configurar()` corta a varrida em andamento |

Os ids dos talentos são únicos no jogo (conferidos contra as outras classes). Arte provisória: a Rua Varrida usa `leque`, `capanga_rifle` e `estocada`; o Fogo na Pedreira usa `cartucho`, `repulsao` e a zona `brasa` do Artilheiro. Os ícones são `-1` até o Codex desenhar.

## 6. Perguntas para o Ulisses

1. **Duas vertentes bastam?** Uma terceira de caça e controle (marcas, rede, cerco) prepararia só a Volante. Uma de Lume e engenhoca prepararia Artilheiro e Maquinista, mas teria pouca coisa antes do 20.
2. **Os nomes.** Gatilho Ligeiro e Chumbo Grosso; Sol a Pino e Pólvora de Arroba; Rua Varrida e Fogo na Pedreira. Algum soa moderno ou violento demais para a classe da demo?
3. **Tiro de Misericórdia.** A bala final da Rua Varrida mira o inimigo com menos vida, o que tem cara de "acabar com quem já caiu". Prefere que mire o mais forte, ou o mais perto do mouse?
4. **Fogo na Pedreira e a Real Companhia.** As cargas de pedreira são as das pedreiras de Lume da Companhia. Isso liga o Atirador ao Maquinista e ao dilema das pedreiras (jornada do Maquinista). Faz sentido, ou a suprema deve vir só do batalhão do Crato (pólvora de festa)?
5. **Maestria de dano crítico com coeficiente 2.** Pode ser, ou prefere o mesmo coeficiente 1 para todas e uma base maior?
6. **O Próximo** adianta também a recarga da suprema. Fica assim, ou a suprema não deve ser adiantada por talento?
