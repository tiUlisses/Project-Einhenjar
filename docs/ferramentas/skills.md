# Skills do Claude para gamedev: pesquisa para Einhenhar Saga

Pesquisa de 2026-12-01. Status: **instalado** em 2026-12-01, a pedido do Ulisses (só as recomendadas). O que foi instalado e como usar está logo abaixo; a avaliação original segue depois.
Método: busca web, clone raso de cada repositório e leitura dos SKILL.md e scripts (procurei chamadas de rede, `curl | bash`, `exec`, hooks e telemetria). Popularidade vem de GitHub, skills.sh e agregadores.

## O que está instalado (2026-12-01)

Tudo fica dentro do repositório, então vale para qualquer pessoa ou IA que abrir o projeto.

**Skills do Claude Code** em `.claude/skills/` (créditos e licenças em `.claude/skills/TERCEIROS.md`):

| Grupo | Skills | Use para |
| --- | --- | --- |
| Próprias do projeto | `einhenjar-mundo`, `einhenjar-questline`, `einhenjar-sprites-8dir` | Canon e regras do mundo; ficha padrão de questline histórica; render de sprites 8 direções no formato do jogo |
| Godot 4 (gd-agentic-skills, LGPL) | `godot-genre-action-rpg`, `godot-quest-system`, `godot-dialogue-system`, `godot-2d-animation`, `godot-shaders-basics`, `godot-tilemap-mastery`, `godot-rpg-stats`, `godot-platform-web`, `godot-performance-optimization`, `godot-save-load-systems`, `godot-multiplayer-networking` | Combate, quests, diálogos, animação, shaders, mapa, atributos, export web, performance, save, rede |
| Godot 4 (wshobson, MIT) | `godot-gdscript-patterns` | Padrões de GDScript |
| Narrativa (jwynia, MIT) | `worldbuilding`, `systemic-worldbuilding`, `belief-systems`, `economic-systems`, `governance-systems`, `settlement-design`, `oblique-worldbuilding`, `character-naming`, `character-arc`, `dialogue`, `shared-world`, `sensitivity-check`, `key-moments` | Lore, religião, Casas, economia, cidades, NPCs, falas, canon, temas sensíveis |
| Anthropic (Apache-2.0) | `skill-creator` | Criar e melhorar skills do projeto |

As skills do Codex continuam em `.agents/skills/` (`einhenjar-gameplay`, `einhenjar-playtest`). As skills próprias novas citam essas duas.

**Ferramentas de sprite** em `tools/sprites/`: `render_8dir.py` (Blender 4.2+ sem interface, câmera ortográfica a 30 graus, 8 direções, amostra as animações), `montar_folha.py` (monta a folha 8x8 de 64x96 com pés em 32,86, paleta reduzida e contorno opcionais) e `exemplo_config.json`. Testado com um modelo de teste no Blender 5.3; ainda não com um modelo da Quaternius. Instruções na skill `einhenjar-sprites-8dir`.

**MCP do Godot para o Claude Code:** `.mcp.json` na raiz registra o servidor `godot`, o mesmo launcher `tools/godot-mcp.mjs` do Codex. O servidor foi instalado em `.devtools/godot-mcp/` (revisão 1209744, a mesma de `desenvolvimento.md`; a pasta é ignorada pelo git). Ao abrir o Claude Code nesta pasta, aprove o servidor `godot` quando ele perguntar. Precisa de Node.js 18+ no Mac e do Godot.app em Applications ou Downloads (ou `GODOT_PATH`).

**Não instalado, de propósito:** sprite-forge, SpriteCook, creating-sprites (geração por IA), Claude-Code-Game-Studios (hooks invasivos), blender-mcp (GPL, executa código, telemetria). Motivos na avaliação abaixo.

## Recomendação curta

| Prioridade | Skill / ferramenta | Para quê | Por quê |
|---|---|---|---|
| 1 | **gd-agentic-skills** (só algumas skills) | Godot 4: action RPG, quests, diálogo, animação 2D, shaders, web export, performance | ~1K estrelas, ativo, conteúdo prático em GDScript. Copiar só as skills que usamos. |
| 2 | **jwynia/agent-skills, pasta fiction/worldbuilding + structure** | Lore, sistemas de crença, economia, governos, nomes, consistência de mundo compartilhado | MIT, 180 estrelas, só texto e scripts Deno locais. Encaixa bem com Casas, religião sincrética e questlines. |
| 3 | **blender-sprite-render** (script, não skill) + skill própria nossa | Renderizar modelos CC0 (Quaternius) em sprites | MIT, simples, headless. Faz 4 direções; adaptar para 8 é uma mudança pequena. Melhor embrulhar numa skill nossa "render-sprites-8dir". |
| 4 | **skill-creator** (oficial da Anthropic, já disponível) | Criar nossas skills: bíblia do mundo, padrão de questline, pipeline de sprites | Oficial e seguro. É a forma de transformar os MDs do projeto em skills reutilizáveis. |
| 5 (opcional) | **Coding-Solo/godot-mcp** | Claude abrir/rodar o projeto Godot, ler erros, criar cenas | MIT, código limpo, sem rede. Útil quando o protótipo estiver rodando no Mac. |

Evitar por enquanto: Claude-Code-Game-Studios (pesado demais), sprite-forge e SpriteCook (dependem de geração por IA paga, e nossa decisão é sprites pré-renderizados de 3D CC0).

## Detalhe por candidata

### Godot 4

**thedivergentai/gd-agentic-skills** (https://github.com/thedivergentai/gd-agentic-skills)
- O que faz: ~180 skills Godot (e Bevy). Relevantes: `godot-genre-action-rpg` (hitbox/hurtbox, stagger, loot, cooldowns), `godot-quest-system`, `godot-dialogue-system`, `godot-2d-animation`, `godot-shaders-basics`, `godot-tilemap-mastery`, `godot-rpg-stats`, `godot-platform-web`, `godot-performance-optimization`, `godot-multiplayer-networking`, `godot-save-load-systems`.
- Popularidade: ~1K estrelas, 603 instalações no skills.sh, último commit out/2026.
- Licença: **LGPL-3.0** (skills são texto de referência; não copie código delas para o jogo sem respeitar a LGPL, ou reescreva).
- Riscos: baixos. Scripts Python usam `subprocess` só para chamar Godot, grim/xdotool (captura de tela). Um script de estatísticas acessa a API do GitHub. Nenhum hook. Instalar o pacote inteiro polui o contexto: escolher 8 a 10 skills.

**wshobson/agents, plugin game-development** (https://github.com/wshobson/agents)
- `godot-gdscript-patterns`: padrões de GDScript (sinais, state machine, resources). MIT, repositório muito popular e ativo (nov/2026). Só texto. Bom complemento, baixo risco.

**zate/cc-godot** (https://github.com/Zate/cc-godot)
- Plugin com 4 skills (dev, debugging, optimization, UI) e hook de SessionStart que só valida `.mcp.json`. MIT, 19 estrelas, parado desde nov/2025. Superado pelo gd-agentic-skills.

**Randroids-Dojo/Godot-Claude-Skills** (https://github.com/Randroids-Dojo/Godot-Claude-Skills)
- Testes com GdUnit4, export web e deploy. 45 estrelas, MIT, **marcado como DEPRECATED** (migrou para o marketplace do autor). Útil só como referência de CI/testes.

**jwynia `godot-best-practices`**: existe no mesmo repo do item de narrativa; leitura de apoio.

**Coding-Solo/godot-mcp** (https://github.com/Coding-Solo/godot-mcp)
- Servidor MCP (não skill): `launch_editor`, `run_project`, `get_debug_output`, `create_scene`, `add_node`, `load_sprite`, `save_scene`. MIT, abr/2026. Sem chamadas de rede. Risco: executa o Godot localmente, que é o esperado.

### Sprites, Blender e visual

**blender-sprite-render** (https://github.com/coreway-labs/blender-sprite-render)
- Script Python headless: importa GLB/FBX/OBJ, câmera ortográfica configurável, PNG com alpha, crop automático, JSON de metadados. MIT. Pouco popular (2 estrelas, o link redireciona para dbarton-uk). Só 4 direções: precisa adaptar para 8 e para frames de animação. Sem rede. Bom ponto de partida para nosso pipeline.
- Alternativas de referência sem skill: tutorial da Kenney para renderizar isométrico no Godot (https://www.kenney.nl/knowledge-base/learning/rendering-isometric-sprites-using-godot) e a ferramenta "Render 4 or 8 direction sprites from Blender" (https://foozlecc.itch.io/render-4-or-8-direction-sprites-from-blender).

**ahujasid/blender-mcp** (https://github.com/ahujasid/blender-mcp)
- MCP para o Claude controlar o Blender. Muito popular. **GPL-3.0**.
- Riscos: tem a ferramenta `execute_code`, que roda qualquer Python dentro do Blender; integra Sketchfab, Poly Haven e fal.ai via rede; tem telemetria para Supabase (só com consentimento, mas existe). Útil para experimentar poses e iluminação, não para o pipeline em lote. Usar só com cuidado e com telemetria desligada.

**tdimino sprite-forge** (https://skills.sh/tdimino/claude-code-minoan/sprite-forge)
- Gera sprites, turnaround em 8 direções e sprite sheets via Retro Diffusion e fal (pagos). Tem utilitários úteis e locais (alinhamento por linha do pé, escala Scale2x/4x preservando paleta, atlas com fps/loop/anchor).
- Riscos: o instalador sugerido é `curl https://genmedia.sh/install | bash`; auditoria do skills.sh marcou **Fail** no Agent Trust Hub e **Warn** no Socket. Envia imagens para APIs externas. Não recomendo instalar; os scripts de pós-processamento podem servir de inspiração.

**SpriteCook** (https://github.com/spritecook/skills) e **riccardogrin creating-sprites** (https://www.skills.sh/riccardogrin/skills/creating-sprites)
- Geração de sprites por IA (SpriteCook via MCP com créditos; riccardogrin via OpenAI). MIT, código limpo, auditorias OK no riccardogrin. Fora da decisão de arte atual (3D CC0 pré-renderizado), e arte gerada por IA traz dúvida de originalidade e direitos. Manter só como plano B para ícones e UI.

**Anthropic oficiais** (https://github.com/anthropics/skills): `skill-creator` (criar nossas skills), `canvas-design` e `algorithmic-art` (mockups e materiais de apresentação, não sprites de jogo).

### Narrativa, lore e worldbuilding

**jwynia/agent-skills, creative/fiction** (https://github.com/jwynia/agent-skills)
- Worldbuilding: `worldbuilding`, `systemic-worldbuilding`, `belief-systems` (catolicismo nordestino + deuses antigos), `economic-systems`, `governance-systems` (coronéis e Casas), `settlement-design`, `oblique-worldbuilding` (lore contada pelo ambiente), `conlang`, `world-fates`.
- Estrutura e personagem: `story-coach`, `outline-collaborator`, `scene-sequencing`, `key-moments`, `character-arc`, `character-naming`, `dialogue`, `interactive-fiction`, `game-facilitator`, `shared-world` (índice e checagem de conflitos de canon), `sensitivity-check` (útil para eventos históricos reais), `cliche-transcendence`.
- Popularidade: 180 estrelas, último commit fev/2026. Licença MIT no frontmatter de cada skill (o repo não tem arquivo LICENSE na raiz).
- Riscos: baixos. Scripts Deno locais; a única rede é o import de `deno.land/std`.

**Donchitos/Claude-Code-Game-Studios** (https://github.com/Donchitos/Claude-Code-Game-Studios)
- "Estúdio" completo: 49 agentes e 78 skills (art-bible, team-narrative, quick-design, vertical-slice, balance-check etc.). MIT, ativo (nov/2026).
- Riscos: não malicioso, mas invasivo. Instala hooks em SessionStart, em todo Bash e em todo Write/Edit, amplia permissões de Bash, e um hook consulta a API do GitHub por atualizações. Impõe um processo próprio (GDDs, gates, sprints). Não recomendo instalar inteiro; vale ler `art-bible` e `team-narrative` como modelo para escrever nossas próprias skills.

## Próximo passo sugerido

Criar 3 skills próprias com o skill-creator, alimentadas pelos MDs do projeto: (1) bíblia do mundo de Einhenhar (Casas, religião, regiões, regras de originalidade), (2) padrão de questline inspirada em evento histórico, (3) pipeline de sprites 8 direções a partir do blender-sprite-render adaptado. Depois, copiar as ~10 skills Godot escolhidas do gd-agentic-skills e as de worldbuilding do jwynia para `.claude/skills/` do repositório.

## Fontes
- https://github.com/thedivergentai/gd-agentic-skills
- https://claudemarketplaces.com/skills/thedivergentai/gd-agentic-skills/godot-project-foundations
- https://github.com/wshobson/agents
- https://github.com/Zate/cc-godot
- https://github.com/Randroids-Dojo/Godot-Claude-Skills
- https://github.com/Coding-Solo/godot-mcp
- https://github.com/coreway-labs/blender-sprite-render
- https://github.com/ahujasid/blender-mcp
- https://skills.sh/tdimino/claude-code-minoan/sprite-forge
- https://github.com/spritecook/skills
- https://www.skills.sh/riccardogrin/skills/creating-sprites
- https://github.com/anthropics/skills
- https://github.com/jwynia/agent-skills
- https://github.com/Donchitos/Claude-Code-Game-Studios
- https://github.com/travisvn/awesome-claude-skills
