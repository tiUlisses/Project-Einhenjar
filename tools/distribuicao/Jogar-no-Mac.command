#!/bin/zsh
# Abre a distribuição pelo aplicativo do macOS e preserva a mensagem de erro se a inicialização falhar.
set -u
base="${0:A:h}"
cd "$base" || exit 1
nome="Einhenhar-Saga-anime-compacto.pck"
registro="$HOME/Library/Logs/Einhenhar-Saga"
mkdir -p "$registro" || registro="${TMPDIR:-/tmp}"
log="$registro/inicio-$(date +%Y%m%d-%H%M%S)-$$.log"
jogo_log="${log%.log}-godot.log"
argumentos=()
if [[ -s "$base/$nome" ]]; then
    argumentos=(--main-pack "$base/$nome")
elif [[ -s "$base/build/$nome" ]]; then
    argumentos=(--main-pack "$base/build/$nome")
elif [[ -f "$base/../project.godot" ]]; then
    argumentos=(--path "${base:h}")
else
    echo "Extraia o ZIP completo. O arquivo $nome precisa ficar ao lado de Jogar-no-Mac.command."
    [[ -t 0 ]] && read -r '?Pressione Enter para fechar. '
    exit 1
fi
printf 'Pasta: %s\nArgumentos: %s\n' "$base" "${argumentos[*]}" > "$log"
if [[ -n "${GODOT_PATH:-}" && -x "$GODOT_PATH" && -f "$GODOT_PATH" ]]; then
    "$GODOT_PATH" "${argumentos[@]}" --log-file "$jogo_log" >> "$log" 2>&1 && exit 0
fi
for app in "/Applications/Godot.app" "$HOME/Applications/Godot.app" "$HOME/Downloads/Godot.app" "$HOME/Downloads/Godot 2.app"; do
    engine="$app/Contents/MacOS/Godot"
    [[ -x "$engine" ]] || continue
    echo "Abrindo Einhenhar Saga. Registro da execução em $log"
    echo "Aplicativo: $app" >> "$log"
    /usr/bin/open -n -W -a "$app" --args "${argumentos[@]}" --log-file "$jogo_log" >> "$log" 2>&1
    if [[ $? -eq 0 && -s "$jogo_log" ]]; then
        exit 0
    fi
    "$engine" "${argumentos[@]}" --log-file "$jogo_log" >> "$log" 2>&1 && exit 0
done
if (( $+commands[godot] )); then
    godot "${argumentos[@]}" --log-file "$jogo_log" >> "$log" 2>&1 && exit 0
fi
echo "A abertura pelo Godot não foi concluída. Registro desta tentativa: $log"
[[ -t 0 ]] && read -r '?Pressione Enter para fechar. '
exit 1
