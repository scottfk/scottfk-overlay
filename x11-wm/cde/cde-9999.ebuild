# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# 20261001 - Created by Claude (claude.ai, Anthropic) - scottfk

EAPI=8

inherit autotools flag-o-matic git-r3 pam systemd

DESCRIPTION="The Common Desktop Environment, the classic UNIX desktop"
HOMEPAGE="https://sourceforge.net/projects/cdesktopenv/ https://sourceforge.net/p/cdesktopenv/wiki/Home/"
EGIT_REPO_URI="https://git.code.sf.net/p/cdesktopenv/code"

# The autotools tree lives in the cde/ subdirectory of the repository.
S="${WORKDIR}/${P}/cde"

LICENSE="LGPL-2+"
SLOT="0"
KEYWORDS=""

# Each L10N flag needs the matching *.UTF-8 locale generated at build time.
CDE_LOCALES=( de:de_DE it:it_IT fr:fr_FR es:es_ES ja:ja_JP zh-CN:zh_CN zh-TW:zh_TW )
IUSE="+doc misc-fixed l10n_de l10n_es l10n_fr l10n_it l10n_ja l10n_zh-CN l10n_zh-TW"

# Upstream has no test suite.
RESTRICT="test"

COMMON_DEPEND="
	<dev-lang/tcl-9:0=
	dev-db/lmdb:=
	media-libs/libjpeg-turbo:0=
	net-libs/libtirpc:=
	sys-libs/libutempter
	sys-libs/pam
	virtual/libcrypt:=
	virtual/libiconv
	x11-libs/libICE
	x11-libs/libSM
	x11-libs/libX11
	x11-libs/libXau
	x11-libs/libXdmcp
	x11-libs/libXext
	x11-libs/libXinerama
	x11-libs/libXmu
	x11-libs/libXpm
	x11-libs/libXrender
	x11-libs/libXScrnSaver
	x11-libs/libXt
	>=x11-libs/motif-2.3:0=
"
DEPEND="
	${COMMON_DEPEND}
	x11-base/xorg-proto
	x11-misc/xbitmaps
"
# ksh, cpp, xrdb, m4 and compress are also called at runtime by CDE scripts,
# tooltalk (tt_type_comp) and dtsession; rpcbind is needed by ttsession/dtcm.
RDEPEND="
	${COMMON_DEPEND}
	acct-group/mail
	app-arch/ncompress
	app-shells/ksh
	net-nds/rpcbind
	sys-devel/m4
	x11-apps/sessreg
	x11-apps/xrdb
	x11-apps/xset
	x11-misc/xbitmaps
"
BDEPEND="
	app-alternatives/lex
	app-alternatives/yacc
	app-arch/ncompress
	app-shells/ksh
	app-text/opensp
	dev-lang/perl
	net-libs/rpcsvc-proto
	sys-devel/m4
	virtual/pkgconfig
	x11-apps/bdftopcf
	x11-apps/mkfontscale
	x11-apps/sessreg
	x11-apps/xrdb
"

# Historical CDE layout: everything self-contained under /usr/dt, with
# system config in /etc/dt and runtime state in /var/dt.
CDE_PREFIX="/usr/dt"

PATCHES=()

cde_wanted_locales() {
	local l
	use doc && echo en_US
	for l in "${CDE_LOCALES[@]}"; do
		use "l10n_${l%%:*}" && echo "${l#*:}"
	done
}

pkg_setup() {
	[[ ${MERGE_TYPE} == binary ]] && return

	# The help/dtinfo docs and the localized message catalogs are compiled
	# with the real locale active; a missing locale fails deep in the build.
	local loc missing=() have
	have=$(locale -a 2>/dev/null | tr '[:upper:]' '[:lower:]')
	for loc in $(cde_wanted_locales); do
		grep -qxE "${loc,,}\.utf-?8" <<< "${have}" || missing+=( "${loc}.UTF-8" )
	done
	if [[ ${#missing[@]} -gt 0 ]]; then
		eerror "The following locales are required to build CDE with your USE flags"
		eerror "but are not generated on this system:"
		eerror "    ${missing[*]}"
		eerror "Add them to /etc/locale.gen and run locale-gen."
		die "missing locales: ${missing[*]}"
	fi
}

src_prepare() {
	default

	# Debian-style mitigation: dtappgather is installed setuid root only so
	# it can create per-user dirs under /var/dt/appconfig/appmanager. We make
	# that dir sticky/world-writable instead (see src_install), so don't let
	# the install hook try to chown/chmod it.
	sed -i -E '/^\s+-?(chown root|chmod 4755)\s.*dtappgather/d' \
		programs/dtsearchpath/dtappg/Makefile.am || die

	# Ditto for dtmail's chgrp/chmod; handled explicitly in src_install.
	sed -i -E '/chgrp mail .*dtmail/d' programs/dtmail/dtmail/Makefile.am || die

	AT_M4DIR="m4" eautoreconf
}

src_configure() {
	# Upstream is known-good on GCC 13 era defaults (Ubuntu Noble packaging);
	# GCC 14+ turned a handful of legacy-C warnings into errors and GCC 15/16
	# default to C23 / C++20, which this 1990s Motif codebase predates.
	append-cflags -std=gnu17 -fpermissive
	append-cxxflags -std=gnu++17
	# Debian builds with LTO off as well.
	filter-lto

	local l myeconfargs=(
		--prefix="${EPREFIX}${CDE_PREFIX}"
		--exec-prefix="${EPREFIX}${CDE_PREFIX}"
		--bindir="${EPREFIX}${CDE_PREFIX}/bin"
		--libdir="${EPREFIX}${CDE_PREFIX}/lib"
		--includedir="${EPREFIX}${CDE_PREFIX}/include"
		--datadir="${EPREFIX}${CDE_PREFIX}/share"
		--mandir="${EPREFIX}${CDE_PREFIX}/share/man"
		--sysconfdir="${EPREFIX}/etc"
		--localstatedir="${EPREFIX}/var"
		--with-cde-config-dir="${EPREFIX}/etc/dt"
		--with-cde-state-dir="${EPREFIX}/var/dt"
		--with-pam-dir="${EPREFIX}/etc/pam.d"
		--with-tcl="${ESYSROOT}/usr/$(get_libdir)"
		--disable-static
		$(use_enable doc docs)
	)
	use misc-fixed && myeconfargs+=( --enable-misc-fixed )

	# These are plain AC_ARG_ENABLEs that switch on for *any* value, even
	# --disable-foo, so only ever pass the enable form.
	local -A l10n_opt=(
		[de]=german [it]=italian [fr]=french [es]=spanish
		[ja]=japanese [zh-CN]=chinese [zh-TW]=chinese-tw
	)
	for l in "${!l10n_opt[@]}"; do
		use "l10n_${l}" && myeconfargs+=( --enable-${l10n_opt[${l}]} )
	done

	econf "${myeconfargs[@]}"
}

src_install() {
	emake DESTDIR="${D}" install

	find "${ED}" -name '*.la' -delete || die

	# Use Gentoo's PAM stacks instead of upstream's (which references the
	# removed pam_lastlog module).
	newpamd "${FILESDIR}"/dtlogin.pam dtlogin
	newpamd "${FILESDIR}"/dtsession.pam dtsession

	# Per-user app manager dirs are created here by dtappgather; see
	# src_prepare for why this replaces the setuid bit.
	keepdir /var/dt/appconfig/appmanager
	fperms 1777 /var/dt/appconfig/appmanager
	keepdir /var/spool/calendar

	# dtmail needs group mail to lock the system mail spool.
	fowners :mail ${CDE_PREFIX}/bin/dtmail
	fperms 2755 ${CDE_PREFIX}/bin/dtmail

	newenvd "${FILESDIR}"/99cde.envd 99cde

	newinitd "${FILESDIR}"/dtlogin.initd dtlogin
	newconfd "${FILESDIR}"/dtlogin.confd dtlogin
	systemd_dounit contrib/rc/systemd/dtlogin.service

	# Session entry for other display managers (sddm, lightdm, ...).
	insinto /usr/share/xsessions
	doins contrib/desktopentry/cde.desktop

	dodoc README.md CONTRIBUTORS HISTORY
}

pkg_postinst() {
	elog "CDE is installed under ${EROOT}${CDE_PREFIX}. Run 'env-update && source /etc/profile'"
	elog "to pick up PATH/MANPATH in existing shells."
	elog
	elog "ToolTalk (ttsession) and the calendar (dtcm) require rpcbind:"
	elog "    rc-update add rpcbind default && rc-service rpcbind start"
	elog
	elog "To log in via another display manager, choose the 'CDE' session."
	elog "To use CDE's own login manager instead:"
	elog "    rc-update add dtlogin default   (instead of display-manager)"
	elog
	elog "For the classic look, also consider the 100dpi bitmap fonts:"
	elog "    media-fonts/font-adobe-100dpi media-fonts/font-bh-100dpi"
	elog "(with \"FontPath\" entries for them in your xorg.conf)."
}
