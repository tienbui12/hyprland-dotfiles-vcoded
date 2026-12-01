pragma Singleton
import QtQuick
import Quickshell

// Furina's Fantasia · canonical theme. Keep in sync with config/colors.lua.
Singleton {
  id: theme

  // Palette
  readonly property color deepOcean:   "#14243B"
  readonly property color midnight:    "#192C49"
  readonly property color furinaBlue:  "#74B9E8"
  readonly property color skyBlue:     "#A9D8F5"
  readonly property color softCyan:    "#B9F0F4"
  readonly property color pearlWhite:  "#F5F6FA"
  readonly property color champagne:   "#DCC18A"
  readonly property color lavender:    "#C8B9E8"
  readonly property color softPink:    "#F0C9D8"

  // Derived surfaces
  readonly property color panelBg:     Qt.rgba(0.078, 0.141, 0.231, 0.82) // deep ocean, glass
  readonly property color surfaceBg:   Qt.rgba(0.098, 0.173, 0.286, 0.75) // midnight, glass
  readonly property color overlayBg:   Qt.rgba(0.078, 0.141, 0.231, 0.55)
  readonly property color textPrimary: pearlWhite
  readonly property color textDim:     Qt.rgba(pearlWhite.r, pearlWhite.g, pearlWhite.b, 0.62)
  readonly property color accent:      furinaBlue
  readonly property color accentWarm:  champagne
  readonly property color borderSoft:  Qt.rgba(furinaBlue.r, furinaBlue.g, furinaBlue.b, 0.35)

  // Typography (elegant UI + readable mono; Vietnamese/CJK via Noto fallback,
  // configured in themes/fontconfig/fonts.conf)
  readonly property string uiFont:      "Inter"
  readonly property string fancyFont:   "Playfair Display"
  readonly property string monoFont:    "JetBrains Mono"
  readonly property string iconFont:    "Symbols Nerd Font"
  readonly property string fallbackFont: "Noto Sans"

  // Radii / spacing
  readonly property int radius: 12
  readonly property int radiusSm: 8
  readonly property int pad: 12
  readonly property int padSm: 8
  readonly property int gap: 10

  // Performance profile: "beautiful" | "lite" (set via Quickshell env)
  readonly property string profile: Quickshell.env("FURINA_PROFILE") || "beautiful"
  readonly property bool lite: profile === "lite"
  readonly property int pollMs: lite ? 5000 : 2000
  readonly property bool blurPanel: !lite
  readonly property int animMs: lite ? 90 : 220
}
