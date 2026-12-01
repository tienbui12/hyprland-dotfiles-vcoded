import QtQuick
import QtQuick.Layouts
import Quickshell.Hyprland
import ".."

// Workspace indicators with smooth active highlight.
Row {
  id: ws
  spacing: 6

  Repeater {
    model: 10
    delegate: Rectangle {
      id: dot
      property int wsId: index + 1
      property bool active: Hyprland.focusedWorkspace && Hyprland.focusedWorkspace.id === wsId
      property bool occupied: Hyprland.workspaces.values.some(w => w.id === wsId && w.windows > 0)

      width: active ? 26 : 10
      height: 10
      radius: 5
      color: active ? FurinaTheme.accent
                    : (occupied ? FurinaTheme.borderSoft : FurinaTheme.overlayBg)
      border.color: active ? FurinaTheme.champagne : "transparent"
      border.width: active ? 1 : 0

      Behavior on width { NumberAnimation { duration: FurinaTheme.animMs; easing.type: Easing.OutCubic } }
      Behavior on color { ColorAnimation { duration: FurinaTheme.animMs } }

      MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: Hyprland.dispatch("workspace " + dot.wsId)
      }
    }
  }
}
