/*
 *  National Investigation Agency (NIA) - Tactical Logout Controls UI
 */

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import org.kde.coreaddons as KCoreAddons
import org.kde.plasma.private.sessions

import "timer.js" as AutoTriggerTimer

Item {
    id: controls
    anchors.fill: parent

    readonly property Item hostRoot: parent
    readonly property bool showAllOptions: (typeof sdtype !== "undefined" && typeof ShutdownType !== "undefined")
                                            ? (sdtype === ShutdownType.ShutdownTypeDefault)
                                            : true

    readonly property color hudGreen:       "#4ef289"
    readonly property color tacticalOlive:  "#283523"
    readonly property color alertRed:       "#ff3344"
    readonly property color warningAmber:   "#e5a93c"
    readonly property color borderMuted:    "#253523"
    readonly property color textMuted:      "#72846f"

    opacity: 0
    onHostRootChanged: fadeIn.restart()

    NumberAnimation {
        id: fadeIn
        target: controls
        property: "opacity"
        from: 0
        to: 1
        duration: 250
        easing.type: Easing.OutCubic
    }

    KCoreAddons.KUser {
        id: kuser
    }

    SessionsModel {
        id: otherSessionsModel
        includeUnusedSessions: false
        includeOwnSession: false
    }

    // Capture all keys to cancel auto trigger countdown
    Keys.onPressed: function(event) {
        AutoTriggerTimer.cancelAutoTrigger()
        if (event.key === Qt.Key_Escape) {
            if (hostRoot && hostRoot.cancelRequested) {
                hostRoot.cancelRequested()
                event.accepted = true
            }
        }
    }

    // ── Central Command Console Frame ──
    Rectangle {
        id: consoleBox
        width: Math.min(parent.width - 60, 940)
        height: Math.min(parent.height - 80, 560)
        anchors.centerIn: parent
        color: "#0b0f0b"
        border.color: "#283b26"
        border.width: 1
        radius: 4

        // Inner glowing border
        Rectangle {
            anchors.fill: parent
            anchors.margins: 3
            color: "transparent"
            border.color: "#162215"
            border.width: 1
            radius: 2
        }

        // Tactical Corner Markers
        Rectangle { width: 14; height: 2; color: controls.hudGreen; anchors.left: parent.left; anchors.top: parent.top; anchors.margins: 6 }
        Rectangle { width: 2; height: 14; color: controls.hudGreen; anchors.left: parent.left; anchors.top: parent.top; anchors.margins: 6 }
        Rectangle { width: 14; height: 2; color: controls.hudGreen; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 6 }
        Rectangle { width: 2; height: 14; color: controls.hudGreen; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 6 }
        Rectangle { width: 14; height: 2; color: controls.hudGreen; anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 6 }
        Rectangle { width: 2; height: 14; color: controls.hudGreen; anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 6 }
        Rectangle { width: 14; height: 2; color: controls.hudGreen; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 6 }
        Rectangle { width: 2; height: 14; color: controls.hudGreen; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 6 }

        // Top Status Header
        Rectangle {
            id: topHeader
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 38
            color: "#101811"
            border.color: "#1d2b1c"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16

                Text {
                    text: "[ NATIONAL INVESTIGATION AGENCY // CENTRAL COMMAND ]"
                    font.family: "monospace"
                    font.pixelSize: 11
                    font.bold: true
                    color: controls.hudGreen
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "PROTOCOL //: AUTH-TERMINATION"
                    font.family: "monospace"
                    font.pixelSize: 10
                    color: "#9cb597"
                }

                Rectangle {
                    width: 8; height: 8; radius: 4
                    color: controls.hudGreen
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        NumberAnimation { to: 0.3; duration: 800 }
                        NumberAnimation { to: 1.0; duration: 800 }
                    }
                }
            }
        }

        // Main Center Content
        ColumnLayout {
            anchors.top: topHeader.bottom
            anchors.bottom: bottomFooter.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 20
            spacing: 12

            // NIA Vector Emblem
            Item {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 140
                Layout.preferredHeight: 140

                // Subtle circular radar sweep glow
                Rectangle {
                    anchors.centerIn: parent
                    width: 150; height: 150
                    radius: 75
                    color: "transparent"
                    border.color: Qt.rgba(78/255, 242/255, 137/255, 0.15)
                    border.width: 1
                }

                Image {
                    id: logo
                    anchors.centerIn: parent
                    width: 130
                    height: 130
                    source: Qt.resolvedUrl("assets/NIA-logo.svg")
                    sourceSize.width: 260
                    sourceSize.height: 260
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    asynchronous: true
                    onStatusChanged: {
                        if (status === Image.Error) {
                            source = Qt.resolvedUrl("assets/NIA-logo.png")
                        }
                    }
                }
            }

            // Operator Badge
            Column {
                Layout.alignment: Qt.AlignHCenter
                spacing: 3

                Text {
                    text: "SECURITY TERMINATION PROTOCOL"
                    font.family: "monospace"
                    font.pixelSize: 16
                    font.bold: true
                    color: "#ffffff"
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                Text {
                    readonly property string opName: (kuser.fullName && kuser.fullName.length > 0)
                                                      ? kuser.fullName.toUpperCase()
                                                      : (kuser.loginName ? kuser.loginName.toUpperCase() : "OPERATOR")
                    text: "ACTIVE OPERATOR: [ " + opName + " ] // CLEARANCE: LEVEL-5"
                    font.family: "monospace"
                    font.pixelSize: 11
                    color: controls.hudGreen
                    anchors.horizontalCenter: parent.horizontalCenter
                }
            }

            // Warning Banner for Multi-User
            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: parent.width - 40
                Layout.preferredHeight: 28
                color: Qt.rgba(229/255, 169/255, 60/255, 0.12)
                border.color: controls.warningAmber
                radius: 2
                visible: otherSessionsModel.count > 0

                Row {
                    anchors.centerIn: parent
                    spacing: 8
                    Text {
                        text: "⚠ CAUTION:"
                        font.family: "monospace"
                        font.pixelSize: 10
                        font.bold: true
                        color: controls.warningAmber
                    }
                    Text {
                        text: otherSessionsModel.count + " OTHER USER(S) CURRENTLY LOGGED IN. ACTIVE WORK MAY BE DISRUPTED."
                        font.family: "monospace"
                        font.pixelSize: 10
                        color: "#ffdd88"
                    }
                }
            }

            // Automatic Countdown Alert Box
            Rectangle {
                id: countdownBox
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: Math.min(parent.width - 40, 700)
                Layout.preferredHeight: 48
                color: "#181010"
                border.color: controls.alertRed
                border.width: 1
                radius: 3
                visible: hostRoot && hostRoot.countingDown

                Column {
                    anchors.fill: parent
                    anchors.margins: 6
                    spacing: 4

                    RowLayout {
                        width: parent.width
                        Text {
                            text: "[ ! ] AUTOMATIC PROTOCOL EXECUTION IN:"
                            font.family: "monospace"
                            font.pixelSize: 11
                            font.bold: true
                            color: controls.alertRed
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: (hostRoot ? hostRoot.remainingTime : 0) + " SECONDS"
                            font.family: "monospace"
                            font.pixelSize: 13
                            font.bold: true
                            color: "#ffffff"
                        }
                    }

                    // Countdown progress bar
                    Rectangle {
                        width: parent.width
                        height: 5
                        color: "#251212"
                        radius: 2

                        Rectangle {
                            height: parent.height
                            radius: 2
                            width: (hostRoot && hostRoot.timeout > 0)
                                   ? Math.max(0, parent.width * (hostRoot.remainingTime / hostRoot.timeout))
                                   : parent.width
                            color: controls.alertRed
                            Behavior on width { NumberAnimation { duration: 250 } }
                        }
                    }
                }
            }

            // Tactical Prompt Message when countdown is not active
            Text {
                Layout.alignment: Qt.AlignHCenter
                visible: !(hostRoot && hostRoot.countingDown)
                text: "SELECT DESIRED COMMAND SEQUENCE BELOW OR PRESS [ ESC ] TO ABORT"
                font.family: "monospace"
                font.pixelSize: 11
                color: controls.textMuted
            }

            // Tactical Button Row
            RowLayout {
                id: buttonRow
                Layout.alignment: Qt.AlignHCenter
                spacing: 12

                TacticalButton {
                    id: btnLogout
                    text: "[ LOG OUT ]"
                    subText: "TERMINATE SESSION"
                    iconSymbol: "⏻"
                    accentColor: controls.hudGreen
                    shortcutKey: Qt.Key_L
                    focus: (typeof sdtype !== "undefined" && typeof ShutdownType !== "undefined")
                           ? (sdtype === ShutdownType.ShutdownTypeNone)
                           : true
                    visible: (typeof canLogout !== "undefined") ? canLogout : true
                    onClicked: {
                        AutoTriggerTimer.cancelAutoTrigger()
                        if (hostRoot && hostRoot.logoutRequested) hostRoot.logoutRequested()
                    }
                    KeyNavigation.right: btnSleep.visible ? btnSleep : btnReboot
                }

                TacticalButton {
                    id: btnSleep
                    text: "[ SLEEP ]"
                    subText: "SUSPEND TO RAM"
                    iconSymbol: "⏾"
                    accentColor: "#5fe0c2"
                    shortcutKey: Qt.Key_S
                    visible: (typeof spdMethods !== "undefined" && spdMethods) ? spdMethods.SuspendState : true
                    onClicked: {
                        AutoTriggerTimer.cancelAutoTrigger()
                        if (hostRoot && hostRoot.sleepRequested) hostRoot.sleepRequested()
                    }
                    KeyNavigation.left: btnLogout.visible ? btnLogout : null
                    KeyNavigation.right: btnReboot
                }

                TacticalButton {
                    id: btnReboot
                    text: "[ REBOOT ]"
                    subText: "SYSTEM RESTART"
                    iconSymbol: "⟳"
                    accentColor: controls.warningAmber
                    isWarning: true
                    shortcutKey: Qt.Key_R
                    focus: (typeof sdtype !== "undefined" && typeof ShutdownType !== "undefined")
                           ? (sdtype === ShutdownType.ShutdownTypeReboot)
                           : false
                    visible: (typeof maysd !== "undefined") ? maysd : true
                    onClicked: {
                        AutoTriggerTimer.cancelAutoTrigger()
                        if (hostRoot) {
                            if (typeof softwareUpdatePending !== "undefined" && softwareUpdatePending && hostRoot.rebootUpdateRequested) {
                                hostRoot.rebootUpdateRequested()
                            } else if (hostRoot.rebootRequested) {
                                hostRoot.rebootRequested()
                            }
                        }
                    }
                    KeyNavigation.left: btnSleep.visible ? btnSleep : (btnLogout.visible ? btnLogout : null)
                    KeyNavigation.right: btnShutdown
                }

                TacticalButton {
                    id: btnShutdown
                    text: "[ SHUTDOWN ]"
                    subText: "POWER DOWN HOST"
                    iconSymbol: "⏼"
                    accentColor: controls.alertRed
                    isDestructive: true
                    shortcutKey: Qt.Key_P
                    focus: (typeof sdtype !== "undefined" && typeof ShutdownType !== "undefined")
                           ? (sdtype === ShutdownType.ShutdownTypeHalt)
                           : false
                    visible: (typeof maysd !== "undefined") ? maysd : true
                    onClicked: {
                        AutoTriggerTimer.cancelAutoTrigger()
                        if (hostRoot) {
                            if (typeof softwareUpdatePending !== "undefined" && softwareUpdatePending && hostRoot.haltUpdateRequested) {
                                hostRoot.haltUpdateRequested()
                            } else if (hostRoot.haltRequested) {
                                hostRoot.haltRequested()
                            }
                        }
                    }
                    KeyNavigation.left: btnReboot
                    KeyNavigation.right: btnCancel
                }

                TacticalButton {
                    id: btnCancel
                    text: "[ ABORT ]"
                    subText: "RETURN TO DESKTOP"
                    iconSymbol: "✕"
                    accentColor: "#a0b59d"
                    shortcutKey: Qt.Key_A
                    onClicked: {
                        AutoTriggerTimer.cancelAutoTrigger()
                        if (hostRoot && hostRoot.cancelRequested) hostRoot.cancelRequested()
                    }
                    KeyNavigation.left: btnShutdown
                }
            }
        }

        // Bottom Footer
        Rectangle {
            id: bottomFooter
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 32
            color: "#0c130d"
            border.color: "#1d2b1c"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16

                Text {
                    text: "SYS-INTEGRITY: NORMAL // WORKSTATION TERMINAL ID: 01"
                    font.family: "monospace"
                    font.pixelSize: 10
                    color: controls.textMuted
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "[ ESC ] ABORT // [ ENTER ] CONFIRM // [ ARROWS / TAB ] NAVIGATE"
                    font.family: "monospace"
                    font.pixelSize: 10
                    color: controls.hudGreen
                }
            }
        }
    }
}
