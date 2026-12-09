
{ pkgs, sources }:

let
  switcher = import ./switch.nix {
    inherit pkgs;
  };
in
pkgs.writeShellScriptBin "end4-install" ''
  export PATH="${pkgs.lib.makeBinPath [
    pkgs.coreutils
    pkgs.findutils
    switcher
  ]}:$PATH"

  exec ${pkgs.bash}/bin/bash \
    ${../scripts/install-dotfiles.sh} \
    "${sources.end4-original}" \
    "${sources.end4-pc}" \
    "$@"
''
