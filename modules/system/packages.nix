{
  pkgs,
  reel,
  ...
}: {
  environment.systemPackages = with pkgs; [
    # core utils
    git
    wget
    xdg-utils

    # wayland / display
    slurp
    xwayland
    gammastep
    wlr-randr
    wl-clipboard

    # audio / media
    pavucontrol

    # monitor brightness (DDC/CI)
    ddcutil

    # file management
    gvfs
    libmtp
    usbutils
    thunar
    tumbler
    thunar-volman
    thunar-archive-plugin
    podman-compose

    # jellyfin stack
    jellyfin
    jellyfin-web
    jellyfin-ffmpeg

    # terminal
    kitty

    # android
    android-tools

    # qt / gtk
    qt6.qt5compat
    qt6.qtimageformats
    (pkgs.catppuccin-sddm.override {
      flavor = "mocha";
      accent = "pink";
      font = "JetBrainsMono Nerd Font";
      fontSize = "10";
    })

    # python (for scripts / quickshell servers)
    (python3.withPackages (ps:
      with ps; [
        dbus-python
        pygobject3
        flask
        requests
      ]))

    reel.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
