# Ofícios: questlines e mestres (v0.1)

> **Cópia em Markdown** do [documento online](https://claude.ai/artifact/KWswMKJfqs32mmRsUGzM9d), criada em 2026-12-01.
> **Status:** proposta da Etapa 1 do [roadmap narrativo](../roadmap-narrativo.md). Nada aqui foi aprovado pelo Ulisses ainda; o que já é decisão está em [decisoes.md](../decisoes.md). As propostas que dependem de decisões em aberto estão marcadas.
> Ao mudar algo aqui ou no documento online, atualize o outro.

**Proposta:** cada ofício é uma história de 5 graus que atravessa o mapa. O artesão aprende numa vila, se forma em Fortaleza e ganha banca em Quixadá ou Sobral. Depois escolhe a quem serve numa Casa e termina diante de um Faminto ou de um Antigo. Sistema de base: [ofícios e economia](oficios-economia-v0.1.md), versão online atual (13 ofícios, cordéis, Afinador; sem patuá e sem Gravador de Runas). Canon: [bíblia v0.2](../lore/mundo-e-classes-v0.2.md).

## 1. Visão geral: os 5 graus como história

Cada grau é uma quest de mestre num lugar diferente, e cada lugar faz uma pergunta ao artesão. O que trava um grau é o nível do ofício (20, 40, 60 e 80) e a quest. Nunca o nível do personagem, a classe ou o fio de fundo.

| Grau | Níveis | Onde | O que a história pede | Marco no fim |
| --- | --- | --- | --- | --- |
| 1 Aprendiz | 1 a 20 | Qualquer vila, com o mestre andarilho | Aprender a mão: a primeira peça, feita para alguém de verdade | Ferramenta, 3 receitas, título de Ajudante |
| 2 Oficial | 21 a 40 | Fortaleza, sob a Casa Studart | Entrar no mercado: uma encomenda difícil e a Carta de Oficial no Cartório | Firma registrada (o nome que vai nos itens), Banca no hub, Encomendas |
| 3 Mestre de Banca | 41 a 60 | Quixadá ou Sobral (uma cidade por ofício) | O ofício e a terra: o pecado da região estraga o trabalho, e o artesão conserta | Banca própria, receitas regionais, refino até +7 |
| 4 Mestre de Casa | 61 a 80 | Cidade da Casa que o jogador honrou | A quem você serve: a Obra de Casa, com receita de pecado ou de virtude | Título de Mestre da Casa, receitas da Casa, Balança |
| 5 Lendário | 81 a 100 | Região do Faminto ou do Antigo do ofício | A obra que o mundo lembra: uma peça feita diante de um Faminto ou de um Antigo | Obra-prima, receitas de assinatura, Obras de Herança |

### Mapa dos ofícios

| Ofício | Corporação | Grau 3 | Grau 4: Casa de referência | Grau 5: quem e onde | Afinidade |
| --- | --- | --- | --- | --- | --- |
| Vaqueiro | Confraria do Aboio | Sobral | Queiroz (Quixadá) | Corvane, Inhamuns | Arqueiro caçador |
| Catador do Sertão | Banca dos Raizeiros | Quixadá | Feitosa (Tauá) | Kaatri, Baturité | nenhuma |
| Mineiro das Serras | Turma da Lamparina | Quixadá | Frota (Sobral) | Oran, Cariri | nenhuma |
| Pescador e Jangadeiro | Irmandade de São Pedro dos Pescadores | Sobral (Camocim) | Caminha (Aracati) | Ysmera, Litoral Leste | nenhuma |
| Ferreiro de Forja | Confraria de Santo Elói | Quixadá | Barroso (Baturité) | Brannok, Sertão Central | Espadachim |
| Armeiro | Confraria da Pederneira | Quixadá | Feitosa (Tauá) | O Cão, Inhamuns | Atirador |
| Seleiro e Curtidor | Irmandade de São Bartolomeu dos Curtidores | Sobral | Alencar (Crato) | Sennar, Norte | nenhuma |
| Joalheiro e Ourives | Casa do Toque | Sobral | Caminha (Aracati) | O Coroado, Cariri | nenhuma |
| Rendeira e Tecelã | Roda das Rendeiras | Sobral | Barroso (Baturité) | A Moça do Véu, Litoral Leste | nenhuma |
| Rezadeira e Boticária | Irmandade do Ramo Verde | Quixadá | Frota (Sobral) | O Olho-Grande, Baturité | Acólito |
| Cozinheiro de Feira | Confraria do Tacho | Sobral | Queiroz (Quixadá) | A Bocarra, Sertão Central | nenhuma |
| Cordelista | Os Poetas de Bancada | Quixadá | Alencar (Crato) | O Cobrador, Fortaleza | Arqueiro músico |
| Afinador de Lume | Grêmio do Diapasão | Quixadá | Studart (Fortaleza) | O Sono-de-Chumbo, Norte | Mago |

Os 7 Famintos e 6 Antigos (todos menos o Sem-Nome) aparecem uma vez cada no grau 5. Cada região recebe dois graus 5, menos Fortaleza, que já tem todos os graus 2.

### Regras de cada grau

1. **Grau 1, mestre andarilho.** Cada ofício tem um mestre que roda as feiras e aparece na primeira vila onde o jogador procura o ofício. No prólogo, ele está na feira do Mercado Central.
2. **Grau 2, Carta de Oficial.** Toda quest de grau 2 termina no Cartório do Mercado, com a firma registrada. O selo da Casa Studart se paga em réis ou com um serviço à Santa Casa de Dona Henriqueta. Só a primeira Carta move `balanca_studart` (+1 Caridade, se for o serviço).
3. **Grau 3, banca.** O pecado da cidade estraga o trabalho: Gula em Quixadá (pedreiras, açudes cercados), Preguiça em Sobral (curtumes, minas e teares parados).
4. **Grau 4, Obra de Casa.** Honrar uma Casa é ter reputação alta com ela (o nível fica com o documento de facções). O coronel oferece a receita de pecado com De confiança. A virtude oferece a de virtude com a Balança da Casa em +1 ou mais (facções §4). Se as duas estão abertas, o jogador escolhe. A escolha fecha a outra receita daquela Casa naquele ofício. Só a primeira Obra de cada Casa move a Balança (+1 com a receita de virtude, -1 com a de pecado). Depois, as Obras das outras Casas viram quests opcionais, sem título novo.
5. **Grau 5, Lendária.** Com um Faminto, o jogador enfrenta o Corpo numa forma local, que só recua por um tempo. Há sempre um culpado humano local, e a âncora fica intacta (é do arco regional). Com um Antigo, o encontro é com um resto (eco, voz, ave, coral, sol parado) e pode deixar uma pista opcional do fio.
6. **Coop.** Só o dono do mundo avança a quest e escolhe. Visitantes entram nas etapas de combate, com drop próprio; a feitura da obra é solo.
7. **Dinheiro real.** Nada de ofício está na loja: nem grau, nem receita, nem chance, nem obra. Cosméticos craftáveis se vendem por réis no Mercado.
8. **IDs.** Entrada: `oficio_<oficio>_entrada`. Graus 2 a 5: `<regiao>_oficio_<oficio>_grau<n>` (ex.: `norte_oficio_vaqueiro_grau3`); no grau 4, a região da Casa honrada. Escolhas: `obra_<oficio>_<casa>` = `pecado` ou `virtude`; `lendario_<oficio>`. Nomes curtos: `vaqueiro`, `catador`, `mineiro`, `pescador`, `ferreiro`, `armeiro`, `seleiro`, `joalheiro`, `rendeira`, `rezadeira`, `cozinheiro`, `cordelista`, `afinador`.

A Lendária termina com a obra-prima, vinculada ao personagem e com o nome do artesão. Ela libera as receitas de assinatura, peças com o nome do artesão. Em geral saem Épicas (trocáveis); raramente, Lendárias (vinculadas a quem as recebe pelo Cartório).

## 2. Os 13 ofícios

### Receitas de pecado e de virtude por Casa

O pecado dá muito e cobra caro; a virtude dá menos e reparte. Esse é o molde de toda Obra de Casa, em qualquer ofício. Os números são para balancear depois.

| Casa | Receita de pecado | Receita de virtude | Quem oferece (pecado / virtude) |
| --- | --- | --- | --- |
| Studart | Avareza: rende mais por réis gastos e cobra juros (réis perdidos a cada queda) | Caridade: parte do efeito vai para um aliado ou para quem tem menos | O Comendador, por um agente / Dona Henriqueta |
| Queiroz | Gula: bônus forte e curto, depois fome (menos vida até comer de novo) | Temperança: bônus moderado, longo, que vale para o grupo | Cel. Bento Queiroz / Clarisse Queiroz |
| Caminha | Luxúria: atrai e encanta, mas prende quem usa | Fortaleza: resiste a medo, empurrão e controle; mais forte protegendo alguém | Cel. Benício Caminha / os jangadeiros de Canoa Quebrada |
| Barroso | Inveja: copia ou toma o bônus do outro e enfraquece quem está perto | Prudência: absorve o primeiro golpe, revela veneno e armadilha | O herdeiro à frente da disputa / Madre Inês |
| Alencar | Soberba: bônus alto enquanto você está no topo (vida cheia, montado, sozinho); some no primeiro tombo | Fé: cresce ao curar, proteger ou ser curado | Cel. Severino de Alencar / os romeiros e o beato |
| Feitosa | Ira: dano que cresce a cada abate e não deixa parar | Justiça: marca quem feriu um aliado e cobra dele | Cel. Jerônimo Feitosa / Joaquim Feitosa |
| Frota | Preguiça: efeito forte que exige ficar parado ou faz dormir | Esperança: cresce com o tempo de luta e levanta quem caiu | Cel. Honório Frota / Lívia Frota |

Cada ofício abaixo traz a entrada (N2 curta), os mestres com a quest de cada grau (N1), a escolha do grau 4 e a assinatura. Nas outras seis Casas, a Obra usa o mesmo molde, com o mestre local do pacote da região (Fase 3).

### Vaqueiro

Couro, carne, chifre e doma. Abastece o Seleiro e o Cozinheiro.

**Entrada (N2): "O Garrote Fujão"** (`oficio_vaqueiro_entrada`). Gancho: um garrote foge na feira, e Teotônio aposta que o jogador não o traz sem ferir. Etapas: (1) seguir o rastro; (2) acalmar o bicho com aboio (minijogo de ritmo) ou laço; (3) devolver o garrote. Escolha pequena: o couro tem duas marcas de ferro; entregar à retirante que se diz dona ou ao fiscal que o cobra como imposto. Ambiente: uma das marcas é de uma fazenda que não existe mais.

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Teotônio Viana (andarilho) | Vaqueiro velho que anda com tropas de mascate; aboia até para galinha | A entrada |
| 2 | Honorata Barreto (Fortaleza, trapiche) | Classificadora de couro de exportação; sabe o couro bom pelo cheiro | **O Couro do Navio:** o exportador da Casa Studart quer couro ruim classificado como bom. Separar os lotes e decidir se assina a guia falsa |
| 3 | Inocêncio Santos (Sobral) | Vaqueiro-chefe que nunca corre e nunca perde um boi | **A Boiada Esquecida:** o gado das fazendas Frota foi largado na serra, e bichos da Ibiapaba descem atrás dele. Juntar tudo antes do inverno |
| 4 | Marcolino Rego (Quixadá) | Vaqueiro-chefe dos Queiroz; deve tudo ao coronel e sabe disso | **A Vaquejada do Açude:** o gado da Casa bebe no açude cercado enquanto as cabras dos retirantes morrem do lado de fora |
| 5 | Porfírio Bezerra (Inhamuns) | Alma de um vaqueiro morto na grande seca, que ainda toca a boiada à noite | **A Última Boiada:** aboiar uma manada de almas até a porteira dos mortos, com a Comadre Fulozinha embaralhando a trilha. Na porteira, Corvane, carcará do tamanho de uma casa, pesa o vaqueiro e a boiada. Pista opcional do fio |

**Grau 4 (Queiroz).** Pecado (Gula): marcar com o ferro da fazenda as reses perdidas dos retirantes. Receita **Doma de Engorda**: montaria e companheiro ficam mais fortes a cada abate, mas exigem comida a cada 10 minutos. Virtude (Temperança): abrir a cerca à noite com Clarisse Queiroz. Receita **Aboio de Partilha**: o companheiro protege o aliado mais ferido.

**Assinatura:** **Couro de Passagem** (material lendário assinado, para o Seleiro) e **Chocalho de (artesão)**. Bichos domados pelo artesão não fogem. Uma vez por luta, um carcará marca o inimigo mais perigoso.

### Catador do Sertão

Ervas, caroá, mandacaru, cera de carnaúba e algodão. Abastece a Rezadeira, a Rendeira e o Cozinheiro.

**Entrada (N2): "A Palha da Carnaúba"** (`oficio_catador_entrada`). Gancho: Delfina paga em rapadura quem ajudar no carnaubal. Etapas: (1) cortar as folhas sem matar a palmeira; (2) bater a palha seca para tirar o pó de cera; (3) levar a cera à vila. Escolha pequena: vender à Real Companhia, que paga o dobro para lacrar caixas de Lume, ou ao sacristão, para as velas da festa. Ambiente: a vela de carnaúba acesa no altar do santo, ao lado do pote d'água para Oran.

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Delfina Lima (andarilha) | Raizeira que cheira a folha antes de cumprimentar | A entrada |
| 2 | Hermínia Coutinho (Fortaleza, Mercado Central) | Fornecedora de ervas da Santa Casa; conta em mãos-cheias, nunca em réis | **Remédio de Pobre:** as boticas licenciadas pela Casa Studart compram erva barata e vendem remédio caro. Abastecer a Santa Casa ou a botica que paga mais |
| 3 | Sabino Dutra (Quixadá) | Catador de caroá que conhece a caatinga pelo som do espinho | **A Folha Cinzenta:** o pó das pedreiras de Lume adoece a caatinga. Achar a erva que só nasce onde o pó cai e descobrir por quê |
| 4 | Escolástica Leal (Tauá) | Raizeira da fazenda Feitosa; já fechou ferida das duas famílias | **A Erva da Nascente:** o gado dos Monte morre envenenado perto da nascente, e cada família acusa a outra |
| 5 | Laurinda Mourão (Baturité, mata da Caipora) | Raizeira de cem anos que conversa com a Caipora e cobra em silêncio | **O Mandacaru do Dia Errado:** um mandacaru floresce fora de hora no fundo da mata. A Caipora testa o catador: só passa quem pega o que é dado. No centro, Kaatri fala pelos espinhos e oferece uma semente. Pista opcional do fio |

**Grau 4 (Feitosa).** Pecado (Ira): entregar ao coronel erva-de-rato para o poço dos Monte. Receita **Pó de Rixa**: veneno que cresce cada vez que o alvo te atinge. Virtude (Justiça): achar a folha que prova o envenenamento e levar a prova a Joaquim Feitosa. Receita **Folha de Prova**: antídoto que marca o envenenador e aumenta o dano contra ele.

**Assinatura:** **Semente de Kaatri** (material lendário assinado, para Rezadeira e Cozinheiro) e **Embornal de (artesão)**. No inverno, ervas raras rendem em dobro. A Caipora não ataca quem o carrega, a menos que ele cace demais.

### Mineiro das Serras

Ferro, cobre, salitre, pedras preciosas e lascas de Lume. Abastece Ferreiro, Armeiro, Joalheiro e Afinador.

**Entrada (N2): "A Lasca no Rio"** (`oficio_mineiro_entrada`). Gancho: um menino acha uma lasca de Lume no rio seco, longe de qualquer pedreira. Etapas: (1) tirar ferro de um barranco sem desmoronar; (2) testar a lasca: Lume bom canta baixinho quando se bate; (3) decidir o destino dela. Escolha pequena: entregar à Real Companhia, dona por lei de todo Lume, ou deixar com a família do menino, que vende no contrabando. Ambiente: na árvore, o aviso "Todo Lume achado pertence à Real Companhia. Recompensa a quem denunciar."

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Genésio Aragão (andarilho) | Garimpeiro de beira de rio; conta histórias de pedra que canta | A entrada |
| 2 | Inácia Oliveira (Fortaleza, depósito do porto) | Contramestra de minério da Real Companhia; honesta numa firma que não é | **A Fuligem que Endurece:** nos túneis de escoamento, a fuligem viva endurece num mineral que a Companhia quer. Buscar amostras entre Fuliginosos e decidir quem fica com o mapa |
| 3 | Bernardo da Conceição (Quixadá) | Mineiro liberto; comprou a alforria com o próprio trabalho e ensina a ouvir a pedra | **A Galeria Funda:** mapear uma galeria segura, de trabalhadores livres, sem acordar o gigante. Se a Terra da Luz 3 estiver ativa, o mapa de Bernardo serve à fuga que as pessoas escravizadas das galerias de baixo planejam |
| 4 | Libório Pinheiro (Sobral) | Capataz da mina velha da Ibiapaba; dorme de botas porque a serra sem caçador não deixa dormir | **A Mina Fechada:** a mina de cobre dos Frota parou há anos, e as criaturas da serra fizeram ninho nas galerias |
| 5 | Prudêncio Correia (Cariri, Chapada do Araripe) | Cacimbeiro de noventa anos; acha água com uma forquilha e nunca errou | **A Chuva de Dentro da Pedra:** a escavação do Gabinete abriu uma gruta onde chove dentro da pedra em plena seca. Um trovão sem nuvem responde a cada picaretada. Tirar a pedra-de-chuva inteira, ou deixá-la e a fonte volta à vila de baixo. Pista opcional do fio |

**Grau 4 (Frota).** Pecado (Preguiça): selar a mina com uma carga de Lume, como quer o administrador. Receita **Carga de Sossego**: explosivo de dano alto que deixa quem lança parado por 2 segundos. Virtude (Esperança): reabrir a mina com a vila, galeria por galeria. Receita **Lamparina Teimosa**: luz que cresce com o tempo de luta e revela inimigos escondidos.

**Assinatura:** **Lasca Cantante de (artesão)**: catalisador que garante o tipo de 1 opção e proficiência mínima de 50% nela.

### Pescador e Jangadeiro

Peixe, sal, coral, pérolas e restos de naufrágio. Abastece Cozinheiro, Joalheiro e Rezadeira.

**Entrada (N2): "Peixe de Açude"** (`oficio_pescador_entrada`). Gancho: Simplício perdeu a jangada numa tormenta e hoje vende peixe seco no sertão. Etapas: (1) trançar um puçá de caroá; (2) pescar no açude da vila (minijogo de linha); (3) salgar e secar o peixe. Escolha pequena: o açude tem dono; pagar a licença ao capataz ou pescar à noite com os retirantes. Ambiente: na cerca, uma placa nova: "Água particular. Peixe também."

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Simplício Cruz (andarilho) | Jangadeiro sem jangada que ensina a pescar onde houver água | A entrada |
| 2 | Leandro Tavares (Fortaleza, Prainha) | Mestre de jangada; só ensina quem respeita a greve do porto | **Peixe para a Santa Casa:** o fiscal Studart confisca o pescado dos jangadeiros em greve. Passar o arrecife de madrugada e entregar o peixe na Santa Casa |
| 3 | Narcisa Coelho (Sobral, porto de Camocim) | Marisqueira que lê a maré pelo cheiro da lama | **Os Currais que a Duna Comeu:** as dunas engoliram os currais de pesca da vila velha, e a Casa Frota nunca mandou ninguém. Desenterrar e reerguer os currais |
| 4 | Gonçalo Santana (Aracati) | Mestre do porto do Jaguaribe; serve o coronel de dia e os jangadeiros de noite | **As Pérolas do Baile:** o coronel quer pérolas para o baile de máscaras; os jangadeiros de Canoa Quebrada têm uma jangada perdida na tormenta |
| 5 | Ursulina Sombra (Litoral Leste, falésias) | Jangadeira velha que jura ter visto Ysmera; o Santo Ofício já a interrogou três vezes | **A Proa que Canta:** mergulhar no naufrágio da frota antiga atrás da proa de sal da nave da navegante, que canta na lua cheia. Os corais falam com a voz de Ysmera. Na volta, o inquisidor do Santo Ofício quer a proa para quebrá-la. Entregar a ele, aos jangadeiros ou ficar. Pista opcional do fio |

**Grau 4 (Caminha).** Pecado (Luxúria): mergulhar nas pedras das sereias pelas pérolas do coronel. Receita **Isca de Canto**: atrai peixe raro; em combate, puxa inimigos para você e te prende no lugar por 2 segundos. Virtude (Fortaleza): sair na tormenta com os jangadeiros. Receita **Nó de Jangadeiro**: imunidade a empurrão e a medo por 8 segundos.

**Assinatura:** **Pérola Funda** (gema lendária assinada, para o Joalheiro, com opção fixa de resistência a controle) e **Rede de (artesão)**. Cada pesca rara pode trazer um folheto de naufrágio.

### Ferreiro de Forja

Armas brancas, armaduras, refino e fusão. É o primeiro passo da jornada do item.

**Entrada (N2): "Ferradura de Feira"** (`oficio_ferreiro_entrada`). Gancho: Gregório chega com a forja numa carroça e precisa de braço. Etapas: (1) puxar o fole no ritmo; (2) forjar a ferradura do jumento de um tropeiro; (3) refinar uma peixeira até +4 e conhecer a Persistência, a "teimosia de ferreiro". Sem escolha: Gregório conta que todo fogo de forja guarda um pouco do luto de Brannok. Ambiente: na bigorna velha, marcas de martelo que formam um gigante deitado.

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Gregório Silva (andarilho) | Ferrador ambulante; jura que todo fogo é um pouco de Brannok | A entrada |
| 2 | Apolinário Aguiar (Fortaleza, Academia de Armas) | Mestre da forja da Academia; desconfia de quem tem pressa | **A Espada Penhorada:** uma viúva quer de volta a espada do marido, presa na Casa de Penhor Studart. Resgatar, restaurar e refinar; a Crônica do item conta quem ele foi |
| 3 | Purcina Mota (Quixadá) | Herdou a forja do pai e do marido; forja com ferro de Lume e odeia correntes | **Guindaste ou Enxada:** a pedreira Queiroz encomenda cabos e ganchos de guindaste para descer pedra das galerias, e os povoados do bando pedem enxadas. Refino até +7; o jogador decide quem recebe o primeiro lote |
| 4 | Calixto Magalhães (Baturité) | Espadeiro dos duelos de honra da serra; já forjou para os cinco herdeiros | **A Espada do Herdeiro:** um herdeiro quer uma espada igual à do irmão, só que melhor, para o duelo de domingo |
| 5 | Úrsula Pimentel (Quixadá, monólitos) | Ferreira cega que mora numa loca entre os monólitos e forja de ouvido | **A Bigorna no Peito do Gigante:** num gigante adormecido longe das pedreiras, o coração ainda é forja quente, e o eco de Brannok chora nele. Forjar com esse calor mata o gigante de vez e dá o melhor metal. Forjar com o próprio Lume é mais difícil e o deixa vivo. Pista opcional do fio |

**Grau 4 (Barroso).** Pecado (Inveja): forjar a cópia melhorada da espada do irmão. Receita **Lâmina do Vizinho**: copia por 10 segundos o maior bônus do inimigo atingido. Virtude (Prudência): forjar, a pedido de Madre Inês, uma lâmina de duelo que desarma em vez de matar. Receita **Fio Prudente**: aparar no tempo certo dá um escudo ao aliado mais próximo.

**Assinatura:** arma ou armadura com a opção **Não Verga**: cada falha de refino nela enche a Persistência em dobro.

### Armeiro

Armas de fogo, pólvora, munição e granadas. Na arma, o "cão" é a peça que bate na pederneira; o ofício vive com essa piada sem graça.

**Entrada (N2): "Pólvora Seca"** (`oficio_armeiro_entrada`). Gancho: Norberto precisa de pólvora para os fogos de São João da vila. Etapas: (1) raspar salitre numa loca de morcegos; (2) moer carvão e misturar a pólvora fina; (3) testar na barraca de tiro ao alvo. Escolha pequena: um jagunço quer o lote pelo triplo; vender a ele ou aos festeiros. Se for o jagunço, a Gazeta noticia depois uma tocaia na estrada. Ambiente: os alvos da barraca têm chapéu de coronel pintado.

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Norberto Leite (andarilho) | Espingardeiro de feira; conta caso de tiro errado enquanto conserta | A entrada |
| 2 | Isidoro Lemos (Fortaleza, Escola de Tiro) | Armeiro da Escola de Tiro da Guarda Nacional; mede tudo em grãos de pólvora | **Calibre de Porto:** rifles da Real Companhia para os capangas Studart vêm com defeito de propósito, para vender conserto. Provar a fraude ou consertar calado |
| 3 | Margarida Gomes (Quixadá) | Vende ao bando e à Companhia e não pergunta a ninguém para quê | **Os Trens de Lume:** a Companhia blinda os vagões e o bando dos trens precisa de cano novo. Entregar uma encomenda, as duas ou sabotar uma |
| 4 | Quintino Carvalho (Tauá) | Armeiro da Casa Feitosa; conta as cruzes da estrada como quem conta fregueses | **A Garrucha da Vendeta:** o coronel encomenda a arma que vai matar o herdeiro dos Monte |
| 5 | Hilário Torres (Inhamuns) | Pistoleiro velho e arrependido; só faz arma que não atira pelas costas. O Cão o segue há quarenta anos | **O Cão da Arma:** Hilário está morrendo, e O Cão vem cobrar. O culpado humano é o jagunço que jurou vingança em nome dele. Forjar um cão de arma com as balas que as famílias dos mortos guardaram e agora entregam, e enfrentar o Corpo do Faminto |

**Grau 4 (Feitosa).** Pecado (Ira): forjar a garrucha da vendeta. Receita **Cão Engatilhado**: munição que soma dano a cada abate, mas a arma não para de atirar até esvaziar. Virtude (Justiça): armar a escolta que leva Feitosa e Monte ao tribunal de Joaquim Feitosa. Receita **Munição de Oficial**: marca quem feriu um aliado e dá mais dano contra ele.

**Assinatura:** **Garrucha de (artesão)** com a opção **Cão Manso**: depois de uma recarga ativa perfeita, o próximo tiro atravessa escudos.

### Seleiro e Curtidor

Couro curtido, gibões, selas e alforjes. Depende do Vaqueiro.

**Entrada (N2): "O Gibão Rasgado"** (`oficio_seleiro_entrada`). Gancho: Domingos remenda gibão em troca de prosa, e um vaqueiro precisa do seu antes da pega de boi. Etapas: (1) conseguir couro cru com um Vaqueiro, no Mercado ou caçando; (2) curtir com casca de angico; (3) costurar o remendo e entregar antes da pega. Sem escolha. Ambiente: o gibão tem remendos de três gerações, cada um num tom de couro.

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Domingos Brito (andarilho) | Seleiro de beira de estrada; cobra o serviço em conversa | A entrada |
| 2 | Valentim Fernandes (Fortaleza, rua do Comércio) | Perde freguês para o bonde a vapor e não perdoa a máquina | **Correia de Fábrica:** uma fábrica Studart encomenda correias novas, porque as velhas rompiam e matavam operários. Alguém trocou couro bom por couro podre na compra. Gancho para o arco dos operários mortos, sem resolvê-lo |
| 3 | Josefa Castro (Sobral) | Curtidora de mãos tingidas de angico; sustenta o curtume que os Frota esqueceram | **O Curtume Parado:** Sobral vive de renda de couro, mas o curtume grande parou. Reabrir com os curtidores e entregar o lote antes que o comprador desista |
| 4 | Bartolomeu Gurgel (Crato) | Seleiro do coronel; borda o brasão até em rédea de jumento | **A Sela do Desfile:** o coronel quer sela de prata para a estátua equestre e para o desfile da festa, enquanto romeiros passam descalços |
| 5 | Antônio Ribeiro (Jericoacoara) | Curtidor que curtiu couro no sol parado do meio-dia e desde então não fecha os olhos diante do sol | **O Couro que o Sol Não Queima:** na antessala do templo de Sennar, sob as dunas, o sol para ao meio-dia. Curtir o couro de uma fera das dunas sob o olho do deus e responder às perguntas de juízo dele. Pista opcional do fio |

**Grau 4 (Alencar).** Pecado (Soberba): a sela de prata. Receita **Arreio de Glória**: mais dano enquanto montado; derrubado, perde o bônus por 30 segundos. Virtude (Fé): alpercatas e embornais para os romeiros. Receita **Alpercata de Romeiro**: resistência a lentidão e a terreno ruim (espinho, lama, areia).

**Assinatura:** **Gibão de (artesão)** com a opção **Sombra de Couro**: menos dano de fogo e de luz; a durabilidade não cai no sertão.

### Joalheiro e Ourives

Anéis, colares, brincos, broches e relíquias. Depende do Mineiro e do Pescador.

**Entrada (N2): "O Brinco da Noiva"** (`oficio_joalheiro_entrada`). Gancho: uma noiva perdeu um brinco na véspera do casamento. Etapas: (1) achar ouro para um brinco novo; (2) engastar uma pedra comum e conhecer a opção fixa da pedra; (3) entregar antes da missa. Escolha pequena: o ourives da vila vende ouro barato, que Zefa morde e diz ser latão; usar assim mesmo ou buscar o verdadeiro. Ambiente: na banca de Zefa, um prego cheio de brincos sem par.

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Zefa Benevides (andarilha) | Ourives de feira; reconhece ouro falso pelo dente | A entrada |
| 2 | Anselmo Siqueira (Fortaleza, rua da Praia) | Ourives das senhoras Studart; guarda os segredos delas melhor que as joias | **A Joia de Penhor:** joias penhoradas na Casa de Penhor Studart voltam com as pedras trocadas por vidro. Avaliar, provar a troca e decidir a quem contar |
| 3 | Zulmira Pereira (Sobral) | Ourives de família velha; a melhor filigrana do Norte, à espera do pagamento da Casa há vinte anos | **O Relicário Parado:** o relicário da procissão está inacabado há vinte anos. Terminar a filigrana antes da festa, com os ourives que ninguém pagou |
| 4 | Maria Gondim (Aracati) | Joalheira dos bailes de máscara; sabe o nome de cada amante pelo broche encomendado | **As Máscaras do Coronel:** o coronel quer broches que prendam o olhar dos convidados; os jangadeiros pedem medalhas para as proas |
| 5 | Herculano Freitas (Crato) | Ourives que fez a coroa de ouro de uma imagem de gesso e nunca mais dormiu | **A Coroa de Espinhos de Ouro:** o capelão dos Alencar encomendou a coroa da imagem da capela da fazenda Alencar, um pedaço da âncora (cosmologia §6, regra 2). Ele a consagrou numa promessa de glória ao coronel. É a porta. O Coroado anda nas capelas da Casa. Desfazer essa coroa, fundir o ouro para os romeiros e fazer o Corpo recuar; a coroa do andor fica para `cariri_santo_de_gesso` |

**Grau 4 (Caminha).** Pecado (Luxúria): os broches do coronel. Receita **Broche do Desejo**: inimigos próximos te miram primeiro, e você ganha dano por inimigo que te mira. Virtude (Fortaleza): as medalhas de proa. Receita **Medalha de Proa**: resistência a medo e atordoamento; mais defesa ao proteger um aliado.

**Assinatura:** **Joia de (artesão)** com **Engaste Duplo**: aceita 2 pedras e 2 opções fixas.

### Rendeira e Tecelã

Roupas de pano, renda de bilro, bolsas e cosméticos craftáveis. Depende do Catador.

**Entrada (N2): "A Renda do Batizado"** (`oficio_rendeira_entrada`). Gancho: Anunciada carrega a almofada nas costas, e uma vizinha precisa de renda para o batizado do filho. Etapas: (1) fiar linha de algodão; (2) aprender o primeiro pique, o papelão furado que guia a renda; (3) fazer a renda na roda das rendeiras e entregar na igreja. Sem escolha. Recompensa extra: o primeiro cosmético craftável, um lenço de renda. Ambiente: na roda, cada rendeira canta um verso, e os bilros marcam o ritmo.

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Anunciada Landim (andarilha) | Rendeira que canta para contar os bilros | A entrada |
| 2 | Idalina Vidal (Fortaleza) | Costureira de enxoval; de dia costura para a Casa, de noite para as Cearenses Libertadoras | **O Enxoval e o Bazar:** o enxoval de uma noiva Studart e as rendas do bazar das Libertadoras vencem no mesmo dia. Libera os primeiros cosméticos de pano |
| 3 | Rosalina Gadelha (Sobral) | Tecelã de rede que tece mais que a vila inteira e não perdoa tear parado | **O Tear Parado:** o algodão apodrece nos armazéns dos Frota. Reabrir o tear coletivo da vila e tecer as redes da feira |
| 4 | Justina Mendes (Baturité) | Mestra da roda de rendeiras da serra; guarda os piques de cada família como testamento | **O Pique Roubado:** uma herdeira Barroso quer a renda de uma família rival para o vestido de domingo |
| 5 | Emerenciana Chaves (Aracati, cais) | Teceu o véu de uma noiva que se afogou e nunca mais terminou renda nenhuma | **O Véu que Não Seca:** o véu da noiva volta molhado ao cais toda noite, e A Moça do Véu canta com ele. O culpado é o armador que trocou a noiva por um contrato de contrabando. Tecer um véu novo, de ponto fechado, e enfrentar o Corpo da Moça |

**Grau 4 (Barroso).** Pecado (Inveja): copiar o pique rival. Receita **Renda de Olho Comprido**: mais dano para cada bônus ativo no inimigo; aliados perto perdem 5% de defesa. Virtude (Prudência): devolver o pique e registrá-lo no Cartório. Receita **Renda Guardada**: traje que absorve o primeiro golpe forte a cada 30 segundos.

**Assinatura:** **Renda de (artesão)** com **Ponto Fechado**: resistência a encanto e atração; o visual entra na coleção.

### Rezadeira e Boticária

Poções, garrafadas, unguentos e chás com bônus temporário. A reza não vira item: entra só como serviço de Benzimento, e a rezadeira não cobra. Depende do Catador e do Pescador. A fé do povo é tratada como virtude; a Igreja como instituição pode desconfiar dela.

**Entrada (N2): "O Ramo Murcho"** (`oficio_rezadeira_entrada`). Gancho: uma criança da vila está com quebranto, e Efigênia precisa de ajuda. Etapas: (1) colher arruda e vassourinha; (2) fazer a primeira garrafada no fogão de lenha; (3) acompanhar a reza: o ramo murcha quando tira o mal. Escolha pequena: o padre da vila proíbe reza em casa; rezar escondido ou pedir licença a ele. Ambiente: na parede, uma oração escrita a carvão com um nome riscado.

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Efigênia Pontes (andarilha) | Rezadeira que não cobra; aceita só um copo d'água | A entrada |
| 2 | Clemência Bessa (Fortaleza, Santa Casa) | Boticária da Santa Casa; mulher de ciência que reza escondida do médico | **A Receita e a Reza:** a botica licenciada pela Casa Studart vende xarope de água com açúcar. Fazer o remédio de verdade e provar a fraude |
| 3 | Germana de Jesus (Quixadá) | Rezadeira dos acampamentos de retirantes; reza fome de criança e briga com coronel | **A Febre do Acampamento:** uma febre corre no acampamento fora do casarão Queiroz. Curar com o que a seca deixa e descobrir por que a água adoece |
| 4 | Rosa Távora (Sobral) | Boticária da Casa Frota; dá xarope de dormir a meia cidade | **O Xarope do Meio-Dia:** a Casa encomenda mais xarope de dormir; Lívia Frota pede um tônico para a equipe do observatório, que trabalha à noite |
| 5 | Leocádia Saldanha (Baturité) | A rezadeira mais velha da serra; tira olho-grande de casa inteira e nunca se olha no espelho | **O Olho no Espelho:** numa casa de uma família menor da serra, agregada aos Barroso, O Olho-Grande aparece em todos os espelhos. O culpado é o filho dessa família que jurou dar tudo para ter o que o irmão tem; nunca um dos cinco herdeiros. Cobrir os espelhos, rezar a casa cômodo por cômodo e enfrentar o Corpo do Faminto |

**Grau 4 (Frota).** Pecado (Preguiça): o xarope de dormir. Receita **Xarope de Rede**: cura alta ao longo do tempo, mas quem bebe fica lento enquanto dura. Virtude (Esperança): o tônico do observatório. Receita **Garrafada de Levantar**: uma vez por luta, levanta um aliado caído com metade da vida.

**Assinatura:** **Ramo Verde de (artesão)**: absorve o primeiro golpe crítico a cada 60 segundos e murcha; renasce depois.

### Cozinheiro de Feira

Comidas com bônus: baião de dois, paçoca de carne, rapadura. Depende do Vaqueiro, do Pescador e do Catador.

**Entrada (N2): "O Fogareiro da Feira"** (`oficio_cozinheiro_entrada`). Gancho: o ajudante de Sebastiana sumiu em dia de feira. Etapas: (1) buscar feijão, arroz e queijo de coalho; (2) cozinhar no tacho sem queimar (minijogo de fogo); (3) servir a fila. Escolha pequena: o feijão acaba; servir menos a cada um ou fechar mais cedo para os de sempre. Ambiente: uma lousa com preços riscados e reescritos três vezes no mesmo dia.

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Sebastiana Lobo (andarilha) | Cozinha num fogareiro de lata para quem paga e para quem não pode | A entrada |
| 2 | Policarpo Pequeno (Fortaleza, porto) | Dono de casa de pasto; serve operário e capanga na mesma mesa e não aceita briga | **A Panela do Porto:** na semana da greve, a Liga pede comida fiada, e o capataz Studart paga adiantado para não servir grevista |
| 3 | Filomena Bringel (Sobral) | Charqueadora que salga melhor que ninguém e não aceita carne perdida | **O Charque de Sobral:** a charqueada parou e a carne apodrece. Salgar e secar o lote antes do comprador de Camocim |
| 4 | Eusébio Bonfim (Quixadá) | Cozinheiro do casarão Queiroz; já serviu banquete de três dias e nunca comeu sentado | **O Banquete do Coronel:** o coronel quer três dias de banquete enquanto os retirantes acampam do lado de fora |
| 5 | Benedita Quezado (Sertão Central, acampamento) | Faz um caldo render para cem e não deixa ninguém comer sozinho | **O Caldo Contra a Bocarra:** A Bocarra abre a boca no chão rachado perto do acampamento. O culpado é o capataz que assinou a venda da ração dos retirantes ao casarão. Cozinhar o caldo de partilha, que enfraquece a fome dela, e enfrentar o Corpo. Pode vir antes ou depois de Os Currais da Seca |

**Grau 4 (Queiroz).** Pecado (Gula): o banquete. Receita **Banquete de Três Dias**: bônus forte por 1 hora; depois, vida máxima menor até comer de novo. Virtude (Temperança): a panela que Clarisse Queiroz pede. Receita **Panela de Partilha**: bônus moderado, mais longo, para todo o grupo.

**Assinatura:** **Mesa de (artesão)**: prato lendário cujo bônus cresce para cada jogador que come junto (até 4).

### Cordelista

Escreve e imprime cordéis, que se engastam no equipamento. Junta folhetos que os monstros dropam, tinta, papel e matriz de xilogravura. É o maior veículo de lore do jogo (seção 4).

**Entrada (N2): "O Folheto Molhado"** (`oficio_cordelista_entrada`). Gancho: uma chuva fora de hora molhou metade dos folhetos de Pedro. Etapas: (1) juntar folhetos de um mesmo bicho; (2) entalhar uma matriz em umburana; (3) imprimir o primeiro Folheto de Feira e vendê-lo cantando. Escolha pequena: Pedro quer o coronel local como vilão; imprimir assim ou trocar por um nome inventado. Ambiente: no cordão, um folheto proibido com o selo do Santo Ofício rasgado.

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Pedro do Rosário (andarilho) | Poeta de bancada que decora tudo o que ouve | A entrada |
| 2 | Ana Dantas (Fortaleza, beco dos Tipógrafos) | Tipógrafa de folheto barato; de madrugada imprime o que ninguém tem coragem | **A Matriz Quebrada:** capangas quebram as matrizes de uma sátira contra a Casa Studart. Entalhar matrizes novas e reimprimir antes da feira |
| 3 | Crispim Cavalcante (Quixadá) | Cantador e poeta; escreve a vida do bando dos trens e vende para os dois lados | **O Bando no Folheto:** a versão heroica vende mais; a verdadeira tem um morto que o bando quer esconder |
| 4 | Otaviano Sabóia (Crato) | Poeta da casa do coronel; escreve encomenda em verso e chora no fim de cada uma | **O Cordel do Santo Coronel:** o coronel quer um romance que o chame de santo; os romeiros pedem um bendito para o beato |
| 5 | Virgílio Assunção (Fortaleza, porto) | Cordelista cego que decorou os nomes de todos os mortos do porto e se recusa a esquecê-los | **O Folheto dos Devedores:** circula um folheto em papel da Casa Studart onde nomes de devedores aparecem sozinhos. O culpado é o tipógrafo que vendeu a prensa à Casa e assinou junto. Imprimir os versos de quitação que Virgílio dita e enfrentar o Corpo do Cobrador. Não é a página arrancada da demo |

**Grau 4 (Alencar).** Pecado (Soberba): o romance do santo coronel. Receita **Romance de Louvor**: cordel com dano extra enquanto você tem a maior vida do grupo. Virtude (Fé): o bendito do beato. Receita **Bendito de Romeiro**: cordel que dá defesa aos aliados perto cada vez que você recebe cura.

**Assinatura:** **Cordel de Ouro de (artesão)**, com o acróstico do artesão na última estrofe. O efeito sobe 25% se a Crônica do item tiver um chefe derrotado.

### Afinador de Lume

Mexe nas opções aleatórias: Afinar (seguro até 90%), Apostar e Reforjar. Ouve o Lume com diapasão: Lume bom canta.

**Entrada (N2): "O Lampião Desafinado"** (`oficio_afinador_entrada`). Gancho: o lampião da praça pisca e espanta os bichos, e Eleutério abre a maleta de diapasões. Etapas: (1) desmanchar um item comum e tirar a essência; (2) ouvir a lasca e afinar o lampião (minijogo de tom); (3) afinar a primeira opção de um item próprio. Sem escolha. Ambiente: afinado, o lampião revela na parede da igreja uma inscrição velha que só aparece na luz certa.

| Grau | Mestre (onde) | Quem é | Quest (N1) |
| --- | --- | --- | --- |
| 1 | Eleutério Ferreira (andarilho) | Afinador de lampião; ouve Lume como quem ouve passarinho | A entrada |
| 2 | Plácido Damasceno (Fortaleza, Escola de Ciências Arcanas) | Ex-operário da refinaria, surdo de um ouvido por causa do Lume; afina com o outro | **O Rendimento:** a refinaria da Real Companhia afina o Lume para render mais, e as caldeiras estouram. Provar com o diapasão e decidir a quem levar a prova |
| 3 | Torquato Calado (Quixadá, pedreiras) | Escuta a pedra antes da dinamite; diz que já ouviu o gigante respirar | **A Pedra que Canta Errado:** as lascas das galerias fundas cantam fora do tom. Afinar para acalmar o gigante ou para tirar mais Lume |
| 4 | Amélia Muniz (Fortaleza) | Afinadora-chefe dos lampiões da cidade; sabe em que rua o Lume é cortado | **A Luz dos Bairros:** o Comendador manda afinar os lampiões para render mais réis e apagar os bairros pobres |
| 5 | Romualdo Peixoto (Sobral) | Relojoeiro que parou os relógios da cidade para não ouvir o tempo passar | **O Relógio que Acorda a Cidade:** O Sono-de-Chumbo desce sobre Sobral ao meio-dia. O culpado é o administrador que assinou o contrato de "sossego" da cidade. Afinar relógios e lampiões num só tom e enfrentar o Corpo na névoa |

**Grau 4 (Studart).** Pecado (Avareza): afinar para a Casa. Receita **Afinar com Juros**: cada tentativa sobe 2 pontos a mais e custa o dobro de Lume. O item cobra réis do dono a cada queda. Virtude (Caridade): afinar o Lume racionado com Dona Henriqueta. Receita **Afinar de Graça**: uma vez por dia, uma afinação sem custo de Lume no item de outro jogador, pelo Cartório.

**Assinatura:** **Diapasão de (artesão)**: no Reforjar feito pelo artesão, a chance sobe de 50% para 60%. A destruição continua; o Benzimento protege.

## 3. Ofícios e as Heranças das Casas

A partir do grau 5, cinco ofícios abrem uma **Obra de Herança** com Herança definida no documento de facções: o Afinador desperta, o Mineiro resgata, o Armeiro recalibra, o Seleiro recompõe e o Cordelista completa. O Pescador e a Rezadeira têm a sua dentro da Lendária (regra 1). Ferreiro (restaura) e Joalheiro (remonta ou copia) ficam como molde: nenhuma das 29 Heranças usa hoje a Obra deles. Nenhum ofício cria uma Herança. A obra só funciona nas mãos de um Desperto, porque a Herança responde ao sangue.

| Ofício | O que faz | Herança que serve | Como é a obra |
| --- | --- | --- | --- |
| Ferreiro de Forja | Restaura | Nenhuma das 29 por enquanto (molde): Partida (a arma do Ancestral, uma armadura, a ferragem de um sinete) | Juntar os pedaços (um no penhor, um com um herdeiro, um na toca de um Faminto) e reforjar. A têmpera só pega com o sangue de quem tem dom antigo |
| Joalheiro e Ourives | Remonta ou copia | Nenhuma das 29 por enquanto (molde): Desmanchada (a joia da matriarca, vendida pedra por pedra) | Achar as pedras e remontar. Ou fazer uma réplica sem poder, que engana a Casa por um tempo |
| Afinador de Lume | Desperta | Apagada: dorme porque o dom de sangue da Casa se corrompeu. Ex.: a Balança do Mercador (Studart) | Ouvir o tom antigo com o diapasão; o Desperto canta junto e ela acorda. A Balança do Mercador acorda ao pesar uma promessa do Cobrador |
| Mineiro das Serras | Resgata | Perdida: o Malho do Domador (Queiroz), engolido pela Bocarra | Tirar o malho da Bocarra. Resgatado de um Faminto, ele volta limpo |
| Armeiro | Recalibra | Descalibrada: o Bacamarte da Asa (Alencar) | Recalibrar o cano, feito com o ferro de uma lança dos caçadores de Corvane. Reforjar é do Ferreiro |
| Seleiro e Curtidor | Recompõe | Gasta: o Gibão do Boi Encantado (Feitosa) | Recompor o gibão numa quest com o boi encantado |
| Cordelista | Completa | Incompleta: o Almanaque do Sol (Frota), com as últimas páginas em branco | Completar as páginas em branco do almanaque |

Fora das Obras, há papéis menores. O Cordelista reimprime um livro de linhagem queimado, na versão oficial ou na verdadeira (sobrenome colonial sobre um sangue mais velho). O Vaqueiro doma uma criatura ligada à Casa, e o Seleiro faz o arreio que a prende ou a solta.

**Regras (proposta):**

1. A Obra de Herança é uma quest própria, aberta no grau 5, na região da Casa. Não faz parte da Lendária e nunca a trava. Duas Heranças são da mesma região da Lendária e vêm dentro dela: a Agulha da Navegante (Pescador) e o Herbário da Serra (Rezadeira).
2. A Herança chega às mãos do jogador por uma rota de Herança (roubo, favor da virtude, resgate de um Faminto, desafio, paga ou achado). Ou alguém a confia a ele para o serviço.
3. Quem fica com a obra move a Balança da Casa: devolvida ao coronel, -2; à virtude, +2; ficar com ela, 0. A réplica do Joalheiro não move a Balança enquanto não entrar na tabela de facções (§5).
4. Cada Herança existe uma vez por mundo. Ela é vinculada ao personagem. Não se troca, não vai ao Mercado nem à Casa de Penhor, e nunca se vende por réis ou por dinheiro real.
5. A réplica tem só aparência. Ela pode ser vendida por réis como cosmético e nunca entra na loja paga.
6. A Herança restaurada guarda na Crônica também o nome do artesão.
7. Os Ferros ficam fora: nenhuma Obra de Herança toca um Ferro.

## 4. O Cordelista como veículo de lore

O cordel carrega as histórias das regiões e as pistas do fio de fundo. A Gazeta do Lume conta o que a cidade quer ouvir; o folheto conta o que a feira acha.

1. **Folhetos.** Cada folheto que um monstro dropa traz uma estrofe legível. Os folhetos de um mesmo bicho montam a história dele: de onde veio, quem o viu, o que quer.
2. **Cordel de Feito.** Depois de cada escolha central, a feira do mundo do jogador imprime um cordel sobre o caso. A versão segue a escolha. Exemplo: `greve_livro_caixa` = `jornal` gera "O Livro que Foi Parar no Jornal"; = `henriqueta`, "O Brigue que Não Quis Partir", que repete a versão pública da avaria (ninguém na feira sabe de Henriqueta; arquitetura §5). O Cordelista do jogador pode imprimir a sua versão.
3. **Acróstico.** Na tradição, a última estrofe traz o nome do poeta em acróstico. No jogo, um cordel por região, reeditado até Cordel de Ouro, esconde no acróstico uma palavra do fio de fundo (ver Camada secreta). As pistas ficam na Crônica dos Antigos e nunca são exigidas.
4. **Censura.** O Santo Ofício mantém um Índice de Folhetos. Imprimir um folheto proibido baixa a reputação com ele no mundo do jogador; engastar não.

### Títulos de exemplo por região

| Região | Título | Nível de entrada | O que conta | Efeito engastado (exemplo) | Pista |
| --- | --- | --- | --- | --- | --- |
| Fortaleza | O ABC da Greve do Porto | Folheto de Feira | Os jangadeiros que fecharam o porto; a última letra traz "No porto do Ceará não se embarcam mais escravos" | +8% de defesa com um aliado perto | |
| Fortaleza | O Romance do Fraque Vazio | Romance | O homem sem rosto que cobrava no armazém da rua da Praia e caiu vazio | +10% de resistência a medo | |
| Fortaleza | O Exemplo do Operário que Voltou de Fuligem | Folheto de Feira | O operário morto que voltou Fuliginoso para bater o ponto | +10% de dano contra Fuliginosos | sim |
| Sertão Central | A Peleja do Domador com o Gigante | Peleja | O Ancestral dos Queiroz acorrenta um gigante, e o gigante responde em verso | +10% de dano contra gigantes e Filhos-de-Pedra | sim |
| Sertão Central | O Romance da Boca do Açude Seco | Romance | A boca no chão rachado que engole água e gente | +10% de cura vinda de comida | |
| Sertão Central | História do Bando que Repartia o Lume | Folheto de Feira | Os cangaceiros dos trens; o herói muda conforme quem imprime | +5% de velocidade de recarga | |
| Litoral Leste | O Romance da Moça do Véu Molhado | Romance | A figura que canta no cais | +12% de resistência a encanto | |
| Litoral Leste | A Peleja da Rendeira com a Sereia | Peleja | A rendeira vence o canto com o ritmo dos bilros | Chance de devolver um encanto a quem o lançou | |
| Litoral Leste | O Navio que Voltava sem Sombra | Folheto de Feira | O navio da lua cheia; quem embarca volta sem sombra | +10% de dano contra Afogados | sim |
| Baturité | O Testamento do Coronel que Não Morria | Folheto de Feira | Sátira dos cinco herdeiros esperando o velho morrer | +8% de resistência a veneno | |
| Baturité | O Exemplo do Olho que Morava no Espelho | Romance | O olho que aparece em janelas e espelhos | Quem te mira perde 5% de precisão | sim |
| Baturité | O Romance da Vila que Libertou a Si Mesma | Romance | Redenção, contada pelos libertos que a fizeram | +8% de defesa do grupo | |
| Cariri | O Santo de Gesso da Coroa de Ouro | Romance | A imagem que pede glória em vez de dar graça | +10% de dano contra penitentes tomados | |
| Cariri | A Peleja do Beato com o Doutor dos Ossos | Peleja | O beato e um cientista do Gabinete discutem os fósseis, e os dois têm parte da razão | +8% de cura recebida | |
| Cariri | O Romance do Dragão que Dormia na Chapada | Romance | A ossada que se mexe à noite e o que o dragão viu no Crepúsculo | +10% de dano contra ossadas | sim |
| Inhamuns | A Peleja do Feitosa com o Monte na Beira da Nascente | Peleja | A vendeta em verso de desafio; ninguém vence | +10% de dano contra quem te atingiu por último | |
| Inhamuns | O Romance do Boi dos Chifres de Ouro | Romance | O boi que levou a boiada inteira | +10% de esquiva contra investidas | |
| Inhamuns | O Exemplo do Cão que Engordava com o Luto | Folheto de Feira | O cachorro magro que cresce a cada enterro | +8% de resistência a sangramento | sim |
| Norte | O Romance da Cidade que Dormiu ao Meio-Dia | Romance | A névoa que fez Sobral adormecer | +12% de resistência a sono e lentidão | |
| Norte | A Peleja da Astrônoma com o Sol | Peleja | Lívia Frota desafia o sol a fechar o olho | +10% de dano contra criaturas de luz | sim |
| Norte | O ABC dos Marimbondos | Folheto de Feira | O povo que se levantou contra um decreto que ninguém explicou | +8% de velocidade de ataque quando cercado | |

## 5. O Mercado da Feira e o Cartório

O Mercado Central de Fortaleza é o hub (proposta) e também um lugar com história. O Cartório garante que ninguém roube ninguém e cobra 5% por isso. Ele existe em dois modos. No mundo do jogador, tem quests e escolhas. No hub, é comum a todos e só tem serviços e falas de ambiente.

**Proposta de lore do Cartório.** O Cartório do Mercado é da Província, não da Casa Studart. Nasceu de um escândalo: um agente da Casa vendeu como suas as peças de uma corporação inteira. O Presidente da Província criou o Cartório para que toda peça levasse a firma de quem a fez. A taxa é da Província; a Casa só conseguiu pôr um fiscal seu na porta. No hub, em dia de feira franca, ele não manda em nada (facções §6).

| Nome | Onde | Quem é | O que faz no jogo |
| --- | --- | --- | --- |
| Custódia Ximenes | Cartório | Escrivã; lacra tudo e lembra todas as firmas | Guarda itens em serviços e Encomendas; registra a firma no grau 2 |
| Higino Portela | Porta do Cartório | Fiscal da Província, posto ali pela Casa Studart; conta os 5% até do troco | Cobra a taxa. No mundo do jogador, a fala muda com a Balança Studart; no hub, a fala é fixa |
| Ubaldo Linhares | Pregão | Pregoeiro; a voz atravessa o mercado | Anuncia leilões e espalha rumores que viram ganchos |
| Agostinho Batista | Casa de Penhor | Penhorista Studart cansado; guarda uma gaveta do que ninguém buscou | Viagem rápida pelo Expresso dos Penhores (diligências entre filiais); baú maior |
| Luzia Girão | Capelinha | Rezadeira; benze de graça e reza por quem chora. O sacristão cobra a "esmola da capelinha", tabelada pela Casa Studart no triplo do preço de um jogador | Benzimento de NPC |
| Zabé Rangel | Entre as bancas | Menina jornaleira da Gazeta do Lume | Grita manchetes e leva aos Pedidos e Encomendas |

Isidoro Lemos (Armeiro) faz a Calibragem de NPC, com mínimo de 40%. Plácido Damasceno (Afinador) faz a afinação comum até 90%.

### Cenas

1. **A firma.** No grau 2, Custódia pede uma assinatura e uma marca de oficina (punção, monograma ou xilogravura). É o nome dos itens e da obra-prima. A marca vai em coisas, nunca em gente.
2. **O lacre.** Todo serviço entre jogadores passa pelo Cartório. Custódia lacra item, materiais e pagamento com lacre de Lume, que só abre para o dono. O prestador trabalha no item lacrado e nunca fica com ele.
3. **Os serviços à vista.** O Acólito benze na capelinha, com Luzia olhando de canto. O Espadachim tempera no chafariz, o Atirador calibra na barraca de tiro, o Mago afina na sombra. Na Cantoria, os NPCs param e o pregoeiro espera o fim do verso. Cada serviço deixa uma linha na Crônica do item ("Benzido por Fulano na capelinha do Mercado").
4. **A taxa.** Higino conta os 5% em voz alta. No hub, a taxa é igual para todos.
5. **A gaveta do penhorista.** No mundo do jogador, cada peça esquecida vira um Resgate de Penhor: achar o dono ou a família. É repetível e não muda estado de história.
6. **O pregão sem lance.** Ubaldo anuncia o leilão de uma joia de Casa. O lance em réis nunca basta: é gancho para uma Herança, não loja.

### Quests do Cartório (N1)

- **A Firma Falsa** (`fortaleza_firma_falsa`, para graus 2 e 3): peças com firmas falsificadas aparecem na feira. Seguir o falsificador até uma oficina de fundo de quintal, paga por um agente Studart.
- **A Firma que Ninguém Lê** (gancho, uma fala): Custódia conhece todas as firmas da Província. Se o jogador mostra a página arrancada da demo, ela diz só: "Isso não é firma de gente."

## 6. Pedidos da Feira e Encomendas

Pedidos da Feira são encomendas de NPC, repetíveis e em rodízio, nas feiras de cada cidade e no "Precisa-se" da Gazeta. Mexem só em réis, reputação, materiais e XP de ofício; nunca em estado de história. O que se pede mostra o pecado da Casa e os preços da região.

| ID | Quem pede (região) | O que pede | O que mostra | Recompensa |
| --- | --- | --- | --- | --- |
| `pedido_cozinheiro_panela_da_greve` | Cozinheira da Liga Operária (Fortaleza) | 30 pratos de baião de dois | Arroz caro pela taxa Studart; quem fia para grevista é vigiado | Pouco réis; Liga |
| `pedido_rendeira_bazar_das_libertadoras` | Cearenses Libertadoras (Fortaleza) | Rendas para o bazar das alforrias | As libertas e as sócias decidem preço e destino | Lenço bordado; reputação; sem réis |
| `pedido_seleiro_borracha_dagua` | Clarisse Queiroz (Sertão Central) | Borrachas de couro para levar água aos retirantes | Couro caro sob os Queiroz; açude cercado à vista | Virtude Queiroz |
| `pedido_ferreiro_enxada_do_povoado` | Povoado que recebe o Lume do bando (Sertão Central) | Enxadas e foices | Ferro de Lume barato; o fiscal da Companhia confisca | Lascas de Lume; bando |
| `pedido_pescador_sal_da_companhia` | Agente da Real Companhia (Litoral Leste) | Sal grosso | Cada entrega fortalece a oferta pelas salinas | Muitos réis; Companhia sobe, Caminha cai |
| `pedido_joalheiro_broche_de_mascara` | Camareira dos bailes (Aracati) | Broches para máscaras | Encomenda anônima, carta com perfume | Muitos réis; Caminha |
| `pedido_catador_cura_do_cafezal` | Herdeiros Barroso, em rodízio (Baturité) | A erva da praga, "e não venda ao meu irmão" | Cada herdeiro paga mais se o outro ficar sem | Réis; um herdeiro sobe, o outro cai |
| `pedido_cordelista_bendito_de_romaria` | Irmandade de romeiros (Cariri) | Folhetos de bendito para a romaria | O capelão dos Alencar quer revisar o texto | Romeiros |
| `pedido_armeiro_cartucho_de_onca` | Vaqueiros de fazenda pequena (Inhamuns) | Cartuchos contra a onça do curral | Um jagunço quer o mesmo lote pelo triplo | Vaqueiros ou réis |
| `pedido_afinador_lampiao_do_observatorio` | Equipe de Lívia Frota (Norte) | Afinar os lampiões do observatório | O único prédio aceso de Sobral | Gabinete |

**Encomendas** são de jogador para jogador, pelo Cartório. Exemplos de anúncio no quadro do Mercado:

- "Precisa-se de espingarda Rara com catalisador de rubi. Pago 4.000 réis."
- "Troco Couro de Passagem por Gibão Raro com Sombra de Couro. Banca 12."
- "Pago a reedição de três Pelejas do Domador até Cordel de Ouro. Cantoria por minha conta."

## 7. Afinidades de classe como ganchos de quest

A afinidade dá +10% de XP no ofício e um gancho de história; nunca trava nada. Qualquer classe faz qualquer ofício. O documento de jornadas de classe pode usar estes mestres.

| Afinidade | Gancho da escola | Quest-ponte (N1) | Serviço que fecha o laço |
| --- | --- | --- | --- |
| Espadachim e Ferreiro | A Academia de Armas manda o aluno à forja de Apolinário Aguiar | **A Lâmina do Exame:** refinar a própria lâmina para o exame; quem não refinou luta com ferro cru | Têmpera |
| Atirador e Armeiro | Isidoro Lemos é o armeiro da Escola de Tiro, a da demo | **Pólvora de Recarga:** fazer o cartucho que premia a recarga ativa perfeita | Calibragem |
| Arqueiro caçador e Vaqueiro | Teotônio Viana já foi da Liga dos Mateiros e Vaqueiros | **O Rastro Comum:** caçar a onça que mata o gado sem espantar a boiada; o carcará do Mateiro e o aboio trabalham juntos | Nenhum; a Crônica do companheiro ganha marcos |
| Arqueiro músico e Cordelista | Crispim Cavalcante canta na feira de Quixadá | **Verso e Folheto:** o Cantador precisa de cordel novo para uma peleja; o Cordelista escreve, o Cantador canta | Cantoria |
| Acólito e Rezadeira | O Seminário desconfia das rezadeiras; o Mosteiro da Serra, não | **Reza de Casa e Reza de Igreja:** o padre não cura um quebranto. O acólito pede ajuda a Efigênia Pontes e aprende que a fé do povo não pede licença | Benzimento |
| Mago e Afinador de Lume | A Escola de Ciências Arcanas manda o aluno a Plácido Damasceno | **O Diapasão:** ouvir o Lume antes de lançá-lo; o Mago alcança o tom que o Afinador não alcança, de 90% a 100% | Afinação Plena |

## Camada secreta: A Chuva Presa

As pistas dos ofícios e dos cordéis apontam para o fio de fundo sem explicá-lo. Nenhum mestre sabe tudo. Toda pista vai para a Crônica dos Antigos e nunca é exigida para nível, classe, grau de ofício ou arco. O documento de cronologia e cosmologia manda nos detalhes.

| Pista | Onde | O que se diz no mundo | O que esconde |
| --- | --- | --- | --- |
| Ferreiro, grau 5 | Coração do gigante | O eco de Brannok: "Forjei sete coisas que não queria forjar." | Os 7 Ferros, forjados em troca da vida dos filhos |
| Mineiro, grau 5 | Gruta da Chapada | Chove dentro da pedra em plena seca | Um quinhão vaza perto dali |
| Vaqueiro, grau 5 | Porteira dos mortos | Corvane: "Vigio todos os mortos. O Pai-da-Chuva não está entre eles." | Oran não morreu: foi partido |
| Pescador, grau 5 | Naufrágio da frota | Os corais: "Sete mãos levaram a chuva em pedaços." | A Partilha pelos sete Einhenhar |
| Catador, grau 5 | Mata da Caipora | Kaatri: "Escondi-me para não ver o que fizeram com ele." | Kaatri viu a Partilha |
| Seleiro, grau 5 | Antessala de Sennar | Inscrição: "O sol reina sem rival enquanto a chuva estiver guardada." | O trato de Sennar |
| Afinador, graus 3 e 5 | Pedreiras e Sobral | O diapasão ouve "ferro velho rangendo" quando muito Lume queima; chove fora de hora perto das caldeiras | Queimar Lume racha os selos dos Ferros |
| Acrósticos dos 7 cordéis marcados | Um por região | Fortaleza: CHUVA. Sertão Central: FERROS. Litoral Leste: SETE. Baturité: PRESA. Cariri: PARTIDO. Inhamuns: PAI. Norte: SOL | Juntas: "o Pai partido em sete Ferros, chuva presa pelo sol" |

## Cuidados

- **Mineiro, grau 3, e Terra da Luz 3:** As pessoas escravizadas das galerias de baixo decidem e conduzem a fuga; Bernardo da Conceição, liberto, ajuda com o mapa. O jogador só cava em galeria de trabalhadores livres. Leitura sensível antes do diálogo final.
- **Rezadeira e Cordelista:** o catolicismo popular é tratado como virtude. Só a instituição faz papel de obstáculo: o padre que proíbe, o Santo Ofício que censura.
- **Grau 5 com Faminto:** sempre com um culpado humano local, e nunca uma pessoa real.
- **Escravidão:** nenhuma encomenda de ofício produz corrente, grilhão ou ferro para prender gente.

## Perguntas para o Ulisses

1. **Mestres andarilhos no grau 1:** um mestre por ofício que roda as feiras e aparece na primeira vila onde o jogador procura o ofício. Serve, ou prefere um mestre fixo em cada vila?
2. **Obra de Casa no grau 4:** a escolha fecha a receita oposta daquela Casa naquele ofício. Só a primeira Obra de cada Casa move a Balança. Ok?
3. **Grau 5:** 7 ofícios com um Faminto e 6 com um Antigo, na distribuição do mapa dos ofícios. Serve? Em especial Joalheiro com O Coroado e Cordelista com O Cobrador.
4. **Ofícios e Heranças:** cinco ofícios abrem uma Obra de Herança (despertam, resgatam, recalibram, recompõem ou completam), e Ferreiro e Joalheiro ficam como molde para restaurar, remontar ou copiar sem poder. Nunca criam uma Herança nem tocam um Ferro. A réplica pode ser vendida por réis como cosmético. Aprova?
5. **Cordel de Feito:** a feira imprime um cordel sobre cada escolha central do jogador, com versão que muda conforme a escolha. Entra como sistema? Custa texto em todas as regiões.
6. **Cartório:** instituição da Província, que cobra a taxa de 5%, com um fiscal posto pela Casa Studart na porta. Serve?

## Elenco e termos novos

### Elenco novo

Todos fictícios. A personalidade de cada um está na tabela do ofício.

| Ofício | Grau 1 (andarilho) | Grau 2 (Fortaleza) | Grau 3 | Grau 4 | Grau 5 |
| --- | --- | --- | --- | --- | --- |
| Vaqueiro | Teotônio Viana | Honorata Barreto | Inocêncio Santos | Marcolino Rego | Porfírio Bezerra (alma) |
| Catador do Sertão | Delfina Lima | Hermínia Coutinho | Sabino Dutra | Escolástica Leal | Laurinda Mourão |
| Mineiro das Serras | Genésio Aragão | Inácia Oliveira | Bernardo da Conceição | Libório Pinheiro | Prudêncio Correia |
| Pescador e Jangadeiro | Simplício Cruz | Leandro Tavares | Narcisa Coelho | Gonçalo Santana | Ursulina Sombra |
| Ferreiro de Forja | Gregório Silva | Apolinário Aguiar | Purcina Mota | Calixto Magalhães | Úrsula Pimentel |
| Armeiro | Norberto Leite | Isidoro Lemos | Margarida Gomes | Quintino Carvalho | Hilário Torres |
| Seleiro e Curtidor | Domingos Brito | Valentim Fernandes | Josefa Castro | Bartolomeu Gurgel | Antônio Ribeiro |
| Joalheiro e Ourives | Zefa Benevides | Anselmo Siqueira | Zulmira Pereira | Maria Gondim | Herculano Freitas |
| Rendeira e Tecelã | Anunciada Landim | Idalina Vidal | Rosalina Gadelha | Justina Mendes | Emerenciana Chaves |
| Rezadeira e Boticária | Efigênia Pontes | Clemência Bessa | Germana de Jesus | Rosa Távora | Leocádia Saldanha |
| Cozinheiro de Feira | Sebastiana Lobo | Policarpo Pequeno | Filomena Bringel | Eusébio Bonfim | Benedita Quezado |
| Cordelista | Pedro do Rosário | Ana Dantas | Crispim Cavalcante | Otaviano Sabóia | Virgílio Assunção |
| Afinador de Lume | Eleutério Ferreira | Plácido Damasceno | Torquato Calado | Amélia Muniz | Romualdo Peixoto |

Mercado Central: Custódia Ximenes (escrivã), Higino Portela (fiscal da Província, posto pela Casa Studart), Ubaldo Linhares (pregoeiro), Agostinho Batista (penhorista), Luzia Girão (rezadeira) e Zabé Rangel (jornaleira). Os culpados humanos dos graus 5 e o sacristão da capelinha do Mercado ficam por cargo; o pacote de cada região dá os nomes.

### Termos novos

| Termo | O que é |
| --- | --- |
| Mestre andarilho | Mestre de grau 1 de cada ofício, que roda o circuito das feiras |
| Carta de Oficial | Documento do grau 2, selado no Cartório, com o selo da Casa Studart |
| Firma | Nome e marca de oficina do artesão, registrados no Livro de Firmas; vão nos itens |
| Livro de Firmas | O registro do Cartório com todas as firmas de artesão da Província |
| Lacre de Lume | Lacre do Cartório que só abre para o dono do item |
| Obra de Casa | Quest do grau 4: a encomenda de uma Casa, com receita de pecado ou de virtude |
| Obra de Herança | Quest aberta no grau 5, na região da Casa, em que um de cinco ofícios (Afinador, Mineiro, Armeiro, Seleiro, Cordelista) desperta, resgata, recalibra, recompõe ou completa uma Herança; Ferreiro e Joalheiro são molde |
| Réplica | Cópia de Herança feita pelo Joalheiro, só com aparência |
| Obra-prima | A peça da Lendária, vinculada, com o nome do artesão |
| Corporações | As 13 confrarias, irmandades e grêmios de ofício do mapa dos ofícios (seção 1) |
| Cordel de Feito | Cordel que a feira imprime sobre uma escolha do jogador |
| Índice de Folhetos | A lista de folhetos proibidos do Santo Ofício |
| Expresso dos Penhores | As diligências da Casa de Penhor entre as filiais; explica a viagem rápida |
| Resgate de Penhor | Quest repetível: achar o dono de uma peça esquecida na Casa de Penhor |
| Pique | O papelão furado que guia a renda de bilro (termo real) |
| Pedra-de-chuva | A pedra da gruta da Chapada onde chove por dentro |
