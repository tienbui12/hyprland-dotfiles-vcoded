import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import ".."

// Weather via the free, key-less wttr.in service. Fails gracefully offline.
GlassCard {
  id: weather
  implicitWidth: 300
  implicitHeight: col.implicitHeight + pad * 2

  property string temp: "—"
  property string condition: "Unavailable"
  property string icon: "\uF2C9"
  property string city: ""

  readonly property var iconMap: ({
    "Sunny": "\uF185", "Clear": "\uF186", "Partly cloudy": "\uF6C4",
    "Cloudy": "\uF0C2", "Overcast": "\uF0C2", "Rain": "\uF043",
    "Light rain": "\uF043", "Snow": "\uF2DC", "Thunderstorm": "\uF0E7",
    "Mist": "\uF0B6", "Fog": "\uF0B6"
  })

  function refresh() {
    proc.exec(["sh", "-c",
      "curl -s -m 6 'wttr.in/?format=%t|%C' 2>/dev/null || echo ''"]);
  }

  Process {
    id: proc
    stdout: SplitParser {
      onRead: (data) => {
        const line = data.trim();
        if (line === "") return;
        const p = line.split("|");
        weather.temp = p[0] || "—";
        weather.condition = p[1] || "";
        weather.icon = weather.iconMap[weather.condition] || "\uF0C2";
      }
    }
  }

  Timer {
    interval: 900000   // 15 min
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: weather.refresh()
  }

  Column {
    id: col
    width: weather.width - weather.pad * 2
    spacing: 8
    SectionLabel { text: "Weather" }
    RowLayout {
      width: parent.width
      spacing: 14
      Text { text: weather.icon; color: FurinaTheme.softCyan; font.family: FurinaTheme.iconFont; font.pixelSize: 40 }
      Column {
        Layout.fillWidth: true
        Text { text: weather.temp; color: FurinaTheme.pearlWhite; font.family: FurinaTheme.fancyFont; font.pixelSize: 26; font.weight: Font.DemiBold }
        Text { text: weather.condition; color: FurinaTheme.textDim; font.family: FurinaTheme.uiFont; font.pixelSize: 12 }
      }
    }
  }
}
