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
| Pausa e controles | Esc |

Áreas vermelhas ou douradas no chão avisam um golpe: saia delas.

## Estrutura

```
autoload/      Events (barramento), WorldState (mundo do jogador), Session (quem manda), Controls
scripts/
  actors/      Actor, Player (Atirador), Enemy, BossCobrador, Npc
  combat/      Combat, Projectile, Telegraph, Loot, Pickup, Items, Fx
  world/       Level (mapa ASCII isométrico + A*), QuestGreve, Interactable
  ui/          Hud, DialogueBox
  net/         PlayerInput, LocalInput (entrada como intenção, pronta para coop)
data/          porto.txt (mapa), dialogos.json
assets/        sprites e tiles placeholder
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
