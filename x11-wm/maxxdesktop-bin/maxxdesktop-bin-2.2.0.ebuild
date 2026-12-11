# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# 20261017 - Created by Claude (claude.ai, Anthropic) - scottfk
# 20261211 - RDEPEND on virtual/zlib instead of sys-libs/zlib (deprecated) - Claude - scottfk

EAPI=8

inherit optfeature xdg

DESCRIPTION="MaXX Interactive Desktop (Octane), the SGI IRIX Indigo Magic desktop for Linux"
HOMEPAGE="https://docs.maxxinteractive.com/ https://gitlab.com/maxxdesktop"
# Upstream's Installer.sh just wgets this tarball and unpacks it into /opt.
SRC_URI="https://s3.ca-central-1.amazonaws.com/cdn.maxxinteractive.com/maxx-desktop-installer/MaXX-Desktop-v${PV}-LINUX-x86_64-tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/MaXX"

LICENSE="MaXX"
SLOT="0"
# The SGI license restricts deployment to x86/amd64/ia64; only an x86_64 build exists.
KEYWORDS="-* ~amd64"
IUSE="suid"
RESTRICT="mirror strip"

# Prebuilt binaries with their own bundled libs (Motif, Xt, GLU, OpenInventor,
# imlib2, libpng15/16) found via LD_LIBRARY_PATH set in etc/system.runtime.
# Not satisfiable on Gentoo: libgif.so.4 (imlib2 gif loader) and
# libsensors.so.4 (xsensors); everything else resolves.
RDEPEND="
	app-accessibility/at-spi2-core:2
	app-arch/bzip2
	app-arch/xz-utils
	dev-lang/perl
	dev-libs/glib:2
	dev-libs/libxml2-compat:2
	dev-libs/wayland
	media-libs/fontconfig
	media-libs/freetype:2
	media-libs/libglvnd[X]
	media-libs/libid3tag
	media-libs/libjpeg-turbo
	media-libs/libwebp
	media-libs/tiff-compat:4
	net-misc/curl
	sys-apps/pciutils
	sys-libs/libxcrypt
	sys-libs/ncurses-compat:5
	virtual/zlib
	sys-process/psmisc
	x11-apps/setxkbmap
	x11-apps/xprop
	x11-apps/xrdb
	x11-apps/xset
	x11-apps/xsetroot
	x11-libs/cairo[X]
	x11-libs/gdk-pixbuf:2
	x11-libs/gtk+:2
	x11-libs/gtk+:3[X]
	x11-libs/libICE
	x11-libs/libnotify
	x11-libs/libSM
	x11-libs/libX11
	x11-libs/libXau
	x11-libs/libxcb
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXft
	x11-libs/libXi
	x11-libs/libXinerama
	x11-libs/libxkbfile
	x11-libs/libXmu
	x11-libs/libXpm
	x11-libs/libXrandr
	x11-libs/libXrender
	x11-libs/libXScrnSaver
	x11-libs/libXxf86vm
	x11-libs/pango
"

QA_PREBUILT="opt/MaXX/*"

# Cursor/icon themes the installer symlinks into /usr/share/icons
# (its bundled hicolor is skipped; it would land inside the system one).
MAXX_ICON_THEMES=( Irix redSGI sgi XCursor-Pro-Red )

src_prepare() {
	default

	# Some directories ship as drw-r--r-- and skel files as rwxr-x---.
	chmod -R u+rwX,go+rX,go-w . || die
}

src_install() {
	dodir /opt
	cp -a "${S}" "${ED}"/opt/ || die

	if use suid; then
		fperms 4755 /opt/MaXX/bin64/xscreensaver
	else
		fperms 0755 /opt/MaXX/bin64/xscreensaver
	fi

	local t
	for t in "${MAXX_ICON_THEMES[@]}"; do
		dosym -r /opt/MaXX/share/icons/${t} /usr/share/icons/${t}
	done

	dosym -r /opt/MaXX/share/xsessions/maxx.desktop /usr/share/xsessions/maxx.desktop
}

pkg_postinst() {
	xdg_pkg_postinst

	ewarn "On first login, MaXX's per-user setup (share/misc/HOME/initMaXX-Desktop-Home.sh)"
	ewarn "renames these files in your home with a timestamp suffix and installs its own:"
	ewarn "  ~/.xinitrc ~/.Xdefaults ~/.mwmrc ~/.dir_colors ~/.sgisession ~/.chestrc"
	ewarn "  ~/Sgiresources ~/.config/rox.sourceforge.net"
	ewarn "and symlinks MaXX themes/icons into ~/.themes and ~/.icons."
	ewarn "Remove ~/.maxxdesktop to rerun it after an upgrade, as upstream recommends."

	if ! use suid; then
		elog "The bundled xscreensaver has no PAM support; without USE=suid it cannot"
		elog "read /etc/shadow, so screen locking will not be able to unlock."
	fi

	elog "Not usable on Gentoo (no matching library ABI): GIF loading in feh/imlib2"
	elog "(needs libgif.so.4) and xsensors (needs libsensors.so.4)."

	optfeature "DMI hardware info in hinv" sys-apps/dmidecode
	optfeature "the Java-based iconSmith icon editor" virtual/jre
	optfeature "terminal launchers that call xterm" x11-terms/xterm
	optfeature "SVG/image conversion helpers" media-gfx/imagemagick
}
