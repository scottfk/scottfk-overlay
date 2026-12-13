/*
    20261213 - Created by Claude (claude.ai, Anthropic) - scottfk

    A non-interactive 4Dwm/mwm window frame, drawn like the plasma-4dwm
    KWin decoration: beveled resize frame with corner grooves, window menu,
    minimize and maximize gadgets, a left-justified italic title, and the
    client area (clientX/clientY/clientWidth/clientHeight) inside it.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Item {
    id: dwm
    property string title
    property color frameColor: "#a59f80"
    property color panelColor: "#c1c1c1"
    property color textColor: "black"
    property string fontFamily: "IBM Plex Sans"
    readonly property int frame: 7
    readonly property int th: Math.round(caption.implicitHeight) + 8
    readonly property alias clientX: clientWell.x
    readonly property alias clientY: clientWell.y
    readonly property alias clientWidth: clientWell.width
    readonly property alias clientHeight: clientWell.height

    // Resize frame with mwm corner grooves.
    Bevel { anchors.fill: parent; base: dwm.frameColor; bw: 2 }
    Repeater {
        model: [
            [dwm.frame + dwm.th, 0, 1, dwm.frame], [dwm.width - dwm.frame - dwm.th - 1, 0, 1, dwm.frame],
            [dwm.frame + dwm.th, dwm.height - dwm.frame, 1, dwm.frame], [dwm.width - dwm.frame - dwm.th - 1, dwm.height - dwm.frame, 1, dwm.frame],
            [0, dwm.frame + dwm.th, dwm.frame, 1], [dwm.width - dwm.frame, dwm.frame + dwm.th, dwm.frame, 1],
            [0, dwm.height - dwm.frame - dwm.th - 1, dwm.frame, 1], [dwm.width - dwm.frame, dwm.height - dwm.frame - dwm.th - 1, dwm.frame, 1]
        ]
        delegate: Item {
            x: modelData[0]; y: modelData[1]; width: modelData[2] + (modelData[2] === 1 ? 1 : 0); height: modelData[3] + (modelData[3] === 1 ? 1 : 0)
            Rectangle {
                width: modelData[2]; height: modelData[3]
                color: Qt.tint(dwm.frameColor, Qt.rgba(0, 0, 0, 0.6))
            }
            Rectangle {
                x: modelData[2] === 1 ? 1 : 0; y: modelData[3] === 1 ? 1 : 0
                width: modelData[2]; height: modelData[3]
                color: Qt.tint(dwm.frameColor, Qt.rgba(1, 1, 1, 0.45))
            }
        }
    }

    // Title bar: window menu gadget, title, minimize and maximize gadgets.
    Item {
        id: titleBar
        x: dwm.frame
        y: dwm.frame
        width: dwm.width - 2 * dwm.frame
        height: dwm.th

        Bevel {
            id: menuGadget
            width: dwm.th; height: dwm.th
            base: dwm.frameColor
            Bevel {
                anchors.centerIn: parent
                width: Math.round(dwm.th * 0.55); height: 4
                base: dwm.frameColor
            }
        }
        Bevel {
            x: dwm.th
            width: titleBar.width - 3 * dwm.th; height: dwm.th
            base: dwm.frameColor
            Text {
                id: caption
                x: 8
                anchors.verticalCenter: parent.verticalCenter
                text: dwm.title
                color: dwm.textColor
                font.family: dwm.fontFamily
                font.pixelSize: 16
                font.weight: Font.Medium
                font.italic: true
            }
        }
        Bevel {
            x: titleBar.width - 2 * dwm.th
            width: dwm.th; height: dwm.th
            base: dwm.frameColor
            Bevel {
                anchors.centerIn: parent
                width: 5; height: 5
                base: dwm.frameColor
            }
        }
        Bevel {
            x: titleBar.width - dwm.th
            width: dwm.th; height: dwm.th
            base: dwm.frameColor
            Bevel {
                anchors.centerIn: parent
                width: Math.round(dwm.th * 0.6); height: width
                base: dwm.frameColor
            }
        }
    }

    // Client area: mwm's sunken inside bevel around a raised dialog form.
    Bevel {
        id: clientWell
        x: dwm.frame
        y: dwm.frame + dwm.th
        width: dwm.width - 2 * dwm.frame
        height: dwm.height - 2 * dwm.frame - dwm.th
        base: dwm.panelColor
        sunken: true
        bw: 2
        Bevel {
            anchors.fill: parent
            anchors.margins: 2
            base: dwm.panelColor
            bw: 1
        }
    }
}
