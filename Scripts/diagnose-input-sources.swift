#!/usr/bin/env swift

import Carbon
import Foundation

func stringProperty(
  _ source: TISInputSource,
  _ key: CFString
) -> String {
  guard let pointer = TISGetInputSourceProperty(source, key) else {
    return ""
  }
  return Unmanaged<CFString>
    .fromOpaque(pointer)
    .takeUnretainedValue() as String
}

func stringArrayProperty(
  _ source: TISInputSource,
  _ key: CFString
) -> [String] {
  guard let pointer = TISGetInputSourceProperty(source, key) else {
    return []
  }
  return Unmanaged<CFArray>
    .fromOpaque(pointer)
    .takeUnretainedValue() as? [String] ?? []
}

func boolProperty(
  _ source: TISInputSource,
  _ key: CFString
) -> Bool {
  guard let pointer = TISGetInputSourceProperty(source, key) else {
    return false
  }
  let value = Unmanaged<CFBoolean>
    .fromOpaque(pointer)
    .takeUnretainedValue()
  return CFBooleanGetValue(value)
}

let current = TISCopyCurrentKeyboardInputSource().takeRetainedValue()
let currentID = stringProperty(current, kTISPropertyInputSourceID)
print("current=\(currentID)")

let list = TISCreateInputSourceList(nil, false).takeRetainedValue() as NSArray
let requestedLanguage = CommandLine.arguments.dropFirst().first
for case let source as TISInputSource in list {
  guard
    boolProperty(source, kTISPropertyInputSourceIsEnabled),
    boolProperty(source, kTISPropertyInputSourceIsSelectCapable)
  else {
    continue
  }

  let identifier = stringProperty(source, kTISPropertyInputSourceID)
  let category = stringProperty(source, kTISPropertyInputSourceCategory)
  let languages = stringArrayProperty(
    source,
    kTISPropertyInputSourceLanguages
  )
  print(
    "id=\(identifier) category=\(category) languages=\(languages.joined(separator: ","))"
  )

  if let requestedLanguage,
    languages.contains(where: {
      $0.lowercased().hasPrefix(requestedLanguage.lowercased())
    })
  {
    let status = TISSelectInputSource(source)
    let selected = TISCopyCurrentKeyboardInputSource().takeRetainedValue()
    print(
      "selected=\(stringProperty(selected, kTISPropertyInputSourceID)) status=\(status)"
    )
    break
  }
}
