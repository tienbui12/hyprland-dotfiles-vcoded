import QtQuick
import ".."

// A glassmorphic card: translucent midnight surface, soft cyan border, rounded.
Rectangle {
  id: card
  property int pad: FurinaTheme.pad
  property bool hover: false

  color: FurinaTheme.surfaceBg
  radius: FurinaTheme.radius
  border.color: hover ? FurinaTheme.accent : FurinaTheme.borderSoft
  border.width: 1

  Behavior on border.color { ColorAnimation { duration: FurinaTheme.animMs } }

  default property alias content: inner.data
  Item {
    id: inner
    anchors.fill: parent
    anchors.margins: card.pad
  }
}
