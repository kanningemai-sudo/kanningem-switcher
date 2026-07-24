import Carbon
import Foundation
import SwitcherCore

final class InputSourceManager {
  @discardableResult
  func select(_ language: InputLanguage) -> Bool {
    guard let source = inputSource(for: language) else {
      return false
    }
    return TISSelectInputSource(source) == noErr
  }

  func currentLanguage() -> InputLanguage? {
    let current = TISCopyCurrentKeyboardInputSource().takeRetainedValue()
    let languages = stringArrayProperty(
      current,
      key: kTISPropertyInputSourceLanguages
    )
    return language(from: languages)
  }

  private func inputSource(for language: InputLanguage) -> TISInputSource? {
    let list = TISCreateInputSourceList(nil, false).takeRetainedValue() as NSArray
    for case let source as TISInputSource in list {
      guard
        boolProperty(source, key: kTISPropertyInputSourceIsEnabled),
        boolProperty(source, key: kTISPropertyInputSourceIsSelectCapable)
      else {
        continue
      }
      let languages = stringArrayProperty(
        source,
        key: kTISPropertyInputSourceLanguages
      )
      if self.language(from: languages) == language {
        return source
      }
    }
    return nil
  }

  private func language(from identifiers: [String]) -> InputLanguage? {
    for identifier in identifiers {
      if identifier.lowercased().hasPrefix("ru") {
        return .russian
      }
      if identifier.lowercased().hasPrefix("en") {
        return .english
      }
    }
    return nil
  }

  private func stringArrayProperty(
    _ source: TISInputSource,
    key: CFString
  ) -> [String] {
    guard let pointer = TISGetInputSourceProperty(source, key) else {
      return []
    }
    let value = Unmanaged<CFArray>.fromOpaque(pointer).takeUnretainedValue()
    return value as? [String] ?? []
  }

  private func boolProperty(
    _ source: TISInputSource,
    key: CFString
  ) -> Bool {
    guard let pointer = TISGetInputSourceProperty(source, key) else {
      return false
    }
    let value = Unmanaged<CFBoolean>.fromOpaque(pointer).takeUnretainedValue()
    return CFBooleanGetValue(value)
  }
}
