<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=gradient&customColorList=6,11,20&height=210&section=header&text=end4-nixos&fontSize=72&fontAlignY=38&desc=Bring%20the%20illogical-impulse%20magic%20to%20NixOS%20%E2%9C%A8&descAlignY=62&descSize=18&animation=twinkling" width="100%" alt="end4-nixos banner" />

<p>
  <a href="https://nixos.org/"><img src="https://img.shields.io/badge/NixOS-26.11%2B-5277C3?style=for-the-badge&logo=nixos&logoColor=white" alt="NixOS 26.11+" /></a>
  <a href="https://hyprland.org/"><img src="https://img.shields.io/badge/Hyprland-Lua%20Config-58E1FF?style=for-the-badge&logo=hyprland&logoColor=000000" alt="Hyprland" /></a>
  <img src="https://img.shields.io/badge/Vibes-Immaculate-EC4899?style=for-the-badge" alt="Vibes Immaculate" />
  <img src="https://img.shields.io/badge/Status-Alpha%20%F0%9F%9A%80-F59E0B?style=for-the-badge" alt="Alpha Software" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPL--3.0-10B981?style=for-the-badge" alt="License GPL-3.0" /></a>
</p>

<p>
  Unofficial NixOS integration for <b><a href="https://github.com/end-4/dots-hyprland">end-4 (illogical-impulse)</a></b> and the Quickshell-powered <b><a href="https://github.com/pctrade/end4-pC">end4-pC</a></b> fork!
</p>

<p>
  <a href="#-why-youll-love-it">✨ Highlights</a> •
  <a href="#-lets-get-you-set-up">🚀 Quick Start</a> •
  <a href="#-switch-your-vibe">🔄 Switch Variants</a> •
  <a href="#-clipboard-magic">📎 Clipboard</a> •
  <a href="#-troubleshooting">🛠️ Troubleshooting</a> •
  <a href="#-shoutouts">💜 Credits</a>
</p>

</div>

---

> [!WARNING]
> **Heads up — Alpha software! 🧪**
> Package builds, module evaluation, dotfile deployment, and Python initialization have been tested. A complete fresh graphical installation hasn't been validated yet, so give your existing configs a cozy backup before diving in!

---

## ✨ Why You'll Love It

Everything you need to enjoy **end-4** on NixOS without the manual setup headaches:

| | Feature | The Good Stuff |
| :---: | :--- | :--- |
| 🎭 | **Two Flavors, One Flake** | Original `end-4` **and** `end4-pC` support with persistent variant switching |
| 📌 | **Clean & Reproducible** | Pinned upstream sources through Nix flakes — zero bundled upstream source trees |
| 🧩 | **Drop-In Modules** | NixOS compatibility patches plus reusable **NixOS** and **Home Manager** modules |
| 🛡️ | **Config-Friendly** | Writable dotfile deployment that keeps your existing files safe and untouched |
| 🎨 | **Full Desktop Stack** | Quickshell with the required Qt & KDE modules, MicroTeX, and Breeze Plus |
| 🔤 | **Crisp Typography** | Text, icon, and Material Symbols fonts right in your user environment |
| 📋 | **Ready Clipboard** | Smooth clipboard history powered by `wl-clipboard`, `cliphist`, and `ydotool` |
| 🐍 | **Locked Python** | Python 3.12 environment with locked dependencies |

### 🎒 Before You Begin

Make sure you have:
- **NixOS 26.11** or newer (`x86_64-linux`)
- **Hyprland** with Lua configuration support
- **Home Manager** (NixOS module or standalone)
- **Nix flakes** enabled
- A user with `sudo` access

---

## 🚀 Let's Get You Set Up!

### 1️⃣ Turn On Nix Flakes

**On NixOS**, drop this into your system configuration and rebuild:

```nix
nix.settings.experimental-features = [ "nix-command" "flakes" ];
```

```bash
sudo nixos-rebuild switch
```

**On standalone Home Manager**, add this line to `~/.config/nix/nix.conf`:

```ini
experimental-features = nix-command flakes
```

### 2️⃣ Invite the Flake In

Open your `flake.nix` and add this inside your `inputs = { ... }` block:

```nix
inputs.end4 = {
  url = "github:devinty/end4-nixos";
};
```

Pass `inputs` along to your NixOS config via `specialArgs`:

```nix
nixosConfigurations.my-machine = nixpkgs.lib.nixosSystem {
  system = "x86_64-linux";
  specialArgs = { inherit inputs; };
  modules = [ ./configuration.nix ];
};
```

Using **Home Manager as a NixOS module**? Share `inputs` with `extraSpecialArgs` too:

```nix
home-manager = {
  extraSpecialArgs = { inherit inputs; };
  useGlobalPkgs = true;
  useUserPackages = true;
  users.your-username = import ./home.nix;
};
```

*(Swap `your-username` for your actual Linux username!)*

### 3️⃣ Wire Up the NixOS Module

In `configuration.nix`:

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

> [!NOTE]
> This handles the heavy lifting for you: shared system dependencies, MicroTeX, system fonts, desktop portals, services, and the hardware groups end-4 needs.

### 4️⃣ Wire Up Home Manager

In `home.nix`:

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

#### Pick Your Flavor

| Variant | What You Get |
| :---: | :--- |
| `original` | Original **end-4** only |
| `pc` | **end4-pC** only |
| `both` | Both variants! (**original** is selected initially) |

> [!TIP]
> `installDotfiles = true` only copies *missing* configurations into `~/.config` — your existing files stay right where they are. Prefer total manual control? Flip it to `false`!

### 5️⃣ Build & Switch 🎉

```bash
# NixOS + Home Manager module
sudo nixos-rebuild switch --flake .#my-machine

# Standalone Home Manager
home-manager switch --flake .#your-username
```

*(Use the exact attribute name from your own flake.)*

Grab a coffee or tea — the first switch downloads a fairly big dependency closure! Fonts are installed straight into your user environment, so standalone Home Manager setups get them too.

### 6️⃣ Wake Up Python 🐍

Run this **once** as your normal user after the first switch (needs internet access):

```bash
end4-setup-python
```

This sets up `~/.local/state/quickshell/.venv` and checks the locked Python dependencies.

> [!CAUTION]
> Keep `sudo` away from this one — do **not** run `end4-setup-python` as `root`!

### 7️⃣ Log Out, Log In, Enjoy! 🌟

Log out completely, log back in, and pick **Hyprland** from your session/display manager.

If icons or fonts look a little shy on first launch, rebuild once more and log out again so `fontconfig` picks up the new user fonts.

---

## 🔄 Switch Your Vibe Anytime

Flip between **original end-4** and **end4-pC** whenever the mood strikes — no dotfile reinstall needed!

```bash
end4-switch status     # See what's currently active
end4-switch original   # Switch to original end-4
end4-switch pc         # Switch to end4-pC
```

Just log out and back in to step into your new setup.

---

## 📎 Clipboard Magic

At Hyprland startup, the shell launches two `wl-paste --watch` processes that pipe text and image clipboard changes straight into `cliphist` and notify the shell. Home Manager brings `wl-copy`, `wl-paste`, `cliphist`, and `ydotool` along for the ride.

Want clipboard paste actions working too? Enable `ydotoold` in your NixOS config:

```nix
programs.ydotool.enable = true;
```

---

## 🧰 Handy Utilities & Updates

```bash
end4-install both      # Adds missing dotfiles (never overwrites or merges)
end4-setup-python      # Sets up & validates the Python 3.12 venv
end4-switch status     # Checks your active variant
end4-update            # Runs your configured system updater
```

You can customize the updater with the Home Manager option `programs.end4.updateCommand`.

### Keeping Everything Fresh

```bash
# NixOS + Home Manager module
nix flake update end4
sudo nixos-rebuild switch --flake .#my-machine

# Standalone Home Manager
nix flake update end4
home-manager switch --flake .#your-username
```

Take a quick peek at what changed and back up your configs before big updates.

<details>
<summary><b>🧪 Validation Commands (for builders & contributors)</b></summary>

<br>

From a checkout of this repository:

```bash
nix flake check -L
nix build -L .#end4-original
nix build -L .#end4-pC
nix build -L .#end4-install
nix build -L .#end4-fonts
nix build -L .#checks.x86_64-linux.home-manager
```

</details>

---

## 🛠️ Troubleshooting

<details>
<summary><b>🤔 Command not found after switching</b></summary>

Log out and back in! A shell opened before the switch may still be hanging onto an older `PATH`.

</details>

<details>
<summary><b>🔤 Fonts are still missing</b></summary>

Double-check that the module is imported by **Home Manager** (not just NixOS), then run:

```bash
fc-list | grep -E 'Google Sans Flex|Space Grotesk|Material Symbols'
```

</details>

<details>
<summary><b>📋 Clipboard history is empty</b></summary>

Check that all four tools are on your `PATH`, then restart Hyprland so the watchers spin back up:

```bash
command -v wl-copy wl-paste cliphist ydotoold
```

</details>

<details>
<summary><b>🐍 Python setup failed</b></summary>

Run `end4-setup-python` as your normal user (not `root`) and check your internet connection. Avoid poking around inside the generated virtual environment manually.

</details>

<details>
<summary><b>📁 My existing config wasn't changed</b></summary>

That's by design! The installer only adds missing files. Move or rename your existing config if you'd like a fresh copy dropped in.

</details>

---

## 🚧 Known Limitations

- Fresh graphical installation still needs more testing.
- Existing dotfiles are preserved, not merged or upgraded.
- Switching variants takes a new login session.
- Both variants share some settings and generated state.
- Automatic NixOS update counting isn't implemented yet.
- Python initialization needs internet access.
- Optional wallpaper upscaling requires extra packages.
- Custom Nixpkgs overrides aren't validated.

---

## 💜 Shoutouts & Credits

This is an independent community compatibility project — not an official distribution of either upstream repo. Huge thanks to the awesome people who built the pieces that make this shine:

- [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland)
- [pctrade/end4-pC](https://github.com/pctrade/end4-pC)
- [Quickshell](https://github.com/quickshell-mirror/quickshell)
- [MicroTeX](https://github.com/end-4/MicroTeX)
- [Breeze Plus](https://github.com/mjkim0727/breeze-plus)
- [Google Sans Flex](https://github.com/end-4/google-sans-flex)
- [Space Grotesk](https://github.com/google/fonts)
- All the wonderful NixOS and Home Manager contributors

Upstream revisions are pinned in `flake.lock`. Original copyrights and third-party licenses remain applicable.

---

<div align="center">

Licensed under **GPL-3.0** — see [LICENSE](LICENSE) for details.<br>
External dependencies retain their respective licenses.

<img src="https://capsule-render.vercel.app/api?type=waving&color=gradient&customColorList=6,11,20&height=120&section=footer" width="100%" alt="footer wave" />

</div>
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
