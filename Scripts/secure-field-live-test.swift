#!/usr/bin/env swift

import AppKit
import CoreGraphics
import Foundation

guard CGPreflightPostEventAccess() else {
  fputs("The test process has no event-posting access.\n", stderr)
  exit(2)
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory)

let window = NSWindow(
  contentRect: NSRect(x: 0, y: 0, width: 420, height: 150),
  styleMask: [.titled, .closable],
  backing: .buffered,
  defer: false
)
window.title = "Kanningem Secure Field Test"
window.center()

let secureField = NSSecureTextField(
  frame: NSRect(x: 40, y: 55, width: 340, height: 28)
)
secureField.placeholderString = "Password test field"
window.contentView?.addSubview(secureField)
window.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)
window.makeFirstResponder(secureField)

let source = CGEventSource(stateID: .combinedSessionState)

func postKey(_ keyCode: CGKeyCode) {
  for keyDown in [true, false] {
    CGEvent(
      keyboardEventSource: source,
      virtualKey: keyCode,
      keyDown: keyDown
    )?.post(tap: .cgAnnotatedSessionEventTap)
  }
}

func postCharacter(_ character: Character) {
  let utf16 = Array(String(character).utf16)
  utf16.withUnsafeBufferPointer { buffer in
    guard
      let down = CGEvent(
        keyboardEventSource: source,
        virtualKey: 0,
        keyDown: true
      ),
      let up = CGEvent(
        keyboardEventSource: source,
        virtualKey: 0,
        keyDown: false
      )
    else {
      return
    }
    down.keyboardSetUnicodeString(
      stringLength: buffer.count,
      unicodeString: buffer.baseAddress
    )
    down.post(tap: .cgAnnotatedSessionEventTap)
    up.post(tap: .cgAnnotatedSessionEventTap)
  }
}

DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
  for character in "ghbdtn" {
    postCharacter(character)
    Thread.sleep(forTimeInterval: 0.03)
  }
  postKey(49)

  DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
    if secureField.stringValue == "ghbdtn " {
      print("Secure field remained unchanged.")
      app.terminate(nil)
    } else {
      fputs("Secure field input was unexpectedly modified.\n", stderr)
      exit(3)
    }
  }
}

app.run()
