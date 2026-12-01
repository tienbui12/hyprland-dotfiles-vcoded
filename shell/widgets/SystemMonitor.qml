import QtQuick
import QtQuick.Layouts
import ".."

// Real system monitor: CPU, RAM, temp, disk, network throughput.
GlassCard {
  id: mon
  implicitWidth: 300
  implicitHeight: col.implicitHeight + pad * 2

  function bar(frac, tint) { return { frac: frac, tint: tint }; }

  Column {
    id: col
    width: mon.width - mon.pad * 2
    spacing: 10

    SectionLabel { text: "System" }

    // CPU
    Column {
      width: parent.width
      spacing: 4
      RowLayout {
        width: parent.width
        Text { text: "\uF2DB  CPU"; color: FurinaTheme.furinaBlue; font.family: FurinaTheme.iconFont; font.pixelSize: 12 }
        Item { Layout.fillWidth: true }
        Text { text: Math.round(SystemStats.cpuPercent) + "%"; color: FurinaTheme.pearlWhite; font.family: FurinaTheme.uiFont; font.pixelSize: 12 }
      }
      Rectangle {
        width: parent.width; height: 6; radius: 3; color: FurinaTheme.overlayBg
        Rectangle { width: parent.width * Math.min(1, SystemStats.cpuPercent / 100); height: parent.height; radius: 3; color: FurinaTheme.furinaBlue }
      }
    }

    // RAM
    Column {
      width: parent.width
      spacing: 4
      RowLayout {
        width: parent.width
        Text { text: "\uF2C7  RAM"; color: FurinaTheme.lavender; font.family: FurinaTheme.iconFont; font.pixelSize: 12 }
        Item { Layout.fillWidth: true }
        Text { text: SystemStats.memUsedGb.toFixed(1) + " / " + SystemStats.memTotalGb.toFixed(1) + " GB"; color: FurinaTheme.pearlWhite; font.family: FurinaTheme.uiFont; font.pixelSize: 12 }
      }
      Rectangle {
        width: parent.width; height: 6; radius: 3; color: FurinaTheme.overlayBg
        Rectangle { width: parent.width * Math.min(1, SystemStats.memPercent / 100); height: parent.height; radius: 3; color: FurinaTheme.lavender }
      }
    }

    // Disk + Temp + Net row
    RowLayout {
      width: parent.width
      spacing: 12
      Text { text: "\uF0C7  " + SystemStats.diskPercent + "%"; color: FurinaTheme.champagne; font.family: FurinaTheme.iconFont; font.pixelSize: 12 }
      Text { text: "\uF2C9  " + (SystemStats.cpuTemp >= 0 ? Math.round(SystemStats.cpuTemp) + "°C" : "—"); color: FurinaTheme.softPink; font.family: FurinaTheme.iconFont; font.pixelSize: 12 }
      Item { Layout.fillWidth: true }
      Text { text: "\uF0AB " + SystemStats.netDownKbs.toFixed(0) + " \uF0AA " + SystemStats.netUpKbs.toFixed(0) + " KB/s"; color: FurinaTheme.softCyan; font.family: FurinaTheme.iconFont; font.pixelSize: 11 }
    }
  }
}
