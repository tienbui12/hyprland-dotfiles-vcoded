pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Network status via NetworkManager (nmcli) / /proc fallback. No hardcoded data.
Singleton {
  id: net

  property bool connected: false
  property bool wifi: false
  property string ssid: ""
  property int signal: -1            // -1 = unknown / wired
  property string ip: ""

  function poll() {
    proc.exec(["sh", "-c",
      "nmcli -t -f ACTIVE,TYPE,SIGNAL,CONNECTION dev wifi 2>/dev/null | grep '^yes' | head -1; " +
      "echo '---'; " +
      "nmcli -t -f GENERAL.STATE dev show $(ip route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i==\"dev\") print $(i+1)}') 2>/dev/null; " +
      "echo '---'; " +
      "ip -4 -o addr show scope global 2>/dev/null | awk '{split($4,a,\"/\"); print a[1]}' | head -1"
    ]);
  }

  Process {
    id: proc
    stdout: SplitParser {
      onRead: (data) => {
        // parsed in _accumulate
        net._accumulate(data);
      }
    }
  }

  property string _buf: ""
  function _accumulate(d) {
    _buf += d;
    if (_buf.indexOf("---") === -1) return;
    const parts = _buf.split("---");
    const wifiLine = (parts[0] || "").trim();
    const stateLine = (parts[1] || "").trim();
    const ipLine = (parts[2] || "").trim();
    _buf = "";

    if (wifiLine !== "") {
      const f = wifiLine.split(":");
      wifi = (f[1] === "wifi");
      signal = parseInt(f[2]) || -1;
      ssid = f[3] || "";
      connected = true;
    } else {
      wifi = false;
      signal = -1;
      ssid = "";
      connected = stateLine.indexOf("connected") !== -1;
    }
    ip = ipLine;
  }

  Timer {
    interval: 5000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: net.poll()
  }
}
