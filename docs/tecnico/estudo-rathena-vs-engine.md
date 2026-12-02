# Estudo de viabilidade: rAthena vs. engine própria

> **Cópia em Markdown** do [documento online](https://claude.ai/artifact/PWiJ1649DYG2Xf5wbwnci5), exportada em 2026-12-01.
> **Status:** **concluído e aceito.** Decisão: Godot 4, sem rAthena.
> Ao mudar algo aqui ou no documento online, atualize o outro e registre a mudança em [decisoes.md](../decisoes.md).

1 de dezembro de 2026 · Ulisses Nunes Rocha

## Resumo

**Recomendação: não partir do rAthena. Construir o jogo numa engine própria (Godot 4 como primeira opção) com arte original no estilo isométrico/2D do RO, e usar o rAthena apenas como referência de estudo.**

- O rAthena é só o servidor (C++, GPL-3.0). Ele depende do cliente oficial da Gravity e dos arquivos GRF, que são proprietários. Sem eles não há jogo para mostrar.
- O combate dele é baseado em clique, alvo travado e ticks do servidor. Tornar isso action (WASD, esquiva, skillshots, hitbox) exige reescrever o núcleo do combate e também o cliente, que não temos.
- Publicar ou monetizar qualquer coisa com sprites, mapas, nomes ou o mundo de RO é infração de direito autoral e marca. A Gravity processa servidores privados ativamente desde 2022.
- Os jogos de navegador citados não resolvem o problema de IP: ou usam o nome por conta e risco, ou só compartilham a palavra "Ragnarok" da mitologia nórdica.
- Uma engine própria entrega o combate action desde o primeiro dia, deixa o jogo 100% nosso e permite navegador (export HTML5) e desktop.

## rAthena: arquitetura e custo de virar action

Trocar o combate do rAthena para action é, na prática, reescrever o jogo inteiro, porque metade do trabalho está no cliente e o cliente não é nosso.

**O que o rAthena é.** Um servidor de MMORPG em C++, continuação do eAthena, licenciado sob [GPL-3.0](https://github.com/rathena/rathena). Ele roda três processos (login, char e map) sobre MySQL. O repositório traz código, bancos de dados de itens/monstros/skills e scripts de NPC, mas nenhum asset gráfico.

**O que ele não é.** Não tem cliente. Para jogar é preciso o executável oficial da Gravity (ou um cliente alternativo como o roBrowser) mais os arquivos GRF oficiais com sprites, mapas e sons. Tudo isso é propriedade da Gravity.

**Como o combate funciona hoje.**

- Movimento por clique: o cliente pede um destino, o servidor calcula o caminho em grade de células e valida cada passo.
- Ataque com alvo travado: o jogador clica no monstro e o servidor resolve acerto, dano e ASPD em ticks (`unit.cpp`, `battle.cpp`, `skill.cpp`).
- Skills são definidas por alvo ou célula, com tempo de conjuração e delay, sem hitbox livre nem colisão de projéteis.
- O protocolo de pacotes é fixo e versionado pelo cliente oficial, que espera exatamente essas mensagens.

**O que mudar para um combate estilo Lost Ark.**

| Mudança | Onde | Esforço |
| --- | --- | --- |
| Movimento direto (WASD/joystick) com posição contínua | Servidor e cliente | Alto: o modelo de grade e caminho está em todo o código |
| Esquiva, dash e i-frames | Servidor e cliente | Alto: não existe conceito de invulnerabilidade por animação |
| Skills direcionais com hitbox (cone, linha, área) | Servidor e cliente | Alto: o sistema de skills é por alvo/célula |
| Animações e feedback de golpe (hit-stop, knockback) | Cliente | Impossível sem um cliente próprio |
| Novos pacotes de rede | Ambos | Alto: o cliente oficial não aceita pacotes novos |
| Netcode com predição no cliente | Ambos | Alto: o rAthena confia no servidor a cada passo, com latência visível |

**Conclusão técnica.** Mantendo o rAthena, teríamos de escrever um cliente novo do zero e reescrever movimento, combate e skills do servidor. Sobraria do rAthena só o banco de dados e o sistema de scripts de NPC, que foram feitos para o design do RO, não para o nosso. É mais caro do que começar do zero e ainda nos amarra à GPL e ao universo de RO.

## Licenças e risco de propriedade intelectual

O código do rAthena é livre, mas tudo o que faz dele "Ragnarok" pertence à Gravity, e é isso que gera risco num jogo publicado ou monetizado.

| Peça | Dono e licença | Podemos usar num jogo publicado? |
| --- | --- | --- |
| Código do rAthena | rAthena Dev Team, GPL-3.0 | Sim, mas o servidor derivado fica GPL. Se distribuirmos o binário, o código-fonte precisa ir junto |
| Bancos de dados e scripts do rAthena (itens, monstros, NPCs) | Transcrevem conteúdo da Gravity | Arriscado: nomes, stats e textos são do jogo original |
| Cliente oficial (executável) | Gravity, proprietário | Não |
| Arquivos GRF (sprites, mapas, sons, músicas) | Gravity, proprietário | Não |
| Nomes e mundo (Ragnarok, Rune-Midgard, Prontera, Poring, classes) | Gravity, direito autoral e marcas registradas | Não |
| Estilo visual (isométrico 3D com sprites 2D de 8 direções) | Ninguém: estilo não é protegido | Sim, com arte e personagens originais |

**Histórico de fiscalização.** Em maio de 2022 a Gravity disse estar em [sete processos contra servidores privados só na América do Norte](https://www.thegamer.com/ragnarok-online-private-server-lawsuit-gravity/), incluindo um contra pelo menos 11 pessoas ligadas ao Nova Ragnarok por vender itens. A coreana Nexon obteve em 2021 uma condenação de [450 milhões de wons](https://mein-mmo.de/en/mmorpg-giant-takes-action-against-private-servers-e336777-in-fines-imposed,757719) contra operadores de servidor privado, o que mostra que os tribunais coreanos levam isso a sério.

**O que isso significa para nós.**

- A GPL não protege ninguém dos assets: ela cobre só o código que o rAthena escreveu.
- Monetizar (assinatura, cash shop, venda na Steam) é exatamente o que transforma um projeto tolerado em alvo de processo.
- Steam, itch.io e lojas de celular removem jogos após uma notificação DMCA da Gravity, mesmo sem processo.
- O risco cai a quase zero se mundo, nomes, sprites, mapas, músicas e textos forem nossos. Copiar o *estilo* (câmera, proporção chibi, paleta, interface limpa) é legítimo.

*Isto é uma análise técnica, não parecer jurídico. Antes de lançar, vale uma consulta rápida com um advogado de PI para registrar o nome Einhenhar Saga e revisar a arte.*

## Os jogos de navegador citados

Nenhum dos dois resolve a questão de IP de um jeito que possamos copiar: um corre o risco, o outro só compartilha a mitologia.

| Jogo | O que é | Como lida com IP |
| --- | --- | --- |
| [RO Idle (maxogames)](https://maxogames.itch.io/ro-idle) | Idle/incremental em HTML5 no itch.io, lançado em 13/01/2026, com mercado e grupos | Usa "Rune Midgard" e referências ao RO, cobra assinatura mensal e não traz aviso de "fan game" nem de não afiliação à Gravity. Está no ar por tolerância, não por direito |
| [Ragnarok Survivors: Valhalla](https://kodingnights.itch.io/ragnarok-survivors-valhalla) | Roguelite estilo "survivors" com pixel art própria, vendido a partir de US$ 3,99 e lançado na Steam | Não tem relação com Ragnarok Online. "Ragnarok" é o fim do mundo da mitologia nórdica, de domínio público. Arte e mundo são próprios |

Não encontrei um jogo chamado exatamente "ro-survivors" nem "Ragnarok Idle Classic". Assumi que são os dois acima; se forem outros, me mande o link.

**Lição.** O caminho do Ragnarok Survivors é o que serve para nós: mitologia nórdica (livre) com arte e mundo próprios. O caminho do RO Idle funciona até o dia em que a Gravity notifica a loja. Ir para o navegador é uma decisão de plataforma, não resolve licença: o export HTML5 de uma engine nos dá isso sem depender do RO.

## Alternativas: engine própria com sprites originais

Godot 4 é a melhor opção para um RPG action isométrico 2D que precisa rodar no navegador e no desktop sem custo de licença.

O visual do RO é reproduzível em qualquer uma delas: cenário 3D low-poly (ou tiles isométricos) com câmera fixa inclinada e personagens em sprites 2D pré-renderizados em 8 direções, sempre virados para a câmera (billboard).

| Critério | Godot 4 | Phaser 3 | Unity 6 |
| --- | --- | --- | --- |
| Licença e custo | MIT, grátis, sem royalties | MIT, grátis | Grátis até um teto de receita anual, depois assinatura paga |
| Linguagem | GDScript (C# só no desktop) | JavaScript/TypeScript | C# |
| Navegador | Export HTML5 nativo (GDScript) | É nativo do navegador, o mais leve | WebGL funciona, mas os builds são pesados |
| Desktop e celular | Sim | Só via empacotadores (Electron, Capacitor) | Sim, o mais maduro |
| Mistura 3D + sprites estilo RO | Bom: Sprite3D com billboard, câmera ortográfica | Fraco: só 2D, isométrico feito à mão | Excelente |
| Combate action (hitbox, animação, física) | Bom, com AnimationPlayer e áreas de colisão | Ok, com Arcade/Matter physics | Excelente, mais assets prontos |
| Curva para uma equipe pequena | Baixa | Baixa para quem sabe web | Média |

**Multiplayer.** Comece single-player ou co-op pequeno. Se o jogo virar online persistente, o servidor pode ser Nakama ou Colyseus (open source) sem herdar nada de RO. O rAthena continua útil como *referência de design*: fórmulas de status, tabelas de drop e estrutura de quests.

**Arte.** Sprites originais "no estilo" podem sair de: personagens 3D low-poly renderizados em 8 direções (pipeline usado por vários indies), pixel art desenhada à mão, ou artistas contratados com referência de estilo. O que não pode é traçar ou editar sprites da Gravity.

## Recomendação e próximos passos

Construir Einhenhar Saga em Godot 4, com mundo, nomes e arte originais, mirando desktop e navegador desde o início. Não usar rAthena nem qualquer asset ou cliente da Gravity no produto.

1. Protótipo vertical de 2 a 4 semanas em Godot: um mapa pequeno, um personagem com 8 direções, WASD, dash com i-frames, 3 skills direcionais e 2 tipos de monstro. Testar no navegador (export HTML5) e no desktop.
2. Definir o pipeline de arte original: modelo 3D low-poly renderizado em sprites ou pixel art à mão. Fazer um personagem completo antes de escalar.
3. Usar o rAthena só como leitura: fórmulas de dano, curvas de XP e estrutura de quests, reescritas para o nosso balanceamento.
4. Decidir o modelo online depois do protótipo (single-player com co-op ou MMO-lite com Nakama/Colyseus).
5. Antes de qualquer lançamento pago, consultar um advogado de PI e registrar a marca.

## Fontes

- [rAthena no GitHub](https://github.com/rathena/rathena)
- [TheGamer: Gravity processa servidores privados (mai/2022)](https://www.thegamer.com/ragnarok-online-private-server-lawsuit-gravity/)
- [mein-mmo: Nexon e multa de 450 milhões de wons (dez/2021)](https://mein-mmo.de/en/mmorpg-giant-takes-action-against-private-servers-e336777-in-fines-imposed,757719)
- [RO Idle no itch.io](https://maxogames.itch.io/ro-idle)
- [Ragnarok Survivors: Valhalla no itch.io](https://kodingnights.itch.io/ragnarok-survivors-valhalla)
- [roBrowser Legacy](https://mrantares.github.io/roBrowserLegacy)

Os detalhes de engines (licenças de Godot, Phaser e Unity) vêm de conhecimento geral e não foram revalidados hoje.
