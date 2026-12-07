{pkgs, ...}: {
  home.packages = with pkgs; [
    eza
    fd
    yazi
    pywal
    zoxide
    figlet
    upower
    nitch
    alsa-utils
    fastfetch
    brightnessctl

    # windows exe support
    wineWow64Packages.stable
    winetricks
  ];
}
