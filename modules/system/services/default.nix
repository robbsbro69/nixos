{...}: {
  imports = [
    ./audio.nix
    ./display-manager.nix
    ./jellyfin.nix
    ./media.nix
    ./misc.nix
    ./udev.nix
    ./tailscale.nix
    ./vnstat.nix
  ];
}
