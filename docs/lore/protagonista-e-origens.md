# Protagonista e origens (v0.1)

> **Cópia em Markdown** do [documento online](https://claude.ai/artifact/8oWyGJfNQoP3i6yQSw5rLL), criada em 2026-12-01.
> **Status:** proposta da Etapa 1 do [roadmap narrativo](../roadmap-narrativo.md). Nada aqui foi aprovado pelo Ulisses ainda; o que já é decisão está em [decisoes.md](../decisoes.md). As propostas que dependem de decisões em aberto estão marcadas.
> Ao mudar algo aqui ou no documento online, atualize o outro.

O jogador é um Desperto: alguém do povo em quem o sangue Einhenhar acordou numa noite de chuva fora de época. Estava no último ano de uma das seis escolas de Fortaleza e é um entre muitos. O que pesa na história são as escolhas dele no próprio mundo, nunca um destino.

**Decidido** ([decisoes.md](../decisoes.md)): o protagonista é um Desperto, e o sangue se fortalece nas novas gerações, por isso há muitos Despertos e muitos jogadores. Não há campanha central. Cada jogador tem o próprio mundo e as próprias decisões, com coop de drop próprio e hub. As regras de detalhe de [rede.md](../rede.md) são proposta. **Canon da demo** ([greve-do-porto.md](../demo/greve-do-porto.md)): a greve do porto, seus personagens, a página arrancada e `greve_livro_caixa`. **Todo o resto é proposta.**

## 1. Quem é o jogador na história

O jogador é um Desperto, um entre muitos, e o texto do jogo nunca o trata como "o Escolhido". Ele vem do povo, não tem Casa e já tem uma classe base, porque estudava numa escola de dom quando o sangue acordou (seção 3). A origem, escolhida na criação, diz de onde ele vem (seção 4).

**Um entre muitos, mostrado em cena.** Proposta:
- Os primeiros Despertos surgiram uma geração antes de 1850. Hoje há Despertos em todas as escolas.
- Na Prova de Ofício deste ano, chove em quatro alunos de uma vez. Nunca foram tantos numa noite só (seção 5).
- Há Despertos NPCs em todo canto: presos pelo Santo Ofício, a soldo da Brigada, casados com herdeiros de Casa, sumidos no sertão.
- A Gazeta do Lume conta Despertos como conta mortos da seca. Ideia para a rede: o número impresso acompanha, arredondado, o número real de jogadores ativos.

**Regra de texto.** Nenhum NPC diz "só você pode" ou "o destino te escolheu". Diz "alguém que enxerga", "um Desperto", "mais um de vocês". O peso vem do que o jogador decide no próprio mundo.

**O arco.** O jogo não impõe personalidade. O arco é do mundo, e o Desperto é a prova viva dele (arco plano, skill `character-arc`):
- **A mentira do mundo:** o dom antigo é coisa das Casas, e "sangue puro" é sangue de coronel.
- **A verdade que o Desperto carrega:** o sangue sempre correu no povo.
- **O que ele quer:** sobreviver à atenção de todos, pagar a dívida da escola, resolver o Assunto pendente.
- **O que a história pergunta:** a quem esse dom vai servir. Cada escolha regional responde um pouco.

### Mundo próprio, coop e hub

As regras de [rede.md](../rede.md) valem com o ajuste da arquitetura de quests; a história só dá nome a elas. Proposta:

| Situação | Regra de jogo | Como a história explica |
| --- | --- | --- |
| No seu mundo | Só você avança quests e escolhe | A história segue o seu Desperto. Os outros Despertos do seu mundo são NPCs |
| Você recebe visita | O visitante luta e ganha XP e drop próprio, sem mudar nada | Você "manda chamar" outro Desperto, que vem como compadre de luta. Os NPCs falam com você |
| Você visita | O mesmo, do outro lado | Você ajuda na luta de outro Desperto. A história é dele |
| Quests de história | Cenas, diálogos e escolhas só com o dono; etapas de combate `coop_permitido` abrem para visitantes | Prólogo e Assunto pendente são sempre solo. Chefes, eventos e exploração abrem no coop |
| Hub (Mercado Central) | Área comum, troca validada no servidor | Os Despertos da província se cruzam ali. Um vê no outro um brilho de chuva nos ombros; o povo não vê |
| Quando abre | Coop e hub no fim do prólogo, nível 5 | Depois da greve, o Desperto "entra na roda" |

**"Mandar chamar"** é o nome proposto para o convite de coop. Ecoa a demo: foi Joana Quitéria quem mandou chamar o protagonista.

## 2. O despertar

O dom antigo acorda de uma vez, numa noite, e se soma à classe que o aluno já tinha. A escola deu a arma; o sangue deu o alvo.

### Sinais

| Sinal | Como aparece | O que o povo diz |
| --- | --- | --- |
| Chuva fora de época | Minutos de chuva fina só sobre o Desperto e quem está perto. Céu limpo em volta, cheiro de terra molhada no meio da cidade | "Pegou sereno." O povo chama os Despertos de **serenados** |
| Carcarás | Acompanham o Desperto nos momentos de morte e passagem: antes de um chefe, numa travessia de região, num enterro | "Corvane tá de olho" |
| Roupa que não seca | Na manhã seguinte, a roupa ainda está úmida no sol do meio-dia | "Esse aí ainda não secou" |
| Lume que treme | Nos primeiros dias, os lampiões tremem quando ele passa | A Real Companhia anota e não comenta |

Proposta: quando o Desperto cai em combate, um carcará pousa perto antes de ele voltar ao último pouso. O jogo não explica. O povo diz que Corvane ainda não quis.

### O que o Desperto passa a ver: a Vista

Proposta: **a Vista** é o olho do dom antigo. Com ela, o Desperto vê:
1. **Famintos inteiros.** O povo sente o frio, a sombra, a coisa que some. O Desperto vê o Corpo.
2. **Sinais como marcas.** Nomes que se mexem num livro, um fraque refletido numa vitrine.
3. **Frestas de pacto.** Onde alguém consentiu a um Faminto, o papel suja os dedos de fuligem fria.
4. **Heranças**, que esquentam perto dele, e **outros Despertos**, pelo brilho de chuva.

A Vista não lê tudo: ninguém lê a "outra assinatura" do livro-caixa, nem o Desperto, nunca (canon da demo: "nenhum olho consegue ler"). No jogo, seria um modo de investigação de segurar um botão, sem dano, que realça pistas. O documento de arquitetura de quests decide.

### O que o Desperto passa a fazer

- **Fere o Corpo de um Faminto.** Não há barra nova: todo golpe da classe contra um Faminto "molha", com gotas de chuva no impacto. Por isso o protagonista da demo vence O Cobrador, e um capanga comum não venceria.
- **Acorda Heranças.** Uma Herança responde ao sangue de um Desperto. Usar uma Herança é sempre parte de uma quest, nunca um botão de combate.
- **Aguenta a Presença.** Na história, não dorme no Sono-de-Chumbo nem se perde na fofoca do Olho-Grande. Não é bônus de atributo.

| | Dom de ofício | Dom antigo |
| --- | --- | --- |
| O que é | Aptidão para armas, magia ou fé | O sangue Einhenhar acordado |
| Quando aparece | Na infância | De repente, em geral na juventude |
| Fere o Corpo de um Faminto e vê Famintos inteiros | Não | Sim |
| Acorda Heranças | Não | Sim |
| Quem tem | Quem nasce com a aptidão; as seis escolas treinam | As linhagens das Casas e, cada vez mais, o povo |

Há Despertos sem dom de ofício, como a rendeira que vê O Cobrador e não tem como lutar. São NPCs, e mostram por que a escola importa.

### O primeiro contato com um Faminto

O Desperto encontra O Cobrador nas três formas, uma em cada etapa do prólogo. Proposta:
1. **Sinal, na Prova de Ofício.** Atrás da cadeira do procurador da Casa Studart, um homem de fraque sem rosto escreve num livro. Só os quatro serenados veem. Ele levanta a cabeça sem rosto e escreve mais um nome.
2. **Presença, na rua do Comércio.** Os preços nas lousas das lojas sobem enquanto o Desperto olha. Na vitrine da casa de penhor, os nomes dos devedores trocam de lugar.
3. **Corpo, no armazém da rua da Praia.** "Este livro é meu. Toda dívida é cobrada." É a luta da demo.

## 3. As seis escolas de Fortaleza

O Desperto já tem a classe base porque estava no último ano de uma escola de dom quando o sangue acordou. O dom de ofício apareceu na infância e foi treinado como profissão, como diz a bíblia.

| Classe | Escola | Onde fica (proposta) | Mestre do prólogo (proposta) | Formam-se em Fortaleza depois (bíblia) |
| --- | --- | --- | --- | --- |
| Espadachim | Academia de Armas do Império | Junto ao forte, de frente para o mar | Major Olegário Guedes | Mestre das Armas (Academia); Cavaleiro (servindo a uma Casa) |
| Mago | Escola de Ciências Arcanas, ligada ao Gabinete | Prédio do Gabinete, com chaminés de ensaio | Lente Vicência Lacerda | Erudito e Lâmina Arcana (Escola Arcana); Arquimago (Gabinete) |
| Arqueiro | Pouso da Liga dos Mateiros e Vaqueiros (sede em Quixadá e nos Inhamuns) | Curral da feira de gado, na saída da estrada do sertão | Mestre Tibúrcio Nogueira | Nenhuma: as linhas nascem no sertão, e o Pouso manda o aluno para Quixadá, os Inhamuns e as feiras |
| Acólito | Seminário da Província (o Mosteiro da Serra fica em Baturité) | Claustro perto da Sé | Padre-mestre Pacífico Teles | Sacerdote (Seminário); Capelão (Santo Ofício). O Monge vai para Baturité |
| Capoeirista | Roda da Estiva | Galpão das cordas no porto | Mestra Benvinda das Cordas | Jogo de Chão e Jogo de Fora |
| Atirador | Escola de Tiro da Guarda Nacional | Quartel da Guarda, campo de tiro nas dunas | Sargento Hipólito Moreira | Pistoleiro (Fortaleza); Maquinista (Gabinete) |

O Capoeirista aprende com Mestra Benvinda das Cordas no galpão da Roda da Estiva. A Arqueira chega ao Pouso com a tira que registra as vazantes do rio Ceará. [Histórias jogáveis](roda-e-passagem.md)

Cada mestre tem uma postura diante dos Despertos, que aparece no chamado de Joana Quitéria (seção 5, passo 4).

O Pouso da Liga em Fortaleza é proposta: a bíblia põe a escola do Arqueiro em Quixadá e nos Inhamuns, e o prólogo precisa dela na capital. O documento de jornadas de classe pode reaproveitar estes mestres.

**Como um aluno do povo entrou.** Proposta:
- **A Caixa de Mérito Studart.** Quase todo aluno pobre estudou fiado. A Caixa paga matrícula, farda e pólvora e cobra depois, com juros, em réis ou em serviço à Casa. A Avareza de Fortaleza aparece desde o nível 1.
- **A promissória.** O Desperto começa com a "Promissória da Caixa de Mérito" no inventário: item de história, com a assinatura dele. Ela volta na página arrancada (seção 5).
- **A escola não olha gênero.** As escolas de dom aceitam quem tem o dom, homem ou mulher. A Igreja só ordena padres, mas a Graça do Acólito não depende de ordenação.

## 4. Origens

A origem dá história, não poder: reputação inicial, falas exclusivas, um cosmético e um Assunto pendente. Nunca dá atributo, habilidade, dano ou desconto. Qualquer origem combina com qualquer classe. Tudo nesta seção é proposta.

**O que cada origem dá:**
1. **Reputação inicial:** um degrau acima (↑) ou abaixo (↓) do neutro com 1 ou 2 forças. Os níveis ganham nome no documento de facções.
2. **Falas exclusivas:** opções marcadas com a origem, como [Vaqueiro], e falas de NPC que reconhecem de onde o Desperto vem. Mais frequentes no prólogo. Nunca são a única saída de uma cena.
3. **Cosmético de origem:** só aparência. Ganho na criação; não se vende nem se troca.
4. **Assunto pendente:** a quest pessoal da origem. Chega por carta no fim do prólogo, abre no nível 5 e escalona. Aqui está em N1.
5. **Ofício da família:** só sabor. O mestre daquele ofício comenta; não há bônus.

A arqueira indígena pertence à comunidade fictícia da Passagem do Barro. A origem escolhida por quem joga continua contando o ofício e os vínculos da família.

| Origem | De onde vem | Reputação inicial | Cosmético | Assunto pendente |
| --- | --- | --- | --- | --- |
| Vaqueiro do sertão | Fazenda de gado nos Inhamuns, perto de Tauá | ↑ Casa Feitosa; ↓ família Monte | Chapéu de couro do avô | `inhamuns_pendente_sorte_do_pai` |
| Jangadeiro | Canoa Quebrada; a família mudou para o Mucuripe, em Fortaleza | ↑ jangadeiros; ↓ Casa Caminha | Lenço de pano de vela | `litoral_leste_pendente_jangada_vazia` |
| Operário do Lume | Bairro das chaminés, Fortaleza | ↑ Liga Operária; ↓ Real Companhia do Lume | Óculos de fornalha rachados | `fortaleza_pendente_turno_da_noite` |
| Retirante da seca | Sítio perto de Quixadá | ↑ bandos; ↓ Casa Queiroz | Rede de dormir enrolada no ombro | `sertao_central_pendente_vo_na_cerca` |
| Romeiro do Cariri | Crato | ↑ irmandades; ↓ Casa Alencar | Chapéu de palha com fitas de promessa | `cariri_pendente_promessa` |
| Aprendiz da feira | Mercado Central de Fortaleza | ↑ Brigada do Oculto; ↓ Casa Studart | Avental de banca com bolso de troco | `fortaleza_pendente_banca_fiada` |
| Filho ou filha de fora | Uma das 7 sedes, à escolha | ↓ a Casa escolhida | Lenço com o brasão descosturado | `<regiao>_pendente_sangue_de_fora` |
| Gente do Rosário | Fortaleza; filho de libertos, nascido livre | ↑ Libertadoras; ↑ irmandades | Fita da festa do Rosário | `fortaleza_pendente_caixa_do_rosario` |

### Vaqueiro do sertão

**De onde vem.** Família de vaqueiro de uma fazenda Feitosa. O pai cuida do gado "na sorte": de cada quatro bezerros, um é dele. O Desperto desceu para Fortaleza tangendo uma boiada e ficou na escola. **Ofício da família:** Vaqueiro.

**Falas.** Com Tia Simoa: "[Vaqueiro] No sertão, quem chega na precisão não volta de mão vazia. Conte comigo." Peões da Casa Feitosa: "Da gente do Zacarias? Então se apeie."

**Assunto pendente.** Zacarias, o pai, escreve: a boiada da fazenda sumiu na noite em que os vaqueiros falam do boi encantado, e o Cel. Jerônimo Feitosa diz que foi ele. Não foi. Mas ele vendeu a própria sorte aos Monte para pagar uma dívida, e isso o coronel não perdoa. O Desperto escolhe: levar o pai ao tribunal de Joaquim Feitosa ou escondê-lo da vendeta. Ira contra Justiça, dentro de casa.

### Jangadeiro

**De onde vem.** Nasceu em Canoa Quebrada, entre os jangadeiros que não se vendem. A família mudou para o Mucuripe depois de negar carga a contrabandistas da Casa Caminha. Remou antes de saber ler. **Ofício da família:** Pescador e Jangadeiro.

**Falas.** Tia Simoa: "Tu é do sangue do mestre Cosme? Então sabe o que é vento contrário." Opção: "[Jangadeiro] Jangada da minha família nunca levou gente para ser vendida."

**Assunto pendente.** Mestre Cosme, o tio, saiu ao mar numa lua cheia. A jangada voltou sozinha à praia de Canoa Quebrada, sem sombra na areia: é o Sinal da Moça do Véu. O Desperto descobre quem entregou o tio ao canto. Cosme decide se volta; o jogador decide o que fazer com quem o entregou.

### Operário do Lume

**De onde vem.** Cresceu no bairro das chaminés. Aos onze anos carregava lasca de Lume para as caldeiras da maior fábrica da Casa Studart. Saiu da fábrica para a escola com a Caixa de Mérito e uma vaquinha da Liga Operária. **Ofício da família:** Afinador de Lume.

**Falas.** "[Operário] Conheço esse apito. Quando toca três vezes, alguém não volta." Com um capanga: "[Operário] Tu também bate ponto, compadre. Pra quem?"

**Assunto pendente.** Amância, a irmã mais nova, faz o turno da noite. O relógio de ponto marcou a saída dela, mas ela não chegou em casa. A pista desce aos túneis de escoamento: é a porta pessoal para o arco dos operários mortos com runas. Amância está viva e viu tudo. Ela decide se depõe; o jogador decide a quem leva a prova: Brigada, Liga ou Gazeta.

### Retirante da seca

**De onde vem.** Um sítio perto de Quixadá. Na última seca, a família desceu a pé para Fortaleza com o que coube numa rede. Na estrada, um bando de cangaceiros dividiu com eles um carregamento de Lume roubado. A avó não quis sair. **Ofício da família:** Catador do Sertão.

**Falas.** "[Retirante] Já comi palma com espinho. Teu medo não me enche a barriga." Capatazes da Casa Queiroz: "Esse aí é da gente que pulou a cerca."

**Assunto pendente.** Um vizinho escreve: Vó Felismina continua no sítio, que agora fica do lado de dentro da cerca de arame do açude Queiroz. Ela não quer ser salva; quer a água para o povoado. O Desperto escolhe: ajudar Clarisse Queiroz na partilha da água, cortar a cerca com o bando ou levar a avó à força. Isso ela não perdoa.

### Romeiro do Cariri

**De onde vem.** Nasceu no Crato, numa família que veio em romaria ver o beato e ficou. Cresceu entre velas, fitas e ex-votos. O beato disse à mãe que a criança tinha dom e devia estudar na capital. **Ofício da família:** Cordelista.

**Falas.** Com o familiar do Santo Ofício: "[Romeiro] O beato reza pelo povo. O senhor reza por quem?" Romeiros na estrada: "Bença. Leva uma fita pro beato."

**Assunto pendente.** Brígida, a mãe, prometeu que a criança carregaria a cruz na romaria se sarasse da febre. Sarou. A promessa venceu, e agora os homens do Cel. Severino de Alencar cercam a romaria. O Desperto escolhe pagar a promessa à vista de todos, desafiando a Casa, ou de madrugada, protegendo a mãe. A promessa é tratada com respeito: é Fé contra Soberba.

### Aprendiz da feira

**De onde vem.** Criado atrás de uma banca do Mercado Central por Dona Raimunda, que vende de tudo e fia para quem não tem. Sabe o preço de tudo e quem está mentindo. Fazia recados para um inspetor cansado da Brigada do Oculto, em troca de café. **Ofício da família:** Cozinheiro de Feira.

**Falas.** Com um capanga: "[Feira] Conheço teu patrão. Ele pechincha até o caixão da mãe." Feirantes do hub: "Ô, aprendiz da Raimunda! Prova esse caldo."

**Assunto pendente.** Dona Raimunda vai perder a banca para a casa de penhor. A dívida cresceu sozinha no livro do penhorista, com números que se mexem, como no livro-caixa. O Desperto escolhe: pagar em réis, provar a fraude na Brigada ou juntar os feirantes num caixa comum. É Avareza contra Caridade em ponto pequeno.

### Filho ou filha de fora

**De onde vem.** Filho de fora de um membro de uma das 7 Casas, à escolha do jogador. Criado longe da casa-grande, com uma mesada que chegava com um recado: não apareça. Nunca jurou ao Ferro da Casa nem passou pelos ritos. É do povo e não tem Casa. O pai ou a mãe é um membro fictício definido no pacote da região, nunca o coronel nem a virtude nomeados na bíblia. **Ofício da família:** nenhum; a mesada pagava. Quem o criou, fora da Casa, tem nome e voz no Assunto pendente. Se a história tocar em união forçada, passa por leitura sensível.

**Falas.** Com um capanga da própria Casa: "[De fora] Teu patrão me deu o sangue e me negou o nome. O resto eu fiz." Perto de uma Herança da sua Casa: "[De fora] Tocar." A Herança responde; é só história.

**Assunto pendente.** Uma carta sem assinatura avisa: o nome do Desperto foi riscado do livro de linhagem da Casa. Riscado, não apagado: ainda se lê. Parte da família manda capangas; outra parte manda chamar. O Desperto escolhe reclamar o nome e entrar na disputa da Casa, queimar a página, ou deixar o nome riscado e seguir. Reclamar nunca faz do Desperto candidato na leitura da Balança (facções §5). Reclamar dá lugar na história, nunca poder de combate. Cada Casa muda o tom: nos Barroso, vira o sexto herdeiro da disputa; nos Alencar, a soberba não admite; nos Frota, a carta fica meses sem resposta. No ID, `<regiao>` é o código da região da Casa (ex.: `baturite_pendente_sangue_de_fora`).

### Gente do Rosário (precisa de leitura sensível)

**De onde vem.** Filho ou filha de libertos, nascido livre em Fortaleza. Os pais compraram a própria alforria com anos de trabalho e com a ajuda da Irmandade do Rosário. É a confraria católica dos homens pretos da cidade, homenagem às irmandades do Rosário reais. O pai tem forja própria. A criança cresceu entre a igreja da irmandade, as festas e as reuniões onde se junta dinheiro para outras alforrias. **Ofício da família:** Ferreiro de Forja.

**Regras desta origem:**
- O protagonista nasceu livre. O jogo nunca mostra o jogador escravizado, nem em lembrança jogável.
- A família e a irmandade têm nome, voz e decisão. A história é de organização e força coletiva, não de sofrimento.
- A irmandade é fé católica popular, tratada com respeito e sem magia.
- Nenhum diálogo final sem leitura sensível por pessoas negras e historiadores.

**Falas.** Com Joana Quitéria: "[Rosário] A irmandade já sabe do brigue. Diga o que precisa." Cearenses Libertadoras: "Da casa do ferreiro do Rosário? Senta, que a reunião já vai começar."

**Assunto pendente.** A caixa da irmandade estava guardada no cartório do escrivão Tertuliano Paiva, e agora o livro de depósitos não mostra nada. Era o dinheiro de três alforrias e de vinte enterros. Umbelina dos Anjos, a tesoureira, conduz a investigação; o Desperto ajuda. O nome do escrivão está na página arrancada do Cobrador. No fim, o jogador dá o seu conselho e a irmandade decide com ele. Expor o escrivão na Gazeta arrisca as famílias citadas no livro; a outra saída é tomar o dinheiro de volta em silêncio.

## 5. O prólogo em Fortaleza (níveis 1 a 5)

O prólogo é solo, dura de 60 a 90 minutos e tem seis quests, da última aula à saída para o mundo aberto. O clímax é a greve do porto da demo. Se o código da demo já usa outro ID para a greve, vale o do código.

| # | Quest | Nível | O que acontece | Momento-chave |
| --- | --- | --- | --- | --- |
| 1 | `fortaleza_prologo_escola` | 1 a 2 | Última semana de aula: tutorial da classe com o mestre. Recados pela cidade mostram a Gazeta, o Mercado Central e o Lume racionado nos bairros pobres. Luta com Fuliginosos num beco | Ponte: o mundo pelo ambiente |
| 2 | `fortaleza_prologo_prova` | 2 | A Prova de Ofício no Passeio Público. Chove sobre quatro alunos. O fraque sem rosto escreve | Algo está errado; não é só você |
| 3 | `fortaleza_prologo_noite_dos_tocados` | 2 a 3 | Os outros serenados somem, cada um para um lado. O Desperto foge pelos becos e escolhe onde dorme | A segurança acaba |
| 4 | `fortaleza_prologo_chamado` | 3 | Joana Quitéria manda chamar na escola da classe. A Presença do Cobrador na rua do Comércio | A pergunta: quem paga o brigue? |
| 5 | `fortaleza_greve_porto` | 3 a 5 | Canon da demo, inteiro. Tipo Terra da Luz (passos 2 e 4, parte de Fortaleza), dentro do prólogo | Teste, confronto e o nome na página |
| 6 | `fortaleza_prologo_saida` | 5 | Consequências, cartas das forças, carta do Assunto pendente, carta de ofício. Coop e hub abrem | Travessia |

**Estados salvos no mundo** (proposta): `protagonista_origem` (`vaqueiro`, `jangadeiro`, `operario`, `retirante`, `romeiro`, `feira`, `de_fora`, `rosario`), `protagonista_casa_de_fora` (a Casa), `protagonista_tratamento` (`ele`, `ela`), `prologo_abrigo` e o `greve_livro_caixa` da demo.

### Passo 2: a Prova de Ofício

Todo ano, as seis escolas apresentam os formandos no Passeio Público, diante das Casas, da Igreja e do Presidente da Província. A Caixa de Mérito paga a festa, e um procurador da Casa Studart ocupa a primeira fila com o livro de contratos aberto. Cada aluno enfrenta um Autômato de Lume do Gabinete: é o tutorial de chefe.

No fim, chove sobre quatro alunos: o Desperto, Damiana Rabelo (colega da mesma escola) e dois alunos de outras escolas. Os lampiões tremem. Carcarás pousam nos postes. Um familiar do Santo Ofício grita "Tocados!"; do povo, alguém grita "Serenados!". Atrás da cadeira do procurador, o homem de fraque sem rosto escreve. Opção: "[Vista] Encarar de volta." Ele escreve mais um nome.

### Passo 3: a noite dos tocados

Cada um dos outros três serenados mostra um destino possível de um Desperto. Proposta:
- **O preso.** Familiares do Santo Ofício levam um aluno de outra escola. Gancho para o arco do comprador de relíquias dentro do Santo Ofício.
- **A contratada.** Damiana assina o contrato de tutela da Casa Studart. A dívida da Caixa de Mérito some em troca de serviço e de "exclusividade do dom". Ela é o espelho do protagonista: quer segurança e acredita que quem assina com uma Casa fica a salvo. Gancho para a Fase 2: `fortaleza_damiana_tutela`.
- **O fugido.** O quarto aluno some na estrada do sertão e pode reaparecer em qualquer região como Desperto errante.

O Desperto escolhe onde dorme. Escolha `prologo_abrigo`: `escola`, `brigada` ou `gabinete`. Com `brigada` ou `gabinete`, sobe um degrau com essa força e muda a primeira cena da manhã. Com `escola`, sem reputação; muda só a cena da manhã. Nenhuma fecha portas.

### Passo 4: o chamado em cada escola

Joana Quitéria manda chamar o Desperto na escola da classe dele; na demo, é a Escola de Tiro. Recado proposto: "Choveu em você. A gente precisa de quem enxergue o que guarda aquele livro."

| Escola | Como o recado entra | Como o mestre reage |
| --- | --- | --- |
| Escola de Tiro (canon da demo) | Um menino do Mucuripe entrega no portão do campo de tiro | A Guarda responde aos coronéis, mas o Sargento Hipólito Moreira faz vista grossa: "Não vi recado nenhum. Volta antes da chamada." |
| Academia de Armas | No cesto de peixe da cozinha do quartel | Para o Major Olegário Guedes, um Desperto é arma do Império. Ele proíbe e quer avisar o Presidente da Província. O Desperto sai pela muralha |
| Escola Arcana | Escrito com suco de limão num papel de embrulho; aparece no calor do lampião | A Lente Vicência Lacerda quer medir e publicar. Entrega um frasco: "Traga uma gota do que aquilo sangrar." |
| Pouso da Liga | De boca, por um tangerino de gado | Mestre Tibúrcio Nogueira esconde e não pergunta: "Vai. Chuva que cai em gente não é pra ficar parada." |
| Seminário | Dentro de um maço de velas da irmandade | O Padre-mestre Pacífico Teles sabe mais sobre os Antigos do que deveria. Abençoa em silêncio, abre a sacristia e pede que o Santo Ofício não saiba |

### Passo 5: a greve do porto

A demo entra inteira, sem mudar o roteiro. Tia Simoa está no cais e Francisco, no trapiche. Os capangas vêm em três levas pela rua do Comércio, e o livro-caixa está no armazém Studart da rua da Praia. Depois vêm O Cobrador e a escolha `greve_livro_caixa` (`jornal` ou `henriqueta`). "No porto do Ceará não se embarcam mais escravos" continua sendo fala dos jangadeiros, nunca do jogador.

Acréscimos propostos:
1. Opções de origem na conversa com Tia Simoa e antes das levas.
2. Depois do "Sempre... há... outro... devedor...", fica a página arrancada. Entre os nomes que se mexem, o Desperto lê o próprio nome e a data da promissória da Caixa de Mérito. Toda dívida é cobrada. Na origem Gente do Rosário, o nome do escrivão Tertuliano Paiva também está lá.

### Passo 6: a saída

1. **A escolha pesa.** Com `jornal`, a Gazeta do Lume imprime a manchete, a Sociedade Libertadora abriga o Desperto e o procurador Studart manda ameaça. Com `henriqueta`, Dona Henriqueta recebe o Desperto em segredo e pede silêncio enquanto desmonta a Casa por dentro.
2. **As cartas chegam** à escola: do Santo Ofício, da Brigada, do Gabinete, da Real Companhia e da Casa Studart, com o contrato de tutela em branco (seção 7).
3. **A carta do Assunto pendente** chega por último e aponta uma região.
4. **A carta de ofício.** O mestre entrega a carta, com o verso em branco, que permite viajar e trabalhar com a classe. É a licença de mundo aberto dentro da história. A formatura de verdade é a última lição, entre os níveis 5 e 10 (jornadas de classe).
5. **A saída.** Trem de Lume para Quixadá e Baturité, barco para Aracati, estrada para o sertão. Todas as regiões abrem e escalonam do nível 5 ao 50. Coop e hub abrem no Mercado Central, onde o Desperto vê pela primeira vez outros com brilho de chuva nos ombros.

Proposta: os personagens seguintes da mesma conta podem pular os passos 1 a 4, mas não a greve.

## 6. A voz do protagonista

O protagonista não tem voz falada e responde por opções escritas curtas; nome, gênero e aparência são do jogador. Proposta.

- **Fala ou não fala.** Sem fala gravada. A opção escolhida aparece no balão como fala dele. Em combate, só gritos curtos de esforço e dor, de um conjunto de vozes escolhido na criação.
- **Opções.** No máximo 4 na tela, em primeira pessoa, com até 12 palavras. O tom segue o guia de voz e nomes. Não há medidor de bem e mal.

| Tipo de opção | Marca | Efeito |
| --- | --- | --- |
| Pergunta | Nenhuma | Lore e pistas. Não muda nada |
| Postura | Nenhuma: firme, manso ou debochado | Muda a resposta do NPC; raramente a reputação |
| Escolha | Ícone de selo | Salva um estado no mundo |
| Origem e classe | [Vaqueiro], [Atirador]... | Atalho, informação ou fala extra |
| Vista | [Vista] | Só aparece quando a Vista mostrou algo na cena |
| Silêncio | "..." | Calar é resposta. Alguns NPCs falam mais diante do silêncio |

- **Gênero e tratamento.** Corpo e aparência são livres na criação, como no documento de ofícios e economia. O tratamento é separado: o jogador escolhe "ele" ou "ela", e os NPCs dizem "o Desperto" ou "a Desperta", "moço" ou "moça". O texto evita gênero quando dá ("Tu é do sangue do mestre Cosme?").
- **Nome.** Escolhido pelo jogador. Os NPCs escrevem o nome; ninguém o pronuncia. Os 7 sobrenomes das Casas ficam bloqueados, inclusive para o filho de fora, que não tem direito ao nome. Parentes da origem são chamados pelo primeiro nome e pelo papel ("o pai, Zacarias"), para não brigar com o sobrenome escolhido.
- **Personalidade.** É a soma das posturas. Cada NPC importante lembra a postura mais usada com ele ("Você foi firme comigo no cais").
- **Idade.** Jovem adulto, no último ano da escola.

## 7. Como as forças reagem no começo

Todas as forças da província veem a chuva cair na Prova, e cada uma reage segundo o que quer dos Despertos. Esta tabela é o ponto de partida do documento de facções, que dá nome aos níveis e detalha. Proposta.

| Força | Primeira reação | Reputação ao sair do prólogo | Gancho para facções |
| --- | --- | --- | --- |
| Casa Studart | Oferece o contrato de tutela na noite da Prova; Damiana assina. Depois da greve: ameaça (`jornal`) ou silêncio de Henriqueta (`henriqueta`) | ↓ com `jornal` (teto em Malvisto, facções); sem mudança com `henriqueta` | Tutela de Despertos como negócio; a promissória; Henriqueta como porta da Caridade |
| As outras 6 Casas | Sabem pela Gazeta e reagem quando o Desperto chega, cada uma pelo seu pecado. Queiroz chama para banquete. Caminha manda máscara para o baile. Barroso manda cinco cartas de cinco herdeiros. Alencar quer abençoar o Desperto em público. Feitosa manda jagunços testarem. Frota manda carta e esquece | Neutro, salvo a origem | Casar herdeiros com Despertos; medo de que o Desperto acorde Heranças |
| Santo Ofício | Um familiar põe os quatro nomes no "rol dos tocados" e leva um preso. No passo 6, manda intimação | ↓ para todo Desperto | Caça; arquivos secretos; o comprador de relíquias no porto |
| Brigada do Oculto | Um inspetor deixa um cartão: "Se enxergar mais alguma coisa, me procure." | Neutro; ↑ com abrigo `brigada` | Recruta Despertos sem poder protegê-los; contratos de investigação a partir do nível 5 |
| Gabinete | Uma medidora recolhe num frasco a água da chuva da Prova e oferece abrigo no laboratório em troca de medições | Neutro; ↑ com abrigo `gabinete` | Estudo dos Despertos; a teoria do eclipse de Lívia Frota |
| Real Companhia do Lume | Um engenheiro anota os lampiões que tremeram e depois pede para "testar" o Desperto numa caldeira | Neutro | Os Despertos mudam o rendimento do Lume? |
| Liga Operária, jangadeiros, Sociedade Libertadora, Cearenses Libertadoras | "A chuva voltou para o povo." Joana Quitéria manda chamar | Neutro, salvo a origem; ↑ Libertadoras com `jornal` | Esperança, e o risco de pôr um Desperto na linha de frente |
| Irmandades e bandos | Ouvem contar e se dividem: uns acendem vela, outros querem o Desperto do seu lado | Neutro, salvo a origem | Divididos por região |

## Camada secreta: A Chuva Presa

Proposta. Nenhum NPC sabe tudo isto, e nada aqui é exigido para evoluir. O documento de cronologia e cosmologia manda nos detalhes.

- **Por que o sangue acorda.** Os Ferros racham, os quinhões de Oran vazam, e uma gota acha o sangue que dormia. A chuva do despertar é Oran passando por um instante.
- **A água não seca.** A água que cai sobre um Desperto não evapora no sol de Sennar. O frasco da medidora do Gabinete continua cheio meses depois. É a primeira pista do fio de fundo em Fortaleza, e Lívia Frota vai querer ver esse frasco.
- **O Lume treme** porque reconhece, na gota de quinhão, a forja de Brannok que fez os Ferros. A Companhia mede e não entende.
- **Os carcarás.** Corvane vigia os Despertos como vigiava os Einhenhar do Crepúsculo. Quer ver de que lado eles ficam desta vez.
- **Dom limpo.** O Desperto nunca jurou a um Ferro, e a fome do quinhão não teve por onde entrar nele. Por isso fere Famintos e acorda Heranças melhor que muitos herdeiros.
- **O filho de fora** tem o sangue da Casa sem o juramento. As Heranças acordam nele como em qualquer Desperto, nem mais nem menos. O medo da família é outro: um filho sem nome que prova que o dom não precisa da Casa.
- **O nome na página.** Todo contrato da Casa Studart passa pelo livro do Cobrador, inclusive a promissória da Caixa de Mérito e a tutela de Damiana. Ninguém no prólogo sabe disso.
- **A outra assinatura.** Ninguém a lê, nem o Desperto, nem no fio de fundo (canon da demo). O fio pode mostrar que ela existe e onde aparece, nunca o que diz.

## Perguntas para o Ulisses

1. As 8 origens servem? Quer cortar ou trocar alguma? E a origem Gente do Rosário entra agora, com leitura sensível antes de qualquer diálogo, ou fica para depois?
2. A Prova de Ofício, com quatro alunos despertando juntos (um preso, uma contratada pelos Studart, um fugido), abre o jogo mostrando que o Desperto é um entre muitos. Aprova?
3. O nome do protagonista na página arrancada do Cobrador, por causa da promissória da Caixa de Mérito Studart: aprova esse gancho pessoal?
4. Protagonista sem voz falada, com opções escritas e só gritos em combate: aprova?
5. Tratamento no texto: "ele" e "ela" no lançamento. Quer também uma forma neutra?
6. Coop e hub abrem só no fim do prólogo, no nível 5: aprova?

## Elenco e termos novos

### Elenco novo (tudo proposta)

| Nome | Quem é | Onde aparece |
| --- | --- | --- |
| Major Olegário Guedes | Mestre da Academia de Armas do Império | Prólogo do Espadachim |
| Lente Vicência Lacerda | Professora da Escola de Ciências Arcanas, do Gabinete | Prólogo do Mago |
| Mestre Tibúrcio Nogueira | Velho mateiro, chefe do Pouso da Liga em Fortaleza | Prólogo do Arqueiro |
| Padre-mestre Pacífico Teles | Mestre do Seminário da Província | Prólogo do Acólito |
| Sargento Hipólito Moreira | Instrutor da Escola de Tiro da Guarda Nacional | Prólogo do Atirador (demo) |
| Damiana Rabelo | Colega de escola; desperta na mesma noite e assina com os Studart | Prólogo; `fortaleza_damiana_tutela` |
| Zacarias | Pai vaqueiro | Origem Vaqueiro |
| Mestre Cosme | Tio, mestre de jangada | Origem Jangadeiro |
| Amância | Irmã operária, do turno da noite | Origem Operário |
| Vó Felismina | Avó que ficou no sítio | Origem Retirante |
| Brígida | Mãe romeira | Origem Romeiro |
| Dona Raimunda | Feirante que criou o Desperto | Origem Aprendiz da feira |
| Umbelina dos Anjos | Tesoureira da Irmandade do Rosário, liberta | Origem Gente do Rosário |
| Tertuliano Paiva | Escrivão de cartório, devedor do Cobrador | Origem Gente do Rosário |

**Por cargo no texto, com nome no documento de facções:** o procurador da Casa Studart (Dr. Querino Bastos); o familiar do Santo Ofício que cuida do rol dos tocados (Venâncio Sá); a medidora do Gabinete (Olímpia Sales); o engenheiro da Real Companhia (Diógenes Cunha). **Ainda sem nome:** o inspetor da Brigada que deixa o cartão; o menino do Mucuripe.

### Termos novos

| Termo | Significado |
| --- | --- |
| Desperto, Desperta | Pessoa em quem o sangue Einhenhar acordou (termo decidido; a forma feminina é proposta) |
| Serenado, serenada | Nome popular do Desperto: quem "pegou sereno" |
| Tocado; rol dos tocados | Nome que o Santo Ofício dá ao Desperto; a lista deles |
| A Vista | O olho do dom antigo: vê Famintos, frestas de pacto, Heranças e outros Despertos |
| Brilho de chuva | Sinal que um Desperto vê no outro; o povo não vê |
| Prova de Ofício | Apresentação anual dos formandos das seis escolas no Passeio Público |
| Caixa de Mérito Studart | Caixa da Casa Studart que financia alunos pobres, com juros; a promissória é item de história do nível 1 |
| Contrato de tutela | Oferta da Casa Studart aos Despertos: proteção e quitação em troca de serviço |
| Pouso da Liga | Posto da Liga dos Mateiros e Vaqueiros em Fortaleza |
| Carta de ofício | Diploma da escola, entregue no prólogo com o verso em branco; licença para viajar e trabalhar |
| Origem | Escolha da criação: história, reputação inicial, falas, cosmético e Assunto pendente |
| Assunto pendente | A quest pessoal da origem |
| Filho de fora | Filho ilegítimo de um membro de Casa |
| Mandar chamar | Nome do convite de coop |
| Ofício da família | Ofício ligado à origem, só sabor |
