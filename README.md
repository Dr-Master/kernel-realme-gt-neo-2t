# RMX3357 Droidspaces 内核（NeoCore 4.19 + KernelSU-Next）

面向真我 GT Neo2T（RMX3357 / MT6893）的 Linux 4.19.191 自定义内核，目标固件为 `RMX3357_13.1.0.500(CN01)`（Android 13 / realme UI 4.0）。本仓库直接 fork 自 [NeoCore](https://github.com/gimgiwer/kernel-realme-gt-neo-2t)，基于其 main 分支（提交 `9e2f0789`）继续维护，在 NeoCore 基础上加入 Droidspaces 所需的内核特性，保留 KernelSU-Next，不包含 Magisk。

## 内核来源

- 本仓库 fork 自 [NeoCore](https://github.com/gimgiwer/kernel-realme-gt-neo-2t)，保留其完整内核源码与提交历史。
- NeoCore 基于 [Realme 官方 AndroidT 内核源码](https://github.com/realme-kernel-opensource/realme_X7max_GTneo_GTneo2T-AndroidT-kernel-source)（Linux 4.19.191）及对应 [vendor 源码](https://github.com/realme-kernel-opensource/realme_X7max_GTneo_GTneo2T-AndroidT-vendor-source)（提交 `d345e9be`）。
- Droidspaces 配置与内核补丁参考 [Droidspaces-OSS](https://github.com/pu-han/Droidspaces-OSS) 的非 GKI 文档。

## 内核特性

- **Root 与隐藏**：KernelSU-Next v3.4.2、BakaSU、SuSFS v1.5.5，Manual hook；SELinux Enforcing。
- **Droidspaces 容器支持**：PID、NET、IPC、UTS、USER、cgroup 命名空间；SysV IPC 与 POSIX 消息队列；cgroup devices、freezer、pids、CFS bandwidth、CPUACCT、cpuset；devtmpfs、OverlayFS、tmpfs xattr/ACL、FUSE、TUN、loop、ext4。
- **容器网络**：veth、bridge、macvlan、nftables、IPv4/IPv6 NAT、TCPMSS、conntrack；支持 NAT、host、macvlan 等容器网络模式。
- **Vendor 兼容**：保留 MediaTek/Realme vendor KABI 偏移；预编译 Wi-Fi、蓝牙、GPS、FM 等模块可正常加载。
- **网络与存储**：WireGuard、BBR/Westwood/CUBIC、fq_codel/CAKE、nftables flow offload、CIFS、USB NCM/串口等（继承自 NeoCore）。
- **调度与功耗**：NeoCore 的调度、触控加速、功耗配置与 UFS/TCP 调优。

## 本项目的改动

相对 NeoCore main（`9e2f0789`）的改动：

- 在 `custom_rmx3357.config` 中启用 Droidspaces 所需的 `CONFIG_SYSVIPC`、`CONFIG_IP6_NF_NAT`、`CONFIG_IP6_NF_TARGET_MASQUERADE`。
- 在 `sched.h` 中调整 arm64 的 SysV IPC 字段位置，保持原有 `task_struct` 字段偏移与 vendor KABI 不变。
- 在 `cgroup.c` 中适配 Droidspaces 的 cgroup v1 `noprefix` 前缀软链接处理。
- 在 `release_rmx3357.config` 中启用 `CONFIG_DYNAMIC_DEBUG`，保证依赖 `__dynamic_pr_debug` 的预编译 vendor 模块可以加载。
- 保留 KernelSU-Next 与 SuSFS，不注入 Magisk；使用 release 配置构建内核、boot 镜像和匹配的内核模块。
- 提供 VINTF 兼容性模块和可选的 release 配套模块。

## 模块

- `rmx3357-vintf-fix.zip`：VINTF 兼容性模块，用于解决开机后出现的“您的设备内部出现了问题”弹窗，需通过 KernelSU-Next 安装。
- `rmx3357-neocore-droidspaces-companion.zip`：可选的 release 配套模块，提供 NeoCore 的功耗/调度同步、UFS/TCP 调优、ART 参数调整和匹配的可加载内核模块；内置 WebUI，可在 KernelSU-Next 管理器中查看状态、切换功耗模式、加载额外内核模块。

## 配套模块 WebUI

`rmx3357-neocore-droidspaces-companion.zip` 自带一个简单 WebUI（`webroot/index.html`），安装并重启后在 KernelSU-Next 管理器中打开「模块 → NeoCore Droidspaces 配套模块 → 打开」即可使用，无需额外安装 App：

- 查看内核版本、固件版本、当前功耗模式、`power_sync.sh` 状态与 ART 参数。
- 切换功耗模式（超级省电 / 省电 / 平衡 / GT），对应 `/proc/sys/kernel/sched_power_profile`。系统切换功耗模式时，`power_sync.sh` 会自动同步并覆盖手动设置。
- 查看已加载内核模块，点击按钮或输入模块名，通过 `neocore-modprobe` 加载额外内核模块（用于外置 USB 网卡、CAN、SDR、USB 串口等；手机自带的 Wi-Fi、蓝牙、GPS 无需在此加载）。

WebUI 需要支持 WebUI 功能的 KernelSU-Next 管理器（如 v3.4.2）。

## 发布文件

- `boot-rmx3357-neocore-droidspaces.img`：32 MiB boot 镜像，包含内核与 KernelSU-Next，SELinux Enforcing。
- `boot-rmx3357-stock-500.img`：原厂 `RMX3357_13.1.0.500(CN01)` 回滚 boot 镜像。
- `rmx3357-vintf-fix.zip`：用于解决开机后“您的设备内部出现了问题”弹窗的 VINTF 兼容性模块。
- `rmx3357-neocore-droidspaces-companion.zip`：可选的 release 配套模块。

## 安装

前提：Bootloader 已解锁，并已备份原厂 boot 镜像。

```bash
adb reboot fastboot
fastboot flash boot boot-rmx3357-neocore-droidspaces.img
fastboot reboot
```

首次启动后：

1. 安装 KernelSU-Next v3.4.2 管理器（可从 KernelSU-Next 的 Releases 页面获取）。
2. 在 KernelSU-Next 管理器中为 Droidspaces 授予 root 权限。
3. 安装 `rmx3357-vintf-fix.zip`，然后重启。也可以在 root shell 中执行：

```bash
ksud module install rmx3357-vintf-fix.zip
```

4. 可选：安装 `rmx3357-neocore-droidspaces-companion.zip` 并重启。

回滚原厂内核：

```bash
adb reboot fastboot
fastboot flash boot boot-rmx3357-stock-500.img
fastboot reboot
```

## 构建

1. 本仓库已包含完整的 NeoCore 4.19.191 内核源码及本项目改动。Realme AndroidT vendor 源码不在 NeoCore 仓库内，需要按 NeoCore 的说明单独准备。
2. 使用 AOSP Clang `r416183b` 构建；配置好工具链后，按 NeoCore 的说明运行 `build_kernel.sh`，使用 release 配置。

内核源码包含大小写冲突的文件名，请在大小写敏感的 Linux 文件系统上编译。

## 注意事项

- 仅适用于 `RMX3357_13.1.0.500(CN01)`；其他固件版本需要匹配对应的 boot 镜像和内核模块。
- 本内核不包含 Magisk，root 由 KernelSU-Next 提供。
- `rmx3357-neocore-droidspaces-companion.zip` 为可选配套模块，不安装不影响内核、KernelSU-Next 和 Droidspaces 的基本使用。
- 使用 KernelSU-Next 时请保持 `rmx3357-vintf-fix.zip` 模块启用；删除或禁用后，系统的 VINTF 兼容性检查会恢复为原厂规则，开机弹窗会重新出现。
- 如遇启动问题，可刷入 `boot-rmx3357-stock-500.img` 恢复原厂内核。

## 许可证与署名

本仓库是 NeoCore 的 fork，保留上游的 `LICENSE`、`COPYING` 等协议文件，并基于以下上游项目：

- [NeoCore](https://github.com/gimgiwer/kernel-realme-gt-neo-2t)：项目原创代码采用 GPL-3.0-or-later；Linux 内核整体采用 GPL-2.0-only（含 Linux syscall exception）。
- [Realme 内核源码](https://github.com/realme-kernel-opensource/realme_X7max_GTneo_GTneo2T-AndroidT-kernel-source) 与 [vendor 源码](https://github.com/realme-kernel-opensource/realme_X7max_GTneo_GTneo2T-AndroidT-vendor-source)：GPL-2.0。
- [Droidspaces-OSS](https://github.com/pu-han/Droidspaces-OSS)：GPL-3.0；其内核配置与补丁遵循原项目协议。
- [KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next)：项目 GPL-3.0，内核部分 GPL-2.0。

本仓库新增的内核改动以 GPL-2.0 发布；模块脚本与文档如无特别说明以 GPL-3.0-or-later 发布。再分发内核镜像时，请保留本仓库的源码改动、构建脚本及上述署名信息。
