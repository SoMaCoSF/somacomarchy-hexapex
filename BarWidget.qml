// Ghost Catalog: SOM-DOC-11163 | somacomarchy.hexapex | SoMaCoSF
import QtQuick
import Quickshell
import qs.Commons
import qs.Ui

// somacomarchy.hexapex bar widget: one glanceable line.
//
//   calm    -> dimmed hexagon + "hexapex · <the pane the
//              operator last stood on>"
//   unknown -> "hexapex …" until the first probe lands
//
// No attention state exists in v1: the panel holds no serve
// and watches nothing, so the widget never spends gold.
// Left click summons/hides the panel through the shell's
// documented IPC (omarchy-shell shell toggle <id>). Right
// click re-probes immediately. The widget runs its own Probe
// at the fleet's bar cadence; nothing else in this plugin
// polls in the background.
BarWidget {
  id: root
  moduleName: "somacomarchy.hexapex"

  readonly property int refreshIntervalSec: Number(setting("refreshIntervalSec", 120))

  Probe {
    id: probe
    active: true
    intervalSec: Math.max(root.refreshIntervalSec, 30)
  }

  readonly property string label: {
    if (!probe.status || !probe.contentData) return "hexapex …"
    var path = probe.savedPath
    var byId = {}
    var els = probe.contentData.elements || []
    for (var i = 0; i < els.length; i++) byId[els[i].id] = els[i]
    var cur = byId[path[path.length - 1]]
    return "hexapex · " + (cur ? String(cur.name) : "The Stack")
  }

  visible: true
  implicitWidth: row.implicitWidth + Style.space(14)
  implicitHeight: barSize

  Row {
    id: row
    anchors.centerIn: parent
    spacing: Style.space(6)

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: "⬡"
      color: Qt.darker(root.bar.barForeground, 1.6)
      font.family: root.bar.fontFamily
      font.pixelSize: Style.font.caption
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      text: root.label
      color: Qt.darker(root.bar.barForeground, 1.45)
      font.family: root.bar.fontFamily
      font.pixelSize: Style.font.body
    }
  }

  MouseArea {
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: function (mouse) {
      if (mouse.button === Qt.RightButton) {
        probe.refresh()
      } else {
        Quickshell.execDetached(["omarchy-shell", "shell", "toggle",
                                 "somacomarchy.hexapex", "{}"])
      }
    }
  }
}
