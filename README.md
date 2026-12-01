# Einhenhar Saga

RPG de ação isométrico com sprites 2D, combate action e muita lore, num **Ceará paralelo de 1850**: industrial, noir, com deuses antigos mortos que viraram combustível.

## Demo: Terra da Luz, A Greve do Porto

Primeiro protótipo jogável. Porto de Fortaleza à noite: os jangadeiros, liderados por **Tia Simoa** e **Francisco, o Dragão do Mar**, se recusam a levar pessoas escravizadas até o brigue da Casa Studart. Você joga com um **Atirador** e:

1. Fala com Tia Simoa no cais.
2. Defende o bloqueio contra três levas de capangas.
3. Entra no Armazém Studart atrás do livro-caixa que prova quem financia o tráfico.
4. Enfrenta **O Cobrador**, o Faminto da Avareza.
5. Decide para onde vai o livro-caixa. A escolha fica salva no seu mundo.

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
| Esquiva (invulnerável) | Espaço |
| Tiro de Rolamento / Leque de Chumbo / Cartucho de Lume | Q / E / F |
| Recarregar (aperte de novo na faixa dourada para recarga perfeita) | R |
| Garrafada (cura) | 1 |
| Falar / interagir | G |
| Guarda-roupa (cosméticos, tintas, tom de pele, mascote) | C |
| Pausa e controles | Esc |

Áreas vermelhas ou douradas no chão avisam um golpe: saia delas.

### Visual e cosméticos

Os bonecos são modelos 3D CC0 (KayKit) renderizados no Blender em 8 direções e montados em camadas, como no Ragnarok: traje, cabelo, chapéu, rosto, pescoço, capa e arma. Cada camada pode ser trocada e tingida no guarda-roupa, junto com o tom de pele e um mascote (vira-lata caramelo, carcará ou bode Ioiô). O catálogo em `data/cosmeticos.json` já marca o que seria inicial, loja, conquista ou evento. Detalhes em [docs/arte-pipeline.md](docs/arte-pipeline.md).

![Guarda-roupa](docs/capturas/11_guarda_roupa_barao.png)

## Estrutura

```
autoload/      Events (barramento), WorldState (mundo do jogador), Session (quem manda), Controls
scripts/
  actors/      Actor, Player (Atirador), Enemy, BossCobrador, Npc, LayeredSprite (camadas), Fauna
  combat/      Combat, Projectile, Telegraph, Loot, Pickup, Items, Fx
  world/       Level (mapa ASCII isométrico + A*), QuestGreve, Interactable
  ui/          Hud, DialogueBox, GuardaRoupa
  net/         PlayerInput, LocalInput (entrada como intenção, pronta para coop)
data/          porto.txt (mapa), dialogos.json, cosmeticos.json
assets/        sprites em camadas (camadas/), fauna/, shaders/ (tingimento); tiles ainda placeholder
tools/         arte/ (pipeline Blender), gen_placeholders.py, smoke_test.gd, captura_guarda_roupa.gd
docs/          rede.md (proposta de coop e hub), arte-pipeline.md
```

## Online

O modelo é o do Genshin Impact: cada pessoa tem o seu mundo e as suas decisões, pode receber parceiros para jogar junto com drop próprio para cada um, e há um hub comum para negociar. A demo é single player, mas o código já separa mundo, sessão e entrada. Veja a proposta em [docs/rede.md](docs/rede.md).

## Testes

```
xvfb-run godot --path . --rendering-driver opengl3 -s tools/smoke_test.gd -- /tmp/capturas
```

Roda a questline inteira automaticamente e salva capturas de cada etapa.
