/*
    20261213 - Created by Claude (claude.ai, Anthropic) - scottfk
    20261213 - Window frame and face tiles moved to DwmFrame.qml/FaceTile.qml - Claude - scottfk
    20261213 - Show the login box on one screen only: the greeter's primary, or theme.conf screen= - Claude - scottfk

    4Dwm IRIX: an SDDM greeter in the style of the IRIX 6.5 Indigo Magic
    login (clogin). A 4Dwm/mwm-framed panel with an italic, left-justified
    title holds a row of user faces, Login and Password fields, a session
    option menu and the power buttons. Colors default to the Indigo Magic
    scheme shipped with plasma-4dwm; see theme.conf to change them.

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
    readonly property color panelColor: cfg("panelColor", "#c1c1c1")
    readonly property color frameColor: cfg("frameColor", "#a59f80")
    readonly property color buttonColor: cfg("buttonColor", "#999999")
    readonly property color fieldColor: cfg("fieldColor", "#b98e8e")
    readonly property color selectColor: cfg("selectColor", "#d5d5d5")
    readonly property color indicatorColor: cfg("indicatorColor", "#d6b84a")
    readonly property color textColor: cfg("textColor", "#000000")
    readonly property color errorColor: cfg("errorColor", "#b00000")
    readonly property bool showClock: cfg("showClock", "true") === "true"
    readonly property string host: sddm.hostName ? sddm.hostName : "IRIS"

    // SDDM opens one greeter window per screen; draw the login box on only one.
    readonly property string pinnedScreen: cfg("screen", "")
    readonly property bool showHere: pinnedScreen !== "" ? Screen.name === pinnedScreen
                                                          : (typeof primaryScreen === "undefined" || primaryScreen)

    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property var sessionNames: []
    property var userNames: []
    property bool busy: false

    gradient: Gradient {
        GradientStop { position: 0.0; color: root.cfg("backgroundTop", "#56708f") }
        GradientStop { position: 1.0; color: root.cfg("backgroundBottom", "#1b2230") }
    }

    Image {
        anchors.fill: parent
        source: root.cfg("background", "")
        fillMode: Image.PreserveAspectCrop
        visible: status === Image.Ready
        asynchronous: true
    }

    // Collect session and user names (models expose their roles only to delegates).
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
    Repeater {
        model: userModel
        delegate: Item {
            Component.onCompleted: {
                var a = root.userNames.slice();
                a[index] = model.name;
                root.userNames = a;
            }
        }
    }

    function pickUser(i) {
        faces.currentIndex = i;
        loginField.text = userNames[i];
        passwordField.clear();
        passwordField.forceActiveFocus();
    }

    function doLogin() {
        if (busy)
            return;
        if (loginField.text === "") {
            status.isError = false;
            status.message = "Select your icon, or type your login name.";
            loginField.forceActiveFocus();
            return;
        }
        busy = true;
        status.isError = false;
        status.message = "Logging in…";
        sddm.login(loginField.text, passwordField.text, root.sessionIndex);
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false;
            status.isError = true;
            status.message = "Login incorrect. Please try again.";
            passwordField.clear();
            passwordField.forceActiveFocus();
        }
        function onLoginSucceeded() {
            status.isError = false;
            status.message = "Starting " + (root.sessionNames[root.sessionIndex] || "session") + "…";
        }
        function onInformationMessage(message) {
            status.isError = false;
            status.message = message;
        }
    }

    // ---- The 4Dwm-framed login window ----
    DwmFrame {
        id: win
        visible: root.showHere
        readonly property int pad: 26
        title: "Login: " + root.host
        frameColor: root.frameColor
        panelColor: root.panelColor
        textColor: root.textColor
        fontFamily: root.fontFamily

        width: Math.min(820, root.width - 40)
        height: 2 * frame + th + 6 + 2 * pad + content.height
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -Math.round(root.height * 0.03)

        Column {
            id: content
            x: win.clientX + win.pad
            y: win.clientY + win.pad + 3
            width: win.clientWidth - 2 * win.pad
            spacing: 16

            Row {
                spacing: 18
                Canvas {
                    id: emblem
                    width: 72; height: 72
                    onPaint: {
                        var c = getContext("2d");
                        c.reset();
                        var cx = 36, s = 26, h = Math.round(s * 0.58);
                        var top = [[cx, 6], [cx + s, 6 + h], [cx, 6 + 2 * h], [cx - s, 6 + h]];
                        var left = [[cx - s, 6 + h], [cx, 6 + 2 * h], [cx, 6 + 2 * h + s], [cx - s, 6 + h + s]];
                        var right = [[cx + s, 6 + h], [cx, 6 + 2 * h], [cx, 6 + 2 * h + s], [cx + s, 6 + h + s]];
                        function face(pts, col) {
                            c.beginPath();
                            c.moveTo(pts[0][0], pts[0][1]);
                            for (var i = 1; i < pts.length; i++)
                                c.lineTo(pts[i][0], pts[i][1]);
                            c.closePath();
                            c.fillStyle = col;
                            c.fill();
                            c.lineWidth = 1.5;
                            c.strokeStyle = "#000000";
                            c.stroke();
                        }
                        face(top, "#e2d8a4");
                        face(left, "#8fa6c4");
                        face(right, "#4e6283");
                    }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    Text {
                        text: "Welcome to " + root.host
                        color: root.textColor
                        font.family: root.fontFamily
                        font.pixelSize: 30
                        font.weight: Font.Medium
                        font.italic: true
                    }
                    Text {
                        text: "Select your icon, or type your login name:"
                        color: root.textColor
                        font.family: root.fontFamily
                        font.pixelSize: 15
                    }
                }
            }

            // User faces.
            Bevel {
                width: content.width
                height: 136
                base: Qt.darker(root.panelColor, 1.07)
                sunken: true
                bw: 2

                ListView {
                    id: faces
                    readonly property int tile: 112
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Math.min(count * tile + Math.max(0, count - 1) * spacing, parent.width - 12)
                    height: 124
                    orientation: ListView.Horizontal
                    spacing: 6
                    clip: true
                    model: userModel
                    currentIndex: userModel.lastIndex
                    activeFocusOnTab: true
                    highlightFollowsCurrentItem: false
                    boundsBehavior: Flickable.StopAtBounds
                    Keys.onReturnPressed: root.pickUser(currentIndex)
                    Keys.onEnterPressed: root.pickUser(currentIndex)
                    Keys.onSpacePressed: root.pickUser(currentIndex)
                    onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)

                    delegate: FaceTile {
                        textColor: root.textColor
                        selectColor: root.selectColor
                        panelColor: root.panelColor
                        fontFamily: root.fontFamily
                        onPicked: (i) => root.pickUser(i)
                    }
                }
            }

            // Login and password fields.
            Grid {
                anchors.horizontalCenter: parent.horizontalCenter
                columns: 2
                columnSpacing: 12
                rowSpacing: 8
                verticalItemAlignment: Grid.AlignVCenter
                horizontalItemAlignment: Grid.AlignRight

                Text {
                    text: "Login:"
                    color: root.textColor
                    font.family: root.fontFamily
                    font.pixelSize: 16
                }
                MotifField {
                    id: loginField
                    width: 340
                    base: root.fieldColor
                    textColor: root.textColor
                    fontFamily: root.fontFamily
                    KeyNavigation.tab: passwordField
                    KeyNavigation.backtab: faces
                    onAccepted: passwordField.forceActiveFocus()
                    onTextChanged: {
                        var i = root.userNames.indexOf(text);
                        if (i >= 0)
                            faces.currentIndex = i;
                    }
                }
                Text {
                    text: "Password:"
                    color: root.textColor
                    font.family: root.fontFamily
                    font.pixelSize: 16
                }
                MotifField {
                    id: passwordField
                    width: 340
                    base: root.fieldColor
                    textColor: root.textColor
                    fontFamily: root.fontFamily
                    echoMode: root.cfg("passwordEcho", "stars") === "none" ? TextInput.NoEcho : TextInput.Password
                    KeyNavigation.backtab: loginField
                    onAccepted: root.doLogin()
                }
            }

            Item {
                width: content.width
                height: status.font.pixelSize + 6
                Text {
                    id: status
                    property bool isError: false
                    property string message: ""
                    anchors.centerIn: parent
                    text: message !== "" ? message : (keyboard.capsLock ? "Caps Lock is on." : "")
                    color: isError ? root.errorColor : root.textColor
                    font.family: root.fontFamily
                    font.pixelSize: 15
                    font.italic: true
                }
            }

            MotifSeparator { width: content.width; base: root.panelColor }

            Item {
                width: content.width
                height: loginButton.height

                Row {
                    spacing: 10
                    anchors.verticalCenter: parent.verticalCenter
                    MotifButton {
                        id: loginButton
                        text: "Log In"
                        isDefault: true
                        base: root.buttonColor
                        textColor: root.textColor
                        fontFamily: root.fontFamily
                        enabled: !root.busy
                        onClicked: root.doLogin()
                    }
                    MotifButton {
                        id: sessionButton
                        anchors.verticalCenter: parent.verticalCenter
                        optionMenu: true
                        text: root.sessionNames[root.sessionIndex] || "Session"
                        base: root.buttonColor
                        textColor: root.textColor
                        fontFamily: root.fontFamily
                        onClicked: sessionMenu.open(sessionButton)
                    }
                }
                Row {
                    spacing: 10
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    MotifButton {
                        visible: sddm.canSuspend
                        text: "Suspend"
                        base: root.buttonColor
                        textColor: root.textColor
                        fontFamily: root.fontFamily
                        onClicked: sddm.suspend()
                    }
                    MotifButton {
                        visible: sddm.canReboot
                        text: "Restart"
                        base: root.buttonColor
                        textColor: root.textColor
                        fontFamily: root.fontFamily
                        onClicked: sddm.reboot()
                    }
                    MotifButton {
                        visible: sddm.canPowerOff
                        text: "Shut Down"
                        base: root.buttonColor
                        textColor: root.textColor
                        fontFamily: root.fontFamily
                        onClicked: sddm.powerOff()
                    }
                }
            }
        }
    }

    Text {
        id: clock
        visible: root.showClock && root.showHere
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 24
        color: "#e8e8e8"
        style: Text.Raised
        styleColor: "#10151f"
        font.family: root.fontFamily
        font.pixelSize: 20
        font.italic: true
        font.weight: Font.Medium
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
        id: sessionMenu
        base: root.panelColor
        onClosed: sessionButton.forceActiveFocus()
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
                    sessionMenu.close();
                }
            }
        }
    }

    Component.onCompleted: {
        if (userModel.lastUser) {
            loginField.text = userModel.lastUser;
            passwordField.forceActiveFocus();
        } else {
            loginField.forceActiveFocus();
        }
    }
}
