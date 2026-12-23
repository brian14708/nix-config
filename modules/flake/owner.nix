{ lib, ... }:
let
  sshDevices = {
    aether = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINwbb5dzEGxfe1A5l6pQyo4aUc1cIyl1k6ns7ZJDnDKj";
    shiva = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJyHZple9JqHo+Bt0IKURWKy4tf/8s3QfPp5hWAkMGL7";
    mbp = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAtwJfAEa7AUAS4gaJfiU0bTH1QNHJwTRFlI6NuNqFaD";
    fuxi = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEbD7YYOqD3TrFg1H2vWPntiDLqK37bH2AcOWZSy7i+p";
    fujin = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE0SXdaYzoR36DcYGyuDz8p//fStHmjEnZ+QNIJo1dmi";
    styx = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILkqK3rwMNZ8sKy3YA3Rfg5IXSc9NHpbYUcK0lOaijvo";
    rootshell = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILynDgY+ntXsfQGz5xfsDq0/F+cpGnl+ATvZy33kd5u3";
    iPhone = "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBESfgCQYrT0Fz1BhmUQwILRzhD5dd2T+b6gInIZLo2IqLxsVlqE8FLobQvu9kSLts5b4eClZhv6zWnQqokDbXsg=";
    iPad = "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBHRH6PlDS3cyxXxRu1EFhpNXKJgpq9eNesPAQ+XCaBTEXJONe8+Nc+/z2I83Na4MIdzoNg1SjIJFXlldq7DJGRw=";
  };

  ownerType = lib.types.submodule {
    options = {
      username = lib.mkOption { type = lib.types.str; };
      name = lib.mkOption { type = lib.types.str; };
      sshDevices = lib.mkOption { type = lib.types.attrsOf lib.types.str; };
      ssh = lib.mkOption { type = lib.types.listOf lib.types.str; };
      pgp = lib.mkOption { type = lib.types.listOf lib.types.str; };
      email = lib.mkOption { type = lib.types.listOf lib.types.str; };
    };
  };
in
{
  flake.modules.generic.owner = {
    options.owner = lib.mkOption {
      type = ownerType;
      readOnly = true;
      default = {
        username = "brian";
        name = "Brian Li";
        inherit sshDevices;
        ssh = [
          sshDevices.aether
          sshDevices.shiva
          sshDevices.mbp
          sshDevices.fuxi
          sshDevices.fujin
          sshDevices.styx
          sshDevices.rootshell
          sshDevices.iPhone
          sshDevices.iPad
          "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDeS6dWCB0TwwnmL6ynrQuLr5jsqS0dwjuwgw3FLen9P1hg+PMhwyw2G7ABfogZHwNG5y2jvB5iLfclrKPDQ/B31oJeWMV5hilDIiTLPTtIqKd93QQujyyLUqznC3dYNzJC7vBr0HGcR6te90Fjk80vsfFUQ/kE3PVJVGguhZI9TX9T2JepOlyQ597NSNuNkx7GUG9vrdZwxkyC3PUu2ipyLOvmLTiRPgl0wLXoIHUTgt0GfM5KpF3tlSirrWBu9WFdfL37YDvQt7JhqmsIXuUusNRw95HlROTujjV5xgWmv59t7TIdWRO3M2wzNQ257Wd3TZXmoYyk5TSzLvIWXb9dW0KlK4u8xaK0CU/H4Ro30coWveujmCX3jAxfAFpCSDHsy79JX/MIi43HnLJjvBY+1/VCwKwGUyXajq8/5XOCdBYYcQcNzfvWPoA2j8VlkxgaMHQ7i5tUy2dAHzKdJDmfuSyDrHEzfgGpAna8NaRbH5WKMpxX7dmlgmI0kWOw1nojfC8CCJyfEYPS81b7m9Z65C0+m+zhruUY9A/v3MdmwHlnkMMFmLHaavJSxK1U1ROGs/MYEiauBZiYiFPXbJnDNrU7hujTwdXvO5adJO8oZ9byOazB09vnRNQgc/X6hIas2Fh13tQ8NMbqZGWLcmfH6LkdjrVloRbbV7QtU0GCGQ=="
          "cert-authority,principals=\"me@brian14708.dev\" ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAACAQDeS6dWCB0TwwnmL6ynrQuLr5jsqS0dwjuwgw3FLen9P1hg+PMhwyw2G7ABfogZHwNG5y2jvB5iLfclrKPDQ/B31oJeWMV5hilDIiTLPTtIqKd93QQujyyLUqznC3dYNzJC7vBr0HGcR6te90Fjk80vsfFUQ/kE3PVJVGguhZI9TX9T2JepOlyQ597NSNuNkx7GUG9vrdZwxkyC3PUu2ipyLOvmLTiRPgl0wLXoIHUTgt0GfM5KpF3tlSirrWBu9WFdfL37YDvQt7JhqmsIXuUusNRw95HlROTujjV5xgWmv59t7TIdWRO3M2wzNQ257Wd3TZXmoYyk5TSzLvIWXb9dW0KlK4u8xaK0CU/H4Ro30coWveujmCX3jAxfAFpCSDHsy79JX/MIi43HnLJjvBY+1/VCwKwGUyXajq8/5XOCdBYYcQcNzfvWPoA2j8VlkxgaMHQ7i5tUy2dAHzKdJDmfuSyDrHEzfgGpAna8NaRbH5WKMpxX7dmlgmI0kWOw1nojfC8CCJyfEYPS81b7m9Z65C0+m+zhruUY9A/v3MdmwHlnkMMFmLHaavJSxK1U1ROGs/MYEiauBZiYiFPXbJnDNrU7hujTwdXvO5adJO8oZ9byOazB09vnRNQgc/X6hIas2Fh13tQ8NMbqZGWLcmfH6LkdjrVloRbbV7QtU0GCGQ=="
        ];
        pgp = [ "91C32271A5A151D38526881FD03DD6ED48DEE9CE" ];
        email = [ "me@brian14708.dev" ];
      };
    };
  };
}
