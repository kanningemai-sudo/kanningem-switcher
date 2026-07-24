import AppKit
import Foundation
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
  func applicationDidFinishLaunching(_ notification: Notification) {
    NSApplication.shared.setActivationPolicy(.accessory)
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
      NSApplication.shared.activate(ignoringOtherApps: true)
    }
  }
}

@main
struct KanningemSwitcherApp: App {
  @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
  @StateObject private var model = AppModel()

  var body: some Scene {
    WindowGroup("Kanningem Switcher", id: "main") {
      SettingsView(model: model)
        .environment(
          \.locale,
          Locale(identifier: model.strings.localeIdentifier)
        )
    }
    .windowResizability(.contentSize)

    MenuBarExtra(
      "Kanningem Switcher",
      systemImage: model.isRuntimeActive
        ? "keyboard.badge.ellipsis"
        : "keyboard"
    ) {
      MenuContentView(model: model)
        .environment(
          \.locale,
          Locale(identifier: model.strings.localeIdentifier)
        )
    }
    .menuBarExtraStyle(.window)
  }
}
