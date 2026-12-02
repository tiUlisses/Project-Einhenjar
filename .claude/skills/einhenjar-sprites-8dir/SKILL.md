---
name: einhenjar-sprites-8dir
description: Pipeline de sprites de Einhenhar Saga, de modelo 3D CC0 (Quaternius, Kenney, KayKit) a folha 8x8 pré-renderizada em 8 direções no formato do jogo, com Blender sem interface. Usar ao criar, trocar ou revisar sprites de personagens, inimigos e NPCs, ou ao mexer no visual dos sprites.
---

# Sprites em 8 direções

Formato e decisões: `docs/arte-pipeline.md` e a seção Arte de `docs/decisoes.md`. Licenças e fontes de modelos: `docs/arte/arte-open-source.md`.

## Formato do jogo (não mudar sem decisão do Ulisses)

- Folha PNG 8 linhas x 8 colunas, quadro **64x96**, fundo transparente, **pés em (32, 86)**, sem sombra (a engine desenha).
- Linhas = direções na tela: 0 Leste, 1 Sudeste, 2 Sul, 3 Sudoeste, 4 Oeste, 5 Noroeste, 6 Norte, 7 Nordeste.
- Colunas: 0 parado, 1 a 4 andar, 5 e 6 ataque, 7 dano.
- Trocar arte = substituir o PNG com o mesmo nome em `assets/`. Nenhum código muda.

## Ferramentas

- `tools/sprites/render_8dir.py`: roda no Blender 4.2+ sem interface. Câmera ortográfica a 30 graus (combina com tiles 64x32), gira o modelo em passos de 45 graus, amostra as animações e salva `d<linha>_q<coluna>.png` já enquadrado.
- `tools/sprites/montar_folha.py`: reduz para 64x96, opcionalmente reduz a paleta (`--cores`) e desenha contorno (`--contorno`), confere os pés e monta a folha.
- `tools/sprites/exemplo_config.json`: mapeia animações do jogo para as actions do modelo e ajusta câmera, luz e altura.

## Passo a passo

1. **Modelo.** Pegue um modelo CC0 (Quaternius, Kenney, KayKit). Confira a licença e registre a fonte no arquivo de créditos. CC-BY só com crédito; nada NC/ND/SA.
2. **Ver as animações:**
   ```sh
   "$GODOT_BLENDER" --background --python tools/sprites/render_8dir.py -- --modelo modelo.glb --saida /tmp/x --listar-animacoes
   ```
   (`$GODOT_BLENDER` = caminho do Blender; no Mac, `/Applications/Blender.app/Contents/MacOS/Blender`.)
3. **Config.** Copie `exemplo_config.json` para `tools/sprites/configs/<personagem>.json` e preencha `animacoes`. Ajuste `altura_metros` (quanto do quadro o personagem ocupa) e `frente_graus` se o modelo não olhar para a câmera na linha 2 (Sul).
4. **Renderizar:**
   ```sh
   "$GODOT_BLENDER" --background --python tools/sprites/render_8dir.py -- \
     --modelo modelo.glb --config tools/sprites/configs/<personagem>.json --saida build/sprites/<personagem>
   ```
5. **Montar a folha:**
   ```sh
   python3 tools/sprites/montar_folha.py build/sprites/<personagem> assets/<caminho>/<personagem>.png --cores 24 --contorno
   ```
6. **Conferir no jogo.** Rode a demo, ande nas 8 direções, ataque olhando para os dois lados do mapa e confira se os pés ficam no chão. Rode o smoke test (skill `einhenjar-playtest`).

## Direção visual

- Estilo: sprites 2D com leitura clara em tamanho pequeno, inspirado no estilo de RO, mas arte própria. Tom noir de sol: luz dura do alto, sombras firmes, paleta quente e poeirenta com o azul-esverdeado do Lume como acento.
- Mantenha luz, elevação, altura e paleta iguais em todos os personagens. Mude só por motivo registrado.
- Roupas e acessórios de 1850 nordestino (chapéu de couro, gibão, fraque, saia rodada). Cosméticos são camadas ou variações de modelo, nunca vantagem de poder.

## Problemas comuns

- **Personagem de costas na linha Sul:** ajuste `frente_graus` (geralmente 180).
- **Animação não encontrada:** o nome em `animacoes` não bate com `--listar-animacoes`; a coluna usa a pose atual e o script avisa.
- **Pés fora de (32, 86):** a origem do modelo não está nos pés. Corrija a origem no Blender ou mova o modelo antes de exportar. `montar_folha.py` avisa quadros desalinhados (a base de um modelo largo pode ficar alguns pixels abaixo de 86, o que é normal).
- **Render lento ou sem GPU:** use `--motor CYCLES` (CPU) ou `--motor BLENDER_WORKBENCH` para testes rápidos.
