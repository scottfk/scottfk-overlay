/*
    20261213 - Created by Claude (claude.ai, Anthropic) - scottfk

    One user in the 4Dwm IRIX greeter's face strip: the face icon in a
    sunken frame (or a generic face), with the login name in italics.
    Delegate for a ListView over SDDM's userModel; emits picked(index).

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

Item {
    id: tileItem
    property color textColor: "black"
    property color selectColor: "#d5d5d5"
    property color panelColor: "#c1c1c1"
    property string fontFamily: "IBM Plex Sans"
    signal picked(int index)
    readonly property var listView: ListView.view
    width: listView ? listView.tile : 112
    height: listView ? listView.height : 124
    readonly property bool isCurrent: ListView.isCurrentItem

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: 2
        border.color: tileItem.isCurrent && tileItem.listView && tileItem.listView.activeFocus ? tileItem.textColor : "transparent"
    }
    Bevel {
        anchors.fill: parent
        anchors.margins: 2
        visible: tileItem.isCurrent || tileMouse.containsMouse
        base: tileItem.isCurrent ? tileItem.selectColor : Qt.darker(tileItem.panelColor, 1.07)
        sunken: tileItem.isCurrent
        bw: 2
    }
    Bevel {
        id: faceFrame
        width: 76; height: 76
        anchors.horizontalCenter: parent.horizontalCenter
        y: 10
        base: "#7d879b"
        sunken: true
        bw: 2
        Image {
            id: faceImage
            anchors.fill: parent
            anchors.margins: 2
            source: model.icon ? model.icon : ""
            sourceSize.width: 144
            sourceSize.height: 144
            fillMode: Image.PreserveAspectCrop
            smooth: true
            asynchronous: true
        }
        // Generic face for users without (or with a broken) .face.icon.
        Canvas {
            anchors.fill: parent
            anchors.margins: 2
            visible: faceImage.status !== Image.Ready
            onPaint: {
                var c = getContext("2d");
                c.reset();
                c.fillStyle = "#9aa6bd";
                c.fillRect(0, 0, width, height);
                c.fillStyle = "#e2d8a4";
                c.strokeStyle = "#000000";
                c.lineWidth = 1.5;
                c.beginPath();
                c.arc(width / 2, height * 0.38, width * 0.18, 0, 2 * Math.PI);
                c.fill();
                c.stroke();
                c.beginPath();
                c.moveTo(width * 0.16, height);
                c.quadraticCurveTo(width / 2, height * 0.42, width * 0.84, height);
                c.closePath();
                c.fill();
                c.stroke();
            }
        }
    }
    Text {
        anchors.top: faceFrame.bottom
        anchors.topMargin: 6
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 10
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        text: model.name
        color: tileItem.textColor
        font.family: tileItem.fontFamily
        font.pixelSize: 14
        font.italic: true
    }
    MouseArea {
        id: tileMouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: tileItem.picked(index)
    }
}
