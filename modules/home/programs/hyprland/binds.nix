{
  hostname,
  lib,
  pkgs,
  ...
}:
let
  inherit (import ../../../../hosts/${hostname}/variables.nix)
    browser
    terminal
    fileManager
    mainMod
    ;

  # Elite Wayland Dynamic Focus Brightness Hook
  dynamicBrightness = pkgs.writeShellScriptBin "dynamic-brightness" ''
    # Interrogate Hyprland for the monitor hosting the active workspace
    ACTIVE_MONITOR=$(${pkgs.hyprland}/bin/hyprctl -j activeworkspace | ${pkgs.jq}/bin/jq -r '.monitor')

    if [ "$ACTIVE_MONITOR" = "eDP-1" ]; then
      # Focused on internal laptop screen -> Backlight controller
      if [ "$1" = "up" ]; then
        ${pkgs.brightnessctl}/bin/brightnessctl set 5%+
      else
        ${pkgs.brightnessctl}/bin/brightnessctl set 5%-
      fi
    else
      # Focused on External Display -> DDC/CI Hardware I2C Pulse (VCP 10)
      if [ "$1" = "up" ]; then
        ${pkgs.ddcutil}/bin/ddcutil setvcp 10 + 5 --noverify
      else
        ${pkgs.ddcutil}/bin/ddcutil setvcp 10 - 5 --noverify
      fi
    fi
  '';

  # Avoid repeated modifier key when mainMod is "Alt"
  secondaryMod = if lib.toLower mainMod == "alt" then "SUPER" else "ALT";

  lua = lib.generators.mkLuaInline;
  execCmd = cmd: "hl.dsp.exec_cmd(${lib.generators.toLua { } cmd})";

  bindMod = key: dsp: {
    _args = [
      (lua ''modifier .. " + ${key}"'')
      (lua dsp)
    ];
  };

  bindModOpts = key: dsp: opts: {
    _args = [
      (lua ''modifier .. " + ${key}"'')
      (lua dsp)
      opts
    ];
  };

  bindKey = keys: dsp: opts: {
    _args = [
      keys
      (lua dsp)
      opts
    ];
  };

  workspaceNumbers = builtins.genList (i: i + 1) 10;
  workspaceKey = i: toString (lib.mod i 10);

  toggleAllFloatFn = ''
    function()
      local ws = hl.get_active_workspace()
      if not ws then return end
      local wins = ws:get_windows()
      local anyTiled = false
      for _, w in ipairs(wins) do
        if not w.floating then
          anyTiled = true
          break
        end
      end
      local action = anyTiled and "set" or "unset"
      for _, w in ipairs(wins) do
        hl.dispatch(hl.dsp.window.float({ action = action, window = w }))
      end
    end
  '';
in
{
  # Inject the derivation into your active Home Manager session
  home.packages = [ dynamicBrightness ];

  wayland.windowManager.hyprland.settings = {
    modifier._var = mainMod;

    bind = [
      # -----------------------------------------------------
      # Standard Keybindings
      # -----------------------------------------------------
      (bindMod "SPACE" (execCmd "noctalia msg panel-toggle launcher"))
      (bindMod "SHIFT + L" (execCmd "noctalia msg session lock"))
      (bindMod "SHIFT + V" (execCmd "noctalia msg panel-toggle clipboard"))
      (bindMod "SHIFT + S" (execCmd "noctalia msg screenshot-region"))
      (bindMod "SHIFT + E" (execCmd "noctalia msg panel-toggle emoji"))

      (bindMod "SHIFT + down" (execCmd "brightnessctl --device='platform::kbd_backlight' set 10%-"))
      (bindMod "SHIFT + up" (execCmd "brightnessctl --device='platform::kbd_backlight' set 10%+"))

      # Apps
      (bindMod "Return" (execCmd "uwsm app -- ${terminal}"))
      (bindMod "B" (execCmd "uwsm app -- ${browser}"))
      (bindMod "E" (execCmd "uwsm app -- ${fileManager}"))
      (bindMod "D" (execCmd "uwsm app -- discord"))
      (bindMod "O" (execCmd "uwsm app -- obs"))
      (bindMod "C" (execCmd "hyprpicker -a"))
      (bindMod "G" (execCmd "uwsm app -- gimp"))
      (bindMod "T" (execCmd "pypr toggle term"))
      (bindMod "M" (execCmd "pavucontrol"))
      (bindMod "W" (execCmd "noctalia msg panel-toggle wallpaper"))

      # Window Management
      (bindMod "Q" "hl.dsp.window.close()")
      (bindMod "P" "hl.dsp.window.pseudo()")
      (bindMod "V" (execCmd "cliphist list | rofi -dmenu | cliphist decode | wl-copy"))
      (bindMod "SHIFT + I" ''hl.dsp.layout("togglesplit")'')
      (bindMod "F" ''hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })'')
      (bindMod "SHIFT + F" ''hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })'')
      (bindMod "CONTROL + F" ''hl.dsp.window.float({ action = "toggle" })'')
      (bindMod "${secondaryMod} + F" toggleAllFloatFn)
      (bindMod "SHIFT + C" "hl.dsp.exit()")

      # Focus and Movement
      (bindMod "h" ''hl.dsp.focus({ direction = "left" })'')
      (bindMod "l" ''hl.dsp.focus({ direction = "right" })'')
      (bindMod "k" ''hl.dsp.focus({ direction = "up" })'')
      (bindMod "j" ''hl.dsp.focus({ direction = "down" })'')
      (bindMod "SHIFT + h" ''hl.dsp.window.swap({ direction = "left" })'')
      (bindMod "SHIFT + l" ''hl.dsp.window.swap({ direction = "right" })'')
      (bindMod "SHIFT + k" ''hl.dsp.window.swap({ direction = "up" })'')
      (bindMod "SHIFT + j" ''hl.dsp.window.swap({ direction = "down" })'')

      (bindMod "SHIFT + left" ''hl.dsp.window.move({ direction = "left" })'')
      (bindMod "SHIFT + right" ''hl.dsp.window.move({ direction = "right" })'')
      (bindMod "SHIFT + up" ''hl.dsp.window.move({ direction = "up" })'')
      (bindMod "SHIFT + down" ''hl.dsp.window.move({ direction = "down" })'')

      (bindMod "${secondaryMod} + left" ''hl.dsp.window.swap({ direction = "left" })'')
      (bindMod "${secondaryMod} + right" ''hl.dsp.window.swap({ direction = "right" })'')
      (bindMod "${secondaryMod} + up" ''hl.dsp.window.swap({ direction = "up" })'')
      (bindMod "${secondaryMod} + down" ''hl.dsp.window.swap({ direction = "down" })'')

      # Workspaces
      (bindMod "SHIFT + SPACE" ''hl.dsp.window.move({ workspace = "special" })'')
    ]
    ++ map (i: bindMod (workspaceKey i) "hl.dsp.focus({ workspace = ${toString i} })") workspaceNumbers
    ++ map (i: bindMod "SHIFT + ${workspaceKey i}" "hl.dsp.window.move({ workspace = ${toString i} })") workspaceNumbers
    ++ [
      (bindMod "CONTROL + right" ''hl.dsp.focus({ workspace = "e+1" })'')
      (bindMod "CONTROL + left" ''hl.dsp.focus({ workspace = "e-1" })'')
      (bindMod "mouse_down" ''hl.dsp.focus({ workspace = "e+1" })'')
      (bindMod "mouse_up" ''hl.dsp.focus({ workspace = "e-1" })'')
      {
        _args = [
          "ALT + Tab"
          (lua ''
            function()
              hl.dispatch(hl.dsp.window.cycle_next())
              hl.dispatch(hl.dsp.window.bring_to_top())
            end
          '')
        ];
      }

      # -----------------------------------------------------
      # Media & Dynamic Brightness Hook (Repeatable while held)
      # -----------------------------------------------------
      (bindKey "XF86AudioRaiseVolume" (execCmd "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+") {
        locked = true;
        repeating = true;
      })
      (bindKey "XF86AudioLowerVolume" (execCmd "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-") {
        locked = true;
        repeating = true;
      })
      (bindKey "XF86AudioMute" (execCmd "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle") {
        locked = true;
        repeating = true;
      })
      (bindKey "XF86MonBrightnessDown" (execCmd "dynamic-brightness down") {
        locked = true;
        repeating = true;
      })
      (bindKey "XF86MonBrightnessUp" (execCmd "dynamic-brightness up") {
        locked = true;
        repeating = true;
      })

      # -----------------------------------------------------
      # Media Controls & Lid Switch (Locked)
      # -----------------------------------------------------
      (bindKey "XF86AudioPlay" (execCmd "playerctl play-pause") { locked = true; })
      (bindKey "XF86AudioPause" (execCmd "playerctl play-pause") { locked = true; })
      (bindKey "XF86AudioNext" (execCmd "playerctl next") { locked = true; })
      (bindKey "XF86AudioPrev" (execCmd "playerctl previous") { locked = true; })
      (bindKey "switch:on:Lid Switch" (execCmd "noctalia msg session lock") { locked = true; })

      # -----------------------------------------------------
      # Mouse Binds
      # -----------------------------------------------------
      (bindModOpts "mouse:272" "hl.dsp.window.drag()" { mouse = true; })
      (bindModOpts "mouse:273" "hl.dsp.window.resize()" { mouse = true; })
    ];
  };
}
