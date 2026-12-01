import QtQuick
import QtQuick.Layouts
import ".."

// MPRIS music player: artwork, track info, transport + volume.
GlassCard {
  id: player
  implicitWidth: 320
  implicitHeight: Media.hasPlayer ? (col.implicitHeight + pad * 2) : 0
  visible: Media.hasPlayer

  RowLayout {
    id: col
    width: player.width - player.pad * 2
    spacing: 12

    // Album art
    Rectangle {
      width: 64
      height: 64
      radius: FurinaTheme.radiusSm
      color: FurinaTheme.overlayBg
      clip: true
      border.color: FurinaTheme.borderSoft
      border.width: 1
      Image {
        anchors.fill: parent
        source: Media.artUrl
        fillMode: Image.PreserveAspectCrop
        visible: Media.artUrl !== ""
        asynchronous: true
      }
      Text {
        anchors.centerIn: parent
        visible: Media.artUrl === ""
        text: "\uF001"
        color: FurinaTheme.accent
        font.family: FurinaTheme.iconFont
        font.pixelSize: 26
      }
    }

    // Info + controls
    ColumnLayout {
      Layout.fillWidth: true
      spacing: 6
      Text {
        Layout.fillWidth: true
        text: Media.title || "Unknown track"
        color: FurinaTheme.pearlWhite
        font.family: FurinaTheme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        elide: Text.ElideRight
      }
      Text {
        Layout.fillWidth: true
        text: Media.artist
        color: FurinaTheme.textDim
        font.family: FurinaTheme.uiFont
        font.pixelSize: 11
        elide: Text.ElideRight
        visible: Media.artist !== ""
      }
      RowLayout {
        spacing: 8
        RoundButton { icon: "\uF048"; size: 28; onClicked: Media.previous() }
        RoundButton {
          icon: Media.isPlaying ? "\uF04C" : "\uF04B"
          size: 34
          tint: FurinaTheme.accentWarm
          onClicked: Media.playPause()
        }
        RoundButton { icon: "\uF051"; size: 28; onClicked: Media.next() }
        Item { Layout.fillWidth: true }
        Text { text: "\uF028"; color: FurinaTheme.accent; font.family: FurinaTheme.iconFont; font.pixelSize: 13 }
        FurinaSlider {
          Layout.preferredWidth: 90
          value: Audio.volume
          onMoved: Audio.setVolume(value)
        }
      }
    }
  }
}
