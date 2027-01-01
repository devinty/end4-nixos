
{
  description = "Original end-4 and end4-pC integration for NixOS";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    end4-src = {
      url = "git+https://github.com/end-4/dots-hyprland.git?ref=main&rev=cbd6bd02f80547431d0e68b095f1d3ae4aeab201&submodules=1";
      flake = false;
    };

    end4-pc-src = {
      url = "github:pctrade/end4-pC/fdbcc083bc524ee8ec14251916740892ec7676c5";
      flake = false;
    };

    quickshell = {
      url = "github:quickshell-mirror/quickshell/v0.3.2";
      flake = false;
    };

    microtex-src = {
      url = "github:end-4/MicroTeX";
      flake = false;
    };

    breeze-plus-src = {
      url = "github:mjkim0727/breeze-plus";
      flake = false;
    };
  };

  outputs = {
    self,
    nixpkgs,
    quickshell,
    end4-src,
    end4-pc-src,
    microtex-src,
    breeze-plus-src,
    ...
  }:

  let
    system = "x86_64-linux";
    pkgs = nixpkgs.legacyPackages.${system};

    sources = import ./packages/sources.nix {
      inherit pkgs end4-src end4-pc-src;
    };
  in
  {
    # Reusable NixOS module
    nixosModules.default =
      import ./modules/nixos.nix {
        inherit microtex-src;
      };

    # Reusable Home Manager module
    homeManagerModules.default =
      import ./modules/home-manager.nix {
        inherit quickshell breeze-plus-src;
        inherit end4-src end4-pc-src;

        flakeSource = self.outPath;
      };

    # Patched upstream sources and utilities
    packages.${system} = sources // {
      end4-pC = sources.end4-pc;

      end4-install = import ./packages/install.nix {
        inherit pkgs sources;
      };

      end4-fonts = import ./packages/fonts.nix {
        inherit pkgs;
      };

      end4-setup-python =
        import ./packages/python-setup.nix {
          inherit pkgs;
          flakeSource = self.outPath;
        };

      end4-switch = import ./packages/switch.nix {
        inherit pkgs;
      };
    };

    # Python development environment
    devShells.${system}.end4-python =
      import ./shells/end4-python.nix {
        inherit pkgs;
      };

    # Independent Home Manager integration test
    checks.${system}.home-manager =
      (import ./tests/home-manager.nix {
        flake = self;
      }).activationPackage;
  };
}
