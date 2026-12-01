import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import ".."

// Notification popups (top-right) using Quickshell's notification server.
PanelWindow {
  id: notif
  anchors { top: true; right: true }
  margins { top: 60; right: 12 }
  implicitWidth: 340
  implicitHeight: list.contentHeight + 8
  color: "transparent"
  visible: server.trackedNotifications.values.length > 0

  WlrLayershell.namespace: "furina-notifications"
  WlrLayershell.layer: WlrLayer.Overlay

  NotificationServer {
    id: server
    onNotification: (n) => { n.tracked = true; }
  }

  ListView {
    id: list
    anchors.fill: parent
    spacing: 8
    interactive: false
    model: server.trackedNotifications

    delegate: Rectangle {
      width: list.width
      height: cardCol.implicitHeight + FurinaTheme.pad * 2
      radius: FurinaTheme.radius
      color: FurinaTheme.panelBg
      border.color: FurinaTheme.accent
      border.width: 1

      Column {
        id: cardCol
        anchors.fill: parent
        anchors.margins: FurinaTheme.pad
        spacing: 6
        RowLayout {
          width: parent.width
          Text { text: model.appName || "Notification"; color: FurinaTheme.champagne; font.family: FurinaTheme.uiFont; font.pixelSize: 11; font.letterSpacing: 0.6; Layout.fillWidth: true }
          Text { text: "\uF00D"; color: FurinaTheme.textDim; font.family: FurinaTheme.iconFont; font.pixelSize: 12; MouseArea { anchors.fill: parent; onClicked: model.dismiss() } }
        }
        Text { text: model.summary; color: FurinaTheme.pearlWhite; font.family: FurinaTheme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold; wrapMode: Text.WordWrap; width: parent.width }
        Text { text: model.body; color: FurinaTheme.textDim; font.family: FurinaTheme.uiFont; font.pixelSize: 12; wrapMode: Text.WordWrap; width: parent.width; visible: model.body !== "" }
      }
    }
  }
}
