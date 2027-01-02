# XanMod 内核模块

该模块在 `dot-exts` 中提供 XanMod 内核与 BBRv3 网络调优。内核包使用模块目录内 npins 锁定的 nixpkgs，避免随各主机 nixpkgs pin 漂移。

## 使用方式

Flake 配置导入并启用模块：

```nix
modules = [
  dot-exts.nixosModules.kernel.xanmod
];

exts.kernel.xanmod.enable = true;
```

传统导入方式可使用 `dot-exts.kernel.xanmod.nixosModule`，然后设置相同选项。

## 行为

启用 `exts.kernel.xanmod.enable` 后，模块会：

- 将 `boot.kernelPackages` 设为独立 pin 提供的 `linux_xanmod_latest`，并过滤与当前内核源码冲突的 backport patch。
- 加载 `tcp_bbr`，将 TCP 拥塞控制设为 `bbr`，默认 qdisc 设为 `fq`。
- 应用 BBR、TCP/UDP 缓冲区、ECN、MTU 探测和连接追踪相关 sysctl。
- 将登录会话 soft/hard `nofile` 限制设为 `1048576`。

该选项默认关闭；需要 XanMod 的主机必须显式启用。此模块独立于 `kernel.cachyos`，一台主机应只启用一个内核发行版模块。

## 测试

运行 `./kernel/xanmod/tests/run-tests.sh`，依次执行静态检查、内核/toplevel 构建和 VM 启动测试。VM 测试需要可用的 KVM 支持；构建时可使用 `cache.nixos.org`。
