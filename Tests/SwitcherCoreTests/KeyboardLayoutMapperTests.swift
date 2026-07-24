import Testing

@testable import SwitcherCore

struct KeyboardLayoutMapperTests {
  private let mapper = KeyboardLayoutMapper()

  @Test func englishKeysBecomeRussian() {
    #expect(mapper.convert("ghbdtn", from: .english) == "привет")
  }

  @Test func russianKeysBecomeEnglish() {
    #expect(mapper.convert("руддщ", from: .russian) == "hello")
  }

  @Test func preservesCaseAndTechnicalJoiners() {
    #expect(mapper.convert("Штзге", from: .russian) == "Input")
    #expect(mapper.convert("пзе-5", from: .russian) == "gpt-5")
  }

  @Test func detectsScript() {
    #expect(mapper.dominantLanguage(of: "hello") == .english)
    #expect(mapper.dominantLanguage(of: "привет") == .russian)
    #expect(mapper.dominantLanguage(of: "helloмир") == nil)
  }
}
