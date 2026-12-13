/*
    20261213 - Created by Claude (claude.ai, Anthropic) - scottfk

    A Motif menu entry: raised (armed) under the pointer, with an optional
    diamond radio indicator (XmONE_OF_MANY) for checkable entries.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Item {
    id: item
    property string text
    property bool checkable: false
    property bool checked: false
    property color base: "#c1c1c1"
    property color textColor: "black"
    property color selectColor: "#d5c94a"
    property string fontFamily: "IBM Plex Sans"
    property int fontSize: 14
    property bool italic: false
    signal triggered()

    readonly property int indent: checkable ? 30 : 12

    implicitWidth: indent + label.implicitWidth + 24
    implicitHeight: label.implicitHeight + 12
    width: parent && parent.maxW !== undefined ? parent.maxW : implicitWidth
    opacity: enabled ? 1 : 0.5

    Bevel {
        anchors.fill: parent
        visible: mouse.containsMouse && item.enabled
        base: item.base
        bw: 2
    }
    Bevel {
        visible: item.checkable
        width: 10
        height: 10
        x: 10
        anchors.verticalCenter: parent.verticalCenter
        rotation: 45
        base: item.checked ? item.selectColor : item.base
        sunken: item.checked
        bw: 2
    }
    Text {
        id: label
        x: item.indent
        anchors.verticalCenter: parent.verticalCenter
        text: item.text
        color: item.textColor
        font.family: item.fontFamily
        font.pixelSize: item.fontSize
        font.italic: item.italic
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: item.enabled
        onClicked: item.triggered()
    }
}
