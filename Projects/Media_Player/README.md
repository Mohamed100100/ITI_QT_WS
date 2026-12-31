# Media Player

> **Project type:** Multi-screen Qt 6 Quick application with real audio playback through **Qt Multimedia**, a three-screen `StackView` and a seven-component player screen.
>
> **Goal:** implement the Audio Player layout from the reference screenshot as a working media player — open local files, play a network radio stream, seek, change volume and navigate between screens.

This project is part of [Projects](../README.md).

---

## Screenshot

![Media Player playing a local audio file](screenshots/media-player.png)

*Audio Player screen during playback: track metadata, elapsed/total time, pause control, volume and status bar.*

## Overview

Media Player opens with an animated splash screen, then shows the **Audio Player** screen matching the reference design: artwork disc with waveform, “Unknown Title / Unknown Artist / Unknown Type” metadata block, seek bar (`00:00`–`00:00`), **Open…** and **Radio** source buttons, circular Previous / Play-Pause / Stop / Next controls, volume slider (60% by default), and a bottom status bar. The **Info** button opens a read-only screen map.

The UI state lives in `HomeScreen.qml` and drives a real `MediaPlayer` + `AudioOutput` from `QtMultimedia`. Audio files are selected with `QtQuick.Dialogs.FileDialog`; radio streams are opened from a URL dialog.

```text
Main.qml (Window + StackView)
   │
   ▼ initialItem
SplashScreen ──(finished)──► replace ──► HomeScreen (Audio Player)
                                             │
                                             ├── openInfo() ──► push ──► InfoScreen
                                             │                              │
                                             │◄──────────── back() ─────────┘
                                             │
                    MediaPlayer + AudioOutput (play/pause/stop/seek/volume)
```

---

## Features

- **Real local playback:** Open… → native `FileDialog` → plays MP3/WAV/FLAC/OGG/M4A/AAC/Opus files via Qt Multimedia.
- **Radio streams:** Radio button opens a dialog for an `http(s)` stream URL; the stream is loaded into the same `MediaPlayer`.
- **Playlist navigation:** every opened file is appended to an in-memory playlist; Previous / Next cycle through opened tracks.
- **Transport controls:** Previous, Play/Pause (button glyph switches `▶` / `II`), Stop and Next.
- **Seek bar:** shows elapsed/total time; dragging previews the position and seeks the player on release.
- **Volume control:** slider 0–100% starts at 60%, updates `AudioOutput.volume` live and shows the value in the status bar.
- **Metadata support:** reads `MediaMetaData.Title`, `AlbumArtist` / `ContributingArtist` / `Author` and `AlbumTitle` when the file provides tags; otherwise derives the title from the filename.
- **Status feedback:** loading, ready, playing, paused, stopped, finished, invalid-media and playback-error messages.
- **Three screen types:** `SplashScreen` (boot + progress), `HomeScreen` (player), `InfoScreen` (screen inventory/structure), all hosted by one `StackView`.
- **Screenshot layout preserved:** 7 region components — `AppHeader`, `PlayerArtwork`, `TrackInfo`, `SeekBar`, `TransportControls`, `VolumeControl`, `StatusBar` (plus `InfoCard` used on the Info screen).
- **Design tokens:** colors, spacing, radii and font sizes come from the `Theme` QML singleton.

---

## Project structure

```text
Media_Player/
├── CMakeLists.txt        # appMediaPlayer, QML module MediaPlayer, Qt Multimedia + QuickDialogs2
├── main.cpp              # QGuiApplication + QQmlApplicationEngine, loads MediaPlayer/Main
├── Main.qml              # Window + StackView shell (Splash → Home → Info)
├── Theme.qml             # pragma Singleton design tokens
├── qmldir                # local preview registration for the Theme singleton
├── screens/
│   ├── SplashScreen.qml  # animated splash with progress bar + Skip
│   ├── HomeScreen.qml    # Audio Player UI + MediaPlayer + FileDialog/Radio dialog
│   └── InfoScreen.qml    # screen map, component map, structure, navigation flow
└── components/
    ├── AppHeader.qml
    ├── PlayerArtwork.qml
    ├── TrackInfo.qml
    ├── SeekBar.qml
    ├── TransportControls.qml
    ├── VolumeControl.qml
    ├── StatusBar.qml
    └── InfoCard.qml
```

---

## How it works

### Audio engine (`HomeScreen.qml`)

```qml
MediaPlayer {
    id: audioPlayer

    audioOutput: AudioOutput {
        id: audioOutput
        volume: home.volumePercent / 100
    }

    onPositionChanged: home.position = audioPlayer.position / 1000
    onDurationChanged: home.duration = audioPlayer.duration > 0
                                       ? audioPlayer.duration / 1000 : 0
    onMetaDataChanged: home.applyMetadata()
    // playbackStateChanged / mediaStatusChanged / errorOccurred update status
}
```

`MediaPlayer.position` and `duration` are milliseconds; the screen exposes seconds so `SeekBar` and `formatTime()` work in `mm:ss`.

### Opening media

| User action | Handler | Result |
|---|---|---|
| **Open…** | `openDialog.open()` → `openFile(selectedFile)` | Appends the URL to `playlist`, loads the last track |
| **Radio** | `radioDialog.open()` → `openStream(url)` | Replaces the playlist with the stream URL and starts playing |
| **Play / Pause** | `togglePlayback()` | Calls `audioPlayer.pause()` or `play()` |
| **Stop** | `stopPlayback()` | `audioPlayer.stop()`, resets position |
| **Previous / Next** | `cycleTrack(-1/1)` | Loads the neighbouring playlist entry and preserves play state |
| **Seek** | `seekTo(seconds)` | `audioPlayer.setPosition(seconds * 1000)` |
| **Volume** | `onVolumeChanged` | Updates `volumePercent` and `audioOutput.volume` |

### Metadata fallback

When a stream without tags is loaded, the screen shows a filename-derived title and `Unknown Artist`; once `metaDataChanged` fires, available tags replace the placeholders. If metadata changes while a track is already loaded, `applyMetadata()` updates the `TrackInfo` component without touching playback.

### Component data flow

`HomeScreen` owns all state; components are stateless:

- **Down:** properties (`trackTitle`, `position`, `duration`, `playing`, `volumePercent`, `message`).
- **Up:** signals (`seekRequested`, `openRequested`, `radioRequested`, `previousRequested`, `playPauseRequested`, `stopRequested`, `nextRequested`, `volumeChanged`, `openInfo`).
- **Navigation:** `Main.qml` is the only place that calls `stack.push()` / `stack.replace()` / `stack.pop()`.

---

## Build and run

### Requirements

- Qt 6.5 or newer (`qt_standard_project_setup(REQUIRES 6.5)`)
- CMake 3.16+
- Qt modules: `Qt6::Quick`, `Qt6::QuickControls2`, `Qt6::QuickLayouts`, `Qt6::QuickDialogs2`, **`Qt6::Multimedia`**
- A multimedia backend (on Linux the Qt FFmpeg backend is bundled with Qt; FFmpeg libraries must be available at runtime)
- A C++17 compiler

### Command line (Linux / Ninja)

```bash
cmake -S Projects/Media_Player -B /tmp/build-media \
      -G Ninja -DCMAKE_PREFIX_PATH=/path/to/Qt/6.x/gcc_64
cmake --build /tmp/build-media
/tmp/build-media/appMediaPlayer
```

Or open `Projects/Media_Player/CMakeLists.txt` in Qt Creator and run `appMediaPlayer`.

### Using the app

1. Wait for the splash screen (2 s) or click **Skip →**.
2. On the player screen click **Open…**, choose an audio file on disk, then press **▶**.
3. Drag the seek bar to jump; release to apply the new position.
4. Use **◀◀ / ■ / ▶▶** to navigate/stop the opened playlist; drag **Vol** to adjust volume.
5. Click **Radio**, enter a stream URL (for example an HTTP/Icecast stream) and click **OK**.
6. Click **Info** to view the screen inventory/component map, and **← Back to Player** to return.

---

## Notes and limitations

- **Playback codecs depend on the Qt Multimedia backend.** MP3/WAV/FLAC/OGG/AAC support depends on the installed FFmpeg/GStreamer plugins; an unsupported file shows `InvalidMedia` / playback error in the status bar.
- **Radio depends on the URL and network.** HTTPS/HTTP streams must be reachable and supported by FFmpeg; some streams require redirects or codecs that may fail.
- **Playlist is in memory only:** it contains files/streams opened during the current session and is not saved between runs.
- **No video output:** the project is an audio player; `MediaPlayer` has no `VideoOutput`.
- **Previous/Next only cycle opened sources**; if only one track is loaded they reload the same URL.
- **No gapless playback, shuffle, repeat or equalizer.**
- **Headless/offscreen environments:** the app runs and builds without audible output; real playback requires an audio device.
- **File dialog is native** (QuickDialogs2), so its appearance follows the desktop platform.

---

## Related chapters

- [12 — QML Code Organization](../../12.QML_Code_Organization/README.md) — screen inventory, decomposition and component APIs
- [12 / 07 — Multi-Screen App Structure](../../12.QML_Code_Organization/07.Multi_Screen_App_Structure/README.md) — original Audio Player case study layout
- [10 — Navigation Between Pages](../../10.Navigation_Between_Pages/README.md) — `StackView` push/pop/replace
- [09 — Qt Quick Controls](../../09.QuickControls/README.md) — `Button`, `RoundButton`, `Slider`, `Dialog`
- [06 — QML More Elements](../../06.QML_More_Elements/README.md) — dialogs and animations

---

**Parent:** [Projects](../README.md)
