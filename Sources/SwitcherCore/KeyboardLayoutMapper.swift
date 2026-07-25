import Foundation

public struct KeyboardLayoutMapper: Sendable {
  private let englishToRussian: [Character: Character]
  private let russianToEnglish: [Character: Character]

  public init() {
    let english = "`qwertyuiop[]asdfghjkl;'zxcvbnm,."
    let russian = "ёйцукенгшщзхъфывапролджэячсмитьбю"
    let shiftedEnglish = "~QWERTYUIOP{}ASDFGHJKL:\"ZXCVBNM<>"
    let shiftedRussian = "ЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ"

    var forward: [Character: Character] = [:]
    for (left, right) in zip(english, russian) {
      forward[left] = right
    }
    for (left, right) in zip(shiftedEnglish, shiftedRussian) {
      forward[left] = right
    }
    englishToRussian = forward
    russianToEnglish = Dictionary(uniqueKeysWithValues: forward.map { ($1, $0) })
  }

  public func convert(_ text: String, from source: InputLanguage) -> String? {
    let table = source == .english ? englishToRussian : russianToEnglish
    var output = ""
    var convertedLetters = 0

    for character in text {
      if let mapped = table[character] {
        output.append(mapped)
        convertedLetters += 1
      } else if character.isNumber || Self.allowedJoiners.contains(character) {
        output.append(character)
      } else {
        return nil
      }
    }

    return convertedLetters > 0 ? output : nil
  }

  public func dominantLanguage(of text: String) -> InputLanguage? {
    var latin = 0
    var cyrillic = 0

    for scalar in text.unicodeScalars {
      if CharacterSet(charactersIn: "A"..."Z").contains(scalar)
        || CharacterSet(charactersIn: "a"..."z").contains(scalar)
      {
        latin += 1
      } else if Self.isCyrillic(scalar) {
        cyrillic += 1
      }
    }

    guard latin > 0 || cyrillic > 0, latin == 0 || cyrillic == 0 else {
      return nil
    }
    return latin > 0 ? .english : .russian
  }

  public static func isWordCharacter(_ character: Character) -> Bool {
    character.unicodeScalars.allSatisfy {
      CharacterSet.letters.contains($0)
        || CharacterSet.decimalDigits.contains($0)
        || allowedJoiners.contains(character)
        || layoutLetterPunctuation.contains(character)
    }
  }

  private static let allowedJoiners: Set<Character> = ["-", "_", "'", "’"]
  static let layoutLetterPunctuation: Set<Character> = [
    "`", "~", "[", "{", "]", "}", ";", ":", "'", "\"", ",", "<", ".", ">",
  ]

  private static func isCyrillic(_ scalar: UnicodeScalar) -> Bool {
    switch scalar.value {
    case 0x0400...0x04FF, 0x0500...0x052F:
      return true
    default:
      return false
    }
  }
}
