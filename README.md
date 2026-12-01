# Einhenhar Saga

RPG de ação isométrico com sprites 2D, combate action e muita lore, num **Ceará paralelo de 1850**: industrial, noir, com deuses antigos mortos que viraram combustível.

## Demo: o prólogo em Fortaleza

Protótipo jogável. Você cria um **Atirador** (nome, tratamento, origem, aparência e atributos), aluno da Escola de Tiro da Guarda Nacional na última semana de aula, e joga o prólogo inteiro, do nível 1 ao 5:

1. **A última semana de aula:** tutorial com o Sargento Hipólito (alvos, recarga perfeita, esquiva e habilidade), recados pela cidade e uma luta com Fuliginosos no beco.
2. **A Prova de Ofício:** um Autômato de Lume do Gabinete no Passeio Público (tutorial de chefe). Chove sobre quatro alunos, e só a Vista mostra o fraque sem rosto.
3. **A noite dos tocados:** um colega vai preso, outra assina com a Casa Studart, outro foge. Você foge pelos becos e escolhe onde dorme.
4. **O chamado:** Joana Quitéria manda chamar. A Presença do Cobrador na rua do Comércio.
5. **Terra da Luz, A Greve do Porto:** os jangadeiros de **Tia Simoa** e **Francisco, o Dragão do Mar** param o porto. Bloqueio, armazém, o livro-caixa e **O Cobrador**, o Faminto da Avareza.
6. **A saída:** a Gazeta conta o que a sua escolha causou, as cartas das forças chegam e a cidade abre.

As missões ficam em arquivos de dados (`data/missoes/`), no formato da arquitetura de quests. O roteiro, os padrões provisórios e o formato estão em [docs/design/prologo.md](docs/design/prologo.md). Os diálogos do prólogo são rascunho (proposta).

![Árvore de habilidades](docs/capturas/22_arvore_habilidades.png)

Cada nível dá pontos de atributo (estilo Ragnarok) e 1 ponto de habilidade, e quase todo nível abre uma habilidade nova na árvore. Regras em [docs/design/personagem-e-progressao.md](docs/design/personagem-e-progressao.md).

Duração: de 40 a 60 minutos (a greve sozinha, uns 15). Arte provisória (placeholders no formato final). Na tela de título, **Enter** começa do zero, **L** continua o jogo salvo e **G** pula direto para a greve.

### Como jogar

- **Navegador:** a cada push na `main`, o GitHub Actions publica a versão web no GitHub Pages (é preciso ligar uma vez em Settings > Pages > Source = "GitHub Actions").
- **Desktop:** baixe o artefato `demo-desktop` da execução do Actions (Linux e Windows).
- **Na engine:** abra a pasta no **Godot 4.3** e aperte F5.

### Controles

| Ação | Tecla |
|---|---|
| Andar | WASD, ou segurar o botão direito do mouse |
| Mirar / atirar | Mouse / botão esquerdo |
| Esquiva (invulnerável) ou a variante de posicionamento da linha | Espaço |
| Habilidades da barra (abrem com o nível; T no nível 10) | Q / E / F / T |
| Recarregar (aperte de novo na faixa dourada para recarga perfeita) | R |
| Garrafada (cura) | 1 |
| Falar / interagir | G |
| A Vista (segurar: realça pistas, sem dano) | V |
| Diário de missões, escolhas, Gazeta e itens de história | J |
| Guarda-roupa (cosméticos, tintas, tom de pele, mascote) | C |
| Ficha e atributos / árvore de habilidades | P / K |
| Subir 1 nível (só para testar) | F9 |
| Pausa e controles | Esc |

Áreas vermelhas ou douradas no chão avisam um golpe: saia delas.

### Visual e cosméticos

Os bonecos são modelos 3D CC0 (KayKit) renderizados no Blender em 8 direções e montados em camadas, como no Ragnarok: traje, cabelo, chapéu, rosto, pescoço, capa e arma. Cada camada pode ser trocada e tingida no guarda-roupa, junto com o tom de pele e um mascote (vira-lata caramelo, carcará ou bode Ioiô). O catálogo em `data/cosmeticos.json` já marca o que seria inicial, loja, conquista ou evento. Detalhes em [docs/arte-pipeline.md](docs/arte-pipeline.md).

![Guarda-roupa](docs/capturas/11_guarda_roupa_barao.png)

## Estrutura

```
autoload/      Events (barramento), WorldState (mundo do jogador), Session (quem manda), Controls,
               Personagem (ficha: nível, XP, atributos, árvore de habilidades)
scripts/
  actors/      Actor, Player (Atirador), Enemy, Fuliginoso, AutomatoLume, AlvoTreino, BossCobrador, Npc,
               LayeredSprite (camadas), Fauna
  combat/      Combat, Projectile, Telegraph, Loot, Pickup, Items, Fx
  world/       Level (mapas ASCII isométricos + A*), Missoes (quests em dados), QuestGreve, Contexto
               (condições e marcadores), Pista, Efeitos, Interactable
  ui/          Hud, DialogueBox, Diario, GuardaRoupa, CriacaoPersonagem, FichaPersonagem, EditorAparencia, TextoFicha
  net/         PlayerInput, LocalInput (entrada como intenção, pronta para coop)
data/          porto.txt e mapas/ (escola, centro, Passeio), missoes/ (quests do prólogo), dialogos.json e
               dialogos/, npcs.json, escolas.json, itens.json, cosmeticos.json, progressao.json, origens.json,
               habilidades_comuns.json, classe_<id>.json (as 5 classes)
assets/        sprites em camadas (camadas/), fauna/, shaders/ (tingimento); tiles ainda placeholder
tools/         arte/ (pipeline Blender), gen_placeholders.py, gen_placeholders_prologo.py, smoke_test.gd,
               validar_dialogos.py, captura_guarda_roupa.gd
docs/          rede.md (proposta de coop e hub), arte-pipeline.md, design/ (personagem e progressão, prólogo)
```

## Online

O modelo é o do Genshin Impact: cada pessoa tem o seu mundo e as suas decisões, pode receber parceiros para jogar junto com drop próprio para cada um, e há um hub comum para negociar. A demo é single player, mas o código já separa mundo, sessão e entrada. Veja a proposta em [docs/rede.md](docs/rede.md).

## Testes

```
python3 tools/validar_dialogos.py
xvfb-run godot --path . --rendering-driver opengl3 -s tools/smoke_test.gd -- /tmp/capturas
```

O validador confere os diálogos contra o guia de voz e o formato do motor. O teste de fumaça joga o prólogo inteiro sozinho (criação de personagem, as cinco missões e a greve), gasta os pontos de cada nível, confere itens e escolhas do fim, abre a ficha e a árvore, sobe até o nível 10 para testar a linha e a variante do Espaço, e salva capturas de cada mapa, luta e diálogo importante. Falha se travar numa etapa ou se os dados das classes tiverem erro.
