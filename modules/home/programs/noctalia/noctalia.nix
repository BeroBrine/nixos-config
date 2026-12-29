{ config, ... }:
{
  programs.noctalia = {
    enable = true;
    systemd.enable = true;
    settings = {
      bar.position = "bottom";
      wallpaper = {
        enabled = true;
        directory = "${config.home.homeDirectory}/Pictures/Wallpapers";
      };
    };
  };
}
