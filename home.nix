{
  config,
  himalaya,
  home-manager-master,
  lib,
  nixpkgs,
  pimalaya-assistant,
  pkgs,
  veille,
  ...
}:

let
  theme = import ./theme.nix;

  passStorePath = "${config.home.homeDirectory}/.password-store";

  tex = (
    pkgs.texlive.combine {
      inherit (pkgs.texlive)
        scheme-small
        # french language
        collection-langfrench
        # org-mode invoice pdf export
        wrapfig
        lastpage
        capt-of
        # number formatting
        siunitx
        ;
    }
  );

in
{
  nixpkgs.config.allowUnfree = true;

  disabledModules = [ "programs/himalaya.nix" ];

  imports = [
    (import ./programs/bash { inherit pkgs; })
    (import ./programs/dunst { inherit pkgs config theme; })
    (import ./programs/ergodox { inherit pkgs; })
    (import ./programs/direnv { inherit pkgs; })
    (import ./programs/emacs { inherit nixpkgs pkgs; })
    (import ./programs/himalaya { inherit config himalaya pkgs; })
    # (import ./programs/comodoro { inherit pkgs config; })
    "${home-manager-master}/modules/programs/himalaya"
    "${home-manager-master}/modules/programs/mblaze"
    pimalaya-assistant.homeModules.default
    veille.homeManagerModules.default
  ];

  services.pimalaya-assistant.enable = true;
  services.veille.enable = true;

  home = {
    packages = with pkgs; [
      bitwarden-cli
      brightnessctl
      # dconf # for paprefs virtual output
      # discord
      element-desktop
      feh
      filezilla
      firefox
      gh
      ghostscript
      gimp
      inkscape
      jq
      ledger
      libnotify
      libreoffice
      maestral-gui
      mpv
      p7zip
      # postman
      pavucontrol
      pulseaudio
      ripgrep
      signal-desktop
      # skim
      # slack
      # tdesktop
      tex
      tor-browser
      # w3m
      vscode
      # wally-cli
      xdg-utils
      xournalpp
      # zoom-us
    ];
    sessionPath = [
      "${config.home.homeDirectory}/.local/bin"
    ];
    sessionVariables = {
      NIXOS_OZONE_WL = "1";
      PASSWORD_STORE_DIR = passStorePath;
      XDG_CURRENT_DESKTOP = "sway";
      XDG_SESSION_TYPE = "wayland";
    };
    file = {
      ".signature".text = ''
        Regards
        Clément DOUIN
        https://soywod.me
      '';
      ".ledgerrc".text = ''
        --file ${config.home.homeDirectory}/documents/micro-entreprise/compta.ldg
        --strict
        --empty
      '';
    };

    pointerCursor = {
      package = pkgs.vanilla-dmz;
      name = "Vanilla-DMZ";
    };
  };

  programs.home-manager = {
    enable = true;
  };

  programs.waybar = {
    enable = true;
    systemd.enable = true;
    settings = [
      {
        layer = "top";
        position = "top";
        height = 15;
        modules-left = [
          "battery"
          "temperature"
          "cpu"
          "memory"
          "disk"
          "network"
          "backlight"
          "pulseaudio"
        ];
        modules-center = [
          # "custom/himalaya"
          "clock"
        ];
        modules-right = [
          "sway/mode"
          "tray"
          # "custom/comodoro"
        ];
        battery = {
          states = {
            good = 95;
            warning = 30;
            critical = 15;
          };
          format = "{icon} {capacity}%";
          format-alt = "{time}";
          format-full = "";
          format-charging = " {capacity}%";
          format-plugged = " {capacity}%";
          format-icons = [
            ""
            ""
            ""
            ""
            ""
          ];
        };
        temperature = {
          interval = 1;
          tooltip = false;
          thermal-zone = 1;
          critical-threshold = 80;
          format = "{icon} {temperatureC}°C";
          format-critical = "{icon} {temperatureC}°C";
          format-icons = [
            ""
            ""
            ""
            ""
            ""
          ];
        };
        cpu = {
          interval = 1;
          tooltip = false;
          format = " {usage}%";
        };
        memory = {
          interval = 1;
          format = " {percentage}%";
          tooltip-format = "{used:0.1f}GiB/{avail:0.1f}GiB";
        };
        disk = {
          interval = 60;
          path = "/";
          format = " {percentage_free}%";
          tooltip-format = "{used}/{total}";
        };

        network = {
          interval = 1;
          interface = "wlp*";
          format-wifi = " {signalStrength}%";
          tooltip-format-wifi = "IP = {ipaddr}\nSSID = {essid}";
          format-ethernet = "";
          tooltip-format-ethernet = "IP = {ipaddr}";
          format-disconnected = "";
        };
        backlight = {
          tooltip = false;
          format = " {percent}%";
        };
        pulseaudio = {
          scroll-step = 2;
          format = "{icon} {volume}%";
          format-bluetooth = " {icon} {volume}%";
          format-muted = "";
          format-icons = {
            headphone = "";
            headset = "";
            default = [
              ""
              ""
            ];
          };
        };
        # "custom/himalaya" = {
        #   exec = "${pkgs.coreutils}/bin/tail -fn 1 /tmp/himalaya-counter";
        #   format = "{} ";
        #   tooltip = false;
        # };
        clock = {
          timezone = "Europe/Paris";
          tooltip = false;
          format = "{:%Hh%M, %a %e %b}";
        };

        "sway/mode" = {
          format = "{}";
        };
        tray = {
          icon-size = 16;
          spacing = 8;
        };
        # "custom/comodoro" = {
        #   exec = "${pkgs.comodoro}/bin/comodoro get work tcp";
        #   interval = 1;
        #   format = "{} ";
        #   on-click = "${pkgs.comodoro}/bin/comodoro start work tcp";
        #   on-click-right = "${pkgs.comodoro}/bin/comodoro stop work tcp";
        #   tooltip = false;
        # };
      }
    ];
    style = ''
      * {
        font-family: ${theme.font} Mono, Font Awesome;
        font-size: 1.1rem;
        font-weight: bold;
      }

      #waybar {
        background-color: ${theme.fg};
        color: ${theme.bg};
      }

      #battery,
      #temperature,
      #cpu,
      #memory,
      #disk,
      #language,
      #backlight,
      #pulseaudio,
      #mode,
      #network {
        padding: 0.5rem 0.75rem;
      }

      #battery.good {
        color: ${theme.green};
      }

      #battery.warning {
        color: ${theme.orange};
      }

      .critical {
        background-color: ${theme.red};
        color: ${theme.fg};
      }

      #battery.charging {
        color: ${theme.blue};
      }

      #tray {
        padding: 0.5rem 0.75rem;
      }
    '';
  };

  programs.git = {
    enable = true;
    lfs.enable = true;
    settings = {
      user.name = "Clément DOUIN";
      user.email = "clement.douin@posteo.net";
      core = {
        autocrlf = "input";
        safecrlf = false;
      };
      init = {
        defaultBranch = "master";
      };
      push = {
        followTags = true;
      };
    };
    signing = {
      signByDefault = true;
      signer = "${pkgs.gnupg}/bin/gpg";
      key = "75F0AB7CFE01D077AEE6CAFD353E4A18EE0FAB72!";
    };
  };

  gtk = {
    enable = true;
  };

  programs.kitty = {
    enable = true;
    settings = {
      confirm_os_window_close = 0;
      font_family = "${theme.font} Mono";
      font_size = 15;
      cursor_blink_interval = 1;
      sync_to_monitor = false;
      linux_display_server = "wayland";
      background_opacity = 90;
      touch_scroll_multiplier = 10;
      background = theme.bg;
      foreground = theme.fg;
      selection_background = theme.mono4;
      selection_foreground = theme.fg;
      cursor = theme.blue;
      url_color = theme.dark-blue;
      color0 = theme.mono4;
      color1 = theme.red;
      color2 = theme.green;
      color3 = theme.yellow;
      color4 = theme.blue;
      color5 = theme.magenta;
      color6 = theme.cyan;
      color7 = theme.fg;
      color8 = theme.mono4;
      color9 = theme.red;
      color10 = theme.green;
      color11 = theme.yellow;
      color12 = theme.blue;
      color13 = theme.magenta;
      color14 = theme.cyan;
      color15 = theme.fg;
    };
  };

  wayland.windowManager.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    config = {
      menu = "${pkgs.dmenu}/bin/dmenu_path | ${pkgs.dmenu}/bin/dmenu -b -fn ${theme.font}Mono-15 -nb '${theme.bg}' -nf '${theme.fg}' -sb '${theme.blue}' -sf '${theme.bg}' | ${pkgs.findutils}/bin/xargs swaymsg exec --";
      modifier = "Mod4";
      terminal = "kitty";
      focus.followMouse = false;
      gaps.inner = 16;
      window.border = 2;
      floating.border = 2;
      bars = [ ];
      fonts = {
        names = [ "${theme.font} Mono" ];
        style = "Medium";
        size = 12.0;
      };
      input = {
        "type:keyboard" = {
          xkb_layout = "us,us,ru";
          xkb_variant = "dvorak-alt-intl,,";
          xkb_options = "grp:shifts_toggle,numpad:mac,compose:ralt,ctrl:swapcaps";
          repeat_delay = "256";
          repeat_rate = "32";
        };
        "type:touchpad" = {
          tap = "disabled";
          natural_scroll = "disabled";
        };
      };
      output = {
        "*" = {
          bg = "${./background.jpeg} fill";
        };
      };
      keybindings =
        let
          mod = config.wayland.windowManager.sway.config.modifier;
        in
        lib.mkOptionDefault {
          "${mod}+Tab" = "workspace back_and_forth";

          "XF86MonBrightnessDown" = "exec brightnessctl set 5%-";
          "Shift+XF86MonBrightnessDown" = "exec brightnessctl set 1%";
          "Shift+${mod}+XF86MonBrightnessDown" = "exec brightnessctl set 1%-";

          "XF86MonBrightnessUp" = "exec brightnessctl set  5%+";
          "Shift+XF86MonBrightnessUp" = "exec brightnessctl set 100%";
          "Shift+${mod}+XF86MonBrightnessUp" = "exec brightnessctl set  1%+";

          "XF86AudioLowerVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ -5%";
          "Shift+XF86AudioLowerVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@  1%";
          "Shift+${mod}+XF86AudioLowerVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ -1%";

          "XF86AudioRaiseVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ +5%";
          "Shift+XF86AudioRaiseVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ 100%";
          "Shift+${mod}+XF86AudioRaiseVolume" = "exec pactl set-sink-volume @DEFAULT_SINK@ +1%";

          "XF86AudioMute" = "exec pactl set-sink-mute   @DEFAULT_SINK@ toggle";
          "XF86AudioMicMute" = "exec pactl set-source-mute @DEFAULT_SINK@ toggle";

          "XF86AudioPrev" = "exec playerctl previous";
          "XF86AudioPlay" = "exec playerctl play-pause";
          "XF86AudioNext" = "exec playerctl next";

          "Print" = "exec selection-capture";
          "Shift+Print" = "exec selection-record";
          "Shift+${mod}+Print" = "exec screen-capture";

          "Shift+${mod}+R" = "exec ~/code/whisper/whisper-clip-toggle";
          "Ctrl+Shift+${mod}+R" = "exec ~/code/whisper/whisper-clip-toggle -m medium -l fr";
        };
      colors = {
        background = theme.bg;
        focused = {
          background = theme.blue;
          border = theme.blue;
          childBorder = theme.mono2;
          indicator = theme.blue;
          text = theme.bg;
        };
        focusedInactive = {
          background = theme.dark-blue;
          border = theme.blue;
          childBorder = theme.mono2;
          indicator = theme.dark-blue;
          text = theme.bg;
        };
        unfocused = {
          background = theme.mono2;
          border = theme.mono2;
          childBorder = theme.mono2;
          indicator = theme.fg;
          text = theme.fg;
        };
        urgent = {
          background = theme.red;
          border = theme.red;
          childBorder = theme.red;
          indicator = theme.red;
          text = theme.fg;
        };
      };
    };
    extraConfig = ''
      titlebar_border_thickness 2
      bindswitch --reload --locked lid:on output * power off
      bindswitch --reload --locked lid:off output * power on
    '';
  };

  programs.gpg = {
    enable = true;
  };

  programs.mr = {
    enable = true;
    settings = {
      ".dotfiles".checkout = "git clone git@github.com:soywod/dotfiles .dotfiles";
      ".password-store".checkout = "git clone git@github.com:soywod/pass .password-store";
      "code/charlie/android".checkout = "git clone git@github.com:Charlie-project-35/android android";
      "code/charlie/backend".checkout = "git clone git@github.com:Charlie-project-35/backend backend";
      "code/charlie/book".checkout = "git clone git@github.com:Charlie-project-35/book book";
      "code/charlie/claude".checkout = "git clone git@github.com:Charlie-project-35/claude claude";
      "code/charlie/ios".checkout = "git clone git@github.com:Charlie-project-35/ios ios";
      "code/charlie/web".checkout = "git clone git@github.com:Charlie-project-35/web web";
      "code/moa".checkout = "git clone git@github.com:REDARROW-io/moa moa";
      "code/pimalaya/android".checkout = "git clone git@github.com:pimalaya/android android";
      "code/pimalaya/assistant".checkout = "git clone git@github.com:pimalaya/assistant assistant";
      "code/pimalaya/base64-codec".checkout =
        "git clone git@github.com:pimalaya/base64-codec base64-codec";
      "code/pimalaya/cairn".checkout = "git clone git@github.com:pimalaya/cairn cairn";
      "code/pimalaya/calendula".checkout = "git clone git@github.com:pimalaya/calendula calendula";
      "code/pimalaya/cardamum".checkout = "git clone git@github.com:pimalaya/cardamum cardamum";
      "code/pimalaya/carillon".checkout = "git clone git@github.com:pimalaya/carillon carillon";
      "code/pimalaya/cli".checkout = "git clone git@github.com:pimalaya/cli cli";
      "code/pimalaya/comodoro".checkout = "git clone git@github.com:pimalaya/comodoro comodoro";
      "code/pimalaya/config".checkout = "git clone git@github.com:pimalaya/config config";
      "code/pimalaya/himalaya".checkout = "git clone git@github.com:pimalaya/himalaya himalaya";
      "code/pimalaya/himalaya-tui".checkout =
        "git clone git@github.com:pimalaya/himalaya-tui himalaya-tui";
      "code/pimalaya/himalaya-vim9".checkout =
        "git clone git@github.com:pimalaya/himalaya-vim9 himalaya-vim9";
      "code/pimalaya/ical".checkout = "git clone git@github.com:pimalaya/ical ical";
      "code/pimalaya/io-gcal".checkout = "git clone git@github.com:pimalaya/io-gcal io-gcal";
      "code/pimalaya/io-gmail".checkout = "git clone git@github.com:pimalaya/io-gmail io-gmail";
      "code/pimalaya/io-gpeople".checkout =
        "git clone git@github.com:pimalaya/io-gpeople io-gpeople";
      "code/pimalaya/io-http".checkout = "git clone git@github.com:pimalaya/io-http io-http";
      "code/pimalaya/io-imap".checkout = "git clone git@github.com:pimalaya/io-imap io-imap";
      "code/pimalaya/io-jmap".checkout = "git clone git@github.com:pimalaya/io-jmap io-jmap";
      "code/pimalaya/io-msgraph".checkout =
        "git clone git@github.com:pimalaya/io-msgraph io-msgraph";
      "code/pimalaya/io-oauth".checkout = "git clone git@github.com:pimalaya/io-oauth io-oauth";
      "code/pimalaya/io-pim-discovery".checkout =
        "git clone git@github.com:pimalaya/io-pim-discovery io-pim-discovery";
      "code/pimalaya/io-pimdir".checkout = "git clone git@github.com:pimalaya/io-pimdir io-pimdir";
      "code/pimalaya/io-proxy".checkout = "git clone git@github.com:pimalaya/io-proxy io-proxy";
      "code/pimalaya/io-sasl".checkout = "git clone git@github.com:pimalaya/io-sasl io-sasl";
      "code/pimalaya/io-smtp".checkout = "git clone git@github.com:pimalaya/io-smtp io-smtp";
      "code/pimalaya/io-webdav".checkout = "git clone git@github.com:pimalaya/io-webdav io-webdav";
      "code/pimalaya/linux".checkout = "git clone git@github.com:pimalaya/linux linux";
      "code/pimalaya/m2m".checkout = "git clone git@github.com:pimalaya/m2m m2m";
      "code/pimalaya/mime".checkout = "git clone git@github.com:pimalaya/mime mime";
      "code/pimalaya/neverest".checkout = "git clone git@github.com:pimalaya/neverest neverest";
      "code/pimalaya/nix".checkout = "git clone git@github.com:pimalaya/nix nix";
      "code/pimalaya/ortie".checkout = "git clone git@github.com:pimalaya/ortie ortie";
      "code/pimalaya/pimdir".checkout = "git clone git@github.com:pimalaya/pimdir pimdir";
      "code/pimalaya/quoted-printable-codec".checkout =
        "git clone git@github.com:pimalaya/quoted-printable-codec quoted-printable-codec";
      "code/pimalaya/simd-cpu".checkout = "git clone git@github.com:pimalaya/simd-cpu simd-cpu";
      "code/pimalaya/sirup".checkout = "git clone git@github.com:pimalaya/sirup sirup";
      "code/pimalaya/stream".checkout = "git clone git@github.com:pimalaya/stream stream";
      "code/pimalaya/tcal".checkout = "git clone git@github.com:pimalaya/tcal tcal";
      "code/pimalaya/tcard".checkout = "git clone git@github.com:pimalaya/tcard tcard";
      "code/pimalaya/unfog".checkout = "git clone git@github.com:soywod/unfog unfog";
      "code/pimalaya/vcard".checkout = "git clone git@github.com:pimalaya/vcard vcard";
      "code/pimalaya/websites".checkout = "git clone git@github.com:pimalaya/websites websites";
      "code/soywod".checkout = "git clone git@github.com:soywod/soywod soywod";
    };
  };

  programs.password-store = {
    enable = true;
    settings = {
      PASSWORD_STORE_DIR = passStorePath;
    };
  };

  # programs.vim = {
  #   enable = true;

  #   packageConfigurable = (pkgs.vim-full.overrideAttrs (prev: {
  #     configureFlags = (lib.subtractLists [
  #       # unrecognized options
  #       "--disable-workshop"
  #       "--disable-sniff"
  #       "--disable-hangulinput"
  #       "--disable-gtk_check"
  #       "--disable-athena_check"
  #       "--disable-nextaf_check"
  #       "--disable-carbon_check"
  #       "--disable-wildmenu"
  #     ] prev.configureFlags) ++ [
  #       "--disable-sysmouse"
  #       "--enable-gpm=false"
  #     ];
  #   })).override {
  #     features = "normal";
  #     wrapPythonDrv = false;
  #     guiSupport = false;
  #     luaSupport = false;
  #     perlSupport = false;
  #     pythonSupport = false;
  #     rubySupport = false;
  #     nlsSupport = false;
  #     tclSupport = false;
  #     multibyteSupport = false;
  #     cscopeSupport = false;
  #     netbeansSupport = false;
  #     ximSupport = false;
  #     darwinSupport = false;
  #     ftNixSupport = false;
  #     sodiumSupport = false;
  #   };

  #   plugins = [];

  #   extraConfig = ''
  #     set nobackup
  #     set mouse-=a
  #   '';
  # };

  services = {
    gpg-agent = {
      enable = true;
      enableSshSupport = true;
      sshKeys = [ "8480965E6B298EB49B40C4B537FC16E5B6BD5436 0" ];
      defaultCacheTtl = 21600;
      defaultCacheTtlSsh = 21600;
      maxCacheTtl = 28800;
      maxCacheTtlSsh = 28800;
      pinentry.package = pkgs.pinentry-gtk2;
    };

    gammastep = {
      enable = true;
      tray = true;
      latitude = 46.21073634459176;
      longitude = 6.405966563306475;
      temperature.day = 6500;
      temperature.night = 4500;
    };

    pass-secret-service = {
      enable = true;
      storePath = passStorePath;
    };

    kanshi = {
      enable = true;
      systemdTarget = "sway-session.target";
      settings = [
        {
          profile.name = "laptop";
          profile.outputs = [
            {
              criteria = "eDP-1";
              mode = "2560x1600@180Hz";
              scale = 1.5;
              position = "0,0";
            }
          ];
        }
      ];
    };
  };

  home.stateVersion = "26.05";
}
