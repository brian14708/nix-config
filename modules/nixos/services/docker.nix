_: {
  flake.modules.nixos.docker =
    { config, ... }:
    let
      proxyPort = 7890;
      proxyUrl = "http://127.0.0.1:${toString proxyPort}";
    in
    {
      virtualisation.docker = {
        enable = true;
        daemon.settings.proxies = {
          http-proxy = proxyUrl;
          https-proxy = proxyUrl;
          no-proxy = "localhost,127.0.0.1,::1";
        };
      };

      networking.firewall.interfaces."docker0".allowedTCPPorts = [ proxyPort ];

      users.users.${config.owner.username}.extraGroups = [ "docker" ];
    };
}
