# Visão geral do Einhenhar Saga

Einhenhar Saga é um RPG de ação isométrico com sprites 2D, passado num **Ceará paralelo de 1850**: industrial, noir, com deuses antigos mortos cujos restos viraram combustível (o Lume). O visual lembra Ragnarok Online, o combate é action como em Lost Ark e a progressão vem de histórias regionais com muita lore, como em World of Warcraft.

Atualizado em 2 de dezembro de 2026.

## O jogo em 10 linhas

- **Visão:** câmera isométrica fixa, personagens em sprites 2D de 8 direções sobre cenário isométrico.
- **Combate:** WASD + mouse, habilidades miradas no cursor, esquiva com invulnerabilidade, telegráficos no chão, sem alvo travado.
- **Mundo:** Ceará de 1850 num universo paralelo. Fortaleza é a cidade mais industrializada do Império. Caatinga, monólitos de Quixadá, litoral, serras e Cariri são exploráveis.
- **Mitologia:** deuses antigos originais (Oran, Sennar, Ysmera, Brannok, Kaatri, Corvane, o Sem-Nome) convivem com o catolicismo nordestino e o folclore (Caipora, lobisomem, botijas).
- **Poder:** 7 Casas de coronéis, herdeiras dos guerreiros Einhenhar, cada uma presa a um pecado capital e com uma virtude que resiste dentro dela. O poder delas vem de várias fontes: dons de sangue que o pecado corrompeu e artefatos que os jogadores podem cobiçar.
- **Estrutura:** sem campanha central. O mundo é vivo, cada região tem conflitos próprios, a reputação fecha portas, e o leveling é não linear (teto de nível 20 na fase inicial, 99 no projeto). Um fio de fundo opcional, "A Chuva Presa", liga as regiões sem nunca ser obrigatório.
- **Protagonista e classes:** o jogador é um Desperto, um entre muitos, porque o sangue Einhenhar está se fortalecendo nas novas gerações. Seis classes base fazem a Prova de Ofício em Fortaleza. Espadachim, Mago, Arqueira indígena, Acólito, Atirador e Capoeirista têm dois caminhos de formação cada. [A Roda da Estiva e a Passagem do Barro](lore/roda-e-passagem.md)
- **História:** questlines inspiradas em eventos reais do Brasil (abolição, Revolta da Chibata, Canudos…), com culpados e soluções próprios da lore: os Sete Famintos e quem cedeu a eles.
- **Online:** modelo estilo Genshin Impact. Cada jogador tem o seu mundo, recebe parceiros em coop com drop próprio, e há um hub comum para negociar.
- **Negócio:** monetização só por cosméticos (personagem em camadas estilo RO). Detalhes ainda em proposta.

## Estado atual

| Área | Estado | Onde ler |
| --- | --- | --- |
| Lore e classes | v0.2 escrita; ambientação, Casas, Atirador, Capelão e Terra da Luz decididos. Em 2026-12-01 foram decididos o fio de fundo opcional "A Chuva Presa", o protagonista Desperto e o poder das Casas vindo de várias fontes. Jornadas de classe em proposta | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md), [lore/jornadas-de-classe.md](lore/jornadas-de-classe.md) |
| Narrativa (roadmap e fundações) | Roadmap em 5 fases, em proposta. Etapa 1 (Fundações narrativas): 8 documentos escritos, todos proposta, à espera do portão M1. Depois vem a Fase 2, Fortaleza como região-piloto | [roadmap-narrativo.md](roadmap-narrativo.md); [cronologia e cosmologia](lore/cronologia-e-cosmologia.md), [protagonista e origens](lore/protagonista-e-origens.md), [facções e reputação](lore/faccoes-e-reputacao.md), [arquitetura de quests](design/arquitetura-de-quests.md), [guia de voz e nomes](lore/guia-de-voz-e-nomes.md), [questlines de ofícios](design/oficios-questlines.md), [jornadas de classe](lore/jornadas-de-classe.md), [atlas do Ceará](lore/atlas-do-ceara.md) |
| Design de sistemas | GDD v0.1 (combate, controles) e ofícios/economia v0.1 em proposta | [design/](design/) |
| Tecnologia | Godot 4 decidido; demo em Godot 4.3, export web e desktop | [tecnico/estudo-rathena-vs-engine.md](tecnico/estudo-rathena-vs-engine.md) |
| Arte | Elenco em anime compacto sobre o cais 3D, retratos de diálogo e de seleção, equipamentos vestíveis e ícones de inventário | [arte/arte-open-source.md](arte/arte-open-source.md), [arte-pipeline.md](arte-pipeline.md) |
| Rede | Proposta (Nakama, coop por WebSocket, hub headless); ganchos já no código | [rede.md](rede.md) |
| Demo jogável | Prólogo da escola, treino, Prova de Ofício, investigação e greve do porto nas seis campanhas | [demo/greve-do-porto.md](demo/greve-do-porto.md) |

## Inspirações (só de estilo)

| Jogo | O que inspira | O que não usamos |
| --- | --- | --- |
| Ragnarok Online | Visão isométrica, sprites 2D de 8 direções, árvore de classes, refino, cartas, chapéus e bancas | Nomes, mapas, sprites, o mundo Rune-Midgard, servidor rAthena |
| Lost Ark | Combate action, identidade de combate por classe, telegráficos, pity de refino | Conteúdo e nomes |
| World of Warcraft | Lore por região, reputação, zonas escalonadas, ofícios | Conteúdo e nomes |
| Skyrim | Mundo vivo, guildas com escolhas que se fecham, história principal opcional | Conteúdo e nomes |
| Genshin Impact | Modelo online: mundo próprio, coop por convite, hub | Conteúdo e nomes |

## Repositório

- GitHub: https://github.com/tiUlisses/Project-Einhenjar
- Pasta local do Ulisses: `~/Documents/Project Einhenjar/Project-Einhenjar`
- Estrutura do código: ver o [README da raiz](../README.md).
