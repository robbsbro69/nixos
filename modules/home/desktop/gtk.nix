{pkgs, lib, ...}: {
  # Re-apply the saved light/dark mode after every rebuild. Home-Manager runs
  # activation as the user, so this writes the runtime GTK files and refreshes
  # dconf in the right $HOME.
  home.activation.applyGtkTheme = lib.hm.dag.entryAfter ["writeBoundary"] ''
    themeMode="dark"
    themeFile="$HOME/.config/quickshell/state/theme-mode"
    [ -r "$themeFile" ] && themeMode="$(cat "$themeFile" 2>/dev/null || echo dark)"
    if [ -x "$HOME/.config/scripts/theme.sh" ]; then
      "$HOME/.config/scripts/theme.sh" "$themeMode" >/dev/null 2>&1 || true
    fi
  '';

  gtk = {
    enable = true;
    theme = {
      name = "catppuccin-mocha-pink-standard";
      package = pkgs.catppuccin-gtk.override {
        accents = ["pink"];
        variant = "mocha";
      };
    };
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    font = {
      name = "JetBrainsMono Nerd Font";
      size = 11;
    };
  };

  home.packages = with pkgs; [
    adw-gtk3
    (catppuccin-gtk.override {
      accents = ["pink"];
      variant = "latte";
    })
  ];
}
