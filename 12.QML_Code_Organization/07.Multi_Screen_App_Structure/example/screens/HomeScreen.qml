// ============================================================================
// 12.QML_Code_Organization / 07.Multi_Screen_App_Structure
// example / screens/HomeScreen.qml
// ----------------------------------------------------------------------------
// SCREEN 2 of 3 — Home / Audio Player (the screenshot case study).
//
// Structure (top to bottom):
//   ┌─────────────────────────────────────────────────────┐
//   │ AppHeader            "Audio Player" title + Info    │
//   ├─────────────────────────────────────────────────────┤
//   │ body                                                 │
//   │   Row: PlayerArtwork (audio icon) + TrackInfo        │
//   │   SeekBar             elapsed · slider · total       │
//   │   TransportControls   Open · Radio / Prev Play Stop Next│
//   │   VolumeControl       Vol · slider · 60%             │
//   ├─────────────────────────────────────────────────────┤
//   │ StatusBar            status message + volume hint    │
//   └─────────────────────────────────────────────────────┘
//
// This screen is the single source of truth for playback state. Components
// receive data DOWN through properties and report intent UP through signals.
// Navigation (openInfo) is also a signal; Main.qml pushes InfoScreen.
// ============================================================================

// QtQuick: Rectangle, Timer.
import QtQuick

// QtQuick.Layouts: ColumnLayout, RowLayout, Layout.* properties.
import QtQuick.Layouts

// Parent directory: Theme singleton (local qmldir for preview).
import ".."

// Shared components used by this screen.
import "../components"

Rectangle {
    id: home

    color: Theme.bg

    // ------------------------------------------------------------------------
    // Public API: navigation intent (handled by Main.qml)
    // ------------------------------------------------------------------------
    signal openInfo()

    // ------------------------------------------------------------------------
    // Screen-level state — single source of truth for the Audio Player screen.
    // Initial values match the reference screenshot: Unknown Title, 00:00 and
    // volume 60%.
    // ------------------------------------------------------------------------
    property bool hasTrack: false
    property bool playing: false
    property int trackIndex: 0
    property string trackTitle: "Unknown Title"
    property string trackSubtitle: "Unknown Artist"
    property string trackMeta: "Unknown Type"
    property string trackFile: ""
    property real duration: 0          // seconds
    property real position: 0          // seconds
    property int volumePercent: 60
    property string statusMessage: "No file loaded — press Open to load a demo track"

    // Two dummy tracks demonstrate Next / Previous without any audio backend.
    readonly property var demoQueue: [
        {
            title: "Midnight Drive",
            subtitle: "Demo Artist",
            meta: "MP3 · Demo Album",
            file: "midnight_drive.mp3",
            duration: 210
        },
        {
            title: "Second Wind",
            subtitle: "Demo Artist",
            meta: "MP3 · Single",
            file: "second_wind.mp3",
            duration: 185
        }
    ]

    // "mm:ss" formatter used by the status line and by loadDemoTrack().
    function formatTime(seconds) {
        var total = Math.max(0, Math.floor(seconds))
        var minutes = Math.floor(total / 60)
        var secs = total % 60
        return (minutes < 10 ? "0" : "") + minutes + ":" + (secs < 10 ? "0" : "") + secs
    }

    function loadDemoTrack() {
        var track = demoQueue[home.trackIndex]
        hasTrack = true
        playing = false
        trackTitle = track.title
        trackSubtitle = track.subtitle
        trackMeta = track.meta
        trackFile = track.file
        duration = track.duration
        position = 0
        statusMessage = "Ready — " + trackFile + " (" + formatTime(duration) + ")"
    }

    function cycleTrack(delta) {
        if (!hasTrack) {
            statusMessage = "Press Open first to load a demo track"
            return
        }
        var wasPlaying = playing
        trackIndex = (trackIndex + delta + demoQueue.length) % demoQueue.length
        loadDemoTrack()

        // Keep playing if the user was playing when Next/Previous was pressed.
        if (wasPlaying) {
            playing = true
            statusMessage = "Playing — " + trackTitle
        }
    }

    function togglePlayback() {
        if (!hasTrack) {
            statusMessage = "No file loaded — press Open first"
            return
        }
        playing = !playing
        statusMessage = playing ? "Playing — " + trackTitle
                                : "Paused — " + trackTitle
    }

    function stopPlayback() {
        playing = false
        position = 0
        statusMessage = hasTrack ? "Stopped — " + trackTitle
                                 : "No file loaded — press Open to load a demo track"
    }

    function seekTo(seconds) {
        position = Math.max(0, Math.min(seconds, duration))
    }

    // ------------------------------------------------------------------------
    // Simulated playback clock: advances the screen's `position` once per tick.
    // A real app would replace this Timer with a MediaPlayer backend signal.
    // ------------------------------------------------------------------------
    Timer {
        interval: 500
        repeat: true
        running: home.playing && home.hasTrack
        onTriggered: {
            if (home.position + 0.5 >= home.duration) {
                home.position = home.duration
                home.playing = false
                home.statusMessage = "Finished — " + home.trackTitle
            } else {
                home.position += 0.5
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

            // Artwork + metadata row (the screenshot's icon + title block).
            // Spacer items on both sides keep the pair horizontally centered.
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

            // Elapsed time + progress slider + total time.
            SeekBar {
                Layout.fillWidth: true
                Layout.maximumWidth: 760
                Layout.alignment: Qt.AlignHCenter
                position: home.position
                duration: home.duration
                onSeekRequested: (seconds) => home.seekTo(seconds)
            }

            // Open / Radio source buttons + Previous · Play/Pause · Stop · Next.
            TransportControls {
                Layout.alignment: Qt.AlignHCenter
                hasTrack: home.hasTrack
                playing: home.playing
                onOpenRequested: home.loadDemoTrack()
                onRadioRequested: {
                    home.statusMessage = "Radio — demo mode (no streaming backend)"
                }
                onPreviousRequested: home.cycleTrack(-1)
                onPlayPauseRequested: home.togglePlayback()
                onStopRequested: home.stopPlayback()
                onNextRequested: home.cycleTrack(1)
            }

            // Volume label + slider + live percentage (starts at 60%).
            VolumeControl {
                Layout.fillWidth: true
                Layout.maximumWidth: 420
                Layout.alignment: Qt.AlignHCenter
                initialPercent: home.volumePercent
                onVolumeChanged: (percent) => home.volumePercent = percent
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
