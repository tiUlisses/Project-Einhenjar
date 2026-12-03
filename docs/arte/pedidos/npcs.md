# Pedidos de arte: NPCs do prólogo

Este documento preserva as encomendas originais e as referências de desenho do prólogo. O [roadmap do elenco](../roadmap-elenco.md#prólogos-e-origens) registra a arte disponível na demo de seis escolas, inclusive os retratos dos interlocutores e a Mestra Benvinda da Roda da Estiva. A tabela e as anotações de cada encomenda abaixo descrevem a situação na data do pedido.

Nome, cargo, voz, quest e arte de hoje vêm dos dados do jogo. Idade, corte de roupa, adereço, gesto e paleta de quem a lore não descreve são **proposta**, tirada do tom das falas, das fichas dos roteiristas e dos documentos de facções. O Ulisses pode mudar qualquer uma delas antes do desenho.

Legenda e formato geral: [README desta pasta](README.md). Formato das folhas: [guia do elenco em anime compacto](../anime-compacto/README.md). Estágio de cada figura na fila nominal: [roadmap do elenco](../roadmap-elenco.md#prólogos-e-origens).

## Legenda do pedido original

- ✔ **Pronta:** folha anime própria e, se a figura fala, retrato de diálogo.
- ◐ **Emprestada:** folha anime de outra figura (dita qual). Precisa de folha própria.
- ○ **Camadas:** boneco montado com as camadas da arte antiga (`assets/sprites/camadas/pistola`, campo `"look"`). Precisa de folha e, se fala, de retrato.

## Onde a arte entra

**Folha.** `assets/visuais/<arquivo>.png`, no formato anime compacto dos moradores: células de 128 × 128 px, chão no pixel (64, 107), uma linha por direção na ordem L, SE, S, SO, O, NO, N e NE, e 10 colunas. As colunas 0 a 3 são o repouso (200 ms por quadro) e as colunas 4 a 9 são a caminhada (120 ms). A folha mede 1280 × 1024 px, como `jangadeiro.png`, `tia_simoa.png`, `joana.png` e `dragao.png`. O código conta as colunas pela largura, então uma folha maior, com guarda, ação, dano e queda, também funciona. Hoje o NPC só usa repouso e caminhada e se vira para o jogador que chega perto.

**JSON.** No registro do NPC, em `data/npcs.json` ou em `data/npcs/classe_<classe>.json`, troque o campo `"look"` por `"folha": "<arquivo>"`, sem a extensão. O `"look"` precisa sair: enquanto ele existir, `scripts/actors/npc.gd` monta o boneco em camadas e não usa a folha. Os campos `"nome"`, `"escala"` e `"brilho"` continuam. A variante `<id>@<classe>` vale só na campanha daquela classe, então cada mestre e cada colega ganha a folha no arquivo da sua escola. Os nomes de arquivo deste pedido são proposta; o que vale é o que estiver no campo `"folha"`.

**Retrato.** `assets/interface/<arquivo>.png`, com 192 × 192 px, como os retratos da greve. O retrato é um busto que repete em primeiro plano o cabelo, a gola, a pele e o adereço do sprite. A caixa de diálogo acha o retrato sozinha, sem mudar código: procura o NPC do elenco cujo `"nome"` é o `"quem"` da fala e usa o arquivo do campo `"retrato"` desse NPC (sem extensão) ou, sem ele, `assets/interface/retrato_<id>.png`. Numa variante de escola, procura primeiro `retrato_<id>_<classe>.png` (por exemplo `retrato_hipolito_espadachim.png` para o Major) e só volta para `retrato_<id>.png` quando a base é a mesma pessoa (Damiana). Pela decisão de 2026-12-01, só quem fala ganha retrato.

**O que o código desenha.** A chuva da Prova, que cai sobre o jogador, Damiana e os dois alunos de outras escolas, e o brilho de chuva nos ombros dos Despertos são efeitos de código. Não pinte roupa molhada nem brilho na folha.

**Conferência.** Siga o [padrão de arte do elenco](../anime-compacto/README.md#padrão-de-arte-do-elenco). Confira o encaixe entre cabeça, pescoço e gola nas oito vistas, a passada de frente e de costas e a escala ao lado do jogador no cais e no mapa onde a figura aparece (escola, rua do Comércio ou Passeio Público). Compare o retrato com o sprite. Para ver cada figura no jogo, use **Testar do início** com a classe da campanha, ou o teste de fumaça, que salva capturas de cada mapa e diálogo:

```
xvfb-run godot --path . --rendering-driver opengl3 -s tools/smoke_test.gd -- /tmp/capturas brigada --classe=mago
```

O segundo argumento escolhe o abrigo da noite: `brigada` mostra o inspetor na manhã seguinte, `gabinete` mostra Olímpia e `escola` mostra o mestre. Nicolau ou Henriqueta aparecem na saída conforme o destino do livro-caixa na greve.

## Fila por prioridade

Quem fala mais vem primeiro. Os cinco mestres e Damiana estão no topo. A coluna de balões conta as falas escritas para a figura numa campanha, inclusive as variantes por origem e por momento, então uma partida mostra menos que isso. Os nomes Esméria e Romão e o tangerino sem nome que leva o recado ao Pouso são propostas dos roteiristas das escolas; as perguntas estão em [pendências](../../pendencias.md#prólogo-das-escolas-2026-12-02).

| # | Id | Nome | Campanha | Balões | Retrato | Arte hoje | Folha proposta |
|---|---|---|---|---:|---|---|---|
| 1 | `hipolito` | Sargento Hipólito Moreira | Atirador | 61 | sim | ○ camadas | `hipolito` |
| 2 | `hipolito@espadachim` | Major Olegário Guedes | Espadachim | 63 | sim | ○ camadas | `olegario` |
| 3 | `hipolito@mago` | Lente Vicência Lacerda | Mago | 62 | sim | ○ camadas | `vicencia` |
| 4 | `hipolito@arqueiro` | Mestre Tibúrcio Nogueira | Arqueiro | 62 | sim | ○ camadas | `tiburcio` |
| 5 | `hipolito@acolito` | Padre-mestre Pacífico Teles | Acólito | 61 | sim | ○ camadas | `pacifico` |
| 6 | `damiana` e `damiana@<classe>` | Damiana Rabelo | as cinco | 21 | sim | ○ camadas no Atirador; ◐ folha de jogador nas outras | `damiana` e `damiana_<classe>` |
| 7 | `querino` | Dr. Querino Bastos | as cinco | 16 | sim | ○ camadas | `querino` |
| 8 | `higino` | Higino Portela | as cinco | 13 | sim | ○ camadas | `higino` |
| 9 | `moradora` | Moradora do bairro | as cinco | 13 | sim | ○ camadas | `moradora` |
| 10 | `jornaleiro` | Jornaleiro da Gazeta | as cinco | 12 | sim | ○ camadas | `jornaleiro` |
| 11 | `venancio` | Venâncio Sá | as cinco | 11 | sim | ○ camadas | `venancio` |
| 12 | `olimpia` | Olímpia Sales | as cinco | 10 | sim | ○ camadas | `olimpia` |
| 13 | `inspetor` | Inspetor da Brigada | as cinco | 10 | sim | ○ camadas | `inspetor` |
| 14 | `nicolau` | Nicolau Sobreira | as cinco | 9 | sim | ○ camadas | `nicolau` |
| 15 | `henriqueta` | Dona Henriqueta Studart | as cinco | 9 | sim | ○ camadas | `henriqueta` |
| 16 | `menino` | Menino do Mucuripe | Atirador, Espadachim, Mago, Acólito | 7 a 8 | sim | ◐ folha do jangadeiro | `menino_mucuripe` |
| 17 | `menino@arqueiro` | Tangerino | Arqueiro | 8 | sim | ○ camadas | `tangerino` |
| 18 | `aluno_pouso` | Crispim | Atirador, Espadachim, Mago, Acólito | 6 | sim | ○ camadas | `crispim` |
| 19 | `aluno_pouso@arqueiro` | Esméria | Arqueiro | 6 | sim | ◐ folha de jogadora do Atirador | `esmeria` |
| 20 | `feirante` | Feirante | as cinco | 5 | sim | ○ camadas | `feirante` |
| 21 | `aluno_seminario` | Macário | Atirador, Espadachim, Mago, Arqueiro | 4 | sim | ○ camadas | `macario` |
| 22 | `aluno_seminario@acolito` | Romão | Acólito | 4 | sim | ○ camadas | `romao` |
| 23 | `diogenes` | Diógenes Cunha | as cinco | 3 | sim | ○ camadas | `diogenes` |
| 24 | `familiar` | Familiar do Santo Ofício | as cinco | 0 | não | ○ camadas | `familiar` |
| 25 | `desperto_1`, `desperto_2`, `desperto_3` | Desperto, Desperta, Desperto | as cinco | 0 | não | ○ camadas | `desperto_1` a `desperto_3` |

O retrato fica em `assets/interface/`: ou com o nome que o campo `"retrato"` do NPC indicar (proposta: o mesmo nome da folha), ou como `retrato_<id>.png` sem mexer no JSON.

## Os cinco mestres

O mestre aparece nas mesmas etapas em todas as escolas, sempre no mapa `escola` (provisório, o mesmo para as cinco) e uma vez no Passeio Público:

- `fortaleza_prologo_escola`: `falar_mestre` (a aula), as falas do treino em `recarregar_perfeito`, `esquivar` e `usar_habilidade`, depois `ouvir_recados` e `voltar_escola`. Também tem conversa livre no mapa.
- `fortaleza_prologo_prova`: `falar_mestre_prova`, perto da roda do Passeio Público.
- `fortaleza_prologo_noite_dos_tocados`: `amanhecer`, se o abrigo da noite foi a escola.
- `fortaleza_prologo_chamado`: `falar_mestre_chamado`. Na Academia, essa etapa leva o Espadachim direto ao centro, pela muralha. Na Escola Arcana, ela dá ao Mago o Frasco da Lente (`frasco_lente`).
- `fortaleza_prologo_saida`: `carta_de_oficio`, quando o mestre entrega a carta de ofício com o verso em branco.

Os cinco voltam nas jornadas de formatura propostas em `docs/lore/jornadas-de-classe.md`, então a folha e o retrato do prólogo são a identidade deles daí em diante. Todos têm a escala de adulto ao lado do jogador.

### 1. Sargento Hipólito Moreira
`hipolito` · mestre da Escola de Tiro da Guarda Nacional · campanha do Atirador · cerca de 61 balões · retrato: sim

- **Voz.** Seco e curto, no imperativo. Faz vista grossa: "Não vi recado nenhum. Volta antes da chamada." Conta as cargas da Caixa, marca presença no caderno da chamada "com a minha letra" e toma café de pé no portão, olhando o mar.
- **Ponto de partida da encomenda.** ○ Camadas em `data/npcs.json`: corpo `cavaleiro` azul (#2f3f5a), cabeça `barbaro` escura (#2e1f19), bigode, pele 3. Não tem arma nem boné.
- **Pedido.** Homem de uns quarenta e cinco anos, atarracado e firme, com o peso nos calcanhares. Farda azul-ferrete da Guarda Nacional gasta de sol: dólmã de botões de latão, divisas de sargento na manga, cinto de couro com patrona, calça clara com areia das dunas e botina. Barretina baixa ou boné de pala da Guarda. Pele morena, cabelo escuro curto, bigode cheio e costeletas. Garrucha de cano longo no cinto e o caderno da chamada debaixo do braço, com um toco de lápis. Em repouso, segura uma caneca de folha com café ou cruza as mãos atrás das costas, e olha para o lado, nunca de frente para o aluno.
- **Paleta.** Azul da Guarda #2f3f5a, latão #ebc888 (a cor do Atirador), couro castanho e areia.
- **Distinguir de.** Do Major Olegário, que é mais velho, grisalho, de farda mais escura e formal, com dragonas e sabre. De Romão, aluno da mesma Guarda, jovem e sem divisas.

### 2. Major Olegário Guedes
`hipolito@espadachim` · mestre da Academia de Armas do Império · campanha do Espadachim · cerca de 63 balões · retrato: sim

- **Voz.** Imperativo formal ("execute", "volte", "marche"). Escreve tudo no relatório e fala do Império. Nunca fala em réis. Chama de "aluno" antes da chuva e de "cadete" depois. Toma café de pé no pátio, abotoado até o queixo, e espera no portão com as mãos para trás.
- **Ponto de partida da encomenda.** ○ Camadas em `data/npcs/classe_espadachim.json`: corpo `cavaleiro` azul-escuro (#1f2a44), cabeça `cavaleiro` grisalha (#9a958c), bigode, capa `capa_cavaleiro` escura (#14161f), pele 2. Fica sem sabre e sem quepe, porque essas camadas não existem.
- **Pedido.** Uns cinquenta e cinco anos, alto, costas retas de parada. Cabelo grisalho curto, bigode grisalho espesso e suíças aparadas, pele morena clara. Farda azul-escura do Exército imperial, de gola alta, botões dourados, dragonas de major e faixa vermelha na cintura. Sabre de oficial na bainha, do lado esquerdo. Luvas brancas, botas pretas engraxadas e quepe escuro de pala curta. No bolso do peito, um caderninho de relatório com o lápis preso. Em repouso, mãos para trás e queixo erguido, com o olhar de quem anota tudo.
- **Paleta.** Azul-escuro #1f2a44, dourado dos botões e das dragonas, faixa vermelha, branco das luvas e o couro claro da classe (#e4b27b) na bainha.
- **Distinguir de.** Do Sargento Hipólito: farda mais escura e formal, cabelo grisalho e sabre no lugar da arma de fogo. Da Damiana da Academia, que usa a dólmã de aluna.

### 3. Lente Vicência Lacerda
`hipolito@mago` · mestra da Escola de Ciências Arcanas, ligada ao Gabinete · campanha do Mago · cerca de 62 balões · retrato: sim

- **Voz.** Trata o aluno por "você", no imperativo formal ("Traga", "Vá", "Conjure"), e chama a colega pelo sobrenome, "Rabelo". Mede e pesa tudo e repete "eu anoto". Nunca diz "não sei" e nunca pede desculpa. Pesa o guarda-pó molhado numa balança de latão, segura o papel do recado contra o lampião como quem lê um termômetro e entrega um frasco: "Traga uma gota do que aquilo sangrar."
- **Ponto de partida da encomenda.** ○ Camadas em `data/npcs/classe_mago.json`: corpo `mago` (#3a2c3f), cabeça `mago` grisalha (#a8a29a), óculos, capa `capa_mago` preta (#18141c), pele 1.
- **Pedido.** Mulher de uns cinquenta anos, alta, magra e de postura reta. Cabelo grisalho num coque baixo, atravessado por um lápis. Óculos de aro de latão. Beca preta de lente sobre vestido ameixa-escuro de gola alta. Avental curto de lona, com manchas de cobre e uma queimadura azul de Lume. No cinto, um diapasão de latão e dois frascos de vidro com rolha de cortiça. Caderno de capa de couro numa mão e luva de couro só na outra. Pele clara. Gestos de pesar, anotar e erguer papel contra a luz.
- **Paleta.** Preto da beca, ameixa-escuro (#3a2c3f), latão dos óculos e do diapasão, cobre e uma marca de azul de Lume.
- **Distinguir de.** De Olímpia Sales, que também é do Gabinete e usa óculos e frascos. Vicência é mais velha, grisalha, de beca preta, parada e formal. Olímpia é mais nova, de verde, desarrumada e sempre em movimento.

### 4. Mestre Tibúrcio Nogueira
`hipolito@arqueiro` · mestre do Pouso da Liga dos Mateiros e Vaqueiros, no curral da feira de gado · campanha do Arqueiro · cerca de 62 balões · retrato: sim

- **Voz.** Fala curta de vaqueiro e trata o aluno por "tu". Nunca faz pergunta e nunca diz que tem medo, só "Não gosto disso aí". Mede o tempo pelo sol. Toma café encostado na cerca, olhando a estrada do sertão, e trança a mesma corda de caroá enquanto o recado passa. Assina a carta de ofício "com letra de quem aprendeu tarde", com o selo da Liga em cera.
- **Ponto de partida da encomenda.** ○ Camadas em `data/npcs/classe_arqueiro.json`: corpo `barbaro` cor de couro (#6b4226), cabeça `barbaro` grisalha (#b8b2a8), chapéu de couro (#3a2414), bigode, capa `capa_barbaro` (#4a2e1c), pele 4. A camada do bigode não tem máscara, então o bigode não sai grisalho. Não tem arco.
- **Pedido.** Velho mateiro de sessenta e poucos anos, magro e seco. Pele morena curtida de sol, rugas fundas no canto dos olhos de quem olha o horizonte, cabelo e bigode grisalhos. Chapéu de couro de aba curta com barbicacho. Gibão e guarda-peito de couro curtido, gastos nos cotovelos, perneiras e alpercatas. Arco longo de madeira escura atravessado nas costas, aljava de couro cru e uma corda de caroá enrolada no ombro. Postura de quem espera a caça: o peso numa perna e as mãos quietas. Não leva arma de fogo.
- **Paleta.** Couro curtido (#6b4226 e #4a2e1c), grisalho, palha clara do caroá e poeira de curral.
- **Distinguir de.** De Crispim, aluno do Pouso, que é jovem e de gibão curto. Do vaqueiro Desperto do Mercado (`desperto_1`) e do Tangerino. Tibúrcio é o único velho dos quatro e o único com arco longo e corda de caroá.

### 5. Padre-mestre Pacífico Teles
`hipolito@acolito` · mestre do Seminário da Província, no claustro perto da Sé · campanha do Acólito · cerca de 61 balões · retrato: sim

- **Voz.** Manso e prático. Mede o tempo em reza (Ave-Maria, Credo, Ângelus, matinas e completas) e nunca diz "tocado". Não mente: cala, ou diz meia verdade e pede perdão a Deus por ela. Reza o breviário de pé na portaria. No chamado, derrete na chama a vela do recado, traça uma cruz na testa do Desperto sem dizer nada e tira do cordão a chave da sacristia.
- **Ponto de partida da encomenda.** ○ Camadas em `data/npcs/classe_acolito.json`: corpo `mago` preto (#1c1a20) como batina, cabeça `barbaro` grisalha (#a29c92), calva e de barba, capa `capa_ladino` vinho (#5a1f2a) como estola, pele 2.
- **Pedido.** Padre de uns sessenta anos, magro, de pele morena clara. Calvo no alto, com uma coroa de cabelo curto e barba rente, os dois grisalhos. Olhar baixo e manso. Batina preta surrada abotoada até os pés e estola vinho desbotada nos ombros. Terço de contas de madeira escura no cinto, cordão no pescoço com a chave grande da sacristia, breviário na mão e alpercatas de couro. Em repouso, mãos cruzadas na frente e ombros um pouco curvados de quem reza de joelhos.
- **Paleta.** Preto gasto da batina, vinho desbotado (#5a1f2a), madeira escura das contas e latão da chave.
- **Distinguir de.** De Macário, seminarista jovem e sem estola. Dos familiares do Santo Ofício e de Venâncio Sá, que são leigos, de capuz ou casaca, sem batina nem estola.

## Damiana Rabelo

### 6. Damiana Rabelo
`damiana` (Escola de Tiro, em `data/npcs.json`) e `damiana@espadachim`, `damiana@mago`, `damiana@arqueiro`, `damiana@acolito` · colega do Desperto na mesma escola · as cinco campanhas · cerca de 21 balões em cada · retrato: sim

- **Quem é e onde aparece.** Colega do mesmo ano, deve 412 mil-réis à Caixa de Mérito Studart. Passa na Prova, chove nela e assina o contrato de tutela da Casa Studart na noite dos tocados. Aparece no mapa `escola` em `falar_mestre` e `voltar_escola` de `fortaleza_prologo_escola`, com conversa livre até assinar. No Passeio Público, fica durante `fortaleza_prologo_prova` e sai de cena em `falar_damiana` de `fortaleza_prologo_noite_dos_tocados`. Volta na Fase 2, no arco `fortaleza_damiana_tutela`.
- **Voz.** Conta tudo: dívida, golpes e dias. "Já dobrei a farda três vezes. Eu passo. Tenho que passar." Esconde a mão que treme e olha a pena do procurador por mais tempo do que devia.
- **Ponto de partida da encomenda.** Na Escola de Tiro, ○ camadas: corpo `ladino` ameixa (#5a3470), cabeça `mago` escura, garrucha, pele 4. Nas outras quatro escolas, ◐ a folha de jogador da classe: `espadachim_c1_r0_equipado` (Trança lateral e Dólmã da Academia), `mago_c1_r0_equipado` (Risca lateral e Casaca do Gabinete), `arqueiro_c1_r0_equipado` (Duas tranças e Capa de mateiro) e `acolito_c1_r1_equipado` (Crespo rente e Sobrepeliz de romaria). Quem cria um personagem com a mesma combinação de cabelo e traje fica idêntico a ela. Não tem retrato.
- **Pedido.** O mesmo rosto, o mesmo cabelo e a mesma marca nas cinco escolas. Só o figurino e a arma mudam, porque ela estuda a classe do jogador. É proposta: a pergunta "Um rosto para Damiana" está em [pendências](../../pendencias.md#todas-as-escolas).
  - **Corpo e rosto.** Jovem da idade do Desperto, magra, pele morena (a pele 4 da base). Postura de quem economiza movimento.
  - **Cabelo (igual nas cinco).** Proposta: uma trança só, grossa e curta, que nasce na nuca e para no meio das costas, com a ponta presa por uma fita cor de telha. O cabelo não pode repetir nenhuma das dez opções do jogador (Coque alto com fita, Trança lateral, Cachos de cobre, Risca lateral, Cachos com lenço, Duas tranças, Ondas prateadas, Crespo rente, Coque cacheado baixo e Cachos soltos curtos) nem as tranças de Joana Quitéria.
  - **Marca própria (igual nas cinco).** A fita cor de telha e a promissória da Caixa dobrada em quatro, presa no cinto com a ponta para fora. Tudo nela é fiado e remendado com capricho: remendos limpos e roupa passada. Evite o ameixa do boneco de hoje, porque ameixa e verde são as cores de Joana Quitéria.
  - **Gesto.** Em repouso, conta nos dedos ou aperta a promissória. Num dos quatro quadros de repouso, a mão livre treme um pouco.

  | Escola | Figurino | Arma | Folha |
  |---|---|---|---|
  | Escola de Tiro da Guarda Nacional | Farda de aluna da Guarda: dólmã curta azul-ferrete, remendada nos cotovelos, calça clara e botina | Garrucha | `damiana` |
  | Academia de Armas do Império | Dólmã de aluna da Academia, remendada mas passada | Espada curta na cinta e broquel leve de madeira e couro | `damiana_espadachim` |
  | Escola de Ciências Arcanas | Guarda-pó escuro de aluna, de punhos gastos e remendados | Grimório de capa remendada, preso com tira de couro e com a etiqueta da Caixa de Mérito | `damiana_mago` |
  | Pouso da Liga dos Mateiros e Vaqueiros | Colete de couro cru de aluna do Pouso sobre camisa de algodão | Arco e uma aljava que não seja a do jogador | `damiana_arqueiro` |
  | Seminário da Província | Hábito de aluna do último ano | Terço e bordão | `damiana_acolito` |

- **Como produzir.** Um corpo e cinco figurinos na mesma matriz, como as combinações de traje das classes. Uma folha só, com troca de arma, não basta, porque a roupa da escola faz parte da história (farda, guarda-pó e hábito fiados pela Caixa). Dez colunas bastam hoje. Se ela lutar na Fase 2, a folha ganha as colunas de combate sem mudar código.
- **JSON.** `"folha": "damiana"` no registro `damiana` de `data/npcs.json` e `"folha": "damiana_<classe>"` em cada `damiana@<classe>`.
- **Retrato.** `retrato_damiana.png` serve às cinco escolas. Um retrato por escola também funciona sem código: `retrato_damiana_<classe>.png` vale na campanha daquela classe e tem prioridade. Enquadre rosto, trança e fita, com uma gola de camisa de algodão cru que caiba sob qualquer figurino.

## Elenco da Prova e da cidade

### 7. Dr. Querino Bastos
`querino` · procurador da Casa Studart · as cinco campanhas · cerca de 16 balões · retrato: sim

- **Onde aparece.** No Passeio Público, durante `fortaleza_prologo_prova` e a noite dos tocados. Na abertura da Prova, abre o livro de contratos na primeira fila. Em `depois_da_chuva`, oferece a tutela aos quatro serenados. Tem conversa livre e, em `falar_damiana`, lê o contrato de Damiana e sai com ela. Assina o cartão preso ao contrato de tutela nas cartas da saída ("Dr. Q. Bastos"). Pelo documento de facções, guarda o Sinete do Mercador, o anel que sela as promissórias e as tutelas da Casa.
- **Voz.** Cortês e contábil: "Fique à vontade", "Isso custa. Tudo custa.", "Cláusula quarta: exclusividade do dom". Não levanta a voz.
- **Ponto de partida da encomenda.** ○ Camadas: corpo `mago` preto (#1e1e24), cabeça `ladino` grisalha (#6a6a6a), cartola preta, óculos, pele 1.
- **Pedido.** Homem de uns cinquenta anos, magro, de mãos finas. Sobrecasaca cinza-chumbo bem cortada, colete creme com corrente de relógio, gravata de laço escura e calça listrada. Cabelo grisalho penteado rente, costeletas aparadas e óculos de aro de ouro. Pele clara. A pasta de couro castanho com fecho de latão, onde guarda as promissórias, e a pena. No dedo, um anel de sinete. Em repouso, lê por cima dos óculos com a pasta aberta.
- **Paleta.** Cinza-chumbo, creme, ouro velho e castanho do couro.
- **Distinguir de.** Do Cobrador, que fica atrás da cadeira dele, de cartola preta, gola alta, livro e rosto sem feições. Querino precisa de rosto bem desenhado, de roupa cinza em vez de preta e do chapéu na mão ou debaixo do braço, não na cabeça. De Higino, pelo corte caro e pela limpeza.

### 8. Higino Portela
`higino` · fiscal da Província no Mercado Central, posto pela Casa Studart · as cinco campanhas · cerca de 13 balões · retrato: sim

- **Onde aparece.** No mapa `centro`, no Mercado. Recebe o recado do mestre em `fazer_recados` de `fortaleza_prologo_escola` e tem conversa livre que muda com o andamento do prólogo. No futuro hub do Mercado, cobra a taxa do Cartório.
- **Voz.** Conta tudo em voz alta: "Eu só anoto." "Tudo é hoje." Lembra das três semanas de taxa que a banca da Raimunda deve.
- **Ponto de partida da encomenda.** ○ Camadas: corpo `mago` castanho (#73472a), cabeça `barbaro`, cartola castanha (#3a2a1a), pele 2.
- **Pedido.** Homem de meia-idade, de barriga de quem passa o dia sentado. Sobrecasaca castanha puída nos punhos, colete com um botão faltando e chapéu de feltro baixo, de aba curta. O livro de taxas aberto no antebraço, um lápis atrás da orelha e um saquinho de moedas no cinto. Em repouso, molha o lápis na língua e anota, ou conta nos dedos.
- **Paleta.** Castanho gasto, papel amarelado e o cobre das moedas.
- **Distinguir de.** De Querino e do Cobrador: sem cartola, que fica para a gente da sala e para o Faminto. Higino é do balcão.

### 9. Moradora do bairro
`moradora` · moradora do bairro do Lume racionado · as cinco campanhas · cerca de 13 balões · retrato: sim

- **Onde aparece.** No mapa `centro`, no bairro de baixo, junto do lampião que apaga às oito. Recebe o recado em `fazer_recados`, comenta o beco quando `limpar_beco` termina e tem conversa livre.
- **Voz.** Aflita e direta. O marido tosse azul desde a fábrica, a Companhia não volta. "Vai com Deus. E volta."
- **Ponto de partida da encomenda.** ○ Camadas: corpo `ladino` vermelho (#a8322a), cabeça `capuz` creme (#d8d2c4), pele 5.
- **Pedido.** Mulher de uns quarenta anos, de pele escura e magra. Saia de chita desbotada em azul e terra, blusa de algodão, avental, lenço amarrado na nuca e chinelo de couro. Um pano de prato no ombro e fuligem na barra da saia. Em repouso, cruza um braço no peito e, no gesto de fala, aponta o lampião.
- **Paleta.** Azul desbotado, terra, algodão cru e fuligem.
- **Distinguir de.** De Tia Simoa. O boneco de hoje é vermelho de cabeça clara, que é o par de cores dela (turbante claro e xale vermelho). Troque a paleta.

### 10. Jornaleiro da Gazeta
`jornaleiro` · vendedor da Gazeta do Lume · as cinco campanhas · cerca de 12 balões · retrato: sim

- **Onde aparece.** No mapa `centro`, na rua do Comércio. Vende a Gazeta em `fazer_recados` e grita manchetes que mudam ao longo do prólogo na conversa livre.
- **Voz.** Pregão: "Gazeta do Lume! Quarenta réis!" e "Fiado eu não faço."
- **Ponto de partida da encomenda.** ○ Camadas: corpo `ladino` creme (#d8d2c4), cabeça `ladino`, chapéu de palha, pele 3.
- **Pedido.** Rapaz de uns dezesseis anos, magro e ligeiro. Camisa clara de algodão com as mangas arregaçadas, suspensório de pano, calça curta remendada, pés descalços e boné de pano. Bolsa de lona a tiracolo cheia de Gazetas e um maço dobrado no braço. Dedos sujos de tinta. Em repouso, ergue um jornal aberto e sacode, com a boca aberta no pregão.
- **Paleta.** Algodão claro, lona crua, preto de tinta e o papel da Gazeta.
- **Distinguir de.** Dos jangadeiros e do menino do Mucuripe. O chapéu de palha é a marca dos trabalhadores do cais, então o jornaleiro fica sem ele.

### 11. Venâncio Sá
`venancio` · familiar do Santo Ofício que cuida do rol dos tocados · as cinco campanhas · cerca de 11 balões · retrato: sim

- **Onde aparece.** No Passeio Público. Em `a_chuva`, diz "Constam quatro. Tocados." Em `depois_da_chuva`, abre o caderno e escreve quatro nomes. Tem conversa livre e, em `o_preso`, leva o aluno preso e sai de cena. Assina a carta do Santo Ofício na saída.
- **Voz.** Cortês e burocrático: "Consta", "Por obséquio", "Ninguém aqui é acusado de nada."
- **Ponto de partida da encomenda.** ○ Camadas: corpo `mago` (#2b2a30), cabeça `capuz` (#1a1a1e), capa `capa_mago` (#1a1a1e), pele 1. É quase o mesmo boneco do familiar.
- **Pedido.** Homem magro de uns quarenta anos, com postura de escrivão. Rosto pálido e liso, cabelo preto ralo penteado para trás e capuz caído sobre os ombros. Casaca preta de leigo, abotoada até o colarinho branco, sob uma opa preta curta. No peito, uma medalha simples do Santo Ofício. O caderno do rol, de capa preta com fita, sempre aberto, e uma pena. Em repouso, escreve devagar sem olhar para quem fala, ou espera com as mãos cruzadas sobre o caderno.
- **Paleta.** Preto, branco do colarinho e o metal fosco da medalha.
- **Distinguir de.** Do familiar, que é anônimo, de capuz levantado e lanterna: Venâncio tem rosto à mostra e caderno. Do Padre-mestre e de Macário, pela falta de batina e de estola.

### 12. Olímpia Sales
`olimpia` · medidora do Gabinete, que cuida dos Despertos · as cinco campanhas · cerca de 10 balões · retrato: sim

- **Onde aparece.** No Passeio Público, durante a Prova: conversa livre e, em `depois_da_chuva`, a oferta do laboratório. Em `amanhecer` de `fortaleza_prologo_noite_dos_tocados`, recebe o Desperto no Gabinete se o abrigo foi `gabinete`. Escreve uma das cartas da saída.
- **Voz.** Entusiasmada e sempre pedindo desculpa: "Desculpe", "Fenômeno!". Mede o pulso, lê o galvanômetro, oferece café.
- **Ponto de partida da encomenda.** ○ Camadas: corpo `mago` verde (#3f6b3a), cabeça `mago` castanha (#6b4a2a), óculos, pele 2.
- **Pedido.** Mulher jovem, baixa e inquieta. Cabelo castanho preso às pressas, com mechas soltas, e óculos redondos de aro fino. Vestido verde-oliva prático, de mangas arregaçadas, e avental de laboratório com os bolsos cheios de frascos e uma mancha de cobre. Galvanômetro portátil a tiracolo (uma caixa de madeira com mostrador e agulha) e um frasco com rolha na mão. Em repouso, inclina-se para a frente e ergue o frasco contra a luz, com o caderno debaixo do braço.
- **Paleta.** Verde-oliva (#3f6b3a), castanho, vidro, cobre e madeira.
- **Distinguir de.** Da Lente Vicência Lacerda (ver o pedido 3).

### 13. Inspetor da Brigada
`inspetor` · inspetor sem nome da Brigada do Oculto, que deixa o cartão · as cinco campanhas · cerca de 10 balões · retrato: sim

- **Onde aparece.** No Passeio Público, durante a Prova: conversa livre e, em `depois_da_chuva`, o cartão da Brigada. Em `amanhecer`, recebe o Desperto no porão da Chefatura se o abrigo foi `brigada`. Escreve a lápis uma das cartas da saída. Não é o inspetor-chefe Rufino Pacheco.
- **Voz.** Cansado e honesto. Não tem verba, tem café, e não quer que caso vire corpo.
- **Ponto de partida da encomenda.** ○ Camadas: corpo `ladino` cinza (#4a4a50), cabeça `cavaleiro` escura, chapéu de couro (#2b2a30), bigode, pele 4.
- **Pedido.** Homem de uns quarenta anos, de ombros caídos e olheiras. Sobretudo cinza comprido e gasto (o sobretudo cinza é cosmético da Brigada no documento de facções), colete escuro, chapéu de feltro de aba larga, distintivo de latão discreto na lapela e botas gastas. Uma caneca de ágata com café numa mão e o cartão da Brigada entre os dedos da outra. Em repouso, o peso numa perna e o olhar de lado.
- **Paleta.** Cinza, latão fosco e o branco do cartão.
- **Distinguir de.** De Diógenes, que hoje usa a mesma camada de chapéu de couro. O inspetor fica sem chapéu de couro e todo em cinza.

### 14. Nicolau Sobreira
`nicolau` · tipógrafo liberto, líder da Sociedade Libertadora · as cinco campanhas, conforme a greve · cerca de 9 balões · retrato: sim

- **Onde aparece.** No mapa `centro`, na porta da Gazeta, em `voltar_a_cidade` e `a_escolha_pesa` de `fortaleza_prologo_saida`, só se o livro-caixa da greve foi para o jornal. Volta na gráfica de *O Alvorecer* (`fortaleza_grafica`).
- **Voz.** Firme, cansado de compor a noite inteira e prático: "Original se queima. Tiragem, não."
- **Ponto de partida da encomenda.** ○ Camadas: corpo `ladino` (#3a3f55), cabeça `barbaro`, óculos, pele 5.
- **Pedido.** Homem negro de uns quarenta anos, magro e de ombros firmes. Camisa de algodão de mangas arregaçadas, colete escuro, avental de lona manchado de tinta, braçadeiras de pano nos antebraços, óculos de aro de ferro na ponta do nariz e barba curta. O componedor de tipógrafo numa mão e uma folha recém-impressa na outra. Dedos pretos de tinta. Em repouso, mostra o papel e não recua.
- **Paleta.** Azul-ardósia (#3a3f55), lona crua, preto de tinta e papel.
- **Distinguir de.** De Diógenes, que também usa óculos. Nicolau é de oficina, de avental e tinta preta. Diógenes é do escritório da Companhia, de instrumentos e fuligem azul.

### 15. Dona Henriqueta Studart
`henriqueta` · filha do Comendador, a virtude da Casa Studart · as cinco campanhas, conforme a greve · cerca de 9 balões · retrato: sim

- **Onde aparece.** No mapa `centro`, na porta da Gazeta, em `voltar_a_cidade` e `a_escolha_pesa` de `fortaleza_prologo_saida`, só se o livro-caixa da greve foi para ela. Volta na Santa Casa e nos arcos da Casa.
- **Voz.** Seca, contábil e discreta: "Não me olhe; leia." "A diferença é quem paga, e quem fica com o recibo."
- **Ponto de partida da encomenda.** ○ Camadas: corpo `mago` creme (#d8d2c4), cabeça `mago` escura (#2e1f19), capa `capa_ladino` azul (#2f4f8a), pele 0.
- **Pedido.** Mulher feita, alta, com a postura de quem foi educada para ser vista e aprendeu a não ser. Vestido de algodão fino creme, de gola fechada e mangas longas, simples para uma Studart. Mantilha azul-escura sobre o cabelo, para não ser reconhecida na rua. Luvas e cabelo escuro preso em bandós. Pele clara. Uma Gazeta dobrada na mão, que ela estende sem olhar, e uma bolsinha de contas presa ao pulso. Em repouso, olha a rua, não o Desperto.
- **Paleta.** Creme (#d8d2c4), azul-escuro (#2f4f8a) e o castanho escuro do cabelo. Nada de preto.
- **Distinguir de.** Da Desperta de capa azul do Mercado, que usa capa grossa de viagem. De qualquer figura do Cobrador.

## Colegas da chuva e mensageiros

Quatro alunos recebem a chuva na Prova: o Desperto, Damiana e dois de outras escolas, Macário (Seminário), que é preso, e Crispim (Pouso da Liga), que foge. Nenhum dos dois pode ser da escola do jogador, então um deles troca em duas campanhas: no Arqueiro, Esméria foge no lugar de Crispim; no Acólito, Romão é preso no lugar de Macário. O mensageiro de Joana também troca no Arqueiro: o Tangerino vem no lugar do menino do Mucuripe.

### 16. Menino do Mucuripe
`menino` · leva o recado de Joana Quitéria · campanhas do Atirador, do Espadachim, do Mago e do Acólito · 7 a 8 balões · retrato: sim

- **Onde aparece.** No mapa `escola`, no portão, em `receber_recado` de `fortaleza_prologo_chamado`, e sai logo depois. O recado muda com a escola: de boca na Escola de Tiro, com o cesto de peixe da cozinha na Academia, num papel de embrulho com letra de limão na Escola Arcana e num maço de velas da irmandade no Seminário.
- **Voz.** Esperto e decorado: "Ela me pagou um vintém para lembrar. Esquecer eu faço de graça."
- **Ponto de partida da encomenda.** ◐ Folha do jangadeiro do cais (`"folha": "jangadeiro"`), reduzida com `"escala": 0.78`.
- **Pedido.** Menino de uns dez anos, magro, descalço e com areia até os joelhos. Calça de algodão cru arregaçada, camisa aberta de pano de vela e cabelo cortado rente. Um samburá (cestinho de pescador) a tiracolo, que serve de cesto de peixe na Academia. As mãos ficam livres, porque o papel e as velas estão só no texto. Em repouso, mexe os pés na areia e olha para os lados.
- **Escala.** Desenhe o menino na altura de criança dentro da célula, com os pés no pixel (64, 107), e tire o `"escala"` do JSON. Se ele for desenhado na matriz adulta, mantenha 0,78.
- **Distinguir de.** Do jangadeiro adulto, do jornaleiro e do Tangerino.

### 17. Tangerino
`menino@arqueiro` (figura proposta; o nome na tela é o ofício, ele não tem nome) · leva o recado de Joana Quitéria ao Pouso · campanha do Arqueiro · cerca de 8 balões · retrato: sim

- **Onde aparece.** No mapa `escola`, na porteira do curral, em `receber_recado` de `fortaleza_prologo_chamado`, só na campanha do Arqueiro.
- **Voz.** "Em tangerino ninguém repara." "Se alguém perguntar, eu vim buscar rês desgarrada."
- **Ponto de partida da encomenda.** ○ Camadas em `data/npcs/classe_arqueiro.json`: corpo `ladino` cor de algodão cru (#8a7356), cabeça `ladino`, chapéu de couro (#5a3a22), lenço, `"escala": 0.85`. A camada do lenço não tem máscara, então ele não sai vermelho.
- **Pedido.** Rapazote tangerino de gado, magro, com poeira até os joelhos. Camisa e calça de algodão cru, lenço vermelho no pescoço, chapéu de couro surrado e alpercatas. A guiada, uma vara comprida com ferrão na ponta, mais alta que ele, numa das mãos. Em repouso, apoia o peso na guiada.
- **Escala.** A mesma regra do menino: na altura de rapazote dentro da célula, sem `"escala"`, ou na matriz adulta com 0,85.
- **Distinguir de.** De Crispim e do vaqueiro Desperto: mais novo, sem gibão e sem arco. A guiada é a marca dele.

### 18. Crispim
`aluno_pouso` · aluno do Pouso da Liga, o serenado que foge · campanhas do Atirador, do Espadachim, do Mago e do Acólito · cerca de 6 balões · retrato: sim

- **Onde aparece.** No Passeio Público, na Prova e na noite dos tocados. Em `a_chuva`, tira o chapéu de couro. Tem conversa livre e, depois de `falar_damiana`, foge pela estrada do sertão.
- **Voz.** Vaqueiro desconfiado: "Não gosto disso aí. Gado sabe quando vai para o curral."
- **Ponto de partida da encomenda.** ○ Camadas: corpo `barbaro` (#73472a), cabeça `ladino`, chapéu de couro (#4a2e1c), capa `capa_barbaro`, pele 2.
- **Pedido.** Rapaz de uns dezoito anos, magro e comprido. Gibão curto de couro cru, camisa de algodão, perneiras, alpercatas e chapéu de couro de aba curta. Arco curto nas costas e aljava. Em repouso, inquieto, olha por cima do ombro com a mão na aba do chapéu.
- **Distinguir de.** De Tibúrcio, velho de arco longo e gibão gasto, e do vaqueiro Desperto do Mercado.

### 19. Esméria
`aluno_pouso@arqueiro` (nome proposto) · aluna da Escola de Tiro, a serenada que foge · campanha do Arqueiro · cerca de 6 balões · retrato: sim

- **Onde aparece.** No lugar de Crispim, nas mesmas etapas. Na chuva, aperta a garrucha no peito.
- **Voz.** Conta tudo: "Duzentos, por baixo." O avô tangeu boi nos Inhamuns.
- **Ponto de partida da encomenda.** ◐ Folha de jogadora `atirador_c0_r0_equipado` (Coque cacheado baixo, Colete do cais e garrucha). Fica igual à Atiradora jogadora com essa combinação. Não tem retrato.
- **Pedido.** Aluna da Escola de Tiro, com a mesma farda de aluna da Guarda de Romão e da Damiana da Escola de Tiro (dólmã azul-ferrete) e a garrucha. Cabelo preso num lenço amarrado na nuca, de cor diferente do lenço amarelo da jogadora (sugestão: verde-garrafa). Um cordão de contas de madeira no cinto, que ela passa nos dedos. Em repouso, conta nos dedos e olha em volta.
- **Distinguir de.** Da Atiradora jogadora, de Damiana da Escola de Tiro (trança e fita cor de telha) e de Romão.

### 20. Feirante
`feirante` · feirante do Mercado Central · as cinco campanhas · cerca de 5 balões · retrato: sim

- **Onde aparece.** No mapa `centro`, no ponto do povo do Mercado, com conversa livre. O grito "Serenados! Pegaram sereno, os quatro!", na chuva da Prova, também sai com o nome Feirante e vai usar o mesmo retrato.
- **Voz.** "Ô, aprendiz da Raimunda! Prova esse caldo." Sabe o preço da farinha.
- **Ponto de partida da encomenda.** ○ Camadas: corpo `barbaro` amarelo (#d0a23a), cabeça `ladino`, turbante vermelho (#a8322a), pele 4.
- **Pedido.** Feirante de caldo e feijão (mulher, como sugere o boneco de hoje), forte e de braços grossos. Saia de algodão, blusa de mangas curtas, avental manchado e lenço de cabeça amarrado alto, amarelo-ouro. Uma cuia de caldo numa mão e a concha de pau na outra. Em repouso, oferece a cuia.
- **Distinguir de.** De Tia Simoa, cuja marca é o turbante claro: a feirante fica sem turbante. De Dona Raimunda, que ainda não tem arte e vai precisar de outra cara.

### 21. Macário
`aluno_seminario` · seminarista do Seminário da Província, o serenado preso · campanhas do Atirador, do Espadachim, do Mago e do Arqueiro · cerca de 4 balões · retrato: sim

- **Onde aparece.** No Passeio Público, na Prova e na noite dos tocados. Em `a_chuva`, olha as mãos. Tem conversa livre e, em `o_preso`, sai entre dois familiares.
- **Voz.** "Rezei três Ave-Marias antes do Autômato." "Digam à minha mãe que fui andando."
- **Ponto de partida da encomenda.** ○ Camadas: corpo `mago` preto (#2b2a30), cabeça `capuz` creme (#d8d2c4), pele 3.
- **Pedido.** Seminarista de uns dezoito anos, franzino. Batina preta de aluno com colarinho branco, sem estola e sem capuz, e o terço nas mãos. Em repouso, mãos juntas e cabeça baixa.
- **Distinguir de.** Do Padre-mestre, velho e de estola vinho, e dos familiares de capuz.

### 22. Romão
`aluno_seminario@acolito` (nome proposto) · aluno da Escola de Tiro, o serenado preso · campanha do Acólito · cerca de 4 balões · retrato: sim

- **Onde aparece.** No lugar de Macário, nas mesmas etapas. Na noite, sai "a farda azul ainda pingando".
- **Voz.** "Na Guarda ninguém me ensinou a rezar. Me ensina uma, ligeiro?" "Digam ao Sargento que fui andando."
- **Ponto de partida da encomenda.** ○ Camadas em `data/npcs/classe_acolito.json`: corpo `ladino` azul (#2f3f5a), cabeça `ladino` (#1c1410), garrucha, pele 4. As folhas do Atirador são de moça, e Romão precisa ser rapaz, porque a Gazeta da manhã diz "um foi recolhido à Sé".
- **Pedido.** Rapaz de uns vinte anos, de pele morena escura, cabelo preto curto e rosto ainda de menino. Farda de aluno da Guarda Nacional: dólmã curta azul-ferrete com botões de latão, cinto de couro com patrona, calça clara e botina. Garrucha na mão. Em repouso, segura a garrucha junto ao peito, sem apontar.
- **Distinguir de.** Do Sargento Hipólito, que é da mesma Guarda mas é homem feito, de divisas. De Esméria e da Damiana da Escola de Tiro.

### 23. Diógenes Cunha
`diogenes` · engenheiro da Real Companhia do Lume · as cinco campanhas · cerca de 3 balões · retrato: sim

- **Onde aparece.** No Passeio Público, durante a Prova: conversa livre e, em `depois_da_chuva`, a explicação dos lampiões. Escreve uma das cartas da saída, com o convite para testar uma caldeira.
- **Voz.** Técnico e negador: "Não houve tremor. Houve oscilação de rendimento." "A Companhia anota e não comenta."
- **Ponto de partida da encomenda.** ○ Camadas: corpo `barbaro` castanho (#73472a), cabeça `ladino`, óculos, chapéu de couro (#2b2a30), pele 2.
- **Pedido.** Engenheiro de uns trinta e cinco anos, magro e reto. Sobrecasaca curta de brim cinza-chumbo, colete castanho com corrente de relógio, calça de montaria e botas. Chapéu de feltro baixo com óculos de proteção de lente fumê presos na aba. Manômetro de latão pendurado no colete e o caderno de rendimento com lápis. Fuligem azul nos punhos. Em repouso, olha para os lampiões, não para as pessoas, e anota.
- **Paleta.** Cinza-chumbo, castanho, latão e um fio de azul de Lume.
- **Distinguir de.** De Nicolau e do inspetor (ver os pedidos 13 e 14) e de Higino.

## Figuras sem fala

Estas figuras não falam no prólogo, então não precisam de retrato. Basta a folha.

### 24. Familiar do Santo Ofício
`familiar` · familiar sem nome · as cinco campanhas · sem fala

- **Onde aparece.** No Passeio Público, em `o_preso` de `fortaleza_prologo_noite_dos_tocados`. Entra junto do aluno preso e sai com ele e com Venâncio. A narração fala em dois familiares de capuz; o jogo põe um.
- **Ponto de partida da encomenda.** ○ Camadas: corpo `mago` (#2b2a30), cabeça `capuz` (#1a1a1e), pele 2.
- **Pedido.** Leigo do Santo Ofício, de capuz levantado e rosto na sombra, com uma opa preta até os joelhos sobre roupa escura. Mãos cruzadas na frente, "como quem espera troco". Uma lanterna de folha com vidro, como as lanternas do Santo Ofício na fuga. A silhueta é um cone escuro e imóvel.
- **Distinguir de.** De Venâncio, que mostra o rosto e leva o caderno.

### 25. Os três Despertos do Mercado
`desperto_1` (Desperto), `desperto_2` (Desperta), `desperto_3` (Desperto) · as cinco campanhas · sem fala

- **Onde aparece.** No mapa `centro`, no Mercado Central, em `entrar_na_roda` de `fortaleza_prologo_saida`. A narração diz: "Entre as bancas, três pessoas brilham nos ombros. Um vaqueiro de chapéu de couro, uma moça de capa azul, um rapaz de lenço no pescoço." O vaqueiro toca a aba do chapéu para o Desperto. Os três têm `"brilho": true`, e o brilho é desenhado pelo código.
- **Ponto de partida da encomenda.** ○ Camadas: `desperto_1` com corpo `barbaro` verde (#3f6b3a), cabeça `barbaro` e chapéu de couro, pele 3. `desperto_2` com corpo `mago` azul (#2f4f8a), cabeça `mago` e capa de mago, pele 4. `desperto_3` com corpo `cavaleiro` vermelho (#a8322a), cabeça `ladino` e lenço, pele 1.
- **Pedido.** `desperto_1`: vaqueiro adulto de gibão completo, guarda-peito e chapéu de couro. Num dos quadros de repouso, toca a aba do chapéu. `desperto_2`: moça de capa de viagem azul, de lã grossa, com uma trouxa de pano. `desperto_3`: rapaz da cidade, de camisa vermelha desbotada, lenço no pescoço e mãos nos bolsos. Os três parecem gente de passagem, entre a feira e a estrada.
- **Distinguir de.** O vaqueiro, de Tibúrcio, Crispim e do Tangerino: é adulto, sem arco e sem guiada. A moça, de Henriqueta: capa grossa de viagem, não mantilha.

## Fora deste pedido

- **Povo** (`povo`): os figurantes do Passeio Público, durante a Prova, usam a folha do jangadeiro. No Mercado, o ponto do povo só recebe a feirante. Duas ou três figuras de povo podem vir depois.
- **O fraque atrás da cadeira do procurador** é o Cobrador (`"folha": "cobrador"` na pista da Prova), que já tem folha e retrato.
- **As figuras das origens** (Zacarias, Mestre Cosme, Amância, Vó Felismina, Brígida, Dona Raimunda, Umbelina dos Anjos e Tertuliano Paiva) só aparecem por carta ou citação no prólogo. A arte entra quando a origem tiver cena.
- **O mapa da escola** é o mesmo para as cinco escolas (dunas e campo de tiro, provisório). É cenário, não NPC.

## Ao entregar

1. Salve a folha em `assets/visuais/` e o retrato em `assets/interface/`. Versione o PNG e o `.import` que o editor do Godot gera ao abrir o projeto.
2. No JSON do NPC, troque `"look"` por `"folha"`. Na Damiana, faça isso nos cinco registros.
3. O retrato entra pelo nome do arquivo (`retrato_<id>.png`, ou o campo `"retrato"` do NPC). Não precisa mudar código.
4. Confira no jogo com **Testar do início** ou com o teste de fumaça, na classe da campanha.
5. Marque ✔ na tabela deste pedido e no [roadmap do elenco](../roadmap-elenco.md#prólogos-e-origens).
