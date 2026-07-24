#!/usr/bin/env swift

import AppKit
import CoreGraphics
import Foundation

typealias ItemSnapshot = [NSPasteboard.PasteboardType: Data]

let pasteboard = NSPasteboard.general
let originalItems: [ItemSnapshot] = (pasteboard.pasteboardItems ?? []).map { item in
  Dictionary(
    uniqueKeysWithValues: item.types.compactMap { type in
      item.data(forType: type).map { (type, $0) }
    }
  )
}

func restoreOriginalClipboard() {
  pasteboard.clearContents()
  let items = originalItems.map { snapshot in
    let item = NSPasteboardItem()
    for (type, data) in snapshot {
      item.setData(data, forType: type)
    }
    return item
  }
  if !items.isEmpty {
    pasteboard.writeObjects(items)
  }
}

defer {
  restoreOriginalClipboard()
}

let sentinel = "KANNINGEM_CLIPBOARD_SENTINEL"
pasteboard.clearContents()
guard pasteboard.setString(sentinel, forType: .string) else {
  fputs("Unable to prepare the clipboard sentinel.\n", stderr)
  exit(2)
}

guard CGPreflightPostEventAccess() else {
  fputs("The test process has no event-posting access.\n", stderr)
  exit(3)
}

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

for character in "ghbdtn" {
  postCharacter(character)
  Thread.sleep(forTimeInterval: 0.03)
}
postKey(49)
Thread.sleep(forTimeInterval: 1)

guard pasteboard.string(forType: .string) == sentinel else {
  fputs("Clipboard contents were not restored.\n", stderr)
  exit(4)
}

print("Clipboard restored; the original clipboard was preserved.")
