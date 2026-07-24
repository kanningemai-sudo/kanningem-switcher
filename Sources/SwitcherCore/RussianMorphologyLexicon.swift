import Foundation

/// A small, read-only Hunspell recognizer for the bundled Russian dictionary.
///
/// The Russian source uses single-character flags and suffix rules only. Rather
/// than expanding every lemma into hundreds of thousands of strings at launch,
/// this type reverses the applicable suffix rules for the word being checked.
/// That keeps startup work and retained memory bounded while still recognizing
/// inflected nouns, adjectives, and verbs.
public final class RussianMorphologyLexicon: @unchecked Sendable {
  private struct DictionaryEntry {
    let word: String
    var flags: UInt32
  }

  private struct SuffixRule {
    let flag: UInt32
    let strip: String
    let addition: String
    let condition: AffixCondition
  }

  private struct AffixCondition {
    private enum Token {
      case any
      case literal(Character)
      case characterClass(String, negated: Bool)

      func matches(_ character: Character) -> Bool {
        switch self {
        case .any:
          return true
        case .literal(let expected):
          return character == expected
        case .characterClass(let members, let negated):
          return members.contains(character) != negated
        }
      }
    }

    private let tokens: [Token]

    init(_ source: Substring) throws {
      let characters = Array(source)
      var parsed: [Token] = []
      parsed.reserveCapacity(characters.count)

      var index = 0
      while index < characters.count {
        let character = characters[index]
        if character == "." {
          parsed.append(.any)
          index += 1
          continue
        }

        if character == "[" {
          guard
            let closingIndex = characters[(index + 1)...].firstIndex(of: "]")
          else {
            throw RussianMorphologyError.invalidAffixCondition(String(source))
          }

          var contentsIndex = index + 1
          let negated =
            contentsIndex < closingIndex && characters[contentsIndex] == "^"
          if negated {
            contentsIndex += 1
          }

          let members = String(characters[contentsIndex..<closingIndex])
          guard !members.isEmpty else {
            throw RussianMorphologyError.invalidAffixCondition(String(source))
          }
          parsed.append(.characterClass(members, negated: negated))
          index = closingIndex + 1
          continue
        }

        parsed.append(.literal(character))
        index += 1
      }

      tokens = parsed
    }

    func matchesEnd(of word: String) -> Bool {
      let characters = Array(word)
      guard characters.count >= tokens.count else {
        return false
      }

      let offset = characters.count - tokens.count
      for (tokenIndex, token) in tokens.enumerated()
      where !token.matches(characters[offset + tokenIndex]) {
        return false
      }
      return true
    }
  }

  private let entries: [DictionaryEntry]
  private let rulesByFinalCharacter: [Character: [SuffixRule]]
  private let emptyAdditionRules: [SuffixRule]

  public init(dictionaryURL: URL, affixURL: URL) throws {
    entries = try Self.loadEntries(from: dictionaryURL)

    let rules = try Self.loadRules(from: affixURL)
    var indexedRules: [Character: [SuffixRule]] = [:]
    var rulesWithEmptyAddition: [SuffixRule] = []

    for rule in rules {
      if let finalCharacter = rule.addition.last {
        indexedRules[finalCharacter, default: []].append(rule)
      } else {
        rulesWithEmptyAddition.append(rule)
      }
    }

    rulesByFinalCharacter = indexedRules
    emptyAdditionRules = rulesWithEmptyAddition
  }

  public func contains(_ word: String) -> Bool {
    let normalized = FrequencyLexicon.normalize(word)
    guard !normalized.isEmpty else {
      return false
    }

    if entry(for: normalized) != nil {
      return true
    }

    if let finalCharacter = normalized.last {
      for rule in rulesByFinalCharacter[finalCharacter] ?? []
      where matches(normalized, using: rule) {
        return true
      }
    }

    for rule in emptyAdditionRules where matches(normalized, using: rule) {
      return true
    }

    return false
  }

  private func matches(_ word: String, using rule: SuffixRule) -> Bool {
    guard word.hasSuffix(rule.addition) else {
      return false
    }

    let stemEnd = word.index(
      word.endIndex,
      offsetBy: -rule.addition.count
    )
    let dictionaryWord = String(word[..<stemEnd]) + rule.strip
    guard rule.condition.matchesEnd(of: dictionaryWord) else {
      return false
    }
    guard let entry = entry(for: dictionaryWord) else {
      return false
    }
    return entry.flags & rule.flag != 0
  }

  private func entry(for word: String) -> DictionaryEntry? {
    var lowerBound = 0
    var upperBound = entries.count

    while lowerBound < upperBound {
      let middle = lowerBound + (upperBound - lowerBound) / 2
      let entry = entries[middle]
      if entry.word == word {
        return entry
      }
      if entry.word < word {
        lowerBound = middle + 1
      } else {
        upperBound = middle
      }
    }

    return nil
  }

  private static func loadEntries(from url: URL) throws -> [DictionaryEntry] {
    let contents = try String(contentsOf: url, encoding: .utf8)
    let lines = contents.split(whereSeparator: \.isNewline)
    guard
      let firstLine = lines.first,
      let declaredCount = Int(firstLine.trimmingCharacters(in: .whitespaces))
    else {
      throw RussianMorphologyError.invalidDictionaryHeader
    }

    var parsed: [DictionaryEntry] = []
    parsed.reserveCapacity(declaredCount)

    for line in lines.dropFirst() {
      let value = line.split(whereSeparator: \.isWhitespace)[0]
      let word: Substring
      let flags: Substring?

      if let separator = value.firstIndex(of: "/") {
        word = value[..<separator]
        flags = value[value.index(after: separator)...]
      } else {
        word = value
        flags = nil
      }

      let normalized = FrequencyLexicon.normalize(String(word))
      guard !normalized.isEmpty else {
        continue
      }
      parsed.append(
        DictionaryEntry(
          word: normalized,
          flags: flagMask(for: flags ?? "")
        )
      )
    }

    parsed.sort { $0.word < $1.word }

    var merged: [DictionaryEntry] = []
    merged.reserveCapacity(parsed.count)
    for entry in parsed {
      if let lastIndex = merged.indices.last,
        merged[lastIndex].word == entry.word
      {
        merged[lastIndex].flags |= entry.flags
      } else {
        merged.append(entry)
      }
    }
    return merged
  }

  private static func loadRules(from url: URL) throws -> [SuffixRule] {
    let contents = try String(contentsOf: url, encoding: .utf8)
    var result: [SuffixRule] = []
    result.reserveCapacity(1_600)

    for line in contents.split(whereSeparator: \.isNewline) {
      let columns = line.split(whereSeparator: \.isWhitespace)
      guard columns.count >= 5, columns[0] == "SFX" else {
        continue
      }

      let flag = flagMask(for: columns[1])
      guard flag != 0 else {
        throw RussianMorphologyError.invalidAffixFlag(String(columns[1]))
      }

      result.append(
        SuffixRule(
          flag: flag,
          strip: columns[2] == "0" ? "" : String(columns[2]),
          addition: columns[3] == "0" ? "" : String(columns[3]),
          condition: try AffixCondition(columns[4])
        )
      )
    }

    guard !result.isEmpty else {
      throw RussianMorphologyError.missingSuffixRules
    }
    return result
  }

  private static func flagMask<S: StringProtocol>(for flags: S) -> UInt32 {
    var result: UInt32 = 0
    for scalar in flags.unicodeScalars {
      guard scalar.value >= 65, scalar.value <= 90 else {
        continue
      }
      result |= UInt32(1) << UInt32(scalar.value - 65)
    }
    return result
  }
}

public enum RussianMorphologyError: Error, LocalizedError {
  case invalidDictionaryHeader
  case invalidAffixCondition(String)
  case invalidAffixFlag(String)
  case missingSuffixRules

  public var errorDescription: String? {
    switch self {
    case .invalidDictionaryHeader:
      return "The Russian dictionary has an invalid header."
    case .invalidAffixCondition(let condition):
      return "The Russian dictionary has an invalid affix condition: \(condition)."
    case .invalidAffixFlag(let flag):
      return "The Russian dictionary has an invalid affix flag: \(flag)."
    case .missingSuffixRules:
      return "The Russian dictionary does not contain suffix rules."
    }
  }
}
