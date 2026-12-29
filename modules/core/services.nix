{ pkgs, ... }:
{
  services = {

    postgresql = {
      enable = false;
      package = pkgs.postgresql;
      ensureDatabases = [
        "sabi"
        "abhishek"
      ];
      ensureUsers = [
        {
          name = "abhishek";
          ensureDBOwnership = true;
          ensureClauses = {
            superuser = true;
          };
        }
      ];

      authentication = pkgs.lib.mkOverride 10 ''
        local   all             all                                     trust
        host    all             all             127.0.0.1/32            trust
        host    all             all             ::1/128                 trust
      '';
    };

    pipewire = {
      enable = true;
      alsa = {
        enable = true;
        support32Bit = true;
      };
      jack.enable = true;
      pulse.enable = true;
    };

    libinput = {
      enable = true;
      touchpad = {
        disableWhileTyping = true;
        scrollMethod = "twofinger";
        naturalScrolling = true;
        clickMethod = "clickfinger";
        sendEventsMode = "enabled";
      };
    };

    fstrim.enable = true;
    gvfs.enable = true;
    openssh.enable = true;
    tailscale.enable = true;
    blueman.enable = true;
    tumbler.enable = true;
    gnome.gnome-keyring.enable = true;
    upower.enable = true;

    power-profiles-daemon.enable = true;

    smartd = {
      enable = true;
      autodetect = true;
    };

    udev.extraRules = ''
      # I2C permissions for user access (e.g., for ddcutil or light)
      KERNEL=="i2c-[0-9]*", GROUP="i2c", MODE="0660"

      # Optional: Lenovo Legion battery conservation mode (caps charge at ~60%)
      # SUBSYSTEM=="power_supply", KERNEL=="BAT0", ATTR{charge_types}="Long_Life"
    '';
  };

  powerManagement.powertop.enable = true;

}
