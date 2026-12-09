
#!/usr/bin/env bash

set -euo pipefail

ORIGINAL="$1/dots"
PC="$2"
VARIANT="${3:-original}"

CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"

case "$VARIANT" in
    original|pc|both) ;;
    *)
        echo "Usage: end4-install [original|pc|both]"
        exit 1
        ;;
esac

install_one() {
    local src="$1"
    local dst="$2"

    if [[ -e "$dst" || -L "$dst" ]]; then
        echo "[KEEP] $dst"
        return
    fi

    if [[ ! -e "$src" ]]; then
        echo "[ERROR] Missing source: $src"
        return 1
    fi

    mkdir -p "$(dirname "$dst")"

    cp -aT --no-preserve=ownership "$src" "$dst"

    find "$dst" \( -type f -o -type d \) \
        -exec chmod u+w {} +

    echo "[INSTALLED] $dst"
}

mkdir -p "$CONFIG" "$DATA"

fresh_hypr=false

if [[ ! -e "$CONFIG/hypr" && ! -L "$CONFIG/hypr" ]]; then
    fresh_hypr=true
fi

configs=(
    Kvantum
    chrome-flags.conf
    code-flags.conf
    darklyrc
    dolphinrc
    fish
    foot
    fuzzel
    hypr
    kde-material-you-colors
    kdeglobals
    kitty
    konsolerc
    matugen
    mpv
    starship.toml
    thorium-flags.conf
    wlogout
    xdg-desktop-portal
    zshrc.d
    fontconfig/fonts.conf
)

for name in "${configs[@]}"; do
    install_one \
        "$ORIGINAL/.config/$name" \
        "$CONFIG/$name"
done

data_files=(
    icons/illogical-impulse.svg
    "konsole/Profile 1.profile"
    kxmlgui5/konsole/sessionui.rc
)

for name in "${data_files[@]}"; do
    install_one \
        "$ORIGINAL/.local/share/$name" \
        "$DATA/$name"
done

# Original shell and shared dependencies.
install_one \
    "$ORIGINAL/.config/quickshell/ii" \
    "$CONFIG/quickshell/ii"

# Optional PC variant.
if [[ "$VARIANT" == pc || "$VARIANT" == both ]]; then
    install_one \
        "$PC" \
        "$CONFIG/quickshell/end4-pC"
fi

# Select PC only on a fresh installation.
# Never override an existing user's selection.
if [[ "$fresh_hypr" == true && "$VARIANT" == pc ]]; then
    XDG_CONFIG_HOME="$CONFIG" end4-switch pc
fi

echo
echo "Dotfile installation complete."
echo "Existing configurations were preserved."
