import UIKit

enum PhotoStorageService {
    private static var folder: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let url = docs.appendingPathComponent("JournalPhotos", isDirectory: true)
        if !FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        }
        return url
    }

    static func saveJPEG(_ data: Data, id: UUID = UUID()) -> String? {
        let name = "\(id.uuidString).jpg"
        let url = folder.appendingPathComponent(name)
        do {
            try data.write(to: url, options: .atomic)
            return name
        } catch {
            return nil
        }
    }

    static func loadImage(fileName: String) -> UIImage? {
        let url = folder.appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    static func delete(fileName: String) {
        let url = folder.appendingPathComponent(fileName)
        try? FileManager.default.removeItem(at: url)
    }

    static func deleteAll(fileNames: [String]) {
        fileNames.forEach { delete(fileName: $0) }
    }
}
