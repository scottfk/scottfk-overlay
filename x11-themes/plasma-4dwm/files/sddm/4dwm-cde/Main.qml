/*
    20261213 - Created by Claude (claude.ai, Anthropic) - scottfk
    20261213 - Show the login box on one screen only: the greeter's primary, or theme.conf screen= - Claude - scottfk

    4Dwm CDE: an SDDM greeter in the style of the CDE login manager
    (dtlogin). One beveled box with a logo pane, "Welcome to <host>", and a
    single field that asks for the user name, then the password, over a row
    of OK / Start Over / Options / Help buttons. The session and the power
    actions live in the Options menu, as in dtlogin. Colors default to CDE's
    Default palette; see theme.conf to change them.

    SPDX-License-Identifier: GPL-2.0-or-later
*/
import QtQuick
import QtQuick.Window

Rectangle {
    id: root
    width: 1920
    height: 1200

    function cfg(key, fallback) {
        var v = config[key];
        return (v === undefined || v === null || v === "") ? fallback : v;
    }

    readonly property string fontFamily: cfg("font", "IBM Plex Sans")
    readonly property color panelColor: cfg("panelColor", "#aeb2c3")
    readonly property color buttonColor: cfg("buttonColor", "#aeb2c3")
    readonly property color fieldColor: cfg("fieldColor", "#bdc1cf")
    readonly property color logoColor: cfg("logoColor", "#959bb0")
    readonly property color indicatorColor: cfg("indicatorColor", "#e2c84e")
    readonly property color textColor: cfg("textColor", "#000000")
    readonly property color errorColor: cfg("errorColor", "#a00000")
    readonly property bool showClock: cfg("showClock", "false") === "true"
    readonly property string host: sddm.hostName ? sddm.hostName : "localhost"

    // SDDM opens one greeter window per screen; draw the login box on only one.
    readonly property string pinnedScreen: cfg("screen", "")
    readonly property bool showHere: pinnedScreen !== "" ? Screen.name === pinnedScreen
                                                          : (typeof primaryScreen === "undefined" || primaryScreen)

    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property var sessionNames: []
    property bool askPassword: false
    property string userName: ""
    property bool busy: false

    color: cfg("backgroundColor", "#2d3647")

    // Optional classic X root weave in two colors.
    Canvas {
        anchors.fill: parent
        visible: root.cfg("backgroundPattern", "none") === "weave"
        onPaint: {
            var c = getContext("2d");
            c.fillStyle = root.cfg("backgroundColor", "#2d3647");
            c.fillRect(0, 0, width, height);
            c.fillStyle = c.createPattern(root.cfg("weaveColor", "#46536b"), Qt.Dense4Pattern);
            c.fillRect(0, 0, width, height);
        }
    }
    Image {
        anchors.fill: parent
        source: root.cfg("background", "")
        fillMode: Image.PreserveAspectCrop
        visible: status === Image.Ready
        asynchronous: true
    }

    Repeater {
        model: sessionModel
        delegate: Item {
            Component.onCompleted: {
                var a = root.sessionNames.slice();
                a[index] = model.name;
                root.sessionNames = a;
            }
        }
    }

    function startOver() {
        busy = false;
        askPassword = false;
        userName = "";
        field.clear();
        status.message = "";
        field.forceActiveFocus();
    }

    function submit() {
        if (busy)
            return;
        if (!askPassword) {
            if (field.text === "")
                return;
            userName = field.text;
            field.clear();
            status.message = "";
            askPassword = true;
            return;
        }
        busy = true;
        status.isError = false;
        status.message = "";
        sddm.login(userName, field.text, root.sessionIndex);
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.startOver();
            status.isError = true;
            status.message = "Login incorrect; please try again.";
        }
        function onInformationMessage(message) {
            status.isError = false;
            status.message = message;
        }
    }

    // ---- The dtlogin box ----
    Bevel {
        id: box
        visible: root.showHere
        readonly property int pad: 14
        readonly property int contentBottom: pad + Math.max(logoPane.height, right.height + 10)
        width: Math.min(720, root.width - 40)
        height: buttons.y + buttons.height + pad
        anchors.centerIn: parent
        base: root.panelColor
        bw: 3

        // Logo pane: a front-panel style workspace switcher.
        Bevel {
            id: logoPane
            x: box.pad
            y: box.pad
            width: 230
            height: 230
            base: root.logoColor
            sunken: true
            bw: 2

            Grid {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -14
                columns: 2
                spacing: 6
                Repeater {
                    model: ["#7d9fb6", "#a68aa8", "#8fae8a", "#c5a978"]
                    delegate: Bevel {
                        width: 64; height: 44
                        base: modelData
                        sunken: index === 0
                        bw: 2
                        Text {
                            anchors.centerIn: parent
                            text: ["One", "Two", "Three", "Four"][index]
                            color: root.textColor
                            font.family: root.fontFamily
                            font.pixelSize: 13
                        }
                    }
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 18
                text: "Common Desktop\nEnvironment"
                horizontalAlignment: Text.AlignHCenter
                color: root.textColor
                font.family: root.fontFamily
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
        }

        Column {
            id: right
            x: logoPane.x + logoPane.width + 22
            y: box.pad + 10
            width: box.width - x - box.pad - 8
            spacing: 10

            Text {
                width: parent.width
                text: "Welcome to " + root.host
                wrapMode: Text.Wrap
                color: root.textColor
                font.family: root.fontFamily
                font.pixelSize: 30
                font.weight: Font.Bold
            }
            Item { width: 1; height: 34 }
            Text {
                text: root.askPassword ? "Please enter your password" : "Please enter your user name"
                color: root.textColor
                font.family: root.fontFamily
                font.pixelSize: 16
            }
            MotifField {
                id: field
                width: parent.width
                base: root.fieldColor
                textColor: root.textColor
                fontFamily: root.fontFamily
                fontSize: 16
                echoMode: !root.askPassword ? TextInput.Normal
                        : (root.cfg("passwordEcho", "none") === "stars" ? TextInput.Password : TextInput.NoEcho)
                KeyNavigation.tab: okButton
                onAccepted: root.submit()
            }
            Text {
                id: status
                property bool isError: false
                property string message: ""
                width: parent.width
                height: font.pixelSize * 2.6
                wrapMode: Text.Wrap
                text: message !== "" ? message : (keyboard.capsLock ? "Caps Lock is on." : "")
                color: isError ? root.errorColor : root.textColor
                font.family: root.fontFamily
                font.pixelSize: 14
            }
            Text {
                text: "Session: " + (root.sessionNames[root.sessionIndex] || "default")
                color: root.textColor
                font.family: root.fontFamily
                font.pixelSize: 13
                font.italic: true
            }
        }

        MotifSeparator {
            id: sep
            x: box.pad
            y: box.contentBottom + 8
            width: box.width - 2 * box.pad
            base: root.panelColor
        }

        Row {
            id: buttons
            readonly property real bw: (width - 3 * spacing) / 4
            x: box.pad
            y: sep.y + sep.height + 6
            width: box.width - 2 * box.pad
            spacing: 18

            MotifButton {
                id: okButton
                width: buttons.bw
                text: "OK"
                isDefault: true
                base: root.buttonColor
                textColor: root.textColor
                fontFamily: root.fontFamily
                fontSize: 15
                enabled: !root.busy
                onClicked: root.submit()
            }
            MotifButton {
                width: buttons.bw
                anchors.verticalCenter: okButton.verticalCenter
                text: "Start Over"
                base: root.buttonColor
                textColor: root.textColor
                fontFamily: root.fontFamily
                fontSize: 15
                onClicked: root.startOver()
            }
            MotifButton {
                id: optionsButton
                width: buttons.bw
                anchors.verticalCenter: okButton.verticalCenter
                text: "Options"
                base: root.buttonColor
                textColor: root.textColor
                fontFamily: root.fontFamily
                fontSize: 15
                onClicked: optionsMenu.open(optionsButton)
            }
            MotifButton {
                id: helpButton
                width: buttons.bw
                anchors.verticalCenter: okButton.verticalCenter
                text: "Help"
                base: root.buttonColor
                textColor: root.textColor
                fontFamily: root.fontFamily
                fontSize: 15
                onClicked: {
                    helpDialog.visible = true;
                    helpOk.forceActiveFocus();
                }
            }
        }
    }

    Text {
        id: clock
        visible: root.showClock && root.showHere
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: box.bottom
        anchors.topMargin: 20
        color: "#e0e2ea"
        font.family: root.fontFamily
        font.pixelSize: 18
        function update() {
            text = Qt.formatDateTime(new Date(), "dddd, MMMM d   " + Qt.locale().timeFormat(Locale.ShortFormat));
        }
        Timer {
            interval: 1000
            running: clock.visible
            repeat: true
            triggeredOnStart: true
            onTriggered: clock.update()
        }
    }

    MotifMenu {
        id: optionsMenu
        base: root.panelColor
        onClosed: if (!helpDialog.visible) field.forceActiveFocus()

        Text {
            x: 12
            height: implicitHeight + 8
            verticalAlignment: Text.AlignVCenter
            text: "Session"
            color: root.textColor
            font.family: root.fontFamily
            font.pixelSize: 14
            font.weight: Font.Bold
        }
        MotifSeparator { base: root.panelColor }
        Repeater {
            model: sessionModel
            delegate: MotifMenuItem {
                text: model.name
                checkable: true
                checked: index === root.sessionIndex
                base: root.panelColor
                textColor: root.textColor
                selectColor: root.indicatorColor
                fontFamily: root.fontFamily
                onTriggered: {
                    root.sessionIndex = index;
                    optionsMenu.close();
                }
            }
        }
        MotifSeparator { base: root.panelColor }
        MotifMenuItem {
            text: "Suspend"
            enabled: sddm.canSuspend
            base: root.panelColor
            textColor: root.textColor
            fontFamily: root.fontFamily
            onTriggered: { optionsMenu.close(); sddm.suspend(); }
        }
        MotifMenuItem {
            text: "Restart"
            enabled: sddm.canReboot
            base: root.panelColor
            textColor: root.textColor
            fontFamily: root.fontFamily
            onTriggered: { optionsMenu.close(); sddm.reboot(); }
        }
        MotifMenuItem {
            text: "Shut Down"
            enabled: sddm.canPowerOff
            base: root.panelColor
            textColor: root.textColor
            fontFamily: root.fontFamily
            onTriggered: { optionsMenu.close(); sddm.powerOff(); }
        }
        MotifSeparator { base: root.panelColor }
        MotifMenuItem {
            text: "Reset Login Screen"
            base: root.panelColor
            textColor: root.textColor
            fontFamily: root.fontFamily
            onTriggered: { optionsMenu.close(); root.startOver(); }
        }
    }

    // Motif information dialog for Help.
    Item {
        id: helpDialog
        anchors.fill: parent
        visible: false
        z: 200
        function dismiss() {
            visible = false;
            field.forceActiveFocus();
        }
        MouseArea { anchors.fill: parent }
        Keys.onEscapePressed: dismiss()

        Bevel {
            width: Math.min(560, root.width - 60)
            height: helpText.height + helpOk.height + 70
            anchors.centerIn: parent
            base: root.panelColor
            bw: 3

            Bevel {
                id: infoIcon
                x: 20; y: 20
                width: 40; height: 40
                base: root.panelColor
                sunken: true
                bw: 2
                Text {
                    anchors.centerIn: parent
                    text: "i"
                    color: root.textColor
                    font.family: "DejaVu Serif"
                    font.pixelSize: 30
                    font.weight: Font.Bold
                    font.italic: true
                }
            }
            Text {
                id: helpText
                x: infoIcon.x + infoIcon.width + 18
                y: 20
                width: parent.width - x - 20
                wrapMode: Text.Wrap
                color: root.textColor
                font.family: root.fontFamily
                font.pixelSize: 14
                lineHeight: 1.15
                text: "Type your user name and press Return or click OK, then type your password the same way.\n\n" +
                      "Options → Session picks the desktop to start after you log in. The Options menu also " +
                      "has Suspend, Restart and Shut Down.\n\n" +
                      "Start Over clears what you have typed and asks for your user name again."
            }
            MotifSeparator {
                x: 6
                width: parent.width - 12
                y: helpOk.y - 12
                base: root.panelColor
            }
            MotifButton {
                id: helpOk
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 12
                text: "OK"
                isDefault: true
                base: root.buttonColor
                textColor: root.textColor
                fontFamily: root.fontFamily
                fontSize: 15
                onClicked: helpDialog.dismiss()
                Keys.onEscapePressed: helpDialog.dismiss()
            }
        }
    }

    Component.onCompleted: {
        if (cfg("prefillLastUser", "false") === "true" && userModel.lastUser) {
            userName = userModel.lastUser;
            askPassword = true;
        }
        field.forceActiveFocus();
    }
}
