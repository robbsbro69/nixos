{pkgs, config, ...}: let
  home = config.home.homeDirectory;
in {
  # Sampler: headset battery % + playback state, every 2 min.
  #   ~/.local/state/headphone-battery/ledger.tsv  (on change + 10 min heartbeat)
  #   ~/.local/state/headphone-battery/now.json    (bar block)
  systemd.user.services.headphone-battery = {
    Unit.Description = "Sample paired Bluetooth device batteries";
    Service = {
      Type = "oneshot";
      ExecStart = "${home}/.config/scripts/headphone-battery-sample.sh";
    };
  };
  systemd.user.timers.headphone-battery = {
    Unit.Description = "Sample paired Bluetooth device batteries every 2 min";
    Timer = {
      OnBootSec = "2min";
      OnUnitActiveSec = "2min";
      AccuracySec = "10s";
      Persistent = true;
    };
    Install.WantedBy = ["timers.target"];
  };

  # Endurance report: cycles, %/h, projected full-charge runtime, health trend.
  home.packages = [
    (pkgs.writeShellScriptBin "headphone-battery" ''
      exec ${pkgs.python3}/bin/python3 "${home}/.config/scripts/headphone-battery-report.py" "$@"
    '')
  ];
}
