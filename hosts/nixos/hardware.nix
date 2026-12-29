# Hardware configuration for Lenovo Legion 5 15IMH6 (82NL).
# Generated from /mnt using `nixos-generate-config --root /mnt --show-hardware-config`.
{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ahci"
    "nvme"
    "usb_storage"
    "usbhid"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ "kvm-intel" ];
  boot.extraModulePackages = [ ];
  boot.supportedFilesystems = [ "ntfs" ];

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/49b8ea94-5cc0-45fe-8b5f-6f662779e8ca";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/1287-DB43";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  # Secondary HDD (sda1: 676.3G ext4)
  fileSystems."/home/abhishek/hdd" = {
    device = "/dev/disk/by-uuid/997574f6-33c4-45e1-8e81-e926f6a723cf";
    fsType = "ext4";
    options = [
      "nofail"
      "noatime"
    ];
  };

  # Secondary HDD (sda2: 255.2G NTFS "New Volume")
  fileSystems."/home/abhishek/windows-data" = {
    device = "/dev/disk/by-uuid/28F8E658F8E623B2";
    fsType = "ntfs3";
    options = [
      "nofail"
      "rw"
      "uid=1000"
      "gid=100"
      "dmask=022"
      "fmask=133"
      "windows_names"
      "noatime"
    ];
  };

  swapDevices = [
    { device = "/dev/disk/by-uuid/9cc24c7d-9635-484f-b995-974e4a4619ce"; }
  ];

  networking.useDHCP = lib.mkDefault true;

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
}
