import Foundation

struct Playlist: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var songIDs: [UUID]
    var dateCreated: Date
    var dateModified: Date

    init(name: String, songIDs: [UUID] = []) {
        self.id = UUID()
        self.name = name
        self.songIDs = songIDs
        self.dateCreated = Date()
        self.dateModified = Date()
    }

    mutating func addSong(_ songID: UUID) {
        songIDs.append(songID)
        dateModified = Date()
    }

    mutating func removeSong(_ songID: UUID) {
        songIDs.removeAll { $0 == songID }
        dateModified = Date()
    }

    mutating func moveSong(from: IndexSet, to: Int) {
        songIDs.move(fromOffsets: from, toOffset: to)
        dateModified = Date()
    }
}
