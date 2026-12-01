pragma ComponentBehavior: Bound
pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property var statePriority: ["needs-auth", "needs-resync", "failed", "syncing", "starting", "idle", "stopped"]

    readonly property bool enabled: ConfigsJson.mrdriveEnabled
    property var folders: []
    property int pid: 0
    property bool daemonAlive: false
    property string errorMessage: ""
    property bool triggering: false

    readonly property string state: {
        if (!daemonAlive || folders.length === 0)
            return "stopped";
        let best = statePriority.length - 1;
        for (const folder of folders) {
            const rank = statePriority.indexOf(folder.state);
            if (rank >= 0 && rank < best)
                best = rank;
        }
        return statePriority[best];
    }

    readonly property bool syncing: state === "syncing" || triggering
    readonly property bool hasProblem: isProblem(state)
    readonly property int conflictCount: folders.reduce((n, f) => n + (f.conflicts?.length ?? 0), 0)

    readonly property string statusIcon: ({
            "needs-auth": "lock",
            "needs-resync": "sync_problem",
            "failed": "sync_problem",
            "syncing": "cloud_sync",
            "starting": "cloud",
            "idle": "cloud_done",
            "stopped": "cloud_off"
        })[state]

    readonly property var stateLabels: ({
            "needs-auth": qsTr("Needs login"),
            "needs-resync": qsTr("Needs resync"),
            "failed": qsTr("Sync failed"),
            "syncing": qsTr("Syncing"),
            "starting": qsTr("Starting"),
            "idle": qsTr("Up to date"),
            "stopped": qsTr("Daemon not running")
        })

    readonly property string statusText: stateLabels[state]

    function isProblem(folderState: string): bool {
        return ["needs-auth", "needs-resync", "failed"].includes(folderState);
    }

    function trigger(names: var): void {
        if (!root.enabled || root.triggering)
            return;

        root.errorMessage = "";
        root.triggering = true;
        triggerProc.command = ["mrdrive", "trigger", ...(names ?? [])];
        triggerProc.running = true;
    }

    function formatBytes(bytes: real): string {
        const units = ["B", "KiB", "MiB", "GiB", "TiB"];
        let value = bytes || 0;
        let unit = 0;
        while (value >= 1024 && unit < units.length - 1) {
            value /= 1024;
            unit++;
        }
        return `${value.toFixed(unit === 0 ? 0 : 1)} ${units[unit]}`;
    }

    function start(): void {
        if (root.enabled && !followProc.running)
            followProc.running = true;
    }

    function checkDaemon(): void {
        if (root.pid <= 0) {
            root.daemonAlive = false;
            return;
        }
        pidProc.command = ["test", "-d", `/proc/${root.pid}`];
        pidProc.running = true;
    }

    onEnabledChanged: {
        if (root.enabled)
            root.start();
        else {
            followProc.running = false;
            root.folders = [];
            root.pid = 0;
            root.daemonAlive = false;
        }
    }

    onPidChanged: root.checkDaemon()

    onErrorMessageChanged: {
        if (root.errorMessage !== "")
            errorTimer.restart();
    }

    Component.onCompleted: root.start()

    Timer {
        id: errorTimer

        interval: 10000

        onTriggered: root.errorMessage = ""
    }

    Timer {
        id: restartTimer

        interval: 5000

        onTriggered: root.start()
    }

    Timer {
        interval: 10000
        repeat: true
        running: root.enabled && root.pid > 0

        onTriggered: root.checkDaemon()
    }

    Process {
        id: followProc

        command: ["mrdrive", "status", "-json", "-follow"]

        onExited: exitCode => {
            if (root.enabled)
                restartTimer.restart();
        }

        stdout: SplitParser {
            onRead: line => {
                try {
                    const snapshot = JSON.parse(line);
                    root.folders = snapshot.folders ?? [];
                    root.pid = snapshot.pid ?? 0;
                    root.checkDaemon();
                } catch (e) {
                    console.warn("MrDrive: cannot parse status line:", e);
                }
            }
        }

        stderr: StdioCollector {
            onStreamFinished: {
                const message = (text || "").trim();
                if (message)
                    console.warn("MrDrive:", message);
            }
        }
    }

    Process {
        id: pidProc

        onExited: exitCode => root.daemonAlive = exitCode === 0
    }

    Process {
        id: triggerProc

        onExited: exitCode => {
            root.triggering = false;
            if (exitCode !== 0 && root.errorMessage === "")
                root.errorMessage = qsTr("mrdrive trigger failed");
        }

        stderr: StdioCollector {
            onStreamFinished: {
                const message = (text || "").trim();
                if (message)
                    root.errorMessage = message.split("\n").pop();
            }
        }
    }
}
