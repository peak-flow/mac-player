import Foundation
import AVFoundation

struct Song: Identifiable, Codable, Equatable {
    let id: UUID
    let url: URL
    var title: String
    var artist: String
    var album: String
    var duration: TimeInterval
    var dateAdded: Date

    init(url: URL) {
        self.id = UUID()
        self.url = url
        self.dateAdded = Date()

        // Extract metadata from audio file
        let asset = AVAsset(url: url)
        self.duration = asset.duration.seconds

        var extractedTitle = url.deletingPathExtension().lastPathComponent
        var extractedArtist = "Unknown Artist"
        var extractedAlbum = "Unknown Album"

        // Try to get metadata
        let metadata = asset.metadata
        for item in metadata {
            guard let commonKey = item.commonKey?.rawValue,
                  let value = item.value as? String else { continue }

            switch commonKey {
            case "title":
                extractedTitle = value
            case "artist":
                extractedArtist = value
            case "albumName":
                extractedAlbum = value
            default:
                break
            }
        }

        self.title = extractedTitle
        self.artist = extractedArtist
        self.album = extractedAlbum
    }

    var formattedDuration: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
