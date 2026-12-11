# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2
# 20260924 - Created by Claude (claude.ai, Anthropic) - scottfk
# 20260924 - Moved build logic into signal-desktop.eclass, shared with
#   signal-desktop-beta - Claude - scottfk

EAPI=8

# Newest stable (vX.Y.Z) release; libsignal built from source.
SIGNAL_CHANNEL=stable

inherit signal-desktop

DESCRIPTION="Allows you to send and receive messages of Signal Messenger on your computer"
