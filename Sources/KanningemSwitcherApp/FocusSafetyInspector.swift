import AppKit
import ApplicationServices
import Carbon
import Foundation
import SwitcherCore

final class FocusSafetyInspector {
  private let policy = FocusSafetyPolicy()

  func isFocusedElementProtected(
    processIdentifier: pid_t,
    allowUnavailableWhenSecureInputIsOff: Bool = false
  ) -> Bool {
    let secureEventInputEnabled = IsSecureEventInputEnabled()

    let application = AXUIElementCreateApplication(processIdentifier)
    AXUIElementSetMessagingTimeout(application, 0.1)
    var focusedValue: CFTypeRef?
    let result = AXUIElementCopyAttributeValue(
      application,
      kAXFocusedUIElementAttribute as CFString,
      &focusedValue
    )
    guard result == .success, let focusedValue else {
      return policy.isProtected(
        secureEventInputEnabled: secureEventInputEnabled,
        focusedElementAvailable: false,
        secureTextField: false,
        metadata: "",
        allowUnavailableWhenSecureInputIsOff:
          allowUnavailableWhenSecureInputIsOff
      )
    }

    let focusedElement = unsafeBitCast(focusedValue, to: AXUIElement.self)
    AXUIElementSetMessagingTimeout(focusedElement, 0.1)
    let subrole = stringAttribute(focusedElement, kAXSubroleAttribute as CFString)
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

    return policy.isProtected(
      secureEventInputEnabled: secureEventInputEnabled,
      focusedElementAvailable: true,
      secureTextField: subrole == (kAXSecureTextFieldSubrole as String),
      metadata: metadata,
      allowUnavailableWhenSecureInputIsOff:
        allowUnavailableWhenSecureInputIsOff
    )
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
  private var inspectedProcessIdentifier: pid_t?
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
      guard let application = NSWorkspace.shared.frontmostApplication else {
        self.store(
          protected: true,
          bundleIdentifier: nil,
          processIdentifier: nil
        )
        return
      }
      let bundleIdentifier = application.bundleIdentifier
      let allowUnavailable =
        bundleIdentifier.map(
          Self.accessibilityUnavailableFallbackBundleIDs.contains
        ) ?? false
      let nextValue = self.inspector.isFocusedElementProtected(
        processIdentifier: application.processIdentifier,
        allowUnavailableWhenSecureInputIsOff: allowUnavailable
      )
      self.store(
        protected: nextValue,
        bundleIdentifier: bundleIdentifier,
        processIdentifier: application.processIdentifier
      )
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
    inspectedProcessIdentifier = nil
    lock.unlock()
  }

  func isProtected(
    for bundleIdentifier: String,
    processIdentifier: pid_t
  ) -> Bool {
    lock.lock()
    defer { lock.unlock() }
    return protected
      || inspectedBundleIdentifier != bundleIdentifier
      || inspectedProcessIdentifier != processIdentifier
  }

  func isProtected() -> Bool {
    lock.lock()
    defer { lock.unlock() }
    return protected
  }

  private func store(
    protected: Bool,
    bundleIdentifier: String?,
    processIdentifier: pid_t?
  ) {
    lock.lock()
    self.protected = protected
    inspectedBundleIdentifier = bundleIdentifier
    inspectedProcessIdentifier = processIdentifier
    lock.unlock()
  }

  private static let accessibilityUnavailableFallbackBundleIDs: Set<String> = [
    "com.openai.codex"
  ]
}
