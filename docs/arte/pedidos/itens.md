# Pedidos de arte: ícones de itens (consumíveis, materiais e cordéis)

> **Disponível na release de teste.** Os 64 PNGs desta ficha ilustram consumíveis, materiais e cordéis na bolsa, nos atalhos e no chão. As pranchas, o índice de IDs e o exportador estão nas [fontes de arte do inventário](../../../tools/sprites/icones_inventario/README.md).
> Dados: [`data/catalogo/consumiveis.json`](../../../data/catalogo/consumiveis.json), [`materiais.json`](../../../data/catalogo/materiais.json), [`cordeis.json`](../../../data/catalogo/cordeis.json) e as tabelas de drop em [`loot.json`](../../../data/catalogo/loot.json). Regras: [status e equipamentos](../../design/status-e-equipamentos.md), seções 4.6 e 5, e [ofícios e economia](../../design/oficios-economia-v0.1.md).

[Caderno de objetos da demo](../Inventario-de-Fortaleza.webp)

Legenda e formato geral: [README desta pasta](README.md). Os ícones dos equipamentos ficam no pedido dos equipamentos.

## Onde a arte entra

- **Arquivo:** um PNG por ícone em `assets/interface/itens/<id>.png`, com **64 × 64 px** e fundo transparente (`regras.json` → `icones`). O campo `"icone"` do item pode apontar para o id de outro ícone; é assim que os 4 níveis de um cordel dividem a mesma capa.
- **Na tela:** a célula da bolsa tem 64 px; na barra de itens (teclas 1 a 4), o ícone aparece menor, por volta de 32 px. Precisa ler pequeno: silhueta forte, contorno escuro, luz de cima e da esquerda, o objeto em 3/4 ocupando uns 80% da célula.
- **Sem moldura:** a bolsa desenha a moldura na cor da raridade em volta da célula. O ícone não traz moldura, fundo nem sombra de chão. A única exceção são as molduras de nível dos cordéis, que vêm em PNG separado (abaixo).
- **Estilo:** o mesmo dos ícones de técnica (`assets/interface/tecnicas_anime.png`) e das marcas de estado: Ceará de 1850, noir e industrial, com latão, couro, barro, palha, papel pardo, fuligem e Lume azul. Objetos de feira, de botica e de oficina, nada de frasco de poção de videogame, coração, cristal mágico genérico ou símbolo moderno. Nenhuma letra legível (rótulos e títulos são riscos ou blocos).
- **Cuidados de canon:** a fé que aparece é a do catolicismo popular (água benta, vela, fita de santo). Nada de símbolo de religião indígena ou afro-brasileira. Brasão de Casa só onde o pedido disser.
- **Troca:** basta salvar o PNG com o nome do id; abrir o projeto no editor gera o `.import`, e os dois entram no repositório. Sem o PNG, a bolsa mostra a moldura da raridade com o nome.

Total: **16 consumíveis + 33 materiais + 11 capas de cordel + 4 molduras de nível = 64 PNGs.**

## Ordem de prioridade

1. **Demo (greve do porto):** os 16 consumíveis, as 6 capas de cordel dos inimigos da demo com as 4 molduras, e os materiais que caem na greve: `folheto_capanga`, `papel_de_embrulho`, `algodao_em_rama`, `limalha_de_ferro_velho`, `folheto_capanga_rifle`, `salitre`, `folheto_fuliginoso`, `fuligem_assentada`, `folheto_automato_de_lume`, `engrenagem_de_latao`, `lingote_de_ferro_de_caldeira`, `folheto_devedor`, `promissoria_desbotada`, `tinta_de_jenipapo`.
2. **Fase 1 (até o nível 20):** o resto dos materiais e as capas das criaturas do Sertão Central, Litoral Leste, Serra de Baturité e da alma de botija.

## Cordéis: uma capa por cordel e 4 molduras de nível

O cordel é o lugar das cartas do Ragnarok: um folheto com título e xilogravura que se engasta numa parte do equipamento. Cada cordel existe em 4 níveis (Folheto de Feira, Romance, Peleja e Cordel de Ouro), que são 4 itens nos dados.

**Sim, dá para usar um ícone base por cordel e trocar só a moldura por nível.** Os 4 níveis de cada cordel têm `"icone": "cordel_<monstro>"` nos dados, e a bolsa desenha por cima a moldura do nível (`nivel_cordel` 0 a 3). São 11 capas e 4 molduras, em vez de 44 ícones. O que muda de um nível para o outro é o número, não a história, então a capa é a mesma. As quatro edições recebem o acabamento sobre a capa na bolsa.

### A capa (`assets/interface/itens/cordel_<monstro>.png`)

- Um folheto de cordel fechado, levemente de lado: livreto fino de papel barato, amarelado ou pardo, com a lombada grampeada ou costurada de linha.
- Na capa, a **xilogravura**: gravura em madeira, preto chapado sobre o papel, com hachuras de goiva, contorno grosso e figuras de frente ou de perfil, como nas capas de feira. Nada de cor dentro da gravura; a cor está no papel.
- Em cima, o título como 2 ou 3 blocos de letra de tipografia de feira, ilegíveis no tamanho do ícone.
- Sem fita, cordão nem moldura: isso é da moldura de nível.

| Ícone base (`icone`) | Título (depois do nome do nível) | Encaixa em | Raridade | Monstro | A capa (xilogravura) |
|---|---|---|---|---|---|
| `cordel_capanga` | do Capanga que Cobrava em Dobro | arma | Incomum | `capanga` (demo) | Capanga de chapéu de couro e peixeira na cinta, de pé no cais, com a mão espalmada cobrando um jangadeiro; atrás, o armazém Studart e dois sacos de moeda iguais, um de cada lado, como um par de olhos. |
| `cordel_capanga_rifle` | do Atirador que Mirou no Patrão | rosto | Incomum | `capanga_rifle` (demo) | Atirador deitado num telhado de telha-vã, rifle de pederneira apoiado na cumeeira; embaixo, a multidão da greve em traços miúdos e, numa sacada, um senhor de cartola sem perceber a mira. |
| `cordel_fuliginoso` | do Operário que Voltou de Fuligem | pescoço | Incomum | `fuliginoso` (demo) | Operário curvado, feito de fumaça em hachuras, saindo da boca de uma chaminé com a marmita ainda na mão; ao fundo, o relógio da fábrica marcando a hora do turno. |
| `cordel_automato_de_lume` | do Autômato que Não Dormia | traje | Raro | `automato_de_lume` (demo) | Autômato alto de ferro rebitado, caldeira acesa no peito, parado diante do portão do armazém sob uma lua cheia; pela janela de um sobrado, gente dormindo em redes. |
| `cordel_devedor` | do Devedor que Nunca Quitou | acessório | Incomum | `devedor` (demo) | Homem magro de chapéu na mão assinando um livro aberto sobre um balcão; a sombra dele, no chão, já está de pé e estende o braço comprido para fora da moldura. |
| `cordel_cobrador` | do Fraque Vazio | capa | Épico | `cobrador` (demo) | Fraque vazio caído no assoalho do armazém, com a cartola rolando; acima dele, um livro-caixa aberto do qual sobem nomes escritos, como fumaça. Nenhum rosto em parte alguma. |
| `cordel_filho_de_pedra` | do Filho-de-Pedra da Décima Galeria | mão secundária | Incomum | `filho_de_pedra` | Galeria de pedreira escorada em madeira, com uma lamparina pendurada; da parede se descola um homem de pedra com veios acesos, e um mineiro pequeno, de picareta, recua para a beira do quadro. |
| `cordel_cabra_cabriola` | da Cabra-Cabriola de Olho de Brasa | calçado | Incomum | `cabra_cabriola` | Cabra enorme descendo a encosta em disparada, chifres torcidos, olhos de brasa em branco sobre o preto; na frente, uma cerca de varas partida ao meio e, num canto, uma casinha de taipa com a porta fechada. |
| `cordel_afogado_sem_sombra` | do Navio que Voltava sem Sombra | chapéu | Incomum | `afogado_sem_sombra` | Marujo encharcado de pé na areia, sob a lua cheia, com o navio fantasma ao largo; o chão em volta dele é todo hachurado de sombra, menos o lugar onde a sombra dele deveria estar. |
| `cordel_alma_de_botija` | da Botija Sonhada | acessório | Raro | `alma_de_botija` | Homem cavando de noite ao pé de um juazeiro, com uma lamparina no chão; da cova aberta sai a boca de um pote de barro, e um vulto claro sobe para um carcará pousado no galho. |
| `cordel_lobisomem` | do Lobisomem da Lua de Sexta | arma | Raro | `lobisomem` | Lobo magro e enorme de pé na trilha da serra, com farrapos de camisa nos ombros, sob a lua cheia entre nuvens; atrás dele, a cerca de um cafezal e, no chão, um chapéu de palha caído. |

### As molduras de nível (`assets/interface/itens/moldura_cordel_<nivel>.png`)

PNG de 64 × 64 px, transparente no meio, desenhado para ficar por cima de qualquer capa. Precisa diferenciar os níveis a 32 px.

| Arquivo | Nível | `nivel_cordel` | Ideia |
|---|---|---|---|
| `moldura_cordel_folheto_de_feira.png` | Folheto de Feira | 0 | Um pedaço de barbante cru passando por cima do folheto, como os folhetos pendurados no cordão da feira, com um prendedor de madeira no canto. Sem moldura. |
| `moldura_cordel_romance.png` | Romance | 1 | O mesmo barbante e uma fita vermelha amarrada na lombada. |
| `moldura_cordel_peleja.png` | Peleja | 2 | Duas fitas cruzadas no canto, uma vermelha e uma azul (os dois cantadores da peleja), e cantoneiras de latão nos dois cantos de cima. |
| `moldura_cordel_cordel_de_ouro.png` | Cordel de Ouro | 3 | Moldura fina dourada em volta, cantoneiras de latão nos quatro cantos, fita dourada na lombada e um brilho discreto. |

Se preferir pintar cada nível inteiro, salve o PNG com o id do item (`cordel_capanga_romance.png` e assim por diante) e o campo `"icone"` sai dos dados. A capa base continua sendo a referência.

### Folhetos rasgados (materiais do Cordelista)

Os monstros deixam cair **folhetos rasgados**: o Cordelista junta 5 do mesmo monstro, tinta e papel e imprime o Folheto de Feira. O ícone é a metade da capa do cordel do mesmo monstro, rasgada. Dá para tirar da capa base, recortando, sem desenhar de novo. O chefe não tem folheto: o cordel dele só cai pronto.

| Id | Nome | Recorte |
|---|---|---|
| `folheto_capanga` | Folheto rasgado do Capanga | Metade rasgada da capa de `cordel_capanga`, com a borda de papel picotada e um vinco de dobra. |
| `folheto_capanga_rifle` | Folheto rasgado do Atirador de aluguel | Metade rasgada da capa de `cordel_capanga_rifle`, com a borda de papel picotada e um vinco de dobra. |
| `folheto_fuliginoso` | Folheto rasgado do Fuliginoso | Metade rasgada da capa de `cordel_fuliginoso`, com a borda de papel picotada e um vinco de dobra. |
| `folheto_automato_de_lume` | Folheto rasgado do Autômato de Lume | Metade rasgada da capa de `cordel_automato_de_lume`, com a borda de papel picotada e um vinco de dobra. |
| `folheto_devedor` | Folheto rasgado do Devedor | Metade rasgada da capa de `cordel_devedor`, com a borda de papel picotada e um vinco de dobra. |
| `folheto_filho_de_pedra` | Folheto rasgado do Filho-de-Pedra | Metade rasgada da capa de `cordel_filho_de_pedra`, com a borda de papel picotada e um vinco de dobra. |
| `folheto_cabra_cabriola` | Folheto rasgado da Cabra-Cabriola | Metade rasgada da capa de `cordel_cabra_cabriola`, com a borda de papel picotada e um vinco de dobra. |
| `folheto_afogado_sem_sombra` | Folheto rasgado do Afogado sem sombra | Metade rasgada da capa de `cordel_afogado_sem_sombra`, com a borda de papel picotada e um vinco de dobra. |
| `folheto_alma_de_botija` | Folheto rasgado da Alma de botija | Metade rasgada da capa de `cordel_alma_de_botija`, com a borda de papel picotada e um vinco de dobra. |
| `folheto_lobisomem` | Folheto rasgado do Lobisomem | Metade rasgada da capa de `cordel_lobisomem`, com a borda de papel picotada e um vinco de dobra. |

## Consumíveis

Usados pela bolsa e pela barra de itens (1 a 4). A comida só se come fora de luta.

| Id | Nome | Nível | Raridade | O que faz | Ideia para o ícone |
|---|---|---|---|---|---|
| `garrafada` | Garrafada | 1 | Comum | Cura 40% da vida | Garrafa de vidro verde com raízes e cascas boiando, rolha de sabugo. É a versão 64 px do ícone 15 de `tecnicas_anime.png` (a Garrafada da barra); manter a mesma garrafa. |
| `garrafada_forte` | Garrafada forte | 8 | Incomum | Cura 60% da vida; divide a recarga com a Garrafada | A mesma garrafa verde, mais escura e cheia até o gargalo, com barbante vermelho amarrado e uma raiz grossa de jurubeba encostada. |
| `lambedor_de_agriao` | Lambedor de agrião | 3 | Comum | Regeneração maior por 30 s, também em luta | Pote baixo de boca larga com xarope âmbar e uma colher de pau dentro; duas folhas de agrião no pé. |
| `garapa` | Garapa | 1 | Comum | Devolve 25 do recurso da classe | Caneco de flandres com caldo de cana amarelo-esverdeado e espuma, e um toco de cana descascado ao lado. |
| `rapadura` | Rapadura | 1 | Comum | Comida: +2 VIT e regeneração por 20 min | Tijolo marrom de rapadura meio embrulhado em palha seca de bananeira, com uma quina quebrada. |
| `tapioca_com_coco` | Tapioca com coco | 1 | Comum | Comida: +2 INT e recurso máximo por 20 min | Tapioca branca dobrada em meia-lua, com o coco ralado aparecendo na borda, sobre um pedaço de folha de bananeira. |
| `cuscuz_com_leite` | Cuscuz com leite | 5 | Comum | Comida: +2 FOR e vida por 30 min | Cuscuz amarelo em forma de cuscuzeiro num prato fundo de ágata branca de borda azul, com leite escorrendo. |
| `pacoca_de_carne_de_sol` | Paçoca de carne de sol | 8 | Incomum | Comida: +2 DES e +2 AGI por 30 min | Punhado de paçoca escura de carne com farinha dentro de um pilãozinho de madeira, mão de pilão encostada. |
| `cafe_coado` | Café coado | 3 | Comum | +6% de celeridade por 45 s | Coador de pano pingando café numa caneca de ágata, com um fio de vapor. |
| `mel_de_jandaira` | Mel de jandaíra | 6 | Incomum | Mais cura recebida e regeneração por 45 s | Cabacinha com tampa de sabugo, um fio de mel escorrendo e uma abelha pequena e escura, sem ferrão, pousada. |
| `aguardente_de_alambique` | Aguardente de alambique | 5 | Comum | Mais dano físico e coragem; menos DES, por 45 s | Garrafa de vidro grosso com cachaça transparente, tampa de palha trançada e um copinho de dose ao lado. |
| `tonico_de_lume_palido` | Tônico de Lume pálido | 6 | Incomum | Mais dano de Lume e fé por 45 s | Vidrinho de botica com rótulo de papel do Gabinete (sem letra legível) e um líquido azul-pálido que brilha fraco. |
| `unguento_de_aroeira` | Unguento de aroeira | 4 | Comum | Tira sangramento e veneno | Latinha redonda aberta com pomada vermelho-escura e uma lasca de casca de aroeira por cima. |
| `agua_benta` | Água benta | 4 | Comum | Tira medo e encanto | Garrafinha de vidro com rolha de cortiça e uma fita azul amarrada no gargalo; uma cruzinha pintada em branco no vidro. |
| `vela_benta` | Vela benta | 6 | Incomum | Resistência a cegueira, medo e encanto por 5 min (acender fora de luta) | Vela de cera amarelada, acesa, com uma fitinha de santo amarrada no meio e um pingo de cera escorrido. |
| `sais_de_cheiro` | Sais de cheiro | 10 | Incomum | Resistência a atordoar e derrubar e firme contra empurrões por 8 s | Frasquinho de vidro facetado com tampa de latão rosqueada; dentro, cristais brancos. |

## Materiais

Para os ofícios: o Cordelista imprime, o Ferreiro refina e os outros fabricam. As colunas "Ofício" e "De onde vem" estão nos dados (`oficio`, `origem`).

| Id | Nome | Raridade | Ofício | De onde vem | Ideia para o ícone |
|---|---|---|---|---|---|
| `tinta_de_jenipapo` | Tinta de jenipapo | Comum | cordelista | Feira; o Catador do Sertão tira do jenipapo verde | Tinteiro de barro com tinta azul-preta e um jenipapo verde cortado ao meio ao lado. |
| `papel_de_embrulho` | Papel de embrulho | Comum | cordelista | Feira e armazéns do porto; capangas e atiradores carregam | Maço de folhas de papel pardo dobradas e amarradas com barbante. |
| `taco_de_umburana` | Taco de umburana | Incomum | cordelista | Catador do Sertão (madeira de umburana) | Tábua clara de umburana com um desenho começado a goiva e a goiva encostada. |
| `promissoria_desbotada` | Promissória desbotada | Incomum | cordelista | Devedores e o Cobrador (Fortaleza) | Folha timbrada amarelada, com uma linha de assinatura em que o nome aparece pela metade, meio apagado, em tinta violeta. |
| `limalha_de_ferro_velho` | Limalha de ferro velho | Comum | ferreiro | Capangas, Autômatos de Lume e o ferro-velho do porto | Montinho de raspas e lascas de ferro escuro com um prego torto e um pedaço de ferradura. |
| `lingote_de_ferro_de_caldeira` | Lingote de ferro de caldeira | Raro | ferreiro | Autômatos de Lume, o Cobrador; fundição do Ferreiro | Barra de ferro escuro fundido, com rebites marcados de um lado e um brilho azul de Lume fraco nas bordas. |
| `minerio_de_ferro` | Minério de ferro | Comum | ferreiro | Mineiro das Serras; Filhos-de-Pedra | Pedra vermelho-ferrugem, pesada e angulosa. |
| `cascalho_de_veio` | Cascalho de veio | Incomum | mineiro | Filhos-de-Pedra; galerias das pedreiras de Quixadá | Pedra cinza rachada com um fio azul de Lume aceso atravessando. |
| `salitre` | Salitre | Comum | armeiro | Mineiro das Serras (locas de morcego); atiradores de aluguel | Pó branco cristalino numa cuia de cabaça, com uma colherzinha de raspar. |
| `engrenagem_de_latao` | Engrenagem de latão | Incomum | armeiro | Autômatos de Lume (Fortaleza) | Roda dentada de latão gasto, com um dente quebrado e graxa preta. |
| `chifre_retorcido` | Chifre retorcido | Incomum | armeiro | Cabras-Cabriolas (Sertão Central) | Chifre escuro torcido em espiral, com a ponta clara e uma brasa fraca na raiz. |
| `fuligem_assentada` | Fuligem assentada | Comum | afinador | Fuliginosos desfeitos (Fortaleza) | Montinho de pó preto fosco numa folha dobrada, com um último fio azul se apagando. |
| `agua_marinha_bruta` | Água-marinha bruta | Raro | joalheiro | Mineiro das Serras (garimpo de rio); almas de botija | Cristal azul-claro bruto, metade ainda coberto de crosta de rio. |
| `patacao_de_botija` | Patacão de botija | Raro | joalheiro | Almas de botija (todas as regiões) | Moeda grossa de prata, oxidada de verde, com a borda irregular e um brasão gasto (sem brasão de Casa). |
| `escama_de_camurupim` | Escama de camurupim | Incomum | joalheiro | Pescador e Jangadeiro; Afogados sem sombra | Escama larga e prateada, quase do tamanho da palma, com reflexo de madrepérola. |
| `couro_cru` | Couro cru | Comum | seleiro | Vaqueiro; Cabras-Cabriolas e lobisomens | Pele de bode esticada e seca, com a borda irregular e pelos curtos de um lado. |
| `fibra_de_caroa` | Fibra de caroá | Comum | seleiro | Catador do Sertão | Feixe de fibras claras de caroá amarradas no meio, com pontas soltas. |
| `pelo_de_lobisomem` | Pelo de lobisomem | Raro | seleiro | Lobisomens (Serra de Baturité) | Tufo de pelo cinzento e áspero, amarrado com um fio de linha. |
| `algodao_em_rama` | Algodão em rama | Comum | rendeira | Catador do Sertão; fardos do armazém do porto | Capulho aberto de algodão com o caroço aparecendo e um chumaço solto. |
| `cera_de_carnauba` | Cera de carnaúba | Comum | rezadeira | Catador do Sertão (carnaubais) | Bolo de cera amarelo-esverdeada, arredondado, com um pedaço de palha de carnaúba ao lado. |
| `casca_de_aroeira` | Casca de aroeira | Comum | rezadeira | Catador do Sertão | Lascas de casca avermelhada de aroeira, com uma folhinha verde. |
| `raiz_de_jurubeba` | Raiz de jurubeba | Comum | rezadeira | Catador do Sertão | Raiz retorcida, clara por dentro, amarrada com palha. |
| `sal_grosso` | Sal grosso | Comum | cozinheiro | Salinas do Litoral Leste; Pescador; Afogados sem sombra | Montinho de sal grosso em pedras brancas sobre um pano de saco. |

## Fora deste pedido

- Réis, lasca de Lume e pólvora fina também receberam as pinturas de 64 px. Seus IDs são `reis`, `lume` e `polvora_fina`.
- Os ícones e as camadas dos equipamentos estão no pedido dos equipamentos.
- Os sprites das criaturas da fase 1 (Filho-de-Pedra, Cabra-Cabriola, Afogado sem sombra, alma de botija e lobisomem) ficam para o [pedido dos mobs](mobs.md), quando elas entrarem no jogo.
