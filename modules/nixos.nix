{ microtex-src }:

{ config, pkgs, lib, ... }:

let
cfg = config.programs.end4;
in
{
  options.programs.end4 = {
    enable = lib.mkEnableOption "end-4 desktop integration";

    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Users requiring end-4 hardware access.";
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
      (import ./system-deps.nix {
       inherit pkgs;
       })

      (import ./system-compat.nix {
       inherit config pkgs;
       })

      (import ./microtex.nix {
       inherit pkgs microtex-src;
       })

      {
      services.pipewire.enable = lib.mkDefault true;
      services.pipewire.pulse.enable = lib.mkDefault true;

      services.udisks2.enable = lib.mkDefault true;

      fonts.packages = [
      (import ../packages/fonts.nix {
       inherit pkgs;
       })
      pkgs.material-symbols
      ];

      users.users = lib.genAttrs cfg.users (_: {
          extraGroups = [
          "video"
          "i2c"
          "ydotool"
          ];
          });
      }
      ]);
}
