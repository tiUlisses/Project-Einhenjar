# Einhenhar Saga

RPG de ação isométrico com sprites 2D, combate action e muita lore, num **Ceará paralelo de 1850**: industrial, noir, com deuses antigos mortos que viraram combustível.

## Demo: Terra da Luz, A Greve do Porto

Primeiro protótipo jogável. Porto de Fortaleza à noite: os jangadeiros, liderados por **Tia Simoa** e **Francisco, o Dragão do Mar**, se recusam a levar pessoas escravizadas até o brigue da Casa Studart. Você cria um **Atirador** (nome, origem, aparência e atributos) e:

1. Fala com Tia Simoa no cais.
2. Defende o bloqueio contra três levas de capangas.
3. Entra no Armazém Studart atrás do livro-caixa que prova quem financia o tráfico.
4. Enfrenta **O Cobrador**, o Faminto da Avareza.
5. Decide para onde vai o livro-caixa. A escolha fica salva no seu mundo.

![Árvore de habilidades](docs/capturas/22_arvore_habilidades.png)

A demo leva do nível 1 ao 5. Cada nível dá pontos de atributo (estilo Ragnarok) e 1 ponto de habilidade, e quase todo nível abre uma habilidade nova na árvore. Regras em [docs/design/personagem-e-progressao.md](docs/design/personagem-e-progressao.md).

Duração: uns 15 minutos. Arte provisória (placeholders no formato final).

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
  actors/      Actor, Player (Atirador), Enemy, BossCobrador, Npc, LayeredSprite (camadas), Fauna
  combat/      Combat, Projectile, Telegraph, Loot, Pickup, Items, Fx
  world/       Level (mapa ASCII isométrico + A*), QuestGreve, Interactable
  ui/          Hud, DialogueBox, GuardaRoupa, CriacaoPersonagem, FichaPersonagem, EditorAparencia, TextoFicha
  net/         PlayerInput, LocalInput (entrada como intenção, pronta para coop)
data/          porto.txt (mapa), dialogos.json, cosmeticos.json, progressao.json, origens.json,
               habilidades_comuns.json, classe_<id>.json (as 5 classes)
assets/        sprites em camadas (camadas/), fauna/, shaders/ (tingimento); tiles ainda placeholder
tools/         arte/ (pipeline Blender), gen_placeholders.py, smoke_test.gd, captura_guarda_roupa.gd
docs/          rede.md (proposta de coop e hub), arte-pipeline.md, design/ (personagem e progressão)
```

## Online

O modelo é o do Genshin Impact: cada pessoa tem o seu mundo e as suas decisões, pode receber parceiros para jogar junto com drop próprio para cada um, e há um hub comum para negociar. A demo é single player, mas o código já separa mundo, sessão e entrada. Veja a proposta em [docs/rede.md](docs/rede.md).

## Testes

```
xvfb-run godot --path . --rendering-driver opengl3 -s tools/smoke_test.gd -- /tmp/capturas
```

Roda a questline inteira automaticamente (passando pela criação de personagem), gasta os pontos de cada nível, abre a ficha e a árvore, sobe até o nível 10 para testar a linha e a variante do Espaço, e salva capturas de cada etapa. Falha se os dados das classes tiverem erro.
