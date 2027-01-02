{ pkgs ? import <nixpkgs> { } }:

let
  repo = import ../../../default.nix { inherit pkgs; };
in
pkgs.testers.nixosTest {
  name = "xanmod-kernel-boot-vmtest";

  nodes.machine = { ... }: {
    imports = [ repo.nixosModules.kernel.xanmod ];

    exts.kernel.xanmod.enable = true;
    system.stateVersion = "25.11";
    virtualisation.writableStore = true;
    virtualisation.memorySize = 2048;
    boot.loader.grub.enable = false;
    boot.loader.systemd-boot.enable = true;
    fileSystems."/" = {
      device = "/dev/vda1";
      fsType = "ext4";
    };
  };

  testScript = ''
    machine.wait_for_unit("multi-user.target")

    uname_r = machine.succeed("uname -r").strip()
    print(f"Running kernel: {uname_r}")
    assert "xanmod" in uname_r, f"Expected XanMod kernel, got {uname_r}"

    assert machine.succeed("sysctl -n net.ipv4.tcp_congestion_control").strip() == "bbr"
    assert machine.succeed("sysctl -n net.core.default_qdisc").strip() == "fq"
    assert machine.succeed("sysctl -n net.core.rmem_max").strip() == "33554432"

    print("All XanMod runtime checks passed!")
  '';
}
