#!/usr/bin/env swift

import AppKit
import ApplicationServices
import CoreGraphics
import Foundation

guard CommandLine.arguments.count >= 3 else {
  fputs("Usage: live-terminal-test.swift TEXT EXPECTED [--undo]\n", stderr)
  exit(2)
}

guard CGPreflightPostEventAccess() else {
  fputs("The test process has no event-posting access.\n", stderr)
  exit(3)
}

let text = CommandLine.arguments[1]
let expected = CommandLine.arguments[2]
let shouldUndo = CommandLine.arguments.dropFirst(3).contains("--undo")
let source = CGEventSource(stateID: .combinedSessionState)

func postKey(_ keyCode: CGKeyCode, flags: CGEventFlags = []) {
  for keyDown in [true, false] {
    guard
      let event = CGEvent(
        keyboardEventSource: source,
        virtualKey: keyCode,
        keyDown: keyDown
      )
    else {
      continue
    }
    event.flags = flags
    event.post(tap: .cgAnnotatedSessionEventTap)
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

guard
  let terminal =
    NSRunningApplication
    .runningApplications(withBundleIdentifier: "com.apple.Terminal")
    .first
else {
  fputs("Terminal is not running.\n", stderr)
  exit(4)
}

terminal.activate(options: [.activateAllWindows])
Thread.sleep(forTimeInterval: 0.5)
postKey(45, flags: .maskCommand)  // New test window.
Thread.sleep(forTimeInterval: 1)

defer {
  postKey(13, flags: .maskCommand)  // Close the test window.
}

for character in text {
  postCharacter(character)
  Thread.sleep(forTimeInterval: 0.03)
}
postKey(49)
Thread.sleep(forTimeInterval: 1)

if shouldUndo {
  postKey(6, flags: [.maskCommand, .maskAlternate])
  Thread.sleep(forTimeInterval: 1)
}

let systemWide = AXUIElementCreateSystemWide()
var focusedValue: CFTypeRef?
guard
  AXUIElementCopyAttributeValue(
    systemWide,
    kAXFocusedUIElementAttribute as CFString,
    &focusedValue
  ) == .success,
  let focusedValue
else {
  fputs("Unable to read Terminal's focused element.\n", stderr)
  exit(5)
}

let focusedElement = unsafeBitCast(focusedValue, to: AXUIElement.self)
var textValue: CFTypeRef?
guard
  AXUIElementCopyAttributeValue(
    focusedElement,
    kAXValueAttribute as CFString,
    &textValue
  ) == .success,
  let contents = textValue as? String,
  contents.contains(expected)
else {
  fputs("Terminal did not contain the expected corrected text.\n", stderr)
  exit(6)
}

print("Terminal correction matched \(expected.debugDescription).")
