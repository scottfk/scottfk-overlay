# 20260619 - Created by Claude (claude.ai, Anthropic) - scottfk
# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# Upstream has no tags and explicitly does not support zip/tarball
# downloads (README: "downloading source as a ZIP file is not
# supported" -- their build process expects a git checkout). Hence
# this is a live (-9999) ebuild via git-r3 rather than a versioned one.
inherit linux-mod-r1 git-r3 udev

DESCRIPTION="Out-of-tree driver for the Realtek RTL8188GU (RTL8710B) 802.11n USB WLAN adapter"
HOMEPAGE="https://github.com/lwfinger/rtl8188gu"
EGIT_REPO_URI="https://github.com/lwfinger/rtl8188gu.git"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"
IUSE=""

# Driver talks directly to cfg80211 (ioctl_cfg80211.c) rather than
# mac80211, and is of course USB-only.
CONFIG_CHECK="~CFG80211 ~USB"

# Needed by the installed udev rule to flip the dongle out of
# CD-ROM/storage mode (0bda:1a2b) into WiFi mode (0bda:b711).
RDEPEND="sys-apps/usb_modeswitch"

src_prepare() {
	default

	# Linux >=6.15 removed kbuild support for the legacy EXTRA_CFLAGS /
	# EXTRA_LDFLAGS variables. This driver's Makefile uses *only* those
	# (never ccflags-y) for all of its -I/-D flags -- e.g. the one
	# pointing at include/ (drv_types.h) or hal/phydm/ (halrf_kfree.h
	# et al) -- so on modern kernels those flags are silently dropped
	# and the build fails with "fatal error: ...: No such file".
	# Bridge EXTRA_CFLAGS/EXTRA_LDFLAGS into ccflags-y/ldflags-y, and
	# also add the same include roots again as absolute paths (since
	# the $(src)-relative forms don't reliably resolve for every
	# object file once routed through kbuild's nested-directory
	# object list here).
	if ! grep -q '^ccflags-y += \$(EXTRA_CFLAGS)$' Makefile; then
		sed -i \
			-e '/^obj-\$(CONFIG_RTL8710BU) := \$(MODULE_NAME)\.o$/a\
ccflags-y += $(EXTRA_CFLAGS)\
ldflags-y += $(EXTRA_LDFLAGS)\
ccflags-y += -I'"${S}"'/include -I'"${S}"'/platform -I'"${S}"'/hal/btc -I'"${S}"'/hal/phydm' \
			Makefile || die "failed to patch Makefile for ccflags-y/ldflags-y"

		grep -q '^ccflags-y += \$(EXTRA_CFLAGS)$' Makefile \
			|| die "ccflags-y bridge patch did not apply (upstream Makefile structure changed?)"
	fi

	# Linux >=6.15 removed del_timer_sync(); the replacement is timer_delete_sync().
	sed -i 's/\bdel_timer_sync\b/timer_delete_sync/g' \
		include/osdep_service_linux.h || die

	# The driver defines its own struct sha256_state and sha256_init() in
	# rtw_security.{h,c}.  On kernels where linux/netdevice.h pulls in
	# crypto/sha2.h (via linux/bpf.h → linux/security.h → …), those names
	# collide: the kernel already has struct sha256_state at crypto/sha2.h:100
	# and sha256_init(struct sha256_ctx *) at crypto/sha2.h:341, which has a
	# different parameter type.  Rename the driver-private copies to avoid
	# the clash.
	sed -i \
		-e 's/\bstruct sha256_state\b/struct rtw_sha256_state/g' \
		-e 's/\bsha256_init\b/rtw_sha256_init/g' \
		include/rtw_security.h core/rtw_security.c || die

	# Linux >=7.0 renamed from_timer() to timer_container_of().  Same
	# parameters, different name.  Append a compat shim to the common Linux
	# service header so every driver .c file that includes it gets the alias.
	# (#define STRUCT_PACKED is the last real line before the closing guard.)
	sed -i 's|^#define STRUCT_PACKED .*|&\
\
/* Linux >=7.0 renamed from_timer to timer_container_of */\
#ifndef from_timer\
#define from_timer(var, t, field) timer_container_of(var, t, field)\
#endif|' include/osdep_service_linux.h || die

	# Five cfg80211 ops API changes in kernels >=6.3/7.x.  Use perl (always
	# available in a Gentoo build environment) for reliable multi-line editing.
	#
	#  • cfg80211_ch_switch_notify: the 4th arg (count) added in 6.3 was
	#    later dropped; kernel 7.x takes 3 args again.
	#  • set_wiphy_params: gained int radio_idx as 2nd parameter.
	#  • set_tx_power:     gained int radio_idx after struct wireless_dev *wdev.
	#  • get_tx_power:     gained int radio_idx and unsigned int link_id before *dbm.
	#  • set_monitor_channel: gained struct net_device *dev as 2nd parameter.
	perl -i -0pe '
		s/cfg80211_ch_switch_notify\(adapter->pnetdev, &chdef, 0, 0\)/cfg80211_ch_switch_notify(adapter->pnetdev, &chdef, 0)/g;
		s/(cfg80211_rtw_set_wiphy_params\(struct wiphy \*wiphy, )(u32 changed\))/${1}int radio_idx, $2/g;
		s/(cfg80211_rtw_set_txpower\(struct wiphy \*wiphy,.*?\t)(enum nl80211_tx_power_setting)/${1}int radio_idx,\n\t$2/s;
		s/(cfg80211_rtw_get_txpower\(struct wiphy \*wiphy,.*?)(int \*dbm\))/${1}int radio_idx,\n\tunsigned int link_id,\n\t$2/s;
		s/(cfg80211_rtw_set_monitor_channel\(struct wiphy \*wiphy.*?)(\t, struct cfg80211_chan_def \*chandef)/$1\t, struct net_device *dev\n$2/s;
	' os_dep/linux/ioctl_cfg80211.c || die
}

src_compile() {
	local modlist=( 8188gu )
	local modargs=(
		ARCH="$(tc-arch-kernel)"
		KSRC="${KV_OUT_DIR}"
		KVER="${KV_FULL}"
	)

	linux-mod-r1_src_compile
}

src_install() {
	linux-mod-r1_src_install

	udev_dorules "${FILESDIR}"/70-rtl8188gu-modeswitch.rules
}

pkg_postinst() {
	linux-mod-r1_pkg_postinst
	udev_reload

	elog "Installed a udev rule that auto-switches the dongle from"
	elog "CD-ROM/storage mode (0bda:1a2b) into WiFi mode (0bda:b711)"
	elog "via sys-apps/usb_modeswitch. Unplug/replug the dongle (or"
	elog "reboot) for it to take effect."
	elog
	elog "Load the module with: modprobe 8188gu"
}
