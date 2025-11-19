import SwiftUI

struct PlayerControlsView: View {
    @EnvironmentObject var audioPlayer: AudioPlayerService

    var body: some View {
        VStack(spacing: 12) {
            // Progress bar
            HStack(spacing: 8) {
                Text(formatTime(audioPlayer.currentTime))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(width: 45, alignment: .trailing)
                    .monospacedDigit()

                Slider(
                    value: Binding(
                        get: { audioPlayer.currentTime },
                        set: { audioPlayer.seek(to: $0) }
                    ),
                    in: 0...(audioPlayer.currentSong?.duration ?? 0)
                )
                .disabled(audioPlayer.currentSong == nil)

                Text(formatTime(audioPlayer.currentSong?.duration ?? 0))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(width: 45, alignment: .leading)
                    .monospacedDigit()
            }

            // Control buttons and info
            HStack(spacing: 20) {
                // Song info
                HStack(spacing: 12) {
                    Image(systemName: "music.note")
                        .font(.title2)
                        .foregroundColor(.secondary)
                        .frame(width: 40, height: 40)
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(4)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(audioPlayer.currentSong?.title ?? "No song playing")
                            .font(.headline)
                            .lineLimit(1)
                        Text(audioPlayer.currentSong?.artist ?? "")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }
                    .frame(width: 200, alignment: .leading)
                }

                Spacer()

                // Playback controls
                HStack(spacing: 16) {
                    // Shuffle
                    Button(action: {
                        audioPlayer.toggleShuffle()
                    }) {
                        Image(systemName: "shuffle")
                            .font(.system(size: 14))
                            .foregroundColor(audioPlayer.shuffleEnabled ? .accentColor : .secondary)
                    }
                    .buttonStyle(.plain)
                    .help("Shuffle")

                    // Previous
                    Button(action: {
                        audioPlayer.previous()
                    }) {
                        Image(systemName: "backward.fill")
                            .font(.system(size: 20))
                    }
                    .buttonStyle(.plain)
                    .disabled(audioPlayer.currentSong == nil)
                    .help("Previous")

                    // Play/Pause
                    Button(action: {
                        audioPlayer.togglePlayPause()
                    }) {
                        Image(systemName: audioPlayer.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                            .font(.system(size: 40))
                    }
                    .buttonStyle(.plain)
                    .help(audioPlayer.isPlaying ? "Pause" : "Play")

                    // Next
                    Button(action: {
                        audioPlayer.next()
                    }) {
                        Image(systemName: "forward.fill")
                            .font(.system(size: 20))
                    }
                    .buttonStyle(.plain)
                    .disabled(audioPlayer.currentSong == nil)
                    .help("Next")

                    // Repeat
                    Button(action: {
                        audioPlayer.cycleRepeatMode()
                    }) {
                        Image(systemName: repeatIcon)
                            .font(.system(size: 14))
                            .foregroundColor(audioPlayer.repeatMode != .off ? .accentColor : .secondary)
                    }
                    .buttonStyle(.plain)
                    .help(repeatHelpText)
                }

                Spacer()

                // Volume control
                HStack(spacing: 8) {
                    Image(systemName: volumeIcon)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .frame(width: 16)

                    Slider(
                        value: Binding(
                            get: { audioPlayer.volume },
                            set: { audioPlayer.setVolume($0) }
                        ),
                        in: 0...1
                    )
                    .frame(width: 100)
                }
            }
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private var volumeIcon: String {
        if audioPlayer.volume == 0 {
            return "speaker.slash.fill"
        } else if audioPlayer.volume < 0.33 {
            return "speaker.fill"
        } else if audioPlayer.volume < 0.66 {
            return "speaker.wave.1.fill"
        } else {
            return "speaker.wave.2.fill"
        }
    }

    private var repeatIcon: String {
        switch audioPlayer.repeatMode {
        case .off:
            return "repeat"
        case .all:
            return "repeat"
        case .one:
            return "repeat.1"
        }
    }

    private var repeatHelpText: String {
        switch audioPlayer.repeatMode {
        case .off:
            return "Repeat Off"
        case .all:
            return "Repeat All"
        case .one:
            return "Repeat One"
        }
    }
}
