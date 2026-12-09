
{ pkgs }:

pkgs.mkShell {
  packages = with pkgs; [
# Python
    python312
      uv

# Build tools
      pkg-config
      meson
      ninja
      cmake

# Native libraries
      cairo
      dbus
      dbus-glib
      glib
      gobject-introspection
      gtk4
      libadwaita
      libffi
      wayland
      wayland-protocols
      ];

  UV_PYTHON = "${pkgs.python312}/bin/python3.12";
  UV_PYTHON_DOWNLOADS = "never";

  NINJA = "${pkgs.ninja}/bin/ninja";
  MESON = "${pkgs.meson}/bin/meson";

  LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath (with pkgs; [
      stdenv.cc.cc.lib
      zlib
      glib
      cairo
      dbus
      libffi
      libglvnd
      libxkbcommon
      wayland
      openssl
  ]);
}
