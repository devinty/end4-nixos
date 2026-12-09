
{ pkgs, lib, ... }:

let
  runtimeLibraries = lib.makeLibraryPath (with pkgs; [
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

  typelibPaths = lib.makeSearchPath "lib/girepository-1.0"
    (map lib.getLib (with pkgs; [
      glib
      gobject-introspection
      gtk4
      libadwaita
      libsoup_3
    ]));

  end4Runtime = pkgs.writeShellScriptBin "end4-run" ''
    export LD_LIBRARY_PATH="${runtimeLibraries}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

    export GI_TYPELIB_PATH="${typelibPaths}''${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}"

    export ILLOGICAL_IMPULSE_VIRTUAL_ENV="$HOME/.local/state/quickshell/.venv"

    export GSETTINGS_SCHEMA_DIR="/etc/end4/gsettings-schemas"

    export PATH="${pkgs.kdePackages.plasma-workspace}/libexec:$PATH"

    exec "$@"
  '';

in
{
  home.packages = [
    end4Runtime
  ];
}
