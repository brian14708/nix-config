final: prev:
prev.lib.packagesFromDirectoryRecursive {
  inherit (final) callPackage;
  directory = ./by-name;
}
// {
  fastmod = prev.fastmod.overrideAttrs (prevAttrs: {
    # assert_cmd 1.x guesses the wrong binary path with Cargo's new build layout.
    preCheck = (prevAttrs.preCheck or "") + ''
      export CARGO_BIN_EXE_fastmod="$PWD/target/${prev.stdenv.hostPlatform.rust.cargoShortTarget}/$cargoBuildType/fastmod"
    '';
  });

  tailscale = prev.tailscale.overrideAttrs (prevAttrs: {
    patches = (prevAttrs.patches or [ ]) ++ [ ./tailscale.patch ];
    doCheck = false;
  });
}
