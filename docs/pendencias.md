# Pendências

Perguntas que só o Ulisses pode responder e trabalho que está bloqueado. Quando uma pergunta for respondida, mova a resposta para [decisoes.md](decisoes.md) e risque ou apague a linha aqui.

Atualizado em 2 de dezembro de 2026.

## Bloqueios

| O quê | Por quê | O que destrava |
| --- | --- | --- |
| Publicar a demo no GitHub (push + pull request) | O push da branch `claude/project-thread-kr6pd5` falhou com 403: o Claude GitHub App não tem acesso ao repositório | Instalar o Claude GitHub App no repositório `tiUlisses/Project-Einhenjar`, ou o Ulisses fazer o push da pasta local |
| Versão web da demo no ar | Depende do push acima | Ligar uma vez: GitHub > Settings > Pages > Source = "GitHub Actions" |

## Mundo e lore

- [ ] As 7 Casas (Studart/Fortaleza/Avareza, Queiroz/Quixadá/Gula, Caminha/Aracati/Luxúria, Barroso/Baturité/Inveja, Alencar/Crato/Soberba, Feitosa/Tauá/Ira, Frota/Sobral/Preguiça) estão boas? Trocar algum sobrenome?
- [ ] Nomes de coronéis, herdeiros, deuses e regiões da v0.2 são propostas; nenhum foi aprovado um a um.
- [ ] Povos originários: incluir como povos com terras e facções próprias? Se sim, com consultoria cultural.
- [ ] Nome do jogo: continua Einhenhar Saga, agora referindo-se aos guerreiros dos deuses?
- [ ] Leitura sensível (pessoas negras e historiadores) antes de escrever os diálogos da Terra da Luz.
- [ ] Roadmap narrativo: as 5 fases, a ordem de produção e os marcos estão aprovados? Ver [roadmap-narrativo.md](roadmap-narrativo.md).
- [ ] Acesso antecipado: o triângulo inicial (Fortaleza, Quixadá e Aracati) vira um acesso antecipado? Decidir no marco M3 do [roadmap](roadmap-narrativo.md).
- [ ] Nome "Heranças" para os artefatos de poder das Casas, e quantas por Casa (proposta: de 3 a 5). Detalhe em [facções e reputação](lore/faccoes-e-reputacao.md).
- [ ] Os dons de sangue das 7 Casas (nomes e como cada pecado os corrompeu) e os Ferros como Herança principal de cada Casa: servem? Detalhe em [cronologia e cosmologia](lore/cronologia-e-cosmologia.md), seção 5.

## Etapa 1: Fundações narrativas

Perguntas dos 8 documentos da Etapa 1 do [roadmap narrativo](roadmap-narrativo.md). Tudo neles é proposta. As respostas formam o portão M1, que abre a Fase 2 (Fortaleza). As perguntas que aparecem em mais de um documento estão juntas no primeiro bloco.

### Perguntas que cruzam documentos

- [ ] **Heranças e suas regras:** servem as 29 Heranças, os dois estados (limpa e torta) e as rotas para conseguir uma (roubo, favor da virtude, resgate de um Faminto, ofício de grau 5, desafio, paga e achado)? E a Herança vinculada: presa ao personagem, sem troca nem venda no hub, sem penhor e sem compra por réis? Ver [facções e reputação](lore/faccoes-e-reputacao.md) e [arquitetura de quests](design/arquitetura-de-quests.md).
- [ ] **Heranças e ofícios:** no grau 5, cinco ofícios abrem uma Obra de Herança na região da Casa, separada da Lendária: o Afinador desperta, o Mineiro resgata, o Armeiro recalibra, o Seleiro recompõe e o Cordelista completa. A Agulha (Pescador) e o Herbário (Rezadeira) vêm dentro da Lendária da mesma região. Ferreiro e Joalheiro ficam só como molde. Nenhum ofício cria uma Herança nem toca um Ferro, e a réplica do Joalheiro pode ser vendida por réis como cosmético. Aprova? Ver [questlines de ofícios](design/oficios-questlines.md) e [atlas do Ceará](lore/atlas-do-ceara.md).
- [ ] **Coop nas quests de história:** o [rede.md](rede.md) bloqueia as quests de história inteiras no coop. A proposta abre as etapas de combate (masmorra, defesa, chefe, Corpo de Faminto) aos visitantes, com cenas e escolhas só do dono. O visitante leva XP, drop, folhetos, materiais e metade da reputação dos contratos em grupo; os contratos de caça dele contam no mundo dele; nunca leva Herança nem Balança. O hub fica fora de toda Balança, como feira franca. Aprova? Ver [arquitetura de quests](design/arquitetura-de-quests.md) e [facções e reputação](lore/faccoes-e-reputacao.md). Responde também à pergunta de Rede sobre o que o visitante leva para casa.

### [Cronologia e cosmologia](lore/cronologia-e-cosmologia.md)

- [ ] **Quem pode despertar:** o dom pode acordar em qualquer pessoa que viva no Ceará, nascida aqui ou não, para nunca virar marca de origem. Serve?
- [ ] **Povos originários e os Einhenhar:** até a decisão sobre povos originários, o jogo não diz de que povo eram os Einhenhar, e pinturas rupestres reais não servem de registro do Crepúsculo (isso muda a ponte do Piauí). Concorda? E os Ferros nasceram como selos de Brannok e só viraram ferro de gado com os fundadores coloniais?
- [ ] **Bárbara na camada secreta:** a profetisa lendária não participa da Partilha e tenta impedi-la; foi a Casa Alencar que juntou os nomes. Aprova?
- [ ] **Âncoras e virtudes:** servem as sete âncoras (livro-caixa, cadeado, véu, luneta, coroa, camisa de sangue, relógio)? E a regra de que só um ato da virtude da Casa quebra uma âncora?
- [ ] **Datas:** podem ficar 1817 (primeiro Lume numa caldeira), 1819 (carta régia da Real Companhia), 1826 (primeiro tocado) e o Santo Ofício do Ceará mantido depois de 1821?
- [ ] **O eclipse em Sobral:** acontece no mundo de cada jogador quando ele junta as pistas, ou numa data fixa, igual para todos, como evento do mundo?

### [Protagonista e origens](lore/protagonista-e-origens.md)

- [ ] **Origens:** as 8 origens servem? Cortar ou trocar alguma? A origem Gente do Rosário entra agora, com leitura sensível antes de qualquer diálogo, ou fica para depois?
- [ ] **Prova de Ofício:** quatro alunos despertando juntos (um preso, uma contratada pelos Studart, um fugido) abrem o jogo mostrando que o Desperto é um entre muitos. Aprova?
- [ ] **Gancho pessoal:** o nome do protagonista aparece na página arrancada do Cobrador, por causa da promissória da Caixa de Mérito Studart. Aprova?
- [ ] **Voz:** protagonista sem voz falada, com opções escritas e só gritos em combate. Aprova?
- [ ] **Tratamento:** "ele" e "ela" no lançamento. Quer também uma forma neutra?
- [ ] **Coop e hub no prólogo:** abrem só no fim do prólogo, no nível 5. Aprova?

### [Facções e reputação](lore/faccoes-e-reputacao.md)

Heranças e coop estão no primeiro bloco.

- [ ] **Níveis de reputação:** servem os sete nomes, de Jurado a Compadre, e o rito de compadrio no topo?
- [ ] **Balança:** aprova a escala de −10 a +10, lida uma vez no fim do arco de desfecho? E o terceiro no meio, com a Posse como pior desfecho?
- [ ] **Terceiros:** servem os dois candidatos de cada Casa (seção 5)?
- [ ] **Virtude fora da família:** na Caminha e na Alencar, a virtude da bíblia é um grupo. Um membro da Casa fala por ela no desfecho (Matias Caminha, Dona Florência de Alencar), ou o mando passa ao próprio grupo?

### [Arquitetura de quests](design/arquitetura-de-quests.md)

Heranças e coop estão no primeiro bloco.

- [ ] **Escalonamento:** todas as regiões escalonam do 5 ao 50, com faixa sugerida só de ritmo e sem trava de nível fora das jornadas de classe. Serve?
- [ ] **Escolhas definitivas:** uma escolha central não se desfaz naquele mundo; para ver o outro lado, só com outro personagem. Serve, ou quer algum jeito de refazer?
- [ ] **Fio de fundo:** a parte "A Chuva Presa" da Crônica aparece com 3 pistas, e as quests do fio abrem com metade das pistas. Serve?
- [ ] **Culpado humano:** matar o culpado nunca fecha a porta do Faminto; abre a da Ira. Vale como regra para todas as regiões?

### [Guia de voz e nomes](lore/guia-de-voz-e-nomes.md)

- [ ] **Dinheiro na interface:** a notação de época (1$000 e 1:000$000) fica só nos papéis do mundo, e a interface mostra "1.000 réis". Serve?
- [ ] **Pesos e medidas:** légua, libra e arroba no texto e na interface, com o quilo só como palavra de raiva no Quebra-Quilos. Serve?
- [ ] **Redenção:** a vila se chama Acarape até a Terra da Luz 5, como na história real, e muda de nome no mapa quando se liberta. Pode?
- [ ] **Colisão de nomes:** Bento Queiroz e Benício Caminha começam com o mesmo som. Trocar um deles enquanto os nomes ainda são proposta? Ligada à pergunta sobre os nomes de coronéis, em Mundo e lore.
- [ ] **Regionalismo:** o "tu" com o verbo na terceira pessoa ("tu vai?") pode aparecer na boca do povo, com moderação, ou o texto fica todo na norma?
- [ ] **Kaatri:** o nome lembra "caatinga" (do tupi caá). Mantém ou troca antes da consultoria sobre povos originários?

### [Ofícios: questlines e mestres](design/oficios-questlines.md)

Heranças e ofícios estão no primeiro bloco.

- [ ] **Mestres andarilhos no grau 1:** um mestre por ofício que roda as feiras e aparece na primeira vila onde o jogador procura o ofício. Serve, ou prefere um mestre fixo em cada vila?
- [ ] **Obra de Casa no grau 4:** a escolha fecha a receita oposta daquela Casa naquele ofício, e só a primeira Obra de cada Casa move a Balança. Ok?
- [ ] **Grau 5:** 7 ofícios com um Faminto e 6 com um Antigo, na distribuição do mapa dos ofícios. Serve? Em especial Joalheiro com O Coroado e Cordelista com O Cobrador.
- [ ] **Cordel de Feito:** a feira imprime um cordel sobre cada escolha central do jogador, com versão que muda conforme a escolha. Entra como sistema? Custa texto em todas as regiões.
- [ ] **Cartório:** instituição da Província, que cobra a taxa de 5%, com um fiscal posto pela Casa Studart na porta. Serve?

### [Jornadas de classe](lore/jornadas-de-classe.md)

- [ ] **Formatura em duas partes:** a carta de ofício sai no fim do prólogo com o verso em branco, e a "última lição", entre os níveis 5 e 10, assina o verso. Serve, ou a formatura fica toda no prólogo?
- [ ] **Errante e Cantador fora do lugar óbvio:** Errante nas estradas do Norte, de Sobral à Ibiapaba; Cantador nas feiras do Jaguaribe e em Aracati. Assim toda região tem jornada. Aprova?
- [ ] **Juramento do Cavaleiro:** o Cavaleiro jura ao coronel ou à virtude da Casa, com o mesmo bônus de estandarte, e o General se forma no quartel da Casa jurada, com uma variante por Casa. Serve?
- [ ] **Kit do Atirador:** Tiro de Rolamento no Pistoleiro, como na bíblia, e Leque de Chumbo na base; a demo segue com o kit do Pistoleiro. Serve, ou o Tiro de Rolamento vira habilidade da base?
- [ ] **Profano:** poder da Chaga do Sem-Nome, pago com a própria vida e nunca por pacto; a jornada nunca deixa o jogador assinar. Aprova esse limite para a linha impura?
- [ ] **Serviços:** Têmpera, Afinação Plena, Benzimento e Calibragem abrem na formatura, e Cantoria na linha do Cantador. Serve? Ligada à pergunta "Serviços das classes", em Ofícios.

### [Atlas do Ceará](lore/atlas-do-ceara.md)

Heranças de ofício estão no primeiro bloco.

- [ ] **Lacunas da bíblia:** a parte de Aracati da Terra da Luz 4 vale como a histórica do Litoral Leste, e um eco sem número em Camocim como o passo do Norte? Ou prefere eventos novos?
- [ ] **A Linha do Lume:** o trem de Fortaleza a Quixeramobim vira a espinha do mapa. Serve?
- [ ] **Arcos da Casa:** aprova os sete arcos-espinha, de A Outra Assinatura (Fortaleza) a A Cidade que Dorme (Norte)? E que Caminha, Alencar e Frota cheguem ao Pacto no arco, pela mão do coronel?
- [ ] **Culpados repetidos:** no Cariri, nos Inhamuns e no Norte, o coronel é culpado do arco da Casa e da histórica. Serve, ou quer um culpado próprio em cada histórica?
- [ ] **Bestiário do Norte:** servem o Lagarto-do-Meio-Dia, o Vigia da Duna, a Suçuarana-Velha e Os Adormecidos?

## Prólogo das escolas (2026-12-02)

Perguntas do prólogo do Espadachim, do Mago, do Arqueiro e do Acólito, escrito como variantes do prólogo do Atirador. Tudo é proposta, e o jogo já usa a proposta enquanto a resposta não vem. Detalhe na seção 9 do [prólogo jogável](design/prologo.md).

### Todas as escolas

- [ ] **Mapa de cada escola:** as cinco usam o mapa provisório da Escola de Tiro (quartel e campo de tiro nas dunas), mas as falas descrevem o pátio de armas junto ao forte, o pátio de ensaio sob as chaminés, o curral da feira e o claustro perto da Sé. Fazer um mapa próprio para cada escola? Enquanto isso, fica o mapa comum.
- [ ] **Um rosto para Damiana:** pela decisão do anime compacto, Damiana e Esméria vão ganhar folha e retrato próprios no lugar das folhas de jogador que usam hoje, que as deixam iguais a quem escolhe o mesmo cabelo e a mesma roupa. Damiana mantém o mesmo rosto e o mesmo cabelo nas cinco escolas, e só a roupa e a arma mudam? Enquanto isso, ficam as folhas da classe.
- [ ] **Pólvora da festa:** na Prova, Querino fala em "bandeirola, banda e pólvora" (os fogos da festa), e a fala ficou igual nas cinco escolas. Serve? Enquanto isso, fica igual.
- [ ] **Crispim e Crispim Cavalcante:** o aluno do Pouso que foge no prólogo e o cordelista de Quixadá do atlas têm o mesmo prenome. São a mesma pessoa, anos depois? Enquanto isso, são dois; se forem um só, a folha do aluno vira a base da do mestre de ofício.
- [ ] **Ordem da arte dos NPCs:** o [pedido dos NPCs](arte/pedidos/npcs.md) põe primeiro quem fala mais (os cinco mestres), mas Damiana está nas cinco campanhas e é a única que fica igual ao jogador. Produzir Damiana junto com os mestres? Enquanto isso, a fila segue o número de falas.

### Espadachim (Academia de Armas do Império)

- [ ] **Voz do Major Olegário Guedes:** imperativo formal ("execute", "volte", "marche"), o relatório e o Império como tiques, nunca fala em réis, chama de "aluno" antes da chuva e de "cadete" depois. Aprova? Enquanto isso, é a voz usada.
- [ ] **Caixa de Mérito:** na Academia, ela pagou "matrícula, farda e espada". Serve? Enquanto isso, é o texto da promissória, da abertura, de Damiana e da página do Cobrador.
- [ ] **Recado de Joana:** o menino do Mucuripe passa pela sentinela com o cesto de peixe da cozinha do quartel e diz o recado de boca. Ou o recado deve vir escrito, escondido no peixe? Enquanto isso, vem de boca; o bilhete pediria variante em mais duas respostas do menino.
- [ ] **Reação do Major:** ele protege o cadete da Sé ("cadete da Academia responde ao Império"), deixa uma farda de cadete nova no catre, proíbe o cais e escreve ao Presidente da Província, e o Desperto foge por uma pedra solta da muralha. Na saída, entrega a carta e diz que assina o verso na formatura, diante do Presidente, o que liga com A Parada e com a pergunta "Formatura em duas partes". Aprova? Enquanto isso, é o que o jogo mostra.
- [ ] **Dois majores:** "o Major" Olegário Guedes divide o posto com o Major Tomé Monte, dos Inhamuns ([facções e reputação](lore/faccoes-e-reputacao.md)). Trocar um dos postos? Enquanto isso, ficam os dois, que hoje não se cruzam.

### Mago (Escola de Ciências Arcanas)

- [ ] **Voz da Lente Vicência Lacerda:** "você" com imperativo formal, a colega chamada de "Rabelo", tudo medido, pesado e anotado, as palavras memória, cadeira e amostra, o tique "eu anoto", e nunca "não sei" nem desculpa (a desculpa é de Olímpia). Aprova? Enquanto isso, é a voz usada.
- [ ] **Uniforme e dívida:** o aluno usa guarda-pó no lugar da farda, e a Caixa de Mérito pagou "matrícula, guarda-pó e Lume de treino". Serve? Enquanto isso, é o texto da promissória, da abertura, de Damiana e da página do Cobrador.
- [ ] **A Lente diante da Sé:** ela responde que "o Gabinete não guarda tocado; guarda espécime" e marca o Desperto no livro de presença. É proteção por interesse, não vista grossa. Aprova? Enquanto isso, é a postura dela.
- [ ] **Escola e laboratório:** `data/escolas.json` põe a Escola "no prédio do Gabinete", e o abrigo "gabinete" leva ao laboratório de Olímpia, que a narração neutra também chama de "porta do Gabinete". São dois prédios? Enquanto isso, as falas do Mago separam a Escola, sob as chaminés de ensaio, do laboratório da medidora; se forem dois, o `no_portao` do Mago passa a ser algo como "na porta da Escola, sob as chaminés".
- [ ] **Fatos novos leves:** a Lente conhece o Autômato da Prova por dentro, cita o secretário perpétuo do Gabinete só pelo cargo e, depois da greve, diz que o nome do Desperto na memória "decidimos na formatura", o que prepara a escolha `formatura_mago_medida` sem fazê-la por ele. Servem? Enquanto isso, ficam.
- [ ] **Damiana de brasa:** na Prova, Damiana passou com "três brasas nas costas da máquina", isto é, ela também usa a Brasa de Caldeira. Serve? Enquanto isso, fica.

### Arqueiro (Pouso da Liga dos Mateiros e Vaqueiros)

- [ ] **Voz do Mestre Tibúrcio Nogueira:** fala curta de vaqueiro, o tempo medido pelo sol ("dois palmos de sol") e o caminho pelo rastro, o Autômato chamado de barbatão, nenhuma pergunta e nenhum medo confessado, só "Não gosto disso aí". Aprova? Enquanto isso, é a voz usada.
- [ ] **O "tu" de Tibúrcio:** ele trata o aluno por "tu" com o verbo na terceira pessoa ("tu vai"). Isso depende da pergunta **Regionalismo**, no bloco do guia de voz, que fala da boca do povo; vale também para um mestre de escola? Enquanto isso, ele usa o "tu"; se a resposta for a norma, as falas dele passam para "você".
- [ ] **Esméria:** nome novo (da lista do guia de voz) para a aluna da Escola de Tiro que, no Arqueiro, toma o lugar de Crispim, que é do Pouso, como quarto serenado. Ela é a fugida e conta tudo. Aprova o nome e a troca de "o fugido" para "a fugida"? Enquanto isso, é ela.
- [ ] **Tangerino:** o recado de Joana vem de boca por um tangerino sem nome, no lugar do menino do Mucuripe, porque "em tangerino ninguém repara". Serve? Enquanto isso, é ele.
- [ ] **Fatos novos do Pouso:** a Caixa de Mérito pagou "matrícula, arco e flechas"; os alunos dormem em catre no galpão e não há chamada; o Mestre trança corda de caroá e assina "com letra de quem aprendeu tarde"; a carta de ofício leva o selo da Liga em cera; a moradora do bairro leva queixa ao Mestre na feira; e o recado ao fiscal Higino vai de boca. Servem? Enquanto isso, ficam.

### Acólito (Seminário da Província)

- [ ] **Romão:** nome novo para o aluno da Escola de Tiro que, no Acólito, é o preso no lugar de Macário, que é do Seminário. É rapaz porque a manchete da manhã diz "um foi recolhido à Sé". Aprova o nome? Enquanto isso, é ele.
- [ ] **Caixa de Mérito:** no Seminário, ela pagou "matrícula, hábito e velas", e o bordão fica de fora. Serve? Enquanto isso, é o texto da promissória, da abertura, de Damiana e da página do Cobrador.
- [ ] **Recado na cera:** o menino do Mucuripe entrega na portaria um maço de velas da irmandade, o recado vem riscado a prego na vela do meio, e o Padre-mestre derrete a vela depois de lido. Serve? Enquanto isso, é assim.
- [ ] **Voz do Padre-mestre Pacífico Teles:** manso e prático, mede o tempo em reza, nunca diz "tocado" nem "serenado", não mente mas cala ou diz meia verdade e pede perdão ("Deus me perdoe a letra"). A pista de que ele sabe demais é um livro que a Sé guarda trancado. Fica nesse ponto? Enquanto isso, é a voz usada.
- [ ] **O hábito também consta:** na noite dos tocados, Venâncio Sá acrescenta "O hábito do Seminário também", para mostrar que o Seminário esconde o aluno, mas não o tira do rol. Serve? Enquanto isso, fica.

## Kits das classes (2026-12-02)

As cinco árvores inteiras (base, linhas e especializações) ganharam código, com a arte provisória do Codex. Os números e as mecânicas que não vêm da bíblia são proposta, e o jogo já usa a proposta enquanto a resposta não vem. Detalhe na seção 6 de [personagem e progressão](design/personagem-e-progressao.md); o que falta desenhar está em [arte/pedidos/](arte/pedidos/README.md).

### Todas as classes

- [ ] **Equilíbrio do básico** (nível 35, um alvo, medido no teste dos kits): Espadachim uns 17% abaixo do Atirador na rotação; Arqueiro de 1,1 a 1,4 vez o Atirador, parado; Mago perto de 1,9 vez no sustentado, porque a Fagulha quase não gasta Mana; Acólito uns 65% em alvo único e perto do Atirador em grupo (é suporte). Alavancas simples: Talho 32/32/40; Fagulha a 5 de Mana ou volta de 7 por segundo. Mexer agora ou esperar o teste jogando? Enquanto isso, ficam os números do Codex.
- [ ] **Recurso fora da luta:** Fôlego e Graça voltam sozinhos só fora da luta (3 a 4 s sem dano), para o treino da escola não travar sem recurso. Na luta, o Fôlego vem dos golpes e a Graça da reza. Aprova? Enquanto isso, é assim.

### Espadachim

- [ ] **Broquel no R:** segurar ergue o broquel (50% menos dano de frente); golpe na zona dourada é aparado e atordoa; soltar na zona dá uma resposta de +50% no próximo Talho, uma a cada 2,5 s. Aprova?
- [ ] **Técnicas sem custo:** Têmpera, Toque de Corneta, Estandarte Fincado, Aparo de Sabre, Desafio de Honra, Teimosia e as variantes do Espaço só têm recarga. Serve?
- [ ] **Têmpera de Campo** escala com o poder de Lume (INT), numa classe de FOR e VIT. Mantém ou passa a escalar com o corpo?
- [ ] **Estandarte Jurado:** um bônus por Casa (Studart Fôlego, Queiroz escudo que volta, Caminha defesa, Barroso crítico, Alencar dano das habilidades, Feitosa dano do Talho, Frota recargas). Serve?
- [ ] **Troca de Guarda:** a arma troca sozinha conforme a habilidade usada, sem tecla própria. Serve?

### Mago

- [ ] **Ignição:** a Ignição do Codex virou a Brasa de Caldeira segurada, e o nome Ignição sumiu da árvore. Serve?
- [ ] **Afinado:** o bônus do Diapasão vale para o feitiço inteiro (todo o canal do Raio, os 10 s do Lampião, todos os raios da Trovoada). Proposta: valer só nos 2 primeiros segundos. Muda? Enquanto isso, vale o feitiço inteiro.
- [ ] **Lampião de Esquina:** no grau 3 fica aceso o tempo todo (10 s de duração e 10 s de recarga) e não é alvo dos inimigos. Baixar a duração para 6, 7 e 8 s, ou dar vida a ele, como às invocações do Maquinista? E o nome fica Lampião ou Candeeiro?
- [ ] **Bruxo:** o nome da especialização vem da bíblia. Procurar um termo mais regional?
- [ ] **Dona Rita:** o Benzedor de Guerra aprende a reza com uma benzedeira fictícia do folclore popular, sem ligação com religião viva. Confirma?

### Arqueiro

- [ ] **Básico sem recarga:** 22 por flecha a cada 0,33 s, mais forte que o Atirador enquanto o Arqueiro fica parado. É o preço de ficar parado, ou baixar para a mesma faixa?
- [ ] **Falas novas do mestre do Pouso:** as falas da recarga e da habilidade no treino passaram a falar só da corda esticada e do Foco parado, como o kit faz. Aprova o texto?
- [ ] **Vigia da Pedra e Sela de Campeio:** esperam o mapa marcar pontos altos e lugares fechados, e o Aboiador espera um sistema de montaria. Entram quando? Enquanto isso, valem só os bônus sem montaria.

### Acólito

- [ ] **Básico de bordão:** corpo a corpo, com a luz votiva saindo só na estocada do segundo golpe. Ou a luz em todo clique?
- [ ] **Quem é assombração:** a luz da vela, o incenso e a água benta ferem mais o Fuliginoso e o Devedor; o Cobrador, que é Faminto, fica de fora. O Devedor é mesmo um morto?
- [ ] **Leitura sensível do Profano:** paga as técnicas com a própria vida e abre a "Chaga" no braço, e vem de uma capela de penitentes do Cariri, tradição católica viva. A arte pedida não mostra corte, sangue nem flagelação, e a irmandade nunca é vilã. Serve, ou mudar nomes como "Sangue Próprio" e "Chaga"? Vale rever junto o inimigo "Penitente tomado" da bíblia antes do N3.
- [ ] **Objetos de fé em combate:** sino, turíbulo, escapulário, vela e água benta, usados com respeito, e a luz só fere mortos e assombrações. "Juízo Final" como nome de soco serve?
- [ ] **Pico do Juízo Final:** 515 num alvo e 258 na onda, mais de 2,5 vezes a melhor ativa da base, com 27 a 30 s de recarga. Mantém?

### Atirador

- [ ] **Armadura a vapor:** é a técnica mais forte da árvore junto com o Duelo ao Sol, e as outras técnicas continuam liberadas dentro dela. Bloquear as ativas de tiro na armadura?
- [ ] **Leques:** Rajada de Beco com leque de 6° e escopeta com 70% do dano e leque de 9° são calibração nova. Servem?

## Status, inventário e equipamentos (2026-12-02)

Tudo proposta, já jogável. Detalhe em [status e equipamentos](design/status-e-equipamentos.md), nas [vertentes de cada classe](design/vertentes/) e nos pedidos de arte [equipamentos.md](arte/pedidos/equipamentos.md) e [itens.md](arte/pedidos/itens.md). Enquanto não houver resposta, o jogo usa a proposta.

### Números e fórmulas

- [ ] **Atributos até o 99:** 3 pontos por nível, mais 1 a cada 5 níveis, somam 1.244 do 2 ao 99, e levar um atributo de 1 a 99 custa 628. Dá para fechar dois atributos no 99, perto do Ragnarok. Serve?
- [ ] **Classificações dos itens** (Crítico, Celeridade, Maestria, Versatilidade, Vampirismo, Passo e Tenacidade): 10 pontos dão 10% no nível 1, 3,4% no 20 e 0,9% no 99, como no WoW (o item do nível certo rende parecido e o item velho perde valor), com retorno decrescente acima de 30%. Os nomes servem?
- [ ] **Defesa:** armadura contra golpe físico com teto de 75%, resistência contra Lume e teto total de 85% somando VIT, versatilidade e mitigação. Os tetos servem?
- [ ] **Regeneração:** a cada 5 s volta 0,5% da vida máxima mais 0,2 por ponto de VIT; 5 vezes mais fora de luta (5 s sem causar nem levar dano) e, fora de luta, o dobro sentado. Serve, ou só fora de luta?
- [ ] **Resistência a estados:** cada estado tem uma categoria ligada a um atributo (VIT contra atordoar e contra dano contínuo, AGI contra lentidão, INT contra cegueira e medo); a SOR e a Tenacidade somam; teto de 80%. Serve?
- [ ] **Inimigos acima do nível:** cada nível acima do nível base dá +12% de vida e +10% de dano. Na demo eles ficam no nível base.

### Equipamento

- [x] **Aparência de equipamentos.** A personalização visível concentra-se em topo, rosto e pescoço. A roupa-base identifica a escola. [Decisão do piloto](decisoes.md#arte)
- [ ] **Raridades e opções:** Comum, Incomum, Raro, Épico e Lendário, com 0 a 4 opções sorteadas e no máximo 1 a 4 encaixes de cordel, conforme a raridade. Serve?
- [ ] **Refino sem quebra:** a falha nunca quebra a peça; a partir do +11 a falha volta 1 nível, e a Persistência garante o sucesso depois de algumas falhas. Teto de +7 na fase 1 e +15 no fim. Responde a pergunta do refino em "Ofícios" abaixo?
- [ ] **Bolsa:** 120 peças de equipamento; o resto (consumíveis, materiais, cordéis) empilha sem limite. Serve?
- [ ] **Barra de itens:** teclas 1 a 4, com a Garrafada no 1. Serve?

### Catálogo de equipamentos e conjuntos

- [ ] **Armas de duas mãos:** valem ×1,35 do ataque de uma arma de uma mão (o cajado do nível 18 dá +49% de dano e o arco, +47%, contra uns +35% das armas de uma mão). Mantém, ou baixa para ×1,2?
- [ ] **Couraça:** o conjunto inteiro de couraça segura 13% contra um atacante do nível 20 (17% com o broquel), abaixo da meta de 15%. Sobe o peso da couraça no orçamento?
- [ ] **Lendários de chefe:** o Relógio de bolso adiantado cai do Cobrador; os outros dois, do Gigante de Quixadá e do Boi encantado dos Inhamuns (chefes de regiões futuras). Servem?
- [ ] **Origens dos itens:** o forte soterrado nas dunas, o Cariri, o litoral, os Inhamuns e Fortaleza. Servem?
- [ ] **Lojas com reputação:** a Liga Operária vende a quem é "Conhecido", e a Liga dos Mateiros e Vaqueiros a quem é "De confiança". Ficam assim?
- [ ] **Lenço de jangadeiro** como presente da missão da greve. Serve?
- [ ] **Aljava e polvarinho com arma de duas mãos:** a proposta deixa a aljava ir com o arco e o polvarinho com o bacamarte e o rifle, como a munição do Ragnarok. As outras mãos secundárias (broquel, grimório, terço) saem com arma de duas mãos. Serve?
- [ ] **Conjuntos espalhados** pelos níveis 2 a 19, cada um num trecho. Ou prefere conjuntos de um nível só?

### Cordéis, consumíveis e drops

- [ ] **Cordel do Cobrador na demo:** cai com 5%, então quase ninguém o vê na única luta. Garantir o cordel na primeira vitória (recompensa de missão) e deixar 5% nas repetições?
- [ ] **Folhetos na greve:** com 18% de chance a greve rende uns 2 folhetos de capanga, e imprimir pede 5. Subir a chance na demo para dar para imprimir um cordel?
- [ ] **Criaturas da fase 1 com cordel e drop:** Filho-de-Pedra, Cabra-Cabriola, Afogado sem sombra, alma de botija e lobisomem servem? Ficaram de fora a Sereia de Ysmera (lembra Iemanjá) e a Caipora (pode ser aliada). Elas ainda não estão no combate nem têm arte; proposta de nível e família: Filho-de-Pedra ~10 (fuligem), Cabra-Cabriola ~10 (bicho), Afogado ~12 (assombração), alma de botija variável (assombração) e lobisomem ~16, elite (bicho).
- [ ] **Uma comida por vez:** hoje a comida nova substitui a anterior (como o "bem alimentado" do WoW). Ou deixar somar?
- [ ] **Estados sem código:** medo, encanto e sono já têm resistência e a água benta os tira, mas o combate ainda não os aplica. Entram com o bestiário da fase 1?

### Árvores e supremas

- [ ] **Vertentes:** abrem no nível 5, dão 1 ponto de talento por nível (16 até o 20), separados dos pontos de habilidade, e a troca é de graça nesta fase. No jogo, a troca passa a custar (como a redistribuição de atributos)?
- [ ] **Suprema na tecla Z**, no nível 20, uma por vertente, com recarga de 90 a 120 s. O GDD punha a suprema no T. Serve a tecla Z?
- [ ] **A vertente prepara, mas não prende:** um Acólito de mão pesada pode escolher o Capelão no nível 30. Ou a vertente deve travar a linha?


### Vertentes de cada classe

As perguntas completas estão no fim de cada documento em [vertentes/](design/vertentes/). Enquanto não houver resposta, vale a proposta.

- [ ] **Interface:** a ordem das abas fica Atributos (P), Habilidades (K), Vertente, Status e Inventário (I)? Vertente e Status não têm tecla própria.
- [ ] **Nomes de todas as vertentes, maestrias, talentos e supremas** (Mago: Fornalha e Esgrima de Lume; Arqueiro: Tocaia e Voz de Feira; Atirador: Gatilho Ligeiro e Chumbo Grosso; Acólito: Penitência, Esconjuro e Misericórdia; Espadachim: Guarda do Forte e Ponta e Fio, com as supremas Pedra e Cal e Fio da Navalha). Servem?
- [ ] **Quantas vertentes por classe:** Mago, Arqueiro e Atirador têm duas; o Acólito tem três (a Misericórdia, de cura). Falta uma de controle para o Mago (o Bruxo, com a suprema "Lacre de Cartório", espera o estado "calado"), uma do "bicho" para o Arqueiro (espera a montaria) e uma de caça ou de engenhoca para o Atirador. Fazer agora ou esperar?
- [ ] **Suprema com custo:** as do Mago gastam Mana (40 e 30) e gastam o afinado do Diapasão (até ×1,9). Ficam só com a recarga?
- [ ] **Talentos que só valem na linha certa** (Manômetro e Roda de Amolador do Mago; Nó de Vaqueiro e Rojão de Viola do Arqueiro). Ou todo talento deve valer igual em qualquer linha?
- [ ] **Mago:** do nível 5 ao 9 a Esgrima de Lume luta sem lâmina (Válvula de Escape e Estalo Galvânico). Serve? E a DES, que quase não faz nada no Mago, passa a acelerar a carga dos feitiços segurados?
- [ ] **Arqueiro:** a maestria da Voz de Feira aumenta a duração dos controles (ou mitigação, ou cura)? A roda do Pé de Parede fica fixa no chão ou segue o Arqueiro?
- [ ] **Atirador:** o Tiro de Misericórdia da Rua Varrida mira quem tem menos vida (ou o mais forte, ou o mais perto do mouse)? As cargas do Fogo na Pedreira vêm das pedreiras de Lume da Real Companhia (liga a vertente ao dilema do Maquinista) ou só da pólvora de festa do Crato? A maestria de dano crítico com coeficiente 2 pode? O talento O Próximo também adianta a recarga da suprema?
- [ ] **Espadachim:** fica com duas vertentes, ou entra uma terceira de "luta longa" para o Sobrevivente (vida baixa, roubo de vida)? A muralha da Pedra e Cal cai para o lado do mouse ou em círculo, sem mirar? As supremas ficam ininterruptas depois do preparo, como as do Lost Ark (vale para todas as classes)? A maestria da Ponta e Fio fica em dano crítico ou em dano físico?
- [ ] **Acólito:** o Bordão de Jucá faz os golpes de corpo usarem o maior entre corpo a corpo e fé, para dar uso à FOR. Aprova, ou a classe toda fica na INT? "Ofício de Trevas" (rito da Semana Santa) passa na leitura sensível? A alternativa é "Matraca". Os Famintos sofrem o exorcismo inteiro do Breviário Gasto (hoje, metade)? Os bônus de dano de fé também sobem as curas: mantém, ou a cura ganha um poder separado?

### Camadas visuais dos equipamentos

- [ ] **Arma sempre à mostra, como no Ragnarok, ou só em punho?** O formato já aceita uma bainha nas costas quando a arma está guardada.
- [ ] **Aljava, polvarinho e terço saem das folhas do corpo** para virarem camadas sempre visíveis?
- [ ] **Folha `_maos` por classe:** o corpo segurando sem a arma desenhada, para a arma vir da camada (4 combinações × 5 classes). Aprova pedir ao Codex?
- [ ] **Validação da chapelaria.** Conferir se a aba da palha assenta na testa e se a flor acompanha a têmpora nos dois cortes de cabelo e ao girar no cais. Aprovar ou anotar a vista e a pose a corrigir antes de produzir novos modelos. [Guia da chapelaria](arte/chapelaria-piloto.md)

## Classes

- [ ] Nomes de todas as classes são provisórios (para o Capelão, outras opções: Romeiro, Sumo-Sacerdote).
- [ ] Trocas de classe nos níveis 10 e 30 ainda são suposição. O nível máximo foi decidido (99, em 2026-12-02): onde entram as classes depois do 30 (uma terceira troca perto do 60 ou do 70)?

## Design de sistemas (GDD v0.1)

- [ ] Plataformas além de PC e navegador (console, celular)?
- [ ] Tamanho da equipe e prazo.
- [ ] Testar no protótipo WASD + mouse contra clique para mover com QWER antes de fixar o padrão (a demo usa WASD + mouse).

## Ofícios, crafting, economia e cosméticos (tudo proposta)

Detalhe em [design/oficios-economia-v0.1.md](design/oficios-economia-v0.1.md), sincronizado com a versão online atual (13 ofícios e cordéis).

- [ ] Limite de ofícios: livre, ou no máximo 2 de produção por personagem?
- [ ] Refino que quebra o item como no RO, ou sem quebra (proposta)?
- [ ] Caixas aleatórias: nenhuma paga (proposta), ou com chances públicas e garantia?
- [ ] Cosméticos pagos vinculados à conta (proposta) ou vendáveis no Mercado por réis?
- [ ] Proporção dos personagens: humana "Regular" (doc de arte) ou semi-chibi com cabeça maior (doc de ofícios)?
- [ ] Modelo de negócio: gratuito com loja, ou pago com loja só de cosméticos?
- [ ] Nomes: Vinténs de Prata, cordel, folheto, Afinador de Lume, Persistência, Rancho, Mercado da Feira e os nomes dos 13 ofícios servem?
- [ ] Recorte de ofícios para a próxima demo (Armeiro e Pescador grau 1, refino até +7, 1 cordel do chefe O Cobrador, loja falsa): aprovado?
- [ ] 100% só com Mago: os últimos 10% de afinação ficam exclusivos de jogador Mago, sem NPC? Isso empurra o comércio, mas trava quem joga só sozinho.
- [ ] Reforjar destrói o item, sabendo que o Benzimento do Acólito protege? Ou a pior falha deve ser só perder a opção?
- [ ] Fusão: 1 escolha por fusão (opção, nível base ou aparência), ou levar tudo de uma vez?
- [ ] Serviços das classes: os 5 serviços fazem sentido? Faltam os de linhas específicas (ex.: Acólito impuro, Monge).

## Rede (antes da fase 1)

- [ ] Tamanho do grupo de coop: 4 como no Genshin, ou 5 para fechar com as 5 classes?
- [ ] O que o visitante leva para casa: só loot e XP, ou também conquistas e coleção? (Proposta da Etapa 1 no bloco "Coop nas quests de história", acima.)
- [ ] Mercado: só troca direta no hub, ou também casa de leilão assíncrona?
- [ ] Hospedagem: nuvem gerenciada (Heroic Labs) ou servidor próprio?

## Arte

- [ ] Conferir na página de cada asset as licenças não confirmadas (Isometric Hero and Creatures, Yar, packs da Screaming Brain) antes de baixar.
- [ ] Criar o arquivo CREDITS com os assets CC-BY desde o primeiro asset real.
- [ ] Bestiário, trajes de 1850, casario, igrejas e templos dos Antigos precisam de arte própria; definir quem faz.

## Jurídico

- [ ] Antes de qualquer lançamento pago: consultar um advogado de propriedade intelectual e registrar a marca.
