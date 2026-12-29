{ config, inputs, ... }:
let
  inherit (config.flake.modules) nixos;
in
{
  flake.modules.nixos."hosts/watchtower" =
    {
      pkgs,
      config,
      lib,
      ...
    }:
    let
      inherit (config) owner;
      inherit (config.services) coturn;
    in
    {
      imports = [
        inputs.sops-nix.nixosModules.sops
        nixos.lab-aliyun
        nixos.tailnet-ssh
        nixos.tailscale-derper
      ];

      # Watchtower is untrusted: it decrypts only secrets/lab.yaml, keyed by
      # its SSH host key so no age key needs to be provisioned. Deliberately
      # does NOT import the shared `sops` module, which would grant it the
      # secrets/workstation.yaml secrets as well.
      sops = {
        defaultSopsFile = inputs.self + /secrets/lab.yaml;
        age.keyFile = null;
        age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
        gnupg.sshKeyPaths = [ ];
        secrets = {
          cloudflare-tunnel.restartUnits = [ "cloudflared-tunnel.service" ];
          coturn-auth-secret = {
            owner = "turnserver";
            restartUnits = [ "coturn.service" ];
          };
        };
      };

      networking = {
        hostName = "watchtower";
        firewall.allowedTCPPorts = [
          42222
          47321
          coturn.listening-port
        ];
        firewall.allowedUDPPorts = [
          47320
          coturn.listening-port
        ];
        firewall.allowedUDPPortRanges = [
          {
            from = coturn.min-port;
            to = coturn.max-port;
          }
        ];
      };
      system.stateVersion = "24.11";

      environment.systemPackages = with pkgs; [
        tmux
      ];

      users.users.jump = {
        uid = 2001;
        isNormalUser = true;
        description = "SSH jump account";
        hashedPassword = "!";
        openssh.authorizedKeys.keys = with owner.sshDevices; [
          iPad
          iPhone
          rootshell
        ];
      };

      services = {
        openssh = {
          ports = [
            22
            42222
          ];
          # Both ports share sshd's pool of unauthenticated connections.
          settings.PerSourceMaxStartups = 6;
          extraConfig = ''
            Match LocalPort 22
              AllowUsers ops

            Match LocalPort 42222
              AllowUsers jump
              AuthorizedKeysFile /etc/ssh/authorized_keys.d/%u
              AllowAgentForwarding no
              AllowStreamLocalForwarding no
              AllowTcpForwarding local
              GatewayPorts no
              MaxSessions 0
              PermitTunnel no
              PermitTTY no
              X11Forwarding no
          '';
        };

        tailscale = {
          enable = true;
          # Auth key is delivered via terraform cloud-init (infra/lab/main.tf).
          authKeyFile = "/var/secrets/tailscale_key";
          derper = {
            enable = true;
            domain = "derp-901";
            stunPort = 58583;
          };
          extraSetFlags = [
            "--accept-dns=false"
            "--relay-server-port=47320"
          ];
        };

        nginx = {
          enable = true;
          package = pkgs.nginxMainline;
          recommendedOptimisation = true;
          recommendedTlsSettings = true;
          recommendedBrotliSettings = true;
          recommendedGzipSettings = true;
          recommendedProxySettings = true;
          virtualHosts = {
            "derp-901" = {
              listen = [
                {
                  addr = "0.0.0.0";
                  port = 47321;
                  ssl = true;
                }
              ];
            };
            "default" = {
              default = true;
              listen = [
                {
                  addr = "127.0.0.1";
                  port = 80;
                }
              ];
            };
          };
        };

        coturn = {
          enable = true;
          listening-port = 47322;
          use-auth-secret = true;
          static-auth-secret-file = config.sops.secrets.coturn-auth-secret.path;
          realm = "jump.014708.xyz";
          no-tls = true;
          no-tcp-relay = true;
          min-port = 62000;
          max-port = 62127;
          extraConfig = ''
            external-ip=jump.014708.xyz
            fingerprint
            denied-peer-ip=0.0.0.0-0.255.255.255
            denied-peer-ip=10.0.0.0-10.255.255.255
            denied-peer-ip=100.64.0.0-100.127.255.255
            denied-peer-ip=169.254.0.0-169.254.255.255
            denied-peer-ip=172.16.0.0-172.31.255.255
            denied-peer-ip=192.168.0.0-192.168.255.255
            denied-peer-ip=127.0.0.0-127.255.255.255
            denied-peer-ip=fc00::-fdff:ffff:ffff:ffff:ffff:ffff:ffff:ffff
            denied-peer-ip=fe80::-febf:ffff:ffff:ffff:ffff:ffff:ffff:ffff
            denied-peer-ip=::1-::1
            no-multicast-peers
            total-quota=64
            max-bps=2000000
            bps-capacity=10000000
          '';
        };

        cloudflared.enable = true;
      };
      systemd.services.tailscaled-autoconnect.after = [ "cloud-final.service" ];
      systemd.services.cloudflared-tunnel = {
        after = [
          "network.target"
          "network-online.target"
        ];
        wants = [
          "network.target"
          "network-online.target"
        ];
        wantedBy = [ "multi-user.target" ];
        script = ''
          exec ${lib.getExe pkgs.cloudflared} tunnel --no-autoupdate run \
            --token-file "$CREDENTIALS_DIRECTORY/TUNNEL_TOKEN"
        '';
        serviceConfig = {
          DynamicUser = true;
          LoadCredential = "TUNNEL_TOKEN:${config.sops.secrets.cloudflare-tunnel.path}";
          Restart = "on-failure";
          Type = "notify";
          RestartSec = "5s";
          RuntimeDirectory = "cloudflared-tunnel";
          RuntimeDirectoryMode = "0700";
        };
      };
    };
}
