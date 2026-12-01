import QtQuick
import QtQuick.Layouts
import ".."

// Monthly calendar with today highlighted and month navigation.
GlassCard {
  id: cal
  implicitWidth: 280
  implicitHeight: contentCol.implicitHeight + pad * 2

  property date viewDate: new Date()
  readonly property var monthNames: ["January","February","March","April","May","June",
    "July","August","September","October","November","December"]

  function daysInMonth(y, m) { return new Date(y, m + 1, 0).getDate(); }
  function firstWeekday(y, m) { return new Date(y, m, 1).getDay(); } // 0=Sun

  Column {
    id: contentCol
    width: cal.width - cal.pad * 2
    spacing: 8

    // Header with navigation
    RowLayout {
      width: parent.width
      RoundButton { icon: "\uF104"; size: 24; onClicked: cal.viewDate = new Date(cal.viewDate.getFullYear(), cal.viewDate.getMonth() - 1, 1) }
      Text {
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: cal.monthNames[cal.viewDate.getMonth()] + "  " + cal.viewDate.getFullYear()
        color: FurinaTheme.pearlWhite
        font.family: FurinaTheme.uiFont
        font.pixelSize: 14
        font.weight: Font.DemiBold
      }
      RoundButton { icon: "\uF105"; size: 24; onClicked: cal.viewDate = new Date(cal.viewDate.getFullYear(), cal.viewDate.getMonth() + 1, 1) }
    }

    // Weekday labels
    Grid {
      columns: 7
      width: parent.width
      Repeater {
        model: ["Su","Mo","Tu","We","Th","Fr","Sa"]
        Text {
          width: cal.width - cal.pad * 2 > 0 ? (cal.width - cal.pad * 2) / 7 : 20
          horizontalAlignment: Text.AlignHCenter
          text: modelData
          color: FurinaTheme.textDim
          font.pixelSize: 10
          font.family: FurinaTheme.uiFont
        }
      }
    }

    // Day grid
    Grid {
      id: grid
      columns: 7
      width: parent.width
      Repeater {
        model: 42
        delegate: Item {
          width: (cal.width - cal.pad * 2) / 7
          height: 32
          property int dayNum: index - cal.firstWeekday(cal.viewDate.getFullYear(), cal.viewDate.getMonth()) + 1
          property bool valid: dayNum >= 1 && dayNum <= cal.daysInMonth(cal.viewDate.getFullYear(), cal.viewDate.getMonth())
          property bool isToday: valid && (() => {
            const t = new Date();
            return dayNum === t.getDate() && cal.viewDate.getMonth() === t.getMonth() && cal.viewDate.getFullYear() === t.getFullYear();
          })()
          Rectangle {
            anchors.centerIn: parent
            width: 26
            height: 26
            radius: 13
            visible: parent.valid
            color: parent.isToday ? FurinaTheme.accent : "transparent"
            border.color: parent.isToday ? FurinaTheme.champagne : "transparent"
            border.width: parent.isToday ? 1 : 0
            Text {
              anchors.centerIn: parent
              text: parent.parent.dayNum
              color: parent.isToday ? FurinaTheme.deepOcean : FurinaTheme.textPrimary
              font.pixelSize: 12
              font.family: FurinaTheme.uiFont
              font.weight: parent.isToday ? Font.Bold : Font.Normal
            }
          }
        }
      }
    }
  }
}
