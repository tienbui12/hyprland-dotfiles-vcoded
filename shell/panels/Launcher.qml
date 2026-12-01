import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."

// Application launcher. Delegates to rofi (Wayland) if available; otherwise a
// minimal built-in fuzzy launcher over .desktop entries.
PanelWindow {
  id: launcher
  anchors { top: true; horizontalCenter: true }
  margins { top: 80 }
  implicitWidth: 460
  implicitHeight: useBuiltin ? (col.implicitHeight + FurinaTheme.pad * 2 + 16) : 1
  color: "transparent"
  visible: false

  WlrLayershell.namespace: "furina-launcher"
  WlrLayershell.layer: WlrLayer.Overlay

  property bool shown: false
  property bool useBuiltin: false

  function toggle() {
    if (useBuiltin) {
      launcher.shown = !launcher.shown;
      launcher.visible = launcher.shown;
      if (launcher.shown) search.forceActiveFocus();
    } else {
      Hyprland.dispatch("exec rofi -show drun");
    }
  }

  Connections {
    target: Quickshell
    function onIpcRequested(name, args) {
      if (name === "launcher" && args[0] === "toggle") launcher.toggle();
    }
  }

  Component.onCompleted: {
    probe.exec(["sh", "-c", "command -v rofi >/dev/null 2>&1 && echo yes || echo no"]);
  }
  Process {
    id: probe
    stdout: SplitParser { onRead: (d) => { launcher.useBuiltin = (d.trim() !== "yes"); } }
  }

  Rectangle {
    anchors.fill: parent
    radius: FurinaTheme.radius
    color: FurinaTheme.panelBg
    border.color: FurinaTheme.accent
    border.width: 1
    visible: launcher.useBuiltin
    opacity: launcher.shown ? 1 : 0
    scale: launcher.shown ? 1 : 0.97
    Behavior on opacity { NumberAnimation { duration: FurinaTheme.animMs } }
    Behavior on scale { NumberAnimation { duration: FurinaTheme.animMs; easing.type: Easing.OutCubic } }
  }

  Column {
    id: col
    anchors.fill: parent
    anchors.margins: FurinaTheme.pad + 6
    spacing: 10
    visible: launcher.useBuiltin

    Rectangle {
      width: parent.width
      height: 40
      radius: FurinaTheme.radiusSm
      color: FurinaTheme.overlayBg
      border.color: FurinaTheme.accent
      border.width: 1
      TextInput {
        id: search
        anchors.fill: parent
        anchors.margins: 10
        color: FurinaTheme.pearlWhite
        font.family: FurinaTheme.uiFont
        font.pixelSize: 15
        verticalAlignment: Text.AlignVCenter
        onTextChanged: appModel.refresh()
        Keys.onReturnPressed: {
          if (appModel.count > 0) { appModel.launch(0); launcher.toggle(); }
        }
      }
      Text {
        anchors.fill: parent
        anchors.margins: 10
        verticalAlignment: Text.AlignVCenter
        text: "Search applications…"
        color: FurinaTheme.textDim
        font.pixelSize: 15
        visible: search.text === ""
      }
    }

    ListView {
      width: parent.width
      height: Math.min(360, appModel.count * 46)
      clip: true
      model: appModel
      delegate: Rectangle {
        width: ListView.view.width
        height: 46
        radius: FurinaTheme.radiusSm
        color: ma.containsMouse ? FurinaTheme.surfaceBg : "transparent"
        RowLayout {
          anchors.fill: parent
          anchors.margins: 8
          spacing: 10
          Text { text: model.icon || "\uF108"; color: FurinaTheme.accent; font.family: FurinaTheme.iconFont; font.pixelSize: 20 }
          Column {
            Layout.fillWidth: true
            Text { text: model.name; color: FurinaTheme.pearlWhite; font.family: FurinaTheme.uiFont; font.pixelSize: 13; elide: Text.ElideRight }
            Text { text: model.comment; color: FurinaTheme.textDim; font.family: FurinaTheme.uiFont; font.pixelSize: 10; elide: Text.ElideRight; visible: model.comment !== "" }
          }
        }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { appModel.launch(index); launcher.toggle(); } }
      }
    }
  }

  ListModel { id: filtered }

  ListModel {
    id: appModel
    property var allApps: []
    function refresh() {
      const q = search.text.toLowerCase();
      appModel.clear();
      for (let i = 0; i < allApps.length; i++) {
        const a = allApps[i];
        if (q === "" || a.name.toLowerCase().indexOf(q) !== -1)
          appModel.append(a);
        if (appModel.count >= 12) break;
      }
    }
    function launch(i) {
      const a = appModel.get(i);
      Hyprland.dispatch("exec " + a.exec.replace(/%[fFuUdDnNickvm]/g, ""));
    }
    Component.onCompleted: {
      loader.exec(["sh", "-c",
        "for d in /usr/share/applications ~/.local/share/applications; do " +
        "  [ -d \"$d\" ] && grep -l . \"$d\"/*.desktop 2>/dev/null; done | while read f; do " +
        "  name=$(grep -m1 '^Name=' \"$f\" | cut -d= -f2-); " +
        "  exec=$(grep -m1 '^Exec=' \"$f\" | cut -d= -f2-); " +
        "  nodisp=$(grep -m1 '^NoDisplay=' \"$f\" | cut -d= -f2-); " +
        "  [ \"$nodisp\" = \"true\" ] && continue; " +
        "  [ -n \"$name\" ] && echo \"$name|$exec\"; done | sort -u | head -200"
      ]);
    }
  }
  Process {
    id: loader
    stdout: SplitParser {
      onRead: (d) => {
        const line = d.trim();
        if (line === "") return;
        const p = line.split("|");
        appModel.allApps.push({ name: p[0] || "", exec: p[1] || "", icon: "", comment: "" });
        if (search) appModel.refresh();
      }
    }
  }
}
