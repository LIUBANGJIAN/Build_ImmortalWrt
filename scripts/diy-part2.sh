#!/bin/bash
# 采用安全判断，防止部分版本因路径微调而导致整个编译中断
if [ -d "package/base-files/files/etc/apk/repositories.d" ]; then
    sed -i 's,https://downloads.immortalwrt.org,https://mirrors.pku.edu.cn/immortalwrt,g' package/base-files/files/etc/apk/repositories.d/*.list
fi

if [ -f "package/base-files/files/bin/config_generate" ]; then
    sed -i 's/192.168.1.1/192.168.10.1/g' package/base-files/files/bin/config_generate
    sed -i 's/ImmortalWrt/MyRouter/g' package/base-files/files/bin/config_generate
else
    echo "提示: 未直接找到 config_generate 文件，尝试通过全局查找替换..."
    find package/ -name "config_generate" -exec sed -i 's/192.168.1.1/192.168.10.1/g' {} \;
    find package/ -name "config_generate" -exec sed -i 's/ImmortalWrt/MyRouter/g' {} \;
fi

# 开箱即用：默认启用 TCP BBR 拥塞控制（内核模块 tcp_bbr 由 kmod-tcp-bbr 提供）
# 通过 base-files 落一份 /etc/sysctl.d 配置，开机由 /etc/init.d/sysctl 统一应用
if [ -d "package/base-files/files/etc/sysctl.d" ]; then
    cat > package/base-files/files/etc/sysctl.d/99-tcp-bbr.conf <<'EOF'
# 默认使用 BBR 拥塞控制（需镜像内包含 kmod-tcp-bbr / tcp_bbr.ko）
net.ipv4.tcp_congestion_control=bbr
EOF
    echo "提示: 已写入 /etc/sysctl.d/99-tcp-bbr.conf，默认拥塞控制为 bbr"
else
    echo "提示: 未找到 package/base-files/files/etc/sysctl.d，跳过 BBR 默认值写入"
fi

# 修复编译失败: small feed 的 xray-core 26.11.9 的 go.mod 要求 go >= 1.27，
# 而 ImmortalWrt 25.12 官方默认 Go 工具链仍为 1.26.12（会报 "go.mod requires go >= 1.27"）。
# 官方 feeds/packages/lang/golang 已提供 golang1.27 主机工具链，按上游文档将 xray-core 显式指向它。
if [ -f "feeds/small/xray-core/Makefile" ]; then
    if grep -q '^PKG_BUILD_DEPENDS:=golang/host' "feeds/small/xray-core/Makefile"; then
        sed -i 's#^PKG_BUILD_DEPENDS:=golang/host#PKG_BUILD_DEPENDS:=golang1.27/host#' "feeds/small/xray-core/Makefile"
        echo "提示: xray-core 已改用 golang1.27 工具链编译（go.mod 要求 go >= 1.27）"
    fi
fi
