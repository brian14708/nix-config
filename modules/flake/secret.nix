{ inputs, lib, ... }:
let
  # Keep manifests independent of unrelated changes to the flake source.
  workstationSopsFile = ../../secrets/workstation.yaml;
in
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  flake.modules = {
    nixos.sops =
      { config, ... }:
      {
        imports = [ inputs.sops-nix.nixosModules.sops ];
        sops = {
          age.sshKeyPaths = [ ];
          age.keyFile = "/var/lib/sops-nix/keys.txt";
          gnupg.sshKeyPaths = [ ];
          defaultSopsFile = workstationSopsFile;

          secrets = {
            # Shared config secrets (migrated from nix.orig/*/secrets.yaml).
            #
            # NOTE: Per-host secrets (password/ssh/sops key) are defined by the
            # relevant host modules (e.g. `nixos.workstation`) so non-workstation
            # configs can import `nixos.sops` without requiring those keys.
            "configs/mihomo-url" = { };
            "configs/dae-url" = { };
            "configs/smartdns" = {
              restartUnits = lib.optional config.services.smartdns.enable "smartdns.service";
            };
            "configs/unbound" = { };
            "configs/aws-credentials" = {
              path = "/root/.aws/credentials";
              mode = "0600";
            };
          };
        };
      };

    darwin.sops =
      { ... }:
      {
        imports = [ inputs.sops-nix.darwinModules.sops ];
        sops = {
          age.sshKeyPaths = [ ];
          age.keyFile = "/var/lib/sops-nix/keys.txt";
          gnupg.sshKeyPaths = [ ];
          defaultSopsFile = workstationSopsFile;

          secrets = {
            "configs/aws-credentials" = {
              path = "/var/root/.aws/credentials";
              mode = "0600";
            };
          };
        };
      };

    homeManager.sops =
      { config, ... }:
      {
        imports = [ inputs.sops-nix.homeManagerModules.sops ];
        sops = {
          environment.SOPS_GPG_EXEC = "/dev/null";
          age.sshKeyPaths = [ ];
          age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
          gnupg.sshKeyPaths = [ ];
          defaultSopsFile = workstationSopsFile;
          secrets = {
            "configs/aws-credentials" = {
              path = "${config.home.homeDirectory}/.aws/credentials";
              mode = "0600";
            };
            "configs/nix-access-tokens" = { };
            "configs/nix-secret-key" = { };
            "configs/ai" = { };
          };
        };
      };
  };
}
