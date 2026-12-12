/*
    20261017 - Created by Claude (claude.ai, Anthropic) - scottfk
    20261017 - 2px bevels on frame and title bar, stronger corner grooves - Claude - scottfk
    20261017 - Left-justified title, as in SGI 4Dwm / MaXX 5Dwm - Claude - scottfk
    20261017 - Matched mwm (Motif 2.5.2 WmCDecor.c/WmResource.c): 7px resize border,
               2px external bevel, 1px join bevels on title bar and gadgets, 2px
               inside bevel; only mwm's menu/minimize/maximize gadgets are drawn,
               other buttons in the KWin layout are skipped - Claude - scottfk
    20261017 - Anti-aliased title text (Qt rendering, no hinting), like MaXX Smooth Text - Claude - scottfk
    20261017 - Clear the font style name so a chosen style (e.g. "Medium") cannot override the forced italic - Claude - scottfk
    20261018 - Menu gadget always closes on double click (mwm behavior), regardless of KWin's
               CloseOnDoubleClickOnMenu setting; previously the 2nd click fell through to the
               title bar and maximized - Claude - scottfk

    4Dwm: a Motif/mwm-style window decoration for KWin with SGI 4Dwm's
    italic titles. Beveled resize frame with mwm corner segments, raised
    title bar with a left-justified italic caption, and mwm buttons (line = window
    menu, little box = minimize, big box = maximize). Single click on the
    menu button opens the window menu; double click closes, as in mwm.

    Uses only the org.kde.kwin.decoration QML API (structure modeled on
    KWin's Plastik decoration by Martin Gräßlin).

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import org.kde.kwin.decoration

Decoration {
    id: root
    alpha: false

    DecorationOptions {
        id: options
        deco: decoration
    }

    property bool maximized: decoration.client.maximized
    property color base: options.titleBarColor
    property color textColor: options.fontColor
    // Resize border width (mwm's resizeBorderWidth defaults to 7).
    property int frame: 7
    // Height of the title bar; every gadget is a square of this size.
    property int titleHeight: Math.round(caption.implicitHeight) + 6
    // mwm's corner resize pieces extend this far along each side.
    property int cornerLength: frame + titleHeight
    // Bevel widths from mwm: external 2, join 1, inside (internalBevel) 2.
    readonly property int externalBevel: frame >= 4 ? 2 : 1
    readonly property int insideBevel: frame >= 6 ? 2 : 1

    function readBorderSize() {
        switch (decorationSettings.borderSize) {
        case DecorationOptions.BorderNone:
        case DecorationOptions.BorderNoSides:
        case DecorationOptions.BorderTiny:
            root.frame = 3;
            break;
        case DecorationOptions.BorderLarge:
            root.frame = 9;
            break;
        case DecorationOptions.BorderVeryLarge:
            root.frame = 12;
            break;
        case DecorationOptions.BorderHuge:
            root.frame = 16;
            break;
        case DecorationOptions.BorderVeryHuge:
            root.frame = 22;
            break;
        case DecorationOptions.BorderOversized:
            root.frame = 32;
            break;
        case DecorationOptions.BorderNormal:
        default:
            root.frame = 7;
            break;
        }
        updateBorders();
    }

    function updateBorders() {
        borders.setBorders(root.frame);
        borders.setTitle(root.frame + root.titleHeight);
        maximizedBorders.setBorders(0);
        maximizedBorders.setTitle(root.titleHeight);
        extendedBorders.setAllBorders(0);
    }

    // Use the window-title font chosen in System Settings, but always italic.
    function applyFont() {
        caption.font = options.titleFont;
        // A style name (set when a style is picked in the font dialog) overrides
        // italic/weight matching in Qt, so drop it and keep only the weight.
        caption.font.styleName = "";
        caption.font.italic = true;
        // Unhinted outlines keep the italic slant smooth instead of snapping to pixels.
        caption.font.hintingPreference = Font.PreferNoHinting;
    }

    onTitleHeightChanged: updateBorders()

    // Outer frame: the external bevel around everything.
    Bevel {
        anchors.fill: parent
        base: root.base
        bw: root.externalBevel
        visible: !root.maximized
    }

    // Joins between mwm's separately beveled frame pieces (sides and corner
    // stretchers): the dark end of one piece next to the light start of the next.
    Item {
        id: joins
        anchors.fill: parent
        visible: !root.maximized && root.frame >= 3
        readonly property color light: Qt.tint(root.base, Qt.rgba(1, 1, 1, 0.45))
        readonly property color dark: Qt.tint(root.base, Qt.rgba(0, 0, 0, 0.72))

        Repeater {
            // Joins across the top and bottom borders.
            model: [
                { x: root.cornerLength, y: 0 },
                { x: root.width - root.cornerLength, y: 0 },
                { x: root.cornerLength, y: root.height - root.frame },
                { x: root.width - root.cornerLength, y: root.height - root.frame }
            ]
            Item {
                x: modelData.x - 1
                y: modelData.y
                width: 2
                height: root.frame
                Rectangle { x: 0; width: 1; height: parent.height; color: joins.dark }
                Rectangle { x: 1; width: 1; height: parent.height; color: joins.light }
            }
        }
        Repeater {
            // Joins across the left and right borders.
            model: [
                { x: 0, y: root.cornerLength },
                { x: 0, y: root.height - root.cornerLength },
                { x: root.width - root.frame, y: root.cornerLength },
                { x: root.width - root.frame, y: root.height - root.cornerLength }
            ]
            Item {
                x: modelData.x
                y: modelData.y - 1
                width: root.frame
                height: 2
                Rectangle { y: 0; height: 1; width: parent.width; color: joins.dark }
                Rectangle { y: 1; height: 1; width: parent.width; color: joins.light }
            }
        }
    }

    // Inside bevel: sunken edge around the title bar and client area.
    Bevel {
        visible: !root.maximized
        filled: false
        sunken: true
        base: root.base
        bw: root.insideBevel
        x: root.frame - root.insideBevel
        y: root.frame - root.insideBevel
        width: root.width - 2 * (root.frame - root.insideBevel)
        height: root.height - 2 * (root.frame - root.insideBevel)
    }

    Item {
        id: titleRow
        x: root.maximized ? 0 : root.frame
        y: root.maximized ? 0 : root.frame
        width: root.width - (root.maximized ? 0 : 2 * root.frame)
        height: root.titleHeight

        // Only mwm's gadgets have components; ButtonGroup skips any other
        // button type in the KWin layout (close, on all desktops, ...).
        ButtonGroup {
            id: leftButtonGroup
            spacing: 0
            explicitSpacer: root.titleHeight
            menuButton: menuButtonComponent
            minimizeButton: minimizeButtonComponent
            maximizeButton: maximizeButtonComponent
            buttons: options.titleButtonsLeft
            anchors {
                top: parent.top
                left: parent.left
            }
        }

        // The title gadget: raised with a 1px join bevel.
        Bevel {
            id: titleBevel
            base: root.base
            anchors {
                top: parent.top
                bottom: parent.bottom
                left: leftButtonGroup.right
                right: rightButtonGroup.left
            }
            Text {
                id: caption
                anchors {
                    fill: parent
                    leftMargin: 6
                    rightMargin: 6
                }
                horizontalAlignment: Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                textFormat: Text.PlainText
                text: decoration.client.caption
                color: root.textColor
                elide: Text.ElideRight
                renderType: Text.QtRendering
                antialiasing: true
            }
        }

        ButtonGroup {
            id: rightButtonGroup
            spacing: 0
            explicitSpacer: root.titleHeight
            menuButton: menuButtonComponent
            minimizeButton: minimizeButtonComponent
            maximizeButton: maximizeButtonComponent
            buttons: options.titleButtonsRight
            anchors {
                top: parent.top
                right: parent.right
            }
        }

        Component.onCompleted: decoration.installTitleItem(titleRow)
    }

    // Window menu gadget: MenuButton supplies mwm's click = menu,
    // double click = close behavior; MwmFace paints over its icon.
    Component {
        id: menuButtonComponent
        MenuButton {
            id: menuButton
            // mwm: double click on the menu gadget closes the window. Without this,
            // MenuButton follows KWin's option (off by default), opens the menu on the
            // first click, and the second click reaches the title bar and maximizes.
            closeOnDoubleClick: true
            width: root.titleHeight
            height: root.titleHeight
            MwmFace {
                buttonType: DecorationOptions.DecorationButtonMenu
                base: root.base
                pressed: menuButton.pressed
            }
        }
    }

    Component {
        id: minimizeButtonComponent
        DecorationButton {
            id: button
            buttonType: DecorationOptions.DecorationButtonMinimize
            width: root.titleHeight
            height: root.titleHeight
            MwmFace {
                buttonType: button.buttonType
                base: root.base
                pressed: button.pressed
            }
        }
    }

    Component {
        id: maximizeButtonComponent
        DecorationButton {
            id: button
            objectName: "maximizeButton"
            buttonType: DecorationOptions.DecorationButtonMaximizeRestore
            width: root.titleHeight
            height: root.titleHeight
            MwmFace {
                buttonType: button.buttonType
                base: root.base
                pressed: button.pressed
                maximized: root.maximized
            }
        }
    }

    Connections {
        target: options
        function onFontChanged() {
            root.applyFont();
        }
    }
    Connections {
        target: decorationSettings
        function onBorderSizeChanged() {
            root.readBorderSize();
        }
    }
    Component.onCompleted: {
        applyFont();
        readBorderSize();
    }
}
