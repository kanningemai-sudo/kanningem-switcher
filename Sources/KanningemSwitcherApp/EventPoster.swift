import AppKit
import CoreGraphics
import Foundation
import SwitcherCore
import SwitcherLocalization

struct DelimiterDescriptor {
  let keyCode: CGKeyCode
  let flags: CGEventFlags
  let unicode: String

  var deletionCount: Int {
    unicode.isEmpty ? 0 : 1
  }
}

struct LastCorrection {
  let decision: CorrectionDecision
  let delimiter: DelimiterDescriptor
  let bundleIdentifier: String
  let timestamp: Date
}

final class EventPoster {
  static let syntheticMarker: Int64 = 0x4B_53_57_49_54_43_48

  private(set) var lastDeliveryMethod = DeliveryMethod.notStarted
  private let source = CGEventSource(stateID: .combinedSessionState)
  private let pasteboardInserter = PasteboardInserter()
  private var targetProcessIdentifier: pid_t?

  func replace(
    original: String,
    with replacement: String,
    delimiter: DelimiterDescriptor,
    bundleIdentifier: String
  ) {
    targetProcessIdentifier =
      NSWorkspace.shared.frontmostApplication?.processIdentifier
    defer { targetProcessIdentifier = nil }
    postDeletes(original.count)
    if shouldPasteDelimiter(
      delimiter,
      bundleIdentifier: bundleIdentifier
    ) {
      deliver(
        replacement + delimiter.unicode,
        bundleIdentifier: bundleIdentifier
      )
    } else {
      deliver(replacement, bundleIdentifier: bundleIdentifier)
      postDelimiter(delimiter, preferExactUnicode: true)
    }
  }

  func undo(_ correction: LastCorrection) {
    targetProcessIdentifier =
      NSWorkspace.shared.frontmostApplication?.processIdentifier
    defer { targetProcessIdentifier = nil }
    let deletionCount =
      correction.decision.replacement.count
      + correction.delimiter.deletionCount
    postDeletes(deletionCount)
    if shouldPasteDelimiter(
      correction.delimiter,
      bundleIdentifier: correction.bundleIdentifier
    ) {
      deliver(
        correction.decision.original + correction.delimiter.unicode,
        bundleIdentifier: correction.bundleIdentifier
      )
    } else {
      deliver(
        correction.decision.original,
        bundleIdentifier: correction.bundleIdentifier
      )
      postDelimiter(correction.delimiter, preferExactUnicode: true)
    }
  }

  private func deliver(
    _ text: String,
    bundleIdentifier: String
  ) {
    if prefersPasteboard(bundleIdentifier) {
      let pasted = pasteboardInserter.paste(
        text,
        using: { [weak self] in
          self?.postKey(keyCode: 9, flags: .maskCommand)
        }
      )
      if pasted {
        lastDeliveryMethod = .temporaryClipboard(
          bundleIdentifier: bundleIdentifier
        )
        return
      }
      lastDeliveryMethod = .clipboardUnavailable(
        bundleIdentifier: bundleIdentifier
      )
      postText(text)
      return
    }

    lastDeliveryMethod = .unicodePostToPid(
      bundleIdentifier: bundleIdentifier
    )
    postText(text)
  }

  private func prefersPasteboard(_ bundleIdentifier: String) -> Bool {
    let identifier = bundleIdentifier.lowercased()
    let knownFragments = [
      "anthropic",
      "chrome",
      "chromium",
      "cursor",
      "electron",
      "obsidian",
      "openai",
      "riot",
      "vscode",
      "whatsapp",
      "yandex",
    ]
    return knownFragments.contains { identifier.contains($0) }
  }

  private func shouldPasteDelimiter(
    _ delimiter: DelimiterDescriptor,
    bundleIdentifier: String
  ) -> Bool {
    prefersPasteboard(bundleIdentifier)
      && !delimiter.unicode.isEmpty
      && delimiter.unicode != "\r"
      && delimiter.unicode != "\t"
  }

  private func postDeletes(_ count: Int) {
    guard count > 0 else {
      return
    }
    for _ in 0..<count {
      postKey(keyCode: 51, flags: [])
    }
  }

  private func postText(_ text: String) {
    for character in text {
      postUnicode(character)
    }
  }

  private func postUnicode(_ character: Character) {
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
      post(down)
      post(up)
    }
  }

  private func postDelimiter(
    _ delimiter: DelimiterDescriptor,
    preferExactUnicode: Bool
  ) {
    if preferExactUnicode,
      !delimiter.unicode.isEmpty,
      delimiter.unicode != "\r",
      delimiter.unicode != "\t"
    {
      postText(delimiter.unicode)
    } else {
      postKey(
        keyCode: delimiter.keyCode,
        flags: delimiter.flags
      )
    }
  }

  private func postKey(
    keyCode: CGKeyCode,
    flags: CGEventFlags
  ) {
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
    post(down)
    post(up)
  }

  private func post(_ event: CGEvent) {
    event.setIntegerValueField(
      .eventSourceUserData,
      value: Self.syntheticMarker
    )
    if let targetProcessIdentifier {
      event.postToPid(targetProcessIdentifier)
    } else {
      event.post(tap: .cgAnnotatedSessionEventTap)
    }
  }
}
