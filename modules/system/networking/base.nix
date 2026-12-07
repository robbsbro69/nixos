{...}: {
  networking.hostName = "nixos";
  networking.networkmanager = {
    enable = true;
    dns = "systemd-resolved";
    wifi.powersave = false;
  };

  # mt7921e can wedge ("associated but no traffic") with PCIe ASPM enabled
  boot.extraModprobeConfig = "options mt7921e disable_aspm=1";
  networking.nameservers = [];
  networking.extraHosts = ''
    192.168.254.240 hub.home jarvis.home adguard.home grafana.home prometheus.home status.home logs.home photos.home radarr.home sonarr.home prowlarr.home bazarr.home jellyfin.home transmission.home
  '';
  time.timeZone = "Asia/Kathmandu";
  networking.firewall.allowedTCPPorts = [51413];
  networking.firewall.allowedUDPPorts = [51413 5353];
}
