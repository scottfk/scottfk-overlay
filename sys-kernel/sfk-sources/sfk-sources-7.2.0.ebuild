# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI="8"
ETYPE="sources"
K_WANT_GENPATCHES="base extras"
K_GENPATCHES_VER="1"
K_NO_VERSION_CHECK=0

inherit kernel-2
detect_version
detect_arch

# Upstream ck no longer ships standalone patch files; 7.x-ck is distributed
# as a full fork of torvalds/linux (https://github.com/ckolivas/linux). The
# patch below is regenerated from that fork with:
#   git diff v${PV%.0}...v${PV%.0}-ck1 > sfk-sources-${PV}-ck1.patch
# (or, without a full clone: the GitHub compare API, e.g.
#  https://github.com/ckolivas/linux/compare/v7.2...v7.2-ck1.diff)
# Bump to a new -ck patch file (and PATCHES entry) whenever ck tags a new
# -ckN release for this kernel version.
CK_PV="ck1"

DESCRIPTION="Full sources including the Gentoo patchset plus Con Kolivas' ${CK_PV} scheduler/desktop patches"
HOMEPAGE="https://dev.gentoo.org/~mpagano/genpatches https://github.com/ckolivas/linux"
SRC_URI="${KERNEL_URI} ${GENPATCHES_URI} ${ARCH_URI}"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~m68k ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86"
IUSE="experimental"

PATCHES=(
	"${FILESDIR}/${P}-${CK_PV}.patch"
	# MuQSS's struct rq is missing the psi_irq_time field vanilla
	# psi.c requires; not yet fixed upstream as of -ck1. Drop once
	# a later -ckN release carries the fix.
	"${FILESDIR}/${P}-muqss-psi-irqtime.patch"
)

pkg_postinst() {
	kernel-2_pkg_postinst
	einfo "For more info on the Gentoo patchset, and how to report problems, see:"
	einfo "https://dev.gentoo.org/~mpagano/genpatches"
	einfo
	einfo "This kernel also carries Con Kolivas' ${CK_PV} patchset (MuQSS et al.)."
	einfo "See https://github.com/ckolivas/linux and http://kernel.kolivas.org"
}

pkg_postrm() {
	kernel-2_pkg_postrm
}
