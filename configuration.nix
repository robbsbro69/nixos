{
  pkgs,
  pkgs-unstable,
  ...
}: {
  imports =
    [
      ./hardware-configuration.nix
      ./modules/system/boot
      ./modules/system/hardware
      ./modules/system/display
      ./modules/system/networking
      ./modules/system/services
      ./modules/system/fonts.nix
      ./modules/system/nix.nix
      ./modules/system/security.nix
      ./modules/system/users.nix
      ./modules/system/packages.nix
    ]
    ++ (
      # private extras (not in this repo) - loaded only if present; needs --impure.
      # Fail loudly instead of silently dropping them: pure evaluation can't see this
      # path, so a rebuild without --impure would otherwise strip private services
      # (netmon, nfs, adguard, ...) without warning.
      let
        priv = /home/alpha/nixos-private;
      in
        if builtins.pathExists (priv + "/default.nix")
        then [priv]
        else throw ''
          Private modules at ${toString priv} were not loaded.
          Rebuild with --impure (the `nrs` alias), e.g.
            sudo nixos-rebuild switch --impure --flake ~/nixos-dotfiles#nixos
          If this machine has no ~/nixos-private, remove that import from configuration.nix.
        ''
    );

  nixpkgs.config.allowUnfree = true;

  boot.loader = {
    systemd-boot = {
        enable = true;
        configurationLimit = 10;
    };
    
    efi.canTouchEfiVariables = true;
  };

  system.stateVersion = "26.05";
}
