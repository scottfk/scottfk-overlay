# 20260701 - Created by Claude (claude.ai, Anthropic) - scottfk
# 20261211 - Set HOMEPAGE, drop empty SRC_URI (pkgcheck) - Claude - scottfk

EAPI=8

DESCRIPTION="Minimal Plasma X11 desktop meta package (kwin_x11, no Wayland, no systemd)"
HOMEPAGE="https://kde.org/plasma-desktop/"

LICENSE="metapackage"
SLOT="0"
KEYWORDS="~amd64"
IUSE="infocenter"

RDEPEND="
	kde-plasma/plasma-desktop
	kde-plasma/kwin
	kde-plasma/systemsettings
	kde-plasma/plasma-workspace
	kde-plasma/kscreen
	kde-plasma/powerdevil
	sys-auth/elogind
	infocenter? ( kde-plasma/kinfocenter )
"

# No source, no compile/install phases needed - this is a pure
# dependency-pulling meta package.
#
# NOTE: as of Plasma 6, kwin/plasma-workspace no longer expose a
# per-package "wayland" USE flag - both X11 and Wayland backends are
# built into the same binary unconditionally. Excluding Wayland is
# therefore a session-selection matter (pick "Plasma (X11)" at the
# LightDM greeter), not a build-time one. Global -wayland in
# make.conf is still worth keeping to avoid pulling in unrelated
# Wayland-only dependencies elsewhere (portals, wlroots, etc.).
