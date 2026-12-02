# Arte open source para Einhenhar Saga

> **Cópia em Markdown** do [documento online](https://claude.ai/artifact/NCyp1Qxtu1XCPAvazfSghS), exportada em 2026-12-01.
> **Status:** **vigente.** Pipeline de sprites pré-renderizados decidido; escolha final de packs e a proporção (Regular x semi-chibi) ainda em aberto.
> Ao mudar algo aqui ou no documento online, atualize o outro e registre a mudança em [decisoes.md](../decisoes.md).

1 de dezembro de 2026 · Ulisses Nunes Rocha

Com a nova ambientação (Ceará paralelo de 1850, industrial e noir), o pipeline continua o mesmo: modelos 3D CC0 renderizados como sprites em 8 direções sobre um mundo 3D. Muda a base: personagens humanos saem do Universal Base Characters da Quaternius, cenários de packs western, ferroviários e industriais CC0, e a identidade vem de uma direção de arte noir com UI em estilo xilogravura de cordel. A comunidade cobre cerca de metade do cenário e quase nada do que é nordestino: casario colonial, igrejas, vegetação da Caatinga, jangadas, trajes das classes e todo o bestiário precisam de arte própria.

## Direção de arte para o Ceará de 1850

O que une packs de autores diferentes é uma regra visual aplicada a todos, não a escolha dos packs.

- **Paleta:** ocre, barro queimado e cinza de fuligem de dia; azul-petróleo e âmbar de lampião à noite. Saturação baixa, com cor forte só em magia, sangue e fé (vermelho de vela, dourado de altar).
- **Luz:** sol duro do sertão com sombra curta e preta; cidades com neblina de carvão. No Godot, um LUT de correção de cor por região aplicado sobre tudo.
- **Contorno e textura:** shader toon com contorno no render dos sprites e retextura dos packs CC0 com a paleta acima. Sem isso, o low-poly colorido da Quaternius e da Kenney fica fofo demais para noir.
- **Proporção:** humanos com proporção "Regular" do Universal Base Characters, não chibi. Mantém a leitura do RO de longe sem o visual infantil.
- **UI, ícones e ilustrações em xilogravura de cordel:** preto e branco com uma cor de destaque. É barato de produzir, original e casa com os ícones monocromáticos do game-icons.net, que só precisam de moldura.
- **Mitologia:** deuses antigos e santos convivem na arte. Um mesmo altar pode ter ex-votos e símbolos pagãos, o que diferencia templos das três linhas do sacerdote.

## Cenários da bíblia x assets

| Região ou ambiente | O que a comunidade já cobre (CC0) | Arte própria necessária |
| --- | --- | --- |
| Fortaleza industrial: porto, fábricas, ferrovia | [Kenney Train Kit](https://kenney.nl/assets/train-kit) (45 modelos de trem e trilho), [Modular Industrial Kit](https://opengameart.org/content/modular-industrial-kit) (157 peças), [Low Poly Wild West](https://lowpolyassets.itch.io/low-poly-wild-west) (150+ peças modulares: varandas, placas, telhados) | Sobrados com azulejo, igrejas barrocas, chaminés de tijolo, lampiões a gás, mercado e cais |
| Vilas do interior | [Old West Town](https://naivegoblin.itch.io/old-west-asset-pack) (protótipo, preço zero por promoção), [Western Objects](https://opengameart.org/content/low-poly-cc0-western-objects-pack) (43 objetos) | Casas de taipa, capelas, feira, casa de farinha, cercas de pau-a-pique |
| Caatinga | [Kenney Nature Kit](https://kenney.nl/assets/nature-kit) (330 rochas e plantas), cactos dos packs western, texturas de solo e rocha da [Poly Haven](https://polyhaven.com/license) | Mandacaru, xique-xique, juazeiro, galhos secos, açudes rachados |
| Serras de Quixadá | Texturas e rochas da Poly Haven | Monólitos de granito: modelagem simples, alto impacto visual |
| Litoral | [Kenney Pirate Kit](https://www.kenney.nl/assets/pirate-kit) (barcos, ilha tropical, v2 de 2024) | Jangadas, falésias coloridas, dunas, coqueiros na paleta noir |
| Templos dos deuses antigos | Nada que sirva | Tudo |

## Classes da bíblia x assets

Todas as classes partem do [Universal Base Characters](https://quaternius.itch.io/universal-base-characters) (CC0, 6 corpos base, 20 cabelos, rig humanoide compatível com a biblioteca de animações da Quaternius, versão gratuita). Os trajes de 1850 são a maior lacuna.

| Linha | Assets que ajudam | Arte própria necessária |
| --- | --- | --- |
| Espadachim, Cavaleiro, Mestre das Armas, General | Armas do KayKit Adventurers | Fardas de 1850, lanças, estandartes de famílias |
| Errante, Duelista, Sobrevivente | Base + armas KayKit | Gibão de couro, chapéu de couro, animações de duelo e esquiva |
| Mago (duas linhas) e mago de batalha | 2D Spell Effects, spritesheets de Viktor Hahn | Trajes de academia e de oficina, efeitos que misturem magia e vapor |
| Caçador com peixeira e animais | Cachorro e outros animais do [pack de fazenda da Quaternius](https://opengameart.org/content/lowpoly-animated-farm-animal-pack) | Carcará, cães sertanejos, peixeira, animações de comando de animal |
| Boiadeiro | Boi e cavalo do [LowPoly Animated Animals](https://quaternius.itch.io/lowpoly-animated-animals) (usuários relatam só idle e morte no arquivo) | Animações de montaria e boiada, berrante, sela, efeitos de som visíveis |
| Gunslinger | [Western Isometric Character](https://brother-jaguar.itch.io/western-isometric-character) só como referência (US$ 3, licença não nomeada) | Revólveres e espingardas de 1850, animações de tiro e recarga |
| Sacerdote: puro, exorcista, corrompido | Ícones do game-icons.net | Batinas, terços, efeitos sagrados e profanos |
| Monge | Nenhum | Animações de brawler e o golpe final icônico |

Bestiário: nada da comunidade serve. Os monstros da Quaternius e do KayKit são fofos e genéricos. Criaturas inspiradas nos mitos do Nordeste, com design próprio, são a arte que mais vai definir o jogo, e devem ser o primeiro investimento de conceito.

As seções abaixo são o levantamento original, de fantasia medieval genérica. Continuam valendo para efeitos, UI, licenças e pipeline.

## Critérios usados

O visual alvo é o do Ragnarok Online: personagens e monstros como sprites 2D (8 direções, renderizados ou pixel art) sobre um cenário isométrico/3/4 de cores suaves. Cada asset foi julgado por quatro pontos.

- **Licença:** prioridade para CC0, CC-BY e OGA-BY. CC-BY-SA e GPL são marcadas, porque obrigam a liberar derivados sob a mesma licença. NC (não comercial) e licenças que proíbem uso fora de uma engine são marcadas como risco.
- **Encaixe no estilo:** projeção (isométrica 2:1 vs. top-down), escala de pixel, paleta e se tem 8 direções.
- **Consistência:** se dá para misturar com os outros packs sem parecer colcha de retalhos.
- **Adaptação para Godot 4:** quanto trabalho para virar SpriteFrames/AnimatedSprite2D, TileMapLayer isométrico, partículas e tema de UI.

Nenhum asset extraído de Ragnarok ou da Gravity foi considerado, nem jogos de fã que usam esses sprites.

## Personagens e monstros

Não existe pack pronto de sprites 2D no padrão RO com qualidade e licença limpa. O caminho mais sólido é usar modelos 3D CC0 riggados e renderizá-los em 8 direções no Blender, que é como o próprio RO e o Flare fizeram seus sprites.

| Asset | Licença | O que tem | Encaixe no estilo | Adaptação |
| --- | --- | --- | --- | --- |
| [KayKit Adventurers](https://kaylousberg.itch.io/kaykit-adventurers) (Kay Lousberg) | CC0 | 5 heróis grátis, 25+ armas, rig e animações, FBX/glTF; .blend na versão paga (US$ 11,95) | Low-poly estilizado e fofo, bom para chibi tipo RO | Média: renderizar em 8 direções ou usar 3D direto |
| [KayKit Skeletons](https://kaylousberg.itch.io/kaykit-skeleton-pack) | CC0 | 4 esqueletos (guerreiro, arqueiro, mago), armas; versão antiga, há remaster | Mesmo estilo do anterior, combina 100% | Média |
| [LowPoly Animated Monsters](https://quaternius.itch.io/lowpoly-animated-monsters) (Quaternius) | CC0 | Monstros animados (soco, ataque, voo, andar), OBJ/FBX/Blend | Low-poly fofo, lembra Poring e afins | Média; um usuário relata animação faltando no FBX |
| [Quaternius LowPoly Bundle](https://quaternius.itch.io/quaternius-lowpoly-bundle) | CC0 | 250+ modelos em 17 packs (cavaleiro, monstros, animais); cada pack grátis no site do autor | Variado, precisa curadoria | Média a alta |
| [Flare: Empyrean Campaign](https://github.com/flareteam/flare-game) | **CC-BY-SA 3.0** (conjunto) | Heróis e criaturas isométricos pré-renderizados, com .blend em `art_src` | Muito próximo do RO em ângulo e técnica, tom mais sombrio | Baixa para protótipo; a licença SA [obriga derivados a ficarem SA](https://lpc.opengameart.org/node/24263), sem exigir abrir código |
| Isometric Hero and Creatures (Clint Bellanger, opengameart) | Não verificado (site bloqueou leitura); base do Flare | Herói e criaturas 8 direções com .blend | Igual ao Flare | Conferir licença antes de usar |
| [Isometric Mini-Crusader](https://opengameart.org/content/isometric-mini-crusader) (Bleed) | CC-BY 4.0 | 1 cruzado, 8 direções, idle/andar/correr/pular/atacar/bloquear/morrer, sombra separada | Render isométrico, bom como referência de qualidade | Baixa, mas é só 1 personagem |
| [Puny Characters](https://opengameart.org/content/puny-characters) | Autor libera uso comercial sem crédito; campo de licença vazio | 16x16 em 8 direções, 8 animações, orcs | Pixel art pequeno, fora da escala RO | Só serve para protótipo |

Recomendação: KayKit + Quaternius como base única (mesmo visual low-poly, CC0), Flare só como referência técnica, para não contaminar o projeto com SA.

## Tilesets e cenários

O RO usa mapas 3D com câmera fixa e sprites por cima. Os packs 3D modulares CC0 reproduzem isso melhor que qualquer tileset 2D, e combinam com os personagens da seção anterior.

| Asset | Licença | O que tem | Encaixe no estilo | Adaptação |
| --- | --- | --- | --- | --- |
| [KayKit Dungeon Remastered](https://kaylousberg.itch.io/kaykit-dungeon-remastered) | CC0 | 200 peças grátis (paredes, pisos, portas, baús, armadilhas), FBX/glTF/OBJ, atlas único | Mesmo estilo dos heróis KayKit | Baixa em 3D; média se pré-renderizar |
| [Kenney Isometric Miniature Dungeon](https://www.kenney.nl/assets/isometric-miniature-dungeon) | CC0 | [72 peças](https://opengameart.org/content/isometric-dungeon-tiles-60) 256x512, ângulo 30°x45° (não é 2:1), iso e top-down | Colorido e limpo, um pouco claro demais para masmorra | Média: o ângulo pede grade própria no Godot |
| [Kenney Isometric Assets](https://kenney.itch.io/kenney-isometric-assets) | CC0 (pago, mínimo US$ 4,99) | Centenas de tiles 256x512, 35°x40°, templates Tiled | Semi-realista | Média |
| [Screaming Brain: 300+ objetos](https://opengameart.org/content/300-isometric-object-tiles) | CC0 | Caixotes, escadas, templos, 2:1 | Render 2D "old school" | Baixa, TileMapLayer isométrico direto |
| Screaming Brain: [1000+ pisos](https://opengameart.org/content/1000-isometric-floor-tiles), [1800+ paredes](https://opengameart.org/content/500-isometric-wall-tiles), [400+ cidade](https://opengameart.org/content/400-isometric-town-tiles) | CC0 provável (mesmo autor; campo não lido) | 2:1, 64/128 px, água com autotile, prédios, .tsx do Tiled | Mesmo visual entre si | Baixa; confirmar licença na página |
| [Isometric Tile Toolkit](https://opengameart.org/content/isometric-tile-toolkit) (Screaming Brain) | CC0 | Cenas e scripts Blender para renderizar suas texturas como tiles 2:1 | Ferramenta, não arte | Útil para gerar tiles próprios no mesmo padrão |
| Isometric 64x64 Outside Tileset (Yar, opengameart) | CC-BY 3.0 de memória, não verificado (site bloqueou) | Grama, terra, água, árvores pintadas | Pintado, bem próximo dos campos do RO | Conferir licença; baixa |
| [Isometric medieval](https://opengameart.org/content/isometric-medieval-0) (cloth62) | **CC-BY-SA 4.0** com nota contraditória | Tileset medieval old school | Bom visual | Evitar até o autor esclarecer |
| [64x64 isometric roguelike tiles](https://opengameart.org/content/64x64-isometric-roguelike-tiles) (RLTiles) | Atribuição exigida, texto ambíguo | Pixel art 64x64 | Pixel art, fora do tom | Evitar |
| [Free Isometric Tileset CC0](https://the-outlander.itch.io/free-isometric-tileset-topdown-cc0-for-prototyping) | CC0 | Gerado por IA, o autor desaconselha uso final | Inconsistente | Só protótipo |

## Efeitos, UI, ícones e fontes

Esta é a área mais fácil de cobrir: há opções CC0 boas, e os ícones CC-BY só pedem uma linha nos créditos.

| Asset | Licença | O que tem | Encaixe no estilo | Adaptação |
| --- | --- | --- | --- | --- |
| [2D Spell Effects](https://opengameart.org/content/2d-spell-effects) (autor de Nyrthos) | CC0 | 10 efeitos em PNG com transparência, feitos em Blender/After Effects | Partículas suaves, combinam com sprites renderizados | Baixa: AnimatedSprite2D ou textura de GPUParticles2D |
| [Spell animation spritesheets](https://opengameart.org/content/spell-animation-spritesheets) (Viktor Hahn) | CC-BY 4.0 | Bola de fogo, congelamento e outros, alta resolução, com projeto Godot | Feito em Godot, encaixe direto | Baixa; crédito obrigatório |
| [Fantasy UI Borders](https://kenney-assets.itch.io/fantasy-ui-borders) (Kenney) | CC0 | 130+ molduras 9-slice para janelas e diálogos | Fantasia limpa | Baixa: NinePatchRect/StyleBoxTexture |
| [UI pack: RPG extension](https://opengameart.org/content/ui-pack-rpg-extension) (Kenney) | CC0 | 87 sprites (barras, botões), com vetor | Flat, precisa de reskin para o tom RO | Baixa |
| [game-icons.net](https://game-icons.net/about.html) | CC-BY 3.0 | Milhares de ícones SVG monocromáticos, recolorir no site | Vetor chapado; bom para habilidades com moldura colorida | Baixa; creditar cada autor |
| [RPG skill icons](https://v-ktor.itch.io/rpg-skill-icons) (v-ktor) | CC0 | 80 ícones 64 e 128 px | Parecido com game-icons | Baixa |
| [Fantasy RPG dark icons](https://opengameart.org/content/fantasy-rpg-dark-icons) (Tuor) | CC-BY 3.0 | Ícones 128x128 de habilidade, item e magia | Pintado, escuro | Baixa; creditar 4 artistas listados na página |

Fontes: as famílias da Google Fonts sob licença OFL (como Cinzel para títulos e uma serifada legível para texto) podem ser embarcadas no jogo sem custo. Não pesquisei áudio, que não estava no pedido.

## Kit recomendado

O kit coerente é a família low-poly CC0 (KayKit + Quaternius) como fonte única de personagens, monstros e cenário, montada como o RO faz: mundo 3D com câmera isométrica fixa e personagens como sprites 2D em 8 direções.

| Camada | Fonte principal | Complemento | Licença |
| --- | --- | --- | --- |
| Heróis | KayKit Adventurers (.blend pago, US$ 11,95) | Mini-Crusader como referência de animação | CC0 |
| Monstros | Quaternius Monsters + KayKit Skeletons | Outros packs Quaternius | CC0 |
| Cenário | KayKit Dungeon Remastered em 3D | Screaming Brain (cidade, objetos) se optar por 2D puro | CC0 |
| Efeitos | 2D Spell Effects | Spell spritesheets (Viktor Hahn) | CC0 / CC-BY |
| UI | Kenney Fantasy UI Borders + RPG extension | Reskin de cor | CC0 |
| Ícones | RPG skill icons | game-icons.net | CC0 / CC-BY |
| Fontes | Google Fonts OFL |  | OFL |

Pipeline no Godot 4:

1. Importar os .glb do KayKit para montar mapas 3D, com câmera ortográfica fixa em ângulo isométrico.
2. No Blender, renderizar heróis e monstros em 8 direções com um script de câmera (o Isometric Tile Toolkit serve de base) e um shader toon com contorno, para virar "sprite" e não "3D low-poly".
3. Exibir os sprites como Sprite3D em billboard no mundo 3D, escolhendo o quadro pela direção da câmera. É a técnica do RO e funciona com o combate action (dash, área, projétil) porque a física fica em 3D.
4. Paleta única: refazer as texturas de gradiente do KayKit/Quaternius com a paleta pastel do reino, o que unifica packs de autores diferentes.
5. Manter um arquivo CREDITS com cada asset CC-BY (Viktor Hahn, autores do game-icons) desde o primeiro commit.

Decisão (1º de dezembro de 2026): a primeira demo usa sprites pré-renderizados, não os modelos 3D direto. O pipeline de render no Blender é o primeiro trabalho de arte.

## Lacunas e riscos

A comunidade cobre bem a base genérica de fantasia. Tudo que dá identidade ao reino precisa de arte própria.

- **Classes e trajes:** os 5 heróis do KayKit são genéricos. Cada classe do jogo precisa de roupa, cabelo e silhueta próprios, idealmente com peças trocáveis (cabelo, chapéu, arma) como no RO.
- **Bestiário regional:** monstros-assinatura de cada região e chefes não existem prontos. Os packs CC0 servem para fauna comum.
- **Animações de combate action:** os packs trazem andar, atacar e morrer. Combos, dash, esquiva e conjuração no nível do Lost Ark exigem animar no Blender (bibliotecas CC0 como as animações da Quaternius ajudam).
- **Cidades e marcos da lore:** capital, templos e ruínas com arquitetura do reino precisam ser modelados, usando as peças KayKit como kit de montagem.
- **Retratos, splash e arte de lore:** ilustrações para diálogos e telas não têm equivalente open source consistente.
- **Efeitos de habilidades por classe:** os packs cobrem fogo e gelo genéricos. Cada classe vai precisar de efeitos próprios, montados com partículas no Godot.

Riscos de licença:

- Flare e Isometric medieval são CC-BY-SA: usar só como referência, senão toda arte derivada fica SA.
- Isometric Hero and Creatures, Yar e os packs de pisos, paredes e cidade da Screaming Brain têm licença não confirmada aqui, porque o opengameart bloqueou a leitura automática. Conferir na página antes de baixar.
- KayKit pede para não revender cópias sem modificação. Não é termo da CC0, mas vale respeitar.
- Evitar o tileset gerado por IA e o RLTiles na versão final.
