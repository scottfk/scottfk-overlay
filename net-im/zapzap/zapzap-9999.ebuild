# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# 20260923 - Switched from a bogus meson build (zapzap is a Python/setuptools
#   project, not meson) to distutils-r1, fixed RDEPEND USE flags, dropped
#   unused dev-python/dbus-python dep, removed copy-pasted cage-kiosk
#   SRC_URI/IUSE leftovers, and added desktop/icon/appdata install - Claude - scottfk

EAPI=8

PYTHON_COMPAT=( python3_{12..15} )
DISTUTILS_USE_PEP517="setuptools"
DISTUTILS_SINGLE_IMPL=1

inherit desktop distutils-r1 xdg

DESCRIPTION="WhatsApp desktop application written in PyQt6 + PyQt6-WebEngine"
HOMEPAGE="https://github.com/rafatosta/zapzap https://rtosta.com/zapzap"

if [[ "${PV}" == 9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/rafatosta/zapzap"
else
	SRC_URI="https://github.com/rafatosta/zapzap/archive/v${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="~amd64"
fi

LICENSE="GPL-3+"
SLOT="0"

RDEPEND="
	$(python_gen_cond_dep '
		dev-python/pyqt6[dbus,gui,svg,widgets,${PYTHON_USEDEP}]
		dev-python/pyqt6-webengine[widgets,${PYTHON_USEDEP}]
	')
"
DEPEND="${RDEPEND}"

src_install() {
	distutils-r1_src_install

	domenu share/applications/com.rtosta.zapzap.desktop
	doicon -s scalable share/icons/com.rtosta.zapzap.svg

	insinto /usr/share/metainfo
	doins share/metainfo/com.rtosta.zapzap.appdata.xml
}
