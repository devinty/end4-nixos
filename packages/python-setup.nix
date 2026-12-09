{ pkgs, flakeSource }:

pkgs.writeShellScriptBin "end4-setup-python" ''
  set -euo pipefail

  state="$HOME/.local/state/quickshell"
  profile="$HOME/.local/state/nix/profiles/end4-python"

  if [[ -x "$state/.venv/bin/python" ]]; then
    echo "Existing Python environment preserved."
    exit 0
  fi

  mkdir -p "$(dirname "$profile")"

  exec ${pkgs.nix}/bin/nix develop \
    "path:${flakeSource}#end4-python" \
    --profile "$profile" \
    --no-write-lock-file \
    -c ${pkgs.bash}/bin/bash \
    "${flakeSource}/scripts/setup-end4-python.sh"
''
