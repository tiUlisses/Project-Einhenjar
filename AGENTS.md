# Project Einhenjar

Abra a pasta que contém `project.godot`. A demo **Einhenhar Saga — A Greve do Porto** usa Godot 4.3, GDScript e GL Compatibility. O nome do repositório é Project-Einhenjar.

- A cena inicial é `scenes/main.tscn`. A montagem do porto, dos atores e da interface ocorre em `scripts/main.gd`.
- Para combate, mapa, diálogos e persistência, siga a skill `einhenjar-gameplay`. Para validar a jornada e os exports, use `einhenjar-playtest`. Ambas ficam em `.agents/skills/`.
- Preserve os caminhos `res://`, os nomes dos autoloads e os identificadores de escolhas já salvas. A proposta de coop está em `docs/rede.md`.
- Versione fontes, PNGs e seus arquivos `.import`. Guarde dependências do MCP em `.devtools/` e builds em `build/`.
- Consulte [o guia de desenvolvimento](docs/desenvolvimento.md) para configurar o editor, o MCP e os testes.

## Memória do projeto (leia antes de mudar história, design ou arte)

- [docs/README.md](docs/README.md) é o índice de toda a documentação: lore, GDD, ofícios e economia, arte, estudo técnico, rede e demo.
- [docs/decisoes.md](docs/decisoes.md) lista o que o Ulisses já decidiu. Não reabra uma decisão registrada sem ele pedir.
- [docs/pendencias.md](docs/pendencias.md) lista o que está em aberto. Proposta não é decisão.
- Mundo, nomes e arte são originais; Ragnarok Online, Lost Ark e WoW são só inspiração de estilo. As regras completas estão em [CLAUDE.md](CLAUDE.md).
- Decisão nova: registre com data em `docs/decisoes.md` e atualize o documento do assunto.
- Para qualquer novo personagem ou monstro, siga a decisão de **anime compacto** e o [guia do elenco](docs/arte/anime-compacto/README.md). Confira o encaixe entre cabeça, pescoço e roupa nas oito vistas, a passada frontal e traseira e a escala ao lado do jogador no cais. Retratos de diálogo pertencem aos interlocutores com fala. Registre o estágio da arte no [roadmap do elenco](docs/arte/roadmap-elenco.md) e das criaturas no [bestiário](docs/arte/bestiario.html).
