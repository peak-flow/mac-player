# MacPlayer

A native macOS music player application for playing local audio files with playlist support. Built with SwiftUI and AVFoundation.

## Features

- **Local Music Library**: Import and manage your local audio files (MP3, M4A, WAV, AIFF)
- **Playlist Management**: Create, edit, and organize custom playlists
- **Full Playback Controls**: Play, pause, skip, shuffle, and repeat
- **Music Organization**: Sort and search your library by title, artist, album, or date added
- **Persistent Library**: Your music library and playlists are automatically saved
- **Clean Interface**: Modern macOS design using SwiftUI

## Requirements

- macOS 13.0 or later
- Xcode 15.0 or later (for building from source)

## Building the App

1. Clone this repository:
   ```bash
   git clone <repository-url>
   cd mac-player
   ```

2. Open the project in Xcode:
   ```bash
   open MacPlayer.xcodeproj
   ```

3. Build and run:
   - Select "MacPlayer" scheme
   - Press `Cmd + R` to build and run
   - Or select `Product > Run` from the menu

## Usage

### Importing Music

1. Click the **Import** button (+ icon) in the toolbar
2. Select one or multiple audio files from your computer
3. The songs will be added to your library with metadata automatically extracted

### Playing Music

- **Play a song**: Double-click any song in the library or playlist
- **Play/Pause**: Click the play/pause button in the player controls
- **Next/Previous**: Use the forward and backward buttons
- **Seek**: Drag the progress slider to jump to any position
- **Volume**: Adjust using the volume slider

### Managing Playlists

1. **Create a playlist**: Click "New Playlist" in the sidebar
2. **Add songs**: Right-click a song and select "Add to Playlist"
3. **Play a playlist**: Click on the playlist in the sidebar, then click "Play"
4. **Remove songs**: Right-click a song in the playlist and select "Remove from Playlist"
5. **Delete a playlist**: Right-click the playlist in the sidebar and select "Delete"

### Playback Features

- **Shuffle**: Click the shuffle button to randomize playback order
- **Repeat**: Click the repeat button to cycle through:
  - Repeat Off
  - Repeat All (loop the entire playlist)
  - Repeat One (loop the current song)

### Library Features

- **Search**: Use the search bar to filter songs by title, artist, or album
- **Sort**: Use the sort dropdown to organize by title, artist, album, or date added
- **Remove songs**: Right-click a song and select "Remove from Library"

## Architecture

### Project Structure

```
MacPlayer/
├── MacPlayerApp.swift          # App entry point
├── ContentView.swift           # Main app layout with sidebar
├── Models/
│   ├── Song.swift             # Song model with metadata
│   └── Playlist.swift         # Playlist model
├── Views/
│   ├── LibraryView.swift      # Main library view with search/sort
│   ├── PlayerControlsView.swift # Player controls bar
│   └── PlaylistView.swift     # Playlist detail view
└── Services/
    └── AudioPlayerService.swift # Audio playback and library management
```

### Key Components

- **AudioPlayerService**: Manages audio playback using AVFoundation, maintains the music library, and handles playlist operations
- **Song**: Represents a music file with metadata extracted from the audio file
- **Playlist**: Represents a collection of songs with ordering
- **SwiftUI Views**: Modern, reactive UI components

### Data Persistence

The app uses `UserDefaults` to persist:
- Music library (song metadata and file URLs)
- Playlists and their contents

Note: Only metadata is saved, not the audio files themselves. Files must remain at their original locations.

## Supported Audio Formats

- MP3 (.mp3)
- AAC/M4A (.m4a, .aac)
- WAV (.wav)
- AIFF (.aiff, .aif)

## Privacy & Permissions

The app requires permission to access audio files you select. It uses App Sandbox with user-selected file access only. No data is collected or transmitted.

## Keyboard Shortcuts

- `Space`: Play/Pause
- `→`: Next track
- `←`: Previous track
- `Cmd + I`: Import songs

## Future Enhancements

Potential features for future versions:
- Album artwork display
- Equalizer
- Smart playlists
- Export playlists
- iTunes library import
- Keyboard shortcuts customization
- Mini player mode
- Dark mode optimization

## License

This project is provided as-is for educational and personal use.

## Troubleshooting

### Songs not appearing after import
- Ensure the audio files are in a supported format
- Check that the files haven't been moved or deleted

### Playback issues
- Verify the audio file isn't corrupted
- Check system volume settings
- Ensure no other audio app is blocking playback

### Lost library after restart
- The app saves to UserDefaults automatically
- If files were moved, they won't appear (security limitation)
- Consider keeping music in a dedicated folder

## Credits

Built with:
- SwiftUI for the user interface
- AVFoundation for audio playback
- macOS native frameworks
