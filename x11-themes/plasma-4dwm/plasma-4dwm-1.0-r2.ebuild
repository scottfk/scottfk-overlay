# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# 20261212 - Created by Claude (claude.ai, Anthropic) - scottfk
# 20261212 - Rev bump for 4dwm-apply working without a display - Claude - scottfk
# 20261213 - Add 4Dwm IRIX (clogin) and CDE (dtlogin) SDDM themes behind USE=sddm - Claude - scottfk
# 20261213 - Keep the themes' shared Motif widgets once in files/sddm/common (pkgcheck DuplicateFiles) - Claude - scottfk

EAPI=8

DESCRIPTION="SGI 4Dwm/mwm-style KWin decoration and IRIX Indigo Magic color scheme"
HOMEPAGE="https://github.com/scottfk/scottfk-overlay"
S="${WORKDIR}"

LICENSE="GPL-2+"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+sddm"

RDEPEND="
	dev-qt/qttools:6[qdbus]
	kde-frameworks/kconfig:6
	kde-plasma/aurorae:6
	kde-plasma/plasma-workspace:6
	media-fonts/ibm-plex
	sddm? (
		dev-qt/qtdeclarative:6
		gui-apps/sddm
	)
"

src_install() {
	insinto /usr/share/kwin/decorations
	doins -r "${FILESDIR}"/kwin4_decoration_qml_4dwm

	insinto /usr/share/color-schemes
	doins "${FILESDIR}"/IndigoMagic.colors

	dobin "${FILESDIR}"/4dwm-apply

	if use sddm; then
		local theme
		for theme in 4dwm-irix 4dwm-cde; do
			insinto /usr/share/sddm/themes/${theme}
			doins -r "${FILESDIR}"/sddm/${theme}/.
			# Motif widgets shared by both themes.
			doins "${FILESDIR}"/sddm/common/*.qml
		done
	fi
}

pkg_postinst() {
	elog "Run 4dwm-apply as your own user to select the decoration, color"
	elog "scheme and IBM Plex Sans title font, and to pin off Plasma's"
	elog "automatic light/dark theme switching (which would reset them)."
	if use sddm; then
		elog
		elog "To use an SDDM theme, set it in /etc/sddm.conf.d/, e.g.:"
		elog "  [Theme]"
		elog "  Current=4dwm-irix    (or 4dwm-cde)"
		elog "Preview one without logging out:"
		elog "  sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/4dwm-irix"
	fi
}
