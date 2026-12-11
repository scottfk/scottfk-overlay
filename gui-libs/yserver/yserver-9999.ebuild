# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# 20260617 - Created by Claude (claude.ai, Anthropic) - scottfk
# 20260907 - Removed LightDM config snippet and related pkg_postinst warnings - Claude - scottfk
# 20260907 - Swapped Budgie xsession entry for KDE Plasma - Claude - scottfk
# 20261110 - pushd into ${S} around cargo_live_src_unpack (cargo.eclass regression) - Claude - scottfk
# 20261111 - Dropped dead seat USE/seatd dep (upstream removed libseat; --features libseat now fails) - Claude - scottfk
# 20261111 - Removed plasma-yserver xsession entry (SDDM can't launch yserver; it just
#   ran Plasma on Xorg) - Claude - scottfk
# 20261111 - Install starty launcher, yserver(1)/starty(1) man pages and setup.md; RDEPEND on xauth - Claude - scottfk
# 20261211 - Drop KEYWORDS (live ebuild; unmask via package.accept_keywords) - Claude - scottfk
# 20261211 - Wrap header lines over 120 chars (pkgcheck) - Claude - scottfk

EAPI=8

CRATES=""

inherit cargo git-r3

DESCRIPTION="A modern X11 server written from scratch in Rust"
HOMEPAGE="https://github.com/joske/yserver"
EGIT_REPO_URI="https://github.com/joske/yserver.git"
EGIT_BRANCH="master"

LICENSE="MIT"
SLOT="0"

# Runtime-only: shaderc (glslc) is used at runtime for GLSL→SPIR-V
# compilation, not at build time.  The Rust crates vendor their own
# shaderc bindings but link against the system libshaderc.
DEPEND="
	x11-libs/libxshmfence
	x11-libs/libxkbcommon
	dev-libs/libinput
	media-libs/fontconfig
	virtual/libudev
	media-libs/shaderc
"
# starty mints the session's MIT-MAGIC-COOKIE-1 with xauth
RDEPEND="
	${DEPEND}
	x11-apps/xauth
"

BDEPEND="
	|| ( dev-lang/rust dev-lang/rust-bin )
	app-text/scdoc
"

src_unpack() {
	git-r3_src_unpack
	# Fetch crate deps into CARGO_HOME; network sandbox must be
	# disabled (FEATURES="-network-sandbox") for live ebuilds.
	# 20261110 cargo.eclass stopped pushd'ing into ${S}
	pushd "${S}" >/dev/null || die
	cargo_live_src_unpack
	popd >/dev/null || die
}

src_compile() {
	cargo_src_compile --bin yserver

	# Same as upstream's `just man`, with DOCDIR pointing at our docdir
	local page
	for page in yserver starty; do
		sed "s|@DOCDIR@|${EPREFIX}/usr/share/doc/${PF}|g" \
			"docs/man/${page}.1.scd" > "${T}/${page}.1.scd" || die
		scdoc < "${T}/${page}.1.scd" > "${T}/${page}.1" || die
	done
}

src_install() {
	dobin target/*/yserver starty
	doman "${T}"/yserver.1 "${T}"/starty.1

	# No xsession entry: SDDM has no per-session X server setting, so an
	# entry here would only start the session on Xorg.  Use starty from a
	# free VT instead.

	dodoc README.md docs/high-level-design.md docs/setup.md
}

pkg_postinst() {
	ewarn "yserver is experimental pre-release software."
	ewarn "It opens DRM/KMS and input devices directly (no seat manager):"
	ewarn "your user must be in both the 'video' and 'input' groups."
	ewarn ""
	ewarn "Start it from a free text console, not a display manager, e.g.:"
	ewarn "    starty startplasma-x11"
	ewarn "Logs go to ~/.local/state/yserver/.  See starty(1)."
	ewarn ""
	ewarn "GLX_EXT_texture_from_pixmap does NOT work with the NVIDIA"
	ewarn "proprietary driver, so KWin's OpenGL compositor can't run;"
	ewarn "disable compositing for Plasma.  Nouveau may work on some cards."
}
