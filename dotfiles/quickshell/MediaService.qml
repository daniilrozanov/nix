pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: root

    property var previousPlayback: ({})
    property var playbackHistory: []
    readonly property var playerStates: Mpris.players.values.map(player => ({
        name: player.dbusName,
        playing: player.isPlaying
    }))
    readonly property var player: root.selectPlayer(Mpris.players.values, root.playbackHistory)
    readonly property string title: player && player.trackTitle
        ? (player.trackArtist ? player.trackArtist + " - " : "") + player.trackTitle
        : "stopped"

    onPlayerStatesChanged: root.observePlayback(root.playerStates)

    IpcHandler {
        target: "media"

        function previous(): void { root.previous(); }
        function togglePlaying(): void { root.togglePlaying(); }
        function next(): void { root.next(); }
        function nextPlayer(): void { root.cyclePlayer(-1); }
        function previousPlayer(): void { root.cyclePlayer(1); }
    }

    function observePlayback(states) {
        const current = {};
        let history = root.playbackHistory.filter(name => states.some(state => state.name === name));
        for (const state of states) {
            current[state.name] = state.playing;
            // Only a transition into playback claims the bar. Pausing, metadata
            // changes and discovering another paused player do not steal it.
            if (state.playing && !root.previousPlayback[state.name])
                history = [state.name].concat(history.filter(name => name !== state.name));
        }
        root.previousPlayback = current;
        if (history.length !== root.playbackHistory.length
                || history.some((name, index) => name !== root.playbackHistory[index]))
            root.playbackHistory = history;
    }

    function selectPlayer(players, history) {
        for (const name of history) {
            const recent = players.find(player => player.dbusName === name);
            if (recent)
                return recent;
        }
        // At startup, actual playback history is not available over MPRIS.
        return players.find(player => player.isPlaying) || players[0] || null;
    }

    function playerAfterScroll(players, selected, delta) {
        if (!players.length || delta === 0)
            return selected;
        const index = players.findIndex(player => player === selected);
        if (index < 0)
            return players[0];
        const direction = delta > 0 ? -1 : 1;
        return players[(index + direction + players.length) % players.length];
    }

    function cyclePlayer(delta) {
        const selected = root.playerAfterScroll(Mpris.players.values, root.player, delta);
        if (selected && selected !== root.player)
            root.playbackHistory = [selected.dbusName].concat(
                root.playbackHistory.filter(name => name !== selected.dbusName));
    }

    function previous() {
        if (root.player && root.player.canGoPrevious)
            root.player.previous();
    }

    function togglePlaying() {
        if (root.player && root.player.canTogglePlaying)
            root.player.togglePlaying();
    }

    function next() {
        if (root.player && root.player.canGoNext)
            root.player.next();
    }
}
