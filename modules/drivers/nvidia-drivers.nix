{
  config,
  pkgs,
  ...
}: {
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      nvidia-vaapi-driver
    ];
  };

  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia = {
    # Modesetting is required for Wayland compositors (Hyprland).
    modesetting.enable = true;
    # Helps prevent VRAM corruption on suspend/resume with Wayland.
    powerManagement.enable = true;
    # Fine-grained power management only works in hybrid (PRIME offload) mode,
    # not when the BIOS MUX is set to discrete GPU only.
    powerManagement.finegrained = false;
    # Recommended for Turing/Ampere+ (RTX 3050 Mobile is GA107BM / Ampere).
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    NVD_BACKEND = "direct";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
  };
}


