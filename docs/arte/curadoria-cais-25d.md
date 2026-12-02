# Direção de arte do cais de Fortaleza

Estudo de 1 de dezembro de 2026 para *A Greve do Porto*. O recorte combina um cenário 3D modular com o Atirador pré-renderizado em oito direções. A câmera ortográfica parte de uma vista em três quartos e pode girar 45° por vez. O objetivo é descobrir que materiais comprar ou reaproveitar e onde a autoria do projeto faz maior diferença.

![Estudo do cais com a volumetria e as texturas Kenney, o Atirador e a jangada](cais-25d-previa.jpg)

**Leitura da cena.** O volume do armazém, a roldana com carga e a jangada de vela triangular explicam a atividade do cais. O piso tem juntas muito contrastadas e repetidas. Elas disputam atenção com o lenço e a mão do Atirador. O próximo acabamento que eu escolheria é uma faixa de pedra gasta no percurso do jogador, com as marcas mais fortes concentradas junto à carga. Para dar endereço ao armazém, faria a fachada em reboco caiado com embasamento de pedra, portas de madeira e a identificação da Casa Studart.

A prévia foi renderizada fora do Godot a partir dos modelos, texturas, posições, enquadramento e folha da cena. Luz, sombras e filtragem podem diferir no motor. A doca é um diorama para comparar escala, oclusão e movimento.

[Ver o giro em oito ângulos e o percurso entre as caixas](cais-25d-giro.webp). A animação usa o mesmo renderizador externo. As dependências e as 64 combinações de movimento e ângulo da câmera foram verificadas. A execução interativa no Godot e a medição no navegador estão pendentes.

## O que aproveitar das referências enviadas

| Referência | O que observar | Aplicação em Einhenhar |
| --- | --- | --- |
| [Hunter sentado, visto de sudoeste](https://nozomi.arege.jp/ro/#Male+Hunter+Color6+Hair8+Green+Item18802+Item436007+Sit+SouthWest+Left) | A pose sentada muda o desenho do tronco e das pernas. O simulador deixa variar direção do corpo, cabeça e adereços. | Esboçar o jangadeiro em repouso apoiado no remo. Chapéu e ombro devem continuar distinguíveis quando o tronco se inclina. |
| [Simulador RateMyServer](https://ro-character-simulator.ratemyserver.net/) | Comparar parada, caminhada, ataque e impacto com o mesmo equipamento. | Avaliar o braço do Atirador em três instantes visíveis na demo: repouso, arma levantada e recuo. |
| [Pin de personagens](https://in.pinterest.com/pin/45458277481670021/) | A folha apresentada como *Ragnarok Online Sprite Game Tree Of Savior Monk PNG* reúne ações e vistas do mesmo boneco. A publicação remete ao IMGBIN. | Usar a organização da folha para revisar a silhueta. A página consultada não identifica uma licença de produção para essa imagem. |
| [Pin de cenário](https://in.pinterest.com/pin/628955904255650682/) | A prancha reúne postes, recipientes, carga e pontes de madeira. Cordas e ferragens dão escala aos objetos. | Montar três famílias repetíveis no cais: iluminação, carga e travessia. Criar variações de uso e desgaste mantendo a espessura das tábuas e a direção de luz. A autoria/licença do conjunto ficou sem confirmação. |
| [CheeseguyPixel na comunidade](https://www.reddit.com/r/PixelArt/comments/14oynn0/ragnarok_online_anime_characters_made_by_me/) | O artista declara que aceita criar desenhos sob encomenda. A postagem mostra fan art com personagens reconhecíveis. | Candidato a um teste de arte **original** de Tia Simoa ou do jangadeiro. Pedir partida de base própria, arquivos editáveis e permissão para modificar e distribuir no jogo. A oferta publicada é histórica e a disponibilidade atual é desconhecida. |

## Personagens

![Atirador do checkout e da versão em camadas comparados a uma amostra aberta de Clint Bellanger](comparativo-personagens.png)

O chapéu e o lenço já distinguem o Atirador em tamanho de jogo. Na versão em camadas, a aba cobre boa parte dos olhos e a mão armada se aproxima do casaco escuro. Eu testaria uma borda de luz na maçã do rosto, um tom intermediário no couro e espaço entre cotovelo e tronco na preparação do disparo. A prancha conserva a escala de pixel de cada autor para mostrar a diferença de detalhe. [Créditos das amostras](../../CREDITS.md)

| Opção | Licença e entrega | Melhor uso |
| --- | --- | --- |
| [KayKit Adventurers 1.0](https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Adventures-1.0) | CC0. Modelos rigados, animações, FBX e glTF. | **Manter no primeiro piloto.** O projeto já tem o Atirador renderizado com essa família. Concentrar o desenho no rosto, nos tecidos e nos acessórios cearenses. |
| [Quaternius Universal Base Characters](https://quaternius.itch.io/universal-base-characters) | CC0, com edição Standard gratuita. Bases humanas e cabelos para adaptar e renderizar. | Comparar a proporção humana em um NPC antes de trocar uma família inteira de personagens. A troca pede conferir rig, figurino e encaixes dos cosméticos. |
| [Isometric Hero and Heroine, Clint Bellanger](https://opengameart.org/node/5448) | O upload específico é CC BY 3.0. PNGs por camada, fontes Blender, oito direções e quadro de 128×128. Há créditos adicionais para couro e referências de armas. | Boa régua de corpo adulto, direção e frequência de detalhe em cerca de 50 px visíveis. A prancha utiliza apenas roupa de tecido e cabeça. A licença desta ficha se aplica a este upload. |
| [RPG Characters, Di3goalmeida](https://di3goalmeida.itch.io/rpg-character-in-8-directional-turn-aroundwalk-cycle) | US$ 2,40 na consulta. PNGs em células de 64×64, uso comercial permitido, redistribuição do pack proibida. | Comprar apenas se a amostra de movimento servir aos NPCs. Caminhada em oito direções, martelo em quatro e morte em uma para os humanos descritos. O combate do Atirador exigiria poses próprias. |
| [Western Isometric Character, Brother Jaguar](https://brother-jaguar.itch.io/western-isometric-character) | Produto comercial. O autor permite editar e usar nos jogos. PNGs de 60×60 e 75×75, com sombras em arquivos separados. | Referência específica de empunhadura, disparo e recarga. Para aproveitamento no repositório, confirmar os termos de redistribuição dos arquivos-fonte. |

## Mundo

| Parte do mundo | Fonte e formato | Aplicação proposta |
| --- | --- | --- |
| **Doca e armazém** | [Kenney Retro Fantasy Kit](https://kenney.nl/assets/retro-fantasy-kit), CC0. O estudo inclui dez GLBs com as texturas correspondentes. | Primeira escolha para volumes reais, piso, portas, telhado e carga. As peças podem ser vistas por todos os lados. Usar reboco, madeira e sinalização próprios para o Armazém Studart. |
| **Litoral e embarcações** | [Kenney Pirate Kit](https://opengameart.org/content/pirate-kit), CC0, modelos em glTF, FBX e OBJ. | Aproveitar barcos e objetos de apoio no horizonte. A jangada em primeiro plano merece vela, amarração e perfil próprios. |
| **Vilas e interior** | [Quaternius Medieval Village MegaKit](https://quaternius.itch.io/medieval-village-megakit), CC0, módulos de construção e diferentes edições. | Usar módulos para estudar ruas, beirais e interiores. Produzir fachadas de Fortaleza, capelas e casas de taipa com proporções e materiais locais. |
| **Caatinga e serras** | [Quaternius Ultimate Stylized Nature](https://quaternius.com/packs/ultimatestylizednature.html), CC0, FBX, OBJ, Blend e glTF. | Aproveitar rochas e volumes de cobertura. Reservar silhuetas próprias para mandacaru, juazeiro e monólitos de Quixadá. |
| **Pedra pintada** | [Handpainted Stone Texture](https://opengameart.org/content/handpainted-stone-texture), CC0. | Candidata a um teste direto no material de pedra do armazém. Reduzir o contraste até o rosto do jogador voltar a ser o foco da vista. |
| **Pisos e casario 2D** | [Isometric Floor Tiles](https://opengameart.org/content/1000-isometric-floor-tiles) e [Isometric Town Tiles](https://opengameart.org/node/128672), Screaming Brain Studios. CC0, PNG isométrico 2:1. O primeiro também oferece arquivos TSX. | A amostra de pisos foi inspecionada. Serve à demo 2D, ao minimapa ou como estudo de transições. O casario foi avaliado pela ficha. Um telhado desenhado para uma única vista perde coerência se a câmera girar no espaço 3D. |
| **Alternativa comercial para o porto 2D** | [Gridwright Isometric Harbor](https://gridwrightstudio.itch.io/isometric-harbor-pixel-art-port-ships-docks-lighthouse). US$ 9,99 na consulta, amostra gratuita, PNG e JSON. A loja itch.io exige crédito e restringe a redistribuição das peças. | Boa referência para guindaste, redes, boias, borda da água e mercado de peixe. A grade de 32×16 amplia 2× para os tiles de 64×32 da demo. O cenário com câmera móvel continua precisando de geometria. |

Os preços são os anunciados nas páginas consultadas em 1/12/2026. Para packs comerciais, conferir a licença que acompanha a edição adquirida antes de incluir arquivos num repositório compartilhado.

## Como abrir o estudo

Abrir `scenes/cais_25d.tscn` no Godot 4.3 e pressionar **F6**. WASD ou setas movem o personagem. **Q/E** giram a câmera em passos de 45°. O clique esquerdo mostra os dois quadros de tiro. F5 abre a demo da missão. A cena de estudo usa uma composição achatada do Atirador para testar o encontro entre sprite e cenário.

| Ponto de integração | Checkout da demo | Pacote visual-ro / estudo 2,5D |
| --- | --- | --- |
| Folha e ponto dos pés | 8×8, célula 64×96, pé (32, 86) | 8×8, célula 96×128, pé (48, 116) |
| Ordem das linhas | L, SE, S, SO, O, NO, N, NE | Mesma ordem. No estudo, a linha é calculada em relação à câmera. |
| Terreno e profundidade | TileMapLayer isométrico 64×32 | No estudo, malhas em XZ, câmera ortográfica a 30°, personagem em Sprite3D com recorte alfa e colisões 3D. O pacote visual-ro ainda tem chão provisório 2D. |

### Limiar de qualidade proposto para a demo

| Prova | Critério de direção de arte |
| --- | --- |
| Leitura do elenco | Em uma captura no zoom de jogo, reconhecer o Atirador pelo chapéu, lenço e garrucha, Tia Simoa pelo próprio figurino e o jangadeiro pelo remo. Repetir de frente, de lado e em diagonal. |
| Movimento e perspectiva | Ao completar um giro, a figura parada mantém o pé no mesmo ponto do cais. Caminhando, o passo deve alternar apoios. A arma conserva a mão correta, inclusive nas diagonais. |
| Profundidade | Passar por trás e pela frente dos barris e das caixas. A carga deve esconder a porção correta do personagem. Girar a câmera também revela onde o armazém cobre o jogador e onde vale estudar transparência da fachada. |
| Identidade do cenário | Com a interface oculta, a vela de jangada, a roldana, a carga e a arquitetura permitem identificar um cais de trabalho. Testar a mesma composição à luz do dia e sob lampião antes de fechar a paleta. |
| Navegador | Medir tempo de quadro andando e girando no mesmo recorte. Se o alvo escolhido for 60 fps, o orçamento é 16,7 ms por quadro. Medir com sombras ligadas e desligadas antes de ampliar o mapa. |

### Ferramentas e habilidades para fechar as lacunas

O repositório já contém o roteiro de oito direções em `.claude/skills/einhenjar-sprites-8dir/` e o de animação em `.claude/skills/godot-2d-animation/`. O primeiro descreve o contrato 64×96 do checkout. Antes de processar material do visual-ro, usar as dimensões e o pé da tabela acima. O ZIP contém o pipeline específico em `tools/arte/` para compor roupa, cabelo, adereços e arma.

Para acabamento manual, começar por simplificar os grupos de pixels do rosto e testar a cadência do passo em loop. Para os objetos de cenário, estudar materiais em três peças pequenas, como um barril, uma caixa amarrada e um lampião, sob a mesma direção de luz. [Tutorial de pixel art do Pixel Joint](https://pixeljoint.com/forum/forum_posts.asp?TID=11299) · [Tutoriais de animação da Lospec](https://lospec.com/pixel-art-tutorials/tags/animation)

Para a cena híbrida, as referências técnicas são a seleção de quadros do Sprite3D, o modo billboard, a filtragem e o recorte alfa. Uma evolução possível para o guarda-roupa é compor as camadas em uma textura transparente e exibi-la em um único plano. A decisão depende do custo medido com vários personagens e da revisão visual dos acessórios em rotação. [Sprite3D no Godot 4.3](https://docs.godotengine.org/en/4.3/classes/class_sprite3d.html) · [SpriteBase3D no Godot 4.3](https://docs.godotengine.org/en/4.3/classes/class_spritebase3d.html)
