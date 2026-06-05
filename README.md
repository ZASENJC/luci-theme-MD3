# luci-theme-MD3

OpenWrt 25 / LuCI 的 Material Design 3 风格主题，支持浅色 / 深色模式。

主题包在 `outputs/luci-theme-openwrt25` 目录中。安装后只改变 LuCI 后台外观，不修改网络、防火墙、无线、插件或系统服务配置。

## 快速安装

如果你已经有编译好的 `.ipk`：

```sh
scp luci-theme-openwrt25_*.ipk root@192.168.1.1:/tmp/
ssh root@192.168.1.1
opkg install /tmp/luci-theme-openwrt25_*.ipk
/etc/init.d/uhttpd restart
```

路由器地址不是 `192.168.1.1` 的话，请替换成自己的地址。

## 手动切换

LuCI 后台路径：

```text
系统 -> 系统 -> 语言和界面 -> 设计 -> OpenWrt25
```

SSH 命令：

```sh
uci set luci.main.mediaurlbase='/luci-static/openwrt25'
uci commit luci
/etc/init.d/uhttpd restart
```

## 从源码编译

把主题包复制进 OpenWrt 源码的 LuCI 主题目录：

```sh
cp -R outputs/luci-theme-openwrt25 /path/to/openwrt/feeds/luci/themes/
cd /path/to/openwrt
./scripts/feeds update luci
./scripts/feeds install luci-theme-openwrt25
make menuconfig
```

在菜单中选择：

```text
LuCI -> Themes -> luci-theme-openwrt25
```

编译：

```sh
make package/feeds/luci/luci-theme-openwrt25/compile V=s
```

## 恢复默认主题

```sh
uci set luci.main.mediaurlbase='/luci-static/bootstrap'
uci commit luci
/etc/init.d/uhttpd restart
```

卸载：

```sh
opkg remove luci-theme-openwrt25
/etc/init.d/uhttpd restart
```

## 说明

- `outputs/openwrt25-theme-preview.html` 是本地预览页面，不会安装到 OpenWrt。
- `outputs/luci-theme-openwrt25.tar.gz` 是主题源码包，适合复制到 OpenWrt 构建环境。
- 建议安装前确保 SSH 可登录。即使网页主题显示异常，也可以通过 SSH 恢复默认主题。
