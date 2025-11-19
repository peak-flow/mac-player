import Foundation
import AVFoundation
import Combine

class AudioPlayerService: NSObject, ObservableObject {
    // MARK: - Published Properties
    @Published var songs: [Song] = []
    @Published var playlists: [Playlist] = []
    @Published var currentSong: Song?
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var volume: Float = 0.75
    @Published var currentPlaylist: Playlist?
    @Published var shuffleEnabled = false
    @Published var repeatMode: RepeatMode = .off

    // MARK: - Private Properties
    private var audioPlayer: AVAudioPlayer?
    private var timeObserverTimer: Timer?
    private var playbackQueue: [Song] = []
    private var currentQueueIndex = 0

    enum RepeatMode {
        case off
        case one
        case all
    }

    // MARK: - Initialization
    override init() {
        super.init()
        loadLibrary()
    }

    // MARK: - Playback Controls
    func play(song: Song) {
        currentSong = song
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: song.url)
            audioPlayer?.delegate = self
            audioPlayer?.volume = volume
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            isPlaying = true
            startTimeObserver()
        } catch {
            print("Error playing song: \(error)")
        }
    }

    func play() {
        audioPlayer?.play()
        isPlaying = true
        startTimeObserver()
    }

    func pause() {
        audioPlayer?.pause()
        isPlaying = false
        stopTimeObserver()
    }

    func togglePlayPause() {
        if isPlaying {
            pause()
        } else {
            if currentSong == nil && !songs.isEmpty {
                play(song: songs[0])
            } else {
                play()
            }
        }
    }

    func next() {
        if playbackQueue.isEmpty {
            guard !songs.isEmpty else { return }
            if let currentSong = currentSong,
               let currentIndex = songs.firstIndex(of: currentSong),
               currentIndex < songs.count - 1 {
                play(song: songs[currentIndex + 1])
            }
        } else {
            currentQueueIndex += 1
            if currentQueueIndex < playbackQueue.count {
                play(song: playbackQueue[currentQueueIndex])
            } else if repeatMode == .all {
                currentQueueIndex = 0
                play(song: playbackQueue[0])
            }
        }
    }

    func previous() {
        if currentTime > 3.0 {
            seek(to: 0)
        } else {
            if playbackQueue.isEmpty {
                guard !songs.isEmpty else { return }
                if let currentSong = currentSong,
                   let currentIndex = songs.firstIndex(of: currentSong),
                   currentIndex > 0 {
                    play(song: songs[currentIndex - 1])
                }
            } else {
                currentQueueIndex -= 1
                if currentQueueIndex >= 0 {
                    play(song: playbackQueue[currentQueueIndex])
                }
            }
        }
    }

    func seek(to time: TimeInterval) {
        audioPlayer?.currentTime = time
        currentTime = time
    }

    func setVolume(_ newVolume: Float) {
        volume = newVolume
        audioPlayer?.volume = newVolume
    }

    func toggleShuffle() {
        shuffleEnabled.toggle()
        updatePlaybackQueue()
    }

    func cycleRepeatMode() {
        switch repeatMode {
        case .off:
            repeatMode = .all
        case .all:
            repeatMode = .one
        case .one:
            repeatMode = .off
        }
    }

    // MARK: - Library Management
    func addSongs(from urls: [URL]) {
        let newSongs = urls.map { Song(url: $0) }
        songs.append(contentsOf: newSongs)
        saveLibrary()
    }

    func removeSong(_ song: Song) {
        songs.removeAll { $0.id == song.id }
        // Remove from all playlists
        for index in playlists.indices {
            playlists[index].removeSong(song.id)
        }
        saveLibrary()
    }

    func clearLibrary() {
        songs.removeAll()
        playlists.removeAll()
        saveLibrary()
    }

    // MARK: - Playlist Management
    func createPlaylist(name: String) {
        let playlist = Playlist(name: name)
        playlists.append(playlist)
        saveLibrary()
    }

    func deletePlaylist(_ playlist: Playlist) {
        playlists.removeAll { $0.id == playlist.id }
        if currentPlaylist?.id == playlist.id {
            currentPlaylist = nil
        }
        saveLibrary()
    }

    func addSongToPlaylist(song: Song, playlist: Playlist) {
        if let index = playlists.firstIndex(where: { $0.id == playlist.id }) {
            playlists[index].addSong(song.id)
            saveLibrary()
        }
    }

    func removeSongFromPlaylist(songID: UUID, playlist: Playlist) {
        if let index = playlists.firstIndex(where: { $0.id == playlist.id }) {
            playlists[index].removeSong(songID)
            saveLibrary()
        }
    }

    func playPlaylist(_ playlist: Playlist) {
        currentPlaylist = playlist
        playbackQueue = playlist.songIDs.compactMap { id in
            songs.first { $0.id == id }
        }
        if shuffleEnabled {
            playbackQueue.shuffle()
        }
        currentQueueIndex = 0
        if !playbackQueue.isEmpty {
            play(song: playbackQueue[0])
        }
    }

    func getSongsInPlaylist(_ playlist: Playlist) -> [Song] {
        playlist.songIDs.compactMap { id in
            songs.first { $0.id == id }
        }
    }

    // MARK: - Private Methods
    private func startTimeObserver() {
        timeObserverTimer?.invalidate()
        timeObserverTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            guard let self = self, let player = self.audioPlayer else { return }
            self.currentTime = player.currentTime
        }
    }

    private func stopTimeObserver() {
        timeObserverTimer?.invalidate()
        timeObserverTimer = nil
    }

    private func updatePlaybackQueue() {
        if let currentPlaylist = currentPlaylist {
            playPlaylist(currentPlaylist)
        }
    }

    // MARK: - Persistence
    private func saveLibrary() {
        let encoder = JSONEncoder()
        if let songsData = try? encoder.encode(songs) {
            UserDefaults.standard.set(songsData, forKey: "songs")
        }
        if let playlistsData = try? encoder.encode(playlists) {
            UserDefaults.standard.set(playlistsData, forKey: "playlists")
        }
    }

    private func loadLibrary() {
        let decoder = JSONDecoder()
        if let songsData = UserDefaults.standard.data(forKey: "songs"),
           let loadedSongs = try? decoder.decode([Song].self, from: songsData) {
            // Filter out songs whose files no longer exist
            songs = loadedSongs.filter { FileManager.default.fileExists(atPath: $0.url.path) }
        }
        if let playlistsData = UserDefaults.standard.data(forKey: "playlists"),
           let loadedPlaylists = try? decoder.decode([Playlist].self, from: playlistsData) {
            playlists = loadedPlaylists
        }
    }
}

// MARK: - AVAudioPlayerDelegate
extension AudioPlayerService: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if flag {
            switch repeatMode {
            case .off:
                next()
            case .one:
                if let currentSong = currentSong {
                    play(song: currentSong)
                }
            case .all:
                next()
            }
        }
    }
}
