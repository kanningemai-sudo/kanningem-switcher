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

  @Test func bundledRussianMorphologyRecognizesCasesNumbersAndGenders() throws {
    let engine = CorrectionEngine(lexicon: try FrequencyLexicon.bundled())
    let mapper = KeyboardLayoutMapper()
    let forms = [
      "книгой",
      "книгами",
      "проекту",
      "проектами",
      "словарём",
      "словарях",
      "русского",
      "русскому",
      "русскими",
      "новая",
      "нового",
      "новыми",
    ]

    for form in forms {
      let wrongLayout = try #require(mapper.convert(form, from: .russian))
      #expect(engine.decision(for: wrongLayout)?.replacement == form)
      #expect(engine.decision(for: form) == nil)
    }
  }

  @Test func bundledRussianMorphologyRecognizesVerbTensesPersonsAndImperatives() throws {
    let engine = CorrectionEngine(lexicon: try FrequencyLexicon.bundled())
    let mapper = KeyboardLayoutMapper()
    let forms = [
      "установи",
      "установил",
      "установила",
      "установишь",
      "установит",
      "проверил",
      "проверила",
      "проверишь",
      "обновляли",
      "обновляешь",
      "запускайте",
      "работаем",
    ]

    for form in forms {
      let wrongLayout = try #require(mapper.convert(form, from: .russian))
      #expect(engine.decision(for: wrongLayout)?.replacement == form)
      #expect(engine.decision(for: form) == nil)
    }
  }
}
