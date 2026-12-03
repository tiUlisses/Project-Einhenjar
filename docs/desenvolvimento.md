# Desenvolvimento da demo

## Abrir e jogar

Use a pasta `Project-Einhenjar` que contém `project.godot` como projeto no Codex e no Godot. Em outra máquina, clone com `git clone https://github.com/tiUlisses/Project-Einhenjar.git`. Para trabalhar em uma alteração já publicada em branch, use `git switch <nome-da-branch>` antes de abrir o editor.

Instale o editor Godot **4.3 estável**. Importe `project.godot` no gerenciador de projetos e pressione F5. Para usar o terminal no macOS, aponte `GODOT_PATH` para o executável dentro do aplicativo. Se ele estiver em Downloads, use:

```sh
export GODOT_PATH="$HOME/Downloads/Godot.app/Contents/MacOS/Godot"
"$GODOT_PATH" --version
"$GODOT_PATH" --headless --path . --import
```

No Linux, use o caminho retornado por `command -v godot`. No Windows, use o executável Godot 4.3 e abra a mesma cena pelo editor.

## Godot MCP no Codex

O servidor comunitário [Coding-Solo/godot-mcp](https://github.com/Coding-Solo/godot-mcp/tree/1209744fad78f3998f98c7394fd0f6ef50da5281) comunica-se por stdio. O servidor e suas dependências ficam fora do jogo exportado. Para instalar em um clone novo, use Git, Node.js 18+ e npm na raiz do jogo:

```sh
git clone https://github.com/Coding-Solo/godot-mcp.git .devtools/godot-mcp
git -C .devtools/godot-mcp checkout --detach 1209744fad78f3998f98c7394fd0f6ef50da5281
npm --prefix .devtools/godot-mcp ci --no-audit --no-fund
```

O `npm ci` usa o lockfile da revisão e o script `prepare` compila o servidor. Em uma cópia que já tem os fontes dessa revisão, basta repetir o último comando. O arquivo gerado é `.devtools/godot-mcp/build/index.js`.

Abra uma sessão do Codex na raiz deste repositório e marque o projeto como confiável para carregar `.codex/config.toml`. No terminal dessa pasta, `codex mcp get godot` mostra o registro. Na sessão, peça: “Use o MCP godot para consultar a versão com get_godot_version e ler o projeto atual com get_project_info”. Confira a versão 4.3 e o nome da demo. O launcher procura Godot.app em Applications e Downloads no Mac. Para outra instalação, disponibilize `GODOT_PATH` ao processo que inicia o Codex.

## Testar e publicar

Com acesso a uma sessão gráfica, execute na raiz:

```sh
python3 tools/validar_dialogos.py
"$GODOT_PATH" --path . --rendering-driver opengl3 -s tools/smoke_test.gd -- "$PWD/smoke" [greve] [--classe=<id>]
"$GODOT_PATH" --path . --rendering-driver opengl3 -s tools/testes/kits.gd -- "$PWD/kits" <classe> [--rapido] [--so=<linha>]
```

Os IDs das campanhas são `espadachim`, `mago`, `arqueiro`, `acolito`, `atirador` e `capoeirista`. A arqueira indígena conserva o ID original dos saves.

No Linux sem monitor, prefixe os comandos do Godot com `xvfb-run -a`. O validador confere as falas contra o guia de voz e confere que cada variante de escola (`<id>@<classe>`) mantém as escolhas e ações da fala base. O teste de fumaça joga o prólogo inteiro com a classe pedida (Atirador por padrão), numa sessão temporária que preserva as campanhas do jogador: a escola, a Prova, a noite dos tocados, o chamado, a greve (Tia Simoa, as ondas, o armazém, O Cobrador e o livro-caixa) e a saída. Com `greve`, começa direto no cais. A pasta recebe as capturas. Sucesso exige `prologo ok`, `elenco ok`, `etapa final: 6` e `ficha ok`. O teste dos kits sobe a classe ao nível 35 e usa o básico, a mecânica (R) e cada habilidade de cada linha e especialização em bonecos de treino, com uma captura por habilidade; termina com `kits ok` ou `kits FALHOU`.

Crie uma branch por mudança e envie com `git push -u origin HEAD`. Abra um pull request para `main`. O workflow **Build da demo** importa o projeto, executa a quest e gera os pacotes Web, Linux e Windows. Em Actions, consulte `capturas-teste` e `demo-desktop`. Para publicar a versão web após a integração, configure **Settings → Pages → Source → GitHub Actions**. Para exportar localmente, instale também os templates da mesma versão do editor.


### Verificar a migração das campanhas

Em uma cópia de teste, habilite `config/use_custom_user_dir=true` em `[application]` de `project.godot`. Atribua a `config/custom_user_dir_name` um nome novo com o prefixo `Einhenhar-QA-`. O ensaio recusa pastas com JSON existente. Ele cria a ficha legada da Atiradora, verifica XP e reputação após a migração, abre sessões temporárias das seis classes e retoma as campanhas que gravou.

```sh
"$GODOT_PATH" --headless --path . res://tools/testes/migracao_de_fichas.tscn
```

### Verificar status, inventário e vertentes

Na mesma cópia de QA (pasta vazia com o prefixo `Einhenhar-QA-`), a cena abaixo confere o catálogo de itens, as fórmulas de status (nível 99, atributos até 99, classificações, defesa, regeneração e resistências), o teto de nível da fase, cada equipamento em cada classe, os conjuntos, os consumíveis, os cordéis, o refino com a Persistência, as tabelas de drop, as vertentes com a suprema do nível 20 e o save do inventário. Termina com `Inventário e status: N verificações, 0 falhas`.

```sh
"$GODOT_PATH" --headless --path . res://tools/testes/inventario.tscn
```

## Skills do projeto

| Skill | Exemplo de uso no Codex |
|---|---|
| `$einhenjar-gameplay` | Ajustar o aviso de ataque do Cobrador e testar a esquiva na arena. |
| `$einhenjar-playtest` | Verificar se a entrega do livro-caixa conclui a quest e identificar a última etapa em caso de falha. |

## Pacote local da demo para Mac

O lançador e o PCK ficam lado a lado na pasta extraída de `Einhenhar-Saga-Mac.zip`. Para gerar um PCK a partir do projeto, use Godot 4.3 na pasta que contém `project.godot`. A primeira execução importa os recursos. A segunda empacota as texturas geradas pela engine, seus remapeamentos e os PNGs originais.

```sh
"$GODOT_PATH" --headless --editor --path . --import
"$GODOT_PATH" --headless --path . --script res://tools/empacotar_demo.gd
```

O lançador registra erros de inicialização e a saída do jogo em `~/Library/Logs/Einhenhar-Saga/`. Na tela de criação, escolha uma das seis classes, altere o figurino e examine as oito vistas em caminhada e guarda. Use **Testar do início** para uma sessão temporária. **Esc → Trocar de personagem** permite validar a classe seguinte. Experimente também salvar uma campanha com **Iniciar campanha** e retomá-la com **Continuar campanha**.

### Conferir o apoio dos pés no cais

Com o Godot 4.3 e uma sessão gráfica, execute a cena abaixo a partir da raiz do projeto. Ela usa personagens temporários das seis classes e grava as imagens na pasta indicada.

```sh
"$GODOT_PATH" --path . --rendering-driver opengl3 res://tools/testes/piso_dos_combatentes.tscn -- /tmp/einhenhar-piso
```

A cena registra quatro vistas de cada classe sobre a rosa dos ventos. Para cada vista, compare as imagens `real`, `integral` e `piso`. A primeira usa a profundidade normal do jogo, a segunda mostra toda a figura, e a terceira registra o chão na mesma câmera. A medida aceita até um pixel de diferença na altura da sola. A cena também confere que os inimigos das ondas da greve nascem dentro do mapa, e não na borda. Uma amostra adicional atrás do caixote verifica se o cenário ainda encobre a personagem. O resultado fica em `medidas.json`. A execução retorna código 1 se uma dessas verificações falhar.
