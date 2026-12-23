- **定位**: 全能版 —— ImmortalWrt @IMMORTALWRT_VERSION@ x86_64，集成常用插件与全套物理机 / 虚拟化驱动（物理机、VMware、PVE/KVM、Hyper-V）
- **ImmortalWrt 版本**: @IMMORTALWRT_VERSION@（上游基线 @IMMORTALWRT_SOURCE@；分支 openwrt-25.12）
- **代理 / 组网**: `luci-app-passwall`（`xray-core` 等核心由 `kenzok8/small` 提供）、`luci-app-wireguard`、`wireguard-tools`、`netbird`、`luci-app-socat`
- **应用 / 服务**: `luci-app-openlist2`、`luci-app-lucky`、`luci-app-rtp2httpd`、`luci-app-frps`、`luci-app-fileassistant`、`luci-app-taskplan`
- **终端 / 诊断**: `luci-app-ttyd`、`luci-app-netdata`、`htop`、`iftop`、`iperf3`、`tcpdump`、`ethtool-full`、`pciutils`、`usbutils`、`nano`、`sudo`、`open-vm-tools`
- **依赖源**: ImmortalWrt 25.12 官方 feeds + `kenzok8/small`（代理核心）
- **网络加速**: 防火墙页流量卸载（`kmod-nft-offload`）；BBR 默认拥塞控制写入 `/etc/sysctl.d/99-tcp-bbr.conf`
- **内核**: @KERNEL_VERSION@（上游稳定版，系列 6.12）
- **架构**: x86-64 generic
- **构建时间**: @BUILD_TIME@（北京时间）
- **构建产物**: [Actions Artifacts](@ARTIFACTS_URL@)
- **与另一版的关系**: 本 Release 的 Tag 为 `v25.12-Ultimate-<日期-时间>`，与异地组网版 `v25.12-Mesh-<日期-时间>` 完全独立，互不覆盖
- **保留策略**: 仅保留最近 3 个成功构建且不超过 3 天的 Release，更早的自动删除

> 镜像说明：`squashfs` 支持恢复出厂 / 保留配置；`ext4` 根分区可用空间更大，方便 `opkg install` 扩展。UEFI 与「传统 BIOS」镜像按目标主板的引导方式任选其一。
