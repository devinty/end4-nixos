
{ pkgs, breeze-plus-src, ... }:

let
  breezePlus = import ../packages/breeze-plus.nix {
    inherit pkgs;
    src = breeze-plus-src;
  };
in
{
  home.packages = [
    breezePlus
  ];
}
