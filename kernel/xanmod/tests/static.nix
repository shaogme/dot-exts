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
      }
    ];
  };
  config = eval.config;
  nofileLimits = builtins.filter
    (limit: limit.item == "nofile" && limit.value == "1048576")
    config.security.pam.loginLimits;
in
pkgs.runCommand "test-kernel-xanmod-static" { } ''
  kernel_name=${pkgs.lib.escapeShellArg config.boot.kernelPackages.kernel.name}
  if [[ "$kernel_name" != *xanmod* ]]; then
    echo "FAIL: Expected XanMod kernel package, got: $kernel_name"
    exit 1
  fi

  congestion_control=${pkgs.lib.escapeShellArg config.boot.kernel.sysctl."net.ipv4.tcp_congestion_control"}
  if [[ "$congestion_control" != "bbr" ]]; then
    echo "FAIL: TCP congestion control is not BBR"
    exit 1
  fi

  default_qdisc=${pkgs.lib.escapeShellArg config.boot.kernel.sysctl."net.core.default_qdisc"}
  if [[ "$default_qdisc" != "fq" ]]; then
    echo "FAIL: Default qdisc is not fq"
    exit 1
  fi

  kernel_modules=${pkgs.lib.escapeShellArg (builtins.toString config.boot.kernelModules)}
  if [[ "$kernel_modules" != *tcp_bbr* ]]; then
    echo "FAIL: tcp_bbr is missing from boot.kernelModules"
    exit 1
  fi

  if [[ "${toString (builtins.length nofileLimits)}" -ne 2 ]]; then
    echo "FAIL: Expected soft and hard nofile limits of 1048576"
    exit 1
  fi

  touch "$out"
''
