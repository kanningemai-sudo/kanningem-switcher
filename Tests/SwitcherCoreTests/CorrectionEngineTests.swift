import Testing

@testable import SwitcherCore

struct CorrectionEngineTests {
  private let lexicon = FrequencyLexicon(
    english: [
      "hello": 100_000,
      "input": 60_000,
      "source": 50_000,
      "cat": 40_000,
      "code": 35_000,
    ],
    russian: [
      "привет": 100_000,
      "источник": 20_000,
      "кот": 40_000,
    ],
    technicalWords: ["GPT", "Claude", "RainBrain"]
  )

  @Test func correctsEnglishKeysTypedInRussianLayout() {
    let engine = CorrectionEngine(lexicon: lexicon)
    #expect(engine.decision(for: "руддщ")?.replacement == "hello")
    #expect(engine.decision(for: "Штзге")?.replacement == "Input")
    #expect(engine.decision(for: "Ыщгксу")?.replacement == "Source")
  }

  @Test func correctsRussianKeysTypedInEnglishLayout() {
    let engine = CorrectionEngine(lexicon: lexicon)
    #expect(engine.decision(for: "ghbdtn")?.replacement == "привет")
  }

  @Test func technicalCandidateWins() {
    let engine = CorrectionEngine(lexicon: lexicon)
    #expect(engine.decision(for: "пзе")?.replacement == "gpt")
    #expect(engine.decision(for: "сдфгву")?.replacement == "claude")
  }

  @Test func correctWordsAreNotTouched() {
    let engine = CorrectionEngine(lexicon: lexicon)
    #expect(engine.decision(for: "hello") == nil)
    #expect(engine.decision(for: "привет") == nil)
    #expect(engine.decision(for: "Claude") == nil)
  }

  @Test func userDictionaryProtectsOriginalAndRecognizesCandidate() {
    let engine = CorrectionEngine(lexicon: lexicon)
    #expect(engine.decision(for: "RainBrain", userWords: ["RainBrain"]) == nil)
    #expect(
      engine.decision(for: "КфштИкфшт", userWords: ["RainBrain"])?
        .replacement == "RainBrain"
    )
  }

  @Test func unknownToUnknownIsNotChanged() {
    let engine = CorrectionEngine(lexicon: lexicon)
    #expect(engine.decision(for: "qzxqzx") == nil)
  }

  @Test func preservesTrailingPunctuationAndMapsInternalLetterKeys() {
    let engine = CorrectionEngine(lexicon: lexicon)

    #expect(engine.decision(for: "ghbdtn,")?.replacement == "привет,")
    #expect(engine.decision(for: "hello,") == nil)
  }
}
