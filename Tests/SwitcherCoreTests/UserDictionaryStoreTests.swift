import Foundation
import Testing

@testable import SwitcherCore

struct UserDictionaryStoreTests {
  @Test func persistsWordsAcrossStoreInstances() throws {
    let fileURL = temporaryDictionaryURL()
    defer {
      try? FileManager.default.removeItem(
        at: fileURL.deletingLastPathComponent()
      )
    }

    let first = UserDictionaryStore(fileURL: fileURL)
    #expect(try first.add("  RainBrain  "))
    #expect(!first.words.contains("  RainBrain  "))
    #expect(first.words.contains("RainBrain"))

    let reloaded = UserDictionaryStore(fileURL: fileURL)
    #expect(reloaded.words == ["RainBrain"])
  }

  @Test func ignoresEmptyAndDuplicateWords() throws {
    let fileURL = temporaryDictionaryURL()
    defer {
      try? FileManager.default.removeItem(
        at: fileURL.deletingLastPathComponent()
      )
    }

    let store = UserDictionaryStore(fileURL: fileURL)
    #expect(!(try store.add("   ")))
    #expect(try store.add("ClaudeCode"))
    #expect(!(try store.add("ClaudeCode")))
    #expect(store.words == ["ClaudeCode"])
  }

  @Test func removingAWordPersists() throws {
    let fileURL = temporaryDictionaryURL()
    defer {
      try? FileManager.default.removeItem(
        at: fileURL.deletingLastPathComponent()
      )
    }

    let store = UserDictionaryStore(fileURL: fileURL)
    try store.replace(with: ["RainBrain", "Kanningem"])
    try store.remove("RainBrain")

    let reloaded = UserDictionaryStore(fileURL: fileURL)
    #expect(reloaded.words == ["Kanningem"])
  }

  private func temporaryDictionaryURL() -> URL {
    FileManager.default.temporaryDirectory
      .appendingPathComponent(
        "KanningemSwitcherTests-\(UUID().uuidString)",
        isDirectory: true
      )
      .appendingPathComponent("user_dictionary.txt")
  }
}
