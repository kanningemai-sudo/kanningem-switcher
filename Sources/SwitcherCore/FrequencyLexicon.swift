import Foundation

public final class FrequencyLexicon: @unchecked Sendable {
  private let frequencies: [InputLanguage: [String: Int]]
  private let technicalWords: Set<String>
  private let russianMorphology: RussianMorphologyLexicon?

  public init(
    english: [String: Int],
    russian: [String: Int],
    technicalWords: Set<String> = [],
    russianMorphology: RussianMorphologyLexicon? = nil
  ) {
    frequencies = [
      .english: english,
      .russian: russian,
    ]
    self.technicalWords = Set(technicalWords.map(Self.normalize))
    self.russianMorphology = russianMorphology
  }

  public static func bundled() throws -> FrequencyLexicon {
    let resourceBundle: Bundle
    if let resourcesURL = Bundle.main.resourceURL?
      .appendingPathComponent("KanningemSwitcher_SwitcherCore.bundle"),
      let packagedBundle = Bundle(url: resourcesURL)
    {
      resourceBundle = packagedBundle
    } else {
      resourceBundle = Bundle.module
    }

    guard
      let englishURL = resourceURL(
        in: resourceBundle,
        forResource: "en",
        withExtension: "tsv"
      ),
      let russianURL = resourceURL(
        in: resourceBundle,
        forResource: "ru",
        withExtension: "tsv"
      ),
      let technicalURL = resourceURL(
        in: resourceBundle,
        forResource: "technical_words",
        withExtension: "txt"
      ),
      let russianDictionaryURL = resourceURL(
        in: resourceBundle,
        forResource: "index",
        withExtension: "dic",
        subdirectory: "RussianMorphology"
      ),
      let russianAffixURL = resourceURL(
        in: resourceBundle,
        forResource: "index",
        withExtension: "aff",
        subdirectory: "RussianMorphology"
      )
    else {
      throw LexiconError.missingBundledResources
    }

    return FrequencyLexicon(
      english: try loadFrequencyFile(englishURL),
      russian: try loadFrequencyFile(russianURL),
      technicalWords: try loadWordFile(technicalURL),
      russianMorphology: try RussianMorphologyLexicon(
        dictionaryURL: russianDictionaryURL,
        affixURL: russianAffixURL
      )
    )
  }

  private static func resourceURL(
    in bundle: Bundle,
    forResource name: String,
    withExtension fileExtension: String,
    subdirectory: String = "Frequency"
  ) -> URL? {
    bundle.url(
      forResource: name,
      withExtension: fileExtension,
      subdirectory: subdirectory
    ) ?? bundle.url(forResource: name, withExtension: fileExtension)
  }

  public func frequency(of word: String, language: InputLanguage) -> Int {
    frequencies[language]?[Self.normalize(word)] ?? 0
  }

  public func isTechnical(_ word: String) -> Bool {
    technicalWords.contains(Self.normalize(word))
  }

  public func score(
    _ word: String,
    language: InputLanguage,
    userWords: Set<String>
  ) -> LexiconScore {
    let normalized = Self.normalize(word)
    let frequency = frequencies[language]?[normalized] ?? 0
    let isTechnical = technicalWords.contains(normalized)
    let normalizedUserWords = Set(userWords.map(Self.normalize))
    let isUserWord = normalizedUserWords.contains(normalized)
    let isMorphological =
      language == .russian && russianMorphology?.contains(normalized) == true

    var score = 0.0
    if frequency > 0 {
      score += log10(Double(frequency) + 1) * 3.0
    }
    if isTechnical {
      score += 35.0
    }
    if isUserWord {
      score += 45.0
    }
    if isMorphological {
      score = max(score, 12.0)
    }

    return LexiconScore(
      score: score,
      recognized: frequency > 0 || isTechnical || isUserWord || isMorphological,
      frequency: frequency,
      isTechnical: isTechnical,
      isUserWord: isUserWord,
      isMorphological: isMorphological
    )
  }

  public static func normalize(_ word: String) -> String {
    word.precomposedStringWithCanonicalMapping.lowercased()
  }

  private static func loadFrequencyFile(_ url: URL) throws -> [String: Int] {
    let contents = try String(contentsOf: url, encoding: .utf8)
    var result: [String: Int] = [:]
    result.reserveCapacity(20_000)

    for line in contents.split(whereSeparator: \.isNewline) {
      let columns = line.split(maxSplits: 1, whereSeparator: \.isWhitespace)
      guard columns.count == 2, let count = Int(columns[1]) else {
        continue
      }
      result[normalize(String(columns[0]))] = count
    }
    return result
  }

  private static func loadWordFile(_ url: URL) throws -> Set<String> {
    let contents = try String(contentsOf: url, encoding: .utf8)
    return Set(
      contents
        .split(whereSeparator: \.isNewline)
        .map(String.init)
        .map(normalize)
        .filter { !$0.isEmpty && !$0.hasPrefix("#") }
    )
  }
}

public enum LexiconError: Error, LocalizedError {
  case missingBundledResources

  public var errorDescription: String? {
    switch self {
    case .missingBundledResources:
      return "Bundled frequency or technical dictionary resources are missing."
    }
  }
}
