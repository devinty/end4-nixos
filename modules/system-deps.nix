
{ pkgs, ... }:

{
  # ── System services ──────────────────────

  security.polkit.enable = true;

  services = {
    upower.enable = true;
    gnome.gnome-keyring.enable = true;

    pipewire.wireplumber.enable = true;

    geoclue2 = {
      enable = true;
      enableDemoAgent = true;
    };
  };

  # ── Hardware access ──────────────────────

  hardware.i2c.enable = true;

  boot.kernelModules = [
    "uinput"
  ];

  programs = {
    ydotool.enable = true;
    hyprlock.enable = true;
  };


  # ── Desktop portals ──────────────────────

  xdg.portal = {
    enable = true;

    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      kdePackages.xdg-desktop-portal-kde
    ];
  };

  # ── System utilities ──────────────────────

  environment.systemPackages = with pkgs; [
    # Hardware
    brightnessctl
    ddcutil

    # Authentication

    # Desktop integration
    libnotify
    libdbusmenu-gtk3
    glib
    gsettings-desktop-schemas
    xdg-user-dirs

    # KDE utilities
    kdePackages.kconfig
    kdePackages.kcmutils
  ];

  # ── Fonts ────────────────────────────────

  fonts = {
    fontconfig.enable = true;

    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      material-symbols
      rubik
      readexpro
      twemoji-color-font
      noto-fonts
    ];
  };
}
