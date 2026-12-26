{pkgs, ...}: let
  # Held at Linux 6.18.66 even after the 26.11 upgrade. Build it with 26.11's
  # own kernel expression so its modules output includes `modules.cer`.
  kernel = pkgs.linux_6_18.override {
    argsOverride = {
      version = "6.18.66";
      modDirVersion = "6.18.66";
      src = pkgs.fetchurl {
        url = "mirror://kernel/linux/kernel/v6.x/linux-6.18.66.tar.xz";
        hash = "sha256-7CC0q8yrVsBlauk6qGnWULNDbttqiM9Ve2b7RJEYEak=";
      };
    };
  };
in {
  boot.kernelPackages = pkgs.linuxPackagesFor kernel;
  boot.blacklistedKernelModules = ["nouveau"];
  boot.kernelModules = ["kvm-amd"];
  #  boot.kernelPatches = [
  #    {
  #      name = "Bluetooth: btmtk: accept too short WMT FUNC_CTRL events";
  #      patch = pkgs.fetchurl {
  #        url = "https://git.kernel.org/pub/scm/linux/kernel/git/bluetooth/bluetooth-next.git/patch/?id=162b1adeb057d28ad84fd8a03f3c50cf08db5c62";
  #        hash = "sha256-ij0hQmC0U++AdXWQy6nycnDe6z4yaMoQIrSiLal5DHc=";
  #      };
  #    }
  #  ];
}
