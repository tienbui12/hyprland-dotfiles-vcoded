import QtQuick
import ".."

// Elegant clock + date for the panel center.
Item {
  id: clock
  implicitWidth: col.implicitWidth
  implicitHeight: col.implicitHeight

  property bool showSeconds: !FurinaTheme.lite

  Column {
    id: col
    spacing: 0
    anchors.centerIn: parent
    Text {
      id: timeText
      anchors.horizontalCenter: parent.horizontalCenter
      color: FurinaTheme.pearlWhite
      font.family: FurinaTheme.fancyFont
      font.pixelSize: 18
      font.weight: Font.DemiBold
    }
    Text {
      id: dateText
      anchors.horizontalCenter: parent.horizontalCenter
      color: FurinaTheme.champagne
      font.family: FurinaTheme.uiFont
      font.pixelSize: 10
      font.letterSpacing: 0.6
    }
  }

  Timer {
    interval: clock.showSeconds ? 1000 : 30000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      const d = new Date();
      const fmt = clock.showSeconds ? "hh:mm:ss" : "hh:mm";
      timeText.text = Qt.formatTime(d, fmt);
      dateText.text = Qt.formatDate(d, "ddd · dd MMM");
    }
  }
}
