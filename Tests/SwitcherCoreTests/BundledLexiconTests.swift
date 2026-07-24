import Testing

@testable import SwitcherCore

struct BundledLexiconTests {
  @Test func bundledFrequencyDataDrivesRequiredExamples() throws {
    let engine = CorrectionEngine(lexicon: try FrequencyLexicon.bundled())

    #expect(engine.decision(for: "ghbdtn")?.replacement == "привет")
    #expect(engine.decision(for: "руддщ")?.replacement == "hello")
    #expect(engine.decision(for: "Штзге")?.replacement == "Input")
    #expect(engine.decision(for: "Ыщгксу")?.replacement == "Source")
    #expect(engine.decision(for: "пзе")?.replacement == "gpt")
    #expect(engine.decision(for: "сдфгву")?.replacement == "claude")
    #expect(engine.decision(for: "сщву")?.replacement == "code")
  }

  @Test func bundledTechnicalWordsAreProtected() throws {
    let engine = CorrectionEngine(lexicon: try FrequencyLexicon.bundled())

    #expect(engine.decision(for: "Claude") == nil)
    #expect(engine.decision(for: "ChatGPT") == nil)
    #expect(engine.decision(for: "DeepSeek") == nil)
    #expect(engine.decision(for: "RainBrain") == nil)
  }
}
