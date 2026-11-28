#!/bin/bash
#==============================================================
# diy-part2.sh - feeds 更新后、加载 config 后执行
# 作用: 改默认 IP、关闭 DHCP、加 luci-app-amlogic、打 fullcone 补丁
# 源码: 官方 OpenWrt openwrt-25.12 稳定分支
#==============================================================

# ---------- 1. 设置默认 LAN IP = 192.168.10.188 ----------
default_ip="192.168.10.188"
ip_regex="^((25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)\.){3}(25[0-5]|2[0-4][0-9]|[01]?[0-9][0-9]?)$"
if [[ "${1}" =~ ${ip_regex} ]]; then
    default_ip="${1}"
fi
echo "==> 设置默认 IP: ${default_ip}"
sed -i "/lan) ipad=\${ipaddr:-/s/\${ipaddr:-\"[^\"]*\"}/\${ipaddr:-\"${default_ip}\"}/" package/base-files/*/bin/config_generate

# ---------- 2. 设置 root 默认密码 = password ----------
sed -i 's/root:::0:99999:7:::/root:$1$V4UetPzk$CYXluq4wUazHjmCDBCqXF.::0:99999:7:::/g' package/base-files/files/etc/shadow

# ---------- 3. 关闭 DHCP + IPv6 RA/DHCPv6 (旁路由模式) ----------
# 通过 uci-defaults 在首次启动时写入 (见 openwrt_files/etc/uci-defaults)

# ---------- 4. 追加源码信息 ----------
echo "DISTRIB_SOURCEREPO='github.com/openwrt/openwrt'" >> package/base-files/files/etc/openwrt_release
echo "DISTRIB_SOURCEBRANCH='openwrt-25.12'" >> package/base-files/files/etc/openwrt_release

# ---------- 5. 添加 luci-app-amlogic (晶晨宝盒) ----------
rm -rf package/luci-app-amlogic
git clone --depth=1 -b main https://github.com/ophub/luci-app-amlogic.git package/luci-app-amlogic

# ---------- 6. 打 fullcone 补丁 (openwrt-sonic-fullcone) ----------
# 支持官方 25.12 + 内核 6.12, 一键自动识别内核打补丁
echo "==> 应用 sonic fullcone 补丁"
./scripts/feeds update -a
./scripts/feeds install -a
curl -sSL https://raw.githubusercontent.com/mufeng05/openwrt-sonic-fullcone/master/add_sonic_fullcone.sh | bash

# ---------- 7. 追加包配置 (podkop 相关, config 里已写核心依赖) ----------
cat >> .config <<'EOF'
CONFIG_PACKAGE_podkop=y
CONFIG_PACKAGE_luci-app-podkop=y
CONFIG_PACKAGE_luci-app-mosdns=y
CONFIG_PACKAGE_luci-app-amlogic=y
EOF

# ---------- 8. ccache 加速 ----------
if [[ "${2}" == "true" ]]; then
    sed -i '/CONFIG_DEVEL/d;/CONFIG_CCACHE/d' .config
    echo "CONFIG_DEVEL=y" >> .config
    echo "CONFIG_CCACHE=y" >> .config
fi

echo "==> diy-part2.sh 完成"
