{config, ...}: let
  dotfiles = "${config.home.homeDirectory}/nixos-dotfiles/config";
  create_symlink = path: config.lib.file.mkOutOfStoreSymlink path;
  configs = {
    wal = "wal";
    mpv = "mpv";
    cava = "cava";
    nvim = "nvim";
    hypr = "hypr";
    yazi = "yazi";
    rmpc = "rmpc";
    kitty = "kitty";
    vesktop = "vesktop";
    scripts = "scripts";
    starship = "starship";
    fastfetch = "fastfetch";
    quickshell = "quickshell";
    zed = "zed";
  };
in {
  xdg.configFile =
    (builtins.mapAttrs
      (name: subpath: {
        source = create_symlink "${dotfiles}/${subpath}";
        recursive = true;
      })
      configs)
    // {
      "opencode/tui.json".source = create_symlink "${dotfiles}/opencode/tui.json";
      "gtk-3.0/gtk.css".enable = false;
      "gtk-4.0/gtk.css".enable = false;
      # theme.sh owns these at runtime so light/dark actually applies
      "gtk-3.0/settings.ini".enable = false;
      "gtk-4.0/settings.ini".enable = false;
      "hypr/.luarc.json".enable = false;
    };
  home.file.".config/zen/1lwlu2d4.Default Profile/chrome" = {
    source = create_symlink "${dotfiles}/zen/chrome";
    recursive = true;
  };
  home.file.".config/zen/1lwlu2d4.Default Profile/user.js" = {
    source = create_symlink "${dotfiles}/zen/user.js";
  };
}
