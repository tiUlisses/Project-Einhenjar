# Einhenhar Saga

RPG de ação isométrico com sprites 2D, combate action e muita lore, num **Ceará paralelo de 1850**: industrial, noir, com deuses antigos mortos que viraram combustível.

## Demo: o prólogo em Fortaleza

Protótipo jogável. Você escolhe entre **Espadachim, Mago, Arqueira, Acólito, Atirador e Capoeirista**, cria o personagem (nome, tratamento, origem, aparência e atributos) e joga o prólogo inteiro, do nível 1 ao 5, como aluno da escola de ofício da sua classe na última semana de aula:

1. **A última semana de aula:** tutorial com o mestre da escola (alvos, a mecânica da classe, esquiva e habilidade), recados pela cidade e uma luta com Fuliginosos no beco.
2. **A Prova de Ofício:** um Autômato de Lume do Gabinete no Passeio Público (tutorial de chefe). Chove sobre quatro alunos, e só a Vista mostra o fraque sem rosto.
3. **A noite dos tocados:** um colega vai preso, outra assina com a Casa Studart, outro foge. Você foge pelos becos e escolhe onde dorme.
4. **O chamado:** Joana Quitéria manda chamar. A Presença do Cobrador na rua do Comércio.
5. **Terra da Luz, A Greve do Porto:** os jangadeiros de **Tia Simoa** e **Francisco, o Dragão do Mar** se recusam a levar pessoas escravizadas até o brigue da Casa Studart. Três levas no bloqueio (capangas, atiradores de aluguel, Fuliginosos e um Autômato de Lume), a guarda do armazém, o livro-caixa e **O Cobrador**, o Faminto da Avareza.
6. **A saída:** a Gazeta conta o que a sua escolha causou, as cartas das forças chegam e a cidade abre.

As missões ficam em arquivos de dados (`data/missoes/`), no formato da arquitetura de quests. O roteiro, os padrões provisórios e o formato estão em [docs/design/prologo.md](docs/design/prologo.md). Os diálogos do prólogo são rascunho (proposta).

A **Roda da Estiva** começa com Mestra Benvinda e a diária riscada do livro do porto. O capoeirista joga de mãos livres ou equipa a Navalha da Estiva. Na campanha da **Arqueira**, a tia Rosa guardou numa tira de algodão as marcas de uma travessia ameaçada do rio Ceará. [Ler as duas histórias](docs/lore/roda-e-passagem.md)

![Árvore de habilidades](docs/capturas/22_arvore_habilidades.png)

Cada nível dá pontos de atributo (estilo Ragnarok) e 1 ponto de habilidade, e quase todo nível abre uma habilidade nova na árvore. Nome, origem, atributos, experiência e árvore compõem a ficha, e cada classe tem a sua campanha. Regras em [docs/design/personagem-e-progressao.md](docs/design/personagem-e-progressao.md).

As seis classes, os moradores e os adversários usam os sprites de anime compacto e os efeitos de técnica feitos pelo Codex. A [galeria do elenco](docs/arte/anime-compacto/Galeria.html) permite comparar as animações, e o [bestiário](docs/arte/bestiario.html) reúne as criaturas da demo e as previstas para as regiões seguintes. O que ainda falta desenhar está nos [pedidos de arte](docs/arte/pedidos/README.md).

Duração: de 40 a 60 minutos (a greve sozinha, uns 15).

### Como jogar

1. A versão publicada antes do piloto está na [release de avaliação v0.3.0-rc.1](https://github.com/tiUlisses/Project-Einhenjar/releases/tag/v0.3.0-rc.1). No Mac, extraia o ZIP **macOS-universal** e abra o aplicativo. Para desenvolvimento, abra `project.godot` no Godot 4.3 e pressione **F5**.
2. Na criação, escolha uma das seis classes. A tela mostra a escola, a arma e o retrato. Gire a prévia, troque cabelo e traje ou consulte a aba **Classe** para ver as habilidades e a bolsa inicial.
3. **Iniciar campanha** grava o progresso da classe. Escolha **Prólogo de Fortaleza** para começar pela escola ou **Greve do Porto** para começar no cais. Na próxima visita, **Continuar campanha** retoma aquele personagem.
4. **Testar do início** abre um prólogo temporário. **Testar a greve** abre o cais no nível 4, com a arma da classe, chapéu, camisa, capa e calçados. Pressione **I** para vestir uma peça ou abrir o **Catálogo**, que permite pesquisar os 191 itens. No piloto, equipe camisa, capa ou calçado e confira os atributos na ficha. O personagem conserva a roupa escolhida na criação. **Esc → Trocar de personagem** volta à criação.

**Piloto de movimento e chapelaria.** Na criação, selecione **Movimento → Caminhada** e gire as setas por oito direções. Compare a Atiradora e o Capoeirista no mesmo ângulo. Em **Cosméticos**, alterne o topo entre cabeça livre, palha e flor. Em jogo, **C** abre o guarda-roupa. Se a palha estiver equipada na mochila, retire-a com **I** para ver a flor. [Caminhadas das seis escolas](docs/arte/anime-compacto/Caminhada-das-seis-escolas.webp) · [Guia da palha e da flor](docs/arte/chapelaria-piloto.md)

Para ver os dois lados da ginga na criação, escolha **Capoeirista** e use o seletor **Movimento**. Em **Testar a greve**, você pode experimentar a mesma guarda em combate. Aponte o mouse para um adversário, aperte **R** e use **A/D** para trocar de lado olhando para ele. Experimente também recuar. Abra **I**, equipe a **Navalha da Estiva** e repita o movimento para acompanhar a mão que segura o cabo. Na mesma sessão, o **Chapéu de Palha de Carnaúba** permite conferir a altura da aba sobre o rosto.

[Notas da versão e roteiro para comparar as seis classes](docs/releases/v0.3.0-rc.1.md)

[Ficha e progressão](docs/design/personagem-e-progressao.md) · [Guia do projeto](docs/README.md) · [Integração do elenco com os cenários](docs/demo/integracao-elenco-e-cenarios.md)

### Controles

| Ação | Tecla |
|---|---|
| Andar | WASD, ou segurar o botão direito do mouse |
| Mirar / usar o ataque básico da classe | Mouse / botão esquerdo |
| Esquiva (invulnerável) ou a variante de posicionamento da linha | Espaço |
| Habilidades da barra (abrem com o nível; T no nível 10) | Q / E / F / T |
| Mecânica da classe (no Atirador, recarregar: aperte de novo na faixa dourada para recarga perfeita) | R |
| Consumíveis da barra (a Garrafada ocupa o primeiro atalho inicial) | 1 a 4 |
| Inventário, equipamentos e catálogo | I |
| Falar / interagir | G |
| Sentar ou levantar | X |
| A Vista (segurar: realça pistas, sem dano) | V |
| Diário de missões, escolhas, Gazeta e itens de história | J |
| Guarda-roupa (cabelo, traje, acessórios, tintas e mascote) | C |
| Ficha e atributos / árvore de habilidades | P / K |
| Quarta habilidade, a partir do nível 10 | T |
| Subir 1 nível (só para testar) | F9 |
| Pausa, controles, figurino e troca de personagem | Esc |

Áreas vermelhas ou douradas no chão avisam um golpe: saia delas.

## Estrutura

```
autoload/      Events (barramento), WorldState (mundo do jogador), Session (quem manda), Controls,
               Personagem (ficha, atributos e árvore de habilidades)
scripts/
  actors/      Actor, AnimeSprite (folha anime compacto), Player (seis classes), Enemy, Fuliginoso,
               AutomatoLume, AlvoTreino, BossCobrador, Npc, LayeredSprite (reserva em camadas), Fauna
  combat/      Combat, Estados (lento, atordoado, escudo...), kits/ (um kit por classe), Escolas,
               Projectile, Telegraph, EfeitoAnime e Fx (efeitos do Codex), Loot, Pickup, Items
  world/       Level (mapas ASCII isométricos + A*), Missoes (quests em dados), QuestGreve, Contexto
               (condições e marcadores), Pista, Efeitos, Interactable, PortoVisual (o porto em 3D)
  ui/          Hud, DialogueBox, Diario, GuardaRoupa, Figurino, CriacaoPersonagem, FichaPersonagem,
               EditorAparencia, TextoFicha
  net/         PlayerInput, LocalInput (entrada como intenção, pronta para coop)
data/          porto.txt e mapas/ (escola, centro, Passeio), missoes/ (quests do prólogo), dialogos.json e
               dialogos/, npcs.json, escolas.json, itens.json, cosmeticos.json, progressao.json, origens.json,
               efeitos.json, habilidades_comuns.json, classe_<id>.json (as seis classes)
assets/        visuais/ (anime compacto: classes, elenco, efeitos e ícones), interface/ (molduras da HUD),
               porto_3d/, sprites/ (reserva em camadas e fauna), shaders/, tiles/
tools/         smoke_test.gd, testes/ (cenas de teste), validar_dialogos.py, sprites/ e arte/ (pipelines),
               empacotar_demo.gd e distribuicao/ (pacote para Mac), gen_placeholders*.py
docs/          README.md (índice), decisoes.md, pendencias.md, lore/, design/, arte/ (elenco e pedidos ao
               Codex), rede.md (proposta de coop e hub), arte-pipeline.md
```

## Online

O modelo é o do Genshin Impact: cada pessoa tem o seu mundo e as suas decisões, pode receber parceiros para jogar junto com drop próprio para cada um, e há um hub comum para negociar. A demo é single player, mas o código já separa mundo, sessão e entrada. Veja a proposta em [docs/rede.md](docs/rede.md).

## Testes

```sh
python3 tools/validar_dialogos.py
xvfb-run godot --path . --audio-driver Dummy --rendering-driver opengl3 --fixed-fps 20 -s tools/smoke_test.gd -- /tmp/capturas
```

O validador confere os diálogos contra o guia de voz e o formato do motor. O teste de fumaça joga o prólogo inteiro sozinho (criação de personagem, as cinco missões e a greve), gasta os pontos de cada nível, confere itens e escolhas do fim, confere que todo o elenco hostil caiu com a folha anime, abre a ficha e a árvore, sobe ao nível 10 para escolher a linha (e até o 12, se a variante do Espaço da linha abrir depois) para testar a variante do Espaço, e salva capturas de cada mapa, luta e diálogo importante. Falha se travar numa etapa ou se os dados das classes tiverem erro.

Sem opções, a sessão do teste é um ensaio e não mexe no save. Com `--campanha-isolada` (e uma pasta de dados vazia, como na CI) ele grava a campanha e também testa o Continuar no meio de cada etapa de conversa:

```sh
env XDG_DATA_HOME=/tmp/dados-teste xvfb-run godot --path . --audio-driver Dummy --rendering-driver opengl3 --fixed-fps 20 -s tools/smoke_test.gd -- /tmp/capturas --campanha-isolada
```

Outras opções: `--classe=<id>` joga o prólogo com outra classe e `greve` começa direto no porto. O `tools/smoke_greve.gd` joga só a greve da Atiradora e confere as seis baixas com folha anime, e o `tools/testes/kits.gd` usa cada técnica das seis árvores no nível 35. O fluxo **Build da demo** no GitHub Actions roda o validador, o prólogo da Atiradora com `--campanha-isolada`, o `smoke_greve.gd` e as cenas de `tools/testes/` (criação e ficha, migração de fichas e piso dos combatentes), e reprova qualquer `SCRIPT ERROR` ou `ERROR` no log; os comandos de cada passo estão em `.github/workflows/build.yml`.
