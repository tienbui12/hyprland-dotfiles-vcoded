pragma Singleton
import QtQuick
import Quickshell

// Real system statistics polled from /proc and /sys. No placeholders.
// Refresh interval adapts to the active performance profile.
Singleton {
  id: stats

  // Poll interval (ms). Beautiful=2000, Lite=5000 (from profile).
  property int interval: 2000

  property real cpuPercent: 0
  property real memPercent: 0
  property real memUsedGb: 0
  property real memTotalGb: 0
  property real swapPercent: 0
  property real cpuTemp: -1            // -1 = unavailable
  property real diskPercent: 0
  property real netDownKbs: 0
  property real netUpKbs: 0
  property int  batteryPercent: -1     // -1 = no battery
  property bool batteryCharging: false
  property string uptime: ""

  // --- CPU (/proc/stat delta) ---
  property var _prevCpu: ({ idle: 0, total: 0 })
  function _readCpu() {
    const line = ProcReader.read("/proc/stat").split("\n")[0];
    if (!line) return;
    const p = line.trim().split(/\s+/);
    const idle = parseInt(p[4]) + parseInt(p[5]);
    let total = 0;
    for (let i = 1; i < p.length; i++) total += parseInt(p[i]);
    const dTotal = total - _prevCpu.total;
    const dIdle = idle - _prevCpu.idle;
    if (dTotal > 0) cpuPercent = Math.max(0, Math.min(100, (dTotal - dIdle) / dTotal * 100));
    _prevCpu = { idle: idle, total: total };
  }

  // --- Memory (/proc/meminfo) ---
  function _readMem() {
    const t = ProcReader.read("/proc/meminfo");
    const get = (k) => {
      const m = t.match(new RegExp(k + ":\\s+(\\d+)"));
      return m ? parseInt(m[1]) : 0;
    };
    const total = get("MemTotal"), avail = get("MemAvailable");
    const stotal = get("SwapTotal"), sfree = get("SwapFree");
    memTotalGb = total / 1048576;
    memUsedGb = (total - avail) / 1048576;
    memPercent = total > 0 ? (total - avail) / total * 100 : 0;
    swapPercent = stotal > 0 ? (stotal - sfree) / stotal * 100 : 0;
  }

  // --- CPU temperature (thermal zones) ---
  function _readTemp() {
    for (let i = 0; i < 8; i++) {
      const v = ProcReader.read("/sys/class/thermal/thermal_zone" + i + "/temp").trim();
      if (v !== "") {
        const t = parseInt(v) / 1000;
        if (t > 0 && t < 150) { cpuTemp = t; return; }
      }
    }
    cpuTemp = -1;
  }

  // --- Disk usage (root) via statvfs equivalent in /proc? use `df` through Process ---
  function _readDisk() {
    diskProc.exec(["sh", "-c", "df -P / | awk 'NR==2{print $5}' | tr -d '%'"]);
  }

  // --- Network throughput (/proc/net/dev delta) ---
  property var _prevNet: ({ rx: 0, tx: 0, t: 0 })
  function _readNet() {
    const t = ProcReader.read("/proc/net/dev");
    let rx = 0, tx = 0;
    t.split("\n").forEach(line => {
      const m = line.match(/^\s*(\w+):\s*(.*)$/);
      if (m && m[1] !== "lo") {
        const f = m[2].trim().split(/\s+/);
        rx += parseInt(f[0]); tx += parseInt(f[8]);
      }
    });
    const now = Date.now();
    if (_prevNet.t > 0) {
      const dt = (now - _prevNet.t) / 1000;
      if (dt > 0) {
        netDownKbs = Math.max(0, (rx - _prevNet.rx) / 1024 / dt);
        netUpKbs = Math.max(0, (tx - _prevNet.tx) / 1024 / dt);
      }
    }
    _prevNet = { rx: rx, tx: tx, t: now };
  }

  // --- Battery ---
  function _readBattery() {
    const cap = ProcReader.read("/sys/class/power_supply/BAT0/capacity").trim();
    const b = cap !== "" ? cap : ProcReader.read("/sys/class/power_supply/BAT1/capacity").trim();
    if (b === "") { batteryPercent = -1; return; }
    batteryPercent = parseInt(b);
    const st = ProcReader.read("/sys/class/power_supply/BAT0/status").trim() ||
               ProcReader.read("/sys/class/power_supply/BAT1/status").trim();
    batteryCharging = (st === "Charging" || st === "Full");
  }

  function _readUptime() {
    const v = ProcReader.read("/proc/uptime").trim().split(/\s+/)[0];
    if (!v) return;
    const s = parseInt(v);
    const d = Math.floor(s / 86400), h = Math.floor((s % 86400) / 3600), m = Math.floor((s % 3600) / 60);
    uptime = (d > 0 ? d + "d " : "") + h + "h " + m + "m";
  }

  function poll() {
    _readCpu(); _readMem(); _readTemp(); _readNet(); _readBattery(); _readUptime();
    _readDisk();
  }

  Timer {
    interval: stats.interval
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: stats.poll()
  }

  Process {
    id: diskProc
    stdout: SplitParser {
      onRead: (data) => { const v = parseInt(data.trim()); if (!isNaN(v)) stats.diskPercent = v; }
    }
  }
}
