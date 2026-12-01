import QtQuick
import QtQuick.Layouts
import ".."

// MPRIS music player widget with artwork + transport controls.
GlassCard {
  id: music
  implicitWidth: 300
  implicitHeight: col.implicitHeight + pad * 2
  visible: Media.hasPlayer

  Column {
    id: col
    width: music.width - music.pad * 2
    spacing: 10
    SectionLabel { text: "Now Playing" }

    RowLayout {
      width: parent.width
      spacing: 12

      Rectangle {
        width: 64
        height: 64
        radius: 8
        color: FurinaTheme.overlayBg
        border.color: FurinaTheme.borderSoft
        border.width: 1
        clip: true
        Image {
          anchors.fill: parent
          source: Media.artUrl
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
          visible: Media.artUrl !== ""
        }
        Text {
          anchors.centerIn: parent
          text: "\uF001"
          color: FurinaTheme.accent
          font.family: FurinaTheme.iconFont
          font.pixelSize: 26
          visible: Media.artUrl === ""
        }
      }

      Column {
        Layout.fillWidth: true
        spacing: 2
        Text { text: Media.title || "Nothing playing"; color: FurinaTheme.pearlWhite; font.family: FurinaTheme.uiFont; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; width: parent.width }
        Text { text: Media.artist; color: FurinaTheme.textDim; font.family: FurinaTheme.uiFont; font.pixelSize: 11; elide: Text.ElideRight; width: parent.width }
      }
    }

    RowLayout {
      anchors.horizontalCenter: parent.horizontalCenter
      spacing: 18
      RoundButton { icon: "\uF048"; size: 32; onClicked: Media.previous() }
      RoundButton {
        icon: Media.isPlaying ? "\uF04C" : "\uF04B"
        size: 42
        tint: FurinaTheme.accentWarm
        onClicked: Media.playPause()
      }
      RoundButton { icon: "\uF051"; size: 32; onClicked: Media.next() }
    }
  }
}
