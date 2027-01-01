
{
  quickshell,
  breeze-plus-src,
  end4-src,
  end4-pc-src,
  flakeSource,
}:

{ config, pkgs, lib, ... }:

let
  cfg = config.programs.end4;

  sources = import ../packages/sources.nix {
    inherit pkgs end4-src end4-pc-src;
  };

  installer = import ../packages/install.nix {
    inherit pkgs sources;
  };

  pythonSetup = import ../packages/python-setup.nix {
    inherit pkgs flakeSource;
  };

  switcher = import ../packages/switch.nix {
    inherit pkgs;
  };

  fonts = import ../packages/fonts.nix {
    inherit pkgs;
  };

  updater = pkgs.writeShellScriptBin "end4-update" ''
    exec ${pkgs.bash}/bin/bash -c \
      ${lib.escapeShellArg cfg.updateCommand}
  '';
in
{
  options.programs.end4 = {
    enable = lib.mkEnableOption "end-4 user environment";

    variant = lib.mkOption {
      type = lib.types.enum [
        "original"
        "pc"
        "both"
      ];

      default = "original";

      description = "End-4 variants to install.";
    };

    installDotfiles = lib.mkOption {
      type = lib.types.bool;
      default = true;

      description = "Initialize missing writable dotfiles.";
    };

    updateCommand = lib.mkOption {
      type = lib.types.str;

      default = ''
        ${pkgs.libnotify}/bin/notify-send \
          "NixOS update" \
          "Use your system configuration's update command."
      '';

      description = "Command executed by the update button.";
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    (import ./home-deps.nix {
      inherit pkgs;
    })

    (import ./home-extra.nix {
      inherit pkgs breeze-plus-src;
    })

    (import ./home-runtime.nix {
      inherit pkgs lib;
    })

    (import ./quickshell.nix {
      inherit pkgs quickshell;
    })

    {
      home.packages = [
        updater
        installer
        pythonSetup
        switcher

        pkgs.material-symbols
        fonts
      ];

      fonts.fontconfig.enable = true;

      home.activation.installEnd4 =
        lib.mkIf cfg.installDotfiles (
          lib.hm.dag.entryAfter
            [ "writeBoundary" "linkGeneration" ] ''
              run ${pkgs.coreutils}/bin/env \
                XDG_CONFIG_HOME=${lib.escapeShellArg config.xdg.configHome} \
                XDG_DATA_HOME=${lib.escapeShellArg config.xdg.dataHome} \
                ${installer}/bin/end4-install ${cfg.variant}
            ''
        );
    }
  ]);
}
