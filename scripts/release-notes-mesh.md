- **用途**: 异地组网精简版 —— 只保留 Netbird / WireGuard 组网与运维诊断所需组件
- **ImmortalWrt 版本**: @IMMORTALWRT_VERSION@（上游基线 @IMMORTALWRT_SOURCE@；分支 openwrt-25.12）
- **组网**: `netbird`、`wireguard-tools`、`luci-proto-wireguard`
- **运维 / 诊断**: `luci-app-ttyd`、`luci-app-taskplan`、`htop`、`iperf3`、`ethtool-full`、`open-vm-tools`
- **网络加速**: `kmod-nft-offload`（软件流量卸载，LuCI 防火墙页）、`kmod-nft-fullcone`（全锥 NAT）、`kmod-tcp-bbr`（BBR 拥塞控制，已默认启用）
- **依赖源**: ImmortalWrt 25.12 官方 feeds（netbird / open-vm-tools / ttyd / wireguard 均在其内）+ `sirpdboy/luci-app-taskplan`
- **内核**: @KERNEL_VERSION@（上游稳定版，系列 6.12）
- **架构**: x86-64 generic
- **构建时间**: @BUILD_TIME@（北京时间）
- **构建产物**: [Actions Artifacts](@ARTIFACTS_URL@)
- **与另一版的关系**: 本 Release 的 Tag 为 `v25.12-Mesh-<日期-时间>`，与全能版 `v25.12-Ultimate-<日期-时间>` 完全独立，互不覆盖
- **保留策略**: 仅保留最近 3 个成功构建且不超过 3 天的 Release，更早的自动删除

> 镜像说明：`squashfs` 支持恢复出厂 / 保留配置；`ext4` 根分区可用空间更大。UEFI 与「传统 BIOS」镜像按目标主板的引导方式任选其一。
> 全锥 NAT 需在 网络 → 防火墙 → 常规设置 中手动勾选开启；BBR 已默认启用。
