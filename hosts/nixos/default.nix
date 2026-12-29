{
  imports = [
    ./hardware.nix
    ./nixos.nix
    ./system.nix
    # Discrete GPU only (BIOS MUX currently exposes only the NVIDIA RTX 3050 Mobile).
    # If you switch the BIOS MUX to Hybrid/Dynamic mode, also import intel-drivers.nix.
    ../../modules/drivers/nvidia-drivers.nix
  ];
}
