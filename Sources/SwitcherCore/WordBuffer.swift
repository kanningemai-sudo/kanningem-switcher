import Foundation

public struct WordBuffer: Sendable {
  public private(set) var value = ""
  public let maximumLength: Int

  public init(maximumLength: Int = 64) {
    self.maximumLength = maximumLength
  }

  @discardableResult
  public mutating func append(_ text: String) -> Bool {
    guard !text.isEmpty else {
      return false
    }
    guard text.allSatisfy(KeyboardLayoutMapper.isWordCharacter) else {
      return false
    }

    value.append(contentsOf: text)
    if value.count > maximumLength {
      value = String(value.suffix(maximumLength))
    }
    return true
  }

  public mutating func deleteLast() {
    if !value.isEmpty {
      value.removeLast()
    }
  }

  public mutating func consume() -> String {
    defer { value.removeAll(keepingCapacity: true) }
    return value
  }

  public mutating func reset() {
    value.removeAll(keepingCapacity: true)
  }
}
