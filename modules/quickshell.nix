
{ pkgs, quickshell, ... }:

let
  qs = pkgs.callPackage "${quickshell}/default.nix" {
    gitRev = quickshell.rev or "4f508be500dea6e5732cc3d50382a0048b17e7b1";

    stdenv = pkgs.clangStdenv;
  };

  qsWithModules = qs.withModules (with pkgs; [
    # Qt modules
    qt6.qt5compat
    qt6.qtimageformats
    qt6.qtmultimedia
    qt6.qtpositioning
    qt6.qtlocation
    qt6.qtquicktimeline
    qt6.qtsensors
    qt6.qtsvg
    qt6.qttools
    qt6.qttranslations
    qt6.qtvirtualkeyboard
    qt6.qtwayland

    # KDE modules
    kdePackages.kirigami
    kdePackages.syntax-highlighting
  ]);
in
{
  home.packages = [
    qsWithModules
  ];
}
