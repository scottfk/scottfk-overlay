# 20261104 - Created by Claude (claude.ai, Anthropic) - scottfk
# 20261127 - Manual version bump by scottfk
# 20261213 - LibreOfficeDev 27.2.0.0.alpha1 prerelease, SLOT=dev to coexist with stable - Claude - scottfk
# 20261226 - Bump to 27.2.0.1 (RC1), which drops the LibreOfficeDev naming - Claude - scottfk
# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit prefix unpacker xdg

# Prereleases come from the testing/ tree. Alphas and betas are branded
# "LibreOfficeDev" (/opt/libreofficedev27.2, lodevbasis27.2-*), but RCs use the
# release naming, e.g.
# testing/27.2.0/deb/x86_64/LibreOffice_27.2.0.1_Linux_x86-64_deb.tar.gz
# Either way everything is namespaced by the x.y version (/opt/libreoffice27.2,
# libreoffice27.2-*.desktop, ...), so it can live beside the stable slot.
MY_PV="$(ver_cut 1-3)"
MY_FV="$(ver_cut 1-4)"
LO_SLOT="$(ver_cut 1-2)"
LO_NAME="libreoffice${LO_SLOT}"
LO_BASIS="libobasis${LO_SLOT}"
MY_P="LibreOffice_${MY_FV}_Linux_x86-64_deb"
BASE_SRC_URI="https://download.documentfoundation.org/libreoffice/testing/${MY_PV}/deb"

DESCRIPTION="A full office productivity suite. Binary package (development prerelease)"
HOMEPAGE="https://www.libreoffice.org"
SRC_URI_AMD64="
	${BASE_SRC_URI}/x86_64/${MY_P}.tar.gz
"
SRC_URI="
	amd64? ( ${SRC_URI_AMD64} )
"
S="${WORKDIR}"

LICENSE="LGPL-3"
SLOT="dev"
KEYWORDS="-* ~amd64"
IUSE="java offlinehelp python"

# "en:en-US" for mapping from Gentoo "en" to upstream "en-US" etc.
LANGUAGES_HELP=(
	en-GB en:en-US
)
LANGUAGES=(
	${LANGUAGES_HELP[@]}
)

handle_lang() {
	local lang helppack langpack

	for lang in ${LANGUAGES_HELP[@]}; do
		SRC_URI+=" l10n_${lang%:*}? (
			offlinehelp? (
				${BASE_SRC_URI}/x86_64/${MY_P}_helppack_${lang#*:}.tar.gz
			)
		)"
	done
	for lang in ${LANGUAGES[@]}; do
		if [[ ${lang%:*} != en ]]; then
			SRC_URI+=" l10n_${lang%:*}? (
				${BASE_SRC_URI}/x86_64/${MY_P}_langpack_${lang#*:}.tar.gz
			)"
		fi
		IUSE+=" l10n_${lang%:*}"
	done
}
handle_lang

RDEPEND="
	acct-group/libreoffice
	acct-user/libreoffice
	app-accessibility/at-spi2-core:2
	app-arch/unzip
	app-arch/zip
	app-crypt/mit-krb5
	dev-libs/glib:2
	>=dev-libs/gobject-introspection-1.82.0-r2
	|| (
		<dev-libs/libxml2-2.14
		dev-libs/libxml2-compat:2
	)
	dev-libs/libxslt
	dev-libs/nspr
	dev-libs/nss
	dev-qt/qtmultimedia:6
	gnome-base/dconf
	media-fonts/liberation-fonts
	media-libs/fontconfig
	media-libs/freetype
	media-libs/gstreamer:1.0
	media-libs/mesa[egl(+)]
	media-plugins/gst-plugins-meta:1.0
	net-dns/avahi
	net-print/cups
	sys-apps/dbus
	sys-devel/gcc:*
	sys-fs/e2fsprogs
	sys-libs/glibc
	virtual/zlib:=
	virtual/libcrypt
	virtual/opengl
	x11-libs/cairo[X]
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:3[X]
	x11-libs/libICE
	x11-libs/libSM
	x11-libs/libX11
	x11-libs/libXext
	x11-libs/libXinerama
	x11-libs/libXrandr
	x11-libs/libXrender
	x11-libs/pango
	|| ( x11-misc/xdg-utils kde-plasma/kde-cli-tools )
	java? ( >=virtual/jre-1.8 )
"
RESTRICT="test strip"

QA_PREBUILT="opt/* usr/*"

src_unpack() {
	default

	BINPKG_BASE=$(find "${WORKDIR}" -mindepth 1 -maxdepth 1 -name 'LibreOffice_*_deb' -type d -print || die)
	BINPKG_BASE="${BINPKG_BASE##${WORKDIR}}"
	[[ -z ${BINPKG_BASE} ]] && die "Failed to detect binary package directory!"

	# We don't package Firebird anymore
	rm "${WORKDIR}"/${BINPKG_BASE}/DEBS/${LO_BASIS}-firebird*_amd64.deb || die

	# The GNOME and KDE integration .debs are a mix of both:
	# 1) VCLs (GUI backends), and
	# 2) Actual DE integration (which needs KF5 and so on)
	#
	# For now, we always install the GTK one, and don't install the Qt
	# one (as it's Qt5-based).
	#
	# KDE integration itself also requires KF5 as of 25.2.0, so we choose not to use it.
	# Can revisit when it's KF6-based.
	rm "${WORKDIR}"/${BINPKG_BASE}/DEBS/${LO_BASIS}-kde-integration*_amd64.deb || die

	# Bundled Python is used (3.10 as of 25.2.0), so no need for system dependency.
	if ! use python ; then
		rm "${WORKDIR}"/${BINPKG_BASE}/DEBS/${LO_BASIS}-python-script-provider*_amd64.deb || die
	fi

	# The downloaded .deb has a DEBS/ directory with e.g. libreoffice27.2_27.2.0.1-1_amd64.deb
	# and many other .debs for each component.
	readarray -t -d '' debs < <(find "${WORKDIR}" -name '*.deb' -type f -print0 || die)

	local deb
	for deb in "${debs[@]}" ; do
		unpack_deb "${deb}"
	done
}

src_prepare() {
	default

	cat <<-EOF > "${T}"/50-${PN}-${SLOT} || die
	SEARCH_DIRS_MASK="@GENTOO_PORTAGE_EPREFIX@/opt/${LO_NAME}"
	EOF
	eprefixify "${T}"/50-${PN}-${SLOT}
}

src_install() {
	dodir /usr /opt
	mv "${S}"/usr/local/* "${S}"/usr || die
	cp -aR "${S}"/opt/* "${ED}"/opt/ || die
	cp -aR "${S}"/usr/* "${ED}"/usr/ || die
	rmdir "${ED}"/usr/local || die

	# Convenience link (bug #954332), slotted so it can't clash with the
	# stable slot's /usr/bin/libreoffice-bin
	dosym ${LO_NAME} /usr/bin/${PN}-${SLOT}

	# prevent revdep-rebuild from attempting to rebuild all the time
	insinto /etc/revdep-rebuild
	doins "${T}/50-${PN}-${SLOT}"
}
