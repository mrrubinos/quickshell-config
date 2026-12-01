pragma ComponentBehavior: Bound

import qs.services
import qs.ds
import qs.ds.buttons as Buttons
import qs.ds.list as List
import qs.ds.progress
import qs.ds.text as Text
import qs.ds.icons as Icons
import Quickshell
import QtQuick
import QtQuick as QQ
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    id: root

    property int margin: Foundations.spacing.xxs
    property real now: Date.now()

    function stateColor(state: string): color {
        if (MrDrive.isProblem(state))
            return Foundations.palette.base08;
        if (state === "syncing")
            return Foundations.palette.base0A;
        if (state === "idle")
            return Foundations.palette.base0B;
        return Foundations.palette.base04;
    }

    function ago(time: string, now: real): string {
        if (!time)
            return qsTr("never");
        const seconds = Math.max(0, Math.round((now - Date.parse(time)) / 1000));
        if (seconds < 60)
            return qsTr("%1 s ago").arg(seconds);
        if (seconds < 3600)
            return qsTr("%1 min ago").arg(Math.round(seconds / 60));
        if (seconds < 86400)
            return qsTr("%1 h ago").arg(Math.round(seconds / 3600));
        return qsTr("%1 d ago").arg(Math.round(seconds / 86400));
    }

    spacing: margin
    width: Math.max(340, implicitWidth)

    Timer {
        interval: 1000
        repeat: true
        running: root.visible
        triggeredOnStart: true

        onTriggered: root.now = Date.now()
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.rightMargin: root.margin
        Layout.topMargin: root.margin
        spacing: Foundations.spacing.s

        Text.HeadingS {
            Layout.fillWidth: true
            text: qsTr("Google Drive")
        }

        Text.BodyS {
            color: root.stateColor(MrDrive.state)
            text: MrDrive.statusText
        }

        Buttons.IconButton {
            buttonColor: "transparent"
            buttonSize: Foundations.font.size.xl
            focusColor: "transparent"
            icon: "sync"
            iconColor: Foundations.palette.base05
            iconPointSize: Foundations.font.size.m
            visible: MrDrive.state !== "stopped"

            onClicked: MrDrive.trigger([])
        }
    }

    Flickable {
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, Screen.height * 0.6)
        Layout.rightMargin: root.margin
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        contentHeight: folderColumn.implicitHeight
        contentWidth: width
        implicitWidth: folderColumn.implicitWidth
        interactive: contentHeight > height

        ScrollBar.vertical: List.ScrollBar {
        }

        ColumnLayout {
            id: folderColumn

            spacing: root.margin
            width: parent.width

            Repeater {
                model: MrDrive.folders.length

                Rectangle {
                    id: folder

                    required property int index

                    readonly property var modelData: MrDrive.folders[index] ?? {}
                    readonly property var progress: modelData.progress ?? null
                    readonly property var files: progress?.transferring ?? []
                    readonly property bool transferring: progress !== null && (progress.bytes > 0 || files.length > 0)
                    readonly property int conflicts: modelData.conflicts?.length ?? 0

                    Layout.fillWidth: true
                    Layout.preferredHeight: folderLayout.implicitHeight + Foundations.spacing.s * 2

                    border.color: Foundations.palette.base03
                    border.width: 1
                    color: Foundations.palette.base01
                    radius: Foundations.radius.m

                    InteractiveArea {
                        function onClicked(): void {
                            Quickshell.execDetached(["xdg-open", folder.modelData.local]);
                        }

                        disabled: !folder.modelData.local
                    }

                    ColumnLayout {
                        id: folderLayout

                        anchors.fill: parent
                        anchors.margins: Foundations.spacing.s
                        spacing: Foundations.spacing.xxs

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Foundations.spacing.s

                            Icons.MaterialFontIcon {
                                color: root.stateColor(folder.modelData.state)
                                font.pointSize: Foundations.font.size.m
                                text: "folder"
                            }

                            Text.BodyM {
                                Layout.fillWidth: true
                                elide: QQ.Text.ElideRight
                                text: folder.modelData.name
                            }

                            Text.BodyS {
                                color: root.stateColor(folder.modelData.state)
                                text: MrDrive.stateLabels[folder.modelData.state] ?? folder.modelData.state
                            }

                            Buttons.IconButton {
                                buttonColor: "transparent"
                                buttonSize: Foundations.font.size.xl
                                focusColor: "transparent"
                                icon: "sync"
                                iconColor: Foundations.palette.base05
                                iconPointSize: Foundations.font.size.s
                                visible: MrDrive.state !== "stopped"

                                onClicked: MrDrive.trigger([folder.modelData.name])
                            }
                        }

                        LinearProgress {
                            Layout.fillWidth: true
                            Layout.preferredHeight: Foundations.spacing.xs
                            bgColour: Foundations.palette.base03
                            fgColour: Foundations.palette.base0A
                            value: visible ? Math.min(folder.progress.bytes / folder.progress.totalBytes, 1) : 0
                            visible: folder.transferring && folder.progress.totalBytes > 0
                        }

                        Text.BodyS {
                            color: Foundations.palette.base04
                            text: {
                                if (folder.transferring) {
                                    const p = folder.progress;
                                    const amount = p.totalBytes > 0 ? qsTr("%1 / %2").arg(MrDrive.formatBytes(p.bytes)).arg(MrDrive.formatBytes(p.totalBytes)) : MrDrive.formatBytes(p.bytes);
                                    return qsTr("%1 at %2/s").arg(amount).arg(MrDrive.formatBytes(p.speed));
                                }
                                if (folder.modelData.state === "syncing")
                                    return qsTr("Checking for changes");
                                return qsTr("Last sync %1").arg(root.ago(folder.modelData.lastSync ?? "", root.now));
                            }
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Foundations.spacing.xxs
                            visible: folder.files.length > 0

                            Text.BodyS {
                                Layout.fillWidth: true
                                Layout.preferredWidth: 0
                                color: Foundations.palette.base04
                                elide: QQ.Text.ElideMiddle
                                text: folder.files[0] ?? ""
                            }

                            Text.BodyS {
                                color: Foundations.palette.base04
                                text: qsTr("+%1").arg(folder.files.length - 1)
                                visible: folder.files.length > 1
                            }
                        }

                        Text.BodyS {
                            color: Foundations.palette.base0A
                            text: qsTr("Conflict copies: %1").arg(folder.conflicts)
                            visible: folder.conflicts > 0
                        }

                        Text.BodyS {
                            Layout.fillWidth: true
                            color: Foundations.palette.base08
                            text: folder.modelData.message ?? ""
                            visible: text !== ""
                            wrapMode: QQ.Text.WordWrap
                        }
                    }
                }
            }
        }
    }

    Text.BodyS {
        Layout.fillWidth: true
        Layout.rightMargin: root.margin
        color: Foundations.palette.base08
        text: MrDrive.errorMessage
        visible: text !== ""
        wrapMode: QQ.Text.WordWrap
    }
}
