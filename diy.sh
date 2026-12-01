#!/bin/bash
set -euo pipefail

# 拉取第三方软件包，供后续 feeds 安装和 Kconfig 扫描使用。
git clone --depth=1 https://github.com/vernesong/OpenClash.git package/OpenClash
git clone --depth=1 https://github.com/nikkinikki-org/OpenWrt-nikki.git package/OpenWrt-nikki
git clone --depth=1 https://github.com/jerrykuku/luci-theme-argon.git package/luci-theme-argon
git clone --depth=1 https://github.com/jerrykuku/luci-app-argon-config.git package/luci-app-argon-config

# 修改 ImmortalWrt 25.12 的系统时区默认值。
config_generate=package/base-files/files/bin/config_generate
sed -i \
    -e "s/\.timezone='GMT0'/\.timezone='CST-8'/" \
    -e "s/\.zonename='UTC'/\.zonename='Asia\/Shanghai'/" \
    "$config_generate"
grep -Fq ".timezone='CST-8'" "$config_generate"
grep -Fq ".zonename='Asia/Shanghai'" "$config_generate"

# 在新安装的 LuCI 中默认使用简体中文。
install -d files/etc/uci-defaults
cat > files/etc/uci-defaults/99-luci-default-language <<'EOF'
#!/bin/sh
uci -q set luci.main.lang='zh_cn' || exit 1
uci -q commit luci
EOF
chmod 0755 files/etc/uci-defaults/99-luci-default-language
