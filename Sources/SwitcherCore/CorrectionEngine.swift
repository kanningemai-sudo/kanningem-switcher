import Foundation

public final class CorrectionEngine: @unchecked Sendable {
  public var threshold: Double
  public var minimumWordLength: Int

  private let lexicon: FrequencyLexicon
  private let mapper: KeyboardLayoutMapper

  public init(
    lexicon: FrequencyLexicon,
    mapper: KeyboardLayoutMapper = KeyboardLayoutMapper(),
    threshold: Double = 2.0,
    minimumWordLength: Int = 2
  ) {
    self.lexicon = lexicon
    self.mapper = mapper
    self.threshold = threshold
    self.minimumWordLength = minimumWordLength
  }

  public func decision(
    for original: String,
    userWords: Set<String> = []
  ) -> CorrectionDecision? {
    if let directDecision = directDecision(
      for: original,
      userWords: userWords
    ) {
      return directDecision
    }

    let split = original.splitTrailingLayoutPunctuation()
    guard
      !split.suffix.isEmpty,
      let coreDecision = directDecision(
        for: split.core,
        userWords: userWords
      )
    else {
      return nil
    }

    return CorrectionDecision(
      original: original,
      replacement: coreDecision.replacement + split.suffix,
      sourceLanguage: coreDecision.sourceLanguage,
      targetLanguage: coreDecision.targetLanguage,
      originalScore: coreDecision.originalScore,
      candidateScore: coreDecision.candidateScore,
      reason: coreDecision.reason + "; trailing punctuation preserved"
    )
  }

  private func directDecision(
    for original: String,
    userWords: Set<String>
  ) -> CorrectionDecision? {
    guard original.count >= minimumWordLength else {
      return nil
    }
    guard let sourceLanguage = mapper.dominantLanguage(of: original) else {
      return nil
    }
    guard
      let candidate = mapper.convert(original, from: sourceLanguage),
      candidate != original
    else {
      return nil
    }

    let targetLanguage = sourceLanguage.opposite
    let originalScore = lexicon.score(
      original,
      language: sourceLanguage,
      userWords: userWords
    )
    let candidateScore = lexicon.score(
      candidate,
      language: targetLanguage,
      userWords: userWords
    )

    guard !originalScore.isTechnical, !originalScore.isUserWord else {
      return nil
    }
    guard candidateScore.recognized else {
      return nil
    }

    let requiredAdvantage = threshold + (originalScore.recognized ? 3.0 : 0.0)
    guard candidateScore.score - originalScore.score >= requiredAdvantage else {
      return nil
    }

    let reason: String
    if candidateScore.isUserWord {
      reason = "candidate is in the user dictionary"
    } else if candidateScore.isTechnical {
      reason = "candidate is in the technical dictionary"
    } else if candidateScore.isMorphological {
      reason = "candidate is recognized by the Russian morphology dictionary"
    } else {
      reason = "candidate has a substantially higher frequency score"
    }

    return CorrectionDecision(
      original: original,
      replacement: candidate,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      originalScore: originalScore.score,
      candidateScore: candidateScore.score,
      reason: reason
    )
  }
}

extension String {
  fileprivate func splitTrailingLayoutPunctuation() -> (core: String, suffix: String) {
    var core = self
    var suffix = ""

    while let last = core.last,
      KeyboardLayoutMapper.layoutLetterPunctuation.contains(last)
    {
      core.removeLast()
      suffix.insert(last, at: suffix.startIndex)
    }
    return (core, suffix)
  }
}
