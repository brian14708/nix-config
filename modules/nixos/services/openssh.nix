{ lib, ... }:
{
  flake.modules.nixos.base.services.openssh = {
    openFirewall = false;
    settings = {
      AuthenticationMethods = "publickey";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      RequiredRSASize = 2048;
      LoginGraceTime = 60;

      # Reap dead connections while allowing brief mobile network outages.
      ClientAliveInterval = 60;
      ClientAliveCountMax = 5;

      # Keep the Rex SSH fallback after the NixOS defaults.
      Macs = lib.mkOptionDefault (lib.mkAfter [ "hmac-sha2-256" ]);
    };
  };
}
