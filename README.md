# Einhenhar Saga

RPG de ação isométrico com sprites 2D, combate action e muita lore, num **Ceará paralelo de 1850**: industrial, noir, com deuses antigos mortos que viraram combustível.

## Demo: Terra da Luz, A Greve do Porto

Primeiro protótipo jogável. Porto de Fortaleza à noite: os jangadeiros, liderados por **Tia Simoa** e **Francisco, o Dragão do Mar**, se recusam a levar pessoas escravizadas até o brigue da Casa Studart. Você escolhe entre **Espadachim, Mago, Arqueiro, Acólito e Atirador** e participa da greve.

1. Fala com Tia Simoa no cais.
2. Defende o bloqueio contra três levas de capangas, atiradores de aluguel, Fuliginosos e um Autômato de Lume.
3. Entra no Armazém Studart atrás do livro-caixa que prova quem financia o tráfico.
4. Enfrenta **O Cobrador**, o Faminto da Avareza.
5. Decide para onde vai o livro-caixa. A escolha fica salva no seu mundo.

Na campanha, nome, origem, atributos, experiência e árvore de habilidades compõem a ficha de cada classe. A missão dura cerca de 15 minutos. As cinco classes, os moradores e os adversários do porto usam sprites de anime compacto. A [galeria do elenco](docs/arte/anime-compacto/Galeria.html) permite comparar as animações. O [bestiário](docs/arte/bestiario.html) reúne as criaturas da demo e as previstas para as regiões seguintes.

### Como jogar

1. Em um clone do repositório, abra `project.godot` com Godot 4.3 e pressione **F5**. Se já tiver a distribuição para Mac, extraia `build/Einhenhar-Saga-Mac.zip` e abra **Jogar-no-Mac.command** ao lado do PCK. O lançador procura uma instalação de Godot 4.3 em Aplicativos ou Downloads.
2. Em **Criar personagem**, escolha a classe, o cabelo e o traje. Gire a prévia para conferir o encontro da cabeça com a gola na frente, nas costas e durante a passada.
3. Use **Testar do início** para experimentar a greve desde a conversa com Tia Simoa. **Esc → Trocar de personagem** volta à criação para experimentar outra classe.
4. Para guardar o progresso, escolha **Entrar no cais**. Na próxima visita, escolha a mesma classe e **Continuar no cais**. Cada classe tem sua própria campanha.

Outras distribuições do projeto:

- **Navegador:** a cada push na `main`, o GitHub Actions publica a versão web no GitHub Pages (é preciso ligar uma vez em Settings > Pages > Source = "GitHub Actions").
- **Mac com Godot 4.3:** o artefato `demo-mac` da execução do Actions contém o lançador e o pacote de jogo.
- **Desktop:** baixe o artefato `demo-desktop` da execução do Actions (Linux e Windows).

[Ficha e progressão](docs/design/personagem-e-progressao.md) · [Guia do projeto](docs/README.md)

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
| Ficha, árvore de habilidades e guarda-roupa | P / K / C |
| Quarta habilidade após o desbloqueio | T |
| Pausa, controles, figurino e troca de personagem | Esc |

Áreas vermelhas ou douradas no chão avisam um golpe: saia delas.

## Estrutura

```
autoload/      Events (barramento), WorldState (mundo do jogador), Session (quem manda), Controls
scripts/
  actors/      Actor, Player (cinco classes), Enemy, BossCobrador, Npc
  combat/      Combat, Projectile, Telegraph, Loot, Pickup, Items, Fx
  world/       Level (mapa ASCII isométrico + A*), QuestGreve, Interactable
  ui/          Hud, DialogueBox
  net/         PlayerInput, LocalInput (entrada como intenção, pronta para coop)
data/          porto.txt (mapa), dialogos.json
assets/        sprites, retratos, tiles e cenário do porto
tools/         gen_placeholders.py, smoke_test.gd (joga a demo sozinho e tira capturas)
docs/          rede.md (proposta de coop e hub), arte-pipeline.md
```

## Online

O modelo é o do Genshin Impact: cada pessoa tem o seu mundo e as suas decisões, pode receber parceiros para jogar junto com drop próprio para cada um, e há um hub comum para negociar. A demo é single player, mas o código já separa mundo, sessão e entrada. Veja a proposta em [docs/rede.md](docs/rede.md).

## Testes

```
xvfb-run godot --path . --rendering-driver opengl3 -s tools/smoke_test.gd -- /tmp/capturas
```

Roda a questline inteira automaticamente e salva capturas de cada etapa.
