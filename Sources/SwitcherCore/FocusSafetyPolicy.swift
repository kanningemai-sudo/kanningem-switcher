import Foundation

public struct FocusSafetyPolicy: Sendable {
  private let sensitiveTerms = [
    "password", "passcode", "pin", "one-time", "verification code", "otp",
    "пароль", "пин", "код подтверждения", "одноразовый код",
  ]

  public init() {}

  public func isProtected(
    secureEventInputEnabled: Bool,
    focusedElementAvailable: Bool,
    secureTextField: Bool,
    metadata: String,
    allowUnavailableWhenSecureInputIsOff: Bool
  ) -> Bool {
    if secureEventInputEnabled || secureTextField {
      return true
    }
    guard focusedElementAvailable else {
      return !allowUnavailableWhenSecureInputIsOff
    }

    let normalizedMetadata = metadata.lowercased()
    return sensitiveTerms.contains { normalizedMetadata.contains($0) }
  }
}
