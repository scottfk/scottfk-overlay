/*
    20261213 - Created by Claude (claude.ai, Anthropic) - scottfk

    A Motif popup/pulldown menu pane: a raised 2px bevel holding a column of
    MotifMenuItem/MotifSeparator children. It fills its parent so that a
    click anywhere outside the pane (or Escape) dismisses it. open(anchor)
    drops it below the anchor item, or above when it would run off screen.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Item {
    id: menu
    property color base: "#c1c1c1"
    default property alias items: col.data
    property real menuX: 0
    property real menuY: 0
    signal closed()

    anchors.fill: parent
    visible: false
    z: 100

    function open(anchor) {
        var below = anchor.mapToItem(menu, 0, anchor.height + 2);
        var above = anchor.mapToItem(menu, 0, -2);
        visible = true;
        var w = pane.width, h = pane.height;
        menuX = Math.max(4, Math.min(below.x, menu.width - w - 4));
        menuY = (below.y + h <= menu.height - 4) ? below.y : Math.max(4, above.y - h);
        forceActiveFocus();
    }
    function close() {
        if (!visible)
            return;
        visible = false;
        closed();
    }

    Keys.onEscapePressed: close()

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: menu.close()
    }
    Bevel {
        id: pane
        x: menu.menuX
        y: menu.menuY
        width: col.maxW + 8
        height: col.height + 8
        base: menu.base
        bw: 2
        // Keep clicks on the pane's border from reaching the dismiss area.
        MouseArea { anchors.fill: parent }
        Column {
            id: col
            x: 4
            y: 4
            readonly property real maxW: {
                var m = 0;
                for (var i = 0; i < children.length; i++)
                    m = Math.max(m, children[i].implicitWidth);
                return m;
            }
        }
    }
}
