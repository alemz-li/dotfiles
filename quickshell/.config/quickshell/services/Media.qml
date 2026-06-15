pragma Singleton
import Quickshell
import Quickshell.Services.Mpris
import QtQuick

Singleton {
    id: root

    readonly property var players: Mpris.players.values
    readonly property MprisPlayer active: {
        const ps = players;
        if (ps.length === 0) return null;
        const playing = ps.filter(p => p.playbackState === MprisPlaybackState.Playing);
        return playing.find(p => p.identity.toLowerCase().includes("spotify"))
            ?? playing[0]
            ?? ps.find(p => p.identity.toLowerCase().includes("spotify"))
            ?? ps[0];
    }

    readonly property bool isPlaying: active?.playbackState === MprisPlaybackState.Playing
    readonly property string title: active?.trackTitle ?? ""
    readonly property string artist: active?.trackArtist ?? ""
    // Spotify serves art behind open.spotify.com URLs that fail to load
    // directly (same asset lives on i.scdn.co); Firefox often omits art for
    // YouTube entirely, but the thumbnail is derivable from the video id
    readonly property string artUrl: {
        const url = (active?.trackArtUrl ?? "")
            .replace("https://open.spotify.com/image/", "https://i.scdn.co/image/");
        if (url.length > 0)
            return url;
        const page = active?.metadata?.["xesam:url"] ?? "";
        const yt = page.match(/(?:youtube\.com\/watch\?v=|youtu\.be\/)([\w-]{11})/);
        return yt ? "https://i.ytimg.com/vi/" + yt[1] + "/hqdefault.jpg" : "";
    }
    readonly property string playerName: active?.identity ?? ""

    function togglePlay() { active?.togglePlaying(); }
    function next() { if (active?.canGoNext) active.next(); }
    function previous() { if (active?.canGoPrevious) active.previous(); }
}
