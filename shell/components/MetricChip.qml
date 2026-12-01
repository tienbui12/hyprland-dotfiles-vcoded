import QtQuick
import ".."

// A compact pill showing an icon + a small live value (CPU/RAM/temp/etc.).
Rectangle {
  id: chip
  property string icon: ""
  property string text: ""
  property color tint: FurinaTheme.accent

  implicitWidth: row.implicitWidth + 16
  implicitHeight: 26
  radius: height / 2
  color: FurinaTheme.overlayBg
  border.color: Qt.rgba(tint.r, tint.g, tint.b, 0.35)
  border.width: 1

  Row {
    id: row
    anchors.centerIn: parent
    spacing: 6
    Text {
      text: chip.icon
      color: chip.tint
      font.family: FurinaTheme.iconFont
      font.pixelSize: 13
      anchors.verticalCenter: parent.verticalCenter
    }
    Text {
      text: chip.text
      color: FurinaTheme.textPrimary
      font.family: FurinaTheme.uiFont
      font.pixelSize: 12
      anchors.verticalCenter: parent.verticalCenter
    }
  }
}
