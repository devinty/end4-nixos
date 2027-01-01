# end4-nixos

Unofficial NixOS integration for end-4 (illogical-impulse) and the
Quickshell-based end4-pC fork.

> **Alpha software:** package builds, module evaluation, dotfile deployment and
> Python initialization have been tested. A complete fresh graphical
> installation has not been validated yet.

## What this project provides

- Original end-4 and end4-pC support.
- Pinned upstream sources through Nix flakes.
- No bundled upstream source trees.
- NixOS compatibility patches.
- Reusable NixOS and Home Manager modules.
- Writable dotfile deployment.
- Quickshell with the required Qt and KDE modules.
- Text, icon and Material Symbols fonts.
- Clipboard history with `wl-clipboard`, `cliphist`, and `ydotool`.
- Python 3.12 environment with locked dependencies.
- MicroTeX, Breeze Plus and fonts.
- Persistent variant selection.
- Existing configurations preserved.

## Requirements

- NixOS 26.11 or newer.
- `x86_64-linux`.
- Hyprland with Lua configuration support.
- Home Manager.
- Nix flakes enabled.
- A user with administrative access.

## 1. Enable Nix flakes

If you use NixOS, add this to your system configuration:

```nix
nix.settings.experimental-features = [ "nix-command" "flakes" ];
```

Rebuild your system:

```bash
sudo nixos-rebuild switch
```

If you use Home Manager outside NixOS, create or edit
`~/.config/nix/nix.conf` and add:

```ini
experimental-features = nix-command flakes
```

## 2. Add this flake to your system flake

Open your `flake.nix`. Inside the existing `inputs = { ... }` block, add:

```nix
inputs.end4 = {
  url = "github:devinty/end4-nixos";
};
```

Then pass it to your NixOS and Home Manager configurations. For example, if
your flake has a `nixosConfigurations.my-machine` function, make sure its
`specialArgs` or module arguments include `inputs`:

```nix
nixosConfigurations.my-machine = nixpkgs.lib.nixosSystem {
  system = "x86_64-linux";
  specialArgs = { inherit inputs; };
  modules = [ ./configuration.nix ];
};
```

If you use Home Manager as a NixOS module, ensure it can see the `inputs`
argument too. The usual pattern is:

```nix
home-manager = {
  extraSpecialArgs = { inherit inputs; };
  useGlobalPkgs = true;
  useUserPackages = true;
  users.your-username = import ./home.nix;
};
```

Replace `your-username` with your Linux username.

## 3. Import the NixOS module

In your NixOS configuration, for example `configuration.nix`, import the
module:

```nix
{ inputs, ... }:

{
  imports = [
    inputs.end4.nixosModules.default
  ];

  programs.hyprland.enable = true;

  programs.end4 = {
    enable = true;
    users = [ "your-username" ];
  };
}
```

The NixOS module installs shared system dependencies, MicroTeX, system fonts,
desktop portals and services. It also gives the listed users the hardware
groups needed by end-4.

## 4. Import the Home Manager module

In your Home Manager configuration, for example `home.nix`, import the module:

```nix
{ inputs, ... }:

{
  imports = [
    inputs.end4.homeManagerModules.default
  ];

  home.username = "your-username";
  home.homeDirectory = "/home/your-username";
  home.stateVersion = "26.11";

  programs.end4 = {
    enable = true;
    variant = "both";
    installDotfiles = true;
  };
}
```

Choose one variant:

| Variant | Meaning |
| --- | --- |
| `original` | Install original end-4 only. |
| `pc` | Install end4-pC only. |
| `both` | Install both. Original is selected initially. |

`installDotfiles = true` copies only missing configurations into
`~/.config`. Existing files are preserved. Set it to `false` if you want to
manage every dotfile yourself.

## 5. Build and switch

If Home Manager is configured inside NixOS:

```bash
sudo nixos-rebuild switch --flake .#my-machine
```

If you use standalone Home Manager:

```bash
home-manager switch --flake .#your-username
```

Use the exact attribute name from your own flake.

The first switch can download a large dependency closure. Fonts are installed
into the user environment, so standalone Home Manager setups receive them too.

## 6. Initialize Python

Run this once as your normal user after the first switch:

```bash
end4-setup-python
```

This creates `~/.local/state/quickshell/.venv` and validates the locked Python
dependencies. It needs internet access. Do not run it as root.

## 7. Log out and back in

Log out completely and log back in. Then select Hyprland from your session
manager, or start it according to your display manager setup.

If the desktop starts but icons or fonts look wrong, rebuild once more and log
out again so fontconfig can pick up the new user fonts.

## 8. Switch between original end-4 and end4-pC

Check the current selection:

```bash
end4-switch status
```

Switch to original end-4:

```bash
end4-switch original
```

Switch to end4-pC:

```bash
end4-switch pc
```

Then log out and back in. Switching does not require reinstalling dotfiles.

## Manual utilities

```bash
end4-install both
end4-setup-python
end4-switch status
end4-update
```

`end4-install` preserves existing files. It does not overwrite or merge them.
The system updater can be configured through the Home Manager option
`programs.end4.updateCommand`.

## Clipboard behavior

The original shell starts two `wl-paste --watch` processes at Hyprland startup.
They send text and image clipboard changes to `cliphist`, then notify the shell.
The Home Manager module provides `wl-copy`, `wl-paste`, `cliphist`, and
`ydotool`.

Clipboard paste actions require a running `ydotoold` service. On NixOS, enable
it in your system configuration:

```nix
programs.ydotool.enable = true;
```

## Updating

To update the repository input, run from your system configuration directory:

```bash
nix flake update end4
sudo nixos-rebuild switch --flake .#my-machine
```

For standalone Home Manager:

```bash
nix flake update end4
home-manager switch --flake .#your-username
```

Review changes before applying them. Back up existing configurations before
major updates.

## Validation

From a checkout of this repository:

```bash
nix flake check -L
nix build -L .#end4-original
nix build -L .#end4-pC
nix build -L .#end4-install
nix build -L .#end4-fonts
nix build -L .#checks.x86_64-linux.home-manager
```

## Troubleshooting

### Command not found after switching

Log out and back in. A shell started before the switch may still have an old
`PATH`.

### Fonts still missing

Confirm this module is imported by Home Manager, not only by NixOS. Then run:

```bash
fc-list | grep -E 'Google Sans Flex|Space Grotesk|Material Symbols'
```

### Clipboard history is empty

Check that `wl-copy`, `wl-paste`, `cliphist`, and `ydotoold` are available:

```bash
command -v wl-copy
command -v wl-paste
command -v cliphist
command -v ydotoold
```

Then restart Hyprland so the clipboard watchers start again.

### Python setup fails

Run it as your normal user:

```bash
end4-setup-python
```

If dependencies fail to download, check your network connection and try again.
Do not manually edit the generated virtual environment.

### Existing configuration was not changed

That is intentional. The installer only adds missing files. Move or rename your
existing configuration if you want end4-nixos to install a fresh copy.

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

This is an independent compatibility project, not an official distribution of
either upstream project.

- [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland)
- [pctrade/end4-pC](https://github.com/pctrade/end4-pC)
- [Quickshell](https://github.com/quickshell-mirror/quickshell)
- [MicroTeX](https://github.com/end-4/MicroTeX)
- [Breeze Plus](https://github.com/mjkim0727/breeze-plus)
- [Google Sans Flex](https://github.com/end-4/google-sans-flex)
- [Space Grotesk](https://github.com/google/fonts)
- NixOS and Home Manager contributors

Upstream revisions are recorded in `flake.lock`. Original copyrights and
third-party licenses remain applicable. The patches contain modifications for
NixOS compatibility.

## License

GPL-3.0. See `LICENSE`.

External dependencies retain their respective licenses.
