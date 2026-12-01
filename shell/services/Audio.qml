pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Audio volume/mute via Pipewire. Degrades gracefully if Pipewire is absent.
Singleton {
  id: audio

  property real volume: 0
  property bool muted: false
  property bool micMuted: false

  PwObjectTracker {
    objects: Pipewire.defaultAudioSink ? [Pipewire.defaultAudioSink] : []
  }
  PwObjectTracker {
    objects: Pipewire.defaultAudioSource ? [Pipewire.defaultAudioSource] : []
  }

  function refresh() {
    if (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio) {
      volume = Pipewire.defaultAudioSink.audio.volume;
      muted = Pipewire.defaultAudioSink.audio.muted;
    }
    if (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio) {
      micMuted = Pipewire.defaultAudioSource.audio.muted;
    }
  }

  function setVolume(v) {
    if (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio) {
      Pipewire.defaultAudioSink.audio.volume = Math.max(0, Math.min(1.5, v));
    }
  }
  function toggleMute() {
    if (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio)
      Pipewire.defaultAudioSink.audio.muted = !muted;
  }
  function toggleMic() {
    if (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio)
      Pipewire.defaultAudioSource.audio.muted = !micMuted;
  }

  Connections {
    target: Pipewire
    function onDefaultAudioSinkChanged() { audio.refresh(); }
    function onDefaultAudioSourceChanged() { audio.refresh(); }
  }
  Component.onCompleted: refresh()
}
