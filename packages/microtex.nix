{ pkgs, src }:

pkgs.stdenv.mkDerivation {
  pname = "microtex";
  version = "git-headless";

  inherit src;

  nativeBuildInputs = with pkgs; [
    cmake
    pkg-config
    makeWrapper
    python3
  ];

  buildInputs = with pkgs; [
    tinyxml-2
    gtkmm3
    cairomm_1_0
    fontconfig
    freetype
  ];

  postPatch = ''
    python3 - <<'PY'
    from pathlib import Path
    import re

    cmake = Path("CMakeLists.txt")
    text = cmake.read_text()

    text = re.sub(
        r"(?m)^[ \t]*pkg_check_modules\(GSVMM[^\n]*\)\n",
        "",
        text
    )

    text = text.replace(
        "PkgConfig::GSVMM",
        "PkgConfig::GTKMM PkgConfig::CairoMM Fontconfig::Fontconfig"
    )

    cmake.write_text(text)

    source = Path("src/samples/gtkmm_main.cpp")
    text = source.read_text()

    text = re.sub(
        r"(?m)^#include <gtksourceviewmm/[^>]+>\n",
        "",
        text
    )

    start = text.index("class TeXDrawingArea")
    end = text.index("class Headless", start)
    text = text[:start] + text[end:]

    start = text.index("int runWindow(")
    end = text.index("int runHelp(", start)
    text = text[:start] + text[end:]

    text = text.replace(
        "result = runWindow(argc, argv);",
        "result = runHelp();"
    )

    assert "gtksourceviewmm/" not in text
    assert "Gsv::" not in text
    assert "runWindow(" not in text

    source.write_text(text)

    print("MicroTeX headless patch applied")
    PY
  '';

  cmakeFlags = [
    "-DQT=OFF"
    "-DSKIA=OFF"
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/MicroTeX
    mkdir -p $out/bin

    install -m755 LaTeX $out/share/MicroTeX/LaTeX
    cp -r res $out/share/MicroTeX/

    wrapProgram $out/share/MicroTeX/LaTeX \
      --set CLM_DEVEL "$out/share/MicroTeX/res"

    ln -s $out/share/MicroTeX/LaTeX $out/bin/LaTeX

    runHook postInstall
  '';
}
