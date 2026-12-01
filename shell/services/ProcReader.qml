pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Synchronous small-file reader for /proc and /sys values.
Singleton {
  id: reader

  function read(path) {
    try {
      // FileView is the Quickshell.Io sync file reader.
      const f = fileComponent.createObject(reader, { path: path });
      const text = f.text();
      f.destroy();
      return text;
    } catch (e) {
      return "";
    }
  }

  Component {
    id: fileComponent
    FileView {
      // path set on creation
    }
  }
}
