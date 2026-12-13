/*
    20261213 - Created by Claude (claude.ai, Anthropic) - scottfk

    A Motif XmPushButton: raised 2px bevel that sinks while pressed, a
    sunken ring around the default button, and a black location cursor
    (highlight rectangle) when it has keyboard focus. With optionMenu set it
    draws as an XmOptionMenu button instead.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Item {
    id: btn
    property string text
    property color base: "#999999"
    property color textColor: "black"
    property bool isDefault: false
    property string fontFamily: "IBM Plex Sans"
    property int fontSize: 14
    property bool italic: false
    // XmOptionMenu look: left-aligned label plus the small raised bar indicator.
    property bool optionMenu: false
    signal clicked()

    readonly property int ring: isDefault ? 4 : 0
    readonly property bool down: (mouse.pressed && mouse.containsMouse) || keyDown

    property bool keyDown: false

    implicitWidth: Math.max(88, label.implicitWidth + 30 + (optionMenu ? 30 : 0)) + 2 * ring + 4
    implicitHeight: label.implicitHeight + 14 + 2 * ring + 4
    activeFocusOnTab: enabled
    opacity: enabled ? 1 : 0.5

    // Location cursor (XmNhighlightThickness 2).
    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: 2
        border.color: btn.activeFocus ? btn.textColor : "transparent"
    }
    // XmNshowAsDefault ring.
    Bevel {
        anchors.fill: parent
        anchors.margins: 2
        visible: btn.isDefault
        base: btn.base
        sunken: true
        filled: false
        bw: 1
    }
    Bevel {
        id: face
        anchors.fill: parent
        anchors.margins: 2 + btn.ring
        base: btn.down ? Qt.darker(btn.base, 1.12) : btn.base
        sunken: btn.down
        bw: 2
    }
    Text {
        id: label
        anchors.centerIn: face
        anchors.horizontalCenterOffset: (btn.down ? 1 : 0) - (btn.optionMenu ? 15 : 0)
        anchors.verticalCenterOffset: btn.down ? 1 : 0
        text: btn.text
        color: btn.textColor
        font.family: btn.fontFamily
        font.pixelSize: btn.fontSize
        font.italic: btn.italic
    }
    Bevel {
        visible: btn.optionMenu
        width: 16
        height: 7
        anchors.right: face.right
        anchors.rightMargin: 12
        anchors.verticalCenter: face.verticalCenter
        base: btn.base
        bw: 2
    }
    MouseArea {
        id: mouse
        anchors.fill: parent
        enabled: btn.enabled
        onClicked: {
            btn.forceActiveFocus();
            btn.clicked();
        }
    }
    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (!event.isAutoRepeat)
                btn.keyDown = true;
            event.accepted = true;
        }
    }
    Keys.onReleased: (event) => {
        if ((event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && btn.keyDown) {
            btn.keyDown = false;
            event.accepted = true;
            btn.clicked();
        }
    }
    onActiveFocusChanged: if (!activeFocus) keyDown = false
}
