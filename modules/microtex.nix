
{ pkgs, microtex-src, ... }:

let
  microtex = import ../packages/microtex.nix {
    inherit pkgs;
    src = microtex-src;
  };
in
{
  environment.systemPackages = [
    microtex
  ];

  systemd.tmpfiles.rules = [
    "L /opt/MicroTeX - - - - ${microtex}/share/MicroTeX"
  ];
}
