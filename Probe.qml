import QtQuick
import Quickshell.Io

// Shared state probe for somacomarchy.hexapex.
//
// Runs bin/hexapex-probe and parses its single JSON status
// object: the content contract (facts + the full records), the
// latest standup statement, and this panel's persisted
// settings. The QML never invents state — a field the probe
// could not read stays null and the surface says so.
//
// Polling discipline: the timer runs ONLY while `active` is
// true (the panel binds it to its window's visibility, the bar
// widget to its own longer cadence). Nothing polls in the
// background when the panel is closed.
Item {
  id: root
  visible: false

  property bool active: false
  property int intervalSec: 15

  property var status: null
  property string error: ""

  readonly property string pluginDir: {
    var url = String(Qt.resolvedUrl("."))
    return url.replace(/^file:\/\//, "")
  }
  readonly property string probePath: pluginDir + "bin/hexapex-probe"

  Process {
    id: probeProcess
    running: false
    command: [root.probePath]

    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.apply(text)
    }
  }

  Timer {
    interval: Math.max(15, root.intervalSec) * 1000
    running: root.active
    repeat: true
    onTriggered: root.refresh()
  }

  onActiveChanged: {
    if (active) refresh()
  }

  function refresh() {
    if (!probeProcess.running) probeProcess.running = true
  }

  function apply(output) {
    var parsed = null
    try {
      parsed = JSON.parse(String(output || ""))
    } catch (e) {
      parsed = null
    }
    if (!parsed || typeof parsed !== "object") {
      root.error = "probe returned no readable status"
      root.status = null
      return
    }
    root.status = parsed
    root.error = parsed.error || ""
  }

  readonly property var content: status && status.content
    ? status.content : null
  readonly property var contentData: content && content.data
    ? content.data : null
  readonly property var standup: status && status.standup
    ? status.standup : null
  readonly property var settings: status && status.settings
    ? status.settings : null
  readonly property string activeTab: settings && settings.activeTab
    ? String(settings.activeTab) : "navigate"
  readonly property var savedPath: settings
    && Array.isArray(settings.path) && settings.path.length
    ? settings.path : ["stack"]
}
