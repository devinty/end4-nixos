
#!/usr/bin/env bash

set -euo pipefail

config="${XDG_CONFIG_HOME:-$HOME/.config}"
file="$config/hypr/hyprland/variables.lua"

if [[ ! -f "$file" ]]; then
    echo "[ERROR] Hyprland configuration not found."
    exit 1
fi

pattern='^([[:blank:]]*hl\.env\([[:blank:]]*"qsConfig"[[:blank:]]*,[[:blank:]]*")(ii|end4-pC)("[[:blank:]]*\))'

matches=$(grep -Ec "$pattern" "$file" || true)

if [[ "$matches" != 1 ]]; then
    echo "[ERROR] Expected exactly one qsConfig definition."
    exit 1
fi

current=$(sed -nE "s/${pattern}.*/\2/p" "$file")

case "${1:-status}" in
    original)
        target="ii"
        ;;
    pc)
        target="end4-pC"
        ;;
    status)
        echo "Selected configuration: $current"
        exit 0
        ;;
    *)
        echo "Usage: end4-switch [original|pc|status]"
        exit 1
        ;;
esac

if [[ ! -f "$config/quickshell/$target/shell.qml" ]]; then
    echo "[ERROR] $target is not installed."
    exit 1
fi

file=$(readlink -f "$file")

if [[ ! -w "$file" || ! -w "$(dirname "$file")" ]]; then
    echo "[ERROR] Configuration is read-only."
    exit 1
fi

if [[ "$current" == "$target" ]]; then
    echo "[OK] $target is already selected."
    exit 0
fi

sed -Ei "s/${pattern}/\1${target}\3/" "$file"

echo "[OK] Selected configuration: $target"
echo "Log out and log back in to apply."
