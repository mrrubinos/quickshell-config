pragma ComponentBehavior: Bound

import qs.services
import qs.ds
import qs.ds.buttons as Buttons
import qs.ds.progress
import qs.ds.text as Text
import qs.ds.icons as Icons
import QtQuick
import QtQuick as QQ
import QtQuick.Layouts

ColumnLayout {
    id: root

    property int margin: Foundations.spacing.xxs

    function stateColor(state: string): color {
        if (["needs-auth", "needs-resync", "failed"].includes(state))
            return Foundations.palette.base08;
        if (state === "syncing")
            return Foundations.palette.base0A;
        if (state === "idle")
            return Foundations.palette.base0B;
        return Foundations.palette.base04;
    }

    function ago(time: string): string {
        if (!time)
            return qsTr("never");
        const seconds = Math.max(0, Math.round((Date.now() - Date.parse(time)) / 1000));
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

    Repeater {
        model: MrDrive.folders

        Rectangle {
            id: folder

            required property var modelData

            readonly property var progress: modelData.progress ?? null
            readonly property int conflicts: modelData.conflicts?.length ?? 0

            Layout.fillWidth: true
            Layout.preferredHeight: folderLayout.implicitHeight + Foundations.spacing.s * 2
            Layout.rightMargin: root.margin

            border.color: Foundations.palette.base03
            border.width: 1
            color: Foundations.palette.base01
            radius: Foundations.radius.m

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
                        text: folder.modelData.state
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
                    value: folder.progress && folder.progress.totalBytes > 0 ? folder.progress.bytes / folder.progress.totalBytes : 0
                    visible: folder.progress !== null
                }

                Text.BodyS {
                    color: Foundations.palette.base04
                    text: folder.progress ? qsTr("%1 / %2 at %3/s").arg(MrDrive.formatBytes(folder.progress.bytes)).arg(MrDrive.formatBytes(folder.progress.totalBytes)).arg(MrDrive.formatBytes(folder.progress.speed)) : qsTr("Last sync %1").arg(root.ago(folder.modelData.lastSync ?? ""))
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

    Text.BodyS {
        Layout.fillWidth: true
        Layout.rightMargin: root.margin
        color: Foundations.palette.base08
        text: MrDrive.errorMessage
        visible: text !== ""
        wrapMode: QQ.Text.WordWrap
    }
}
