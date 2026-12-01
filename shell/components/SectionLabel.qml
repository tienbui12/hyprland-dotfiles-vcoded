import QtQuick
import ".."

// Small uppercase section heading with a gold accent bar.
Row {
  property string text: ""
  spacing: 8
  Rectangle {
    width: 3
    height: label.implicitHeight
    radius: 2
    color: FurinaTheme.accentWarm
    anchors.verticalCenter: parent.verticalCenter
  }
  Text {
    id: label
    text: parent.text
    color: FurinaTheme.textDim
    font.family: FurinaTheme.uiFont
    font.pixelSize: 11
    font.letterSpacing: 1.2
    font.capitalization: Font.AllUppercase
    anchors.verticalCenter: parent.verticalCenter
  }
}
