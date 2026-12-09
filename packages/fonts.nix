{ pkgs }:

let
  googleSansFlex = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/end-4/google-sans-flex/251aa5abd30496368f634e54ce2a508fe5a2fdfa/GoogleSansFlex-VariableFont_GRAD,ROND,opsz,slnt,wdth,wght.ttf";

    hash = "sha256-JRCot6JL6x/oFj6aSYE8z+lrVFNES5RD1CZlyk+jIMk=";
  };

  spaceGrotesk = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/google/fonts/main/ofl/spacegrotesk/SpaceGrotesk%5Bwght%5D.ttf";

    hash = "sha256-rK1t4fyTQ29cDx9BN3Ue8E8a6jBj5wNlNZcP/PvXn3I=";
  };
in
pkgs.runCommand "end4-fonts" {} ''
  mkdir -p $out/share/fonts/truetype

  cp ${googleSansFlex} \
    $out/share/fonts/truetype/GoogleSansFlex.ttf

  cp ${spaceGrotesk} \
    $out/share/fonts/truetype/SpaceGrotesk.ttf
''
