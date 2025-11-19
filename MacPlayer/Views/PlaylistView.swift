import SwiftUI

struct PlaylistView: View {
    @EnvironmentObject var audioPlayer: AudioPlayerService
    let playlist: Playlist

    var playlistSongs: [Song] {
        audioPlayer.getSongsInPlaylist(playlist)
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(playlist.name)
                        .font(.title)
                        .fontWeight(.bold)
                    Text("\(playlistSongs.count) songs")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                if !playlistSongs.isEmpty {
                    Button(action: {
                        audioPlayer.playPlaylist(playlist)
                    }) {
                        Label("Play", systemImage: "play.fill")
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()

            Divider()

            // Song list
            if playlistSongs.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "music.note")
                        .font(.system(size: 60))
                        .foregroundColor(.secondary)
                    Text("No songs in this playlist")
                        .font(.title3)
                        .foregroundColor(.secondary)
                    Text("Add songs from your library")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                Table(playlistSongs) {
                    TableColumn("#") { song in
                        if let index = playlistSongs.firstIndex(of: song) {
                            Text("\(index + 1)")
                                .foregroundColor(.secondary)
                        }
                    }
                    .width(30)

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
                .contextMenu(forSelectionType: Song.ID.self) { items in
                    if items.count == 1, let songID = items.first,
                       let song = playlistSongs.first(where: { $0.id == songID }) {
                        Button("Play") {
                            audioPlayer.play(song: song)
                        }
                        Divider()
                        Button("Remove from Playlist", role: .destructive) {
                            audioPlayer.removeSongFromPlaylist(songID: song.id, playlist: playlist)
                        }
                    }
                } primaryAction: { items in
                    if let songID = items.first,
                       let song = playlistSongs.first(where: { $0.id == songID }) {
                        audioPlayer.play(song: song)
                    }
                }
            }
        }
    }
}
