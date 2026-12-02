# Einhenhar Saga

RPG de ação isométrico com sprites 2D, combate action e muita lore, num **Ceará paralelo de 1850**: industrial, noir, com deuses antigos mortos que viraram combustível.

## Greve do Porto

Primeiro protótipo jogável. Porto de Fortaleza à noite: os jangadeiros, liderados por **Tia Simoa** e **Francisco, o Dragão do Mar**, se recusam a levar pessoas escravizadas até o brigue da Casa Studart. Você escolhe entre **Espadachim, Mago, Arqueiro, Acólito e Atirador** e participa da greve.

1. Fala com Tia Simoa no cais.
2. Defende o bloqueio contra três levas de capangas, atiradores de aluguel, Fuliginosos e um Autômato de Lume.
3. Entra no Armazém Studart atrás do livro-caixa que prova quem financia o tráfico.
4. Enfrenta **O Cobrador**, o Faminto da Avareza.
5. Decide para onde vai o livro-caixa. A escolha fica salva no seu mundo.

Na campanha, nome, origem, atributos, experiência e árvore de habilidades compõem a ficha de cada classe. A missão dura cerca de 15 minutos. As cinco classes, os moradores e os adversários do porto usam sprites de anime compacto. A [galeria do elenco](docs/arte/anime-compacto/Galeria.html) permite comparar as animações. O [bestiário](docs/arte/bestiario.html) reúne as criaturas da demo e as previstas para as regiões seguintes.

## Prólogo de Fortaleza

Na campanha da Atiradora, a Escola de Tiro introduz a mira, a recarga e a esquiva. Os recados pelo centro levam à Prova de Ofício no Passeio Público, onde o Autômato de Lume enfrenta os alunos. A noite dos tocados, o chamado de Joana e a greve conduzem à última missão. Depois da decisão sobre o livro-caixa, a Gazeta publica as consequências e as cartas chegam ao protagonista. O percurso completo leva cerca de 40 a 60 minutos.

As missões ficam em `data/missoes/`. O roteiro descreve as escolhas narrativas e os mapas previstos para as demais escolas. [Prólogo de Fortaleza](docs/design/prologo.md)

### Como jogar

1. Em um clone do repositório, abra `project.godot` com Godot 4.3 e pressione **F5**. Se já tiver a distribuição para Mac, extraia `build/Einhenhar-Saga-Mac.zip` e abra **Jogar-no-Mac.command** ao lado do PCK. O lançador procura uma instalação de Godot 4.3 em Aplicativos ou Downloads.
2. Em **Criar personagem**, escolha a classe, o cabelo e o traje. Gire a prévia para conferir o encontro da cabeça com a gola na frente, nas costas e durante a passada.
3. Use **Testar do início** para experimentar a greve desde a conversa com Tia Simoa. **Esc → Trocar de personagem** volta à criação para experimentar outra classe.
4. Para guardar o progresso, escolha **Iniciar campanha**. A Atiradora pode começar no **Prólogo de Fortaleza** ou na **Greve do Porto**. Espadachim, Mago, Arqueiro e Acólito começam no cais. Na próxima visita, selecione a mesma classe e clique em **Continuar campanha**.

Outras distribuições do projeto:

- **Navegador:** a cada push na `main`, o GitHub Actions publica a versão web no GitHub Pages (é preciso ligar uma vez em Settings > Pages > Source = "GitHub Actions").
- **Mac com Godot 4.3:** o artefato `demo-mac` da execução do Actions contém o lançador e o pacote de jogo.
- **Desktop:** baixe o artefato `demo-desktop` da execução do Actions (Linux e Windows).

[Ficha e progressão](docs/design/personagem-e-progressao.md) · [Guia do projeto](docs/README.md) · [Integração do elenco com os cenários](docs/demo/integracao-elenco-e-cenarios.md)

### Controles

| Ação | Tecla |
|---|---|
| Andar | WASD, ou segurar o botão direito do mouse |
| Mirar / usar o ataque básico da classe | Mouse / botão esquerdo |
| Esquiva (invulnerável) | Espaço |
| Técnicas da classe, na ordem da barra inferior | Q / E / F |
| Recarregar a garrucha do Atirador (aperte de novo na faixa dourada para recarga perfeita) | R |
| Garrafada (cura) | 1 |
| Falar / interagir | G |
| Sentar ou levantar | X |
| Realçar pistas com a Vista | Segurar V |
| Abrir o diário de missões, escolhas e itens | J |
| Ficha, árvore de habilidades e guarda-roupa | P / K / C |
| Quarta habilidade após o desbloqueio | T |
| Pausa, controles, figurino e troca de personagem | Esc |

Áreas vermelhas ou douradas no chão avisam um golpe: saia delas.

## Estrutura

```
autoload/      Events (barramento), WorldState (mundo do jogador), Session (quem manda), Controls,
               Personagem (ficha: nível, XP, atributos, árvore de habilidades)
scripts/
  actors/      Actor, Player (cinco classes), Enemy, Fuliginoso, AutomatoLume, AlvoTreino, BossCobrador, Npc,
               LayeredSprite (camadas), Fauna
  combat/      Combat, Projectile, Telegraph, Loot, Pickup, Items, Fx
  world/       Level (mapas ASCII isométricos + A*), Missoes (quests em dados), QuestGreve, Contexto
               (condições e marcadores), Pista, Efeitos, Interactable
  ui/          Hud, DialogueBox, Diario, GuardaRoupa, CriacaoPersonagem, FichaPersonagem, EditorAparencia, TextoFicha
  net/         PlayerInput, LocalInput (entrada como intenção, pronta para coop)
data/          porto.txt e mapas/ (escola, centro, Passeio), missoes/ (quests do prólogo), dialogos.json e
               dialogos/, npcs.json, escolas.json, itens.json, cosmeticos.json, progressao.json, origens.json,
               habilidades_comuns.json, classe_<id>.json (as 5 classes)
assets/        visuais/ (atlas anime, retratos), sprites/ (camadas, fauna), shaders/, tiles/, porto_3d/
tools/         arte/ (pipeline Blender), gen_placeholders.py, gen_placeholders_prologo.py, smoke_test.gd,
               validar_dialogos.py, captura_guarda_roupa.gd
docs/          rede.md (proposta de coop e hub), arte-pipeline.md, design/ (personagem e progressão, prólogo)
```

## Online

O modelo é o do Genshin Impact: cada pessoa tem o seu mundo e as suas decisões, pode receber parceiros para jogar junto com drop próprio para cada um, e há um hub comum para negociar. A demo é single player, mas o código já separa mundo, sessão e entrada. Veja a proposta em [docs/rede.md](docs/rede.md).

## Testes

```sh
python3 tools/validar_dialogos.py
```

O fluxo **Build da demo** no GitHub Actions importa o projeto no Godot 4.3, joga as missões e exporta a demo. Os passos do fluxo registram os comandos para reproduzir os testes da Greve e do prólogo.
