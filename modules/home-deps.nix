
{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Essential runtime
    bash
    fish
    kitty
    foot
    git
    gh
    curl
    wget
    python3
    coreutils
    findutils
    gnugrep
    gnused
    gawk
    which
    procps
    psmisc
    util-linux
    fontconfig
    libnotify
    dbus
    wl-clipboard
    ripgrep
    ydotool

    # Audio and media
    cava
    lxqt.pavucontrol-qt
    playerctl
    easyeffects

    # Core utilities
    bc
    cliphist
    cmake
    jq
    rsync
    yq-go
    inetutils

    # Hyprland utilities
    hypridle
    hyprpicker
    hyprsunset
    hyprshot

    # Screenshots and recording
    grim
    slurp
    swappy
    tesseract
    wf-recorder

    # KDE integration
    kdePackages.bluedevil
    kdePackages.plasma-nm
    kdePackages.systemsettings
    kdePackages.kdialog
    kdePackages.plasma-workspace

    # Themes and appearance
    adw-gtk3
    bibata-cursors
    kdePackages.breeze
    kdePackages.breeze-icons
    darkly
    matugen

    # Shell utilities
    eza
    fuzzel
    wlogout
    wtype

    # Quickshell features
    imagemagick
    libqalculate
    songrec
    translate-shell

    # Python environment
    uv
    pkg-config

    # Python and GTK libraries
    gtk4
    libadwaita
    libsoup_3
    libportal-gtk4
    gobject-introspection

    # Secret storage
    libsecret

    # Icon themes
    hicolor-icon-theme
    adwaita-icon-theme

    # Fonts (also installed system-wide via system-deps.nix; duplicated here
    # so Home Manager users get them without needing system rebuild)
    nerd-fonts.jetbrains-mono
    material-symbols
    rubik
    readexpro
    twemoji-color-font
    noto-fonts

    # Qt integration
    kdePackages.plasma-integration
    kdePackages.qtstyleplugin-kvantum

    # Applications
    kdePackages.konsole
    mpv

    # Video wallpapers
    mpvpaper
    ffmpeg

    # System monitoring
    fastfetch
    btop
  ];
}
