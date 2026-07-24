import AppKit
import ApplicationServices
import CoreGraphics

struct PermissionStatus: Equatable {
  let accessibility: Bool
  let inputMonitoring: Bool
  let eventPosting: Bool

  var allGranted: Bool {
    accessibility && inputMonitoring && eventPosting
  }
}

final class PermissionManager {
  func currentStatus() -> PermissionStatus {
    PermissionStatus(
      accessibility: AXIsProcessTrusted(),
      inputMonitoring: CGPreflightListenEventAccess(),
      eventPosting: CGPreflightPostEventAccess()
    )
  }

  func requestAccessibility() {
    let options =
      [
        kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true
      ] as CFDictionary
    _ = AXIsProcessTrustedWithOptions(options)
  }

  func requestInputMonitoring() {
    _ = CGRequestListenEventAccess()
  }

  func requestEventPosting() {
    _ = CGRequestPostEventAccess()
  }

  func openAccessibilitySettings() {
    openPrivacyPane("Privacy_Accessibility")
  }

  func openInputMonitoringSettings() {
    openPrivacyPane("Privacy_ListenEvent")
  }

  private func openPrivacyPane(_ anchor: String) {
    guard
      let url = URL(
        string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)"
      )
    else {
      return
    }
    NSWorkspace.shared.open(url)
  }
}
