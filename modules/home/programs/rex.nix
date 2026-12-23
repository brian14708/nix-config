{ inputs, ... }:
{
  flake-file.inputs = {
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  flake.modules.homeManager.rex = {
    imports = [ inputs.rex.homeManagerModules.default ];

    programs.rex = {
      enable = true;
      config = ../../../configs/rex/init.lua;
    };

    # Let the first Rex command start the server on demand.
    services.rex.enable = false;
  };
}
