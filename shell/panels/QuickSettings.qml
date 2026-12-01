import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."

// Quick settings popover: volume, brightness, wifi, bluetooth, night light.
PanelWindow {
  id: qs
  anchors { top: true; right: true }
  margins { top: 60; right: 12 }
  implicitWidth: 320
  implicitHeight: contentCol.implicitHeight + FurinaTheme.pad * 2 + 16
  color: "transparent"
  visible: false

  WlrLayershell.namespace: "furina-quicksettings"
  WlrLayershell.layer: WlrLayer.Top

  property bool shown: false
  function toggle() { qs.shown = !qs.shown; qs.visible = qs.shown; }

  Connections {
    target: Quickshell
    function onIpcRequested(name, args) {
      if (name === "quicksettings" && args[0] === "toggle") qs.toggle();
    }
  }

  Rectangle {
    anchors.fill: parent
    radius: FurinaTheme.radius
    color: FurinaTheme.panelBg
    border.color: FurinaTheme.accent
    border.width: 1
    opacity: qs.shown ? 1 : 0
    scale: qs.shown ? 1 : 0.96
    Behavior on opacity { NumberAnimation { duration: FurinaTheme.animMs } }
    Behavior on scale { NumberAnimation { duration: FurinaTheme.animMs; easing.type: Easing.OutCubic } }
  }

  Column {
    id: contentCol
    anchors.fill: parent
    anchors.margins: FurinaTheme.pad + 6
    spacing: 14

    SectionLabel { text: "Quick Settings" }

    // Volume
    RowLayout {
      width: parent.width
      spacing: 10
      RoundButton { icon: Audio.muted ? "\uF6A9" : "\uF028"; size: 30; onClicked: Audio.toggleMute() }
      FurinaSlider {
        Layout.fillWidth: true
        value: Audio.volume
        tint: FurinaTheme.furinaBlue
        onMoved: Audio.setVolume(value)
      }
    }

    // Mic
    RowLayout {
      width: parent.width
      spacing: 10
      RoundButton { icon: Audio.micMuted ? "\uF131" : "\uF130"; size: 30; tint: FurinaTheme.softPink; onClicked: Audio.toggleMic() }
      Text { text: Audio.micMuted ? "Microphone muted" : "Microphone on"; color: FurinaTheme.textPrimary; font.family: FurinaTheme.uiFont; font.pixelSize: 12; Layout.fillWidth: true }
    }

    // Brightness
    RowLayout {
      width: parent.width
      spacing: 10
      RoundButton { icon: "\uF185"; size: 30; tint: FurinaTheme.champagne }
      FurinaSlider {
        Layout.fillWidth: true
        value: 0.8
        tint: FurinaTheme.champagne
        onMoved: Hyprland.dispatch("exec brightnessctl set " + Math.round(value * 100) + "%")
      }
    }

    // Wi-Fi / Bluetooth toggles
    RowLayout {
      width: parent.width
      spacing: 10
      Column {
        Layout.fillWidth: true
        spacing: 4
        Text { text: "Wi-Fi"; color: FurinaTheme.textPrimary; font.family: FurinaTheme.uiFont; font.pixelSize: 12 }
        ToggleSwitch { checked: Network.wifi }
      }
      Column {
        Layout.fillWidth: true
        spacing: 4
        Text { text: "Bluetooth"; color: FurinaTheme.textPrimary; font.family: FurinaTheme.uiFont; font.pixelSize: 12 }
        ToggleSwitch { checked: false }
      }
    }
  }
}
