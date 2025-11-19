import SwiftUI

struct LibraryView: View {
    @EnvironmentObject var audioPlayer: AudioPlayerService
    @State private var searchText = ""
    @State private var sortOrder: SortOrder = .dateAdded

    enum SortOrder: String, CaseIterable {
        case title = "Title"
        case artist = "Artist"
        case album = "Album"
        case dateAdded = "Date Added"
    }

    var filteredSongs: [Song] {
        let songs = audioPlayer.songs
        let filtered = searchText.isEmpty ? songs : songs.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.artist.localizedCaseInsensitiveContains(searchText) ||
            $0.album.localizedCaseInsensitiveContains(searchText)
        }

        return filtered.sorted { song1, song2 in
            switch sortOrder {
            case .title:
                return song1.title < song2.title
            case .artist:
                return song1.artist < song2.artist
            case .album:
                return song1.album < song2.album
            case .dateAdded:
                return song1.dateAdded > song2.dateAdded
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Library")
                    .font(.title)
                    .fontWeight(.bold)

                Spacer()

                Picker("Sort by", selection: $sortOrder) {
                    ForEach(SortOrder.allCases, id: \.self) { order in
                        Text(order.rawValue).tag(order)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 150)
            }
            .padding()

            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search", text: $searchText)
                    .textFieldStyle(.plain)
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(8)
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(8)
            .padding(.horizontal)
            .padding(.bottom)

            // Song list
            if filteredSongs.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "music.note")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)
                    Text(searchText.isEmpty ? "No songs in library" : "No results")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Table(filteredSongs) {
                    TableColumn("Title") { song in
                        HStack {
                            if audioPlayer.currentSong?.id == song.id {
                                Image(systemName: audioPlayer.isPlaying ? "speaker.wave.2.fill" : "speaker.fill")
                                    .foregroundColor(.accentColor)
                                    .font(.caption)
                            }
                            Text(song.title)
                                .fontWeight(audioPlayer.currentSong?.id == song.id ? .semibold : .regular)
                        }
                    }

                    TableColumn("Artist") { song in
                        Text(song.artist)
                            .foregroundColor(.secondary)
                    }

                    TableColumn("Album") { song in
                        Text(song.album)
                            .foregroundColor(.secondary)
                    }

                    TableColumn("Duration") { song in
                        Text(song.formattedDuration)
                            .foregroundColor(.secondary)
                    }
                    .width(60)
                }
                .onTapGesture { location in
                    // Double click not supported in Table, using contextMenu
                }
                .contextMenu(forSelectionType: Song.ID.self) { items in
                    if items.count == 1, let songID = items.first,
                       let song = filteredSongs.first(where: { $0.id == songID }) {
                        Button("Play") {
                            audioPlayer.play(song: song)
                        }
                        Divider()
                        Menu("Add to Playlist") {
                            ForEach(audioPlayer.playlists) { playlist in
                                Button(playlist.name) {
                                    audioPlayer.addSongToPlaylist(song: song, playlist: playlist)
                                }
                            }
                            if audioPlayer.playlists.isEmpty {
                                Text("No playlists")
                            }
                        }
                        Divider()
                        Button("Remove from Library", role: .destructive) {
                            audioPlayer.removeSong(song)
                        }
                    }
                } primaryAction: { items in
                    if let songID = items.first,
                       let song = filteredSongs.first(where: { $0.id == songID }) {
                        audioPlayer.play(song: song)
                    }
                }
            }
        }
    }
}
