#
# LuCI theme using Material Design 3 color, shape, and elevation tokens.
#

include $(TOPDIR)/rules.mk

LUCI_TITLE:=OpenWrt25 LuCI theme
LUCI_DEPENDS:=+luci-base
LUCI_MINIFY_CSS:=0

PKG_LICENSE:=Apache-2.0
PKG_MAINTAINER:=ZASENJC

define Package/luci-theme-openwrt25/postinst
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	uci -q get luci.themes.OpenWrt25 >/dev/null || \
		uci -q set luci.themes.OpenWrt25="/luci-static/openwrt25"
	if [ "$${PKG_UPGRADE}" != 1 ]; then
		uci -q set luci.main.mediaurlbase="/luci-static/openwrt25"
	fi
	uci commit luci
	rm -f /tmp/luci-indexcache.*
	rm -rf /tmp/luci-modulecache/
	/etc/init.d/rpcd reload 2>/dev/null || true
}
exit 0
endef

define Package/luci-theme-openwrt25/postrm
#!/bin/sh
[ -n "$${IPKG_INSTROOT}" ] || {
	if [ "$$(uci -q get luci.main.mediaurlbase)" = "/luci-static/openwrt25" ]; then
		for fallback in Bootstrap OpenWrt2020 OpenWrt; do
			mediaurl="$$(uci -q get luci.themes.$$fallback)"
			[ -n "$$mediaurl" ] && break
		done
		uci -q set luci.main.mediaurlbase="$${mediaurl:-/luci-static/bootstrap}"
	fi
	uci -q delete luci.themes.OpenWrt25
	uci commit luci
	rm -f /tmp/luci-indexcache.*
	rm -rf /tmp/luci-modulecache/
	/etc/init.d/rpcd reload 2>/dev/null || true
}
exit 0
endef

include ../../luci.mk

# call BuildPackage - OpenWrt buildroot signature
