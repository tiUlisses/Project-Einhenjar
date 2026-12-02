# Roadmap narrativo do Einhenhar Saga

> **Status:** proposta de 1 de dezembro de 2026. As fases, a ordem e os marcos ainda não foram aprovados pelo Ulisses. O que já está decidido vem de [decisoes.md](decisoes.md); o que está em aberto vai para [pendencias.md](pendencias.md).
> **Cópia em Markdown** do [documento online](https://claude.ai/artifact/9SzgAfoWXXkLNkWNqhhhBj), criado em 2026-12-01. Ao mudar um lado, atualize o outro.
> **Escopo:** só lore, história, criação de mundo, questlines e ofícios. Arte e código ficam com a frente visual (Codex) e com a thread da demo; daqui só sai a "lista para arte" de cada região.

O roadmap leva o mundo da bíblia v0.2 e da demo da greve do porto até o **Ceará completo** em 4 fases de produção, e depois abre os outros estados. A primeira etapa, **Fundações narrativas**, está em execução: ela fixa o canon que as 7 regiões vão usar, para que nada escrito depois se contradiga.

## Onde estamos

A frente visual mantém o [roadmap de personagens e monstros](arte/roadmap-elenco.md) e o [bestiário ilustrado](arte/bestiario.html). Neles, cada lista para arte do atlas ganha prioridade de produção, fonte narrativa e identificação do material já visível na demo ou na galeria.

| Já existe | Onde | Falta para expandir |
| --- | --- | --- |
| Ambientação, mitologia, 7 Casas, 7 regiões, bestiário, Terra da Luz, 8 questlines históricas em uma linha, 5 classes e 20 especializações | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) | Linha do tempo, regras do Lume e dos Famintos, o que é segredo e o que é sabido |
| 13 ofícios, crafting, refino, cordéis, economia, cosméticos | [design/oficios-economia-v0.1.md](design/oficios-economia-v0.1.md) | As questlines e os mestres de cada ofício |
| Personalização visual do personagem | idem | Quem é o protagonista na história, origens, prólogo |
| Mundo vivo e reputação, em princípio | bíblia v0.2, GDD | Arquitetura de quests, estados, regras de reputação, Balança das Casas |
| Demo jogável da greve do porto | [demo/greve-do-porto.md](demo/greve-do-porto.md) | Nenhuma região escrita em detalhe; nenhuma jornada de classe |
| Skills de narrativa instaladas | [ferramentas/skills.md](ferramentas/skills.md) | Um fluxo padrão de produção por região |

## Princípios

1. **Canon antes de conteúdo.** As fundações vêm primeiro. Sete regiões escritas sem uma base comum se contradizem.
2. **Fortaleza é a região-piloto.** A demo já está lá. O pacote de Fortaleza vira o molde de todas as outras regiões.
3. **Ordem de produção não é ordem de jogo.** O mundo é não linear e escalonado. Produzimos na ordem que destrava a Terra da Luz e as próximas demos.
4. **Níveis de acabamento.** Todo conteúdo passa por 4 níveis: **N1** premissa (um parágrafo), **N2** ficha (o modelo da skill `einhenjar-questline`), **N3** roteiro (etapas, falas-chave, escolhas e estados), **N4** diálogo final pronto para o jogo. Só chega a N4 o que vai ser implementado.
5. **Cada entrega tem um portão.** Nada vira canon sem o Ulisses aprovar. A aprovação entra com data em [decisoes.md](decisoes.md).
6. **Lore e arte andam juntas, mas separadas.** Cada região gera uma "lista para arte" (criaturas, NPCs, cenários, paleta) para a frente visual. Esta frente não mexe em arte nem em código.

## Visão geral das fases

| Fase | O que entrega | Marco | Status |
| --- | --- | --- | --- |
| 0. Consolidação | Bíblia v0.2, GDD, ofícios v0.1, demo, documentação em .md | — | Concluída |
| 1. Fundações narrativas | 8 documentos de canon que todas as regiões usam | **M1** Fundações aprovadas | Em execução |
| 2. Fortaleza, região-piloto | Pacote completo da região, em N3 nos arcos principais | **M2** Fortaleza pronta para a Demo 2 | A seguir |
| 3. As outras 6 regiões | Um pacote por região, na ordem recomendada | **M3** Triângulo inicial; **M4** 7 regiões em N2 | Planejada |
| 4. O Ceará inteiro | Terra da Luz completa, fio de fundo, Famintos, endgame, eventos | **M5** Ceará completo | Planejada |
| 5. Outros estados | Uma província por vez, com o mesmo pacote | **M6** Primeira província | Planejada |

```mermaid
flowchart LR
  F0[Fase 0<br/>Consolidação] --> F1[Fase 1<br/>Fundações]
  F1 --> M1{{M1 Fundações aprovadas}}
  M1 --> F2[Fase 2<br/>Fortaleza piloto]
  F2 --> M2{{M2 Demo 2 pronta no papel}}
  M2 --> F3a[Sertão Central]
  F3a --> F3b[Litoral Leste]
  F3b --> M3{{M3 Triângulo inicial}}
  M3 --> F3c[Baturité]
  F3c --> F3d[Cariri]
  F3d --> F3e[Inhamuns]
  F3e --> F3f[Norte]
  F3f --> M4{{M4 7 regiões em N2}}
  M4 --> F4[Fase 4<br/>Ceará inteiro]
  F4 --> M5{{M5 Ceará completo}}
  M5 --> F5[Fase 5<br/>Outros estados]
```

## Fase 1: Fundações narrativas (em execução)

O objetivo é responder, uma vez só, as perguntas que toda região faria. Todos os documentos novos são **propostas** até o Ulisses aprovar.

| # | Documento | O que responde |
| --- | --- | --- |
| 1 | `lore/cronologia-e-cosmologia.md` | Linha do tempo do Crepúsculo a 1850; o que é o Lume e o dom; as regras dos Famintos; o que o povo sabe, o que a Igreja diz e o que é verdade; calendário de estações e festas |
| 2 | `lore/protagonista-e-origens.md` | Quem é o jogador na história; origens escolhidas na criação do personagem; como a classe entra; o prólogo em Fortaleza |
| 3 | `lore/faccoes-e-reputacao.md` | Ficha de cada facção e de cada Casa; quem lidera, o que quer, o que oferece; níveis de reputação; a Balança entre pecado e virtude de cada Casa; portas que se fecham |
| 4 | `design/arquitetura-de-quests.md` | Tipos de quest, anatomia de uma região, escalonamento, estados e IDs, escolhas e consequências, Gazeta do Lume, regras de coop |
| 5 | `lore/guia-de-voz-e-nomes.md` | Tom noir de sol na prática; vocabulário de época; como fala cada grupo e cada Casa; como dar nomes; o que evitar |
| 6 | `design/oficios-questlines.md` | Mestres e corporações dos 13 ofícios; a quest de cada um dos 5 graus; receitas de pecado e de virtude de cada Casa |
| 7 | `lore/jornadas-de-classe.md` | A missão de evolução de cada uma das 10 linhas e 20 especializações, na região onde ela nasce |
| 8 | `lore/atlas-do-ceara.md` | Tudo distribuído por região: arcos, questlines históricas, passos da Terra da Luz, Famintos, masmorras, jornadas de classe, mestres de ofício, botijas, eventos |

Também nesta etapa: sincronizar a cópia `design/oficios-economia-v0.1.md`, que ficou atrás do documento online (ainda mostra 10 ofícios e patuás; o online já tem 13 ofícios e cordéis).

**Portão M1:** o Ulisses responde às decisões de canon listadas no fim deste documento e aprova as fundações, com ajustes.

## Fase 2: Fortaleza, a região-piloto

Fortaleza é escrita inteira, no pacote padrão, e vira o molde das outras regiões.

**Pacote padrão de uma região** (vale para todas):

1. **Bíblia da região:** geografia e pontos de interesse, cidade-sede e vilas, a Casa (família, pecado, virtude, Balança), o Faminto local, facções presentes, economia, festas, lendas.
2. **Elenco:** NPCs com nome, voz, desejo e arco; registro no glossário.
3. **Arcos regionais:** 3 ou mais, cada um com 4 a 7 etapas e uma masmorra no fim.
4. **Questlines históricas:** as da região, sempre com Faminto e culpado humano.
5. **Passos da Terra da Luz** que acontecem na região.
6. **Jornadas de classe** que nascem na região.
7. **Mestres de ofício** da região e suas quests de grau.
8. **Contratos de facção e Pedidos da Feira** repetíveis.
9. **Masmorras:** 2, com chefe e lore.
10. **Lore oblíqua:** 5 a 10 botijas, páginas da Crônica dos Antigos, manchetes da Gazeta, placas e recibos.
11. **Eventos do mundo** locais (seca e inverno, festas, greves, ataques de bando).
12. **Lista para arte:** criaturas, NPCs principais, cenários-chave e paleta, para a frente visual.
13. **Revisão:** checklist da `einhenjar-mundo`, `shared-world` (conflitos de canon) e `sensitivity-check`. Aprovação do Ulisses.

**O que Fortaleza traz de específico:**

- O prólogo do jogo e a entrada no mundo aberto.
- Arcos: os operários mortos com runas; a greve da Liga Operária; as relíquias contrabandeadas no porto e o comprador dentro do Santo Ofício.
- Terra da Luz 1 (a gráfica), 2 (o livro-caixa) e 4 (a greve do porto). A demo já cobre parte das missões 2 e 4.
- Questlines históricas: O Ano da Bexiga e A Revolta da Chibata.
- Casa Studart por inteiro: o Comendador Aurélio, Dona Henriqueta e a Balança entre Avareza e Caridade. O Cobrador completo, com as três formas.
- Masmorras: os túneis de escoamento e a fábrica abandonada da Rua do Fogo.
- Jornadas das classes que nascem em Fortaleza (Academia de Armas, Escola Arcana, Seminário, Escola de Tiro, Gabinete).
- Mestres de grau 2 de todos os ofícios, o hub do Mercado Central e a Gazeta do Lume.

**Saída:** arcos principais e prólogo em N3, o resto em N2, o recorte da Demo 2 em N4 e a lista para arte. A leitura sensível da Terra da Luz acontece antes de qualquer diálogo final.

**Marco M2:** Fortaleza aprovada e pronta para a thread da demo implementar a Demo 2.

## Fase 3: As outras 6 regiões

Cada região recebe o mesmo pacote de Fortaleza. A ordem abaixo é recomendação de produção, não ordem de jogo.

| Ordem | Região | Casa e Faminto | Por que nesta posição | Destaques |
| --- | --- | --- | --- | --- |
| 3.1 | Sertão Central (Quixadá) | Queiroz · A Bocarra | Ícone do mundo: gigantes e Lume. Terra da Luz 3 acontece aqui | Os Currais da Seca, gigante que se mexe, cangaceiros dos trens de Lume, açude do Gabinete |
| 3.2 | Litoral Leste (Aracati) | Caminha · A Moça do Véu | Continua a greve do porto (Terra da Luz 4) e abre o mar de Ysmera | Navio fantasma, salinas, jangadeiros de Canoa Quebrada |
| M3 | **Triângulo inicial** | — | Fortaleza, Quixadá e Aracati juntas formam um jogo completo do nível 1 ao 50 | Base possível para um acesso antecipado (decisão do Ulisses) |
| 3.3 | Serra de Baturité | Barroso · O Olho-Grande | Redenção, a primeira vila livre (Terra da Luz 5) | Quebra-Quilos, mosteiro, herança envenenada, mata da Caipora |
| 3.4 | Cariri (Crato) | Alencar · O Coroado | Fé, fósseis e o maior obstáculo da Terra da Luz 6 | O Caldeirão, o beato, os penitentes tomados, ossadas de dragão |
| 3.5 | Inhamuns (Tauá) | Feitosa · O Cão | A lei contra a vendeta (Terra da Luz 6, o tribunal) | Voluntários a Pau, a nascente, o boi encantado |
| 3.6 | Norte (Sobral) | Frota · O Sono-de-Chumbo | O eclipse e o templo de Sennar são o clímax natural do fio de fundo | Revolta dos Marimbondos, Ibiapaba, Jericoacoara |

**Marco M4:** as 7 regiões em N2, com as listas para arte entregues.

## Fase 4: O Ceará inteiro

Fecha as tramas que atravessam regiões.

- **Terra da Luz 7:** a província declara a abolição. As escolhas do jogador decidem quais Casas apoiam, quais caem e quem ganha poder.
- **Fio de fundo opcional** (se aprovado): pistas em todas as regiões e o desfecho. Nunca obrigatório para evoluir.
- **Os Sete Famintos:** a forma final de cada um e o que resta do Sem-Nome.
- **Endgame no nível 50:** masmorras difíceis, chefes de Casa, Famintos em versão final.
- **Calendário do mundo:** seca e inverno, São João, romarias, Festa do Mar. Cada festa pode virar tema de temporada do passe cosmético.
- **Ofícios no topo:** quests de grau 4 (Mestre de Casa) de todas as Casas e de grau 5 (Lendário).
- **Revisão geral de canon** e leitura sensível final.

**Marco M5:** Ceará completo em N2, com o que for implementado em N3 e N4. É a narrativa da v1.

## Fase 5: Outros estados

Cada província nova reaproveita o pacote de região e soma Casas locais, deuses mais fortes, criaturas próprias e 1 ou 2 especializações. Antes de abrir uma província, o Ceará já planta uma "ponte" para ela.

| Província | Ponte plantada no Ceará | Questline histórica |
| --- | --- | --- |
| Bahia | Um peregrino nascido em Quixeramobim (Sertão Central) | Canudos; Revolta dos Malês |
| Piauí | Pinturas nas rochas da fronteira da Ibiapaba | A versão do Crepúsculo que a Igreja escondeu |
| Rio Grande do Norte | O sal refinado com Lume nas salinas de Aracati | A guerra do sal |
| Pernambuco | A companhia rival da Real Companhia do Lume | Rival industrial de Fortaleza |
| Paraíba | Gigantes que nunca petrificaram por inteiro | — |
| Maranhão | O último lugar onde Oran teria sido visto | Balaiada |

A primeira província é decidida no marco M5. **Marco M6:** a primeira província em N2.

## Trilhas contínuas

Correm em todas as fases, dentro do pacote de cada região:

- **Ofícios:** cada região traz seus mestres e as quests de grau 3 a 5.
- **Classes:** cada região traz as jornadas das especializações que nascem nela.
- **Lore oblíqua:** botijas, páginas da Crônica dos Antigos, manchetes e anúncios da Gazeta do Lume.
- **Bestiário:** criaturas novas por região, na lista para arte.
- **Revisão:** canon (`shared-world`), sensibilidade (`sensitivity-check`) e originalidade (nada de RO, Lost Ark ou WoW).
- **Memória do projeto:** `decisoes.md`, `pendencias.md`, `glossario.md` e as cópias online sempre em dia.

## Ordem de produção

1. Fundações: os 8 documentos da Fase 1 e a sincronização dos ofícios.
2. Portão M1: o Ulisses decide o canon em aberto e aprova as fundações.
3. Fortaleza: bíblia da região e elenco.
4. Fortaleza: fichas (N2) de todos os arcos, questlines, jornadas de classe e ofícios.
5. Fortaleza: roteiros (N3) do prólogo e dos arcos principais.
6. Leitura sensível da Terra da Luz em Fortaleza.
7. Portão M2: recorte da Demo 2 em N4 e lista para arte entregues à thread da demo e à frente visual.
8. Sertão Central: pacote completo.
9. Litoral Leste: pacote completo.
10. Portão M3: decidir se o triângulo inicial vira um acesso antecipado.
11. Serra de Baturité, Cariri, Inhamuns e Norte, nessa ordem.
12. Portão M4: as 7 regiões em N2.
13. Tramas do Ceará inteiro: Terra da Luz 7, fio de fundo, Famintos.
14. Endgame, calendário de eventos e ofícios de topo.
15. Revisão geral de canon e sensibilidade. Portão M5.
16. Escolha e produção da primeira província. Portão M6.

## Marcos e portões

| Marco | O que precisa estar pronto | Quem aprova | O que destrava |
| --- | --- | --- | --- |
| M1 Fundações aprovadas | 8 documentos da Fase 1 revisados; decisões de canon respondidas | Ulisses | Escrever regiões em paralelo sem contradição |
| M2 Fortaleza pronta | Pacote de Fortaleza; arcos principais em N3; recorte da Demo 2 em N4; lista para arte | Ulisses | A Demo 2 (thread da demo) e a arte de Fortaleza (frente visual) |
| M3 Triângulo inicial | Sertão Central e Litoral Leste completos | Ulisses | Decisão sobre acesso antecipado |
| M4 7 regiões em N2 | As 4 regiões restantes completas | Ulisses | Fase 4 |
| M5 Ceará completo | Terra da Luz, fio de fundo, Famintos, endgame, revisão geral | Ulisses | A narrativa da v1 e a escolha da primeira província |
| M6 Primeira província | Pacote da província em N2 | Ulisses | Expansões seguintes |

## Como cada região é produzida

1. **Pesquisa:** a história real que inspira as questlines, a geografia e a cultura da região. Fontes anotadas no documento.
2. **Bíblia da região:** skills `settlement-design`, `governance-systems` e `economic-systems`.
3. **Elenco e nomes:** `character-naming` e `character-arc`, seguindo o guia de voz e nomes.
4. **Fichas das quests:** `einhenjar-questline` e `key-moments`.
5. **Lore oblíqua:** `oblique-worldbuilding`.
6. **Revisão:** `einhenjar-mundo`, `shared-world` e `sensitivity-check`.
7. **Aprovação do Ulisses**, registrada em `decisoes.md`.
8. **Roteiro e diálogo final** (`dialogue`) só quando a região entrar em implementação.
9. **Entrega:** lista para arte para a frente visual e recorte jogável para a thread da demo.

## Decisões de canon em aberto

Estas respostas destravam o roadmap. Até chegarem, os documentos seguem a proposta marcada e deixam a parte dependente separada, para trocar sem reescrever o resto.

| Decisão | Por que importa | Proposta atual | O que bloqueia |
| --- | --- | --- | --- |
| Fio de fundo opcional: sim ou não, e qual? | Define a Fase 4 e a camada secreta da cosmologia | "A Chuva Presa": o Sem-Nome é o que restou de Oran, partido pelos Einhenhar no fim do Crepúsculo; os dons das Casas são pedaços dele. Opcional, nunca obrigatório | Fase 4; camada secreta das fundações |
| Quem é o protagonista? | Define o prólogo, as origens e por que o jogador enfrenta Famintos | Um Desperto: alguém do povo com o dom, sem pertencer a nenhuma Casa. Despertos são raros, temidos pelas Casas e caçados pelo Santo Ofício | Prólogo (Fase 2) |
| De onde vêm as Casas? | A bíblia diz "mil anos de sangue", mas o Império, a Igreja e os sobrenomes são da era colonial | O dom passa pela posse de um Ferro, a relíquia de cada Casa, e não só pelo sangue. Os fundadores coloniais tomaram os Ferros e reescreveram a genealogia | Cronologia; fichas das Casas |
| Povos originários | Já pendente. Inhamuns, Cariri e Ibiapaba têm história indígena forte | Povos com terras e facções próprias, com consultoria cultural, sem usar suas crenças como magia ou monstro | Fase 3 |
| As 7 Casas e os sobrenomes | Já pendente | Manter a tabela atual | Tudo |
| Acesso antecipado no M3? | Muda a prioridade entre o N3 e o N2 | Decidir no M3 | Fase 3 |
| Equipe e prazo | Já pendente | Sem datas até haver equipe | Datas do roadmap |

## Riscos

- **Contradições entre regiões:** as fundações e a checagem `shared-world` em cada região.
- **Temas reais sensíveis** (escravidão, seca, Canudos, Caldeirão, Chibata): leitura sensível antes de qualquer diálogo final.
- **Escopo grande:** 7 regiões vezes o pacote completo. Os níveis de acabamento seguram isso: N4 só para o que vai ser implementado.
- **Lore descolada da arte:** a lista para arte de cada região vai para a frente visual antes da implementação.
- **Proposta tratada como decisão:** tudo novo nasce marcado como proposta e só entra em `decisoes.md` com a aprovação do Ulisses.
