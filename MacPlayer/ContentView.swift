import SwiftUI

struct ContentView: View {
    @EnvironmentObject var audioPlayer: AudioPlayerService
    @State private var selectedView: ViewType = .library
    @State private var selectedPlaylist: Playlist?

    enum ViewType {
        case library
        case playlist
    }

    var body: some View {
        NavigationSplitView {
            // Sidebar
            List(selection: $selectedView) {
                Section("Library") {
                    NavigationLink(value: ViewType.library) {
                        Label("All Songs", systemImage: "music.note.list")
                    }
                }

                Section("Playlists") {
                    ForEach(audioPlayer.playlists) { playlist in
                        Button(action: {
                            selectedView = .playlist
                            selectedPlaylist = playlist
                        }) {
                            Label(playlist.name, systemImage: "music.note.list")
                        }
                        .contextMenu {
                            Button("Play") {
                                audioPlayer.playPlaylist(playlist)
                            }
                            Button("Delete", role: .destructive) {
                                audioPlayer.deletePlaylist(playlist)
                            }
                        }
                    }

                    Button(action: createPlaylist) {
                        Label("New Playlist", systemImage: "plus")
                    }
                }
            }
            .navigationSplitViewColumnWidth(min: 200, ideal: 250, max: 300)
            .toolbar {
                ToolbarItem {
                    Button(action: importSongs) {
                        Label("Import", systemImage: "plus.circle")
                    }
                }
            }
        } detail: {
            // Main content
            VStack(spacing: 0) {
                if selectedView == .library {
                    LibraryView()
                } else if let playlist = selectedPlaylist {
                    PlaylistView(playlist: playlist)
                }

                Divider()

                PlayerControlsView()
                    .padding()
                    .background(Color(NSColor.controlBackgroundColor))
            }
        }
    }

    private func importSongs() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.audio, .mp3, .mpeg4Audio, .wav, .aiff]
        panel.message = "Select audio files to import"

        if panel.runModal() == .OK {
            audioPlayer.addSongs(from: panel.urls)
        }
    }

    private func createPlaylist() {
        let alert = NSAlert()
        alert.messageText = "Create New Playlist"
        alert.informativeText = "Enter a name for your playlist:"
        alert.alertStyle = .informational

        let textField = NSTextField(frame: NSRect(x: 0, y: 0, width: 200, height: 24))
        textField.placeholderString = "Playlist Name"
        alert.accessoryView = textField

        alert.addButton(withTitle: "Create")
        alert.addButton(withTitle: "Cancel")

        if alert.runModal() == .alertFirstButtonReturn {
            let name = textField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if !name.isEmpty {
                audioPlayer.createPlaylist(name: name)
            }
        }
    }
}
