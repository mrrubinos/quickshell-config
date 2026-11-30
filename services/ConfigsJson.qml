pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property alias commands: commandsAdapter.commands
    property alias sessionCommands: sessionCommandsAdapter.commands
    property alias interactiveCommands: interactiveCommandsAdapter.commands
    property alias excludedDesktops: excludedDesktopsAdapter.excludedApps
    property alias emojis: emojisAdapter.emojis
    property alias binds: bindsAdapter.binds
    property alias mrdriveEnabled: featuresAdapter.mrdrive

    property FileView commandsFile: FileView {
        path: `${Quickshell.shellDir}/commands.json`
        watchChanges: true

        JsonAdapter {
            id: commandsAdapter
            
            property var commands: []
        }
    }
    
    property FileView sessionCommandsFile: FileView {
        path: `${Quickshell.shellDir}/session-commands.json`
        watchChanges: true

        JsonAdapter {
            id: sessionCommandsAdapter

            property var commands: []
        }
    }

    property FileView interactiveCommandsFile: FileView {
        path: `${Quickshell.shellDir}/interactive-commands.json`
        watchChanges: true

        JsonAdapter {
            id: interactiveCommandsAdapter

            property var commands: []
        }
    }

    property FileView excludedDesktopsFile: FileView {
        path: `${Quickshell.shellDir}/excluded-apps.json`
        watchChanges: true


        JsonAdapter {
            id: excludedDesktopsAdapter

            property var excludedApps: []
        }
    }

    property FileView featuresFile: FileView {
        path: `${Quickshell.shellDir}/features.json`
        watchChanges: true

        JsonAdapter {
            id: featuresAdapter

            property bool mrdrive: false
        }
    }

    property FileView emojisFile: FileView {
        path: `${Quickshell.shellDir}/data/emojis.json`
        watchChanges: true

        JsonAdapter {
            id: emojisAdapter

            property var emojis: []
        }
    }

    property FileView bindsFile: FileView {
        path: `${Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config"}/mango/binds.json`
        watchChanges: true

        onFileChanged: reload()

        JsonAdapter {
            id: bindsAdapter

            property var binds: []
        }
    }
}
