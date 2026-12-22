import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "./modules" as Modules

ShellRoot {
    id: root

    property bool drawerOpen: false
    property string drawerMode: "commands"
    // The mode a keybind or the bar last asked for, as opposed to one the
    // overlay stepped into itself.
    property string drawerEntryMode: "commands"
    property var drawerScreen: null
    property bool volumeOpen: false
    property var volumeScreen: null
    property var vpnStatus: ({
            text: "",
            tone: "neutral",
            tooltip: ""
        })
    property var networkStatus: ({
            text: "",
            tone: "neutral",
            tooltip: ""
        })
    readonly property int barHeight: shellTheme.barHeight
    readonly property var audioSink: Pipewire.defaultAudioSink
    readonly property bool audioReady: root.audioSink && root.audioSink.ready && root.audioSink.audio
    readonly property real volumeLevel: root.audioReady ? root.audioSink.audio.volume : 0
    readonly property bool volumeMuted: root.audioReady ? root.audioSink.audio.muted : false
    readonly property string audioIcon: root.volumeMuted ? "󰝟" : (root.volumeLevel < 0.01 ? "󰖁" : (root.volumeLevel < 0.34 ? "󰕿" : (root.volumeLevel < 0.67 ? "󰖀" : "󰕾")))
    readonly property var audioStatus: ({
            text: root.audioReady ? root.audioIcon + " " + (root.volumeMuted ? "muted" : Math.round(root.volumeLevel * 100) + "%") : "",
            tone: root.volumeMuted ? "warning" : "neutral",
            tooltip: root.audioReady ? "Volume " + Math.round(root.volumeLevel * 100) + "%" + (root.volumeMuted ? " · muted" : "") : "Audio unavailable"
        })
    readonly property var battery: UPower.devices.values.find(device => device.isLaptopBattery)
    onAudioReadyChanged: {
        if (!audioReady)
            volumeOpen = false;
    }
    Connections {
        target: Quickshell
        function onScreensChanged() {
            if (!Quickshell.screens.includes(root.drawerScreen))
                root.drawerOpen = false;
            if (!Quickshell.screens.includes(root.volumeScreen))
                root.volumeOpen = false;
        }
    }

    Theme {
        id: shellTheme
    }

    PwObjectTracker {
        objects: root.audioSink ? [root.audioSink] : []
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    // The connection reads spawn several nmcli and tailscale processes, so on
    // the pocket (battery) they poll slowly and catch up whenever the overlay
    // opens.
    Timer {
        interval: 60000
        running: true
        repeat: true
        onTriggered: root.refreshConnections()
    }

    onDrawerOpenChanged: {
        if (root.drawerOpen)
            root.refreshConnections();
    }

    function refreshConnections() {
        vpnProcess.running = true;
        networkProcess.running = true;
    }

    // Shows the level without taking focus; KeyOverlay opens it to drive from
    // the keyboard.
    function showVolume(keyboard) {
        if (!root.audioReady)
            return;
        volumePopup.keyboardDriven = keyboard;
        root.volumeScreen = Quickshell.screens[0];
        root.volumeOpen = true;
        volumePopup.resetDismissal();
    }

    function toggleVolume(screen) {
        if (!root.audioReady)
            return;
        volumePopup.keyboardDriven = false;
        const closing = root.volumeOpen && root.volumeScreen === screen;
        root.volumeScreen = screen;
        root.volumeOpen = !closing;
    }

    function toggleVpn() {
        root.vpnStatus = {
            text: root.vpnStatus.text,
            tone: "warning",
            tooltip: "Switching exit node…"
        };
        Quickshell.execDetached(["vpn", "toggle"]);
        vpnSettleTimer.ticks = 0;
        vpnSettleTimer.restart();
    }

    function connectionTone(state) {
        if (state === "connected")
            return "positive";
        if (["connecting", "reconnecting", "registering", "searching", "enabling", "registered"].includes(state))
            return "warning";
        if (["failed", "error", "daemon-down"].includes(state))
            return "danger";
        return "muted";
    }

    function toggleDrawer(mode, screen) {
        root.volumeOpen = false;
        root.drawerEntryMode = mode;
        if (root.drawerOpen) {
            root.drawerOpen = root.drawerMode !== mode;
            root.drawerMode = mode;
            return;
        }

        root.drawerScreen = screen || Quickshell.screens[0];
        root.drawerMode = mode;
        root.drawerOpen = true;
    }

    Process {
        id: vpnProcess
        command: ["vpn"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const value = JSON.parse(text);
                    const state = value.class || "daemon-down";
                    root.vpnStatus = {
                        text: value.text || "",
                        tone: root.connectionTone(state),
                        exit: value.exit || "",
                        tooltip: value.tooltip || "VPN status unavailable"
                    };
                } catch (error) {
                    root.vpnStatus = {
                        text: "󰖂 VPN unavailable",
                        tone: "danger",
                        tooltip: "VPN status unavailable" + (text.trim() ? " — " + text.trim().split("\n")[0] : "")
                    };
                }
            }
        }
    }

    // Ethernet, Wi-Fi and the modem in one slug: the preferred live link
    // (wired, then Wi-Fi, then mobile, matching NetworkManager's route metrics).
    Process {
        id: networkProcess
        command: ["network"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const value = JSON.parse(text);
                    root.networkStatus = {
                        text: value.text || "",
                        tone: root.connectionTone(value.class || "daemon-down"),
                        tooltip: value.tooltip || "Network status unavailable"
                    };
                } catch (error) {
                    root.networkStatus = {
                        text: "󰤫 network",
                        tone: "danger",
                        tooltip: "Network status unavailable" + (text.trim() ? " — " + text.trim().split("\n")[0] : "")
                    };
                }
            }
        }
    }

    Timer {
        id: vpnSettleTimer

        property int ticks: 0

        interval: 700
        repeat: true
        onTriggered: {
            vpnProcess.running = true;
            if (++vpnSettleTimer.ticks >= 5)
                vpnSettleTimer.stop();
        }
    }

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            root.toggleDrawer("launcher");
        }
    }

    IpcHandler {
        target: "games"

        function toggle(): void {
            if (shellTheme.gamesListCommand.length)
                root.toggleDrawer("games");
        }
    }

    IpcHandler {
        target: "web"

        function toggle(): void {
            root.toggleDrawer("web");
        }
    }

    IpcHandler {
        target: "levels"

        function volume(): void {
            root.showVolume(false);
        }
    }

    IpcHandler {
        target: "key-overlay"

        // The overlay key closes whatever sheet is up, as its tap-release
        // already does; it only opens COMMANDS from a clear desk.
        function toggle(): void {
            if (root.drawerOpen)
                root.drawerOpen = false;
            else
                root.toggleDrawer("commands");
        }
    }

    Modules.LevelPopup {
        id: volumePopup

        title: "Volume"
        panelNamespace: "drake-volume-popup"
        screen: root.volumeScreen || Quickshell.screens[0]
        theme: shellTheme
        open: root.volumeOpen
        level: root.volumeLevel
        muted: root.volumeMuted
        onMoved: level => {
            if (root.audioReady)
                root.audioSink.audio.volume = Math.max(0, Math.min(Math.max(1, root.volumeLevel), level));
        }
        onToggleMute: {
            if (root.audioReady)
                root.audioSink.audio.muted = !root.audioSink.audio.muted;
        }
        onDismissed: root.volumeOpen = false
    }

    Modules.KeyOverlay {
        id: keyOverlay

        screen: root.drawerScreen || Quickshell.screens[0]
        theme: shellTheme
        open: root.drawerOpen
        mode: root.drawerMode
        entryMode: root.drawerEntryMode
        now: clock.date
        vpnStatus: root.vpnStatus
        audioAvailable: root.audioReady
        onDismissed: root.drawerOpen = false
        onModeRequested: mode => root.drawerMode = mode
        onShellActionRequested: (action, keyboard) => {
            if (action === "vpn")
                root.toggleVpn();
            else if (action === "network-changed")
                networkProcess.running = true;
            else if (action === "volume")
                root.showVolume(keyboard);
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData

            screen: modelData
            anchors.bottom: true
            anchors.left: true
            anchors.right: true
            implicitHeight: 1
            exclusiveZone: root.barHeight + shellTheme.seamHeight
            color: "transparent"
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar

            required property var modelData
            screen: modelData

            anchors.bottom: true
            anchors.left: true
            anchors.right: true
            // Reserve the whole painted area; the seam stays click-through.
            implicitHeight: root.barHeight + shellTheme.seamHeight
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            mask: Region {
                item: barSurface
            }

            Modules.DitherSeam {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: shellTheme.seamHeight
                cell: shellTheme.seamCell
                color: shellTheme.background
            }

            Rectangle {
                id: barSurface

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: root.barHeight
                color: shellTheme.background

                Rectangle {
                    anchors.top: parent.top
                    width: parent.width
                    height: shellTheme.ruleWidth
                    color: shellTheme.ink
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Math.round(shellTheme.fontSize * 0.85) // 10
                    anchors.rightMargin: Math.round(shellTheme.fontSize * 0.85) // 10
                    spacing: Math.round(shellTheme.fontSize * 0.67) // 8

                    Item {
                        Layout.fillWidth: true
                    }

                    Modules.SystemTray {
                        overlayOpen: root.drawerOpen
                        parentWindow: bar
                        theme: shellTheme
                    }

                    Rectangle {
                        Layout.fillHeight: true
                        Layout.topMargin: shellTheme.ruleWidth * 3
                        Layout.bottomMargin: shellTheme.ruleWidth * 2
                        implicitWidth: shellTheme.ruleWidth
                        color: shellTheme.ink
                    }

                    Modules.StatusModules {
                        audioStatus: root.audioStatus
                        vpnStatus: root.vpnStatus
                        networkStatus: root.networkStatus
                        battery: root.battery
                        now: clock.date
                        theme: shellTheme
                        onAudioClicked: root.toggleVolume(bar.screen)
                        onVpnClicked: root.toggleVpn()
                        onNetworkClicked: root.toggleDrawer("network", bar.screen)
                    }
                }
            }
        }
    }
}
