import QtQuick
import ".."

// A round icon button with hover + press feedback and a click signal.
Rectangle {
  id: btn
  property string icon: ""
  property string label: ""
  property color tint: FurinaTheme.accent
  property int size: 34
  signal clicked()

  implicitWidth: size
  implicitHeight: size
  radius: size / 2
  color: ma.containsMouse ? Qt.rgba(tint.r, tint.g, tint.b, 0.22) : FurinaTheme.overlayBg
  border.color: ma.containsMouse ? tint : FurinaTheme.borderSoft
  border.width: 1

  Behavior on color { ColorAnimation { duration: FurinaTheme.animMs } }
  Behavior on border.color { ColorAnimation { duration: FurinaTheme.animMs } }

  Text {
    anchors.centerIn: parent
    text: btn.icon
    color: ma.containsMouse ? FurinaTheme.pearlWhite : btn.tint
    font.family: FurinaTheme.iconFont
    font.pixelSize: size * 0.44
    Behavior on color { ColorAnimation { duration: FurinaTheme.animMs } }
  }

  MouseArea {
    id: ma
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: btn.clicked()
  }
}
