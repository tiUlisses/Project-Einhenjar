# Vertentes do Mago: Fornalha e Esgrima de Lume

> **Proposta v0.1 (2026-12-02), para o Ulisses aprovar.** Nada aqui é decisão. Nomes, números e a divisão em duas vertentes são proposta.
> Regras gerais das vertentes (pontos de talento, maestria, supremas, esquema do JSON): [status-e-equipamentos.md](../status-e-equipamentos.md), seção 6. Árvore da classe: [personagem-e-progressao.md](../personagem-e-progressao.md), seção 6.2. Lore da classe: [jornadas-de-classe.md](../../lore/jornadas-de-classe.md).
> Dados em `data/classe_mago.json` → `vertentes`. Código dos talentos que mudam o kit e das supremas em `scripts/combat/kits/kit_mago.gd` (seção "Vertentes"); o desenho provisório das supremas está em `scripts/combat/kits/mago_suprema.gd`. Pedidos de arte: [skills-mago.md](../../arte/pedidos/skills-mago.md), seção "Vertentes e supremas".
> Este documento ainda não tem cópia online.

## 1. Resumo

A vertente é o tipo de árvore que o Mago monta a partir do nível 5. Ela não troca a linha nem a especialização: prepara o caminho para elas. O Mago tem duas vertentes, uma para cada linha da bíblia.

| Vertente | Foco | Prepara | Maestria | Suprema (nível 20, tecla Z) |
|---|---|---|---|---|
| **Fornalha** | Lume à distância: feitiço pesado, área e queima | Erudito, Arquimago, Bruxo | Tiragem: dano de Lume | Boca de Fornalha |
| **Esgrima de Lume** | Lâmina e Lume de perto: golpe, carga e aguentar o tranco | Lâmina Arcana, Benzedor de Guerra, Relampejante | Ferro e Lume: todo dano | Redemoinho de Lume |

**Pontos.** Do nível 5 ao 20 entram 16 pontos de talento. A suprema custa 1 e pede 10 pontos gastos na vertente, então sobram 15 para os talentos. Cada vertente tem 8 talentos com 18 graus no total: o jogador escolhe o que deixar de fora.

**Camadas.** Os talentos abrem por camada de pontos gastos na vertente: 0, 3, 6 e 9. Na prática, a camada 3 abre no nível 7, a 6 no 10 e a 9 no 13.

**O Lume cobra do corpo.** A Mana é o que o corpo aguenta canalizar. A Fornalha aguenta canalizar mais (Calo de Ensaio) e queima mais; a Esgrima aguenta apanhar (Avental de Fundição, Peito de Bigorna) e transforma o golpe recebido em Mana (Para-Raios).

**Por que duas e não três.** Uma terceira vertente de controle (prender, lentidão, calar) foi pensada para o Bruxo. Ficou de fora desta proposta por três motivos: o controle do Mago antes do nível 10 é pouco (lentidão da Válvula, atordoar do Estalo no grau 3) e a vertente ficaria vazia do 5 ao 9; prender e alargar o chão já são do Erudito (Cera de Lacre) e do Bruxo (Chão de Xique-Xique); e "calar" ainda não existe como estado no combate. Se o Ulisses quiser a terceira, a proposta é: maestria de controle, Válvula e Estalo que prendem, e a suprema "Lacre de Cartório" (um selo de cera enorme no chão que prende tudo dentro e deixa vulnerável). Ver a pergunta 1.

## 2. Fornalha

**Fantasia.** O mago de caldeira. Ele segura o feitiço até o ponteiro passar do vermelho, estoura em área e deixa o Lume queimando no alvo e no chão. É o operário que conhece a fornalha por dentro: sabe que o fogo pega melhor onde já queima e que a cinza guarda o calor.

**Prepara.** O Erudito (feitiço segurado: o Manômetro também sobe o Raio de Lume), o Arquimago (área enorme) e o Bruxo (dano que fica no alvo).

**Atributos sugeridos.** INT (poder de Lume, Mana máxima, recarga de Lume) e SOR (crítico e faixa azul do Diapasão mais larga). DES quase não mexe no Mago no código de hoje (ver a pergunta 7).

**Maestria: Tiragem** (`dano_lume`, coeficiente 1,0, base 8%). Como a chaminé que puxa o ar da fornalha: +8% de dano de Lume, e mais com a classificação Maestria dos equipamentos.

### Talentos

| Camada | Nível | Talento | Graus | O que faz | Como funciona |
|---|---|---|---|---|---|
| 0 | 5 | **Braço de Foguista** | 3 | +3%, 6% e 9% de dano de Lume | status `dano_lume_pct` |
| 0 | 6 | **Grelha Larga** | 2 | Brasa de Caldeira, Válvula de Escape e estouro do Lampião de Esquina (grau 3) com 12% e 25% mais área | ajuste `raio` |
| 0 | 7 | **Borralho** | 2 | Cada acerto da Brasa de Caldeira, do Lampião e da Boca de Fornalha deixa o alvo queimando por 3 s: 6 e 10 de dano por segundo × poder de Lume | kit, no acerto de feitiço de brasa |
| 3 | 8 | **Manômetro** | 3 | Dano máximo da Brasa de Caldeira (carga cheia) +10%, 20% e 30%; no Erudito, dano por segundo máximo do Raio de Lume +10%, 20% e 30% | ajustes `dano_max` e `dps_max` |
| 3 | 9 | **Calo de Ensaio** | 2 | +10% e 20% de Mana máxima; o Diapasão afinado devolve mais 5 e 10 de Mana | status `recurso_pct` e ajuste `mana_afinado` |
| 6 | 11 | **Rescaldo** (pede Borralho) | 2 | Feitiço (fora a Fagulha) que acerta um alvo queimando causa mais 15% e 30% do dano como dano extra | kit, no acerto de feitiço |
| 6 | 13 | **Fogo de Monturo** | 2 | O inimigo que você derrota estoura em brasa: 25 e 40 de dano × poder de Lume a até 80 px, e os vizinhos ficam queimando por 3 s (8 por segundo × poder de Lume). O estouro que derrota outro estoura de novo | kit, ao derrotar |
| 9 | 15 | **Cinza Quente** | 2 | A Brasa de Caldeira com carga cheia sempre deixa o chão em brasa (3 e 5 s), e o chão queima 25% e 50% mais | kit, no estouro da Brasa |

Total: 18 graus. Hoje a Brasa só deixa chão em brasa no grau 3; com a Cinza Quente, deixa em qualquer grau.

### Suprema: Boca de Fornalha

`boca_de_fornalha` · nível 20 · tecla Z · escala de Lume · 40 de Mana · recarga de 100 s

O mago risca no chão a boca de uma fornalha de Lume e abre a tampa. Primeiro ela puxa o ar, e quem está em volta é arrastado para a grelha. Depois sobe a labareda azul, e o chão fica em brasa.

| Tempo | O que acontece |
|---|---|
| 0 s | Paga 40 de Mana (metade com o Ouvido de Afinador no grau 3, se estiver afinado) e gasta o afinado. A grelha aparece no ponto do mouse, até 420 px, com o aviso no chão de 170 px de raio. O mago conjura parado por 0,6 s (menos com o Gesto Curto) |
| 0 a 1,2 s | A boca puxa o ar: a cada 0,1 s, os inimigos a até 280 px são arrastados para o centro (força 150; chefes e elites pela metade). A grelha esquenta do laranja ao ciano |
| 1,2 s | Sobe a labareda: 300 de dano × poder de Lume em 170 px de raio, com crítico, empurrão para fora (320) e queimadura de 22 por segundo × poder de Lume por 4 s. Conta como feitiço de brasa (Borralho, Rescaldo, Ensaio Combinado, Letra Miúda, praga do Mau-Olhado). Tremor de tela forte |
| 1,2 a 6,2 s | O chão fica em brasa por 5 s: quem fica dentro queima 14 por segundo × poder de Lume |

**Força.** Num alvo, 300 + 88 da queimadura + até 70 do chão: uns 450, contra uns 110 da Brasa de Caldeira cheia no grau 3 com o Manômetro no máximo. São cerca de 4 vezes a ativa mais forte da vertente, em área maior e com o puxão juntando o grupo.

### Build sugerida até o nível 20

| Nível | Ponto | Nível | Ponto |
|---|---|---|---|
| 5 | Braço de Foguista 1 | 13 | Manômetro 3 |
| 6 | Grelha Larga 1 | 14 | Braço de Foguista 2 |
| 7 | Borralho 1 | 15 | Cinza Quente 1 |
| 8 | Manômetro 1 | 16 | Cinza Quente 2 |
| 9 | Manômetro 2 | 17 | Braço de Foguista 3 |
| 10 | Borralho 2 | 18 | Grelha Larga 2 |
| 11 | Rescaldo 1 | 19 | Calo de Ensaio 1 |
| 12 | Rescaldo 2 | 20 | **Boca de Fornalha** |

Fica de fora: Calo de Ensaio 2 e Fogo de Monturo. Para grupos grandes (ou o Arquimago), troque o Rescaldo pelo Fogo de Monturo. Para quem vive sem Mana, troque a Grelha Larga 2 e o Braço de Foguista 3 pelo Calo de Ensaio 2 e 1 ponto a mais onde quiser.

## 3. Esgrima de Lume

**Fantasia.** O mago que luta encostado. Ele aprende na sala de esgrima de Lume da Lente Belmira Sampaio que o Lume corta melhor de perto e que o corpo aguenta mais do que a Escola ensina. Antes da lâmina (nível 10), luta com a Válvula de Escape no pé do inimigo e o Estalo Galvânico encostado; com ela, cada golpe carrega o próximo feitiço. A vertente é de quem fica na medida: perto o bastante para acertar e para apanhar.

**Prepara.** A Lâmina Arcana (Roda de Amolador e Para-Raios mexem no corte e na carga arcana), o Benzedor de Guerra (aguentar na frente do grupo) e o Relampejante (dano de perto e carga).

**Atributos sugeridos.** INT (feitiços e a suprema), FOR (o corte do Fio Carregado usa o poder corpo a corpo) e AGI (cadência do corte). VIT é a quarta escolha para quem apanha muito.

**Maestria: Ferro e Lume** (`dano`, coeficiente 1,0, base 8%). O fio e o feitiço saem da mesma mão: +8% de todo dano, golpe e feitiço, e mais com a classificação Maestria dos equipamentos.

### Talentos

| Camada | Nível | Talento | Graus | O que faz | Como funciona |
|---|---|---|---|---|---|
| 0 | 5 | **Avental de Fundição** | 3 | +5%, 10% e 15% de vida máxima | status `vida_pct` |
| 0 | 5 | **Dentro da Medida** | 3 | Com um inimigo a até 150 px, +4%, 8% e 12% de todo dano | kit: efeito curto renovado enquanto houver inimigo perto (aparece na lista de efeitos) |
| 0 | 6 | **Válvula Aberta** | 2 | Válvula de Escape com +20% e 40% de dano e 1 e 2 s a menos de recarga | ajustes `dano` e `recarga` |
| 3 | 8 | **Peito de Bigorna** | 2 | Levar um golpe tem 25% e 40% de chance de dar escudo de 6% e 8% da vida máxima por 4 s (1 vez a cada 8 s) | efeito `ao_receber_escudo` |
| 3 | 10 | **Roda de Amolador** | 3 | Na Lâmina Arcana: o corte do Fio Carregado e a Lâmina de Lume com 8%, 16% e 24% mais dano | ajustes `dano_min`, `dano_max`, `dano` e `por_carga` |
| 6 | 11 | **Para-Raios** | 2 | Cada golpe recebido devolve 4 e 8 de Mana (1 vez por segundo); no grau 2, na Lâmina Arcana, também enche 1 carga | kit, no golpe recebido (tique de queimadura e sangramento não conta) |
| 6 | 13 | **Malho de Fundição** (pede Válvula Aberta) | 1 | A Válvula de Escape derruba por 0,6 s quem acerta (chefes não) | kit, na Válvula |
| 9 | 15 | **Último Turno** | 2 | Abaixo de 35% da vida: 10% e 15% de mitigação e +10% e 20% de dano por 6 s (1 vez a cada 30 s) | efeito `vida_baixa_buff` |

Total: 18 graus.

### Suprema: Redemoinho de Lume

`redemoinho_de_lume` · nível 20 · tecla Z · escala de Lume · 30 de Mana · recarga de 95 s

O mago gira com a lâmina acesa e vira um redemoinho de poeira e Lume, como os que correm pela estrada no verão. Puxa quem está perto, corta tudo em volta e se desfaz num estouro que derruba. Funciona com ou sem a Lâmina Arcana.

| Tempo | O que acontece |
|---|---|
| 0 s | Paga 30 de Mana e gasta o afinado. O mago fica "protegido" (30% menos dano) pelos 2,5 s do giro e já dá o primeiro corte |
| 0 a 2,5 s | Gira andando a 75%. A cada 0,25 s corta tudo a até 115 px (28 de dano × poder de Lume, com crítico) e puxa para perto os inimigos a até 200 px (força 90; chefes pela metade). Nada de clique nem de outra técnica no giro; o Espaço funciona |
| 2,5 s | Estouro a até 160 px: 110 de dano × poder de Lume, empurrão (300) e derrubado por 0,8 s (chefes não). Na Lâmina Arcana, a carga arcana enche (a elétrica também, e aí as Luvas de Cobre começam a contar) |

**Força.** Num alvo que fica no giro: 11 cortes de 28 e o estouro de 110, uns 420. A Lâmina de Lume com 5 cargas no grau 3 e a Roda de Amolador no máximo dá uns 117: são cerca de 3,6 vezes, em área e com o grupo puxado para dentro. A barra acima dos atalhos mostra o tempo que falta do giro.

### Build sugerida até o nível 20

| Nível | Ponto | Nível | Ponto |
|---|---|---|---|
| 5 | Dentro da Medida 1 | 13 | Malho de Fundição |
| 6 | Válvula Aberta 1 | 14 | Dentro da Medida 3 |
| 7 | Avental de Fundição 1 | 15 | Último Turno 1 |
| 8 | Peito de Bigorna 1 | 16 | Último Turno 2 |
| 9 | Dentro da Medida 2 | 17 | Roda de Amolador 3 |
| 10 | Roda de Amolador 1 (com a Lâmina Arcana) | 18 | Para-Raios 2 |
| 11 | Para-Raios 1 | 19 | Avental de Fundição 2 |
| 12 | Roda de Amolador 2 | 20 | **Redemoinho de Lume** |

Fica de fora: Avental de Fundição 3, Válvula Aberta 2 e Peito de Bigorna 2. Quem segue o Erudito com esta vertente troca a Roda de Amolador pela Válvula Aberta 2, o Avental 3 e o Peito de Bigorna 2.

## 4. Interações com o resto do kit

- **Afinado.** As duas supremas gastam o afinado do Diapasão e saem com o dano multiplicado (×1,5 a ×1,9), como os outros feitiços de dano. Ver a pergunta 4.
- **Celeridade e INT.** A recarga das supremas cai com a celeridade dos itens e com a INT (recarga de Lume), como as outras técnicas de Lume.
- **Fora da vertente.** Talento só vale com a sua vertente escolhida. Trocar de vertente devolve os pontos e tira a suprema do Z.
- **Linhas.** Manômetro (Raio de Lume) e Roda de Amolador (Fio Carregado e Lâmina de Lume) só fazem efeito com a linha certa. A descrição avisa.

## 5. Como foi testado

`tools/testes/kits.gd` com `--so=fornalha` e `--so=esgrima_de_lume`: o teste escolhe a vertente, aprende tudo no grau máximo no nível 35 e usa cada ativa e a suprema nos bonecos de treino. As duas saem com dano, sem erro de script.

## 6. Perguntas para o Ulisses

1. **Duas ou três vertentes?** A proposta tem duas (Fornalha e Esgrima de Lume). A terceira seria de controle, para o Bruxo, com a suprema "Lacre de Cartório". Vale fazer agora, ou o controle fica no Erudito e no Bruxo?
2. **Nomes.** Fornalha, Esgrima de Lume, Tiragem, Ferro e Lume, Boca de Fornalha, Redemoinho de Lume e os 16 talentos. Algum troca?
3. **Suprema gasta Mana?** Proposta: sim (40 e 30), porque no Mago todo feitiço gasta Mana. A outra opção é só a recarga longa.
4. **Afinado na suprema.** A suprema afinada sai com até ×1,9. Fica assim, ou a suprema ignora o afinado (e não o gasta)?
5. **Esgrima antes da lâmina.** Do nível 5 ao 9, a Esgrima luta com a Válvula de Escape e o Estalo Galvânico. Serve, ou a vertente deveria dar um golpe de lâmina desde o nível 5?
6. **Talentos de linha.** Manômetro e Roda de Amolador mexem em habilidades da linha (Raio de Lume, Fio Carregado, Lâmina de Lume) e não fazem nada em outra linha. Serve, ou cada talento deve valer em qualquer linha?
7. **DES no Mago.** A classe sugere DES 7, mas no código de hoje a DES quase não muda nada no Mago (o manuseio não acelera a conjuração dele). A DES passa a acelerar a carga dos feitiços segurados, ou a sugestão muda?

## 7. Termos novos (proposta, para o glossário)

| Termo | Significado |
|---|---|
| Fornalha | Vertente do Mago de Lume à distância: feitiço pesado, área e queima |
| Esgrima de Lume | Vertente do Mago de lâmina e Lume de perto; também a arte ensinada na sala de esgrima da Escola |
| Tiragem | Maestria da Fornalha: mais dano de Lume, como a chaminé que puxa o ar |
| Ferro e Lume | Maestria da Esgrima de Lume: mais dano de golpe e de feitiço |
| Boca de Fornalha | Suprema da Fornalha: grelha de Lume no chão que puxa o ar e solta a labareda |
| Redemoinho de Lume | Suprema da Esgrima de Lume: o mago gira como o redemoinho da estrada e corta tudo em volta |
| Medida | Na esgrima, a distância em que o golpe alcança ("dentro da medida") |
