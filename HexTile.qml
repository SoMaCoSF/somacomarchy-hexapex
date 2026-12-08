// Ghost Catalog: SOM-DOC-11163 | somacomarchy.hexapex | SoMaCoSF
import QtQuick
import qs.Commons

// One identity-bearing element as a hex tile (LCARS-HEX
// law: the tile IS the entity). Renders a content-contract
// element: name in the middle, its version or kind under it.
// Clicking the tile selects that direction — the panel
// assembles the element's own pane.
Item {
  id: tile

  property var el: ({})
  signal picked(string elId)

  width: 168
  height: 148

  readonly property string sub: {
    if (!el) return ""
    if (el.version) return "v" + String(el.version)
    return String(el.kind || "")
  }

  Image {
    anchors.fill: parent
    source: "hex.svg"
    opacity: mouse.containsMouse ? 1.0 : 0.72
  }

  Column {
    anchors.centerIn: parent
    width: parent.width - 52
    spacing: 3

    Text {
      width: parent.width
      text: tile.el && tile.el.name ? String(tile.el.name) : ""
      color: Color.foreground
      font.pixelSize: Style.font.body
      font.bold: true
      horizontalAlignment: Text.AlignHCenter
      wrapMode: Text.WordWrap
      maximumLineCount: 2
      elide: Text.ElideRight
    }
    Text {
      width: parent.width
      text: tile.sub
      color: Qt.darker(Color.foreground, 1.55)
      font.pixelSize: Style.font.caption
      horizontalAlignment: Text.AlignHCenter
      elide: Text.ElideRight
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: tile.picked(String(tile.el && tile.el.id
                                  ? tile.el.id : ""))
  }
}
