/*
 *  National Investigation Agency (NIA) - Tactical Action Button
 */

import QtQuick
import QtQuick.Controls

Item {
    id: btn
    implicitWidth: 160
    implicitHeight: 90

    property string text: ""
    property string subText: ""
    property string iconSymbol: ""
    property color accentColor: "#4ef289"
    property color activeBgColor: "#223120"
    property color idleBgColor: "#111812"
    property color borderColor: "#354832"
    property bool isDestructive: false
    property bool isWarning: false
    property int shortcutKey: 0

    signal clicked()

    activeFocusOnTab: true

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: 3
        color: btn.activeFocus || mouseArea.containsMouse
               ? (btn.isDestructive ? "#381717" : (btn.isWarning ? "#362a12" : btn.activeBgColor))
               : btn.idleBgColor
        border.color: btn.activeFocus || mouseArea.containsMouse
                      ? (btn.isDestructive ? "#ff3344" : (btn.isWarning ? "#e5a93c" : btn.accentColor))
                      : (btn.isDestructive ? "#602525" : (btn.isWarning ? "#5a441e" : btn.borderColor))
        border.width: btn.activeFocus ? 2 : 1

        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.color { ColorAnimation { duration: 120 } }

        // Tactical corner brackets on hover/focus
        Rectangle {
            width: 5; height: 1
            color: bg.border.color
            anchors.left: parent.left; anchors.top: parent.top
            anchors.margins: 2
            visible: btn.activeFocus || mouseArea.containsMouse
        }
        Rectangle {
            width: 1; height: 5
            color: bg.border.color
            anchors.left: parent.left; anchors.top: parent.top
            anchors.margins: 2
            visible: btn.activeFocus || mouseArea.containsMouse
        }
        Rectangle {
            width: 5; height: 1
            color: bg.border.color
            anchors.right: parent.right; anchors.top: parent.top
            anchors.margins: 2
            visible: btn.activeFocus || mouseArea.containsMouse
        }
        Rectangle {
            width: 1; height: 5
            color: bg.border.color
            anchors.right: parent.right; anchors.top: parent.top
            anchors.margins: 2
            visible: btn.activeFocus || mouseArea.containsMouse
        }
        Rectangle {
            width: 5; height: 1
            color: bg.border.color
            anchors.left: parent.left; anchors.bottom: parent.bottom
            anchors.margins: 2
            visible: btn.activeFocus || mouseArea.containsMouse
        }
        Rectangle {
            width: 1; height: 5
            color: bg.border.color
            anchors.left: parent.left; anchors.bottom: parent.bottom
            anchors.margins: 2
            visible: btn.activeFocus || mouseArea.containsMouse
        }
        Rectangle {
            width: 5; height: 1
            color: bg.border.color
            anchors.right: parent.right; anchors.bottom: parent.bottom
            anchors.margins: 2
            visible: btn.activeFocus || mouseArea.containsMouse
        }
        Rectangle {
            width: 1; height: 5
            color: bg.border.color
            anchors.right: parent.right; anchors.bottom: parent.bottom
            anchors.margins: 2
            visible: btn.activeFocus || mouseArea.containsMouse
        }

        Column {
            anchors.centerIn: parent
            spacing: 4

            Text {
                text: btn.iconSymbol
                font.family: "monospace"
                font.pixelSize: 22
                font.bold: true
                color: btn.activeFocus || mouseArea.containsMouse
                       ? (btn.isDestructive ? "#ff5566" : (btn.isWarning ? "#ffbb44" : btn.accentColor))
                       : (btn.isDestructive ? "#d9383a" : (btn.isWarning ? "#e5a93c" : "#89a883"))
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: btn.text
                font.family: "monospace"
                font.pixelSize: 12
                font.bold: true
                color: btn.activeFocus || mouseArea.containsMouse ? "#ffffff" : "#d8e0d5"
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Text {
                text: btn.subText
                font.family: "monospace"
                font.pixelSize: 9
                color: btn.activeFocus || mouseArea.containsMouse
                       ? (btn.isDestructive ? "#ff9999" : (btn.isWarning ? "#ffd988" : "#88e099"))
                       : "#687a65"
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.clicked()
    }

    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            btn.clicked();
            event.accepted = true;
        } else if (btn.shortcutKey !== 0 && event.key === btn.shortcutKey) {
            btn.clicked();
            event.accepted = true;
        }
    }
}
