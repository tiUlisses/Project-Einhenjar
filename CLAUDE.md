# Einhenhar Saga — guia para IAs

Este arquivo é lido automaticamente pelo Claude Code. Outras IAs devem ler o `AGENTS.md` e a pasta `docs/`. As regras de código da demo estão no AGENTS.md:

@AGENTS.md

## O projeto em poucas linhas

RPG de ação isométrico com sprites 2D no estilo Ragnarok Online, combate action no estilo Lost Ark e progressão por histórias regionais com muita lore, como em World of Warcraft. Passa-se num **Ceará paralelo de 1850**, industrial e noir, onde deuses antigos mortos viraram combustível (o Lume) e 7 Casas de coronéis mandam na província. Engine: **Godot 4** (demo em 4.3), para navegador e desktop.

O dono do projeto é o Ulisses. Ele escreve em português; responda e documente em português.

## Leia antes de trabalhar

1. [docs/README.md](docs/README.md): índice de toda a documentação.
2. [docs/decisoes.md](docs/decisoes.md): o que já foi decidido. Não reabra uma decisão registrada sem o Ulisses pedir.
3. [docs/pendencias.md](docs/pendencias.md): o que está em aberto. Não trate uma proposta como decisão.
4. O documento do assunto da tarefa: lore em `docs/lore/`, sistemas em `docs/design/`, arte em `docs/arte/` e `docs/arte-pipeline.md`, rede em `docs/rede.md`, demo em `docs/demo/`.

## Regras do projeto

- **Originalidade:** mundo, nomes, personagens, mapas e arte são próprios. Ragnarok Online, Lost Ark, WoW, Skyrim e Genshin são só inspiração de estilo. Nunca use assets, nomes ou o mundo da Gravity (Rune-Midgard, Prontera, Poring etc.) nem o rAthena no produto.
- **Assets de terceiros:** prefira CC0. CC-BY e OFL são aceitos com crédito no arquivo CREDITS. CC-BY-SA e GPL só como referência. Nada NC ou ND.
- **História real:** eventos históricos do Brasil entram só com o nome e a inspiração; culpados e soluções vêm da lore (os Sete Famintos e quem cedeu a eles). Membros das Casas são fictícios; figuras reais só aparecem como heróis.
- **Religiões vivas:** não usar entidades de religiões indígenas ou afro-brasileiras praticadas hoje como deuses ou monstros. Folclore popular (Caipora, lobisomem, botijas) pode.
- **Monetização:** só cosméticos. Nada pago altera poder, refino, XP, drop ou velocidade.
- **Online:** mundo próprio por jogador, coop por convite com drop próprio, hub comum. Só o dono do mundo muda o mundo dele (`Session.can_change_world()`).
- **Arte:** sprites pré-renderizados em 8 direções no formato de `docs/arte-pipeline.md`. Trocar arte é trocar o PNG, sem mudar código.

## Como manter a memória do projeto

- Decisão nova do Ulisses: registre em `docs/decisoes.md` com a data, e atualize o documento do assunto.
- Pergunta respondida: tire de `docs/pendencias.md`.
- Proposta nova: escreva no documento do assunto e marque como proposta; a pergunta vai para `docs/pendencias.md`.
- Os documentos em `docs/lore/`, `docs/design/`, `docs/arte/` e `docs/tecnico/` são cópias de documentos online (links no topo de cada um). Se mudar um lado, atualize o outro.
- Termos novos do mundo vão para `docs/glossario.md`.
- Não apague versões antigas: marque como superadas.

## Skills e ferramentas

Skills do Claude Code em `.claude/skills/` (as próprias começam com `einhenjar-`), MCP do Godot em `.mcp.json`, ferramentas de sprite em `tools/sprites/`. O que cada uma faz e por que foi escolhida: [docs/ferramentas/skills.md](docs/ferramentas/skills.md). Antes de escrever lore, use `einhenjar-mundo`; para quests, `einhenjar-questline`; para sprites, `einhenjar-sprites-8dir`.

## Git

- Uma branch por mudança, pull request para `main`.
- Não faça push nem merge sem o Ulisses pedir.
