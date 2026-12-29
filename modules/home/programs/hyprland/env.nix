{ ... }:
let
  mkEnv = name: value: {
    _args = [
      name
      value
    ];
  };
in
{
  wayland.windowManager.hyprland.settings = {
    env = [
      (mkEnv "NIXOS_OZONE_WL" "1")
      (mkEnv "NIXPKGS_ALLOW_UNFREE" "1")
      (mkEnv "XDG_CURRENT_DESKTOP" "Hyprland")
      (mkEnv "XDG_SESSION_TYPE" "wayland")
      (mkEnv "XDG_SESSION_DESKTOP" "Hyprland")
      (mkEnv "GDK_BACKEND" "wayland,x11")
      (mkEnv "CLUTTER_BACKEND" "wayland")
      (mkEnv "QT_QPA_PLATFORM" "wayland;xcb")
      (mkEnv "QT_WAYLAND_DISABLE_WINDOWDECORATION" "1")
      (mkEnv "QT_AUTO_SCREEN_SCALE_FACTOR" "1")
      (mkEnv "SDL_VIDEODRIVER" "x11")
      (mkEnv "MOZ_ENABLE_WAYLAND" "1")
      # This is to make electron apps start in wayland
      (mkEnv "ELECTRON_OZONE_PLATFORM_HINT" "wayland")
      # Disabling this by default as it can result in inop cfg
      # Added card2 in case this gets enabled. For better coverage
      # This is mostly needed by Hybrid laptops.
      # but if you have multiple discrete GPUs this will set order
      # (mkEnv "AQ_DRM_DEVICES" "/dev/dri/card0:/dev/dri/card1:/dev/dri/card2")
      (mkEnv "GDK_SCALE" "1")
      (mkEnv "QT_SCALE_FACTOR" "1")
      (mkEnv "EDITOR" "nvim")
      # Set terminal and xdg_terminal_emulator to kitty
      # To provent yazi from starting xterm when run from rofi menu
      # You can set to your preferred terminal if you like
      # ToDo: Pull default terminal from config
      (mkEnv "TERMINAL" "kitty")
      (mkEnv "XDG_TERMINAL_EMULATOR" "kitty")
    ];
  };
}
