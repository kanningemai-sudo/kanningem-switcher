import Foundation
import Testing

@testable import SwitcherLocalization

struct AppLocalizationTests {
  @Test func explicitLanguagesResolveWithoutSystemDependency() {
    #expect(
      AppLanguage.english.resolved(preferredLanguages: ["ru-RU"]) == .english
    )
    #expect(
      AppLanguage.russian.resolved(preferredLanguages: ["en-US"]) == .russian
    )
  }

  @Test func systemLanguageFollowsRussianAndFallsBackToEnglish() {
    #expect(
      AppLanguage.system.resolved(preferredLanguages: ["ru-RU"]) == .russian
    )
    #expect(
      AppLanguage.system.resolved(preferredLanguages: ["en-US"]) == .english
    )
    #expect(
      AppLanguage.system.resolved(preferredLanguages: ["de-DE"]) == .english
    )
    #expect(
      AppLanguage.system.resolved(preferredLanguages: []) == .english
    )
  }

  @Test func everyStringKeyHasBothLanguages() {
    let english = AppStrings(language: .english)
    let russian = AppStrings(language: .russian)

    for key in AppStringKey.allCases {
      #expect(!english.text(key).isEmpty)
      #expect(!russian.text(key).isEmpty)
    }
  }

  @Test func criticalInterfaceStringsSwitchImmediately() {
    let english = AppStrings(language: .english)
    let russian = AppStrings(language: .russian)

    #expect(english.text(.settings) == "Settings…")
    #expect(russian.text(.settings) == "Настройки…")
    #expect(english.text(.accessibility) == "Accessibility")
    #expect(russian.text(.accessibility) == "Универсальный доступ")
    #expect(english.text(.autocorrectionActive) == "Autocorrection is active.")
    #expect(russian.text(.autocorrectionActive) == "Автокоррекция активна.")
    #expect(english.localeIdentifier == "en_US")
    #expect(russian.localeIdentifier == "ru_RU")
  }

  @Test func dynamicMessagesAndDiagnosticsAreLocalized() {
    let english = AppStrings(language: .english)
    let russian = AppStrings(language: .russian)
    let delivery = DeliveryMethod.temporaryClipboard(
      bundleIdentifier: "com.openai.codex"
    )

    #expect(
      english.correctionsSummary(count: 3, latest: "ghbdtn → привет")
        == "Corrections: 3. ghbdtn → привет"
    )
    #expect(
      russian.correctionsSummary(count: 3, latest: "ghbdtn → привет")
        == "Исправлений: 3. ghbdtn → привет"
    )
    #expect(
      english.deliveryDescription(delivery)
        == "temporary clipboard [com.openai.codex]"
    )
    #expect(
      russian.deliveryDescription(delivery)
        == "временный буфер обмена [com.openai.codex]"
    )

    let englishDiagnostics = english.diagnostics(
      physicalEvents: 10,
      bufferedFragments: 8,
      delimiterEvents: 2,
      correctionEvents: 1,
      protectedEvents: 0,
      excludedEvents: 0,
      disableEvents: 0,
      focusIsProtected: false,
      deliveryMethod: delivery
    )
    let russianDiagnostics = russian.diagnostics(
      physicalEvents: 10,
      bufferedFragments: 8,
      delimiterEvents: 2,
      correctionEvents: 1,
      protectedEvents: 0,
      excludedEvents: 0,
      disableEvents: 0,
      focusIsProtected: false,
      deliveryMethod: delivery
    )

    #expect(englishDiagnostics.contains("Input: 10"))
    #expect(englishDiagnostics.contains("field: normal"))
    #expect(russianDiagnostics.contains("Ввод: 10"))
    #expect(russianDiagnostics.contains("поле: обычное"))
  }
}
