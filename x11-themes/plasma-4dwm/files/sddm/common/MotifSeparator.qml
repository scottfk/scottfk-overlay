/*
    20261213 - Created by Claude (claude.ai, Anthropic) - scottfk

    A Motif XmSeparator (XmSHADOW_ETCHED_IN): a dark line over a light line.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Item {
    id: sep
    property color base: "#c1c1c1"
    implicitWidth: 20
    implicitHeight: 8
    width: parent && parent.maxW !== undefined ? parent.maxW : implicitWidth

    Rectangle {
        x: 2; y: sep.height / 2 - 1
        width: sep.width - 4; height: 1
        color: Qt.tint(sep.base, Qt.rgba(0, 0, 0, 0.6))
    }
    Rectangle {
        x: 2; y: sep.height / 2
        width: sep.width - 4; height: 1
        color: Qt.tint(sep.base, Qt.rgba(1, 1, 1, 0.45))
    }
}
