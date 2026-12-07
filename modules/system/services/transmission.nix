{pkgs, lib, ...}: {
  services.transmission = {
    enable = true;
    package = pkgs.transmission_4;
    user = "alpha";
    group = "users";
    openRPCPort = false;
    settings = {
      download-dir = "/mnt/ssd/Downloads/complete";
      incomplete-dir = "/mnt/ssd/Downloads/incomplete";
      incomplete-dir-enabled = false;
      rpc-bind-address = "0.0.0.0";
      rpc-whitelist-enabled = true;
      rpc-whitelist = "127.0.0.1,192.168.*.*,100.106.32.27";
      rpc-host-whitelist-enabled = false;

      # new: stop seeding, so Radarr/Sonarr can remove finished torrents
      ratio-limit = 1.0;
      ratio-limit-enabled = true;
      idle-seeding-limit = 30;
      idle-seeding-limit-enabled = true;
      # No global download cap; Jarvis throttle profiles are all 0.
      speed-limit-down-enabled = false;
      speed-limit-down = 0;
      speed-limit-up-enabled = true;
      speed-limit-up = 300;
      peer-limit-global = 100;
      peer-limit-per-torrent = 30;
      download-queue-size = 2;
    };
  };

  # don't start before the SSD is mounted
  systemd.services.transmission.unitConfig.RequiresMountsFor = ["/mnt/ssd"];
  systemd.services.transmission.serviceConfig.Restart = "on-failure";
  systemd.services.transmission.serviceConfig.BindPaths = ["/home/alpha/Videos/Downloads"];
}
