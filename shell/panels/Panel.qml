import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import ".."

// Main Furina status panel. Floating, translucent, rounded, adaptive.
PanelWindow {
  id: panel

  anchors {
    top: true
    left: true
    right: true
  }
  margins { top: 8; left: 12; right: 12 }
  implicitHeight: 46
  color: "transparent"

  WlrLayershell.namespace: "furina-panel"
  exclusionMode: ExclusionMode.Auto

  // Adaptive: hide center clock on very narrow screens.
  readonly property bool compact: panel.width < 1280

  Rectangle {
    anchors.fill: parent
    radius: FurinaTheme.radius
    color: FurinaTheme.panelBg
    border.color: FurinaTheme.borderSoft
    border.width: 1
  }

  RowLayout {
    anchors.fill: parent
    anchors.leftMargin: 10
    anchors.rightMargin: 10
    spacing: FurinaTheme.gap

    // ---- LEFT ----
    RoundButton {
      icon: "\uF015"            // placeholder: home/launcher glyph (Nerd Font)
      tint: FurinaTheme.accentWarm
      size: 32
      onClicked: Hyprland.dispatch("exec rofi -show drun")
      ToolTip.visible: false
    }

    WorkspaceWidget {
      Layout.alignment: Qt.AlignVCenter
    }

    Item { Layout.fillWidth: true }

    // ---- CENTER ----
    Clock {
      Layout.alignment: Qt.AlignVCenter
      visible: !panel.compact
    }

    Item { Layout.fillWidth: true }

    // ---- RIGHT ----
    RowLayout {
      spacing: 6
      Layout.alignment: Qt.AlignVCenter

      MetricChip { icon: "\uF2DB"; text: Math.round(SystemStats.cpuPercent) + "%"; tint: FurinaTheme.furinaBlue }
      MetricChip { icon: "\uF2C7"; text: SystemStats.cpuTemp >= 0 ? Math.round(SystemStats.cpuTemp) + "°" : "--"; tint: FurinaTheme.softCyan; visible: SystemStats.cpuTemp >= 0 && !panel.compact }
      MetricChip { icon: "\uF538"; text: Math.round(SystemStats.memPercent) + "%"; tint: FurinaTheme.lavender; visible: !panel.compact }
      MetricChip {
        icon: Network.wifi ? "\uF1EB" : "\uF6FF"
        text: Network.wifi && Network.signal >= 0 ? Network.signal + "%" : (Network.connected ? "on" : "off")
        tint: FurinaTheme.skyBlue
      }
      MetricChip {
        icon: Audio.muted ? "\uF6A9" : "\uF028"
        text: Math.round(Audio.volume * 100) + "%"
        tint: Audio.muted ? FurinaTheme.softPink : FurinaTheme.furinaBlue
      }
      MetricChip {
        icon: "\uF294"
        text: "bt"
        tint: FurinaTheme.lavender
        visible: false // shown when bluetooth present (kept simple; see QuickSettings)
      }
      MetricChip {
        icon: SystemStats.batteryCharging ? "\uF0E7" : "\uF240"
        text: SystemStats.batteryPercent >= 0 ? SystemStats.batteryPercent + "%" : ""
        tint: SystemStats.batteryPercent >= 0 ? (SystemStats.batteryCharging ? FurinaTheme.softCyan : FurinaTheme.accentWarm) : FurinaTheme.textDim
        visible: SystemStats.batteryPercent >= 0
      }
      MetricChip {
        icon: "\uF0F3"
        text: ""
        tint: FurinaTheme.champagne
        MouseArea {
          anchors.fill: parent
          onClicked: Hyprland.dispatch("exec qs ipc call notif toggle")
        }
      }
      RoundButton {
        icon: "\uF011"
        tint: FurinaTheme.softPink
        size: 30
        onClicked: Hyprland.dispatch("exec qs ipc call powermenu toggle")
      }
    }
  }
}
