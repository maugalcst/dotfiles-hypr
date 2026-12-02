import QtQuick
import QtQuick.Controls
import SddmComponents 2.0

Rectangle {
    id: root
    width: Screen.width
    height: Screen.height
    color: "#070707"

    property real s: height / 1080
    property string mono: "JetBrainsMono Nerd Font"
    property string display: "Rajdhani"
    property string user: userModel.lastUser !== "" ? userModel.lastUser : "mau"
    property bool failed: false

    readonly property color cText: "#d4cfc9"
    readonly property color cDim: "#6a6560"
    readonly property color cFaint: "#3a3632"
    readonly property color cAlert: "#c4846a"

    Text {
        id: tl
        anchors { top: parent.top; left: parent.left; margins: 40 * s }
        text: "NOUS // AUTH REQUIRED"
        color: root.cDim
        opacity: 0
        font { family: root.mono; pixelSize: 11 * s; letterSpacing: 4 * s }
    }
    Text {
        id: br
        anchors { bottom: parent.bottom; right: parent.right; margins: 40 * s }
        text: "μηδὲν ἄγαν"
        color: root.cFaint
        opacity: 0
        font { family: root.mono; pixelSize: 11 * s; letterSpacing: 4 * s }
    }

    Column {
        id: block
        anchors { left: parent.left; bottom: parent.bottom; leftMargin: 110 * s; bottomMargin: 120 * s }
        opacity: 0
        transform: Translate { id: rise; y: 24 * s }

        Text {
            id: clock
            color: root.cText
            font { family: root.display; pixelSize: 168 * s; weight: Font.Medium }
            transform: Translate { x: -8 * s }
        }
        Text {
            id: date
            color: root.cDim
            font { family: root.mono; pixelSize: 13 * s; letterSpacing: 4 * s }
        }

        Item { width: 1; height: 56 * s }

        Text {
            id: prompt
            property string full: "[" + root.user + "@nous]$ authenticate"
            property int typed: 0
            text: full.substring(0, typed)
            color: root.cDim
            font { family: root.mono; pixelSize: 14 * s }
        }

        Item { width: 1; height: 10 * s }

        Item {
            id: field
            width: 380 * s
            height: 40 * s
            transform: Translate { id: shakeT; x: 0 }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width
                spacing: 10 * s
                Text {
                    id: pwLabel
                    text: "password:"
                    color: root.cDim
                    font { family: root.mono; pixelSize: 15 * s }
                    anchors.verticalCenter: parent.verticalCenter
                }
                TextField {
                    id: passwordField
                    width: parent.width - pwLabel.width - parent.spacing
                    height: 36 * s
                    echoMode: TextInput.Password
                    passwordCharacter: "·"
                    color: root.cText
                    font { family: root.mono; pixelSize: 15 * s }
                    background: Rectangle { color: "transparent" }
                    onTextChanged: if (text.length > 0) root.failed = false
                    Keys.onReturnPressed: root.login()
                    Keys.onEnterPressed: root.login()
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: Math.max(1, 1 * s)
                color: root.failed ? root.cAlert
                     : (passwordField.text.length > 0 ? "#8a8580" : root.cFaint)
                Behavior on color { ColorAnimation { duration: 250 } }
            }
        }

        Item { width: 1; height: 12 * s }

        Text {
            text: "auth failed — try again"
            color: root.cAlert
            opacity: root.failed ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
            font { family: root.mono; pixelSize: 12 * s; letterSpacing: 1 * s }
        }
    }

    Timer {
        interval: 1000; running: true; repeat: true; triggeredOnStart: true
        onTriggered: {
            var d = new Date()
            clock.text = Qt.formatTime(d, "hh:mm")
            date.text = Qt.formatDate(d, "dddd · dd MMMM").toLowerCase()
        }
    }
    Timer {
        id: typer
        interval: 38; repeat: true
        onTriggered: prompt.typed < prompt.full.length ? prompt.typed++ : stop()
    }

    ParallelAnimation {
        id: intro
        NumberAnimation { target: block; property: "opacity"; to: 1; duration: 900; easing.type: Easing.OutCubic }
        NumberAnimation { target: rise; property: "y"; to: 0; duration: 900; easing.type: Easing.OutCubic }
        NumberAnimation { target: tl; property: "opacity"; to: 1; duration: 1400; easing.type: Easing.OutCubic }
        NumberAnimation { target: br; property: "opacity"; to: 1; duration: 1400; easing.type: Easing.OutCubic }
        onFinished: typer.start()
    }

    SequentialAnimation {
        id: shake
        NumberAnimation { target: shakeT; property: "x"; to: 14 * s; duration: 50 }
        NumberAnimation { target: shakeT; property: "x"; to: -12 * s; duration: 60 }
        NumberAnimation { target: shakeT; property: "x"; to: 8 * s; duration: 60 }
        NumberAnimation { target: shakeT; property: "x"; to: -4 * s; duration: 60 }
        NumberAnimation { target: shakeT; property: "x"; to: 0; duration: 60 }
    }

    function login() {
        root.failed = false
        sddm.login(root.user, passwordField.text, sessionModel.lastIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.failed = true
            passwordField.text = ""
            shake.start()
            passwordField.forceActiveFocus()
        }
    }

    Component.onCompleted: {
        intro.start()
        passwordField.forceActiveFocus()
    }
}
