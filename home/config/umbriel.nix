{
  # Noctalia writes this file when applying a theme.
  include.optional.files = [ "noctalia.toml" ];

  appearance = {
    blur = {
      radius = 3;
    };
  };
  input = {
    keyboard = {
      layout = "us,ru";
      options = "ctrl:nocaps";
      numlock_toggle = true;
    };
  };
  keybinds = {
    "Mod+Return" = {
      action = "spawn kitty -1";
      repeat = false;
    };
    "Mod" = "unbind";
    "Mod+D" = "spawn noctalia msg panel-toggle launcher";
    "Mod+E" = "spawn luciole";
    "Print" = "spawn flameshot gui";
    "Mod+C" = {
      action = "window-close";
      repeat = false;
    };
    "Mod+Escape" = "unbind";
    "Mod+Shift+Escape" = {
      action = "shortcuts-inhibit-toggle";
      allow_when_inhibited = true;
      repeat = false;
    };
    "XF86AudioRaiseVolume" = {
      action = "spawn noctalia msg volume-up";
      allow_when_locked = true;
    };
    "XF86AudioLowerVolume" = {
      action = "spawn noctalia msg volume-down";
      allow_when_locked = true;
    };
    "XF86AudioMute" = {
      action = "spawn noctalia msg volume-mute";
      allow_when_locked = true;
      repeat = false;
    };
    "XF86AudioMicMute" = {
      action = "spawn wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
      allow_when_locked = true;
    };
    "XF86AudioPause" = {
      action = "spawn playerctl play-pause";
      allow_when_locked = true;
      repeat = false;
    };
    "XF86AudioPlay" = {
      action = "spawn playerctl play-pause";
      allow_when_locked = true;
      repeat = false;
    };
    "XF86AudioNext" = {
      action = "spawn playerctl next";
      repeat = false;
      allow_when_locked = true;
    };
    "XF86AudioPrev" = {
      action = "spawn playerctl previous";
      repeat = false;
      allow_when_locked = true;
    };
    "XF86MonBrightnessUp" = {
      action = "spawn noctalia msg brightness-up";
      allow_when_locked = true;
    };
    "XF86MonBrightnessDown" = {
      action = "spawn noctalia msg brightness-down";
      allow_when_locked = true;
    };
    "Mod+Left" = "window-focus-left";
    "Mod+Down" = "window-focus-down";
    "Mod+Up" = "window-focus-up";
    "Mod+Right" = "window-focus-right";
    "Mod+H" = "window-focus-left";
    "Mod+J" = "window-focus-down";
    "Mod+K" = "window-focus-up";
    "Mod+L" = "window-focus-right";
    "Mod+F1" = "window-focus-next";
    "Mod+Shift+Left" = "column-move-left";
    "Mod+Shift+Down" = "window-move-down";
    "Mod+Shift+Up" = "window-move-up";
    "Mod+Shift+Right" = "column-move-right";
    "Mod+Shift+H" = "column-move-left";
    "Mod+Shift+J" = "window-move-down";
    "Mod+Shift+K" = "window-move-up";
    "Mod+Shift+L" = "column-move-right";
    "Mod+V" = {
      action = "window-toggle-floating";
      repeat = false;
    };
    "Mod+Shift+T" = {
      action = "window-focus-switch-floating";
      repeat = false;
    };
    "Mod+P" = {
      action = "window-toggle-pinned";
      repeat = false;
    };
    "Mod+M" = {
      action = "spawn zenity --question --title='End session' --text='Exit Umbriel?' && umbriel msg session-quit";
      repeat = false;
    };
    "Mod+Shift+F" = {
      action = "window-toggle-fullscreen";
      repeat = false;
    };
    "Mod+Ctrl+F" = {
      action = "window-toggle-maximize";
      repeat = false;
    };
    "Mod+Alt+F" = {
      action = "window-toggle-windowed-fullscreen";
      repeat = false;
    };
    "Mod+R" = "window-cycle-primary-extent";
    "Mod+Shift+R" = "window-cycle-primary-extent-back";
    "Mod+Minus" = "window-modify-primary-extent -0.02";
    "Mod+Equal" = "window-modify-primary-extent +0.02";
    "Mod+Ctrl+Minus" = "window-modify-secondary-extent -0.02";
    "Mod+Ctrl+Equal" = "window-modify-secondary-extent +0.02";
    "Mod+Comma" = "window-consume-left";
    "Mod+Period" = "window-consume-right";
    "Mod+Ctrl+Comma" = "window-consume-from-left";
    "Mod+Ctrl+Period" = "window-consume-from-right";
    "Mod+W" = {
      action = "column-toggle-tabbed";
      repeat = false;
    };
    "Mod+Alt+Right" = "column-focus-tab-next";
    "Mod+Alt+Left" = "column-focus-tab-previous";
    # Mod + left/right drag already moves/resizes windows in Umbriel.
    "Mod+WheelUp" = "workspace-previous";
    "Mod+WheelDown" = "workspace-next";
    "Mod+Ctrl+WheelUp" = "column-move-to-workspace-previous";
    "Mod+Ctrl+WheelDown" = "column-move-to-workspace-next";
    "Mod+Shift+WheelUp" = "window-focus-left";
    "Mod+Shift+WheelDown" = "window-focus-right";
    "Mod+Ctrl+Shift+WheelUp" = "column-move-left";
    "Mod+Ctrl+Shift+WheelDown" = "column-move-right";
    "Mod+O" = {
      action = "overview-toggle";
      repeat = false;
    };
    "Alt+Tab" = "window-switcher-hold";
    "Alt+Shift+Tab" = "window-switcher-hold reverse";
    "Mod+1" = "workspace-switch --index 1";
    "Mod+2" = "workspace-switch --index 2";
    "Mod+3" = "workspace-switch --index 3";
    "Mod+4" = "workspace-switch --index 4";
    "Mod+5" = "workspace-switch --index 5";
    "Mod+6" = "workspace-switch --index 6";
    "Mod+7" = "workspace-switch --index 7";
    "Mod+8" = "workspace-switch --index 8";
    "Mod+9" = "workspace-switch --index 9";
    "Mod+0" = "workspace-switch --index 10";
    "Mod+Shift+1" = "window-move-to-workspace --index 1";
    "Mod+Shift+2" = "window-move-to-workspace --index 2";
    "Mod+Shift+3" = "window-move-to-workspace --index 3";
    "Mod+Shift+4" = "window-move-to-workspace --index 4";
    "Mod+Shift+5" = "window-move-to-workspace --index 5";
    "Mod+Shift+6" = "window-move-to-workspace --index 6";
    "Mod+Shift+7" = "window-move-to-workspace --index 7";
    "Mod+Shift+8" = "window-move-to-workspace --index 8";
    "Mod+Shift+9" = "window-move-to-workspace --index 9";
    "Mod+Shift+0" = "window-move-to-workspace --index 10";
    "Mod+Space" = {
      action = "keyboard-layout-next";
      repeat = false;
    };
    "Mod+S" = "scratchpad-toggle";
    "Mod+Shift+S" = {
      action = "window-move-to-scratchpad";
      repeat = false;
    };
  };
  layout = {
    extent_presets = [
      0.333
      0.5
      0.667
    ];
    scrolling = {
      default_extent_fraction = 0.5;
    };
  };
  window_rule = [
    {
      blur = true;
    }
    {
      match = {
        app_id = "^dev.noctalia.Noctalia$";
      };
      default_floating = true;
      default_floating_size_px = {
        width = 1020;
        height = 900;
      };
    }
    {
      match = {
        app_id = "^dev.noctalia.UmbrielSharePicker$";
      };
      default_floating = true;
      default_floating_size_px = {
        width = 800;
        height = 600;
      };
    }
    {
      match = {
        app_id = "^dev.noctalia.UmbrielShortcuts$";
      };
      default_floating = true;
      default_floating_size_px = {
        width = 940;
        height = 640;
      };
    }
    {
      match = {
        title = "^(Picture-in-Picture|Picture in picture)$";
      };
      default_floating = true;
      default_maximize = false;
      default_position = {
        x = 20;
        y = 20;
        anchor = "bottom_right";
      };
    }
    {
      match = {
        title = "^notificationtoasts_.+_desktop";
      };
      default_position = {
        x = 0;
        y = 0;
        anchor = "bottom_right";
      };
      default_focused = false;
      default_pinned = true;
    }
  ];
  layer_rule = [
    {
      match = {
        namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd|desktop-widget-[^\"]*)$";
      };
      blur = true;
      blur_ignore_alpha = 0.4;
      blur_popups = true;
    }
    {
      match = {
        namespace = "^noctalia-(notification|dock|panel|attached-panel|osd)$";
      };
      blur_optimized = false;
    }
  ];
  hot_corners = {
    top_left = {
      enabled = true;
      delay_ms = 500;
      action = "overview-open";
    };
  };
}
