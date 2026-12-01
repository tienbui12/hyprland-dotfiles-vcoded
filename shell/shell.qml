import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import "."
import "panels"
import "widgets"
import "services"

// Furina's Fantasia · Quickshell root.
ShellRoot {
  id: root

  // Apply profile-driven poll interval to system stats.
  Component.onCompleted: SystemStats.interval = FurinaTheme.pollMs

  // One panel per monitor.
  Variants {
    model: Quickshell.screens
    delegate: Panel { screen: modelData }
  }

  // Shared overlays (single instance, toggled via IPC).
  Dashboard { id: dashboard }
  QuickSettings { id: quickSettings }
  PowerMenu { id: powerMenu }
  NotificationPopups { id: notifications }

  // Decorative companion.
  Variants {
    model: Quickshell.screens
    delegate: ChibiFurina { screen: modelData }
  }

  // IPC entry points for keybinds: `qs ipc call <name> toggle`
  IpcHandler {
    target: "dashboard"
    function toggle() { dashboard.toggle(); }
  }
  IpcHandler {
    target: "quicksettings"
    function toggle() { quickSettings.toggle(); }
  }
  IpcHandler {
    target: "powermenu"
    function toggle() { powerMenu.toggle(); }
  }
  IpcHandler {
    target: "launcher"
    function toggle() { launcherWin.toggle(); }
  }
  Launcher { id: launcherWin }
}
