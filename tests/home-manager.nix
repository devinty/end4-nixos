{ flake }:

flake.inputs.home-manager.lib.homeManagerConfiguration {
  pkgs = flake.inputs.nixpkgs.legacyPackages.x86_64-linux;

  modules = [
    flake.homeManagerModules.default

    {
      home.username = "testuser";
      home.homeDirectory = "/home/testuser";
      home.stateVersion = "26.11";

      programs.end4 = {
        enable = true;
        variant = "both";
        installDotfiles = true;
      };
    }
  ];
}
