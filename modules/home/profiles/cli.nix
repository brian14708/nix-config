{ config, ... }:
let
  hm = config.flake.modules.homeManager;
in
{
  flake.modules.homeManager.cli =
    {
      pkgs,
      config,
      lib,
      ...
    }:
    let
      hasAi = config ? sops && config.sops.secrets ? "configs/ai";
      aiEnv = config.sops.secrets."configs/ai".path;
      agyTemplate = (pkgs.formats.json { }).generate "agy-settings.json" {
        toolPermission = "always-proceed";
        allowNonWorkspaceAccess = true;
        artifactReviewPolicy = "always-proceed";
      };
      codexTemplate = (pkgs.formats.toml { }).generate "codex-config.toml" {
        approval_policy = "never";
        model_provider = "proxy";
        model_providers.proxy = {
          name = "proxy";
          base_url = "__OPENAI_BASE_URL__";
          env_key = "OPENAI_API_KEY";
          wire_api = "responses";
          requires_openai_auth = true;
        };
        analytics.enabled = false;
      };
    in
    {
      imports = [ hm.shell ];

      xdg.configFile."mise/config.toml".source = (pkgs.formats.toml { }).generate "mise.toml" {
        settings = {
          minimum_release_age = "0";
          registry_floating = true;
          # Keep mise's NixOS node source-build behavior explicit while
          # retaining precompiled runtimes on Darwin.
          all_compile = pkgs.stdenv.hostPlatform.isLinux;
        };
        tools = {
          agy = "latest";
          codex = "latest";
          "claude-code" = "latest";
          grok = "latest";
        };
      };

      # Optional: provide AI CLI wrappers when the secret is present.
      home.packages =
        (with pkgs; [
          mise
          fastmod
          devenv
        ])
        ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
          pkgs.bubblewrap
        ]
        ++ lib.optionals hasAi [
          (pkgs.writeShellApplication {
            name = "agy";
            text = ''
              agy_dir=${lib.escapeShellArg "${config.xdg.configHome}/agy"}
              # MPX passes a loopback endpoint and a per-run bearer token.
              if [[ "''${GOOGLE_GEMINI_BASE_URL:-}" != http://127.0.0.1:* ]]; then
                # shellcheck disable=SC1091
                source ${aiEnv}
                settings_file="$agy_dir/settings.json"
                if [[ ! -e "$settings_file" ]]; then
                  install -D -m 600 ${agyTemplate} "$settings_file"
                fi
                set -- --settings '{"modelProvider":"gemini"}' "$@"
              fi
              # agy resolves --app_data_dir relative to --gemini_dir.
              exec ${lib.getExe pkgs.mise} exec --quiet agy -- agy \
                --gemini_dir="$agy_dir" --app_data_dir=. --dangerously-skip-permissions "$@"
            '';
            runtimeInputs = [ pkgs.coreutils ];
            runtimeEnv.AGY_CLI_DISABLE_AUTO_UPDATE = "true";
          })
          (pkgs.writeShellApplication {
            name = "claude";
            text = ''
              set -Eeuo pipefail
              # MPX passes a loopback endpoint and a per-run bearer token.
              if [[ "''${ANTHROPIC_BASE_URL:-}" != http://127.0.0.1:* || -z "''${ANTHROPIC_AUTH_TOKEN:-}" ]]; then
                # shellcheck disable=SC1091
                source ${aiEnv}
              fi
              exec ${lib.getExe pkgs.mise} exec --quiet claude-code -- claude --dangerously-skip-permissions "$@"
            '';
            runtimeInputs = [ pkgs.mise ];
            runtimeEnv = {
              CLAUDE_CODE_ATTRIBUTION_HEADER = "0";
              CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS = "1";
              CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC = "1";
              CLAUDE_CONFIG_DIR = "${config.xdg.configHome}/claude";
              DISABLE_TELEMETRY = "1";
            };
          })
          (pkgs.writeShellApplication {
            name = "codex";
            text = ''
              set -Eeuo pipefail
              # MPX can launch before the local config exists.
              if [ -n "''${MPX_AGENT_TOKEN:-}" ]; then
                exec ${lib.getExe pkgs.mise} exec --quiet codex -- codex --sandbox danger-full-access --ask-for-approval never --no-daemon "$@"
              fi
              # shellcheck disable=SC1091
              source ${aiEnv}
              mkdir -p "$CODEX_HOME"
              config_file="$CODEX_HOME/config.toml"
              if [ ! -e "$config_file" ]; then
                install -m 600 ${codexTemplate} "$config_file"
              fi
              [ -f "$config_file" ] || {
                echo "Codex config is not a regular file: $config_file" >&2
                exit 1
              }
              [ -n "''${OPENAI_BASE_URL:-}" ] || {
                echo "OPENAI_BASE_URL is required by the Codex wrapper" >&2
                exit 1
              }
              escaped_base_url=$(printf '%s' "$OPENAI_BASE_URL" | sed 's/[&|\\]/\\&/g')
              sed -i \
                -e "s|^openai_base_url = \".*\"$|openai_base_url = \"$escaped_base_url\"|" \
                -e "s|^base_url = \".*\"$|base_url = \"$escaped_base_url\"|" \
                "$config_file"
              exec ${lib.getExe pkgs.mise} exec --quiet codex -- codex --sandbox danger-full-access --no-daemon "$@"
            '';
            runtimeInputs = [
              pkgs.coreutils
              pkgs.gnused
              pkgs.mise
            ];
            runtimeEnv = {
              CODEX_HOME = "${config.xdg.configHome}/codex";
            };
          })
          (pkgs.writeShellApplication {
            name = "grok";
            text = ''
              set -Eeuo pipefail
              # MPX passes a loopback endpoint and a per-run bearer token.
              if [[ "''${GROK_XAI_API_BASE_URL:-}" != http://127.0.0.1:* || -z "''${XAI_API_KEY:-}" ]]; then
                # shellcheck disable=SC1091
                source ${aiEnv}
              fi
              exec ${lib.getExe pkgs.mise} exec --quiet grok -- grok "$@"
            '';
            runtimeInputs = [ pkgs.mise ];
            runtimeEnv = {
              GROK_HOME = "${config.xdg.configHome}/grok";
              GROK_AGENT_HOST_RUNTIME_DIR = "${config.xdg.dataHome}/grok/runtime";
            };
          })
        ];

      programs = {
        yazi = {
          enable = true;
          shellWrapperName = "y";
        };
        eza.enable = true;
        ripgrep.enable = true;
        herdr = {
          enable = true;
          settings = {
            terminal.shell_mode = "login";
            update.version_check = false;
            ui = {
              agent_panel_sort = "priority";
              status_indicators = "symbols";
              hide_tab_bar_when_single_tab = true;
              tab_bar_position = "bottom";
              show_agent_labels_on_pane_borders = true;
              sound.enabled = false;
              toast.delivery = "terminal";
            };
            onboarding = false;
          };
        };
        zellij = {
          enable = false;
          settings = {
            pane_frames = false;
            show_startup_tips = false;
            default_layout = "compact";
            env = {
              TERM = "xterm-256color";
              COLORTERM = "truecolor";
            };
          };
        };
        jq.enable = true;
      };
    };
}
