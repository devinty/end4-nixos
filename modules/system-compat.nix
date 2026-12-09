{ config, pkgs, ... }:

let
  schemas = pkgs.gsettings-desktop-schemas;
in
{
  programs.dconf.enable = true;

  security.polkit = {
    enable = true;
    enablePkexecWrapper = true;
  };

  environment.sessionVariables = {
    GSETTINGS_SCHEMA_DIR = "/etc/end4/gsettings-schemas";
  };

  environment.systemPackages = with pkgs; [
    sound-theme-freedesktop
  ];

  environment.etc = {
    "end4/gsettings-schemas".source =
      "${schemas}/share/gsettings-schemas/${schemas.name}/glib-2.0/schemas";

    "end4/xkb".source =
      config.services.xserver.xkb.dir;

    "end4/sounds/freedesktop".source =
      "${pkgs.sound-theme-freedesktop}/share/sounds/freedesktop";
  };
}
