#!/usr/bin/env swift

import AppKit
import CoreGraphics
import Foundation

guard CommandLine.arguments.count == 2 else {
  fputs("Usage: live-layout-switch-test.swift FILE\n", stderr)
  exit(2)
}

guard CGPreflightPostEventAccess() else {
  fputs("The test process has no event-posting access.\n", stderr)
  exit(3)
}

let fileURL = URL(fileURLWithPath: CommandLine.arguments[1])
let source = CGEventSource(stateID: .combinedSessionState)

func postKey(
  _ keyCode: CGKeyCode,
  flags: CGEventFlags = []
) {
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

func postText(_ value: String) {
  for character in value {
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
    Thread.sleep(forTimeInterval: 0.03)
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

func runCase(
  initial: String,
  followupKeyCodes: [CGKeyCode],
  expected: String,
  undo: Bool = false
) throws {
  NSRunningApplication
    .runningApplications(withBundleIdentifier: "com.apple.TextEdit")
    .first?
    .activate(options: [.activateAllWindows])
  Thread.sleep(forTimeInterval: 0.5)

  postKey(0, flags: .maskCommand)
  postKey(51)
  Thread.sleep(forTimeInterval: 0.3)
  postText(initial)
  postKey(49)
  Thread.sleep(forTimeInterval: 1)

  if undo {
    postKey(6, flags: [.maskCommand, .maskAlternate])
    Thread.sleep(forTimeInterval: 1)
  }

  for keyCode in followupKeyCodes {
    postKey(keyCode)
    Thread.sleep(forTimeInterval: 0.03)
  }
  postKey(1, flags: .maskCommand)
  Thread.sleep(forTimeInterval: 1)

  let result = try String(contentsOf: fileURL, encoding: .utf8)
  guard result.lowercased() == expected.lowercased() else {
    fputs(
      "Expected \(expected.debugDescription), got \(result.debugDescription).\n",
      stderr
    )
    exit(5)
  }
  print("Layout follow-up matched \(expected.debugDescription).")
}

try runCase(
  initial: "ghbdtn",
  followupKeyCodes: [5, 4, 11, 2, 17, 45],
  expected: "Привет привет"
)
try runCase(
  initial: "руддщ",
  followupKeyCodes: [4, 14, 37, 37, 31],
  expected: "Hello hello"
)
try runCase(
  initial: "ghbdtn",
  followupKeyCodes: [5, 4, 11, 2, 17, 45],
  expected: "Ghbdtn ghbdtn",
  undo: true
)
