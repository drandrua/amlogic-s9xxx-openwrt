#!/bin/bash
#==============================================================
# diy-part1.sh - feeds 更新前执行
# 作用: 添加第三方 feed 源、clone 第三方软件包到 package/ 目录
# 源码: 官方 OpenWrt openwrt-25.12 稳定分支
#==============================================================

# ---------- 1. 添加第三方 feed 源 ----------
# podkop (itdoginfo, 基于 sing-box 的分流)
echo "src-git podkop https://github.com/itdoginfo/podkop.git" >> feeds.conf.default

# ---------- 2. clone 第三方包到 package 目录 (不走 feed, 直接集成) ----------

# luci-app-mosdns (sbwml v5 分支, 支持 apk)
if [ ! -d "package/luci-app-mosdns" ]; then
    rm -rf feeds/packages/net/v2ray-geodata 2>/dev/null
    git clone --depth=1 https://github.com/sbwml/luci-app-mosdns -b v5 package/luci-app-mosdns
    git clone --depth=1 https://github.com/sbwml/v2ray-geodata package/v2ray-geodata
fi

# golang 升级 (mosdns/sing-box 编译需要新版 go)
rm -rf feeds/packages/lang/golang
git clone --depth=1 https://github.com/sbwml/packages_lang_golang -b 24.x feeds/packages/lang/golang

# ---------- 3. clone awg 3.1 三件套 (源码集成, 内核模块与固件天然匹配) ----------
# 注意: 必须分别 clone 到 package/ 根下, 不能整体放一个子目录, 否则编译系统不识别
git clone --depth=1 https://github.com/Slava-Shchipunov/awg-openwrt.git /tmp/awg-src
cp -r /tmp/awg-src/kmod-amneziawg      package/kmod-amneziawg
cp -r /tmp/awg-src/amneziawg-tools     package/amneziawg-tools
cp -r /tmp/awg-src/luci-proto-amneziawg package/luci-proto-amneziawg
rm -rf /tmp/awg-src
