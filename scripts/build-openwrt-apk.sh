#!/bin/sh
set -eu

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
PKG_NAME="${PKG_NAME:-luci-theme-openwrt25}"
PKG_VERSION="${PKG_VERSION:-1.0.1}"
IMAGE="${APK_BUILD_IMAGE:-alpine:edge}"
OUTPUT="${ROOT_DIR}/outputs/${PKG_NAME}-${PKG_VERSION}.apk"

docker run --rm \
	-v "${ROOT_DIR}:/src" \
	-e "PKG_NAME=${PKG_NAME}" \
	-e "PKG_VERSION=${PKG_VERSION}" \
	-e "OUTPUT=/src/outputs/${PKG_NAME}-${PKG_VERSION}.apk" \
	"${IMAGE}" \
	sh -ceu '
		SRC="/src/outputs/luci-theme-openwrt25"
		BUILD="/tmp/${PKG_NAME}-apk-root"
		SCRIPTS="/tmp/${PKG_NAME}-scripts"

		rm -rf "$BUILD" "$SCRIPTS" "$OUTPUT"
		mkdir -p \
			"$BUILD/etc/uci-defaults" \
			"$BUILD/lib/apk/packages" \
			"$BUILD/usr/share/ucode/luci/template/themes/openwrt25" \
			"$BUILD/www/luci-static/openwrt25" \
			"$BUILD/www/luci-static/resources" \
			"$SCRIPTS"

		cp "$SRC/root/etc/uci-defaults/30_luci-theme-openwrt25" "$BUILD/etc/uci-defaults/30_luci-theme-openwrt25"
		cp "$SRC/ucode/template/themes/openwrt25/footer.ut" "$BUILD/usr/share/ucode/luci/template/themes/openwrt25/footer.ut"
		cp "$SRC/ucode/template/themes/openwrt25/header.ut" "$BUILD/usr/share/ucode/luci/template/themes/openwrt25/header.ut"
		cp "$SRC/htdocs/luci-static/openwrt25/cascade.css" "$BUILD/www/luci-static/openwrt25/cascade.css"
		cp "$SRC/htdocs/luci-static/openwrt25/logo.svg" "$BUILD/www/luci-static/openwrt25/logo.svg"
		cp "$SRC/htdocs/luci-static/openwrt25/spinner.svg" "$BUILD/www/luci-static/openwrt25/spinner.svg"
		cp "$SRC/htdocs/luci-static/resources/menu-openwrt25.js" "$BUILD/www/luci-static/resources/menu-openwrt25.js"

		cat > "$BUILD/lib/apk/packages/${PKG_NAME}.list" <<EOF
/etc/uci-defaults/30_luci-theme-openwrt25
/lib/apk/packages/luci-theme-openwrt25.list
/usr/share/ucode/luci/template/themes/openwrt25/footer.ut
/usr/share/ucode/luci/template/themes/openwrt25/header.ut
/www/luci-static/openwrt25/cascade.css
/www/luci-static/openwrt25/logo.svg
/www/luci-static/openwrt25/spinner.svg
/www/luci-static/resources/menu-openwrt25.js
EOF

		cat > "$SCRIPTS/post-install" <<EOF
#!/bin/sh
[ "\${IPKG_NO_SCRIPT}" = "1" ] && exit 0
[ -s \${IPKG_INSTROOT}/lib/functions.sh ] || exit 0
. \${IPKG_INSTROOT}/lib/functions.sh
export root="\${IPKG_INSTROOT}"
export pkgname="luci-theme-openwrt25"
add_group_and_user
default_postinst
[ -n "\${IPKG_INSTROOT}" ] || {
	rm -f /tmp/luci-indexcache.*
	rm -rf /tmp/luci-modulecache/
	/etc/init.d/rpcd reload 2>/dev/null || true
	exit 0
}
EOF

		cat > "$SCRIPTS/pre-deinstall" <<EOF
#!/bin/sh
[ -s \${IPKG_INSTROOT}/lib/functions.sh ] || exit 0
. \${IPKG_INSTROOT}/lib/functions.sh
export root="\${IPKG_INSTROOT}"
export pkgname="luci-theme-openwrt25"
default_prerm
EOF

		cat > "$SCRIPTS/post-deinstall" <<EOF
#!/bin/sh
[ -n "\${IPKG_INSTROOT}" ] || {
	if [ "\$(uci -q get luci.main.mediaurlbase)" = "/luci-static/openwrt25" ]; then
		for fallback in Bootstrap OpenWrt2020 OpenWrt; do
			mediaurl="\$(uci -q get luci.themes.\$fallback)"
			[ -n "\$mediaurl" ] && break
		done
		uci -q set luci.main.mediaurlbase="\${mediaurl:-/luci-static/bootstrap}"
	fi
	uci -q delete luci.themes.OpenWrt25
	uci commit luci
	rm -f /tmp/luci-indexcache.*
	rm -rf /tmp/luci-modulecache/
	/etc/init.d/rpcd reload 2>/dev/null || true
}
EOF

		cat > "$SCRIPTS/post-upgrade" <<EOF
#!/bin/sh
export PKG_UPGRADE=1
[ "\${IPKG_NO_SCRIPT}" = "1" ] && exit 0
[ -s \${IPKG_INSTROOT}/lib/functions.sh ] || exit 0
. \${IPKG_INSTROOT}/lib/functions.sh
export root="\${IPKG_INSTROOT}"
export pkgname="luci-theme-openwrt25"
add_group_and_user
default_postinst
[ -n "\${IPKG_INSTROOT}" ] || {
	rm -f /tmp/luci-indexcache.*
	rm -rf /tmp/luci-modulecache/
	/etc/init.d/rpcd reload 2>/dev/null || true
	exit 0
}
EOF

		chmod 0755 "$BUILD/etc/uci-defaults/30_luci-theme-openwrt25" "$SCRIPTS"/*
		find "$BUILD" -type d -exec chmod 0755 {} +
		find "$BUILD" -type f ! -path "$BUILD/etc/uci-defaults/30_luci-theme-openwrt25" -exec chmod 0644 {} +

		apk mkpkg \
			--files "$BUILD" \
			--info "name:${PKG_NAME}" \
			--info "version:${PKG_VERSION}" \
			--info "description:OpenWrt25 LuCI theme" \
			--info "arch:noarch" \
			--info "license:Apache-2.0" \
			--info "origin:local/luci-theme-MD3" \
			--info "maintainer:ZASENJC" \
			--info "url:https://github.com/openwrt/luci" \
			--info "depends:libc luci-base" \
			--info "provides:${PKG_NAME}-any" \
			--script "post-install:${SCRIPTS}/post-install" \
			--script "pre-deinstall:${SCRIPTS}/pre-deinstall" \
			--script "post-deinstall:${SCRIPTS}/post-deinstall" \
			--script "post-upgrade:${SCRIPTS}/post-upgrade" \
			--output "$OUTPUT"
	'

echo "Built ${OUTPUT}"
