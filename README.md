# 🚀 ImmortalWrt 25.12 稳定版全能云编译项目

基于 **GitHub Actions** 的云端自动化编译系统，采用现代化工程解耦架构，致力于打造高扩展、开箱即用的全能型软路由固件。

---

## ✨ 核心特性

- **最新稳定内核**：基于官方 **ImmortalWrt 25.12** 稳定版分支，自带 APK 软件包管理器与现代化特性。
- **专业架构设计**：采用标准的 `1个工作流 + 2个脚本 + 1个配置文件` 模块化解耦，逻辑清晰，易于维护。
- **全平台完美兼容**：
  - **物理机**：完美支持常见软路由、工控机、台式机物理网卡。
  - **主流虚拟机**：原生内置 **VMware**（`open-vm-tools` + `vmxnet3`）、**PVE / KVM**（`VirtIO` 半虚拟化网卡/磁盘）及 **Hyper-V** 全套驱动。
- **极速国内加速**：底层自动对接**北京大学开源镜像站**，彻底告别海外服务器下载慢、编译超时的问题。
- **智能时间戳命名**：每次编译出的固件自动附带内核版本与北京时间戳（如 `immortalwrt-25.12-x86_64-6.12.121-20261219-0444-generic-squashfs-combined-efi.img.gz`），清晰可辨，永不覆盖。
- **Release 精确版本号**：每次构建时从 `openwrt-25.12` 分支祖先 tag 自动解析上游最近正式版（如 `25.12.2`，自动排除 `rc`），Release 标题显示为 `ImmortalWrt 25.12.2 x86-64 · 全能版（内核 6.12.121）`，正文同时标注源码领先提交数与短哈希。
- **双重产物分发**：支持同时上传至 **GitHub Actions Artifacts** 产物库以及自动发布到 **GitHub Releases** 页面；Release 每次编译独立建 Tag（`v25.12-Ultimate-<日期-时间>` / `v25.12-Mesh-<日期-时间>`），只保留最近 3 个且不超过 3 天，自动清理更早的 Release 与 Tag。
- **完整镜像 + 软件源**：每次发布包含传统 BIOS / UEFI 的 squashfs / ext4 四个镜像，以及单独打包的软件包合集 `packages-<内核>-x86_64.tar.xz`；说明中同时提供 GitHub 直链与 `https://gh-proxy.com/` 加速链接。

---

## 📦 内置精选插件与工具

本项目默认集成了丰富的实用网络、组网与系统工具：

| 分类 | 插件 / 工具名称 | 中文说明 |
| :--- | :--- | :--- |
| **网络代理** | `luci-app-passwall` | 经典科学网络代理客户端 |
| **组网互联** | `Netbird` / `WireGuard` | 现代高安全性组网与异地组网工具 |
| **实用面板** | `luci-app-lucky` | 聚合反向代理、内网穿透与 DDNS 工具 |
| **存储与分享** | `luci-app-openlist2` | 高性能多网盘挂载与文件列表服务 |
| **系统运维** | `luci-app-ttyd` | 网页端安全命令行终端（Web Shell） |
| **计划管理** | `luci-app-taskplan` | 路由后台定时任务面板 |
| **音视频转码** | `luci-app-rtp2httpd` | IPTV 组播转单播工具 |
| **诊断与加速** | `htop`, `iperf3`, `ethtool-full`, `Turbo ACC` | 进程管理、网络测速、网卡调优及网络加速 |

---

## 🧩 两套编译产物（两个独立工作流）

| 工作流 | 定位 | 配置文件 | 产物标识 |
| :--- | :--- | :--- | :--- |
| `build-openwrt.yml` | **全能版**：上述全部插件与工具 | `configs/x86_64.config` | Artifact `ImmortalWrt-Ultimate-x86_64-*`，Release Tag `v25.12-Ultimate-<日期-时间>` |
| `build-openwrt-mesh.yml` | **异地组网精简版**：仅保留 Netbird / WireGuard、`luci-app-ttyd`、`luci-app-taskplan`、`htop`、`iperf3`、`ethtool-full`、`open-vm-tools`，外加网络加速内核依赖 `kmod-nft-offload`、`kmod-nft-fullcone`（全锥 NAT）、`kmod-tcp-bbr`（BBR） | `configs/x86_64-mesh.config` | Artifact `ImmortalWrt-Mesh-x86_64-*`，Release Tag `v25.12-Mesh-<日期-时间>` |

两个工作流共享 `scripts/diy-part2.sh`（北大镜像源 + 默认 IP/主机名修改）与 `scripts/publish-release.sh`（生成说明、发布 Release、清理过期 Release）；`diy-part1.sh` 与 `diy-part1-mesh.sh` 按各自所需最小软件源分别注入；发布说明模板分别为 `scripts/release-notes-ultimate.md`、`scripts/release-notes-mesh.md`。

> 说明：ImmortalWrt 25.12 的官方 luci / packages 源中已**不再提供** `luci-app-turboacc` 包，其能力已并入防火墙页面：流量卸载（`kmod-nft-offload`，firewall4 默认依赖、开箱即用）、全锥 NAT / NAT6（需选中 `kmod-nft-fullcone` 后页面才出现勾选项）、BBR 拥塞控制（`kmod-tcp-bbr`，该包自带 `/etc/sysctl.d/12-tcp-bbr.conf`，且 `diy-part2.sh` 会额外落一份 `/etc/sysctl.d/99-tcp-bbr.conf`，开机默认即为 bbr；页面无切换项）。Shortcut-FE / Fast Classifier 依赖 iptables 时代接口，fw4 下不再提供。

---

## 📂 项目目录结构说明

```text
├── .github/
│   └── workflows/
│       ├── build-openwrt.yml      # 🤖 全能版编译流水线 (支持定时、手动、多机型矩阵与时区校准)
│       └── build-openwrt-mesh.yml # 🛰️ 异地组网精简版编译流水线
├── configs/
│   ├── x86_64.config              # ⚙️ x86_64 全能版配置与插件/驱动勾选清单
│   └── x86_64-mesh.config         # ⚙️ x86_64 异地组网精简版配置
└── scripts/
    ├── diy-part1.sh               # 🔌 全能版第三方软件源（Feeds）注入脚本
    ├── diy-part1-mesh.sh          # 🔌 精简版最小软件源注入脚本（仅 taskplan）
    ├── diy-part2.sh               # 🛠️ 系统底层修改脚本（国内镜像源加速、默认 IP 与时区调整）
    ├── publish-release.sh         # 📤 生成 Release 说明（直链/gh-proxy 加速表）、发布并清理过期 Release
    ├── release-notes-ultimate.md  # 📝 全能版发布说明模板
    └── release-notes-mesh.md      # 📝 异地组网版发布说明模板
```
