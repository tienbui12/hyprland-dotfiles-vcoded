import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."

// Fontaine-inspired control-center dashboard.
PanelWindow {
  id: dash
  anchors { top: true; right: true }
  margins { top: 60; right: 12 }
  implicitWidth: 360
  implicitHeight: contentCol.implicitHeight + FurinaTheme.pad * 2 + 24
  color: "transparent"
  visible: false

  WlrLayershell.namespace: "furina-dashboard"
  WlrLayershell.layer: WlrLayer.Top

  property bool shown: false
  function toggle() { dash.shown = !dash.shown; dash.visible = dash.shown; }

  // IPC so keybinds can toggle: `qs ipc call dashboard toggle`
  Connections {
    target: Quickshell
    function onIpcRequested(name, args) {
      if (name === "dashboard" && args[0] === "toggle") dash.toggle();
    }
  }

  Rectangle {
    anchors.fill: parent
    radius: FurinaTheme.radius
    color: FurinaTheme.panelBg
    border.color: FurinaTheme.accent
    border.width: 1
    opacity: dash.shown ? 1 : 0
    scale: dash.shown ? 1 : 0.96
    Behavior on opacity { NumberAnimation { duration: FurinaTheme.animMs } }
    Behavior on scale { NumberAnimation { duration: FurinaTheme.animMs; easing.type: Easing.OutCubic } }
  }

  Column {
    id: contentCol
    anchors.fill: parent
    anchors.margins: FurinaTheme.pad + 6
    spacing: 14

    // Header: big clock + greeting
    Column {
      width: parent.width
      spacing: 2
      Text {
        id: bigClock
        anchors.horizontalCenter: parent.horizontalCenter
        color: FurinaTheme.pearlWhite
        font.family: FurinaTheme.fancyFont
        font.pixelSize: 52
        font.weight: Font.DemiBold
        Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: bigClock.text = Qt.formatTime(new Date(), "hh:mm") }
      }
      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        color: FurinaTheme.champagne
        font.family: FurinaTheme.uiFont
        font.pixelSize: 13
        text: Qt.formatDate(new Date(), "dddd, MMMM d")
      }
    }

    Calendar { width: parent.width }
    Weather { width: parent.width }
    SystemMonitor { width: parent.width }
    MusicPlayer { width: parent.width }
  }
}
