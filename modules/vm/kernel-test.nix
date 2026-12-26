# Independent ALPHA kernel development VM.
# Does not import or modify the daily laptop kernel configuration.

{pkgs, ...}: let
  alphaKernel = pkgs.linuxPackages.kernel.override {
  kernelPatches = [
  {
    name = "alpha-custom-kernel-banner";
    patch = ../../patches/kernel/0001-alpha-custom-kernel-banner.patch;
  }
  {
    name = "alpha-debug-parameter";
    patch = ../../patches/kernel/0002-alpha-debug-parameter.patch;
  }
];
  };
in {
  boot.kernelPackages = pkgs.linuxPackagesFor alphaKernel;

  system.stateVersion = "26.05";
  networking.hostName = "alpha-kernel-lab";
boot.kernelParams = [
  "alpha.debug=1"
];
  boot.consoleLogLevel = 7;

  users.users.root.initialPassword = "root";

  virtualisation.vmVariant = {
    virtualisation = {
      memorySize = 3072;
      cores = 4;
      graphics = false;
      diskImage = null;
    };
  };
}
