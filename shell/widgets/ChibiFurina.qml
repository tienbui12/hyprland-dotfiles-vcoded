import QtQuick
import Quickshell
import Quickshell.Wayland
import ".."

// Furina chibi companion: a small decorative character that sits in a corner.
// Draggable, never blocks the panel, with a gentle idle bob and click sparkle.
PanelWindow {
  id: chibi
  anchors { bottom: true; right: true }
  margins { bottom: 16; right: 16 }
  implicitWidth: 110
  implicitHeight: 130
  color: "transparent"
  visible: true

  WlrLayershell.namespace: "furina-chibi"
  WlrLayershell.layer: WlrLayer.Bottom   // stays behind windows, never obstructs

  property bool enabled: true

  Item {
    id: sprite
    anchors.horizontalCenter: parent.horizontalCenter
    anchors.bottom: parent.bottom
    width: 100
    height: 120

    // Idle bob
    SequentialAnimation on anchors.bottomMargin {
      running: chibi.enabled
      loops: Animation.Infinite
      NumberAnimation { from: 0; to: 8; duration: 1400; easing.type: Easing.InOutSine }
      NumberAnimation { from: 8; to: 0; duration: 1400; easing.type: Easing.InOutSine }
    }

    // Body (chibi silhouette)
    Rectangle {
      id: body
      anchors.bottom: parent.bottom
      anchors.horizontalCenter: parent.horizontalCenter
      width: 64
      height: 58
      radius: 26
      color: FurinaTheme.midnight
      border.color: FurinaTheme.furinaBlue
      border.width: 2
    }
    // Head
    Rectangle {
      id: head
      anchors.bottom: body.top
      anchors.bottomMargin: -6
      anchors.horizontalCenter: parent.horizontalCenter
      width: 62
      height: 58
      radius: 31
      color: FurinaTheme.pearlWhite
      border.color: FurinaTheme.furinaBlue
      border.width: 2

      // Eyes
      Rectangle { width: 7; height: 9; radius: 3.5; color: FurinaTheme.deepOcean; x: 16; y: 26 }
      Rectangle { width: 7; height: 9; radius: 3.5; color: FurinaTheme.deepOcean; x: 39; y: 26 }
      // Blush
      Rectangle { width: 10; height: 5; radius: 2.5; color: FurinaTheme.softPink; opacity: 0.8; x: 11; y: 36 }
      Rectangle { width: 10; height: 5; radius: 2.5; color: FurinaTheme.softPink; opacity: 0.8; x: 41; y: 36 }
      // Smile
      Rectangle { width: 12; height: 6; radius: 3; color: "transparent"; border.color: FurinaTheme.deepOcean; border.width: 2; x: 25; y: 34 }
      // Hair tuft
      Rectangle { width: 8; height: 16; radius: 4; color: FurinaTheme.furinaBlue; x: 27; y: -10; rotation: 12 }
    }

    // Click sparkle
    Rectangle {
      id: sparkle
      width: 18
      height: 18
      radius: 9
      color: FurinaTheme.champagne
      opacity: 0
      anchors.centerIn: head
      SequentialAnimation {
        id: sparkleAnim
        NumberAnimation { target: sparkle; property: "opacity"; from: 0; to: 1; duration: 120 }
        NumberAnimation { target: sparkle; property: "opacity"; from: 1; to: 0; duration: 420 }
      }
    }

    MouseArea {
      anchors.fill: parent
      cursorShape: Qt.PointingHandCursor
      onClicked: sparkleAnim.restart()
      drag.target: sprite
      drag.axis: Drag.XAndYAxis
    }
  }
}
