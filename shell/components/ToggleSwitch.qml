import QtQuick
import ".."

// A themed on/off switch.
Rectangle {
  id: sw
  property bool checked: false
  property color tint: FurinaTheme.accent
  signal toggled()

  implicitWidth: 44
  implicitHeight: 24
  radius: height / 2
  color: checked ? Qt.rgba(tint.r, tint.g, tint.b, 0.55) : FurinaTheme.overlayBg
  border.color: checked ? tint : FurinaTheme.borderSoft
  border.width: 1
  Behavior on color { ColorAnimation { duration: FurinaTheme.animMs } }

  Rectangle {
    width: 18
    height: 18
    radius: 9
    y: 3
    x: sw.checked ? sw.width - width - 3 : 3
    color: FurinaTheme.pearlWhite
    Behavior on x { NumberAnimation { duration: FurinaTheme.animMs; easing.type: Easing.OutCubic } }
  }

  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    onClicked: { sw.checked = !sw.checked; sw.toggled(); }
  }
}
