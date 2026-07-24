import Foundation

public final class UserDictionaryStore {
  public private(set) var words: Set<String>
  public let fileURL: URL

  public init(fileURL: URL? = nil) {
    if let fileURL {
      self.fileURL = fileURL
    } else {
      let support = FileManager.default.urls(
        for: .applicationSupportDirectory,
        in: .userDomainMask
      ).first!
      self.fileURL =
        support
        .appendingPathComponent("KanningemSwitcher", isDirectory: true)
        .appendingPathComponent("user_dictionary.txt")
    }

    words = []
    load()
  }

  @discardableResult
  public func add(_ word: String) throws -> Bool {
    let normalized = word.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !normalized.isEmpty else {
      return false
    }
    let inserted = words.insert(normalized).inserted
    if inserted {
      try save()
    }
    return inserted
  }

  public func remove(_ word: String) throws {
    words.remove(word)
    try save()
  }

  public func replace(with newWords: Set<String>) throws {
    words = Set(
      newWords
        .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        .filter { !$0.isEmpty }
    )
    try save()
  }

  private func load() {
    guard let contents = try? String(contentsOf: fileURL, encoding: .utf8) else {
      return
    }
    words = Set(
      contents
        .split(whereSeparator: \.isNewline)
        .map(String.init)
        .filter { !$0.isEmpty }
    )
  }

  private func save() throws {
    try FileManager.default.createDirectory(
      at: fileURL.deletingLastPathComponent(),
      withIntermediateDirectories: true
    )
    let body = words.sorted().joined(separator: "\n") + (words.isEmpty ? "" : "\n")
    try body.write(to: fileURL, atomically: true, encoding: .utf8)
  }
}
