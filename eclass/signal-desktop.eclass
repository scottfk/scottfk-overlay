# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# 20260924 - Created by Claude (claude.ai, Anthropic) - scottfk
# 20260925 - Read the pnpm version from devEngines.packageManager (8.29+
#   dropped the top-level packageManager field) - Claude - scottfk
# 20261110 - Strip group/other write after copying the app (Electron 45.2.1
#   release zip ships 0666/0777 entries) - Claude - scottfk
# 20261207 - libsignal 0.108+: build_node_bridge.py dropped --copy-to-prebuilds
#   (always copies now) and the native module moved to the platform package
#   @signalapp/libsignal-client-linux; handle both layouts - Claude - scottfk
# 20261211 - Add @MAINTAINER and function @DESCRIPTIONs (pkgcheck EclassDocError) - Claude - scottfk
# 20261211 - Document internal variables and _signal-desktop_env (pkgcheck) - Claude - scottfk

# @ECLASS: signal-desktop.eclass
# @MAINTAINER:
# scottfk <scottfk@gmail.com>
# @SUPPORTED_EAPIS: 8
# @BLURB: Shared live build of Signal-Desktop (stable and beta channels)
# @DESCRIPTION:
# Builds Signal-Desktop from the newest release tag of the selected channel.
# libsignal is built from source at the exact version Signal-Desktop pins;
# RingRTC, SQLCipher and Electron stay prebuilt (as upstream ships them).
#
# The beta channel is renamed the same way upstream does it
# (prepare-beta-build): "Signal Beta", signal-desktop-beta, and its own
# profile in ~/.config/Signal Beta, so it never touches the stable
# profile's database.
#
# All network access happens in src_unpack (allowed for live ebuilds);
# src_compile runs offline against the caches filled there.
#
# A specific tag can be pinned per package via package.env, e.g.
#   SIGNAL_DESKTOP_TAG=v8.28.0
#   SIGNAL_DESKTOP_BETA_TAG=v8.29.0-beta.1

case ${EAPI} in
	8) ;;
	*) die "${ECLASS}: EAPI ${EAPI:-0} not supported" ;;
esac

if [[ -z ${_SIGNAL_DESKTOP_ECLASS} ]]; then
_SIGNAL_DESKTOP_ECLASS=1

# @ECLASS_VARIABLE: SIGNAL_CHANNEL
# @PRE_INHERIT
# @DESCRIPTION:
# "stable" (vX.Y.Z tags) or "beta" (vX.Y.Z-beta.N tags).
: "${SIGNAL_CHANNEL:=stable}"

# @ECLASS_VARIABLE: PYTHON_COMPAT
# @INTERNAL
# @DESCRIPTION:
# Python versions the build scripts (libsignal node bridge) accept.
PYTHON_COMPAT=( python3_{12..15} )
# @ECLASS_VARIABLE: RUST_MIN_VER
# @INTERNAL
# @DESCRIPTION:
# Oldest Rust that builds libsignal.
RUST_MIN_VER="1.88.0"

inherit desktop git-r3 multiprocessing python-any-r1 rust xdg

case ${SIGNAL_CHANNEL} in
	stable)
		_SIGNAL_TAG_RE='v[0-9]+\.[0-9]+\.[0-9]+'
		_SIGNAL_NAME="Signal"
		_SIGNAL_EXE="signal-desktop"
		_SIGNAL_WMCLASS="signal"
		# Must match the Wayland app-id, which comes from desktopName
		# https://github.com/signalapp/Signal-Desktop/issues/6122
		_SIGNAL_DESKTOP_FILE="signal.desktop"
		;;
	beta)
		_SIGNAL_TAG_RE='v[0-9]+\.[0-9]+\.[0-9]+-beta\.[0-9]+'
		_SIGNAL_NAME="Signal Beta"
		_SIGNAL_EXE="signal-desktop-beta"
		_SIGNAL_WMCLASS="signal beta"
		_SIGNAL_DESKTOP_FILE="signal beta.desktop"
		;;
	*)
		die "${ECLASS}: unknown SIGNAL_CHANNEL=${SIGNAL_CHANNEL}"
		;;
esac
_SIGNAL_OPT="/opt/${_SIGNAL_NAME}"

HOMEPAGE="https://signal.org/
	https://github.com/signalapp/Signal-Desktop
	https://github.com/signalapp/libsignal"
# @ECLASS_VARIABLE: EGIT_REPO_URI
# @INTERNAL
# @DESCRIPTION:
# Signal-Desktop git repository.
EGIT_REPO_URI="https://github.com/signalapp/Signal-Desktop.git"
# @ECLASS_VARIABLE: LIBSIGNAL_REPO_URI
# @INTERNAL
# @DESCRIPTION:
# libsignal git repository, checked out at the version Signal-Desktop pins.
LIBSIGNAL_REPO_URI="https://github.com/signalapp/libsignal.git"

LICENSE="AGPL-3"
# From www-client/chromium for the bundled Electron runtime
LICENSE+=" Apache-2.0 Apache-2.0-with-LLVM-exceptions BSD BSD-2 Base64 Boost-1.0 CC-BY-3.0 CC-BY-4.0 Clear-BSD FFT2D FTL"
LICENSE+=" IJG ISC LGPL-2 LGPL-2.1 MIT MPL-1.1 MPL-2.0 Ms-PL PSF-2 SGI-B-2.0 SSLeay SunSoft Unicode-3.0"
LICENSE+=" Unicode-DFS-2015 Unlicense UoI-NCSA ZLIB libtiff openssl"
# From net-libs/nodejs
LICENSE+=" Apache-1.1 BlueOak-1.0.0"
SLOT="0"
RESTRICT="splitdebug test"

RDEPEND="
	>=app-accessibility/at-spi2-core-2.46.0:2
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	>=media-fonts/noto-emoji-20231130
	media-libs/alsa-lib
	media-libs/libpulse
	media-libs/mesa[opengl]
	net-print/cups
	sys-apps/dbus
	virtual/udev
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/pango
"
[[ ${SIGNAL_CHANNEL} == stable ]] && RDEPEND+=" !net-im/signal-desktop-bin"
BDEPEND="
	${PYTHON_DEPS}
	dev-build/cmake
	dev-libs/protobuf[protoc(+)]
	llvm-core/clang
	>=net-libs/nodejs-24[npm]
"

# @ECLASS_VARIABLE: QA_PREBUILT
# @INTERNAL
# @DESCRIPTION:
# Electron, RingRTC, SQLCipher etc. are upstream binaries.
QA_PREBUILT="opt/Signal*"

# @FUNCTION: _signal-desktop_env
# @INTERNAL
# @DESCRIPTION:
# Keep every download cache inside the build dir.
_signal-desktop_env() {
	export CI=true
	export CARGO_HOME="${WORKDIR}/cargo-home"
	export npm_config_cache="${WORKDIR}/npm-cache"
	export electron_config_cache="${WORKDIR}/electron-cache"
	export ELECTRON_BUILDER_CACHE="${WORKDIR}/electron-builder-cache"
	export PATH="${WORKDIR}/pnpm/bin:${PATH}"
}

# @FUNCTION: signal-desktop_pkg_setup
# @DESCRIPTION:
# Set up the Python and Rust toolchains.
signal-desktop_pkg_setup() {
	python-any-r1_pkg_setup
	rust_pkg_setup
}

# @FUNCTION: signal-desktop_src_unpack
# @DESCRIPTION:
# Check out the newest (or pinned) tag of the channel and libsignal at the
# version it pins, and fill the download caches (all network access is here).
signal-desktop_src_unpack() {
	_signal-desktop_env

	# Newest tag of this channel, unless pinned (SIGNAL_DESKTOP[_BETA]_TAG).
	local pinvar=${PN^^}_TAG
	pinvar=${pinvar//-/_}
	if [[ -n ${!pinvar} ]]; then
		EGIT_COMMIT=${!pinvar}
	else
		EGIT_COMMIT=$(git ls-remote --tags --refs "${EGIT_REPO_URI}" \
			| sed 's|.*refs/tags/||' \
			| grep -Ex "${_SIGNAL_TAG_RE}" \
			| sort -V | tail -n 1)
		[[ -n ${EGIT_COMMIT} ]] || die "Could not determine the latest ${SIGNAL_CHANNEL} tag"
	fi
	[[ ${EGIT_COMMIT} =~ ^${_SIGNAL_TAG_RE}$ ]] \
		|| die "${EGIT_COMMIT} is not a ${SIGNAL_CHANNEL} tag"
	git-r3_src_unpack
	einfo "Signal-Desktop ${EGIT_COMMIT}"

	cd "${S}" || die

	# The libsignal version Signal-Desktop pins, e.g. 0.100.0
	local libsignal_ver
	libsignal_ver=$(node -p \
		"require('./package.json').dependencies['@signalapp/libsignal-client']") \
		|| die
	echo "${libsignal_ver}" > "${WORKDIR}/libsignal-version" || die
	einfo "libsignal v${libsignal_ver}"
	git-r3_fetch "${LIBSIGNAL_REPO_URI}" "refs/tags/v${libsignal_ver}"
	git-r3_checkout "${LIBSIGNAL_REPO_URI}" "${WORKDIR}/libsignal"

	# Upstream pins a nightly toolchain for its CI; the code builds with
	# stable (rust-version = 1.88), and a rustup proxy would otherwise try
	# to fetch the nightly.
	rm -f "${WORKDIR}"/libsignal/rust-toolchain{,.toml} || die
	pushd "${WORKDIR}/libsignal" >/dev/null || die
	cargo fetch --locked || die "cargo fetch failed"
	popd >/dev/null || die

	# pnpm at the exact version upstream uses (devEngines since 8.29, the
	# packageManager field before)
	local pnpm_ver
	pnpm_ver=$(node -p "const p = require('./package.json');
		p.devEngines?.packageManager?.version ?? p.packageManager.split('@')[1]") \
		|| die
	npm install --global --prefix "${WORKDIR}/pnpm" "pnpm@${pnpm_ver}" \
		|| die "installing pnpm failed"

	# "prompt" would hang without a tty
	sed -i -e 's/^verifyDepsBeforeRun:.*/verifyDepsBeforeRun: false/' \
		pnpm-workspace.yaml || die

	# Also fetches the prebuilt native modules and runs electron-builder
	# install-app-deps (postinstall), which pulls the Electron headers.
	pnpm install --frozen-lockfile --store-dir="${WORKDIR}/pnpm-store" \
		|| die "pnpm install failed"

	# Upstream's allowBuilds list skips electron's own install script and
	# lets electron-builder download Electron at package time instead; fetch
	# it now (checksum-verified) so src_compile can use it offline.
	pushd "$(realpath node_modules/electron)" >/dev/null || die
	node install.js || die "downloading Electron failed"
	popd >/dev/null || die
}

# @FUNCTION: signal-desktop_src_prepare
# @DESCRIPTION:
# Record the tag's commit date for build expiry; apply the beta renaming.
signal-desktop_src_prepare() {
	default

	# Build expiry is counted from this; keep it at the tag's commit date.
	git log -1 --format=%ct > "${T}/source-date-epoch" || die

	if [[ ${SIGNAL_CHANNEL} == beta ]]; then
		_signal-desktop_env
		pnpm run prepare-beta-build || die
		[[ $(node -p "require('./package.json').productName") == "${_SIGNAL_NAME}" ]] \
			|| die "prepare-beta-build did not rename the app"
	fi
}

# @FUNCTION: signal-desktop_src_compile
# @DESCRIPTION:
# Build libsignal's Node bridge, then Signal-Desktop itself, offline.
signal-desktop_src_compile() {
	_signal-desktop_env
	export CARGO_NET_OFFLINE=true
	export CARGO_BUILD_JOBS=$(makeopts_jobs)
	export SOURCE_DATE_EPOCH=$(<"${T}/source-date-epoch")

	local libsignal_ver=$(<"${WORKDIR}/libsignal-version")
	local pkgdir pkgver
	pkgdir=$(realpath node_modules/@signalapp/libsignal-client) || die
	pkgver=$(node -p "require('${pkgdir}/package.json').version") || die
	[[ ${pkgver} == "${libsignal_ver}" ]] \
		|| die "installed libsignal-client ${pkgver} != pinned ${libsignal_ver}"

	einfo "Building libsignal ${libsignal_ver} (libsignal-node)"
	pushd "${WORKDIR}/libsignal/node" >/dev/null || die
	# 0.108+ always copies to prebuilds and has no --copy-to-prebuilds
	local bridge_args=( --os-name linux --node-arch x64 )
	grep -q -- '--copy-to-prebuilds' build_node_bridge.py \
		&& bridge_args+=( --copy-to-prebuilds )
	"${EPYTHON}" build_node_bridge.py "${bridge_args[@]}" \
		|| die "libsignal build failed"
	popd >/dev/null || die

	# 0.108+ ships the native module in a per-OS platform package
	# (@signalapp/libsignal-client-linux, a pnpm sibling of pkgdir); the
	# libsignal build puts it under node/platform/linux to match.
	local srcdir="${WORKDIR}/libsignal/node" dstdir="${pkgdir}"
	if [[ -d ${srcdir}/platform/linux ]]; then
		srcdir+=/platform/linux
		dstdir=$(realpath "${pkgdir}/../libsignal-client-linux") \
			|| die "libsignal-client-linux platform package not installed"
	fi

	# Replace the downloaded prebuilt with ours.  rm first: pnpm may have
	# hardlinked the file from its store.
	local mod=prebuilds/linux-x64/@signalapp+libsignal-client.node
	[[ -f ${dstdir}/${mod} ]] || die "no downloaded prebuilt at ${dstdir}/${mod}"
	rm -f "${dstdir}/${mod}" || die
	cp "${srcdir}/${mod}" "${dstdir}/${mod}" || die

	pnpm --dir sticker-creator run build || die "sticker-creator build failed"
	pnpm run generate || die "generate failed"
	pnpm run build:release --linux dir --publish=never \
		--config.electronDist=node_modules/electron/dist \
		--config.npmRebuild=false \
		|| die "electron-builder failed"
}

# @FUNCTION: signal-desktop_src_install
# @DESCRIPTION:
# Install the unpacked Electron app, its launcher, icons and desktop entry.
signal-desktop_src_install() {
	# cp keeps the modes electron-builder set; doins would drop +x
	dodir "${_SIGNAL_OPT}"
	cp -r --preserve=mode release/linux-unpacked/. "${ED}${_SIGNAL_OPT}/" || die
	# Electron 45.2.1+ zips store 0666/0777 modes, which extract verbatim
	chmod -R go-w "${ED}${_SIGNAL_OPT}" || die
	fperms u+s "${_SIGNAL_OPT}/chrome-sandbox"

	dosym "../..${_SIGNAL_OPT}/${_SIGNAL_EXE}" "/usr/bin/${_SIGNAL_EXE}"

	local size
	for size in 16 24 32 48 64 128 256 512 1024; do
		newicon -s ${size} build/icons/png/${size}x${size}.png ${_SIGNAL_EXE}.png
	done

	cat > "${T}/${_SIGNAL_DESKTOP_FILE}" <<-EOF || die
		[Desktop Entry]
		Name=${_SIGNAL_NAME}
		Exec=${_SIGNAL_EXE} %U
		Terminal=false
		Type=Application
		Icon=${_SIGNAL_EXE}
		StartupWMClass=${_SIGNAL_WMCLASS}
		Comment=Private messaging from your desktop
		MimeType=x-scheme-handler/sgnl;x-scheme-handler/signalcaptcha;
		Categories=Network;InstantMessaging;Chat;
	EOF
	domenu "${T}/${_SIGNAL_DESKTOP_FILE}"
}

# @FUNCTION: signal-desktop_pkg_postinst
# @DESCRIPTION:
# Update desktop/icon caches and explain build expiry.
signal-desktop_pkg_postinst() {
	xdg_pkg_postinst
	elog "Builds expire 90 days after their release tag; rebuild regularly"
	elog "(e.g. emerge @live-rebuild) to pick up new releases."
	if [[ ${SIGNAL_CHANNEL} == beta ]]; then
		elog
		elog "Signal Beta keeps its own profile in ~/.config/Signal Beta."
		elog "Link it as an additional device on first start."
	fi
}

fi

EXPORT_FUNCTIONS pkg_setup src_unpack src_prepare src_compile src_install pkg_postinst
