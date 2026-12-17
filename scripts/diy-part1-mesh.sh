#!/bin/bash
# 异地组网精简版：仅注入必需的最小软件源，其余组件（Netbird/WireGuard/ttyd/open-vm-tools 等）
# 均来自 ImmortalWrt 官方默认 feeds，无需额外源。
sed -i '1i src-git taskplan https://github.com/sirpdboy/luci-app-taskplan' feeds.conf.default
