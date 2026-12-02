# Arquitetura de quests (v0.1)

> **Cópia em Markdown** do [documento online](https://claude.ai/artifact/HGQVcMxfQjf4MfB95AJP43), criada em 2026-12-01.
> **Status:** proposta da Etapa 1 do [roadmap narrativo](../roadmap-narrativo.md). Nada aqui foi aprovado pelo Ulisses ainda; o que já é decisão está em [decisoes.md](../decisoes.md). As propostas que dependem de decisões em aberto estão marcadas.
> Ao mudar algo aqui ou no documento online, atualize o outro.

Toda quest do Einhenhar Saga tem um tipo, mora numa região, salva no mundo do dono o que muda e nunca prende o jogador num caminho só. Este é o molde que Fortaleza e as outras 6 regiões vão seguir a partir da Fase 2.

**O que já é decisão** ([decisoes.md](../decisoes.md)):

- sem campanha central;
- mundo vivo com reputação e leveling não linear;
- questlines históricas só com nome e inspiração, sempre com Faminto e culpado humano;
- Terra da Luz;
- fio de fundo opcional "A Chuva Presa";
- protagonista Desperto;
- poder das Casas vindo de várias fontes;
- mundo próprio por jogador, coop com drop próprio e hub.

**Todo o resto é proposta.** Fontes: [bíblia v0.2](../lore/mundo-e-classes-v0.2.md), [rede.md](../rede.md), [demo da greve do porto](../demo/greve-do-porto.md), [ofícios e economia](oficios-economia-v0.1.md) e as skills `einhenjar-questline` e `godot-quest-system`.

## 1. Tipos de quest

Existem 12 tipos de quest, e cada um cumpre uma função só. A tabela diz onde cada tipo aparece, se repete, o que costuma dar e até que nível de acabamento precisa chegar (N1 a N4, seção 9).

| Tipo | Função | Onde aparece | Repetível | Recompensa típica | Acabamento esperado |
| --- | --- | --- | --- | --- | --- |
| Prólogo | Ensina a jogar, desperta o protagonista, apresenta as forças | Fortaleza, níveis 1 a 5, sempre solo | Não | XP até o nível 5, primeiro equipamento, cartas das forças; abre coop e hub | N3 na Fase 2; N4 no recorte da Demo 2 |
| Arco regional | Conta um conflito local: Casa, facções e Faminto | 3 ou mais por região; um deles é o arco da Casa e do Faminto | Não | XP alto, réis, item Raro ou Épico, reputação, peso na Balança, mudança visível na cidade | N2 em todas as regiões; N3 nos arcos principais de Fortaleza |
| Questline histórica | Traz um evento real pelo nome e pela inspiração | 0 a 2 por região (bíblia; o Litoral Leste não tem: atlas, pendência 1) | Não | XP alto, título, reputação, mudança no mundo | N2; leitura sensível antes do N4 |
| Terra da Luz | A luta pela abolição, em 7 missões que cruzam regiões | Fortaleza, Sertão Central, Litoral Leste, Baturité, Cariri, Inhamuns e de volta a Fortaleza | Não | Reputação com as Libertadoras e aliados, mudanças grandes no mundo, título | N2; leitura sensível antes de qualquer diálogo final |
| Fio de fundo | Liga as regiões pelo mistério de A Chuva Presa. Opcional | Pelo menos 1 pista por região; desfecho no Norte | Não | Páginas da Crônica, títulos, cosméticos de mundo. Nunca é exigido para evoluir | N1 agora; N2 na Fase 3; desfecho na Fase 4 |
| Jornada de classe | Troca de classe: linha no 10, especialização no 30 | Na região onde a classe nasce (bíblia, "Onde se forma") | Não | A classe nova, habilidades, traje de classe | N2 (documento de jornadas de classe) |
| Quest de ofício | Libera os graus 2 a 5 de um ofício | Grau 2 em Fortaleza; 3 em Quixadá ou Sobral; 4 na cidade da Casa honrada; 5 com um Faminto ou um Antigo | Não | Grau novo, receitas, título de artesão; no grau 5, item de assinatura | N2 (documento de questlines de ofícios) |
| Contrato de facção | Trabalho pago que move a reputação | Anúncios da Gazeta do Lume e sede de cada facção | Sim, com rodízio | Réis, reputação, materiais | N2 do modelo; variações geradas |
| Pedido da Feira | Encomenda de crafting com prazo | Mercado Central e feiras das cidades | Sim, com rodízio | XP de ofício, réis, reputação com quem encomenda | N2 do modelo; variações geradas |
| Botija e Crônica | Exploração: tesouro enterrado, alma guardiã, páginas da Crônica dos Antigos | 5 a 10 botijas e 3 a 5 páginas por região | Não: cada uma uma vez por mundo | Tesouro em réis e itens, página da Crônica, às vezes uma pista do fio | N2 curto (ficha de botija) |
| Evento do mundo | Muda a região por um tempo: seca e inverno, festas, greves, romarias, ataques de bando | Calendário de cada região e da província | Sim, por ciclo | Réis, materiais, cosmético de temporada ganho jogando | N2 |
| Assunto pendente | Quest pessoal da origem do protagonista | Chega por carta no fim do prólogo e aponta uma região | Não | Desfecho pessoal, reputação, título. Nunca poder | N1 agora (documento de protagonista e origens) |

**Regras dos tipos (proposta):**

1. Uma quest tem um tipo só. Se um passo da Terra da Luz também empurra o arco da Casa, ele é Terra da Luz, e o arco o cita como fonte de pista. Exemplo: `fortaleza_greve_porto`.
2. Quest repetível nunca muda estado de história. Contratos, Pedidos e Eventos mexem em réis, reputação e materiais.
3. Nenhuma recompensa de quest é vendida por dinheiro real, e nenhum cosmético pago imita uma recompensa de quest.
4. Nenhum contrato, de nenhuma facção, manda capturar, devolver, vigiar ou entregar pessoa escravizada, fugida ou tocada. Nenhum manda reprimir revolta, motim, greve ou levante do povo: de escravizados, do povo com medo do cativeiro (Marimbondos), de feirantes (Quebra-Quilos), de marinheiros (Chibata), de operários ou jangadeiros em greve, de retirantes ou da comunidade do Caldeirão. O gerador de variações bloqueia esses alvos.

### Como uma quest chega ao jogador

A Gazeta do Lume é o quadro de missões, mas não é o único gancho. Proposta:

| Gancho | Exemplo | Tipos que mais usam |
| --- | --- | --- |
| Manchete da Gazeta | "Mais um operário achado com runas na pele" | Arco regional, histórica |
| Anúncio "Precisa-se" da Gazeta | "Paga-se bem a quem acompanhe carga de Lume até Baturité" | Contrato, Pedido |
| Carta | Convite de uma Casa; a carta do Assunto pendente | Assunto pendente, jornada, Herança |
| NPC que manda chamar | Joana Quitéria chama o Desperto na escola (demo) | Terra da Luz, arcos |
| Evento no mapa | Fumaça na estrada, romaria passando, sino tocando fora de hora | Evento, contrato |
| A Vista | Um papel que suja os dedos de fuligem fria | Arco do Faminto, fio de fundo, Herança |
| Objeto no chão | Bilhete, recibo, folheto | Botija, fio de fundo, arcos |

**A Vista na investigação (proposta).** O documento de protagonista e origens propõe a Vista, o olho do dom antigo, e deixa para este documento a regra de jogo. Proposta: é um modo de segurar um botão, sem dano, que realça pistas no cenário. Toda etapa de investigação tem pelo menos uma pista que só a Vista mostra e uma que qualquer um acha conversando. Assim a Vista ajuda e nunca tranca.

## 2. A estrutura de uma região

Toda região é entregue no mesmo pacote jogável, e o centro dele é o arco da Casa e do Faminto. O pacote de produção completo (bíblia da região, elenco, lista para arte) está no [roadmap](../roadmap-narrativo.md); aqui fica só o que o jogador joga.

| Peça | Quantidade | Tipo | Como se liga ao resto |
| --- | --- | --- | --- |
| Arco da Casa e do Faminto | 1 | Arco regional em 3 atos (seção 3) | Espinha da região. Termina com a Balança decidindo quem manda na Casa |
| Outros arcos regionais | 2 ou mais | Arco regional | Cada um mostra o Sinal ou a Presença do Faminto por outro ângulo e entrega uma pista da âncora ou do culpado |
| Questline histórica | 0 a 2 por região (bíblia; o Litoral Leste não tem: atlas, pendência 1) | Histórica | Usa o Faminto da Casa ou outro. Exemplo: O Cão na Revolta da Chibata, em Fortaleza. Fora da sua Casa, o Faminto se prende a uma âncora menor |
| Passos da Terra da Luz | 0 a 4 | Terra da Luz | Os passos 2 e 4 (parte de Fortaleza) se cumprem na greve do prólogo. Os passos 1, 3, 4 (parte de Aracati), 5 e 6 abrem depois do prólogo, em qualquer ordem. O 7 pede os anteriores |
| Pista do fio de fundo | 1 ou 2 | Fio de fundo | Em lugar que o jogador já visita: masmorra, botija, NPC. Nunca no caminho obrigatório de nada |
| Jornadas de classe | As que nascem ali | Jornada | Puxam jogadores de outras regiões |
| Quests de ofício | Mestres da região, graus 3 a 5 | Ofício | O grau 4 depende da Casa honrada; o 5, de um Faminto ou de um Antigo |
| Contratos de facção | 4 a 8 modelos por facção presente | Contrato | Sobem e descem a reputação que abre ou fecha rotas dos arcos |
| Pedidos da Feira | 6 a 10 modelos | Pedido | O que se encomenda mostra o pecado da Casa e os preços da região |
| Botijas | 5 a 10 | Botija e Crônica | Cada uma conta um pedaço da história local |
| Páginas da Crônica | 3 a 5 | Botija e Crônica | Contam o Crepúsculo na região; uma pode ser pista do fio |
| Masmorras | 2 | Dentro dos arcos | Uma fecha o arco da Casa; a outra, um dos outros arcos |
| Eventos locais | 1 ou 2, mais os da província | Evento | Mudam inimigos, rotas e preços enquanto duram |
| Assuntos pendentes | Os que apontam para a região | Assunto pendente | Porta pessoal para um arco local |

### Como as peças se encaixam

1. **Chegada.** Uma cena curta na entrada mostra o pecado da Casa e uma fresta da virtude. A Gazeta local ou uma carta oferece 2 ou 3 ganchos.
2. **Arcos em paralelo.** O jogador escolhe a ordem. Nenhum arco depende de outro para começar (bíblia).
3. **Presença crescendo.** Enquanto o arco da Casa não fecha, a Presença do Faminto pesa nos sistemas da região: preços, sono, brigas, sede ou fofoca.
4. **Pistas que se somam.** Cada outro arco concluído dá uma pista da âncora ou do culpado. Elas abrem opções no ato 3, mas nenhuma é obrigatória.
5. **Desfecho.** O ato 3 resolve Corpo, âncora e culpado. A Balança decide quem manda na Casa, e a cidade muda de cara.
6. **Depois.** Contratos, Pedidos, botijas e eventos continuam. Os NPCs lembram o que o jogador fez.

**Exemplo: Fortaleza** (proposta; o pacote completo é da Fase 2). O Corpo do Cobrador cai no prólogo, mas a âncora e o culpado ficam de pé: "Sempre... há... outro... devedor...". O arco da Casa Studart começa, então, com o Cobrador de volta, ainda em Sinal. É a primeira lição do jogo: derrubar o Corpo não basta. Os outros arcos cercam a mesma Casa por lados diferentes: operários mortos com runas, greve da Liga, relíquias do porto. O mesmo fazem O Ano da Bexiga, A Revolta da Chibata e os passos 1, 2, 4 (parte de Fortaleza) e 7 da Terra da Luz.

## 3. O arco do Faminto em três atos

O arco da Casa usa uma forma do Faminto por ato: Sinal, Presença e Corpo. Fechar de vez exige mais que vencer o chefe: o jogador também quebra a âncora e enfrenta o culpado humano. As regras dos Famintos (porta, âncora, formas, derrota) estão no documento de cronologia e cosmologia; aqui está o que o jogador faz.

| Ato | O que o mundo mostra | O que o jogador faz | Etapas típicas | Estados salvos |
| --- | --- | --- | --- | --- |
| 1. Sinal | Boatos, presságios, coisas que somem. Todo mundo percebe; ninguém liga uma coisa à outra | Investiga: ouve boatos, junta recortes da Gazeta, usa a Vista e acha a porta (o ato do pecado e o consentimento) | Investigação noir, diálogo, exploração curta | `<faminto>_ato` = `sinal`; `<faminto>_porta` = `achada` |
| 2. Presença | A região adoece, e isso aparece nos sistemas: lojas, NPCs, inimigos | Protege quem sofre, descobre a âncora e o culpado, escolhe aliados (a virtude da Casa, facções) | Escolta, defesa, diálogo com escolha, a primeira masmorra | `<faminto>_ato` = `presenca`; `<faminto>_ancora` = `achada`; `<faminto>_culpado` = `conhecido` |
| 3. Corpo | O Faminto em forma de chefe, visto inteiro só por quem tem dom antigo | Enfrenta o Corpo, quebra a âncora, decide o destino do culpado | Masmorra de desfecho, chefe com fases, cena de escolha | `<faminto>_porta`, `<faminto>_ancora`, `<faminto>_culpado`, `balanca_<casa>` |

**A Presença nunca trava (proposta).** Os efeitos têm teto: preços até 130% do normal, horários de NPC trocados, mais inimigos na rua. Nada impede o jogador de comprar, dormir, viajar ou fazer outra quest.

### A âncora e o culpado

**Âncora.** É o objeto ligado à porta. O do Cobrador é o livro-caixa (canon); as outras seis estão propostas no documento de cronologia e cosmologia. Proposta de quest: a âncora se quebra numa etapa própria, com um ato da virtude da Casa feito sobre o objeto, diante de testemunhas. Quem faz é o Desperto ou alguém da Casa. Quebrar à força não basta.

**Culpado humano.** É quem abriu a porta. O jogador escolhe como enfrentá-lo, e cada caminho custa alguma coisa:

| Caminho | O que é | Quem ajuda | Custo típico |
| --- | --- | --- | --- |
| Expor | Levar a prova a público: Gazeta, jornal abolicionista, praça | Imprensa, Sociedade Libertadora, Liga | A Casa revida; quem deu a prova fica em perigo |
| Julgar | Levar a um tribunal ou ao Presidente da Província | Bacharéis como Joaquim Feitosa, a Brigada do Oculto | Lento; com reputação baixa, o culpado compra o juiz |
| Convencer | Fazer o culpado desfazer o trato por conta própria | A virtude da Casa, um padre, a família | Exige confiança alta; se falha, o culpado foge |
| Depor | Tirar o culpado do mando da Casa | A virtude, um rival, uma facção | Abre um vácuo: a Balança pode cair para um terceiro |

**Matar o culpado não fecha a porta (proposta).** Abre outra: a da Ira. Se o jogador mata quem abriu a porta, a região ganha um Sinal do Cão. É a regra dos "dois culpados" levada até o fim.

### Resultados

| Resultado | Condição | O que acontece |
| --- | --- | --- |
| Fechado por um tempo | Só o Corpo caiu | A Presença some por um ciclo. Na troca de estação seguinte, o Sinal volta noutro lugar, e o arco abre a parte `<regiao>_<arco>_retorno` |
| Fechado de vez | Corpo, âncora e culpado | O Faminto some da região até alguém abrir porta nova. A Presença acaba e os sistemas voltam ao normal |
| Arco parado | O jogador não volta | A Presença continua, sempre com teto. Nada fora do arco depende dele |

### O Cobrador em Fortaleza, ato por ato (proposta)

1. **Sinal.** Recibos com uma assinatura que ninguém lê aparecem no bolso dos operários mortos. Na página arrancada, nomes se mexem. O Desperto junta os recortes e acha a porta: a "outra assinatura" no livro-caixa, ao lado da do Comendador.
2. **Presença.** Juros sobem, relógios de ponto adiantam, a casa de penhor enche. O Desperto protege devedores e descobre que o resto do livro-caixa está no cofre da Casa. O culpado é o Comendador Aurélio Studart, que assinou.
3. **Corpo.** O Cobrador volta inteiro. Para quebrar a âncora, um ato de Caridade sobre o livro, diante de testemunhas (proposta: perdoar em público as dívidas escritas nele). O destino do Comendador depende de `greve_livro_caixa` (seção 5).

## 4. Herança de Casa: padrão de quest

Herança de arco tem pelo menos duas rotas. Herança de masmorra, de conserto com a virtude ou de ofício (Obra de Herança) pode ter uma só. Cada rota move a reputação e a Balança da Casa de um jeito diferente. A decisão de 2026-12-01 diz que o poder das Casas vem de várias fontes, incluindo artefatos que os jogadores cobiçam. O nome "Herança", as rotas e os efeitos são proposta. O documento de facções propõe quais Heranças cada Casa guarda.

**Regras (proposta):**

1. Cada Herança existe uma vez por mundo, e só o dono do mundo pode conquistá-la.
2. Herança é item lendário único, vinculado ao personagem. Não se troca, não se vende no hub, não vai à Casa de Penhor e nunca é vendida por dinheiro real.
3. A Herança responde ao sangue do Desperto. Toda quest de Herança tem uma cena em que ela acorda.
4. O Ferro de cada Casa não segue este padrão: não é equipável e só chega às mãos do jogador pelo fio de fundo (Fase 4). A guarda do Ferro pode mudar na leitura da Balança (facções, seção 5).
5. A Casa sempre responde: capangas, convite de casamento, oferta de compra ou queixa ao Santo Ofício.
6. O leilão é gancho, não loja. Um anúncio de leilão pode levar à Herança, mas o lance em réis nunca basta: quem arremata é um NPC (um agente da Real Companhia, um herdeiro rival), e o jogador segue por uma das rotas.

### As etapas

1. **Rumor.** A Herança aparece num gancho: a Vista sente calor numa vitrine, um herdeiro oferece um trato, a Gazeta anuncia um leilão.
2. **História.** O jogador descobre o que a Herança faz na história e como a Casa a conseguiu: conquista, compra ou fraude.
3. **Rota.** O jogador escolhe uma das rotas abertas. Estados e reputação decidem quais estão abertas.
4. **Despertar.** A Herança acorda nas mãos do Desperto. Cena curta, sem combate.
5. **Resposta da Casa.** Contrato hostil, visita, carta ou emboscada. É aqui que a Balança se move.

### As rotas

| Rota | Pré-requisito típico | Reputação | Balança da Casa | O jogador fica com a Herança? |
| --- | --- | --- | --- | --- |
| Roubo | Planta do casarão ou do cofre; alguém de dentro (criado, capanga comprado, bando) | Casa cai muito; quem ajudou sobe | -1 (Herança torta) | Sim. A Casa caça o Desperto na região |
| Favor da virtude | Balança da Casa em +1 ou mais, ou a quest de virtude da região concluída (com Dona Henriqueta, Clarisse Queiroz, Madre Inês...) | Coronel cai | +1 (Herança limpa) | Sim. A virtude fica exposta: o coronel sabe quem entregou |
| Resgate de um Faminto | A Herança foi dada num pacto ou engolida pelo Faminto; aparece no ato 2 ou 3 | Depende da saída | +1 (Herança limpa). Depois: entregar ao coronel, -2; à virtude, +2; ficar, 0 | Devolver ao coronel: não (réis e reputação no lugar). Entregar à virtude: sim, ela confia a guarda ao Desperto. Ficar: sim |
| Ofício grau 5 | Obra de Herança, aberta no grau 5 do ofício; a Herança está partida, apagada ou desmanchada | Corporação do ofício sobe; a Casa sobe se a obra volta para ela | Entregar ao coronel, -2; à virtude, +2; ficar, 0 | Sim, se refeita para si; a peça leva também o nome do artesão |
| Desafio | Duelo ou desafio aberto ao dono da Herança (como o Cajado e a Lança) | A Casa cai; quem assistiu espalha o feito | -1 (Herança torta) | Sim. O vencido quer revanche |
| Paga | O coronel ou um herdeiro oferece a Herança como prenda ou paga de um serviço (como a Concha da Navegante e os Brincos) | Quem paga sobe; a virtude desconfia | -1 (Herança torta) | Sim. A Casa cobra o serviço depois |
| Achado | Masmorra ou lugar antigo onde a Herança se perdeu (como o Disco de Sennar) | A Casa só sabe depois e reage quando sabe | +1 (Herança limpa) | Sim. A Casa pede de volta |

### A Balança em dados (proposta)

O documento de facções define o que a Balança significa para cada Casa; aqui fica só o formato que as quests usam.

- `balanca_<casa>`: inteiro de -10 (pecado) a +10 (virtude). O valor inicial de cada Casa vem do documento de facções.
- Pesos: Herança, 1 ou 2; escolha central de arco ou passo da Terra da Luz, 2; escolha final do arco, desfecho de histórica ou âncora quebrada, 3. A tabela completa está no documento de facções (seção 5).
- A Balança só é lida no fim do arco da Casa. Leitura (facções, seção 5):
  - +4 ou mais: a virtude assume.
  - -4 ou menos: o coronel fica.
  - De -3 a +3: um terceiro, o candidato com mais reputação.
  - -8 ou menos com o Faminto aberto: Posse.

## 5. Estados do mundo e escolhas

Tudo o que uma quest muda vira estado salvo no mundo do dono, com ID estável. Toda escolha central aparece em três camadas: na cena, na cidade e na Gazeta.

### Tipos de estado

| Tipo | Formato | Exemplo | Quem muda |
| --- | --- | --- | --- |
| Escolha | texto de uma lista fechada | `greve_livro_caixa` = `jornal` | Só uma cena de escolha |
| Marco | sim ou não | `redencao_livre` | Etapa de quest |
| Contador | inteiro | `rep_casa_studart`, `balanca_studart` | Quests, contratos, eventos |
| Estado de quest | não vista, oferecida, ativa, concluída, falhada | `fortaleza_greve_porto` = concluída | O gerente de quests |
| Pista | sim ou não, com data do jogo | `pista_fortaleza_pagina_arrancada` | Exploração, diálogo, Vista |
| Derivado | calculado, nunca salvo | "Fortaleza sob a Presença do Cobrador" | Lido dos outros estados |

### Regras de nomenclatura de IDs

Regras do brief da etapa:

- snake_case, sem acento, sem cedilha, sem maiúscula.
- Códigos de região: `fortaleza`, `sertao_central`, `litoral_leste`, `baturite`, `cariri`, `inhamuns`, `norte`.
- Quest: `<regiao>_<arco>`, como `fortaleza_greve_porto`.
- Escolha: `<arco>_<tema>`, como `greve_livro_caixa`, que fica como está.
- ID que já existe não muda. Se o código da demo usar outro ID para a greve, vale o do código.

Extensões propostas (o documento de facções pode ajustar os nomes das facções):

| O quê | Padrão | Exemplo |
| --- | --- | --- |
| Parte de uma cadeia | `<regiao>_<arco>_<parte>` | `fortaleza_prologo_escola` (documento de protagonista e origens) |
| Etapa de quest | `<verbo>_<objeto>`, única dentro da quest | `defender_bloqueio`, `ler_livro_caixa` |
| Valor de escolha | uma ou duas palavras | `jornal`, `henriqueta`, `tribunal` |
| Estados de Faminto | `<faminto>_<tema>` | `cobrador_ancora`, `moca_do_veu_culpado` |
| Reputação | `rep_<faccao>` | `rep_casa_studart`, `rep_libertadoras`, `rep_santo_oficio` |
| Balança | `balanca_<casa>` | `balanca_queiroz` |
| Pista do fio | `pista_<regiao>_<tema>` | `pista_fortaleza_pagina_arrancada` |
| Página da Crônica | `cronica_<regiao>_<nn>` | `cronica_cariri_03` |
| Botija | `botija_<regiao>_<lugar>` | `botija_inhamuns_curral_velho` |
| Herança | `heranca_<casa>_<objeto>` | `heranca_studart_sinete` |
| Contrato | `contrato_<faccao>_<modelo>` | `contrato_real_companhia_escolta_trem` |
| Pedido da Feira | `pedido_<oficio>_<modelo>` | `pedido_rendeira_toalha_de_altar` |
| Evento | `evento_<tema>` ou `evento_<regiao>_<tema>` | `evento_inverno`, `evento_litoral_leste_jangadas_de_sao_pedro` |
| Jornada de classe | `<regiao>_jornada_<classe>` | `inhamuns_jornada_aboiador` |
| Escolha de formatura | `formatura_<classe>_<tema>` | `formatura_mago_medida` |
| Quest de ofício | `<regiao>_oficio_<oficio>_grau<n>` | `fortaleza_oficio_armeiro_grau2` |
| Entrada de ofício (grau 1, mestre andarilho, sem região) | `oficio_<oficio>_entrada` | `oficio_vaqueiro_entrada` |
| Escolha de Obra de Casa | `obra_<oficio>_<casa>` | `obra_ferreiro_barroso` = `virtude` |
| Escolha da Lendária | `lendario_<oficio>` | `lendario_pescador` |
| Assunto pendente | `<regiao>_pendente_<tema>` | `baturite_pendente_sangue_de_fora` (documento de protagonista e origens) |
| Fio de fundo | `<regiao>_chuva_presa_<tema>` | `norte_chuva_presa_eclipse` |

Nomes curtos propostos: Famintos `cobrador`, `bocarra`, `moca_do_veu`, `olho_grande`, `coroado`, `cao`, `sono_de_chumbo`; Casas `studart`, `queiroz`, `caminha`, `barroso`, `alencar`, `feitosa`, `frota`; facções `casa_<casa>`, `monte`, `real_companhia`, `gabinete`, `santo_oficio`, `brigada_oculto`, `liga_operaria`, `libertadoras`, `presidencia`, `irmandades`, `bandos`, `jangadeiros`, `retirantes`.

### Como uma escolha se propaga

Quando uma escolha é salva, ela anda por seis camadas, nesta ordem:

1. **Cena.** A reação imediata: quem fala, quem sai, o que o jogador leva.
2. **Reputação e Balança.** Os contadores mudam na hora.
3. **Cidade.** Na próxima vez que a região carrega: placas, NPCs de ambiente, lojas abertas ou fechadas, guardas na rua, Lume aceso ou apagado.
4. **Preços.** Cada região lê a reputação com a Casa e a Presença do Faminto e aplica um multiplicador, com teto de 80% a 130% do preço base.
5. **NPCs.** Cada NPC importante lê os estados: onde está, o que diz, se oferece quest, se lembra da postura do jogador.
6. **Gazeta do Lume.** Na próxima edição, a manchete conta o fato do jeito que convém às forças da região. Dias depois, a notícia chega às outras regiões (o eco).

**Edições da Gazeta (proposta).** A Gazeta sai em edições. Uma edição nova sai quando o jogador dorme numa pousada ou passa um dia de jogo, e traz as manchetes das escolhas feitas desde a anterior. Cada valor de escolha tem a sua manchete escrita na ficha.

**Regras das escolhas (proposta):**

1. Toda escolha central tem consequência visível nas três camadas principais: cena, cidade e Gazeta. E pelo menos um eco noutra região.
2. Nenhuma escolha tem resposta certa, e o jogo não mede bem e mal.
3. A escolha é definitiva naquele mundo. Para ver o outro lado, só com outro personagem.
4. Quem sofre decide junto: na escolha central, o NPC afetado diz o que quer antes do jogador escolher.

### Exemplo: `greve_livro_caixa`

Canon da demo: com `jornal`, a Sociedade Libertadora publica o livro-caixa; com `henriqueta`, Dona Henriqueta desmonta a Casa por dentro. As duas saídas terminam na página arrancada. Tudo abaixo é proposta de consequência.

| Camada | `jornal` | `henriqueta` |
| --- | --- | --- |
| Cena | O livro sai do trapiche para a gráfica abolicionista ainda de madrugada | Dona Henriqueta recebe o livro em segredo e pede tempo |
| Reputação | Libertadoras sobem muito; Liga Operária sobe; Casa Studart cai muito | Libertadoras sobem pouco (há quem desconfie de "confiar numa Studart"); Casa Studart não muda, porque o Comendador não sabe. A confiança de Dona Henriqueta aparece na Balança |
| Balança Studart | +2 | +3 |
| Faminto | `cobrador_culpado` = `exposto`: metade do caminho para fechar de vez | `cobrador_culpado` = `conhecido`; o ato 3 ganha a rota "depor", com Henriqueta |
| Cidade | Capangas Studart nas ruas do porto; a gráfica abolicionista vira alvo, o que dá mais um motivo ao passo 1 da Terra da Luz (ele abre com qualquer valor) | Nada muda à vista. Aos poucos, a Santa Casa recebe mais Lume e um relógio de ponto amanhece quebrado |
| Preços | Lojas e pedágios da Casa Studart a 125% para o Desperto (Malvisto, facções §4) | Sem mudança |
| NPCs | Operários comentam o livro nas esquinas; o Comendador manda uma carta educada e ameaçadora | Henriqueta manda chamar o Desperto para um primeiro serviço discreto |
| Gazeta do Lume | "Livro atribuído à Casa Studart corre a cidade. Comendador fala em falsificação." | "Brigue Fortuna desiste da viagem por avaria. Casa Studart não comenta." |
| Eco | Em Aracati, os jangadeiros de Canoa Quebrada leem a notícia, e a parte de Aracati do passo 4 (`litoral_leste_greve_jaguaribe`) começa com mais gente | Em Quixadá, no banquete, o Cel. Bento Queiroz pergunta alto por que o brigue não saiu |

## 6. Níveis e escalonamento

O prólogo leva do nível 1 ao 5 em Fortaleza; depois, as 7 regiões abrem e todas escalonam do 5 ao 50. A linha vem no 10 e a especialização final no 30 (estrutura de classes decidida; o nível máximo 50 ainda é suposição).

**Regras (proposta):**

1. **Escalonamento.** Inimigos e recompensas acompanham o nível do jogador entre o piso 5 e o teto 50, em qualquer região. Chefes de arco ficam 1 ou 2 níveis acima do jogador.
2. **Faixa sugerida.** Cada região tem uma faixa sugerida só para ritmo de história e para o diário sugerir aonde ir. Ela não trava nada.
3. **Gating leve.** O que trava é história, não número: estados, reputação e ordem de cadeia. As únicas travas de nível são as jornadas de classe (10 e 30), o grau de ofício (que usa o nível do ofício) e o conteúdo de fim de jogo no 50.
4. **Nível de entrada.** Cada ficha diz o nível mínimo em que a quest é oferecida, em geral 5. Antes disso, o NPC fala do problema, mas não entrega a quest.
5. **XP por vários caminhos.** Nenhum tipo é obrigatório para chegar ao 50. Peso inicial para balancear depois (suposição): arcos e históricas, 40%; Terra da Luz e Assunto pendente, 10%; contratos, Pedidos e eventos, 25%; exploração, caça e masmorras, 25%.

| Região | Faixa sugerida | Por quê |
| --- | --- | --- |
| Fortaleza | 5 a 20 | Hub, escolas, primeira saída depois do prólogo; jornadas de linha que nascem na capital |
| Sertão Central | 8 a 30 | Primeiro sertão: gigantes, Lume e a Terra da Luz 3 |
| Litoral Leste | 8 a 30 | Continua a greve do porto |
| Serra de Baturité | 15 a 40 | A intriga dos cinco herdeiros pede contexto |
| Cariri | 20 a 45 | Fé, fósseis e o maior obstáculo da Terra da Luz |
| Inhamuns | 20 a 45 | Vendeta, tribunal e especializações do 30 |
| Norte | 25 a 50 | Eclipse e templo de Sennar, o clímax natural do fio de fundo |

Como tudo escalona até o 50, o triângulo inicial do roadmap (Fortaleza, Sertão Central e Litoral Leste) continua sendo um jogo completo do 1 ao 50.

### A linha no 10 e o final no 30

1. No nível 10 chega uma carta da escola da classe base. Ela aponta as duas linhas e a região de cada uma.
2. A jornada abre no 10 e escalona. Não há trava dura: o jogador pode passar do 10 sem escolher, mas as habilidades da linha só chegam com a jornada.
3. No 30, o mesmo vale para as duas especializações finais da linha.
4. Cenas e escolhas da jornada são solo; os combates podem ser em coop (seção 7).

**Fim de jogo, no 50 (proposta curta; detalhe na Fase 4).** Retornos dos Famintos fechados só por um tempo, chefes de Casa, masmorras em dificuldade alta, ofício grau 5 e o desfecho do fio de fundo.

## 7. Coop: só o dono muda o mundo

Só o dono do mundo avança quests e faz escolhas; quem visita luta, ganha XP e leva o próprio drop (decisão registrada em decisoes.md; o detalhe de rede.md é proposta). A tabela diz o que isso significa em cada tipo de quest:

| Tipo | No coop | O que o visitante ganha |
| --- | --- | --- |
| Prólogo e Assunto pendente | Sempre solo | Nada: não dá para visitar |
| Arcos, históricas, Terra da Luz, jornadas, Heranças, fio de fundo | Cenas, diálogos e escolhas só com o dono, sozinho. Etapas de combate marcadas `coop_permitido` (masmorra, defesa, chefe, Corpo de Faminto) abrem para visitantes (proposta) | XP e drop próprio das lutas. Nenhum avanço de quest, estado, pista, página da Crônica ou Herança |
| Contratos de facção | O dono avança; mortes e coletas do grupo contam para ele | Réis dos inimigos. Proposta: o visitante leva XP, drop próprio, folhetos e materiais. Os contratos de caça dele contam no mundo dele. E ele leva metade da reputação dos contratos feitos em grupo, na mesma facção do mundo dele, com teto diário |
| Pedidos da Feira | Só o dono entrega | Os materiais que ele mesmo coletar |
| Botijas | A luta com a alma guardiã abre no coop; só o dono abre o pote e lê a página | XP e drop da luta |
| Eventos do mundo | Abertos | XP, drop, réis e progresso do cosmético de temporada |
| Masmorras e caça fora de quest | Abertas | XP e drop próprio |

**Regras (proposta):**

1. Toda etapa tem uma marca: `solo` ou `coop_permitido`. Na dúvida, `solo`.
2. Quando o dono entra numa cena de escolha com visitantes no mundo, a cena espera. Os visitantes veem um aviso e podem seguir lutando por perto ou sair.
3. Todo jogador é Desperto, então todo visitante vê e fere o Corpo de um Faminto. Só o dono quebra a âncora e decide o destino do culpado.
4. Inimigos escalonam pelo nível do dono, com ajuste pelo número de jogadores. Visitante com nível muito diferente recebe um ajuste só durante a luta, para não morrer num golpe nem passar por cima de tudo.
5. O que mais o visitante leva para casa (conquistas, coleção) segue em aberto em [pendencias.md](../pendencias.md).
6. "Mandar chamar" é o nome proposto para o convite de coop (documento de protagonista e origens).

## 8. O fio de fundo: pistas na Crônica

As pistas de A Chuva Presa ficam registradas na Crônica dos Antigos. A decisão é que o fio é opcional e nunca obrigatório para evoluir. Proposta: ele também não bloqueia ofício, arco nem Terra da Luz. O documento de cronologia e cosmologia propõe as pistas de cada região; aqui fica como elas se registram.

**Como se registra (proposta):**

1. A Crônica dos Antigos é o livro do menu com as páginas colecionáveis. Ela ganha uma parte só para as pistas.
2. Essa parte começa sem título, como "Folhas soltas". Com 3 pistas, ela ganha o título "A Chuva Presa", escrito à mão. É o momento em que o jogador percebe que existe um fio.
3. Cada pista é uma ficha curta: o que foi achado, onde, de que fonte (Santo Ofício, Gabinete, carcarás, Caipora, rezadeira, página da Crônica), uma frase de texto do mundo e a data do jogo.
4. Pistas que se ligam aparecem num varal, presas por barbante: é o quadro de detetive do noir em versão sertaneja. O jogo liga duas pistas sozinho quando o jogador tem as duas.
5. Nenhuma pista diz tudo, e nenhum NPC sabe a verdade inteira.

**Por que nunca bloqueia (regras):**

1. **Nenhum pré-requisito.** Nenhuma quest fora do fio pede um estado `pista_*`. A revisão de cada ficha confere isso.
2. **Achada de passagem.** A pista fica onde o jogador já vai por outros motivos. Entendê-la é opcional.
3. **Duas fontes.** Toda revelação importante tem pelo menos duas pistas em lugares diferentes. Se uma escolha fecha uma fonte (a Caipora virou inimiga, o arquivo pegou fogo), a outra continua.
4. **Sem pressa.** Nenhuma pista some com o tempo nem com um evento sazonal perdido.
5. **Abertura por parte, nunca por todas.** As quests do fio abrem com uma parte das pistas (proposta: metade das que existirem no Ceará completo) e nunca exigem todas.
6. **Recompensa de lore.** O fio dá páginas, títulos, cosméticos de mundo e, no desfecho, mudanças no mundo. Não dá XP que faça falta a quem não seguiu.
7. **Mão única.** O fio pode ler os estados dos arcos (que Famintos foram fechados, que Casas caíram). Nenhum arco lê os estados do fio.

## Camada secreta: A Chuva Presa

Os Ferros, os quinhões e a Partilha ficam fora das quests regionais, que só mostram a pista do lugar (aprovado como fio de fundo em 2026-12-01; detalhes em proposta). Ninguém no mundo sabe tudo.

- **Os Ferros são selos dos quinhões de Oran.** Por isso ficam fora do padrão de Herança (seção 4) e só entram em quests do fio, na Fase 4.
- **Cada Faminto é a fome de um quinhão.** O arco da Casa pode ter uma etapa opcional em que a Vista mostra o Ferro da Casa "suando água". Ela gera uma pista e não muda nada no arco.
- **O eclipse em Sobral** é o clímax do fio: `norte_chuva_presa_eclipse`, a quest que abre com metade das pistas.
- **Os desfechos** (devolver, manter ou tomar os quinhões) ficam num estado só, `chuva_presa_desfecho`, lido pelas regiões na Fase 4. Devolver enfraquece os dons de sangue das Casas, mas as outras fontes de poder continuam; então nenhuma quest regional pode depender só do dom de sangue para funcionar.
- **A Partilha (no sentido do fio), os quinhões e o nome de Oran no Sem-Nome** nunca aparecem por inteiro em quest regional, nem em fala de NPC.

## 9. Ficha N2 e níveis de acabamento

Todo conteúdo passa por quatro níveis, e só chega ao N4 o que vai ser implementado (roadmap). Uma quest só sobe de nível quando o anterior foi aprovado.

| Nível | Nome | O que tem | Tamanho | Para quem | Quando |
| --- | --- | --- | --- | --- | --- |
| N1 | Premissa | Quem, onde, o conflito, o Faminto e o culpado, a escolha | Um parágrafo de 3 a 6 frases | Planejamento, atlas | Toda quest na primeira passada |
| N2 | Ficha | O modelo abaixo, completo | 1 a 2 páginas | Revisão de canon e aprovação do Ulisses | Toda quest de uma região antes do marco dela |
| N3 | Roteiro | Etapas com lugar e objetivo de jogo; falas-chave (as que carregam escolha, revelação ou frase marcante); todos os estados e efeitos; manchetes da Gazeta | 3 a 8 páginas | Design de níveis, programação, arte | Arcos principais e recortes de demo |
| N4 | Diálogo final | Todas as falas no formato do jogo (hoje, `data/dialogos.json`), com variações por origem, classe, postura e estado; revisadas com `dialogue`, `sensitivity-check` e leitura sensível quando o tema pedir | Completo | Implementação | Só o que vai ser implementado |

### Modelo de ficha N2

Baseado na ficha da skill `einhenjar-questline`, com os campos de mundo vivo desta arquitetura.

```markdown
### <Título no jogo>

- **ID:** `<regiao>_<arco>`   **Tipo:** <um dos 12>   **Acabamento:** N2   **Status:** proposta
- **Inspiração real:** <evento, anos> (só referência; histórica e Terra da Luz)
- **Região / lugar:** <código e lugar>   **Casa:** <Casa, pecado e virtude>
- **Faminto:** <qual, em que ato, como se manifesta aqui>
- **Porta e âncora:** <ato do pecado + consentimento> / <objeto>
- **Culpado humano:** <quem cedeu e por quê>
- **Quem é afetado:** <grupo, 1 ou 2 NPCs nomeados, o que eles querem e o que decidem>
- **Gancho:** <Gazeta, carta, NPC, evento, Vista, objeto>
- **Pré-requisitos:** <estados e quests; "nenhum" é o melhor>
- **Nível de entrada / faixa sugerida / classe em foco:** <...>
- **Coop:** <etapas coop_permitido>

**Etapas** (4 a 7; investigação noir no começo, confronto no fim)
1. <objetivo> | <lugar> | <investigação, diálogo, combate, exploração, escolta, ofício, Vista> | <solo ou coop_permitido>
2. ...

**Escolha central:** `<arco>_<tema>` = `<valor_a>` x `<valor_b>` (x `<valor_c>`)
**Consequências por valor:** cena; reputação; Balança; cidade e preços; NPCs; manchete da Gazeta; eco noutra região; quests que abrem ou fecham.
**Recompensas:** XP, réis, item, título, cosmético de mundo (nunca poder pago).
**Pista do fio de fundo:** <ID e onde, se houver>
**Ambiente conta a história:** 3 detalhes de cenário.
**Cuidados:** <tema sensível, revisão necessária>
**Perguntas abertas:** <...>
```

### Exemplo: a greve do porto em N2

- **ID:** `fortaleza_greve_porto` (se o código da demo usar outro, vale o do código). **Tipo:** Terra da Luz, passos 2 e 4 (parte de Fortaleza), dentro do prólogo. **Acabamento:** N4 na demo. **Status:** canon da demo; consequências em proposta.
- **Inspiração real:** a greve dos jangadeiros de Fortaleza e o fim do embarque de escravizados no porto (1881; só referência).
- **Região / lugar:** `fortaleza`, porto, à noite. **Casa:** Studart, Avareza e Caridade.
- **Faminto:** O Cobrador, em Corpo, no armazém Studart da rua da Praia.
- **Porta e âncora:** lucrar com o tráfico e assinar o livro ao lado da "outra assinatura" / o livro-caixa.
- **Culpado humano:** o Comendador Aurélio Studart, que financia o brigue Fortuna.
- **Quem é afetado:** as 40 pessoas que o brigue levaria, com uma porta-voz nomeada no pacote de Fortaleza (proposta); os jangadeiros de Tia Simoa e Francisco, o Dragão do Mar, que se recusam a levá-las; Joana Quitéria, que fugiu de uma senzala do Cariri e ajuda outros a sair.
- **Gancho:** Joana Quitéria manda chamar o Desperto na escola da classe.
- **Pré-requisitos:** `fortaleza_prologo_chamado` (documento de protagonista e origens).
- **Nível de entrada / faixa / classe:** 3 / 3 a 5 / Atirador na demo, qualquer classe no jogo completo.
- **Coop:** nenhuma etapa; é prólogo.

**Etapas**
1. Falar com Tia Simoa | cais | diálogo | solo
2. Defender o bloqueio contra três levas de capangas vindas da rua do Comércio | cais | combate | solo
3. Entrar no armazém e achar o livro-caixa | armazém Studart | exploração e investigação | solo
4. Enfrentar O Cobrador | armazém Studart | chefe | solo
   - **4b** (acréscimo do jogo completo; a demo fica como está). Ouvir no trapiche a porta-voz das 40 pessoas e Joana Quitéria: o que elas querem que se faça com o livro | trapiche | diálogo | solo
5. Decidir o destino do livro | trapiche, onde Francisco espera | escolha | solo

**Escolha central:** `greve_livro_caixa` = `jornal` x `henriqueta`.
**Consequências por valor:** seção 5.
**Recompensas:** XP até o nível 5, réis, lasca de Lume e pólvora fina (itens da demo) e a página arrancada.
**Pista do fio de fundo:** `pista_fortaleza_pagina_arrancada`.
**Ambiente conta a história:** a placa do armazém com a chave da Casa; a lousa de preços da rua do Comércio que sobe enquanto se olha; uma vela acesa na proa de uma jangada.
**Cuidados:** escravidão. As 40 pessoas que o brigue levaria têm voz e decisão: na demo, Joana Quitéria fala por elas; no jogo completo, a porta-voz das 40 fala antes da escolha. Tia Simoa e Francisco só como heróis, sem falas que contrariem a história deles. Leitura sensível antes de qualquer mudança no diálogo.

## 10. Campos mínimos de dados para o Godot

Cada quest guarda estes campos para a implementação futura; é especificação de design, não código. A especificação segue a skill `godot-quest-system` e os ganchos que a demo já tem ([rede.md](../rede.md)): `autoload/world_state.gd`, com o estado do mundo serializável, e `autoload/session.gd`, com `is_world_authority` e `can_change_world`.

### Quest

| Campo | Tipo | Obrigatório | Exemplo |
| --- | --- | --- | --- |
| `id` | ID estável, nunca muda | Sim | `fortaleza_greve_porto` |
| `tipo` | um dos 12 | Sim | `terra_da_luz` |
| `regiao` | código de região | Sim | `fortaleza` |
| `cadeia` | ID da cadeia e ordem | Não | `terra_da_luz`, passos 2 e 4 |
| `titulo`, `resumo` | chaves de tradução | Sim | `quest.fortaleza_greve_porto.titulo` |
| `casa`, `faminto`, `ato_faminto` | listas fechadas | Não | `studart`, `cobrador`, `corpo` |
| `nivel_entrada` | inteiro | Sim | 3 |
| `faixa_sugerida` | dois inteiros | Não | 3 a 5 |
| `pre_requisitos` | lista de condições | Não | `fortaleza_prologo_chamado` concluída |
| `ofertas` | lista de ganchos | Sim | NPC Joana Quitéria; manchete da Gazeta |
| `etapas` | lista de etapas | Sim | ver abaixo |
| `escolhas` | lista de escolhas | Não | `greve_livro_caixa` |
| `recompensas` | lista | Sim | XP, réis, itens |
| `efeitos_ao_concluir` | lista de efeitos | Não | reputação, Balança, estados |
| `repetivel` | não, ou regra de rodízio | Sim | não |
| `coop_padrao` | `solo` ou `coop_permitido`, para etapas sem marca | Sim | `solo` |
| `tags` | lista | Não | `historica`, `heranca`, `fio_de_fundo` |
| `acabamento` | N1 a N4 | Sim | N4 |
| `status_canon` | proposta ou aprovada | Sim | proposta (o roteiro da demo é canon; ID, tipo e consequências ainda são proposta) |
| `versao` | inteiro | Sim | 1 |

### Etapa

| Campo | Tipo | Exemplo |
| --- | --- | --- |
| `id` | `<verbo>_<objeto>` | `defender_bloqueio` |
| `tipo_historia` | investigação, diálogo, combate, exploração, escolta, ofício, Vista | combate |
| `objetivo` | matar, coletar, falar, chegar, inspecionar, fabricar, entregar, escolher, sobreviver | sobreviver |
| `alvo`, `quantidade` | IDs e número | `capanga`, 3 levas |
| `local` | mapa e ponto | `porto.cais` |
| `oculta` | sim ou não | Só aparece no diário depois de acontecer |
| `opcional` | sim ou não | Pistas extras |
| `coop` | `solo` ou `coop_permitido` | `solo` |
| `vista` | sim ou não | A pista realça com a Vista |
| `prazo` | tempo ou nenhum | Escoltas e eventos |
| `ao_concluir` | lista de efeitos | `cobrador_ato` = `corpo` |
| `proxima` | ID, ou ramos por condição | Ramificação |

### Escolha

| Campo | Tipo | Exemplo |
| --- | --- | --- |
| `id` | `<arco>_<tema>` | `greve_livro_caixa` |
| `valores` | lista fechada | `jornal`, `henriqueta` |
| `opcoes` | chaves de tradução, uma por valor | o texto de cada opção |
| `efeitos` | por valor, lista de efeitos | reputação, Balança, estados, preços, NPCs |
| `manchete` | por valor, chave de tradução | a manchete da próxima edição |
| `eco` | por valor: região, atraso e efeito | o jangadeiro de Aracati que lê a notícia |
| `definitiva` | sim | não se desfaz naquele mundo |

**Efeito:** `tipo` (estado, reputação, Balança, preço, NPC, abrir quest, fechar quest, item, pista, Gazeta) + `alvo` + `valor`.
**Condição:** `estado` + `operador` (igual, diferente, maior, menor, existe) + `valor`. Pré-requisitos, ramos e falas usam o mesmo formato.

### Regras para a implementação

Da skill `godot-quest-system`, em linguagem de design:

1. A definição da quest é dado fixo; o progresso vive no estado do mundo do dono. O save guarda só IDs, estados e contadores, nunca a quest inteira.
2. Quem entrega a recompensa é a economia e o inventário, avisados pela quest. A quest nunca cria item sozinha.
3. Inimigos e objetos não sabem de quest. Eles avisam "morri" ou "fui pego", e o gerente de quests decide se isso conta.
4. O progresso anda por aviso, nunca por checagem a cada quadro.
5. A mesma quest nunca fica ativa duas vezes.
6. Toda mudança de estado pergunta antes se este jogador pode mudar este mundo (`Session.can_change_world()`).
7. As falas ficam em `data/dialogos.json`, com condições no mesmo formato desta seção.
8. Toda quest tem `versao`. Quando uma quest mudar depois de lançada, o save antigo é migrado, nunca quebrado.

## Perguntas para o Ulisses

1. **Escalonamento:** todas as regiões escalonam do 5 ao 50, com faixa sugerida só de ritmo e sem trava de nível fora das jornadas de classe. Serve?
2. **Coop:** o [rede.md](../rede.md) bloqueia as quests de história inteiras no coop. A proposta abre as etapas de combate (masmorra, defesa, chefe, Corpo de Faminto) para visitantes, com cenas e escolhas só do dono. Pode?
3. **Escolhas definitivas:** uma escolha central não se desfaz naquele mundo; para ver o outro lado, só com outro personagem. Serve, ou quer algum jeito de refazer?
4. **Heranças:** as rotas (roubo, favor da virtude, resgate de um Faminto, ofício grau 5, desafio, paga e achado) e a regra de Herança vinculada, que não se troca nem se vende no hub. Servem?
5. **Fio de fundo:** a parte "A Chuva Presa" da Crônica aparece com 3 pistas, e as quests do fio abrem com metade das pistas. Serve?
6. **Culpado humano:** matar o culpado nunca fecha a porta do Faminto; abre a da Ira. Vale como regra para todas as regiões?

## Elenco e termos novos

**Elenco novo:** nenhum. O documento só usa personagens da bíblia, da demo e do documento de protagonista e origens.

**Termos novos (todos proposta):**

| Termo | O que é |
| --- | --- |
| Arco da Casa e do Faminto | O arco-espinha de cada região, em 3 atos (Sinal, Presença, Corpo), que termina com a Balança |
| Fechado por um tempo / fechado de vez | Resultados do arco do Faminto: só o Corpo caiu, ou Corpo, âncora e culpado |
| Pesos da Balança | Quanto cada escolha move a Balança: 1, 2 ou 3 (tabela no documento de facções) |
| Edição da Gazeta | Cada número novo da Gazeta do Lume, com as manchetes das escolhas recentes |
| Eco | A consequência de uma escolha que aparece noutra região, dias depois |
| Folhas soltas | O nome da parte das pistas na Crônica antes de ganhar o título "A Chuva Presa" |
| Varal | O quadro de pistas ligadas por barbante dentro da Crônica |
| `solo` / `coop_permitido` | Marcas de cada etapa de quest para o coop |
| Herança vinculada | Herança presa ao personagem: não se troca, não se vende, não se penhora |
