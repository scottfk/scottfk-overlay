/*
    20261213 - Created by Claude (claude.ai, Anthropic) - scottfk

    A Motif XmTextField: a sunken 2px well with a black location cursor
    when it has keyboard focus.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick

FocusScope {
    id: field
    property alias text: input.text
    property alias echoMode: input.echoMode
    property color base: "#b98e8e"
    property color textColor: "black"
    property color selectColor: "#2a3448"
    property string fontFamily: "IBM Plex Sans"
    property int fontSize: 15
    signal accepted()

    function clear() { input.text = ""; }
    function selectAll() { input.selectAll(); }

    implicitWidth: 280
    implicitHeight: input.contentHeight + 22
    activeFocusOnTab: true

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.width: 2
        border.color: field.activeFocus ? field.textColor : "transparent"
    }
    Bevel {
        id: well
        anchors.fill: parent
        anchors.margins: 2
        base: field.base
        sunken: true
        bw: 2
    }
    TextInput {
        id: input
        anchors.fill: well
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        verticalAlignment: TextInput.AlignVCenter
        focus: true
        clip: true
        selectByMouse: true
        passwordCharacter: "*"
        color: field.textColor
        selectionColor: field.selectColor
        selectedTextColor: "white"
        font.family: field.fontFamily
        font.pixelSize: field.fontSize
        onAccepted: field.accepted()
    }
}
