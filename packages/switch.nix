
{ pkgs }:

pkgs.writeShellScriptBin "end4-switch" ''
  export PATH="${pkgs.lib.makeBinPath [
    pkgs.coreutils
    pkgs.gnused
    pkgs.gnugrep
  ]}:$PATH"

  exec ${pkgs.bash}/bin/bash \
    ${../scripts/switch-variant.sh} "$@"
''
