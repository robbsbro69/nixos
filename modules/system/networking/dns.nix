{...}: {
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSSEC = "false";
      DNSOverTLS = "false";
      FallbackDNS = ["1.1.1.1"];
    };
  };
}
