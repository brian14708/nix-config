{ inputs, self, ... }:
{
  flake.modules.homeManager.theme =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      wallpaper = pkgs.fetchurl {
        url = "https://raw.githubusercontent.com/D3Ext/aesthetic-wallpapers/main/images/astronaut.jpg";
        hash = "sha256-32KrCjEoLigs8nPFE6M8lLwUbjOdg2LwMAQtX3mYmSo=";
      };
      codeFont = "Maple Mono NF CN";
      colors = config.lib.stylix.colors.withHashtag;
    in
    {
      home.pointerCursor.enable = true;

      stylix = {
        enable = true;
        enableReleaseChecks = lib.mkDefault false;
        polarity = "dark";
        base16Scheme = "${inputs.base16-schemes}/base16/github-dark.yaml";
        fonts = {
          serif = {
            name = "serif";
          };
          sansSerif = {
            name = "sans-serif";
          };
          monospace = {
            name = "monospace";
          };
          emoji = {
            name = "emoji";
          };
          sizes.terminal = 10;
        };
        opacity.terminal = 0.9;
        cursor = {
          name = "Adwaita";
          package = pkgs.adwaita-icon-theme;
          size = 24;
        };
        targets = {
          waybar.enable = false;
          fcitx5.enable = true;
          vscode.enable = false;
          # Pinned Stylix still uses the deprecated programs.rofi.font option.
          rofi.enable = false;
        };
      };

      home.packages = with pkgs; [
        inter
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-cjk-serif
        noto-fonts-color-emoji
        nerd-fonts.caskaydia-mono
        maple-mono.NF-CN
        adwaita-icon-theme
      ];

      fonts.fontconfig = {
        enable = true;
        defaultFonts = {
          sansSerif = [
            "Inter"
            "Noto Sans"
            "Noto Sans CJK SC"
          ];
          serif = [
            "Noto Serif"
            "Noto Serif CJK SC"
          ];
          emoji = [ "Noto Color Emoji" ];
          monospace = [
            "CaskaydiaMono Nerd Font"
            "Noto Sans Mono"
            "Noto Sans Mono CJK SC"
          ];
        };
      };

      my.desktop.wallpaper = wallpaper;

      programs = {
        ghostty.settings = {
          "font-family" = lib.mkForce [ codeFont ];
        };

        vscode.profiles.default.userSettings = {
          "editor.fontFamily" = lib.mkForce codeFont;
          "editor.fontLigatures" = true;
        };

        zed-editor.userSettings = {
          buffer_font_family = lib.mkForce "${codeFont}";
        };

        neovide.settings = {
          fork = true;
          font = {
            normal = lib.mkForce [ codeFont ];
            size = 10;
          };
          theme = "dark";
        };

        waybar = {
          settings = {
            mainBar = {
              layer = "top";
              spacing = 0;
              modules-left = [
                "hyprland/workspaces"
                "niri/workspaces"
              ];
              modules-center = [ ];
              modules-right = [
                "pulseaudio"
                "network"
                "memory"
                "battery"
                "clock"
                "tray"
              ];
              "hyprland/workspaces" = {
                sort-by-number = true;
                on-click = "activate";
              };
              pulseaudio = {
                tooltip = false;
                format = "VOL {volume}%";
                format-muted = "MUTE";
                on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
              };
              tray = {
                icon-size = 14;
                spacing = 10;
              };
              clock = {
                format = "{:%Y-%m-%d %H:%M}";
              };
              battery = {
                tooltip = false;
                format = "BAT {capacity}%";
                format-charging = "CHR {capacity}%";
                format-full = "FULL";
              };
              memory = {
                tooltip = false;
                format = "MEM {}%";
              };
              network = {
                tooltip = false;
                format = "{ipaddr}";
                format-disconnected = "WLAN DISCONNECTED";
              };
            };
          };
          style = ''
            * {
              font-family: monospace;
              font-size: 12px;
            }

            #waybar {
              background: transparent;
              color: ${colors.base05};
            }

            #workspaces button {
              padding: 0 5px;
              color: ${colors.base03};
              border: none;
              border-radius: 0;
              background: transparent;
              box-shadow: none;
              text-shadow: none;
            }

            #workspaces button.active {
              color: ${colors.base05};
            }

            #workspaces button.urgent {
              color: ${colors.base08};
            }

            #workspaces button:hover {
              color: ${colors.base0D};
            }

            #clock,
            #battery,
            #cpu,
            #memory,
            #disk,
            #temperature,
            #backlight,
            #network,
            #pulseaudio,
            #wireplumber,
            #custom-media,
            #tray,
            #mode,
            #idle_inhibitor,
            #scratchpad,
            #mpd {
                padding: 0 10px;
            }
          '';
        };

        fuzzel.settings.border = {
          width = 2;
          radius = 0;
        };
      };

      my.neovim.package = self.packages.${pkgs.stdenv.hostPlatform.system}.nvim.override {
        extraLuaConfig = ''
          vim.g.neovide_opacity = 0.8
          vim.g.neovide_normal_opacity = 0.8
          vim.g.neovide_padding_top = 4
          vim.g.neovide_padding_bottom = 4
          vim.g.neovide_padding_right = 4
          vim.g.neovide_padding_left = 4

        '';
      };
    };
}
