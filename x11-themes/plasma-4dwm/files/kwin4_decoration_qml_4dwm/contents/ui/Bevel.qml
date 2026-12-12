/*
    20261017 - Created by Claude (claude.ai, Anthropic) - scottfk
    20261017 - Stronger shadow edge so bevels read on dark schemes - Claude - scottfk

    A Motif-style 3D bevel: light top/left and dark bottom/right edges
    (swapped when sunken), optionally filled with the base color.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Item {
    id: bevel
    property color base: "gray"
    property bool sunken: false
    property bool filled: true
    property int bw: 1
    // Tint toward white/black so the bevel shows on light and dark schemes alike.
    readonly property color light: Qt.tint(base, Qt.rgba(1, 1, 1, 0.45))
    readonly property color dark: Qt.tint(base, Qt.rgba(0, 0, 0, 0.72))
    readonly property color topLeft: sunken ? dark : light
    readonly property color bottomRight: sunken ? light : dark

    Rectangle {
        anchors.fill: parent
        color: bevel.base
        visible: bevel.filled
    }
    Rectangle { x: 0; y: 0; width: bevel.width; height: bevel.bw; color: bevel.topLeft }
    Rectangle { x: 0; y: 0; width: bevel.bw; height: bevel.height; color: bevel.topLeft }
    Rectangle { x: 0; y: bevel.height - bevel.bw; width: bevel.width; height: bevel.bw; color: bevel.bottomRight }
    Rectangle { x: bevel.width - bevel.bw; y: 0; width: bevel.bw; height: bevel.height; color: bevel.bottomRight }
}
