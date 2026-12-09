# end4-nixos

Unofficial NixOS integration for end-4 (illogical-impulse)
and the Quickshell-based end4-pC fork.

> **Alpha software:** Package builds, module evaluation,
> dotfile deployment and Python initialization have been tested.
> A complete fresh graphical installation is not yet validated.

## Features

- Original end-4 and end4-pC support
- Pinned upstream sources through Nix flakes
- No bundled upstream source trees
- NixOS compatibility patches
- Reusable NixOS and Home Manager modules
- Writable dotfile deployment
- Quickshell with required Qt and KDE modules
- Python 3.12 environment with locked dependencies
- MicroTeX, Breeze Plus and fonts
- Persistent variant selection
- Existing configurations preserved

## Requirements

- NixOS 26.11
- x86_64-linux
- Hyprland with Lua configuration support
- Home Manager
- Nix flakes enabled

## Installation

Add the following input to your existing system flake:

```nix
inputs.end4.url = "github:devinty/end4-nixos";
```

Import the NixOS module:

```nix
imports = [
  inputs.end4.nixosModules.default
];

programs.hyprland.enable = true;

programs.end4 = {
  enable = true;
  users = [ "YOUR_USERNAME" ];
};
```

Import the Home Manager module for your user:

```nix
imports = [
  inputs.end4.homeManagerModules.default
];

programs.end4 = {
  enable = true;
  variant = "both";
  installDotfiles = true;
};
```

The examples assume that inputs is available in module scope
through your existing flake configuration.

Rebuild your system using your normal flake command.

Before starting Hyprland, initialize Python as your normal user:

```bash
end4-setup-python
```

## Variants

Supported installation options:

| Option | Description |
| --- | --- |
| original | Original end-4 |
| pc | end4-pC with shared original dependencies |
| both | Both variants, original selected initially |

Switch the selected shell:

```bash
end4-switch original
end4-switch pc
end4-switch status
```

Log out and log back in after switching.

## Manual utilities

```bash
end4-install both
end4-setup-python
end4-switch status
end4-update
```

The system updater can be configured through the Home Manager
option programs.end4.updateCommand.

## Validation

```bash
nix flake check
nix build .#end4-original
nix build .#end4-pc
nix build .#end4-install
nix build .#end4-fonts
nix build .#checks.x86_64-linux.home-manager
```

## Known limitations

- Fresh graphical installation requires further testing.
- Existing dotfiles are preserved, not merged or upgraded.
- Switching requires a new login session.
- Both variants share some settings and generated state.
- Automatic NixOS update counting is not implemented.
- Python initialization requires internet access.
- Optional wallpaper upscaling requires additional packages.
- Custom Nixpkgs overrides are not validated.

Back up existing configurations before installation.

## Credits

This is an independent compatibility project, not an official
distribution of either upstream project.

- [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland)
- [pctrade/end4-pC](https://github.com/pctrade/end4-pC)
- [Quickshell](https://github.com/quickshell-mirror/quickshell)
- [MicroTeX](https://github.com/end-4/MicroTeX)
- [Breeze Plus](https://github.com/mjkim0727/breeze-plus)
- [Google Sans Flex](https://github.com/end-4/google-sans-flex)
- [Space Grotesk](https://github.com/google/fonts)
- NixOS and Home Manager contributors

Upstream revisions are recorded in flake.lock.
Original copyrights and third-party licenses remain applicable.
The patches contain modifications for NixOS compatibility.

## License

GPL-3.0. See LICENSE.

External dependencies retain their respective licenses.
