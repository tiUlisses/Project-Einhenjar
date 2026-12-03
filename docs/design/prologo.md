# Prólogo jogável em Fortaleza v0.1 (proposta)

Status: **proposta implementada**. O roteiro segue o doc de protagonista e origens (§5 a §7), a arquitetura de quests e a jornada do Atirador. Onde os docs não definem algo, entrou um padrão provisório, listado na seção 6. Nada aqui é decisão de canon até o usuário aprovar.

Fontes: `lore/protagonista-e-origens.md`, `design/arquitetura-de-quests.md`, `lore/jornadas-de-classe.md`, `lore/guia-de-voz-e-nomes.md`, `lore/faccoes-e-reputacao.md` e `roadmap-narrativo.md`. Esses docs ainda estão na pasta local do projeto e não na `main`.

## 1. O que dá para jogar

Uma partida nova cria o personagem e joga a cadeia `fortaleza_prologo` inteira, do nível 1 ao 5, em cerca de 40 a 60 minutos:

| # | Quest (ID) | Nível | Onde | O que acontece |
|---|---|---|---|---|
| 1 | `fortaleza_prologo_escola` | 1 a 2 | Escola, centro | Tutorial da classe com o mestre da escola (no Atirador, o Sargento Hipólito): alvos, a mecânica da classe (R), esquiva e habilidade. Três recados na cidade (Mercado, Gazeta, bairro do Lume racionado). Quatro Fuliginosos no beco |
| 2 | `fortaleza_prologo_prova` | 2 | Passeio Público | A Prova de Ofício: Autômato de Lume do Gabinete (tutorial de chefe). Chove sobre quatro alunos. O fraque sem rosto escreve, e só a Vista mostra |
| 3 | `fortaleza_prologo_noite_dos_tocados` | 2 a 3 | Passeio, centro | Macário vai preso, Damiana assina a tutela com a Casa Studart, Crispim foge. O jogador foge pelos becos e escolhe onde dorme (`prologo_abrigo`) |
| 4 | `fortaleza_prologo_chamado` | 3 | Escola, centro, porto | O menino do Mucuripe traz o recado de Joana. A Presença do Cobrador na rua do Comércio: a lousa qualquer um vê, a vitrine do penhor só com a Vista |
| 5 | `terra_da_luz_greve_do_porto` | 3 a 5 | Porto | A greve, canon da demo, inteira (quest em código) |
| 6 | `fortaleza_prologo_saida` | 5 | Centro, escola | A Gazeta conta o que a escolha do livro-caixa causou. Cartas das forças, carta do Assunto pendente e carta de ofício. Os outros Despertos no Mercado. Cartão de fim do prólogo |

A criação de personagem é a tela de título, e cada classe tem a sua campanha. Em **Início da campanha**, **Prólogo de Fortaleza** começa na escola da classe e **Greve do Porto** começa no cais; **Continuar campanha** volta para a etapa salva; **Testar do início** joga o prólogo numa sessão temporária; **Testar a greve** cria o personagem e pula direto para a greve numa sessão temporária. Começar pela greve aplica os padrões dos passos 1 a 4: abrigo na escola, Damiana assinou, Santo Ofício um degrau abaixo, nível 3 com as técnicas que abriram já aprendidas. O doc de origens diz que personagens seguintes da mesma conta podem pular os passos 1 a 4, mas não a greve. Como o save local não tem conta, o atalho fica na criação.

## 2. Sistemas novos

- **Missões em dados** (`scripts/world/missoes.gd`): lê `data/missoes/*.json` no formato da arquitetura de quests e encena a cadeia de `data/missoes/_cadeias.json`. A greve continua em código e entra na cadeia pelo ID que o código já usa.
- **Mapas** (`data/mapas/<id>.txt` + `<id>.json`): escola (Escola de Tiro da Guarda Nacional), centro (rua do Comércio, Mercado Central, bairro do Lume racionado, beco do bueiro, Chefatura, Gabinete, Gazeta) e Passeio Público. As saídas só abrem rumo ao mapa da etapa e ficam marcadas. Depois do prólogo, todas abrem.
- **Diálogos com condição**: linhas, escolhas e variantes aceitam `se` no formato da arquitetura (`estado`, `operador`, `valor`, `flag`, `tem_item`, `ou`). Escolha pode ter `segue` (resposta), `volta` (pergunta de lore que volta ao menu) e `eco` (a opção aparece como fala do jogador). Marcadores de tratamento e de escola: ver `scripts/world/contexto.gd`.
- **A Vista** (segurar **V**): realça pistas, sem dano. Aparece depois da chuva da Prova. Na q4 a lousa todo mundo acha e a vitrine só aparece com a Vista. Segue a regra de que a Vista ajuda e nunca tranca.
- **Diário** (**J**): missão e objetivo atuais, missões feitas, escolhas, manchetes da Gazeta do Lume, itens de história e reputação.
- **Continuar campanha** carrega a ficha da classe selecionada e volta à etapa salva. Um save da demo antiga, que só tem a greve, fecha os passos 1 a 4 com os mesmos padrões de começar pela greve e segue no cais (ou na saída, se a greve já acabou), em vez de voltar à escola.
- **Inimigos novos**: Fuliginoso (corpo a corpo em bando, some em fuligem), Autômato de Lume (chefe-tutorial: investida e jato de vapor em linha, pisão em círculo; abaixo de 15% de vida o Gabinete desliga a máquina, sem morte no tutorial) e alvos de treino.

## 3. Formato das missões

```json
{
  "id": "fortaleza_prologo_escola", "tipo": "principal", "regiao": "fortaleza", "cadeia": "fortaleza_prologo",
  "titulo": "A última semana de aula", "nivel_entrada": 1, "faixa_sugerida": [1, 2],
  "etapas": [
    {"id": "falar_mestre", "objetivo": "falar", "alvo": "hipolito", "mapa": "escola",
     "texto": "Fale com {mestre_curto}", "dialogo": "escola_hipolito_aula",
     "ao_iniciar": [ ... ], "ao_concluir": [ ... ]}
  ],
  "recompensas": {"xp": 30, "itens": {"cartao_brigada": 1}},
  "efeitos_ao_concluir": [ ... ], "coop_padrao": "solo", "status_canon": "proposta"
}
```

Objetivos de etapa: `falar` (um ou vários NPCs; `dialogos` por alvo), `matar` (`alvo` tipo, `quantidade`), `praticar` (`recarga_perfeita`, `esquiva`, `habilidade`), `inspecionar` (pistas criadas pela ação `pista`), `chegar` (`local` = `mapa.ponto`), `escolher` (diálogo com `escolha` e `efeitos` por opção) e `cena` (roda `acoes` e segue).

Ações (`ao_iniciar`, `ao_concluir`, `acoes`, `efeitos`, `efeitos_ao_concluir`), todas com `se` opcional: `dialogo`, `mapa`, `npc`, `npc_sai`, `mover_jogador`, `inimigos`, `chefe`, `pista`, `item`, `rep` (em degraus de 250), `estado`, `flag`, `efeito` (`luz`, `chuva`, `parar_chuva`, `lampioes_tremem`, `carcaras`, `fraque_some`, `tremer`), `gazeta`, `toast`, `esperar`, `xp`, `fim_prologo`.

Estados que o prólogo grava: `prologo_abrigo` (escola, brigada, gabinete), `cobrador_ato` (sinal na Prova, presenca no chamado, sinal de novo na saída), `cobrador_culpado` (exposto se o livro foi para o jornal, conhecido se foi para Henriqueta) e as flags `aluno_preso`, `damiana_assinou` e `prologo_concluido`.

Os dados de cada escola estão em `data/escolas.json`. As seis são jogáveis. O elenco e suas variantes usam `data/npcs.json` e `data/npcs/`. Cada escola seleciona as falas, o elenco e os itens pela chave `<id>@<classe>` (seção 9). Os atlas ficam em `assets/visuais/`.

## 4. XP

| Fonte | XP |
|---|---|
| Q1: etapas 70, 4 Fuliginosos 60, conclusão 30 | 160 |
| Q2: Autômato 120, conclusão 40 | 160 |
| Q3: conclusão 80 (mais 3 Fuliginosos opcionais na fuga, 45) | 80 |
| Q4: conclusão 60 | 60 |
| Greve obrigatória: levas 710, guarda do armazém 170, chefe 400, etapas 670 | 1.950 |
| Q6: conclusão 150 | 150 |

O jogador chega ao nível 2 no beco, ao 3 na escolha do abrigo (400 acumulados), começa a greve no 3 e termina no 5 (o nível 5 pede 2.000 e o 6 pede 3.500; a greve fecha em 2.410 obrigatórios, ou 2.350 quem começa pela greve). As etapas da greve caíram de 1.100 para 670 (defender 20, falar com o Dragão 150, armazém 40, chefe 100, conclusão 360), como pedia o doc de progressão.

## 5. Arte do prólogo

O chão, a vegetação, o mobiliário e o alvo de treino usam as imagens provisórias do prólogo. O Fuliginoso e o Autômato de Lume da Prova usam os atlas em anime compacto do bestiário. Os 21 NPCs do prólogo têm sprites em oito direções. O primeiro plano de diálogo identifica 16 interlocutores. O povo do Passeio, o Familiar e os três Despertos do Mercado aparecem em cena como figurantes.

Na escola, confira Hipólito e Damiana e acompanhe o carcará sobre a linha de tiro. No centro, procure o cachorro perto do Mercado e converse com o jornaleiro. A Prova de Ofício reúne os estudantes e a plateia no Passeio. Na volta à Gazeta, o destino do livro determina quem aparece. O cais também permite observar o bode e comparar os animais com o jogador sob a luz do cenário 3D. [Galeria de movimento](../arte/anime-compacto/Galeria.html)

## 6. Padrões provisórios (para revisar)

1. **Linha do tempo:** dia 1 com a escola de dia, a Prova no fim da tarde e a noite dos tocados. Dia 2 com a manhã do abrigo, o chamado e a greve à noite. Dia 3 com a saída de manhã. Estação: seca.
2. **Nomes:** o preso e o fugido mudam por escola, para que os dois venham sempre de escolas diferentes da do jogador. No Atirador, no Espadachim, no Capoeirista e no Mago, o preso é Macário (Seminário) e o fugido é Crispim (Pouso da Liga). No Acólito, o preso é Romão (Escola de Tiro), e Crispim continua o fugido. No Arqueiro, Macário continua o preso, e quem foge é Esméria (Escola de Tiro). Ver a seção 9. O inspetor do cartão fica sem nome ("Inspetor da Brigada"). O menino do Mucuripe não tem nome, nem o tangerino que leva o recado no Arqueiro.
3. **O Santo Ofício não grita.** Venâncio Sá diz "Constam quatro. Tocados." e o "Serenados!" fica com o povo.
4. **Fuga sem matar o Santo Ofício.** Só Fuliginosos lutam na fuga.
5. **Reputação:** Santo Ofício −1 degrau na Prova; +1 degrau com a força do abrigo (Brigada do Oculto ou Gabinete). Um degrau vale 250.
6. **O jogador não assina a tutela** no prólogo. O contrato chega como leitura na q6.
7. **Gente do Rosário:** origem selecionável e sem falas próprias até a leitura sensível. A única menção é a página do caderno de Tertuliano Paiva na morte do Cobrador.
8. **O nome do jogador só aparece escrito** (promissória, cartas, a página). Nenhum NPC o pronuncia.
9. **Diálogos N2 provisórios**, escritos a partir do roteiro e do guia de voz. O validador `tools/validar_dialogos.py` confere os limites do guia (140 caracteres por balão, até 3 balões antes de escolha, até 4 opções de até 12 palavras, sem travessão, sem palavras proibidas, sem NPC falando o nome do jogador).
10. **O Autômato não morre:** abaixo de 15% de vida o Gabinete puxa a alavanca e a Prova conta como vencida.
11. **Coop e hub** só aparecem como aviso no cartão de fim. O prólogo é solo.

## 7. Como testar

```
python3 tools/validar_dialogos.py
xvfb-run godot --path . --rendering-driver opengl3 -s tools/smoke_test.gd -- /tmp/capturas [escola|brigada|gabinete] [--classe=<id>]
```

O teste de fumaça joga o prólogo inteiro sozinho com a classe pedida (Atirador por padrão; escolhe o abrigo pelo segundo argumento, padrão `brigada`), passa pela greve, confere itens e estados do fim e salva capturas de cada mapa, luta e diálogo importante.

## 8. Fora do escopo desta versão

- Retratos e trajes do Lote 2; interiores dos abrigos (a manhã é uma cena no mapa).
- Trem para Quixadá e Baturité, barco para Aracati e estrada do sertão.
- Coop, hub no Mercado Central e o mestre andarilho de ofício.

## 9. As seis escolas (proposta)

Status: **proposta implementada** em 2026-12-02. Cada classe joga o prólogo na própria escola. Nada desta seção é canon até o Ulisses aprovar; as perguntas estão em [pendências](../pendencias.md#prólogo-das-escolas-2026-12-02).

**Como funciona.** As quests, as etapas e os mapas são os mesmos para as seis classes. O que muda é o dado: quando existe o id `<id>@<classe>`, ele vale no lugar de `<id>` (`Contexto.por_classe`, em `scripts/world/contexto.gd`). Isso vale para as falas (`data/dialogos/classe_<classe>.json`), o elenco (`data/npcs/classe_<classe>.json`) e os itens de história (`data/itens/classe_<classe>.json`). O Atirador é a base e não tem arquivo de variantes.

- A variante copia o esqueleto do diálogo base (escolhas, `segue`, `se`, variantes internas e manchetes) e só troca o texto e quem fala. O `segue` aponta sempre para o id base, e os ids das escolhas salvas não mudam.
- O mestre de toda escola é o NPC `hipolito`, com o nome, o look e as falas da classe. Damiana Rabelo é sempre colega da mesma escola do jogador.
- Os textos neutros usam os marcadores de `data/escolas.json`: `{escola}`, `{a_escola}`, `{mestre}`, `{mestre_curto}` (e `{Mestre_curto}`, com maiúscula), `{lugar_escola}`, `{no_portao}`, `{na_escola}` e `{da_escola}`. Os dois últimos acertam a concordância do Pouso e do Seminário, que são masculinos.
- Os textos de quest que eram do Atirador ficaram neutros, como o aviso do Autômato ("ataque pelas costas") e o resumo da noite ("alguém que foge").
- Hoje há 52 diálogos com variante no Espadachim, 55 no Mago, 59 no Arqueiro e 61 no Acólito.

### Atirador: Escola de Tiro da Guarda Nacional (base)

| Ponto | Como fica |
| --- | --- |
| Mestre e lugar | Sargento Hipólito Moreira ("o Sargento"), no quartel da Guarda, com o campo de tiro nas dunas. É o canon da demo e a base das outras cinco escolas. |
| Voz | Seca e curta, de quartel. Manda no imperativo ("Atira", "Escuta") e trata o aluno por "você". Conta tudo ("A Caixa conta as cargas. Eu também conto.") e não vê nada ("Não vi recado nenhum"). Chama de "aluno" e a colega de "Rabelo". |
| Recado de Joana | O menino do Mucuripe diz o recado de boca, no portão do campo de tiro. |
| Reação ao Despertar | Vista grossa. Depois da chuva: "Fica onde eu possa ver. Costume de sargento, só isso." Na manhã do abrigo na escola, marca presença na chamada das seis com a letra dele. No chamado: "Não vi recado nenhum. Volta antes da chamada." |
| A Caixa de Mérito pagou | Matrícula, farda e pólvora. |
| Damiana | De garrucha, com atlas próprio `damiana` e busto de diálogo. |
| Alunos trocados | Nenhum. O preso é Macário (Seminário) e o fugido é Crispim (Pouso da Liga). |
| Treino e mecânica (R) | Quatro alvos nas dunas com o Disparo. O R é a Recarga Ativa: "A pólvora da Guarda assenta num instante só." R de novo na faixa dourada reforça as seis cargas; fora dela, a arma engasga. A habilidade do treino é o Leque de Chumbo. |
| Na quest | Nada muda. O jogador sai pelo portão do mapa. |

### Espadachim: Academia de Armas do Império

| Ponto | Como fica |
| --- | --- |
| Mestre e lugar | Major Olegário Guedes ("o Major"), na Academia, junto ao forte, de frente para o mar. |
| Voz | Imperativo formal ("execute", "volte", "marche"). Os tiques são o relatório ("Eu escrevo o que vejo") e o Império. Nunca fala em réis, porque dinheiro é assunto de Casa. Chama de "aluno" antes da chuva e de "cadete" depois; a colega é "Rabelo". |
| Recado de Joana | O menino do Mucuripe traz o cesto de peixe da cozinha do quartel e passa pela sentinela, que revista tudo, menos peixe. O recado vem de boca. |
| Reação ao Despertar | Quem chove vira cadete e arma do Império. À noite, o Major manda trancar o portão por dentro. De manhã, há uma farda de cadete nova no catre, e ele responde à Sé que "cadete da Academia responde ao Império". Chama a tutela de Damiana de "desperdício do Império". No chamado, proíbe o cais e escreve ao Presidente da Província. Na saída, entrega a carta de ofício e diz que assina o verso na formatura, diante do Presidente, o que puxa a jornada A Parada. |
| A Caixa de Mérito pagou | Matrícula, farda e espada. |
| Damiana | Cadete de espada e broquel. Usa a folha da classe `espadachim_c1_r0_equipado` (Trança lateral e Dólmã da Academia). |
| Alunos trocados | Nenhum. Macário e Crispim não são da Academia. |
| Treino e mecânica (R) | Quatro bonecos no pátio, um talho em cada. O R é a guarda do broquel (Fôlego de Cadete): segurar o R corta pela metade o dano de frente; o golpe que chega na faixa dourada é aparado e deixa o atacante tonto; soltar o R na faixa deixa o talho seguinte mais pesado. A habilidade do treino é a Estocada de Cadete, que gasta o Fôlego ganho no Talho. |
| Na quest | Em `falar_mestre_chamado`, o Desperto desce por uma pedra solta da muralha, do lado do mar, e a etapa o leva direto ao centro (ponto `chegada_escola`), sem passar pelo portão. |

### Mago: Escola de Ciências Arcanas

| Ponto | Como fica |
| --- | --- |
| Mestre e lugar | Lente Vicência Lacerda ("a Lente"), na Escola ligada ao Gabinete: o prédio das chaminés de ensaio, com o pátio de ensaio de areia. |
| Voz | Imperativo formal com "você" ("Traga", "Vá", "Conjure"). Mede, pesa e anota tudo, e fala em memória, cadeira, amostra e dado. O tique é "eu anoto". Nunca diz "não sei" e nunca pede desculpa, porque a desculpa é de Olímpia. Chama a colega de "Rabelo". |
| Recado de Joana | O menino do Mucuripe entrega, na porta do Gabinete, um papel de embrulho de peixe. No calor do lampião, sobe a letra de limão. |
| Reação ao Despertar | Quer medir e publicar. Depois da chuva: "Não se enxugue. Perto de você a medida muda, e eu quero saber quanto." À noite, há uma vela acesa na janela dela. De manhã, pesa o guarda-pó molhado numa balança de latão e responde à Sé que "o Gabinete não guarda tocado; guarda espécime". Se o Desperto dormiu fora, o livro de presença diz que ele dormiu na Escola, com a letra dela. No chamado: "Suco de limão. Truque de primeiro ano." Entrega um frasco: "Traga uma gota do que aquilo sangrar." Depois da greve, diz que, se o nome do Desperto entra na memória, "decidimos na formatura". |
| A Caixa de Mérito pagou | Matrícula, guarda-pó e Lume de treino. |
| Damiana | Aluna da Escola, de grimório. Usa a folha da classe `mago_c1_r0_equipado` (Risca lateral e Casaca do Gabinete). |
| Alunos trocados | Nenhum. Macário e Crispim não são da Escola. |
| Treino e mecânica (R) | Quatro bonecos de pano no pátio de ensaio com a Fagulha, que gasta Mana. O R é o Diapasão: batido uma vez, com o mago parado, a Mana volta depressa; batido de novo na faixa azul, a Mana sobe de uma vez e o próximo feitiço da barra sai afinado; fora da faixa, o Lume desafina e a Mana para um instante. A habilidade do treino é a Brasa de Caldeira: segurada, a brasa cresce; solta, estoura no primeiro que achar e queima quem estiver em volta; afinada, queima mais. |
| Na quest | Em `falar_mestre_chamado`, o Mago ganha o item `frasco_lente` (Frasco da Lente). A carta de ofício leva o selo do Gabinete e a assinatura da Lente (`carta_oficio@mago`). |

### Arqueira do rio Ceará no Pouso da Liga dos Mateiros e Vaqueiros

| Ponto | Como fica |
| --- | --- |
| Mestre e lugar | Mestre Tibúrcio Nogueira ("o Mestre"), velho mateiro, no curral da feira de gado, na saída da estrada do sertão. Os alunos dormem em catre no galpão, e não há chamada. |
| Voz | Fala curta de vaqueiro. Mede o tempo pelo sol ("dois palmos de sol") e o caminho pelo rastro. Chama os alvos de bonecos e o Autômato de barbatão. Nunca faz pergunta e nunca diz que tem medo, só "Não gosto disso aí". Trata o aluno por "tu", com o verbo na terceira pessoa ("tu vai"); a colega é "Rabelo". |
| Recado de Joana | Um tangerino de gado, de guiada na mão, diz o recado de boca na porteira do curral. Na origem Jangadeiro, ele conta que Joana o mandou porque "em tangerino ninguém repara". |
| Reação ao Despertar | Esconde e não pergunta. Depois da chuva: "Não gosto disso aí. [...] Fica perto de mim, do lado de cá da roda." De manhã, diz à Sé que no Pouso "só dorme vaqueiro de passagem, e vaqueiro não tem nome". No chamado: "Vai. Chuva que cai em gente não é pra ficar parada." Na saída, entrega a carta e o pano com as assinaturas da travessia. |
| A Caixa de Mérito pagou | Matrícula, arco e flechas. |
| Damiana | Aluna do Pouso, de arco. Usa a folha da classe `arqueiro_c1_r0_equipado` (coque baixo de viagem e traje verde-mata). |
| Alunos trocados | Crispim é do Pouso, então o quarto serenado é Esméria, aluna da Escola de Tiro (`aluno_pouso@arqueiro`, com a folha `atirador_c0_r0_equipado`). Ela é a fugida, e conta tudo. Macário continua o preso. O Tangerino (`menino@arqueiro`) toma o lugar do menino do Mucuripe. |
| Treino e mecânica (R) | Quatro bonecos de pano no fundo do curral com a Flechada. O R é a Caça de Espera: "Firma os pés. Segura R sem caminhar para espreitar." A fala orienta a firmar os pés e segurar R para espreitar. No kit, o arqueiro parado segura o R para espreitar: o Foco enche mais depressa e, quando a faixa enche, a próxima flecha sai certeira, o que conta como treino feito. A fala da habilidade aceita qualquer disparo forte que gaste Foco; nos dados de hoje, a ativa do nível 1 é a Flecha Retesada. |
| Na quest | Nenhuma etapa muda. A carta de ofício leva o selo da Liga em cera (`carta_oficio@arqueiro`), e o recado ao fiscal Higino vai de boca (`centro_higino_conversa@arqueiro`). |

### Acólito: Seminário da Província

| Ponto | Como fica |
| --- | --- |
| Mestre e lugar | Padre-mestre Pacífico Teles ("o Padre-mestre"), no claustro perto da Sé, com pátio de pedra, portaria, celas e a sacristia que dá para o beco da Sé. |
| Voz | Manso e prático. Trata o aluno por "você", com imperativo brando. Mede o tempo em reza (Ave-Maria, Credo, Ângelus, matinas, completas). Nunca diz "tocado" nem "serenado". Não mente: cala, ou diz meia verdade e pede perdão a Deus ("Deus me perdoe a letra"). Sabe demais: já leu sobre fuligem que anda "num livro que a Sé guarda trancado". |
| Recado de Joana | O menino do Mucuripe entrega na portaria um maço de velas da irmandade. O recado vem riscado a prego na cera da vela do meio, e o Padre-mestre derrete a vela depois de lido. |
| Reação ao Despertar | Abençoa em silêncio e esconde. Depois da chuva: "Perto de uma batina, o capuz pergunta mais baixo." De manhã, marca presença nas matinas no livro do coro, com a letra dele. No chamado, traça uma cruz na testa do Desperto sem dizer nada, tira do cordão a chave da sacristia e pede que o Santo Ofício não saiba. Na saída: "Deus viu tudo. Eu não vi nada." |
| A Caixa de Mérito pagou | Matrícula, hábito e velas. O bordão fica de fora. |
| Damiana | Aluna do Seminário, de terço e bordão. Usa a folha da classe `acolito_c1_r1_equipado` (Crespo rente e Sobrepeliz de romaria). |
| Alunos trocados | Macário é do Seminário, então o preso é Romão, aluno da Escola de Tiro (`aluno_seminario@acolito`, em anime compacto, de farda azul). Na noite, Venâncio Sá acrescenta: "O hábito do Seminário também." Crispim continua o fugido. |
| Treino e mecânica (R) | Quatro bonecos de pano no pátio com a Bordoada, e cada golpe que acerta devolve Graça. O R é o Terço de Caminho: rezar andando devagar, sem bater, enche a Graça; bater, esquivar, acender vela ou largar as contas para o terço, que recomeça do Pai-Nosso. No kit, o R é segurado, cada conta dá Graça e a dezena inteira (dez contas sem interromper) conta como treino feito. A habilidade do treino é a Vela de Novena, ou qualquer reza que o aluno saiba. |
| Na quest | Nenhuma etapa muda. A carta de ofício leva o selo do Seminário e a assinatura do Padre-mestre (`carta_oficio@acolito`). |

### Capoeirista e Arqueira

Na Roda da Estiva, Mestra Benvinda ensina a Ginga, manda um pedido de cordame ao fiscal e acompanha a investigação da diária riscada do livro do cais. No Pouso, a arqueira indígena carrega a tira que sua tia Rosa marcou durante as vazantes do rio Ceará. Higino e Joana reconhecem a travessia. Os dois fios chegam à carta de ofício, qualquer que seja a escolha sobre o livro-caixa. [Histórias e encontros](../lore/roda-e-passagem.md)

### O que ainda é provisório

- **Mapa comum.** As seis escolas usam `data/mapas/escola`, desenhado como a Escola de Tiro (quartel e campo de tiro nas dunas), com o nome da escola da classe. As falas descrevem o lugar de cada uma: o pátio de armas junto ao forte, o pátio de ensaio sob as chaminés, o curral da feira, o claustro perto da Sé e o galpão da Estiva.
- **Damiana igual ao jogador.** Nas quatro escolas novas, Damiana usa uma folha de jogador da classe e fica idêntica a quem escolhe o mesmo cabelo e a mesma roupa. O mesmo vale para Esméria, com a folha do Atirador (Coque cacheado baixo e Colete do cais).
- **Kits do Arqueiro e do Acólito.** Os dois kits (`kit_arqueiro.gd` e `kit_acolito.gd`) e o campo `treino` de `data/classe_arqueiro.json` e `data/classe_acolito.json` chegaram em 2026-12-02, depois das falas. O treino do Arqueiro conta a mecânica quando a espreita enche; o do Acólito, quando a dezena inteira é rezada.
- **Falas presas ao kit.** As falas da mecânica e da habilidade seguem os dados de cada classe. Se o kit mudar os números, o R ou a barra do nível 1, essas falas mudam junto. O Pouso ensina a segurar R em repouso e a soltar a Flecha Retesada. Na Estiva, Benvinda apresenta a troca de base e a Meia-lua da Estiva.
- **Saída pela sacristia.** No Acólito, a saída pela sacristia está só na fala; o jogador ainda sai pelo portão do mapa.
