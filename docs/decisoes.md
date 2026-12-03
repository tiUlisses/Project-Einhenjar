# Registro de decisões

Tudo o que o Ulisses decidiu. Uma decisão aqui vale mais que uma proposta em qualquer outro documento. Propostas que ele ainda não aprovou ficam em [pendencias.md](pendencias.md).

Como registrar: uma linha nova no topo da tabela do assunto, com a data, o que foi decidido e onde está o detalhe. Se uma decisão substitui outra, marque a antiga como "Superada" em vez de apagá-la.

## Visão e escopo

| Data | Decisão | Detalhe |
| --- | --- | --- |
| 2026-12-01 | O projeto cobre o produto inteiro: ideia, concepção, arte, história, gameplay e um ambiente de demonstração | [visao-geral.md](visao-geral.md) |
| 2026-12-01 | Ragnarok Online, Lost Ark e WoW são inspiração **só de estilo** (arte, gameplay, narrativa). Mundo, nomes, personagens e arte são originais. Não usar "Rune Midgard" nem nada da Gravity | [tecnico/estudo-rathena-vs-engine.md](tecnico/estudo-rathena-vs-engine.md) |
| 2026-12-01 | Reaproveitar assets open source de qualidade e mecânicas já validadas por jogos grandes | [arte/arte-open-source.md](arte/arte-open-source.md) |

## Tecnologia

| Data | Decisão | Detalhe |
| --- | --- | --- |
| 2026-12-01 | **Skills e MCP do Claude no repositório:** instalar só as skills recomendadas na pesquisa (Godot, narrativa, skill-creator), 3 skills próprias e o MCP do Godot para o Claude Code. Geração de sprites por IA e pacotes com hooks invasivos ficam de fora | [ferramentas/skills.md](ferramentas/skills.md) |
| 2026-12-01 | **Não usar rAthena.** Ele só serve como leitura de referência (fórmulas, curvas de XP, estrutura de quests) | [tecnico/estudo-rathena-vs-engine.md](tecnico/estudo-rathena-vs-engine.md) |
| 2026-12-01 | **Godot 4** como engine (a demo usa Godot 4.3), com export para **navegador** (HTML5) e **desktop** | [tecnico/estudo-rathena-vs-engine.md](tecnico/estudo-rathena-vs-engine.md) |
| 2026-12-01 | **Modelo online estilo Genshin Impact:** cada jogador tem o seu mundo e as suas decisões, recebe parceiros em coop para atividades com drop próprio para cada um, e existe um hub comum para negociar | [rede.md](rede.md) |
| 2026-12-01 | A demo é single player, mas a arquitetura já separa mundo, sessão e entrada para o coop e o hub. A rede fica como proposta | [rede.md](rede.md) |

## Arte

| Data | Decisão | Detalhe |
| --- | --- | --- |
| 2026-12-02 | A passada da Atiradora orienta as seis classes. Cada direção deve mostrar a alternância dos apoios e a articulação dos braços. O Capoeirista conserva o acabamento pintado e a ginga da Estiva. A chapelaria começa pela palha na testa e pela flor presa à têmpora. A aprovação desses dois desenhos precede a criação de outros modelos. | [Movimento](arte/anime-compacto/README.md) · [Encaixe da chapelaria](arte/chapelaria-piloto.md) |
| 2026-12-02 | Na ginga, o capoeirista mantém o adversário à frente enquanto avança, recua e circula. Cada perna muda o apoio e o braço oposto protege o tronco. A empunhadura acompanha os dedos em cada vista. | [Guia do elenco](arte/anime-compacto/README.md) |
| 2026-12-02 | **Chapelaria revista no piloto acima.** A chapelaria toma o crânio e a linha da testa como medidas; a aba, a copa e o encaixe variam conforme o modelo. Na HUD, o papel de cordel, as gravuras de jangada e carnaúba e a renda de bilro passam a identificar o cais de Fortaleza. | [Roteiro de validação](releases/v0.3.0-rc.1.md) |
| 2026-12-01 | Depois desta entrega do elenco em anime compacto, o desenvolvimento prioriza cenários, métricas e módulos de gameplay. Uma nova rodada visual de HUD e habilidades será avaliada a partir dos módulos jogáveis. | [Integração com cenários](demo/integracao-elenco-e-cenarios.md) |
| 2026-12-01 | A greve reúne no combate os seis oponentes já mapeados para Fortaleza. As quatro classes que acompanham a Atiradora e os seis inimigos seguem o anime compacto. Corpo, cabeça e botas são conferidos na câmera final, junto com o preparo e o impacto das habilidades. Os moradores conservam a disposição aprovada no cais. | [Demo](demo/greve-do-porto.md) · [Bestiário](arte/bestiario.html) |
| 2026-12-01 | **Anime compacto para todo o elenco em jogo.** Jogadores, NPCs, inimigos e chefes compartilham o acabamento da Atiradora. Cabeça, nuca e gola acompanham o mesmo apoio de pose nas oito vistas. Monstros conservam sua anatomia. Retrato de diálogo é reservado a quem participa de uma interação com fala. Os conceitos desenhados seguem aprovados e cada nova peça em jogo passa por validação. | [Padrão de arte](arte/anime-compacto/README.md#padrão-de-arte-do-elenco) · [Roadmap do elenco](arte/roadmap-elenco.md) |
| 2026-12-01 | A caminhada lateral do anime compacto foi aprovada. Nas vistas de frente e de costas, a passada precisa acompanhar a profundidade. Francisco, o Dragão do Mar, Tia Simoa e Joana Quitéria recebem sprites próprios. Os jangadeiros do cais compartilham uma base. | [Guia do anime compacto](arte/anime-compacto/README.md) |
| 2026-12-01 | Ulisses escolheu a **direção A, anime compacto**, para personagens em jogo. A animação preserva o figurino aprovado com cabelo e roupa substituíveis independentemente. Luz do cenário, sombra no piso, escala perto das construções e apoio das botas orientam a composição no cais. | [Guia do anime compacto](arte/anime-compacto/README.md) |
| 2026-12-01 | Ulisses rejeitou o resultado visual da rodada chibi para os personagens em jogo e pediu um novo estudo com traço mais próximo do anime das referências enviadas. O estudo seguinte levou à escolha da direção A. | [Rodada chibi arquivada](arte/poses-chibi/README.md) |
| 2026-12-01 | Ulisses aprovou a parte desenhada do caderno de elenco para retratos, telas, fundos e referência de figurino. Para o primeiro estudo dos personagens em jogo, pediu uma pose-base chibi em torno de 128×128 px e variações de movimento e combate com e sem equipamento. | [Caderno aprovado](arte/proposta-elenco/Proposta-visual-do-elenco.pdf) · [Estudo dos sprites](arte/poses-chibi/README.md) |
| 2026-12-01 | **Superada para os personagens em jogo.** Primeiros estudos de sprites pré-renderizados em 8 direções a partir de modelos 3D de packs CC0 (Quaternius, Kenney, KayKit), renderizados no Blender | [arte/arte-open-source.md](arte/arte-open-source.md) |
| 2026-12-01 | **Superada para os personagens em jogo.** O primeiro estudo previa pré-renderização no Blender | [arte/arte-open-source.md](arte/arte-open-source.md) |
| 2026-12-01 | **Superada para a autoria dos personagens.** O formato 8×8 com célula 64×96 e pivô (32, 86) é a folha de compatibilidade. O tile isométrico mede 64×32 | [arte-pipeline.md](arte-pipeline.md) |
| 2026-12-01 | A arte no estilo RO é a base para vender cosméticos; o personagem precisa de personalização, animais, profissões e crafting | [design/oficios-economia-v0.1.md](design/oficios-economia-v0.1.md) |

## Mundo e lore

| Data | Decisão | Detalhe |
| --- | --- | --- |
| 2026-12-01 | **Ambientação:** Ceará num universo paralelo, 1850, revolução industrial, tom noir. Caatinga, montanhas de Quixadá e litoral exploráveis. Deuses antigos (no estilo das mitologias que inspiram o RO) convivem com o catolicismo nordestino. Herdeiros de guerreiros fundaram famílias; magia e indústria coexistem. Começa no Ceará e depois expande para outros estados | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) |
| 2026-12-01 | A bíblia v0.1 (reino de fantasia medieval com campanha linear) está **superada** pela v0.2 | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) |
| 2026-12-01 | **Sem campanha central.** Mundo vivo, conflitos em cada cidade e região, reputação, leveling não linear (vários caminhos até o nível máximo, como WoW e Skyrim) | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) |
| 2026-12-01 | **7 Casas de coronéis**, cada uma ligada a 1 pecado capital e 1 virtude, e as cidades sob cada Casa devem transmitir esse clima | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) |
| 2026-12-01 | As Casas usam **sobrenomes conhecidos do Ceará** para dar pertencimento. Os membros das famílias são fictícios; figuras reais só aparecem como heróis (Dragão do Mar, Tia Simoa) | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) |
| 2026-12-01 | **Terra da Luz:** a abolição no Ceará (primeira província a abolir) vira uma subtrama de quests | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) |
| 2026-12-01 | **Questlines inspiradas em eventos históricos do Brasil:** só o nome e a inspiração do evento. Culpados, causas e resoluções são da lore (demônios, monstros etc.). Proposta adotada: os Sete Famintos do Sem-Nome, sempre com um culpado humano junto | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) |
| 2026-12-01 | **Canudos** entra como questline futura (Bahia, com origem em Quixeramobim). Foi a leitura de "camões" na mensagem do Ulisses, e ele não corrigiu | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) |
| 2026-12-01 | **Fio de fundo opcional "A Chuva Presa":** um mistério que liga as regiões do Ceará (o Sem-Nome é o que restou de Oran, partido no fim do Crepúsculo). Continua sem campanha central: o fio é opcional e nunca obrigatório para evoluir. Os detalhes ainda são proposta | [roadmap-narrativo.md](roadmap-narrativo.md) |
| 2026-12-01 | **O protagonista é um Desperto.** O sangue dos Einhenhar está se fortalecendo nas novas gerações, e por isso existem muitos Despertos (o que justifica muitos jogadores) | [roadmap-narrativo.md](roadmap-narrativo.md) |
| 2026-12-01 | **O poder das Casas vem de várias fontes, não de uma só:** poderes inerentes de sangue, corrompidos ao longo dos anos, e diversas figuras de poder, artefatos que os jogadores podem cobiçar | [roadmap-narrativo.md](roadmap-narrativo.md) |

## Sistemas: status, itens e progressão

| Data | Decisão | Detalhe |
| --- | --- | --- |
| 2026-12-02 | **Nível máximo 99** ao fim do projeto e **99 no máximo por atributo**. A primeira fase da história leva **até o nível 20** | [design/status-e-equipamentos.md](design/status-e-equipamentos.md) |
| 2026-12-02 | Estrutura matemática de ataque, defesa, vida, regeneração de vida e resistência a estados com base nas boas práticas de MMOs de mercado (WoW como referência). Atributos secundários como a **Maestria** vêm dos equipamentos, como no WoW. Os números são proposta e ficam em `data/status.json` | [design/status-e-equipamentos.md](design/status-e-equipamentos.md) |
| 2026-12-02 | **Inventário em aba própria**, uso de itens, chapéus e armas com status, defesa e afins, e uma variedade inicial de equipamentos com **conjuntos que fazem combos** | [design/status-e-equipamentos.md](design/status-e-equipamentos.md) |
| 2026-12-02 | O figurino escolhido na criação identifica a classe. Só topo da cabeça, rosto e pescoço recebem adornos. As demais peças continuam a compor atributos e conjuntos. A arma desenhada faz parte do gesto da escola. | [Figurino e acessórios](arte/equipamentos-camadas.md) |
| 2026-12-02 | **Superada.** Equipamento visível em camadas, como no Ragnarok: cada equipamento tem sprite própria que acompanha a movimentação do personagem nas 8 direções. A arte é do Codex, pelos pedidos em `docs/arte/pedidos/` | [arte/equipamentos-camadas.md](arte/equipamentos-camadas.md) |
| 2026-12-02 | Habilidades alternáveis na barra e uma **habilidade suprema no nível 20**, mais poderosa, que depende da árvore que o jogador montou | [design/status-e-equipamentos.md](design/status-e-equipamentos.md#6-vertentes-talentos-maestria-e-supremas) |
| 2026-12-02 | **Tipos de árvore por classe** (as vertentes): por exemplo, o Acólito de dano físico prepara o Profano e o de dano mágico prepara o exorcista (Capelão). O mesmo vale para as outras classes | [design/vertentes/](design/vertentes/) |

## Classes

| Data | Decisão | Detalhe |
| --- | --- | --- |
| 2026-12-02 | O Capoeirista entra na demo como sexta classe jogável. Seu combate é corpo a corpo, de mãos livres ou com navalha. A arqueira passa a ter identidade e história indígenas. Ambas seguem anime compacto. | [A Roda da Estiva e a Passagem do Barro](lore/roda-e-passagem.md) |
| 2026-12-01 | Estrutura: cada classe base tem **2 linhas**, e cada linha tem **2 especializações finais**. Base no nível 1, linha no 10, final no 30 (máximo 50, ainda suposição; **o máximo 50 foi superado** pelo nível 99 de 2026-12-02) | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) |
| 2026-12-01 | Classes pedidas pelo Ulisses: Espadachim (Cavaleiro → Mestre das Armas / General; Errante → Duelista / Sobrevivente), Mago (magia de área e de alvo único; magos de batalha corpo a corpo de cura e de dano), Arqueiro (caça com arco ou peixeira e animais; músicos e boiadeiros), Acólito (sacerdote puro e impuro; monge tanque e monge de burst) | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) |
| 2026-12-01 | **Atirador** (pistoleiros) é a 5ª classe base, com as linhas Pistoleiro e Bacamarteiro | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) |
| 2026-12-01 | **Capelão** junta cura e exorcismo na linha pura do Sacerdote; o Profano é a linha impura. O Monge cobre tanque e burst | [lore/mundo-e-classes-v0.2.md](lore/mundo-e-classes-v0.2.md) |

## Demo

| Data | Decisão | Detalhe |
| --- | --- | --- |
| 2026-12-01 | A criação de personagem deve permitir jogar a mesma greve com **Espadachim, Mago, Arqueiro, Acólito e Atirador**, para validar cada classe individualmente. | [Roadmap do elenco](arte/roadmap-elenco.md) |
| 2026-12-01 | Recorte confirmado: **"A greve do porto"** no porto de Fortaleza, cerca de 15 minutos, com Tia Simoa, capangas da Casa Studart, o livro-caixa e o chefe O Cobrador | [demo/greve-do-porto.md](demo/greve-do-porto.md) |
| 2026-12-01 | **Recorte inicial, superado para a seleção de classe:** a primeira versão jogável da greve estreou com Atirador / Pistoleiro | [demo/greve-do-porto.md](demo/greve-do-porto.md) |
