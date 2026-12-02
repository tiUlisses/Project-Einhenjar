# Roadmap visual do elenco

A primeira validação acontece no cais de Fortaleza. A referência para a cabeça, o encaixe no ombro e a passada lateral é a Atiradora em anime compacto. O caderno de conceitos orienta figurino, retratos, telas e fundos. Cada sprite e cada animação nova passam por validação própria. [Decisões de arte](../decisoes.md#arte) · [Caderno aprovado](proposta-elenco/Proposta-visual-do-elenco.pdf) · [Guia de desenho e animação](anime-compacto/README.md)

## O que já se pode inspecionar

| Elenco | Material encontrado | O que validar |
| --- | --- | --- |
| Espadachim, Mago, Arqueiro, Acólito e Atirador | Atlas a 128 × 128 em oito direções para as cinco classes. Cada classe tem dois cabelos, duas roupas e as versões equipada e de mãos livres. As outras quatro escolas usam matrizes de corpo inteiro. As solas passaram pelo ensaio da rosa dos ventos na câmera do Godot. A criação permite entrar no cais com cada uma das cinco classes e inspecionar sete poses com a arma visível ou recolhida. | Criar uma personagem de cada classe, trocar cabelo e roupa separadamente, entrar no cais e comparar frente, costas e diagonais com a criação. Conferir repouso, passada, guarda, ação, dano, queda e sentar. |
| Francisco, o Dragão do Mar · Tia Simoa · Joana Quitéria | Três sprites específicos, com repouso e caminhada. As matrizes de corpo inteiro corrigem o encaixe da cabeça e da gola. As três pessoas falam na missão. | Virar para o jogador, conferir o encontro entre queixo e gola e reconhecer no retrato o cabelo, a pele e o traje do sprite. |
| Jangadeiro | Uma base de trabalhador com chapéu de palha para os cinco jangadeiros no cenário. O interlocutor genérico usa um retrato compartilhado. | Conferir aproximação, orientação, fala e leitura ao lado de Francisco. |
| Capanga dos Studart · Atirador de aluguel · Devedor | Três folhas de combate usadas na missão. O Devedor guarda o armazém e volta entre os Credores convocados pelo chefe. | Ler a mão livre, o punho na arma, o apoio do pé e a direção do ataque a partir da câmera de jogo. |
| O Cobrador | Chefe do armazém, Faminto que ronda a Casa Studart. O retrato anime mostra cartola, gola e livro. Há falas no livro-caixa e na queda do chefe. | Harmonizar retrato, postura de guarda e golpe. O rosto sem feições, a gola e o livro identificam a mesma figura nas duas escalas. |
| HUD e objetos | Quinze técnicas de classe e nove golpes de adversários têm efeitos animados. Garrafada, esquiva, livro-caixa, página do Cobrador e pólvora fina têm ícones próprios. | Comparar os três atalhos de cada classe com seus gestos no cais. |
| Fuliginoso · Autômato de Lume | O Fuliginoso entra em grupo. O Autômato de Lume prepara um jato em linha ao aquecer a caldeira. Os dois têm encontro jogável, fonte de desenho e ficha animada. | Comparar passada, preparação e ataque no bestiário e sob a câmera do cais. |

O guarda-livros do Comendador é citado por Joana. A personagem que toma a palavra quando o livro se abre é **O Cobrador**. Este é o nome usado para a ficha e o retrato do chefe. [Falas da missão](../../data/dialogos.json) · [Galeria animada](anime-compacto/Galeria.html) · [Bestiário ilustrado](bestiario.html)

## Ordem de produção sugerida

| Lote | Elenco e trabalho | Critério para avançar |
| --- | --- | --- |
| 1 · A greve do porto | Cinco bases jogáveis, quatro identidades civis e seis oponentes da missão. Validar as variantes de figurino e os cinco interlocutores. | Sair da criação com cada classe, reproduzir os oito ângulos no cais e conferir arma, habilidade, reação, sombra e retrato na interface correspondente. |
| 2 · Fortaleza piloto | Cinco mestres de escola, Damiana Rabelo, família do protagonista escolhida para o prólogo, Henriqueta, Comendador e Dr. Querino. | Definir a cena de estreia de cada um antes do desenho final. Confrontar o primeiro sprite e o primeiro plano de diálogo com as fichas da missão. |
| 3 · Triângulo inicial | Sertão Central seguido de Litoral Leste. Produzir os Famintos, as criaturas regionais e os interlocutores abaixo. | Apresentar por região uma escala de elenco, uma ação por criatura, um encontro e uma conversa na câmera final. |
| 4 · Ceará completo | Serra de Baturité, Cariri, Inhamuns e Norte. Distribuir os mestres de linha, especialização e ofício pela região em que ensinam. | Reservar as silhuetas únicas para os nomeados. Validar a função narrativa das propostas do Norte antes de produzir seus ciclos. |

A ordem acompanha os marcos propostos no [roadmap narrativo](../roadmap-narrativo.md). As linhas e especializações pertencem à progressão planejada. Os desenhos e efeitos da demo das cinco bases não constituem implementação dos níveis 10 ou 30.

## Elenco por região

As sete Casas e os Sete Famintos fazem parte da estrutura do mundo. A bíblia e o atlas incluem descrições e personagens com graus diferentes de aprovação. Cada pacote conserva o status indicado na fonte. Os primeiros seis exemplos de combate têm arte consultável. As outras 23 fichas do bestiário remetem à descrição de produção. [Bíblia de mundo e classes](../lore/mundo-e-classes-v0.2.md) · [Atlas e listas para arte](../lore/atlas-do-ceara.md) · [Bestiário por região e estágio](bestiario.html)

| Região | Figuras a coordenar com o roteiro | Criaturas, Famintos e companheiros |
| --- | --- | --- |
| Fortaleza · Studart | Francisco, Tia Simoa, Joana, jangadeiros, Comendador Aurélio Studart, Dona Henriqueta Studart, Dr. Querino Bastos | O Cobrador, Devedor, dois capangas, Fuliginoso, Autômato de Lume |
| Sertão Central · Queiroz | Coronel Bento Queiroz, Clarisse Queiroz, Aprígio Vento-Seco, Dona Tonha | A Bocarra, Filho-de-Pedra, Cabra-Cabriola, Gigante de Quixadá |
| Litoral Leste · Caminha | Coronel Benício Caminha, Matias Caminha, Mestre Firmino, Vitorina da Rabeca, jangadeiros de Canoa Quebrada | A Moça do Véu, Afogado sem sombra, Sereia de Ysmera |
| Serra de Baturité · Barroso | Coronel Teófilo Barroso, Madre Inês, Cândido, Eulália, Gaudêncio e Saturnino Barroso, Zeferino | O Olho-Grande, Caipora, Lobisomem. A Graúna de Kaatri tem ficha de companheira. |
| Cariri · Alencar | Coronel Severino de Alencar, Dona Florência de Alencar, beato sem nome, Joana Quitéria em sua passagem pela região | O Coroado, Penitente tomado, Ossada de dragão |
| Inhamuns · Feitosa | Coronel Jerônimo Feitosa, Joaquim Feitosa, Major Tomé Monte | O Cão, Boi encantado, Mula-sem-cabeça, Comadre Fulozinha. O carcará gigante acompanha a trilha da Casa. |
| Norte · Frota | Coronel Honório Frota, Lívia Frota, Antero Sem-Porteira | O Sono-de-Chumbo. O atlas propõe Lagarto-do-Meio-Dia, Vigia da Duna, Suçuarana-Velha e Os Adormecidos. Estes últimos são moradores a despertar. A Seriema de Bronze é companheira. |
| Várias regiões | Interlocutores previstos por quest e origem | Alma de botija, guardiã vinculada ao tesouro |

## Classes e futuros mestres

A escola define arma, mão de apoio e gesto da classe. O jogador que troca de cabelo ou roupa deve continuar reconhecível em todas as oito vistas. Na progressão, cada linha exige estudo de silhueta e cada especialização exige uma ação característica. A identificação de classe na HUD e na criação é independente do retrato de um interlocutor. [Árvore das classes](../lore/mundo-e-classes-v0.2.md#árvore-de-classes) · [Jornadas de classe](../lore/jornadas-de-classe.md)

| Classe base (1 a 10) | Linha (10 a 30) | Especializações finais (30 a 50) |
| --- | --- | --- |
| Espadachim | Cavaleiro | Mestre das Armas · General |
| Espadachim | Errante | Duelista · Sobrevivente |
| Mago | Erudito | Arquimago · Bruxo |
| Mago | Lâmina Arcana | Benzedor de Guerra · Relampejante |
| Arqueiro | Caçador | Sentinela · Mateiro |
| Arqueiro | Cantador | Aboiador · Repentista |
| Acólito | Sacerdote | Capelão (linha pura) · Profano (linha impura) |
| Acólito | Monge | Monge de Ferro · Asceta |
| Atirador | Pistoleiro | Ás do Gatilho · Volante |
| Atirador | Bacamarteiro | Artilheiro · Maquinista |

## Fila nominal de NPCs

Os nomes abaixo são as propostas de elenco dos respectivos documentos. O local na tabela indica estreia prevista em roteiro. Um mesmo mestre, parente ou agente que retorna em outra missão conserva sua identidade visual. A inclusão de um rosto para a caixa de diálogo ocorre quando o roteiro integrado dá a palavra à personagem.

### Prólogos e origens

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

O menino do Mucuripe e o inspetor da Brigada que deixa o cartão aparecem por cargo. [Protagonista e origens](../lore/protagonista-e-origens.md)

### Formaturas, linhas e especializações

| Nome | Quem é | Onde aparece |
| --- | --- | --- |
| Capitão Clementino Uchoa | Mestre de picadeiro da Academia de Armas | Cavaleiro (Fortaleza) |
| Antero Sem-Porteira | Espadachim velho, sem bandeira, que só ensina andando | Formatura do Espadachim; Errante (Norte) |
| Lente Estêvão Carneiro | Bibliotecário da Escola de Ciências Arcanas | Erudito (Fortaleza) |
| Lente Belmira Sampaio | Lente de esgrima arcana da Escola | Lâmina Arcana (Fortaleza) |
| Mestre Gervásio Holanda | Chefe da Liga dos Mateiros e Vaqueiros em Quixadá | Caçador; Sentinela (Sertão Central) |
| Vitorina da Rabeca | Cantadora das feiras do Jaguaribe | Cantador (Litoral Leste) |
| Padre Urbano Matos | Capelão da Santa Casa de Misericórdia | Sacerdote (Fortaleza) |
| Irmão Jacinto | Mestre de noviços do Mosteiro da Serra | Monge (Baturité) |
| Generosa Bandeira | Ex-instrutora da Escola de Tiro, colaboradora da Brigada | Pistoleiro (Fortaleza) |
| Capitão Militão Feijó | Capitão do batalhão de bacamarteiros do Crato | Bacamarteiro (Cariri) |
| Seu Felisberto | Retirante de três secas, puxador de comboio | Sobrevivente (Sertão Central) |
| Doutor Epifânio Moura | Lente expulso da Escola Arcana, chamado de bruxo pelo Santo Ofício | Bruxo (Cariri) |
| Dona Rita da Serra | Rezadeira dos cafezais | Benzedor de Guerra (Baturité) |
| Eufêmia do Raio | Pegadora de raio dos lajedos de Quixadá | Relampejante (Sertão Central) |
| Balbina Jucá | Mateira, caça com cão e carcará | Mateiro (Inhamuns) |
| Lourenço do Aboio | Vaqueiro que sabe o aboio velho | Aboiador (Inhamuns) |
| Teodora Leitão | Repentista da feira do Crato | Repentista (Cariri) |
| Nazário Sem-Opa | Penitente que foi tomado e voltou sem assinar | Profano (Cariri) |
| Raimundo Meio-Dia | Pistoleiro de aluguel aposentado | Ás do Gatilho (Inhamuns) |
| Mestre Barnabé Fogueteiro | Fogueteiro do São João do Crato | Artilheiro (Cariri) |

Os cinco instrutores da escola já aparecem no quadro de prólogos. [Jornadas de classe](../lore/jornadas-de-classe.md)

### Casas, instituições e movimentos

| Nome | Quem é |
| --- | --- |
| Dr. Querino Bastos | Procurador da Casa Studart; guarda o Sinete do Mercador (Fortaleza) |
| Matias Caminha | Filho caçula do coronel Benício; pesca com os jangadeiros (Litoral Leste) |
| Mestre Firmino | Mestre de jangada, voz dos jangadeiros de Canoa Quebrada |
| Cândido, Eulália, Gaudêncio e Saturnino Barroso | Os quatro herdeiros reconhecidos do coronel Teófilo (Baturité) |
| Zeferino | Filho de fora do coronel Teófilo; Desperto, as Heranças acordam na mão dele como na de qualquer Desperto |
| Dona Florência de Alencar | Irmã viúva do coronel Severino; anda com os romeiros (Cariri) |
| Major Tomé Monte | Chefe da família Monte (Inhamuns) |
| Superintendente Gaspar Valadares | Chefe da Real Companhia do Lume |
| Diógenes Cunha | Engenheiro da Companhia que mede o Lume perto dos Despertos |
| Dr. Leopoldo Arruda | Secretário perpétuo do Gabinete |
| Olímpia Sales | Medidora do Gabinete; cuida dos Despertos |
| Monsenhor Ezequiel Fontenele | Inquisidor do Santo Ofício do Ceará |
| Venâncio Sá | Familiar do Santo Ofício; cuida do rol dos tocados |
| Inspetor-chefe Rufino Pacheco | Chefe da Brigada do Oculto |
| Dorotéia Maia | Tecelã, líder da Liga Operária |
| Nicolau Sobreira | Tipógrafo liberto, líder da Sociedade Libertadora |
| Dona Perpétua Ventura | Líder das Cearenses Libertadoras |
| Conselheiro Vasco Lins | Presidente da Província |
| Aprígio Vento-Seco | Chefe do bando dos trens de Lume (Sertão Central) |
| Dona Tonha | Rezadeira que puxa a fila dos retirantes de Quixadá |

O atlas também prevê engenheiro-chefe e contramestre-geral Studart, contratador da vacina, comandante do navio de Lume, administradores das pedreiras e das galerias, comissário de socorros, agente das salinas, capitão do porto do Jaguaribe e recrutador da Guarda Nacional. Atribuir a arte à missão em que a figura aparece. [Facções e reputação](../lore/faccoes-e-reputacao.md) · [Atlas](../lore/atlas-do-ceara.md)

### Mercado e mestres de ofício

O Mercado Central propõe Custódia Ximenes, Higino Portela, Ubaldo Linhares, Agostinho Batista, Luzia Girão e Zabé Rangel. Os treze ofícios têm cinco mestres cada. Produzir por grau de acesso na missão e preservar marcas de profissão na pose, nas mãos e nas ferramentas. [Questlines de ofícios](../design/oficios-questlines.md)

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

## Como manter o bestiário

As descrições regionais vêm das tabelas da bíblia e do atlas. Nas seis fichas jogáveis, o bestiário incorpora o atlas da pasta assets/visuais que o Godot exibe. A escolha de pose e vista permite rever o mesmo desenho quadro a quadro. Para reconstruir as fichas após mudar os desenhos ou a lore, execute `python3 tools/sprites/compacto/gerar_bestiario.py` na raiz do projeto, com Pillow disponível. Atualize o estágio de produção quando o encontro entrar de fato na missão. [Gerador](../../tools/sprites/compacto/gerar_bestiario.py)
