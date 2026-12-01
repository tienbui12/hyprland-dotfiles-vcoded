import QtQuick
import QtQuick.Controls
import ".."

// A themed slider (volume/brightness).
Slider {
  id: slider
  property color tint: FurinaTheme.accent
  from: 0
  to: 1
  stepSize: 0.05

  background: Rectangle {
    x: slider.leftPadding
    y: slider.topPadding + slider.availableHeight / 2 - height / 2
    width: slider.availableWidth
    height: 6
    radius: 3
    color: FurinaTheme.overlayBg
    Rectangle {
      width: slider.visualPosition * parent.width
      height: parent.height
      radius: 3
      color: slider.tint
    }
  }
  handle: Rectangle {
    x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
    y: slider.topPadding + slider.availableHeight / 2 - height / 2
    width: 16
    height: 16
    radius: 8
    color: FurinaTheme.pearlWhite
    border.color: slider.tint
    border.width: 2
  }
}
