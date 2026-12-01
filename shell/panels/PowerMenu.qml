import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."

// Power menu: lock, logout, suspend, reboot, shutdown.
PanelWindow {
  id: power
  anchors { top: true; right: true }
  margins { top: 60; right: 12 }
  implicitWidth: 300
  implicitHeight: contentCol.implicitHeight + FurinaTheme.pad * 2 + 16
  color: "transparent"
  visible: false

  WlrLayershell.namespace: "furina-powermenu"
  WlrLayershell.layer: WlrLayer.Top

  property bool shown: false
  function toggle() { power.shown = !power.shown; power.visible = power.shown; }

  Connections {
    target: Quickshell
    function onIpcRequested(name, args) {
      if (name === "powermenu" && args[0] === "toggle") power.toggle();
    }
  }

  Rectangle {
    anchors.fill: parent
    radius: FurinaTheme.radius
    color: FurinaTheme.panelBg
    border.color: FurinaTheme.accentWarm
    border.width: 1
    opacity: power.shown ? 1 : 0
    scale: power.shown ? 1 : 0.96
    Behavior on opacity { NumberAnimation { duration: FurinaTheme.animMs } }
    Behavior on scale { NumberAnimation { duration: FurinaTheme.animMs; easing.type: Easing.OutCubic } }
  }

  Column {
    id: contentCol
    anchors.fill: parent
    anchors.margins: FurinaTheme.pad + 6
    spacing: 10
    SectionLabel { text: "Power" }

    Grid {
      columns: 2
      spacing: 10
      width: parent.width
      Repeater {
        model: [
          { icon: "\uF023", label: "Lock", cmd: "loginctl lock-session", tint: FurinaTheme.furinaBlue },
          { icon: "\uF08B", label: "Log Out", cmd: "hyprctl dispatch exit", tint: FurinaTheme.lavender },
          { icon: "\uF186", label: "Suspend", cmd: "systemctl suspend", tint: FurinaTheme.softCyan },
          { icon: "\uF01F", label: "Reboot", cmd: "systemctl reboot", tint: FurinaTheme.champagne },
          { icon: "\uF011", label: "Shutdown", cmd: "systemctl poweroff", tint: FurinaTheme.softPink }
        ]
        delegate: Rectangle {
          width: (power.width - FurinaTheme.pad * 2 - 12 - 10) / 2
          height: 52
          radius: FurinaTheme.radiusSm
          color: ma.containsMouse ? Qt.rgba(modelData.tint.r, modelData.tint.g, modelData.tint.b, 0.18) : FurinaTheme.overlayBg
          border.color: modelData.tint
          border.width: 1
          Column {
            anchors.centerIn: parent
            spacing: 4
            Text { text: modelData.icon; color: modelData.tint; font.family: FurinaTheme.iconFont; font.pixelSize: 18; anchors.horizontalCenter: parent.horizontalCenter }
            Text { text: modelData.label; color: FurinaTheme.textPrimary; font.family: FurinaTheme.uiFont; font.pixelSize: 11; anchors.horizontalCenter: parent.horizontalCenter }
          }
          MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Hyprland.dispatch("exec " + modelData.cmd) }
        }
      }
    }
  }
}
