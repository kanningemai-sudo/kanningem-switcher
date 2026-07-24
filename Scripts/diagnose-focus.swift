#!/usr/bin/env swift

import AppKit
import ApplicationServices
import Carbon
import Foundation

func describe(
  _ element: AXUIElement,
  attribute: CFString
) -> String {
  var value: CFTypeRef?
  let result = AXUIElementCopyAttributeValue(element, attribute, &value)
  let rendered = value as? String ?? "<non-string-or-empty>"
  return "\(attribute)=\(rendered.debugDescription) status=\(result.rawValue)"
}

guard let frontmost = NSWorkspace.shared.frontmostApplication else {
  print("frontmost application unavailable")
  exit(1)
}
print(
  "bundle=\(frontmost.bundleIdentifier ?? "unknown") pid=\(frontmost.processIdentifier)"
)
print("secureEventInput=\(IsSecureEventInputEnabled())")

let application = AXUIElementCreateApplication(frontmost.processIdentifier)
AXUIElementSetMessagingTimeout(application, 1)
var focusedValue: CFTypeRef?
let result = AXUIElementCopyAttributeValue(
  application,
  kAXFocusedUIElementAttribute as CFString,
  &focusedValue
)
guard result == .success, let focusedValue else {
  print("focused status=\(result.rawValue)")
  exit(1)
}

let focusedElement = unsafeBitCast(focusedValue, to: AXUIElement.self)
AXUIElementSetMessagingTimeout(focusedElement, 1)
let attributes: [CFString] = [
  kAXRoleAttribute as CFString,
  kAXSubroleAttribute as CFString,
  kAXTitleAttribute as CFString,
  kAXDescriptionAttribute as CFString,
  kAXHelpAttribute as CFString,
  kAXRoleDescriptionAttribute as CFString,
  kAXPlaceholderValueAttribute as CFString,
  "AXDOMIdentifier" as CFString,
]

for attribute in attributes {
  print(describe(focusedElement, attribute: attribute))
}
