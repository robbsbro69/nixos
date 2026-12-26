{
  pkgs,
  quickshell,
  ...
}: {
  home.packages = with pkgs; [
    imv
    vips
    imagemagick
    evince
    readest
    vesktop
    telegram-desktop
    transmission_4-gtk
    video-downloader
    (pkgs.callPackage ../../../pkgs/pomodoro-bomb {})
    quickshell.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  xdg.desktopEntries.feather = {
    name = "Feather";
    genericName = "Monero Wallet";
    comment = "Monero wallet";
    exec = "/home/alpha/.local/bin/feather %u";
    icon = "feather";
    terminal = false;
    categories = ["Finance" "Office"];
    mimeType = ["x-scheme-handler/monero"];
  };
}
