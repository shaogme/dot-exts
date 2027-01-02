{ pkgs ? import <nixpkgs> { } }:

let
  repo = import ../../../default.nix { inherit pkgs; };
  evalConfig = import (pkgs.path + "/nixos/lib/eval-config.nix");
  eval = evalConfig {
    inherit pkgs;
    system = "x86_64-linux";
    modules = [
      repo.nixosModules.kernel.xanmod
      {
        system.stateVersion = "25.11";
        exts.kernel.xanmod.enable = true;
        boot.loader.grub.device = "nodev";
        fileSystems."/" = {
          device = "/dev/vda1";
          fsType = "ext4";
        };
      }
    ];
  };
in
eval.config.system.build.toplevel
