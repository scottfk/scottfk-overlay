# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# 20261212 - Created by Claude (claude.ai, Anthropic) - scottfk
# 20261212 - Rev bump for 4dwm-apply working without a display - Claude - scottfk

EAPI=8

DESCRIPTION="SGI 4Dwm/mwm-style KWin decoration and IRIX Indigo Magic color scheme"
HOMEPAGE="https://github.com/scottfk/scottfk-overlay"
S="${WORKDIR}"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-qt/qttools:6[qdbus]
	kde-frameworks/kconfig:6
	kde-plasma/aurorae:6
	kde-plasma/plasma-workspace:6
	media-fonts/ibm-plex
"

src_install() {
	insinto /usr/share/kwin/decorations
	doins -r "${FILESDIR}"/kwin4_decoration_qml_4dwm

	insinto /usr/share/color-schemes
	doins "${FILESDIR}"/IndigoMagic.colors

	dobin "${FILESDIR}"/4dwm-apply
}

pkg_postinst() {
	elog "Run 4dwm-apply as your own user to select the decoration, color"
	elog "scheme and IBM Plex Sans title font, and to pin off Plasma's"
	elog "automatic light/dark theme switching (which would reset them)."
}
