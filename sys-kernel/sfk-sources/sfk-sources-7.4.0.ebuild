# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# 20261211 - DESCRIPTION under 80 chars - Claude - scottfk

EAPI="8"
ETYPE="sources"
K_WANT_GENPATCHES="base extras experimental"
K_GENPATCHES_VER="1"
K_NO_VERSION_CHECK=0

# USE=experimental pulls in Gentoo's experimental genpatches, minus any
# alternative CPU scheduler (BMQ/PDS "Project C", 50xx_*BMQ*): it replaces
# the same core scheduler code MuQSS does and conflicts with the ck patch.
# Appended, not assigned, so a UNIPATCH_EXCLUDE from the command line holds.
UNIPATCH_EXCLUDE+=" *BMQ* *PDS*"

inherit kernel-2
detect_version
detect_arch

# Upstream ck no longer ships standalone patch files; 7.x-ck is distributed
# as a full fork of torvalds/linux (https://github.com/ckolivas/linux).
# ck rarely re-tags (-ckN) but keeps pushing fixes and stable merges to his
# X.Y-ck branch, so this follows that branch's head (CK_COMMIT) instead of
# his tags. The patch is ck's own delta on top of the newest stable release
# he has merged (CK_BASE), regenerated with:
#   git diff v${CK_BASE}...${CK_COMMIT} > ${P}-${CK_PV}.patch
# (or, without a full clone, the GitHub compare API, e.g.
#  https://github.com/ckolivas/linux/compare/v7.2.7...c4a430336955.diff)
# CK_PV is git-describe style: ck's CKVERSION plus the branch commit.
# ~/bin/big-update.bash cuts a new revision whenever the branch moves.
CK_PV="ck1-g18c9f5281ab2"
CK_COMMIT="18c9f5281ab285710fd4e151ef8a6944d83afe14"
CK_BASE="7.4"

DESCRIPTION="Gentoo kernel sources with Con Kolivas' ${CK_PV} patchset"
HOMEPAGE="https://dev.gentoo.org/~mpagano/genpatches https://github.com/ckolivas/linux"
SRC_URI="${KERNEL_URI} ${GENPATCHES_URI} ${ARCH_URI}"
KEYWORDS="~alpha ~amd64 ~arm ~arm64 ~hppa ~loong ~m68k ~mips ~ppc ~ppc64 ~riscv ~s390 ~sparc ~x86"
IUSE="experimental"

PATCHES=(
	"${FILESDIR}/${P}-${CK_PV}.patch"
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
