import Testing

@testable import SwitcherCore

struct FocusSafetyPolicyTests {
  private let policy = FocusSafetyPolicy()

  @Test func normalClaudeComposerIsNotProtected() {
    #expect(
      !policy.isProtected(
        secureEventInputEnabled: false,
        focusedElementAvailable: true,
        secureTextField: false,
        metadata: "AXTextArea Write your prompt to Claude область ввода текста",
        allowUnavailableWhenSecureInputIsOff: false
      )
    )
  }

  @Test func secureSignalsRemainProtected() {
    #expect(
      policy.isProtected(
        secureEventInputEnabled: true,
        focusedElementAvailable: true,
        secureTextField: false,
        metadata: "Write a message",
        allowUnavailableWhenSecureInputIsOff: true
      )
    )
    #expect(
      policy.isProtected(
        secureEventInputEnabled: false,
        focusedElementAvailable: true,
        secureTextField: true,
        metadata: "",
        allowUnavailableWhenSecureInputIsOff: true
      )
    )
  }

  @Test func sensitiveMetadataRemainsProtected() {
    for metadata in [
      "Password",
      "Enter verification code",
      "Одноразовый код",
      "Введите пароль",
    ] {
      #expect(
        policy.isProtected(
          secureEventInputEnabled: false,
          focusedElementAvailable: true,
          secureTextField: false,
          metadata: metadata,
          allowUnavailableWhenSecureInputIsOff: true
        )
      )
    }
  }

  @Test func unavailableMetadataFailsClosedExceptReviewedFallback() {
    #expect(
      policy.isProtected(
        secureEventInputEnabled: false,
        focusedElementAvailable: false,
        secureTextField: false,
        metadata: "",
        allowUnavailableWhenSecureInputIsOff: false
      )
    )
    #expect(
      !policy.isProtected(
        secureEventInputEnabled: false,
        focusedElementAvailable: false,
        secureTextField: false,
        metadata: "",
        allowUnavailableWhenSecureInputIsOff: true
      )
    )
  }
}
