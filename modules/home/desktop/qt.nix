{pkgs, ...}: {
  qt = {
    enable = true;
    # Let the GTK platform theme pick up the current GTK theme (Latte/Mocha)
    # instead of pinning a dark Qt style override.
    platformTheme.name = "gtk3";
  };

  home.packages = with pkgs; [
    qt6.qt5compat
    qt6.qtimageformats
  ];
}
