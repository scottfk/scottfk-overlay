/*
    20261017 - Created by Claude (claude.ai, Anthropic) - scottfk
    20261017 - 2px button bevel when the button is big enough - Claude - scottfk
    20261017 - Rewritten to match mwm exactly (Motif 2.5.2 clients/mwm/WmCDecor.c:
               BevelSystemButton/BevelMinimizeButton/BevelMaximizeButton):
               1px bevels, fixed glyph sizes per button height, glyph stays raised
               while pressed, big box sunken while maximized; close/extra buttons
               dropped - Claude - scottfk

    Face of an mwm title-bar gadget: a square with a 1px raised bevel (sunken
    while pressed) holding the mwm glyph - the "drawer handle" line for the
    window menu, the little box for minimize, the big box for maximize.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import org.kde.kwin.decoration

Item {
    id: face
    property int buttonType: DecorationOptions.DecorationButtonNone
    property bool pressed: false
    property bool maximized: false
    property color base: "gray"
    anchors.fill: parent

    readonly property int h: Math.round(height)
    readonly property int w: Math.round(width)

    // Glyph geometry, transcribed from mwm's BevelSystemButton, BevelMinimizeButton
    // and BevelMaximizeButton. Each returns [xOffset, yOffset, width, height].
    function menuGlyph() {
        switch (h) {
        case 5: case 6: return [2, 2, h - 4, h - 4];
        case 7: return [2, 2, 3, 2];
        case 8: case 9: return [2, 3, w - 4, h - 6];
        case 10: case 11: return [3, 4, w - 6, h - 8];
        case 12: case 13: return [3, Math.floor((h - 3) / 2), w - 6, 3];
        default: return [4, Math.floor((h - 4) / 2), w - 8, 4];
        }
    }
    function minimizeGlyph() {
        if (h < 7) return [0, 0, 0, 0];
        if (h <= 9) return [3, 3, h - 6, h - 6];
        if (h <= 12) { var o = Math.floor((h - 3) / 2); return [o, o, 3, 3]; }
        var p = Math.floor((h - 4) / 2);
        return [p, p, 4, 4];
    }
    function maximizeGlyph() {
        if (h <= 11) return [2, 2, h - 4, h - 4];
        if (h <= 15) return [3, 3, h - 6, h - 6];
        return [4, 4, h - 8, h - 8];
    }

    readonly property var glyph: {
        switch (buttonType) {
        case DecorationOptions.DecorationButtonMenu: return menuGlyph();
        case DecorationOptions.DecorationButtonMinimize: return minimizeGlyph();
        case DecorationOptions.DecorationButtonMaximizeRestore: return maximizeGlyph();
        default: return [0, 0, 0, 0];
        }
    }

    // The gadget itself: only this outer bevel inverts while pressed (mwm DepressGadget).
    Bevel {
        anchors.fill: parent
        base: face.base
        sunken: face.pressed
    }

    // The glyph: raised, except the big box is sunken while the window is maximized.
    Bevel {
        visible: face.glyph[2] > 0 && face.glyph[3] > 0
        x: face.glyph[0]
        y: face.glyph[1]
        width: face.glyph[2]
        height: face.glyph[3]
        base: face.base
        sunken: face.buttonType == DecorationOptions.DecorationButtonMaximizeRestore && face.maximized
    }
}
