import QtQuick

// somacomarchy.hexapex service: the panel's shell presence.
//
// Mounted at startup (manifest keepLoaded: true) so the
// panel's IPC target exists. Runs NO timer and NO probe on
// its own: probing happens only while a surface is looking
// (the open panel, the bar widget at its own cadence). The
// service holds the settings mirror and offers refresh() to
// anything the host lets look it up.
Item {
  id: root
  visible: false

  property var settings: ({})

  Probe {
    id: probe
    active: false
  }

  readonly property var status: probe.status

  function refresh() {
    probe.refresh()
  }
}
