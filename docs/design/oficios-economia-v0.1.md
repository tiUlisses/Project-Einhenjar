# Einhenhar Saga: Ofícios, Crafting, Economia e Cosméticos (v0.1)

> **Cópia em Markdown** do [documento online](https://claude.ai/artifact/WjKqqifHjh4xGLXAKQmqgw), atualizada em 2026-12-01 a partir da versão online atual.
> **Status:** **proposta, nada aprovado ainda.** Ver perguntas no fim.
> Ao mudar algo aqui ou no documento online, atualize o outro e registre a mudança em [decisoes.md](../decisoes.md).

1 de dezembro de 2026 · Ulisses Nunes Rocha

## Resumo

Proposta: 13 ofícios em 3 grupos (Terra, Forja, Saber), um crafting de risco controlado no estilo do refino do RO, uma economia com moeda única e um Mercado da Feira no hub, e uma loja só de cosméticos que nunca vende poder. Tudo nasce da ambientação: os ofícios são os do sertão e da indústria de 1850, e os cosméticos vestem o mundo em vez de quebrá-lo.

Princípios que guiam todo o resto:

1. **Poder se conquista, aparência se compra ou se conquista.** Nada pago altera dano, defesa, chance de refino, XP, drop ou velocidade.
2. **Todo ofício precisa de outro.** O vaqueiro abastece o curtidor, que abastece o seleiro; isso cria comércio entre jogadores no hub e motivo para coop.
3. **Crafting faz parte do topo.** Como em WoW e Lost Ark, os melhores consumíveis e o aprimoramento de equipamento passam por ofícios, então eles nunca são opcionais para quem quer progredir.
4. **A lore explica cada sistema.** O Cartório registra comércio, a Casa de Penhor é o sumidouro de ouro, e as Casas de coronéis controlam os preços de suas regiões.
5. **Mundo próprio, mercado comum.** No modelo estilo Genshin, coleta e crafting acontecem no seu mundo; troca e venda acontecem no hub.

## Ofícios

São 13 ofícios: 4 de coleta (Terra), 4 de Forja e 5 de Saber. A estrutura segue WoW e Lost Ark (coleta alimenta produção), e o Ferreiro herda o refino do RO. Os nomes são propostas.

| Ofício | Grupo | O que faz | Materiais vindos de | Inspiração validada |
| --- | --- | --- | --- | --- |
| Vaqueiro | Terra (coleta) | Couro, carne, chifre; doma animais de montaria e companheiros | Caatinga, fazendas | Skinning (WoW), domar pet (RO) |
| Catador do Sertão | Terra (coleta) | Ervas, caroá, mandacaru, cera de carnaúba, algodão | Caatinga, serras | Herbalism (WoW), coleta (Lost Ark) |
| Mineiro das Serras | Terra (coleta) | Ferro, cobre, salitre, pedras preciosas, lascas de Lume | Monólitos de Quixadá, minas | Mining (WoW) |
| Pescador e Jangadeiro | Terra (coleta) | Peixe, sal, coral, pérolas, objetos de naufrágio | Litoral, açudes | Fishing (WoW/Lost Ark) |
| Ferreiro de Forja | Forja | Armas brancas, armaduras de metal, **refino** e **fusão** de equipamento | Mineiro | Blacksmith (RO) + refino |
| Armeiro | Forja | Armas de fogo, pólvora, munição especial, granadas | Mineiro, Catador | Engineering (WoW); serve ao Atirador |
| Seleiro e Curtidor | Forja | Couro trabalhado, gibões, selas, alforjes (espaço de inventário) | Vaqueiro | Leatherworking (WoW) |
| Joalheiro e Ourives | Forja | Anéis, colares, brincos, broches e relíquias (os acessórios do jogo) | Mineiro, Pescador | Jewelcrafting (WoW) |
| Rendeira e Tecelã | Saber | Roupas de pano, renda de bilro, bolsas, **cosméticos craftáveis** | Catador | Tailoring (WoW) |
| Rezadeira e Boticária | Saber | Poções, garrafadas, unguentos, rezas que dão buffs temporários | Catador, Pescador | Alchemist (RO), Alchemy (WoW) |
| Cozinheiro de Feira | Saber | Comidas com buff (baião de dois, paçoca de carne, rapadura) | Vaqueiro, Pescador, Catador | Cooking (WoW/RO) |
| Cordelista | Saber | Escreve e imprime **cordéis**, que se engastam no equipamento (o lugar das cartas do RO) | Folhetos dropados, tinta, papel, matriz de xilogravura | Cartas (RO), Inscription (WoW) |
| Afinador de Lume | Saber | Mexe nas **opções aleatórias** do equipamento: avalia, afina, rerrola e transfere | Lascas de Lume, essências de itens desmanchados | Tripods (Lost Ark), Masterworking (Diablo IV), Occultist (Diablo IV) |

Os 3 ofícios em destaque (Ferreiro, Cordelista e Afinador) são os que mexem num item que você já tem. Eles formam a "jornada do item", descrita na seção própria mais abaixo.

**Suposição:** o jogador escolhe livremente quantos ofícios quiser, sem limite de 2 como no WoW clássico. O limite é o tempo, não uma trava. Isso combina com o mundo próprio de cada jogador, mas reduz a dependência do mercado. A alternativa é o modelo do Lost Ark (todos fazem tudo, com níveis separados).

## Progressão dos ofícios

Cada ofício tem 5 graus de 20 níveis (100 no total), e cada grau é liberado por uma quest de mestre numa cidade diferente. Assim o ofício também conduz o jogador pelo mapa, no espírito do leveling não linear.

| Grau | Níveis | Título | Onde se aprende (proposta) | O que libera |
| --- | --- | --- | --- | --- |
| 1 | 1–20 | Aprendiz | Qualquer vila | Receitas básicas, materiais comuns |
| 2 | 21–40 | Oficial | Fortaleza (Casa Studart) | Itens de qualidade, primeiros cosméticos craftáveis |
| 3 | 41–60 | Mestre de Banca | Quixadá ou Sobral | Receitas regionais, refino até +7 |
| 4 | 61–80 | Mestre de Casa | Cidade da Casa que você honrou | Receitas exclusivas da Casa (pecado ou virtude) |
| 5 | 81–100 | Lendário | Quest com um Faminto ou um deus antigo | Itens de assinatura, com o nome do artesão gravado |

Como se ganha nível: fazer receitas novas dá muito XP, repetir dá pouco (a cor da receita mostra isso, como no WoW). Encomendas de NPCs ("Pedidos da Feira") dão XP e reputação, no lugar do grind puro.

Ligação com as Casas de coronéis: cada Casa tem receitas próprias que seguem seu pecado ou virtude. Exemplo: a Casa da Gula (Queiroz, Quixadá) ensina banquetes com buffs fortes e um efeito colateral; a virtude correspondente ensina a versão moderada. A reputação com a Casa libera essas receitas, e servir uma Casa pode fechar a rival.

Ligação com as classes: nenhum ofício é exclusivo de classe, mas cada classe tem uma afinidade (+10% de XP no ofício). Proposta: Espadachim com Ferreiro, Atirador com Armeiro, Arqueiro caçador com Vaqueiro, Arqueiro músico com Cordelista, Acólito com Rezadeira e Mago com Afinador de Lume. Além da afinidade, cada classe tem um serviço próprio (veja "Serviços entre classes").

## Crafting

Todo equipamento nasce com uma raridade, e a raridade decide quantas opções aleatórias e quantos encaixes de cordel ele pode ter. Fabricar dá controle sobre o item; dropar dá tetos mais altos e opções únicas. Tudo o que se faz com o item depois de pronto está em "Jornada do item".

**Raridades.**

| Raridade | Opções aleatórias | Encaixes de cordel (máx.) | Teto de cada opção | De onde vem |
| --- | --- | --- | --- | --- |
| Comum (branco) | 0 | 1 | — | Craft grau 1, monstros comuns |
| Incomum (verde) | 1 | 1 | 40% do teto máximo | Craft grau 2, monstros |
| Raro (azul) | 2 | 2 | 60% | Craft grau 3, elites, baús |
| Épico (roxo) | 3 | 3 | 80% | Craft grau 4, chefes regionais |
| Lendário (laranja) | 4 | 4 | 100% | Craft grau 5 raro, chefes de Casa, Famintos |

**Opções aleatórias e proficiência.** Cada opção tem um tipo (ataque, crítico, resistência a fogo, dano contra cangaceiros etc.) e um valor sorteado entre o mínimo e o teto da raridade. A tela do item mostra esse valor como **proficiência**: no seu exemplo, "+5 de ATK" numa arma Lendária cujo teto é +10 aparece como 50%. A proficiência é o que o Afinador de Lume trabalha depois.

**Fabricar.** A receita define a base (tipo de arma, atributos base). O nível do ofício e a qualidade dos materiais definem a chance de cada raridade. Para dar ao craft uma vantagem sobre o drop, o artesão pode usar um **catalisador** (uma pedra preciosa ou lasca de Lume) que garante o tipo de 1 opção: um rubi garante ATK, uma água-marinha garante resistência. O valor continua sorteado.

**O que o drop tem e o craft não.** Itens de chefe podem vir com uma **opção única** ("Disparos ricocheteiam no 1º inimigo") que nenhuma receita fabrica. É isso que dá vontade de transferir essa opção para o item que você já ama (veja Fusão).

**Joias (acessórios).** O Joalheiro faz anéis, colares, brincos e broches. Cada joia tem 1 opção fixa dada pela pedra engastada e as opções aleatórias da raridade. Trocar a pedra troca a opção fixa, então uma joia boa acompanha o jogador por muito tempo.

**Cordéis (no lugar das cartas).** O cordel é um folheto com título e xilogravura que se engasta no equipamento e dá um efeito: "O Romance do Carcará: +15% de dano contra voadores", "A Peleja do Vaqueiro com a Onça: +10% de esquiva contra feras". Os cordéis vêm de 2 fontes:

- **Drop pronto:** raro (0,01% a 0,1%, como as cartas do RO), traz os efeitos mais fortes e os de chefe.
- **Escrito pelo Cordelista:** monstros dropam **folhetos** (fragmentos) com frequência; o Cordelista junta folhetos do mesmo monstro, tinta e uma matriz de xilogravura para imprimir o cordel.

Cordéis têm 4 níveis: Folheto de Feira, Romance, Peleja e Cordel de Ouro. O Cordelista pode **reeditar** 3 cordéis iguais em 1 do nível acima. Engastar é permanente; o Cordelista retira o cordel com custo em réis e 70% de chance de devolvê-lo inteiro.

**Suposição:** coloquei Lendário acima de Épico, como no WoW e no Diablo. Na sua mensagem a ordem veio ao contrário; diga se quer assim.

## Jornada do item

Um item pode acompanhar o jogador pelo jogo inteiro, porque há 6 formas independentes de investir nele. Cada forma é de um ofício ou classe diferente, o que cria comércio de serviços no hub.

| Camada | Quem faz | O que muda no item | Risco |
| --- | --- | --- | --- |
| 1. Refino (+1 a +15) | Ferreiro | Atributos base (dano, defesa) | Perde material; acima de +8 volta 1 nível |
| 2. Cordéis | Cordelista | Efeitos engastados | Nenhum ao engastar |
| 3. Afinação | Afinador de Lume | Proficiência e tipo das opções aleatórias | Depende do modo (abaixo) |
| 4. Fusão | Ferreiro + Afinador | Absorve algo de outro item | O item doador é destruído |
| 5. Ascensão de raridade | Ferreiro | Sobe 1 raridade e abre 1 opção e 1 encaixe | Materiais de chefe; nunca falha |
| 6. Visual | Rendeira, loja, drops | Só a aparência (traje por cima) | Nenhum |

**Refino.** Segue o RO, com rede de segurança: +1 a +4 com 100%; +5 a +7 entre 60% e 40%, e a falha só gasta material; +8 a +10 entre 30% e 10%; +11 a +15 entre 8% e 3%, e a falha volta 1 nível. O item nunca quebra. Cada falha enche a barra de **Persistência** (o pity do Lost Ark), que garante o sucesso quando enche.

**Afinação: 3 modos, do seguro ao arriscado.** É aqui que entra a sua ideia de levar uma opção de 50% a 100%.

| Modo | O que faz | Se der errado |
| --- | --- | --- |
| Afinar | Sobe 3 a 8 pontos de proficiência por tentativa, pagando Lume. Lento e caro, mas sempre funciona. O Afinador comum para em 90% | Nunca falha |
| Apostar | Sorteia uma nova proficiência entre 30% e 100% | Se cair abaixo da atual, a opção some e o encaixe fica vazio para uma nova rolagem. O item fica |
| Reforjar | Troca o tipo da opção por um que você escolhe (ex.: crítico vira ATK), com 50% de chance | O item é destruído, exceto se estiver Benzido: aí perde só a opção |

Os últimos 10% (de 90% a 100%) só um Mago consegue afinar. É o serviço mais caro do jogo e dá motivo para procurar outro jogador.

**Fusão (absorver um item).** Você dropou uma arma nova muito forte, mas gosta da sua arma antiga, pela aparência ou pela história. A fusão sacrifica a nova (doadora) para a antiga ganhar 1 destas coisas, à escolha:

- **1 opção** da doadora, com a proficiência que ela tem, inclusive opção única de chefe (máx. 1 única por item).
- **O nível base** da doadora, para a arma antiga não ficar fraca no fim do jogo (refino, cordéis e opções continuam).
- **Só a aparência**, que vira um traje desbloqueado na coleção.

Doadora e receptora precisam ser do mesmo tipo de encaixe (arma com arma, anel com anel). É a mesma ideia do Occultist do Diablo IV e da transferência de Lost Ark, mas com escolha de 1 coisa por fusão.

**Crônica do item.** Cada item guarda sua história: onde dropou ou quem o fabricou, quantos chefes derrotou e por quais mãos passou. Marcos da crônica (100 chefes, 1 Faminto) dão título e efeito visual ao item, sem atributo. É o que transforma "gostei de como dropou" em apego.

## Serviços entre classes

Cada classe tem um serviço que só ela faz no nível máximo, e esses serviços são vendidos no hub. Quem joga sozinho encontra uma versão pior com NPCs, para que nada fique bloqueado.

| Classe | Serviço | Efeito | Versão de NPC |
| --- | --- | --- | --- |
| Mago | Afinação Plena | Leva opções de 90% a 100% | Não existe (só jogador) |
| Acólito | Benzimento | O item benzido não é destruído na Reforja nem cai de nível no refino (1 tentativa) | Rezadeira do santuário, 3x mais cara |
| Espadachim | Têmpera | +5% de chance no refino de armas brancas e armaduras | Nenhuma |
| Atirador | Calibragem | Na Aposta em armas de fogo, o mínimo sobe de 30% para 50% | Armeiro da cidade, mínimo 40% |
| Arqueiro (músico) | Cantoria | Ao reeditar cordéis, 15% de chance de pular 1 nível; retirar cordel devolve 100% | Nenhuma |

**Como o serviço é vendido sem golpe.** O jogador anuncia uma Banca de Serviço no hub com preço por tentativa. O dono do item entrega item, materiais e pagamento ao **Cartório**, que segura tudo; o prestador executa sem nunca poder ficar com o item, e o resultado volta sozinho. O mesmo serve para **Encomendas**, como os crafting orders do WoW: "preciso de uma espingarda Rara com catalisador de rubi, pago 4.000 réis".

**Reputação do artesão.** Item fabricado leva o nome de quem o fez, e cada banca mostra quantos serviços o prestador já fez e com que sucesso. Isso transforma ofício em identidade social, como as bancas famosas do RO.

## Economia

A economia usa os réis (já na demo) como única moeda de jogo, ganha só jogando, e uma moeda premium separada, os **Vinténs de Prata**, que só compra cosméticos. As duas nunca se convertem entre si. Esse é o ponto que mais protege contra pay-to-win e contra o mercado negro de ouro.

**Onde os réis entram e saem.** Toda economia online infla se as saídas não forem maiores que as entradas; o RO e o WoW sofreram com isso. Proposta de equilíbrio:

| Entra no jogo (fontes) | Sai do jogo (sumidouros) |
| --- | --- |
| Drop de monstros e baús | Reparo de equipamento |
| Venda de itens a NPC (preço baixo) | Taxa do Cartório: 5% sobre cada venda no Mercado |
| Recompensa de quests e Pedidos da Feira | Taxa de anúncio no Mercado (não devolvida) |
|  | Custo de refino, afinação, fusão e retirada de cordel |
|  | Casa de Penhor: viagem rápida, aumentar baú |
|  | Receitas e ferramentas compradas de mestres |

**Hub e Mercado da Feira.** O hub (proposta: o Mercado Central de Fortaleza) tem um Mercado da Feira estilo casa de leilão e bancas de jogador estilo "vending" do RO, em que o personagem fica sentado vendendo enquanto o jogador está offline. Bancas são um sucesso social do RO e geram cosméticos naturais (toldo, carro de boi, placa).

**Itens vinculados.** Para que o mercado não substitua o jogo:

- Equipamento do chefe e itens Lendários: vinculam ao personagem.
- Materiais, consumíveis, cordéis e equipamento craftado: livres para trocar.
- Cosméticos da loja: vinculam à conta (proposta; veja a pergunta 4).

**Coop e drops compartilhados.** Seguindo docs/rede.md da demo: o dono do mundo tem autoridade, cada jogador recebe o próprio drop (sem disputa), e troca só acontece no hub, validada no servidor. Nós de coleta também são por jogador, então o visitante coleta no mundo do anfitrião sem tirar nada dele.

**Preço regional.** Cada Casa de coronel cobra taxas diferentes no seu território: a Avareza (Studart) taxa mais o comércio em Fortaleza, a virtude oposta reduz. Isso dá sabor e cria rotas de mascate entre cidades.

## Personalização

A personalização tem 6 frentes, e todas usam o mesmo princípio: a aparência é separada dos atributos. É isso que permite vender cosméticos sem vender poder.

| Frente | Como funciona | Referência validada |
| --- | --- | --- |
| Criação de personagem | Tom de pele, rosto, 12+ penteados, cor de cabelo e olhos. Penteado e cor mudam depois num barbeiro de feira | RO (estilista), WoW (barbearia) |
| Visual sobre equipamento | Cada peça tem um encaixe de "Traje" por cima; o atributo vem do equipamento, a aparência do traje | Costume do RO, transmog do WoW |
| Chapéus e acessórios de cabeça | Camadas de topo, meio e baixo (chapéu de couro, óculos de soldador, cachimbo). É o cosmético mais forte da identidade RO | Headgears do RO |
| Companheiros animais | Pets que seguem o jogador e mudam de humor com comida: cabrito, carcará, galo de briga, jumento, cachorro vira-lata. Sem atributos de combate (o cão do Caçador é da classe, outro sistema) | Pets do RO, mascotes do WoW |
| Montarias | Jumento, cavalo crioulo, boi de sela, carroça a vapor. Mesma velocidade para todas; muda só o visual | Montarias do WoW, Lost Ark |
| Rancho (moradia) | Um terreno instanciado no seu mundo: casa de taipa que evolui, roçado, curral para os animais domados e bancadas de ofício. Visitantes no coop podem ver | Stronghold do Lost Ark, Serenitea Pot do Genshin |

Também entram: tinturas (4 canais por peça), gestos e emotes, títulos ganhos em quests, efeitos de arma (brilho de Lume no cano), molduras de retrato e decoração da banca no Mercado.

**Suposição:** o Rancho entra na v1 e não na demo. É o sistema que mais vende cosméticos (móveis, decoração) e o que mais prende o jogador, mas custa arte e código.

## Monetização por cosméticos

O modelo proposto é jogo base sem assinatura, com loja de cosméticos e um passe de temporada, todos pagos em Vinténs de Prata. Esse é o modelo de Path of Exile e Warframe, que provaram que dá para sustentar um RPG de ação só com aparência.

**O que se vende:**

| Produto | Exemplo na ambientação | Observação |
| --- | --- | --- |
| Trajes completos | "Coronel de Linho Branco", "Cangaceira de Couro", "Maquinista da Ferrovia" | Carro-chefe da loja |
| Chapéus e acessórios | Chapéu de couro estrelado, cartola de vapor, coroa de flores de mandacaru | Venda avulsa, preço baixo |
| Montarias e pets visuais | Jumento de fita colorida, carcará de bronze mecânico | Sem atributo |
| Decoração do Rancho e da banca | Rede de varanda, oratório, toldo de feira | Só v1 |
| Efeitos e emotes | Rastro de Lume, dança de xaxado, gesto de benzer | Baratos, impulsivos |
| Conveniência sem poder | Espaço extra no baú, slots de personagem, troca de nome | Padrão aceito pela comunidade (PoE) |
| Passe de temporada | Trilha grátis e trilha paga, só cosmética, tema de cada temporada (São João, Romaria, Festa do Mar) | Temporadas de 10 a 12 semanas |

**O que nunca se vende** (regra escrita do projeto):

- Atributos, equipamento ou materiais de crafting.
- Chance de refino ou de afinação, Benzimento, proteção contra falha ou carga de Persistência.
- Bônus de XP, drop ou de réis.
- Conversão de Vinténs em réis ou o inverso.
- Conteúdo de história, classes ou regiões (podem ser expansões pagas, mas não itens de loja).

**Caixas aleatórias.** O RO e o Lost Ark vivem de caixas, mas elas trazem risco legal e de reputação, e a regulamentação está apertando no Brasil e na Europa. Proposta: sem caixas pagas. Se houver, só com chances públicas e garantia após N aberturas.

**Cosméticos que se ganham jogando** são tão importantes quanto os vendidos. Os trajes mais raros (o Lendário de cada Casa, o chapéu de um Faminto derrotado) só vêm do jogo. Isso faz o cosmético pago parecer escolha e o ganho parecer prestígio. A Rendeira também fabrica cosméticos, que podem ser vendidos por réis no Mercado.

## Direção de arte para cosméticos

Para vender cosméticos, o personagem precisa ser montado em camadas, como no RO: corpo, cabelo, roupa e 3 encaixes de cabeça desenhados separados e sobrepostos em tempo real. Na nossa pipeline (sprites pré-renderizados em 8 direções a partir do Blender), cada peça vira uma folha de sprites própria, renderizada com o mesmo esqueleto, câmera e animações do corpo.

Camadas propostas, de trás para a frente:

1. Capa ou costas (mochila, rifle nas costas)
2. Corpo base (pele)
3. Traje (calça, camisa, gibão)
4. Arma (troca por classe)
5. Cabelo
6. Cabeça: baixo (lenço, cachimbo), meio (óculos, máscara), topo (chapéu)
7. Efeito (brilho de Lume, poeira)

Cada traje novo custa cerca de 8 direções × o número de animações da classe em frames, mas o render é automático depois que o modelo 3D existe. Esse é o motivo de manter a pipeline do Blender: um artista modela, o script renderiza.

**Mudança de proporção.** O doc de arte propunha proporção humana "Regular". Para a identidade RO e para que chapéus e acessórios sejam visíveis numa câmera isométrica, recomendo cabeça maior (cerca de 1/4 a 1/5 da altura, "semi-chibi"). Chapéu pequeno em cabeça pequena não vende. Isso exige ajustar os modelos Quaternius ou trocar a base.

**Animais.** Os animais entram em 3 papéis com o mesmo modelo: fauna do mundo (coleta do Vaqueiro), pets cosméticos e montarias. Prioridade da fauna da Caatinga: jumento, bode, boi, carcará, cachorro, galo, tatu, preá, cascavel e onça-parda. Os packs de animais do Quaternius cobrem boi, cavalo e cachorro; o resto precisa ser modelado.

## O que entra na demo e na v1

Para a próxima demo, recomendo só o mínimo que prova as 3 ideias centrais: personagem em camadas, um ciclo de coleta e crafting, e um cosmético visível. O resto fica para a v1.

| Sistema | Próxima demo (porto de Fortaleza) | v1 |
| --- | --- | --- |
| Personagem em camadas | Corpo + 2 trajes + 3 chapéus do Atirador, trocáveis num baú | Todas as classes e camadas |
| Ofícios | Armeiro e Pescador, grau 1 | Os 13 ofícios, 5 graus |
| Crafting | 5 receitas (munição, curativo, comida de peixe) com qualidade | Receitas regionais e de Casa |
| Refino | Ferreiro do porto, +1 a +7, com Persistência | Até +15 |
| Opções e cordéis | Armas com raridade e opções, Afinar e Apostar, 1 cordel do chefe O Cobrador | Bestiário completo |
| Animais | 1 pet (cachorro do cais) e fauna de fundo | Pets, montarias, doma |
| Economia | Réis e venda a NPC | Mercado da Feira, bancas, taxas |
| Loja de cosméticos | Tela falsa, sem pagamento, para testar apresentação | Loja e passe de temporada |
| Rancho | Não entra | Entra |

O código da demo já tem inventário por jogador, catálogo de itens (réis, lasca de Lume, pólvora fina) e drop instanciado, então o Armeiro e o refino se apoiam no que existe. A thread da demo jogável implementa quando o recorte for aprovado.

## Perguntas para o Ulisses

Tudo acima é proposta. Estas respostas mudam o desenho de forma relevante:

- [ ] **Limite de ofícios:** livre (todos podem fazer tudo, mais solo) ou no máximo 2 de produção por personagem (mais comércio no hub)?
- [ ] **Refino que quebra o item:** manter a proposta sem quebra, ou aceitar quebra como no RO, sabendo que nada de proteção será vendido?
- [ ] **Caixas aleatórias:** nenhuma caixa paga (proposta) ou caixas com chances públicas e garantia?
- [ ] **Cosméticos pagos trocáveis:** vinculados à conta (proposta, mais seguro) ou vendáveis no Mercado por réis (mais RO, abre espaço para mercado negro)?
- [ ] **Proporção dos personagens:** passar para semi-chibi, cabeça maior estilo RO, para os chapéus aparecerem?
- [ ] **Modelo de negócio:** jogo gratuito com loja, ou jogo pago (preço único) com loja só de cosméticos?
- [ ] **Nomes:** Vinténs de Prata, cordel, folheto, Afinador de Lume, Persistência, Rancho, Mercado da Feira e os nomes dos ofícios servem?
- [ ] **Recorte da demo:** aprova a tabela da seção anterior para a thread da demo implementar?

Novas perguntas sobre a jornada do item:

- [ ] **100% só com Mago:** ok deixar os últimos 10% de afinação exclusivos de jogador Mago, sem NPC? Isso empurra o comércio, mas trava quem joga só sozinho.
- [ ] **Reforjar destrói o item:** ok, sabendo que o Benzimento do Acólito protege? Ou a pior falha deve ser só perder a opção?
- [ ] **Fusão:** 1 escolha por fusão (opção, nível base ou aparência) ou levar tudo de uma vez?
- [ ] **Serviços das classes:** os 5 serviços da tabela fazem sentido? Faltam os de linhas específicas (ex.: Acólito impuro, Monge).

Suposições usadas sem confirmação: as Casas e cidades da proposta de lore (Studart, Queiroz etc.), o hub no Mercado Central de Fortaleza e o modelo de rede de docs/rede.md.
