# Einhenhar Saga — Documento de Design (v0.1)

> **Cópia em Markdown** do [documento online](https://claude.ai/artifact/NjDzLFCHWKMpuRCdWHSGjN), exportada em 2026-12-01.
> **Status:** **parcialmente superado.** A ambientação, as classes e a estrutura de campanha foram substituídas pela [bíblia de lore v0.2](../lore/mundo-e-classes-v0.2.md). Continuam valendo: câmera isométrica, sprites 2D, controles, combate action, reputação e lore contada pelo ambiente.
> Ao mudar algo aqui ou no documento online, atualize o outro e registre a mudança em [decisoes.md](../decisoes.md).

1 de dezembro de 2026 · Ulisses Nunes Rocha

## Visão geral e pilares

Einhenhar Saga é um RPG de ação isométrico em sprites 2D, onde o jogador atravessa as regiões do reino de Einhenhar seguindo uma campanha de história, com combate rápido baseado em habilidades e esquiva. As referências são de sensação, não de conteúdo: o charme visual dos MMOs 2D isométricos, a fluidez do combate action moderno e a progressão narrativa por zonas dos MMOs de fantasia. Mundo, nomes, personagens, mapas e arte são todos originais.

**Gênero:** ARPG isométrico com campanha guiada por história. **Plataforma alvo:** PC (teclado e mouse), com suporte a gamepad. **Público:** fãs de RPG online clássico que querem combate mais ágil.

> Suposição: começamos como jogo single-player (com coop opcional depois), não como MMO. Um MMO multiplica o escopo de servidor, economia e conteúdo. Ver perguntas no fim.

**Pilares de design** (toda decisão deve servir a pelo menos um):

1. **Cada golpe tem peso.** Combate responsivo, com animações curtas, impacto visível (hit-stop, tremor de tela, partículas) e esquiva que salva de verdade. Nada de trocar golpes parado.
2. **Um reino que conta a própria história.** Cada região tem conflito, facções, ruínas e personagens próprios. Lore aparece no mundo (diálogos, objetos, cenários), não só em textos longos.
3. **Charme de sprite feito à mão.** Personagens chibi expressivos sobre cenários isométricos detalhados e coloridos. A leitura do combate nunca é sacrificada pelo visual.
4. **Progresso sempre visível.** Toda sessão termina com algo novo: um capítulo, uma habilidade, um equipamento, uma região aberta.

**Fora de escopo na v1:** mundo aberto sem costura, PvP, economia entre jogadores, criação de itens complexa.

## Câmera e identidade visual

A câmera é isométrica fixa (ângulo de cerca de 45° na horizontal e 30° na vertical), centrada no personagem, com zoom limitado em 2 ou 3 níveis. Ela não gira: isso mantém o cenário pintado legível e simplifica a arte.

- **Personagens:** sprites 2D com proporção chibi (cabeça grande, corpo curto), desenhados em 8 direções. Equipamentos visíveis trocam partes do sprite (cabeça, arma, escudo, capa).
- **Cenários:** tiles e objetos isométricos pintados, com profundidade por camadas (o personagem passa atrás de árvores, muros e colunas, com contorno visível quando oculto).
- **Efeitos de habilidade:** podem ser 2D ou partículas em 3D leve sobre o sprite, desde que respeitem a paleta. Telegráficos de ataque inimigo usam formas no chão (círculos, cones, linhas) em vermelho/laranja.
- **Interface:** molduras de fantasia medieval clara e ornamentada, ícones pintados, fonte legível.
- **Paleta por região:** cada região tem cores dominantes próprias, para o jogador saber onde está só de olhar.

> Suposição: motor 2.5D (sprites 2D num mundo com profundidade, como Godot ou Unity). Isso permite colisões, iluminação e efeitos modernos sem perder o visual de sprite.

Todo o design de personagens e cenários é original; as referências servem para proporção, ângulo e clima, nunca para copiar personagens, mapas ou monstros existentes.

## Controles

O esquema padrão é WASD para mover e mouse para mirar, porque é o que dá a sensação action com esquiva precisa. Clique para mover (estilo clássico) fica como opção nas configurações.

| Ação | Teclado e mouse | Gamepad |
| --- | --- | --- |
| Mover | WASD | Analógico esquerdo |
| Mirar | Cursor do mouse | Analógico direito (ou mira automática suave) |
| Ataque básico | Botão esquerdo | X / Quadrado |
| Habilidades 1 a 4 | Q, E, R, botão direito | A, B, Y, RT |
| Habilidades 5 a 8 | 1, 2, 3, 4 | LT + A, B, X, Y |
| Esquiva | Espaço | RB / R1 |
| Habilidade suprema | T | LB + RB |
| Interagir | F | A / X |
| Poções | Z, X, C | Direcional |
| Mapa / Diário de missões | M / J | Select |

> Suposição: o padrão é WASD + mouse. Uma alternativa é mover com clique e usar QWER para habilidades (estilo dos ARPGs clássicos). Os dois esquemas serão testados no protótipo antes de fixar o padrão.

Regras de sensação: a esquiva cancela quase qualquer animação de ataque; o personagem vira na direção do cursor ao usar uma habilidade; existe buffer de entrada de cerca de 150 ms para encadear comandos.

## Combate

O combate é em tempo real, baseado em posicionamento: o jogador mira habilidades com o cursor, lê os telegráficos inimigos no chão e usa a esquiva para escapar. Não há alvo travado nem rolagem de acerto: se a área atingiu o inimigo, acertou.

**Habilidades**

- Cada classe tem cerca de 16 habilidades no total e leva 8 equipadas, mais 1 suprema.
- Cada habilidade tem tempo de recarga próprio (3 a 30 s) e, em geral, custo de recurso.
- Tipos de execução: instantânea, combo (apertar de novo para o próximo golpe), carregada (segurar e soltar) e canalizada (segurar para manter).
- Cada habilidade tem 3 níveis de aprimoramento com escolhas (por exemplo, "mais dano" ou "aplica lentidão"), o que cria builds.

**Esquiva**

- Avanço curto (cerca de 4 m) com invulnerabilidade nos primeiros 0,3 s.
- 2 cargas, cada uma recarrega em 6 s. Esquivar no último instante de um golpe ativa uma "esquiva perfeita" com breve câmera lenta e bônus de dano.

**Recursos e defesa**

- Vida, poções com recarga compartilhada (sem spam) e um recurso próprio por classe (fúria, mana, foco etc.).
- Barra de postura nos inimigos elite e chefes: quebrar a postura com golpes pesados deixa o inimigo atordoado e vulnerável.
- Golpes e habilidades marcados como "inquebráveis" não podem ser interrompidos, o que vira uma escolha tática.

**Inimigos e chefes**

- Monstros comuns em grupos, com papéis claros (avançam, atiram de longe, protegem, curam).
- Elites com 1 ou 2 mecânicas e telegráficos.
- Chefes de capítulo com fases, padrões aprendíveis e uma mecânica ligada à lore da região (por exemplo, um guardião que só pode ser ferido quando o jogador destrói os selos do salão).

> Suposição: o dano é visível em números flutuantes, que podem ser desligados. A dificuldade terá 3 níveis, escolhidos na criação do personagem e alteráveis na cidade.

## Classes iniciais

O jogo começa com 4 classes, cobrindo corpo a corpo pesado, corpo a corpo ágil, distância física e magia. Todas conseguem jogar a campanha sozinhas; a diferença é o ritmo e o estilo.

| Classe | Papel | Arma | Recurso | Estilo de jogo | Habilidade marcante |
| --- | --- | --- | --- | --- | --- |
| Guardião Rúnico | Corpo a corpo, resistente | Martelo e escudo | Fervor (sobe ao bloquear e acertar) | Lento e pesado, quebra postura, controla grupos | Selo do Bastião: crava runas no chão que puxam e atordoam inimigos |
| Lâmina Errante | Corpo a corpo, ágil | Duas lâminas | Ímpeto (cargas geradas por combos) | Combos rápidos, mobilidade alta, dano alto e defesa baixa | Dança de Aço: série de investidas entre inimigos próximos |
| Batedor das Brumas | Distância física | Arco longo | Foco (regenera parado, gasta em disparos fortes) | Kite, armadilhas, tiros carregados | Flecha do Horizonte: tiro carregado que atravessa a tela |
| Tecelão do Éter | Magia em área | Cajado e grimório | Mana | Combina elementos (fogo, gelo, raio) para criar reações | Convergência: funde os 2 últimos elementos usados numa explosão |

**Evolução de classe.** Por volta do nível 30, uma missão de história própria da classe libera a escolha entre 2 especializações (por exemplo, o Guardião Rúnico vira Bastião, focado em defesa, ou Arauto, focado em dano sagrado). Cada especialização traz novas habilidades e muda a aparência do sprite.

> Suposição: 4 classes com 2 especializações cada (8 caminhos no total) é um escopo realista para a primeira versão. Nomes são provisórios.

## Progressão por história e lore

A progressão segue a campanha principal: cada região do reino é um ato da história, e completar o ato abre a próxima região. O jogador sobe de nível principalmente fazendo missões de história e secundárias, não repetindo monstros.

**Premissa (provisória).** O reino de Einhenhar foi erguido sobre sete Runas Fundadoras, pedras vivas que mantêm a terra fértil e as criaturas antigas adormecidas. As runas estão rachando, uma por região. O jogador é um Portador, alguém que consegue tocar uma runa sem ser consumido, e viaja pelo reino para descobrir quem está quebrando os selos e por quê.

**Regiões da primeira versão**

| Região | Níveis | Paisagem | Conflito local | Facções e povos |
| --- | --- | --- | --- | --- |
| Vale de Aurelind | 1 a 12 | Campos, vilas e a capital Brasvik | Colheitas apodrecem e um culto prega o fim do reino | Coroa de Brasvik, Culto da Cinza |
| Bosque de Myrrwald | 12 a 22 | Floresta antiga e árvores colossais | A Árvore-Mãe adoece e os guardiões da mata culpam os humanos | Velhari (povo silvano), lenhadores da fronteira |
| Dunas de Kharesh | 22 a 32 | Deserto, oásis e um império soterrado | Caçadores de relíquias despertam os reis-múmia | Caravanas livres, Ordem da Areia |
| Picos de Skaldren | 32 a 42 | Montanhas geladas e forjas sob a rocha | Os clãs ferreiros escavaram fundo demais | Clãs da Bigorna, gigantes do gelo |
| Brejo de Morvhal | 42 a 50 | Pântano, ruínas afundadas e névoa | Os mortos não ficam enterrados e a verdade sobre as runas aparece | Bruxas do brejo, a Corte Afogada |

**Estrutura de uma região**

1. Chegada: uma cena curta apresenta a região, seu povo e o problema.
2. 4 a 6 capítulos de história, cada um com 3 a 5 missões e um elite ou mini-chefe.
3. Missões secundárias ligadas a personagens locais, que dão XP, reputação e lore.
4. Masmorra da região, com chefe ligado à runa local.
5. Desfecho: a runa é restaurada ou perdida, a região muda visualmente e a próxima abre.

**Como a lore aparece**

- Fragmentos da Crônica: páginas espalhadas pelo mundo que contam a história antiga da região, guardadas num livro no menu.
- Diálogos e falas de ambiente dos NPCs que mudam conforme a história avança.
- Objetos e cenários com história (estátuas, murais, cadáveres de aventureiros) que podem ser inspecionados.
- Reputação com as facções de cada região, que libera missões, vendedores e trajes.

> Suposição: nível máximo 50 e 5 regiões na primeira versão; as outras 2 runas ficam para expansões. Todos os nomes são provisórios e originais.

## Loop principal

O loop central dura de 20 a 40 minutos por capítulo: o jogador recebe uma missão, explora e luta, enfrenta um elite ou chefe, recebe recompensas e volta à cidade para ajustar a build antes do próximo capítulo.

**Loop de um capítulo (5 passos)**

1. Receber a missão na cidade ou no campo.
2. Explorar e lutar contra grupos de monstros.
3. Enfrentar um elite ou chefe.
4. Receber recompensas (XP, equipamento, lore).
5. Voltar à cidade para ajustar a build e seguir para o próximo capítulo.

A volta à cidade é o momento de respiro: é onde a build muda, a reputação sobe e a lore da região avança pelos NPCs.

- **Minuto a minuto:** mover, mirar, usar habilidades, esquivar de telegráficos e coletar saques.
- **Por sessão (1 a 2 horas):** fechar 2 ou 3 capítulos, ganhar 1 ou 2 níveis e desbloquear uma habilidade ou aprimoramento.
- **Longo prazo:** completar as 5 regiões, evoluir a classe, montar builds com equipamentos de conjunto e, depois da campanha, enfrentar masmorras em dificuldade elevada.

> Suposição: o pós-campanha (masmorras difíceis, chefes de desafio) é o conteúdo repetível da v1, sem sistemas de MMO como guildas ou raides.

## Perguntas em aberto

Estas respostas mudam o escopo do jogo; até decidirmos, o documento segue as suposições marcadas acima.

- [ ] **Formato:** single-player com coop opcional (suposição atual) ou um MMO/online persistente desde o início?
- [ ] **Nome do reino:** usar Einhenhar como nome do reino? A descrição do projeto fala em "Rune Midgard", que é o nome do mundo de Ragnarok Online, então sugiro trocar por um nome original.
- [ ] **Controles padrão:** WASD + mouse (suposição atual) ou clique para mover com habilidades em QWER?
- [ ] **Plataformas:** só PC na primeira versão, ou também consoles ou celular?
- [ ] **Motor e equipe:** já existe preferência de motor (Godot, Unity, outro) e qual o tamanho da equipe e o prazo?
- [ ] **Tom da história:** fantasia leve e colorida, ou mais sombria e madura sob o visual fofo?
- [ ] **Modelo de negócio:** jogo pago, gratuito com cosméticos, ou ainda não definido?
