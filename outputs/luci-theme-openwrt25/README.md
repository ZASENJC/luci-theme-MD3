# luci-theme-openwrt25

这是一个给 OpenWrt 25 / LuCI 使用的 Material Design 3 风格主题。

安装后，路由器后台会变成更现代的界面，并自动适配系统的浅色 / 深色模式。它只是 LuCI 主题，不会修改网络、防火墙、无线、插件或系统配置。

## 适合谁

- 想给 OpenWrt 后台换一个简洁主题的用户
- 使用 OpenWrt 25.x 和 LuCI 的设备
- 希望主题安装后直接可用，不想手动改很多配置的用户

## 安装前准备

你需要：

- 一台已经安装 LuCI 的 OpenWrt 路由器
- 路由器的 SSH 登录权限
- 已编译好的 `luci-theme-openwrt25_*.ipk` 文件

下面命令默认路由器地址是 `192.168.1.1`。如果你的路由器不是这个地址，请替换成自己的地址。

## 方式一：安装 ipk 包

这是最适合普通用户的安装方式。

1. 把主题包上传到路由器：

```sh
scp luci-theme-openwrt25_*.ipk root@192.168.1.1:/tmp/
```

2. 登录路由器：

```sh
ssh root@192.168.1.1
```

3. 安装主题：

```sh
opkg install /tmp/luci-theme-openwrt25_*.ipk
```

4. 重启 LuCI 网页服务：

```sh
/etc/init.d/uhttpd restart
```

安装完成后刷新浏览器页面即可。首次安装时，主题会自动注册并切换为 `OpenWrt25`。

## 手动切换主题

如果页面没有自动切换，可以在 LuCI 后台选择：

```text
系统 -> 系统 -> 语言和界面 -> 设计 -> OpenWrt25
```

也可以通过 SSH 执行：

```sh
uci set luci.main.mediaurlbase='/luci-static/openwrt25'
uci commit luci
/etc/init.d/uhttpd restart
```

## 方式二：从 OpenWrt 源码编译

如果你自己编译 OpenWrt 固件，可以把本主题放到 LuCI 主题目录中：

```sh
cp -R luci-theme-openwrt25 /path/to/openwrt/feeds/luci/themes/
cd /path/to/openwrt
./scripts/feeds update luci
./scripts/feeds install luci-theme-openwrt25
make menuconfig
```

在菜单中选择：

```text
LuCI -> Themes -> luci-theme-openwrt25
```

然后编译：

```sh
make package/feeds/luci/luci-theme-openwrt25/compile V=s
```

编译完成后，把生成的 `.ipk` 安装到路由器即可。

## 卸载和恢复默认主题

如果想卸载主题：

```sh
opkg remove luci-theme-openwrt25
/etc/init.d/uhttpd restart
```

如果卸载后界面异常，或想手动恢复默认 Bootstrap 主题：

```sh
uci set luci.main.mediaurlbase='/luci-static/bootstrap'
uci commit luci
/etc/init.d/uhttpd restart
```

## 常见问题

**安装后页面没变化**

先强制刷新浏览器，或清理浏览器缓存；然后执行：

```sh
/etc/init.d/uhttpd restart
```

**后台找不到 OpenWrt25 主题**

确认主题是否安装成功：

```sh
opkg list-installed | grep luci-theme-openwrt25
uci get luci.themes.OpenWrt25
```

**安装 ipk 时报错**

通常是 `.ipk` 和路由器架构或系统版本不匹配。请使用适合你设备架构和 OpenWrt 版本的安装包。

## 说明

- 本主题只负责 LuCI 外观，不接管系统功能。
- `openwrt25-theme-preview.html` 是本地预览页面，不会安装到 OpenWrt，也不会修改路由器状态页数据。
- 建议安装前保留 SSH 登录方式。即使网页主题显示异常，也可以通过 SSH 恢复默认主题。
