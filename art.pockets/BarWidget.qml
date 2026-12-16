import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "art.pockets"
  implicitWidth: strip.implicitWidth
  implicitHeight: strip.implicitHeight
  property bool opened: false
  property string emptyKey: ""
  readonly property string letters: "qwerasdf"
  readonly property var names: ["temp","web","media","files","scratchpad","games","term","notes"]
  readonly property var counts: names.map(n => {
    const ws = Hyprland.workspaces.values.find(w => w.name === "special:" + n)
    return ws ? ws.toplevels.values.length : 0
  })
  function open() { emptyKey = ""; opened = true }
  function close() { opened = false }
  function togglePanel() { if (opened) close(); else open() }
  function choose(i, send) {
    if (i < 0 || i >= letters.length) return
    const key = letters[i]
    if (!send && !counts[i] && "qwers".includes(key)) {
      if (!opened) open()
      emptyKey = key.toUpperCase()
      return
    }
    close()
    Quickshell.execDetached(["hyprctl","eval","art_pockets('" + key + "'," + (send ? "true" : "false") + ")"])
  }
  Commons.Translations { id: trp; directory: Qt.resolvedUrl("i18n") }
  Grid {
    id: strip
    columns: root.vertical ? 1 : 9
    anchors.centerIn: parent
    WidgetButton {
      id: button
      bar: root.bar
      text: "󰕰"
      tooltipText: trp.t("tip")
      onPressed: root.togglePanel()
    }
    Repeater {
      model: ["󰘓","󰖟","󰎆","󰉋","󰭹","󰊗","󰆍","󰈙"]
      WidgetButton {
        required property int index
        required property string modelData
        readonly property string letter: root.letters[index]
        bar: root.bar
        text: modelData
        horizontalMargin: 5
        opacity: root.counts[index] || tooltipHovered ? 1 : 0.53
        tooltipText: trp.t("shortcut").arg(letter.toUpperCase()).arg(trp.t(letter))
        onPressed: function(mouseButton) {
          if (mouseButton === Qt.LeftButton || mouseButton === Qt.RightButton)
            root.choose(index, mouseButton === Qt.RightButton)
        }
      }
    }
  }
  KeyboardPanel {
    id: panel
    anchorItem: button
    bar: root.bar
    owner: root
    open: root.opened
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(464))
    contentHeight: panel.fittedContentHeight(Style.space(182))
    content: Item {
      anchors.fill: parent
      focus: true
      Keys.onPressed: event => {
        if (event.isAutoRepeat) return
        if (event.key === Qt.Key_Escape) { root.close(); event.accepted = true; return }
        if (event.modifiers & (Qt.MetaModifier | Qt.ControlModifier | Qt.AltModifier)) return
        const c = event.text.toLowerCase()
        if (c.length !== 1) return
        const i = Math.max(root.letters.indexOf(c), "йцукфыва".indexOf(c))
        if (i >= 0) { event.accepted = true; root.choose(i, !!(event.modifiers & Qt.ShiftModifier)) }
      }
      Grid {
        id: grid
        columns: 4
        spacing: Style.space(6)
        width: parent.width
        Repeater {
          model: 8
          Rectangle {
            id: tile
            required property int index
            readonly property int count: root.counts[index]
            width: (grid.width - grid.spacing * 3) / 4
            height: Style.space(72)
            radius: Style.space(8)
            color: Qt.alpha(Commons.Color.accent, mouse.containsMouse ? 0.23 : count ? 0.12 : 0.045)
            border.color: Qt.alpha(Commons.Color.accent, mouse.containsMouse ? 1 : count ? 0.45 : 0.14)
            Text {
              x: Style.space(11); y: Style.space(7)
              textFormat: Text.PlainText
              text: root.letters[tile.index].toUpperCase()
              font.family: Style.font.family
              font.pixelSize: Style.font.subtitle
              font.bold: true
              color: Commons.Color.accent
            }
            Text {
              anchors.right: parent.right
              anchors.margins: Style.space(11)
              y: Style.space(9)
              textFormat: Text.PlainText
              text: tile.count ? Commons.I18n.formatNumber(tile.count) : ""
              color: Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.body
            }
            Text {
              x: Style.space(11); y: Style.space(39)
              width: parent.width - 2*x
              elide: Text.ElideRight
              textFormat: Text.PlainText
              text: trp.t(root.letters[tile.index])
              font.family: Style.font.family
              font.pixelSize: Style.font.body
              color: Commons.Color.popups.text
            }
            MouseArea {
              id: mouse
              anchors.fill: parent
              hoverEnabled: true
              acceptedButtons: Qt.LeftButton | Qt.RightButton
              onClicked: m => root.choose(tile.index, m.button === Qt.RightButton || !!(m.modifiers & Qt.ShiftModifier))
            }
          }
        }
      }
      Text {
        anchors.bottom: parent.bottom
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        textFormat: Text.PlainText
        text: root.emptyKey ? trp.t("empty").arg(root.emptyKey) : trp.t("hint")
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        minimumPixelSize: Style.space(9)
        fontSizeMode: Text.HorizontalFit
        color: Commons.Color.popups.text
        opacity: 0.78
      }
    }
  }
}
