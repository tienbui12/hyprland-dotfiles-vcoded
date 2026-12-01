pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// MPRIS media player control (Spotify, mpv, browsers, etc.).
Singleton {
  id: media

  readonly property MprisPlayer active: {
    const players = Mpris.players.values;
    for (let i = 0; i < players.length; i++) {
      if (players[i].isPlaying) return players[i];
    }
    return players.length > 0 ? players[0] : null;
  }

  property string title: active && active.trackTitle ? active.trackTitle : ""
  property string artist: active && active.trackArtist ? active.trackArtist : ""
  property string album: active && active.trackAlbum ? active.trackAlbum : ""
  property string artUrl: active && active.trackArtUrl ? active.trackArtUrl : ""
  property bool isPlaying: active ? active.isPlaying : false
  property bool hasPlayer: active !== null

  function playPause() { if (active && active.canTogglePlaying) active.togglePlaying(); }
  function next() { if (active && active.canGoNext) active.next(); }
  function previous() { if (active && active.canGoPrevious) active.previous(); }
  function seek(offset) { if (active && active.canSeek) active.seek(offset); }
}
