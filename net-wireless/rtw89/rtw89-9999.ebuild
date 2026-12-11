# 20260625 - Created by Claude (claude.ai, Anthropic) - scottfk
# 20261211 - Drop KEYWORDS (live ebuild) and empty IUSE; inherit toolchain-funcs - Claude - scottfk
# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

# No tagged releases; build embeds the git HEAD hash via -DGIT_COMMIT so a
# proper git checkout is required (zip/tarball downloads won't work).
inherit linux-mod-r1 git-r3 toolchain-funcs

DESCRIPTION="Out-of-tree rtw89 driver with RTL8922AU (Wi-Fi 7 / 802.11be USB) support"
HOMEPAGE="https://github.com/morrownr/rtw89"
EGIT_REPO_URI="https://github.com/morrownr/rtw89.git"

LICENSE="GPL-2"
SLOT="0"

# mac80211 and USB subsystem must be enabled.  The out-of-tree modules carry
# a _git suffix (rtw89_core_git.ko etc.) so they coexist with any in-kernel
# rtw89 driver without module-name collisions.
CONFIG_CHECK="~MAC80211 ~USB"

src_prepare() {
	default
}

src_compile() {
	# All modules share one top-level kbuild invocation.  The Makefile
	# already uses ccflags-y and obj-m, so no Makefile patching is needed.
	# DGIT_COMMIT requires $(src)/.git — present because we use git-r3.
	# ARCH must use the kernel's name (x86) not portage's (amd64);
	# tc-arch-kernel handles the translation.
	emake \
		ARCH="$(tc-arch-kernel)" \
		KVER="${KV_FULL}" \
		-C "${KV_OUT_DIR}" \
		M="${S}" \
		modules || die
}

src_install() {
	# kbuild places all .ko files directly in ${S} (the M= directory).
	insinto "/lib/modules/${KV_FULL}/extra/rtw89"
	doins "${S}"/*.ko

	# Firmware for all chip variants.  FWDIR in upstream's Makefile also
	# defaults to /lib/firmware/rtw89, so the driver's request_firmware()
	# calls find the files here.
	insinto /lib/firmware/rtw89
	doins firmware/*.bin
	doins firmware/LICENCE.rtlwifi_firmware.txt
}

pkg_postinst() {
	# Rebuild the module dependency map so the _git modules are discoverable.
	if [[ -z ${ROOT} || ${ROOT} == "/" ]]; then
		depmod -a "${KV_FULL}"
	fi

	elog "ASUS ROG USB-BE92 (RTL8922AU, USB ID 0b05:1bcf):"
	elog "  modprobe rtw89_8922au_git"
	elog
	elog "All modules use a _git suffix to coexist with in-kernel rtw89"
	elog "drivers (rtw89_core_git.ko vs rtw89_core.ko, etc.)."
}
