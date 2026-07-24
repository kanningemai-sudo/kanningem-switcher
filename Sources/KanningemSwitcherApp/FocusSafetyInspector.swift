import AppKit
import ApplicationServices
import Carbon
import Foundation

final class FocusSafetyInspector {
  private let sensitiveTerms = [
    "password", "passcode", "pin", "one-time", "verification code", "otp",
    "пароль", "пин", "код подтверждения", "одноразовый код",
  ]

  func isFocusedElementProtected(
    allowUnavailableWhenSecureInputIsOff: Bool = false
  ) -> Bool {
    let systemWide = AXUIElementCreateSystemWide()
    AXUIElementSetMessagingTimeout(systemWide, 0.05)
    var focusedValue: CFTypeRef?
    let result = AXUIElementCopyAttributeValue(
      systemWide,
      kAXFocusedUIElementAttribute as CFString,
      &focusedValue
    )
    guard result == .success, let focusedValue else {
      // Fail closed unless a reviewed app does not expose focused elements.
      return !allowUnavailableWhenSecureInputIsOff
        || IsSecureEventInputEnabled()
    }

    let focusedElement = unsafeBitCast(focusedValue, to: AXUIElement.self)
    AXUIElementSetMessagingTimeout(focusedElement, 0.05)
    let subrole = stringAttribute(focusedElement, kAXSubroleAttribute as CFString)
    if subrole == (kAXSecureTextFieldSubrole as String) {
      return true
    }

    let attributes: [CFString] = [
      kAXTitleAttribute as CFString,
      kAXDescriptionAttribute as CFString,
      kAXHelpAttribute as CFString,
      kAXRoleDescriptionAttribute as CFString,
      kAXPlaceholderValueAttribute as CFString,
      "AXDOMIdentifier" as CFString,
    ]
    let metadata =
      attributes
      .compactMap { stringAttribute(focusedElement, $0) }
      .joined(separator: " ")
      .lowercased()

    return sensitiveTerms.contains { metadata.contains($0) }
  }

  private func stringAttribute(
    _ element: AXUIElement,
    _ attribute: CFString
  ) -> String? {
    var value: CFTypeRef?
    guard AXUIElementCopyAttributeValue(element, attribute, &value) == .success else {
      return nil
    }
    return value as? String
  }
}

final class FocusSafetyMonitor {
  private let inspector: FocusSafetyInspector
  private let queue = DispatchQueue(
    label: "dev.kanningem.switcher.focus-safety",
    qos: .userInteractive
  )
  private let lock = NSLock()
  private var protected = true
  private var inspectedBundleIdentifier: String?
  private var timer: DispatchSourceTimer?

  init(inspector: FocusSafetyInspector = FocusSafetyInspector()) {
    self.inspector = inspector
  }

  deinit {
    stop()
  }

  func start() {
    guard timer == nil else {
      return
    }
    let timer = DispatchSource.makeTimerSource(queue: queue)
    timer.schedule(deadline: .now(), repeating: .milliseconds(30))
    timer.setEventHandler { [weak self] in
      guard let self else {
        return
      }
      let bundleIdentifier =
        NSWorkspace.shared.frontmostApplication?.bundleIdentifier
      let allowUnavailable =
        bundleIdentifier.map(
          Self.accessibilityUnavailableFallbackBundleIDs.contains
        ) ?? false
      let nextValue = self.inspector.isFocusedElementProtected(
        allowUnavailableWhenSecureInputIsOff: allowUnavailable
      )
      self.lock.lock()
      self.protected = nextValue
      self.inspectedBundleIdentifier = bundleIdentifier
      self.lock.unlock()
    }
    self.timer = timer
    timer.resume()
  }

  func stop() {
    timer?.cancel()
    timer = nil
    invalidate()
  }

  func invalidate() {
    lock.lock()
    protected = true
    inspectedBundleIdentifier = nil
    lock.unlock()
  }

  func isProtected(for bundleIdentifier: String) -> Bool {
    lock.lock()
    defer { lock.unlock() }
    return protected || inspectedBundleIdentifier != bundleIdentifier
  }

  func isProtected() -> Bool {
    lock.lock()
    defer { lock.unlock() }
    return protected
  }

  private static let accessibilityUnavailableFallbackBundleIDs: Set<String> = [
    "com.openai.codex"
  ]
}
