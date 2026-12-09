
{ pkgs, src }:

pkgs.stdenvNoCC.mkDerivation {
  pname = "breeze-plus";
  version = "git";

  inherit src;

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/icons
    cp -r src/breeze-plus* $out/share/icons/

    runHook postInstall
  '';
}
