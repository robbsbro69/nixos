{pkgs, ...}: {
  # color-scheme / gtk-theme are owned by config/scripts/theme.sh at runtime so
  # the Quickshell light/dark toggle is not reset on every rebuild.
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      cursor-theme = "Adwaita";
      cursor-size = 24;
    };
  };

  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    hyprcursor.enable = true;
    hyprcursor.size = 24;
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
  };
}
