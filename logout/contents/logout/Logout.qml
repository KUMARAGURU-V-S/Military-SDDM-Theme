/*
 *  NATIONAL INVESTIGATION AGENCY (NIA) - TACTICAL DEFENSE LOGOUT GREETER
 *  ────────────────────────────────────────────────────────────────────
 *  KDE Plasma 6 ksmserver-logout-greeter adaptation
 */

import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Window

import "timer.js" as AutoTriggerTimer
import "controlsowner.js" as ControlsOwner

Item {
    id: root
    implicitWidth: 1920
    implicitHeight: 1080

    // ── Required C++ ksmserver signals ──
    signal logoutRequested()
    signal haltRequested()
    signal haltUpdateRequested()
    signal suspendRequested(int spdMethod)
    signal rebootRequested()
    signal rebootRequested2(int opt)
    signal rebootUpdateRequested()
    signal cancelRequested()
    signal lockScreenRequested()
    signal cancelSoftwareUpdateRequested()

    function sleepRequested() {
        root.suspendRequested(2);
    }

    function hibernateRequested() {
        root.suspendRequested(4);
    }

    property real timeout: 30
    property real remainingTime: root.timeout
    readonly property bool countingDown: countDownTimer.running

    property var currentAction: {
        if (typeof sdtype === "undefined" || typeof ShutdownType === "undefined") {
            return () => logoutRequested();
        }
        switch (sdtype) {
        case ShutdownType.ShutdownTypeReboot:
            return () => (typeof softwareUpdatePending !== "undefined" && softwareUpdatePending)
                         ? rebootUpdateRequested()
                         : rebootRequested();
        case ShutdownType.ShutdownTypeHalt:
            return () => (typeof softwareUpdatePending !== "undefined" && softwareUpdatePending)
                         ? haltUpdateRequested()
                         : haltRequested();
        default:
            return () => logoutRequested();
        }
    }

    readonly property bool showAllOptions: (typeof sdtype !== "undefined" && typeof ShutdownType !== "undefined")
                                            ? (sdtype === ShutdownType.ShutdownTypeDefault)
                                            : true

    // ── Dynamic Controls Instantiation (Multi-Screen Safe) ──
    Component {
        id: controlsComponent
        LogoutControls {}
    }

    function ensureControlsExist() {
        if (!ControlsOwner.controls) {
            ControlsOwner.controls = controlsComponent.createObject(root);
        }
    }

    Component.onCompleted: ensureControlsExist()

    HoverHandler {
        onHoveredChanged: {
            if (hovered) {
                if (root.Window.window) {
                    root.Window.window.requestActivate();
                }
                if (ControlsOwner.controls && ControlsOwner.controls.parent !== root) {
                    ControlsOwner.controls.parent = root;
                }
            }
        }
    }

    QQC2.Action {
        shortcut: "Escape"
        onTriggered: {
            AutoTriggerTimer.cancelAutoTrigger();
            root.cancelRequested();
        }
    }

    onRemainingTimeChanged: {
        if (remainingTime <= 0) {
            if (currentAction) {
                (currentAction)();
            }
        }
    }

    Timer {
        id: countDownTimer
        running: !root.showAllOptions
        repeat: true
        interval: 1000
        onTriggered: root.remainingTime--
        Component.onCompleted: {
            AutoTriggerTimer.addCancelAutoTriggerCallback(function() {
                countDownTimer.running = false;
            });
        }
    }

    // ── Tactical Dark Overlay & Reticle Background ──
    Rectangle {
        id: backgroundRect
        anchors.fill: parent
        color: "#080a08"
        opacity: 0.94

        // Tactical Corner Markers
        Rectangle { width: 40; height: 2; color: "#253d22"; anchors.left: parent.left; anchors.top: parent.top; anchors.margins: 18 }
        Rectangle { width: 2; height: 40; color: "#253d22"; anchors.left: parent.left; anchors.top: parent.top; anchors.margins: 18 }
        Rectangle { width: 40; height: 2; color: "#253d22"; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 18 }
        Rectangle { width: 2; height: 40; color: "#253d22"; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 18 }
        Rectangle { width: 40; height: 2; color: "#253d22"; anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 18 }
        Rectangle { width: 2; height: 40; color: "#253d22"; anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 18 }
        Rectangle { width: 40; height: 2; color: "#253d22"; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 18 }
        Rectangle { width: 2; height: 40; color: "#253d22"; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.margins: 18 }

        // Subtle crosshairs
        Rectangle {
            width: parent.width; height: 1
            color: Qt.rgba(78/255, 242/255, 137/255, 0.05)
            anchors.verticalCenter: parent.verticalCenter
        }
        Rectangle {
            height: parent.height; width: 1
            color: Qt.rgba(78/255, 242/255, 137/255, 0.05)
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    // Clicking anywhere in the outer backdrop aborts / cancels
    MouseArea {
        anchors.fill: parent
        onClicked: {
            AutoTriggerTimer.cancelAutoTrigger();
            root.cancelRequested();
        }
    }
}
