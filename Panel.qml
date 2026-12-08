// Ghost Catalog: SOM-DOC-11163 | somacomarchy.hexapex | SoMaCoSF
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons

// somacomarchy.hexapex panel: Hexapex — documentation
// crossed with the infographic (founder directive,
// 2026-12-08). The architecture plate IS the interface:
// panes and elements are data (the hexapex.content/1
// contract in this repo, canonical), and clicking a hex
// tile selects that direction — the tile's own pane
// assembles. The same records render on the web at
// somacomarchy.somacosf.com/hexapex.
//
// Seats (Panel Standard B1/B2):
//   Navigate — the pane walker over the contract records.
//              Controls: tiles, breadcrumb, record door.
//              Records: none written. State: the path.
//   Standup  — the SOM-DOC-11143 statement: content sha,
//              element count, version, checked per firing.
//              Controls: Fire. Records: kind `standup` in
//              imbuuid-mem when the surface is present.
//   Update   — the SOM-DOC-11016 contract seat: check in
//              plain words, one Update button, one verdict.
//              Content edits ride the same pull as code.
//   Docs     — this tree's README and the contract spec.
//
// Probing happens only while the window is visible; the
// panel closes and probing stops — no daemon, no heartbeat.
// Destructive actions: none (the update apply snapshots
// first and pulls fast-forward only). The panel carries
// the clean marker under the panel-language law.
//
// Settings are panel controls persisted by bin/hexapex-state:
// the active tab and the walker path (the panel reopens as
// it was left, B5). No file editing, ever.
Item {
  id: root

  property var shell: null
  property bool closingFromHost: false

  readonly property bool opened: window.visible

  readonly property string pluginDir: {
    var url = String(Qt.resolvedUrl("."))
    return url.replace(/^file:\/\//, "")
  }
  readonly property string statePath: pluginDir + "bin/hexapex-state"
  readonly property string checkPath: pluginDir + "bin/hexapex-update-check"
  readonly property string updatePath: pluginDir + "bin/hexapex-update"
  readonly property string standupPath: pluginDir + "bin/hexapex-standup"
  readonly property string docsPath: pluginDir + "bin/hexapex-docs"

  readonly property var tabIds: ["navigate", "standup", "update", "docs"]
  readonly property var tabNames: {
    "navigate": "Navigate", "standup": "Standup",
    "update": "Update", "docs": "Docs"
  }

  property bool settingsLoaded: false
  property string activeTab: "navigate"
  property bool expanded: false
  property var path: ["stack"]

  property var updateCheck: null
  property bool checking: false
  property bool updating: false
  property string lastVerdict: ""
  property string docsName: "readme"
  property string docsText: ""

  function open(payloadJson) {
    window.visible = true
  }

  function close() {
    closingFromHost = true
    window.visible = false
    closingFromHost = false
  }

  function requestClose() {
    if (shell && typeof shell.hide === "function")
      shell.hide("somacomarchy.hexapex")
    else window.visible = false
  }

  // ---- the walker -------------------------------------------------

  readonly property var byId: {
    var map = {}
    if (probe.contentData && probe.contentData.elements) {
      var els = probe.contentData.elements
      for (var i = 0; i < els.length; i++) map[els[i].id] = els[i]
    }
    return map
  }

  readonly property var current: {
    var id = path.length ? path[path.length - 1] : "stack"
    return byId[id] || null
  }

  readonly property var currentChildren: {
    var out = []
    if (current && current.children) {
      for (var i = 0; i < current.children.length; i++) {
        var child = byId[current.children[i]]
        if (child) out.push(child)
      }
    }
    return out
  }

  function navigate(elId) {
    if (!byId[elId]) return
    path = path.concat([elId])
    persistPath()
  }

  function goTo(index) {
    path = path.slice(0, index + 1)
    persistPath()
  }

  function persistPath() {
    stateProcess.command = [statePath, "set", "path", path.join("/")]
    stateProcess.running = true
  }

  function persistTab() {
    stateProcess.command = [statePath, "set", "activeTab", activeTab]
    stateProcess.running = true
  }

  function setTab(tabId) {
    activeTab = tabId
    persistTab()
  }

  function openRecord() {
    var rec = current && current.record ? String(current.record) : ""
    if (!rec) return
    var url = rec.indexOf("http") === 0
      ? rec : "https://somacomarchy.somacosf.com" + rec
    Qt.openUrlExternally(url)
  }

  function applySettings() {
    if (settingsLoaded || !probe.settings) return
    settingsLoaded = true
    if (probe.settings.activeTab
        && tabIds.indexOf(String(probe.settings.activeTab)) >= 0)
      activeTab = String(probe.settings.activeTab)
    var saved = probe.savedPath
    var ok = saved.length > 0
    for (var i = 0; i < saved.length; i++)
      if (!byId[String(saved[i])]) ok = false
    if (ok && probe.contentData) path = saved.slice()
  }

  Probe {
    id: probe
    active: window.visible
    intervalSec: 15
    onStatusChanged: root.applySettings()
  }

  Process {
    id: stateProcess
    running: false
    stdout: StdioCollector { waitForEnd: true }
  }

  Process {
    id: checkProcess
    running: false
    command: [root.checkPath]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        root.checking = false
        try {
          root.updateCheck = JSON.parse(String(text || ""))
        } catch (e) {
          root.updateCheck = null
        }
      }
    }
  }

  Process {
    id: updateProcess
    running: false
    command: [root.updatePath]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        root.updating = false
        var lines = String(text || "").split("\n")
        var verdict = ""
        for (var i = lines.length - 1; i >= 0; i--) {
          if (lines[i].indexOf("verdict:") === 0) {
            verdict = lines[i].substring("verdict:".length).trim()
            break
          }
        }
        root.lastVerdict = verdict !== ""
          ? verdict : "the update ended without a verdict"
        root.runCheck()
        probe.refresh()
      }
    }
  }

  Process {
    id: standupProcess
    running: false
    command: [root.standupPath, "fire", "panel"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: probe.refresh()
    }
  }

  Process {
    id: docsProcess
    running: false
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.docsText = String(text || "")
    }
  }

  function runCheck() {
    if (checkProcess.running) return
    checking = true
    checkProcess.running = true
  }

  function runUpdate() {
    if (updateProcess.running) return
    updating = true
    updateProcess.running = true
  }

  function loadDocs(name) {
    docsName = name
    docsProcess.command = [docsPath, name]
    docsProcess.running = true
  }

  FloatingWindow {
    id: window
    title: "Hexapex"
    color: Color.popups.background
    implicitWidth: Math.min(root.expanded ? 980 : 760,
      Screen.width > 0 ? Screen.width - 40 : 760)
    implicitHeight: Math.min(root.expanded ? 960 : 780,
      Screen.height > 0 ? Screen.height - 60 : 780)
    visible: false

    onVisibleChanged: {
      if (!visible && !root.closingFromHost) root.requestClose()
      if (visible && root.docsText === "") root.loadDocs("readme")
    }

    Rectangle {
      anchors.fill: parent
      color: Color.popups.background
      radius: Style.cornerRadius

      ColumnLayout {
        anchors.fill: parent
        anchors.margins: Style.space(16)
        spacing: Style.space(10)

        // ---- header + tab bar ------------------------------------
        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(8)

          Text {
            text: "⬡"
            color: Color.accent
            font.pixelSize: Style.font.title || Style.font.body
          }
          ColumnLayout {
            spacing: 0
            Text {
              text: "Hexapex"
              color: Color.foreground
              font.pixelSize: Style.font.title || Style.font.body
              font.bold: true
            }
            Text {
              text: "documentation × infographic — the plate is the interface · SOM-DOC-11163"
              color: Qt.darker(Color.foreground, 1.55)
              font.pixelSize: Style.font.caption
            }
          }
          Item { Layout.fillWidth: true }
          Button {
            text: root.expanded ? "Shrink" : "Expand"
            onClicked: root.expanded = !root.expanded
          }
          Button {
            text: "Close"
            onClicked: root.requestClose()
          }
        }

        Row {
          spacing: Style.space(4)
          Repeater {
            model: root.tabIds
            Button {
              required property var modelData
              text: root.tabNames[modelData]
              font.bold: root.activeTab === modelData
              onClicked: root.setTab(modelData)
            }
          }
        }

        Rectangle {
          Layout.fillWidth: true
          height: 1
          color: Qt.darker(Color.foreground, 2.6)
        }

        // ---- NAVIGATE ---------------------------------------------
        ColumnLayout {
          visible: root.activeTab === "navigate"
          Layout.fillWidth: true
          Layout.fillHeight: true
          spacing: Style.space(10)

          // breadcrumb: the path taken, each segment walks back
          Flow {
            Layout.fillWidth: true
            spacing: Style.space(4)
            Repeater {
              model: root.path
              Row {
                required property int index
                required property var modelData
                spacing: Style.space(4)
                Text {
                  visible: index > 0
                  text: "›"
                  color: Qt.darker(Color.foreground, 1.8)
                  font.pixelSize: Style.font.body
                }
                Button {
                  text: root.byId[modelData]
                    ? String(root.byId[modelData].name) : modelData
                  font.bold: index === root.path.length - 1
                  onClicked: root.goTo(index)
                }
              }
            }
          }

          // the pane itself
          ColumnLayout {
            spacing: Style.space(4)
            Text {
              text: root.current ? String(root.current.eyebrow || "")
                                  : "the contract is not readable"
              color: Qt.darker(Color.foreground, 1.55)
              font.pixelSize: Style.font.caption
            }
            Text {
              text: root.current ? String(root.current.name || "") : ""
              color: Color.foreground
              font.pixelSize: Style.font.title || Style.font.body
              font.bold: true
            }
            Text {
              Layout.fillWidth: true
              text: root.current ? String(root.current.gloss || "") : ""
              color: Color.foreground
              font.pixelSize: Style.font.body
              wrapMode: Text.WordWrap
            }
            Text {
              Layout.fillWidth: true
              visible: root.current && !!root.current.body
              text: root.current && root.current.body
                    ? String(root.current.body) : ""
              color: Qt.darker(Color.foreground, 1.35)
              font.pixelSize: Style.font.body
              wrapMode: Text.WordWrap
            }
          }

          // facts
          ColumnLayout {
            spacing: Style.space(2)
            Repeater {
              model: root.current && root.current.facts
                     ? root.current.facts : []
              RowLayout {
                required property var modelData
                spacing: Style.space(10)
                Text {
                  text: String(modelData.k || "")
                  color: Qt.darker(Color.foreground, 1.55)
                  font.pixelSize: Style.font.caption
                  Layout.preferredWidth: 110
                }
                Text {
                  text: String(modelData.v || "")
                  color: Color.foreground
                  font.pixelSize: Style.font.caption
                  wrapMode: Text.WordWrap
                  Layout.fillWidth: true
                }
              }
            }
          }

          Row {
            spacing: Style.space(8)
            Button {
              visible: root.current && !!root.current.record
              text: "Open the record ↗"
              onClicked: root.openRecord()
            }
            Text {
              visible: root.currentChildren.length === 0
              text: "end of this direction — the record is the next step"
              color: Qt.darker(Color.foreground, 1.55)
              font.pixelSize: Style.font.caption
              anchors.verticalCenter: parent.verticalCenter
            }
          }

          // directions: the children, as hex tiles
          Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: tileFlow.implicitHeight
            clip: true
            Flow {
              id: tileFlow
              width: parent.width
              spacing: Style.space(8)
              Repeater {
                model: root.currentChildren
                HexTile {
                  required property var modelData
                  el: modelData
                  onPicked: function (elId) { root.navigate(elId) }
                }
              }
            }
          }
        }

        // ---- STANDUP ----------------------------------------------
        ColumnLayout {
          visible: root.activeTab === "standup"
          Layout.fillWidth: true
          Layout.fillHeight: true
          spacing: Style.space(8)

          Text {
            Layout.fillWidth: true
            text: "What changed across the last restart or update, stated per element — never graded in aggregate (SOM-DOC-11143)."
            color: Color.foreground
            font.pixelSize: Style.font.body
            wrapMode: Text.WordWrap
          }
          Text {
            Layout.fillWidth: true
            text: probe.standup ? String(probe.standup.summary)
                                : "no statement has fired yet"
            color: Color.foreground
            font.pixelSize: Style.font.body
            wrapMode: Text.WordWrap
          }
          ColumnLayout {
            spacing: Style.space(2)
            Repeater {
              model: probe.standup && probe.standup.checks
                     ? probe.standup.checks : []
              RowLayout {
                required property var modelData
                spacing: Style.space(10)
                Text {
                  text: String(modelData.element || "")
                  color: Qt.darker(Color.foreground, 1.55)
                  font.pixelSize: Style.font.caption
                  Layout.preferredWidth: 110
                }
                Text {
                  text: String(modelData.verdict || "")
                  color: Color.foreground
                  font.pixelSize: Style.font.caption
                }
              }
            }
          }
          Row {
            spacing: Style.space(8)
            Button {
              text: "Fire a standup"
              onClicked: standupProcess.running = true
            }
          }
          Item { Layout.fillHeight: true }
        }

        // ---- UPDATE ------------------------------------------------
        ColumnLayout {
          visible: root.activeTab === "update"
          Layout.fillWidth: true
          Layout.fillHeight: true
          spacing: Style.space(8)

          Text {
            Layout.fillWidth: true
            text: "Iteration is this seat: edit the records in the repo, push, press Update. The panel pulls, the standup states what changed. Content and code ride the same pull."
            color: Color.foreground
            font.pixelSize: Style.font.body
            wrapMode: Text.WordWrap
          }
          Text {
            Layout.fillWidth: true
            text: {
              if (root.checking) return "checking…"
              if (!root.updateCheck) return "not checked yet"
              var c = root.updateCheck.components[0]
              var s = "state: " + root.updateCheck.state
                + " · installed " + (c.current.version || "?")
                + " · upstream " + (c.upstream.version || "—")
              if (c.reason) s += " · " + c.reason
              return s
            }
            color: Color.foreground
            font.pixelSize: Style.font.body
            wrapMode: Text.WordWrap
          }
          Row {
            spacing: Style.space(8)
            Button {
              text: "Check for updates"
              enabled: !root.checking
              onClicked: root.runCheck()
            }
            Button {
              text: "Update"
              enabled: root.updateCheck
                && root.updateCheck.state === "available"
                && !root.updating
              onClicked: root.runUpdate()
            }
          }
          Text {
            Layout.fillWidth: true
            visible: root.lastVerdict !== ""
            text: "verdict: " + root.lastVerdict
            color: Color.foreground
            font.pixelSize: Style.font.body
            wrapMode: Text.WordWrap
          }
          Item { Layout.fillHeight: true }
        }

        // ---- DOCS ---------------------------------------------------
        ColumnLayout {
          visible: root.activeTab === "docs"
          Layout.fillWidth: true
          Layout.fillHeight: true
          spacing: Style.space(8)

          Row {
            spacing: Style.space(8)
            Button {
              text: "Readme"
              font.bold: root.docsName === "readme"
              onClicked: root.loadDocs("readme")
            }
            Button {
              text: "The content contract"
              font.bold: root.docsName === "contract"
              onClicked: root.loadDocs("contract")
            }
          }
          Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: docsLabel.implicitHeight
            clip: true
            Text {
              id: docsLabel
              width: parent.width
              text: root.docsText
              color: Color.foreground
              font.pixelSize: Style.font.caption
              wrapMode: Text.WordWrap
            }
          }
        }
      }
    }
  }
}
