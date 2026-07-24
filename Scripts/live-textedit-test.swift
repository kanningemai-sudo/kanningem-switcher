#!/usr/bin/env swift

import AppKit
import CoreGraphics
import Foundation

guard CommandLine.arguments.count >= 3 else {
  fputs("Usage: live-textedit-test.swift FILE TEXT [--undo]\n", stderr)
  exit(2)
}

guard CGPreflightPostEventAccess() else {
  fputs("The test process has no event-posting access.\n", stderr)
  exit(3)
}

let fileURL = URL(fileURLWithPath: CommandLine.arguments[1])
let text = CommandLine.arguments[2]
let shouldUndo = CommandLine.arguments.dropFirst(3).contains("--undo")
let source = CGEventSource(stateID: .combinedSessionState)

func postKey(_ keyCode: CGKeyCode, flags: CGEventFlags = []) {
  guard
    let down = CGEvent(
      keyboardEventSource: source,
      virtualKey: keyCode,
      keyDown: true
    ),
    let up = CGEvent(
      keyboardEventSource: source,
      virtualKey: keyCode,
      keyDown: false
    )
  else {
    return
  }
  down.flags = flags
  up.flags = flags
  down.post(tap: .cgAnnotatedSessionEventTap)
  up.post(tap: .cgAnnotatedSessionEventTap)
}

func postText(_ value: String) {
  let utf16 = Array(value.utf16)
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
  let textEditURL = NSWorkspace.shared.urlForApplication(
    withBundleIdentifier: "com.apple.TextEdit"
  )
else {
  fputs("TextEdit was not found.\n", stderr)
  exit(4)
}

let configuration = NSWorkspace.OpenConfiguration()
configuration.activates = true
configuration.addsToRecentItems = false
NSWorkspace.shared.open(
  [fileURL],
  withApplicationAt: textEditURL,
  configuration: configuration
)
Thread.sleep(forTimeInterval: 2)

NSRunningApplication
  .runningApplications(withBundleIdentifier: "com.apple.TextEdit")
  .first?
  .activate(options: [.activateAllWindows])
Thread.sleep(forTimeInterval: 0.5)

postKey(0, flags: .maskCommand)  // Command-A
postKey(51)  // Delete
postText(text)
postKey(49)  // Space
Thread.sleep(forTimeInterval: 1)

if shouldUndo {
  postKey(6, flags: [.maskCommand, .maskAlternate])  // Option-Command-Z
  Thread.sleep(forTimeInterval: 0.5)
}

postKey(1, flags: .maskCommand)  // Command-S
Thread.sleep(forTimeInterval: 1)

let result = try String(contentsOf: fileURL, encoding: .utf8)
print(result.debugDescription)
