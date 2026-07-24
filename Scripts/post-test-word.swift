#!/usr/bin/env swift

import CoreGraphics
import Foundation

guard CommandLine.arguments.count >= 2 else {
  fputs("Usage: post-test-word.swift TEXT [--undo]\n", stderr)
  exit(2)
}

guard CGPreflightPostEventAccess() else {
  fputs("The test process has no event-posting access.\n", stderr)
  exit(3)
}

let text = CommandLine.arguments[1]
let shouldUndo = CommandLine.arguments.dropFirst(2).contains("--undo")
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

for character in text {
  postCharacter(character)
  Thread.sleep(forTimeInterval: 0.03)
}
postKey(49)  // Space
Thread.sleep(forTimeInterval: 0.75)

if shouldUndo {
  postKey(6, flags: [.maskCommand, .maskAlternate])
  Thread.sleep(forTimeInterval: 0.75)
}
