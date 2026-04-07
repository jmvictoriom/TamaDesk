import Foundation

public struct PetStore {
    private let fileURL: URL

    public init(directory: URL) {
        self.fileURL = directory.appendingPathComponent("pet-state.json")
    }

    public static var defaultDirectory: URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return appSupport.appendingPathComponent("TamaDesk")
    }

    public func save(_ state: PetState) throws {
        let dir = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(state)
        try data.write(to: fileURL, options: .atomic)
    }

    public func load() throws -> PetState {
        let data = try Data(contentsOf: fileURL)
        return try JSONDecoder().decode(PetState.self, from: data)
    }
}
