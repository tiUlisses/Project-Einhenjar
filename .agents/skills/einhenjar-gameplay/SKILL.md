---
name: einhenjar-gameplay
description: Implementar ou ajustar combate, atores, quests, diálogos e mapa da demo isométrica A Greve do Porto em Godot 4.3. Usar ao alterar mecânicas ou conteúdo jogável do Project Einhenjar.
---

# Desenvolver gameplay

1. Localizar o comportamento na cena inicial. Seguir a construção em `scripts/main.gd` até o ator, sistema ou sinal em `autoload/events.gd` que já controla a ação.
2. Para uma habilidade, conferir o mapeamento em `autoload/controls.gd`, a intenção em `scripts/net/` e o consumo em `scripts/actors/player.gd`. Reutilizar as regras de time e dano em `scripts/combat/`. Conferir a dica de controles ao mudar um comando.
3. Para uma quest, rastrear a transição em `scripts/world/quest_greve.gd`, o diálogo em `data/dialogos.json` e os marcadores de `data/porto.txt` usados por `scripts/world/level.gd`. Manter identificadores persistidos e respeitar a autoridade de `Session` ao alterar `WorldState`.
4. Para trocar sprites, conferir dimensões, direção, quadro e ponto de apoio em `docs/arte-pipeline.md`. Validar movimento e ataque olhando para os dois lados do mapa.
5. Importar o projeto, reproduzir a mudança pelo controle do jogador e verificar o trecho correspondente no smoke test. Registrar o que foi observado, inclusive efeitos sobre a etapa seguinte.
