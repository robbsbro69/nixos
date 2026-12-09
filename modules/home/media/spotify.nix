{
  pkgs,
  spicetify-nix,
  ...
}: let
  spicePkgs = spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
in {
  imports = [
    spicetify-nix.homeManagerModules.default
  ];

  programs.spicetify = {
    enable = true;
    enabledExtensions = with spicePkgs.extensions; [
      adblock
      hidePodcasts
      shuffle
    ];
    theme = spicePkgs.themes.catppuccin;
    colorScheme = "mocha";
  };

  xdg.desktopEntries.spotify = {
    name = "Spotify";
    exec = "/home/alpha/.config/scripts/spotify-ensure.sh %U";
    icon = "spotify-client";
    terminal = false;
    categories = ["Audio" "Music"];
  };
}
