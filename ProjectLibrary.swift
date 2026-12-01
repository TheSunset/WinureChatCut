import Foundation

struct ProjectLibrary {
    struct Entry: Identifiable, Equatable {
        let url: URL
        let created: Date?
        let modified: Date

        var id: URL { url }
        var name: String { url.deletingPathExtension().lastPathComponent }
    }

    let directory: URL

    static func local() throws -> ProjectLibrary {
        ProjectLibrary(directory: try StoragePaths.root().appendingPathComponent("Projects", isDirectory: true))
    }

    func list() throws -> [Entry] {
        let files = FileManager.default
        try files.createDirectory(at: directory, withIntermediateDirectories: true)
        let keys: Set<URLResourceKey> = [
            .isDirectoryKey, .isSymbolicLinkKey, .creationDateKey, .contentModificationDateKey
        ]
        return try files.contentsOfDirectory(at: directory, includingPropertiesForKeys: Array(keys), options: .skipsHiddenFiles)
            .compactMap { url -> Entry? in
                guard let values = try? url.resourceValues(forKeys: keys),
                      Self.isProject(url, metadata: values) else { return nil }
                return Entry(url: url, created: values.creationDate,
                             modified: values.contentModificationDate ?? .distantPast)
            }
            .sorted { ($0.modified, $0.name) > ($1.modified, $1.name) }
    }

    func create(_ document: ProjectDocument, named requested: String, preserving source: URL? = nil) throws -> URL {
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let name = try checkedName(requested)
        let original = try source.map { try FileWrapper(url: $0, options: []) }
        let package = try document.package(preserving: original)
        for index in 1...9999 {
            let candidate = path(index == 1 ? name : "\(name) \(index)")
            do {
                try publish(package, to: candidate)
                return candidate
            } catch let error as CocoaError where error.code == .fileWriteFileExists {
                continue
            }
        }
        throw CocoaError(.fileWriteFileExists)
    }

    func rename(_ entry: Entry, to name: String) throws {
        let file = try checked(entry)
        let destination = path(try checkedName(name))
        if destination.path == file.path { return }
        try FileManager.default.moveItem(at: file, to: destination)
    }

    func duplicate(_ entry: Entry) throws {
        let source = try checked(entry)
        _ = try create(ProjectDocument.load(source), named: "\(entry.name) 副本", preserving: source)
    }

    func trash(_ entry: Entry) throws {
        try FileManager.default.trashItem(at: checked(entry), resultingItemURL: nil)
    }

    func copy(_ entry: Entry, to destination: URL) throws {
        let source = try checked(entry)
        guard source.resolvingSymlinksInPath() != destination.resolvingSymlinksInPath() else {
            throw CocoaError(.fileWriteFileExists)
        }
        let document = try ProjectDocument.load(source)
        let original = try FileWrapper(url: source, options: [])
        try document.package(preserving: original).write(to: destination, options: .atomic, originalContentsURL: nil)
    }

    private func checked(_ entry: Entry) throws -> URL {
        let keys: Set<URLResourceKey> = [.isDirectoryKey, .isSymbolicLinkKey]
        let values = try entry.url.resourceValues(forKeys: keys)
        guard entry.url.deletingLastPathComponent().standardizedFileURL.path == directory.standardizedFileURL.path,
              Self.isProject(entry.url, metadata: values) else { throw CocoaError(.fileReadNoPermission) }
        return entry.url
    }

    private func checkedName(_ input: String) throws -> String {
        let name = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, name.utf8.count <= 180, !name.hasPrefix("."),
              name.rangeOfCharacter(from: CharacterSet(charactersIn: "/:\\").union(.controlCharacters)) == nil else {
            throw CocoaError(.fileWriteInvalidFileName)
        }
        return name
    }

    private func path(_ name: String) -> URL {
        directory.appendingPathComponent(name).appendingPathExtension(ProjectDocument.packageExtension)
    }

    private static func isProject(_ url: URL, metadata: URLResourceValues) -> Bool {
        url.pathExtension.lowercased() == ProjectDocument.packageExtension
            && metadata.isDirectory == true && metadata.isSymbolicLink != true
    }

    private func publish(_ package: FileWrapper, to destination: URL) throws {
        let files = FileManager.default
        if files.fileExists(atPath: destination.path) { throw CocoaError(.fileWriteFileExists) }
        let staging = directory.appendingPathComponent(".project-\(UUID())", isDirectory: true)
        defer { try? files.removeItem(at: staging) }
        try package.write(to: staging, options: [], originalContentsURL: nil)
        try files.moveItem(at: staging, to: destination)
    }
}
