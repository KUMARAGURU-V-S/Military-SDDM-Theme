/*
 *  NATIONAL INVESTIGATION AGENCY (NIA) - TACTICAL DEFENSE LOCKSCREEN
 *  ──────────────────────────────────────────────────────────────────
 *  KDE Plasma 6 kscreenlocker adaptation (Sleep / Wakeup / Lock Screen)
 *  State Machine:
 *    - CASE_1: Tactical command lockscreen with centered NIA SVG emblem
 *    - CASE_2: Tactical OpenStreetMap satellite & laser targeting sequence
 *    - CASE_3: Commander-in-Chief Ground Station, Submarine Strike, & Ballistic Intercept
 */

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtCore
import QtLocation
import QtPositioning
import org.kde.kscreenlocker as ScreenLocker
import org.kde.plasma.private.sessions

Item {
    id: root
    implicitWidth: 1920
    implicitHeight: 1080

    // ── Required kscreenlocker properties & signals ──
    property bool debug: false
    property string notification: ""
    property bool viewVisible: false
    signal clearPassword()
    signal notificationRepeated()

    onClearPassword: {
        passField.text = ""
        passField.forceActiveFocus()
    }

    onViewVisibleChanged: {
        if (viewVisible) {
            passField.forceActiveFocus()
            if (typeof authenticator !== "undefined" && authenticator) {
                authenticator.startAuthenticating()
            }
        }
    }

    // ═══════════════════════════════════════════
    //  MILITARY TACTICAL PALETTE & CONFIG
    // ═══════════════════════════════════════════
    readonly property color bgColor:            "#080a08"
    readonly property color militaryOlive:      "#283523"
    readonly property color militaryOliveHover: "#384a32"
    readonly property color militaryBorder:     "#4e6547"
    readonly property color hudGreen:           "#4ef289"
    readonly property color textColor:          "#d8e0d5"
    readonly property color mutedTextColor:     "#687a65"
    readonly property color inputBgColor:       "#0b0f0c"
    readonly property color inputBorderColor:   "#202a22"
    readonly property color errorColor:         "#d9383a"
    readonly property color alertRedColor:      "#ff0033"
    readonly property color pmoGoldColor:       "#e5a93c"
    readonly property int   fontSize:           13
    readonly property string fontFamily:        "monospace"
    readonly property int   logoSize:           250
    readonly property string loginButtonText:       "[ AUTHENTICATE ]"
    readonly property string loginButtonLoadingText:"AUTHENTICATING..."

    // ── Universal Tactical Defaults (Clean / Public Repository Safe) ──
    property string countryName: "Global Strategic Defense Command"
    property string agencyHeader: "GLOBAL // SEC-OPS"
    property string agencyName: "STRATEGIC OPERATIONS COMMAND"
    property string commandStationTitle: "[ COMMANDER-IN-CHIEF // GROUND STATION ]"
    property string authorityTitle: "HIGH COMMAND AUTH VERIFIED"
    property string authorityCode: "Dual-Key Command Code #984-ALPHA Matched & Authorized"
    property string defconLevel: "DEFCON 1"

    property real targetLat: 20.000000
    property real targetLon: 0.000000
    property string targetName: "OBJECTIVE SECTOR ALPHA"
    property string targetDms: "20°00'00.0\" N, 00°00'00.0\" E"
    property string targetPlusCode: "6FG82222+22"

    property string satelliteName: "ORBITAL-SURV-1"
    property string satelliteDesc: "Orbital Reconnaissance Sat Active (Alt: 35,786 km)"
    property string satelliteOrbit: "35,786 KM"
    property real satDeployLat: 25.0000
    property real satDeployLon: 10.0000

    property string strikeAssetName: "Strategic Strike Submarine (Sector Patrol)"
    property string strikeAssetDetail: "Armed & Ready"
    property string strikeAssetShort: "SSBN-TACTICAL // CODE: VANGUARD"
    property real subLat: 10.0000
    property real subLon: 5.0000
    property string missileName: "SLBM-TACTICAL"

    property string assetAirName: "AIR FORCE: TACTICAL INTERCEPTOR SQDN [ARMED]"
    property string assetNavyName: "NAVY: 1ST CARRIER STRIKE GROUP [PATROL]"

    function loadCustomEnv() {
        var comp = Qt.createComponent("CustomEnv.qml")
        if (comp.status === Component.Ready) {
            var obj = comp.createObject(root)
            if (obj) {
                if (obj.countryName) root.countryName = obj.countryName
                if (obj.agencyHeader) root.agencyHeader = obj.agencyHeader
                if (obj.agencyName) root.agencyName = obj.agencyName
                if (obj.commandStationTitle) root.commandStationTitle = obj.commandStationTitle
                if (obj.authorityTitle) root.authorityTitle = obj.authorityTitle
                if (obj.authorityCode) root.authorityCode = obj.authorityCode
                if (obj.defconLevel) root.defconLevel = obj.defconLevel

                if (obj.targetLat !== undefined && obj.targetLat !== 0) root.targetLat = obj.targetLat
                if (obj.targetLon !== undefined && obj.targetLon !== 0) root.targetLon = obj.targetLon
                if (obj.targetName) root.targetName = obj.targetName
                if (obj.targetDms) root.targetDms = obj.targetDms
                if (obj.targetPlusCode) root.targetPlusCode = obj.targetPlusCode

                if (obj.satelliteName) root.satelliteName = obj.satelliteName
                if (obj.satelliteDesc) root.satelliteDesc = obj.satelliteDesc
                if (obj.satelliteOrbit) root.satelliteOrbit = obj.satelliteOrbit
                if (obj.satDeployLat !== undefined) root.satDeployLat = obj.satDeployLat
                if (obj.satDeployLon !== undefined) root.satDeployLon = obj.satDeployLon

                if (obj.strikeAssetName) root.strikeAssetName = obj.strikeAssetName
                if (obj.strikeAssetDetail) root.strikeAssetDetail = obj.strikeAssetDetail
                if (obj.strikeAssetShort) root.strikeAssetShort = obj.strikeAssetShort
                if (obj.subLat !== undefined) root.subLat = obj.subLat
                if (obj.subLon !== undefined) root.subLon = obj.subLon
                if (obj.missileName) root.missileName = obj.missileName

                if (obj.assetAirName) root.assetAirName = obj.assetAirName
                if (obj.assetNavyName) root.assetNavyName = obj.assetNavyName
                console.log("[TACTICAL LOCKSCREEN] Custom deployment environment loaded from CustomEnv.qml.")
            }
        } else {
            console.log("[TACTICAL LOCKSCREEN] Running with universal tactical defaults (CustomEnv.qml not loaded).")
        }
    }

    // ── Global State flags ──
    property bool funMode: false
    property string errorMessage: ""
    property color currentErrorColor: root.errorColor
    property bool isBlinking: false
    property string pendingPassword: ""
    readonly property string activeUser: (typeof kscreenlocker_userName !== "undefined" && kscreenlocker_userName) ? kscreenlocker_userName : "OPERATOR"

    // State machine: "CASE_1", "CASE_2", "CASE_3"
    state: "CASE_1"
    signal triggerCase2()
    signal triggerCase3()

    onTriggerCase2: {
        root.state = "CASE_2"
        case2Manager.startSequence()
    }

    onTriggerCase3: {
        root.state = "CASE_3"
        case3Manager.startSequence()
    }

    // ── KDE Session & Authenticator Infrastructure ──
    SessionManagement {
        id: sessionManagement
    }

    // Initialize active authenticator type on startup
    Repeater {
        model: (typeof authenticator !== "undefined") ? ScreenLocker.AuthenticatorModel : null
        delegate: Item {
            required property int type
            required property bool functional
            visible: false
            Component.onCompleted: {
                if (typeof authenticator !== "undefined" && authenticator && authenticator.authenticator === type && functional) {
                    authenticator.startAuthenticating()
                }
            }
        }
    }

    // Keep PAM authenticator alive while screen is locked
    Timer {
        interval: 1000
        running: (typeof authenticator !== "undefined" && authenticator) ? !authenticator.unlocked : false
        repeat: true
        onTriggered: {
            if (typeof authenticator !== "undefined" && authenticator) {
                authenticator.startAuthenticating()
            }
        }
    }

    Connections {
        target: sessionManagement
        function onAboutToSuspend() {
            root.clearPassword()
        }
    }

    Connections {
        target: (typeof authenticator !== "undefined") ? authenticator : null
        function onFailed(kind) {
            if (kind !== 0) return
            handleLoginFailure("UNLOCK FAILED: INVALID CREDENTIALS")
            passField.text = ""
            passField.forceActiveFocus()
            authenticator.startAuthenticating()
        }
        function onSucceeded() {
            authenticator.stopAuthenticating()
            Qt.quit()
        }
        function onPamTimeoutChanged() {
            if (!authenticator.pamTimeout && root.pendingPassword.length > 0) {
                var pw = root.pendingPassword
                root.pendingPassword = ""
                authenticator.respond(pw)
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // ═══════════════════════════════════════════
    //  CASE 1: TACTICAL MILITARY LOCKSCREEN
    // ═══════════════════════════════════════════
    Item {
        id: case1Container
        anchors.fill: parent
        visible: root.state === "CASE_1"
        opacity: root.state === "CASE_1" ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 300 } }

        // Tactical Corner Crosshair Reticles
        Text { anchors.left: parent.left; anchors.top: parent.top; anchors.margins: 18; text: "┌──[ " + root.agencyHeader + " ]"; color: root.mutedTextColor; font.family: root.fontFamily; font.pixelSize: 11; font.letterSpacing: 1 }
        Text { anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 18; text: "[ SESSION LOCKED // ACTIVE ]──┐"; color: root.mutedTextColor; font.family: root.fontFamily; font.pixelSize: 11; font.letterSpacing: 1 }
        Text { anchors.left: parent.left; anchors.bottom: parent.bottom; anchors.margins: 18; text: "└──[ CLASSIFICATION: TOP SECRET ]"; color: root.mutedTextColor; font.family: root.fontFamily; font.pixelSize: 11; font.letterSpacing: 1 }

        // Live Digital Clock (Top-Center)
        Text {
            id: lockClock
            anchors.top: parent.top
            anchors.topMargin: 22
            anchors.horizontalCenter: parent.horizontalCenter
            color: root.mutedTextColor
            font.family: root.fontFamily
            font.pixelSize: 13
            font.letterSpacing: 2
            Timer {
                interval: 1000
                running: true
                repeat: true
                triggeredOnStart: true
                onTriggered: lockClock.text = Qt.formatDateTime(new Date(), "yyyy-MM-dd  hh:mm:ss")
            }
        }

        // Center Panel: Centerpiece NIA SVG Logo + Inputs directly below
        Column {
            id: centerColumn
            anchors.centerIn: parent
            spacing: 20
            width: 420

            // ── Centerpiece: NIA Logo (rendered as SVG) ──
            Item {
                width: root.logoSize
                height: root.logoSize
                anchors.horizontalCenter: parent.horizontalCenter

                Image {
                    id: niaLogo
                    anchors.fill: parent
                    source: Qt.resolvedUrl("assets/NIA-logo.svg")
                    sourceSize.width: root.logoSize * 2
                    sourceSize.height: root.logoSize * 2
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    mipmap: true
                }
            }

            // Tactical Military Classification Header
            Column {
                width: parent.width
                spacing: 4

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.agencyName
                    color: root.textColor
                    font.family: root.fontFamily
                    font.pixelSize: 13
                    font.letterSpacing: 2
                    font.weight: Font.Bold
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "TERMINAL LOCKED // RE-AUTHENTICATION REQUIRED"
                    color: root.mutedTextColor
                    font.family: root.fontFamily
                    font.pixelSize: 10
                    font.letterSpacing: 1.5
                }
            }

            // ── Prompts directly below the logo ──
            Column {
                width: parent.width
                spacing: 12

                // Active Operator Display (Locked Session User)
                Rectangle {
                    id: userFieldBg
                    width: parent.width
                    height: 44
                    radius: 2
                    color: root.inputBgColor
                    border.color: root.inputBorderColor
                    border.width: 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 8

                        Text {
                            text: "OPERATOR //:"
                            font.family: root.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            color: root.mutedTextColor
                        }

                        Text {
                            Layout.fillWidth: true
                            text: root.activeUser.toUpperCase()
                            color: root.hudGreen
                            font.family: root.fontFamily
                            font.pixelSize: root.fontSize
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                        }

                        Text {
                            text: "[LOCKED]"
                            color: root.mutedTextColor
                            font.family: root.fontFamily
                            font.pixelSize: 10
                        }
                    }
                }

                // Password Input Field
                Rectangle {
                    id: passFieldBg
                    width: parent.width
                    height: 44
                    radius: 2
                    color: root.inputBgColor
                    border.color: passField.activeFocus ? root.hudGreen : root.inputBorderColor
                    border.width: 1

                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 8
                        spacing: 8

                        Text {
                            text: "PASSCODE //:"
                            font.family: root.fontFamily
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            color: passField.activeFocus ? root.hudGreen : root.mutedTextColor
                        }

                        TextInput {
                            id: passField
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            verticalAlignment: TextInput.AlignVCenter
                            color: root.textColor
                            font.family: root.fontFamily
                            font.pixelSize: root.fontSize
                            echoMode: showPassBtn.showPassword ? TextInput.Normal : TextInput.Password
                            clip: true
                            selectByMouse: true
                            focus: true

                            KeyNavigation.tab: loginBtn
                            Keys.onReturnPressed: root.tryLogin()
                            Keys.onEnterPressed: root.tryLogin()

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "ENTER SECURITY KEY"
                                color: Qt.rgba(root.mutedTextColor.r, root.mutedTextColor.g, root.mutedTextColor.b, 0.4)
                                font: parent.font
                                visible: !parent.text && !parent.activeFocus
                            }
                        }

                        // Low-visibility show/hide toggle
                        Rectangle {
                            id: showPassBtn
                            property bool showPassword: false
                            Layout.preferredWidth: 26
                            Layout.preferredHeight: 26
                            radius: 2
                            color: showPassMouse.containsMouse ? Qt.rgba(255, 255, 255, 0.08) : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: parent.showPassword ? "👁" : "•"
                                font.family: root.fontFamily
                                font.pixelSize: 13
                                color: root.mutedTextColor
                            }

                            MouseArea {
                                id: showPassMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: showPassBtn.showPassword = !showPassBtn.showPassword
                            }
                        }
                    }
                }

                // ── Error text positioned directly below the password box ──
                Item {
                    id: errorContainer
                    width: parent.width
                    height: errorText.text !== "" ? errorText.implicitHeight + 6 : 0
                    visible: errorText.text !== ""

                    Text {
                        id: errorText
                        width: parent.width
                        anchors.centerIn: parent
                        text: root.errorMessage
                        color: root.currentErrorColor
                        font.family: root.fontFamily
                        font.pixelSize: 12
                        font.weight: Font.Bold
                        font.letterSpacing: 1.2
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.WordWrap

                        style: root.funMode ? Text.Outline : Text.Normal
                        styleColor: root.funMode ? Qt.rgba(1.0, 0.0, 0.1, 0.7) : "transparent"
                    }
                }

                // ── Military Tactical Button ──
                Rectangle {
                    id: loginBtn
                    width: parent.width
                    height: 44
                    radius: 2
                    color: loginBtnMouse.containsMouse ? root.militaryOliveHover : root.militaryOlive
                    border.color: loginBtnMouse.containsMouse ? Qt.lighter(root.militaryBorder, 1.3) : root.militaryBorder
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    property bool isLoading: false

                    RowLayout {
                        anchors.centerIn: parent
                        spacing: 8

                        Text {
                            text: loginBtn.isLoading ? root.loginButtonLoadingText : root.loginButtonText
                            color: loginBtnMouse.containsMouse ? "#ffffff" : root.textColor
                            font.family: root.fontFamily
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            font.letterSpacing: 1.8
                        }
                    }

                    MouseArea {
                        id: loginBtnMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.tryLogin()
                    }
                }
            }
        }

        // ── Tactical Lockscreen Power Controls (Bottom-Left above classification) ──
        Row {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.leftMargin: 18
            anchors.bottomMargin: 44
            spacing: 10

            // Suspend / Sleep
            Rectangle {
                width: suspendLayout.implicitWidth + 14
                height: 28
                radius: 2
                visible: sessionManagement.canSuspend
                color: suspendMouse.containsMouse ? Qt.rgba(78, 242, 137, 0.15) : "#0d130e"
                border.color: suspendMouse.containsMouse ? root.hudGreen : root.inputBorderColor
                border.width: 1

                RowLayout {
                    id: suspendLayout
                    anchors.centerIn: parent
                    spacing: 4
                    Text { text: "⏾"; color: suspendMouse.containsMouse ? root.hudGreen : root.mutedTextColor; font.pixelSize: 11 }
                    Text { text: "SLEEP"; color: suspendMouse.containsMouse ? root.hudGreen : root.mutedTextColor; font.family: root.fontFamily; font.pixelSize: 10; font.weight: Font.Bold }
                }
                MouseArea {
                    id: suspendMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sessionManagement.suspend()
                }
            }

            // Switch User
            Rectangle {
                width: switchLayout.implicitWidth + 14
                height: 28
                radius: 2
                visible: sessionManagement.canSwitchUser
                color: switchMouse.containsMouse ? Qt.rgba(78, 242, 137, 0.15) : "#0d130e"
                border.color: switchMouse.containsMouse ? root.hudGreen : root.inputBorderColor
                border.width: 1

                RowLayout {
                    id: switchLayout
                    anchors.centerIn: parent
                    spacing: 4
                    Text { text: "⇄"; color: switchMouse.containsMouse ? root.hudGreen : root.mutedTextColor; font.pixelSize: 11 }
                    Text { text: "SWITCH USER"; color: switchMouse.containsMouse ? root.hudGreen : root.mutedTextColor; font.family: root.fontFamily; font.pixelSize: 10; font.weight: Font.Bold }
                }
                MouseArea {
                    id: switchMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: sessionManagement.switchUser()
                }
            }
        }

        // ═══════════════════════════════════════════
        //  UI TOGGLE: "Turn on Fun Mode" (Bottom-Right)
        // ═══════════════════════════════════════════
        Rectangle {
            id: funModeToggle
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 18
            width: funToggleLayout.implicitWidth + 20
            height: 32
            radius: 2

            color: funToggleMouse.containsMouse
                ? (root.funMode ? Qt.rgba(255, 59, 48, 0.15) : Qt.rgba(255, 255, 255, 0.08))
                : (root.funMode ? Qt.rgba(255, 59, 48, 0.08) : "#0d130e")
            border.color: root.funMode ? "#ff3b30" : root.inputBorderColor
            border.width: 1

            Behavior on color { ColorAnimation { duration: 150 } }
            Behavior on border.color { ColorAnimation { duration: 150 } }

            RowLayout {
                id: funToggleLayout
                anchors.centerIn: parent
                spacing: 8

                Rectangle {
                    width: 6
                    height: 6
                    radius: 1
                    color: root.funMode ? "#ff3b30" : root.mutedTextColor
                    Behavior on color { ColorAnimation { duration: 180 } }
                }

                Text {
                    text: root.funMode ? "[ FUN MODE: ARMED ]" : "Turn on Fun Mode"
                    color: root.funMode ? "#ff4d4d" : root.mutedTextColor
                    font.family: root.fontFamily
                    font.pixelSize: 11
                    font.weight: root.funMode ? Font.Bold : Font.Normal
                    font.letterSpacing: 0.8
                }
            }

            MouseArea {
                id: funToggleMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.funMode = !root.funMode
                }
                onDoubleClicked: {
                    root.triggerCase2()
                }
            }

            ToolTip {
                visible: funToggleMouse.containsMouse
                text: root.funMode ? "Fun Mode is ARMED: Failure triggers tactical sequence (Double-click to launch)" : "Click to arm Fun Mode sequence"
                delay: 300
            }
        }
    }

    // ═══════════════════════════════════════════
    //  CASE 2 & CASE 3 SHARED TACTICAL MAP CONTAINER
    // ═══════════════════════════════════════════
    Item {
        id: tacticalMapContainer
        anchors.fill: parent
        visible: root.state === "CASE_2" || root.state === "CASE_3"
        opacity: (root.state === "CASE_2" || root.state === "CASE_3") ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 400 } }

        ListModel {
            id: case2FeedModel
        }

        ListModel {
            id: case3EventModel
        }

        Plugin {
            id: mapPlugin
            name: "osm"
            PluginParameter {
                name: "osm.mapping.cache.directory"
                value: StandardPaths.writableLocation(StandardPaths.GenericCacheLocation).toString().replace(/^file:\/\//, "") + "/military-lockscreen-tiles"
            }
            PluginParameter {
                name: "osm.mapping.cache.disk.size"
                value: "500000000"
            }
            PluginParameter {
                name: "osm.mapping.offline.directory"
                value: Qt.resolvedUrl("tiles/").toString().replace(/^file:\/\//, "")
            }
        }

        // ── Tactical OpenStreetMap ──
        Map {
            id: worldMap
            anchors.fill: parent
            plugin: mapPlugin
            center: QtPositioning.coordinate(20.0, 0.0)
            zoomLevel: 2.2
            copyrightsVisible: false

            property real satLat: 58.0
            property real satLon: 35.0
            property real targetLat: root.targetLat
            property real targetLon: root.targetLon
            property real subLat: root.subLat
            property real subLon: root.subLon
            property real carrierLat: 16.0000
            property real carrierLon: 70.5000
            property real tejasLat: 26.2000
            property real tejasLon: 72.8000
            property real missileLat: root.subLat
            property real missileLon: root.subLon
            property real missileProgress: 0.0
            onMissileProgressChanged: {
                var t = missileProgress
                var lat0 = subLat, lon0 = subLon
                var lat1 = targetLat, lon1 = targetLon
                missileLat = (1 - t) * lat0 + t * lat1 + 2.8 * Math.sin(Math.PI * t)
                missileLon = (1 - t) * lon0 + t * lon1
            }
            property real cursorLat: root.targetLat
            property real cursorLon: root.targetLon

            property bool laserActive: false
            property bool targetLocked: false
            property bool assetsVisible: false
            property bool missileInFlight: false
            property bool targetDestroyed: false

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                property real lastX: 0
                property real lastY: 0
                property bool isDragging: false

                onPressed: function(mouse) {
                    lastX = mouse.x
                    lastY = mouse.y
                    isDragging = true
                }
                onPositionChanged: function(mouse) {
                    var coord = worldMap.toCoordinate(Qt.point(mouse.x, mouse.y))
                    if (coord && !isNaN(coord.latitude)) {
                        worldMap.cursorLat = coord.latitude
                        worldMap.cursorLon = coord.longitude
                    }
                    if (isDragging) {
                        var dx = mouse.x - lastX
                        var dy = mouse.y - lastY
                        worldMap.pan(-dx, -dy)
                        lastX = mouse.x
                        lastY = mouse.y
                    }
                }
                onReleased: function(mouse) {
                    isDragging = false
                }
                onWheel: function(wheel) {
                    var delta = wheel.angleDelta.y > 0 ? 0.6 : -0.6
                    worldMap.zoomLevel = Math.max(1.5, Math.min(12, worldMap.zoomLevel + delta))
                    wheel.accepted = true
                }
            }

            // ── Case 2: Laser Targeting Polyline ──
            MapPolyline {
                id: laserGlow
                visible: worldMap.laserActive && !worldMap.targetDestroyed
                line.width: 12
                line.color: Qt.rgba(1.0, 0.0, 0.15, laserGlowPulse.pulseAlpha)
                path: [
                    QtPositioning.coordinate(worldMap.satLat, worldMap.satLon),
                    QtPositioning.coordinate(worldMap.targetLat, worldMap.targetLon)
                ]
            }

            MapPolyline {
                id: laserBeam
                visible: worldMap.laserActive && !worldMap.targetDestroyed
                line.width: 4
                line.color: "#ff0033"
                path: [
                    QtPositioning.coordinate(worldMap.satLat, worldMap.satLon),
                    QtPositioning.coordinate(worldMap.targetLat, worldMap.targetLon)
                ]
            }

            MapPolyline {
                id: laserCore
                visible: worldMap.laserActive && !worldMap.targetDestroyed
                line.width: 1.5
                line.color: "#ffffff"
                path: [
                    QtPositioning.coordinate(worldMap.satLat, worldMap.satLon),
                    QtPositioning.coordinate(worldMap.targetLat, worldMap.targetLon)
                ]
            }

            Item {
                id: laserGlowPulse
                property real pulseAlpha: 0.4
                SequentialAnimation on pulseAlpha {
                    running: worldMap.laserActive && !worldMap.targetDestroyed
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.75; duration: 180; easing.type: Easing.InOutQuad }
                    NumberAnimation { to: 0.35; duration: 180; easing.type: Easing.InOutQuad }
                }
            }

            // ── Case 3: Ballistic Missile Trajectory Arc ──
            MapPolyline {
                id: missileTrajectoryGlow
                visible: worldMap.missileInFlight || worldMap.targetDestroyed
                line.width: 7
                line.color: Qt.rgba(1.0, 0.4, 0.0, 0.35)
                path: case3Manager.ballisticPath
            }

            MapPolyline {
                id: missileTrajectoryPath
                visible: worldMap.missileInFlight || worldMap.targetDestroyed
                line.width: 2.5
                line.color: "#ffaa00"
                path: case3Manager.ballisticPath
            }

            // ── Target Reticle / Destruction Graphic ──
            MapQuickItem {
                id: groundTargetItem
                coordinate: QtPositioning.coordinate(worldMap.targetLat, worldMap.targetLon)
                anchorPoint.x: 45
                anchorPoint.y: 45
                visible: worldMap.targetLocked

                sourceItem: Item {
                    width: 90
                    height: 90

                    Rectangle {
                        anchors.centerIn: parent
                        width: 70
                        height: 70
                        radius: 35
                        color: "transparent"
                        border.color: worldMap.targetDestroyed ? "#ff3300" : "#ff0033"
                        border.width: 2
                        visible: !worldMap.targetDestroyed

                        SequentialAnimation on scale {
                            running: worldMap.targetLocked && !worldMap.targetDestroyed
                            loops: Animation.Infinite
                            NumberAnimation { from: 0.5; to: 1.35; duration: 1200; easing.type: Easing.OutQuad }
                        }
                        SequentialAnimation on opacity {
                            running: worldMap.targetLocked && !worldMap.targetDestroyed
                            loops: Animation.Infinite
                            NumberAnimation { from: 1.0; to: 0.0; duration: 1200; easing.type: Easing.OutQuad }
                        }
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 48
                        height: 48
                        radius: 24
                        color: worldMap.targetDestroyed ? Qt.rgba(1.0, 0.2, 0.0, 0.3) : Qt.rgba(1.0, 0.0, 0.2, 0.15)
                        border.color: worldMap.targetDestroyed ? "#ff3300" : "#ff0033"
                        border.width: 2
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 12
                        height: 12
                        radius: 6
                        color: worldMap.targetDestroyed ? "#ff8800" : "#ff0033"
                    }

                    Rectangle { width: 80; height: 1; color: worldMap.targetDestroyed ? "#ff3300" : "#ff0033"; anchors.centerIn: parent }
                    Rectangle { width: 1; height: 80; color: worldMap.targetDestroyed ? "#ff3300" : "#ff0033"; anchors.centerIn: parent }

                    Rectangle {
                        id: explosionShockwave
                        anchors.centerIn: parent
                        width: 80
                        height: 80
                        radius: 40
                        color: "transparent"
                        border.color: "#ffaa00"
                        border.width: 4
                        visible: worldMap.targetDestroyed

                        SequentialAnimation on scale {
                            running: worldMap.targetDestroyed
                            loops: Animation.Infinite
                            NumberAnimation { from: 0.2; to: 2.2; duration: 900; easing.type: Easing.OutQuad }
                        }
                        SequentialAnimation on opacity {
                            running: worldMap.targetDestroyed
                            loops: Animation.Infinite
                            NumberAnimation { from: 1.0; to: 0.0; duration: 900; easing.type: Easing.OutQuad }
                        }
                    }

                    Text {
                        anchors.top: parent.bottom
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.topMargin: 4
                        text: worldMap.targetDestroyed ? "💥 TARGET DESTROYED // 100% NEUTRALIZED" : ("TGT // " + root.targetDms)
                        color: worldMap.targetDestroyed ? "#00ff88" : "#ff3b30"
                        font.family: root.fontFamily
                        font.pixelSize: 10
                        font.weight: Font.Bold
                        style: Text.Outline
                        styleColor: "#000000"
                    }
                }
            }

            // ── Case 2 Satellite ──
            MapQuickItem {
                id: satItem
                coordinate: QtPositioning.coordinate(worldMap.satLat, worldMap.satLon)
                anchorPoint.x: 35
                anchorPoint.y: 35
                visible: root.state === "CASE_2" || root.state === "CASE_3"

                sourceItem: Item {
                    width: 70
                    height: 70

                    Rectangle {
                        width: 8; height: 8; radius: 4; color: "#00ff88"
                        anchors.horizontalCenter: parent.horizontalCenter; anchors.top: parent.top
                        SequentialAnimation on opacity {
                            loops: Animation.Infinite
                            NumberAnimation { to: 0.1; duration: 400 }
                            NumberAnimation { to: 1.0; duration: 400 }
                        }
                    }
                    Rectangle { width: 22; height: 12; radius: 1; color: "#1c2b36"; border.color: "#4ef289"; border.width: 1; anchors.verticalCenter: parent.verticalCenter; anchors.right: satBody.left; anchors.rightMargin: 3 }
                    Rectangle {
                        id: satBody
                        width: 18; height: 24; radius: 2; color: "#283523"; border.color: "#88ff3333"; border.width: 1; anchors.centerIn: parent
                        Rectangle { anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; width: 6; height: 6; radius: 3; color: worldMap.laserActive ? "#ff0033" : "#666666"; border.color: "#ffffff"; border.width: 1 }
                    }
                    Rectangle { width: 22; height: 12; radius: 1; color: "#1c2b36"; border.color: "#4ef289"; border.width: 1; anchors.verticalCenter: parent.verticalCenter; anchors.left: satBody.right; anchors.leftMargin: 3 }
                    Text {
                        anchors.bottom: parent.top; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottomMargin: 2
                        text: root.satelliteName + " // MIL-ORBIT"; color: "#4ef289"; font.family: root.fontFamily; font.pixelSize: 9; font.weight: Font.Bold; style: Text.Outline; styleColor: "#000000"
                    }
                }
            }

            // ── Case 3 Assets: 1. Submarine ──
            MapQuickItem {
                id: subItem
                coordinate: QtPositioning.coordinate(worldMap.subLat, worldMap.subLon)
                anchorPoint.x: 35
                anchorPoint.y: 35
                visible: worldMap.assetsVisible

                sourceItem: Item {
                    width: 70
                    height: 70

                    Rectangle {
                        anchors.centerIn: parent
                        width: 50; height: 50; radius: 25
                        color: "transparent"; border.color: "#00ff88"; border.width: 1.5
                        SequentialAnimation on scale {
                            loops: Animation.Infinite
                            NumberAnimation { from: 0.5; to: 1.8; duration: 1500; easing.type: Easing.OutQuad }
                        }
                        SequentialAnimation on opacity {
                            loops: Animation.Infinite
                            NumberAnimation { from: 1.0; to: 0.0; duration: 1500; easing.type: Easing.OutQuad }
                        }
                    }

                    Rectangle {
                        id: subHull
                        anchors.centerIn: parent
                        width: 36; height: 12; radius: 6
                        color: "#18261b"; border.color: "#00ff88"; border.width: 1.5
                        Rectangle { width: 8; height: 7; radius: 1; color: "#00ff88"; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.top }
                    }

                    Text {
                        anchors.top: subHull.bottom; anchors.horizontalCenter: parent.horizontalCenter; anchors.topMargin: 4
                        text: root.strikeAssetShort + "\n[ PRIMARY STRIKE ASSET ]"
                        color: "#00ff88"; font.family: root.fontFamily; font.pixelSize: 9; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; style: Text.Outline; styleColor: "#000000"
                    }
                }
            }

            // ── Case 3 Assets: 2. Warship / Carrier Strike Group ──
            MapQuickItem {
                id: carrierItem
                coordinate: QtPositioning.coordinate(worldMap.carrierLat, worldMap.carrierLon)
                anchorPoint.x: 35
                anchorPoint.y: 35
                visible: worldMap.assetsVisible

                sourceItem: Item {
                    width: 70
                    height: 70

                    Rectangle {
                        id: carrierHull
                        anchors.centerIn: parent
                        width: 34; height: 14; radius: 2
                        color: "#1c2226"; border.color: "#4e9af2"; border.width: 1
                        Rectangle { width: 10; height: 4; color: "#4e9af2"; anchors.right: parent.right; anchors.top: parent.top }
                    }

                    Text {
                        anchors.top: carrierHull.bottom; anchors.horizontalCenter: parent.horizontalCenter; anchors.topMargin: 3
                        text: root.assetNavyName
                        color: "#4e9af2"; font.family: root.fontFamily; font.pixelSize: 8; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; style: Text.Outline; styleColor: "#000000"
                    }
                }
            }

            // ── Case 3 Assets: 3. Tactical Interceptor Squadron ──
            MapQuickItem {
                id: tejasItem
                coordinate: QtPositioning.coordinate(worldMap.tejasLat, worldMap.tejasLon)
                anchorPoint.x: 35
                anchorPoint.y: 35
                visible: worldMap.assetsVisible

                sourceItem: Item {
                    width: 70
                    height: 70

                    Rectangle {
                        id: tejasBody
                        anchors.centerIn: parent
                        width: 18; height: 18; radius: 9
                        color: "#283523"; border.color: "#e5a93c"; border.width: 1
                        Text { anchors.centerIn: parent; text: "✈"; color: "#e5a93c"; font.pixelSize: 12 }
                    }

                    Text {
                        anchors.top: tejasBody.bottom; anchors.horizontalCenter: parent.horizontalCenter; anchors.topMargin: 3
                        text: root.assetAirName
                        color: "#e5a93c"; font.family: root.fontFamily; font.pixelSize: 8; font.weight: Font.Bold; horizontalAlignment: Text.AlignHCenter; style: Text.Outline; styleColor: "#000000"
                    }
                }
            }

            // ── In-Flight Ballistic Missile ──
            MapQuickItem {
                id: flyingMissileItem
                coordinate: QtPositioning.coordinate(worldMap.missileLat, worldMap.missileLon)
                anchorPoint.x: 15
                anchorPoint.y: 15
                visible: worldMap.missileInFlight

                sourceItem: Item {
                    width: 30
                    height: 30

                    Rectangle {
                        anchors.centerIn: parent
                        width: 22; height: 22; radius: 11
                        color: Qt.rgba(1.0, 0.4, 0.0, 0.5)
                        SequentialAnimation on scale {
                            loops: Animation.Infinite
                            NumberAnimation { to: 1.4; duration: 80 }
                            NumberAnimation { to: 0.8; duration: 80 }
                        }
                    }

                    Rectangle {
                        anchors.centerIn: parent
                        width: 8; height: 8; radius: 4
                        color: "#ffffff"
                        border.color: "#ff3300"; border.width: 1
                    }

                    Text {
                        anchors.bottom: parent.top; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottomMargin: 2
                        text: root.missileName + " SLBM // HYPERSONIC"; color: "#ffaa00"; font.family: root.fontFamily; font.pixelSize: 9; font.weight: Font.Bold; style: Text.Outline; styleColor: "#000000"
                    }
                }
            }
        }

        // Surveillance Vignette Overlay
        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, 0.22)
            enabled: false
        }

        // ── Case 2 & Case 3 Left Tactical Targeting Box ──
        Rectangle {
            id: hudFeedBox
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.margins: 22
            width: 480
            height: 310
            radius: 3
            visible: root.state === "CASE_2" || root.state === "CASE_3"
            opacity: (root.state === "CASE_2" || root.state === "CASE_3") ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 400 } }

            color: Qt.rgba(0.08, 0.015, 0.015, 0.94)
            border.color: "#ff0033"
            border.width: 1.5

            Column {
                id: hudColumn
                anchors.fill: parent
                anchors.margins: 14
                spacing: 8

                RowLayout {
                    width: parent.width
                    Text { text: "[ TACTICAL TARGETING FEED ]"; color: "#ff3b30"; font.family: root.fontFamily; font.pixelSize: 13; font.weight: Font.Bold; font.letterSpacing: 1.5 }
                    Item { Layout.fillWidth: true }
                    Row {
                        spacing: 5
                        Rectangle {
                            width: 8; height: 8; radius: 4; color: "#ff0033"
                            anchors.verticalCenter: parent.verticalCenter
                            SequentialAnimation on opacity {
                                loops: Animation.Infinite
                                NumberAnimation { to: 0.1; duration: 350 }
                                NumberAnimation { to: 1.0; duration: 350 }
                            }
                        }
                        Text { text: "LIVE"; color: "#ff3b30"; font.family: root.fontFamily; font.pixelSize: 11; font.weight: Font.Bold }
                    }
                }

                Rectangle { width: parent.width; height: 1; color: Qt.rgba(1.0, 0.0, 0.2, 0.3) }

                ListView {
                    id: hudListView
                    width: parent.width
                    height: 220
                    model: case2FeedModel
                    clip: true
                    spacing: 6
                    interactive: false
                    delegate: Rectangle {
                        width: hudListView.width
                        height: 66
                        color: index === case2FeedModel.count - 1
                               ? Qt.rgba(0.24, 0.04, 0.04, 0.92)
                               : Qt.rgba(0.10, 0.02, 0.02, 0.75)
                        border.color: index === case2FeedModel.count - 1 ? "#ff3344" : "#551818"
                        border.width: index === case2FeedModel.count - 1 ? 2 : 1
                        radius: 3

                        Rectangle {
                            width: 4
                            height: parent.height - 8
                            radius: 2
                            anchors.left: parent.left
                            anchors.leftMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
                            color: index === case2FeedModel.count - 1 ? "#ff3344" : "#772020"
                        }

                        Column {
                            anchors.left: parent.left
                            anchors.leftMargin: 16
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 3

                            RowLayout {
                                width: parent.width
                                Rectangle {
                                    width: 58; height: 18; radius: 2
                                    color: "#ff3344"
                                    Text {
                                        anchors.centerIn: parent
                                        text: model.step ? model.step : ("LOG " + (index + 1))
                                        color: "#ffffff"
                                        font.family: root.fontFamily
                                        font.pixelSize: 10
                                        font.weight: Font.Bold
                                    }
                                }
                                Text {
                                    text: model.title
                                    color: "#ffffff"
                                    font.family: root.fontFamily
                                    font.pixelSize: 13
                                    font.weight: Font.Bold
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }
                                Text {
                                    text: model.status ? model.status : "ACTIVE"
                                    color: model.status === "LOCKED" ? "#00ff88" : "#ffaa44"
                                    font.family: root.fontFamily
                                    font.pixelSize: 10
                                    font.weight: Font.Bold
                                }
                            }

                            Text {
                                width: parent.width
                                text: model.detail
                                color: "#d8e0d5"
                                font.family: root.fontFamily
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                                elide: Text.ElideRight
                            }
                        }
                    }
                    onCountChanged: positionViewAtEnd()
                }

                Rectangle { width: parent.width; height: 1; color: Qt.rgba(1.0, 0.0, 0.2, 0.2) }
                Text { text: "TARGET: " + root.targetDms + " // " + root.satelliteName + " ORBIT: " + root.satelliteOrbit; color: Qt.rgba(1.0, 0.5, 0.5, 0.7); font.family: root.fontFamily; font.pixelSize: 9; font.letterSpacing: 0.5 }
            }
        }

        // ── Case 3 Green Night-Vision Submarine Surfacing & Launch FLIR Cam ──
        Rectangle {
            id: submarineFlirBox
            anchors.left: parent.left
            anchors.top: hudFeedBox.bottom
            anchors.topMargin: 12
            anchors.leftMargin: 22
            width: 480
            height: 250
            radius: 3
            visible: root.state === "CASE_3"
            opacity: root.state === "CASE_3" ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 500 } }

            color: Qt.rgba(0.02, 0.07, 0.03, 0.92)
            border.color: root.hudGreen
            border.width: 1

            Column {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 8

                RowLayout {
                    width: parent.width
                    Text { text: "[ OPTICAL FLIR // " + root.strikeAssetName + " ]"; color: root.hudGreen; font.family: root.fontFamily; font.pixelSize: 11; font.weight: Font.Bold; font.letterSpacing: 1.2 }
                    Item { Layout.fillWidth: true }
                    Text { text: "NIGHT-VISION CH-04"; color: root.mutedTextColor; font.family: root.fontFamily; font.pixelSize: 9 }
                }

                Rectangle {
                    width: parent.width
                    height: 38
                    radius: 2
                    color: Qt.rgba(0.04, 0.12, 0.05, 0.8)
                    border.color: Qt.rgba(78, 242, 137, 0.25)
                    border.width: 1

                    Column {
                        anchors.centerIn: parent
                        spacing: 2
                        Text {
                            text: "SUB-ID: " + root.strikeAssetShort
                            color: root.hudGreen; font.family: root.fontFamily; font.pixelSize: 10; font.weight: Font.Bold
                        }
                        Text {
                            text: case3Manager.subStatusText
                            color: "#ffffff"; font.family: root.fontFamily; font.pixelSize: 9; font.weight: Font.DemiBold
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 145
                    radius: 2
                    color: "#040e06"
                    clip: true
                    border.color: Qt.rgba(78, 242, 137, 0.2)
                    border.width: 1

                    Repeater {
                        model: 5
                        Rectangle {
                            width: parent.width; height: 1; y: index * 30 + 10
                            color: Qt.rgba(78, 242, 137, 0.08)
                        }
                    }

                    Rectangle {
                        id: waterLine
                        width: parent.width
                        height: 60
                        anchors.bottom: parent.bottom
                        color: Qt.rgba(0.02, 0.15, 0.08, 0.6)
                        Rectangle { width: parent.width; height: 2; color: root.hudGreen; opacity: 0.5 }
                    }

                    Item {
                        id: subGraphic
                        width: 180
                        height: 50
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: case3Manager.subHullY

                        Rectangle {
                            width: 160
                            height: 26
                            radius: 12
                            anchors.bottom: parent.bottom
                            color: "#0a1f0f"
                            border.color: root.hudGreen
                            border.width: 1.5

                            Rectangle {
                                width: 26
                                height: 16
                                radius: 2
                                color: "#0d2613"
                                border.color: root.hudGreen
                                border.width: 1
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.top
                                Rectangle { width: 2; height: 8; color: root.hudGreen; anchors.bottom: parent.top; anchors.horizontalCenter: parent.horizontalCenter }
                            }

                            Rectangle {
                                id: siloHatch
                                width: 14
                                height: 4
                                radius: 1
                                color: case3Manager.hatchOpen ? "#ffaa00" : root.hudGreen
                                anchors.right: parent.right
                                anchors.rightMargin: 35
                                anchors.top: parent.top
                                anchors.topMargin: -2

                                transform: Rotation {
                                    angle: case3Manager.hatchOpen ? -65 : 0
                                    origin.x: 0; origin.y: 2
                                    Behavior on angle { NumberAnimation { duration: 600 } }
                                }
                            }
                        }

                        Item {
                            id: launchEgressMissile
                            width: 10
                            height: 28
                            anchors.right: parent.right
                            anchors.rightMargin: 37
                            y: case3Manager.missileEgressY
                            visible: case3Manager.missileEgressing

                            Rectangle {
                                width: 8
                                height: 26
                                radius: 2
                                color: "#ffffff"
                                border.color: root.hudGreen
                                border.width: 1
                            }

                            Rectangle {
                                width: 12
                                height: 20
                                radius: 4
                                anchors.top: parent.bottom
                                anchors.horizontalCenter: parent.horizontalCenter
                                color: Qt.rgba(1.0, 0.5, 0.0, 0.85)

                                SequentialAnimation on height {
                                    loops: Animation.Infinite
                                    NumberAnimation { to: 30; duration: 60 }
                                    NumberAnimation { to: 18; duration: 60 }
                                }
                            }
                        }
                    }

                    Rectangle { width: parent.width; height: 1; color: Qt.rgba(78, 242, 137, 0.25); anchors.centerIn: parent }
                    Rectangle { width: 1; height: parent.height; color: Qt.rgba(78, 242, 137, 0.25); anchors.centerIn: parent }
                }

                Text {
                    text: "DEPTH: 0.0M (SURFACED) | BALLAST: PURGED | SILO CELL-04: FIRED"
                    color: root.mutedTextColor; font.family: root.fontFamily; font.pixelSize: 9; font.letterSpacing: 0.5
                }
            }
        }

        // ── TOP-RIGHT: COMMANDER-IN-CHIEF GROUND STATION (CASE 3) ──
        Rectangle {
            id: pmoCommandBox
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 22
            width: 490
            height: 330
            radius: 3
            visible: root.state === "CASE_3"
            opacity: root.state === "CASE_3" ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 400 } }

            color: Qt.rgba(0.08, 0.05, 0.02, 0.94)
            border.color: root.pmoGoldColor
            border.width: 1.5

            Column {
                id: pmoColumn
                anchors.fill: parent
                anchors.margins: 14
                spacing: 8

                RowLayout {
                    width: parent.width
                    Text { text: root.commandStationTitle; color: root.pmoGoldColor; font.family: root.fontFamily; font.pixelSize: 13; font.weight: Font.Bold; font.letterSpacing: 1.2 }
                    Item { Layout.fillWidth: true }
                    Row {
                        spacing: 5
                        Rectangle {
                            width: 8; height: 8; radius: 4; color: root.pmoGoldColor
                            anchors.verticalCenter: parent.verticalCenter
                            SequentialAnimation on opacity {
                                loops: Animation.Infinite
                                NumberAnimation { to: 0.2; duration: 300 }
                                NumberAnimation { to: 1.0; duration: 300 }
                            }
                        }
                        Text { text: root.defconLevel; color: root.pmoGoldColor; font.family: root.fontFamily; font.pixelSize: 11; font.weight: Font.Bold }
                    }
                }

                Rectangle { width: parent.width; height: 1; color: Qt.rgba(229, 169, 60, 0.3) }

                ListView {
                    id: pmoListView
                    width: parent.width
                    height: 235
                    model: case3EventModel
                    clip: true
                    spacing: 6
                    interactive: false
                    delegate: Rectangle {
                        width: pmoListView.width
                        height: 70
                        color: index === case3EventModel.count - 1
                               ? Qt.rgba(0.24, 0.17, 0.04, 0.94)
                               : Qt.rgba(0.09, 0.06, 0.02, 0.75)
                        border.color: index === case3EventModel.count - 1 ? root.pmoGoldColor : "#664818"
                        border.width: index === case3EventModel.count - 1 ? 2 : 1
                        radius: 3

                        Rectangle {
                            width: 4
                            height: parent.height - 8
                            radius: 2
                            anchors.left: parent.left
                            anchors.leftMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
                            color: index === case3EventModel.count - 1 ? root.pmoGoldColor : "#886022"
                        }

                        Column {
                            anchors.left: parent.left
                            anchors.leftMargin: 16
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 3

                            RowLayout {
                                width: parent.width
                                Rectangle {
                                    width: 58; height: 18; radius: 2
                                    color: root.pmoGoldColor
                                    Text {
                                        anchors.centerIn: parent
                                        text: model.step ? model.step : ("LOG " + (index + 1))
                                        color: "#000000"
                                        font.family: root.fontFamily
                                        font.pixelSize: 10
                                        font.weight: Font.Bold
                                    }
                                }
                                Text {
                                    text: model.title
                                    color: "#ffffff"
                                    font.family: root.fontFamily
                                    font.pixelSize: 13
                                    font.weight: Font.Bold
                                    Layout.fillWidth: true
                                    elide: Text.ElideRight
                                }
                                Text {
                                    text: model.status ? model.status : "ACTIVE"
                                    color: model.status === "AUTHORIZED" || model.status === "DESTROYED" ? "#00ff88" : "#ffbb44"
                                    font.family: root.fontFamily
                                    font.pixelSize: 10
                                    font.weight: Font.Bold
                                }
                            }

                            Text {
                                width: parent.width
                                text: model.detail
                                color: "#eed8aa"
                                font.family: root.fontFamily
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                                elide: Text.ElideRight
                            }
                        }
                    }
                    onCountChanged: positionViewAtEnd()
                }

                Rectangle { width: parent.width; height: 1; color: Qt.rgba(229, 169, 60, 0.2) }
                Text { text: "AUTH KEY // " + root.authorityCode; color: Qt.rgba(229, 169, 60, 0.7); font.family: root.fontFamily; font.pixelSize: 9; font.letterSpacing: 0.5 }
            }
        }

        // ── Real-time Interactive GPS Cursor Telemetry (Bottom-Left) ──
        Rectangle {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: 20
            width: 290
            height: 38
            radius: 2
            color: Qt.rgba(0.05, 0.01, 0.01, 0.85)
            border.color: Qt.rgba(1.0, 0.0, 0.2, 0.4)
            border.width: 1

            RowLayout {
                anchors.centerIn: parent
                spacing: 8
                Text { text: "📍"; font.pixelSize: 11 }
                Text {
                    text: "CURSOR GPS //: " + (worldMap.cursorLat >= 0 ? worldMap.cursorLat.toFixed(3) + "° N" : Math.abs(worldMap.cursorLat).toFixed(3) + "° S") + ", " + (worldMap.cursorLon >= 0 ? worldMap.cursorLon.toFixed(3) + "° E" : Math.abs(worldMap.cursorLon).toFixed(3) + "° W")
                    color: "#ff4d4d"
                    font.family: root.fontFamily
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    font.letterSpacing: 0.5
                }
            }
        }

        // ── Controls: Escalate to Case 3 or Return to Base ──
        Row {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 20
            spacing: 12

            Rectangle {
                width: 240
                height: 38
                radius: 2
                visible: root.state === "CASE_2"
                color: case3BtnMouse.containsMouse ? "#3d2d14" : Qt.rgba(0.12, 0.08, 0.02, 0.85)
                border.color: case3BtnMouse.containsMouse ? root.pmoGoldColor : Qt.rgba(229, 169, 60, 0.6)
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "[ ESCALATE: STRIKE OPS // CASE 3 ]"
                    color: case3BtnMouse.containsMouse ? "#ffffff" : root.pmoGoldColor
                    font.family: root.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 1.0
                }

                MouseArea {
                    id: case3BtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.triggerCase3()
                }
            }

            Rectangle {
                width: 210
                height: 38
                radius: 2
                color: abortMouse.containsMouse ? "#3d1414" : Qt.rgba(0.1, 0.02, 0.02, 0.85)
                border.color: abortMouse.containsMouse ? "#ff3b30" : Qt.rgba(1.0, 0.0, 0.2, 0.5)
                border.width: 1

                Behavior on color { ColorAnimation { duration: 150 } }

                Text {
                    anchors.centerIn: parent
                    text: "[ RETURN TO BASE // ESC ]"
                    color: abortMouse.containsMouse ? "#ffffff" : "#ff4d4d"
                    font.family: root.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 1.2
                }

                MouseArea {
                    id: abortMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        case2Manager.stopSequence()
                        case3Manager.stopSequence()
                        root.errorMessage = ""
                        root.state = "CASE_1"
                        passField.forceActiveFocus()
                    }
                }
            }
        }
    }

    // ═══════════════════════════════════════════
    //  CASE 2 SEQUENCE ORCHESTRATION MANAGER
    // ═══════════════════════════════════════════
    QtObject {
        id: case2Manager
        property bool isFinished: false

        function addLog(step, title, detail, status) {
            case2FeedModel.append({
                "step": step,
                "title": title,
                "detail": detail,
                "status": status
            })
        }

        function addLine(txt) {
            case2FeedModel.append({ "step": "LOG", "title": txt, "detail": "", "status": "ACTIVE" })
        }

        function startSequence() {
            case2FeedModel.clear()
            isFinished = false
            worldMap.laserActive = false
            worldMap.targetLocked = false
            worldMap.assetsVisible = false
            worldMap.missileInFlight = false
            worldMap.targetDestroyed = false

            worldMap.center = QtPositioning.coordinate(20.0, 0.0)
            worldMap.zoomLevel = 2.2
            worldMap.satLat = 58.0
            worldMap.satLon = 35.0

            step1Timer.restart()
        }

        function stopSequence() {
            panZoomAnim.stop()
            satDeployAnim.stop()
            step1Timer.stop()
            step2Timer.stop()
            step3Timer.stop()
            step4Timer.stop()
            step5Timer.stop()
            step6Timer.stop()
            autoCase3Timer.stop()
            worldMap.laserActive = false
            worldMap.targetLocked = false
        }
    }

    Timer {
        id: step1Timer
        interval: 350
        repeat: false
        onTriggered: {
            case2Manager.addLog("01", "SATELLITE UPLINK ONLINE", root.satelliteName + " " + root.satelliteDesc, "ONLINE")
            panZoomAnim.restart()
            step2Timer.restart()
        }
    }

    ParallelAnimation {
        id: panZoomAnim
        CoordinateAnimation {
            target: worldMap
            property: "center"
            to: QtPositioning.coordinate((root.satDeployLat + root.targetLat) / 2.0, (root.satDeployLon + root.targetLon) / 2.0)
            duration: 2200
            easing.type: Easing.InOutCubic
        }
        NumberAnimation {
            target: worldMap
            property: "zoomLevel"
            to: 5.5
            duration: 2200
            easing.type: Easing.InOutQuad
        }
    }

    Timer {
        id: step2Timer
        interval: 1000
        repeat: false
        onTriggered: {
            satDeployAnim.restart()
            step4Timer.restart()
        }
    }

    Timer {
        id: step3Timer
        interval: 900
        repeat: false
        onTriggered: {
            satDeployAnim.restart()
            step4Timer.restart()
        }
    }

    ParallelAnimation {
        id: satDeployAnim
        NumberAnimation { target: worldMap; property: "satLat"; to: root.satDeployLat; duration: 1800; easing.type: Easing.OutCubic }
        NumberAnimation { target: worldMap; property: "satLon"; to: root.satDeployLon; duration: 1800; easing.type: Easing.OutCubic }
    }

    Timer {
        id: step4Timer
        interval: 1100
        repeat: false
        onTriggered: {
            case2Manager.addLog("02", "TARGET GPS ACQUIRED", root.targetDms + " [Plus Code: " + root.targetPlusCode + "]", "LOCATED")
            step6Timer.restart()
        }
    }

    Timer {
        id: step5Timer
        interval: 900
        repeat: false
        onTriggered: {
            step6Timer.restart()
        }
    }

    Timer {
        id: step6Timer
        interval: 1100
        repeat: false
        onTriggered: {
            case2Manager.addLog("03", "TARGET LOCKED // LASER ENGAGED", "Coherent Optical Laser Ray Fired on Ground Coordinates", "LOCKED")
            case2Manager.isFinished = true

            worldMap.targetLocked = true
            worldMap.laserActive = true
            console.log("[TACTICAL LOCKSCREEN] Target Locked at " + root.targetLat.toFixed(6) + "°, " + root.targetLon.toFixed(6) + "°. Coherent laser ray engaged.")
            autoCase3Timer.restart()
        }
    }

    Timer {
        id: autoCase3Timer
        interval: 2500
        repeat: false
        onTriggered: {
            root.triggerCase3()
        }
    }

    // ═══════════════════════════════════════════
    //  CASE 3 SEQUENCE ORCHESTRATION MANAGER
    // ═══════════════════════════════════════════
    QtObject {
        id: case3Manager
        property var ballisticPath: []
        property bool isFinished: false
        property real subHullY: 90
        property real missileEgressY: 10
        property bool hatchOpen: false
        property bool missileEgressing: false
        property string subStatusText: "STATUS: SUBMERGED // DEPTH: 80M"

        function addLog(step, title, detail, status) {
            case3EventModel.append({
                "step": step,
                "title": title,
                "detail": detail,
                "status": status
            })
        }

        function addLine(txt) {
            case3EventModel.append({ "step": "LOG", "title": txt, "detail": "", "status": "ACTIVE" })
        }

        function startSequence() {
            case3EventModel.clear()
            isFinished = false
            subHullY = 90
            missileEgressY = 10
            hatchOpen = false
            missileEgressing = false
            worldMap.laserActive = false
            worldMap.targetDestroyed = false
            worldMap.missileInFlight = false
            worldMap.assetsVisible = true
            subStatusText = "STATUS: RUNNING SILENT // SCANNING ASSETS..."

            var pts = []
            var lat0 = worldMap.subLat, lon0 = worldMap.subLon
            var lat1 = worldMap.targetLat, lon1 = worldMap.targetLon
            for (var i = 0; i <= 25; i++) {
                var t = i / 25.0
                var arcLat = (1 - t) * lat0 + t * lat1 + 2.8 * Math.sin(Math.PI * t)
                var arcLon = (1 - t) * lon0 + t * lon1
                pts.push(QtPositioning.coordinate(arcLat, arcLon))
            }
            ballisticPath = pts

            c3Step1Timer.restart()
        }

        function stopSequence() {
            c3Step1Timer.stop()
            c3Step2Timer.stop()
            c3Step3Timer.stop()
            c3Step4Timer.stop()
            c3Step5Timer.stop()
            c3Step6Timer.stop()
            c3Step7Timer.stop()
            c3Step8Timer.stop()
            missileFlightAnim.stop()
        }
    }

    Timer {
        id: c3Step1Timer
        interval: 400
        repeat: false
        onTriggered: {
            case3Manager.addLog("01", "STRIKE ASSET IDENTIFIED", root.strikeAssetName + " " + root.strikeAssetDetail, "READY")
            c3Step2Timer.restart()
        }
    }

    Timer {
        id: c3Step2Timer
        interval: 1000
        repeat: false
        onTriggered: {
            c3FocusPanAnim.restart()
            c3Step3Timer.restart()
        }
    }

    ParallelAnimation {
        id: c3FocusPanAnim
        CoordinateAnimation {
            target: worldMap
            property: "center"
            to: QtPositioning.coordinate(root.subLat, root.subLon)
            duration: 2000
            easing.type: Easing.InOutCubic
        }
        NumberAnimation {
            target: worldMap
            property: "zoomLevel"
            to: 6.2
            duration: 2000
            easing.type: Easing.InOutQuad
        }
    }

    Timer {
        id: c3Step3Timer
        interval: 1500
        repeat: false
        onTriggered: {
            c3Step4Timer.restart()
        }
    }

    Timer {
        id: c3Step4Timer
        interval: 1200
        repeat: false
        onTriggered: {
            case3Manager.addLog("02", root.authorityTitle, root.authorityCode, "AUTHORIZED")

            case3Manager.subStatusText = "STATUS: BLOWING MAIN BALLAST // SURFACING..."
            subSurfaceAnim.restart()
            c3Step5Timer.restart()
        }
    }

    NumberAnimation {
        id: subSurfaceAnim
        target: case3Manager
        property: "subHullY"
        to: 62
        duration: 1500
        easing.type: Easing.OutQuad
    }

    Timer {
        id: c3Step5Timer
        interval: 1700
        repeat: false
        onTriggered: {
            case3Manager.hatchOpen = true
            case3Manager.subStatusText = "STATUS: HATCH OPEN // COLD GAS EJECTION ARMED"
            c3Step6Timer.restart()
        }
    }

    Timer {
        id: c3Step6Timer
        interval: 1200
        repeat: false
        onTriggered: {
            case3Manager.missileEgressing = true
            case3Manager.subStatusText = "STATUS: LAUNCH COMMENCED // 1ST STAGE IGNITION"

            missileFlirEgressAnim.restart()
            c3TheatrePanAnim.restart()

            worldMap.missileInFlight = true
            missileFlightAnim.restart()

            c3Step7Timer.restart()
        }
    }

    NumberAnimation {
        id: missileFlirEgressAnim
        target: case3Manager
        property: "missileEgressY"
        to: -50
        duration: 900
        easing.type: Easing.InQuad
    }

    ParallelAnimation {
        id: c3TheatrePanAnim
        CoordinateAnimation {
            target: worldMap
            property: "center"
            to: QtPositioning.coordinate((root.subLat + root.targetLat) / 2.0, (root.subLon + root.targetLon) / 2.0)
            duration: 2200
            easing.type: Easing.InOutCubic
        }
        NumberAnimation {
            target: worldMap
            property: "zoomLevel"
            to: 5.2
            duration: 2200
            easing.type: Easing.InOutQuad
        }
    }

    NumberAnimation {
        id: missileFlightAnim
        target: worldMap
        property: "missileProgress"
        from: 0.0
        to: 1.0
        duration: 3600
        easing.type: Easing.InOutQuad

        onFinished: {
            worldMap.missileInFlight = false
            worldMap.targetDestroyed = true
            c3Step8Timer.restart()
        }
    }

    Timer {
        id: c3Step7Timer
        interval: 2200
        repeat: false
        onTriggered: {
            case3Manager.subStatusText = "STATUS: LAUNCH SUCCESSFUL // RE-SUBMERGING TO 120M"
        }
    }

    Timer {
        id: c3Step8Timer
        interval: 200
        repeat: false
        onTriggered: {
            case3Manager.addLog("03", "MISSILE FIRED // TARGET DESTROYED", root.missileName + " Kinetic Impact Confirmed // 100% Neutralized", "DESTROYED")
            case3Manager.isFinished = true
            c3ImpactZoomAnim.restart()
        }
    }

    ParallelAnimation {
        id: c3ImpactZoomAnim
        CoordinateAnimation {
            target: worldMap
            property: "center"
            to: QtPositioning.coordinate(worldMap.targetLat, worldMap.targetLon)
            duration: 1200
            easing.type: Easing.OutCubic
        }
        NumberAnimation {
            target: worldMap
            property: "zoomLevel"
            to: 6.4
            duration: 1200
            easing.type: Easing.OutQuad
        }
    }

    // ═══════════════════════════════════════════
    //  FAILURE SEQUENCE: RAPID 3-CYCLE BLINK ANIMATION
    // ═══════════════════════════════════════════
    SequentialAnimation {
        id: rapidBlinkAnim

        onStarted: {
            root.isBlinking = true
        }

        NumberAnimation { target: errorText; property: "opacity"; to: 0.0; duration: 90; easing.type: Easing.Linear }
        NumberAnimation { target: errorText; property: "opacity"; to: 1.0; duration: 90; easing.type: Easing.Linear }
        NumberAnimation { target: errorText; property: "opacity"; to: 0.0; duration: 90; easing.type: Easing.Linear }
        NumberAnimation { target: errorText; property: "opacity"; to: 1.0; duration: 90; easing.type: Easing.Linear }
        NumberAnimation { target: errorText; property: "opacity"; to: 0.0; duration: 90; easing.type: Easing.Linear }
        NumberAnimation { target: errorText; property: "opacity"; to: 1.0; duration: 90; easing.type: Easing.Linear }

        onFinished: {
            root.isBlinking = false
            root.triggerCase2()
        }
    }

    // ═══════════════════════════════════════════
    //  LOCKSCREEN AUTHENTICATION LOGIC
    // ═══════════════════════════════════════════
    function tryLogin() {
        if (root.isBlinking) return
        root.errorMessage = ""
        loginBtn.isLoading = true

        if (!passField.text) {
            handleLoginFailure("SECURITY PASSCODE REQUIRED")
            passField.forceActiveFocus()
            return
        }

        if (typeof authenticator !== "undefined" && authenticator) {
            if (authenticator.pamTimeout) {
                root.pendingPassword = passField.text
            } else {
                authenticator.respond(passField.text)
            }
        } else {
            // Standalone qml6 preview fallback
            testTimer.start()
        }
    }

    Timer {
        id: testTimer
        interval: 350
        repeat: false
        onTriggered: {
            handleLoginFailure("SECURITY CLEARANCE REJECTED")
        }
    }

    function handleLoginFailure(defaultMsg) {
        loginBtn.isLoading = false

        if (root.funMode) {
            root.errorMessage = "Login Attempt Failed"
            root.currentErrorColor = root.alertRedColor
            errorText.opacity = 1.0
            rapidBlinkAnim.restart()
        } else {
            root.currentErrorColor = root.errorColor
            root.errorMessage = defaultMsg ? defaultMsg : "UNLOCK FAILED: INVALID CREDENTIALS"
            errorText.opacity = 1.0
        }
    }

    focus: true
    Keys.onPressed: function(event) {
        if (event.key === Qt.Key_Escape) {
            if (root.state === "CASE_2" || root.state === "CASE_3") {
                case2Manager.stopSequence()
                case3Manager.stopSequence()
                root.errorMessage = ""
                root.state = "CASE_1"
                passField.forceActiveFocus()
                event.accepted = true
            }
        }
    }

    Component.onCompleted: {
        loadCustomEnv()
        passField.forceActiveFocus()
        if (typeof authenticator !== "undefined" && authenticator) {
            authenticator.startAuthenticating()
        }
    }
}
