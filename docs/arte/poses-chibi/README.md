# Personagens em jogo · Estudo de poses chibi

**Estudo arquivado em 1 de dezembro de 2026.** Ulisses rejeitou o resultado visual desta rodada para os personagens em jogo e solicitou uma nova direção anime a partir das imagens enviadas. Os arquivos abaixo documentam essa exploração. O [caderno ilustrado](../proposta-elenco/Proposta-visual-do-elenco.pdf) é a referência aprovada para figurinos, retratos, telas e fundos.

[Galeria interativa](Elenco-em-movimento.html) · [Classes animadas](Classes-em-movimento.gif) · [Inimigos animados](Inimigos-em-movimento.gif) · [Pacote editável](Sprites-do-cais.zip)

Na galeria, escolha um personagem e uma direção. Pause durante a ação e use as setas para comparar os quadros. As classes aparecem com as mãos livres e com equipamento, na mesma fase. A escala 1× corresponde a um quadro de 128 pixels de largura em CSS. As oito vistas incluem costas e os dois perfis.

## O que procurar no gesto

| Personagem | Leitura proposta |
| --- | --- |
| Espadachim | Avança atrás do escudo redondo. O sabre ultrapassa a mão que segura o escudo durante o golpe. |
| Mago | Segura o grimório aberto e afasta a mão de conjuração para que o Lume apareça fora do contorno do rosto. |
| Arqueiro | Afasta a mão do arco da que recolhe a corda. Na guarda, já há espaço entre as duas. |
| Acólito | Abre a palma da bênção. As contas pendem da outra mão. A estola desenha duas faixas verticais no tronco. |
| Atirador | Com as mãos livres, recolhe os punhos. Com a garrucha, alonga um braço enquanto a outra mão fica junto à cintura. |
| Devedor | O capuz conduz a investida. As tiras de papel ficam atrás e dão direção à silhueta. |
| Fuliginoso | Apoia o peso nos braços, baixa o ombro e abre uma varrida lateral. O brilho frio entre o carvão destaca o olhar. |
| Autômato de Lume | Mantém os dois pés sob a caldeira. O braço mecânico avança e se alinha à direção da descarga. |
| O Cobrador | Mantém o livro-caixa perto do peito e abre o gesto da outra mão para indicar o alvo. |
| Capanga dos Studart | A guarda reúne peixeira e cotovelo perto do corpo. O avanço revela o comprimento da lâmina curta. |
| Atirador de aluguel | Sustenta o rifle entre as duas mãos. A coronha e o cano produzem uma linha contínua que o distingue do capanga. |

## Formato de autoria

Cada matriz tem 128×128 px, fundo transparente e origem de chão em (64, 107). Os adereços podem ultrapassar a projeção dos pés. A sombra vista na galeria pertence à apresentação. Os PNGs preservam a transparência.

| Movimento na ordem da folha | Quadros | Duração por quadro | Elenco |
| --- | ---: | ---: | --- |
| Repouso | 4 | 200 ms | Todos |
| Caminhada | 6 | 120 ms | Todos |
| Guarda de combate | 4 | 170 ms | Todos |
| Ação de classe ou ataque | 5 | 115 ms | Todos |
| Dano | 3 | 130 ms | Todos |
| Queda | 4 | 155 ms | Todos |
| Sentar | 4 | 195 ms | Cinco classes |

As cinco classes têm sequências completas livres e equipadas. Os seis inimigos têm seu próprio conjunto. O mestre editável preserva nove camadas de pintura, incluindo cabelo e chapéu, rosto, traje, braços, mãos e equipamento. Ao criar um personagem da mesma família, comece pelo repouso de frente em três quartos, conserve a origem e ajuste cabelo e figurino. Reveja o contato entre dedos e objeto na guarda, no preparo e no alcance máximo. Confira também a silhueta de costas e nos dois perfis.

## Arquivos do pacote

| Pasta | Conteúdo |
| --- | --- |
| Poses-base | Onze PNGs transparentes no tamanho nativo, em repouso e virados para sudeste. As cinco classes começam com as mãos livres. |
| Piskel | Um projeto por personagem, variante e direção. No editor, todas as ações ficam em sequência. Os quadros de repouso começam no 1, caminhada no 5, guarda no 11, ação no 15, dano no 20, queda no 23 e sentar no 27. O projeto Piskel usa prévia uniforme de 8 fps. A galeria e o ACT reproduzem o tempo por ação. |
| PNG | Uma folha por direção, com um movimento por linha e até seis quadros por linha. As células livres depois do fim da animação são transparentes. |
| RO | Dezesseis pares SPR 2.0 e ACT 2.3. Abra os dois arquivos de mesmo nome no editor de animação. Cada bloco de oito ações segue sul, sudoeste, oeste, noroeste, norte, nordeste, leste e sudeste. |
| Demo-64x96 | Cinco exportações que seguem a grade da demo, com nomes de arquivo correspondentes ao Atirador, aos dois bandidos, ao Devedor e ao Cobrador. Cada arquivo contém oito vistas e a seleção de repouso, quatro passos, dois quadros de ataque e dano, com origem em (32, 86). A escala é fixa por ator para acomodar seu maior gesto. |
| atlas.json | Mapa das direções, variantes, quadros e durações de todos os atores. |

As animações foram montadas com os módulos de quadros, camadas e serialização do Piskel. Os leitores ACT e SPR do roBrowser reconstruíram todos os 3.648 quadros. A comparação verificou pixels, transparência, posição e duração. Uma segunda comparação recompôs as camadas dos 128 projetos Piskel e conferiu o resultado contra as folhas PNG. As cinco folhas reduzidas foram exportadas para avaliação antes de sua integração na demo.

Referências de ferramentas e formatos: [Piskel](https://github.com/piskelapp/piskel), [roBrowser](https://github.com/vthibault/roBrowser), [formato SPR](https://ragnarokresearchlab.github.io/file-formats/spr/), [formato ACT](https://ragnarokresearchlab.github.io/file-formats/act/).
