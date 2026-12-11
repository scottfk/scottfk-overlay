# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# 20260924 - Created by Claude (claude.ai, Anthropic) - scottfk

EAPI=8

# Newest beta (vX.Y.Z-beta.N) release, built as "Signal Beta" with its own
# profile (~/.config/Signal Beta); libsignal built from source.
SIGNAL_CHANNEL=beta

inherit signal-desktop

DESCRIPTION="Beta channel of the Signal Messenger desktop client"
