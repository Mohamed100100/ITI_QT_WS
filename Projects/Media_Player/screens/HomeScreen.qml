// ============================================================================
// Projects/Media_Player/screens/HomeScreen.qml
// ----------------------------------------------------------------------------
// SCREEN 2 of 3 — Home / Audio Player (the reference screenshot layout).
//
// The screen is the single source of truth for UI state and drives a real
// QtMultimedia MediaPlayer + AudioOutput:
//   • Open…  → QtQuick.Dialogs FileDialog → local audio file
//   • Radio  → dialog with a stream URL → network stream
//   • Previous / Next cycle the playlist of opened sources
//   • Play/Pause, Stop, Seek and Volume control the MediaPlayer directly
//
// Components receive data DOWN through properties and report intent UP with
// signals. Navigation (openInfo) is also a signal handled by Main.qml.
// ============================================================================

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import QtMultimedia
import ".."
import "../components"

Rectangle {
    id: home

    color: Theme.bg

    // ------------------------------------------------------------------------
    // Public API: navigation intent (handled by Main.qml)
    // ------------------------------------------------------------------------
    signal openInfo()

    // ------------------------------------------------------------------------
    // Screen state
    // ------------------------------------------------------------------------
    property bool hasTrack: false
    property bool playing: false
    property var playlist: []
    property int trackIndex: 0
    property string trackTitle: "Unknown Title"
    property string trackSubtitle: "Unknown Artist"
    property string trackMeta: "Unknown Type"
    property string trackFile: ""
    property real duration: 0          // seconds
    property real position: 0          // seconds
    property int volumePercent: 60
    property string statusMessage: "No file loaded — press Open to load an audio file"
    property string subtitleText: "Local audio file"

    // ------------------------------------------------------------------------
    // Real audio engine (Qt Multimedia)
    // ------------------------------------------------------------------------
    MediaPlayer {
        id: audioPlayer

        audioOutput: AudioOutput {
            id: audioOutput
            volume: home.volumePercent / 100
        }

        onPositionChanged: home.position = audioPlayer.position / 1000

        onDurationChanged: {
            home.duration = audioPlayer.duration > 0
                            ? audioPlayer.duration / 1000
                            : 0
        }

        onPlaybackStateChanged: {
            var isPlaying = audioPlayer.playbackState === MediaPlayer.PlayingState
            if (home.playing !== isPlaying)
                home.playing = isPlaying
        }

        onMediaStatusChanged: {
            if (mediaStatus === MediaPlayer.EndOfMedia) {
                home.playing = false
                home.statusMessage = "Finished — " + home.trackTitle
            } else if (mediaStatus === MediaPlayer.InvalidMedia) {
                home.playing = false
                home.statusMessage = "Could not play media — check the file or stream URL"
            } else if (mediaStatus === MediaPlayer.LoadingMedia) {
                home.statusMessage = "Loading — " + home.trackTitle
            } else if (mediaStatus === MediaPlayer.LoadedMedia) {
                if (!home.playing)
                    home.statusMessage = "Ready — " + home.trackTitle
            }
        }

        onMetaDataChanged: home.applyMetadata()

        onErrorOccurred: function(error, errorString) {
            home.playing = false
            home.statusMessage = "Playback error: "
                                 + (errorString.length > 0 ? errorString : "unknown error")
        }
    }

    // ------------------------------------------------------------------------
    // Helpers
    // ------------------------------------------------------------------------
    function baseName(url) {
        var text = decodeURIComponent(String(url))
        var parts = text.split("/")
        return parts[parts.length - 1]
    }

    function titleFromFile(url) {
        var name = baseName(url)
        var dot = name.lastIndexOf(".")
        return dot > 0 ? name.substring(0, dot) : name
    }

    function formatTime(seconds) {
        var total = Math.max(0, Math.floor(seconds))
        var minutes = Math.floor(total / 60)
        var secs = total % 60
        return (minutes < 10 ? "0" : "") + minutes + ":" + (secs < 10 ? "0" : "") + secs
    }

    function applyMetadata() {
        var metadata = audioPlayer.metaData
        if (!metadata)
            return

        var metaTitle = metadata.stringValue(MediaMetaData.Title)
        var metaArtist = metadata.stringValue(MediaMetaData.AlbumArtist)
        if (metaArtist.length === 0)
            metaArtist = metadata.stringValue(MediaMetaData.ContributingArtist)
        if (metaArtist.length === 0)
            metaArtist = metadata.stringValue(MediaMetaData.Author)
        var metaAlbum = metadata.stringValue(MediaMetaData.AlbumTitle)

        if (metaTitle.length > 0)
            trackTitle = metaTitle
        if (metaArtist.length > 0)
            trackSubtitle = metaArtist
        if (metaAlbum.length > 0)
            trackMeta = metaAlbum + " · " + subtitleText
        else if (trackFile.length > 0)
            trackMeta = subtitleText + " · " + baseName(trackFile)
    }

    function loadTrackAt(index, autoplay) {
        if (playlist.length === 0)
            return

        trackIndex = (index + playlist.length) % playlist.length
        trackFile = String(playlist[trackIndex])
        trackTitle = titleFromFile(trackFile)
        trackSubtitle = "Unknown Artist"
        trackMeta = "Audio file · " + baseName(trackFile)
        subtitleText = "Local file"
        duration = 0
        position = 0
        hasTrack = true
        playing = false

        audioPlayer.stop()
        audioPlayer.source = trackFile

        if (autoplay) {
            audioPlayer.play()
            playing = true
            statusMessage = "Playing — " + trackTitle
        } else {
            statusMessage = "Ready — " + baseName(trackFile)
        }
    }

    function openFile(fileUrl) {
        if (!fileUrl || String(fileUrl).length === 0)
            return

        playlist = playlist.concat([String(fileUrl)])
        loadTrackAt(playlist.length - 1, false)
    }

    function openStream(url) {
        if (!url || url.length === 0)
            return

        playlist = [url]
        trackIndex = 0
        trackFile = url
        trackTitle = "Radio Stream"
        trackSubtitle = "Live network stream"
        trackMeta = url
        subtitleText = "Radio"
        duration = 0
        position = 0
        hasTrack = true
        playing = true

        audioPlayer.stop()
        audioPlayer.source = url
        audioPlayer.play()
        statusMessage = "Connecting to stream — " + url
    }

    function cycleTrack(delta) {
        if (!hasTrack || playlist.length === 0) {
            statusMessage = "Press Open first to load an audio file"
            return
        }
        var wasPlaying = playing
        loadTrackAt(trackIndex + delta, wasPlaying)
    }

    function togglePlayback() {
        if (!hasTrack) {
            statusMessage = "No file loaded — press Open first"
            return
        }

        if (audioPlayer.playbackState === MediaPlayer.PlayingState) {
            audioPlayer.pause()
            playing = false
            statusMessage = "Paused — " + trackTitle
        } else {
            audioPlayer.play()
            playing = true
            statusMessage = "Playing — " + trackTitle
        }
    }

    function stopPlayback() {
        if (hasTrack)
            audioPlayer.stop()
        playing = false
        position = 0
        statusMessage = hasTrack ? "Stopped — " + trackTitle
                                 : "No file loaded — press Open to load an audio file"
    }

    function seekTo(seconds) {
        var target = Math.max(0, Math.min(seconds, duration))
        position = target
        if (hasTrack)
            audioPlayer.setPosition(Math.round(target * 1000))
    }

    // ------------------------------------------------------------------------
    // Dialogs for Open… and Radio
    // ------------------------------------------------------------------------
    FileDialog {
        id: openDialog
        title: "Open an audio file"
        nameFilters: [
            "Audio files (*.mp3 *.wav *.flac *.ogg *.m4a *.aac *.opus)",
            "All files (*)"
        ]
        onAccepted: home.openFile(selectedFile)
    }

    Dialog {
        id: radioDialog

        title: "Open radio stream"
        modal: true
        width: Math.min(480, home.width - 80)
        standardButtons: Dialog.Ok | Dialog.Cancel
        onAccepted: home.openStream(radioUrl.text.trim())

        ColumnLayout {
            anchors.fill: parent
            spacing: 10

            Label {
                Layout.fillWidth: true
                text: "Paste a direct HTTP(S) stream or playlist URL."
                color: Theme.textSecondary
                font.pixelSize: Theme.fontSmall
                wrapMode: Text.WordWrap
            }

            TextField {
                id: radioUrl

                Layout.fillWidth: true
                placeholderText: "https://example.com/stream.mp3"
                selectByMouse: true

                onAccepted: radioDialog.accept()
            }
        }
    }

    // ------------------------------------------------------------------------
    // Screen composition
    // ------------------------------------------------------------------------
    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        AppHeader {
            Layout.fillWidth: true
            title: "Audio Player"
            subtitle: "HomeScreen — player layout split into 7 components"
            actionText: "Info"
            onActionClicked: home.openInfo()
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: Theme.spacingXLarge
            Layout.rightMargin: Theme.spacingXLarge
            Layout.topMargin: Theme.spacingMedium
            Layout.bottomMargin: Theme.spacingMedium
            spacing: Theme.spacingMedium

            Item { Layout.fillHeight: true }

            // Artwork + metadata row
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingXLarge

                Item { Layout.fillWidth: true }

                PlayerArtwork {
                    Layout.preferredWidth: 180
                    Layout.preferredHeight: 180
                    playing: home.playing
                }

                TrackInfo {
                    Layout.preferredWidth: 380
                    title: home.trackTitle
                    subtitle: home.trackSubtitle
                    meta: home.trackMeta
                }

                Item { Layout.fillWidth: true }
            }

            // Elapsed time + progress slider + total time
            SeekBar {
                Layout.fillWidth: true
                Layout.maximumWidth: 760
                Layout.alignment: Qt.AlignHCenter
                position: home.position
                duration: home.duration
                onSeekRequested: (seconds) => home.seekTo(seconds)
            }

            // Open / Radio + Previous · Play/Pause · Stop · Next
            TransportControls {
                Layout.alignment: Qt.AlignHCenter
                hasTrack: home.hasTrack
                playing: home.playing
                onOpenRequested: openDialog.open()
                onRadioRequested: radioDialog.open()
                onPreviousRequested: home.cycleTrack(-1)
                onPlayPauseRequested: home.togglePlayback()
                onStopRequested: home.stopPlayback()
                onNextRequested: home.cycleTrack(1)
            }

            // Volume row
            VolumeControl {
                Layout.fillWidth: true
                Layout.maximumWidth: 420
                Layout.alignment: Qt.AlignHCenter
                valuePercent: home.volumePercent
                onVolumeChanged: (percent) => {
                    home.volumePercent = percent
                    audioOutput.volume = percent / 100
                }
            }

            Item { Layout.fillHeight: true }
        }

        StatusBar {
            Layout.fillWidth: true
            message: home.statusMessage
            hint: "Vol " + home.volumePercent + "% · 3 screens"
            dotColor: home.playing ? Theme.success
                                   : (home.hasTrack ? Theme.accent : Theme.textMuted)
        }
    }
}
