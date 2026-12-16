import QtQuick
import Quickshell
import Quickshell.Hyprland

// Import the directory with import "./pockets" as Pockets
Item {
    id: root
    property color foreground: "#dedede"
    property color accent: "#edc888"
    property int cellSize: 24
    property bool vertical: false
    property bool icons: true
    property string fontFamily: "monospace"
    property bool omarchy: false
    property string command: Quickshell.env("HOME") + "/.config/pockets/pockets"
    readonly property string keys: "qwerasdf"
    readonly property var names: ["temp","web","media","files","scratchpad","games","term","notes"]
    readonly property var glyphs: ["󰘓","󰖟","󰎆","󰉋","󰭹","󰊗","󰆍","󰈙"]
    implicitWidth: cellSize * (vertical ? 1 : 9)
    implicitHeight: cellSize * (vertical ? 9 : 1)
    function run(i,send) {
        if (i < 0) {
            Quickshell.execDetached(omarchy ? ["omarchy-shell","shell","toggle","art.pockets"] : [command])
            return
        }
        const k = keys[i]
        if (omarchy) Quickshell.execDetached(["hyprctl","eval","art_pockets('" + k + "'," + (send ? "true" : "false") + ")"])
        else Quickshell.execDetached(send ? [command,k,"send"] : [command,k])
    }
    Grid {
        columns: root.vertical ? 1 : 9
        Repeater {
            model: 9
            Rectangle {
                id: cell
                required property int index
                readonly property int slot: index - 1
                readonly property var ws: slot < 0 ? null : Hyprland.workspaces.values.find(w => w.name === "special:" + root.names[slot]) || null
                width: root.cellSize
                height: root.cellSize
                radius: 5
                color: area.containsMouse ? Qt.alpha(root.accent,0.17) : "transparent"
                Text {
                    anchors.centerIn: parent
                    textFormat: Text.PlainText
                    font.family: root.fontFamily
                    font.pixelSize: Math.round(root.cellSize * 0.57)
                    text: cell.slot < 0 ? (root.icons ? "󰕰" : "+") : root.icons ? root.glyphs[cell.slot] : root.keys[cell.slot].toUpperCase()
                    color: area.containsMouse ? root.accent : root.foreground
                    opacity: cell.slot < 0 || area.containsMouse || (cell.ws && cell.ws.toplevels.values.length > 0) ? 1 : 0.5
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: m => root.run(cell.slot,m.button === Qt.RightButton)
                }
            }
        }
    }
}
