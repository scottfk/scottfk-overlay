# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# 20261126 - Created by Claude (claude.ai, Anthropic) - scottfk

EAPI=8

CRATES=""

inherit cargo git-r3

DESCRIPTION="Bash/POSIX-compatible shell written in Rust"
HOMEPAGE="https://github.com/reubeno/brush"
EGIT_REPO_URI="https://github.com/reubeno/brush.git"

# Crate deps are MIT/Apache-2.0/Unicode etc.; not enumerated for a live ebuild
LICENSE="MIT"
SLOT="0"
KEYWORDS=""
IUSE="experimental"

# Pure Rust: no system libraries linked.  brush-shell's MSRV is 1.95.
BDEPEND="
	|| ( >=dev-lang/rust-1.95.0 >=dev-lang/rust-bin-1.95.0 )
"

# Upstream's suite diffs against bash and needs ptys; not sandbox-friendly.
RESTRICT="test"

QA_FLAGS_IGNORED="usr/bin/brush"

src_unpack() {
	git-r3_src_unpack
	# Fetch crate deps into CARGO_HOME; network sandbox must be
	# disabled (FEATURES="-network-sandbox") for live ebuilds.
	pushd "${S}" >/dev/null || die
	cargo_live_src_unpack
	popd >/dev/null || die
}

src_configure() {
	local myfeatures=(
		$(usev experimental)
	)
	cargo_src_configure
}

src_compile() {
	cargo_src_compile -p brush-shell --bin brush
}

src_install() {
	dobin "$(cargo_target_dir)"/brush
	dodoc README.md CHANGELOG.md
	docinto reference
	dodoc docs/reference/*.md
	docinto samples
	dodoc samples/config.toml
}

pkg_postinst() {
	elog "To use brush as a login shell, add /usr/bin/brush to /etc/shells"
	elog "and run: chsh -s /usr/bin/brush"
	if use experimental; then
		ewarn "USE=experimental enables upstream's experimental builtins, bundled"
		ewarn "uutils coreutils, the 'load' feature and the winnow parser."
	fi
}
